--[[=========================================================================
    RPProc 2.1 - Roleplay one-liners via macro, editable in-game
    ---------------------------------------------------------------------------
    Call from a macro (set name = localized spell name of YOUR client,
    e.g. German on a German client):

        /wirken Geringes Heilen
        /run RPProc("Geringes Heilen")

        -- Override chance in the macro, everything else from the set:
        /run RPProc("Göttliche Pein", 35)

        -- Force an explicit target ("player", "target", "mouseover", "party1"...):
        /run RPProc("Heilen", nil, "player")
        --> Modes (enemy/friend) can NOT be overridden via macro, only in the set.

        -- Override channel in the macro (fill gaps with nil):
        /run RPProc("Heilen", nil, nil, "PARTY")

        -- Language in the macro, rest from the set:
        /run RPProc("Machtwort: Schild", nil, nil, nil, 6)

        -- Everything via macro: chance 25, target yourself, Yell, language ID
        /run RPProc("Erneuerung", 25, "player", "YELL", 6)

    Alternative as its own macro line WITHOUT /run (since 1.3):
        /RPProc("Sturmangriff")

    How it works:
      1. Global proc chance (config.globalChance) - applies to every
         line as an additional roll. Acts as a global throttle.
      2. Cooldown (config.cooldown) - prevents spam during fast
         cast chains.
      3. Skill/set chance - the set's own chance, or passed as the
         second macro parameter. Rare skills proc almost always,
         frequently used skills rarely.
      4. Target: forceUnit (macro, 3rd param) > selfCast > mouseover > target.
         mode = "friend"/"enemy" per set filters the target:
         friend sets never address an enemy (self-heal via your own
         frame = line about yourself), enemy sets never an ally.
      5. Random line from the list, {ziel}/{name} = target name, {me} = your name.
         DualMode (2.9.5): a set with a messagesEnemy field picks from
         that pool when the target is hostile, from messages otherwise.
         One macro, one set, two moods - e.g. Magiebannung.
      6. Class sets (since 2.9.4): if two classes share a spell name
         (e.g. "Krankheit heilen" for priest AND shaman), the
         class-specific set in the data file gets the suffix
         "#Classname" (["Krankheit heilen#Priester"]). At proc time
         the engine picks the set of YOUR class and falls back to the
         shared set otherwise.

    STORAGE (since 2.0):
      - Sets + settings live in the SavedVariables (RPProcDB), which
        WoW writes to WTF/Account/<Account>/SavedVariables/RPProc.lua
        on logout.
      - On the VERY FIRST start the seed sets from RPProcData.lua
        (own data file since 2.8, loaded BEFORE this file via .toc)
        are copied into the database. After that ONLY the database
        counts: changes to the file no longer overwrite sets you
        collected in game.
      - .toc MUST contain the line "## SavedVariables: RPProcDB",
        otherwise nothing is saved!

    EDITING IN GAME (put the set name in quotes if it contains
    spaces, colons etc.):
      /rpp add "Neuer Skill"                    -- create a set (chance 15)
      /rpp addmsg "Sturmangriff" Khaz Modan!    -- append a line
      /rpp addmsg "Heilen" Wird gleich besser, {name}.
      /rpp delmsg "Heilen" 3                     -- delete line no. 3
      /rpp chance "Heilen" 25                    -- set the chance
      /rpp opt "Geisterwolf" selfCast=true       -- set an option
      /rpp opt "Jägermal" petRequired=true
      /rpp opt "Heilen" mode=friend
      /rpp opt "Heilen" channel=PARTY
      /rpp opt "Heilen" language=6
      /rpp opt "Heilen" allowDead=true
      /rpp opt "Heilen" spell=false             -- disable the skill check
      /rpp show "Heilen"                        -- inspect a set (with numbers)
      /rpp del "Alter Skill"                    -- delete a set
      Options: chance, mode(friend/enemy), selfCast, channel, language,
                petRequired, petForbidden, allowDead, allowSelf, spell
      allowSelf: friend sets do NOT proc when you target yourself
                (default). If you want that (talking to yourself), set
                /rpp opt "Set" allowSelf=true

    Editor window:
      /rpp ui                -- graphical editor (RPProcUI.lua)
      /rpp reseed            -- re-import the seed sets from the Lua file

    Control:
      /rpp on | /rpp off | /rpp toggle
      /rpp debug (toggle) | debug on | debug off
      /rpp whisper (toggle) | whisper on | whisper off  -- whisper mode: emote instead of a line
      /rpp cooldown 15        -- global cooldown in seconds
      /rpp globalchance 100   -- global throttle
      /rpp langs               -- list available languages
      /rpp langtest 5          -- test a language ID: sends SAY in that language
=========================================================================]]--

RPProc_Version = "2.9.18-EmotesKey" -- /run print(RPProc_Version) to check
-- Data file: /run print(RPProc_DataVersion) shows the seed version

---------------------------------------------------------------------
-- Persistent database (SavedVariables, see .toc) + defaults
---------------------------------------------------------------------

RPProcDB = RPProcDB or {}
RPProcDB.sets   = RPProcDB.sets   or {}
RPProcDB.config = RPProcDB.config or {}

local RPProc_Defaults = {
    globalChance = 100, -- 0-100: rolled BEFORE the set chance, for everything
    cooldown     = 10.0, -- seconds between two lines globally, 0 = off
    language     = nil, -- global default language (language ID as number); nil = client default
    debug        = false,
    enabled      = true,
    whisper      = false, -- 2.9.9: whisper mode - procs play a murmur emote instead of a line
    uiLang       = nil, -- 2.9.14: UI language (de/en/fr/es); nil = auto-detect below
}

for k, v in pairs(RPProc_Defaults) do
    if RPProcDB.config[k] == nil then RPProcDB.config[k] = v end
end

-- 2.9.14 M0.7 / 2.9.16 M0.8: UI language.
-- MODEL: config.uiLang = nil means "Auto" (dropdown entry Auto).
-- The DETECTED language is stored separately in uiLangDetected so
-- that Auto stays Auto: the detection re-runs on EVERY login (the
-- Forever loader can change the client language between sessions).
-- config.uiLang ~= nil = explicit choice from the dropdown or
-- /rpp uilang - overrides Auto until set back to auto/nil.
-- GetLocale is not available on all 1.12 clients -> pcall; unknown
-- or missing -> English (international default of the addon).
function RPProc_DetectUILang()
    local ok, loc = pcall(GetLocale)
    loc = (ok and tostring(loc)) or ""
    local detected = "en"
    if string.find(loc, "^de") then
        detected = "de"
    elseif string.find(loc, "^fr") then
        detected = "fr"
    elseif string.find(loc, "^es") then
        detected = "es"
    end
    if RPProcDB and RPProcDB.config then
        RPProcDB.config.uiLangDetected = detected
    end
    return detected
end
RPProc_DetectUILang()

-- 2.9.14 M0.7: text resolver for the UI. Fallback chain:
-- current UI language -> English -> the key itself (never crashes,
-- missing FR/ES tooltip bodies show in English by design).
function RPProc_T(key)
    -- 2.9.15: read the config DIRECTLY from RPProcDB. The previous
    -- version referenced the local RPProc_Global, but this function
    -- sits BEFORE the "local RPProc_Global" declaration in the file
    -- -> Lua resolved it as a GLOBAL (nil) and every T() call threw
    -- "attempt to index global 'RPProc_Global'" (bug report 05.12.,
    -- "UI build failed" loop).
    -- 2.9.16 M0.8: effective language = explicit choice (uiLang)
    -- or the detected value (uiLangDetected, Auto mode).
    local cfg = RPProcDB and RPProcDB.config
    local lang = (cfg and (cfg.uiLang or cfg.uiLangDetected)) or "en"
    local t = RPProc_UI_TEXTS
    if t and t[lang] and t[lang][key] then return t[lang][key] end
    if t and t.en and t.en[key] then return t.en[key] end
    return key
end

-- 2.9.18: language TAG for set lang flags ("De"/"En"/"Fr"/"Es").
-- Same fallback chain as RPProc_T (explicit uiLang -> detected -> en).
-- The UI filter and NewSet use this; whisper mode appends it to the
-- "Emotes#" key.
function RPProc_LangTag()
    local cfg = RPProcDB and RPProcDB.config
    local lang = (cfg and (cfg.uiLang or cfg.uiLangDetected)) or "en"
    return string.upper(string.sub(lang, 1, 1)) .. string.sub(lang, 2)
end

-- All module parts access the persistent config through this reference:
-- changes (e.g. /rpp debug off) survive logout.
local RPProc_Global = RPProcDB.config

---------------------------------------------------------------------
-- Debug output (only active when RPProc_Global.debug = true)
---------------------------------------------------------------------

local function RPProc_Debug(reason)
    if RPProc_Global.debug then
        DEFAULT_CHAT_FRAME:AddMessage("RPProc [debug]: " .. reason)
    end
end

---------------------------------------------------------------------
-- Safe API call: if a function is missing or throws an error
-- (Forever client edge cases), SafeCall returns nil and the
-- affected partial check is skipped instead of killing the proc
-- logic. Errors are reported via RPProc_Debug.
---------------------------------------------------------------------

local function RPProc_SafeCall(fn, ...)
    if not fn then return nil end
    -- pass through the 2nd return value (IsUsableSpell: usable, noMana)
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    RPProc_Debug("API error: " .. tostring(a))
    return nil
end

-- Spell ID lookup: the Forever client returns only nil for spell
-- functions given a NAME (IsSpellInRange("Schildhieb", ...) -> nil,
-- the range check was silently skipped). C_Spell.GetSpellInfo(name)
-- returns a table with spellID there; with the ID IsSpellInRange
-- works (verified in-game: true in range, false out of range).
-- Cache: remember successful lookups AND failures (false).
local RPProc_SpellIDCache = {}
local function RPProc_ResolveSpellID(spell)
    if RPProc_SpellIDCache[spell] ~= nil then
        return RPProc_SpellIDCache[spell]
    end
    local id = nil
    local fn = (C_Spell and C_Spell.GetSpellInfo) or GetSpellInfo
    if fn then
        local ok, a, b, c, d, e, f, g = pcall(fn, spell)
        if ok then
            if type(a) == "table" then
                -- modern format: table with spellID field
                id = a.spellID or a.id
            elseif type(a) == "string" then
                -- legacy multi format: name, rank, icon, castTime,
                -- minRange, maxRange, spellID (7th value)
                id = g
            end
        end
    end
    RPProc_SpellIDCache[spell] = id or false
    return RPProc_SpellIDCache[spell]
end

---------------------------------------------------------------------
-- SEED sets: initial stock. Copied into the SavedVariables ONLY on
-- the very first start (empty database), never touched again after
-- that. From then on: edit in game only.
---------------------------------------------------------------------

local function RPProc_DeepCopy(src)
    if type(src) ~= "table" then return src end
    local t = {}
    for k, v in pairs(src) do t[k] = RPProc_DeepCopy(v) end
    return t
end

-- SEED SETS (own file RPProcData.lua since 2.8, global table
-- RPProc_SeedData). The .toc loads RPProcData.lua BEFORE this file.
local RPProc_Seed = RPProc_SeedData or {}
if RPProc_SeedData == nil then
    RPProc_Debug("RPProcData.lua not loaded: seed empty! (check .toc order)")
end

-- First start: copy the seed into the database. After that
-- (RPProcDB.seeded) the file has no effect on the content.
if not RPProcDB.seeded then
    for k, v in pairs(RPProc_Seed) do
        RPProcDB.sets[k] = RPProc_DeepCopy(v)
    end
    RPProcDB.seeded = true
end

-- Migration: sets without cat get the category from the seed line-up
-- (backfill only, never overwrite: in-game changed categories stay)
for k, v in pairs(RPProc_Seed) do
    local s = RPProcDB.sets[k]
    if s and v.cat and s.cat == nil then
        s.cat = v.cat
    end
end

---------------------------------------------------------------------
-- 2.9.13 CAT MIGRATION (anglicized cats): the data file now uses
-- English cat values ("Hunter" instead of "Jäger"). Existing sets in
-- the SavedVariables may still carry old DE/FR/ES values. This map
-- moves them to the canonical English value (idempotent: English
-- values pass through untouched, custom values stay as they are).
---------------------------------------------------------------------
local RPProc_CAT_MIGRATION = {
    ["Jäger"] = "Hunter",  Krieger = "Warrior",   Paladin = "Paladin",
    Priester = "Priest",    ["Schamane"] = "Shaman", ["Schurke"] = "Rogue",
    Magier = "Mage",        ["Hexenmeister"] = "Warlock",
    -- French clients
    Chasseur = "Hunter",    Guerrier = "Warrior", ["Prêtre"] = "Priest",
    Chaman = "Shaman",      Voleur = "Rogue",     Mage = "Mage",
    ["Démoniste"] = "Warlock",
    -- Spanish clients
    Cazador = "Hunter",     Guerrero = "Warrior", Sacerdote = "Priest",
    ["Chamán"] = "Shaman",  ["Pícaro"] = "Rogue", ["Paladín"] = "Paladin",
}
local function RPProc_MigrateCats(sets)
    if type(sets) ~= "table" then return end
    for _, s in pairs(sets) do
        if type(s) == "table" and s.cat and RPProc_CAT_MIGRATION[s.cat] then
            s.cat = RPProc_CAT_MIGRATION[s.cat]
        end
    end
end
RPProc_MigrateCats(RPProcDB.sets)

-- 2.9.18: idempotent lang-flag migration: every set WITHOUT a lang
-- flag gets the CURRENT UI language tag (own legacy sets -> "De" on
-- a German setup, per decision 339). Seed sets carry their flag from
-- the data file; reseeded sets keep it. nil stays the safety net.
local function RPProc_TagUntaggedSets(sets)
    if type(sets) ~= "table" then return end
    local tag = RPProc_LangTag()
    for _, s in pairs(sets) do
        if type(s) == "table" and s.lang == nil then s.lang = tag end
    end
end
RPProc_TagUntaggedSets(RPProcDB.sets)

-- All runtime access goes to the database.
local RPProc_Sets = RPProcDB.sets

---------------------------------------------------------------------
-- 2.9.8 SV RE-SYNC (late injection fix): this client injects the
-- SavedVariables into the global RPProcDB only AFTER the addon
-- files have loaded (proof 2026-11-30: /run saw 120 disk sets, the
-- freshly created editor set was missing). The local references
-- then point to the ORPHANED first table -> UI changes were
-- invisible to the serializer (lost on logout). Fix: on login
-- events, move the upvalues RPProc_Sets/RPProc_Global to the
-- client table (idempotent: if there is nothing to do, it runs
-- through). Then run the cat migration again in case the disk
-- state contains old sets without cat.
---------------------------------------------------------------------
local RPProc_SyncFrame = CreateFrame("Frame")
RPProc_SyncFrame:RegisterEvent("PLAYER_LOGIN")
RPProc_SyncFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
RPProc_SyncFrame:SetScript("OnEvent", function()
    -- 2.9.10: clear the spell ID cache on login/world enter. Failures
    -- (false) were otherwise frozen for the WHOLE session: if the
    -- lookup failed early (spellbook/spell API not ready yet), the
    -- range check for that spell stayed silently disabled all night.
    for k in pairs(RPProc_SpellIDCache) do RPProc_SpellIDCache[k] = nil end
    -- 2.9.16 M0.8: re-detect the client language on EVERY login/world
    -- enter (the Forever loader can change it between sessions). Only
    -- writes uiLangDetected; an explicit dropdown/choice (uiLang) and
    -- Auto mode (nil) are never touched.
    RPProc_DetectUILang()
    if RPProcDB and RPProcDB.sets and RPProcDB.sets ~= RPProc_Sets then
        RPProc_Sets = RPProcDB.sets
        RPProc_Global = RPProcDB.config or RPProc_Global
        for k, v in pairs(RPProc_Seed) do
            local s = RPProc_Sets[k]
            if s and v.cat and s.cat == nil then s.cat = v.cat end
        end
        -- 2.9.13: anglicize legacy cat values on the client table too
        RPProc_MigrateCats(RPProc_Sets)
        RPProc_Debug("SV re-sync: runtime references moved to client table")
    end
    -- 2.9.18: lang-flag migration on the live table (idempotent;
    -- runs after the language re-detection above so the tag matches
    -- the CURRENT session language for yet untagged sets)
    RPProc_TagUntaggedSets(RPProc_Sets)
end)

---------------------------------------------------------------------
-- Core function (called from macros)
---------------------------------------------------------------------

local lastSay = 0

-- SET RESOLUTION WITH CLASS SUFFIX (2.9.4): two classes can share a
-- spell name (e.g. "Krankheit heilen" for priest AND shaman). In the
-- data file the class-specific set is then named
--     ["Spellname#Classname"] = { ... }
-- ("#Priester", "#Schamane" ... like the cat fields; alternatively
-- the English class token "#PRIEST"). Macros call RPProc as always
-- with the BARE spell name. The engine first checks the set of YOUR
-- OWN class and otherwise falls back to the shared set. This way
-- every character speaks in their own voice even though the client
-- spell name is identical.
-- 2.9.13: multi-locale class names. The "#Classname" suffix in a set
-- key is CLIENT-LOCALIZED (a French client writes "#Prêtre"). To
-- resolve the class set on any client we check ALL known names of
-- the player's class, not just the localized name of this client.
local RPProc_CLASS_LOCALE_NAMES = {
    WARRIOR  = { "Krieger", "Warrior", "Guerrier", "Guerrero" },
    PALADIN  = { "Paladin", "Paladín" },
    HUNTER   = { "Jäger", "Hunter", "Chasseur", "Cazador" },
    ROGUE    = { "Schurke", "Rogue", "Voleur", "Pícaro" },
    PRIEST   = { "Priester", "Priest", "Prêtre", "Sacerdote" },
    SHAMAN   = { "Schamane", "Shaman", "Chaman", "Chamán" },
    MAGE     = { "Magier", "Mage", "Mago" },
    WARLOCK  = { "Hexenmeister", "Warlock", "Démoniste", "Brujo" },
    DRUID    = { "Druide", "Druid", "Druide", "Druida" },
}
local function RPProc_ResolveSet(setName)
    local set = RPProc_Sets[setName]
    local locClass, classToken = UnitClass("player")
    -- 1) exact class token ("PRIEST"), 2) localized class name,
    --    3) all other locale names of the class (2.9.13)
    local suffixes = {}
    if classToken then table.insert(suffixes, classToken) end
    if locClass then table.insert(suffixes, locClass) end
    if classToken and RPProc_CLASS_LOCALE_NAMES[classToken] then
        for _, n in ipairs(RPProc_CLASS_LOCALE_NAMES[classToken]) do
            table.insert(suffixes, n)
        end
    end
    for _, suffix in ipairs(suffixes) do
        local classSet = RPProc_Sets[setName .. "#" .. suffix]
        if classSet then
            return classSet
        end
    end
    return set
end

local function RPProc_Impl(setName, chance, forceUnit, channel, language)
    local set = RPProc_ResolveSet(setName)
    if not set then
        RPProc_Debug("Unknown set '" .. tostring(setName) .. "'")
        return
    end
    if not RPProc_Global.enabled then RPProc_Debug("Addon is OFF (/rpp on)"); return end

    -- Determine target: selfCast = always the player, else mouseover/target
    local u
    local targetIsFriend = true -- DualMode (2.9.5): decides the line pool later
    if set.selfCast then
        u = "player"
    elseif forceUnit and UnitExists(forceUnit) then
        u = forceUnit -- explicit target from the macro, e.g. "player"
        targetIsFriend = RPProc_SafeCall(UnitIsFriend, "player", u) and true or false
    else
        u = UnitExists("mouseover") and "mouseover" or "target"
        if not UnitExists(u) then RPProc_Debug("No target (mouseover/target)"); return end
        -- 2.9.10: UnitIsFriend wrapped in SafeCall here too (like the
        -- forceUnit branch), otherwise a Forever edge case throws the
        -- WHOLE proc instead of just this check.
        local friendly = RPProc_SafeCall(UnitIsFriend, "player", u)
        targetIsFriend = friendly and true or false
        if set.mode == "enemy" then
            if friendly then RPProc_Debug("mode=enemy, but target is friendly"); return end
        elseif set.mode == "friend" then
            if UnitIsUnit(u, "player") then
                if set.allowSelf ~= true then
                    RPProc_Debug("Target = player yourself, allowSelf not active -> no proc")
                    return
                end
                u = "player" -- only with allowSelf=true: {name} = your name
            elseif not friendly then
                RPProc_Debug("mode=friend, but target is hostile"); return end
        else
            if UnitIsUnit(u, "player") then RPProc_Debug("Target = player yourself, not allowed without selfCast"); return end
        end
    end

    -- -0.9) excludeAnimals: RP filter, optional per set excludeAnimals = true.
    --     Wild beasts do not act of free will and cannot be accused
    --     "in the name of the Light". Blocks procs when the target is
    --     a beast. Fail-safe: if the creature type is not readable
    --     (secret value etc.), the proc is blocked as well (rather
    --     stay silent than accuse the innocent).
    --     The type string is localized. 2.9.13: multi-locale BEAST
    --     table (DE/EN/FR/ES) instead of the German-only "Wildtier".
    --     Check with: /run print(UnitCreatureType("target"))
    local RPProc_BEAST_TYPES = {
        ["Wildtier"] = true, ["Beast"] = true,
        ["Bête"] = true, ["Bestia"] = true,
    }
    if set.excludeAnimals then
        local ct = RPProc_SafeCall(UnitCreatureType, u)
        local isAnimal = RPProc_SafeCall(function(v) return RPProc_BEAST_TYPES[v] == true end, ct)
        if isAnimal ~= false then
            RPProc_Debug("excludeAnimals: target type '" .. tostring(ct)
                .. "' (nil = not readable) -> no proc")
            return
        end
    end

    -- -1) Pet check: optional per set petRequired = true -> only proc
    --     when a combat pet is active (e.g. "Fass!" on hunter's mark +
    --     petattack), or petForbidden = true -> only proc when NO pet
    --     is active (e.g. summoning lines on Tier rufen).
    if (set.petRequired or set.petForbidden) and UnitExists then
        local hasPet = UnitExists("pet")
        if set.petRequired and not hasPet then
            RPProc_Debug("No combat pet active, petRequired not met")
            return
        end
        if set.petForbidden and hasPet then
            RPProc_Debug("Combat pet active, petForbidden not met")
            return
        end
    end

    -- 0) Skill check: only proc when the spell is usable.
    --    Robust against missing/other spell APIs (SafeCall).
    --    Important: /wirken runs BEFORE /run in the macro, so the
    --    spell may already be cast and on cooldown at check time.
    --    On cooldown means "just used" -> allow the proc. No cooldown
    --    + not usable means a real failure (no mana etc.) -> suppress.
    --    spell = "Other Name" -> override, spell = false -> disable check
    local spell = set.spell
    if spell == nil then spell = setName end
    if spell then
        local usableFn = IsUsableSpell or (C_Spell and C_Spell.IsSpellUsable)
        local cdFn     = GetSpellCooldown or (C_Spell and C_Spell.GetSpellCooldown)
        local rangeFn  = IsSpellInRange or (C_Spell and C_Spell.IsSpellInRange)

        local usable, noMana = RPProc_SafeCall(usableFn, spell)
        if usable == nil then
            RPProc_Debug("Spell '" .. tostring(spell) .. "' not checkable (API missing/error/unknown), check skipped")
        elseif usable == false then
            -- Case A: resource missing (noMana = 1 on rage/mana shortage).
            -- Macro order /wirken -> /run means: we run AFTER the cast,
            -- the rage/energy was very likely just spent on exactly this
            -- cast (rage spells often have NO cooldown, so the old
            -- "just used" test never applies to them).
            -- -> Allow the proc.
            if noMana then
                RPProc_Debug("Spell '" .. tostring(spell) .. "' without resource (just spent) - likely just cast, proc allowed")
            else
            -- Case B: other reason (stance/condition). Query cooldown:
            -- old API returns a number, new (C_Spell) maybe a table with
            -- startTime/duration -> normalize
            local start = RPProc_SafeCall(cdFn, spell)
            if type(start) == "table" then
                start = start.startTime or start.duration or 0
            end
            -- FIX 2.9 secret value fix: some clients (Forever) return
            -- the cooldown as a "secret number value"; ANY direct
            -- comparison then throws "attempt to compare local 'start'
            -- (a secret number value)". The comparison itself must
            -- therefore run in pcall (SafeCall). If it fails, the value
            -- counts as "no CD" -> the fallback path keeps checking.
            local startIsZero = RPProc_SafeCall(function(v) return v == nil or v == 0 end, start)
            if startIsZero == nil then startIsZero = true end
            if startIsZero then
                -- Fallback: some clients (Forever) return NO 2nd value
                -- from IsUsableSpell (noMana always nil) -> case A never
                -- applies. For rage/energy classes (UnitPowerType 1/3),
                -- "not usable" right after /wirken almost always means:
                -- the resource was just spent on the cast -> allow the
                -- proc. Mana classes keep the strict check.
                local powerType = RPProc_SafeCall(UnitPowerType, "player")
                -- FIX 2.9: powerType can also be a secret value ->
                -- wrap the comparison in pcall
                local isRageOrEnergy = RPProc_SafeCall(function(v) return v == 1 or v == 3 end, powerType)
                if isRageOrEnergy then
                    RPProc_Debug("Spell '" .. tostring(spell) .. "' not usable, no cooldown, rage/energy class ("
                        .. tostring(powerType) .. ") - likely just spent, proc allowed"
                        .. " [usable=" .. tostring(usable) .. ", noMana=" .. tostring(noMana) .. "]")
                    -- continue to the proc
                else
                    RPProc_Debug("Spell '" .. tostring(spell) .. "' not usable (condition), no cooldown"
                        .. " [usable=" .. tostring(usable) .. ", noMana=" .. tostring(noMana)
                        .. ", power=" .. tostring(powerType) .. "]")
                    return -- real failure
                end
            end
            -- otherwise: on cooldown = just cast, allow the proc
            end -- case B
        end

        if u ~= "player" then
            local inRange = RPProc_SafeCall(rangeFn, spell, u)
            if inRange == nil then
                -- name not resolvable (Forever client) -> via spell ID
                local sid = RPProc_ResolveSpellID(spell)
                if sid then
                    inRange = RPProc_SafeCall(rangeFn, sid, u)
                end
            end
            -- FIX 2.9: inRange can be a secret value -> compare in pcall
            local outOfRange = RPProc_SafeCall(function(v) return v == 0 or v == false end, inRange)
            if outOfRange then
                RPProc_Debug("Target out of range for '" .. tostring(spell) .. "'"
                    .. " [inRange=" .. tostring(inRange) .. "]")
                return
            end
        end

        local deadOrGhost = RPProc_SafeCall(UnitIsDeadOrGhost, u)
        if not set.allowDead and deadOrGhost then
            RPProc_Debug("Target is dead, allowDead not set")
            return
        end
    end

    -- 1) Global proc chance
    if random(100) > (RPProc_Global.globalChance or 100) then
        RPProc_Debug("Global chance (" .. tostring(RPProc_Global.globalChance) .. "%) missed")
        return
    end

    -- 2) Global cooldown (anti-spam for fast cast chains)
    local cd = RPProc_Global.cooldown or 0
    local now = GetTime()
    if cd > 0 and (now - lastSay) < cd then
        RPProc_Debug("Global cooldown active (" .. string.format("%.1f", cd - (now - lastSay)) .. "s remaining)")
        return
    end

    -- 3) Skill/set chance (macro parameter beats set default)
    local c = chance or set.chance or 15
    if random(100) > c then
        RPProc_Debug("Proc set chance (" .. tostring(c) .. "%) missed")
        return
    end
    RPProc_Debug("PROC! " .. tostring(setName))

    -- 3b) Whisper mode (2.9.9): proc roll and throttle still run
    --     through the skill set as before, but instead of the line a
    --     line from the language-tagged emote pool goes out via the
    --     EMOTE channel (chat window only, no speech bubble). Override
    --     principle: one set, all classes, all situations.
    --     2.9.18: "Emotes#De"/"Emotes#En" per current UI language
    --     (339), fallback "Emotes#En" if the tagged pool is missing.
    if RPProc_Global.whisper then
        local eset = RPProc_Sets["Emotes#" .. RPProc_LangTag()] or RPProc_Sets["Emotes#En"]
        if eset and eset.messages and table.getn(eset.messages) > 0 then
            lastSay = now
            local en = table.getn(eset.messages)
            SendChatMessage(eset.messages[random(en)], "EMOTE")
            return
        end
    end

    -- 4) Pick a line and replace placeholders
    --    DualMode (2.9.5): if a set has a messagesEnemy field, the
    --    engine picks that line pool for hostile targets, and as
    --    before set.messages for friendly ones (or without
    --    messagesEnemy). One spell with one macro can speak
    --    differently depending on the target.
    local pool = set.messages
    if targetIsFriend == false and set.messagesEnemy ~= nil then
        pool = set.messagesEnemy
        RPProc_Debug("DualMode: enemy line pool active")
    end
    local n = pool and table.getn(pool) or 0
    if n == 0 then return end
    -- 2.9.10: set lastSay only AFTER a successful send (below).
    -- It used to sit here: if gsub/SendChatMessage threw an error,
    -- the failure consumed the global cooldown WITHOUT output ->
    -- long fights went silent while proc debug kept running (BFD report).
    local msg = pool[random(n)]
    -- 2.9.10: pool hole check. If a pool has a hole (nil entry, e.g.
    -- after manual edits), random() could hit nil -> gsub(nil) threw
    -- "bad argument #1" (caught, but a failure without output).
    if type(msg) ~= "string" then
        RPProc_Debug("Line pool of '" .. tostring(setName)
            .. "' has a hole/non-string (pool size " .. n .. ") -> no proc")
        return
    end
    msg = gsub(msg, "{name}", UnitName(u) or "")
    msg = gsub(msg, "{ziel}", UnitName(u) or "") -- 2.9.6: readable alias for {name}
    msg = gsub(msg, "{me}", UnitName("player") or "")

    -- 5) Output in the configured channel and chosen language
    --    Priority: macro parameter > set entry > RPProc_Global.language
    local chan = channel or set.channel or "SAY"
    local langIdx = RPProc_LanguageIndex(language or set.language or
        RPProc_Global.language)
    if chan == "WHISPER" and not set.selfCast then
        SendChatMessage(msg, "WHISPER", langIdx, UnitName(u))
    else
        SendChatMessage(msg, chan, langIdx)
    end
    -- 2.9.10: throttle stamp only on successful output, so failed
    -- attempts (caught by pcall) do not consume the throttle.
    lastSay = now
    RPProc_Debug("Sent [" .. tostring(chan) .. "]: " .. msg)
end

-- Public wrapper: catches errors so RPProc never dies SILENTLY again.
-- If a Lua error still happens, the message with the error cause
-- appears in chat instead of nothing at all.
function RPProc(setName, chance, forceUnit, channel, language)
    local ok, err = pcall(RPProc_Impl, setName, chance, forceUnit, channel, language)
    if not ok then
        -- 2.9.10: also report the set name so it is clear WHICH call
        -- failed (field-test diagnosis instead of a blind stack fragment).
        DEFAULT_CHAT_FRAME:AddMessage("RPProc [error] in '" .. tostring(setName)
            .. "': " .. tostring(err))
    end
end

-- Resolve a language NAME ("Zwergisch") to the client's language ID.
-- IMPORTANT (Forever client): language NAMES are not reliably
-- resolvable there (GetLanguageList missing, the old list returns
-- wrong IDs).
-- Recommendation: language = NUMBER (global language ID). Verified/
-- plausible table (retail IDs, 6+7 verified on Forever):
-- 1 Orcish, 2 Darnassian, 3 Taur-ahe, 6 Dwarvish, 7 Common,
-- 10 Thalassian, 13 Gnomish, 14 Zandali, 33 Gutterspeak.
-- Cross-check with /rpp langtest <ID>.
-- Invalid/unknown names return nil = current default language.
function RPProc_LanguageIndex(name)
    if type(name) == "number" then return name end -- language ID directly
    if not name then return nil end
    -- Stage 1 (modern): GetLanguageList() returns {languageID, name} tables
    if GetLanguageList then
        for _, lang in ipairs(GetLanguageList()) do
            if lang.name == name then return lang.languageID end
        end
    end
    -- Stage 2 (classic): personal language list (careful: IDs possibly
    -- incompatible with SendChatMessage, see history)
    if not GetNumLanguages then return nil end
    for i = 1, GetNumLanguages() do
        if GetLanguageByIndex(i) == name then return i end
    end
    if RPProc_Global.debug then
        DEFAULT_CHAT_FRAME:AddMessage("RPProc: language '" .. name ..
            "' not found, using default language")
    end
    return nil
end

---------------------------------------------------------------------
-- Slash commands: /rpp <set> [chance] | control | editor
---------------------------------------------------------------------

SLASH_RPPROC1 = "/rpp"

-- 2.9.7: reseed as a global function so /rpp reseed and the reseed
-- button in the UI share the same logic. Overwrites ALL seed sets
-- in the DB (including your own in-game changes to those sets!);
-- self-created sets remain untouched.
-- Returns: the number of overwritten sets.
function RPProc_Reseed()
    local n = 0
    for k, v in pairs(RPProc_Seed) do
        RPProcDB.sets[k] = RPProc_DeepCopy(v)
        n = n + 1
    end
    return n
end

-- Helper: split the first name (optionally quoted) from the rest
local function RPProc_SplitName(args)
    local setName, rest = string.match(args, '^"([^"]+)"%s*(.*)$')
    if not setName then
        setName, rest = string.match(args, '^(%S+)%s*(.*)$')
    end
    return setName, rest or ""
end

local function RPProc_Msg(text)
    DEFAULT_CHAT_FRAME:AddMessage("RPProc: " .. text)
end

local function RPProc_ShowSet(setName)
    local set = RPProc_ResolveSet(setName)
    if not set then RPProc_Msg("Set '" .. tostring(setName) .. "' not found"); return end
    RPProc_Msg("Set \"" .. setName .. "\": chance " .. tostring(set.chance or 15) ..
        "% | mode " .. tostring(set.mode or "-") ..
        " | selfCast " .. tostring(set.selfCast or false) ..
        " | channel " .. tostring(set.channel or "SAY") ..
        " | language " .. tostring(set.language or "-"))
    RPProc_Msg("  petRequired=" .. tostring(set.petRequired or false) ..
        " petForbidden=" .. tostring(set.petForbidden or false) ..
        " allowDead=" .. tostring(set.allowDead or false) ..
        " allowSelf=" .. tostring(set.allowSelf == true) ..
        " spell=" .. tostring(set.spell ~= nil and set.spell or "(set name)"))
    if not set.messages or table.getn(set.messages) == 0 then
        RPProc_Msg("  (no lines, /rpp addmsg \"" .. setName .. "\" <text>)")
    else
        for i, m in ipairs(set.messages) do
            RPProc_Msg("  " .. i .. ". " .. m)
        end
    end
end

local function RPProc_ParseValue(val)
    if val == "true" then return true end
    if val == "false" then return false end
    if val == "nil" then return nil end
    local num = tonumber(val)
    if num then return num end
    return val
end

local function RPProc_EditHandler(args)
    -- args: <subcommand> <set> ...  already trimmed
    local sub, rest = string.match(args, '^(%S+)%s*(.*)$')
    sub = string.lower(sub or "")
    -- On empty input ("/rpp" without arguments) the pattern returns nil:
    -- early exit BEFORE the gsub, otherwise string.gsub(nil) crashes.
    if sub == "" then return false end
    rest = string.gsub(rest or "", "^%s*(.-)%s*$", "%1")

    if sub == "add" then
        local setName = string.match(rest, '^"([^"]+)"$') or (rest ~= "" and rest or nil)
        if not setName or setName == "" then RPProc_Msg('Usage: /rpp add "SetName"'); return true end
        if RPProc_Sets[setName] then RPProc_Msg("Set already exists: \"" .. setName .. "\""); return true end
        RPProc_Sets[setName] = { chance = 15, messages = {} }
        RPProc_Msg("Set created: \"" .. setName .. "\" (chance 15). Lines: /rpp addmsg \"" .. setName .. "\" <text>")
        return true
    end

    if sub == "del" or sub == "delete" then
        local setName = string.match(rest, '^"([^"]+)"$') or rest
        if not RPProc_Sets[setName] then RPProc_Msg("Set not found: " .. tostring(setName)); return true end
        RPProc_Sets[setName] = nil
        RPProc_Msg("Set deleted: \"" .. setName .. "\" (saved on logout)")
        return true
    end

    if sub == "addmsg" then
        local setName, msg = RPProc_SplitName(rest)
        local set = setName and RPProc_Sets[setName]
        if not set then RPProc_Msg('Usage: /rpp addmsg "SetName" <line text with {ziel}/{name}/{me}>'); return true end
        if msg == "" then RPProc_Msg("Empty line, nothing added"); return true end
        table.insert(set.messages, msg)
        RPProc_Msg("Line added (" .. table.getn(set.messages) .. " total): " .. msg)
        return true
    end

    if sub == "delmsg" then
        local setName, idxStr = RPProc_SplitName(rest)
        local set = setName and RPProc_Sets[setName]
        local idx = tonumber(idxStr)
        if not set or not idx then RPProc_Msg('Usage: /rpp delmsg "SetName" <no.> (numbers via /rpp show)'); return true end
        if idx < 1 or idx > table.getn(set.messages) then
            RPProc_Msg("Number " .. idx .. " does not exist (1 to " .. table.getn(set.messages) .. ")")
            return true
        end
        RPProc_Msg("Line deleted: " .. set.messages[idx])
        table.remove(set.messages, idx)
        return true
    end

    if sub == "chance" then
        local setName, numStr = RPProc_SplitName(rest)
        local set = setName and RPProc_Sets[setName]
        local num = tonumber(numStr)
        if not set or not num then RPProc_Msg('Usage: /rpp chance "SetName" 0-100'); return true end
        set.chance = num
        RPProc_Msg("Chance for \"" .. setName .. "\": " .. num .. "%")
        return true
    end

    if sub == "opt" then
        local setName, kv = RPProc_SplitName(rest)
        local set = setName and RPProc_Sets[setName]
        local key, val = string.match(kv, '^(%S+)=(.*)$')
        if not set or not key then
            RPProc_Msg('Usage: /rpp opt "SetName" key=value | keys: chance mode selfCast channel language petRequired petForbidden allowDead spell')
            return true
        end
        key = string.lower(key)
        local allowed = { chance=true, mode=true, selfcast=true, channel=true,
            language=true, petrequired=true, petforbidden=true, allowdead=true,
            allowself=true, spell=true }
        if not allowed[key] then
            RPProc_Msg("Unknown key: " .. key)
            return true
        end
        -- normalize combined keys (selfcast -> selfCast etc.)
        local fixes = { selfcast="selfCast", petrequired="petRequired",
            petforbidden="petForbidden", allowdead="allowDead", allowself="allowSelf" }
        key = fixes[key] or key
        set[key] = RPProc_ParseValue(val)
        RPProc_Msg(key .. " = " .. tostring(set[key]) .. " for \"" .. setName .. "\"")
        return true
    end

    if sub == "show" then
        -- remove quotes around the set name (like the other commands)
        local setName = string.match(rest, '^"(.+)"$') or rest
        RPProc_ShowSet(setName)
        return true
    end

    if sub == "reseed" then
        -- Maintenance mode until release: the seed in RPProcData.lua is
        -- the source of truth. Logic in RPProc_Reseed() (2.9.7),
        -- UI open? Close + reopen so the view reads the new data
        -- (the reseed button in the UI does that itself).
        local n = RPProc_Reseed()
        RPProc_Msg("Seed re-imported: " .. n .. " sets overwritten. Own sets untouched.")
        return true
    end

    if sub == "ui" or sub == "editor" then
        if RPProcUI_Toggle then
            RPProcUI_Toggle()
        else
            RPProc_Msg("UI not loaded: RPProcUI.lua missing or not listed in the .toc")
        end
        return true
    end

    -- 2.9.17 (Rollback-Stand) Reset command.
    -- /rpp reset sets        -> ALL sets (incl. self-made) replaced by
    --                            the seed from RPProcData.lua;
    --                            config stays untouched.
    -- /rpp reset all confirm -> full factory reset: sets + config back
    --                            to defaults (two-step guard, the literal
    --                            word "confirm" is required).
    if sub == "reset" then
        local what = string.lower(rest or "")
        if what == "" then
            RPProc_Msg("Usage: /rpp reset sets | /rpp reset all confirm")
            RPProc_Msg("sets: ALL sets incl. self-made replaced by the seed (config kept) | all: full factory reset (needs confirm)")
            return true
        end
        if what == "sets" then
            RPProcDB.sets = {}
            local n = RPProc_Reseed()
            RPProc_Msg("Reset sets: " .. n .. " seed sets loaded; config kept")
            return true
        end
        if what == "all confirm" then
            RPProcDB.sets = {}
            RPProcDB.config = {}
            for k, v in pairs(RPProc_Defaults) do RPProcDB.config[k] = v end
            RPProcDB.seeded = true
            local n = RPProc_Reseed()
            RPProc_Msg("Full reset: sets + config back to defaults, "
                .. n .. " seed sets loaded")
            return true
        end
        RPProc_Msg('Destructive - safety guard: "/rpp reset all confirm" (sets: "/rpp reset sets")')
        return true
    end

    -- 2.9.14 M0.7: UI language switch. "/rpp lang" stays reserved
    -- for M1 (message language), hence the separate uilang command.
    if sub == "uilang" then
        local l = string.lower(rest or "")
        if l ~= "de" and l ~= "en" and l ~= "fr" and l ~= "es" and l ~= "auto" then
            RPProc_Msg("Usage: /rpp uilang auto|de|en|fr|es - currently: "
                .. tostring(RPProc_Global.uiLang or ("Auto/" .. tostring(RPProc_Global.uiLangDetected))))
            return true
        end
        if l == "auto" then
            RPProc_Global.uiLang = nil
            RPProc_Msg("UI language: Auto (detected: "
                .. tostring(RPProc_DetectUILang()) .. ") - follows the client language at every login")
        else
            RPProc_Global.uiLang = l
            RPProc_Msg("UI language: " .. l .. " (saved, overrides Auto; editor texts; chat messages stay English until M1)")
        end
        if RPProcUI_Invalidate then RPProcUI_Invalidate() end
        return true
    end

    if sub == "cooldown" then
        local num = tonumber(rest)
        if not num then RPProc_Msg("Usage: /rpp cooldown <seconds> (0 = off), currently " .. tostring(RPProc_Global.cooldown)); return true end
        RPProc_Global.cooldown = num
        RPProc_Msg("Global cooldown: " .. num .. "s")
        return true
    end

    if sub == "globalchance" then
        local num = tonumber(rest)
        if not num then RPProc_Msg("Usage: /rpp globalchance 0-100, currently " .. tostring(RPProc_Global.globalChance)); return true end
        RPProc_Global.globalChance = num
        RPProc_Msg("Global chance: " .. num .. "%")
        return true
    end

    if sub == "langtest" then
        -- Language discovery for the Forever client: language NAMES are
        -- not reliably resolvable there, only numeric IDs count.
        -- This sends a SAY message in the desired ID; the chat shows
        -- the language as a [tag] -> test all IDs in one minute.
        local id = tonumber(rest)
        if not id then
            RPProc_Msg('Usage: /rpp langtest <language ID> (sends a SAY message in that language)')
            return true
        end
        local ok, err = pcall(SendChatMessage, "Language test, ID " .. id .. "!", "SAY", id)
        if ok then
            RPProc_Msg("Language test sent (ID " .. id .. "): watch the chat output, it shows the language tag.")
        else
            RPProc_Msg("Language ID " .. id .. " rejected: " .. tostring(err))
        end
        return true
    end

    if sub == "help" then
        RPProc_Msg("Editor: /rpp ui | reseed | reset sets/all | langtest | add/del/addmsg/delmsg/chance/opt/show + cooldown/globalchance + uilang de/en/fr/es | Test: /rpp <set> [chance] | see file header")
        return true
    end

    return false -- no editor command, standard processing continues
end

local function SlashHandler(args)
    args = string.gsub(args, "^%s*(.-)%s*$", "%1")
    -- trailing number = chance, the rest (with spaces) = set name
    local chanceNum = tonumber(string.match(args, "(%d+)%s*$"))
    local name = string.gsub(args, "%s+%d+%s*$", "")
    if name == "langs" then
        RPProc_Msg("Available languages:")
        if GetNumLanguages then
            for i = 1, GetNumLanguages() do
                DEFAULT_CHAT_FRAME:AddMessage("  " .. GetLanguageByIndex(i))
            end
        end
        RPProc_Msg("Forever: use language IDs as numbers (6 = Dwarvish per research)")
        return
    end
    if name == "on" or name == "off" or name == "toggle" then
        if name == "toggle" then
            RPProc_Global.enabled = not RPProc_Global.enabled
        else
            RPProc_Global.enabled = (name == "on")
        end
        RPProc_Msg((RPProc_Global.enabled and "ON" or "OFF") ..
            " (lines " .. (RPProc_Global.enabled and "proc" or "suppressed") .. ")")
        return
    end
    if name == "whisper" or name == "whisper on" or name == "whisper off" or name == "whisper toggle" then
        if name == "whisper" or name == "whisper toggle" then
            RPProc_Global.whisper = not RPProc_Global.whisper
        else
            RPProc_Global.whisper = (name == "whisper on")
        end
        RPProc_Msg("Whisper mode " .. (RPProc_Global.whisper and "ON" or "OFF") ..
            " (" .. (RPProc_Global.whisper and "murmur emote instead of a line, chat window only" or "lines back to normal in SAY") .. ")")
        return
    end
    if name == "debug" or name == "debug on" or name == "debug off" or name == "debug toggle" then
        if name == "debug" or name == "debug toggle" then
            RPProc_Global.debug = not RPProc_Global.debug
        else
            RPProc_Global.debug = (name == "debug on")
        end
        RPProc_Msg("Debug " .. (RPProc_Global.debug and "ON" or "OFF") ..
            " (diagnostic messages " .. (RPProc_Global.debug and "visible" or "suppressed") .. ")")
        return
    end
    -- Editor commands (add, addmsg, del, delmsg, chance, opt, show,
    -- cooldown, globalchance, help)
    if RPProc_EditHandler(args) then return end
    if name ~= "" and RPProc_Sets[name] then
        RPProc(name, chanceNum)
        return
    end
    RPProc_Msg("Sets (stored in SavedVariables):")
    local keys = {}
    for k in pairs(RPProc_Sets) do table.insert(keys, k) end
    table.sort(keys)
    for _, k in ipairs(keys) do
        local set = RPProc_Sets[k]
        DEFAULT_CHAT_FRAME:AddMessage("  " .. k ..
            " (chance " .. tostring(set.chance or 15) .. "%, " ..
            tostring(set.messages and table.getn(set.messages) or 0) .. " lines" ..
            ", channel " .. (set.channel or "SAY") .. ")")
    end
    RPProc_Msg("Usage: /rpp <set name> [chance] | Editor: /rpp help")
end
SlashCmdList["RPPROC"] = SlashHandler

-- Additional slash command /RPProc("SetName") or /RPProc("SetName", 50):
-- allows the call as a direct macro line WITHOUT /run, in the style
--   /wirken Sturmangriff
--   /RPProc("Sturmangriff")
SLASH_RPPROCDIRECT1 = "/RPProc"
SlashCmdList["RPPROCDIRECT"] = function(args)
    -- normalize input: strip leading RPProc( and trailing )
    args = string.gsub(args, "^%s*RPProc%s*%(", "")
    args = string.gsub(args, "%)%s*$", "")
    -- variants: "Name" [, number]  or  Name [, number]
    local setName, chanceNum = string.match(args, '^%s*"(.-)"%s*,?%s*(%d*)%s*$')
    if not setName then
        setName, chanceNum = string.match(args, '^%s*([^,%s]+)%s*,?%s*(%d*)%s*$')
    end
    if setName and setName ~= "" then
        RPProc(setName, tonumber(chanceNum))
    else
        RPProc_Msg('Usage: /RPProc("SetName") or /run RPProc("SetName")')
    end
end
