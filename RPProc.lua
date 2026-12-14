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
         3.0.0 KATALOG 3.0 "LINE FLAGS" (decisions 371/372): lines may
         be OBJECTS: { text, mode, target, channel, langId, allowDead,
         excludeAnimals }. Proc flow: gate (set flags) -> pool pick ->
         line FILTER (mode vs. friend/enemy, target self/other,
         allowDead, excludeAnimals) -> random pick among the matches.
         Line flags inherit from the set when absent; plain strings
         stay valid (legacy = no flags = inherit everything).
         messagesEnemy is SUBSUMED: migration 3.0 merges those pools
         into messages with mode="enemy", set.mode is migrated away.
      6. KEY GRAMMAR (since 2.10.0, Katalog 2.0, decisions 360-366):
         every set key is "Name@Classname" (no language part; the
         DE skill name is the key). Language lines live as nested
         POOLS: messages = { De = {...}, En = {...} }; pool pick at
         proc time: active UI language -> De -> En -> first
         non-empty pool. Duplicate spell names (Riposte in DE/EN,
         "Krankheit heilen" for priest AND shaman) are simply
         distinct keys. Macros call RPProc with the BARE name; the
         engine resolves the class internally.

    STORAGE (since 2.0):
      - Sets + settings live in the SavedVariables (RPProcDB), which
        WoW writes to WTF/Account/<Account>/SavedVariables/RPProc.lua
        on logout.
      - On the VERY FIRST start the seed sets from RPProcDataAlliance.lua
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
      /rpp opt "Heilen" cooldown=30
      /rpp opt "Heilen" language=6
      /rpp opt "Heilen" allowDead=true
      /rpp opt "Heilen" spell=false             -- disable the skill check
      /rpp show "Heilen"                        -- inspect a set (with numbers)
      /rpp del "Alter Skill"                    -- delete a set
      Options: chance, selfCast, cooldown, language,
                petRequired, petForbidden, allowDead, allowSelf, spell
      3.0.0: mode is a LINE flag now (per line friend/enemy/self/other),
      not a set option anymore.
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
      /rpp songs               -- list the songbook with proc commands
=========================================================================]]--

RPProc_Version = "3.7.2-Catalog3" -- /run print(RPProc_Version) to check
-- Data file: /run print(RPProc_DataVersion) shows the seed version

---------------------------------------------------------------------
-- Persistent database (SavedVariables, see .toc) + defaults
---------------------------------------------------------------------

RPProcDB = RPProcDB or {}

---------------------------------------------------------------------
-- 3.5.0 PER-CHARACTER DATABASE. The Forever client stores
-- SavedVariables ACCOUNT-WIDE (one RPProcDB for ALL characters,
-- Kanon 412), so "per character" data has to be emulated: the real
-- storage lives in RPProcDB.chars[<CharName>-<Realm>], and the
-- top-level RPProcDB.sets/config/seeded are only RUNTIME ALIASES of
-- the current character's tables (same references - every edit goes
-- straight into the character's store). On PLAYER_LOGOUT the
-- aliases are stripped so the SV file keeps each character's data
-- exactly once under chars[...].
-- MIGRATION (3.4.0 and earlier): legacy top-level data is DROPPED -
-- as of the 2026-12-12 horde reseed it contained nothing that is
-- not in the base files. Every character starts with a fresh seed
-- from its own base on first login after the update.
---------------------------------------------------------------------
RPProcDB.chars = RPProcDB.chars or {}
-- forward declarations: defined later in this file, needed inside
-- RPProc_RebindCharDB (defined here because the sync handler needs
-- it early - but it calls seed helpers from further below)
local RPProc_Defaults, RPProc_DeepCopy, RPProc_ActiveSeed
local RPProc_CharKey, RPProc_CharDB
-- 3.5.1: rebind moved into a function - the Forever client does NOT
-- re-execute addon files on character switch (the account-wide SV is
-- re-loaded into the SAME Lua environment), so key + bucket MUST be
-- recomputed on PLAYER_LOGIN/PLAYER_ENTERING_WORLD too. Defined later
-- in the file (after DeepCopy/ActiveSeed), called from the sync
-- handler and defensively from the UI. Global alias: RPProc_Rebind.
local function RPProc_RebindCharDB()
    -- 3.5.2: on char switch the client REPLACES the RPProcDB global
    -- with the freshly loaded SV table - which can be empty/legacy
    -- (observed: RPProcDB = {} on disk) and the files do NOT re-run,
    -- so the line-137 chars bootstrap never happens. Self-heal here.
    if type(RPProcDB) ~= "table" then RPProcDB = {} end
    if RPProcDB.chars == nil then RPProcDB.chars = {} end
    local key = (UnitName("player") or "unknown") .. "-"
        .. (GetRealmName() or "unknown")
    local cd = RPProcDB.chars[key]
    if not cd then
        cd = {}
        RPProcDB.chars[key] = cd
    end
    RPProc_CharKey = key
    RPProc_CharDB = cd
    -- 3.6.0: base is AUTO-DETECTED from this character's faction on
    -- EVERY rebind (Kanon 415) - no manual override anymore. Fallback
    -- alliance if the API is missing/empty (e.g. chargen screen).
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    cd.base = (faction == "Horde") and "horde" or "alliance"
    -- bind this character's data to the top-level runtime aliases
    RPProcDB.sets   = cd.sets   or {}
    RPProcDB.config = cd.config or {}
    RPProcDB.seeded = cd.seeded
    RPProcDB.base   = nil -- per character: lives in cd.base only
    cd.sets   = RPProcDB.sets
    cd.config = RPProcDB.config
    -- config defaults for fresh buckets
    for k, v in pairs(RPProc_Defaults) do
        if RPProcDB.config[k] == nil then RPProcDB.config[k] = v end
    end
    -- first login of this character (char-switch case): fresh seed
    -- from this character's base. Idempotent: skips existing sets.
    if not RPProcDB.seeded then
        for k, v in pairs(RPProc_ActiveSeed()) do
            if RPProcDB.sets[k] == nil then
                RPProcDB.sets[k] = RPProc_DeepCopy(v)
            end
        end
        RPProcDB.seeded = true
    end
end
RPProc_Rebind = RPProc_RebindCharDB -- global alias for the UI (defensive)
-- initial file-scope binding (light: no seeding here - the seed block
-- below and the sync handler own that). Runs on file execution only;
-- the sync handler re-runs RPProc_RebindCharDB() for the char-switch
-- case where files do NOT re-execute.
do
    local key = (UnitName("player") or "unknown") .. "-"
        .. (GetRealmName() or "unknown")
    local cd = RPProcDB.chars[key]
    if not cd then
        cd = {}
        RPProcDB.chars[key] = cd
    end
    RPProc_CharKey = key
    RPProc_CharDB = cd
    local faction = UnitFactionGroup and UnitFactionGroup("player") or nil
    cd.base = (faction == "Horde") and "horde" or "alliance" -- 3.6.0 auto
    RPProcDB.sets   = cd.sets   or {}
    RPProcDB.config = cd.config or {}
    RPProcDB.seeded = cd.seeded
    RPProcDB.base   = nil
    cd.sets   = RPProcDB.sets
    cd.config = RPProcDB.config
end

-- 3.6.0 base helpers (global for the UI): the base is AUTO-DETECTED
-- from the character's faction on every rebind (Kanon 415) - there
-- is no manual override anymore, so only the getter remains.
function RPProc_GetBase()
    if RPProc_CharDB.base == "horde" then return "horde" end
    return "alliance"
end

-- strip the runtime aliases on logout: the client writes the SV
-- right after PLAYER_LOGOUT, so each character's data survives in
-- RPProcDB.chars[...] without being duplicated at the top level.
local RPProc_LogoutFrame = CreateFrame("Frame")
RPProc_LogoutFrame:RegisterEvent("PLAYER_LOGOUT")
RPProc_LogoutFrame:SetScript("OnEvent", function()
    if type(RPProcDB) ~= "table" then RPProcDB = {} end -- 3.5.2: defensive
    if RPProc_CharDB then
        RPProc_CharDB.sets   = RPProcDB.sets
        RPProc_CharDB.config = RPProcDB.config
        RPProc_CharDB.seeded = RPProcDB.seeded
    end
    RPProcDB.sets   = nil
    RPProcDB.config = nil
    RPProcDB.seeded = nil
    RPProcDB.base   = nil
end)
RPProcDB.sets   = RPProcDB.sets   or {}
RPProcDB.config = RPProcDB.config or {}

RPProc_Defaults = {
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

-- 2.10.0 Katalog 2.0: language TAG ("De"/"En"/"Fr"/"Es"). Same
-- fallback chain as RPProc_T (explicit uiLang -> detected -> en).
-- Selects the language POOL of a set at proc time (active tag
-- first, then De, then En); the UI filter and NewSet use it too.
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

RPProc_DeepCopy = function(src)
    if type(src) ~= "table" then return src end
    local t = {}
    for k, v in pairs(src) do t[k] = RPProc_DeepCopy(v) end
    return t
end

-- SEED SETS (own file since 2.8, global table RPProc_SeedData).
-- The .toc loads the base files BEFORE this file. 3.4.0 BASE FILES:
-- there are TWO seeds now - Alliance (RPProcDataAlliance.lua,
-- table RPProc_SeedData) and Horde (RPProcDataHorde.lua, table
-- RPProc_SeedDataHorde). The ACTIVE one is chosen per character
-- via RPProc_GetBase() (per character, "horde" or "alliance",
-- toggleable with /rpp base horde|alliance (and the UI button).
-- Affects seeding of NEW characters and /rpp reseed + /rpp reset.
RPProc_ActiveSeed = function()
    if RPProc_GetBase() == "horde" and RPProc_SeedDataHorde then
        return RPProc_SeedDataHorde
    end
    return RPProc_SeedData or {}
end
if RPProc_SeedData == nil and RPProc_SeedDataHorde == nil then
    RPProc_Debug("base files not loaded: seed empty! (check .toc order)")
end

-- First start: copy the ACTIVE seed into the database. After that
-- (RPProcDB.seeded) the files have no effect on the content.
if not RPProcDB.seeded then
    for k, v in pairs(RPProc_ActiveSeed()) do
        RPProcDB.sets[k] = RPProc_DeepCopy(v)
    end
    RPProcDB.seeded = true
end

-- Migration: sets without cat get the category from the seed line-up
-- (backfill only, never overwrite: in-game changed categories stay)
for k, v in pairs(RPProc_ActiveSeed()) do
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

-- 2.10.0 KATALOG 2.0 MIGRATION (decisions 360-366, replaces the
-- 2.9.19 key-grammar migration): live-DB keys
-- "Name@Classname#Language" become "Name@Classname"; flat line
-- pools (messages = {"line", ...}) are wrapped into language
-- pools (messages = { De = {...}, En = {...} }). When the renamed
-- target key already exists (the DE twin), the source pools are
-- MERGED in instead of dropping the set; otherwise the set keeps
-- its own key (an old #En twin then stays as an En-pool-only
-- set - no mapping table in the engine; run /rpp reseed to get
-- the fully merged catalog). Idempotent: keys without "#" and
-- already wrapped pools are never touched again.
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
local RPProc_MIG_LANGS = { De = true, En = true, Fr = true, Es = true }
local RPProc_MIG_CLASSES = {}
for token, names in pairs(RPProc_CLASS_LOCALE_NAMES) do
    local cat = string.upper(string.sub(token, 1, 1)) .. string.lower(string.sub(token, 2))
    RPProc_MIG_CLASSES[token] = cat
    RPProc_MIG_CLASSES[cat] = cat
    for _, n in ipairs(names) do RPProc_MIG_CLASSES[n] = cat end
end
local function RPProc_MigrateKeys(sets)
    if type(sets) ~= "table" then return end
    local renames = {}
    for k, s in pairs(sets) do
        if type(s) == "table" then
            local lang = string.match(k, "#([^#]+)$")
            if lang and not RPProc_MIG_LANGS[lang] then lang = nil end
            -- wrap flat pools; the language comes from the old key
            -- suffix (if any), else the current UI tag
            for _, fld in ipairs({ "messages", "messagesEnemy" }) do
                local t = s[fld]
                if type(t) == "table" and type(t[1]) == "string" then
                    s[fld] = { [lang or RPProc_LangTag()] = t }
                end
            end
            if lang then
                renames[#renames + 1] = { k, string.gsub(k, "#([^#]+)$", "") }
            end
        end
    end
    for _, r in ipairs(renames) do
        if sets[r[2]] == nil then
            sets[r[2]] = sets[r[1]]
        else
            -- target already exists (DE twin): merge the pools in
            local dst, src = sets[r[2]], sets[r[1]]
            for _, fld in ipairs({ "messages", "messagesEnemy" }) do
                local sp = src[fld]
                if type(sp) == "table" then
                    if type(dst[fld]) ~= "table" then dst[fld] = {} end
                    for l, pool in pairs(sp) do
                        if type(pool) == "table" and dst[fld][l] == nil then
                            dst[fld][l] = pool
                        end
                    end
                end
            end
        end
        sets[r[1]] = nil
    end
end

-- 3.0.0 KATALOG 3.0 MIGRATION (decisions 371/372, design doc
-- katalog-3.0-design.md). Idempotent, runs AFTER RPProc_MigrateKeys
-- at every login/reseed:
--   1) messagesEnemy pools merge into messages: every enemy line is
--      appended to the matching language pool with mode="enemy".
--      Then messagesEnemy is deleted (field is dead in 3.0.0).
--   2) set.mode ("friend"/"enemy") becomes a per-line mode flag
--      (lines without their own mode inherit the set's mode), then
--      set.mode is deleted. Plain strings stay plain unless they
--      need a mode flag (then they wrap into { text=..., mode=... }).
local function RPProc_MigrateFlags(sets)
    if type(sets) ~= "table" then return end
    for _, s in pairs(sets) do
        if type(s) == "table" then
            -- 1) enemy pool merge
            local me = s.messagesEnemy
            if type(me) == "table" then
                if type(s.messages) ~= "table" then s.messages = {} end
                for l, epool in pairs(me) do
                    if type(epool) == "table" then
                        if type(s.messages[l]) ~= "table" then s.messages[l] = {} end
                        for i = 1, table.getn(epool) do
                            local e = epool[i]
                            if type(e) == "string" then
                                table.insert(s.messages[l], { text = e, mode = "enemy" })
                            elseif type(e) == "table" and type(e.text) == "string" then
                                if e.mode == nil then e.mode = "enemy" end
                                table.insert(s.messages[l], e)
                            end
                        end
                    end
                end
                s.messagesEnemy = nil
            end
            -- 2) set.mode -> line mode
            local sm = s.mode
            if sm == "friend" or sm == "enemy" then
                local mp = s.messages
                if type(mp) == "table" then
                    for l, pool in pairs(mp) do
                        if type(pool) == "table" then
                            if type(pool[1]) == "string" then
                                -- flat pool: wrap it to attach the flag
                                local wrapped = {}
                                for i = 1, table.getn(pool) do
                                    wrapped[i] = { text = pool[i], mode = sm }
                                end
                                mp[l] = wrapped
                            else
                                for i = 1, table.getn(pool) do
                                    local e = pool[i]
                                    if type(e) == "string" then
                                        pool[i] = { text = e, mode = sm }
                                    elseif type(e) == "table" and e.mode == nil then
                                        e.mode = sm
                                    end
                                end
                            end
                        end
                    end
                end
                s.mode = nil
            end
        end
    end
end
RPProc_MigrateKeys(RPProcDB.sets)
RPProc_MigrateFlags(RPProcDB.sets)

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
    -- 3.5.1: REBIND FIRST. On character switch this client re-loads
    -- the account-wide SV but does NOT re-execute the addon files:
    -- the top-level aliases were stripped at logout (nil) and the
    -- file-scope RPProc_CharDB still points at the PREVIOUS char.
    -- Without this, everything fell back to English (LangTag read a
    -- nil config) and reset/reseed crashed on pairs(nil).
    RPProc_RebindCharDB()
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
        for k, v in pairs(RPProc_ActiveSeed()) do
            local s = RPProc_Sets[k]
            if s and v.cat and s.cat == nil then s.cat = v.cat end
        end
        -- 2.9.13: anglicize legacy cat values on the client table too
        RPProc_MigrateCats(RPProc_Sets)
        RPProc_Debug("SV re-sync: runtime references moved to client table")
    end
    -- 2.10.0: Katalog-2.0 migration on the live table (idempotent;
    -- runs after the language re-detection above so flat pools wrap
    -- under the CURRENT session language tag)
    RPProc_MigrateKeys(RPProc_Sets)
    RPProc_MigrateFlags(RPProc_Sets)
end)

---------------------------------------------------------------------
-- Core function (called from macros)
---------------------------------------------------------------------

local lastSay = 0
-- 3.1.0: per-set proc cooldown timestamps (in-memory only, GetTime()).
local lastProc = {}
-- 3.3.3 BARD: the SONGBOOK = ALL sets with cat = "Song". A session
-- starts with a random song (lazy, on the first RPProcSong() call);
-- when a song is THROUGH, the next proc picks a random NEW one
-- (avoiding the just-finished song if there is more than one).
-- Line pointer per current song, in-memory: no persistence.
local songLine = 0
local currentSong = nil -- set key of the active song

local function RPProc_Songbook()
    local list = {}
    for k, s in pairs(RPProcDB.sets) do
        if s.cat == "Song" then table.insert(list, k) end
    end
    return list
end

local function RPProc_PickSong()
    local list = RPProc_Songbook()
    local n = table.getn(list)
    if n == 0 then return nil end
    if currentSong and n > 1 then
        local i
        repeat i = random(n) until list[i] ~= currentSong
        return list[i]
    end
    return list[random(n)]
end

---------------------------------------------------------------------
-- 2.10.0 KEY RESOLUTION (Katalog 2.0): set keys are
-- "Name@Classname" - no language part, the DE name IS the key.
-- Macros, /rpp and proc triggers always call the BARE skill name;
-- this cascade finds the right key:
--   1. exact key (full key or a naked user set)
--   2. player-class variants: Name@Class
--   3. class-less General fallback (user sets live there)
-- The language no longer takes part in the key: lines live as
-- pools INSIDE the set and are picked at proc time (De -> En
-- fallback). Class candidates: the English cat token ("Priest"),
-- the localized class name and all locale names (2.9.13
-- multi-locale heritage). Sets of OTHER classes are never
-- resolved; the player's own class wins (checked first).
---------------------------------------------------------------------
function RPProc_ResolveKey(setName)
    if setName == nil then return nil end
    if RPProc_Sets[setName] then return setName end
    local classCand = {}
    local locClass, classToken = UnitClass("player")
    if classToken then
        table.insert(classCand,
            string.upper(string.sub(classToken, 1, 1)) .. string.lower(string.sub(classToken, 2)))
    end
    if locClass then table.insert(classCand, locClass) end
    if classToken and RPProc_CLASS_LOCALE_NAMES[classToken] then
        for _, n in ipairs(RPProc_CLASS_LOCALE_NAMES[classToken]) do
            table.insert(classCand, n)
        end
    end
    table.insert(classCand, "General")
    for _, cls in ipairs(classCand) do
        local k = setName .. "@" .. cls
        if RPProc_Sets[k] then return k end
    end
    return nil
end

function RPProc_ResolveSet(setName)
    local k = RPProc_ResolveKey(setName)
    if k then return RPProc_Sets[k] end
    return nil
end

---------------------------------------------------------------------
-- 2.10.0 Katalog 2.0 POOL PICKING (decisions 360-366). Line pools
-- are nested by language: set.messages = { De = {...}, En = {...} }.
-- RPProc_PickPool returns the array to roll from:
--   1. legacy flat pool (messages = {"line"}) - returned as is
--   2. pool of the active UI language tag (if non-empty)
--   3. De pool, then En pool
--   4. first non-empty pool of any other language
--   5. nil (set has no lines at all -> no proc, callers must check)
-- RPProc_LineCount is the matching line count for status output.
---------------------------------------------------------------------
function RPProc_PickPool(set, field)
    local t = set and set[field]
    if type(t) ~= "table" then return nil end
    if type(t[1]) == "string" then return t end -- legacy flat pool
    local tag = RPProc_LangTag()
    if type(t[tag]) == "table" and table.getn(t[tag]) > 0 then return t[tag] end
    if type(t.De) == "table" and table.getn(t.De) > 0 then return t.De end
    if type(t.En) == "table" and table.getn(t.En) > 0 then return t.En end
    for _, p in pairs(t) do
        if type(p) == "table" and table.getn(p) > 0 then return p end
    end
    return nil
end

function RPProc_LineCount(set)
    local p = RPProc_PickPool(set, "messages")
    return p and table.getn(p) or 0
end

---------------------------------------------------------------------
-- 3.0.0 KATALOG 3.0 LINE FLAGS (decisions 371/372, design doc
-- katalog-3.0-design.md). Lines may be plain strings (legacy, all
-- flags inherited) or objects: { text, mode, target, channel,
-- langId, allowDead, excludeAnimals }. Missing line flags inherit
-- the SET value, then the engine default.
-- RPProc_LineOf(entry)      -> text or nil (holes/non-strings drop out)
-- RPProc_LineMatches(e,ctx) -> situational filter
-- RPProc_FilterLines(p,ctx) -> all matching entries (keeps objects,
--                              the caller reads text/channel/langId)
-- RPProc_PickLine(p,ctx)   -> one random matching entry or nil
---------------------------------------------------------------------
function RPProc_LineOf(entry)
    if type(entry) == "string" then return entry end
    if type(entry) == "table" and type(entry.text) == "string" then
        return entry.text
    end
    return nil
end

function RPProc_LineMatches(entry, ctx, set)
    local isObj = type(entry) == "table"
    -- mode: nil = friend AND enemy (old "Standard" semantics)
    local m = isObj and entry.mode or nil
    if m == "friend" and ctx.isEnemy then return false end
    if m == "enemy" and not ctx.isEnemy then return false end
    -- target: nil = any target, "self"/"other" filter on the proc unit
    local t = isObj and entry.target or nil
    if t == "self" and not ctx.isSelf then return false end
    if t == "other" and ctx.isSelf then return false end
    -- allowDead: inherit set value (line flag wins)
    local ad = isObj and entry.allowDead or nil
    if ad == nil then ad = set and set.allowDead end
    if ctx.isDead and ad ~= true then return false end
    -- excludeAnimals: inherit set value; fail-safe like the old gate
    -- (creature type not readable = treated as animal = line drops)
    local ea = isObj and entry.excludeAnimals or nil
    if ea == nil then ea = set and set.excludeAnimals end
    if ea == true and ctx.isAnimal ~= false then return false end
    return true
end

function RPProc_FilterLines(pool, ctx, set)
    local out = {}
    if type(pool) ~= "table" then return out end
    for i = 1, table.getn(pool) do
        local e = pool[i]
        if RPProc_LineOf(e) and RPProc_LineMatches(e, ctx, set) then
            table.insert(out, e)
        end
    end
    return out
end

function RPProc_PickLine(pool, ctx, set)
    local lines = RPProc_FilterLines(pool, ctx, set)
    local n = table.getn(lines)
    if n == 0 then return nil end
    return lines[random(n)]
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
    local targetIsFriend = true -- 3.0.0: feeds the line filter ctx
    if set.selfCast then
        u = "player"
    elseif forceUnit and UnitExists(forceUnit) then
        u = forceUnit -- explicit target from the macro, e.g. "player"
        targetIsFriend = RPProc_SafeCall(UnitIsFriend, "player", u) and true or false
    elseif set.preferTarget and UnitExists("target")
        and RPProc_SafeCall(UnitIsFriend, "player", "target") then
        -- 3.1.2: preferTarget = FRIENDLY target-first (heal sets: the
        -- tank in MY target wins over whoever the mouse rests on - but
        -- an ENEMY target (mob targeted, shield cast via mouseover)
        -- falls through to the mouseover instead).
        u = "target"
        targetIsFriend = true
    else
        u = UnitExists("mouseover") and "mouseover" or "target"
        if not UnitExists(u) then RPProc_Debug("No target (mouseover/target)"); return end
        -- 2.9.10: UnitIsFriend wrapped in SafeCall here too (like the
        -- forceUnit branch), otherwise a Forever edge case throws the
        -- WHOLE proc instead of just this check.
        local friendly = RPProc_SafeCall(UnitIsFriend, "player", u)
        targetIsFriend = friendly and true or false
    end
    -- 3.0.0 Katalog 3.0: set.mode gate REMOVED (mode is a LINE flag
    -- now, migration 3.0 converts old set.mode into line flags).
    -- Self-target stays gated: only selfCast (u = "player" above),
    -- allowSelf or an EXPLICIT forceUnit (macro override "player",
    -- like the old code which never gated the forceUnit branch)
    -- lets a proc address yourself.
    local forced = forceUnit and UnitExists(forceUnit) and true or false
    if not set.selfCast and not forced
        and UnitIsUnit(u, "player") and set.allowSelf ~= true then
        RPProc_Debug("Target = player yourself, allowSelf not active -> no proc")
        return
    end
    -- Line filter context (3.0.0). isDead is SafeCall'ed like the old
    -- gate; nil counts as "not dead". isAnimal is filled below (-0.9).
    local ctx = {
        isEnemy  = (targetIsFriend == false),
        isSelf   = UnitIsUnit(u, "player") and true or false,
        isDead   = RPProc_SafeCall(UnitIsDeadOrGhost, u) and true or false,
    }

    -- -0.9) excludeAnimals: RP filter, per set excludeAnimals = true OR
    --     per line excludeAnimals = true (3.0.0). Wild beasts do not
    --     act of free will and cannot be accused "in the name of the
    --     Light". Fail-safe: if the creature type is not readable
    --     (secret value etc.), animal-flagged lines drop out as well
    --     (rather stay silent than accuse the innocent).
    --     The type string is localized. 2.9.13: multi-locale BEAST
    --     table (DE/EN/FR/ES) instead of the German-only "Wildtier".
    --     Check with: /run print(UnitCreatureType("target"))
    local RPProc_BEAST_TYPES = {
        ["Wildtier"] = true, ["Beast"] = true,
        ["Bête"] = true, ["Bestia"] = true,
    }
    -- 3.0.0: no early return anymore - the gate moved into the line
    -- filter (RPProc_LineMatches). We only compute the fact here.
    local ct = RPProc_SafeCall(UnitCreatureType, u)
    -- 3.7.2: secret/protected values (Forever client) cannot be used
    -- as table keys. The old SafeCall logged an "API error" debug
    -- line for EVERY proc (Bregar report) - a silent pcall keeps the
    -- fail-safe semantic (animal lines drop out) without the spam.
    local okAnimal, anAnimal = pcall(
        function(v) return RPProc_BEAST_TYPES[v] == true end, ct)
    ctx.isAnimal = (okAnimal and anAnimal) or false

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

        -- 3.0.0: the dead-target gate moved into the line filter
        -- (ctx.isDead + allowDead per line/set, see RPProc_LineMatches).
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

    -- 2b) 3.1.0: PER-SET cooldown (set.cooldown seconds, 0 = off).
    --     Sits BEFORE the chance roll: a set on cooldown does not
    --     consume the proc chance and produces no debug spam.
    local scd = tonumber(set.cooldown) or 0
    if scd > 0 then
        local last = lastProc[setName] or 0
        if (now - last) < scd then
            RPProc_Debug("Set cooldown active ('" .. tostring(setName) .. "', "
                .. string.format("%.1f", scd - (now - last)) .. "s remaining)")
            return
        end
    end

    -- 3) Skill/set chance (macro parameter beats set default)
    local c = chance or set.chance or 15
    if random(100) > c then
        RPProc_Debug("Proc set chance (" .. tostring(c) .. "%) missed")
        return
    end
    RPProc_Debug("PROC! " .. tostring(setName))
    lastProc[setName] = now -- 3.1.0: stamp per-set cooldown at proc time

    -- 3b) Whisper mode (2.9.9): proc roll and throttle still run
    --     through the skill set as before, but instead of the line a
    --     line from the emote pool goes out via the EMOTE channel
    --     (chat window only, no speech bubble). Override principle:
    --     one set, all classes, all situations.
    --     2.10.0: "Whisper Emotes@General"; pool via RPProc_PickPool
    --     (active tag -> De -> En, Katalog 2.0). 3.0.0: pick through
    --     the line filter as well (flagged emotes respect the ctx,
    --     plain strings match every situation).
    if RPProc_Global.whisper then
        local eset = RPProc_ResolveSet("Whisper Emotes")
        local wp = eset and RPProc_PickPool(eset, "messages") or nil
        local we = eset and RPProc_PickLine(wp, ctx, eset) or nil
        local wmsg = we and RPProc_LineOf(we) or nil
        if wmsg then
            -- 3.7.2: stamp only AFTER a successful send (same rule as
            -- the normal output below - a failed EMOTE must not
            -- consume the global cooldown)
            SendChatMessage(wmsg, "EMOTE")
            lastSay = now
            return
        end
    end

    -- 4) Pick a line and replace placeholders
    --    3.0.0 KATALOG 3.0: DualMode is subsumed. ONE pool per set
    --    (messages, language-nested); the line filter decides which
    --    lines fit the situation (friend/enemy, self/other, dead,
    --    animal). Migration 3.0 moved messagesEnemy lines into
    --    messages with mode="enemy". Empty filtered pool -> silent.
    local pool = RPProc_PickPool(set, "messages")
    local entry = pool and RPProc_PickLine(pool, ctx, set) or nil
    local msg = entry and RPProc_LineOf(entry) or nil
    if not msg then
        RPProc_Debug("No matching line for '" .. tostring(setName)
            .. "' (pool size " .. (pool and table.getn(pool) or 0)
            .. ", filter: enemy=" .. tostring(ctx.isEnemy)
            .. " self=" .. tostring(ctx.isSelf)
            .. " dead=" .. tostring(ctx.isDead)
            .. " animal=" .. tostring(ctx.isAnimal) .. ") -> no proc")
        return
    end
    -- 2.9.10: set lastSay only AFTER a successful send (below).
    -- It used to sit here: if gsub/SendChatMessage threw an error,
    -- the failure consumed the global cooldown WITHOUT output ->
    -- long fights went silent while proc debug kept running (BFD report).
    -- 3.6.1: placeholder replacement made bulletproof: repl strings
    -- are pre-validated (type-checked) and gsub is called explicitly
    -- via string.gsub, so no compat-layer quirk of the global gsub
    -- can report a nil argument #3 anymore (IMG_2670 error report).
    -- 3.7.2: the Forever client can return SECRET/protected values
    -- from UnitName: type() reports "string", but gsub REJECTS them
    -- as a replacement (Bregar report: "bad argument #3 to 'gsub'",
    -- every affected proc died AFTER a successful chance roll ->
    -- the proc drought). pcall-wrapped gsub; a rejected replacement
    -- falls back to the empty string so the line is still sent.
    local function safeGsub(s, pat, repl)
        local ok, res = pcall(string.gsub, s, pat, repl)
        if ok then return res end
        ok, res = pcall(string.gsub, s, pat, "")
        if ok then return res end
        return s
    end
    local replT = UnitName(u)
    if type(replT) ~= "string" then replT = "" end
    local replM = UnitName("player")
    if type(replM) ~= "string" then replM = "" end
    msg = safeGsub(msg, "{name}", replT)
    msg = safeGsub(msg, "{ziel}", replT) -- 2.9.6: readable alias for {name}
    msg = safeGsub(msg, "{me}", replM)

    -- 5) Output in the configured channel and chosen language
    --    Priority: macro parameter > LINE flag > SET default (3.7.0:
    --    set.channel is BACK as a fallback - the Verstohlenheit@Rogue
    --    seed sets carried a set.channel that was dead since 3.1.0)
    --    > SAY. Line channel/langId only exist on object lines.
    local echan, elang
    if type(entry) == "table" then
        echan = entry.channel
        elang = entry.langId
    end
    local chan = channel or echan or set.channel or "SAY" -- 3.7.0: set fallback
    local langIdx = RPProc_LanguageIndex(language or elang or set.language or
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

---------------------------------------------------------------------
-- BARD (3.3.1): PARALLEL workflow, completely independent of the
-- normal set machinery. /run RPProcSong() in a macro advances the
-- ONE song from the SONGBOOK (all sets with cat = "Song"); a random
-- one is loaded per session, a finished song hands over randomly.
-- and says the NEXT line in SAY. No set, no chance roll, no
-- per-set cooldown - the MACRO decides when a verse is sung. Only
-- the GLOBAL anti-spam cooldown (RPProc_Global.cooldown) applies.
--   RPProcSong()              -> next verse, SAY
--   RPProcSong("target")      -> force the unit for {ziel}/{name}
--   RPProcSong(nil, "YELL")   -> force the channel
--   3.7.1: RPProcSong(nil, nil, "Name") -> force/switch the session
--   song ("Name" or "Name@Song"; listed via /rpp songs)
-- Target: forceUnit > mouseover > target (like 3.1.2). A verse is
-- always sung - {ziel}/{name} fall back to the player if no unit
-- exists. Session start = verse 1 (in-memory pointer, no persistence).
---------------------------------------------------------------------
local function RPProcSong_Impl(forceUnit, channel, songName)
    if not RPProc_Global.enabled then RPProc_Debug("Addon is OFF (/rpp on)"); return end
    -- global anti-spam cooldown only (no chance roll, no set cd)
    local cd = RPProc_Global.cooldown or 0
    local now = GetTime()
    if cd > 0 and (now - lastSay) < cd then
        RPProc_Debug("BARD: global cooldown active ("
            .. string.format("%.1f", cd - (now - lastSay)) .. "s remaining)")
        return
    end
    -- 3.7.1: explicit song request -> force/switch the session song
    if songName and songName ~= "" then
        local key = songName
        if not RPProcDB.sets[key] then key = songName .. "@Song" end
        local s = RPProcDB.sets[key]
        if not s or s.cat ~= "Song" then
            DEFAULT_CHAT_FRAME:AddMessage("RPProcSong [error]: no song '"
                .. tostring(songName) .. "' (see /rpp songs)")
            return
        end
        currentSong = key
        songLine = 0
        RPProc_Debug("BARD: session forced to song '" .. key .. "'")
    end
    -- 3.3.3: session start = random song from the songbook (cat "Song")
    if not currentSong then
        currentSong = RPProc_PickSong()
        songLine = 0
        RPProc_Debug("BARD: session starts with song '" .. tostring(currentSong) .. "'")
    end
    local set = RPProc_ResolveSet(currentSong)
    if not set then
        RPProc_Debug("BARD: song set '" .. tostring(currentSong) .. "' not found")
        currentSong = nil
        return
    end
    local u
    if forceUnit and UnitExists(forceUnit) then
        u = forceUnit
    elseif UnitExists("mouseover") then
        u = "mouseover"
    elseif UnitExists("target") then
        u = "target"
    end
    local pool = RPProc_PickPool(set, "messages")
    local sn = pool and table.getn(pool) or 0
    if sn == 0 then
        -- empty song -> random new one and bail (no infinite loop)
        RPProc_Debug("BARD: song '" .. tostring(currentSong) .. "' is empty")
        currentSong = RPProc_PickSong()
        songLine = 0
        return
    end
    songLine = songLine + 1
    if songLine > sn then
        -- 3.3.3: song is THROUGH -> random NEW song, start at verse 1
        local finished = currentSong
        currentSong = RPProc_PickSong()
        songLine = 1
        RPProc_Debug("BARD: song '" .. tostring(finished) .. "' finished -> next: '"
            .. tostring(currentSong) .. "'")
        set = RPProc_ResolveSet(currentSong)
        if not set then currentSong = nil; return end
        pool = RPProc_PickPool(set, "messages")
        sn = pool and table.getn(pool) or 0
        if sn == 0 then currentSong = RPProc_PickSong(); songLine = 0; return end
    end
    local msg = RPProc_LineOf(pool[songLine])
    if not msg then RPProc_Debug("BARD: empty verse at " .. songLine); return end
    local replT2 = (u and UnitName(u)) or UnitName("player")
    if type(replT2) ~= "string" then replT2 = "" end -- 3.6.1: bulletproof
    local replM2 = UnitName("player")
    if type(replM2) ~= "string" then replM2 = "" end
    msg = string.gsub(msg, "{name}", replT2)
    msg = string.gsub(msg, "{ziel}", replT2)
    msg = string.gsub(msg, "{me}", replM2)
    SendChatMessage(msg, channel or "SAY")
    lastSay = GetTime() -- stamp only after a successful send
    RPProc_Debug("BARD verse " .. songLine .. "/" .. sn .. " ["
        .. tostring(channel or "SAY") .. "]: " .. msg)
end

function RPProcSong(forceUnit, channel, songName)
    local ok, err = pcall(RPProcSong_Impl, forceUnit, channel, songName)
    if not ok then
        DEFAULT_CHAT_FRAME:AddMessage("RPProcSong [error]: " .. tostring(err))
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
    for k, v in pairs(RPProc_ActiveSeed()) do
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
        "% | selfCast " .. tostring(set.selfCast or false) ..
        " | cooldown " .. tostring(tonumber(set.cooldown) or 0) .. "s" ..
        " | preferTarget " .. tostring(set.preferTarget == true) ..
        " | language " .. tostring(set.language or "-"))
    RPProc_Msg("  petRequired=" .. tostring(set.petRequired or false) ..
        " petForbidden=" .. tostring(set.petForbidden or false) ..
        " allowDead=" .. tostring(set.allowDead or false) ..
        " allowSelf=" .. tostring(set.allowSelf == true) ..
        " spell=" .. tostring(set.spell ~= nil and set.spell or "(set name)"))
    local pool = RPProc_PickPool(set, "messages")
    if not pool or table.getn(pool) == 0 then
        RPProc_Msg("  (no lines, /rpp addmsg \"" .. setName .. "\" <text>)")
    else
        -- 3.0.0: lines may be objects; show text + flag abbreviations
        for i, e in ipairs(pool) do
            local txt = RPProc_LineOf(e)
            if txt then
                local f = ""
                if type(e) == "table" then
                    if e.mode == "enemy" then f = f .. "[E]" end
                    if e.mode == "friend" then f = f .. "[F]" end
                    if e.target == "self" then f = f .. "[S]" end
                    if e.target == "other" then f = f .. "[O]" end
                    if e.allowDead == true then f = f .. "[T]" end
                    if e.excludeAnimals == true then f = f .. "[A]" end
                    if e.channel then f = f .. "[C:" .. e.channel .. "]" end
                end
                RPProc_Msg("  " .. i .. ". " .. f .. " " .. txt)
            end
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
        -- 2.9.19: "@" and "#" are reserved by the key grammar (347)
        if string.find(setName, "@", 1, true) or string.find(setName, "#", 1, true) then
            RPProc_Msg("Set names must not contain \"@\" or \"#\" (key grammar, 347)"); return true
        end
        if RPProc_Sets[setName] then RPProc_Msg("Set already exists: \"" .. setName .. "\""); return true end
        -- 2.10.0: new sets get a pool for the ACTIVE UI language
        RPProc_Sets[setName] = { chance = 15, messages = { [RPProc_LangTag()] = {} } }
        RPProc_Msg("Set created: \"" .. setName .. "\" (chance 15). Lines: /rpp addmsg \"" .. setName .. "\" <text>")
        return true
    end

    if sub == "del" or sub == "delete" then
        local setName = string.match(rest, '^"([^"]+)"$') or rest
        -- 2.9.19: resolve the bare name via the key grammar (347)
        local key = RPProc_ResolveKey(setName)
        if not key then RPProc_Msg("Set not found: " .. tostring(setName)); return true end
        RPProc_Sets[key] = nil
        RPProc_Msg("Set deleted: \"" .. tostring(setName) .. "\" (saved on logout)")
        return true
    end

    if sub == "addmsg" then
        local setName, msg = RPProc_SplitName(rest)
        local set = setName and RPProc_ResolveSet(setName)
        if not set then RPProc_Msg('Usage: /rpp addmsg "SetName" <line text with {ziel}/{name}/{me}>'); return true end
        if msg == "" then RPProc_Msg("Empty line, nothing added"); return true end
        -- 2.10.0: edit the pool of the ACTIVE UI language; create
        -- it if the set has none (or only other languages) yet
        local tag = RPProc_LangTag()
        if type(set.messages) ~= "table" then set.messages = {} end
        if type(set.messages[1]) == "string" then
            -- legacy flat pool: move it under the active tag
            set.messages = { [tag] = set.messages }
        end
        if type(set.messages[tag]) ~= "table" then set.messages[tag] = {} end
        local pool = set.messages[tag]
        table.insert(pool, msg)
        RPProc_Msg("Line added (" .. table.getn(pool) .. " total, pool " .. tag .. "): " .. msg)
        return true
    end

    if sub == "delmsg" then
        local setName, idxStr = RPProc_SplitName(rest)
        local set = setName and RPProc_ResolveSet(setName)
        local idx = tonumber(idxStr)
        if not set or not idx then RPProc_Msg('Usage: /rpp delmsg "SetName" <no.> (numbers via /rpp show)'); return true end
        local pool = RPProc_PickPool(set, "messages")
        if not pool or idx < 1 or idx > table.getn(pool) then
            RPProc_Msg("Number " .. idx .. " does not exist (1 to " .. tostring(pool and table.getn(pool) or 0) .. ")")
            return true
        end
        RPProc_Msg("Line deleted: " .. tostring(RPProc_LineOf(pool[idx]) or pool[idx]))
        table.remove(pool, idx)
        return true
    end

    if sub == "chance" then
        local setName, numStr = RPProc_SplitName(rest)
        local set = setName and RPProc_ResolveSet(setName)
        local num = tonumber(numStr)
        if not set or not num then RPProc_Msg('Usage: /rpp chance "SetName" 0-100'); return true end
        set.chance = num
        RPProc_Msg("Chance for \"" .. setName .. "\": " .. num .. "%")
        return true
    end

    if sub == "opt" then
        local setName, kv = RPProc_SplitName(rest)
        local set = setName and RPProc_ResolveSet(setName)
        local key, val = string.match(kv, '^(%S+)=(.*)$')
        if not set or not key then
            RPProc_Msg('Usage: /rpp opt "SetName" key=value | keys: chance selfCast cooldown preferTarget language petRequired petForbidden allowDead allowSelf spell')
            return true
        end
        key = string.lower(key)
        -- 3.0.0: mode removed from the SET options (line flag now)
        local allowed = { chance=true, selfcast=true, cooldown=true, prefertarget=true,
            language=true, petrequired=true, petforbidden=true, allowdead=true,
            allowself=true, spell=true }
        if not allowed[key] then
            RPProc_Msg("Unknown key: " .. key)
            return true
        end
        -- normalize combined keys (selfcast -> selfCast etc.)
        local fixes = { selfcast="selfCast", prefertarget="preferTarget", petrequired="petRequired",
            petforbidden="petForbidden", allowdead="allowDead", allowself="allowSelf" }
        key = fixes[key] or key
        -- 3.1.0: cooldown must stay a NUMBER (opt cooldown=30)
        if key == "cooldown" then set[key] = tonumber(set[key]) or 0 end
        if key == "cooldown" then set[key] = tonumber(set[key]) or 0 end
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
        -- Maintenance mode until release: the ACTIVE base file
        -- (see RPProc_ActiveSeed, 3.4.0) is the source of truth.
        -- Logic in RPProc_Reseed() (2.9.7),
        -- UI open? Close + reopen so the view reads the new data
        -- (the reseed button in the UI does that itself).
        local n = RPProc_Reseed()
        RPProc_Msg("Seed re-imported: " .. n .. " sets overwritten. Own sets untouched.")
        return true
    end

    -- 3.4.0 BASE FILES: switch the active seed per character.
    -- /rpp base            -> show which base file is active
    -- 3.6.0: the base is AUTO-DETECTED from this character's faction
    -- on every login (Kanon 415). Manual switching was removed; an
    -- argument only prints a hint. The detected base is used for
    -- first seeding, /rpp reseed and /rpp reset sets.
    if sub == "base" then
        local b = string.lower(string.match(rest or "", "^%s*(%S+)") or "")
        if b == "" then
            RPProc_Msg("Base file (auto-detected): " .. RPProc_GetBase())
            return true
        end
        RPProc_Msg("Base is auto-detected from this character's faction"
            .. " (current: " .. RPProc_GetBase()
            .. "). Manual switching was removed in 3.6.0.")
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
    --                            the seed from RPProcDataAlliance.lua;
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
        RPProc_Msg("Editor: /rpp ui | reseed | reset sets/all | langtest | songs | add/del/addmsg/delmsg/chance/opt/show + cooldown/globalchance + uilang de/en/fr/es | Test: /rpp <set> [chance] | see file header")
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
    if name == "songs" then
        -- 3.7.1: list the songbook with copy-pasteable proc commands
        RPProc_Msg('Songbook (cat "Song") - proc commands:')
        local list = RPProc_Songbook()
        table.sort(list)
        local n = table.getn(list)
        if n == 0 then
            RPProc_Msg("  (empty - no cat=\"Song\" sets, /rpp reseed?)")
        else
            for i = 1, n do
                local key = list[i]
                local s = RPProc_ResolveSet(key)
                local pool = s and RPProc_PickPool(s, "messages") or nil
                local verses = pool and table.getn(pool) or 0
                local mark = (key == currentSong) and " [ACTIVE]" or ""
                DEFAULT_CHAT_FRAME:AddMessage("  " .. key .. " (" .. verses
                    .. " verses)" .. mark)
                DEFAULT_CHAT_FRAME:AddMessage('    /run RPProcSong(nil,nil,"'
                    .. key .. '")')
            end
        end
        RPProc_Msg('Random song: /run RPProcSong() | loud: /run RPProcSong(nil,"YELL")')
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
            tostring(RPProc_LineCount(set)) .. " lines" ..
            ", cooldown " .. tostring(tonumber(set.cooldown) or 0) .. "s)")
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
