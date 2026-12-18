--[[=========================================================================
    RPProcUI - Graphical editor for RPProc (version 2.5-BackdropFix)
    ---------------------------------------------------------------------------
    Open:  /rpp ui   (or /rpp editor)
    Everything changed here goes directly into the SavedVariables
    (RPProcDB) and is saved on logout. No /reload needed.

    Robustness design: deliberately ONLY basic UI APIs (CreateFrame,
    Buttons, EditBox, FontStrings, color textures) WITHOUT templates
    (no FauxScrollFrame, no UIDropDownMenu, no Ace, no
    BackdropTemplate). Backgrounds as color TEXTURES instead of the
    Backdrop API (modern clients removed those functions).
    Pagination instead of scrollbars. If the client is exotic,
    this still works.
    All mutating access runs directly on RPProcDB.sets/config,
    the engine reads the same tables -> changes apply immediately.

    NOTE (anglicized build): UI texts, comments and tooltips are
    English. Category names (cat) and language names stay in the
    client's language (German on a German client) because they are
    DATA keys matched against the game, not display labels.
=========================================================================]]--

local DB = RPProcDB                 -- SavedVariables (initialized by RPProc.lua)
local SETS = DB.sets
local CFG = DB.config

-- State
local frame                        -- main window (created lazily)
local setPage, setMaxPage = 1, 1   -- pages of the set list
local msgPage, msgMaxPage = 1, 1   -- pages of the line list
local selectedSet = nil            -- name of the selected set
local catFilter = nil              -- active category filter (nil = all)
local selectedMsg = nil            -- index of the selected line
local msgModeFilter = nil       -- 3.0.0 Catalog 3.0: line display filter (nil = all, "friend", "enemy"); lines carry their own mode flag
local msgLang = nil              -- 2.19.1 Catalog 2.0: language filter of the editor (nil = active UI tag)
local setRows, msgRows = {}, {}    -- button pools
local widgets = {}                 -- detail widgets for refresh

---------------------------------------------------------------------
-- 2.18.9 SV RE-SYNC (late injection fix, matches engine 2.9.8):
-- The client injects the SavedVariables only AFTER the addon files
-- have loaded -> our DB/SETS/CFG references may point to the orphaned
-- first table. On login events, move the upvalues to the client
-- table (idempotent). RefreshAll/frame are declared here (order
-- matters) so the handler can see them as upvalues; RefreshAll is
-- defined later in this file.
---------------------------------------------------------------------
local RefreshAll                   -- forward declaration (later: function RefreshAll)

local SVSync = CreateFrame("Frame")
SVSync:RegisterEvent("PLAYER_LOGIN")
SVSync:RegisterEvent("PLAYER_ENTERING_WORLD")
SVSync:SetScript("OnEvent", function()
    if RPProcDB and RPProcDB.sets and RPProcDB.sets ~= SETS then
        DB = RPProcDB
        SETS = RPProcDB.sets
        CFG = RPProcDB.config or CFG
        if frame and RefreshAll then RefreshAll() end
    end
end)

local SETS_PER_PAGE = 14
local MSGS_PER_PAGE = 6 -- 2.22.0: 7 -> 6, the freed row holds the line flag row

-- Font objects with fallback (in case one is missing on the client)
RPProcUI_VERSION = "2.28.0-Catalog3"

-- 2.18.17 M0.7: localized UI texts (engine 2.9.14 RPProc_T with
-- fallback chain lang -> en -> key). RPProc.lua loads first (toc).
local T = RPProc_T

local F_NORMAL = GameFontNormal or GameFontHighlight
local F_HIGH = GameFontHighlight or F_NORMAL
local F_GREEN = GameFontGreen or F_HIGH
local F_LARGE = GameFontNormalLarge or F_HIGH

-- Background as TEXTURE instead of the Backdrop API: the backdrop
-- functions are missing on modern clients (removed in favor of
-- BackdropTemplate), texture color fills exist everywhere.
-- Feature detection old/new API.
local function MakeBG(parent, r, g, b, a)
    local t = parent:CreateTexture(nil, "BACKGROUND")
    if t.SetColorTexture then
        t:SetColorTexture(r, g, b, a)
    else
        t:SetTexture(r, g, b, a)
    end
    t:SetAllPoints(parent)
    return t
end

local function SetBG(tex, r, g, b, a)
    if not tex then return end
    if tex.SetColorTexture then
        tex:SetColorTexture(r, g, b, a)
    else
        tex:SetTexture(r, g, b, a)
    end
end

-- 2.15.0: tint helper: hover and base color per button, so that even
-- AddTip buttons (which override OnEnter/OnLeave) show the semantic
-- tints correctly. Fallback = classic neutral values.
local function HoverBG(btn)
    if btn._grayed then return end -- 2.18.13: do not brighten grayed-out buttons
    local c = btn._tintHover or { 0.35, 0.35, 0.15 }
    SetBG(btn.tex, c[1], c[2], c[3], 1.0)
end

local function BaseBG(btn)
    -- 2.18.13: keep the gray state on OnLeave repaints as well
    if btn._grayed then
        SetBG(btn.tex, 0.06, 0.06, 0.06, 0.45)
        return
    end
    local c = btn._tintBase or { 0.15, 0.15, 0.15 }
    SetBG(btn.tex, c[1], c[2], c[3], 1.0)
end

-- 2.18.13: visually gray out a button. The custom client does NOT
-- gray out self-drawn buttons on :Disable(). Sets the _grayed flag
-- so hover/leave repaints do not override the state (see guards above).
local function BtnGray(btn, gray)
    if not btn or not btn.tex then return end
    btn._grayed = gray or nil
    if gray then
        SetBG(btn.tex, 0.06, 0.06, 0.06, 0.45)
    else
        local c = btn._tintBase or { 0.15, 0.15, 0.15 }
        SetBG(btn.tex, c[1], c[2], c[3], 1.0)
    end
end

---------------------------------------------------------------------
-- 2.18.0: class color coding for the set rows (user request).
-- Color values picked with the Photoshop eyedropper from the
-- STANDARD interface (original hex in comments, Lua = RGB/255).
-- General = race/profession/template sets and fallback.
-- 2.18.16: keys anglicized (M0.5, cats are English now). The old
-- German keys stay in as LEGACY so sets saved with an old cat still
-- get their tint.
---------------------------------------------------------------------
local CLASS_TINTS = {
    General  = { 0.180, 0.145, 0.118 }, -- #2e251e
    Hunter   = { 0.263, 0.380, 0.275 }, -- #436146
    Priest   = { 0.388, 0.388, 0.388 }, -- #636363
    Paladin  = { 0.537, 0.290, 0.533 }, -- #894a88
    Shaman   = { 0.059, 0.271, 0.404 }, -- #0f4567
    Warrior  = { 0.439, 0.380, 0.282 }, -- #706148
    Rogue    = { 0.427, 0.424, 0.067 }, -- #6d6c11
    Druid    = { 0.514, 0.278, 0.004 }, -- #834701
    Mage     = { 0.059, 0.384, 0.404 }, -- #0f6267
    -- 2.18.6: missing classes added. Warlock = eyedropper warlock BG
    -- color (#4b0f67), was previously under the wrong key "Hexer"
    -- (2.18.4 bug: mismatch with the cat string -> fell back to neutral).
    -- Death knight/monk/demon hunter/evoker: not pickable on Forever,
    -- therefore DERIVED (official class color darkened to BG level,
    -- factor ~0.5 like the eyedropper palette).
    -- Evoker correction (user): officially #33937F (teal), not
    -- magenta - clearly separates evoker from warlock/DH purple.
    ["Hexenmeister"] = { 0.294, 0.059, 0.404 }, -- #4b0f67 (picked)
    ["Todesritter"]  = { 0.346, 0.055, 0.104 }, -- C41F3B darkened
    ["Mönch"]        = { 0.000, 0.450, 0.268 }, -- #00FF98 darkened
    ["Dämonenjäger"] = { 0.320, 0.094, 0.394 }, -- #A330C9 darkened
    ["Evoker"]       = { 0.100, 0.288, 0.249 }, -- #33937F darkened
    -- 2.18.16: English keys for the derived classes too ...
    Warlock  = { 0.294, 0.059, 0.404 }, -- #4b0f67 (picked)
    ["Death Knight"] = { 0.346, 0.055, 0.104 }, -- C41F3B darkened
    Monk     = { 0.000, 0.450, 0.268 }, -- #00FF98 darkened
    ["Demon Hunter"] = { 0.320, 0.094, 0.394 }, -- #A330C9 darkened
    Evoker   = { 0.100, 0.288, 0.249 }, -- #33937F darkened
    -- ... and the legacy German keys, so old SavedVariables cats
    -- (pre-2.9.13 migration) still get their tint.
    ["Jäger"]   = { 0.263, 0.380, 0.275 },
    ["Priester"] = { 0.388, 0.388, 0.388 },
    ["Schamane"] = { 0.059, 0.271, 0.404 },
    ["Krieger"]  = { 0.439, 0.380, 0.282 },
    ["Schurke"]  = { 0.427, 0.424, 0.067 },
    ["Druide"]   = { 0.514, 0.278, 0.004 },
    ["Magier"]   = { 0.059, 0.384, 0.404 },
}


---------------------------------------------------------------------
-- Small helpers
---------------------------------------------------------------------

local function Msg(text)
    DEFAULT_CHAT_FRAME:AddMessage("RPProc: " .. tostring(text))
end

local function CatOf(name)
    return (SETS[name] and SETS[name].cat) or "General"
end

-- 2.18.2: row color bound directly to the CATEGORY of the set
-- (user idea - better than any hand map: the cat lives in the data,
-- color = CatOf). Eyedropper palette, keys = cat strings of the data.
local function ClassTintOf(setName)
    local c = CLASS_TINTS[CatOf(setName)] or CLASS_TINTS.General
    return c
end

---------------------------------------------------------------------
-- 2.18.4: menu colors as ROW TINT instead of text color. The client
-- does NOT parse |cff codes in button texts (2.18.3 bug: codes
-- appeared raw in the button). Therefore dark eyedropper tints as
-- area like in the set list - same language, proven approach.
---------------------------------------------------------------------
local function CatTintOf(cat)
    return CLASS_TINTS[cat] -- nil = neutral (e.g. "Alle"/all)
end

---------------------------------------------------------------------
-- 2.18.63 CatLocales: display-only category labels. cat VALUES stay
-- English (M0.5); the UI shows the localized label via T("cat_<cat>")
-- and maps a picked label back to the internal value.
---------------------------------------------------------------------
local function CatLabel(cat)
    local key = "cat_" .. string.gsub(cat or "", " ", "_")
    local l = T(key)
    if l ~= key then return l end
    return cat -- no translation found -> show raw value (legacy cats)
end

local function CatFromLabel(label, catList)
    for _, c in ipairs(catList) do
        if CatLabel(c) == label then return c end
    end
    return label -- unknown/legacy label -> raw passthrough
end

---------------------------------------------------------------------
-- 2.19.0 KATALOG 2.0 (engine 2.10.0, decisions 360-366): set keys
-- are "Name@Classname" - no language part. One set serves ALL
-- languages (the line pools are nested: messages.De/En), so the
-- old per-language visibility filter is obsolete: a set with any
-- pool is always visible. The editor edits the pool of the ACTIVE
-- UI language (created on demand); the engine falls back
-- active tag -> De -> En at proc time.
---------------------------------------------------------------------
-- Display name for a key: everything from the first "@" or "#"
-- onwards is stripped - the user never sees the grammar suffixes.
local function DisplayName(key)
    local n = string.match(key or "", "^([^@#]+)")
    if n == nil or n == "" then return key end
    return n
end

local function LangVisible(name)
    local s = SETS[name]
    if not s then return false end
    -- 2.19.0 Katalog 2.0: one set, all languages (the line pools
    -- are nested inside the set). Language filtering is obsolete -
    -- every existing set stays visible, even pool-less hand-made
    -- ones (safety net so nothing ever disappears).
    return true
end

local function SortedSetNames()
    local keys = {}
    for k in pairs(SETS) do
        -- 2.19.0: Catalog 2.0 - one set per skill, language pools are
        -- nested inside the set, every set is always visible.
        if LangVisible(k) then table.insert(keys, k) end
    end
    table.sort(keys, function(a, b)
        local ca, cb = CatOf(a), CatOf(b)
        if ca ~= cb then
            if ca == "General" then return true end
            if cb == "General" then return false end
            return ca < cb
        end
        -- 2.19.0: sort by DISPLAY name (key suffix stripped), full key
        -- as tie-breaker so sets stay stable across reloads
        local da, db = DisplayName(a), DisplayName(b)
        if da ~= db then return da < db end
        return a < b
    end)
    return keys
end

local function SetCount()
    local n = 0
    -- 2.19.0: counts all sets (Catalog 2.0 - every set is visible)
    for k in pairs(SETS) do
        if LangVisible(k) then n = n + 1 end
    end
    return n
end

local function Clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function Trim(s)
    return (string.gsub(s or "", "^%s*(.-)%s*$", "%1"))
end

-- Styled button (text only, with a simple backdrop)
-- Hover explanation: title yellow, body white, example green.
-- GameTooltip may be named differently on exotic clients -> guard.
local function AddTip(btn, title, body, example)
    if not btn or not GameTooltip then return end
    btn:SetScript("OnEnter", function(self)
        HoverBG(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(body, 1, 1, 1, 1)
        if example then GameTooltip:AddLine(example, 0.4, 0.9, 0.4, 1) end
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function(self)
        BaseBG(self)
        GameTooltip:Hide()
    end)
end

local function MakeButton(parent, text, width, x, y, onClick, align)
    local b = CreateFrame("Button", nil, parent)
    b:SetWidth(width)
    b:SetHeight(22)
    b:SetPoint("TOPLEFT", x, y)
    -- 2.15.0: semantic color tints (model: Forever quest log with
    -- color-coded frameless buttons). Red = destructive (X, delete),
    -- green = create (New, Add), rest neutral-dark as before.
    -- Only the tex colors, zero new mechanics, zero client risk.
    -- 2.18.15: patterns extended for the English labels (Delete, New,
    -- Add); the German patterns stay so both label languages tint.
    -- 2.18.17: M0.7 patterns extended for FR/ES labels (Supprimer,
    -- Borrar, Ajouter, Añadir).
    local baseC = { 0.15, 0.15, 0.15 }
    local hovC  = { 0.35, 0.35, 0.15 }
    if text == "X" or string.find(text, "Delete") or string.find(text, "ösch") or string.find(text, "oesch")
        or string.find(text, "Suppr") or string.find(text, "Borr") or string.find(text, "elim")
        or string.find(text, "Reset") then
        baseC = { 0.22, 0.11, 0.11 }
        hovC  = { 0.40, 0.18, 0.14 }
    elseif text == "Neu" or text == "New" or string.find(text, "Hinzuf") or string.find(text, "Add")
        or text == "Nouveau" or text == "Ajouter" or text == "Nuevo" or text == "Añadir" then
        baseC = { 0.13, 0.20, 0.11 }
        hovC  = { 0.25, 0.38, 0.15 }
    end
    b.tex = MakeBG(b, baseC[1], baseC[2], baseC[3], 1.0)
    b._tintBase = baseC
    b._tintHover = hovC
    if b.SetNormalFontObject then b:SetNormalFontObject(F_HIGH) end
    if b.SetHighlightFontObject then b:SetHighlightFontObject(F_NORMAL) end
    b:SetText(text)
    if align == "LEFT" then
        -- Own FontString instead of button text: GetFontString/justify
        -- of the button text is unreliable on exotic clients. We
        -- render the text ourselves and redirect SetText to it.
        b:SetText("")
        local fs = b:CreateFontString(nil, "OVERLAY")
        if fs.SetFontObject then fs:SetFontObject(F_HIGH) end
        fs:SetJustifyH("LEFT")
        fs:SetPoint("TOPLEFT", b, "TOPLEFT", 15, 0)
        fs:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -6, 0)
        fs:SetText(text)
        b.leftText = fs
        b.SetText = function(self, t)
            self.leftText:SetText(t)
        end
    end
    b:SetScript("OnClick", onClick)
    -- 2.14.3: button skin COMPLETELY REMOVED (user decision after
    -- the silver test: borders look too intrusive, the plain
    -- frameless buttons look better). WoW-look odyssey ended:
    -- the client cannot render SetBackdrop/SetTexCoord anyway; the
    -- plain dark design is the final solution.
    -- 2.17.1: buttons get THIN gold frames like the slots in the
    -- professions menu (user target image). Color textures (render
    -- reliably on the client), only 1px thick, ARTWORK layer below
    -- the text. Subtly toned gold (0.75, 0.6, 0.25, 0.9) - not the
    -- aggressive full gold of 2.13.11. List rows (text "") stay
    -- frameless: their selection highlight should not compete with
    -- the image. Tints from 2.15.0 remain.
    if text ~= "" then
        pcall(function()
            local function edgeTex(w, h, point)
                local t = b:CreateTexture(nil, "ARTWORK")
                if t.SetColorTexture then
                    t:SetColorTexture(0.55, 0.45, 0.22, 0.85)
                else
                    t:SetTexture(0.55, 0.45, 0.22, 0.85)
                end
                t:SetWidth(w)
                t:SetHeight(h)
                t:SetPoint(point, b, point, 0, 0)
                return t
            end
            local hw = (b.GetWidth and b:GetWidth()) or width
            local hh = (b.GetHeight and b:GetHeight()) or 22
            edgeTex(hw, 2, "TOPLEFT")
            edgeTex(hw, 2, "BOTTOMLEFT")
            edgeTex(2, hh, "TOPLEFT")
            edgeTex(2, hh, "TOPRIGHT")
        end)
    end
    b:SetScript("OnEnter", function(self) HoverBG(self) end)
    b:SetScript("OnLeave", function(self) BaseBG(self) end)
    return b
end

-- Plain label
local function MakeLabel(parent, text, x, y, font)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    -- 5px downward shift: compensation vs. button text (22px button, text centered)
    fs:SetPoint("TOPLEFT", x, y - 5)
    if fs.SetFontObject then fs:SetFontObject(font or F_NORMAL) end
    fs:SetText(text)
    return fs
end

-- Input field (single line)
local function MakeEditBox(parent, width, x, y)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetWidth(width)
    e:SetHeight(24)
    e:SetPoint("TOPLEFT", x, y)
    e.tex = MakeBG(e, 0.15, 0.15, 0.15, 1.0)
    if e.SetFontObject then e:SetFontObject(F_HIGH) end
    if e.SetTextInsets then e:SetTextInsets(10, 0, 0, 0) end -- 10px text offset left
    e:SetAutoFocus(false)
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    return e
end

---------------------------------------------------------------------
-- Refresh functions
---------------------------------------------------------------------

-- Language dropdown: Forever client IDs (empirically verified, see
-- decisions.md): a dwarf speaks exactly 6 = Dwarvish, 7 = Common.
-- Language IDs: retail ID table (Sebastian), 6=Dwarvish and 7=Common
-- verified on the Forever client, the rest plausible (cross-check
-- via /rpp langtest). Non-playable faction/NPC languages omitted.
-- Labels are the CLIENT's language names (German client = German
-- names) - they resolve against GetLanguageByIndex, do not translate.
-- 2.18.17: labels are language-neutral T() keys (M0.7); the
-- displayed name is resolved via the UI language, the value stays
-- the numeric language ID.
local LANG_ENTRIES = {
    { label = "lang_standard",   value = nil },
    { label = "lang_common",     value = 7 },
    { label = "lang_dwarvish",   value = 6 },
    { label = "lang_orcish",     value = 1 },
    { label = "lang_darnassian", value = 2 },
    { label = "lang_taurahe",    value = 3 },
    { label = "lang_thalassian", value = 10 },
    { label = "lang_gnomish",    value = 13 },
    { label = "lang_zandali",    value = 14 },
    { label = "lang_forsaken",   value = 33 },
}

local function LangLabel(v)
    if v == nil then return T("lang_standard") end
    for _, e in ipairs(LANG_ENTRIES) do
        if e.value == v then return T(e.label) end
    end
    return "ID " .. tostring(v)
end

local function RefreshConfig()
    if not widgets.cdVal then return end
    widgets.cdVal:SetText(string.format("%.1fs", CFG.cooldown or 0))
    widgets.gcVal:SetText((CFG.globalChance or 100) .. "%")
    widgets.debugBtn:SetText(T("debug") .. ": " .. (CFG.debug and "|cff00ff00" .. T("on") .. "|r" or "|cffff0000" .. T("off") .. "|r"))
    widgets.whisperBtn:SetText(T("whisper") .. ": " .. (CFG.whisper and "|cff00ff00" .. T("on") .. "|r" or "|cffff0000" .. T("off") .. "|r"))
    widgets.powerBtn:SetText(T("addon") .. ": " .. (CFG.enabled and "|cff00ff00" .. T("on") .. "|r" or "|cffff0000" .. T("off") .. "|r"))
end

local function RefreshSetList()
    local keys = SortedSetNames()
    if catFilter then
        local f = {}
        for _, k in ipairs(keys) do
            if CatOf(k) == catFilter then table.insert(f, k) end
        end
        keys = f
    end
    local total = SetCount()
    local shown = table.getn(keys)
    setMaxPage = math.max(1, math.ceil(shown / SETS_PER_PAGE))
    setPage = Clamp(setPage, 1, setMaxPage)
    if catFilter then
        widgets.setCountLbl:SetText(string.format(T("sets_shown"), shown, total))
    else
        widgets.setCountLbl:SetText(string.format(T("sets_total"), total))
    end
    widgets.setPageLbl:SetText(string.format(T("page"), setPage, setMaxPage))
    local first = (setPage - 1) * SETS_PER_PAGE
    for i = 1, SETS_PER_PAGE do
        local row = setRows[i]
        local idx = first + i
        local key = keys[idx]
        if key then
            local set = SETS[key]
            -- Name-only display: chance/line count live in the detail
            -- view, the category is signaled by the filter. Keeps the
            -- row calm. 2.19.0: display name (the @class part of the
            -- key is stripped - the user never sees @ parts).
            row:SetText(DisplayName(key))
            row.key = key
            row:Show()
            -- 2.18.1: class tint of the set row (eyedropper palette).
            -- Also LAY the tints on the row (_tintBase/_tintHover) so
            -- that OnEnter/OnLeave (HoverBG/BaseBG) RESTORE the class
            -- color after mouse-over instead of falling back to the
            -- neutral creation gray (2.18.0 bug).
            local c
            if key == selectedSet then
                c = { 0.45, 0.35, 0.10 }
            else
                c = ClassTintOf(key)
            end
            SetBG(row.tex, c[1], c[2], c[3], 1.0)
            row._tintBase = c
            row._tintHover = {
                math.min(1, c[1] * 1.6),
                math.min(1, c[2] * 1.6),
                math.min(1, c[3] * 1.6),
            }
        else
            row.key = nil
            row:Hide()
        end
    end
end

-- Line pool access of the selected set.
-- 2.19.0 Katalog 2.0: pools are language-nested (engine 2.10.0).
-- 2.19.1: the editor works on the pool of the LANGUAGE FILTER
-- (langBtn right of the pool button, default = active UI language);
-- a missing pool means "not there yet" (nil), WritablePoolOf
-- creates it. Legacy flat pools are returned as is.
-- 2.20.0 Catalog 3.0: ONE pool per set ("messages"). Lines may be
-- plain strings or objects { text, mode, target, channel, langId,
-- allowDead, excludeAnimals }; the friend/enemy switch is a DISPLAY
-- filter now (lines carry mode flags), messagesEnemy is dead.
local function PoolTagOf(set, field)
    local t = set[field]
    if type(t) ~= "table" then return nil, nil end
    if type(t[1]) == "string" then return t, t end -- legacy flat
    local tag = msgLang or RPProc_LangTag()
    if type(t[tag]) == "table" then return t[tag], t end
    return nil, t
end

-- 2.20.0: line helpers (mirror the engine's RPProc_LineOf etc.)
local function LineTextOf(e)
    if type(e) == "string" then return e end
    if type(e) == "table" and type(e.text) == "string" then return e.text end
    return nil
end

local function LineShown(e)
    if not msgModeFilter then return true end
    return type(e) == "table" and e.mode == msgModeFilter
end

-- Flag abbreviations for the line list (same scheme as /rpp show)
local function LineFlagsOf(e)
    if type(e) ~= "table" then return "" end
    local f = ""
    if e.mode == "enemy" then f = f .. "[E]" end
    if e.mode == "friend" then f = f .. "[F]" end
    if e.target == "self" then f = f .. "[S]" end
    if e.target == "other" then f = f .. "[O]" end
    if e.allowDead == true then f = f .. "[T]" end
    if e.excludeAnimals == true then f = f .. "[A]" end
    if e.channel then f = f .. "[C:" .. e.channel .. "]" end
    return f
end

local function PoolOf(set)
    if not set then return nil end
    local pool = PoolTagOf(set, "messages")
    return pool
end

-- 2.22.0: flag row texts in the unified grammar: booleans as
-- [x]/[ ] (same colors as the set toggles), enums as "Label: Wert".
-- Missing flags on string lines show the INHERITED state.
local CH_SHORT = { SAY = "SAY", EMOTE = "EMO", YELL = "YEL", WHISPER = "WHI" }

local function RefreshFlagRow(e)
    if not widgets.flagChBtn then return end
    local isObj = type(e) == "table"
    local ch  = isObj and e.channel or nil
    local md  = isObj and e.mode or nil
    local tg  = isObj and e.target or nil
    local dd  = isObj and e.allowDead or nil
    local an  = isObj and e.excludeAnimals or nil
    local modeTxt = T("lf_both")
    if md == "friend" then modeTxt = "|cff00ff00" .. T("friend") .. "|r" end
    if md == "enemy" then modeTxt = "|cffff6666" .. T("enemy") .. "|r" end
    local tgtTxt = T("all")
    if tg == "self" then tgtTxt = T("lf_self") end
    if tg == "other" then tgtTxt = T("lf_other") end
    widgets.flagModeBtn:SetText(T("lf_mode") .. ": " .. modeTxt)
    widgets.flagTgtBtn:SetText(T("lf_target") .. ": " .. tgtTxt)
    widgets.flagChBtn:SetText(T("lf_channel") .. ": " .. (ch and (CH_SHORT[ch] or ch) or "SAY"))
    widgets.flagDeadBtn:SetText((dd == true and "|cff00ff00[x]|r " or "|cffff6666[ ]|r ") .. T("lf_dead"))
    widgets.flagAnimalBtn:SetText((an == true and "|cff00ff00[x]|r " or "|cffff6666[ ]|r ") .. T("lf_anim"))
    -- Enable only with a selected line (mirrors the edit box state)
    local on = e ~= nil
    local btns = { widgets.flagChBtn, widgets.flagModeBtn, widgets.flagTgtBtn,
        widgets.flagDeadBtn, widgets.flagAnimalBtn }
    for _, b in ipairs(btns) do
        if on then b:Enable() BtnGray(b, false) else b:Disable() BtnGray(b, true) end
    end
end

local function WritablePoolOf(set)
    if not set then return nil end
    local pool, t = PoolTagOf(set, "messages")
    if pool then return pool end
    if type(t) ~= "table" then t = {} set.messages = t end
    local tag = msgLang or RPProc_LangTag()
    if type(t[tag]) ~= "table" then t[tag] = {} end
    return t[tag]
end

local function RefreshMessages()
    local set = selectedSet and SETS[selectedSet]
    if not widgets.poolBtn then return end
    if not set then
        -- 2.18.26: msgCountLbl removed; poolBtn is hidden in no-set state
        widgets.msgEditBox:SetText("")
        widgets.msgEditBox:Disable()
        -- 2.18.12: disable the whole action row while no set is
        -- selected (avoid visible-but-inactive)
        if widgets.saveBtn then widgets.saveBtn:Disable() BtnGray(widgets.saveBtn, true) end
        if widgets.addMsgBtn then widgets.addMsgBtn:Disable() BtnGray(widgets.addMsgBtn, true) end
        if widgets.delMsgBtn then widgets.delMsgBtn:Disable() BtnGray(widgets.delMsgBtn, true) end
        if widgets.zielBtn then widgets.zielBtn:Disable() BtnGray(widgets.zielBtn, true) end
        if widgets.meBtn then widgets.meBtn:Disable() BtnGray(widgets.meBtn, true) end
        for i = 1, MSGS_PER_PAGE do msgRows[i]:Hide() end
        widgets.msgPageLbl:SetText("-")
        RefreshFlagRow(nil) -- 2.20.0: flag buttons off without a line
        return
    end
    local pool = PoolOf(set)
    -- 2.20.0 Catalog 3.0: the mode switch is a DISPLAY filter. shown
    -- maps the visible row -> REAL pool index, so Save/Delete keep
    -- operating on true indices (same numbering as /rpp show).
    local shown = {}
    if pool then
        for i = 1, table.getn(pool) do
            local e = pool[i]
            if LineTextOf(e) and LineShown(e) then
                table.insert(shown, i)
            end
        end
    end
    local n = table.getn(shown)
    msgMaxPage = math.max(1, math.ceil(n / MSGS_PER_PAGE))
    msgPage = Clamp(msgPage, 1, msgMaxPage)
    if selectedMsg and (selectedMsg < 1 or not pool or selectedMsg > table.getn(pool)) then
        selectedMsg = nil
    end
    -- 2.20.0: pool button = display filter (all / friend / enemy).
    -- Lines carry their own mode; untagged lines show everywhere
    -- EXCEPT in a filtered view (filter = "show only these").
    local poolLbl
    if msgModeFilter == "enemy" then
        poolLbl = "|cffff6666" .. T("enemy") .. "|r"
    elseif msgModeFilter == "friend" then
        poolLbl = "|cff00ff00" .. T("friend") .. "|r"
    else
        poolLbl = "|cffbbbbbb" .. T("all") .. "|r"
    end
    -- 2.18.26: msgCountLbl gone; the pool button carries the pool name
    widgets.poolBtn:SetText(string.format(T("lines_btn"), poolLbl))
    widgets.msgPageLbl:SetText(string.format(T("page"), msgPage, msgMaxPage))
    local first = (msgPage - 1) * MSGS_PER_PAGE
    for i = 1, MSGS_PER_PAGE do
        local row = msgRows[i]
        local vis = first + i
        local idx = shown[vis]
        if idx then
            local e = pool[idx]
            local txt = LineTextOf(e) or ""
            local fl = LineFlagsOf(e)
            if fl ~= "" then txt = fl .. " " .. txt end
            row:SetText(idx .. ". " .. string.sub(txt, 1, 100))
            row.idx = idx
            row:Show()
            if idx == selectedMsg then
                SetBG(row.tex, 0.45, 0.35, 0.10, 1)
            else
                SetBG(row.tex, 0.12, 0.12, 0.12, 1.0)
            end
        else
            row.idx = nil
            row:Hide()
        end
    end
    widgets.msgEditBox:Enable()
    -- 2.18.12: counterpart to the disable above
    if widgets.saveBtn then widgets.saveBtn:Enable() BtnGray(widgets.saveBtn, false) end
    if widgets.addMsgBtn then widgets.addMsgBtn:Enable() BtnGray(widgets.addMsgBtn, false) end
    if widgets.delMsgBtn then widgets.delMsgBtn:Enable() BtnGray(widgets.delMsgBtn, false) end
    if widgets.zielBtn then widgets.zielBtn:Enable() BtnGray(widgets.zielBtn, false) end
    if widgets.meBtn then widgets.meBtn:Enable() BtnGray(widgets.meBtn, false) end
    local selEntry = selectedMsg and pool and pool[selectedMsg] or nil
    if selEntry and LineTextOf(selEntry) then
        if not widgets.msgEditBox:HasFocus() then
            widgets.msgEditBox:SetText(LineTextOf(selEntry))
        end
    else
        widgets.msgEditBox:SetText("")
    end
    RefreshFlagRow(selEntry)
end

-- 2.20.0 Catalog 3.0: line flag cycling. SelectedLineObj returns the
-- entry of the selected line as an OBJECT (wrapping a plain string
-- on demand). A legacy flat pool is wrapped under the active tag
-- first (mirrors the engine migration, keeps PoolTagOf detection).
local function SelectedLineObj()
    local set = selectedSet and SETS[selectedSet]
    if not set then return nil end
    local pool = PoolOf(set)
    if not pool or not selectedMsg or not pool[selectedMsg] then return nil end
    if pool == set.messages and type(pool[1]) == "string" then
        local tag = msgLang or RPProc_LangTag()
        set.messages = { [tag] = pool }
        pool = set.messages[tag]
    end
    local e = pool[selectedMsg]
    if type(e) == "string" then
        e = { text = e }
        pool[selectedMsg] = e
    end
    if type(e) ~= "table" then return nil end
    return e
end

local CH_SEQ  = { "SAY", "EMOTE", "YELL", "WHISPER" }
local MD_SEQ  = { "friend", "enemy" }
local TGT_SEQ = { "self", "other" }

local function CycleLineChannel()
    local e = SelectedLineObj()
    if not e then return end
    -- 3.1.0: no more "inherit" - nil IS SAY. Cycle SAY -> EMO -> YEL
    -- -> WHI -> SAY (explicit values, the button always shows one).
    local idx = 1 -- nil channel counts as SAY
    for i, v in ipairs(CH_SEQ) do if v == e.channel then idx = i end end
    e.channel = CH_SEQ[(idx % 4) + 1] or "SAY"
    RefreshMessages()
end

local function CycleLineMode()
    local e = SelectedLineObj()
    if not e then return end
    local idx = 0
    for i, v in ipairs(MD_SEQ) do if v == e.mode then idx = i end end
    e.mode = MD_SEQ[idx + 1] -- 0 (both) -> friend -> enemy -> nil
    RefreshMessages()
end

local function CycleLineTarget()
    local e = SelectedLineObj()
    if not e then return end
    local idx = 0
    for i, v in ipairs(TGT_SEQ) do if v == e.target then idx = i end end
    e.target = TGT_SEQ[idx + 1] -- 0 (any) -> self -> other -> nil
    RefreshMessages()
end

local function ToggleLineDead()
    local e = SelectedLineObj()
    if not e then return end
    if e.allowDead == true then e.allowDead = nil else e.allowDead = true end
    RefreshMessages()
end

local function ToggleLineAnimal()
    local e = SelectedLineObj()
    if not e then return end
    if e.excludeAnimals == true then e.excludeAnimals = nil else e.excludeAnimals = true end
    RefreshMessages()
end

local function RefreshDetail()
    local set = selectedSet and SETS[selectedSet]
    if not widgets.setNameLbl then return end
    if not set then
        widgets.setNameLbl:SetText(T("select_hint"))
        widgets.chanceLbl:SetText("-")
        widgets.cdLbl:Hide()
        widgets.cdMinusBtn:Hide()
        widgets.cdSetLbl:Hide()
        widgets.cdPlusBtn:Hide()
        widgets.macroLbl:Hide()
        widgets.macroBox:Hide()
        widgets.tglSelfCast:Hide()
        widgets.tglAllowSelf:Hide()
        widgets.tglPetReq:Hide()
        widgets.tglPetFor:Hide()
        widgets.tglPreferTarget:Hide()
        -- 2.22.0: flag row moved back to the LINES area (own row
        -- under the list) -> no hide/show with the detail anymore,
        -- RefreshFlagRow handles the enable/disable state
        widgets.spellLbl:Hide()
        widgets.spellBox:Hide()
        widgets.langLbl:Hide()
        widgets.langBtn:Hide()
        widgets.langIDLbl:Hide()
        widgets.langIDBox:Hide()
        if widgets.langMenu then widgets.langMenu:Hide() end
        widgets.catLbl:Hide()
        widgets.catBtn:Hide()
        if widgets.poolBtn then widgets.poolBtn:Hide() end
        if widgets.poolLangBtn then widgets.poolLangBtn:Hide() end
        if widgets.catMenu then widgets.catMenu:Hide() end
        widgets.delBtn:Hide()
        return
    end
    widgets.setNameLbl:SetText(DisplayName(selectedSet))
    widgets.chanceLbl:SetText((set.chance or 15) .. "%")
    widgets.cdLbl:Show()
    widgets.cdMinusBtn:Show()
    widgets.cdSetLbl:Show()
    widgets.cdPlusBtn:Show()
    widgets.macroLbl:Show()
    widgets.macroBox:Show()
    widgets.tglSelfCast:Show()
    widgets.tglAllowSelf:Show()
    widgets.tglPetReq:Show()
    widgets.tglPetFor:Show()
    widgets.tglPreferTarget:Show()
    -- 2.22.0: flag row shows with the LINES area (always visible),
    -- see RefreshFlagRow for the enable/disable state
    widgets.spellLbl:Show()
    widgets.spellBox:Show()
    widgets.langLbl:Show()
    widgets.langBtn:Show()
    widgets.langIDLbl:Show()
    widgets.langIDBox:Show()
    widgets.catLbl:Show()
    widgets.catBtn:Show()
    widgets.poolBtn:Show()
    if widgets.poolLangBtn then
        -- direct SetText (RefreshLangBtn is defined LATER in the
        -- file - a call here would resolve as a nil global)
        widgets.poolLangBtn:SetText(msgLang or RPProc_LangTag())
    end
    widgets.delBtn:Show()

    -- 3.1.0: set.channel REMOVED (lines decide the channel, nil = SAY).
    -- This row shows the per-set proc cooldown instead.
    local cd = tonumber(set.cooldown) or 0
    widgets.cdSetLbl:SetText(cd > 0 and (cd .. "s") or T("off"))

    local function TglText(on, label)
        return (on and "|cff00ff00[x]|r " or "|cffff6666[ ]|r ") .. label
    end
    if not widgets.macroBox:HasFocus() then
        -- 3.7.1/2.28.0: SONG sets show the BARD command instead of the
        -- proc trigger (verse by verse), tooltip swaps with it
        if set.cat == "Song" then
            widgets.macroBox:SetText('/run RPProcSong(nil,nil,"'
                .. DisplayName(selectedSet) .. '")')
            widgets.macroBox.tipKey = "tip_song"
        else
            -- 2.19.0: macro uses the BARE name (the engine resolves the
            -- key grammar Name@Class internally, decision 347ff)
            widgets.macroBox:SetText('/run RPProc("' .. DisplayName(selectedSet) .. '")')
            widgets.macroBox.tipKey = "tip_macro"
        end
    end
    widgets.tglSelfCast:SetText(TglText(set.selfCast == true, T("tgl_self")))
    widgets.tglAllowSelf:SetText(TglText(set.allowSelf == true, T("tgl_allow_self")))
    widgets.tglPetReq:SetText(TglText(set.petRequired == true, T("tgl_pet_req")))
    widgets.tglPetFor:SetText(TglText(set.petForbidden == true, T("tgl_pet_for")))
    -- 3.1.1: preferTarget toggle (target-first resolution for heal sets)
    widgets.tglPreferTarget:SetText(TglText(set.preferTarget == true, T("tgl_prefer")))
    -- 2.21.0: tglAllowDead/tglNoAnimals removed (line flags now)

    if not widgets.spellBox:HasFocus() then
        if set.spell == false then
            widgets.spellBox:SetText("false")
        elseif set.spell == nil then
            widgets.spellBox:SetText(DisplayName(selectedSet))
        else
            widgets.spellBox:SetText(set.spell)
        end
        -- 2.18.37: SetText parks the cursor at the END -> the view
        -- scrolls right ("...rust abschießen"). Put the cursor back to
        -- the start so the text stays anchored left (1.12-safe guarded)
        if widgets.spellBox.SetCursorPosition then
            widgets.spellBox:SetCursorPosition(0)
        elseif widgets.spellBox.HighlightText then
            widgets.spellBox:HighlightText(0, 0)
        end
    end
    widgets.langBtn:SetText(LangLabel(set.language))
    if not widgets.langIDBox:HasFocus() then
        widgets.langIDBox:SetText(set.language and tostring(set.language) or "")
    end
    widgets.catBtn:SetText(CatLabel(set.cat or "General"))
end

-- Assigns to the forward declaration above (no new local!), so that
-- the SV sync handler can call RefreshAll after the re-sync.
function RefreshAll()
    RefreshConfig()
    RefreshSetList()
    RefreshDetail()
    RefreshMessages()
end

---------------------------------------------------------------------
-- Actions
---------------------------------------------------------------------

local function SelectSet(name)
    selectedSet = name
    selectedMsg = nil
    msgPage = 1
    RefreshAll()
end

local function DoSetPage(delta)
    setPage = Clamp(setPage + delta, 1, setMaxPage)
    RefreshSetList()
end

local function DoMsgPage(delta)
    msgPage = Clamp(msgPage + delta, 1, msgMaxPage)
    selectedMsg = nil
    RefreshMessages()
end

-- 2.18.14: find the page on which a set name sits in the (possibly
-- filtered) list. NewSet thus jumps directly to the page WITH the
-- new set instead of blindly to the last page (under category
-- sorting a new set often sits in the middle).
local function PageOfSet(name)
    local keys = SortedSetNames()
    if catFilter then
        local f = {}
        for _, k in ipairs(keys) do
            if CatOf(k) == catFilter then table.insert(f, k) end
        end
        keys = f
    end
    for i, k in ipairs(keys) do
        if k == name then return math.ceil(i / SETS_PER_PAGE) end
    end
    return nil
end

local function NewSet()
    local name = Trim(widgets.newSetBox:GetText())
    if name == "" then Msg(T("msg_enter_name")) return end
    -- 2.19.0 KEY GRAMMAR (Catalog 2.0): "@" and "#" are reserved
    -- engine suffixes, the name would break the key.
    if string.find(name, "@", 1, true) or string.find(name, "#", 1, true) then
        Msg(T("msg_name_invalid"))
        return
    end
    -- 2.18.7: if a class filter is active (e.g. rogue), the new set
    -- inherits that category as a preset (user request).
    -- Without a filter: General as before.
    -- 2.19.0 Katalog 2.0: the engine key gets @cat appended; the
    -- set starts with an empty pool for the CURRENT UI language
    -- (more languages can be added later, engine falls back
    -- active tag -> De -> En). The user types the bare name.
    local cat = catFilter or "General"
    local key = name .. "@" .. cat
    if SETS[key] then Msg(string.format(T("msg_set_exists"), name)) return end
    -- Dup check against the resolution: a seed set with the same
    -- bare name + category would shadow the new set.
    if RPProc_ResolveKey and RPProc_ResolveKey(name) then
        Msg(string.format(T("msg_set_exists"), name))
        return
    end
    SETS[key] = { chance = 15, messages = { [RPProc_LangTag()] = {} }, cat = cat }
    widgets.newSetBox:SetText("")
    selectedSet = key
    selectedMsg = nil
    -- 2.18.14: jump to the page of the new set (not blindly to the
    -- last one) so it is immediately visible AND selected
    msgPage = 1
    setPage = PageOfSet(key) or math.ceil(SetCount() / SETS_PER_PAGE)
    RefreshAll()
    Msg(string.format(T("msg_set_created"), name) .. (catFilter and (" (" .. catFilter .. ")") or ""))
    -- 2.18.8: vanilla clients do NOT save SavedVariables on
    -- /reload (only on a real logout). Changes that live only in RAM
    -- are lost on /reload. This hint is a reminder.
    Msg(T("msg_reload_note"))
end

local function DeleteSet()
    if not selectedSet then return end
    SETS[selectedSet] = nil
    Msg(string.format(T("msg_set_deleted"), DisplayName(selectedSet)))
    selectedSet = nil
    selectedMsg = nil
    setPage = Clamp(setPage, 1, math.max(1, math.ceil(SetCount() / SETS_PER_PAGE)))
    RefreshAll()
end

local function ChangeChance(delta)
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    set.chance = Clamp((set.chance or 15) + delta, 0, 100)
    RefreshDetail()
    RefreshSetList()
end

-- 3.1.0: per-set proc cooldown (seconds, 0 = off), 5s steps like the
-- chance. 0 is stored as nil so the SavedTables stay clean.
local function ChangeSetCooldown(delta)
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    local cd = Clamp((tonumber(set.cooldown) or 0) + delta, 0, 600)
    if cd > 0 then set.cooldown = cd else set.cooldown = nil end
    RefreshDetail()
end

-- 2.20.0 Catalog 3.0: CycleMode REMOVED. set.mode does not exist
-- anymore (mode is a per-line flag, see the line flag row).

local function ToggleField(field)
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    if set[field] == true then set[field] = nil else set[field] = true end
    RefreshDetail()
end

local function SaveSpell()
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    local v = Trim(widgets.spellBox:GetText())
    if v == "" or (selectedSet and v == selectedSet) then set.spell = nil
    elseif string.lower(v) == "false" then set.spell = false
    else set.spell = v end
    widgets.spellBox:ClearFocus()
    RefreshDetail()
end

local function PickCat(cat)
    local set = selectedSet and SETS[selectedSet]
    if set then
        set.cat = cat
        RefreshDetail()
        RefreshSetList()
    end
    if widgets.catMenu then widgets.catMenu:Hide() end
end

-- Generic 2-column popup menu below a button
local function MenuPopup(btn, menuKey, entries, cur, onSelect, tintFn)
    local menu = widgets[menuKey]
    if not menu then
        menu = CreateFrame("Frame", nil, frame)
        menu:SetWidth(172)
        MakeBG(menu, 0.05, 0.05, 0.05, 0.98)
        widgets[menuKey] = menu
        widgets[menuKey .. "Rows"] = {}
    end
    menu:SetPoint("TOPLEFT", btn, "BOTTOMLEFT", 0, -2)
    if menu:IsShown() then menu:Hide() return end
    local n = table.getn(entries)
    -- up to 6 entries single-column (readable list), above that 2 columns
    local cols = (n > 6) and 2 or 1
    local btnW = (cols == 2) and 80 or 160
    local rows = math.ceil(n / cols)
    local pool = widgets[menuKey .. "Rows"]
    for i = 1, math.max(n, table.getn(pool)) do
        local r = pool[i]
        if i <= n then
            local col = (i - 1) % cols
            local rw = math.floor((i - 1) / cols) + 1
            local x, y = 5 + col * 82, -4 - (rw - 1) * 20
            if not r then
                r = MakeButton(menu, "", 80, x, y, function(self)
                    onSelect(self.entry)
                    if menu:IsShown() then menu:Hide() end
                end, "LEFT")
                pool[i] = r
                -- 2.18.4: hover/leave via the tint helpers so the
                -- class colors return after mouse-over.
                r:SetScript("OnEnter", function(self) HoverBG(self) end)
                r:SetScript("OnLeave", function(self) BaseBG(self) end)
            end
            r:SetWidth(btnW)
            r:SetPoint("TOPLEFT", x, y)
            r.entry = entries[i]
            r.sel = (entries[i] == cur)
            r:SetText(tostring(entries[i]))
            -- 2.18.4: row tint per entry (tintFn), selection stays
            -- gold, "Alle"/unknown neutral. Lay the tints like in the
            -- set list (_tintBase/_tintHover), hover brightens.
            local t = r.sel and { 0.45, 0.35, 0.10 }
                or (tintFn and tintFn(entries[i])) or { 0.12, 0.12, 0.12 }
            r._tintBase = t
            r._tintHover = {
                math.min(1, t[1] * 1.6),
                math.min(1, t[2] * 1.6),
                math.min(1, t[3] * 1.6),
            }
            SetBG(r.tex, t[1], t[2], t[3], 1)
            r:Show()
        elseif r then
            r:Hide()
        end
    end
    menu:SetHeight(8 + rows * 20)
    menu:Show()
end

-- 3.1.0: CHANNEL_ENTRIES / PickChannel / ToggleChannelMenu REMOVED.
-- set.channel is gone (lines decide the channel, nil = SAY).

local function PickLang(label)
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    for _, e in ipairs(LANG_ENTRIES) do
        if T(e.label) == label then
            set.language = e.value
            break
        end
    end
    RefreshDetail()
end

-- 2.18.19 M0.8: App Language dropdown. CFG.uiLang = nil = Auto
-- (engine re-detects uiLangDetected on every login), a value = the
-- saved choice. Entries intentionally stay in their OWN language
-- (a German user looking for "German" must find "Deutsch").
local APP_LANG_ENTRIES = { "Auto", "Deutsch", "English", "Français", "Español" }
local APP_LANG_VALUES  = { Auto = nil, Deutsch = "de", English = "en",
    ["Français"] = "fr", ["Español"] = "es" }
local function AppLangLabel()
    local l = CFG.uiLang
    if l == "de" then return "Deutsch" end
    if l == "en" then return "English" end
    if l == "fr" then return "Français" end
    if l == "es" then return "Español" end
    return "Auto"
end
local function PickAppLang(label)
    if APP_LANG_VALUES[label] ~= nil or label == "Auto" then
        CFG.uiLang = APP_LANG_VALUES[label]
    end
    -- immediate rebuild with the new language: drop the frame and
    -- toggle it back up (Invalidate nils the upvalue, Toggle builds)
    RPProcUI_Invalidate()
    RPProcUI_Toggle()
end
local function ToggleAppLangMenu()
    MenuPopup(widgets.appLangBtn, "appLangMenu", APP_LANG_ENTRIES, AppLangLabel(), PickAppLang)
end

local function ToggleLangMenu()
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    local entries = {}
    for _, e in ipairs(LANG_ENTRIES) do table.insert(entries, T(e.label)) end
    local cur = LangLabel(set.language)
    if not set.language then
        -- Standard is always included
    elseif LangLabel(set.language) == ("ID " .. tostring(set.language)) then
        table.insert(entries, LangLabel(set.language)) -- also show a manual ID
        cur = LangLabel(set.language)
    end
    MenuPopup(widgets.langBtn, "langMenu", entries, cur, PickLang)
end
-- Category presets (enum-like) + user-assigned categories.
-- Values stay in the client language (German) - they are the cat
-- strings of the data, not display labels.
-- 2.18.16: presets anglicized (M0.5, cats are English now).
local CAT_PRESETS = {
    "General", "Song", "Warrior", "Paladin", "Hunter", "Rogue", "Priest",
    "Death Knight", "Shaman", "Mage", "Warlock",
    "Monk", "Druid", "Demon Hunter", "Evoker",
}

local function KnownCats()
    local seen, list = {}, {}
    for _, c in ipairs(CAT_PRESETS) do seen[c] = true table.insert(list, c) end
    for _, set in pairs(SETS) do
        -- 2.19.0 Katalog 2.0: one set serves all languages;
        -- the old per-language skip is obsolete
        local c = set.cat
        if c and c ~= "" and not seen[c] then
            seen[c] = true
            table.insert(list, c)
        end
    end
    return list
end

local function ToggleCatMenu()
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    -- 2.18.63: menu shows localized labels; selection maps back to
    -- the internal English cat value (set.cat stays "Hunter" etc.)
    local cats = KnownCats()
    local labels = {}
    for _, c in ipairs(cats) do table.insert(labels, CatLabel(c)) end
    MenuPopup(widgets.catBtn, "catMenu", labels, CatLabel(set.cat or "General"),
        function(label) PickCat(CatFromLabel(label, cats)) end,
        function(label) return CatTintOf(CatFromLabel(label, cats)) end)
end

local function FilterPick(label)
    -- Careful: "(cat == "All") and nil or cat" does NOT work (and-or
    -- trap: nil is falsy, "All" would be set as the filter ->
    -- 0/42 display)
    -- 2.18.63: parameter is the localized LABEL; map back to value.
    if label == T("all") then
        catFilter = nil
    else
        catFilter = CatFromLabel(label, KnownCats())
    end
    widgets.filterBtn:SetText(catFilter and CatLabel(catFilter) or T("all"))
    setPage = 1
    RefreshSetList()
end

local function ToggleFilterMenu()
    local entries = { T("all") }
    for _, c in ipairs(KnownCats()) do table.insert(entries, CatLabel(c)) end
    -- "all" stays neutral (nil tint): CatFromLabel("Alle") has no match
    -- and passes it through raw, so CatTintOf returns nil as before.
    local cats = KnownCats()
    MenuPopup(widgets.filterBtn, "filterMenu", entries, catFilter and CatLabel(catFilter) or T("all"),
        FilterPick,
        function(label) return CatTintOf(CatFromLabel(label, cats)) end)
end

-- 2.19.1 Catalog 2.0: language filter for the line list. Cycles
-- De <-> En; nil (= active UI tag) behaves like the tag it shows.
local function CurrentLang()
    return msgLang or RPProc_LangTag()
end

local function RefreshLangBtn()
    if widgets.poolLangBtn then widgets.poolLangBtn:SetText(CurrentLang()) end
end

local function ToggleLang()
    if CurrentLang() == "De" then
        msgLang = "En"
    else
        msgLang = "De"
    end
    selectedMsg = nil
    msgPage = 1
    RefreshLangBtn()
    RefreshMessages()
end

local function NewMsg()
    local set = selectedSet and SETS[selectedSet]
    if not set then return end
    local text = Trim(widgets.msgEditBox:GetText())
    if text == "" then text = "New line" end
    -- 2.19.0 Katalog 2.0: the new line goes into the pool of the
    -- ACTIVE UI language (created on demand via WritablePoolOf)
    -- 2.20.0 Catalog 3.0: with an active mode filter the new line
    -- becomes an object carrying that mode flag
    local pool = WritablePoolOf(set)
    if msgModeFilter then
        table.insert(pool, { text = text, mode = msgModeFilter })
    else
        table.insert(pool, text)
    end
    selectedMsg = table.getn(pool)
    -- 2.20.0: page within the FILTERED view (shown position),
    -- not the raw pool index
    local vis = 0
    for i = 1, selectedMsg do
        local e = pool[i]
        if LineTextOf(e) and LineShown(e) then vis = vis + 1 end
    end
    msgPage = math.max(1, math.ceil(vis / MSGS_PER_PAGE))
    widgets.msgEditBox:SetText("")
    RefreshDetail()
    RefreshMessages()
    RefreshSetList()
end

local function DeleteMsg()
    local set = selectedSet and SETS[selectedSet]
    if not set or not selectedMsg then return end
    local pool = PoolOf(set)
    if not pool then return end -- set has no line pool (yet)
    table.remove(pool, selectedMsg)
    selectedMsg = nil
    RefreshMessages()
    RefreshDetail()
    RefreshSetList()
end

local function SaveMsg()
    local set = selectedSet and SETS[selectedSet]
    if not set or not selectedMsg then return end
    local pool = PoolOf(set)
    if not pool then return end
    local text = Trim(widgets.msgEditBox:GetText())
    if text ~= "" then
        -- 2.20.0: keep object lines as objects (only the text
        -- changes, the flags survive); strings stay strings
        local e = pool[selectedMsg]
        if type(e) == "table" then e.text = text else pool[selectedMsg] = text end
    end
    widgets.msgEditBox:ClearFocus()
    RefreshMessages()
end

local function SelectMsg(idx)
    selectedMsg = idx
    local set = selectedSet and SETS[selectedSet]
    local pool = PoolOf(set)
    if pool and pool[idx] then
        -- 2.20.0: line may be an object -> show its text
        widgets.msgEditBox:SetText(LineTextOf(pool[idx]) or "")
    end
    RefreshMessages()
end

---------------------------------------------------------------------
-- Build the window
---------------------------------------------------------------------

-- 2.18.18: serial for unique frame names. A rebuild (after
-- /rpp uilang) must NOT call CreateFrame with a name that already
-- exists - depending on the client that throws or returns nil and
-- leaves a zombie frame with a live X button (bug report 05.12.
-- 12:01: RPProcUI.lua:1041 attempt to index upvalue 'frame').
local frameSerial = 0

local function BuildFrame()
    -- 2.13.1: create the frame with the BackdropTemplate. Modern
    -- clients only grant SetBackdrop through this template; old/custom
    -- clients silently ignore unknown templates. pcall lid against
    -- exotic failures, otherwise plain as before.
    -- 2.18.18: unique name per build (see frameSerial above).
    frameSerial = frameSerial + 1
    local frameName = "RPProcUIFrame" .. frameSerial
    local okF, f = pcall(CreateFrame, "Frame", frameName, UIParent, "BackdropTemplate")
    if not (okF and f) then
        f = CreateFrame("Frame", frameName, UIParent)
    end
    if not f then
        error("CreateFrame returned no frame (name: " .. frameName .. ")")
    end
    frame = f
    frame:SetWidth(950)
    frame:SetHeight(485)
    frame:SetPoint("CENTER", UIParent, "CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetClampedToScreen(true)
    -- 2.17.2: side-by-side polish (user comparison crafting left /
    -- RPProc right): 1) border thinner/more ornamental -> edgeSize
    -- 16 -> 12. 2) background slightly translucent like the crafting
    -- window -> base alpha 1.0 -> 0.9 (subtle, not the old veil).
    -- 3) button gold frames more visible (separate block below,
    -- 2px instead of 1px, brighter gold).
    -- 2.18.0: window base tone to the eyedropper interface color
    -- #1b1612 (RGB 27,22,18 / 255) instead of black.
    MakeBG(frame, 0.106, 0.086, 0.071, 0.9)
    if frame.SetBackdrop then
        pcall(frame.SetBackdrop, frame, {
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12,
            insets = { left = 4, right = 4, top = 4, bottom = 4 },
        })
        if frame.SetBackdropColor then frame:SetBackdropColor(1, 1, 1, 1) end
        if frame.SetBackdropBorderColor then frame:SetBackdropBorderColor(1, 0.78, 0.25, 1) end
    end
    frame:EnableKeyboard(false)
    -- 2.18.18: keep UISpecialFrames clean: remove ALL of our old
    -- frame names (any serial, plus the pre-2.18.18 literal name),
    -- then insert the current one. Stale names would make ESC call
    -- Hide() on a nil global (error on ESC press).
    for i = table.getn(UISpecialFrames), 1, -1 do
        if UISpecialFrames[i] and string.find(UISpecialFrames[i], "^RPProcUIFrame") then
            tremove(UISpecialFrames, i)
        end
    end
    tinsert(UISpecialFrames, frameName) -- ESC closes the window

    -- Title + close
    -- Title (2.13.2): back to the proven old position top left. The
    -- golden header plate showed neither ornament nor title text on
    -- the custom client in two iterations -> experiment ended, the
    -- dialog frame is the real win.
    -- (2.18.10 cleanup: the unused experiment locals header/tw
    --  and the closeBtn reference removed.)
    MakeLabel(frame, "RPProc Editor " .. RPProcUI_VERSION, 15, -12, F_LARGE)
    -- 2.18.18: guard against a nil upvalue (zombie frame after a
    -- failed rebuild) - never throw from a click handler.
    MakeButton(frame, "X", 26, 909, -10, function() if frame then frame:Hide() end end)

    -- Config row
    MakeLabel(frame, T("global_cooldown"), 15, -40)
    MakeButton(frame, "-5s", 40, 152, -40, function()
        CFG.cooldown = Clamp((CFG.cooldown or 0) - 5, 0, 120) RefreshConfig() end)
    widgets.cdVal = MakeLabel(frame, "-", 197, -40, F_GREEN)
    widgets.cdVal:SetJustifyH("CENTER")
    widgets.cdVal:SetWidth(56)
    MakeButton(frame, "+5s", 40, 258, -40, function()
        CFG.cooldown = Clamp((CFG.cooldown or 0) + 5, 0, 120) RefreshConfig() end)

    MakeLabel(frame, T("global_chance"), 310, -40)
    MakeButton(frame, "-10", 34, 425, -40, function()
        CFG.globalChance = Clamp((CFG.globalChance or 100) - 10, 0, 100) RefreshConfig() end)
    widgets.gcVal = MakeLabel(frame, "-", 463, -40, F_GREEN)
    widgets.gcVal:SetJustifyH("CENTER")
    widgets.gcVal:SetWidth(50)
    MakeButton(frame, "+10", 34, 517, -40, function()
        CFG.globalChance = Clamp((CFG.globalChance or 100) + 10, 0, 100) RefreshConfig() end)

    widgets.debugBtn = MakeButton(frame, T("debug"), 84, 651, -40, function()
        CFG.debug = not CFG.debug RefreshConfig() end)

    -- 2.12.6: reseed button (engine 2.9.7: RPProc_Reseed())
    widgets.reseedBtn = MakeButton(frame, T("reseed"), 80, 567, -40, function()
        if not RPProc_Reseed then
            DEFAULT_CHAT_FRAME:AddMessage("RPProcUI [error]: reseed not available, engine 2.9.7+ required")
            return
        end
        -- 3.5.1: after an aborted logout the aliases can be nil
        if RPProcDB.sets == nil and RPProc_Rebind then RPProc_Rebind() end
        local n = RPProc_Reseed()
        -- reset the view to the new data (instead of closing the UI)
        selectedSet = nil
        selectedMsg = nil
        setPage = 1
        msgPage = 1
        RefreshAll()
        DEFAULT_CHAT_FRAME:AddMessage("RPProc: seed re-imported: " .. n .. " sets overwritten. Own sets untouched.")
    end)
    AddTip(widgets.reseedBtn, T("tip_reseed"), T("tip_reseed_body"), T("tip_reseed_ex"))

    -- 2.18.64: reset button (engine 2.9.17 /rpp reset sets, mirrored
    -- as a button): deletes ALL sets incl. self-made, re-imports the
    -- seed, keeps config. Same y-column as reseed, one row below.
    widgets.resetBtn = MakeButton(frame, T("reset"), 80, 567, -66, function()
        if not RPProc_Reseed then
            DEFAULT_CHAT_FRAME:AddMessage("RPProcUI [error]: reset not available, engine 2.9.7+ required")
            return
        end
        -- 3.5.1: after an aborted logout the aliases can be nil
        if RPProcDB.sets == nil and RPProc_Rebind then RPProc_Rebind() end
        -- clear IN PLACE (not RPProcDB.sets = {}): the UI's local SETS
        -- reference is only re-bound on login/reload (SVSync), replacing
        -- the table would leave the editor on the stale old one.
        for k in pairs(RPProcDB.sets) do RPProcDB.sets[k] = nil end
        local n = RPProc_Reseed()
        selectedSet = nil
        selectedMsg = nil
        setPage = 1
        msgPage = 1
        RefreshAll()
        DEFAULT_CHAT_FRAME:AddMessage("RPProc: sets reset: " .. n .. " seed sets loaded; own sets deleted; config kept.")
    end)
    AddTip(widgets.resetBtn, T("tip_reset"), T("tip_reset_body"), T("tip_reset_ex"))

    -- 3.6.0 (engine): base file button (next to the [X] close button,
    -- top right): INFO ONLY - the base (Alliance / Horde) is
    -- AUTO-DETECTED from this character's faction on every login
    -- (Kanon 415). Clicking just re-reads and prints the value.
    local BaseLabel = function()
        if RPProc_GetBase() == "horde" then
            return T("base") .. ": " .. T("base_horde")
        end
        return T("base") .. ": " .. T("base_alliance")
    end
    widgets.baseBtn = MakeButton(frame, BaseLabel(), 96, 779, -10, function()
        -- 3.6.0: info only, the faction decides
        widgets.baseBtn:SetText(BaseLabel())
        DEFAULT_CHAT_FRAME:AddMessage("RPProc: base is auto-detected from this"
            .. " character's faction (current: " .. RPProc_GetBase() .. ").")
    end)
    AddTip(widgets.baseBtn, T("tip_base"), T("tip_base_body"), T("tip_base_ex"))

    widgets.powerBtn = MakeButton(frame, T("addon"), 100, 835, -40, function()
        CFG.enabled = not CFG.enabled RefreshConfig() end)

    -- 2.12.7: whisper mode toggle (engine 2.9.9): sits between Debug
    -- and Addon. ON = instead of the line, procs play a line from the
    -- language-tagged emote pool ("Whisper Emotes@General#De"/"...#En", engine
    -- 2.9.18) via the EMOTE channel (chat window only, no speech
    -- bubble) - RP muted instead of silent.
    widgets.whisperBtn = MakeButton(frame, T("whisper") .. ": " .. T("on"), 92, 739, -40, function()
        CFG.whisper = not CFG.whisper RefreshConfig() end)
    AddTip(widgets.whisperBtn, T("tip_whisper"), T("tip_whisper_body"), T("tip_whisper_ex"))

    ------------------- Left column: set list -------------------
    widgets.setCountLbl = MakeLabel(frame, T("sets") .. ":", 15, -73, F_NORMAL)
    widgets.filterBtn = MakeButton(frame, T("all"), 95, 110, -73, ToggleFilterMenu)
    widgets.newSetBox = MakeEditBox(frame, 140, 15, -98)
    MakeButton(frame, T("new"), 46, 160, -99, NewSet)

    for i = 1, SETS_PER_PAGE do
        local row = MakeButton(frame, "", 190, 15, -126 - (i - 1) * 22, function(self)
            if self.key then SelectSet(self.key) end
        end, "LEFT")
        row:SetHeight(20)
        setRows[i] = row
    end

    MakeButton(frame, "<<", 34, 15, -452, function() DoSetPage(-1) end)
    widgets.setPageLbl = MakeLabel(frame, "-", 60, -452, F_HIGH)
    MakeButton(frame, ">>", 34, 170, -452, function() DoSetPage(1) end)

    ------------------- Right column: details -------------------
    widgets.setNameLbl = MakeLabel(frame, "", 230, -68, F_LARGE)
    widgets.setNameLbl:SetTextColor(1.0, 0.82, 0.0)

    -- 2.18.20: Test button removed (user request). Its spot now
    -- carries the App Language dropdown (moved from the config row).
    -- 2.18.22: label "App Sprache:" left of the dropdown button;
    -- the button itself now only shows the current value
    -- 2.18.24: label right-aligned, anchored to the button's left edge
    -- (grows leftwards), so every language keeps the same 8px gap
    -- 2.18.25: fix: TOPRIGHT anchor is relative to the frame's RIGHT
    -- edge (frame width 950), so the right edge at x=827 is offset -123
    local appLangLbl = frame:CreateFontString(nil, "OVERLAY")
    appLangLbl:SetPoint("TOPRIGHT", -123, -71)
    if appLangLbl.SetFontObject then appLangLbl:SetFontObject(F_NORMAL) end
    appLangLbl:SetJustifyH("RIGHT")
    appLangLbl:SetText(T("app_lang_label"))
    -- 2.18.23: button sized/aligned to the Addon On/Off toggle (100 @835)
    widgets.appLangBtn = MakeButton(frame, AppLangLabel(), 100, 835, -66,
        ToggleAppLangMenu)
    AddTip(widgets.appLangBtn, T("tip_applang"), T("tip_applang_body"))
    -- 2.18.20: Delete Set moved to the bottom right, directly
    -- below the Save button.
    widgets.delBtn = MakeButton(frame, T("delete_set"), 105, 830, -452, DeleteSet)

    -- Chance (2.18.52: "Proc Chance:", controls aligned to the
    -- 2nd toggle column x=370 like the label/control pattern)
    MakeLabel(frame, T("chance"), 230, -100)
    MakeButton(frame, "-", 24, 370, -100, function() ChangeChance(-5) end)
    widgets.chanceLbl = MakeLabel(frame, "-", 398, -100, F_GREEN)
    widgets.chanceLbl:SetJustifyH("CENTER")
    widgets.chanceLbl:SetWidth(45)
    MakeButton(frame, "+", 24, 445, -100, function() ChangeChance(5) end)

    -- 2.22.0: uniform 2-column label/value grid on the right side
    -- (labels at x 510/780, values at 620/855 - one look, same gaps):
    -- -128 Zauber | Kategorie, -153 Sprache | Sprach-ID,
    -- -177 Kanal (Standard) (was at 780/855, now aligned under the
    -- Sprache row; the mode row it replaced is gone with set.mode).
    -- 3.1.0: set.channel REMOVED; the -177 row is the per-set proc
    -- cooldown now, styled like the chance row (-5s | value | +5s)
    widgets.cdLbl = MakeLabel(frame, T("set_cooldown"), 510, -177)
    widgets.cdMinusBtn = MakeButton(frame, "-5s", 40, 620, -177,
        function() ChangeSetCooldown(-5) end)
    widgets.cdSetLbl = MakeLabel(frame, "-", 668, -177, F_GREEN)
    widgets.cdSetLbl:SetJustifyH("CENTER")
    widgets.cdSetLbl:SetWidth(90)
    widgets.cdPlusBtn = MakeButton(frame, "+5s", 40, 766, -177,
        function() ChangeSetCooldown(5) end)

    -- Toggles (2 per row)
    widgets.macroLbl = MakeLabel(frame, T("macro"), 510, -203)
    -- 2.18.27: macro box shrunk and moved onto the spell-ID column (640)
    -- 2.18.28: widened again, right edge flush with the language-ID
    -- field (855 + 80 = 935), so width 935 - 640 = 295
    widgets.macroBox = MakeEditBox(frame, 315, 620, -201)
    -- 2.18.50: tooltip explaining that this line goes into an
    -- ingame macro (one click = select all, then Ctrl+C).
    -- 2.28.0: tooltip is DYNAMIC - song sets swap it to the bard
    -- explanation (tipKey is set in the set refresh above).
    widgets.macroBox.tipKey = "tip_macro"
    do
        local mb = widgets.macroBox
        mb:SetScript("OnEnter", function(self)
            HoverBG(self)
            if not GameTooltip then return end
            local k = self.tipKey or "tip_macro"
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(T(k), 1, 0.82, 0)
            GameTooltip:AddLine(T(k .. "_body"), 1, 1, 1, 1)
            GameTooltip:AddLine(T(k .. "_ex"), 0.4, 0.9, 0.4, 1)
            GameTooltip:Show()
        end)
        mb:SetScript("OnLeave", function(self)
            BaseBG(self)
            if GameTooltip then GameTooltip:Hide() end
        end)
    end
    widgets.macroBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    -- Clipboard substitute: WoW has NO clipboard API. One click
    -- selects the complete macro text, then Ctrl+C is enough.
    widgets.macroBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)

    widgets.tglSelfCast = MakeButton(frame, "", 130, 230, -128, function() ToggleField("selfCast") end, "LEFT")
    AddTip(widgets.tglSelfCast, T("tip_self"), T("tip_self_body"), T("tip_self_ex"))
    widgets.tglAllowSelf = MakeButton(frame, "", 130, 370, -128, function() ToggleField("allowSelf") end, "LEFT")
    AddTip(widgets.tglAllowSelf, T("tip_allow_self"), T("tip_allow_self_body"), T("tip_allow_self_ex"))
    widgets.tglPetReq = MakeButton(frame, "", 130, 230, -153, function() ToggleField("petRequired") end, "LEFT")
    AddTip(widgets.tglPetReq, T("tip_pet_req"), T("tip_pet_req_body"), T("tip_pet_req_ex"))
    widgets.tglPetFor = MakeButton(frame, "", 130, 370, -153, function() ToggleField("petForbidden") end, "LEFT")
    AddTip(widgets.tglPetFor, T("tip_pet_for"), T("tip_pet_for_body"), T("tip_pet_for_ex"))
    -- 3.1.1: preferTarget toggle on the freed -177 row (left column,
    -- the cooldown widget sits on the right side of the same row)
    widgets.tglPreferTarget = MakeButton(frame, "", 130, 230, -177, function() ToggleField("preferTarget") end, "LEFT")
    AddTip(widgets.tglPreferTarget, T("tip_prefer"), T("tip_prefer_body"), "")
    -- 3.2.0: song mode toggle next to preferTarget (same row)
    -- below, left column (free spot next to the macro row)
    -- 2.21.0 Catalog 3.0: set-level Tot/Tier toggles REMOVED from the
    -- detail view. allowDead/excludeAnimals are LINE flags now (flag
    -- row below, see 2.21.2). The engine still honors old set values
    -- as inherit defaults (legacy), /rpp opt can still change them.

    -- spell + language
    widgets.spellLbl = MakeLabel(frame, T("spell_id"), 510, -128)
    widgets.spellBox = MakeEditBox(frame, 130, 620, -128)
    -- 2.18.45: EditBoxes in the toggle rows trimmed to button height
    -- (22px) so the right column keeps the same visual rhythm
    widgets.spellBox:SetHeight(22)
    -- 2.18.36: left-justify so long spell names don't scroll to the
    -- end on refresh (EditBox default is centered/right view)
    if widgets.spellBox.SetJustifyH then widgets.spellBox:SetJustifyH("LEFT") end
    -- 2.18.35: tooltip on the spell-ID field (ANCHOR_RIGHT like all tips)
    AddTip(widgets.spellBox, T("tip_spell_id"), T("tip_spell_id_body"), T("tip_spell_id_ex"))
    widgets.spellBox:SetScript("OnTabPressed", SaveSpell)
    widgets.spellBox:SetScript("OnEnterPressed", function(self) SaveSpell() self:ClearFocus() end)
    widgets.langLbl = MakeLabel(frame, T("language"), 510, -153)
    widgets.langBtn = MakeButton(frame, "", 130, 620, -153, ToggleLangMenu)
    -- Free language ID (Forever client): only 6 = Dwarvish and
    -- 7 = Common are verified. Further IDs are found via
    -- /rpp langtest <ID>. The field shows/edits the raw ID of the
    -- set (empty = default).
    widgets.langIDLbl = MakeLabel(frame, T("lang_id"), 780, -153)
    widgets.langIDBox = MakeEditBox(frame, 80, 855, -153)
    widgets.langIDBox:SetHeight(22)
    if widgets.langIDBox.SetNumeric then widgets.langIDBox:SetNumeric(true) end
    widgets.langIDBox:SetScript("OnEnterPressed", function(self)
        local set = selectedSet and SETS[selectedSet]
        if set then
            set.language = tonumber(Trim(self:GetText())) -- empty -> nil = default
        end
        self:ClearFocus()
        RefreshDetail()
    end)
    AddTip(widgets.langIDBox, T("tip_lang_id"), T("tip_lang_id_body"), T("tip_lang_id_ex"))

    widgets.catLbl = MakeLabel(frame, T("cat"), 780, -128)
    widgets.catBtn = MakeButton(frame, "", 80, 855, -128, ToggleCatMenu)

    ------------------- Lines -------------------
    -- 2.18.26: "Zeilen - Standard (x):" label removed; the Lines-pool
    -- button now sits in its spot (left, same row as the pager)
    widgets.msgPageLbl = MakeLabel(frame, "-", 785, -244, F_HIGH)
    MakeButton(frame, "<<", 34, 863, -236, function() DoMsgPage(-1) end)
    MakeButton(frame, ">>", 34, 901, -236, function() DoMsgPage(1) end)

    -- 2.20.0 Catalog 3.0: display filter of the line list
    -- (all -> friend -> enemy). Lines carry their own mode flag;
    -- the filter only narrows the view (and sets the mode of a NEW
    -- line). Deleting/saving always works on the REAL pool index.
    widgets.poolBtn = MakeButton(frame, string.format(T("lines_btn"), T("all")), 200, 230, -236, function()
        if msgModeFilter == nil then msgModeFilter = "friend"
        elseif msgModeFilter == "friend" then msgModeFilter = "enemy"
        else msgModeFilter = nil end
        selectedMsg = nil
        msgPage = 1
        RefreshMessages()
    end)
    AddTip(widgets.poolBtn, T("tip_pool"), T("tip_pool_body"), T("tip_pool_ex"))

    -- 2.19.1 Catalog 2.0: language filter for the line list (right of
    -- the friend/enemy pool switch). Shows De or En, cycling on click.
    -- NOTE: NOT widgets.langBtn - that name is taken by the set
    -- language dropdown (set.language) in the detail view.
    widgets.poolLangBtn = MakeButton(frame, CurrentLang(), 60, 438, -236, ToggleLang)
    AddTip(widgets.poolLangBtn, T("tip_lang"), T("tip_lang_body"), T("tip_lang_ex"))

    for i = 1, MSGS_PER_PAGE do
        local row = MakeButton(frame, "", 700, 230, -262 - (i - 1) * 21, function(self)
            if self.idx then SelectMsg(self.idx) end
        end, "LEFT")
        row:SetHeight(20)
        msgRows[i] = row
    end

    -- Line edit box + actions
    widgets.msgEditBox = MakeEditBox(frame, 567, 230, -424)
    widgets.msgEditBox:SetScript("OnEnterPressed", function(self) SaveMsg() self:ClearFocus() end)
    -- 2.18.12: action buttons as widget refs so RefreshMessages can
    -- disable them together with the edit box when "no set selected".
    widgets.saveBtn   = MakeButton(frame, T("save"), 105, 830, -424, SaveMsg)
    widgets.addMsgBtn = MakeButton(frame, T("add"), 100, 230, -452, NewMsg)
    widgets.delMsgBtn = MakeButton(frame, T("delete"), 70, 335, -452, DeleteMsg)

    -- 2.12.4: {ziel} placeholder button (for non-programmers)
    -- 2.18.12: as widget ref, see the dis/enable in RefreshMessages
    widgets.zielBtn = MakeButton(frame, "{ziel}", 70, 415, -452, function()
        widgets.msgEditBox:Insert("{ziel}")
    end)
    AddTip(widgets.zielBtn, T("tip_ziel"), T("tip_ziel_body"), T("tip_ziel_ex"))

    -- 2.18.11: {me} placeholder button (user request), directly to
    -- the right of {ziel}. At proc time the engine replaces {me}
    -- with the name of your OWN character (UnitName("player")).
    local meBtn = MakeButton(frame, "{me}", 70, 490, -452, function()
        widgets.msgEditBox:Insert("{me}")
    end)
    widgets.meBtn = meBtn
    AddTip(meBtn, T("tip_me"), T("tip_me_body"), T("tip_me_ex"))

    -- 2.22.0 Catalog 3.0: LINE FLAG ROW as its own row between the
    -- line list and the edit box (list shrank 7 -> 6 rows for it).
    -- ONE grammar everywhere: booleans as [x]/[ ] (like the set
    -- toggles), enums as "Label: Wert". String lines show the
    -- inherited values; clicking wraps the line into an object.
    widgets.flagModeBtn = MakeButton(frame, T("lf_mode") .. ": " .. T("lf_both"), 130, 230, -396, CycleLineMode)
    AddTip(widgets.flagModeBtn, T("tip_lf_mode"), T("tip_lf_mode_body"), "")
    widgets.flagTgtBtn = MakeButton(frame, T("lf_target") .. ": " .. T("all"), 130, 370, -396, CycleLineTarget)
    AddTip(widgets.flagTgtBtn, T("tip_lf_tgt"), T("tip_lf_tgt_body"), "")
    widgets.flagChBtn = MakeButton(frame, T("lf_channel") .. ": SAY", 130, 510, -396, CycleLineChannel)
    AddTip(widgets.flagChBtn, T("tip_lf_ch"), T("tip_lf_ch_body"), "")
    widgets.flagDeadBtn = MakeButton(frame, "|cffff6666[ ]|r " .. T("lf_dead"), 130, 650, -396, ToggleLineDead)
    AddTip(widgets.flagDeadBtn, T("tip_lf_dead"), T("tip_lf_dead_body"), "")
    widgets.flagAnimalBtn = MakeButton(frame, "|cffff6666[ ]|r " .. T("lf_anim"), 130, 790, -396, ToggleLineAnimal)
    AddTip(widgets.flagAnimalBtn, T("tip_lf_anim"), T("tip_lf_anim_body"), "")

    -- 2.22.0: LINE FLAG ROW moved to the LINES area (own row under
    -- the list, see the lines section below). Nothing here anymore.

    RefreshAll()
end

---------------------------------------------------------------------
-- Toggle (slash target of RPProc.lua: /rpp ui)
---------------------------------------------------------------------

-- 2.18.17 M0.7: called by the engine after /rpp uilang changed the
-- language. Drops the built frame so the next /rpp ui rebuilds all
-- widgets with the new texts (keeps selectedSet state in mind: the
-- selection resets, that is acceptable for a language switch).
function RPProcUI_Invalidate()
    if frame then
        frame:Hide()
        frame = nil
        selectedSet = nil
        selectedMsg = nil
        -- 2.18.21: clear the widget cache! MenuPopup creates its
        -- popup menus LAZILY and caches them in this table. After a
        -- rebuild those cached menus are still CHILDREN OF THE OLD,
        -- now hidden frame -> the new buttons opened an invisible
        -- menu = "button has no function" (bug report 05.12., app
        -- language dropdown after switching Auto -> English).
        -- BuildFrame re-creates and re-assigns every widget anyway;
        -- the menus are rebuilt lazily, parented to the NEW frame.
        for k in pairs(widgets) do widgets[k] = nil end
    end
end

function RPProcUI_Toggle()
    if not frame then
        local ok, err = pcall(BuildFrame)
        if ok then
            DEFAULT_CHAT_FRAME:AddMessage("RPProcUI " .. RPProcUI_VERSION .. " loaded (/run print(RPProcUI_VERSION) to check)")
        end
        if not ok then
            DEFAULT_CHAT_FRAME:AddMessage("RPProc [error]: UI build failed: " .. tostring(err))
            -- 2.18.18: hide a possible half-built zombie frame before
            -- dropping the reference, so no live widgets remain on
            -- screen with a nil 'frame' upvalue.
            if frame then
                pcall(function() frame:Hide() end)
                frame = nil
            end
            return
        end
    end
    if frame:IsShown() then
        frame:Hide()
    else
        -- 2.18.12: on open, automatically select the first (possibly
        -- filtered) set. Never again a visible but inactive line row
        -- without a selection.
        if not selectedSet then
            local keys = SortedSetNames()
            if catFilter then
                local f = {}
                for _, k in ipairs(keys) do
                    if CatOf(k) == catFilter then table.insert(f, k) end
                end
                keys = f
            end
            if table.getn(keys) > 0 then
                selectedSet = keys[1]
                selectedMsg = nil
                msgPage = 1
            end
        end
        RefreshAll()
        frame:Show()
    end
end
