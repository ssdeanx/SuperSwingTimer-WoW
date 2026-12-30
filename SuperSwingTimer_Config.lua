---@diagnostic disable: undefined-field
local _, ns = ...

local CreateFrame = CreateFrame
local UIParent = UIParent
local ColorPickerFrame = ColorPickerFrame
local GameTooltip = GameTooltip
local C_Timer = C_Timer
local BackdropTemplateMixin = BackdropTemplateMixin
local rawStrtrim = strtrim
local rawUnitClass = UnitClass

---@param text SSTLuaValue?
---@return string
local function SafeTrim(text)
    local s = tostring(text or "")
    if type(rawStrtrim) == "function" then
        return rawStrtrim(s)
    end
    return s:match("^%s*(.-)%s*$") or s
end

-- ============================================================
-- Visual Theme (logo.jpeg: black field, white/silver, signal red;
-- lime-green only as a rare pass/state cue)
-- ============================================================
local LOGO_128_PATH = "Interface\\AddOns\\SuperSwingTimer\\Media\\Logo_128.tga"
local LOGO_64_PATH = "Interface\\AddOns\\SuperSwingTimer\\Media\\Logo_64.tga"

local DASHBOARD_WIDTH = 860
local DASHBOARD_HEIGHT = 1080
local HEADER_HEIGHT = 64
local SIDEBAR_WIDTH = 196
local CONTENT_PADDING_X = 16
local CONTENT_PADDING_TOP = 12
local ROW_GAP = 6
local SECTION_GAP = 10
local SECTION_TOP_GAP = 16
local SCROLLBAR_GUTTER = 28

local SST_THEME = {
    bgOuter       = { 0.020, 0.020, 0.021, 0.99 }, -- #050505 logo black field
    bgSidebar     = { 0.035, 0.035, 0.037, 0.99 }, -- #090909 sidebar black
    bgHeader      = { 0.055, 0.055, 0.058, 1.00 }, -- #0E0E0F header charcoal
    bgCard        = { 0.070, 0.070, 0.073, 0.98 }, -- #121212 card surface
    bgCardHover   = { 0.120, 0.120, 0.124, 0.99 }, -- #1F1F20 hover surface
    bgCardActive  = { 0.240, 0.038, 0.030, 0.98 }, -- #3D0A08 active red-tinted card
    bgInput       = { 0.028, 0.028, 0.030, 1.00 }, -- #070707 recessed input
    bgPillOn      = { 0.330, 0.050, 0.040, 1.00 }, -- #540D0A ON pill fill
    borderSubtle  = { 0.260, 0.260, 0.265, 1.00 }, -- #424243 hairline outline
    borderBronze  = { 0.500, 0.500, 0.502, 0.98 }, -- #808080 logo silver bevel
    borderActive  = { 0.880, 0.125, 0.000, 1.00 }, -- #E02000 logo signal red
    accentLime    = { 0.880, 0.125, 0.000, 1.00 }, -- #E02000 logo signal red (primary accent)
    accentAzure   = { 0.880, 0.125, 0.000, 1.00 }, -- legacy key retained; maps to logo red
    accentGreen   = { 0.640, 0.750, 0.000, 1.00 }, -- #A3BF00 rare pass/unlocked cue only
    accentRed     = { 0.880, 0.125, 0.000, 1.00 }, -- #E02000 logo signal red
    accentGold    = { 1.000, 0.820, 0.200, 1.00 }, -- #FFD133 notice gold (rare)
    textPrimary   = { 0.960, 0.960, 0.960, 1.00 }, -- #F5F5F5 logo white
    textSecondary = { 0.750, 0.750, 0.750, 1.00 }, -- #BFBFBF logo silver
    textMuted     = { 0.520, 0.520, 0.520, 1.00 }, -- #858585 muted grey
}

local FLAT_BACKDROP = {
    bgFile   = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    tile     = false,
    edgeSize = 1,
    insets   = { left = 0, right = 0, top = 0, bottom = 0 },
}

local TEXTURE_LAYER_OPTIONS = {
    { label = "Background", value = "BACKGROUND" },
    { label = "Border",     value = "BORDER" },
    { label = "Artwork",    value = "ARTWORK" },
    { label = "Overlay",    value = "OVERLAY" },
}

local INDICATOR_BLEND_OPTIONS = {
    { label = "Glow (ADD)",      value = "ADD" },
    { label = "Opaque (BLEND)",  value = "BLEND" },
}

local TWIST_PADDING_MODE_OPTIONS = {
    { label = "Dynamic (Latency)", value = "Dynamic" },
    { label = "Fixed (ms)",        value = "Fixed" },
    { label = "None",              value = "None" },
}

local COOLDOWN_HUD_VISIBILITY_OPTIONS = {
    { label = "Always",             value = "always" },
    { label = "In Combat",          value = "combat" },
    { label = "Combat or Target",   value = "combat_target" },
}

local COMBO_POINT_STYLE_OPTIONS = {
    { label = "Segments (5)",     value = "segments" },
    { label = "Pips (count)",     value = "pips" },
    { label = "Bar (0-5)",        value = "bar" },
}

local TEXTURE_BROWSER_CATEGORY_CHOICES = {
    { label = "All",        value = "All" },
    { label = "Shapes",     value = "WeakAuras" },
    { label = "Textures",   value = "ElvUI" },
    { label = "Platynator", value = "Platynator" },
}

local WEAVE_FAMILY_META = {
    LB  = { label = "Lightning Bolt (LB)",  desc = "Track Lightning Bolt casts for spellweave markers." },
    CL  = { label = "Chain Lightning (CL)", desc = "Track Chain Lightning casts for spellweave markers." },
    HW  = { label = "Healing Wave (HW)",    desc = "Track Healing Wave casts for weave markers." },
    LHW = { label = "Lesser Healing Wave",  desc = "Track Lesser Healing Wave casts for weave markers." },
    CH  = { label = "Chain Heal (CH)",      desc = "Track Chain Heal casts for weave markers." },
}

local BAR_COLOR_KEYS = { "mh", "oh", "ranged" }

local CLASS_LABELS = {
    WARRIOR = "Warrior",
    PALADIN = "Paladin",
    HUNTER  = "Hunter",
    SHAMAN  = "Shaman",
    ROGUE   = "Rogue",
    DRUID   = "Druid",
}

local BUFF_SIZE_KEYS = {
    WARRIOR = "warriorBuffIconSize",
    PALADIN = "paladinBuffIconSize",
    HUNTER  = "hunterBuffIconSize",
    SHAMAN  = "shamanBuffIconSize",
    ROGUE   = "rogueBuffIconSize",
    DRUID   = "druidBuffIconSize",
}

local panel
local textureBrowserFrame
local testTimer

-- ============================================================
-- Low-level frame & DB helpers
-- ============================================================
---@return string
local function GetFontPath()
    if ns.GetDefaultFont then
        local font = ns.GetDefaultFont()
        if font then return font end
    end
    return (rawget(_G, "STANDARD_TEXT_FONT") --[[@as string?]]) or "Fonts\\FRIZQT__.TTF"
end

---@param fs (FontString|EditBox)?
---@param size number?
---@param flags string?
local function ApplyFont(fs, size, flags)
    if not fs or not fs.SetFont then return end
    fs:SetFont(GetFontPath(), size or 12, flags or "")
end

---@param template string?
---@return string?
local function GetOptionalBackdropTemplate(template)
    if template and template ~= "" then
        return template
    end
    if not BackdropTemplateMixin then
        return nil
    end
    return "BackdropTemplate"
end

---@param frameType string
---@param name string?
---@param parent table?
---@param template string?
---@return Frame
local function CreateOptionalBackdropFrame(frameType, name, parent, template)
    return CreateFrame(frameType, name, parent, GetOptionalBackdropTemplate(template))
end

---@param frame Frame?
---@param bgColor number[]?
---@param borderColor number[]?
local function PaintFlatBox(frame, bgColor, borderColor)
    if not frame then return end
    if frame.SetBackdrop then
        frame:SetBackdrop(FLAT_BACKDROP)
        if bgColor and frame.SetBackdropColor then
            frame:SetBackdropColor(bgColor[1], bgColor[2], bgColor[3], bgColor[4] or 1)
        end
        if borderColor and frame.SetBackdropBorderColor then
            frame:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4] or 1)
        end
        return
    end
    if not frame._flatBg then
        local bg = frame:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(frame)
        frame._flatBg = bg
    end
    if bgColor then
        frame._flatBg:SetColorTexture(bgColor[1], bgColor[2], bgColor[3], bgColor[4] or 1)
    end
    if borderColor and not frame._flatBorder then
        local br = frame:CreateTexture(nil, "BORDER")
        br:SetPoint("TOPLEFT", frame, "TOPLEFT", -1, 1)
        br:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 1, -1)
        frame._flatBorder = br
    end
    if borderColor and frame._flatBorder then
        frame._flatBorder:SetColorTexture(borderColor[1], borderColor[2], borderColor[3], borderColor[4] or 1)
    end
end

---@return SSTSavedDB
local function EnsureDB()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if type(db) ~= "table" then
        db = { colors = {} }
        _G.SuperSwingTimerDB = db
    end
    ---@cast db SSTSavedDB
    if type(db.colors) ~= "table" then
        db.colors = {}
    end
    return db
end

---@param key string
---@return SSTLuaValue?
local function GetDBVal(key)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db[key] ~= nil then
        return db[key]
    end
    return ns.DB_DEFAULTS and ns.DB_DEFAULTS[key]
end

---@param key string
---@param val SSTLuaValue
---@return SSTLuaValue
local function SetDBVal(key, val)
    local db = EnsureDB()
    db[key] = val
    return val
end

---@generic T
---@param value T
---@return T
local function DeepCopyTable(value)
    if type(value) ~= "table" then
        return value
    end
    ---@cast value table<SSTLuaValue, SSTLuaValue>
    local copy = {}
    for k, v in pairs(value) do
        local newKey = DeepCopyTable(k)
        ---@cast newKey string|number|boolean|table
        copy[newKey] = DeepCopyTable(v)
    end
    return copy
end

---@param color SSTColor?
---@param fallback SSTColor?
---@return SSTColor
local function CopyColor(color, fallback)
    local src = color or fallback or { r = 1, g = 1, b = 1, a = 1 }
    return {
        r = src.r or 1,
        g = src.g or 1,
        b = src.b or 1,
        a = src.a or 1,
    }
end

---@param colorKey string?
---@return boolean
local function UsesClassColorToggle(colorKey)
    for _, key in ipairs(BAR_COLOR_KEYS) do
        if key == colorKey then return true end
    end
    return false
end

local function SavePreClassColorState()
    ---@type SSTSavedDB
    local db = EnsureDB()
    if not db then return end
    db._preClassColors = {}
    local colors = db.colors or {}
    local defaultsColors = (ns and ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors) or {}
    local savedColors = {}
    db._preClassColors = savedColors
    for _, key in ipairs(BAR_COLOR_KEYS) do
        savedColors[key] = CopyColor(colors[key], defaultsColors[key])
    end
end

local function RestoreColorsAfterClassToggleDisabled()
    ---@type SSTSavedDB
    local db = EnsureDB()
    local saved = db._preClassColors
    local colors = db.colors or {}
    db.colors = colors
    if type(saved) == "table" then
        for _, key in ipairs(BAR_COLOR_KEYS) do
            if saved[key] then
                colors[key] = CopyColor(saved[key], ns.DB_DEFAULTS.colors[key])
            end
        end
    else
        for _, key in ipairs(BAR_COLOR_KEYS) do
            colors[key] = CopyColor(nil, ns.DB_DEFAULTS.colors[key])
        end
    end
end

---@param step number?
---@param value SSTLuaValue?
---@return string
local function FormatSliderValue(step, value)
    local n = tonumber(value) or 0
    if step and step < 1 then
        return string.format("%.2f", n)
    end
    return tostring(math.floor(n + 0.5))
end

---@param text SSTLuaValue?
---@param minVal number
---@param maxVal number
---@param step number
---@return number?
local function NormalizeSliderValue(text, minVal, maxVal, step)
    local value = tonumber(text)
    if not value then return nil end
    value = math.max(minVal, math.min(maxVal, value))
    if step and step > 0 then
        value = minVal + math.floor(((value - minVal) / step) + 0.5) * step
        value = math.max(minVal, math.min(maxVal, value))
    end
    return value
end

---@param frame Frame?
---@param title string?
---@param text string?
local function AddControlTooltip(frame, title, text)
    if not frame or not GameTooltip or not frame.HookScript then return end
    frame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title or "", 1, 1, 1)
        if text and text ~= "" then
            GameTooltip:AddLine(text, 0.80, 0.85, 0.90, true)
        end
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function()
        GameTooltip:Hide()
    end)
end

---@param scrollFrame table?
---@param step number?
local function EnableScrollFrameMouseWheel(scrollFrame, step)
    if not scrollFrame or not scrollFrame.EnableMouseWheel then return end
    scrollFrame:EnableMouseWheel(true)
    ---@param self Frame
    ---@param delta number
    local function OnScrollMouseWheel(self, delta)
        if not self.GetVerticalScroll or not self.SetVerticalScroll then return end
        local cur = self:GetVerticalScroll() or 0
        local maxScroll = 0
        if self.GetVerticalScrollRange then
            maxScroll = self:GetVerticalScrollRange() or 0
        end
        local nextVal = cur - (delta * (step or 36))
        if nextVal < 0 then nextVal = 0 end
        if nextVal > maxScroll then nextVal = maxScroll end
        self:SetVerticalScroll(nextVal)
    end
    scrollFrame:SetScript("OnMouseWheel", OnScrollMouseWheel)
end

---@return string
local function GetClientLabelText()
    if ns.Diag and ns.Diag.GetClientDisplayLabel then
        return ns.Diag.GetClientDisplayLabel()
    end
    if ns.isForever then return "WoW Forever" end
    if ns.isTBC then return "TBC Anniversary" end
    if ns.isWotLK or ns.isTitanforge then return "Titanforge WotLK" end
    if ns.isSoD then return "Classic SoD" end
    return "Classic Era"
end

---@return string
local function GetPlayerClassToken()
    if ns.playerClass and ns.playerClass ~= "" then
        return ns.playerClass
    end
    if type(rawUnitClass) == "function" then
        local _, classToken = rawUnitClass("player")
        if classToken then return classToken end
    end
    return "WARRIOR"
end

-- Active-class identity icon for the dashboard header (SwedgeTimer
-- dashboard.lua class_icon_texture parity): verified classicon_* textures
-- shown beside the close button so each class reads instantly. Unknown
-- tokens simply get no icon.
local CLASS_ICON_TEXTURE = {
    WARRIOR = "Interface\\Icons\\classicon_warrior",
    PALADIN = "Interface\\Icons\\classicon_paladin",
    HUNTER  = "Interface\\Icons\\classicon_hunter",
    ROGUE   = "Interface\\Icons\\classicon_rogue",
    SHAMAN  = "Interface\\Icons\\classicon_shaman",
    DRUID   = "Interface\\Icons\\classicon_druid",
    MAGE    = "Interface\\Icons\\classicon_mage",
    PRIEST  = "Interface\\Icons\\classicon_priest",
    WARLOCK = "Interface\\Icons\\classicon_warlock",
}

---@param classToken string?
---@return string|number?
local function GetClassIconTexture(classToken)
    if type(classToken) ~= "string" then
        return nil
    end
    return CLASS_ICON_TEXTURE[string.upper(classToken)]
end

--- Strict dashboard-slot icon resolver for settings cards (SwedgeTimer
--- dashboard.lua dashboard_slot_icon parity, dashboard-local copy): returns
--- nil when a spell/item cannot be resolved on this client so the card
--- paints its placeholder swatch instead of a wrong fallback icon. Every
--- read is pcall'd and secret-checked via ns.IsSecretValue. Lives here in
--- Config only — the HUD engine file is not touched.
---@param entry table?
---@return string|number?
local function ResolveDashboardSlotIcon(entry)
    if type(entry) ~= "table" then
        return nil
    end
    ---@param v SSTLuaValue?
    ---@return boolean
    local function isSecret(v)
        return ns.IsSecretValue and ns.IsSecretValue(v) == true
    end
    if entry.kind == "item" then
        if type(entry.invSlot) == "number" then
            ---@type (fun(unit: string, slot: number):(string|number)?)?
            local texFn = rawget(_G, "GetInventoryItemTexture")
            if type(texFn) == "function" then
                local ok, tex = pcall(texFn, "player", entry.invSlot)
                if ok and tex ~= nil and not isSecret(tex) then
                    return tex
                end
            end
            return entry.invSlot == 14 and 133448 or 133450
        end
        ---@type table<SSTLuaValue, SSTLuaValue>?
        local itemsByClass = type(entry.itemsByClass) == "table" and entry.itemsByClass or nil
        local classKey = type(ns.playerClass) == "string" and ns.playerClass or nil
        local itemIds = (entry.items or (itemsByClass and classKey and itemsByClass[classKey] or nil)) --[[@as table<SSTLuaValue, SSTLuaValue>?]]
        if type(itemIds) == "table" then
            -- Per-client API diff + Blizzard UI source: the bare global
            -- GetItemIcon(itemID) exists on NO client; C_Item.GetItemIconByID
            -- is the documented callable on Era/TBC/Titanforge/Forever. The
            -- legacy global is kept only as a last-resort fallback.
            ---@type table?
            local cItem = rawget(_G, "C_Item")
            ---@type (fun(itemID: number):(string|number)?)?
            local getIconByID = (type(cItem) == "table" and type(cItem.GetItemIconByID) == "function")
                and cItem.GetItemIconByID or rawget(_G, "GetItemIcon")
            local family
            if ns.isForever == true then
                family = "FOREVER"
            elseif ns.isTBC then
                family = "TBC"
            end
            local ladder = (family and type(itemIds[family]) == "table") and itemIds[family] or nil
            local candidates = ladder or itemIds
            ---@cast candidates table<number, SSTLuaValue>
            for i = 1, #candidates do
                local candidate = candidates[i]
                if type(candidate) == "number" and type(getIconByID) == "function" then
                    local ok, tex = pcall(getIconByID, candidate)
                    if ok and tex ~= nil and not isSecret(tex) then
                        return tex
                    end
                end
            end
        end
        return nil
    end
    ---@param query number|string?
    ---@return string|number?
    local function tryIcon(query)
        if query == nil or query == "" then
            return nil
        end
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        if type(cSpell) == "table" and type(cSpell.GetSpellTexture) == "function" then
            ---@type boolean, (string|number)?
            local ok, tex = pcall(cSpell.GetSpellTexture, query)
            if ok and tex ~= nil and not isSecret(tex) then
                return tex
            end
        end
        ---@type (fun(spell: number|string):string?, string?, number?, number?, number?, number?, number?)?
        local gsi = rawget(_G, "GetSpellInfo")
        if type(gsi) == "function" then
            ---@type boolean, string?, string?, number?
            local ok, _, _, icon = pcall(gsi, query)
            if ok and icon ~= nil and not isSecret(icon) then
                return icon
            end
        end
        return nil
    end
    ---@type string|number?
    local icon = tryIcon(entry.knownSpellId or entry.spellId or entry.spellID or entry.previewSpellId)
    if icon == nil and type(entry.spellIDs) == "table" then
        -- Backwards (highest rank first), matching
        -- ResolveKnownEntrySpellID / the HUD paint path: previewSpellId
        -- already carries that resolution for catalog entries, and this
        -- fallback keeps raw entries (utility spells) consistent instead
        -- of returning the lowest rank's icon.
        for i = #entry.spellIDs, 1, -1 do
            icon = tryIcon(entry.spellIDs[i])
            if icon ~= nil then
                break
            end
        end
    end
    if icon == nil and type(entry.altSpellIds) == "table" then
        ---@type table<number, boolean>
        local altSpellIds = entry.altSpellIds
        for altId in pairs(altSpellIds) do
            icon = tryIcon(altId)
            if icon ~= nil then
                break
            end
        end
    end
    local fallback = entry.fallbackIcon --[[@as (string|number)?]]
    if icon == nil and fallback ~= nil and not isSecret(fallback) then
        icon = fallback
    end
    return icon
end

local function CloseBlizzardSettingsFrames()
    ---@type (fun(frame: table):nil)?
    local hideUI = rawget(_G, "HideUIPanel")
    for _, globalName in ipairs({ "SettingsPanel", "InterfaceOptionsFrame" }) do
        ---@type table?
        local f = rawget(_G, globalName)
        if f then
            if hideUI then pcall(hideUI, f) end
            if f.Hide then pcall(f.Hide, f) end
        end
    end
end

---@param classToken string?
local function RefreshClassBuffIcons(classToken)
    if classToken == "HUNTER" and ns.UpdateHunterBuffIcons then
        ns.UpdateHunterBuffIcons(0)
    elseif classToken == "WARRIOR" and ns.UpdateWarriorBuffIcons then
        ns.UpdateWarriorBuffIcons(0)
    elseif classToken == "PALADIN" and ns.UpdatePaladinBuffIcons then
        ns.UpdatePaladinBuffIcons(0)
    elseif classToken == "SHAMAN" and ns.UpdateShamanBuffIcons then
        ns.UpdateShamanBuffIcons(0)
    elseif classToken == "ROGUE" and ns.UpdateRogueBuffIcons then
        ns.UpdateRogueBuffIcons(0)
    elseif classToken == "DRUID" and ns.UpdateDruidBuffIcons then
        ns.UpdateDruidBuffIcons(0)
    end
    if ns.UpdateForeverAuraIcons then
        ns.UpdateForeverAuraIcons(0)
    end
end

local function RefreshAllVisualSubsystems()
    if ns.ApplyVisibility then ns.ApplyVisibility() end
    if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
    if ns.ApplyBarColors then ns.ApplyBarColors() end
    if ns.ApplyMinimalMode then ns.ApplyMinimalMode(ns.IsMinimalMode()) end
    if ns.ApplyBarTexture then ns.ApplyBarTexture(ns.GetBarTexture(), ns.GetBarTextureLayer()) end
    if ns.ApplyRangedBarTexture then ns.ApplyRangedBarTexture(ns.GetRangedBarTexture(), ns.GetBarTextureLayer()) end
    if ns.ApplySparkSettings then
        ns.ApplySparkSettings(ns.GetSparkTexture(), ns.GetSparkWidth(), ns.GetSparkHeight(), ns.GetSparkTextureLayer(), ns.GetSparkAlpha())
    end
    if ns.ApplyWeaveSparkSettings then
        ns.ApplyWeaveSparkSettings(
            ns.GetWeaveSparkTexture(), ns.GetWeaveSparkWidth(), ns.GetWeaveSparkHeight(),
            ns.GetWeaveSparkLayer(), ns.GetWeaveSparkAlpha()
        )
    end
    if ns.ApplyWeaveTriangleSettings then
        ns.ApplyWeaveTriangleSettings(
            ns.GetWeaveTriangleTopTexture(), ns.GetWeaveTriangleBottomTexture(),
            ns.GetWeaveTriangleSize(), ns.GetWeaveTriangleGap(),
            ns.GetWeaveTriangleLayer(), ns.GetWeaveTriangleAlpha()
        )
    end
    if ns.ApplyBarBackgroundColor then ns.ApplyBarBackgroundColor(ns.GetBarBackgroundColor()) end
    if ns.ApplyBarBorderColor then ns.ApplyBarBorderColor(ns.GetBarBorderColor()) end
    if ns.ApplyBarBorderSize then ns.ApplyBarBorderSize(ns.GetBarBorderSize()) end
    if ns.ApplyIndicatorBlendMode then ns.ApplyIndicatorBlendMode(ns.GetIndicatorBlendMode()) end
    if ns.ApplyBlizzardSwingTimerVisibility and ns.HasNativeSwingTimer and ns.HasNativeSwingTimer() then
        ns.ApplyBlizzardSwingTimerVisibility(GetDBVal("hideBlizzardSwingBars") ~= false)
    end
    if ns.Glow and ns.Glow.Refresh then ns.Glow.Refresh() end
    if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
    if ns.UpdateForeverAuraIcons then ns.UpdateForeverAuraIcons(0) end
    if ns.RefreshCooldownHUD then ns.RefreshCooldownHUD() end
    RefreshClassBuffIcons(GetPlayerClassToken())
end

-- ============================================================
-- Bar Preview & 20s Animation Test Driver
-- ============================================================
local function ShowBarPreview()
    if ns.UpdateOHBar then ns.UpdateOHBar() end
    if ns.ApplyBarTexture then ns.ApplyBarTexture(ns.GetBarTexture(), ns.GetBarTextureLayer()) end
    if ns.ApplyRangedBarTexture then ns.ApplyRangedBarTexture(ns.GetRangedBarTexture(), ns.GetBarTextureLayer()) end
    if ns.ApplySparkSettings then
        ns.ApplySparkSettings(
            ns.GetSparkTexture(), ns.GetSparkWidth(), ns.GetSparkHeight(),
            ns.GetSparkTextureLayer(), ns.GetSparkAlpha()
        )
    end
    if ns.ApplyBarBackgroundColor then ns.ApplyBarBackgroundColor(ns.GetBarBackgroundColor()) end
    if ns.ApplyBarBorderColor then ns.ApplyBarBorderColor(ns.GetBarBorderColor()) end
    if ns.ApplyBarBorderSize then ns.ApplyBarBorderSize(ns.GetBarBorderSize()) end
    if ns.ApplyMinimalMode then ns.ApplyMinimalMode(ns.IsMinimalMode()) end
    if ns.ApplyBarColors then ns.ApplyBarColors() end
    if ns.ApplyIndicatorBlendMode then ns.ApplyIndicatorBlendMode(ns.GetIndicatorBlendMode()) end
    if ns.ApplyVisibility then ns.ApplyVisibility() end

    local bars = { ns.enemyBar, ns.mhBar, ns.ohBar, ns.rangedBar, ns.hunterCastBar, ns.playerPowerBar }
    for _, bar in ipairs(bars) do
        if bar then
            bar:SetAlpha(1)
            bar:SetMinMaxValues(0, 1)
            bar:SetValue(1)
            if ns.RefreshBarSparkPosition then
                ns.RefreshBarSparkPosition(bar, 1)
            end
        end
    end
    if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end
    if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end
    if ns.UpdateRogueComboPointVisual then ns.UpdateRogueComboPointVisual() end
    if ns.UpdateRogueSliceAndDiceVisual then ns.UpdateRogueSliceAndDiceVisual() end
    if ns.UpdateHunterRangeHelperVisual then ns.UpdateHunterRangeHelperVisual() end
    if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end
    if ns.UpdateCooldownHUD then ns.UpdateCooldownHUD(true) end
end
ns.ShowBarPreview = ShowBarPreview

local function HideBarPreview()
    if ns.barTestActive then return end
    if ns.RefreshCooldownHUD then ns.RefreshCooldownHUD() end
    if ns.ApplyVisibility then
        ns.ApplyVisibility()
        return
    end
    local bars = { ns.enemyBar, ns.mhBar, ns.ohBar, ns.rangedBar, ns.hunterCastBar, ns.playerPowerBar }
    for _, bar in ipairs(bars) do
        if bar then bar:SetAlpha(0) end
    end
end
ns.HideBarPreview = HideBarPreview

local function AnimateTestBars()
    if not ns.barTestStartTime or not ns.GetAlignedTime then return end
    local t = ns.GetAlignedTime() - ns.barTestStartTime
    local function animateOne(bar, period, offset)
        if not bar then return end
        local phase = ((t + offset) % period) / period
        local val = math.min(math.max(phase, 0), 1)
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(val)
        if ns.RefreshBarSparkPosition then
            ns.RefreshBarSparkPosition(bar, val)
        end
    end
    animateOne(ns.mhBar, 3.6, 0)
    animateOne(ns.ohBar, 2.4, 0.8)
    animateOne(ns.rangedBar, 2.8, 1.5)
    animateOne(ns.enemyBar, 2.2, 0.3)
    animateOne(ns.hunterCastBar, 1.5, 2.0)
    local pBar = ns.playerPowerBar
    if pBar then
        local phase = ((t + 0.5) % 4.0) / 4.0
        local curVal = math.floor(phase * 100)
        pBar:SetMinMaxValues(0, 100)
        pBar:SetValue(curVal)
        pBar:SetAlpha(1)
        if pBar.label then pBar.label:SetText(tostring(curVal)) end
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(false)
    end
end

local function RefreshPreviewButtonState()
    local btn = panel and panel.previewHeaderBtn
    if not btn then return end
    if ns.barTestActive then
        PaintFlatBox(btn, SST_THEME.bgCardActive, SST_THEME.accentLime)
        if btn.text then
            btn.text:SetText("Stop Preview")
            btn.text:SetTextColor(unpack(SST_THEME.textPrimary))
        end
    else
        PaintFlatBox(btn, SST_THEME.bgCard, SST_THEME.borderSubtle)
        if btn.text then
            btn.text:SetText("Preview 20s")
            btn.text:SetTextColor(unpack(SST_THEME.textSecondary))
        end
    end
end

local function StopBarTestPreview()
    ns.barTestActive = false
    ns.barTestEndTime = nil
    ns.barTestStartTime = nil
    if testTimer and testTimer.Cancel then
        testTimer:Cancel()
        testTimer = nil
    end
    RefreshPreviewButtonState()
    HideBarPreview()
end

---@param duration number?
local function StartBarTestPreview(duration)
    duration = tonumber(duration) or 20
    local now = ns.GetAlignedTime and ns.GetAlignedTime() or 0
    ns.barTestActive = true
    ns.barTestStartTime = now
    ns.barTestEndTime = now + duration
    ShowBarPreview()
    AnimateTestBars()
    RefreshPreviewButtonState()

    if testTimer and testTimer.Cancel then
        testTimer:Cancel()
    end
    if C_Timer and C_Timer.NewTicker then
        testTimer = C_Timer.NewTicker(0.03, function()
            if not ns.barTestActive then
                StopBarTestPreview()
                return
            end
            local cur = ns.GetAlignedTime and ns.GetAlignedTime() or 0
            if ns.barTestEndTime and cur >= ns.barTestEndTime then
                StopBarTestPreview()
                print("|cffE02000Super Swing Timer:|r Bar preview ended.")
                return
            end
            AnimateTestBars()
        end)
    end
end
ns.StartBarTestPreview = StartBarTestPreview

-- ============================================================
-- Color Picker Helper (Modern + Legacy Compatibility)
-- ============================================================
---@param options table?
local function OpenColorPicker(options)
    if not options or not options.getColor or not options.applyColor then return end
    if not ColorPickerFrame then return end

    local c = options.getColor() or { r = 1, g = 1, b = 1, a = 1 }
    local allowAlpha = options.allowAlpha == true

    ---@param r number?
    ---@param g number?
    ---@param b number?
    ---@param a SSTLuaValue?
    local function Commit(r, g, b, a)
        a = tonumber(a)
        if not allowAlpha then
            a = 1
        elseif a == nil then
            a = c.a or 1
        elseif a < 0 then
            a = 0
        elseif a > 1 then
            a = 1
        end
        options.applyColor(r or 1, g or 1, b or 1, a)
    end

    local info = {
        r = c.r or 1,
        g = c.g or 1,
        b = c.b or 1,
        hasOpacity = allowAlpha,
        opacity = allowAlpha and (1 - (c.a or 1)) or nil,
        swatchFunc = function()
            ---@type number, number, number
            local r, g, b = ColorPickerFrame:GetColorRGB()
            local a = allowAlpha
                and (ColorPickerFrame.GetColorAlpha and ColorPickerFrame:GetColorAlpha() or c.a or 1)
                or 1
            Commit(r, g, b, a)
        end,
        cancelFunc = function(prev)
            if prev then
                Commit(prev.r, prev.g, prev.b, allowAlpha and (prev.a or 1) or 1)
            else
                Commit(c.r or 1, c.g or 1, c.b or 1, allowAlpha and (c.a or 1) or 1)
            end
        end,
    }

    if ColorPickerFrame.SetColorRGB then
        ColorPickerFrame:SetColorRGB(c.r or 1, c.g or 1, c.b or 1)
    end
    if allowAlpha and ColorPickerFrame.SetColorAlpha then
        ColorPickerFrame:SetColorAlpha(c.a or 1)
    end

    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow(info)
    else
        ColorPickerFrame.hasOpacity = allowAlpha
        ColorPickerFrame.opacity = info.opacity or 0
        ColorPickerFrame.previousValues = { r = c.r or 1, g = c.g or 1, b = c.b or 1, a = c.a or 1 }
        local legacyPicker = ColorPickerFrame --[[@as table]]
        legacyPicker.func = info.swatchFunc
        ColorPickerFrame.opacityFunc = info.swatchFunc
        ---@param prev SSTLuaValue
        local function HandleLegacyCancel(prev)
            if type(prev) == "table" then
                info.cancelFunc(prev)
            else
                info.cancelFunc(ColorPickerFrame.previousValues)
            end
        end
        ColorPickerFrame.cancelFunc = HandleLegacyCancel
        if ColorPickerFrame.Show then ColorPickerFrame:Show() end
    end
end

-- ============================================================
-- Texture Library Browser Modal (Obsidian / Cyan Restyle)
-- ============================================================
---@param allowedCategories table<string, boolean>?
---@param allowedUsages table<string, boolean>?
---@return table[]
local function GetTextureBrowserEntries(allowedCategories, allowedUsages)
    local library = (ns.TEXTURE_LIBRARY) or (ns.BuildTextureLibrary and ns.BuildTextureLibrary()) or {}
    local entries = {}
    for _, entry in ipairs(library) do
        local catOk = not allowedCategories or allowedCategories[entry.category]
        local usage = entry.usage or "both"
        local usageOk = not allowedUsages or allowedUsages[usage]
        if catOk and usageOk then
            entries[#entries + 1] = entry
        end
    end
    table.sort(entries, function(a, b)
        local ca, cb = a.category or "", b.category or ""
        if ca ~= cb then return ca < cb end
        return (a.label or a.path or "") < (b.label or b.path or "")
    end)
    return entries
end

---@param frame Frame?
local function PopulateTextureBrowser(frame)
    if not frame or not frame.scrollChild then return end
    local searchTerm = SafeTrim(frame.searchBox and frame.searchBox:GetText() or ""):lower()
    local catFilter = frame.selectedCategory or "All"
    local entries = GetTextureBrowserEntries(frame.allowedCategories, frame.allowedUsages)
    local currentVal = frame.getValue and frame.getValue() or ""
    local filtered = {}
    for _, entry in ipairs(entries) do
        local catMatch = (catFilter == "All") or (entry.category == catFilter)
        local hay = ((entry.label or "") .. " " .. (entry.path or "") .. " " .. (entry.category or "")):lower()
        local searchMatch = (searchTerm == "") or hay:find(searchTerm, 1, true) ~= nil
        if catMatch and searchMatch then
            filtered[#filtered + 1] = entry
        end
    end

    frame.rowPool = frame.rowPool or {}
    local y = 0
    for i, entry in ipairs(filtered) do
        ---@type Frame?
        local btn = frame.rowPool[i]
        if not btn then
            btn = CreateOptionalBackdropFrame("Button", nil, frame.scrollChild)
            btn:SetHeight(34)
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetSize(24, 24)
            icon:SetPoint("LEFT", btn, "LEFT", 8, 0)
            btn.preview = icon

            local title = btn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            title:SetPoint("LEFT", icon, "RIGHT", 10, 5)
            title:SetPoint("RIGHT", btn, "RIGHT", -12, 5)
            title:SetJustifyH("LEFT")
            ApplyFont(title, 12)
            btn.title = title

            local sub = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
            sub:SetPoint("RIGHT", btn, "RIGHT", -12, 0)
            sub:SetJustifyH("LEFT")
            ApplyFont(sub, 10)
            btn.sub = sub

            frame.rowPool[i] = btn
        end
        btn:ClearAllPoints()
        btn:SetPoint("TOPLEFT", frame.scrollChild, "TOPLEFT", 4, -y)
        btn:SetPoint("TOPRIGHT", frame.scrollChild, "TOPRIGHT", -4, -y)

        local isSel = (entry.path == currentVal)
        PaintFlatBox(
            btn,
            isSel and SST_THEME.bgCardActive or SST_THEME.bgCard,
            isSel and SST_THEME.accentLime or SST_THEME.borderSubtle
        )
        btn.preview:SetTexture(entry.path)
        btn.title:SetText(entry.label or entry.path or "")
        btn.title:SetTextColor(unpack(isSel and SST_THEME.accentLime or SST_THEME.textPrimary))
        btn.sub:SetText((ns.GetTextureBrowserDisplayCategory and ns.GetTextureBrowserDisplayCategory(entry) or (entry.category or "")) .. " - " .. (entry.path or ""))
        btn.sub:SetTextColor(unpack(SST_THEME.textMuted))
        btn:SetScript("OnClick", function()
            if frame.onSelect then frame.onSelect(entry.path) end
            frame:Hide()
        end)
        btn:SetScript("OnEnter", function(self)
            if not isSel then PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime) end
        end)
        btn:SetScript("OnLeave", function(self)
            PaintFlatBox(
                self,
                isSel and SST_THEME.bgCardActive or SST_THEME.bgCard,
                isSel and SST_THEME.accentLime or SST_THEME.borderSubtle
            )
        end)
        btn:Show()
        y = y + 38
    end
    for i = #filtered + 1, #frame.rowPool do
        frame.rowPool[i]:Hide()
    end
    frame.scrollChild:SetHeight(math.max(y, 120))
    if frame.countLabel then
        frame.countLabel:SetText(string.format("%d texture%s", #filtered, #filtered == 1 and "" or "s"))
    end
end

---@class SSTTextureBrowserFrame : Frame
---@field titleText FontString
---@field searchBox EditBox?
---@field scrollFrame ScrollFrame?
---@field scrollChild Frame?
---@field countLabel FontString?
---@field allowedCategories table<string, boolean>?
---@field allowedUsages table<string, boolean>?
---@field getValue (fun():string?)?
---@field onSelect (fun(value: string))?

---@return SSTTextureBrowserFrame
local function CreateTextureBrowserFrame()
    if textureBrowserFrame then return textureBrowserFrame --[[@as SSTTextureBrowserFrame]] end
    local f = CreateOptionalBackdropFrame("Frame", "SuperSwingTimerTextureBrowser", UIParent) --[[@as SSTTextureBrowserFrame]]
    f:SetSize(460, 520)
    f:SetPoint("CENTER", UIParent, "CENTER", 200, 0)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel(100)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) if self.StartMoving then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self) if self.StopMovingOrSizing then self:StopMovingOrSizing() end end)
    PaintFlatBox(f, SST_THEME.bgOuter, SST_THEME.accentLime)
    f:Hide()

    local header = CreateOptionalBackdropFrame("Frame", nil, f)
    header:SetHeight(42)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    PaintFlatBox(header, SST_THEME.bgHeader, SST_THEME.borderSubtle)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", header, "LEFT", 14, 0)
    ApplyFont(title, 13, "OUTLINE")
    title:SetTextColor(unpack(SST_THEME.accentLime))
    title:SetText("TEXTURE LIBRARY")
    f.titleText = title

    local closeBtn = CreateOptionalBackdropFrame("Button", nil, header)
    closeBtn:SetSize(24, 24)
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -10, 0)
    PaintFlatBox(closeBtn, SST_THEME.bgCard, SST_THEME.borderSubtle)
    local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    closeTxt:SetPoint("CENTER")
    closeTxt:SetText("×")
    closeTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    closeBtn:SetScript("OnClick", function() f:Hide() end)

    local searchWrap = CreateOptionalBackdropFrame("Frame", nil, f)
    searchWrap:SetHeight(28)
    searchWrap:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -52)
    searchWrap:SetPoint("TOPRIGHT", f, "TOPRIGHT", -12, -52)
    PaintFlatBox(searchWrap, SST_THEME.bgInput, SST_THEME.borderSubtle)

    local sb = CreateFrame("EditBox", nil, searchWrap)
    sb:SetPoint("TOPLEFT", searchWrap, "TOPLEFT", 8, 0)
    sb:SetPoint("BOTTOMRIGHT", searchWrap, "BOTTOMRIGHT", -8, 0)
    sb:SetAutoFocus(false)
    ApplyFont(sb, 12)
    sb:SetTextColor(unpack(SST_THEME.textPrimary))
    local sbPh = sb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sbPh:SetPoint("LEFT", sb, "LEFT", 2, 0)
    sbPh:SetText("Search textures...")
    sbPh:SetTextColor(unpack(SST_THEME.textMuted))
    ---@param self Frame
    local function OnSearchChanged(self)
        local txt = self:GetText() or ""
        sbPh:SetShown(txt == "")
        PopulateTextureBrowser(f)
    end
    ---@param self Frame
    local function OnSearchEscape(self)
        self:ClearFocus()
    end
    sb:SetScript("OnTextChanged", OnSearchChanged)
    sb:SetScript("OnEscapePressed", OnSearchEscape)
    f.searchBox = sb

    local catBar = CreateFrame("Frame", nil, f)
    catBar:SetHeight(24)
    catBar:SetPoint("TOPLEFT", searchWrap, "BOTTOMLEFT", 0, -8)
    catBar:SetPoint("TOPRIGHT", searchWrap, "BOTTOMRIGHT", 0, -8)
    f.selectedCategory = "All"
    f.catButtons = {}
    local cx = 0
    for _, choice in ipairs(TEXTURE_BROWSER_CATEGORY_CHOICES) do
        local cb = CreateOptionalBackdropFrame("Button", nil, catBar)
        cb:SetSize(96, 22)
        cb:SetPoint("LEFT", catBar, "LEFT", cx, 0)
        local cLbl = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cLbl:SetPoint("CENTER")
        ApplyFont(cLbl, 10)
        cLbl:SetText(choice.label)
        cb.lbl = cLbl
        cb.choice = choice.value
        cb:SetScript("OnClick", function()
            f.selectedCategory = choice.value
            local catButtons = f.catButtons
            ---@cast catButtons Frame[]
            for _, other in ipairs(catButtons) do
                ---@type Frame
                local otherFrame = other
                local active = (otherFrame.choice == f.selectedCategory)
                PaintFlatBox(
                    otherFrame,
                    active and SST_THEME.bgCardActive or SST_THEME.bgCard,
                    active and SST_THEME.accentLime or SST_THEME.borderSubtle
                )
                otherFrame.lbl:SetTextColor(unpack(active and SST_THEME.accentLime or SST_THEME.textSecondary))
            end
            PopulateTextureBrowser(f)
        end)
        PaintFlatBox(
            cb,
            choice.value == "All" and SST_THEME.bgCardActive or SST_THEME.bgCard,
            choice.value == "All" and SST_THEME.accentLime or SST_THEME.borderSubtle
        )
        cLbl:SetTextColor(unpack(choice.value == "All" and SST_THEME.accentLime or SST_THEME.textSecondary))
        f.catButtons[#f.catButtons + 1] = cb
        cx = cx + 102
    end

    local countLabel = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countLabel:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 14, 10)
    ApplyFont(countLabel, 10)
    countLabel:SetTextColor(unpack(SST_THEME.textMuted))
    f.countLabel = countLabel

    local sf = CreateFrame("ScrollFrame", "SuperSwingTimerTextureBrowserScroll", f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", catBar, "BOTTOMLEFT", 0, -8)
    sf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -28, 30)
    EnableScrollFrameMouseWheel(sf, 36)

    local sc = CreateFrame("Frame", nil, sf)
    sc:SetSize(410, 400)
    sf:SetScrollChild(sc)
    f.scrollFrame = sf
    f.scrollChild = sc

    textureBrowserFrame = f
    return f
end

---@param options table
local function OpenTextureBrowser(options)
    local f = CreateTextureBrowserFrame()
    f.titleText:SetText((options.title or "Select Texture"):upper())
    f.allowedCategories = options.allowedCategories
    f.allowedUsages = options.allowedUsages
    f.getValue = options.getValue
    f.onSelect = options.onSelect
    if f.searchBox then f.searchBox:SetText("") end
    if f.scrollFrame then f.scrollFrame:SetVerticalScroll(0) end
    PopulateTextureBrowser(f)
    f:Show()
end

-- ============================================================
-- Dashboard Widget Primitives (Searchable, Flat-Styled)
-- ============================================================
---@param row table
---@param tabId string?
---@param searchLabel string?
---@param isAdvanced boolean?
---@param classReq boolean?
---@return table
local function TagRow(row, tabId, searchLabel, isAdvanced, classReq)
    row._tabId = tabId
    row._searchLabel = (searchLabel or ""):lower()
    row.isAdvanced = isAdvanced == true
    row.requiredClass = classReq
    return row
end

---@param parent Frame
---@param title string
---@param subtitle string?
---@return Frame
local function CreateSectionBanner(parent, title, subtitle)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(46)
    row.layoutHeight = 46
    row.isHeader = true
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgHeader, SST_THEME.borderSubtle)

    local bar = row:CreateTexture(nil, "ARTWORK")
    bar:SetWidth(3)
    bar:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    bar:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    bar:SetColorTexture(unpack(SST_THEME.accentLime))
    row.accentBadge = bar

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -6)
    lbl:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 13, "OUTLINE")
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(title)
    row.text = lbl

    local sub = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -2)
    sub:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    sub:SetJustifyH("LEFT")
    ApplyFont(sub, 10)
    sub:SetTextColor(unpack(SST_THEME.textMuted))
    sub:SetText(subtitle or "")
    row.subtext = sub

    return row
end

---@param parent Frame
---@param title string
---@return Frame
local function CreateSubSectionHeader(parent, title)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(24)
    row.layoutHeight = 24
    row.isHeader = true
    row.isSubHeader = true
    row.isFullWidth = true

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("LEFT", row, "LEFT", 2, 1)
    lbl:SetPoint("RIGHT", row, "RIGHT", -8, 1)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 10, "OUTLINE")
    lbl:SetTextColor(unpack(SST_THEME.textSecondary))
    lbl:SetText(title or "")
    row.text = lbl

    local line = row:CreateTexture(nil, "ARTWORK")
    line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    line:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
    line:SetColorTexture(unpack(SST_THEME.borderSubtle))

    return row
end

---@param parent Frame
---@param accentColor number[]?
---@param title string
---@param body string?
---@return Frame
local function CreateNoticeBox(parent, accentColor, title, body)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(64)
    row.layoutHeight = 64
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgHeader, accentColor or SST_THEME.accentLime)

    local stripe = row:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(3)
    stripe:SetPoint("TOPLEFT", row, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(unpack(accentColor or SST_THEME.accentLime))

    local t = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -10)
    t:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    t:SetJustifyH("LEFT")
    ApplyFont(t, 12, "OUTLINE")
    t:SetTextColor(unpack(accentColor or SST_THEME.accentLime))
    t:SetText(title or "")
    row.title = t

    local b = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    b:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -4)
    b:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    b:SetJustifyH("LEFT")
    ApplyFont(b, 11)
    b:SetTextColor(unpack(SST_THEME.textSecondary))
    b:SetText(body or "")
    row.text = b

    return row
end

---@param parent Frame
---@param title string
---@param subtitle string?
---@param buttonLabel string
---@param accentColor number[]?
---@param onClick fun(btn: Frame, row: Frame):nil
---@return Frame
local function CreateFlatActionCard(parent, title, subtitle, buttonLabel, accentColor, onClick)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(52)
    row.layoutHeight = 52
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local t = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    t:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -9)
    t:SetPoint("RIGHT", row, "RIGHT", -150, 0)
    t:SetJustifyH("LEFT")
    ApplyFont(t, 12)
    t:SetTextColor(unpack(SST_THEME.textPrimary))
    t:SetText(title or "")
    row.text = t

    local sub = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
    sub:SetPoint("RIGHT", row, "RIGHT", -150, 0)
    sub:SetJustifyH("LEFT")
    ApplyFont(sub, 10)
    sub:SetTextColor(unpack(SST_THEME.textMuted))
    sub:SetText(subtitle or "")

    local btn = CreateOptionalBackdropFrame("Button", nil, row)
    btn:SetSize(130, 28)
    btn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    local borderCol = accentColor or SST_THEME.accentLime
    PaintFlatBox(btn, SST_THEME.bgSidebar, borderCol)

    local bTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bTxt:SetPoint("CENTER")
    ApplyFont(bTxt, 11, "OUTLINE")
    bTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    bTxt:SetText(buttonLabel or "Run")
    btn.text = bTxt

    btn:SetScript("OnClick", function()
        if onClick then onClick(btn, row) end
    end)
    btn:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.textPrimary)
    end)
    btn:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgSidebar, borderCol)
    end)

    row.button = btn
    return row
end

---@param parent Frame
---@param label string
---@param description string?
---@param getFn fun():boolean|nil
---@param setFn fun(value: boolean):nil
---@param tooltipText string?
---@return Frame
local function CreatePillToggleCard(parent, label, description, getFn, setFn, tooltipText)
    local hasDesc = type(description) == "string" and description ~= ""
    local rowHeight = hasDesc and 62 or 38
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(rowHeight)
    row.layoutHeight = rowHeight
    row:EnableMouse(true)
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    if hasDesc then
        lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -9)
    else
        lbl:SetPoint("LEFT", row, "LEFT", 12, 0)
    end
    lbl:SetPoint("RIGHT", row, "RIGHT", -70, 0)
    lbl:SetJustifyH("LEFT")
    if type(lbl.SetMaxLines) == "function" then lbl:SetMaxLines(1) end
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    if hasDesc then
        local desc = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        desc:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -2)
        desc:SetPoint("RIGHT", row, "RIGHT", -70, 0)
        desc:SetJustifyH("LEFT")
        if type(desc.SetMaxLines) == "function" then desc:SetMaxLines(2) end
        ApplyFont(desc, 10)
        desc:SetTextColor(unpack(SST_THEME.textMuted))
        desc:SetText(description)
        row.descText = desc
    end

    local pill = CreateOptionalBackdropFrame("Button", nil, row)
    pill:SetSize(52, 22)
    pill:SetPoint("RIGHT", row, "RIGHT", -10, 0)

    local stateTxt = pill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    stateTxt:SetPoint("CENTER")
    ApplyFont(stateTxt, 10, "OUTLINE")
    pill.stateText = stateTxt

    local function Refresh()
        local on = getFn() == true
        if on then
            PaintFlatBox(pill, SST_THEME.bgPillOn, SST_THEME.accentLime)
            stateTxt:SetText("ON")
            stateTxt:SetTextColor(unpack(SST_THEME.accentLime))
        else
            PaintFlatBox(pill, SST_THEME.bgInput, SST_THEME.borderSubtle)
            stateTxt:SetText("OFF")
            stateTxt:SetTextColor(unpack(SST_THEME.textMuted))
        end
    end

    local function Toggle()
        local nextState = getFn() ~= true
        setFn(nextState)
        Refresh()
    end

    -- A pill click fires the pill's OnClick AND can bubble to this row's
    -- OnMouseUp (row is mouse-enabled), toggling twice = no-op. Route both
    -- through ToggleOnce: the first call consumes the dispatch (flag set,
    -- cleared next frame via C_Timer.After(0)), so the bubbled second call
    -- in the SAME input dispatch is dropped while a deliberate human
    -- re-click (next frame or later) always toggles. The timestamp backstop
    -- only covers environments where After(0) never fires.
    local toggleConsumed = false
    local toggleConsumedAt = -1
    local function ToggleOnce()
        local now = (ns.GetAlignedTime and ns.GetAlignedTime()) or 0
        if toggleConsumed and math.abs(now - toggleConsumedAt) < 0.05 then return end
        toggleConsumed = true
        toggleConsumedAt = now
        Toggle()
        ---@type { After: fun(delay: number, callback: fun()):nil }?
        local timers = rawget(_G, "C_Timer")
        if type(timers) == "table" and type(timers.After) == "function" then
            timers.After(0, function() toggleConsumed = false end)
        end
    end
    pill:SetScript("OnClick", ToggleOnce)
    row:SetScript("OnMouseUp", function(_, btn)
        if btn == "LeftButton" then ToggleOnce() end
    end)
    row:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime)
    end)
    row:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgCard, SST_THEME.borderSubtle)
    end)
    AddControlTooltip(row, label, tooltipText or description)

    row.pill = pill
    row.refresh = Refresh
    Refresh()
    return row
end

--- Ability toggle card (SwedgeTimer dashboard.lua create_ability_toggle_card
--- parity): CreatePillToggleCard's contract with the leading text replaced
--- by the ability's own 24px icon (zoom-cropped like every HUD icon). The
--- icon resolver runs on every Refresh, so late spell resolution and
--- trinket swaps land without a rebuild. Real icons are tinted with
--- SetVertexColor(1,1,1,1) only — SetColorTexture would REPLACE the texture
--- with a white square (the SwedgeTimer blank-icon bug); unresolved slots
--- paint the WHITE8X8 placeholder swatch instead.
---@param parent Frame
---@param label string
---@param description string?
---@param getFn fun():boolean|nil
---@param setFn fun(value: boolean):nil
---@param tooltipText string?
---@param iconResolver (fun():((string|number)?))?
---@return Frame
local function CreateAbilityToggleCard(parent, label, description, getFn, setFn, tooltipText, iconResolver)
    local hasDesc = type(description) == "string" and description ~= ""
    local rowHeight = hasDesc and 56 or 38
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(rowHeight)
    row.layoutHeight = rowHeight
    row:EnableMouse(true)
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local icon = row:CreateTexture(nil, "ARTWORK")
    icon:SetSize(24, 24)
    icon:SetPoint("LEFT", row, "LEFT", 8, 0)
    if type(icon.SetTexCoord) == "function" then
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    end
    row.icon = icon

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    if hasDesc then
        lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 38, -9)
    else
        lbl:SetPoint("LEFT", row, "LEFT", 38, 0)
    end
    lbl:SetPoint("RIGHT", row, "RIGHT", -70, 0)
    lbl:SetJustifyH("LEFT")
    if type(lbl.SetMaxLines) == "function" then lbl:SetMaxLines(1) end
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    if hasDesc then
        local desc = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        desc:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -2)
        desc:SetPoint("RIGHT", row, "RIGHT", -70, 0)
        desc:SetJustifyH("LEFT")
        if type(desc.SetMaxLines) == "function" then desc:SetMaxLines(2) end
        ApplyFont(desc, 10)
        desc:SetTextColor(unpack(SST_THEME.textMuted))
        desc:SetText(description)
        row.descText = desc
    end

    local pill = CreateOptionalBackdropFrame("Button", nil, row)
    pill:SetSize(52, 22)
    pill:SetPoint("RIGHT", row, "RIGHT", -10, 0)

    local stateTxt = pill:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    stateTxt:SetPoint("CENTER")
    ApplyFont(stateTxt, 10, "OUTLINE")
    pill.stateText = stateTxt

    local function Refresh()
        local on = getFn() == true
        if on then
            PaintFlatBox(pill, SST_THEME.bgPillOn, SST_THEME.accentLime)
            stateTxt:SetText("ON")
            stateTxt:SetTextColor(unpack(SST_THEME.accentLime))
            PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderBronze)
        else
            PaintFlatBox(pill, SST_THEME.bgInput, SST_THEME.borderSubtle)
            stateTxt:SetText("OFF")
            stateTxt:SetTextColor(unpack(SST_THEME.textMuted))
            PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)
        end
        local tex = type(iconResolver) == "function" and iconResolver() or nil
        if tex ~= nil then
            icon:SetTexture(tex)
            if type(icon.SetVertexColor) == "function" then
                icon:SetVertexColor(1, 1, 1, 1)
            end
        else
            icon:SetTexture("Interface\\Buttons\\WHITE8X8")
            if type(icon.SetVertexColor) == "function" then
                icon:SetVertexColor(0.38, 0.41, 0.48, 1)
            end
        end
    end

    local function Toggle()
        local nextState = getFn() ~= true
        setFn(nextState)
        Refresh()
    end

    -- Same pill-bubble dedupe as CreatePillToggleCard: a pill click fires
    -- the pill OnClick and can bubble to the row OnMouseUp in the same
    -- dispatch; ToggleOnce consumes that dispatch (flag cleared next frame).
    local toggleConsumed = false
    local toggleConsumedAt = -1
    local function ToggleOnce()
        local now = (ns.GetAlignedTime and ns.GetAlignedTime()) or 0
        if toggleConsumed and math.abs(now - toggleConsumedAt) < 0.05 then return end
        toggleConsumed = true
        toggleConsumedAt = now
        Toggle()
        ---@type { After: fun(delay: number, callback: fun()):nil }?
        local timers = rawget(_G, "C_Timer")
        if type(timers) == "table" and type(timers.After) == "function" then
            timers.After(0, function() toggleConsumed = false end)
        end
    end
    pill:SetScript("OnClick", ToggleOnce)
    row:SetScript("OnMouseUp", function(_, btn)
        if btn == "LeftButton" then ToggleOnce() end
    end)
    row:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime)
    end)
    row:SetScript("OnLeave", function(self)
        Refresh()
    end)
    AddControlTooltip(row, label, tooltipText or description)

    row.pill = pill
    row.refresh = Refresh
    Refresh()
    return row
end

--- Resolve a slider's reset-default (the value right-click reset and the
--- modified dot compare against) BY KEY, never by value matching:
---   1. an explicit numeric defaultVal wins;
---   2. otherwise the DB_DEFAULTS entry named by dbKey (the saved key the
---      getter/setter pair reads and writes);
---   3. otherwise nil (no dot, no reset) rather than a wrong "default".
--- Value-matching over all defaults only succeeds when the user is already
--- at the default — exactly when the dot/reset are not needed — and collides
--- whenever two keys share a default value.
---@param explicitDefault number?
---@param dbKey string?
---@param minVal number
---@param maxVal number
---@param step number
---@return number?
local function ResolveSliderDefaultValue(explicitDefault, dbKey, minVal, maxVal, step)
    ---@param v SSTLuaValue?
    ---@return number?
    local function clampToRange(v)
        return NormalizeSliderValue(v, minVal, maxVal, step)
    end
    if type(explicitDefault) == "number" then
        return clampToRange(explicitDefault)
    end
    if type(dbKey) == "string" and ns.DB_DEFAULTS then
        local defaultValue = ns.DB_DEFAULTS[dbKey]
        if type(defaultValue) == "number" then
            return clampToRange(defaultValue)
        end
    end
    return nil
end

---@param parent Frame
---@param label string
---@param minVal number
---@param maxVal number
---@param step number
---@param getFn fun():SSTLuaValue
---@param applyFn fun(value: number):nil
---@param tooltipText string?
---@param defaultVal number?
---@param dbKey string?
---@return Frame
local function CreateDashboardSliderCard(parent, label, minVal, maxVal, step, getFn, applyFn, tooltipText, defaultVal, dbKey)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(64)
    row.layoutHeight = 64
    row:EnableMouse(true)
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -8)
    lbl:SetPoint("RIGHT", row, "RIGHT", -72, 0)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    local slider = CreateFrame("Slider", nil, row, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", row, "TOPLEFT", 12, -30)
    slider:SetPoint("TOPRIGHT", row, "TOPRIGHT", -72, -30)
    slider:SetHeight(16)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    if slider.Text then slider.Text:SetText("") end
    if slider.Low then
        slider.Low:SetText(FormatSliderValue(step, minVal))
        slider.Low:ClearAllPoints()
        slider.Low:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -1)
        slider.Low:SetTextColor(unpack(SST_THEME.textMuted))
    end
    if slider.High then
        slider.High:SetText(FormatSliderValue(step, maxVal))
        slider.High:ClearAllPoints()
        slider.High:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1)
        slider.High:SetTextColor(unpack(SST_THEME.textMuted))
    end

    local track = CreateOptionalBackdropFrame("Frame", nil, row)
    track:SetPoint("LEFT", slider, "LEFT", 0, 0)
    track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
    track:SetHeight(6)
    if track.SetFrameLevel and row.GetFrameLevel then
        track:SetFrameLevel((ns.SafeNumber(row:GetFrameLevel()) or 0) + 1)
    end
    if slider.SetFrameLevel and row.GetFrameLevel then
        slider:SetFrameLevel((ns.SafeNumber(row:GetFrameLevel()) or 0) + 2)
    end
    PaintFlatBox(track, SST_THEME.bgInput, SST_THEME.borderSubtle)
    -- Track is visual only: mouse must reach the slider so its drag and
    -- wheel and reset handlers keep working (see slider handlers below).
    if track.EnableMouse then track:EnableMouse(false) end
    if track.SetMouseClickEnabled then track:SetMouseClickEnabled(false) end
    if track.SetMouseMotionEnabled then track:SetMouseMotionEnabled(false) end

    -- Progress fill as a real StatusBar widget (SwedgeTimer dashboard.lua
    -- create_slider_card parity): the client drives the fill width from
    -- min/max/value, replacing the old manual track-width fraction texture.
    local fillBar = CreateFrame("StatusBar", nil, track)
    fillBar:SetPoint("TOPLEFT", track, "TOPLEFT", 1, -1)
    fillBar:SetPoint("BOTTOMRIGHT", track, "BOTTOMRIGHT", -1, 1)
    if type(fillBar.SetMinMaxValues) == "function" then
        fillBar:SetMinMaxValues(minVal, maxVal)
    end
    if type(fillBar.SetStatusBarTexture) == "function" then
        fillBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    end
    if type(fillBar.SetStatusBarColor) == "function" then
        fillBar:SetStatusBarColor(SST_THEME.accentLime[1], SST_THEME.accentLime[2], SST_THEME.accentLime[3], 0.85)
    end
    if fillBar.EnableMouse then fillBar:EnableMouse(false) end
    if fillBar.SetMouseClickEnabled then fillBar:SetMouseClickEnabled(false) end
    if fillBar.SetMouseMotionEnabled then fillBar:SetMouseMotionEnabled(false) end
    row.fillBar = fillBar

    -- Modified-from-default dot (SwedgeTimer slider parity): lights up while
    -- the value differs from the resolved DB default, and right-clicking the
    -- track resets to it.
    local resetDot = row:CreateTexture(nil, "ARTWORK")
    resetDot:SetTexture("Interface\\Buttons\\WHITE8X8")
    resetDot:SetSize(6, 6)
    resetDot:SetPoint("TOPRIGHT", row, "TOPRIGHT", -68, -10)
    resetDot:SetVertexColor(unpack(SST_THEME.accentLime))
    resetDot:Hide()
    row._resetDot = resetDot
    row._defaultVal = ResolveSliderDefaultValue(defaultVal, dbKey, minVal, maxVal, step)

    local boxWrap = CreateOptionalBackdropFrame("Frame", nil, row)
    boxWrap:SetSize(52, 22)
    boxWrap:SetPoint("RIGHT", row, "RIGHT", -10, -4)
    PaintFlatBox(boxWrap, SST_THEME.bgInput, SST_THEME.borderSubtle)

    local valueBox = CreateFrame("EditBox", nil, boxWrap)
    valueBox:SetPoint("TOPLEFT", boxWrap, "TOPLEFT", 4, 0)
    valueBox:SetPoint("BOTTOMRIGHT", boxWrap, "BOTTOMRIGHT", -4, 0)
    valueBox:SetAutoFocus(false)
    valueBox:SetMaxLetters(8)
    valueBox:SetJustifyH("CENTER")
    ApplyFont(valueBox, 11)
    valueBox:SetTextColor(unpack(SST_THEME.accentLime))

    ---@param val SSTLuaValue?
    local function SyncDisplay(val)
        local n = tonumber(val) or minVal
        local txt = FormatSliderValue(step, n)
        if valueBox and not valueBox:HasFocus() then
            valueBox:SetText(txt)
        end
        if type(fillBar.SetValue) == "function" then
            fillBar:SetValue(n)
        end
        if resetDot then
            -- Compare the step-rounded value against the step-rounded default
            -- with a tolerance well inside one step, so floating-point drift
            -- (0.01-step sliders) cannot light the dot while at rest.
            local normDefault = type(row._defaultVal) == "number"
                and NormalizeSliderValue(row._defaultVal, minVal, maxVal, step) or nil
            local shown = NormalizeSliderValue(n, minVal, maxVal, step) or n
            local tol = (type(step) == "number" and step > 0) and (step * 0.01) or 0.000001
            if normDefault ~= nil and math.abs(shown - normDefault) > tol then
                resetDot:Show()
            else
                resetDot:Hide()
            end
        end
    end

    ---@param value SSTLuaValue?
    local function CommitValue(value)
        local parsed = NormalizeSliderValue(value, minVal, maxVal, step)
        if parsed == nil then return end
        row._currentVal = parsed
        SyncDisplay(parsed)
        if applyFn then applyFn(parsed) end
    end

    ---@param _ SSTLuaValue
    ---@param value number
    local function defaultOnValueChanged(_, value)
        if slider._syncing then return end
        CommitValue(value)
    end

    row.sliderWidget = slider
    row.valueBox = valueBox
    ---@param v SSTLuaValue?
    ---@return string
    local function FormatRowValue(v)
        return FormatSliderValue(step, v)
    end
    row.formatValue = FormatRowValue
    ---@param self table
    ---@return number
    local function GetRowValue(self)
        ---@type number
        local v = self.sliderWidget:GetValue()
        if v == 0 and type(self._currentVal) == "number" and self._currentVal ~= 0 then
            return self._currentVal --[[@as number]]
        end
        return v
    end
    row.GetValue = GetRowValue
    ---@param parsed number
    local function setSliderValueGuarded(parsed)
        slider._syncing = true
        local ok, err = pcall(slider.SetValue, slider, parsed)
        slider._syncing = false
        if not ok then error(err, 0) end
    end
    ---@param self table
    ---@param value SSTLuaValue?
    local function SetRowValue(self, value)
        local parsed = NormalizeSliderValue(value, minVal, maxVal, step) or minVal
        self._currentVal = parsed
        setSliderValueGuarded(parsed)
        SyncDisplay(parsed)
    end
    row.SetValue = SetRowValue
    ---@param self table
    ---@param scriptType string
    ---@param handler SSTLuaValue
    local function SetRowScript(self, scriptType, handler)
        self.sliderWidget:SetScript(scriptType, handler)
    end
    row.SetScript = SetRowScript
    ---@param self table
    ---@param scriptType string
    ---@return SSTLuaValue?
    local function GetRowScript(self, scriptType)
        return self.sliderWidget:GetScript(scriptType) --[[@as SSTLuaValue?]]
    end
    row.GetScript = GetRowScript

    slider:SetScript("OnValueChanged", defaultOnValueChanged)

    -- Mouse-wheel stepping over the track (Shift = 5 steps) and right-click
    -- reset to the resolved DB default (SwedgeTimer slider parity). Handlers go
    -- through row:SetValue + CommitValue so the typed-entry/drag path and the
    -- wheel/reset path share exactly one commit route.
    if type(slider.EnableMouseWheel) == "function" then
        slider:EnableMouseWheel(true)
    end
    local prevOnMouseWheel = slider:GetScript("OnMouseWheel")
    ---@param self Frame
    ---@param delta SSTLuaValue?
    ---@param ... SSTLuaValue
    local function OnSliderMouseWheel(self, delta, ...)
        -- Chain without double-stepping: WoW scripts have no "consumed"
        -- signal, so if a previous handler exists it owns the wheel event
        -- and our stepping must not also apply. (OptionsSliderTemplate
        -- ships no wheel handler, so prev is normally nil here.)
        if type(prevOnMouseWheel) == "function" then
            prevOnMouseWheel(self, delta, ...)
            return
        end
        if type(delta) ~= "number" or delta == 0 then return end
        ---@type (fun():boolean)?
        local shiftFn = rawget(_G, "IsShiftKeyDown")
        local mult = (type(shiftFn) == "function" and shiftFn() == true) and 5 or 1
        ---@type number
        local cur = row:GetValue()
        local stepped = cur + ((delta > 0) and step or -step) * mult
        local parsed = NormalizeSliderValue(stepped, minVal, maxVal, step)
        if parsed ~= nil then
            row:SetValue(parsed)
            CommitValue(parsed)
        end
    end
    slider:SetScript("OnMouseWheel", OnSliderMouseWheel)
    -- Right-click resets the slider to its resolved DB default. Track and
    -- fill are mouse-disabled above, so presses on them reach the slider
    -- handler here instead of being captured by a child hit region.
    ---@param button string?
    local function HandleRightClickReset(button)
        if button == "RightButton" and type(row._defaultVal) == "number" then
            row:SetValue(row._defaultVal)
            CommitValue(row._defaultVal)
            return true
        end
        return false
    end
    local prevOnMouseUp = slider:GetScript("OnMouseUp")
    slider:SetScript("OnMouseUp", function(self, button, ...)
        if type(prevOnMouseUp) == "function" then prevOnMouseUp(self, button, ...) end
        HandleRightClickReset(button)
    end)

    ---@param self Frame
    local function OnValueEnter(self)
        local parsed = NormalizeSliderValue(self:GetText(), minVal, maxVal, step)
        if parsed ~= nil then
            row:SetValue(parsed)
            CommitValue(parsed)
        end
        self:ClearFocus()
    end
    ---@param self Frame
    local function OnValueEscape(self)
        self:ClearFocus()
        SyncDisplay(row:GetValue())
    end
    ---@param self Frame
    local function OnValueFocus(self)
        self:HighlightText()
    end
    valueBox:SetScript("OnEnterPressed", OnValueEnter)
    valueBox:SetScript("OnEscapePressed", OnValueEscape)
    valueBox:SetScript("OnEditFocusGained", OnValueFocus)
    valueBox:SetScript("OnEditFocusLost", function() SyncDisplay(row:GetValue()) end)

    row.refresh = function()
        local v = getFn and getFn()
        if v == nil then v = minVal end
        local parsed = NormalizeSliderValue(v, minVal, maxVal, step) or minVal
        row._currentVal = parsed
        setSliderValueGuarded(parsed)
        SyncDisplay(parsed)
    end

    AddControlTooltip(row, label, tooltipText)
    row.refresh()
    return row
end

---@param parent Frame
---@param label string
---@param options { value: string, label: string }[]
---@param getFn fun():SSTLuaValue
---@param applyFn fun(value: string):nil
---@param tooltipText string?
---@return Frame
local function CreateDashboardCycleCard(parent, label, options, getFn, applyFn, tooltipText)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(42)
    row.layoutHeight = 42
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("LEFT", row, "LEFT", 14, 0)
    lbl:SetPoint("RIGHT", row, "RIGHT", -206, 0)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    local btn = CreateOptionalBackdropFrame("Button", nil, row)
    btn:SetSize(184, 24)
    btn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    PaintFlatBox(btn, SST_THEME.bgInput, SST_THEME.borderBronze)

    local valTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    valTxt:SetPoint("CENTER")
    ApplyFont(valTxt, 11)
    valTxt:SetTextColor(unpack(SST_THEME.accentLime))
    btn.valTxt = valTxt

    ---@param val SSTLuaValue
    ---@return number
    local function FindIndex(val)
        for i, opt in ipairs(options) do
            if opt.value == val then return i end
        end
        return 1
    end

    local function Refresh()
        local idx = FindIndex(getFn())
        valTxt:SetText(options[idx].label)
    end

    btn:SetScript("OnClick", function()
        local idx = FindIndex(getFn())
        local nextIdx = (idx % #options) + 1
        applyFn(options[nextIdx].value)
        Refresh()
    end)
    btn:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime)
    end)
    btn:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgInput, SST_THEME.borderBronze)
    end)
    AddControlTooltip(row, label, tooltipText)

    row.button = btn
    row.refresh = Refresh
    Refresh()
    return row
end

---@param parent Frame
---@param label string
---@param colorKey string
---@param options { allowAlpha: boolean?, getColor: (fun():SSTColor?)?, applyColor: (fun(r: number, g: number, b: number, a: number, swatch: Texture?):nil)?, tooltipText: string? }?
---@return Frame
local function CreateDashboardColorCard(parent, label, colorKey, options)
    options = options or {}
    local allowAlpha = options.allowAlpha == true
    local getColor = options.getColor or function()
        return ns.GetBarColor and ns.GetBarColor(colorKey) or { r = 1, g = 1, b = 1, a = 1 }
    end

    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(40)
    row.layoutHeight = 40
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("LEFT", row, "LEFT", 14, 0)
    lbl:SetPoint("RIGHT", row, "RIGHT", -130, 0)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    local btn = CreateOptionalBackdropFrame("Button", nil, row)
    btn:SetSize(108, 22)
    btn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    PaintFlatBox(btn, SST_THEME.bgInput, SST_THEME.borderSubtle)

    local swatch = btn:CreateTexture(nil, "ARTWORK")
    swatch:SetPoint("TOPLEFT", btn, "TOPLEFT", 2, -2)
    swatch:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", -2, 2)
    btn.swatch = swatch
    btn.colorKey = colorKey

    local function Refresh()
        local c = getColor() or { r = 1, g = 1, b = 1, a = 1 }
        swatch:SetColorTexture(c.r or 1, c.g or 1, c.b or 1, c.a or 1)
    end

    ---@param r number
    ---@param g number
    ---@param b number
    ---@param a number?
    local function ApplySelectedColor(r, g, b, a)
        local alpha = allowAlpha and (a or 1) or 1
        if options.applyColor then
            options.applyColor(r, g, b, alpha, swatch)
        else
            local db = EnsureDB()
            ---@type table<string, SSTColor>
            local colors = db.colors or {}
            db.colors = colors
            if colorKey ~= "sealTwist" and UsesClassColorToggle(colorKey) then
                db.useClassColors = false
            end
            local colTbl = { r = r, g = g, b = b, a = alpha }
            colors[colorKey] = colTbl
            if colorKey == "autoShotUnsafe" then
                colors.clipZone = DeepCopyTable(colTbl)
            elseif colorKey == "clipZone" then
                colors.autoShotUnsafe = DeepCopyTable(colTbl)
            elseif colorKey == "autoShotSafe" then
                colors.clipSafe = DeepCopyTable(colTbl)
            elseif colorKey == "clipSafe" then
                colors.autoShotSafe = DeepCopyTable(colTbl)
            elseif colorKey == "gcdTickerColor" then
                db.colors.gcdTickerColor = DeepCopyTable(colTbl)
                db.colors.gcdTicker = DeepCopyTable(colTbl)
                if ns.gcdTickerBar and ns.gcdTickerBar.SetStatusBarColor then
                    ns.gcdTickerBar:SetStatusBarColor(r, g, b, alpha)
                end
            end
            if ns.ApplyBarColors then ns.ApplyBarColors() end
            if panel and panel.RefreshAll then panel.RefreshAll() end
        end
        Refresh()
    end

    btn:SetScript("OnClick", function()
        OpenColorPicker({ getColor = getColor, allowAlpha = allowAlpha, applyColor = ApplySelectedColor })
    end)
    btn:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime)
    end)
    btn:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgInput, SST_THEME.borderSubtle)
    end)
    AddControlTooltip(row, label, options.tooltipText)

    row.button = btn
    row.swatch = swatch
    row.refresh = Refresh
    Refresh()
    return row
end

---@param parent Frame
---@param label string
---@param getFn fun():((string|number)?)
---@param applyFn fun(value: string|number):nil
---@param options table?
---@return Frame
local function CreateDashboardTextureCard(parent, label, getFn, applyFn, options)
    options = options or {}
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetHeight(56)
    row.layoutHeight = 56
    row.isFullWidth = true
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -8)
    lbl:SetPoint("RIGHT", row, "RIGHT", -110, 0)
    lbl:SetJustifyH("LEFT")
    ApplyFont(lbl, 12)
    lbl:SetTextColor(unpack(SST_THEME.textPrimary))
    lbl:SetText(label)
    row.text = lbl

    local pathText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pathText:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -4)
    pathText:SetPoint("RIGHT", row, "RIGHT", -110, 0)
    pathText:SetJustifyH("LEFT")
    ApplyFont(pathText, 10)
    pathText:SetTextColor(unpack(SST_THEME.accentLime))

    local browseBtn = CreateOptionalBackdropFrame("Button", nil, row)
    browseBtn:SetSize(88, 26)
    browseBtn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    PaintFlatBox(browseBtn, SST_THEME.bgInput, SST_THEME.borderBronze)
    local bTxt = browseBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bTxt:SetPoint("CENTER")
    ApplyFont(bTxt, 11, "OUTLINE")
    bTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    bTxt:SetText("Browse...")

    local function Refresh()
        local val = getFn and getFn() or ""
        local disp = ns.GetTextureDisplayText and ns.GetTextureDisplayText(val) or val
        pathText:SetText(tostring(disp or val))
    end

    browseBtn:SetScript("OnClick", function()
        OpenTextureBrowser({
            title = label,
            allowedCategories = options.allowedCategories,
            allowedUsages = options.allowedUsages,
            getValue = getFn,
            onSelect = function(newPath)
                applyFn(newPath)
                Refresh()
                if ns.RefreshTextureRows then ns.RefreshTextureRows() end
            end,
        })
    end)
    browseBtn:SetScript("OnEnter", function(self)
        PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime)
    end)
    browseBtn:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgInput, SST_THEME.borderBronze)
    end)
    AddControlTooltip(row, label, options.tooltipText)

    row.refresh = Refresh
    Refresh()
    return row
end

-- ============================================================
-- Legacy Test-Pinned Factory Shims
-- ============================================================
---@param parent Frame
---@param label string
---@param yOffset number?
---@return Frame
function ns._CreateSectionHeader(parent, label, yOffset)
    local row = CreateSectionBanner(parent, label, nil)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, yOffset or 0)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -16, yOffset or 0)
    row:SetHeight(36)
    row.layoutHeight = 36
    return row
end

---@param parent Frame
---@param label string
---@param buttonText string
---@param yOffset number?
---@param onClick fun():nil
---@param tooltipText string?
---@return Frame
function ns._CreateActionRow(parent, label, buttonText, yOffset, onClick, tooltipText)
    local row = CreateOptionalBackdropFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, yOffset or 0)
    row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -16, yOffset or 0)
    row:SetHeight(44)
    row.layoutHeight = 44
    PaintFlatBox(row, SST_THEME.bgCard, SST_THEME.borderSubtle)

    local btn = CreateOptionalBackdropFrame("Button", nil, row)
    btn:SetSize(130, 26)
    btn:SetPoint("RIGHT", row, "RIGHT", -12, 0)
    PaintFlatBox(btn, SST_THEME.bgInput, SST_THEME.accentLime)
    local bTxt = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    bTxt:SetPoint("CENTER")
    bTxt:SetText(buttonText or "Run")
    btn.text = bTxt
    btn:SetScript("OnClick", function() if onClick then onClick() end end)

    local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    lbl:SetPoint("LEFT", row, "LEFT", 12, 0)
    lbl:SetPoint("RIGHT", btn, "LEFT", -12, 0)
    lbl:SetJustifyH("LEFT")
    lbl:SetText(label or "")
    row.text = lbl
    row.button = btn
    AddControlTooltip(row, label, tooltipText)
    return row
end

-- ============================================================
-- Responsive 860w x 1080h Sizing & Public Helpers
-- ============================================================
---@param targetFrame Frame?
function ns.ApplyConfigPanelResponsiveSize(targetFrame)
    local f = targetFrame or panel
    if not f or not f.SetSize then return end
    f:SetSize(DASHBOARD_WIDTH, DASHBOARD_HEIGHT)
    local sw = (UIParent and UIParent.GetWidth and UIParent:GetWidth()) or 1920
    local sh = (UIParent and UIParent.GetHeight and UIParent:GetHeight()) or 1080
    if type(sw) ~= "number" or sw <= 0 then sw = 1920 end
    if type(sh) ~= "number" or sh <= 0 then sh = 1080 end
    local scaleW = (sw - 24) / DASHBOARD_WIDTH
    local scaleH = (sh - 24) / DASHBOARD_HEIGHT
    local fitScale = math.max(0.50, math.min(1.0, scaleW, scaleH))
    if f.SetScale then
        f:SetScale(fitScale)
    end
end

function ns.RefreshConfigLockControls()
    if ns.blizzardLockCheck and ns.blizzardLockCheck.refresh then
        ns.blizzardLockCheck.refresh()
    end
    if not panel then return end
    if panel.lockBarsRow and panel.lockBarsRow.refresh then
        panel.lockBarsRow.refresh()
    end
    if panel.lockBarsQuickRow and panel.lockBarsQuickRow.refresh then
        panel.lockBarsQuickRow.refresh()
    end
    local lockRows = panel.hudGroupLockRows
    ---@cast lockRows table[]
    for _, row in ipairs(lockRows or {}) do
        if row.refresh then row.refresh() end
    end
    local unlocked = not (ns.AreBarsLocked and ns.AreBarsLocked())
    if panel.moveHeaderBtn and panel.moveHeaderText then
        if unlocked then
            panel.moveHeaderText:SetText("Lock Bars & Save")
            if panel.moveHeaderBg then panel.moveHeaderBg:SetColorTexture(0.08, 0.34, 0.20, 0.95) end
            if panel.moveHeaderBorder then panel.moveHeaderBorder:SetColorTexture(unpack(SST_THEME.accentGreen)) end
            panel.moveHeaderText:SetTextColor(unpack(SST_THEME.accentGreen))
        else
            panel.moveHeaderText:SetText("Unlock & Move Bars")
            if panel.moveHeaderBg then panel.moveHeaderBg:SetColorTexture(unpack(SST_THEME.bgCard)) end
            if panel.moveHeaderBorder then panel.moveHeaderBorder:SetColorTexture(unpack(SST_THEME.accentLime)) end
            panel.moveHeaderText:SetTextColor(unpack(SST_THEME.textPrimary))
        end
    end
end

function ns.RefreshTextureRows()
    if not panel or not panel.textureRows then return end
    local textureRows = panel.textureRows
    ---@cast textureRows table[]
    for _, row in ipairs(textureRows) do
        if row.refresh then row.refresh() end
    end
end

function ns.ResetConfigDefaults()
    if not ns.DB_DEFAULTS then return end
    -- End any live move-mode session first so its group-lock restoration
    -- cannot overwrite the default lock values written below.
    if ns.isMoveModeActive and ns.StopMoveMode then
        ns.StopMoveMode()
    end
    local db = EnsureDB()
    local preservedVersion = ns.DB_CURRENT_VERSION or db.version
    for key, defaultVal in pairs(ns.DB_DEFAULTS) do
        db[key] = DeepCopyTable(defaultVal)
    end
    if preservedVersion ~= nil then
        db.version = preservedVersion
    end
    db._preClassColors = nil
    db.mhPos = nil
    db.rangedPos = nil
    db.enemyPos = nil
    db.powerBarPos = nil
    db.configPos = nil

    if ns.ApplyLockBars then ns.ApplyLockBars() end
    if ns.RestoreAllBarPositions then ns.RestoreAllBarPositions() end
    RefreshAllVisualSubsystems()
    if panel and panel.RefreshAll then panel.RefreshAll() end
    if ns.blizzardCanvasFrame and ns.blizzardCanvasFrame.OnRefresh then
        ns.blizzardCanvasFrame.OnRefresh()
    end
    print("|cffE02000Super Swing Timer:|r All settings reset to v" .. (ns.GetDisplayVersion and ns.GetDisplayVersion() or "v?"):gsub("^v", "") .. " defaults.")
end

-- ============================================================
-- Blizzard Menu -> Options -> AddOns Landing Canvas
-- ============================================================
---@return Frame
local function CreateBlizzardOptionsCanvas()
    local f = CreateOptionalBackdropFrame("Frame", "SuperSwingTimerBlizzardOptionsPanel", UIParent)
    f.name = "Super Swing Timer"
    f.icon = "Interface\\Icons\\INV_Sword_27"
    PaintFlatBox(f, SST_THEME.bgOuter, SST_THEME.borderSubtle)

    local banner = CreateOptionalBackdropFrame("Frame", nil, f)
    banner:SetHeight(84)
    banner:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -16)
    banner:SetPoint("TOPRIGHT", f, "TOPRIGHT", -16, -16)
    PaintFlatBox(banner, SST_THEME.bgHeader, SST_THEME.borderBronze)

    local logo = banner:CreateTexture(nil, "ARTWORK")
    logo:SetSize(64, 64)
    logo:SetPoint("LEFT", banner, "LEFT", 12, 0)
    logo:SetTexture(LOGO_64_PATH)

    local title = banner:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 14, -8)
    ApplyFont(title, 18, "OUTLINE")
    title:SetTextColor(unpack(SST_THEME.textPrimary))
    local verText = ns.GetDisplayVersion and ns.GetDisplayVersion() or "v?"
    title:SetText("SUPER SWING TIMER  |cffE02000" .. verText .. "|r")

    local sub = banner:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetPoint("RIGHT", banner, "RIGHT", -16, 0)
    sub:SetJustifyH("LEFT")
    ApplyFont(sub, 11)
    sub:SetTextColor(unpack(SST_THEME.textSecondary))
    sub:SetText("Client: " .. GetClientLabelText() .. "  |  Precision Swing, Weaving, Seal Twist & Aura Suite")

    local slashCard = CreateOptionalBackdropFrame("Frame", nil, f)
    slashCard:SetHeight(72)
    slashCard:SetPoint("TOPLEFT", banner, "BOTTOMLEFT", 0, -14)
    slashCard:SetPoint("TOPRIGHT", banner, "BOTTOMRIGHT", 0, -14)
    PaintFlatBox(slashCard, SST_THEME.bgSidebar, SST_THEME.accentLime)

    local slashTitle = slashCard:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    slashTitle:SetPoint("TOPLEFT", slashCard, "TOPLEFT", 16, -12)
    ApplyFont(slashTitle, 14, "OUTLINE")
    slashTitle:SetTextColor(unpack(SST_THEME.accentLime))
    slashTitle:SetText("Slash Command:  |cffffffff/sst|r   (/super, /swang, /stt)")

    local slashDesc = slashCard:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slashDesc:SetPoint("TOPLEFT", slashTitle, "BOTTOMLEFT", 0, -6)
    slashDesc:SetPoint("RIGHT", slashCard, "RIGHT", -16, 0)
    slashDesc:SetJustifyH("LEFT")
    ApplyFont(slashDesc, 11)
    slashDesc:SetTextColor(unpack(SST_THEME.textSecondary))
    slashDesc:SetText("Type /sst in chat anytime to open the 860x1080 Settings Dashboard, or use /sst unlock, /sst test, /sst glow, /sst diag, /sst reset.")

    local openBtn = CreateOptionalBackdropFrame("Button", nil, f)
    openBtn:SetSize(270, 36)
    openBtn:SetPoint("TOPLEFT", slashCard, "BOTTOMLEFT", 0, -16)
    PaintFlatBox(openBtn, SST_THEME.bgCardActive, SST_THEME.accentLime)
    local openTxt = openBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    openTxt:SetPoint("CENTER")
    ApplyFont(openTxt, 13, "OUTLINE")
    openTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    openTxt:SetText("Open Dashboard (/sst)")
    openBtn:SetScript("OnClick", function()
        CloseBlizzardSettingsFrames()
        if ns.ShowDashboard then
            ns.ShowDashboard("general")
        else
            ns.ToggleConfig()
        end
    end)
    openBtn:SetScript("OnEnter", function(self) PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.textPrimary) end)
    openBtn:SetScript("OnLeave", function(self) PaintFlatBox(self, SST_THEME.bgCardActive, SST_THEME.accentLime) end)
    f.openDashboardBtn = openBtn

    local diagBtn = CreateOptionalBackdropFrame("Button", nil, f)
    diagBtn:SetSize(200, 36)
    diagBtn:SetPoint("LEFT", openBtn, "RIGHT", 10, 0)
    PaintFlatBox(diagBtn, SST_THEME.bgCard, SST_THEME.borderBronze)
    local diagTxt = diagBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    diagTxt:SetPoint("CENTER")
    ApplyFont(diagTxt, 12, "OUTLINE")
    diagTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    diagTxt:SetText("Diagnostics (/sst diag)")
    diagBtn:SetScript("OnClick", function()
        CloseBlizzardSettingsFrames()
        if ns.ShowDashboard then ns.ShowDashboard("diagnostics") end
    end)

    local moveBtn = CreateOptionalBackdropFrame("Button", nil, f)
    moveBtn:SetSize(180, 28)
    moveBtn:SetPoint("TOPLEFT", openBtn, "BOTTOMLEFT", 0, -10)
    PaintFlatBox(moveBtn, SST_THEME.bgCard, SST_THEME.accentGreen)
    local moveTxt = moveBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    moveTxt:SetPoint("CENTER")
    ApplyFont(moveTxt, 11)
    moveTxt:SetTextColor(unpack(SST_THEME.accentGreen))
    moveTxt:SetText("Unlock & Move Bars")
    moveBtn:SetScript("OnClick", function()
        CloseBlizzardSettingsFrames()
        if ns.StartMoveMode then ns.StartMoveMode() end
    end)

    local testBtn = CreateOptionalBackdropFrame("Button", nil, f)
    testBtn:SetSize(150, 28)
    testBtn:SetPoint("LEFT", moveBtn, "RIGHT", 10, 0)
    PaintFlatBox(testBtn, SST_THEME.bgCard, SST_THEME.borderSubtle)
    local testTxt = testBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    testTxt:SetPoint("CENTER")
    ApplyFont(testTxt, 11)
    testTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    testTxt:SetText("Preview Bars 20s")
    testBtn:SetScript("OnClick", function()
        CloseBlizzardSettingsFrames()
        StartBarTestPreview(20)
    end)

    local resetBtn = CreateOptionalBackdropFrame("Button", nil, f)
    resetBtn:SetSize(150, 28)
    resetBtn:SetPoint("LEFT", testBtn, "RIGHT", 10, 0)
    PaintFlatBox(resetBtn, SST_THEME.bgCard, SST_THEME.accentRed)
    local resetTxt = resetBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    resetTxt:SetPoint("CENTER")
    ApplyFont(resetTxt, 11)
    resetTxt:SetTextColor(unpack(SST_THEME.accentRed))
    resetTxt:SetText("Reset Defaults")
    resetBtn:SetScript("OnClick", function()
        ns.ResetConfigDefaults()
    end)

    local quickHeader = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    quickHeader:SetPoint("TOPLEFT", moveBtn, "BOTTOMLEFT", 0, -20)
    ApplyFont(quickHeader, 12, "OUTLINE")
    quickHeader:SetTextColor(unpack(SST_THEME.accentLime))
    quickHeader:SetText("QUICK TOGGLES")

    local checks = {}
    ---@param label string
    ---@param getFn fun():boolean|nil
    ---@param setFn fun(value: boolean):nil
    ---@param anchor Frame?
    ---@return Frame
    local function AddQuickCheck(label, getFn, setFn, anchor)
        local cb = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
        cb:SetSize(24, 24)
        if anchor then
            cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
        else
            cb:SetPoint("TOPLEFT", quickHeader, "BOTTOMLEFT", 0, -8)
        end
        local lbl = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lbl:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        ApplyFont(lbl, 11)
        lbl:SetTextColor(unpack(SST_THEME.textPrimary))
        lbl:SetText(label)
        cb:SetScript("OnClick", function(self) setFn(self:GetChecked() == true) end)
        cb.refresh = function() cb:SetChecked(getFn() == true) end
        checks[#checks + 1] = cb
        return cb
    end

    local lockCb = AddQuickCheck(
        "Lock Bars",
        function() return GetDBVal("lockBars") == true end,
        function(val)
            if val and ns.StopMoveMode then
                ns.StopMoveMode()
            elseif not val and ns.StartMoveMode then
                ns.StartMoveMode()
            else
                SetDBVal("lockBars", val)
                if ns.ApplyLockBars then ns.ApplyLockBars() end
            end
        end
    )
    ns.blizzardLockCheck = lockCb

    local prevCb = AddQuickCheck(
        "Minimal Mode (Sparks Only, Transparent Backgrounds)",
        function() return GetDBVal("minimalMode") == true end,
        function(val)
            SetDBVal("minimalMode", val)
            if ns.ApplyMinimalMode then ns.ApplyMinimalMode(val) end
        end,
        lockCb
    )

    if ns.HasNativeSwingTimer and ns.HasNativeSwingTimer() then
        prevCb = AddQuickCheck(
            "|cffE02000Hide Blizzard Default Swing Bars (WoW Forever)|r",
            function() return GetDBVal("hideBlizzardSwingBars") ~= false end,
            function(val)
                SetDBVal("hideBlizzardSwingBars", val)
                if ns.ApplyBlizzardSwingTimerVisibility then ns.ApplyBlizzardSwingTimerVisibility(val) end
            end,
            prevCb
        )
    end

    AddQuickCheck(
        "Enable Expiring & Trigger Glow Effects",
        function() return GetDBVal("showGlowEffects") ~= false end,
        function(val)
            SetDBVal("showGlowEffects", val)
            if ns.Glow and ns.Glow.Refresh then ns.Glow.Refresh() end
            if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
        end,
        prevCb
    )

    local function RefreshAllChecks()
        for _, cb in ipairs(checks) do
            if cb.refresh then cb.refresh() end
        end
    end

    f.OnRefresh = RefreshAllChecks
    f.OnDefault = function()
        ns.ResetConfigDefaults()
        RefreshAllChecks()
    end
    f.OnCommit = function()
        if ns.ApplyVisibility then ns.ApplyVisibility() end
    end
    f:HookScript("OnShow", RefreshAllChecks)

    ---@type (fun(frame: Frame):nil)?
    local interfaceOptionsAddCategory = rawget(_G, "InterfaceOptions_AddCategory")
    if interfaceOptionsAddCategory then
        interfaceOptionsAddCategory(f)
    else
        ---@type table?
        local settings = rawget(_G, "Settings")
        if settings and settings.RegisterCanvasLayoutCategory and settings.RegisterAddOnCategory then
            ---@type table?
            local category = settings.RegisterCanvasLayoutCategory(f, f.name)
            settings.RegisterAddOnCategory(category)
            f.settingsCategory = category
        end
    end

    ns.blizzardCanvasFrame = f
    return f
end

-- ============================================================
-- Page Content Builders (One Builder Per Sidebar Tab)
-- ============================================================
---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildGeneralTab(addRow, content)
    addRow("general", CreateNoticeBox(
        content,
        SST_THEME.accentLime,
        "Super Swing Timer  |  " .. GetClientLabelText() .. "  |  " .. (ns.GetDisplayVersion and ns.GetDisplayVersion() or "v?"),
        "Use /sst to toggle this dashboard, /sst unlock to drag bars, /sst test to preview swings, or /sst diag for live addon telemetry."
    ), "overview welcome slash sst")

    addRow("general", CreateSectionBanner(content, "QUICK WORKSPACE CONTROLS", "Lock state, bar positioning, and visual mode shortcuts."), "quick controls")

    local lockRow = CreatePillToggleCard(
        content,
        "Lock Bars",
        "Disable dragging and mouse interception on swing bars during combat.",
        function() return GetDBVal("lockBars") == true end,
        function(val)
            if val and ns.StopMoveMode then
                ns.StopMoveMode()
            elseif not val and ns.StartMoveMode then
                ns.StartMoveMode()
            else
                SetDBVal("lockBars", val)
                if ns.ApplyLockBars then ns.ApplyLockBars() end
            end
        end,
        "Locks or unlocks bars for repositioning. Equivalent to /sst lock and /sst unlock."
    )
    panel.lockBarsRow = lockRow
    panel.lockBarsQuickRow = lockRow

    local mainHudLockRow = CreatePillToggleCard(
        content,
        "Lock Main Cooldown Group",
        "Locks the main Cooldown HUD group for detached dragging. Fully independent of the master Lock Bars toggle above: unlock this group (Detached anchor + Move Mode) to drag it even while the swing bars stay locked.",
        function() return GetDBVal("cooldownHudLocked") ~= false end,
        function(val)
            SetDBVal("cooldownHudLocked", val)
            if ns.isMoveModeActive and ns.RecordMoveModeGroupLockChoice then
                ns.RecordMoveModeGroupLockChoice("main", val)
            end
            if ns.SetCooldownHUDMoveOverlay and ns.isMoveModeActive then
                ns.SetCooldownHUDMoveOverlay(ns.IsHudGroupLocked("main") ~= true)
            end
            if ns.UpdateCooldownHUD then ns.UpdateCooldownHUD(true) end
        end,
        "Main cooldown HUD group lock, independent of the utility and class-utility groups."
    )
    panel.hudGroupLockRows = { mainHudLockRow }
    addRow("general", mainHudLockRow, "main cooldown group lock move drag")

    local utilityLockRow = CreatePillToggleCard(
        content,
        "Lock Utility Cooldown Group",
        "Locks the defensive/utility cooldown group that sits right of the swing bars. Unlock it in move mode to drag the group on its own.",
        function() return GetDBVal("utilityHudLocked") ~= false end,
        function(val)
            SetDBVal("utilityHudLocked", val)
            if ns.isMoveModeActive and ns.RecordMoveModeGroupLockChoice then
                ns.RecordMoveModeGroupLockChoice("utility", val)
            end
            if ns.UpdateCooldownHUD then ns.UpdateCooldownHUD(true) end
        end,
        "Utility cooldown group lock, independent of the main bars."
    )
    table.insert(panel.hudGroupLockRows, utilityLockRow)
    addRow("general", utilityLockRow, "utility cooldown group lock move drag")

    local classUtilityLockRow = CreatePillToggleCard(
        content,
        "Lock Class Utility HUD",
        "Locks the Class Utility HUD (shouts, blessings, shields, aspects, Hunter traps). Unlock it in move mode to drag the group on its own.",
        function() return GetDBVal("classUtilityHudLocked") ~= false end,
        function(val)
            SetDBVal("classUtilityHudLocked", val)
            if ns.isMoveModeActive and ns.RecordMoveModeGroupLockChoice then
                ns.RecordMoveModeGroupLockChoice("classUtility", val)
            end
            if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0) end
            if ns.SyncUtilityGroupMoveState then ns.SyncUtilityGroupMoveState() end
            if ns.RefreshForeverUtilityAnchor then ns.RefreshForeverUtilityAnchor() end
        end,
        "Class utility HUD lock, independent of the main bars."
    )
    table.insert(panel.hudGroupLockRows, classUtilityLockRow)
    addRow("general", classUtilityLockRow, "class utility group hud lock move drag")
    addRow("general", lockRow, "lock bars unlock move drag")

    local minimalRow = CreatePillToggleCard(
        content,
        "Minimal Mode (Sparks Only)",
        "Hide status bar fills and borders so only moving sparks and weave cues show.",
        function() return GetDBVal("minimalMode") == true end,
        function(val)
            SetDBVal("minimalMode", val)
            if ns.ApplyMinimalMode then ns.ApplyMinimalMode(val) end
        end
    )
    panel.minimalModeRow = minimalRow
    addRow("general", minimalRow, "minimal mode sparks transparent")

    local classColRow = CreatePillToggleCard(
        content,
        "Use Class Colors for Main / Off-Hand / Ranged Bars",
        "Tint primary swing bars automatically using your Blizzard class color.",
        function() return GetDBVal("useClassColors") == true end,
        function(val)
            if val then
                SavePreClassColorState()
            else
                RestoreColorsAfterClassToggleDisabled()
            end
            SetDBVal("useClassColors", val)
            if ns.ApplyBarColors then ns.ApplyBarColors() end
            if panel and panel.RefreshAll then panel.RefreshAll() end
        end
    )
    panel.useClassColorsRow = classColRow
    addRow("general", classColRow, "class colors mh oh ranged tint")

    local advRow = CreatePillToggleCard(
        content,
        "Show Advanced Visual & Calibration Settings",
        "Reveal granular layer, blend, triangle, and seal-twist latency calibration controls.",
        function() return GetDBVal("showAdvanced") == true end,
        function(val)
            SetDBVal("showAdvanced", val)
            if panel and panel.ReflowConfigSections then panel.ReflowConfigSections() end
        end
    )
    addRow("general", advRow, "advanced expert settings reveal")

    addRow("general", CreateFlatActionCard(
        content,
        "Restore Default Bar Positions",
        "Reset dragged bar coordinates without wiping colors, textures, or class toggles.",
        "Restore Positions",
        SST_THEME.accentLime,
        function()
            if ns.RestoreAllBarPositions then ns.RestoreAllBarPositions() end
            print("|cffE02000Super Swing Timer:|r Restored default bar positions.")
        end
    ), "restore default bar positions center anchor")

    addRow("general", CreateSectionBanner(content, "ACTIVE BARS & OVERLAYS", "Choose which swing timers, resource bars, and feedback effects run."), "bars timers visibility")

    panel.showMHRow = addRow("general", CreatePillToggleCard(
        content, "Show Main Hand Bar", "Display primary main-hand melee swing timer.",
        function() return GetDBVal("showMH") ~= false end,
        function(val) SetDBVal("showMH", val); if ns.ApplyVisibility then ns.ApplyVisibility() end end
    ), "main hand bar mh")

    panel.showOHRow = addRow("general", CreatePillToggleCard(
        content, "Show Off Hand Bar", "Display secondary off-hand timer when dual-wielding.",
        function() return GetDBVal("showOH") ~= false end,
        function(val) SetDBVal("showOH", val); if ns.ApplyVisibility then ns.ApplyVisibility() end end
    ), "off hand bar oh dual wield")

    panel.showRangedRow = addRow("general", CreatePillToggleCard(
        content, "Show Ranged / Auto Shot Bar", "Display bow, gun, crossbow, and wand swing/cast timers.",
        function() return GetDBVal("showRanged") ~= false end,
        function(val) SetDBVal("showRanged", val); if ns.ApplyVisibility then ns.ApplyVisibility() end end
    ), "ranged bar auto shot wand hunter")

    panel.showEnemyRow = addRow("general", CreatePillToggleCard(
        content, "Show Enemy Swing Bar", "Track target melee swing timer to time jousting, parries, and weaves.",
        function() return GetDBVal("showEnemy") ~= false end,
        function(val) SetDBVal("showEnemy", val); if ns.ApplyVisibility then ns.ApplyVisibility() end end
    ), "enemy target swing bar")

    addRow("general", CreatePillToggleCard(
        content, "Show Class Resource / Power Bar", "Unified Rage, Energy, or Mana bar anchored neatly under your swing stack.",
        function() return GetDBVal("showPowerBar") ~= false end,
        function(val)
            SetDBVal("showPowerBar", val)
            if ns.ApplyVisibility then ns.ApplyVisibility() end
            if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end
        end
    ), "power bar rage energy mana resource")

    addRow("general", CreatePillToggleCard(
        content, "Show Swing Completion Flash", "Subtle crisp flash animation when a melee or ranged swing lands.",
        function() return GetDBVal("showSwingFlash") ~= false end,
        function(val) SetDBVal("showSwingFlash", val) end
    ), "swing completion flash pulse")

    addRow("general", CreateDashboardSliderCard(
        content, "Swing Flash Duration (s)", 0.03, 0.6, 0.01,
        function() return GetDBVal("swingFlashDuration") or 0.15 end,
        function(val) SetDBVal("swingFlashDuration", val) end
    , nil, nil, "swingFlashDuration"), "swing flash duration seconds", true)

    addRow("general", CreatePillToggleCard(
        content, "Show GCD Expiry Markers", "Gold ticks on the swing bars at the point the current GCD expires.",
        function() return GetDBVal("showGCDMarkers") ~= false end,
        function(val) SetDBVal("showGCDMarkers", val) end
    ), "gcd expiry markers swing bars")

    addRow("general", CreatePillToggleCard(
        content, "Show Power Cost Ghost", "Ghost segment on the power bar showing the next spell's power cost (dark red when unaffordable).",
        function() return GetDBVal("showPowerCostSeg") == true end,
        function(val) SetDBVal("showPowerCostSeg", val); if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end end
    ), "power cost ghost segment next spell")

    addRow("general", CreatePillToggleCard(
        content, "Show GCD Ticker Bar", "Thin live Global Cooldown progress stripe beneath your power bar.",
        function() return GetDBVal("showGcdTicker") ~= false end,
        function(val)
            SetDBVal("showGcdTicker", val)
            if ns.ApplyVisibility then ns.ApplyVisibility() end
        end
    ), "gcd global cooldown ticker")

    addRow("general", CreatePillToggleCard(
        content, "Enable LibCustomGlow Effects", "Master toggle for pixel/autocast glows on procs, seal twist, and aura timers.",
        function() return GetDBVal("showGlowEffects") ~= false end,
        function(val)
            SetDBVal("showGlowEffects", val)
            if ns.Glow and ns.Glow.Refresh then ns.Glow.Refresh() end
            if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
        end
    ), "glow effects libcustomglow proc aura")
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildSizingTab(addRow, content)
    addRow("sizing", CreateSectionBanner(content, "CORE BAR DIMENSIONS", "Master scale, bar geometry, and border thickness."), "size scale width height")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Global UI Scale", 0.5, 3.0, 0.1,
        function() return GetDBVal("globalScale") or 1.0 end,
        function(v)
            SetDBVal("globalScale", v)
            if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
        end,
        "Proportionally scales every Super Swing Timer bar, spark, marker, and icon row."
    , nil, "globalScale"), "global scale multiplier")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Swing Bar Width (px)", 100, 400, 10,
        function() return GetDBVal("barWidth") or 240 end,
        function(v)
            SetDBVal("barWidth", v)
            if ns.ApplyBarSize then ns.ApplyBarSize(v, (GetDBVal("barHeight") --[[@as number?]]) or 15) end
        end
    , nil, nil, "barWidth"), "bar width")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Swing Bar Height (px)", 10, 40, 1,
        function() return GetDBVal("barHeight") or 15 end,
        function(v)
            SetDBVal("barHeight", v)
            if ns.ApplyBarSize then ns.ApplyBarSize((GetDBVal("barWidth") --[[@as number?]]) or 240, v) end
        end
    , nil, nil, "barHeight"), "bar height")

    local powerSlider = CreateDashboardSliderCard(
        content, "Power / Resource Bar Height (px)", 6, 30, 1,
        function() return GetDBVal("powerBarHeight") or 14 end,
        function(v)
            SetDBVal("powerBarHeight", v)
            ns.POWER_BAR_HEIGHT = v
            if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
        end,
        "Height of the shared Rage, Energy, or Mana bar below the swing timers."
    , nil, "powerBarHeight")
    panel.powerBarHeightSlider = powerSlider
    addRow("sizing", powerSlider, "power bar height rage mana energy")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Hunter Cast Bar Height (px)", 4, 30, 1,
        function() return GetDBVal("hunterCastBarHeight") or 15 end,
        function(v)
            SetDBVal("hunterCastBarHeight", v)
            ns.HUNTER_CAST_BAR_HEIGHT = v
            if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
        end
    , nil, nil, "hunterCastBarHeight"), "hunter cast bar height aimed steady")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Bar Border Size (px)", 0, 6, 1,
        function() return GetDBVal("barBorderSize") or 1 end,
        function(v)
            if ns.ApplyBarBorderSize then ns.ApplyBarBorderSize(v) else SetDBVal("barBorderSize", v) end
        end
    , nil, nil, "barBorderSize"), "bar border size thickness")

    addRow("sizing", CreateSectionBanner(content, "CLASS MODULE SIZING", "Fine-tune helper bars, energy/range ticks, and buff/debuff icon rows."), "class size icons helpers")

    addRow("sizing", CreateDashboardSliderCard(
        content, "Hunter Range Helper Width (px)", 2, 20, 1,
        function() return GetDBVal("hunterRangeHelperWidth") or 7 end,
        function(v)
            SetDBVal("hunterRangeHelperWidth", v)
            if ns.UpdateHunterRangeHelperVisual then ns.UpdateHunterRangeHelperVisual() end
        end
    , nil, nil, "hunterRangeHelperWidth"), "hunter range helper width", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Hunter Rapid Fire Bar Height (px)", 2, 20, 1,
        function() return GetDBVal("hunterRapidFireBarHeight") or 4 end,
        function(v)
            SetDBVal("hunterRapidFireBarHeight", v)
            if ns.UpdateHunterRapidFire then ns.UpdateHunterRapidFire(0, true, nil) end
        end
    , nil, nil, "hunterRapidFireBarHeight"), "hunter rapid fire bar height", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Warrior Shield Block Bar Height (px)", 2, 20, 1,
        function() return GetDBVal("warriorShieldBlockBarHeight") or 4 end,
        function(v)
            SetDBVal("warriorShieldBlockBarHeight", v)
            if ns.UpdateWarriorShieldBlockBar then ns.UpdateWarriorShieldBlockBar(0, true, nil) end
        end
    , nil, nil, "warriorShieldBlockBarHeight"), "warrior shield block bar height", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Rogue Slice & Dice Bar Height (px)", 2, 20, 1,
        function() return GetDBVal("rogueSliceAndDiceBarHeight") or 4 end,
        function(v)
            SetDBVal("rogueSliceAndDiceBarHeight", v)
            if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
        end
    , nil, nil, "rogueSliceAndDiceBarHeight"), "rogue slice and dice snd height", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Rogue Adrenaline Rush Bar Height (px)", 2, 20, 1,
        function() return GetDBVal("rogueAdrenalineRushBarHeight") or 4 end,
        function(v)
            SetDBVal("rogueAdrenalineRushBarHeight", v)
            if ns.ApplyGlobalScale then ns.ApplyGlobalScale() end
        end
    , nil, nil, "rogueAdrenalineRushBarHeight"), "rogue adrenaline rush bar height", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Rogue Energy Tick Bar Width (px)", 2, 20, 1,
        function() return GetDBVal("rogueEnergyTickBarWidth") or 4 end,
        function(v)
            SetDBVal("rogueEnergyTickBarWidth", v)
            if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end
        end
    , nil, nil, "rogueEnergyTickBarWidth"), "rogue energy tick width", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Druid Energy Tick Bar Width (px)", 2, 20, 1,
        function() return GetDBVal("druidEnergyTickBarWidth") or 4 end,
        function(v)
            SetDBVal("druidEnergyTickBarWidth", v)
            if ns.UpdateDruidEnergyTickVisual then ns.UpdateDruidEnergyTickVisual() end
        end
    , nil, nil, "druidEnergyTickBarWidth"), "druid energy tick width", true)

    addRow("sizing", CreateDashboardSliderCard(
        content, "Shaman Lightning Tracker Gap (px)", 0, 24, 1,
        function() return GetDBVal("shamanLightningTrackerGap") or 6 end,
        function(v)
            SetDBVal("shamanLightningTrackerGap", v)
            if ns.UpdateLightningShieldVisual then ns.UpdateLightningShieldVisual() end
        end
    , nil, nil, "shamanLightningTrackerGap"), "shaman lightning tracker gap", true)

    for classToken, key in pairs(BUFF_SIZE_KEYS) do
        local label = (CLASS_LABELS[classToken] or classToken) .. " Buff Icon Size (px)"
        addRow("sizing", CreateDashboardSliderCard(
            content, label, 12, 48, 2,
            function() return GetDBVal(key) or 30 end,
            function(v)
                SetDBVal(key, v)
                RefreshClassBuffIcons(classToken)
            end,
            nil, nil, key
        ), "buff icon size " .. classToken:lower())
    end

end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildVisualsTab(addRow, content)
    panel.textureRows = {}

    addRow("visuals", CreateSectionBanner(content, "STATUS BAR TEXTURES & LAYERS", "Browse bundled LSM/WeakAuras textures and control draw ordering."), "texture background border blend")

    local barTexRow = CreateDashboardTextureCard(
        content, "Melee & Resource Bar Texture",
        function() return ns.GetBarTexture and ns.GetBarTexture() or (GetDBVal("barTexture") --[[@as (string|number)?]]) end,
        function(path)
            if ns.ApplyBarTexture then ns.ApplyBarTexture(path, ns.GetBarTextureLayer()) else SetDBVal("barTexture", path) end
        end,
        { allowedUsages = { bar = true, both = true } }
    )
    panel.barTextureRow = barTexRow
    panel.textureRows[#panel.textureRows + 1] = barTexRow
    addRow("visuals", barTexRow, "bar texture melee statusbar")

    local rangedTexRow = CreateDashboardTextureCard(
        content, "Ranged & Cast Bar Texture",
        function() return ns.GetRangedBarTexture and ns.GetRangedBarTexture() or (GetDBVal("rangedBarTexture") --[[@as (string|number)?]]) end,
        function(path)
            if ns.ApplyRangedBarTexture then ns.ApplyRangedBarTexture(path, ns.GetBarTextureLayer()) else SetDBVal("rangedBarTexture", path) end
        end,
        { allowedUsages = { bar = true, both = true } }
    )
    panel.rangedTextureRow = rangedTexRow
    panel.textureRows[#panel.textureRows + 1] = rangedTexRow
    addRow("visuals", rangedTexRow, "ranged auto shot bar texture")

    panel.barLayerRow = addRow("visuals", CreateDashboardCycleCard(
        content, "Bar Fill Draw Layer", TEXTURE_LAYER_OPTIONS,
        function() return GetDBVal("barTextureLayer") or "ARTWORK" end,
        function(val) if ns.ApplyBarTextureLayer then ns.ApplyBarTextureLayer(val) else SetDBVal("barTextureLayer", val) end; if ns.RefreshTextureRows then ns.RefreshTextureRows() end end
    ), "bar draw layer", true)

    panel.indicatorBlendModeRow = addRow("visuals", CreateDashboardCycleCard(
        content, "Spark & Marker Blend Mode", INDICATOR_BLEND_OPTIONS,
        function() return GetDBVal("indicatorBlendMode") or "ADD" end,
        function(val) if ns.ApplyIndicatorBlendMode then ns.ApplyIndicatorBlendMode(val) else SetDBVal("indicatorBlendMode", val) end; if ns.RefreshTextureRows then ns.RefreshTextureRows() end end
    ), "indicator blend mode add glow opaque", true)

    panel.backgroundColorRow = addRow("visuals", CreateDashboardColorCard(
        content, "Bar Background Color", "barBackgroundColor", {
            allowAlpha = true,
            getColor = function() return ns.GetBarBackgroundColor and ns.GetBarBackgroundColor() or (GetDBVal("barBackgroundColor") --[[@as SSTColor?]]) end,
            applyColor = function(r, g, b, a)
                if ns.ApplyBarBackgroundColor then ns.ApplyBarBackgroundColor({ r = r, g = g, b = b, a = a }) end
            end,
        }
    ), "bar background color")

    panel.backgroundAlphaSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Bar Background Alpha", 0.0, 1.0, 0.05,
        function() return ns.GetBarBackgroundAlpha and ns.GetBarBackgroundAlpha() or GetDBVal("barBackgroundAlpha") or 0.85 end,
        function(v) if ns.ApplyBarBackgroundAlpha then ns.ApplyBarBackgroundAlpha(v) else SetDBVal("barBackgroundAlpha", v) end end
    , nil, nil, "barBackgroundAlpha"), "bar background opacity alpha")

    panel.barBorderColorRow = addRow("visuals", CreateDashboardColorCard(
        content, "Bar Border Color", "barBorderColor", {
            allowAlpha = true,
            getColor = function() return ns.GetBarBorderColor and ns.GetBarBorderColor() or (GetDBVal("barBorderColor") --[[@as SSTColor?]]) end,
            applyColor = function(r, g, b, a)
                if ns.ApplyBarBorderColor then ns.ApplyBarBorderColor({ r = r, g = g, b = b, a = a }) end
            end,
        }
    ), "bar border color")

    addRow("visuals", CreateSectionBanner(content, "PRIMARY SWING SPARK", "Configure the moving leading-edge spark on swing bars."), "spark width height color")

    local sparkTexRow = CreateDashboardTextureCard(
        content, "Spark Texture",
        function() return ns.GetSparkTexture and ns.GetSparkTexture() or (GetDBVal("sparkTexture") --[[@as (string|number)?]]) end,
        function(path)
            SetDBVal("sparkTexture", path)
            if ns.ApplySparkSettings then
                ns.ApplySparkSettings(path, ns.GetSparkWidth(), ns.GetSparkHeight(), ns.GetSparkTextureLayer(), ns.GetSparkAlpha())
            end
        end,
        { allowedUsages = { indicator = true, both = true } }
    )
    panel.sparkTextureRow = sparkTexRow
    panel.textureRows[#panel.textureRows + 1] = sparkTexRow
    addRow("visuals", sparkTexRow, "spark texture")

    panel.sparkLayerRow = addRow("visuals", CreateDashboardCycleCard(
        content, "Spark Draw Layer", TEXTURE_LAYER_OPTIONS,
        function() return GetDBVal("sparkTextureLayer") or "OVERLAY" end,
        function(val) if ns.ApplySparkTextureLayer then ns.ApplySparkTextureLayer(val) else SetDBVal("sparkTextureLayer", val) end end
    ), "spark draw layer", true)

    panel.sparkColorRow = addRow("visuals", CreateDashboardColorCard(
        content, "Spark Tint Color", "sparkColor", {
            allowAlpha = true,
            getColor = function() return ns.GetSparkColor and ns.GetSparkColor() or (GetDBVal("sparkColor") --[[@as SSTColor?]]) end,
            applyColor = function(r, g, b, a)
                if ns.ApplySparkColor then ns.ApplySparkColor({ r = r, g = g, b = b, a = a }) end
            end,
        }
    ), "spark tint color")

    panel.sparkAlphaSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Spark Alpha", 0.0, 1.0, 0.05,
        function() return ns.GetSparkAlpha and ns.GetSparkAlpha() or 1.0 end,
        function(v) if ns.ApplySparkAlpha then ns.ApplySparkAlpha(v) else SetDBVal("sparkAlpha", v) end end
    , nil, nil, "sparkAlpha"), "spark alpha opacity", true)

    panel.sparkWidthSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Spark Width (px)", 2, 60, 1,
        function() return GetDBVal("sparkWidth") or 4 end,
        function(v)
            SetDBVal("sparkWidth", v)
            if ns.ApplySparkSettings then
                ns.ApplySparkSettings(ns.GetSparkTexture(), v, ns.GetSparkHeight(), ns.GetSparkTextureLayer(), ns.GetSparkAlpha(), nil)
            end
        end
    , nil, nil, "sparkWidth"), "spark width")

    panel.sparkHeightSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Spark Height (px; = bar height for full-height)", 2, 90, 1,
        function() return GetDBVal("sparkHeight") or 15 end,
        function(v)
            SetDBVal("sparkHeight", v)
            if ns.ApplySparkSettings then
                ns.ApplySparkSettings(ns.GetSparkTexture(), ns.GetSparkWidth(), v, ns.GetSparkTextureLayer(), ns.GetSparkAlpha(), nil)
            end
        end
    , nil, nil, "sparkHeight"), "spark height")

    addRow("visuals", CreateSectionBanner(content, "WEAVE SPARK & TRIANGLE MARKERS", "Advanced spellweave / clip-window spark & indicator geometry."), "weave spark triangle markers", true)

    local wsTexRow = CreateDashboardTextureCard(
        content, "Weave Spark Texture",
        function() return ns.GetWeaveSparkTexture and ns.GetWeaveSparkTexture() or (GetDBVal("weaveSparkTexture") --[[@as (string|number)?]]) end,
        function(path)
            SetDBVal("weaveSparkTexture", path)
            if ns.ApplyWeaveSparkSettings then
                ns.ApplyWeaveSparkSettings(path, ns.GetWeaveSparkWidth(), ns.GetWeaveSparkHeight(), ns.GetWeaveSparkLayer(), ns.GetWeaveSparkAlpha())
            end
        end,
        { allowedUsages = { indicator = true, both = true } }
    )
    panel.weaveSparkTextureRow = wsTexRow
    panel.textureRows[#panel.textureRows + 1] = wsTexRow
    addRow("visuals", wsTexRow, "weave spark texture", true)

    panel.weaveSparkLayerRow = addRow("visuals", CreateDashboardCycleCard(
        content, "Weave Spark Draw Layer", TEXTURE_LAYER_OPTIONS,
        function() return GetDBVal("weaveSparkTextureLayer") or "OVERLAY" end,
        function(val) if ns.ApplyWeaveSparkTextureLayer then ns.ApplyWeaveSparkTextureLayer(val) else SetDBVal("weaveSparkTextureLayer", val) end end
    ), "weave spark layer", true)

    panel.weaveSparkWidthSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Spark Width (px)", 2, 60, 1,
        function() return GetDBVal("weaveSparkWidth") or 4 end,
        function(v)
            SetDBVal("weaveSparkWidth", v)
            if ns.ApplyWeaveSparkSettings then
                ns.ApplyWeaveSparkSettings(ns.GetWeaveSparkTexture(), v, ns.GetWeaveSparkHeight(), ns.GetWeaveSparkLayer(), ns.GetWeaveSparkAlpha())
            end
        end
    , nil, nil, "weaveSparkWidth"), "weave spark width", true)

    panel.weaveSparkHeightSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Spark Height (px; = bar height for full-height)", 2, 100, 1,
        function() return GetDBVal("weaveSparkHeight") or 15 end,
        function(v)
            SetDBVal("weaveSparkHeight", v)
            if ns.ApplyWeaveSparkSettings then
                ns.ApplyWeaveSparkSettings(ns.GetWeaveSparkTexture(), ns.GetWeaveSparkWidth(), v, ns.GetWeaveSparkLayer(), ns.GetWeaveSparkAlpha())
            end
        end
    , nil, nil, "weaveSparkHeight"), "weave spark height", true)

    panel.weaveSparkAlphaSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Spark Alpha", 0.0, 1.0, 0.05,
        function() return GetDBVal("weaveSparkAlpha") or 0.95 end,
        function(v) if ns.ApplyWeaveSparkAlpha then ns.ApplyWeaveSparkAlpha(v) else SetDBVal("weaveSparkAlpha", v) end end
    , nil, nil, "weaveSparkAlpha"), "weave spark alpha", true)

    local wtTopRow = CreateDashboardTextureCard(
        content, "Weave Triangle Top Texture",
        function() return ns.GetWeaveTriangleTopTexture and ns.GetWeaveTriangleTopTexture() or (GetDBVal("weaveTriangleTopTexture") --[[@as (string|number)?]]) end,
        function(path)
            SetDBVal("weaveTriangleTopTexture", path)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    path, ns.GetWeaveTriangleBottomTexture(), ns.GetWeaveTriangleSize(),
                    ns.GetWeaveTriangleGap(), ns.GetWeaveTriangleLayer(), ns.GetWeaveTriangleAlpha()
                )
            end
        end,
        { allowedUsages = { indicator = true, both = true } }
    )
    panel.weaveTriangleTopRow = wtTopRow
    panel.textureRows[#panel.textureRows + 1] = wtTopRow
    addRow("visuals", wtTopRow, "weave triangle top texture", true)

    local wtBotRow = CreateDashboardTextureCard(
        content, "Weave Triangle Bottom Texture",
        function() return ns.GetWeaveTriangleBottomTexture and ns.GetWeaveTriangleBottomTexture() or (GetDBVal("weaveTriangleBottomTexture") --[[@as (string|number)?]]) end,
        function(path)
            SetDBVal("weaveTriangleBottomTexture", path)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    ns.GetWeaveTriangleTopTexture(), path, ns.GetWeaveTriangleSize(),
                    ns.GetWeaveTriangleGap(), ns.GetWeaveTriangleLayer(), ns.GetWeaveTriangleAlpha()
                )
            end
        end,
        { allowedUsages = { indicator = true, both = true } }
    )
    panel.weaveTriangleBottomRow = wtBotRow
    panel.textureRows[#panel.textureRows + 1] = wtBotRow
    addRow("visuals", wtBotRow, "weave triangle bottom texture", true)

    panel.weaveTriangleLayerRow = addRow("visuals", CreateDashboardCycleCard(
        content, "Weave Triangle Draw Layer", TEXTURE_LAYER_OPTIONS,
        function() return GetDBVal("weaveTriangleTextureLayer") or "OVERLAY" end,
        function(val)
            SetDBVal("weaveTriangleTextureLayer", val)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    ns.GetWeaveTriangleTopTexture(), ns.GetWeaveTriangleBottomTexture(),
                    ns.GetWeaveTriangleSize(), ns.GetWeaveTriangleGap(), val, ns.GetWeaveTriangleAlpha()
                )
            end
        end
    ), "weave triangle draw layer", true)

    addRow("visuals", CreateDashboardCycleCard(
        content, "Weave Marker / Cast Zone Layer", TEXTURE_LAYER_OPTIONS,
        function() return GetDBVal("weaveMarkerLayer") or "OVERLAY" end,
        function(val)
            SetDBVal("weaveMarkerLayer", val)
            if ns.ApplyWeaveMarkerLayer then ns.ApplyWeaveMarkerLayer(val) end
        end
    ), "weave marker cast zone layer", true)

    panel.weaveTriangleSizeSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Triangle Size (px)", 6, 24, 1,
        function() return GetDBVal("weaveTriangleSize") or 6 end,
        function(v)
            SetDBVal("weaveTriangleSize", v)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    ns.GetWeaveTriangleTopTexture(), ns.GetWeaveTriangleBottomTexture(),
                    v, ns.GetWeaveTriangleGap(), ns.GetWeaveTriangleLayer(), ns.GetWeaveTriangleAlpha()
                )
            end
        end
    , nil, nil, "weaveTriangleSize"), "weave triangle size", true)

    panel.weaveTriangleGapSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Triangle Gap (px)", 0, 6, 1,
        function() return GetDBVal("weaveTriangleGap") or 1 end,
        function(v)
            SetDBVal("weaveTriangleGap", v)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    ns.GetWeaveTriangleTopTexture(), ns.GetWeaveTriangleBottomTexture(),
                    ns.GetWeaveTriangleSize(), v, ns.GetWeaveTriangleLayer(), ns.GetWeaveTriangleAlpha()
                )
            end
        end
    , nil, nil, "weaveTriangleGap"), "weave triangle gap", true)

    panel.weaveTriangleAlphaSlider = addRow("visuals", CreateDashboardSliderCard(
        content, "Weave Triangle Alpha", 0.0, 1.0, 0.05,
        function() return GetDBVal("weaveTriangleAlpha") or 1.0 end,
        function(v)
            SetDBVal("weaveTriangleAlpha", v)
            if ns.ApplyWeaveTriangleSettings then
                ns.ApplyWeaveTriangleSettings(
                    ns.GetWeaveTriangleTopTexture(), ns.GetWeaveTriangleBottomTexture(),
                    ns.GetWeaveTriangleSize(), ns.GetWeaveTriangleGap(), ns.GetWeaveTriangleLayer(), v
                )
            end
        end
    , nil, nil, "weaveTriangleAlpha"), "weave triangle alpha", true)
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildColorsTab(addRow, content)
    panel.colorRows = {}

    ---@param label string
    ---@param key string
    ---@param allowAlpha boolean?
    ---@param searchTags string?
    ---@return Frame
    local function AddColor(label, key, allowAlpha, searchTags)
        local row = CreateDashboardColorCard(content, label, key, { allowAlpha = allowAlpha == true })
        panel.colorRows[#panel.colorRows + 1] = row
        addRow("colors", row, (searchTags or "") .. " " .. label .. " " .. key)
        return row
    end

    addRow("colors", CreateSectionBanner(content, "CORE SWING & GCD COLORS", "Primary swing timers, enemy timer, and global cooldown ticker."), "core colors mh oh ranged enemy gcd")
    AddColor("Main Hand Bar Color", "mh", false)
    AddColor("Off Hand Bar Color", "oh", false)
    AddColor("Ranged / Auto Shot Bar Color", "ranged", false)
    AddColor("Enemy Swing Bar Color", "enemy", false)
    AddColor("GCD Ticker Bar Color", "gcdTickerColor", true, "gcd global cooldown ticker")

    addRow("colors", CreateSectionBanner(content, "HUNTER & RANGE COLORS", "Auto-shot clip zones, Steady/Aimed cast bar, and exact distance bar bands."), "hunter colors range clip zone")
    AddColor("Hunter Cast Bar Color", "hunterCastBar", false)
    AddColor("Auto Shot Safe Color", "autoShotSafe", true)
    AddColor("Auto Shot Unsafe (Clip) Color", "autoShotUnsafe", true)
    AddColor("Range Helper: Melee (< 5y)", "hunterRangeMelee", false)
    AddColor("Range Helper: Sweet Spot (5-8y / Deadzone)", "hunterRangeSweetSpot", false)
    AddColor("Range Helper: In Ranged", "hunterRangeRanged", false)
    AddColor("Range Helper: Out of Range", "hunterRangeOutOfRange", false)
    AddColor("Rapid Fire Duration Bar Color", "rapidFireBar", false)

    addRow("colors", CreateSectionBanner(content, "WARRIOR, ROGUE, DRUID & SHAMAN COLORS", "Resource bars, energy ticks, combo points, procs, and queue tints."), "warrior rogue druid shaman colors")
    AddColor("Warrior Rage Bar Color", "warriorRageBarColor", false)
    AddColor("Warrior Shield Block Bar Color", "shieldBlockBar", false)
    AddColor("Rogue Sinister / Main Queue", "rogueSinister", false)
    AddColor("Rogue Energy Tick Marker", "rogueEnergyTick", false)
    -- No "Rogue Energy Bar Fill" row: ns.rogueEnergyTotalBar is never created,
    -- so the swatch edited a colour nothing paints.
    AddColor("Rogue Combo Points Color", "rogueComboPoints", false)
    AddColor("Druid Combo Points Color", "druidComboPoints", false)
    AddColor("Rogue Slice & Dice Bar Color", "rogueSliceAndDice", false)
    AddColor("Rogue Adrenaline Rush Color", "adrenalineRushBar", false)
    AddColor("Druid Energy Tick Marker", "druidEnergyTick", false)
    AddColor("Druid Mana Bar Color", "druidManaBarColor", false)
    AddColor("Shaman Lightning Shield Tracker", "shamanLightningShield", false)
    AddColor("Shaman Mana Bar Color", "shamanManaBarColor", false)

    addRow("colors", CreateSectionBanner(content, "PALADIN & SEAL COLORS", "Customize seal twist window highlight and per-seal main-hand bar colors."), "paladin seals colors twist")
    AddColor("Paladin Seal Twist Window", "sealTwist", true)
    AddColor("Paladin Mana Bar Color", "paladinManaBarColor", false)

    local order = ns.PALADIN_SEAL_FAMILY_ORDER or {
        "COMMAND", "CORRUPTION", "BLOOD", "MARTYR", "VENGEANCE",
        "JUSTICE", "WISDOM", "RIGHTEOUSNESS", "LIGHT", "CRUSADER",
    }
    for _, familyKey in ipairs(order) do
        local meta = ns.PALADIN_SEAL_FAMILIES and ns.PALADIN_SEAL_FAMILIES[familyKey]
        local sealTitle = (meta and meta.label) or ("Seal of " .. familyKey:sub(1, 1) .. familyKey:sub(2):lower())
        AddColor(sealTitle .. " Bar Color", "sealColor" .. familyKey, false, "paladin seal " .. familyKey)
    end
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildClassModulesTab(addRow, content)
    local pClass = GetPlayerClassToken()
    addRow("class", CreateNoticeBox(
        content,
        SST_THEME.accentGold,
        "Active Character: " .. (CLASS_LABELS[pClass] or pClass) .. "  (" .. GetClientLabelText() .. ")",
        "Showing module settings for " .. (CLASS_LABELS[pClass] or pClass) .. ". Class Utility and HUD icons live in the HUD & Cooldowns tab."
    ), "class modules player notice")

    if pClass == "PALADIN" then
        -- PALADIN
        addRow("class", CreateSectionBanner(content, "PALADIN — SEAL TWISTING & RETRIBUTION", "Dynamic/Fixed twist window math, SwedgeTimer reseal & judgement mechanics."), "paladin seal twist judgement")
        addRow("class", CreatePillToggleCard(
            content, "Color MH Bar by Active Seal", "Tint the Main Hand swing bar using the active seal's configured color.",
            function() return GetDBVal("showPaladinSealColor") ~= false end,
            function(v) SetDBVal("showPaladinSealColor", v); if ns.UpdatePaladinSealVisual then ns.UpdatePaladinSealVisual() end end
        ), "paladin seal color")
        addRow("class", CreatePillToggleCard(
            content, "Show Active Seal Name on MH Bar", "Overlay the active seal name directly on your Main Hand swing bar.",
            function() return GetDBVal("showPaladinSealLabel") ~= false end,
            function(v) SetDBVal("showPaladinSealLabel", v); if ns.UpdatePaladinSealVisual then ns.UpdatePaladinSealVisual() end end
        ), "paladin seal label")
        addRow("class", CreatePillToggleCard(
            content, "Show Judgement Readiness Marker", "Vertical marker showing when Judgement comes off cooldown within the current swing.",
            function() return GetDBVal("showPaladinJudgementMarker") ~= false end,
            function(v) SetDBVal("showPaladinJudgementMarker", v) end
        ), "paladin judgement marker")
        addRow("class", CreatePillToggleCard(
            content, "Flash Twist Zone on Twist Attempt / Success", "Purple flash when dual seals are queued and green flash on successful twist.",
            function() return GetDBVal("showPaladinTwistFlash") ~= false end,
            function(v) SetDBVal("showPaladinTwistFlash", v) end
        ), "paladin seal twist flash")
        addRow("class", CreatePillToggleCard(
            content, "Highlight Impossible Twist Windows", "Warn crimson when GCD + calibrated latency cannot clear before the swing lands.",
            function() return GetDBVal("showPaladinImpossibleTwist") ~= false end,
            function(v) SetDBVal("showPaladinImpossibleTwist", v) end
        ), "paladin seal twist impossible gcd warning")
        addRow("class", CreatePillToggleCard(
            content, "Glow MH Bar on Active Twist Window", "Gold border glow when you enter the actionable seal-twist zone.",
            function() return GetDBVal("showPaladinTwistGlow") ~= false end,
            function(v) SetDBVal("showPaladinTwistGlow", v) end
        ), "paladin seal twist glow")
        addRow("class", CreateDashboardCycleCard(
            content, "Twist Window Padding Mode", TWIST_PADDING_MODE_OPTIONS,
            function() return GetDBVal("paladinTwistPaddingMode") or "Dynamic" end,
            function(v) SetDBVal("paladinTwistPaddingMode", v); if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end end,
            "Dynamic adds 0.7x spell-queue latency; Fixed adds a constant ms offset; None uses pure 0.4s (0.2s SoD)."
        ), "paladin seal twist padding mode dynamic fixed none")
        addRow("class", CreateDashboardSliderCard(
            content, "Twist Fixed Padding (ms)", 0, 400, 10,
            function() return GetDBVal("paladinTwistFixedPaddingMs") or 0 end,
            function(v) SetDBVal("paladinTwistFixedPaddingMs", v); if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end end
        , nil, nil, "paladinTwistFixedPaddingMs"), "paladin seal twist fixed padding ms", true)
        addRow("class", CreateDashboardSliderCard(
            content, "Twist Lag Multiplier (Impossible Calc)", 0.5, 2.5, 0.1,
            function() return GetDBVal("paladinTwistLagMultiplier") or 1.4 end,
            function(v) SetDBVal("paladinTwistLagMultiplier", v); if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end end
        , nil, nil, "paladinTwistLagMultiplier"), "paladin seal twist lag multiplier", true)
        addRow("class", CreateDashboardSliderCard(
            content, "Twist Lag Offset (ms)", -200, 200, 10,
            function() return GetDBVal("paladinTwistLagOffsetMs") or 0 end,
            function(v) SetDBVal("paladinTwistLagOffsetMs", v); if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end end
        , nil, nil, "paladinTwistLagOffsetMs"), "paladin seal twist lag offset ms", true)
        addRow("class", CreatePillToggleCard(
            content, "Show Paladin Judgement Target Debuff Bar", "Track active Judgement of Wisdom / Light / Crusader duration on target.",
            function() return GetDBVal("showPaladinJudgementBar") ~= false end,
            function(v) SetDBVal("showPaladinJudgementBar", v); if ns.UpdatePaladinJudgementBar then ns.UpdatePaladinJudgementBar(true) end end
        ), "paladin judgement debuff bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Seal of Vengeance / Corruption Stack Bar", "Track target Holy Vengeance / Blood Corruption stacks and timer.",
            function() return GetDBVal("showPaladinSealVengeanceBar") ~= false end,
            function(v) SetDBVal("showPaladinSealVengeanceBar", v); if ns.UpdatePaladinSealVengeanceBar then ns.UpdatePaladinSealVengeanceBar(true) end end
        ), "paladin seal of vengeance corruption bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Paladin Buff & Proc Icon Row", "Display Vengeance, Art of War, SoR/Command buffs above the swing frame.",
            function() return GetDBVal("showPaladinBuffIcons") ~= false end,
            function(v) SetDBVal("showPaladinBuffIcons", v); RefreshClassBuffIcons("PALADIN") end
        ), "paladin buff icons")
    end

    if pClass == "HUNTER" then
        -- HUNTER
        addRow("class", CreateSectionBanner(content, "HUNTER — AUTO SHOT, RANGE & STINGS/TRAPS", "Exact target distance progress bar, Rapid Fire, stings, and trap debuff bars."), "hunter auto shot range trap")

        do
            local labelRow = CreateOptionalBackdropFrame("Frame", nil, content)
            labelRow:SetHeight(30)
            labelRow.layoutHeight = 30
            PaintFlatBox(labelRow, SST_THEME.bgCard, SST_THEME.borderSubtle)
            local lbl = labelRow:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            lbl:SetPoint("LEFT", labelRow, "LEFT", 14, 0)
            lbl:SetJustifyH("LEFT")
            ApplyFont(lbl, 12)
            lbl:SetTextColor(unpack(SST_THEME.textPrimary))
            lbl:SetText("Ranged Bar Default Label")
            local box = CreateFrame("EditBox", nil, labelRow)
            box:SetSize(150, 22)
            box:SetPoint("RIGHT", labelRow, "RIGHT", -12, 0)
            box:SetAutoFocus(false)
            box:SetMaxLetters(24)
            ApplyFont(box, 11)
            box:SetTextColor(unpack(SST_THEME.accentLime))
            box:SetText((GetDBVal("hunterRangedBarLabel") or "") --[[@as string]])
            ---@param self Frame
            local function OnLabelEnter(self)
                if ns.ApplyHunterRangedBarLabel then ns.ApplyHunterRangedBarLabel(self:GetText()) end
                self:ClearFocus()
            end
            ---@param self Frame
            local function OnLabelEscape(self)
                self:SetText((GetDBVal("hunterRangedBarLabel") or "") --[[@as string]])
                self:ClearFocus()
            end
            box:SetScript("OnEnterPressed", OnLabelEnter)
            box:SetScript("OnEscapePressed", OnLabelEscape)
            addRow("class", labelRow, "hunter ranged bar label text custom")
        end

        panel.showHunterRangeHelperRow = addRow("class", CreatePillToggleCard(
            content, "Show Exact Target Range Distance Bar", "Live distance progress bar + yard readout anchored left of your ranged timer.",
            function() return GetDBVal("showHunterRangeHelper") ~= false end,
            function(v) SetDBVal("showHunterRangeHelper", v); if ns.UpdateHunterRangeHelperVisual then ns.UpdateHunterRangeHelperVisual() end end
        ), "hunter range helper exact distance")
        addRow("class", CreatePillToggleCard(
            content, "Deadzone Audio Alert (5-8 yd)", "Play a subtle alert sound in combat when stepping into the 5-8 yd Hunter deadzone.",
            function() return GetDBVal("hunterDeadzoneSound") == true end,
            function(v) SetDBVal("hunterDeadzoneSound", v == true) end
        ), "hunter deadzone sound audio alert", true)
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Rapid Fire Duration Bar", "Progress bar above your swing stack while Rapid Fire / haste cooldowns run.",
            function() return GetDBVal("showHunterRapidFireBar") ~= false end,
            function(v) SetDBVal("showHunterRapidFireBar", v); if ns.UpdateHunterRapidFire then ns.UpdateHunterRapidFire(0, true) end end
        ), "hunter rapid fire bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Buff & Proc Icon Row", "Aspect indicator + Quick Shots, Lock and Load, Beast Within icons.",
            function() return GetDBVal("showHunterBuffIcons") ~= false end,
            function(v) SetDBVal("showHunterBuffIcons", v); RefreshClassBuffIcons("HUNTER") end
        ), "hunter buff icons aspect")
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Serpent Sting Bar", "Target Serpent Sting duration bar.",
            function() return GetDBVal("showHunterSerpentStingBar") ~= false end,
            function(v) SetDBVal("showHunterSerpentStingBar", v) end
        ), "hunter serpent sting bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Wing Clip Bar", "Target Wing Clip snare duration bar.",
            function() return GetDBVal("showHunterWingClipBar") ~= false end,
            function(v) SetDBVal("showHunterWingClipBar", v) end
        ), "hunter wing clip bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Concussive Shot Bar", "Target Concussive Shot slow duration bar.",
            function() return GetDBVal("showHunterConcussionShotBar") ~= false end,
            function(v) SetDBVal("showHunterConcussionShotBar", v) end
        ), "hunter concussive shot bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Immolation Trap Bar", "Target Immolation Trap DoT bar.",
            function() return GetDBVal("showHunterImmolationTrapBar") ~= false end,
            function(v) SetDBVal("showHunterImmolationTrapBar", v) end
        ), "hunter immolation trap bar", true)
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Explosive Trap Bar", "Target Explosive Trap DoT bar.",
            function() return GetDBVal("showHunterExplosiveTrapBar") ~= false end,
            function(v) SetDBVal("showHunterExplosiveTrapBar", v) end
        ), "hunter explosive trap bar", true)
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Freezing Trap Bar", "Target Freezing Trap crowd-control duration bar.",
            function() return GetDBVal("showHunterFreezingTrapBar") ~= false end,
            function(v) SetDBVal("showHunterFreezingTrapBar", v) end
        ), "hunter freezing trap bar", true)
        addRow("class", CreatePillToggleCard(
            content, "Show Hunter Frost Trap Bar", "Frost Trap field duration bar.",
            function() return GetDBVal("showHunterFrostTrapBar") ~= false end,
            function(v) SetDBVal("showHunterFrostTrapBar", v) end
        ), "hunter frost trap bar", true)
    end

    if pClass == "WARRIOR" then
        -- WARRIOR
        addRow("class", CreateSectionBanner(content, "WARRIOR — RAGE, HS QUEUE & DEBUFFS", "Rage cap protection, Shield Block, Flurry charges, Deep Wounds, and Sunder Armor."), "warrior rage hs cleave shield block flurry sunder")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Shield Block Duration Bar", "Track Shield Block uptime and charge duration.",
            function() return GetDBVal("showWarriorShieldBlockBar") ~= false end,
            function(v) SetDBVal("showWarriorShieldBlockBar", v); if ns.UpdateWarriorShieldBlockBar then ns.UpdateWarriorShieldBlockBar(0, true) end end
        ), "warrior shield block")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Rage Bar", "Display Warrior Rage progress bar below MH/OH swings.",
            function()
                local v = GetDBVal("showPowerBar")
                if v == nil then return GetDBVal("showWarriorRageBar") ~= false end
                return v ~= false
            end,
            function(v) SetDBVal("showPowerBar", v); SetDBVal("showWarriorRageBar", v); if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end end
        ), "warrior rage bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Rage Bar (Protection Spec)", "Display the Warrior rage bar while in Protection specialization.",
            function() return GetDBVal("showWarriorRageProtection") ~= false end,
            function(v) SetDBVal("showWarriorRageProtection", v); if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end end
        ), "warrior rage bar protection spec")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Flurry Stack Counter", "Display remaining Flurry stacks on the Flurry buff/proc aura icon.",
            function() return GetDBVal("showWarriorFlurryCounter") ~= false end,
            function(v) SetDBVal("showWarriorFlurryCounter", v) end
        ), "warrior flurry counter")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Deep Wounds Bar", "Track active Deep Wounds bleed timer on your target.",
            function() return GetDBVal("showWarriorDeepWoundsBar") ~= false end,
            function(v) SetDBVal("showWarriorDeepWoundsBar", v) end
        ), "warrior deep wounds bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Sunder Armor Bar", "Track Sunder Armor / Expose stack timer on your target.",
            function() return GetDBVal("showWarriorSunderArmorBar") ~= false end,
            function(v) SetDBVal("showWarriorSunderArmorBar", v) end
        ), "warrior sunder armor bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Warrior Buff & Proc Icon Row", "Display Recklessness, Death Wish, Enrage, Flurry, Rampage, and Sweeping Strikes. (Battle/Commanding Shout live in the Class Utility row.)",
            function() return GetDBVal("showWarriorBuffIcons") ~= false end,
            function(v) SetDBVal("showWarriorBuffIcons", v); RefreshClassBuffIcons("WARRIOR") end
        ), "warrior buff icons")
    end

    if pClass == "SHAMAN" then
        -- SHAMAN
        addRow("class", CreateSectionBanner(content, "SHAMAN — SPELLWEAVE, WF ICD & FLAME SHOCK", "Weapon/spellweave sync markers, Windfury ICD, Lightning Shield orbs, and Flame Shock."), "shaman enhance weave windfury flame shock")
        panel.showWeaveRow = addRow("class", CreatePillToggleCard(
            content, "Show Enhancement Spellweave Assist", "Display cast-window markers on MH swing for zero-clipping Maelstrom/spell weaves.",
            function() return GetDBVal("showWeaveAssist") ~= false end,
            function(v) SetDBVal("showWeaveAssist", v); if ns.ApplyVisibility then ns.ApplyVisibility() end end
        ), "shaman weave assist")
        addRow("class", CreatePillToggleCard(
            content, "Show Windfury ICD Tracker", "Track the internal 3-second cooldown of Windfury Weapon.",
            function() return GetDBVal("showShamanWindfuryIcd") ~= false end,
            function(v) SetDBVal("showShamanWindfuryIcd", v) end
        ), "shaman windfury icd")
        addRow("class", CreatePillToggleCard(
            content, "Show Shaman Lightning Shield Stack Tracker", "Vertical pip bar for Lightning Shield charges (also drives Maelstrom).",
            function() return GetDBVal("showShamanLightningTracker") ~= false end,
            function(v) SetDBVal("showShamanLightningTracker", v); if ns.UpdateLightningShieldVisual then ns.UpdateLightningShieldVisual() end end
        ), "shaman lightning shield tracker")
        addRow("class", CreatePillToggleCard(
            content, "Show Shaman Flame Shock Debuff Bar", "Track Flame Shock duration on your current target.",
            function() return GetDBVal("showShamanFlameShockBar") ~= false end,
            function(v) SetDBVal("showShamanFlameShockBar", v); if ns.UpdateShamanFlameShockBar then ns.UpdateShamanFlameShockBar() end end
        ), "shaman flame shock bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Shaman Buff & Proc Icon Row", "Display Flurry, Maelstrom Weapon, Bloodlust, and Shamanistic Rage icons.",
            function() return GetDBVal("showShamanBuffIcons") ~= false end,
            function(v) SetDBVal("showShamanBuffIcons", v); RefreshClassBuffIcons("SHAMAN") end
        ), "shaman buff icons")

        panel.weaveFamilyRows = {}
        for _, key in ipairs({ "LB", "CL", "HW", "LHW", "CH" }) do
            local meta = WEAVE_FAMILY_META and WEAVE_FAMILY_META[key]
            if type(meta) == "table" then
                local row = CreatePillToggleCard(
                    content,
                    "Weave Spell: " .. (meta.label or key),
                    meta.desc or "",
                    function()
                        local db = EnsureDB()
                        if type(db.weaveSpellFamilies) ~= "table" then return true end
                        return db.weaveSpellFamilies[key] ~= false
                    end,
                    function(v)
                        if ns.SetWeaveFamilyEnabled then
                            ns.SetWeaveFamilyEnabled(key, v)
                        end
                        if ns.InvalidateWeaveCache then ns.InvalidateWeaveCache() end
                    end
                )
                panel.weaveFamilyRows[#panel.weaveFamilyRows + 1] = row
                addRow("class", row, "shaman weave spell " .. key:lower() .. " " .. meta.label:lower(), true)
            end
        end
    end

    if pClass == "ROGUE" then
        -- ROGUE
        addRow("class", CreateSectionBanner(content, "ROGUE — ENERGY TICK, SND & DEBUFFS", "2-second Energy tick timer, Sinister Strike cue, Slice & Dice, Rupture, Expose."), "rogue energy tick sinister combo slice dice rupture expose")
        panel.showRogueAssistRow = addRow("class", CreatePillToggleCard(
            content, "Show Rogue Energy-Safe Builder Assist", "Overlay swing bar with builder/energy sync window indicator.",
            function() return GetDBVal("showRogueSinisterAssist") ~= false end,
            function(v) SetDBVal("showRogueSinisterAssist", v); if ns.UpdateRogueSinisterAssistVisual then ns.UpdateRogueSinisterAssistVisual() end end
        ), "rogue sinister assist")
        if ns.isForever == true then
            panel.showRogueEnergyRow = addRow("class", CreateNoticeBox(
                content,
                SST_THEME.accentLime,
                "Rogue Energy Tick Bar (Classic/Titanforge)",
                "On WoW Forever, energy and mana regenerate continuously instead of in 2.0s server ticks, so the 2.0s energy tick bar and countdown are Classic/Titanforge only."
            ), "rogue energy tick bar forever continuous")
        else
            panel.showRogueEnergyRow = addRow("class", CreatePillToggleCard(
                content, "Show Rogue Energy Tick Bar", "2.0s server Energy tick marker bar on the left side.",
                function() return GetDBVal("showRogueEnergyTick") ~= false end,
                function(v) SetDBVal("showRogueEnergyTick", v); if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end end
            ), "rogue energy tick bar")
            addRow("class", CreatePillToggleCard(
                content, "Show Energy Tick Countdown Text", "Overlay numeric countdown seconds on the Rogue energy tick strip.",
                function() return GetDBVal("showRogueEnergyCountdown") ~= false end,
                function(v) SetDBVal("showRogueEnergyCountdown", v); if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end end
            ), "rogue energy tick countdown text")
        end
        addRow("class", CreatePillToggleCard(
            content, "Show Rogue Combo Point Strip", "5-segment Combo Point indicator anchored tightly with swing bars.",
            function() return GetDBVal("showRogueComboPoints") ~= false end,
            function(v) SetDBVal("showRogueComboPoints", v); if ns.UpdateRogueComboPointVisual then ns.UpdateRogueComboPointVisual() end end
        ), "rogue combo points")
        panel.showRogueSliceAndDiceRow = addRow("class", CreatePillToggleCard(
            content, "Show Slice & Dice Duration Bar", "Dedicated top progress bar for Slice & Dice uptime.",
            function() return GetDBVal("showRogueSliceAndDice") ~= false end,
            function(v) SetDBVal("showRogueSliceAndDice", v); if ns.UpdateRogueSliceAndDiceVisual then ns.UpdateRogueSliceAndDiceVisual() end end
        ), "rogue slice and dice bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Adrenaline Rush Duration Bar", "Progress bar for Adrenaline Rush cooldown window.",
            function() return GetDBVal("showRogueAdrenalineRushBar") ~= false end,
            function(v) SetDBVal("showRogueAdrenalineRushBar", v) end
        ), "rogue adrenaline rush bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Rogue Rupture Bar", "Track target Rupture bleed duration.",
            function() return GetDBVal("showRogueRuptureBar") ~= false end,
            function(v) SetDBVal("showRogueRuptureBar", v) end
        ), "rogue rupture bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Rogue Expose Armor Bar", "Track target Expose Armor duration.",
            function() return GetDBVal("showRogueExposeArmorBar") ~= false end,
            function(v) SetDBVal("showRogueExposeArmorBar", v) end
        ), "rogue expose armor bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Rogue Buff & Proc Icon Row", "Display Slice & Dice, Blade Flurry, Adrenaline Rush, and Combat Potency icons.",
            function() return GetDBVal("showRogueBuffIcons") ~= false end,
            function(v) SetDBVal("showRogueBuffIcons", v); RefreshClassBuffIcons("ROGUE") end
        ), "rogue buff icons")
    end

    if pClass == "DRUID" then
        -- DRUID
        addRow("class", CreateSectionBanner(content, "DRUID — CAT ENERGY TICK & BLEED BARS", "Powershifting 2.0s Energy tick marker, Mangle, Rip, Rake, and Feral buff icons."), "druid feral energy tick mangle rip rake")
        if ns.isForever == true then
            panel.showDruidEnergyRow = addRow("class", CreateNoticeBox(
                content,
                SST_THEME.accentLime,
                "Druid Energy Tick Bar (Classic/Titanforge)",
                "On WoW Forever, energy and mana regenerate continuously instead of in 2.0s server ticks, so the 2.0s Cat Form energy tick bar is Classic/Titanforge only."
            ), "druid energy tick bar forever continuous")
        else
            panel.showDruidEnergyRow = addRow("class", CreatePillToggleCard(
                content, "Show Druid Energy Tick Bar", "Cat Form 2.0s Energy tick indicator strip for clean powershifts.",
                function() return GetDBVal("showDruidEnergyTickBar") ~= false end,
                function(v) SetDBVal("showDruidEnergyTickBar", v); if ns.UpdateDruidEnergyTickVisual then ns.UpdateDruidEnergyTickVisual() end end
            ), "druid energy tick bar")
        end
        addRow("class", CreatePillToggleCard(
            content, "Show Druid Combo Point Strip", "Feral Cat Form Combo Point indicator above the swing bar.",
            function() return GetDBVal("showDruidComboPoints") ~= false end,
            function(v) SetDBVal("showDruidComboPoints", v); if ns.UpdateComboPointVisual then ns.UpdateComboPointVisual() end end
        ), "druid combo points")
        addRow("class", CreatePillToggleCard(
            content, "Show Druid Mangle Debuff Bar", "Track target Mangle debuff duration.",
            function() return GetDBVal("showDruidMangleBar") ~= false end,
            function(v) SetDBVal("showDruidMangleBar", v) end
        ), "druid mangle bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Druid Rip Debuff Bar", "Track target Rip bleed duration.",
            function() return GetDBVal("showDruidRipBar") ~= false end,
            function(v) SetDBVal("showDruidRipBar", v) end
        ), "druid rip bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Druid Rake Debuff Bar", "Track target Rake bleed duration.",
            function() return GetDBVal("showDruidRakeBar") ~= false end,
            function(v) SetDBVal("showDruidRakeBar", v) end
        ), "druid rake bar")
        addRow("class", CreatePillToggleCard(
            content, "Show Druid Buff & Proc Icon Row", "Display Clearcasting, Tiger's Fury, Berserk, and Savage Roar icons.",
            function() return GetDBVal("showDruidBuffIcons") ~= false end,
            function(v) SetDBVal("showDruidBuffIcons", v); RefreshClassBuffIcons("DRUID") end
        ), "druid buff icons")
    end

    if pClass == "ROGUE" or pClass == "DRUID" then
        addRow("class", CreateDashboardCycleCard(
            content, "Combo Point Style (Rogue/Druid)", COMBO_POINT_STYLE_OPTIONS,
            function() return GetDBVal("comboPointStyle") or "segments" end,
            function(v) SetDBVal("comboPointStyle", v); if ns.UpdateComboPointVisual then ns.UpdateComboPointVisual() end end,
            "Segments: five pips as bars. Pips: single bar with count (shows ? on WoW Forever while power is restricted). Bar: plain 0-5 bar."
        ), "combo point style segments pips bar")
    end
    if pClass == "ROGUE" or pClass == "SHAMAN" then
        addRow("class", CreatePillToggleCard(
            content, "Show Weapon Enchant Icons", "Rogue poisons / Shaman imbues beside the Main Hand bar: icon when enchanted, red ! when a weapon has none.",
            function() return GetDBVal("showEnchantIcons") ~= false end,
            function(v) SetDBVal("showEnchantIcons", v); if ns.UpdateWeaponEnchantIcons then ns.UpdateWeaponEnchantIcons() end end
        ), "weapon enchant icons poisons imbues")
    end
    if pClass == "SHAMAN" then
        addRow("class", CreatePillToggleCard(
            content, "Show Totem Icons", "Shaman: live totem icons with duration sweeps beside the Main Hand bar.",
            function() return GetDBVal("showTotemIcons") ~= false end,
            function(v) SetDBVal("showTotemIcons", v) end
        ), "shaman totem icons hud")
    end
    if pClass == "ROGUE" then
        addRow("class", CreatePillToggleCard(
            content, "Show Rogue Pool Tint", "Rogue: Main Hand wash strengthens at the energy pooling lines (gold zone, stronger past the cap line).",
            function() return GetDBVal("showRoguePoolTint") ~= false end,
            function(v) SetDBVal("showRoguePoolTint", v) end
        ), "rogue energy pooling tint wash")
    end
    if pClass == "DRUID" then
        addRow("class", CreatePillToggleCard(
            content, "Show Shred Afford Icon", "Druid Cat: Shred icon beside the Main Hand bar - greyed sweep while energy is short, glowing when affordable. Classic only (no tick on Forever).",
            function() return GetDBVal("showDruidShredCountdown") ~= false end,
            function(v) SetDBVal("showDruidShredCountdown", v) end
        ), "druid shred afford icon ready")
    end
    if pClass == "DEATHKNIGHT" then
        addRow("class", CreatePillToggleCard(
            content, "Show DK Rune Row", "Death Knight: six rune pips under the Main Hand bar (dim while recharging).",
            function() return GetDBVal("showDKRunes") ~= false end,
            function(v) SetDBVal("showDKRunes", v) end
        ), "death knight rune row pips")
    end
    addRow("class", CreateDashboardSliderCard(
        content, "Proc Alert Scale", 0.5, 2.5, 0.05,
        function() return GetDBVal("procAlertScale") or 1 end,
        function(v) SetDBVal("procAlertScale", v); if ns.ApplyProcAlertScale then ns.ApplyProcAlertScale() end end
    , nil, nil, "procAlertScale"), "proc alert scale size", true)
    addRow("class", CreatePillToggleCard(
        content, "Show Centre Proc Alerts", "Icon-only centre-screen callouts: Overpower, Riposte, Counterattack, Mongoose Bite, Lock and Load, Art of War, plus missing poison/imbue and pet reminders. These proc abilities also appear in the Buff/Proc icon row, not the Cooldowns HUD.",
        function() return GetDBVal("showProcAlerts") ~= false end,
        function(v) SetDBVal("showProcAlerts", v) end
    ), "centre proc alerts overpower riposte")
    addRow("general", CreatePillToggleCard(
        content, "Fade Bars In", "Bars ease in over 0.25s when they first appear instead of popping.",
        function() return GetDBVal("showBarEntryFade") ~= false end,
        function(v) SetDBVal("showBarEntryFade", v) end
    ), "bar entry fade pop")
    addRow("general", CreatePillToggleCard(
        content, "Show Generic Cast Bar", "Opt-in centre cast/channel bar (icon + fill) for every class. Off by default.",
        function() return GetDBVal("showGenericCastBar") == true end,
        function(v) SetDBVal("showGenericCastBar", v) end
    ), "generic player cast bar channel")
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildForeverTab(addRow, content)
    local foreverStatus = (ns.isForever and "ACTIVE CLIENT: WoW Forever") or ("DETECTED CLIENT: " .. GetClientLabelText())
    addRow("forever", CreateNoticeBox(
        content,
        SST_THEME.accentLime,
        foreverStatus .. (ns.HasNativeSwingTimer and ns.HasNativeSwingTimer() and " (Native Secret-Safe Engine)" or ""),
        "WoW Forever 12.x exposes native SwingTimer/Aura APIs that guard combat values as Secrets. These toggles drive Blizzard's secret-safe container widgets cleanly without taint."
    ), "forever native secret safe aura")

    addRow("forever", CreateSectionBanner(content, "BLIZZARD SWING FRAME & SECRET-SAFE AURAS", "Controls specifically engineered for WoW Forever 16001 & SoD."), "forever swing frame aura glow stance debuffs")

    addRow("forever", CreatePillToggleCard(
        content, "Hide Blizzard Default Swing Bars",
        "Suppress Blizzard's built-in swing bars on WoW Forever so only Super Swing Timer renders.",
        function() return GetDBVal("hideBlizzardSwingBars") ~= false end,
        function(v)
            SetDBVal("hideBlizzardSwingBars", v)
            if ns.ApplyBlizzardSwingTimerVisibility then
                ns.ApplyBlizzardSwingTimerVisibility(v)
            end
        end
    ), "hide blizzard default swing bars forever")

    addRow("forever", CreatePillToggleCard(
        content, "Show Secret-Safe Target Debuff Icon Row",
        "Render target debuffs via Forever's native AuraGroup container below/above your bars.",
        function() return GetDBVal("showForeverDebuffIcons") ~= false end,
        function(v)
            SetDBVal("showForeverDebuffIcons", v)
            if ns.UpdateForeverAuraIcons then ns.UpdateForeverAuraIcons(0) end
        end
    ), "forever target debuff icon row")

    addRow("forever", CreatePillToggleCard(
        content, "Show Left-Side Stance / Form / Aspect Icon",
        "Display active Warrior stance, Druid form, or Hunter Aspect cleanly beside the MH/Ranged bar.",
        function() return GetDBVal("showForeverStanceIcon") ~= false end,
        function(v)
            SetDBVal("showForeverStanceIcon", v)
            if ns.UpdateForeverAuraIcons then ns.UpdateForeverAuraIcons(0) end
        end
    ), "forever stance form aspect icon")

    local foreverGlowSec = (ns.GetForeverAuraGlowSeconds and ns.GetForeverAuraGlowSeconds()) or 5
    local foreverGlowLabel = string.format("%gs Expiring Aura Gold Glow (Forever)", foreverGlowSec)
    addRow("forever", CreatePillToggleCard(
        content, foreverGlowLabel,
        string.format("Highlight player buffs/procs and target debuffs gold during their final %g seconds.", foreverGlowSec),
        function() return GetDBVal("showForeverAuraGlow") ~= false end,
        function(v)
            SetDBVal("showForeverAuraGlow", v)
            if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
        end
    ), "forever aura glow 5s expiring")

    addRow("forever", CreateDashboardSliderCard(
        content, "Forever Aura Icon Spacing (px)", 0, 12, 1,
        function() return GetDBVal("foreverAuraIconSpacing") or 3 end,
        function(v)
            SetDBVal("foreverAuraIconSpacing", v)
            if ns.UpdateForeverAuraIcons then ns.UpdateForeverAuraIcons(0) end
        end
    , nil, nil, "foreverAuraIconSpacing"), "forever aura icon spacing gap buffs debuffs utility")

    addRow("forever", CreateDashboardSliderCard(
        content, "Forever Target Debuff Icon Size (px)", 12, 48, 2,
        function() return GetDBVal("foreverDebuffIconSize") or 30 end,
        function(v)
            SetDBVal("foreverDebuffIconSize", v)
            if ns.UpdateForeverAuraIcons then ns.UpdateForeverAuraIcons(0) end
        end
    , nil, nil, "foreverDebuffIconSize"), "forever debuff icon size slider")

    addRow("forever", CreatePillToggleCard(
        content, "Master Glow Effects Toggle",
        "Enable or disable all glow animations across bars, stances, buffs, and procs.",
        function() return GetDBVal("showGlowEffects") ~= false end,
        function(v)
            SetDBVal("showGlowEffects", v)
            if ns.Glow and ns.Glow.Refresh then ns.Glow.Refresh() end
            if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
            if ns.RefreshCooldownHUD then ns.RefreshCooldownHUD() end
        end
    ), "forever master glow effects")
end

local COOLDOWN_ANCHOR_OPTIONS = {
    { label = "Below Power Bar (Centered)", value = "below_power" },
    { label = "Detached (Free Drag)",       value = "detached"    },
}

---@param rebuild boolean?
local function RefreshCooldownHudNow(rebuild)
    if rebuild then
        if ns.RefreshCooldownHUD then ns.RefreshCooldownHUD() end
    elseif ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildCooldownsTab(addRow, content)
    local pClass = GetPlayerClassToken()
    local hudState = ns.GetCooldownHUDState and ns.GetCooldownHUDState() or {}
    local knownCnt = tonumber(hudState.knownCount) or 0
    local classLabel = CLASS_LABELS[pClass] or tostring(pClass or "All Classes")

    local noticeRow = CreateNoticeBox(
        content,
        SST_THEME.accentLime,
        string.format("Three-HUD System  •  %s (%d known tracked)", classLabel, knownCnt),
        "1. Main HUD (below Power Bar) for rotation abilities  •  2. Cooldown HUD for major cooldowns, defensives, racials & items  •  3. Class Utility HUD for long buffs, Hunter traps & utilities."
    )
    noticeRow.refresh = function()
        local st = ns.GetCooldownHUDState and ns.GetCooldownHUDState() or {}
        local cnt = tonumber(st.knownCount) or 0
        if noticeRow.titleText and noticeRow.titleText.SetText then
            noticeRow.titleText:SetText(string.format("Three-HUD System  •  %s (%d known tracked)", classLabel, cnt))
        end
    end
    addRow("cooldowns", noticeRow, "cooldowns hud dynamic group known leveling swipe glow")

    addRow("cooldowns", CreateFlatActionCard(
        content,
        "Preview Inverted Swipe & 5s Gold Ready Glow (20s)",
        "Simulate sample cooldowns across all 3 HUDs to inspect centering, dark-to-light swipe, and 5s glow.",
        "Preview 20s",
        SST_THEME.accentLime,
        function()
            StartBarTestPreview(20)
        end
    ), "preview test cooldowns swipe glow")

    -- ========================================================
    -- SECTION 1: MAIN HUD — ROTATION ABILITIES
    -- ========================================================
    addRow("cooldowns", CreateSectionBanner(content, "1. MAIN HUD — ROTATION ABILITIES", "Sits directly below your Power Bar for core rotational abilities (" .. classLabel .. ")."), "main hud rotation abilities below power bar")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Enable Main & Cooldown HUDs",
        "Show the centered dynamic group of known class rotation and cooldown abilities.",
        function() return GetDBVal("showCooldownHud") ~= false end,
        function(v)
            SetDBVal("showCooldownHud", v)
            RefreshCooldownHudNow(true)
        end
    ), "enable show class cooldowns main hud")

    addRow("cooldowns", CreateDashboardCycleCard(
        content, "Main HUD Anchor Mode",
        COOLDOWN_ANCHOR_OPTIONS,
        function() return GetDBVal("cooldownHudAnchorMode") or "below_power" end,
        function(v)
            SetDBVal("cooldownHudAnchorMode", v)
            RefreshCooldownHudNow(true)
            if ns.SetCooldownHUDMoveOverlay and ns.isMoveModeActive then
                ns.SetCooldownHUDMoveOverlay(true)
            end
        end,
        "Below Power Bar keeps the group centered under ns.playerPowerBar; Detached lets you drag it anywhere in Move Mode."
    ), "cooldowns anchor mode below power detached")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Show Ready Abilities (All Known Centered)",
        "ON: show all known abilities ready or ticking. OFF: dynamically collapse to only abilities currently on cooldown.",
        function() return GetDBVal("cooldownHudShowReady") ~= false end,
        function(v)
            SetDBVal("cooldownHudShowReady", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns show ready active only collapse dynamic")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Hide Out of Combat (When Ready)",
        "Hide the HUD out of combat once all tracked abilities finish cooling down.",
        function() return GetDBVal("cooldownHudHideOoc") == true end,
        function(v)
            SetDBVal("cooldownHudHideOoc", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns hide out of combat ooc")

    addRow("cooldowns", CreateDashboardCycleCard(
        content, "HUD Visibility", COOLDOWN_HUD_VISIBILITY_OPTIONS,
        function() return GetDBVal("cooldownHudVisibility") or "always" end,
        function(v) SetDBVal("cooldownHudVisibility", v); RefreshCooldownHudNow(false) end,
        "Always: HUD follows its other rules. In Combat: hidden out of combat. Combat or Target: also shown with an attackable target."
    ), "cooldown hud visibility combat target")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "HUD Icon Size (px)", 16, 56, 1,
        function()
            local v = GetDBVal("cooldownHudIconSize")
            return v ~= nil and v or 25
        end,
        function(v)
            SetDBVal("cooldownHudIconSize", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudIconSize"), "cooldown icon size px")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Match Icon Size To Bar Width",
        "Resize HUD icons so the fullest row spans the power bar exactly. Overrides the icon size slider while on.",
        function() return GetDBVal("cooldownHudMatchBarWidth") == true end,
        function(v)
            SetDBVal("cooldownHudMatchBarWidth", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldown match bar width size icons fit power")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Zoom HUD Icons",
        "Crop the Blizzard icon bevel (0.07) so icons fill their cells. Off shows the full texture edge to edge.",
        function() return GetDBVal("cooldownHudZoomIcons") ~= false end,
        function(v)
            SetDBVal("cooldownHudZoomIcons", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldown zoom icons texcoord bevel")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "HUD Icon Border (px)", 0, 4, 1,
        function()
            local v = GetDBVal("cooldownHudBorderSize")
            return v ~= nil and v or 1
        end,
        function(v)
            SetDBVal("cooldownHudBorderSize", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudBorderSize"), "cooldown icon border size thickness")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Horizontal Icon Spacing (px)", 0, 20, 1,
        function()
            local v = GetDBVal("cooldownHudIconSpacing")
            return v ~= nil and v or 0
        end,
        function(v)
            SetDBVal("cooldownHudIconSpacing", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudIconSpacing"), "cooldown icon spacing gap horizontal")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Y-Gap Below Power Bar (px)", 0, 40, 1,
        function()
            local v = GetDBVal("cooldownHudGap")
            return v ~= nil and v or 4
        end,
        function(v)
            SetDBVal("cooldownHudGap", v)
            if ns.UpdateCooldownHUDAnchor then ns.UpdateCooldownHUDAnchor(true) end
        end
    , nil, nil, "cooldownHudGap"), "cooldown vertical y gap below power bar")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Main HUD Max Icons Per Row", 2, 12, 1,
        function() return GetDBVal("cooldownHudMaxPerRow") or 6 end,
        function(v)
            SetDBVal("cooldownHudMaxPerRow", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudMaxPerRow"), "main hud max icons per row wrap")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Countdown Font Scale", 0.7, 1.6, 0.05,
        function() return GetDBVal("cooldownHudFontScale") or 1 end,
        function(v) SetDBVal("cooldownHudFontScale", v); RefreshCooldownHudNow(true) end
    , nil, nil, "cooldownHudFontScale"), "cooldown countdown font scale size", true)

    addRow("cooldowns", CreatePillToggleCard(
        content, "Tint Unaffordable Icons Blue", "Icons whose spell you cannot afford right now tint blue (insufficient power).",
        function() return GetDBVal("cooldownHudManaTint") ~= false end,
        function(v) SetDBVal("cooldownHudManaTint", v); RefreshCooldownHudNow(false) end
    ), "cooldown mana tint blue unaffordable")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Tint Out-of-Range Icons Red", "Icons whose target is out of range tint red.",
        function() return GetDBVal("cooldownHudRangeTint") ~= false end,
        function(v) SetDBVal("cooldownHudRangeTint", v); RefreshCooldownHudNow(false) end
    ), "cooldown range tint red out of range")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Out-of-Combat Opacity", 0.2, 1.0, 0.05,
        function() return GetDBVal("cooldownHudOocAlpha") or 0.75 end,
        function(v)
            SetDBVal("cooldownHudOocAlpha", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudOocAlpha"), "cooldown out of combat alpha opacity")

    addRow("cooldowns", CreatePillToggleCard(
        content, "5-Second Coming-Ready Gold Glow",
        "Highlight abilities with a crisp gold glow during their final seconds before becoming ready (secret-safe on Forever).",
        function() return GetDBVal("cooldownHudShowGlow") ~= false end,
        function(v)
            SetDBVal("cooldownHudShowGlow", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns 5s ready gold glow")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Coming-Ready Glow Window (Seconds)", 1, 10, 0.5,
        function() return GetDBVal("cooldownHudGlowSeconds") or 5 end,
        function(v)
            SetDBVal("cooldownHudGlowSeconds", v)
            RefreshCooldownHudNow(true)
        end
    , nil, nil, "cooldownHudGlowSeconds"), "cooldowns glow threshold seconds")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Show Countdown Numbers",
        "Render remaining cooldown seconds inside icons (decimal precision inside the 5s ready window).",
        function() return GetDBVal("cooldownHudShowNumbers") ~= false end,
        function(v)
            SetDBVal("cooldownHudShowNumbers", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns countdown numbers timer text")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Show Ability Charge Stacks",
        "Display remaining charge count badge in the bottom-right corner on multi-charge spells.",
        function() return GetDBVal("cooldownHudShowCharges") ~= false end,
        function(v)
            SetDBVal("cooldownHudShowCharges", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns charges stack count")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Desaturate Icon Art While on Cooldown",
        "Keep base artwork grayscale in addition to the dark inverted swipe while on cooldown (non-secret clients).",
        function() return GetDBVal("cooldownHudDesaturateOnCd") == true end,
        function(v)
            SetDBVal("cooldownHudDesaturateOnCd", v)
            RefreshCooldownHudNow(false)
        end
    ), "cooldowns desaturate grayscale")

    ---@param catKey string
    ---@param val boolean
    local function SetCategory(catKey, val)
        local db = EnsureDB()
        db.cooldownHudShowCategories = type(db.cooldownHudShowCategories) == "table" and db.cooldownHudShowCategories or {}
        db.cooldownHudShowCategories[catKey] = val
        RefreshCooldownHudNow(true)
    end
    ---@param catKey string
    ---@return boolean
    local function GetCategory(catKey)
        local cats = GetDBVal("cooldownHudShowCategories")
        if type(cats) ~= "table" then return true end
        return cats[catKey] ~= false
    end

    addRow("cooldowns", CreatePillToggleCard(
        content, "Track Main HUD Rotation Abilities",
        "Include core rotational abilities in the Main HUD below your Power Bar.",
        function() return GetCategory("offensive") end,
        function(v) SetCategory("offensive", v) end
    ), "cooldowns category offensive rotation dps main hud")

    local catalog = ns.GetCooldownHUDCatalogForClass and ns.GetCooldownHUDCatalogForClass(pClass) or {}
    ---@type table<string, table>
    local cachedLiveByKey = {}
    local cachedLiveClass = nil
    local cachedLiveAt = -1

    ---@return table<string, table>
    local function GetLiveCatalogByKey()
        local now = (ns.GetAlignedTime and ns.GetAlignedTime()) or (GetTime and GetTime()) or 0
        if cachedLiveClass == pClass and now >= 0 and (now - cachedLiveAt) < 0.05 then
            return cachedLiveByKey
        end
        cachedLiveClass = pClass
        cachedLiveAt = now
        for k in pairs(cachedLiveByKey) do
            cachedLiveByKey[k] = nil
        end
        local liveList = ns.GetCooldownHUDCatalogForClass and ns.GetCooldownHUDCatalogForClass(pClass)
        if type(liveList) == "table" then
            for _, entry in ipairs(liveList) do
                if entry.key then
                    cachedLiveByKey[entry.key] = entry
                end
            end
        end
        return cachedLiveByKey
    end

    ---@param item table
    local function AddCatalogSpellRow(item)
        local statusTag = item.isKnown and "|cffE02000[Known]|r" or "|cff7d8699[Unlearned]|r"
        local catTag = tostring(item.category or "offensive"):gsub("^%l", string.upper)
        local itemRef = item
        local spellRow = CreateAbilityToggleCard(
            content,
            string.format("%s  %s", item.name, statusTag),
            string.format("Category: %s  •  Toggle off to hide", catTag),
            function()
                local dis = GetDBVal("cooldownHudDisabledSpells")
                return not (type(dis) == "table" and dis[item.key] == true)
            end,
            function(v)
                local db = EnsureDB()
                db.cooldownHudDisabledSpells = type(db.cooldownHudDisabledSpells) == "table" and db.cooldownHudDisabledSpells or {}
                if v then
                    db.cooldownHudDisabledSpells[item.key] = nil
                else
                    db.cooldownHudDisabledSpells[item.key] = true
                end
                RefreshCooldownHudNow(true)
            end,
            string.format("%s — Category: %s. Toggle off to suppress this ability even when known.", item.name, catTag),
            function()
                return ResolveDashboardSlotIcon(itemRef)
            end
        )
        local origSpellRefresh = spellRow.refresh
        ---@type SSTLuaValue
        local itemKey = item.key
        ---@type string?
        local itemName = item.name
        spellRow.refresh = function()
            local liveMap = GetLiveCatalogByKey()
            local liveEntry = itemKey and liveMap[itemKey] or nil
            if liveEntry then
                itemRef.knownSpellId = liveEntry.knownSpellId
                itemRef.previewSpellId = liveEntry.previewSpellId
                itemRef.isKnown = liveEntry.isKnown
                if liveEntry.name then
                    itemRef.name = liveEntry.name
                end
            end
            if origSpellRefresh then origSpellRefresh() end
            if liveEntry and spellRow.text and spellRow.text.SetText then
                local liveTag = liveEntry.isKnown and "|cffE02000[Known]|r" or "|cff7d8699[Unlearned]|r"
                spellRow.text:SetText(string.format("%s  %s", liveEntry.name or itemName, liveTag))
            end
        end
        addRow("cooldowns", spellRow, "cooldown ability " .. tostring(item.name) .. " " .. tostring(item.category) .. " " .. (item.isKnown and "known" or "unlearned"))
    end

    addRow("cooldowns", CreateSubSectionHeader(content, "MAIN HUD — ROTATION SPELLS (" .. classLabel:upper() .. ")"), "main hud rotation spells")
    for _, item in ipairs(catalog) do
        if (item.category or "offensive") == "offensive" then
            AddCatalogSpellRow(item)
        end
    end

    -- ========================================================
    -- SECTION 2: COOLDOWN HUD — MAJOR COOLDOWNS
    -- ========================================================
    addRow("cooldowns", CreateSectionBanner(content, "2. COOLDOWN HUD — MAJOR COOLDOWNS (" .. classLabel:upper() .. ")", "Dedicated group for major offensive/defensive cooldowns, interrupts, racials, trinkets & consumables."), "cooldown hud major cooldowns defensive utility")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Separate Cooldown HUD Group", "Render major cooldowns, defensives, racials & items in their own movable Cooldown HUD group.",
        function() return GetDBVal("cooldownHudSplitUtility") == true end,
        function(v)
            SetDBVal("cooldownHudSplitUtility", v)
            RefreshCooldownHudNow(true)
        end
    ), "cooldown split utility group right separate")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Cooldown HUD Max Icons Per Row", 2, 12, 1,
        function() return GetDBVal("cooldownHudUtilityMaxPerRow") or 6 end,
        function(v)
            SetDBVal("cooldownHudUtilityMaxPerRow", v)
            RefreshCooldownHudNow(false)
        end
    , nil, nil, "cooldownHudUtilityMaxPerRow"), "cooldown hud max icons per row wrap 6")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Track Defensive Cooldowns",
        "Include survival cooldowns (Shield Wall, Divine Shield, Barkskin, Evasion, Deterrence, Stoneform).",
        function() return GetCategory("defensive") end,
        function(v) SetCategory("defensive", v) end
    ), "cooldowns category defensive survival")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Track Major Utility, Interrupt & Racial Cooldowns",
        "Include major cooldowns, interrupts, racials, trinkets & potions (Death Wish, Recklessness, Rapid Fire, Pummel, Kick, etc.).",
        function() return GetCategory("utility") end,
        function(v) SetCategory("utility", v) end
    ), "cooldowns category utility interrupt racial")

    addRow("cooldowns", CreateSubSectionHeader(content, "COOLDOWN HUD — MAJOR COOLDOWN SPELLS (" .. classLabel:upper() .. ")"), "cooldown hud major cooldown spells")
    for _, item in ipairs(catalog) do
        if (item.category or "offensive") ~= "offensive" then
            AddCatalogSpellRow(item)
        end
    end

    addRow("cooldowns", CreateFlatActionCard(
        content,
        "Re-enable All Filtered " .. classLabel .. " Abilities",
        "Clear all per-spell suppressions and reset category filters to ON.",
        "Reset Filters",
        SST_THEME.borderBronze,
        function()
            local db = EnsureDB()
            db.cooldownHudShowCategories = { offensive = true, defensive = true, utility = true }
            db.cooldownHudDisabledSpells = {}
            RefreshCooldownHudNow(true)
            if panel and panel.RefreshAll then panel.RefreshAll() end
        end
    ), "cooldowns reset spell filters")

    -- ========================================================
    -- SECTION 3: CLASS UTILITY HUD — LONG BUFFS, TRAPS & UTILITIES
    -- ========================================================
    addRow("cooldowns", CreateSectionBanner(content, "3. CLASS UTILITY HUD — LONG BUFFS & UTILITIES (" .. classLabel:upper() .. ")", "Movable group for long-duration class buffs (shouts, blessings, aspects), Hunter traps, and class utilities."), "class utility hud long buffs traps")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Show Class Utility HUD", "Display long-duration class buffs and utilities (shouts, blessings, aspects, shields, caster self-buffs).",
        function() return GetDBVal("showUtilityIcons") ~= false end,
        function(v) SetDBVal("showUtilityIcons", v); if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0) end end
    ), "class utility icons long buffs shouts blessings")

    addRow("cooldowns", CreatePillToggleCard(
        content, "Lock Class Utility HUD", "Locks the Class Utility HUD position. Unlock in Move Mode to drag it anywhere (including on WoW Forever).",
        function() return GetDBVal("classUtilityHudLocked") ~= false end,
        function(val)
            SetDBVal("classUtilityHudLocked", val)
            if ns.isMoveModeActive and ns.RecordMoveModeGroupLockChoice then
                ns.RecordMoveModeGroupLockChoice("classUtility", val)
            end
            if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0) end
            if ns.SyncUtilityGroupMoveState then ns.SyncUtilityGroupMoveState() end
            if ns.RefreshForeverUtilityAnchor then ns.RefreshForeverUtilityAnchor() end
        end
    ), "lock class utility hud move drag")

    addRow("cooldowns", CreateDashboardSliderCard(
        content, "Class Utility Icon Size", 16, 40, 1,
        function() return GetDBVal("utilityIconSize") or 25 end,
        function(v) SetDBVal("utilityIconSize", v); if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0, nil) end end
    , nil, nil, "utilityIconSize"), "utility icon size", true)

    if ns.isForever == true then
        addRow("cooldowns", CreateNoticeBox(
            content,
            SST_THEME.accentLime,
            "Class Utility Icon Spacing (Classic/Titanforge)",
            "On WoW Forever, spacing for the native aura rows is controlled by the Forever Aura Icon Spacing slider on the Forever & SoD tab."
        ), "class utility icon spacing forever native", true)
    else
        addRow("cooldowns", CreateDashboardSliderCard(
            content, "Class Utility Icon Spacing (px)", 0, 16, 1,
            function() return GetDBVal("utilityIconSpacing") or 3 end,
            function(v) SetDBVal("utilityIconSpacing", v); if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0, true, nil) end end
        , nil, nil, "utilityIconSpacing"), "class utility icon spacing gap", true)
    end

    if pClass == "HUNTER" then
        addRow("cooldowns", CreatePillToggleCard(
            content, "Hunter Trap Icons (All 4 Traps)", "Immolation, Explosive, Freezing & Frost trap icons in the Class Utility HUD with cooldown sweeps and placed-duration bars.",
            function() return GetDBVal("showTrapUtilityIcons") ~= false end,
            function(v) SetDBVal("showTrapUtilityIcons", v); if ns.UpdateHunterTrapIcons then ns.UpdateHunterTrapIcons(true) end end
        ), "hunter trap icons utility placed duration vertical immolation explosive freezing frost", true)
    end

    do
        ---@type table<number, { spellId: number, name: string?, label: string? }>?
        local classSpells = ns.CLASS_UTILITY_SPELLS and ns.CLASS_UTILITY_SPELLS[pClass]
        if ns.isForever == true then
            addRow("cooldowns", CreateNoticeBox(
                content,
                SST_THEME.accentLime,
                "Class Utility Spells (WoW Forever)",
                "On WoW Forever the Class Utility row uses the native AuraContainer (drag it via Lock Class Utility HUD above). Use the Forever & SoD tab to toggle native aura rows."
            ), "utility icon forever native per spell")
        elseif type(classSpells) == "table" then
            if #classSpells > 0 then
                addRow("cooldowns", CreateSubSectionHeader(content, "CLASS UTILITY HUD — SPELLS (" .. classLabel:upper() .. ")"), "class utility hud spells", true)
            end
            for _, entry in ipairs(classSpells) do
                ---@cast entry { spellId: number, name: string?, label: string? }
                local spellId = entry.spellId
                local spellLabel = entry.name or entry.label or tostring(spellId)
                local entryRef = entry
                addRow("cooldowns", CreateAbilityToggleCard(
                    content,
                    "Show Utility Icon: " .. spellLabel,
                    "Show this spell's icon on the Class Utility HUD.",
                    function()
                        local hidden = GetDBVal("utilityIconsHidden")
                        return not (type(hidden) == "table" and hidden[spellId] == true)
                    end,
                    function(v)
                        local db = EnsureDB()
                        db.utilityIconsHidden = db.utilityIconsHidden or {}
                        if v then
                            db.utilityIconsHidden[spellId] = nil
                        else
                            db.utilityIconsHidden[spellId] = true
                        end
                        if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0, true) end
                    end,
                    "Show " .. spellLabel .. " on the Class Utility HUD.",
                    function()
                        return ResolveDashboardSlotIcon(entryRef)
                    end
                ), "utility icon show " .. spellLabel:lower() .. " per spell", true)
            end
        end
    end
end

---@param addRow fun(tabId: string, widget: Frame, searchLabel: string?, isAdvanced: boolean?, classReq: boolean?):Frame?
---@param content Frame
local function BuildResetTab(addRow, content)
    local hero = CreateOptionalBackdropFrame("Frame", nil, content)
    hero:SetHeight(148)
    hero.layoutHeight = 148
    hero.isFullWidth = true
    PaintFlatBox(hero, SST_THEME.bgHeader, SST_THEME.borderBronze)

    local logo = hero:CreateTexture(nil, "ARTWORK")
    logo:SetSize(116, 116)
    logo:SetPoint("LEFT", hero, "LEFT", 18, 0)
    logo:SetTexture(LOGO_128_PATH)

    local title = hero:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 18, -14)
    ApplyFont(title, 18, "OUTLINE")
    title:SetTextColor(unpack(SST_THEME.textPrimary))
    title:SetText("SUPER SWING TIMER  |cffE02000" .. (ns.GetDisplayVersion and ns.GetDisplayVersion() or "v?") .. "|r")

    local client = hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    client:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    ApplyFont(client, 12)
    client:SetTextColor(unpack(SST_THEME.accentLime))
    client:SetText("Active Environment: " .. GetClientLabelText())

    local slashInfo = hero:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    slashInfo:SetPoint("TOPLEFT", client, "BOTTOMLEFT", 0, -8)
    slashInfo:SetPoint("RIGHT", hero, "RIGHT", -16, 0)
    slashInfo:SetJustifyH("LEFT")
    ApplyFont(slashInfo, 11)
    slashInfo:SetTextColor(unpack(SST_THEME.textSecondary))
    slashInfo:SetText(
        "Slash Aliases: /sst  |  /super  |  /swang  |  /stt\n"
        .. "Quick Subcommands: unlock, lock, test, glow, diag [full|errors|test|profile|ui], reset"
    )
    hero.text = title
    addRow("reset", hero, "about version logo slash commands")

    addRow("reset", CreateSectionBanner(content, "MAINTENANCE & RECOVERY ACTIONS", "Restore bar positions safely or factory-reset SavedVariables."), "reset restore recover")

    addRow("reset", CreateFlatActionCard(
        content,
        "Restore Default Bar Positions",
        "Snap MH, OH, Ranged, Enemy, and Resource bars back to centered layout.",
        "Restore Positions",
        SST_THEME.accentLime,
        function()
            if ns.RestoreAllBarPositions then ns.RestoreAllBarPositions() end
            print("|cffE02000Super Swing Timer:|r Restored default bar positions.")
        end
    ), "restore default bar positions")

    addRow("reset", CreateFlatActionCard(
        content,
        "Factory Reset All Settings",
        "Erase custom SuperSwingTimerDB values and restore clean defaults.",
        "Reset Everything",
        SST_THEME.accentRed,
        function()
            ns.ResetConfigDefaults()
        end
    ), "factory reset all settings defaults")

    addRow("reset", CreateFlatActionCard(
        content,
        "Open Live Diagnostics Console",
        "Inspect captured errors, taint blockers, and run the built-in unit test suite.",
        "Open Diagnostics",
        SST_THEME.borderBronze,
        function()
            if ns.ShowDashboard then ns.ShowDashboard("diagnostics") end
        end
    ), "open diagnostics console")
end

-- ============================================================
-- Standalone Live Diagnostics Pane (Obsidian Terminal View)
-- ============================================================
---@param container Frame
local function BuildDiagnosticsPane(container)
    local pane = CreateFrame("Frame", nil, container)
    pane:SetAllPoints(container)
    pane:Hide()

    -- KPI Summary Bar
    local kpiBar = CreateOptionalBackdropFrame("Frame", nil, pane)
    kpiBar:SetHeight(56)
    kpiBar:SetPoint("TOPLEFT", pane, "TOPLEFT", 16, -12)
    kpiBar:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -16, -12)
    PaintFlatBox(kpiBar, SST_THEME.bgHeader, SST_THEME.borderSubtle)

    local kpiText = kpiBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    kpiText:SetPoint("LEFT", kpiBar, "LEFT", 14, 0)
    kpiText:SetPoint("RIGHT", kpiBar, "RIGHT", -14, 0)
    kpiText:SetJustifyH("LEFT")
    ApplyFont(kpiText, 12, "OUTLINE")
    kpiText:SetTextColor(unpack(SST_THEME.accentLime))

    -- Action Toolbar
    local toolRow = CreateFrame("Frame", nil, pane)
    toolRow:SetHeight(32)
    toolRow:SetPoint("TOPLEFT", kpiBar, "BOTTOMLEFT", 0, -10)
    toolRow:SetPoint("TOPRIGHT", kpiBar, "BOTTOMRIGHT", 0, -10)

    -- Console Well
    local consoleWrap = CreateOptionalBackdropFrame("Frame", nil, pane)
    consoleWrap:SetPoint("TOPLEFT", toolRow, "BOTTOMLEFT", 0, -10)
    consoleWrap:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -16, 16)
    PaintFlatBox(consoleWrap, SST_THEME.bgInput, SST_THEME.borderSubtle)

    local sf = CreateFrame("ScrollFrame", "SuperSwingTimerDiagScrollFrame", consoleWrap, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", consoleWrap, "TOPLEFT", 8, -8)
    sf:SetPoint("BOTTOMRIGHT", consoleWrap, "BOTTOMRIGHT", -28, 8)
    EnableScrollFrameMouseWheel(sf, 40)

    local editBox = CreateFrame("EditBox", "SuperSwingTimerDiagEditBox", sf)
    editBox:SetWidth(DASHBOARD_WIDTH - SIDEBAR_WIDTH - 76)
    editBox:SetHeight(800)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    ApplyFont(editBox, 11)
    editBox:SetTextColor(unpack(SST_THEME.textSecondary))
    ---@param self Frame
    local function OnDiagEscape(self)
        self:ClearFocus()
    end
    editBox:SetScript("OnEscapePressed", OnDiagEscape)
    sf:SetScrollChild(editBox)

    panel.diagEditBox = editBox
    panel.diagMode = "full"

    local modeButtons = {}
    local function UpdateDiagButtonHighlight()
        for _, entry in ipairs(modeButtons) do
            local isActive = (entry.spec.mode ~= nil and panel.diagMode == entry.spec.mode)
            local borderColor = isActive and SST_THEME.accentLime or entry.spec.border
            PaintFlatBox(entry.btn, isActive and SST_THEME.bgCardHover or SST_THEME.bgCard, borderColor)
            entry.activeBorder = borderColor
        end
    end

    local function UpdateDiagKPIs()
        if not ns.Diag or not ns.Diag.GetSummary then
            kpiText:SetText("Diagnostics module unavailable.")
            return
        end
        local sum = ns.Diag.GetSummary()
        local sstErr = sum.sstErrors or 0
        local extErr = sum.externalErrors or 0
        local taints = sum.taintCount or 0
        local warnCnt = sum.warningCount or 0
        local okCnt = sum.okCount or 0
        local checkWarn = sum.warnCount or 0
        local checkFail = sum.failCount or 0
        local prof = sum.profiling and "PROFILING" or "Idle"
        if sstErr > 0 or taints > 0 or checkFail > 0 then
            kpiText:SetTextColor(unpack(SST_THEME.accentRed))
        elseif warnCnt > 0 or extErr > 0 then
            kpiText:SetTextColor(unpack(SST_THEME.accentGold))
        else
            kpiText:SetTextColor(unpack(SST_THEME.accentLime))
        end
        kpiText:SetText(string.format(
            "Checks: %d OK/%d Warn/%d Fail  |  Errors: %d (%d ext)  |  Taint: %d  |  Warns: %d  |  Prof: %s",
            okCnt,
            checkWarn,
            checkFail,
            sstErr,
            extErr,
            taints,
            warnCnt,
            prof
        ))
    end

    ---@param rawText string?
    local function SetConsoleOutput(rawText)
        local clean = rawText or ""
        if ns.Diag and ns.Diag.StripColors then
            clean = ns.Diag.StripColors(clean)
        end
        editBox:SetText(clean)
        local lineCount = 1
        for _ in clean:gmatch("\n") do lineCount = lineCount + 1 end
        editBox:SetHeight(math.max(900, lineCount * 14 + 32))
        if sf.SetVerticalScroll then sf:SetVerticalScroll(0) end
        UpdateDiagKPIs()
        UpdateDiagButtonHighlight()
    end

    ---@param mode string?
    local function RefreshReport(mode)
        if mode then panel.diagMode = mode end
        if not ns.Diag or not ns.Diag.BuildReport then
            SetConsoleOutput("SuperSwingTimer_Diag is not loaded.")
            return
        end
        local text
        if panel.diagMode == "export" and ns.Diag.BuildMarkdownExport then
            text = ns.Diag.BuildMarkdownExport()
        else
            text = ns.Diag.BuildReport(panel.diagMode or "full")
        end
        SetConsoleOutput(text)
        if panel.diagMode == "export" then
            editBox:HighlightText()
            editBox:SetFocus()
        end
    end
    panel.diagRefresh = RefreshReport

    local buttonsSpec = {
        { label = "Compact",     width = 64, mode = "compact", border = SST_THEME.borderSubtle,
          fn = function() RefreshReport("compact") end },
        { label = "Full",        width = 48, mode = "full",    border = SST_THEME.accentLime,
          fn = function() RefreshReport("full") end },
        { label = "Errors/Warn", width = 88, mode = "errors",  border = SST_THEME.borderSubtle,
          fn = function() RefreshReport("errors") end },
        { label = "Export MD",   width = 76, mode = "export",  border = SST_THEME.borderBronze,
          fn = function() RefreshReport("export") end },
        { label = "Run Tests",   width = 74, mode = nil,       border = SST_THEME.accentGreen,
          fn = function()
              if not ns.Diag or not ns.Diag.RunTests then return end
              local passed, failed, report = ns.Diag.RunTests()
              SetConsoleOutput(string.format("=== In-Game Self-Tests (%d Passed, %d Failed) ===\n\n%s",
                  passed or 0, failed or 0, report or ""))
          end },
        { label = "Profile 10s", width = 78, mode = nil,       border = SST_THEME.accentLime,
          fn = function()
              if ns.Diag and ns.Diag.ToggleProfile then
                  ns.Diag.ToggleProfile(10)
              elseif ns.Diag and ns.Diag.StartProfile then
                  ns.Diag.StartProfile(10)
              end
              RefreshReport(panel.diagMode)
          end },
        { label = "Clear",       width = 50, mode = nil,       border = SST_THEME.accentRed,
          fn = function()
              if ns.Diag and ns.Diag.Clear then ns.Diag.Clear() end
              RefreshReport(panel.diagMode)
          end },
    }

    local bx = 0
    for _, spec in ipairs(buttonsSpec) do
        local b = CreateOptionalBackdropFrame("Button", nil, toolRow)
        b:SetSize(spec.width, 26)
        b:SetPoint("LEFT", toolRow, "LEFT", bx, 0)
        PaintFlatBox(b, SST_THEME.bgCard, spec.border)
        local bt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        bt:SetPoint("CENTER")
        ApplyFont(bt, 10, "OUTLINE")
        bt:SetTextColor(unpack(SST_THEME.textPrimary))
        bt:SetText(spec.label)
        local btnEntry = { btn = b, spec = spec, activeBorder = spec.border }
        modeButtons[#modeButtons + 1] = btnEntry
        b:SetScript("OnClick", spec.fn)
        b:SetScript("OnEnter", function(self) PaintFlatBox(self, SST_THEME.bgCardHover, SST_THEME.accentLime) end)
        b:SetScript("OnLeave", function(self)
            local isActive = (spec.mode ~= nil and panel.diagMode == spec.mode)
            PaintFlatBox(self, isActive and SST_THEME.bgCardHover or SST_THEME.bgCard, btnEntry.activeBorder or spec.border)
        end)
        bx = bx + spec.width + 6
    end

    pane.Refresh = RefreshReport
    return pane
end

-- ============================================================
-- Dashboard Panel Construction (860w x 1080h Sidebar Studio)
-- ============================================================
local TAB_DEFS = {
    { id = "general",     label = "Overview & Bars",   dividerAfter = false },
    { id = "sizing",      label = "Sizing & Layout",   dividerAfter = false },
    { id = "visuals",     label = "Textures & Spark",  dividerAfter = false },
    { id = "colors",      label = "Colors & Seals",    dividerAfter = false },
    { id = "class",       label = "Class Modules",     dividerAfter = false },
    { id = "cooldowns",   label = "HUD & Cooldowns",   dividerAfter = false },
    { id = "forever",     label = "Forever & SoD",     dividerAfter = true  },
    { id = "diagnostics", label = "Diagnostics",       dividerAfter = false },
    { id = "reset",       label = "Reset & Info",      dividerAfter = false },
}

---@return Frame
local function BuildConfigPanel()
    if panel then return panel end

    panel = CreateOptionalBackdropFrame("Frame", "SuperSwingTimerConfigPanel", UIParent)
    panel:SetFrameStrata("HIGH")
    panel:SetFrameLevel(20)
    panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:SetClampedToScreen(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", function(self) if self.StartMoving then self:StartMoving() end end)
    panel:SetScript("OnDragStop", function(self) if self.StopMovingOrSizing then self:StopMovingOrSizing() end end)
    PaintFlatBox(panel, SST_THEME.bgOuter, SST_THEME.borderActive)
    ns.ApplyConfigPanelResponsiveSize(panel)
    panel:Hide()

    -- 1. Top Dashboard Header
    local header = CreateOptionalBackdropFrame("Frame", nil, panel)
    header:SetHeight(HEADER_HEIGHT)
    header:SetPoint("TOPLEFT", panel, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -1, -1)
    PaintFlatBox(header, SST_THEME.bgHeader, SST_THEME.borderSubtle)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(56, 56)
    logo:SetPoint("LEFT", header, "LEFT", 14, 0)
    logo:SetTexture(LOGO_128_PATH)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 12, -8)
    -- RIGHT bound is added after the header buttons exist (below) so the
    -- title/subtitle wrap/clip instead of running under Preview/Move at
    -- minimum responsive scale.
    ApplyFont(title, 16, "OUTLINE")
    title:SetTextColor(unpack(SST_THEME.textPrimary))
    title:SetText("SUPER SWING TIMER  |cffE02000" .. (ns.GetDisplayVersion and ns.GetDisplayVersion() or "v?") .. "|r")

    local sub = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    ApplyFont(sub, 11)
    sub:SetTextColor(unpack(SST_THEME.textSecondary))
    sub:SetText(GetClientLabelText() .. "  •  Type /sst in chat anytime")

    local closeBtn = CreateOptionalBackdropFrame("Button", nil, header)
    closeBtn:SetSize(28, 28)
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -12, 0)
    PaintFlatBox(closeBtn, SST_THEME.bgCard, SST_THEME.borderSubtle)
    local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    closeTxt:SetPoint("CENTER")
    ApplyFont(closeTxt, 14, "OUTLINE")
    closeTxt:SetTextColor(unpack(SST_THEME.textSecondary))
    closeTxt:SetText("×")
    closeBtn:SetScript("OnClick", function() panel:Hide() end)
    closeBtn:SetScript("OnEnter", function(self)
        PaintFlatBox(self, { 0.35, 0.08, 0.08, 1 }, SST_THEME.accentRed)
        closeTxt:SetTextColor(unpack(SST_THEME.textPrimary))
    end)
    closeBtn:SetScript("OnLeave", function(self)
        PaintFlatBox(self, SST_THEME.bgCard, SST_THEME.borderSubtle)
        closeTxt:SetTextColor(unpack(SST_THEME.textSecondary))
    end)

    -- Active-class identity icon beside the close button (SwedgeTimer
    -- dashboard header parity); unknown classes simply omit it. The
    -- Preview button anchors to the class icon when present (otherwise
    -- to the close button) so the two never overlap.
    local headerClassTex = GetClassIconTexture(GetPlayerClassToken())
    ---@type Region
    local headerRightAnchor = closeBtn
    if headerClassTex ~= nil then
        local classIcon = header:CreateTexture(nil, "ARTWORK")
        classIcon:SetSize(24, 24)
        classIcon:SetPoint("RIGHT", closeBtn, "LEFT", -10, 0)
        if type(classIcon.SetTexCoord) == "function" then
            classIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        end
        classIcon:SetTexture(headerClassTex)
        panel.classIcon = classIcon
        headerRightAnchor = classIcon
    end

    local previewBtn = CreateOptionalBackdropFrame("Button", nil, header)
    previewBtn:SetSize(96, 28)
    previewBtn:SetPoint("RIGHT", headerRightAnchor, "LEFT", -8, 0)
    PaintFlatBox(previewBtn, SST_THEME.bgCard, SST_THEME.borderSubtle)
    local previewTxt = previewBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    previewTxt:SetPoint("CENTER")
    ApplyFont(previewTxt, 11, "OUTLINE")
    previewTxt:SetText("Preview 20s")
    previewBtn.text = previewTxt
    previewBtn:SetScript("OnClick", function()
        if ns.barTestActive then
            StopBarTestPreview()
        else
            StartBarTestPreview(20)
        end
    end)
    panel.previewHeaderBtn = previewBtn

    -- Test-pinned move header button + textures
    local moveBtn = CreateFrame("Button", nil, header)
    moveBtn:SetSize(142, 28)
    moveBtn:SetPoint("RIGHT", previewBtn, "LEFT", -8, 0)
    local moveBg = moveBtn:CreateTexture(nil, "BACKGROUND")
    moveBg:SetAllPoints()
    local moveBorder = moveBtn:CreateTexture(nil, "OVERLAY")
    moveBorder:SetPoint("TOPLEFT", -1, 1)
    moveBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    moveBorder:SetDrawLayer("OVERLAY", -1)
    local moveTxt = moveBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    moveTxt:SetPoint("CENTER")
    ApplyFont(moveTxt, 11, "OUTLINE")
    moveBtn:SetScript("OnClick", function()
        if ns.AreBarsLocked and ns.AreBarsLocked() then
            if ns.StartMoveMode then ns.StartMoveMode() end
        else
            if ns.StopMoveMode then ns.StopMoveMode() end
        end
    end)
    panel.moveHeaderBtn = moveBtn
    panel.moveHeaderText = moveTxt
    -- Clear the earlier TOPLEFT-only anchors so each string is bounded by a
    -- fresh LEFT/RIGHT pair (TOPLEFT keeps the pinch to the logo; TOPRIGHT
    -- clips before the buttons) instead of accumulating a second anchor.
    title:ClearAllPoints()
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 12, -8)
    title:SetPoint("TOPRIGHT", moveBtn, "LEFT", -12, -8)
    title:SetJustifyH("LEFT")
    sub:ClearAllPoints()
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    sub:SetPoint("TOPRIGHT", moveBtn, "LEFT", -12, -4)
    sub:SetJustifyH("LEFT")
    panel.moveHeaderBg = moveBg
    panel.moveHeaderBorder = moveBorder

    -- 2. Left Navigation Sidebar
    local sidebar = CreateOptionalBackdropFrame("Frame", nil, panel)
    sidebar:SetWidth(SIDEBAR_WIDTH)
    sidebar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -1)
    sidebar:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 1, 1)
    PaintFlatBox(sidebar, SST_THEME.bgSidebar, SST_THEME.borderSubtle)

    local searchWrap = CreateOptionalBackdropFrame("Frame", nil, sidebar)
    searchWrap:SetHeight(28)
    searchWrap:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 12, -14)
    searchWrap:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -12, -14)
    PaintFlatBox(searchWrap, SST_THEME.bgInput, SST_THEME.borderSubtle)

    local searchBox = CreateFrame("EditBox", "SuperSwingTimerDashboardSearchBox", searchWrap)
    searchBox:SetPoint("TOPLEFT", searchWrap, "TOPLEFT", 8, 0)
    searchBox:SetPoint("BOTTOMRIGHT", searchWrap, "BOTTOMRIGHT", -24, 0)
    searchBox:SetAutoFocus(false)
    ApplyFont(searchBox, 11)
    searchBox:SetTextColor(unpack(SST_THEME.textPrimary))

    local searchPh = searchBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    searchPh:SetPoint("LEFT", searchBox, "LEFT", 2, 0)
    ApplyFont(searchPh, 11)
    searchPh:SetTextColor(unpack(SST_THEME.textMuted))
    searchPh:SetText("Search settings...")

    local clearSearchBtn = CreateFrame("Button", nil, searchWrap)
    clearSearchBtn:SetSize(20, 20)
    clearSearchBtn:SetPoint("RIGHT", searchWrap, "RIGHT", -3, 0)
    local clearTxt = clearSearchBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    clearTxt:SetPoint("CENTER")
    clearTxt:SetText("×")
    clearTxt:SetTextColor(unpack(SST_THEME.textMuted))
    clearSearchBtn:Hide()
    panel.searchBox = searchBox

    -- 3. Content Viewport Container
    local viewport = CreateOptionalBackdropFrame("Frame", nil, panel)
    viewport:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", 1, 0)
    viewport:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -1, 1)
    PaintFlatBox(viewport, SST_THEME.bgOuter, SST_THEME.borderSubtle)

    local scrollFrame = CreateFrame("ScrollFrame", "SuperSwingTimerConfigScrollFrame", viewport, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", viewport, "TOPLEFT", CONTENT_PADDING_X - 8, -CONTENT_PADDING_TOP)
    scrollFrame:SetPoint("BOTTOMRIGHT", viewport, "BOTTOMRIGHT", -SCROLLBAR_GUTTER, CONTENT_PADDING_TOP)
    EnableScrollFrameMouseWheel(scrollFrame, 42)
    panel.scrollFrame = scrollFrame

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(DASHBOARD_WIDTH - SIDEBAR_WIDTH - 44, 900)
    scrollFrame:SetScrollChild(content)
    panel.scrollChild = content

    local emptyNotice = CreateNoticeBox(
        content,
        SST_THEME.accentGold,
        "No matching settings on this tab",
        "Check tabs with numeric (n) match badges on the left sidebar, or clear the search filter."
    )
    emptyNotice:Hide()

    local diagPane = BuildDiagnosticsPane(viewport)
    panel.diagPane = diagPane

    -- 4. Populate Rows Across Tabs
    local allRows = {}
    local rowsByTab = {}
    for _, tabDef in ipairs(TAB_DEFS) do
        rowsByTab[tabDef.id] = {}
    end

    ---@param tabId string
    ---@param row Frame?
    ---@param searchTags string?
    ---@param isAdvanced boolean?
    ---@param classReq boolean?
    ---@return Frame?
    local function AddRow(tabId, row, searchTags, isAdvanced, classReq)
        if not row then return nil end
        TagRow(row, tabId, searchTags or (row.text and row.text.GetText and row.text:GetText()) or "", isAdvanced, classReq)
        allRows[#allRows + 1] = row
        local bucket = rowsByTab[tabId]
        if bucket then bucket[#bucket + 1] = row end
        return row
    end

    BuildGeneralTab(AddRow, content)
    BuildSizingTab(AddRow, content)
    BuildVisualsTab(AddRow, content)
    BuildColorsTab(AddRow, content)
    BuildClassModulesTab(AddRow, content)
    BuildCooldownsTab(AddRow, content)
    BuildForeverTab(AddRow, content)
    BuildResetTab(AddRow, content)

    panel.activeTabId = "general"

    -- 5. Sidebar Navigation Buttons + Match Badges
    panel.quickTabButtons = {}
    local tabY = -58
    local function ReflowDashboard()
        local activeTab = panel.activeTabId or "general"
        local query = SafeTrim(searchBox:GetText() or ""):lower()
        local hasQuery = (query ~= "")
        local showAdv = GetDBVal("showAdvanced") == true

        -- Update sidebar match counts & active styling
        local quickTabButtons = panel.quickTabButtons
        ---@cast quickTabButtons { tabId: string, matchCount?: integer, matchBadge?: FontString, refresh?: fun() }[]
        for _, tbtn in ipairs(quickTabButtons) do
            local tid = tbtn.tabId
            local matches = 0
            if hasQuery then
                for _, r in ipairs(rowsByTab[tid] or {}) do
                    if not r.isHeader and (r._searchLabel or ""):find(query, 1, true) then
                        matches = matches + 1
                    end
                end
                if tid == "diagnostics" and ("diagnostics error taint profile tests export"):find(query, 1, true) then
                    matches = matches + 1
                end
            end
            tbtn.matchCount = matches
            if tbtn.matchBadge then
                if hasQuery and matches > 0 then
                    tbtn.matchBadge:SetText(string.format("(%d)", matches))
                    tbtn.matchBadge:Show()
                else
                    tbtn.matchBadge:SetText("")
                    tbtn.matchBadge:Hide()
                end
            end
            if tbtn.refresh then tbtn.refresh() end
        end

        if activeTab == "diagnostics" and not hasQuery then
            scrollFrame:Hide()
            diagPane:Show()
            if diagPane.Refresh then diagPane.Refresh(panel.diagMode or "full") end
            return
        elseif activeTab == "diagnostics" and hasQuery then
            -- If user clicked Diagnostics while searching, show Diagnostics pane cleanly
            scrollFrame:Hide()
            diagPane:Show()
            if diagPane.Refresh then diagPane.Refresh(panel.diagMode or "full") end
            return
        end

        diagPane:Hide()
        scrollFrame:Show()

        local yCursor = -CONTENT_PADDING_TOP
        local shownCount = 0
        local rawW = content.GetWidth and content:GetWidth() or 0
        local fallbackW = DASHBOARD_WIDTH - SIDEBAR_WIDTH - 44
        local contentW = (type(rawW) == "number" and rawW > 100) and rawW or fallbackW
        local COL_GAP = 8
        local colW = math.floor((contentW - COL_GAP) / 2)
        local colIdx = 0
        local rowTopY = yCursor
        local rowMaxH = 0
        ---@type Frame?
        local leftRow = nil
        for _, r in ipairs(allRows) do
            local visible = (r._tabId == activeTab)
            if hasQuery then
                -- When filtering on a specific tab, keep matching rows (hide unrelated section banners)
                visible = visible and (not r.isHeader) and ((r._searchLabel or ""):find(query, 1, true) ~= nil)
            elseif visible and r.isAdvanced and not showAdv then
                visible = false
            end

            if visible then
                local rh = r.layoutHeight or (r.GetHeight and r:GetHeight()) or 40
                if r.isFullWidth or r.isHeader then
                    if colIdx == 1 then
                        if leftRow then
                            leftRow:SetHeight(leftRow.layoutHeight or rowMaxH)
                            leftRow = nil
                        end
                        yCursor = rowTopY - rowMaxH - ROW_GAP
                        colIdx = 0
                        rowMaxH = 0
                    end
                    if r.isHeader and shownCount > 0 then
                        yCursor = yCursor - (r.isSubHeader and 8 or SECTION_TOP_GAP)
                    end
                    r:ClearAllPoints()
                    r:SetPoint("TOPLEFT", content, "TOPLEFT", 0, yCursor)
                    r:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, yCursor)
                    r:SetHeight(rh)
                    r:Show()
                    yCursor = yCursor - rh - (r.isHeader and SECTION_GAP or ROW_GAP)
                else
                    if colIdx == 0 then
                        rowTopY = yCursor
                        rowMaxH = rh
                        leftRow = r
                        r:ClearAllPoints()
                        r:SetPoint("TOPLEFT", content, "TOPLEFT", 0, rowTopY)
                        r:SetWidth(colW)
                        r:SetHeight(rh)
                        r:Show()
                        colIdx = 1
                    else
                        rowMaxH = math.max(rowMaxH, rh)
                        if leftRow then
                            leftRow:SetHeight(rowMaxH)
                            leftRow = nil
                        end
                        r:ClearAllPoints()
                        r:SetPoint("TOPLEFT", content, "TOPLEFT", colW + COL_GAP, rowTopY)
                        r:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, rowTopY)
                        r:SetHeight(rowMaxH)
                        r:Show()
                        yCursor = rowTopY - rowMaxH - ROW_GAP
                        colIdx = 0
                        rowMaxH = 0
                    end
                end
                shownCount = shownCount + 1
            else
                r:Hide()
            end
        end
        if colIdx == 1 then
            if leftRow then
                leftRow:SetHeight(leftRow.layoutHeight or rowMaxH)
            end
            yCursor = rowTopY - rowMaxH - ROW_GAP
        end

        if hasQuery and shownCount == 0 then
            emptyNotice:ClearAllPoints()
            emptyNotice:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -CONTENT_PADDING_TOP)
            emptyNotice:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, -CONTENT_PADDING_TOP)
            emptyNotice:Show()
            yCursor = -90
        else
            emptyNotice:Hide()
        end

        content:SetHeight(math.max(math.abs(yCursor) + CONTENT_PADDING_TOP + 8, 400))
    end
    panel.ReflowConfigSections = ReflowDashboard

    ---@param tabId string?
    local function SelectTab(tabId)
        panel.activeTabId = tabId or "general"
        if scrollFrame.SetVerticalScroll then
            scrollFrame:SetVerticalScroll(0)
        end
        ReflowDashboard()
    end
    panel.SelectTab = SelectTab

    for _, def in ipairs(TAB_DEFS) do
        local tb = CreateOptionalBackdropFrame("Button", nil, sidebar)
        tb:SetSize(SIDEBAR_WIDTH - 20, 32)
        tb:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 10, tabY)
        tb.tabId = def.id

        local activeStripe = tb:CreateTexture(nil, "OVERLAY")
        activeStripe:SetSize(3, 22)
        activeStripe:SetPoint("LEFT", tb, "LEFT", 2, 0)
        activeStripe:SetColorTexture(unpack(SST_THEME.accentLime))
        tb.activeBorder = activeStripe

        local lbl = tb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        lbl:SetPoint("LEFT", tb, "LEFT", 12, 0)
        lbl:SetPoint("RIGHT", tb, "RIGHT", -32, 0)
        lbl:SetJustifyH("LEFT")
        ApplyFont(lbl, 11)
        lbl:SetText(def.label)
        tb.label = lbl

        local badge = tb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        badge:SetPoint("RIGHT", tb, "RIGHT", -8, 0)
        ApplyFont(badge, 10, "OUTLINE")
        badge:SetTextColor(unpack(SST_THEME.accentGold))
        badge:Hide()
        tb.matchBadge = badge

        tb.refresh = function()
            local isAct = (panel.activeTabId == def.id)
            if isAct then
                PaintFlatBox(tb, SST_THEME.bgCardActive, SST_THEME.accentLime)
                lbl:SetTextColor(unpack(SST_THEME.textPrimary))
                activeStripe:Show()
            else
                PaintFlatBox(tb, SST_THEME.bgSidebar, SST_THEME.bgSidebar)
                lbl:SetTextColor(unpack(SST_THEME.textSecondary))
                activeStripe:Hide()
            end
        end

        tb:SetScript("OnClick", function() SelectTab(def.id) end)
        tb:SetScript("OnEnter", function(self)
            if panel.activeTabId ~= def.id then
                PaintFlatBox(self, SST_THEME.bgCard, SST_THEME.borderSubtle)
            end
        end)
        tb:SetScript("OnLeave", function() tb.refresh() end)

        panel.quickTabButtons[#panel.quickTabButtons + 1] = tb
        tabY = tabY - 36

        if def.dividerAfter then
            local div = sidebar:CreateTexture(nil, "ARTWORK")
            div:SetHeight(1)
            div:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 12, tabY - 4)
            div:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -12, tabY - 4)
            div:SetColorTexture(unpack(SST_THEME.borderBronze))
            tabY = tabY - 12
        end
    end

    -- Sidebar bottom quick footer info
    local sideFoot = sidebar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sideFoot:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMLEFT", 12, 12)
    sideFoot:SetPoint("BOTTOMRIGHT", sidebar, "BOTTOMRIGHT", -12, 12)
    sideFoot:SetJustifyH("LEFT")
    ApplyFont(sideFoot, 10)
    sideFoot:SetTextColor(unpack(SST_THEME.textMuted))
    sideFoot:SetText("SuperSwingTimer\nObsidian Studio UI")

    ---@param self Frame
    local function OnSearchTextChanged(self)
        local txt = self:GetText() or ""
        searchPh:SetShown(txt == "")
        clearSearchBtn:SetShown(txt ~= "")
        ReflowDashboard()
    end
    ---@param self Frame
    local function OnSearchEscape(self)
        self:ClearFocus()
    end
    searchBox:SetScript("OnTextChanged", OnSearchTextChanged)
    searchBox:SetScript("OnEscapePressed", OnSearchEscape)
    clearSearchBtn:SetScript("OnClick", function()
        searchBox:SetText("")
        searchBox:ClearFocus()
    end)

    function panel.RefreshAll()
        for _, r in ipairs(allRows) do
            if r.refresh then r.refresh() end
        end
        ns.RefreshConfigLockControls()
        RefreshPreviewButtonState()
        ReflowDashboard()
    end

    panel:SetScript("OnShow", function(self)
        ns.ApplyConfigPanelResponsiveSize(self)
        self.RefreshAll()
        ShowBarPreview()
    end)
    panel:SetScript("OnHide", function()
        HideBarPreview()
    end)

    SelectTab("general")
    return panel
end

-- ============================================================
-- Public Initialization & Navigation API
-- ============================================================
function ns.InitConfig()
    CreateBlizzardOptionsCanvas()
    local p = BuildConfigPanel()
    ns.configPanel = p
    ns.panel = p
    ns.ApplyConfigPanelResponsiveSize(p)
    ns.RefreshConfigLockControls()
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            if ns.ApplyConfigPanelResponsiveSize and ns.configPanel then
                ns.ApplyConfigPanelResponsiveSize(ns.configPanel)
            end
        end)
    end
end

---@param tabId string?
function ns.ShowDashboard(tabId)
    if not panel then
        ns.InitConfig()
    end
    if not panel then return end
    ns.ApplyConfigPanelResponsiveSize(panel)
    if panel.SelectTab and tabId and tabId ~= "" then
        panel.SelectTab(tabId)
    end
    if panel.Show then panel:Show() end
    if panel.RefreshAll then panel.RefreshAll() end
    ShowBarPreview()
end

function ns.ToggleConfig()
    if not panel then
        ns.InitConfig()
    end
    if not panel then return end
    if panel:IsShown() then
        panel:Hide()
    else
        ns.ShowDashboard(panel.activeTabId or "general")
    end
end
