local _, ns = ...

---@class SSTClassModsAura
---@field name string?
---@field count number?
---@field duration number?
---@field expirationTime number?
---@field caster string?
---@field spellId number?
---@field icon string|number?
---@field altSpellIds table<number, boolean>?
---@field label string?

---@class SSTBuffIconContext
---@field createIcons fun()
---@field icons SSTBuffIcon[]
---@field requireRangedBar boolean?
---@field timer number?
---@field interval number?
---@field countsTowardActive boolean?
---@field toggleKey string
---@field sizeKey string
---@field spells table[]
---@field getRemaining fun(spell: table):number?, number?, number?
---@field getReferenceBar (fun():Frame?)?
---@field fillDebuffBars (fun(bars: table[]):nil)?
---@field debuffBars table[]
---@field debuffCount number?
---@field gap number?
---@field rowsAbove number?
---@field placement string?
---@field extraSeparation (fun():number?)?

---@class SSTStatusBar : StatusBar
---@field background Texture?
---@field backgroundTexture Texture?
---@field statusBarTexture Texture?
---@field borderTextures table<string, Texture>?
---@field _lastRestackY number?
---@field _lastRestackRef Frame?
---@field _flatBg Texture?
---@field _flatBorder Texture?
---@field glowBorder Texture[]?
---@field icon Texture?
---@field label FontString?
---@field _costSeg StatusBar?
---@field _sstGlowColor number[]?
---@field overlayFrame Frame?
---@field sparkTexture Texture?
---@field labelText FontString?
---@field labelOutlineText FontString?
---@field barWidth number?
---@field defaultLabelText string?
---@field castOverlay Texture?
---@field castThresholdMarker Texture?
---@field countdownText FontString?
---@field latencyOverlay Texture?
---@field latencyMarker Texture?
---@field dragData { cursorX: number, cursorY: number }?
---@field isMoving boolean?
---@field _lastSparkPos number?
---@field _lastSparkAnchor Frame?
---@field _renderedLabelText string?
---@field hunterAnchorTarget Frame?
---@field _sstEnergyHidden boolean?
---@field _sstLabelTenth number?
---@field _sstSbTex (string|number)?
---@field _sstSbW number?
---@field _sstSbH number?
---@field _sstSbR number?
---@field _sstSbG number?
---@field _sstSbB number?
---@field _sstSbA number?
---@field _lastSparkShown boolean?
---@field _lastCastColorR number?
---@field _lastCastColorG number?
---@field _lastCastColorB number?
---@field _lastCastColorA number?
---@field swingFlashTexture Texture?
---@field stackText FontString?
---@field _lastRemTenth number?
---@field _lastRangedColorR number?
---@field _lastRangedColorG number?
---@field _lastRangedColorB number?
---@field _lastRangedColorA number?
---@field _lastMinMaxDuration number?
---@field _lastChannelName string?
---@field _lastChannelRemTenth number?
---@field _lastRangedLabel string?
---@field _lastCastSpellId SSTLuaValue?
---@field _sstSingleVal number?
---@field _sstSingleStyle string?
---@field _sstSingleW number?
---@field _sstSingleH number?
---@field _sstSingleR number?
---@field _sstSingleG number?
---@field _sstSingleB number?
---@field _sstSingleA number?
---@field _sstSegX number?
---@field _sstSegW number?
---@field _sstSegH number?
---@field _sstSegVal number?
---@field _sstSegR number?
---@field _sstSegG number?
---@field _sstSegB number?
---@field _sstSegA number?
---@field _dispSwingKey number?
---@field _dispElapsed number?
---@field _dispAt number?
---@field _gcdMarkA Texture?
---@field _gcdMarkB Texture?
---@field _gcdLastX number?
---@field _gcdLastH number?
---@field _sstResetDone boolean?
---@field _lastSpeedSource string?
---@field _labelShownState boolean?
---@field _labelInvertedStyle boolean?
---@field glow Texture?
---@field executeIcon SSTExecuteIconFrame?
---@field executeText FontString?
---@field _lastCurPower number?
---@field _lastMaxPower number?
---@field _lastPowerType number?
---@field _lastMinMaxVal number?
---@field _lastBarValue number?
---@field _lastRangeState string?
---@field _lastPowerVisible boolean?
---@field _lastTickW number?
---@field _lastTickH number?
---@field _lastTickRef Frame?
---@field _lastAlpha number?
---@field _lastTopAnchor Frame?
---@field _lastBottomAnchor Frame?
---@field _lastWidth number?
---@field _lastColorR number?
---@field _lastColorG number?
---@field _lastColorB number?
---@field _lastColorA number?
---@field _lastAnchor Frame?
---@field _lastAnchorW number?
---@field _lastAnchorH number?
---@field bg Texture?
---@field _lastSecretLabelAt number?

---@class SSTSealZoneTexture : Texture
---@field _lastColorKey string?

---@class SSTMovableFrame : Frame
---@field _sstMovableWired boolean?
---@field _sstMouseWant boolean?

---@class SSTBackdropFrame : Frame
---@field SetBackdrop ((fun(self: SSTBackdropFrame, info: table):nil))?
---@field SetBackdropColor ((fun(self: SSTBackdropFrame, r: number, g: number, b: number, a: number?):nil))?
---@field SetBackdropBorderColor ((fun(self: SSTBackdropFrame, r: number, g: number, b: number, a: number?):nil))?

---@class SSTTrackedSpell
---@field spellId number?
---@field name string?
---@field label string?
---@field altSpellIds table<number, boolean>?
---@field [string] SSTLuaValue

---@class SSTBuffIcon : Frame
---@field kind string?
---@field spellId number?
---@field name string?
---@field label string?
---@field countText FontString?
---@field durationText FontString?
---@field glow Texture?
---@field dim Texture?
---@field border table?
---@field glowEdges table<string, Texture>?
---@field cooldown Cooldown?
---@field texture Texture?
---@field _activeRem number?
---@field _activeTot number?
---@field _activeStacks number?
---@field _activeSpellId number?
---@field _activeLabel string?
---@field _lastBuffSize number?
---@field _lastBuffShown boolean?
---@field _lastCountShown boolean?
---@field _lastBorderGlowShown boolean?
---@field _lastDurShown boolean?
---@field _lastDurText string?
---@field _lastCountVal number?
---@field _lastBuffX number?
---@field _lastBuffY number?
---@field _lastBuffRef table?
---@field _lastDimCleared boolean?

---@class SSTEnergyTickState
---@field prev number?
---@field prevAt number?
---@field anchor number?
---@field unknown boolean?

---@class SSTTrapFrame : Frame
---@field _trapTriggeredHidden boolean?
---@field _trapIconSize number?
---@field _trapLastTex (string|number)?

---@class SSTTrapIconEntry
---@field frame SSTTrapFrame
---@field texture Texture
---@field cooldown Cooldown
---@field vbar StatusBar
---@field vbarBg Texture
---@field glowBorder Texture[]
---@field isFire boolean

---@class SSTUtilityGroupFrame : Frame
---@field offsetX number?
---@field offsetY number?
---@field isMoving boolean?
---@field dragData { cursorX: number, cursorY: number }?
---@field _sstMoveWant boolean?
---@field _sstDragWired boolean?
---@field _sstPlaceholder boolean?
---@field _lastW number?
---@field _lastH number?

---@class SSTExecuteIconFrame : Frame
---@field texture Texture?
---@field glow Texture?

---@class SSTArmedTrapEntry
---@field spellId number?
---@field name string?
---@field shortName string?
---@field startTime number?
---@field expiresAt number?
---@field duration number?
---@field icon (string|number)?
---@field triggered boolean?
---@field goneAt number?
---@field goneForStart number?

local CreateFrame = CreateFrame
local UIParent = UIParent
local UnitAura = UnitAura
local UnitBuff = UnitBuff
local UnitPower = UnitPower
local UnitPowerType = UnitPowerType
local UnitExists = UnitExists
local UnitCanAttack = UnitCanAttack
local UnitIsDead = UnitIsDead
local UnitAttackSpeed = UnitAttackSpeed
local UnitAffectingCombat = UnitAffectingCombat
local IsSpellInRange = IsSpellInRange
local SpellHasRange = SpellHasRange
local CheckInteractDistance = CheckInteractDistance
---@param spellId number|string
---@return string|number?
local function GetSpellTexture(spellId)
    if ns.GetSpellTexture then
        local tex = ns.GetSpellTexture(spellId)
        if tex then return tex end
    end
    ---@type (fun(spell: number|string):number, number?)?
    local g = rawget(_G, "GetSpellTexture")
    return g and g(spellId)
end
local GetSpecialization = GetSpecialization
local GetNumTalentTabs = GetNumTalentTabs
local GetTalentTabInfo = GetTalentTabInfo
local GetTimePreciseSec = GetTimePreciseSec
local GetTime = GetTime

-- Shared gold used by the existing border pulse and LibCustomGlow proc
-- effects. One table avoids per-frame color allocations at call sites.
local GLOW_GOLD = { 1, 0.85, 0, 1 }
local GetSpellCooldown = GetSpellCooldown
local C_Spell = C_Spell
local pcall = pcall

---@param name string?
---@param parent Frame?
---@param template string?
---@return SSTStatusBar
local function CreateStatusBar(name, parent, template)
    return CreateFrame("StatusBar", name, parent, template) --[[@as SSTStatusBar]]
end
local WARRIOR_HEROIC_STRIKE_TINT = { r = 1.0, g = 0.92, b = 0.20 }
local WARRIOR_CLEAVE_TINT = { r = 0.20, g = 0.80, b = 0.25 }
local DRUID_MAUL_TINT = { r = 1.0, g = 0.78, b = 0.10 }
local HUNTER_RAPTOR_TINT = { r = 1.0, g = 0.92, b = 0.20 }

-- Classes that get the shared power/resource bar. ns.POWER_CLASSES (State.lua,
-- loaded before this file) is the canonical list and is read once here instead
-- of rebuilding the lookup table on every ns.UpdatePlayerPowerBar() call. The
-- literal is a load-order fallback only.
local POWER_BAR_CLASSES = ns.POWER_CLASSES
    or { WARRIOR = true, SHAMAN = true, ROGUE = true, HUNTER = true, DRUID = true, PALADIN = true }

-- Liveness flag for the Shaman OnUpdate hook. The hook is registered before
-- SetupEnhShaman's failure-prone init runs, and hooks cannot be unregistered,
-- so it must be able to neutralise itself if setup later aborts.
ns._shamanHookLive = false

-- Shared font resolver for class mods (supports localized STANDARD_TEXT_FONT)
local function GetFontPath()
    return (ns.GetDefaultFont and ns.GetDefaultFont()) or rawget(_G, "STANDARD_TEXT_FONT") or "Fonts\\FRIZQT__.TTF"
end

-- Synthetically-computed buff icon Y offset, set by RestackDebuffBars.
-- Avoids reading bar:GetTop() which is stale in the frame where bars transition
-- hidden<->shown due to WoW's deferred SetPoint layout.
-- nil = no debuff restack has occurred yet this frame.
local _debuffStackIconOffset = nil

-- Helper: returns the buff icon Y offset computed by the most recent
-- RestackDebuffBars call. Falls back to 8 (8px above reference bar top)
-- if no restack has occurred — places buff icons with 8px gap above bar.
-- Returns a BOTTOM-to-referenceBar.TOP Y offset for SetPoint.
-- WoW SetPoint uses positive Y = UP (confirmed from Blizzard API docs).
-- Resting clearance (px, WoW Y-up) between the reference main bar and the
-- buff icons when no debuff bars are visible. Also used as the gap above the
-- tallest debuff bar when bars ARE active. Bumped 8 -> 14 so icons stop
-- hugging the MH bar (they used to sit only ~2-4px off it).
local BUFF_ICON_BASE_OFFSET = 14

---@return number
local function GetDebuffStackOffset()
    return _debuffStackIconOffset or BUFF_ICON_BASE_OFFSET
end

-- Fallback walk bound for RestackDebuffBars and ComputeBuffIconOffset when a caller omits barCount.
-- The longest list in this file is the Hunter's 7, so 8 leaves headroom.
-- The walk must be bounded rather than ipairs-based: a bar whose config toggle
-- is off is never created by its Ensure helper, so its slot legitimately holds
-- nil, and ipairs would stop the walk there and leave every later bar uninspected.
local MAX_RESTACK_BARS = 8

-- Direct buff icon Y offset computation. Uses the same synthetic arithmetic
-- as RestackDebuffBars (no GetTop() calls) but takes the bar list and
-- reference bar directly, so there's no shared-state dependency.
-- Returns a positive Y offset (WoW Y-up) for SetPoint("BOTTOM", bar, "TOP", x, y).
-- Falls back to BUFF_ICON_BASE_OFFSET (14px above reference bar) when no bars are visible.
-- @param barList (table) Ordered list of debuff bar frames to check
-- @param referenceBar (frame) The main bar they're stacked above
-- @param gap (number|nil) Pixel gap between stacked bars (default 2)
-- @param barCount (number|nil) Max slots to inspect (defaults to MAX_RESTACK_BARS)
-- @return (number) Positive Y offset for icon positioning
---@param barList table[]?
---@param referenceBar Frame?
---@param gap number?
---@param barCount number?
---@return number
local function ComputeBuffIconOffset(barList, referenceBar, gap, barCount)
    if not referenceBar then
        return BUFF_ICON_BASE_OFFSET
    end
    gap = gap or 2
    local currentY = gap
    local highestBarTop = nil
    local lastIndex = (type(barCount) == "number" and barCount > 0 and barCount) or MAX_RESTACK_BARS
    local defaultDebuffH = ns.DEBUFF_BAR_HEIGHT or 8
    for i = 1, lastIndex do
        ---@type SSTStatusBar?
        local bar = barList and barList[i]
        if bar and bar.IsShown and bar:IsShown() then
            local h = (bar.GetHeight and bar:GetHeight()) or defaultDebuffH
            if type(h) ~= "number" then h = defaultDebuffH end
            -- Bar top = currentY + h in WoW Y+up coords (SetPoint uses positive Y = UP)
            local barTop = currentY + h
            if highestBarTop == nil or barTop > highestBarTop then
                highestBarTop = barTop
            end
            currentY = currentY + h + gap
        end
    end
    if highestBarTop then
        -- Icon bottom sits 8px above the tallest debuff bar (matching RestackDebuffBars)
        return highestBarTop + 8
    end
    -- No bars visible: icon bottom BUFF_ICON_BASE_OFFSET above reference bar
    return BUFF_ICON_BASE_OFFSET
end

-- Universal debuff bar restacker: positions visible bars in order above referenceBar.
-- Accepts an ordered table of bar references (bottom to top stacking order).
-- Removes old anchor points and re-stacks with (gap)px spacing between bars.
-- Sets _debuffStackIconOffset so GetDebuffStackOffset() returns the correct
-- Y offset for buff icons above all stacked bars — computed synthetically
-- from bar heights and gaps, never reading GetTop().
-- Returns currentY (the total stack span above referenceBar).
-- referenceBar = the main bar to stack above (typically ns.mhBar)
-- gap = pixels between stacked bars and above the top bar (default 2)
-- barCount = number of slots in barList. Pass it explicitly at every call site:
--   the list is walked by index so a nil slot (a bar whose toggle is off, hence
--   never created) is skipped instead of ending the walk. Omitting it falls back
--   to a bounded walk of MAX_RESTACK_BARS, which is safe but slightly less clear.
---@param barList table[]?
---@param referenceBar Frame?
---@param gap number?
---@param barCount number?
---@return number
local function RestackDebuffBars(barList, referenceBar, gap, barCount)
    if not referenceBar then
        _debuffStackIconOffset = nil
        return 2
    end
    if type(referenceBar.GetAlpha) == "function" and (ns.SafeNumber(referenceBar:GetAlpha()) or 0) <= 0 then
        _debuffStackIconOffset = nil
        return 2
    end
    gap = gap or 2
    local currentY = gap
    local hasAny = false
    -- Track the highest bar's top offset (most positive) for icon placement.
    -- Bars extend upward from their bottom (WoW Y+up: SetPoint positive = UP).
    local highestBarTop = nil
    local lastIndex = MAX_RESTACK_BARS
    if type(barCount) == "number" and barCount > 0 then
        lastIndex = barCount
    end
    for i = 1, lastIndex do
        ---@type SSTStatusBar?
        local bar = barList and barList[i]
        if bar and bar.IsShown and bar:IsShown() then
            local defaultDebuffH = ns.DEBUFF_BAR_HEIGHT or 8
            local h = (bar.GetHeight and bar:GetHeight()) or defaultDebuffH
            if type(h) ~= "number" then h = defaultDebuffH end
            -- Anchor writes are the most expensive UI calls here (ClearAllPoints
            -- invalidates WoW's anchor cache and forces a layout pass), so only
            -- re-issue them when the computed target actually moved. The cache is
            -- self-invalidating: currentY is derived from the gap plus the height
            -- and shown-state of every preceding bar, so a resize, a show/hide,
            -- a gap change or a different reference bar all miss it on their own.
            ---@type number?
            local lastY = bar._lastRestackY
            ---@type Frame?
            local lastRef = bar._lastRestackRef
            if lastY ~= currentY or lastRef ~= referenceBar then
                bar:ClearAllPoints()
                bar:SetPoint("BOTTOMLEFT", referenceBar, "TOPLEFT", 0, currentY)
                bar:SetPoint("BOTTOMRIGHT", referenceBar, "TOPRIGHT", 0, currentY)
                bar._lastRestackY = currentY
                bar._lastRestackRef = referenceBar
            end
            -- Bar top = currentY + h (WoW Y+up coords)
            local barTop = currentY + h
            if highestBarTop == nil or barTop > highestBarTop then
                highestBarTop = barTop
            end
            currentY = currentY + h + gap
            hasAny = true
        end
    end
    -- Compute buff icon Y offset: 8px above the highest visible bar's top,
    -- or a clean default when no bars are visible.
    if hasAny then
        _debuffStackIconOffset = highestBarTop + 8
    else
        _debuffStackIconOffset = nil
    end
    if not hasAny then return gap end
    return currentY
end

-- Returns the best reference bar for stacking target debuff bars and buff icons.
-- For Hunters: prefers MH bar when visible, falls back to ranged bar.
-- For all other classes: always returns MH bar.
-- This is deliberately a closure, not on ns.*, to keep it private.
---@return Frame?
local function GetDebuffAnchorBar()
    if ns.playerClass == "HUNTER" then
        if ns.mhBar and ns.mhBar.IsShown and ns.mhBar:IsShown()
            and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) > 0 then
            return ns.mhBar
        end
        if ns.rangedBar and ns.rangedBar.GetAlpha and (ns.SafeNumber(ns.rangedBar:GetAlpha()) or 0) > 0 then
            return ns.rangedBar
        end
        return ns.rangedBar or ns.mhBar
    end
    return ns.mhBar
end

---@return number
local function GetCurrentTime()
    if ns.GetAlignedTime then
        return ns.GetAlignedTime()
    end
    if GetTimePreciseSec then
        return GetTimePreciseSec()
    end

    return GetTime()
end

---@param spellToken number|string
---@return number?, number?
local function QuerySpellCooldown(spellToken)
    local startTime
    local duration
    local enabled

    if C_Spell and type(C_Spell.GetSpellCooldown) == "function" then
        ---@type boolean, SSTSpellCooldownInfo?
        local ok, cooldownInfo = pcall(C_Spell.GetSpellCooldown, spellToken)
        if ok and type(cooldownInfo) == "table" and not ns.IsSecretValue(cooldownInfo) then
            startTime = ns.SafeNumber(cooldownInfo.startTime or cooldownInfo.start_time)
            duration = ns.SafeNumber(cooldownInfo.duration)
            enabled = cooldownInfo.isEnabled
            if enabled == nil then
                enabled = cooldownInfo.enabled
            end
            if ns.IsSecretValue(enabled) then
                enabled = nil
            end
        end
    end

    local legacyCooldownFn = GetSpellCooldown --[[@as (fun(spell: number|string):number, number, number)?]]
    if (not duration or duration <= 0) and type(legacyCooldownFn) == "function" then
        local rawStart, rawDuration, rawEnabled = legacyCooldownFn(spellToken)
        startTime = ns.SafeNumber(rawStart)
        duration = ns.SafeNumber(rawDuration)
        enabled = rawEnabled
        if ns.IsSecretValue(enabled) then
            enabled = nil
        end
    end

    local isEnabled = enabled == nil or enabled == 1 or enabled == true
    if not isEnabled or type(startTime) ~= "number" or type(duration) ~= "number" then
        return nil, nil
    end
    if duration <= 0 then
        return nil, nil
    end

    return startTime, duration
end

---@param bar Frame?
---@return Frame?
local function GetOverlayParent(bar)
    if ns.GetOverlayFrame then
        return ns.GetOverlayFrame(bar)
    end
    return bar
end

---@param unit string
---@param index integer
---@return string?, number?, number?, number?, number?, (string|number)?
local function GetHelpfulAuraData(unit, index)
    if not unit or not index then return nil, nil, nil, nil, nil, nil end
    local name, _, icon, count, _, dur, expT, _, _, _, sId = ns.UnitBuff(unit, index)
    if not name then return nil, nil, nil, nil, nil, nil end
    return name, dur, expT, sId, count or 0, icon
end

---@param unit string
---@param index integer
---@param filter string?
---@return string?, number?, number?, number?, string?, number?, (string|number)?
local function GetHarmfulAuraData(unit, index, filter)
    if not unit or not index then return nil, nil, nil, nil, nil, nil, nil end
    if filter == nil or filter == "HARMFUL" then
        local name, _, icon, count, _, dur, expT, caster, _, _, sId = ns.UnitDebuff(unit, index)
        if not name then return nil, nil, nil, nil, nil, nil, nil end
        return name, count or 0, dur, expT, caster, sId, icon
    end
    local name, _, icon, count, _, dur, expT, caster, _, _, sId = ns.UnitAura(unit, index, filter)
    if not name then return nil, nil, nil, nil, nil, nil, nil end
    return name, count or 0, dur, expT, caster, sId, icon
end

-- Shared target-aura snapshot: every class debuff-bar getter below used to
-- rescan the target harmful auras (40 reads each). One snapshot per 0.05s
-- window now serves them all; UNIT_AURA(target) and PLAYER_TARGET_CHANGED
-- invalidate it eagerly. A failed build (pcall) falls back to direct scans.
local TARGET_AURA_SNAPSHOT_TTL = 0.05
local EMPTY_AURA_SNAPSHOT = {}
---@type SSTClassModsAura[]?
local targetAuraSnapshot = nil
local targetAuraSnapshotAt = -1

---@return SSTClassModsAura[]
local function BuildTargetAuraSnapshot()
    local list = {}
    for index = 1, 40 do
        local name, count, duration, expirationTime, caster, spellId, icon =
            GetHarmfulAuraData("target", index, "HARMFUL")
        if not name then break end
        list[#list + 1] = {
            name = name,
            count = count,
            duration = duration,
            expirationTime = expirationTime,
            caster = caster,
            spellId = spellId,
            icon = icon,
        }
    end
    return list
end

---@return boolean
local function IsTargetAuraDataSecret()
    return ns.isForever == true and ns.IsAuraDataSecret ~= nil and ns.IsAuraDataSecret() == true
end

---@param force boolean?
---@return SSTClassModsAura[]?
local function GetTargetAuraSnapshot(force)
    if IsTargetAuraDataSecret() then
        return EMPTY_AURA_SNAPSHOT
    end
    local now = GetCurrentTime()
    local snapshotAge = now - targetAuraSnapshotAt
    if force ~= true and targetAuraSnapshot ~= nil and targetAuraSnapshotAt >= 0
        and snapshotAge >= 0 and snapshotAge < TARGET_AURA_SNAPSHOT_TTL then
        return targetAuraSnapshot
    end
    local ok, snap = pcall(BuildTargetAuraSnapshot)
    if not ok or type(snap) ~= "table" then
        targetAuraSnapshot = nil
        targetAuraSnapshotAt = -1
        return nil
    end
    targetAuraSnapshot = snap
    targetAuraSnapshotAt = now
    return snap
end
ns.GetTargetAuraSnapshot = GetTargetAuraSnapshot

function ns.InvalidateTargetAuraSnapshot()
    targetAuraSnapshot = nil
    targetAuraSnapshotAt = -1
end

---@param force boolean?
---@return fun(): integer, SSTClassModsAura
local function IterateTargetAuras(force)
    local snap = GetTargetAuraSnapshot(force)
    if snap ~= nil then
        local n = #snap
        local idx = 0
        -- Consumers use `for _, _aura in ...`: the aura must be the second
        -- return value, and iteration must stop on the first value's nil,
        -- so bound by the snapshot length, not by a nil hole in the array.
        local iter = function()
            idx = idx + 1
            if idx > n then return nil, nil end
            return idx, snap[idx]
        end
        return iter --[[@as fun(): integer, SSTClassModsAura]]
    end
    -- Snapshot build failed: fall back to the original direct scan, but
    -- never in secret mode. Secrecy can flip after GetTargetAuraSnapshot's
    -- check, and raw target reads raise on WoW Forever; answer empty there,
    -- mirroring the player-snapshot consumers' fallback gates.
    if IsTargetAuraDataSecret() then
        local iter = function() return nil, nil end
        return iter --[[@as fun(): integer, SSTClassModsAura]]
    end
    local idx = 0
    local iter = function()
        idx = idx + 1
        if idx > 40 then return nil, nil end
        local name, count, duration, expirationTime, caster, spellId, icon =
            GetHarmfulAuraData("target", idx, "HARMFUL")
        if not name then return nil, nil end
        return idx, {
            name = name,
            count = count,
            duration = duration,
            expirationTime = expirationTime,
            caster = caster,
            spellId = spellId,
            icon = icon,
        }
    end
    return iter --[[@as fun(): integer, SSTClassModsAura]]
end
ns.IterateTargetAuras = IterateTargetAuras

-- Shared player-aura snapshot: every tracked-icon getter below re-scanned all
-- 40 helpful auras once PER TRACKED SPELL. One snapshot per 0.05s window now
-- serves them all; UNIT_AURA(player) invalidates it eagerly. A failed build
-- (pcall) falls back to direct per-caller scans, so behavior never changes.
local PLAYER_AURA_SNAPSHOT_TTL = 0.05
local playerAuraCount = nil
local playerAuraSnapshotAt = -1
-- Preallocated so a rebuild allocates no tables in the hot path.
---@type SSTClassModsAura[]
local playerAuraScratch = {}

---@return integer
local function BuildPlayerAuraSnapshot()
    local count = 0
    for index = 1, 40 do
        local name, duration, expirationTime, spellId, stackCount, icon =
            GetHelpfulAuraData("player", index)
        if not name then break end
        count = count + 1
        local slot = playerAuraScratch[count]
        if slot == nil then
            slot = {}
            playerAuraScratch[count] = slot
        end
        slot.name = name
        slot.duration = duration
        slot.expirationTime = expirationTime
        slot.spellId = spellId
        slot.count = stackCount
        slot.icon = icon
    end
    return count
end

--- Iterate the player's helpful auras once per 0.05s window (shared snapshot).
--  Yields (index, { name, duration, expirationTime, spellId, count, icon })
--  like the direct scan it replaces. Returns nil while aura data is secret
--  on WoW Forever: consumers gate their direct-scan fallbacks on the same
--  secret check (IsPlayerAuraDataSecret) and answer no-match without
--  touching the aura APIs, instead of treating an empty iteration as
--  authoritative or erroring into the raw calls.
--  A failed snapshot build returns nil so the caller falls back to its own
--  direct scan.
--  A backwards clock jump (age < 0 with a valid stamp) counts as expired:
--  rebuild ONCE at the new timebase and re-stamp, rather than serving a
--  possibly stale snapshot forever while the clock is behind.
---@param force boolean?
---@return (fun(): integer, SSTClassModsAura)?
function ns.IteratePlayerAuras(force)
    if ns.isForever and ns.IsAuraDataSecret and ns.IsAuraDataSecret() then
        return nil
    end
    local now = GetCurrentTime()
    local snapshotAge = now - playerAuraSnapshotAt
    if force == true or playerAuraCount == nil or playerAuraSnapshotAt < 0
        or snapshotAge < 0 or snapshotAge >= PLAYER_AURA_SNAPSHOT_TTL then
        local ok, count = pcall(BuildPlayerAuraSnapshot)
        if not ok or type(count) ~= "number" then
            playerAuraCount = nil
            playerAuraSnapshotAt = -1
            return nil
        end
        playerAuraCount = count
        playerAuraSnapshotAt = now
    end
    -- Each call gets its own cursor: a shared one would let one loop consume
    -- the snapshot for every later loop in the same window.
    local cursor = 0
    local count = playerAuraCount or 0
    local iter = function()
        cursor = cursor + 1
        if cursor > count then return nil, nil end
        return cursor, playerAuraScratch[cursor]
    end
    return iter --[[@as fun(): integer, SSTClassModsAura]]
end

--- Drop the shared player-aura snapshot (call on UNIT_AURA for the player).
function ns.InvalidatePlayerAuraSnapshot()
    playerAuraCount = nil
    playerAuraSnapshotAt = -1
end

--- Match one tracked spell against the shared player-aura snapshot.
--  Same precedence as the per-caller scans it replaces: exact spellId, then
--  any altSpellIds entry, then the localized name.
--  The fourth return tells a caller whether the spell matched at all, so a
--  matched-but-untimed aura still stops the fallback chain exactly like the
--  original inline scan did.
--  @param info (table) tracked spell entry (spellId, name, altSpellIds)
--  @param allowUntimed (boolean|nil) return the untimed sentinel on a hit
--  @return (number|nil) remaining, (number|nil) total, (number|nil) stacks,
--          (boolean) matched
---@return boolean
local function IsPlayerAuraDataSecret()
    return ns.isForever == true and ns.IsAuraDataSecret ~= nil and ns.IsAuraDataSecret() == true
end

---@param info SSTClassModsAura|SSTTrackedSpell
---@param allowUntimed boolean?
---@return number?, number?, number?, boolean
local function GetTrackedSpellRemaining(info, allowUntimed)
    local iter = ns.IteratePlayerAuras(false)
    if iter then
        for _, aura in iter do
            local auraSpellId = aura.spellId
            if auraSpellId == info.spellId
                or (info.altSpellIds and auraSpellId ~= nil and info.altSpellIds[auraSpellId])
                or aura.name == info.name then
                local expirationTime = aura.expirationTime
                if type(expirationTime) == "number" and expirationTime > 0 then
                    return math.max(expirationTime - GetCurrentTime(), 0),
                        math.max(aura.duration or 1, 1), aura.count or 0, true
                end
                if allowUntimed then
                    return 99999, 99999, aura.count or 0, true
                end
                return nil, nil, nil, true
            end
        end
        return nil, nil, nil, false
    end
    -- Snapshot build failed (or aura data is secret): in secret mode the
    -- direct scan must not run at all — its first read raises on Forever —
    -- so answer no-match. Otherwise fall back to the original direct scan.
    if IsPlayerAuraDataSecret() then
        return nil, nil, nil, false
    end
    for index = 1, 40 do
        local auraName, duration, expirationTime, auraSpellId, count = GetHelpfulAuraData("player", index)
        if not auraName then break end
        if auraSpellId == info.spellId
            or (info.altSpellIds and auraSpellId ~= nil and info.altSpellIds[auraSpellId])
            or auraName == info.name then
            if type(expirationTime) == "number" and expirationTime > 0 then
                return math.max(expirationTime - GetCurrentTime(), 0), math.max(duration or 1, 1), count or 0, true
            end
            if allowUntimed then
                return 99999, 99999, count or 0, true
            end
            return nil, nil, nil, true
        end
    end
    return nil, nil, nil, false
end
ns.GetTrackedSpellRemaining = GetTrackedSpellRemaining

---@type SSTBuffIcon[]
local buffScratchIcons = {}
---@type table<string|number, boolean>
local buffScratchSeen = {}

-- Expiring-glow window for every tracked icon row (player buffs and target
-- debuffs alike). Both cues below run over the same final seconds before the
-- aura or cooldown ends: the gold pulse overlay and the LibCustomGlow
-- animation, so the animation no longer stops early while the pulse runs on.
local ICON_EXPIRING_GLOW_SECONDS = 5

-- Exposed so the settings tooltips (SuperSwingTimer_Config.lua) and the
-- headless suite read the same number this renderer uses instead of repeating
-- the window as a literal.
ns.ICON_EXPIRING_GLOW_SECONDS = ICON_EXPIRING_GLOW_SECONDS

---@param icon table?
---@param setIconGlow (fun(icon: table, active: boolean):nil)?
local function HideTrackedBuffIcon(icon, setIconGlow)
    if not icon then
        return
    end
    if icon.countText and icon.countText.Hide and icon._lastCountShown ~= false then
        icon._lastCountShown = false
        icon.countText:Hide()
    end
    if icon._lastBorderGlowShown ~= false and icon.glow and icon.glow.Hide then
        icon._lastBorderGlowShown = false
        icon.glow:Hide()
    end
    if icon._lastBuffShown ~= false then
        icon._lastBuffShown = false
        if icon.Hide then
            icon:Hide()
        end
    end
    if setIconGlow then
        setIconGlow(icon, false)
    end
end

-- Forward declarations: the Class Utility row's container and its drag wiring
-- are defined further down (with the move-mode overlay), but the shared render
-- loop below reads the container to decide where the utility icons anchor and
-- wires the drag the first time the row paints.
---@type SSTUtilityGroupFrame?
local utilityGroupFrame = nil
---@type (fun(): SSTUtilityGroupFrame)?
local EnsureUtilityGroupFrame
---@type (fun(): nil)?
local WireUtilityGroupDrag
---@type (fun(): nil)?
local SyncUtilityGroupMoveState

---@param ctx SSTBuffIconContext
---@param elapsed number?
---@param force boolean?
local function RenderTrackedBuffIcons(ctx, elapsed, force)
    ctx.createIcons()
    local icons = ctx.icons
    if ctx.requireRangedBar and not ns.rangedBar then
        return
    end
    if #icons == 0 then
        return
    end

    ctx.timer = (ctx.timer or 0) + (elapsed or 0.03)
    if not force and ctx.timer < (ctx.interval or 0.15) then
        return
    end
    ctx.timer = 0
    -- The shared player-aura snapshot (ns.IteratePlayerAuras) is rebuilt at
    -- most once per PLAYER_AURA_SNAPSHOT_TTL window and invalidated eagerly
    -- on UNIT_AURA(player), so every tracked spell in every row matches
    -- against the same scan.

    local setIconGlow = ns.Glow and ns.Glow.SetIcon
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    -- The utility row has its own keep-alive counter so its renders never
    -- clobber the proc row's (HasActiveBuffIcons sums both).
    local countField = ctx.countsTowardActive == false and "activeUtilityIconCount" or "activeBuffIconCount"
    if db and db[ctx.toggleKey] == false then
        ns[countField] = 0
        if ctx.toggleKey == "showUtilityIcons" then
            local movable = ns.isMoveModeActive == true and ns.IsHudGroupLocked
                and ns.IsHudGroupLocked("classUtility") ~= true
            if movable then
                local syncMove = SyncUtilityGroupMoveState --[[@as fun()]]
                syncMove()
            elseif utilityGroupFrame ~= nil then
                utilityGroupFrame:Hide()
            end
        end
        for i = 1, #icons do
            HideTrackedBuffIcon(icons[i], setIconGlow)
        end
        return
    end

    ---@type number
    local iconSize = 25
    if SuperSwingTimerDB then
        local configuredSize = (SuperSwingTimerDB --[[@as SSTSavedDB]])[ctx.sizeKey]
        if type(configuredSize) == "number" and configuredSize > 0 then
            iconSize = configuredSize
        end
    end

    for k in pairs(buffScratchSeen) do
        buffScratchSeen[k] = nil
    end

    local numActive = 0
    local spells = ctx.spells
    local getRemaining = ctx.getRemaining
    for i = 1, #icons do
        local icon = icons[i]
        if icon and icon.spellId then
            local matched = false
            for j = 1, #spells do
                local spell = spells[j]
                ---@cast spell SSTTrackedSpell
                if spell.spellId == icon.spellId then
                    -- Per-spell hide (class-utility row only): a spellId in
                    -- db.utilityIconsHidden never paints, even while active.
                    local perSpellHidden = false
                    if ctx.toggleKey == "showUtilityIcons" then
                        ---@type table<number, boolean>?
                        local hiddenSet = (SuperSwingTimerDB and SuperSwingTimerDB.utilityIconsHidden) --[[@as table<number, boolean>?]]
                        if type(hiddenSet) == "table" and spell.spellId ~= nil and hiddenSet[spell.spellId] == true then
                            perSpellHidden = true
                        end
                    end
                    ---@type number?, number?, number?
                    local remaining, totalDuration, stacks = getRemaining(spell)
                    ---@type string|number?
                    local auraKey = spell.name or spell.label or spell.spellId
                    if type(remaining) == "number" and remaining > 0
                        and type(totalDuration) == "number" and totalDuration > 0
                        and not perSpellHidden
                        and auraKey ~= nil and not buffScratchSeen[auraKey] then
                        buffScratchSeen[auraKey] = true
                        numActive = numActive + 1
                        buffScratchIcons[numActive] = icon
                        icon._activeRem = remaining
                        icon._activeTot = totalDuration
                        icon._activeStacks = stacks or 0
                        icon._activeSpellId = spell.spellId
                        icon._activeLabel = spell.label
                        matched = true
                    end
                    break
                end
            end
            if not matched then
                HideTrackedBuffIcon(icon, setIconGlow)
            end
        else
            HideTrackedBuffIcon(icon, setIconGlow)
        end
    end

    ns[countField] = numActive
    if numActive == 0 then
        if ctx.toggleKey == "showUtilityIcons" then
            -- In move mode the empty group still needs a grabbable surface:
            -- fall through and paint an icon-size placeholder instead of
            -- hiding the frame outright.
            local movable = ns.isMoveModeActive == true and ns.IsHudGroupLocked
                and ns.IsHudGroupLocked("classUtility") ~= true
            if not movable then
                if utilityGroupFrame then utilityGroupFrame:Hide() end
                return
            end
        else
            return
        end
    end

    local inGroup = (ctx.toggleKey == "showUtilityIcons")
    local referenceBar = (ctx.getReferenceBar and ctx.getReferenceBar()) or ns.mhBar
    if not inGroup and (not referenceBar or not referenceBar.GetWidth) then
        for i = 1, numActive do
            HideTrackedBuffIcon(buffScratchIcons[i], setIconGlow)
            buffScratchIcons[i] = nil
        end
        return
    end

    if ctx.fillDebuffBars then
        ctx.fillDebuffBars(ctx.debuffBars)
    end
    local iconY = (referenceBar and referenceBar.GetWidth)
        and ComputeBuffIconOffset(ctx.debuffBars, referenceBar, nil, ctx.debuffCount) or 2
    -- The class-utility row's gap is user-tunable; other tracked rows keep
    -- their shipped static gap. Values are clamped so a corrupted setting
    -- cannot collapse or explode the row.
    local gap = ctx.gap or 3
    if ctx.toggleKey == "showUtilityIcons" then
        local userGap = ns.SafeNumber(SuperSwingTimerDB and SuperSwingTimerDB.utilityIconSpacing)
        if userGap ~= nil then
            gap = math.max(0, math.min(userGap, 16))
        end
    end
    -- Optional stacked-row lift (utility row sits one icon row above the
    -- proc row). Zero/absent leaves the classic centered-row math untouched.
    local rowsAbove = ctx.rowsAbove or 0
    if rowsAbove ~= 0 then
        iconY = iconY + rowsAbove * (iconSize + gap)
    end
    local totalWidth = numActive > 0 and (numActive * iconSize + (numActive - 1) * gap) or 0
    local now = nil

    -- Standalone Class Utility group anchored directly to UIParent (never
    -- anchored to swing bars). The frame carries its own saved drag offset
    -- in positions.classUtilityHud.
    local groupFrame = nil
    if inGroup then
        local ensureGroup = EnsureUtilityGroupFrame --[[@as fun(): SSTUtilityGroupFrame]]
        groupFrame = ensureGroup()
        local wireDrag = WireUtilityGroupDrag --[[@as fun()]]
        wireDrag()
        -- Never reload the saved offset mid-drag: the drag accumulator
        -- lives on the frame until mouse-up persists it.
        if not groupFrame.isMoving then
            groupFrame.offsetX, groupFrame.offsetY = ns.GetHudGroupOffset("classUtility")
        end
        local groupW = math.max(totalWidth, iconSize)
        local groupH = math.max(iconSize, 1)
        local anchorX = -280 + (groupFrame.offsetX or 0)
        local anchorY = -50 + (groupFrame.offsetY or 0)
        if groupFrame._lastW ~= groupW or groupFrame._lastH ~= groupH then
            groupFrame._lastW = groupW
            groupFrame._lastH = groupH
            groupFrame:SetSize(groupW, groupH)
        end
        groupFrame:ClearAllPoints()
        groupFrame:SetPoint("CENTER", UIParent, "CENTER", anchorX, anchorY)
        groupFrame:Show()
    end

    for idx = 1, numActive do
        local icon = buffScratchIcons[idx]
        buffScratchIcons[idx] = nil
        ---@type number
        local remaining = icon._activeRem
        ---@type number
        local totalDuration = icon._activeTot

        if icon.SetSize and icon._lastBuffSize ~= iconSize then
            icon._lastBuffSize = iconSize
            icon:SetSize(iconSize, iconSize)
        end

        if groupFrame then
            if icon.SetParent and icon:GetParent() ~= groupFrame then
                icon:SetParent(groupFrame)
            end
            local relX = (idx - 1) * (iconSize + gap) + (iconSize / 2) - (totalWidth / 2)
            local relY = 0
            if icon._lastBuffX ~= relX or icon._lastBuffY ~= relY or icon._lastBuffRef ~= groupFrame then
                icon._lastBuffX = relX
                icon._lastBuffY = relY
                icon._lastBuffRef = groupFrame
                if icon.ClearAllPoints then icon:ClearAllPoints() end
                if icon.SetPoint then icon:SetPoint("CENTER", groupFrame, "CENTER", relX, relY) end
            end
        else
            local finalX
            if ctx.placement == "left" then
                -- Row extends leftward from the reference bar's left edge (class
                -- utility placement): first icon nearest the bar, later icons
                -- further left, reading order preserved. barW is read live so
                -- bar-width changes reflow via the _lastBuffX cache check.
                local barW = ns.SafeNumber(referenceBar:GetWidth()) or 240
                -- Clear-air separation from the bar edge (SwedgeTimer side HUDs
                -- sit ~205px from screen center; at the default 240px bar that
                -- is ~85px clear — 72px scaled keeps the same read at any width).
                local separation = (ns.Scale and ns.Scale(72)) or 72
                if ctx.extraSeparation then
                    separation = separation + (ns.SafeNumber(ctx.extraSeparation()) or 0)
                end
                finalX = -(barW / 2) - separation - (iconSize / 2) - (idx - 1) * (iconSize + gap)
            else
                finalX = (idx - 1) * (iconSize + gap) + (iconSize / 2) - (totalWidth / 2)
            end
            if icon._lastBuffX ~= finalX or icon._lastBuffY ~= iconY or icon._lastBuffRef ~= referenceBar then
                icon._lastBuffX = finalX
                icon._lastBuffY = iconY
                icon._lastBuffRef = referenceBar
                if icon.ClearAllPoints then icon:ClearAllPoints() end
                if icon.SetPoint then icon:SetPoint("BOTTOM", referenceBar, "TOP", finalX, iconY) end
            end
        end

        if not icon._lastDimCleared and icon.dim and icon.dim.SetColorTexture then
            icon._lastDimCleared = true
            icon.dim:SetColorTexture(0, 0, 0, 0)
        end

        local isUntimed = remaining >= 99999 or totalDuration >= 99999
        if icon.glow and icon.glow.SetColorTexture then
            local shouldGlow = not isUntimed and remaining <= ICON_EXPIRING_GLOW_SECONDS and remaining > 0
            if shouldGlow and totalDuration > 0 then
                if not now then
                    now = GetCurrentTime()
                end
                local pulseAlpha = 0.15 + 0.40 * (0.5 + 0.5 * math.sin(now * 6))
                icon.glow:SetColorTexture(1, 0.85, 0, pulseAlpha)
                if icon._lastBorderGlowShown ~= true then
                    icon._lastBorderGlowShown = true
                    if icon.glow.Show then icon.glow:Show() end
                end
            elseif icon._lastBorderGlowShown ~= false then
                icon._lastBorderGlowShown = false
                if icon.glow.Hide then icon.glow:Hide() end
            end
        end

        if setIconGlow then
            setIconGlow(icon, not isUntimed and remaining <= ICON_EXPIRING_GLOW_SECONDS and remaining > 0, GLOW_GOLD)
        end

        if icon.durationText and icon.durationText.SetText then
            if isUntimed then
                if icon._lastDurShown ~= false then
                    icon._lastDurShown = false
                    if icon.durationText.Hide then icon.durationText:Hide() end
                end
            else
                local text = remaining >= 3 and string.format("%.0f", remaining) or string.format("%.1f", remaining)
                if icon._lastDurText ~= text then
                    icon._lastDurText = text
                    icon.durationText:SetText(text)
                end
                if icon._lastDurShown ~= true then
                    icon._lastDurShown = true
                    if icon.durationText.Show then icon.durationText:Show() end
                end
            end
        end

        local stacks = icon._activeStacks or 0
        if icon.countText and icon.countText.SetText then
            local isFlurry = icon._activeSpellId == 12319 or icon._activeSpellId == 16280
                or icon._activeLabel == "Flur" or icon._activeLabel == "Flurry"
            local hideFlurryStacks = (icon._activeSpellId == 12319 or icon._activeLabel == "Flur")
                and db and db.showWarriorFlurryCounter == false
            local showSingleStack = stacks == 1 and
                (icon._activeSpellId == 408505 or icon._activeLabel == "MSW" or icon._activeLabel == "Reckoning" or isFlurry)
            if not hideFlurryStacks and (stacks > 1 or showSingleStack) then
                if icon._lastCountVal ~= stacks then
                    icon._lastCountVal = stacks
                    icon.countText:SetText(tostring(stacks))
                end
                if icon._lastCountShown ~= true then
                    icon._lastCountShown = true
                    if icon.countText.Show then icon.countText:Show() end
                end
            elseif icon._lastCountShown ~= false then
                icon._lastCountShown = false
                if icon.countText.Hide then icon.countText:Hide() end
            end
        end

        if icon._lastBuffShown ~= true then
            icon._lastBuffShown = true
            if icon.Show then icon:Show() end
        end
    end
end

---@param frameName string
---@param anchorBar Frame?
---@param width number
---@param texturePath string?
---@return SSTStatusBar
local function EnsureVerticalHelperBar(frameName, anchorBar, width, texturePath)
    ---@type SSTStatusBar?
    local bar = rawget(_G, frameName)
    if not bar then
        bar = CreateStatusBar(frameName, UIParent)
    end
    ---@cast bar SSTStatusBar

    local baseBar = anchorBar or ns.mhBar or ns.rangedBar
    local resolvedTexture = texturePath or (ns.GetBarTexture and ns.GetBarTexture())
        or "Interface\\TargetingFrame\\UI-StatusBar"
    bar:SetStatusBarTexture(resolvedTexture)
    if bar.SetOrientation then
        bar:SetOrientation("VERTICAL")
    end
    if bar.SetReverseFill then
        bar:SetReverseFill(false)
    end
    bar:SetSize(width, (baseBar and baseBar:GetHeight()) or ns.BAR_HEIGHT or 15)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar:SetFrameStrata((baseBar and baseBar:GetFrameStrata()) or "MEDIUM")
    bar:SetFrameLevel(((baseBar and ns.SafeNumber(baseBar:GetFrameLevel())) or 0) + 1)
    bar:EnableMouse(false)

    ---@type Texture?
    local statusBarTexture = bar:GetStatusBarTexture()
    if statusBarTexture then
        statusBarTexture:SetDrawLayer(ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK")
    end

    local backgroundTexture = bar.backgroundTexture or bar:CreateTexture(nil, "BACKGROUND")
    backgroundTexture:SetAllPoints()
    local backgroundColor = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor()
        or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor)
    backgroundColor = backgroundColor or { r = 0, g = 0, b = 0, a = 0.85 }
    backgroundTexture:SetColorTexture(backgroundColor.r or 0, backgroundColor.g or 0, backgroundColor.b or 0, 1)
    backgroundTexture:SetAlpha(backgroundColor.a ~= nil and backgroundColor.a or 0.85)

    if not bar.borderTextures then
        local borderColor = ns.GetBarBorderColor and ns.GetBarBorderColor()
            or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBorderColor)
        borderColor = borderColor or { r = 0, g = 0, b = 0, a = 1 }
        local borderTop = bar:CreateTexture(nil, "OVERLAY")
        borderTop:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderTop:SetPoint("TOPLEFT", -1, 1)
        borderTop:SetPoint("TOPRIGHT", 1, 1)
        borderTop:SetHeight(1)

        local borderBottom = bar:CreateTexture(nil, "OVERLAY")
        borderBottom:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
        borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
        borderBottom:SetHeight(1)

        local borderLeft = bar:CreateTexture(nil, "OVERLAY")
        borderLeft:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderLeft:SetPoint("TOPLEFT", -1, 1)
        borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
        borderLeft:SetWidth(1)

        local borderRight = bar:CreateTexture(nil, "OVERLAY")
        borderRight:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderRight:SetPoint("TOPRIGHT", 1, 1)
        borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
        borderRight:SetWidth(1)

        bar.borderTextures = { top = borderTop, bottom = borderBottom, left = borderLeft, right = borderRight }
    end

    bar.backgroundTexture = backgroundTexture
    bar.statusBarTexture = statusBarTexture
    bar:SetAlpha(0)
    return bar
end

-- ============================================================
-- Glow border helper: creates 4 edge textures (1px perimeter)
-- around a StatusBar, with a highlight color.
-- Each texture is positioned just outside the bar edge so the
-- border wraps the bar without overlapping the fill.
-- Returns table of 4 textures.
-- ============================================================
---@param bar Frame?
---@param r number
---@param g number
---@param b number
---@param a number
---@return Texture[]
local function CreateGlowBorderFrames(bar, r, g, b, a)
    if not bar then return {} end
    local glow = {}

    -- Top edge: 1px above bar, spans full width
    local top = bar:CreateTexture(nil, "OVERLAY")
    top:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 1)
    top:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 0, 1)
    top:SetHeight(1)
    top:SetColorTexture(r, g, b, a)
    top:Hide()
    glow[#glow + 1] = top

    -- Bottom edge: 1px below bar, spans full width
    local btm = bar:CreateTexture(nil, "OVERLAY")
    btm:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, -1)
    btm:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, -1)
    btm:SetHeight(1)
    btm:SetColorTexture(r, g, b, a)
    btm:Hide()
    glow[#glow + 1] = btm

    -- Left edge: 1px left of bar, spans full height
    local left = bar:CreateTexture(nil, "OVERLAY")
    left:SetPoint("TOPLEFT", bar, "TOPLEFT", -1, 1)
    left:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", -1, -1)
    left:SetWidth(1)
    left:SetColorTexture(r, g, b, a)
    left:Hide()
    glow[#glow + 1] = left

    -- Right edge: 1px right of bar, spans full height
    local right = bar:CreateTexture(nil, "OVERLAY")
    right:SetPoint("TOPRIGHT", bar, "TOPRIGHT", 1, 1)
    right:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 1, -1)
    right:SetWidth(1)
    right:SetColorTexture(r, g, b, a)
    right:Hide()
    glow[#glow + 1] = right

    return glow
end

-- ============================================================
-- Helper: Merge tracked spell tables without duplicate icons
-- If a spell with the same name or spellId already exists, links
-- alternate spell IDs (e.g. SoD vs Era/TBC) to the existing record.
-- ============================================================
---@param targetList SSTTrackedSpell[]
---@param sourceList SSTTrackedSpell[]?
local function MergeTrackedSpells(targetList, sourceList)
    if not sourceList then return end
    local seenByName = {}
    local seenById = {}
    for _, sp in ipairs(targetList) do
        if sp.name then seenByName[sp.name] = sp end
        if sp.spellId then seenById[sp.spellId] = sp end
    end
    for _, sp in ipairs(sourceList) do
        ---@type SSTTrackedSpell?
        local existing = (sp.name and seenByName[sp.name]) or (sp.spellId and seenById[sp.spellId])
        if existing then
            if sp.spellId and sp.spellId ~= existing.spellId then
                existing.altSpellIds = existing.altSpellIds or {}
                existing.altSpellIds[sp.spellId] = true
            end
        else
            table.insert(targetList, sp)
            if sp.name then seenByName[sp.name] = sp end
            if sp.spellId then seenById[sp.spellId] = sp end
        end
    end
end

-- ============================================================
-- Canonical Player Power Bar Constructor
-- Creates or retrieves the single unified player power bar
-- ============================================================
---@return SSTStatusBar
local function CreatePlayerPowerBar()
    if ns.playerPowerBar then
        return ns.playerPowerBar
    end

    ---@type SSTStatusBar?
    local bar = rawget(_G, "SuperSwingTimerPlayerPowerBar")
    if not bar then
        bar = CreateStatusBar("SuperSwingTimerPlayerPowerBar", UIParent)
    end
    ---@cast bar SSTStatusBar
    bar:SetStatusBarTexture(ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar")
    -- Same width as every other swing bar; fixed 10px resource height
    -- (global-scale aware, matching ns.ApplyBarSize's power-bar sizing).
    bar:SetSize(
        (ns.mhBar and ns.mhBar:GetWidth()) or ns.Scale(ns.BAR_WIDTH or 240),
        ns.Scale(ns.POWER_BAR_HEIGHT or 14)
    )
    bar:SetMinMaxValues(0, 100)
    bar:SetValue(0)
    bar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
    bar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 1)
    bar:EnableMouse(false)
    ---@type Texture?
    local statusBarTexture = bar:GetStatusBarTexture()
    if statusBarTexture then
        statusBarTexture:SetDrawLayer(ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK")
    end

    local backgroundTexture = bar.backgroundTexture or bar:CreateTexture(nil, "BACKGROUND")
    backgroundTexture:SetAllPoints()
    local backgroundColor = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor()
        or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor)
    backgroundColor = backgroundColor or { r = 0, g = 0, b = 0, a = 0.85 }
    backgroundTexture:SetColorTexture(backgroundColor.r or 0, backgroundColor.g or 0, backgroundColor.b or 0, 1)
    backgroundTexture:SetAlpha(backgroundColor.a ~= nil and backgroundColor.a or 0.85)

    if not bar.borderTextures then
        local borderColor = ns.GetBarBorderColor and ns.GetBarBorderColor()
            or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBorderColor)
        borderColor = borderColor or { r = 0, g = 0, b = 0, a = 1 }
        local borderTop = bar:CreateTexture(nil, "OVERLAY")
        borderTop:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderTop:SetPoint("TOPLEFT", -1, 1)
        borderTop:SetPoint("TOPRIGHT", 1, 1)
        borderTop:SetHeight(1)

        local borderBottom = bar:CreateTexture(nil, "OVERLAY")
        borderBottom:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
        borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
        borderBottom:SetHeight(1)

        local borderLeft = bar:CreateTexture(nil, "OVERLAY")
        borderLeft:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderLeft:SetPoint("TOPLEFT", -1, 1)
        borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
        borderLeft:SetWidth(1)

        local borderRight = bar:CreateTexture(nil, "OVERLAY")
        borderRight:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
        borderRight:SetPoint("TOPRIGHT", 1, 1)
        borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
        borderRight:SetWidth(1)

        bar.borderTextures = { top = borderTop, bottom = borderBottom, left = borderLeft, right = borderRight }
    end

    bar.backgroundTexture = backgroundTexture
    bar.statusBarTexture = statusBarTexture

    bar.label = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    bar.label:SetPoint("CENTER", bar, "CENTER", 0, 0)
    bar.label:SetJustifyH("CENTER")
    bar.label:SetFont(GetFontPath(), 10, "OUTLINE")
    bar.label:SetTextColor(1, 1, 1, 0.95)

    bar:SetAlpha(0)
    ns.playerPowerBar = bar
    return bar
end


-- ============================================================
-- Class-specific visual overlays and behavior hooks.
-- Each class mod sets callbacks on ns (OnMeleeSwing, OnRangedSwing,
-- OnBarsCreated, OnDruidFormChange) as needed.
-- ============================================================

local PALADIN_TWIST_BASE_WINDOW = 0.4
local PALADIN_TWIST_SOD_WINDOW = 0.2
local PALADIN_TWIST_MAX_WINDOW = 0.8

--- Windfury Weapon ICD window in seconds. Uniform 3.0 on every client:
--- the classic_era-family 1.5s sim value (SwedgeTimer weave.lua) was
--- reverted pending in-client verification - classic_era behavior stays
--- byte-identical to the shipped v0.3.9 bar until it can be tested on a
--- real classic_era client. classic_anniversary/Titanforge/Forever were
--- always 3s.
---@return number # ICD window seconds
function ns.GetWindfuryIcdSeconds()
    return 3.0
end

--- Placed-trap vertical-bar fraction: remaining/duration clamped 0..1.
--- Unreadable inputs read nil (bar hidden, never fabricated).
---@param remaining SSTLuaValue?
---@param duration SSTLuaValue?
---@return number?
function ns.TrapDurationFraction(remaining, duration)
    local rem = ns.SafeNumber(remaining)
    local dur = ns.SafeNumber(duration)
    if rem == nil or dur == nil or dur <= 0 then return nil end
    local frac = rem / dur
    if frac < 0 then return 0 end
    if frac > 1 then return 1 end
    return frac
end

--- Extra horizontal width the trap-icon zone reserves ahead of the
--- utility row (0 when no trap slot is visible): visible slots at the
--- utility icon size/gap plus one 8px air gap from the utility row.
---@param visibleCount SSTLuaValue?
---@param iconSize SSTLuaValue?
---@param gap SSTLuaValue?
---@return number
function ns.TrapUtilityExtraWidth(visibleCount, iconSize, gap)
    local n = ns.SafeNumber(visibleCount)
    local size = ns.SafeNumber(iconSize)
    local g = ns.SafeNumber(gap) or 3
    if n == nil or size == nil then return 0 end
    n = math.floor(n)
    if n <= 0 then return 0 end
    return n * size + (n - 1) * g + 8
end

--- Pure placed-trap lifetime parser: reads the ground-existence window
--- out of a trap spell DESCRIPTION ("Trap will exist for 1 min"). The
--- numeral is locale-stable; units matched as min/sec prefixes.
---@param description SSTLuaValue?
---@return number?
function ns.ParseTrapPlacedDuration(description)
    if type(description) ~= "string" then return nil end
    local mins = string.match(description, "(%d+)%s*min")
    if mins ~= nil then
        local n = tonumber(mins)
        if n ~= nil and n > 0 then return n * 60 end
    end
    local secs = string.match(description, "(%d+)%s*sec")
    if secs ~= nil then
        local n = tonumber(secs)
        if n ~= nil and n > 0 then return n end
    end
    return nil
end

local trapPlacedDurationCache = {}

--- Trap placed (ground) lifetime in seconds for a spell, derived from the
--- client's own spell description so classic_era, classic_anniversary and
--- Forever each report their own value. Cached per spell (descriptions
--- are static per client). Unreadable descriptions (secret/absent API)
--- read nil -> caller falls back to the web-verified constant table
--- (60s ground lifetime on all three clients' spell data).
---@param spellId number?
---@return number?
function ns.GetTrapPlacedDuration(spellId)
    if type(spellId) ~= "number" then return nil end
    local cached = trapPlacedDurationCache[spellId]
    if cached ~= nil then return cached end
    local description = nil
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    ---@type (fun(spellID: number):string)?
    local getDesc = type(cSpell) == "table" and cSpell.GetSpellDescription or nil
    if type(getDesc) == "function" then
        local ok, value = pcall(getDesc, spellId)
        if ok then description = ns.SafeString(value) end
    end
    if description == nil then
        ---@type (fun(spellID: number):string)?
        local legacy = rawget(_G, "GetSpellDescription")
        if type(legacy) == "function" then
            local ok, value = pcall(legacy, spellId)
            if ok then description = ns.SafeString(value) end
        end
    end
    if description == nil then return nil end
    -- Scrub the parse result: captures from a secret string would stay
    -- secret and poison downstream arithmetic in the caller.
    local parsed = ns.SafeNumber(ns.ParseTrapPlacedDuration(description))
    if parsed ~= nil then
        trapPlacedDurationCache[spellId] = parsed
    end
    return parsed
end

--- Pure trap-gone verdict for a Forever SPELL_UPDATE_COOLDOWN sighting
--- (mirrors HunterTrapTimer's probe-verified disambiguation): a sighting
--- younger than the 0.4s confirm window waits; one landing in the last
--- 1.5s of the placed window is the trap running out; one seen out of
--- combat is the trap being taken away (leash range) - also expired;
--- anything else in combat is the trap springing.
---@param expiresAt number?
---@param goneAt number?
---@param now number?
---@param inCombat boolean?
---@param lastSentAt number?
---@return "wait"|"keep"|"expired"|"sprung"
function ns.TrapCooldownVerdict(expiresAt, goneAt, now, inCombat, lastSentAt)
    if type(goneAt) ~= "number" or type(now) ~= "number" then return "wait" end
    if (now - goneAt) < 0.4 then return "wait" end
    -- A trap cast SENT in the confirm window means this sighting was that
    -- cast's own cooldown update (GCD/trap-down), not the standing trap
    -- going: keep the trap (HunterTrapTimer CONFIRM disambiguation).
    if type(lastSentAt) == "number" and lastSentAt >= goneAt - 0.4 then
        return "keep"
    end
    if type(expiresAt) == "number" and (expiresAt - goneAt) <= 1.5 then
        return "expired"
    end
    if inCombat ~= true then return "expired" end
    return "sprung"
end

--- Port of SwedgeTimer's energy-tick phase predictor (classes/rogue).
--  Classic energy arrives in 2s ticks, but the client never announces them:
--  between the last observed gain and now, spends and proc grants muddy the
--  picture, so a naive free-running modulo drifts off phase. This proves the
--  phase instead:
--    * a gain of exactly one tick, in phase with the previous anchor, re-anchors;
--    * other gains (spends hide ticks, unrecognised grants) keep the anchor but
--      mark the phase unknown; known proc grants never move it;
--    * at the energy cap the phase advances over elapsed period boundaries
--      (ticks still land, nothing is observable);
--    * a predicted tick that passes with no proving gain drops the anchor.
--  `state` carries { prev, prevAt, anchor, unknown } across calls.
---@param st SSTEnergyTickState
---@param now number
---@param energy number?
---@param maxEnergy number?
---@param period number
---@param tickGain number
---@param knownGrants table<integer, boolean>?
---@return number?
function ns.PredictEnergyTickIn(st, now, energy, maxEnergy, period, tickGain, knownGrants)
    local tolerance = 0.25
    if type(period) ~= "number" or period <= 0 then period = 2 end
    if type(tickGain) ~= "number" or tickGain <= 0 then tickGain = 20 end
    if type(st) ~= "table" then return nil end
    if type(now) ~= "number" or type(energy) ~= "number" then
        st.prev, st.prevAt, st.anchor, st.unknown = nil, nil, nil, true
        return nil
    end
    local prev, prevAt = st.prev, st.prevAt
    st.prev, st.prevAt = energy, now
    if type(prev) == "number" and type(prevAt) == "number" then
        if now < prevAt then
            st.anchor, st.unknown = nil, true
        else
            local delta = energy - prev
            local doubleTick = tickGain * 2
            local residual = delta - tickGain
            local doubleResidual = delta - doubleTick
            local combinedDelta = delta ~= tickGain and residual > 0
                and knownGrants ~= nil and knownGrants[residual] or false
            local combinedDoubleDelta = delta ~= doubleTick and doubleResidual > 0
                and knownGrants ~= nil and knownGrants[doubleResidual] or false
            if delta == tickGain or delta == doubleTick or combinedDelta or combinedDoubleDelta then
                local expected = type(st.anchor) == "number" and (st.anchor + period) or nil
                if expected == nil or math.abs(now - expected) <= tolerance then
                    st.anchor = now
                    st.unknown = false
                else
                    st.unknown = true
                end
            elseif delta > 0 and not (knownGrants and knownGrants[delta]) then
                st.unknown = true
            end
            -- (a pure known-grant delta above never marks unknown)
        end
    end
    local anchor = st.anchor
    if type(anchor) ~= "number" then
        st.unknown = true
        return nil
    end
    local expected = anchor + period
    if now > expected + tolerance then
        if type(maxEnergy) == "number" and energy >= maxEnergy then
            local skipped = math.floor((now - anchor) / period)
            if skipped < 1 then skipped = 1 end
            anchor = anchor + skipped * period
            st.anchor = anchor
            -- Advancing over whole periods at the cap keeps the phase
            -- provable from the previously known anchor.
            if skipped >= 1 then
                st.unknown = false
            end
            expected = anchor + period
        else
            st.anchor, st.unknown = nil, true
            return nil
        end
    end
    if st.unknown then
        return nil
    end
    local tickIn = expected - now
    if tickIn < 0 then tickIn = 0 end
    return tickIn
end

--- Rogue energy pooling band by client family (ported from SwedgeTimer
--- rogue_guide.POOL_BANDS): never pool above `pre` with a tick coming,
--- never sit above `post`. ERA/Wrath 65/85, TBC single 71 line, Forever
--- 65/75. Unknown family reads the Era band.
--- @return number pre energy threshold
--- @return number post energy threshold
function ns.GetRoguePoolBand()
    if ns.isForever == true then
        return 65, 75
    end
    if ns.isTBC == true then
        return 71, 71
    end
    return 65, 85
end

--- Combo point count for Classic (numeric) paint paths: floor + clamp to
--- 0..5. Returns nil whenever the raw value is not a readable number —
--- on WoW Forever GetComboPoints is secret while power is restricted
--- (UnitDocumentation: SecretWhenUnitPowerRestricted), and Lua must never
--- floor/compare it; callers feed the raw value to widget ranges instead.
---@param raw SSTLuaValue?
---@return number?
function ns.GetComboPointCount(raw)
    local n = ns.SafeNumber(raw)
    if n == nil then return nil end
    n = math.floor(n)
    if n < 0 then return 0 end
    if n > 5 then return 5 end
    return n
end

--- Pure cast-bar fraction from raw UnitCastingInfo times. All supported
--- clients (classic_era, classic_anniversary, classic_titan, Forever) return
--- millisecond timestamps (startTimeMs/endTimeMs), so the raw values are
--- converted to seconds before comparing against the seconds clock nowSec.
--- All inputs SafeNumber-gated by the caller shape; unreadable or inverted
--- ranges read nil (bar hidden, never a fabricated fraction).
---@param startTime number?
---@param endTime number?
---@param nowSec number?
---@return number?
function ns.NormalizeCastFraction(startTime, endTime, nowSec)
    if type(startTime) ~= "number" or type(endTime) ~= "number" or type(nowSec) ~= "number" then
        return nil
    end
    -- type() reports the real type for secrets; arithmetic on them errors
    -- in tainted code. Callers pass SafeNumber'd values; guard anyway.
    if ns.IsSecretValue
        and (ns.IsSecretValue(startTime) or ns.IsSecretValue(endTime) or ns.IsSecretValue(nowSec)) then
        return nil
    end
    local span = endTime - startTime
    if span <= 0 then return nil end
    -- UnitCastingInfo/UnitChannelInfo timestamps are milliseconds on every
    -- supported classic-era/anniversary/titanforge/forever client.
    local startSec, endSec = startTime / 1000, endTime / 1000
    local frac = (nowSec - startSec) / (endSec - startSec)
    if frac < 0 then return 0 end
    if frac > 1 then return 1 end
    return frac
end

--- Pure enchant presence classification from one read: true enchanted,
--- false missing, anything else (nil/secret/wrong type) unknown.
---@param hasEnchant SSTLuaValue?
---@return "enchanted"|"missing"|"unknown"
function ns.ClassifyEnchantRead(hasEnchant)
    -- Boolean tests on secret booleans error in tainted code (Secret
    -- Values wiki): a secret read is unknown before any comparison.
    if ns.IsSecretValue and ns.IsSecretValue(hasEnchant) then return "unknown" end
    if hasEnchant == true then return "enchanted" end
    if hasEnchant == false then return "missing" end
    return "unknown"
end

--- Compute the Paladin seal twist window duration in seconds.
---@param mode string?
---@param lagMs number?
---@param fixedMs number?
---@param isSoD boolean?
---@return number
function ns.GetPaladinTwistWindowSeconds(mode, lagMs, fixedMs, isSoD)
    local base = isSoD == true and PALADIN_TWIST_SOD_WINDOW or PALADIN_TWIST_BASE_WINDOW
    local padding = 0
    if mode == "Dynamic" then
        local ms = type(lagMs) == "number" and lagMs or 0
        if ms ~= ms or ms < 0 then ms = 0 end
        padding = ms * 0.7 * 0.001
    elseif mode == "Fixed" then
        local ms = type(fixedMs) == "number" and fixedMs or 0
        if ms ~= ms or ms < 0 then ms = 0 end
        if ms > 400 then ms = 400 end
        padding = ms * 0.001
    end
    local result = base + padding
    if result < base then result = base end
    if result > PALADIN_TWIST_MAX_WINDOW then result = PALADIN_TWIST_MAX_WINDOW end
    return result
end

--- Return true when a running GCD + calibrated latency cannot clear before the
--  current swing lands (while still outside the twist window).
---@param enabled boolean?
---@param remainingSeconds number?
---@param gcdRemainingSeconds number?
---@param lagMs number?
---@param lagMultiplier number?
---@param lagOffsetMs number?
---@param windowSeconds number?
---@return boolean
function ns.IsPaladinTwistImpossible(enabled, remainingSeconds, gcdRemainingSeconds, lagMs, lagMultiplier, lagOffsetMs,
                                     windowSeconds)
    if not enabled then return false end
    if type(remainingSeconds) ~= "number" or remainingSeconds ~= remainingSeconds then return false end
    if remainingSeconds < 0 then remainingSeconds = 0 end
    local window = type(windowSeconds) == "number" and windowSeconds or PALADIN_TWIST_BASE_WINDOW
    if window < 0 then window = 0 end
    if remainingSeconds <= window then return false end
    local ms = type(lagMs) == "number" and lagMs > 0 and lagMs or 0
    local mult = type(lagMultiplier) == "number" and lagMultiplier >= 0 and lagMultiplier or 1.4
    local offset = type(lagOffsetMs) == "number" and lagOffsetMs > 0 and lagOffsetMs or 0
    local gcd = type(gcdRemainingSeconds) == "number" and gcdRemainingSeconds > 0 and gcdRemainingSeconds or 0
    local gcdWithLag = gcd + (ms * 0.001 * mult) + (offset * 0.001)
    return gcdWithLag > remainingSeconds
end

--- Compute the GCD-clear reseal marker fraction on the current swing [0, 1],
--  or nil when no GCD is running or the GCD clears outside this swing.
---@param swingDuration SSTLuaValue?
---@param swingRemaining SSTLuaValue?
---@param gcdRemaining SSTLuaValue?
---@return number?
function ns.GetPaladinResealMarkerFraction(swingDuration, swingRemaining, gcdRemaining)
    if type(swingDuration) ~= "number" then
        return nil
    end
    if swingDuration ~= swingDuration or swingDuration <= 0 then
        return nil
    end
    if type(swingRemaining) ~= "number" then
        return nil
    end
    if swingRemaining ~= swingRemaining then
        return nil
    end
    if type(gcdRemaining) ~= "number" then
        return nil
    end
    if gcdRemaining ~= gcdRemaining or gcdRemaining <= 0 then
        return nil
    end
    if swingRemaining < 0 then swingRemaining = 0 end
    local fraction = 1 - (swingRemaining - gcdRemaining) / swingDuration
    if fraction < 0 or fraction > 1 then
        return nil
    end
    return fraction
end

local function SetupRetPaladin()
    local sealScanCacheAt = -1
    local sealScanFamily, sealScanSpellId, sealScanName, sealScanCount = nil, nil, nil, 0
    ---@return string?, number?, string?, number
    local function ScanPaladinSeals()
        local now = GetCurrentTime()
        -- Secret re-check: a cache built just before secrecy flipped must
        -- not serve stale seals for the rest of its 0.05s window.
        local sealScanAge = now - sealScanCacheAt
        if sealScanCacheAt >= 0 and sealScanAge >= 0 and sealScanAge < 0.05
            and not IsPlayerAuraDataSecret() then
            return sealScanFamily, sealScanSpellId, sealScanName, sealScanCount
        end
        sealScanFamily, sealScanSpellId, sealScanName, sealScanCount = nil, nil, nil, 0
        -- No ns.UnitBuff availability gate here: the shared snapshot path
        -- (IteratePlayerAuras) does not depend on the UnitBuff wrapper, and
        -- on Forever the wrapper may be absent while the snapshot still
        -- carries the native seal auras. Only the direct-scan fallback needs
        -- the raw reader, and it has its own secret/no-reader guard below.
        do
            local seen = {}
            local iter = ns.IteratePlayerAuras(false)
            if iter then
                for _, aura in iter do
                    local auraName, auraSpellId = aura.name, aura.spellId
                    local familyKey = ns.GetPaladinSealFamilyByAuraName and ns.GetPaladinSealFamilyByAuraName(auraName) or
                        nil
                    if not familyKey and ns.GetPaladinSealFamilyBySpellId then
                        familyKey = ns.GetPaladinSealFamilyBySpellId(auraSpellId)
                    end
                    if familyKey then
                        if sealScanFamily == nil then
                            sealScanFamily, sealScanSpellId, sealScanName = familyKey, auraSpellId, auraName
                        end
                        if not seen[familyKey] then
                            seen[familyKey] = true
                            sealScanCount = sealScanCount + 1
                        end
                    end
                end
            elseif ns.UnitBuff and not IsPlayerAuraDataSecret() then
                for index = 1, 40 do
                    local auraName, _, _, auraSpellId = GetHelpfulAuraData("player", index)
                    if not auraName then
                        break
                    end
                    local familyKey = ns.GetPaladinSealFamilyByAuraName and ns.GetPaladinSealFamilyByAuraName(auraName) or
                        nil
                    if not familyKey and ns.GetPaladinSealFamilyBySpellId then
                        familyKey = ns.GetPaladinSealFamilyBySpellId(auraSpellId)
                    end
                    if familyKey then
                        if sealScanFamily == nil then
                            sealScanFamily, sealScanSpellId, sealScanName = familyKey, auraSpellId, auraName
                        end
                        if not seen[familyKey] then
                            seen[familyKey] = true
                            sealScanCount = sealScanCount + 1
                        end
                    end
                end
            end
        end
        sealScanCacheAt = now
        return sealScanFamily, sealScanSpellId, sealScanName, sealScanCount
    end
    ns.ScanPaladinSeals = ScanPaladinSeals

    ---@return string?, number?, string?
    local function GetActivePaladinSeal()
        local familyKey, auraSpellId, auraName = ScanPaladinSeals()
        return familyKey, auraSpellId, auraName
    end

    local function GetActivePaladinSealCount()
        local _, _, _, count = ScanPaladinSeals()
        return count
    end

    local sealCooldownMemo = {}
    ---@param spellToken number|string
    ---@return number?, number?
    local function QuerySealCooldownCached(spellToken)
        local now = GetCurrentTime()
        local hit = sealCooldownMemo[spellToken]
        if hit and (now - hit.at) < 0.05 then
            return hit.startTime, hit.duration
        end
        local startTime, duration = QuerySpellCooldown(spellToken)
        sealCooldownMemo[spellToken] = { at = now, startTime = startTime, duration = duration }
        return startTime, duration
    end

    -- Hoisted debuff-bar list. RestackDebuffBars() is called every frame and a
    -- fresh literal there is a per-frame table allocation; re-writing the slots of
    -- this pre-allocated table is a few field writes and no allocation. The slots
    -- are refreshed EVERY frame, never latched: the bars are created lazily by
    -- their Ensure* helpers behind their config toggles, so a bar can appear (or
    -- vanish) long after the first frame and the list must not go stale.
    -- The slot count is stated once here and passed to every RestackDebuffBars
    -- call for this class, so a nil slot is skipped rather than truncating the walk.
    local PALADIN_RESTACK_COUNT = 2
    local paladinRestackBars = {}

    ---@param familyKey string?
    ---@return SSTColor?
    local function GetPerSealColor(familyKey)
        if not familyKey or not SuperSwingTimerDB or not SuperSwingTimerDB.colors then
            return nil
        end
        local colorKey = "sealColor" .. familyKey
        ---@type SSTColor?
        local color = SuperSwingTimerDB.colors[colorKey]
        if color and color.r ~= nil then
            return color
        end
        -- Fall back to static defaults
        local static = ns.PALADIN_SEAL_COLORS and ns.PALADIN_SEAL_COLORS[familyKey]
        return static
    end

    local function UpdateSealColorAndLabel()
        if not ns.mhBar then
            return
        end
        local activeFamily, _, activeName = GetActivePaladinSeal()
        ---@type boolean
        local showSealColor = SuperSwingTimerDB and SuperSwingTimerDB.showPaladinSealColor ~= false

        if activeFamily and showSealColor then
            local classColorsOn = SuperSwingTimerDB and SuperSwingTimerDB.useClassColors == true
            if not classColorsOn then
                ---@type SSTColor?
                local sealColor = GetPerSealColor(activeFamily)
                if sealColor then
                    local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
                    ns.mhBar:SetStatusBarColor(sealColor.r, sealColor.g, sealColor.b, alpha)
                end
                ns.paladinLastSealColor = true
                -- Update seal label on MH bar (controlled by its own toggle)
                local showSealLabel = SuperSwingTimerDB and SuperSwingTimerDB.showPaladinSealLabel ~= false
                if showSealLabel then
                    ---@type string?
                    local labelText = activeName or activeFamily
                    ns.SetBarLabelText(ns.mhBar, labelText, true)
                end
            end
        else
            -- No seal active: restore default color if we changed it
            if ns.paladinLastSealColor then
                ns.paladinLastSealColor = nil
                if ns.RestoreMainHandColor then
                    ns.RestoreMainHandColor()
                elseif ns.mhBarBaseColor then
                    local c = ns.mhBarBaseColor
                    ns.mhBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
                elseif ns.GetBarColor then
                    local c = ns.GetBarColor("mh")
                    if c then
                        ns.mhBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
                    end
                end
            end
            -- Restore default MH label
            if ns.RestoreBarDefaultLabel then
                ns.RestoreBarDefaultLabel(ns.mhBar)
            end
        end
    end

    -- Paladin seal-based MH bar color override (called from UpdateSealColorAndLabel + ApplyBarColors)
    ns.UpdatePaladinSealVisual = UpdateSealColorAndLabel

    local lastZoneWidth = nil
    local lastResealX = nil
    local lastJgMarkerX = nil

    local function UpdateSealBreakpointLine()
        local sealZone = ns.sealTwistBreakpoint
        local sealResealLine = ns.sealTwistResealBreakpoint
        local activeFamily = GetActivePaladinSeal()
        if not sealZone or not ns.mhBar then
            return
        end

        local now = GetCurrentTime()
        if ns.paladinTwistGlowUntil and now >= ns.paladinTwistGlowUntil then
            ns.paladinTwistGlowUntil = nil
            if ns.Glow and ns.Glow.SetBar then
                ns.Glow.SetBar(ns.mhBar, "paladin_twist", false)
            end
        end

        -- Preview fallback matching Rogue Sinister Strike pattern:
        -- show the zone during Test Bars even without an active swing timer.
        local previewActive = ns.barTestActive == true
        local timer = ns.timers and ns.timers.mh
        local activeSwing = timer and timer.state == "swinging" and timer.duration and timer.duration > 0

        if not activeSwing and not previewActive then
            sealZone:Hide()
            if sealResealLine then
                sealResealLine:Hide()
            end
            return
        end

        if not activeFamily or not ns.PALADIN_SEAL_TWIST_FAMILIES or not ns.PALADIN_SEAL_TWIST_FAMILIES[activeFamily] then
            sealZone:Hide()
            if sealResealLine then
                sealResealLine:Hide()
            end
            return
        end

        local barWidth = ns.SafeNumber(ns.mhBar and ns.mhBar:GetWidth()) or (ns.mhBar and ns.mhBar.barWidth) or
            ns.BAR_WIDTH or 0
        if barWidth <= 0 then
            sealZone:Hide()
            if sealResealLine then
                sealResealLine:Hide()
            end
            return
        end

        -- Resolve duration and lastSwing — real timer when swinging, preview fallback when testing
        local duration
        local lastSwing
        if activeSwing then
            duration = timer.duration
            lastSwing = timer.lastSwing
        else
            local mainHandSpeed
            if type(UnitAttackSpeed) == "function" then
                mainHandSpeed = UnitAttackSpeed("player")
            end
            mainHandSpeed = ns.SafeNumber(mainHandSpeed)
            duration = (mainHandSpeed and mainHandSpeed > 0) and mainHandSpeed or
                (timer and timer.duration
                    and timer.duration > 0 and timer.duration) or 2.0
            -- Simulate swing starting ~1s ago so the zone is positioned mid-swing
            lastSwing = now - 1.0
        end

        if not duration or duration <= 0 then
            sealZone:Hide()
            if sealResealLine then
                sealResealLine:Hide()
            end
            return
        end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local lagMs = math.max(ns.cachedLatency or 0, 0) * 1000
        local twistWindow = ns.GetPaladinTwistWindowSeconds(
            db.paladinTwistPaddingMode or "Dynamic",
            lagMs,
            db.paladinTwistFixedPaddingMs or 0,
            ns.isSoD
        )
        local zoneWidth = math.min(math.max((twistWindow / duration) * barWidth, 1), barWidth * 0.5)

        local barAnchor = GetOverlayParent(ns.mhBar)
        if not lastZoneWidth or math.abs(zoneWidth - lastZoneWidth) >= 0.5 then
            lastZoneWidth = zoneWidth
            sealZone:ClearAllPoints()
            sealZone:SetPoint("TOPRIGHT", barAnchor, "TOPRIGHT", 0, 0)
            sealZone:SetPoint("BOTTOMRIGHT", barAnchor, "BOTTOMRIGHT", 0, 0)
            sealZone:SetWidth(zoneWidth)
        end

        local swingElapsed = math.max(0, now - (lastSwing or now))
        local remaining = math.max(0, duration - swingElapsed)

        local gcdRemaining = 0
        local gcdStart, gcdDuration = QuerySealCooldownCached((ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()) or
            61304)
        if type(gcdStart) == "number" and type(gcdDuration) == "number" and gcdDuration > 0 then
            local rem = (gcdStart + gcdDuration) - now
            if rem > 0 then
                gcdRemaining = rem
            end
        end

        local impossible = ns.IsPaladinTwistImpossible(
            db.showPaladinImpossibleTwist ~= false,
            remaining,
            gcdRemaining,
            lagMs,
            db.paladinTwistLagMultiplier or 1.4,
            db.paladinTwistLagOffsetMs or 0,
            twistWindow
        )
        ns.paladinTwistImpossible = impossible

        local activeSealCount = GetActivePaladinSealCount()
        local colorKey
        if db.showPaladinTwistFlash ~= false and ns.paladinTwistSuccessUntil and now < ns.paladinTwistSuccessUntil then
            colorKey = "success"
            if sealZone._lastColorKey ~= colorKey then
                sealZone._lastColorKey = colorKey
                sealZone:SetColorTexture(0.20, 0.95, 0.35, 0.55)
            end
        elseif impossible then
            colorKey = "impossible"
            if sealZone._lastColorKey ~= colorKey then
                sealZone._lastColorKey = colorKey
                sealZone:SetColorTexture(0.95, 0.25, 0.15, 0.50)
            end
        elseif db.showPaladinTwistFlash ~= false and ns.paladinTwistAttemptUntil and now < ns.paladinTwistAttemptUntil then
            colorKey = "attempt"
            if sealZone._lastColorKey ~= colorKey then
                sealZone._lastColorKey = colorKey
                sealZone:SetColorTexture(0.85, 0.35, 0.95, 0.55)
            end
        elseif activeSealCount >= 2 then
            sealZone._lastColorKey = nil
            local pulse = 0.35 + 0.15 * math.sin(now * 8)
            sealZone:SetColorTexture(0.85, 0.35, 0.95, pulse)
        elseif remaining <= twistWindow then
            colorKey = "window"
            if sealZone._lastColorKey ~= colorKey then
                sealZone._lastColorKey = colorKey
                sealZone:SetColorTexture(1.0, 0.20, 0.20, 0.38)
            end
        else
            colorKey = "base"
            if sealZone._lastColorKey ~= colorKey then
                sealZone._lastColorKey = colorKey
                sealZone:SetColorTexture(1.0, 0.0, 0.0, 0.18)
            end
        end
        sealZone:Show()

        -- Reseal marker: non-wrapping GCD-clear line (hidden if GCD clears outside this swing)
        if not sealResealLine then
            return
        end

        local resealTick = ns.GetPaladinResealMarkerFraction(duration, remaining, gcdRemaining)
        if not resealTick then
            sealResealLine:Hide()
            return
        end

        local resealLineWidth = math.min(3, barWidth)
        local resealX = math.max(
            math.min((barWidth * resealTick) - (resealLineWidth * 0.5), barWidth - resealLineWidth), 0
        )

        if not lastResealX or math.abs(resealX - lastResealX) >= 0.5 then
            lastResealX = resealX
            sealResealLine:ClearAllPoints()
            sealResealLine:SetPoint("TOPLEFT", barAnchor, "LEFT", resealX, 0)
            sealResealLine:SetPoint("BOTTOMLEFT", barAnchor, "LEFT", resealX, 0)
            sealResealLine:SetWidth(resealLineWidth)
        end
        sealResealLine:Show()
    end

    -- Judgement cooldown marker
    local function UpdateJudgementMarker()
        local jgMarker = ns.paladinJudgementMarker
        if not jgMarker or not ns.mhBar then
            return
        end

        local showJgMarker = SuperSwingTimerDB and SuperSwingTimerDB.showPaladinJudgementMarker ~= false
        if not showJgMarker then
            jgMarker:Hide()
            return
        end

        -- Preview fallback matching the twist zone + Rogue pattern
        local previewActive = ns.barTestActive == true
        local timer = ns.timers and ns.timers.mh
        local activeSwing = timer and timer.state == "swinging" and timer.duration and timer.duration > 0

        if not activeSwing and not previewActive then
            jgMarker:Hide()
            return
        end

        -- Read the first available Judgement spell cooldown
        ---@type number?
        local jgStart = nil
        ---@type number?
        local jgDuration = nil
        if ns.PALADIN_JUDGEMENT_SPELLS then
            for id in pairs(ns.PALADIN_JUDGEMENT_SPELLS) do
                jgStart, jgDuration = QuerySealCooldownCached(id)
                if type(jgStart) == "number" and type(jgDuration) == "number" and jgDuration > 0 then
                    break
                end
            end
        end

        local now = GetCurrentTime()
        local jgRemaining
        if type(jgStart) == "number" and type(jgDuration) == "number" and jgDuration > 0 then
            jgRemaining = (jgStart + jgDuration) - now
        end

        local barWidth = ns.SafeNumber(ns.mhBar and ns.mhBar:GetWidth()) or (ns.mhBar and ns.mhBar.barWidth) or
            ns.BAR_WIDTH or 0
        if barWidth <= 0 then
            jgMarker:Hide()
            return
        end

        -- Resolve duration and lastSwing
        local duration
        local lastSwing
        if activeSwing then
            duration = timer.duration
            lastSwing = timer.lastSwing
        else
            local mainHandSpeed
            if type(UnitAttackSpeed) == "function" then
                mainHandSpeed = UnitAttackSpeed("player")
            end
            mainHandSpeed = ns.SafeNumber(mainHandSpeed)
            duration = (mainHandSpeed and mainHandSpeed > 0) and mainHandSpeed or
                (timer and timer.duration
                    and timer.duration > 0 and timer.duration) or 2.0
            lastSwing = now - 0.5
            -- Preview: if no real judgement CD, simulate one at the 75% position
            if not jgRemaining or jgRemaining <= 0 then
                jgRemaining = duration * 0.75
            end
        end

        if not duration or duration <= 0 then
            jgMarker:Hide()
            return
        end

        if not jgRemaining or jgRemaining <= 0 then
            jgMarker:Hide()
            return
        end

        local swingElapsed = math.max(0, now - (lastSwing or now))
        -- Position the marker where the swing will be when Judgement CD comes back;
        -- hide if Judgement comes off CD after this swing lands (never wrap).
        local jgTick = (swingElapsed + jgRemaining) / duration
        if jgTick < 0 or jgTick > 1 then
            jgMarker:Hide()
            return
        end

        local markerWidth = math.min(4, barWidth)
        local markerX = math.max(math.min((barWidth * jgTick) - (markerWidth * 0.5), barWidth - markerWidth), 0)

        local barAnchor = GetOverlayParent(ns.mhBar)
        if not lastJgMarkerX or math.abs(markerX - lastJgMarkerX) >= 0.5 then
            lastJgMarkerX = markerX
            jgMarker:ClearAllPoints()
            jgMarker:SetPoint("TOPLEFT", barAnchor, "LEFT", markerX, 0)
            jgMarker:SetPoint("BOTTOMLEFT", barAnchor, "LEFT", markerX, 0)
            jgMarker:SetWidth(markerWidth)
        end
        jgMarker:Show()
    end

    -- Expose the seal breakpoint-line update so ApplyBarColors (UI.lua) can call it
    -- directly, matching the Rogue Sinister Strike pattern (ns.UpdateRogueSinisterAssistVisual).
    ns.UpdatePaladinSealZone = UpdateSealBreakpointLine

    -- Seal twist zone: proportional-width filled zone at the RIGHT edge of the MH bar,
    -- showing the latency-aware end-of-swing window for seal twisting.
    -- Keeps a separate thin reseal marker at the GCD-based position.
    -- NEW: Adds per-seal color, seal label, and Judgement marker.
    ns.OnBarsCreated = function()
        if not ns.mhBar then return end

        local barParent = GetOverlayParent(ns.mhBar)
        if not barParent then return end

        -- Twist zone: red right-end fill matching Rogue Sinister Strike pattern.
        -- Created on parent overlay frame, set to OVERLAY draw layer for reliable top-of-bar rendering.
        if not ns.sealTwistBreakpoint then
            local sealZone = barParent:CreateTexture(nil, "ARTWORK")
            sealZone:SetColorTexture(1, 0, 0, 0.35)
            sealZone:SetPoint("TOPRIGHT", barParent, "TOPRIGHT", 0, 0)
            sealZone:SetPoint("BOTTOMRIGHT", barParent, "BOTTOMRIGHT", 0, 0)
            sealZone:SetWidth(1)
            sealZone:SetDrawLayer("OVERLAY", 0)
            sealZone:Hide()
            ns.sealTwistBreakpoint = sealZone
            ns.sealTwistZone = sealZone
        end

        -- Reseal GCD marker (existing, now 3px)
        if not ns.sealTwistResealBreakpoint then
            local sealResealLine = barParent:CreateTexture(nil, "ARTWORK")
            sealResealLine:SetColorTexture(0, 0, 0, 1)
            sealResealLine:SetPoint("TOPLEFT", barParent, "LEFT", 0, 0)
            sealResealLine:SetPoint("BOTTOMLEFT", barParent, "LEFT", 0, 0)
            sealResealLine:SetWidth(3)
            sealResealLine:SetDrawLayer("OVERLAY", 0)
            sealResealLine:Hide()
            ns.sealTwistResealBreakpoint = sealResealLine
            ns.sealTwistResealZone = sealResealLine
        end

        -- Judgement cooldown marker (NEW)
        if not ns.paladinJudgementMarker then
            local jgMark = barParent:CreateTexture(nil, "ARTWORK")
            -- Use a distinct color: gold/yellow to stand out from the red twist zone and black reseal line
            jgMark:SetColorTexture(1, 0.84, 0, 0.7) -- gold semi-transparent
            jgMark:SetPoint("TOPLEFT", barParent, "LEFT", 0, 0)
            jgMark:SetPoint("BOTTOMLEFT", barParent, "LEFT", 0, 0)
            jgMark:SetWidth(4)
            jgMark:SetDrawLayer("OVERLAY", 0)
            jgMark:Hide()
            ns.paladinJudgementMarker = jgMark
        end

        -- Register paladin seal/zone/badge OnUpdate hook
        -- Note: UpdatePaladinBuffIcons runs once in the "paladin-power" hook
        -- after RestackDebuffBars so icon positions use the final restacked bar.
        ns.RegisterNamedOnUpdateHook("paladin-seal", function()
            UpdateSealColorAndLabel()
            UpdateSealBreakpointLine()
            UpdateJudgementMarker()
        end)
        -- Force initial update of seal zone and markers
        UpdateSealColorAndLabel()
        UpdateSealBreakpointLine()
        UpdateJudgementMarker()
    end

    -- Register a handler for when a melee swing lands, used to detect seal twists.
    -- Uses ns.OnMeleeSwing (called from State.lua) matching the pattern other classes use.
    ---@param slot string
    function ns.OnMeleeSwing(slot)
        if ns.playerClass == "PALADIN" and slot == "mh" then
            -- Store previous seal for twist success detection
            local activeFamily = GetActivePaladinSeal()
            if activeFamily then
                ns.paladinSealAtSwingEnd = activeFamily
            else
                ns.paladinSealAtSwingEnd = nil
            end
            ---@type SSTSavedDB
            local db = SuperSwingTimerDB or ns.DB_DEFAULTS
            if GetActivePaladinSealCount() >= 2 then
                local now = GetCurrentTime()
                if db.showPaladinTwistFlash ~= false then
                    ns.paladinTwistAttemptUntil = now + 0.25
                end
                if db.showPaladinTwistGlow ~= false and ns.mhBar and ns.Glow and ns.Glow.SetBar then
                    ns.paladinTwistGlowUntil = now + 0.4
                    ns.Glow.SetBar(ns.mhBar, "paladin_twist", true, GLOW_GOLD, "autocast")
                end
            end
        end
    end

    -- Expose RestoreMainHandColor for the seal color override system
    if not ns.RestoreMainHandColor then
        ns.RestoreMainHandColor = function()
            if not ns.mhBar then return end
            local c = ns.mhBarBaseColor or (ns.GetBarColor and ns.GetBarColor("mh"))
            if c then
                ns.mhBar:SetStatusBarColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
            end
        end
    end

    -- ========================================================================
    -- Paladin buff / CD icon tracking (same pattern as Warrior/Rogue/Shaman)
    -- ========================================================================
    local PALADIN_RACIAL_SPELLS = {
        { spellId = 20600, name = "Perception",     label = "Per", kind = "buff" },
        { spellId = 28730, name = "Arcane Torrent", label = "AT",  kind = "buff" },
    }
    local PALADIN_TRACKED_SPELLS = {
        { spellId = 31884, name = "Avenging Wrath",         label = "AW",        kind = "buff" },
        { spellId = 642,   name = "Divine Shield",          label = "DS",        kind = "buff" },
        { spellId = 853,   name = "Hammer of Justice",      label = "HoJ",       kind = "cd" },
        { spellId = 10278, name = "Blessing of Protection", label = "BoP",       kind = "buff" },
        { spellId = 2812,  name = "Holy Wrath",             label = "HW",        kind = "cd" },
        { spellId = 633,   name = "Lay on Hands",           label = "LoH",       kind = "cd" },
        { spellId = 35395, name = "Crusader Strike",        label = "CS",        kind = "cd" },
        { spellId = 20053, name = "Vengeance",              label = "Veng",      kind = "buff" },
        { spellId = 20178, name = "Reckoning",              label = "Reckoning", kind = "buff", allowUntimed = true },
        { spellId = 20925, name = "Holy Shield",            label = "HS",        kind = "buff" },
        { spellId = 498,   name = "Divine Protection",      label = "DP",        kind = "buff" },
        -- External buffs (party/raid-wide, consumables, not learned spells):
        { spellId = 2825,  name = "Bloodlust",              label = "BL",        kind = "buff", external = true },
        { spellId = 32182, name = "Heroism",                label = "Hero",      kind = "buff", external = true },
        { spellId = 35476, name = "Drums of Battle",        label = "DoB",       kind = "buff", external = true },
        { spellId = 35477, name = "Drums of Speed",         label = "DoS",       kind = "buff", external = true },
        { spellId = 28507, name = "Haste Potion",           label = "HP",        kind = "buff", external = true },
    }
    MergeTrackedSpells(PALADIN_TRACKED_SPELLS, PALADIN_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.PALADIN then
        MergeTrackedSpells(PALADIN_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.PALADIN)
    end

    local paladinBuffIcons = {}
    local PALADIN_BUFF_UPDATE_INTERVAL = 0.15
    local PALADIN_BUFF_ICON_GAP = 3

    local function GetPaladinSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, info.allowUntimed == true)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras (debuffs like Judgement)
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                        GetHarmfulAuraData(
                            "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            -- Filter out the global cooldown (1.5s) from real spell cooldowns
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        return nil, nil, nil
    end

    local function CreatePaladinBuffIcons()
        if #paladinBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.paladinBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(PALADIN_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(paladinBuffIcons, icon)
        end
    end

    local paladinBuffContext = {
        createIcons = CreatePaladinBuffIcons,
        icons = paladinBuffIcons,
        spells = PALADIN_TRACKED_SPELLS,
        getRemaining = GetPaladinSpellRemaining,
        toggleKey = "showPaladinBuffIcons",
        sizeKey = "paladinBuffIconSize",
        interval = PALADIN_BUFF_UPDATE_INTERVAL,
        gap = PALADIN_BUFF_ICON_GAP,
        timer = 0,
        debuffBars = {},
        debuffCount = 2,
        fillDebuffBars = function(bars)
            bars[1] = ns.paladinJudgementBar
            bars[2] = ns.paladinSealVengeanceBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdatePaladinBuffIcons(elapsed)
        RenderTrackedBuffIcons(paladinBuffContext, elapsed)
    end

    -- ========================================================================
    -- Judgement of the Crusader debuff bar (thin gold bar above MH bar)
    -- ========================================================================
    local JOTC_BAR_HEIGHT = 8
    local JOTC_FALLBACK_DURATION = 20
    local JOTC_GLOW_WINDOW = 4
    local judgementBar = nil
    local nextJudgementUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number
    local function SetJudgementGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = remaining > 0 and remaining <= JOTC_GLOW_WINDOW
        if shouldGlow then
            local pulseAlpha = 0.3 + 0.5 * (0.5 + 0.5 * math.sin(GetCurrentTime() * 8))
            for _, border in ipairs(bar.glowBorder) do
                if border and border.SetAlpha then
                    border:SetAlpha(pulseAlpha)
                    border:Show()
                end
            end
        else
            for _, border in ipairs(bar.glowBorder) do
                if border and border.Hide then
                    border:Hide()
                end
            end
        end
        if ns.Glow and ns.Glow.SetBar then
            ns.Glow.SetBar(bar, "jotc", shouldGlow, GLOW_GOLD, "autocast")
        end
    end

    local function EnsureJudgementBar()
        if judgementBar and judgementBar.GetObjectType then
            return judgementBar
        end
        if not ns.mhBar then return nil end

        local bar = CreateStatusBar(nil, ns.mhBar)
        bar:SetHeight(JOTC_BAR_HEIGHT)
        bar:SetStatusBarColor(0.85, 0.70, 0.10, 1)
        bar:SetFrameStrata("DIALOG")
        bar:EnableMouse(false)

        -- Dark background
        bar.background = bar:CreateTexture(nil, "BACKGROUND")
        bar.background:SetAllPoints()
        bar.background:SetColorTexture(0, 0, 0, 0.5)

        -- Spell icon
        bar.icon = bar:CreateTexture(nil, "OVERLAY")
        bar.icon:SetSize(JOTC_BAR_HEIGHT, JOTC_BAR_HEIGHT)
        bar.icon:SetPoint("RIGHT", bar, "LEFT", -2, 0)
        bar.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local iconPath = GetSpellTexture and GetSpellTexture(21183)
        if iconPath then
            bar.icon:SetTexture(iconPath)
        end

        -- Label
        bar.label = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        bar.label:SetPoint("LEFT", bar, "LEFT", 2, 0)
        bar.label:SetText("JoC")
        bar.label:SetFont(GetFontPath(), 8, "OUTLINE")
        bar.label:SetTextColor(0.85, 0.70, 0.10, 1)
        bar.label:SetJustifyH("LEFT")

        -- Glow borders (4 sides)
        bar.glowBorder = {}
        ---@param layer number
        ---@param point string
        ---@param relativePoint string
        ---@param xOff number
        ---@param yOff number
        ---@param width number?
        ---@param height number?
        ---@return Texture
        local function MakeGlowBorder(layer, point, relativePoint, xOff, yOff, width, height)
            local tex = bar:CreateTexture(nil, "OVERLAY", nil, layer)
            tex:SetColorTexture(0.85, 0.70, 0.10, 0)
            tex:SetPoint(point, bar, relativePoint, xOff, yOff)
            if width then tex:SetWidth(width) end
            if height then tex:SetHeight(height) end
            tex:Hide()
            return tex
        end
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPLEFT", "TOPLEFT", -1, 1, nil, 1))        -- top
        table.insert(bar.glowBorder, MakeGlowBorder(7, "BOTTOMLEFT", "BOTTOMLEFT", -1, -1, nil, 1)) -- bottom
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPLEFT", "TOPLEFT", -1, 1, 1, nil))        -- left
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPRIGHT", "TOPRIGHT", 1, 1, 1, nil))       -- right

        -- Position 2px above MH bar
        bar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        bar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)

        bar:Hide()
        judgementBar = bar
        ns.paladinJudgementBar = bar
        return bar
    end

    ---@param force boolean?
    ---@return number?, number?
    local function GetTargetJudgementData(force)
        if not UnitExists or not UnitExists("target") then return nil, nil end
        if not UnitCanAttack or not UnitCanAttack("player", "target") then return nil, nil end

        for _, _aura in IterateTargetAuras(force) do
            local name = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local spellId = _aura.spellId
            if caster == "player" then
                local isMatch = (spellId and ns.PALADIN_JUDGEMENT_CRUSADER_IDS and ns.PALADIN_JUDGEMENT_CRUSADER_IDS[spellId])
                    or (ns.PALADIN_JUDGEMENT_CRUSADER_NAME and name == ns.PALADIN_JUDGEMENT_CRUSADER_NAME)
                if isMatch then
                    if type(expirationTime) == "number" and expirationTime > 0 then
                        return math.max(expirationTime - GetCurrentTime(), 0), math.max(duration or 1, 1)
                    end
                    return nil, nil
                end
            end
        end
        return nil, nil
    end

    ---@param force boolean?
    local function UpdatePaladinJudgementBar(force)
        -- Throttle: 0.05s same as other bars
        if not force then
            local t = GetCurrentTime and GetCurrentTime() or GetTime()
            if t < nextJudgementUpdateAt then return end
            nextJudgementUpdateAt = t + 0.05
        end

        if not ns.mhBar then return end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showPaladinJudgementBar == false then
            if judgementBar then judgementBar:Hide() end
            return
        end

        local bar = EnsureJudgementBar()
        if not bar then return end

        -- Nil-guard checks
        if not bar.label or not bar.label.SetText then return end
        if not bar.icon or not bar.icon.SetTexture then return end

        local show = false

        if UnitExists and UnitExists("target")
            and UnitCanAttack and UnitCanAttack("player", "target") then
            local remaining, totalDuration = GetTargetJudgementData(force)
            if type(remaining) == "number" and remaining > 0
                and type(totalDuration) == "number" and totalDuration > 0 then
                show = true

                -- Min duration fallback
                local effectiveDuration = math.max(totalDuration, JOTC_FALLBACK_DURATION)

                -- Set bar value
                if bar.SetMinMaxValues then bar:SetMinMaxValues(0, effectiveDuration) end
                if bar.SetValue then bar:SetValue(remaining) end

                -- Label
                if bar.label and bar.label.SetText then
                    local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
                    if bar._sstLabelTenth ~= _labelTenth then
                        bar._sstLabelTenth = _labelTenth
                        if remaining >= 3 then
                            bar.label:SetText(string.format("JoC %.0f", remaining))
                        else
                            bar.label:SetText(string.format("JoC %.1f", remaining))
                        end
                    end
                end

                -- Icon alpha (fade in last seconds)
                if bar.icon and bar.icon.SetAlpha then
                    if remaining <= 4 and totalDuration > 0 then
                        local fadeAlpha = 0.3 + 0.7 * (remaining / 4)
                        bar.icon:SetAlpha(math.max(fadeAlpha, 0.1))
                    else
                        bar.icon:SetAlpha(1)
                    end
                end

                if bar.icon and bar.icon.SetTexture and not bar.icon:GetTexture() then
                    local tex = GetSpellTexture and GetSpellTexture(21183)
                    if tex then bar.icon:SetTexture(tex) end
                end

                -- Glow
                SetJudgementGlow(bar, remaining)

                if bar.Show then bar:Show() end
            end
        end

        if not show then
            SetJudgementGlow(bar, 0)
            if bar.Hide then bar:Hide() end
            if bar.label and bar.label.SetText then
                bar.label:SetText("JoC")
            end
        end
    end

    -- Initial call
    pcall(UpdatePaladinJudgementBar, true)

    -- Export
    ns.UpdatePaladinJudgementBar = UpdatePaladinJudgementBar

    -- Register Judgement bar OnUpdate hook
    ns.RegisterNamedOnUpdateHook("paladin-judgement", function(elapsed)
        UpdatePaladinJudgementBar(false)
    end)

    -- Initial forced update
    pcall(UpdatePaladinJudgementBar, true)

    -- ========================================================================
    -- Seal of Vengeance / Corruption target debuff duration bar (thin gold bar above MH)
    -- ========================================================================
    local SEAL_VENGEANCE_BAR_HEIGHT = 8
    local SEAL_VENGEANCE_FALLBACK_DURATION = 15
    local SEAL_VENGEANCE_GLOW_WINDOW = 4
    local sealVengeanceBar = nil
    local nextSealVengeanceUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number
    local function SetSealVengeanceGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = remaining > 0 and remaining <= SEAL_VENGEANCE_GLOW_WINDOW
        if shouldGlow then
            local pulseAlpha = 0.3 + 0.5 * (0.5 + 0.5 * math.sin(GetCurrentTime() * 8))
            for _, border in ipairs(bar.glowBorder) do
                if border and border.SetAlpha then
                    border:SetAlpha(pulseAlpha)
                    border:Show()
                end
            end
        else
            for _, border in ipairs(bar.glowBorder) do
                if border and border.Hide then
                    border:Hide()
                end
            end
        end
    end

    local function EnsureSealVengeanceBar()
        if sealVengeanceBar and sealVengeanceBar.GetObjectType then
            return sealVengeanceBar
        end
        if not ns.mhBar then return nil end

        local bar = CreateStatusBar(nil, ns.mhBar)
        bar:SetHeight(SEAL_VENGEANCE_BAR_HEIGHT)
        bar:SetStatusBarColor(1.0, 0.85, 0.2, 1)
        bar:SetFrameStrata("DIALOG")
        bar:EnableMouse(false)

        -- Dark background
        bar.background = bar:CreateTexture(nil, "BACKGROUND")
        bar.background:SetAllPoints()
        bar.background:SetColorTexture(0, 0, 0, 0.5)

        -- Spell icon (Seal of Vengeance)
        bar.icon = bar:CreateTexture(nil, "OVERLAY")
        bar.icon:SetSize(SEAL_VENGEANCE_BAR_HEIGHT, SEAL_VENGEANCE_BAR_HEIGHT)
        bar.icon:SetPoint("RIGHT", bar, "LEFT", -2, 0)
        bar.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local iconPath = GetSpellTexture and GetSpellTexture(31801)
        if iconPath then
            bar.icon:SetTexture(iconPath)
        end

        -- Label
        bar.label = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        bar.label:SetPoint("LEFT", bar, "LEFT", 2, 0)
        bar.label:SetText("SoV")
        bar.label:SetFont(GetFontPath(), 8, "OUTLINE")
        bar.label:SetTextColor(1.0, 0.85, 0.2, 1)
        bar.label:SetJustifyH("LEFT")

        -- Glow borders (4 sides)
        bar.glowBorder = {}
        ---@param layer number
        ---@param point string
        ---@param relativePoint string
        ---@param xOff number
        ---@param yOff number
        ---@param width number?
        ---@param height number?
        ---@return Texture
        local function MakeGlowBorder(layer, point, relativePoint, xOff, yOff, width, height)
            local tex = bar:CreateTexture(nil, "OVERLAY", nil, layer)
            tex:SetColorTexture(1.0, 0.85, 0.2, 0)
            tex:SetPoint(point, bar, relativePoint, xOff, yOff)
            if width then tex:SetWidth(width) end
            if height then tex:SetHeight(height) end
            tex:Hide()
            return tex
        end
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPLEFT", "TOPLEFT", -1, 1, nil, 1))
        table.insert(bar.glowBorder, MakeGlowBorder(7, "BOTTOMLEFT", "BOTTOMLEFT", -1, -1, nil, 1))
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPLEFT", "TOPLEFT", -1, 1, 1, nil))
        table.insert(bar.glowBorder, MakeGlowBorder(7, "TOPRIGHT", "TOPRIGHT", 1, 1, 1, nil))

        -- Position 11px above MH bar (3px gap above Judgement bar which ends at MH top + 8)
        bar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 11)
        bar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 11)

        bar:Hide()
        sealVengeanceBar = bar
        ns.paladinSealVengeanceBar = bar
        return bar
    end

    ---@param force boolean?
    ---@return number?, number?
    local function GetTargetSealVengeanceData(force)
        if not UnitExists or not UnitExists("target") then return nil, nil end
        if not UnitCanAttack or not UnitCanAttack("player", "target") then return nil, nil end

        for _, _aura in IterateTargetAuras(force) do
            local name = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local spellId = _aura.spellId
            if caster == "player" then
                local isMatch = false
                if spellId and ns.PALADIN_SEAL_VENGEANCE_IDS then
                    isMatch = ns.PALADIN_SEAL_VENGEANCE_IDS[spellId] and true or false
                end
                if not isMatch and ns.PALADIN_SEAL_VENGEANCE_NAME and name == ns.PALADIN_SEAL_VENGEANCE_NAME then
                    isMatch = true
                end
                if isMatch then
                    if type(expirationTime) == "number" and expirationTime > 0 then
                        return math.max(expirationTime - GetCurrentTime(), 0), math.max(duration or 1, 1)
                    end
                    return nil, nil
                end
            end
        end
        return nil, nil
    end

    ---@param force boolean?
    local function UpdatePaladinSealVengeanceBar(force)
        -- Throttle: 0.05s same as other bars
        if not force then
            local t = GetCurrentTime and GetCurrentTime() or GetTime()
            if t < nextSealVengeanceUpdateAt then return end
            nextSealVengeanceUpdateAt = t + 0.05
        end

        if not ns.mhBar then return end

        local bar = EnsureSealVengeanceBar()
        if not bar then return end

        -- Nil-guard checks
        if not bar.label or not bar.label.SetText then return end
        if not bar.icon or not bar.icon.SetTexture then return end

        -- Check if the toggle is on
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local disabled = db and db.showPaladinSealVengeanceBar == false
        if disabled then
            SetSealVengeanceGlow(bar, 0)
            if bar.Hide then bar:Hide() end
            if bar.label and bar.label.SetText then
                bar.label:SetText("SoV")
            end
            return
        end

        local show = false

        if UnitExists and UnitExists("target")
            and UnitCanAttack and UnitCanAttack("player", "target") then
            local remaining, totalDuration = GetTargetSealVengeanceData(force)
            if type(remaining) == "number" and remaining > 0
                and type(totalDuration) == "number" and totalDuration > 0 then
                show = true

                local effectiveDuration = math.max(totalDuration, SEAL_VENGEANCE_FALLBACK_DURATION)

                if bar.SetMinMaxValues then bar:SetMinMaxValues(0, effectiveDuration) end
                if bar.SetValue then bar:SetValue(remaining) end

                if bar.label and bar.label.SetText then
                    if remaining >= 3 then
                        bar.label:SetText(string.format("SoV %.0f", remaining))
                    else
                        bar.label:SetText(string.format("SoV %.1f", remaining))
                    end
                end

                -- Icon alpha (fade in last seconds)
                if bar.icon and bar.icon.SetAlpha then
                    if remaining <= 4 and totalDuration > 0 then
                        local fadeAlpha = 0.3 + 0.7 * (remaining / 4)
                        bar.icon:SetAlpha(math.max(fadeAlpha, 0.1))
                    else
                        bar.icon:SetAlpha(1)
                    end
                end

                if bar.icon and bar.icon.SetTexture and not bar.icon:GetTexture() then
                    local tex = GetSpellTexture and GetSpellTexture(31801)
                    if tex then bar.icon:SetTexture(tex) end
                end

                SetSealVengeanceGlow(bar, remaining)

                if bar.Show then bar:Show() end
            end
        end

        if not show then
            SetSealVengeanceGlow(bar, 0)
            if bar.Hide then bar:Hide() end
            if bar.label and bar.label.SetText then
                bar.label:SetText("SoV")
            end
        end
    end

    -- Initial call
    pcall(UpdatePaladinSealVengeanceBar, true)

    -- Export
    ns.UpdatePaladinSealVengeanceBar = UpdatePaladinSealVengeanceBar

    -- Register Seal Vengeance OnUpdate hook (includes restack + buff icons)
    ns.RegisterNamedOnUpdateHook("paladin-power", function(elapsed)
        UpdatePaladinSealVengeanceBar(false)
        -- Restack all visible debuff bars above MH dynamically
        paladinRestackBars[1] = ns.paladinJudgementBar
        paladinRestackBars[2] = ns.paladinSealVengeanceBar
        RestackDebuffBars(paladinRestackBars, ns.mhBar, nil, PALADIN_RESTACK_COUNT)
        if ns.UpdatePaladinPowerBar then
            ns.UpdatePaladinPowerBar()
        end
        -- Re-call buff icons so they use the restacked bar positions
        if ns.UpdatePaladinBuffIcons then ns.UpdatePaladinBuffIcons(elapsed) end
    end)

    ns.UpdatePaladinPowerBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end

    -- Initial forced update
    pcall(UpdatePaladinSealVengeanceBar, true)
    RestackDebuffBars({ ns.paladinJudgementBar, ns.paladinSealVengeanceBar }, ns.mhBar, nil, PALADIN_RESTACK_COUNT)
end

-- ============================================================
-- Class Utility icon row (Classic scan; Forever uses the native
-- utility container in SuperSwingTimer_Forever.lua)
-- ============================================================
-- Long/timed class buffs (shouts, blessings, Mark of the Wild, caster
-- self-buffs) render one row ABOVE the proc row via ctx.rowsAbove. The
-- list itself lives in Constants (ns.CLASS_UTILITY_SPELLS) and drives
-- both surfaces. Permanent auras (duration 0) never paint here: the
-- engine requires remaining > 0, so Retribution Aura shows only on the
-- Forever native container where the client handles permanence.
---@param info SSTTrackedSpell
---@return number?, number?, number?
local function GetUtilitySpellRemaining(info)
    -- Utility icons treat any match as untimed-visible (99999 sentinel), the
    -- same behavior the inline scan had.
    local remaining, total, stacks = GetTrackedSpellRemaining(info, true)
    return remaining, total, stacks
end

---@param spells SSTTrackedSpell[]
---@param icons SSTBuffIcon[]
---@param sizeKey string
local function CreateUtilityIcons(spells, icons, sizeKey)
    if #icons > 0 then return end
    ---@type number
    local iconSize = 25
    if SuperSwingTimerDB then
        local configuredSize = SuperSwingTimerDB[sizeKey]
        if type(configuredSize) == "number" and configuredSize > 0 then
            iconSize = configuredSize
        end
    end
    for _, spell in ipairs(spells) do
        local icon = CreateFrame("Frame", nil, UIParent)
        ---@cast icon SSTBuffIcon
        icon:SetSize(iconSize, iconSize)
        icon:SetFrameStrata("DIALOG")
        icon:EnableMouse(false)
        icon.texture = icon:CreateTexture(nil, "BACKGROUND")
        icon.texture:SetAllPoints()
        icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = spell.spellId and GetSpellTexture(spell.spellId) or nil
        if texPath then icon.texture:SetTexture(texPath) end
        icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
        icon.glow:SetAllPoints()
        icon.glow:SetColorTexture(1, 0.85, 0, 0)
        icon.glow:SetBlendMode("ADD")
        icon.border = {}
        icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.top:SetPoint("TOPLEFT", -1, 1)
        icon.border.top:SetPoint("TOPRIGHT", 1, 1)
        icon.border.top:SetHeight(1)
        icon.border.top:SetColorTexture(0, 0, 0, 0.65)
        icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
        icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
        icon.border.bottom:SetHeight(1)
        icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
        icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.left:SetPoint("TOPLEFT", -1, 1)
        icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
        icon.border.left:SetWidth(1)
        icon.border.left:SetColorTexture(0, 0, 0, 0.65)
        icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.right:SetPoint("TOPRIGHT", 1, 1)
        icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
        icon.border.right:SetWidth(1)
        icon.border.right:SetColorTexture(0, 0, 0, 0.65)
        icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
        icon.durationText:SetJustifyH("CENTER")
        icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
        icon.durationText:SetTextColor(1, 1, 1, 0.95)
        icon.durationText:Hide()
        icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
        icon.countText:SetJustifyH("RIGHT")
        icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
        icon.countText:SetTextColor(1, 1, 1, 1)
        icon.countText:Hide()
        icon:Hide()
        icon.spellId = spell.spellId
        icon.label = spell.label
        icon.kind = "utility"
        table.insert(icons, icon)
    end
end

local utilityIcons = {}
local utilityContext = nil

-- Move-mode container for the Class Utility row (declared above the render
-- loop). The row's icons anchor inside this frame (so one drag overlay moves
-- the whole group) and the frame's own position is the row's dragged offset,
-- saved in positions.classUtilityHud and applied on top of the normal anchor.
local utilityGroupOverlay = nil

EnsureUtilityGroupFrame = function()
    if utilityGroupFrame then return utilityGroupFrame end
    local f = CreateFrame("Frame", "SuperSwingTimerClassUtilityGroup", UIParent)
    ---@cast f SSTUtilityGroupFrame
    f:SetSize(1, 1)
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(false)
    utilityGroupFrame = f
    return f
end

local function EnsureUtilityGroupOverlay()
    local group = EnsureUtilityGroupFrame()
    if utilityGroupOverlay then return utilityGroupOverlay end
    local overlay = CreateFrame("Frame", nil, group)
    overlay:SetAllPoints(group)
    overlay:EnableMouse(false)
    local bg = overlay:CreateTexture(nil, "OVERLAY", nil, 5)
    bg:SetAllPoints(overlay)
    bg:SetColorTexture(0.03, 0.55, 0.72, 0.25)
    local border = overlay:CreateTexture(nil, "OVERLAY")
    border:SetColorTexture(0.03, 0.85, 1.0, 0.90)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:SetDrawLayer("OVERLAY", -1)
    local text = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    text:SetText("CLASS UTILITY")
    if text.SetTextColor then text:SetTextColor(1, 1, 1, 0.95) end
    overlay.text = text
    overlay:Hide()
    utilityGroupOverlay = overlay
    return overlay
end

SyncUtilityGroupMoveState = function()
    local want = ns.isMoveModeActive == true and (ns.IsHudGroupLocked("classUtility") ~= true)
    local group = utilityGroupFrame
    if not group then
        -- The group frame is built lazily by the icon renders; build it here
        -- so a move-mode entry before the first render still gets a handle.
        -- CreateFrame is protected during combat lockdown, so never create
        -- the frame there: the next unlock (or PLAYER_REGEN_ENABLED) retries.
        if not want then return end
        ---@type (fun():boolean)?
        local inLockdown = rawget(_G, "InCombatLockdown")
        if type(inLockdown) == "function" and inLockdown() then return end
        group = EnsureUtilityGroupFrame()
    end
    if group._sstMoveWant == want then
        if want then
            -- No state transition, but the placeholder must still follow live
            -- drag offsets, so apply its position on every call.
            local anchorX = -280 + (group.offsetX or 0)
            local anchorY = -50 + (group.offsetY or 0)
            group:ClearAllPoints()
            group:SetPoint("CENTER", UIParent, "CENTER", anchorX, anchorY)
        end
        return
    end
    group._sstMoveWant = want
    if want then
        -- The placeholder must carry its own size, saved position, and drag
        -- handlers even when no utility icons render (disabled row / no auras).
        local wireDrag = WireUtilityGroupDrag --[[@as fun()]]
        wireDrag()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local iconSize = ns.SafeNumber(db and db.utilityIconSize) or 25
        if iconSize <= 0 then iconSize = 25 end
        if not group.isMoving then
            group.offsetX, group.offsetY = ns.GetHudGroupOffset("classUtility")
        end
        local groupW = math.max(group._lastW or 0, iconSize)
        local groupH = math.max(group._lastH or 0, iconSize)
        group:SetSize(groupW, groupH)
        local anchorX = -280 + (group.offsetX or 0)
        local anchorY = -50 + (group.offsetY or 0)
        group:ClearAllPoints()
        group:SetPoint("CENTER", UIParent, "CENTER", anchorX, anchorY)
        group._sstPlaceholder = true
        if group.Show then group:Show() end
        local overlay = EnsureUtilityGroupOverlay()
        if overlay and overlay.Show then overlay:Show() end
        if group.EnableMouse then group:EnableMouse(true) end
    else
        if utilityGroupOverlay and utilityGroupOverlay.Hide then utilityGroupOverlay:Hide() end
        if group.EnableMouse then group:EnableMouse(false) end
        if group._sstPlaceholder then
            group._sstPlaceholder = false
            if group.Hide then group:Hide() end
        end
    end
end

-- Move-mode entry/exit (SuperSwingTimer_UI.lua) drives the class-utility
-- handle through this export: the only other callers are utility icon
-- renders, which do not run when the generic cast bar is hidden.
ns.SyncUtilityGroupMoveState = SyncUtilityGroupMoveState

--- Current class-utility drag handle, or nil when never built.
---@return table?
function ns.GetUtilityGroupOverlay()
    return utilityGroupOverlay
end

-- Manual cursor-tracking drag (no StartMoving: combat-safe and consistent
-- with the swing bars). The saved value is an offset from the row's normal
-- anchor, so anchor changes (bar width, buff rows) keep carrying the group.
WireUtilityGroupDrag = function()
    local group = EnsureUtilityGroupFrame()
    if group._sstDragWired then return end
    group._sstDragWired = true

    ---@param self SSTUtilityGroupFrame
    local function StopDrag(self)
        if not self.isMoving then return end
        self.isMoving = false
        self.dragData = nil
        self:SetScript("OnUpdate", nil)
        if ns.SaveHudGroupOffset then
            ns.SaveHudGroupOffset("classUtility", self.offsetX or 0, self.offsetY or 0)
        end
        if ns.RefreshForeverUtilityAnchor then ns.RefreshForeverUtilityAnchor() end
        if ns.UpdateHunterTrapIcons then ns.UpdateHunterTrapIcons(true) end
    end

    ---@param self SSTUtilityGroupFrame
    local function OnUtilityGroupDragUpdate(self)
        if not self.isMoving or not self.dragData then
            StopDrag(self)
            return
        end
        if type(GetCursorPosition) ~= "function" then return end
        ---@type (fun(button?: string):boolean)?
        local isDown = rawget(_G, "IsMouseButtonDown")
        if isDown and not isDown("LeftButton") then
            StopDrag(self)
            return
        end
        local cx, cy = GetCursorPosition()
        local scale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        cx, cy = cx / scale, cy / scale
        local dx = cx - self.dragData.cursorX
        local dy = cy - self.dragData.cursorY
        self.offsetX = (self.offsetX or 0) + dx
        self.offsetY = (self.offsetY or 0) + dy
        self.dragData.cursorX = cx
        self.dragData.cursorY = cy
        if ns.SaveHudGroupOffset then
            ns.SaveHudGroupOffset("classUtility", self.offsetX or 0, self.offsetY or 0)
        end
        if ns.SyncUtilityGroupMoveState then ns.SyncUtilityGroupMoveState() end
        if ns.RefreshForeverUtilityAnchor then ns.RefreshForeverUtilityAnchor() end
        if ns.UpdateHunterTrapIcons then ns.UpdateHunterTrapIcons(true) end
        if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(0, true) end
    end

    group:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" then return end
        if ns.isMoveModeActive ~= true or ns.IsHudGroupLocked("classUtility") == true then return end
        if type(GetCursorPosition) ~= "function" or not UIParent then return end
        local cx, cy = GetCursorPosition()
        local scale = (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        -- Seed the accumulator from the saved offset once, at grab time;
        -- renders must not reload it while the drag is live.
        if ns.GetHudGroupOffset then
            self.offsetX, self.offsetY = ns.GetHudGroupOffset("classUtility")
        end
        self.isMoving = true
        self.dragData = { cursorX = cx / scale, cursorY = cy / scale }
        self:SetScript("OnUpdate", OnUtilityGroupDragUpdate)
    end)
    group:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" then StopDrag(self) end
    end)
end

local function SetupUtilityIcons()
    -- All clients build the Classic scan context. On WoW Forever the
    -- hand-over in SuperSwingTimer_Forever.lua keeps the two surfaces
    -- complementary: WrapLegacyIconUpdaters stands this scan down while
    -- aura data is secret (the native utility container paints then),
    -- and the native row hides while auras are readable (this scan
    -- paints then). Gating either side off permanently would leave
    -- Forever with no utility row in one of the two contexts.
    if type(ns.playerClass) ~= "string" or type(ns.CLASS_UTILITY_SPELLS) ~= "table" then
        return
    end
    local spells = ns.CLASS_UTILITY_SPELLS[ns.playerClass]
    if type(spells) ~= "table" then
        return
    end
    if #spells == 0 then
        return
    end
    utilityContext = {
        createIcons = function()
            CreateUtilityIcons(spells, utilityIcons, "utilityIconSize")
        end,
        icons = utilityIcons,
        spells = spells,
        getRemaining = GetUtilitySpellRemaining,
        toggleKey = "showUtilityIcons",
        sizeKey = "utilityIconSize",
        interval = 0.15,
        gap = 3,
        timer = 0,
        rowsAbove = 0,
        placement = "left",
        countsTowardActive = false,
        extraSeparation = function()
            return ns.GetTrapUtilityExtraWidth and ns.GetTrapUtilityExtraWidth() or 0
        end,
        debuffBars = {},
        debuffCount = 0,
        getReferenceBar = function()
            if ns.playerClass == "HUNTER" then
                if ns.mhBar and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) > 0 then
                    return ns.mhBar
                end
                if ns.rangedBar then
                    return ns.rangedBar
                end
            end
            -- Casters have no swing/power bar: anchor to the Cooldown HUD
            -- frame so their utility row still paints (above the HUD).
            return ns.mhBar or ns.playerPowerBar or ns.cooldownHudFrame
        end,
    }
    function ns.HideUtilityIconsForForever()
        if utilityGroupFrame and utilityGroupFrame.Hide then
            utilityGroupFrame:Hide()
        end
        if not ns._foreverUtilityHidden then
            ns._foreverUtilityHidden = true
            for i = 1, #utilityIcons do
                HideTrackedBuffIcon(utilityIcons[i])
            end
        end
        ns.activeUtilityIconCount = 0
        if ns.RefreshUpdateLoop then ns.RefreshUpdateLoop() end
    end

    ---@param elapsed number?
    ---@param force boolean?
    local function UpdateUtilityIcons(elapsed, force)
        if utilityContext then
            RenderTrackedBuffIcons(utilityContext, elapsed, force)
        end
    end
    ns.UpdateUtilityIcons = UpdateUtilityIcons
    ns.RegisterNamedOnUpdateHook("utility", function(elapsed)
        if ns.UpdateUtilityIcons then ns.UpdateUtilityIcons(elapsed) end
        if ns.UpdateProcAlerts then ns.UpdateProcAlerts() end
        if ns.UpdateGenericCastBar then ns.UpdateGenericCastBar() end
        if ns.UpdateDKRunes then ns.UpdateDKRunes() end
    end)
end

-- ============================================================
-- Weapon enchant presence icons (Rogue poisons / Shaman imbues)
-- ============================================================
-- Weapon enchants are not auras, so neither icon row can show them.
-- Weapon enchants are not auras, so neither icon row can show them.
-- Classic uses the legacy no-arg GetWeaponEnchantInfo global (4 returns
-- per inventory slot: MH at 1, OH at 5, Anniversary BuffFrame select).
-- Forever exposes C_Item.GetWeaponEnchantInfo(Enum.WeaponSlot) returning
-- a list of WeaponEnchantInfo tables (hasEnchant/enchantID/...).
-- Presence only: a red "!" means a weapon is equipped with no enchant;
-- a secret or unreadable read hides the slot instead of guessing.
local enchantIcons = {}
local nextEnchantRefreshAt = 0

---@param slot number
---@return boolean?, number?
local function ReadWeaponEnchant(slot)
    if ns.isForever then
        ---@type table?
        local cItem = rawget(_G, "C_Item")
        ---@type (fun(enumSlot: number):table)?
        local fn = type(cItem) == "table" and cItem.GetWeaponEnchantInfo or nil
        if type(fn) ~= "function" then return nil end
        local enumSlot = (slot == 17) and 1 or 0
        ---@type table?
        local enumTable = rawget(_G, "Enum")
        ---@type table?
        local weaponSlotEnum = type(enumTable) == "table" and enumTable.WeaponSlot or nil
        if type(weaponSlotEnum) == "table" then
            local mapped = ns.SafeNumber((slot == 17) and weaponSlotEnum.OffHand or weaponSlotEnum.MainHand, enumSlot)
            if mapped ~= nil then enumSlot = mapped end
        end
        local ok, info = pcall(fn, enumSlot)
        if not ok or type(info) ~= "table" then return nil end
        ---@cast info table<SSTLuaValue, { hasEnchant: boolean?, enchantID: number? }>
        local sawPlainFalse = false
        for _, entry in pairs(info) do
            if type(entry) == "table" then
                ---@type boolean?
                local hasEnchant = entry.hasEnchant
                if not (ns.IsSecretValue and ns.IsSecretValue(hasEnchant)) then
                    if hasEnchant == true then
                        return true, ns.SafeNumber(entry.enchantID)
                    elseif hasEnchant == false then
                        sawPlainFalse = true
                    end
                end
            end
        end
        if sawPlainFalse then return false end
        return nil
    end
    ---@type (fun():boolean, number, number, number, boolean, number, number, number, boolean, number, number, number)?
    local fn = rawget(_G, "GetWeaponEnchantInfo")
    if type(fn) ~= "function" then return nil end
    local ok, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12 = pcall(fn)
    if not ok then return nil end
    local idx = (slot == 17) and 5 or 1
    local reads = { r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12 }
    local classified = ns.ClassifyEnchantRead(reads[idx])
    if classified == "unknown" then return nil end
    return classified == "enchanted", nil
end
ns.ReadWeaponEnchant = ReadWeaponEnchant

---@param slot number
---@return boolean
local function HasWeaponEquipped(slot)
    ---@type (fun(unit: string, invSlotId: number):string?)?
    local fn = rawget(_G, "GetInventoryItemLink")
    if type(fn) ~= "function" then return false end
    local ok, link = pcall(fn, "player", slot)
    return ok and link ~= nil
end

local function EnsureEnchantIcons()
    if enchantIcons.mh then return enchantIcons end
    if not ns.mhBar then return enchantIcons end
    for _, slotKey in ipairs({ "mh", "oh" }) do
        local icon = CreateFrame("Frame", nil, ns.mhBar)
        icon:SetSize(16, 16)
        icon:SetFrameStrata("DIALOG")
        icon:EnableMouse(false)
        icon.texture = icon:CreateTexture(nil, "ARTWORK")
        icon.texture:SetAllPoints()
        icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        icon.border = {}
        icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.top:SetPoint("TOPLEFT", -1, 1)
        icon.border.top:SetPoint("TOPRIGHT", 1, 1)
        icon.border.top:SetHeight(1)
        icon.border.top:SetColorTexture(0, 0, 0, 0.65)
        icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
        icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
        icon.border.bottom:SetHeight(1)
        icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
        icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.left:SetPoint("TOPLEFT", -1, 1)
        icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
        icon.border.left:SetWidth(1)
        icon.border.left:SetColorTexture(0, 0, 0, 0.65)
        icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
        icon.border.right:SetPoint("TOPRIGHT", 1, 1)
        icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
        icon.border.right:SetWidth(1)
        icon.border.right:SetColorTexture(0, 0, 0, 0.65)
        icon:Hide()
        enchantIcons[slotKey] = icon
    end
    return enchantIcons
end

-- Proven imbue/poison spell IDs (SwedgeTimer shipped lists + SST history):
-- Rogue Instant Poison production icon 8679; Shaman Windfury Weapon 8232
-- and Rockbiter Weapon 8017. Forever resolves the exact enchant texture
-- from enchantID; Classic has no enchant ID, so the first entry is the
-- presence icon.
local ENCHANT_SPELL_IDS = {
    ROGUE = { 8679 },
    SHAMAN = { 8232, 8017 },
}

---@param force boolean?
local function UpdateWeaponEnchantIcons(force)
    if ns.playerClass ~= "ROGUE" and ns.playerClass ~= "SHAMAN" then return end
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and db.showEnchantIcons == false then
        if enchantIcons.mh then enchantIcons.mh:Hide() end
        if enchantIcons.oh then enchantIcons.oh:Hide() end
        return
    end
    if not ns.mhBar then return end
    local now = GetCurrentTime()
    if force ~= true and now < nextEnchantRefreshAt then return end
    nextEnchantRefreshAt = now + 0.25
    EnsureEnchantIcons()
    local classToken = type(ns.playerClass) == "string" and ns.playerClass or nil
    local classConfig = classToken and type(ns.CLASS_CONFIG) == "table" and ns.CLASS_CONFIG[classToken] or nil
    local dualWield = classConfig and classConfig.dualWield == true
    local slots = dualWield and { { "mh", 16 }, { "oh", 17 } } or { { "mh", 16 } }
    local fallbackTex = nil
    local classEnchants = classToken and ENCHANT_SPELL_IDS[classToken] or nil
    local fallbackSpell = type(classEnchants) == "table" and classEnchants[1] or nil
    if fallbackSpell and GetSpellTexture then
        local ok, tex = pcall(GetSpellTexture, fallbackSpell)
        if ok then fallbackTex = tex end
    end
    for _, slotDef in ipairs(slots) do
        local slotKey, slotId = slotDef[1], slotDef[2]
        local icon = enchantIcons[slotKey]
        if icon then
            local xOff = slotKey == "mh" and -20 or -40
            icon:ClearAllPoints()
            icon:SetPoint("RIGHT", ns.mhBar, "LEFT", xOff - 16, 0)
            if not HasWeaponEquipped(slotId) then
                icon:Hide()
            else
                local hasEnchant, enchantID = ReadWeaponEnchant(slotId)
                if hasEnchant == nil then
                    icon:Hide()
                elseif hasEnchant then
                    local tex = fallbackTex
                    if enchantID and GetSpellTexture then
                        local ok, enchantTex = pcall(GetSpellTexture, enchantID)
                        if ok and enchantTex then tex = enchantTex end
                    end
                    if tex then icon.texture:SetTexture(tex) end
                    if icon.texture.SetVertexColor then icon.texture:SetVertexColor(1, 1, 1, 1) end
                    icon:Show()
                else
                    -- Missing enchant: the class poison/imbue icon tinted
                    -- red (icon, not text).
                    if fallbackTex then
                        icon.texture:SetTexture(fallbackTex)
                        if icon.texture.SetVertexColor then
                            icon.texture:SetVertexColor(1, 0.25, 0.2, 1)
                        end
                    else
                        icon.texture:SetColorTexture(0.55, 0.08, 0.05, 0.9)
                    end
                    icon:Show()
                end
            end
        end
    end
    if not dualWield and enchantIcons.oh then
        enchantIcons.oh:Hide()
    end
end
ns.UpdateWeaponEnchantIcons = UpdateWeaponEnchantIcons

-- ============================================================
-- Totem HUD (Shaman): 4 icon slots with cooldown sweeps
-- ============================================================
-- Every supported client (verified per branch in wow-ui-source
-- TotemDocumentation.lua): GetTotemInfo(slot) returns
-- (haveTotem, name, startTime, duration, icon, modRate, spellID), with `icon`
-- a fileID on classic clients. On WoW Forever the reads may be secret in
-- combat; GetTotemDuration(slot) then returns a DurationObject fed to the
-- Cooldown widget instead. Presence (name/icon readable) is the fail-closed
-- fallback on either client.
-- ============================================================
local totemIcons = {}
local nextTotemRefreshAt = 0
local totemDisabledHidden = false

---@param slot number
---@return string?, number?, number?, (string|number)?, table?
local function ReadTotemInfo(slot)
    ---@type string?, number?, number?, (string|number)?
    local name, startTime, duration, iconPath = nil, nil, nil, nil
    ---@type (fun(slot: number):boolean, string, number, number, number, number, number)?
    local getInfo = rawget(_G, "GetTotemInfo")
    if type(getInfo) == "function" then
        -- Verified on Classic Era/Anniversary (MCP wow_api_search): the global
        -- returns (haveTotem, name, startTime, duration, icon, modRate, spellID)
        -- on every supported client. On WoW Forever haveTotem can be
        -- secret-degraded; the duration-object path below owns that face.
        local ok, haveTotem, a, b, c, d = pcall(getInfo, slot)
        if ok and not (ns.IsSecretValue and ns.IsSecretValue(haveTotem)) and haveTotem == true then
            name, startTime, duration, iconPath = a, b, c, d
        end
    end
    ---@type table?
    local durObj = nil
    ---@type (fun(slot: number):table)?
    local getDur = rawget(_G, "GetTotemDuration")
    if type(getDur) == "function" then
        local ok, value = pcall(getDur, slot)
        if ok then durObj = value --[[@as table?]] end
    end
    if iconPath == nil and type(name) == "string" and GetSpellTexture then
        local ok, tex = pcall(GetSpellTexture, name)
        if ok then iconPath = tex end
    end
    return name, startTime, duration, iconPath, durObj
end

local function UpdateTotemIcons()
    -- Totem icons paint on every supported client now: GetTotemInfo is
    -- MCP-verified on Classic Era/Anniversary as well as WoW Forever, and the
    -- Forever duration-object path owns the secret-degraded reads there.
    if ns.playerClass ~= "SHAMAN" or not ns.mhBar then return end
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and db.showTotemIcons == false then
        if totemDisabledHidden then return end
        totemDisabledHidden = true
        for i = 1, 4 do
            if totemIcons[i] then totemIcons[i].frame:Hide() end
        end
        return
    end
    totemDisabledHidden = false
    local now = GetCurrentTime()
    if now < nextTotemRefreshAt then return end
    nextTotemRefreshAt = now + 0.25
    for slot = 1, 4 do
        local entry = totemIcons[slot]
        if not entry then
            local frame = CreateFrame("Frame", nil, ns.mhBar)
            frame:SetSize(22, 22)
            frame:EnableMouse(false)
            local texture = frame:CreateTexture(nil, "ARTWORK")
            texture:SetAllPoints()
            texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local cooldown = CreateFrame("Cooldown", nil, frame)
            cooldown:SetAllPoints()
            cooldown:SetHideCountdownNumbers(true)
            frame:Hide()
            totemIcons[slot] = { frame = frame, texture = texture, cooldown = cooldown }
            entry = totemIcons[slot]
        end
        if entry._lastRef ~= ns.mhBar then
            entry._lastRef = ns.mhBar
            entry.frame:ClearAllPoints()
            entry.frame:SetPoint("TOPRIGHT", ns.mhBar, "BOTTOMLEFT", -4, 4 - (slot - 1) * 26)
        end
        local name, startTime, duration, iconPath, durObj = ReadTotemInfo(slot)
        local durObjActive = false
        if durObj ~= nil and type(durObj.IsZero) == "function" then
            local okZero, isZero = pcall(durObj.IsZero, durObj)
            -- Boolean test on a secret IsZero result would error: treat
            -- unreadable as active (the totem slot is secret-gated anyway).
            if okZero and ns.IsSecretValue and ns.IsSecretValue(isZero) then
                durObjActive = true
            else
                durObjActive = okZero and isZero ~= true
            end
        elseif durObj ~= nil then
            durObjActive = true
        end
        if (type(name) ~= "string" or name == "") and not durObjActive then
            entry.frame:Hide()
        else
            if iconPath ~= nil then
                entry.texture:SetTexture(iconPath)
            end
            local startNum = ns.SafeNumber and ns.SafeNumber(startTime) or nil
            local durNum = ns.SafeNumber and ns.SafeNumber(duration) or nil
            if durObj ~= nil and entry.cooldown.SetCooldownFromDurationObject then
                if entry._lastDurObj ~= durObj or entry._durObjOk ~= true then
                    entry._lastDurObj = durObj
                    local ok = pcall(entry.cooldown.SetCooldownFromDurationObject, entry.cooldown, durObj, true)
                    entry._durObjOk = ok == true
                    if not ok and startNum and durNum and durNum > 0 then
                        entry.cooldown:SetCooldown(startNum, durNum)
                    end
                end
            elseif startNum and durNum and durNum > 0 and entry.cooldown.SetCooldown then
                entry.cooldown:SetCooldown(startNum, durNum)
            end
            if startNum and durNum and durNum > 0 then
                local remaining = (startNum + durNum) - now
                if entry.texture.SetVertexColor then
                    if remaining < 10 then
                        entry.texture:SetVertexColor(1, 0.35, 0.25, 1)
                    else
                        entry.texture:SetVertexColor(1, 1, 1, 1)
                    end
                end
            end
            entry.frame:Show()
        end
    end
end
ns.UpdateTotemIcons = UpdateTotemIcons

-- ============================================================
-- Move-mode dragging for centre-anchored frames (proc alerts, cast bar):
-- mouse/movable engage only while SST move mode is active and unlocked;
-- resting position persists as a CENTER-relative offset in the DB.
---@param frame Frame
---@param xKey string
---@param yKey string
---@param defaultX number
---@param defaultY number
local function ApplySavedCenterOffset(frame, xKey, yKey, defaultX, defaultY)
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local x = db and ns.SafeNumber(db[xKey]) or nil
    local y = db and ns.SafeNumber(db[yKey]) or nil
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", x or defaultX, y or defaultY)
end

---@param frame SSTMovableFrame|SSTStatusBar|Frame
---@param xKey string
---@param yKey string
local function MakeMovableInMoveMode(frame, xKey, yKey)
    if not frame or frame._sstMovableWired then return end
    frame._sstMovableWired = true
    if frame.SetMovable then frame:SetMovable(true) end
    if frame.RegisterForDrag then frame:RegisterForDrag("LeftButton") end
    frame:SetScript("OnDragStart", function(self)
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if ns.isMoveModeActive ~= true or (db and db.lockBars == true) then return end
        if self.StartMoving then self:StartMoving() end
    end)
    frame:SetScript("OnDragStop", function(self)
        if self.StopMovingOrSizing then self:StopMovingOrSizing() end
        local db = SuperSwingTimerDB
        if not db or not self.GetCenter or not UIParent.GetCenter then return end
        local cx, cy = self:GetCenter()
        local ux, uy = UIParent:GetCenter()
        cx, cy, ux, uy = ns.SafeNumber(cx), ns.SafeNumber(cy), ns.SafeNumber(ux), ns.SafeNumber(uy)
        if cx ~= nil and cy ~= nil and ux ~= nil and uy ~= nil then
            db[xKey] = math.floor(cx - ux + 0.5)
            db[yKey] = math.floor(cy - uy + 0.5)
        end
    end)
end

---@param frame SSTMovableFrame|SSTStatusBar|Frame
local function SyncMoveModeMouse(frame)
    if not frame or not frame.EnableMouse then return end
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local want = ns.isMoveModeActive == true and (not db or db.lockBars ~= true)
    if frame._sstMouseWant ~= want then
        frame._sstMouseWant = want
        frame:EnableMouse(want)
    end
end

local procAlertFrame = nil

ns.ApplyProcAlertScale = function()
    if procAlertFrame and procAlertFrame.SetScale then
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local s = db and ns.SafeNumber(db.procAlertScale) or nil
        procAlertFrame:SetScale((s ~= nil and s >= 0.5 and s <= 2.5) and s or 1)
    end
end


-- ============================================================
-- Generic player cast bar (opt-in) + Death Knight rune row
-- ============================================================
-- Cast bar: icon + fill only (no name text). UnitCastingInfo times are
-- milliseconds on every supported client (the client API documents
-- startTimeMs/endTimeMs); they may be secret in restricted contexts ->
-- SafeNumber gate hides the bar.
-- DK runes: GetRuneCooldown(1..6) probed per call; any client without a
-- readable rune API hides the row (fail-closed).
local genericCastBar = nil
local genericCastIcon = nil
local nextCastBarRefreshAt = 0
local dkRuneFrames = nil

---@return Frame
local function EnsureGenericCastBar()
    if genericCastBar then return genericCastBar end
    local bar = CreateStatusBar(nil, UIParent)
    bar:SetSize(180, 10)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetStatusBarColor(0.85, 0.75, 0.25, 1)
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    ApplySavedCenterOffset(bar, "genericCastBarX", "genericCastBarY", 0, -170)
    bar:EnableMouse(false)
    MakeMovableInMoveMode(bar, "genericCastBarX", "genericCastBarY")
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.55)
    genericCastIcon = bar:CreateTexture(nil, "ARTWORK")
    genericCastIcon:SetSize(16, 16)
    genericCastIcon:SetPoint("RIGHT", bar, "LEFT", -3, 0)
    genericCastIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    bar:Hide()
    genericCastBar = bar
    return bar
end

---@param force boolean?
local function UpdateGenericCastBar(force)
    if genericCastBar then SyncMoveModeMouse(genericCastBar) end
    local syncMove = SyncUtilityGroupMoveState --[[@as fun()]]
    syncMove()
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if not db or db.showGenericCastBar ~= true then
        if genericCastBar then genericCastBar:Hide() end
        return
    end
    if force ~= true and not ns.casting and not ns.channeling then
        return
    end
    local now = GetCurrentTime()
    if now < nextCastBarRefreshAt then return end
    nextCastBarRefreshAt = now + 0.05
    ---@type (fun(unit: string):string?, string?, number?, number?, number?, boolean?, string?, boolean?, number?, number?)?
    local castingFn = rawget(_G, "UnitCastingInfo")
    ---@type (fun(unit: string):string?, string?, number?, number?, number?, boolean?, boolean?, number?, boolean?, number?, number?)?
    local channelFn = rawget(_G, "UnitChannelInfo")
    local startTime, endTime, texture = nil, nil, nil
    if type(castingFn) == "function" then
        local ok, _, _, tex, startMs, endMs = pcall(castingFn, "player")
        if ok and startMs ~= nil then
            startTime, endTime, texture = startMs, endMs, tex
        end
    end
    if startTime == nil and type(channelFn) == "function" then
        local ok, _, _, tex, startMs, endMs = pcall(channelFn, "player")
        if ok and startMs ~= nil then
            startTime, endTime, texture = startMs, endMs, tex
        end
    end
    local startNum = ns.SafeNumber(startTime)
    local endNum = ns.SafeNumber(endTime)
    if startNum == nil or endNum == nil or endNum <= startNum then
        if genericCastBar then genericCastBar:Hide() end
        return
    end
    local fracCast = ns.NormalizeCastFraction(startNum, endNum, now)
    if fracCast == nil then
        if genericCastBar then genericCastBar:Hide() end
        return
    end
    local bar = EnsureGenericCastBar()
    ---@cast bar StatusBar
    if texture ~= nil and genericCastIcon then
        genericCastIcon:SetTexture(texture)
    end
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(fracCast)
    bar:Show()
end

ns.UpdateGenericCastBar = UpdateGenericCastBar

local DK_RUNE_COLORS = {
    { 0.85, 0.25, 0.2 }, { 0.85, 0.25, 0.2 },
    { 0.35, 0.65, 1.0 }, { 0.35, 0.65, 1.0 },
    { 0.3, 0.9, 0.55 }, { 0.3, 0.9, 0.55 },
}

local nextDKRuneRefreshAt = 0
local function UpdateDKRunes()
    if ns.playerClass ~= "DEATHKNIGHT" then return end
    local runeNow = GetCurrentTime()
    if runeNow < nextDKRuneRefreshAt then return end
    nextDKRuneRefreshAt = runeNow + 0.1
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    ---@type (fun(runeIndex: number):number, number, boolean)?
    local getRune = rawget(_G, "GetRuneCooldown")
    if type(getRune) ~= "function" or (db and db.showDKRunes == false) or not ns.mhBar then
        if dkRuneFrames then
            for i = 1, 6 do
                if dkRuneFrames[i] then dkRuneFrames[i]:Hide() end
            end
        end
        return
    end
    if not dkRuneFrames then
        dkRuneFrames = {}
        for i = 1, 6 do
            local frame = CreateFrame("Frame", nil, ns.mhBar)
            frame:SetSize(14, 6)
            frame:EnableMouse(false)
            frame.texture = frame:CreateTexture(nil, "BACKGROUND")
            frame.texture:SetAllPoints()
            local c = DK_RUNE_COLORS[i]
            frame.texture:SetColorTexture(c[1], c[2], c[3], 1)
            frame:Hide()
            dkRuneFrames[i] = frame
        end
    end
    local anyReadable = false
    for i = 1, 6 do
        local frame = dkRuneFrames[i]
        local ok, startTime, duration, ready = pcall(getRune, i)
        local startNum = ok and ns.SafeNumber(startTime) or nil
        local durNum = ok and ns.SafeNumber(duration) or nil
        frame:ClearAllPoints()
        frame:SetPoint("TOPLEFT", ns.mhBar, "BOTTOMLEFT", (i - 1) * 17, -22)
        if startNum ~= nil and durNum ~= nil then
            anyReadable = true
            local c = DK_RUNE_COLORS[i]
            -- `ready` may be a secret boolean on WoW Forever: comparing it
            -- errors in tainted code, so a secret read falls to the timed
            -- fraction below (start/duration are SafeNumber'd plain).
            local readySecret = ready ~= nil and ns.IsSecretValue ~= nil and ns.IsSecretValue(ready) == true
            if (ready == true and not readySecret) or durNum <= 0 then
                frame.texture:SetColorTexture(c[1], c[2], c[3], 1)
            else
                local frac = 0
                local now = GetCurrentTime()
                if durNum > 0 and startNum > 0 then
                    frac = math.max(math.min((now - startNum) / durNum, 1), 0)
                end
                frame.texture:SetColorTexture(c[1] * 0.35, c[2] * 0.35, c[3] * 0.35, 0.4 + 0.6 * frac)
            end
            frame:Show()
        else
            frame:Hide()
        end
    end
    if not anyReadable then
        for i = 1, 6 do
            dkRuneFrames[i]:Hide()
        end
    end
end

ns.UpdateDKRunes = UpdateDKRunes

-- ============================================================
-- Centre proc-alert group (icon-based, mirrors SwedgeTimer alert_group)
-- ============================================================
-- Transient row: one large pulsing spell ICON (44px) + small label.
-- Persistent row: smaller icon (26px) + status text (NO POISON: MH,
-- pet HP%, ...). Producers return { spellId, spellName, label, text }
-- and fail closed on secret/unreadable reads. Spell IDs are only ones
-- already shipped in SST/SwedgeTimer lists (see inline notes); the
-- Paladin Art of War producer matches by aura NAME only because no
-- cross-client ID is proven in either addon's lists.
-- Icon-only alerts (operator rule: no centre-screen text, ever). Producers
-- return { spellId, spellName, tint } and paint is icon + tinted glow only.

---@type SSTBuffIcon?
local procAlertTransientIcon = nil
---@type SSTBuffIcon?
local procAlertPersistentIcon = nil
local nextProcAlertRefreshAt = 0
local riposteAlertUntil = 0

local PROC_TINT_GOLD = { 1.0, 0.85, 0.25, 0.9 }
local PROC_TINT_RED = { 1.0, 0.3, 0.2, 0.95 }
local PROC_TINT_AMBER = { 1.0, 0.65, 0.2, 0.9 }
---@type { spellId: integer?, spellName: string?, tint: number[] }
local procTransientResult = { spellId = nil, spellName = nil, tint = PROC_TINT_GOLD }
---@type { spellId: integer?, spellName: string?, tint: number[] }
local procPersistentResult = { spellId = nil, spellName = nil, tint = PROC_TINT_RED }

---@param spellId integer?
---@param spellName string?
---@param tint number[]
---@return { spellId: integer?, spellName: string?, tint: number[] }
local function MakeTransientAlert(spellId, spellName, tint)
    procTransientResult.spellId = spellId
    procTransientResult.spellName = spellName
    procTransientResult.tint = tint
    return procTransientResult
end

---@param spellId integer?
---@param spellName string?
---@param tint number[]
---@return { spellId: integer?, spellName: string?, tint: number[] }
local function MakePersistentAlert(spellId, spellName, tint)
    procPersistentResult.spellId = spellId
    procPersistentResult.spellName = spellName
    procPersistentResult.tint = tint
    return procPersistentResult
end

---@param spellId number?
---@param spellName string?
---@return boolean
local function HasPlayerBuff(spellId, spellName)
    local iter = ns.IteratePlayerAuras(false)
    if iter then
        for _, aura in iter do
            if (spellId ~= nil and aura.spellId == spellId)
                or (spellName ~= nil and aura.name == spellName) then
                return true
            end
        end
        return false
    end
    if IsPlayerAuraDataSecret() then
        return false
    end
    for index = 1, 40 do
        local auraName, _, _, auraSpellId = GetHelpfulAuraData("player", index)
        if not auraName then break end
        if (spellId ~= nil and auraSpellId == spellId)
            or (spellName ~= nil and auraName == spellName) then
            return true
        end
    end
    return false
end

local function GetProcAlertTransient()
    local class = ns.playerClass
    local now = GetCurrentTime()
    local reactiveList = ns.REACTIVE_PROC_SPELLS and class and ns.REACTIVE_PROC_SPELLS[class] or nil
    if class == "WARRIOR" then
        local procUntil = ns.SafeNumber and ns.SafeNumber(ns.warriorOverpowerProcUntil) or nil
        if procUntil and now < procUntil then
            return MakeTransientAlert(7384, nil, PROC_TINT_GOLD)
        end
        if reactiveList and ns.IsReactiveProcActive then
            for i = 1, #reactiveList do
                local active, activeId = ns.IsReactiveProcActive(reactiveList[i])
                if active then
                    return MakeTransientAlert(activeId or reactiveList[i].spellId, nil, PROC_TINT_GOLD)
                end
            end
        end
    elseif class == "ROGUE" then
        local riposteActive, riposteId = false, nil
        if reactiveList and reactiveList[1] and ns.IsReactiveProcActive then
            riposteActive, riposteId = ns.IsReactiveProcActive(reactiveList[1])
        end
        if riposteActive or HasPlayerBuff(14251, "Riposte") then
            riposteAlertUntil = now + 3.0
        end
        if riposteAlertUntil > now then
            return MakeTransientAlert(riposteId or 14251, nil, PROC_TINT_GOLD)
        end
    elseif class == "HUNTER" then
        if reactiveList and ns.IsReactiveProcActive then
            for i = 1, #reactiveList do
                local active, activeId = ns.IsReactiveProcActive(reactiveList[i])
                if active then
                    return MakeTransientAlert(activeId or reactiveList[i].spellId, nil, PROC_TINT_GOLD)
                end
            end
        end
        if HasPlayerBuff(19306, "Counterattack") then
            return MakeTransientAlert(19306, nil, PROC_TINT_GOLD)
        end
        if HasPlayerBuff(1495, "Mongoose Bite") then
            return MakeTransientAlert(1495, nil, PROC_TINT_GOLD)
        end
        if HasPlayerBuff(nil, "Lock and Load") then
            return MakeTransientAlert(nil, "Lock and Load", PROC_TINT_GOLD)
        end
    elseif class == "PALADIN" then
        if HasPlayerBuff(nil, "Art of War") then
            return MakeTransientAlert(879, nil, PROC_TINT_GOLD)
        end
    end
    return nil
end

local function GetProcAlertPersistent()
    local class = ns.playerClass
    if class == "ROGUE" or class == "SHAMAN" then
        local dualWield = class == "ROGUE"
            or (type(ns.CLASS_CONFIG) == "table" and type(ns.CLASS_CONFIG.SHAMAN) == "table"
                and ns.CLASS_CONFIG.SHAMAN.dualWield == true)
        local slots = dualWield and { 16, 17 } or { 16 }
        local mhMissing, ohMissing = false, false
        for _, slotId in ipairs(slots) do
            if HasWeaponEquipped(slotId) and ReadWeaponEnchant(slotId) == false then
                if slotId == 16 then mhMissing = true else ohMissing = true end
            end
        end
        if mhMissing or ohMissing then
            return MakePersistentAlert(class == "ROGUE" and 8679 or 6694, nil, PROC_TINT_RED)
        end
    elseif class == "HUNTER" then
        -- UnitExists/UnitIsDead booleans may be secret on WoW Forever:
        -- boolean-testing one errors in tainted code, so a secret read
        -- skips the pet block entirely (fail-closed, no guessed alert).
        local petExistsRaw = type(UnitExists) == "function" and UnitExists("pet") or nil
        local petReadSecret = petExistsRaw ~= nil and ns.IsSecretValue ~= nil and ns.IsSecretValue(petExistsRaw) == true
        if not petReadSecret then
            if petExistsRaw == true then
                local petDeadRaw = type(UnitIsDead) == "function" and UnitIsDead("pet") or nil
                local petDeadSecret = petDeadRaw ~= nil and ns.IsSecretValue ~= nil and
                    ns.IsSecretValue(petDeadRaw) == true
                if petDeadRaw == true and not petDeadSecret then
                    return MakePersistentAlert(982, nil, PROC_TINT_RED)
                end
                local hp = ns.SafeNumber and type(UnitHealth) == "function" and ns.SafeNumber(UnitHealth("pet")) or nil
                local hpMax = ns.SafeNumber and type(UnitHealthMax) == "function" and ns.SafeNumber(UnitHealthMax("pet")) or
                    nil
                if hp and hpMax and hpMax > 0 and (hp / hpMax) < 0.30 then
                    return MakePersistentAlert(3662, nil, PROC_TINT_AMBER)
                end
            elseif type(UnitExists) == "function" then
                return MakePersistentAlert(883, nil, PROC_TINT_AMBER)
            end
        end
        -- Viper prompt: low mana in combat without Aspect of the Viper up.
        -- Icon resolved by spell NAME (no hardcoded Viper ID).
        if ns.playerInCombat == true and not HasPlayerBuff(nil, "Aspect of the Viper") then
            local mana = nil
            local manaMax = nil
            if type(UnitPower) == "function" then
                local ok, value = pcall(UnitPower, "player", 0)
                if ok then mana = ns.SafeNumber(value) end
            end
            if type(UnitPowerMax) == "function" then
                local ok, value = pcall(UnitPowerMax, "player", 0)
                if ok then manaMax = ns.SafeNumber(value) end
            end
            if mana ~= nil and manaMax ~= nil and manaMax > 0 and (mana / manaMax) < 0.3 then
                return MakePersistentAlert(nil, "Aspect of the Viper", PROC_TINT_AMBER)
            end
        end
    end
    return nil
end

---@param iconFrame SSTBuffIcon?
---@param spellId number?
---@param spellName string?
local function SetAlertIconTexture(iconFrame, spellId, spellName)
    if not iconFrame or not iconFrame.texture then return end
    local tex = nil
    if GetSpellTexture then
        if spellId ~= nil then
            local ok, value = pcall(GetSpellTexture, spellId)
            if ok then tex = value end
        end
        if not tex and spellName ~= nil then
            local ok, value = pcall(GetSpellTexture, spellName)
            if ok then tex = value end
        end
    end
    if tex then
        iconFrame.texture:SetTexture(tex)
        if iconFrame.texture.SetVertexColor then iconFrame.texture:SetVertexColor(1, 1, 1, 1) end
    end
end

---@param size number
---@return SSTBuffIcon
local function CreateAlertIcon(size)
    local icon = CreateFrame("Frame", nil, procAlertFrame)
    ---@cast icon SSTBuffIcon
    icon:SetSize(size, size)
    icon:EnableMouse(false)
    icon.texture = icon:CreateTexture(nil, "ARTWORK")
    icon.texture:SetAllPoints()
    icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon.glowEdges = {}
    icon.glowEdges.top = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    icon.glowEdges.top:SetPoint("TOPLEFT", -1, 1)
    icon.glowEdges.top:SetPoint("TOPRIGHT", 1, 1)
    icon.glowEdges.top:SetHeight(1)
    icon.glowEdges.top:SetBlendMode("ADD")
    icon.glowEdges.bottom = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    icon.glowEdges.bottom:SetPoint("BOTTOMLEFT", -1, -1)
    icon.glowEdges.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
    icon.glowEdges.bottom:SetHeight(1)
    icon.glowEdges.bottom:SetBlendMode("ADD")
    icon.glowEdges.left = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    icon.glowEdges.left:SetPoint("TOPLEFT", -1, 1)
    icon.glowEdges.left:SetPoint("BOTTOMLEFT", -1, -1)
    icon.glowEdges.left:SetWidth(1)
    icon.glowEdges.left:SetBlendMode("ADD")
    icon.glowEdges.right = icon:CreateTexture(nil, "OVERLAY", nil, 7)
    icon.glowEdges.right:SetPoint("TOPRIGHT", 1, 1)
    icon.glowEdges.right:SetPoint("BOTTOMRIGHT", 1, -1)
    icon.glowEdges.right:SetWidth(1)
    icon.glowEdges.right:SetBlendMode("ADD")
    icon:Hide()
    return icon
end

---@param icon SSTBuffIcon?
---@param r number
---@param g number
---@param b number
---@param a number
local function SetAlertGlow(icon, r, g, b, a)
    if not icon or not icon.glowEdges then return end
    -- glowEdges is keyed by edge name (top/bottom/left/right), so pairs is
    -- required here: ipairs would stop at the missing [1] and paint nothing.
    for _, edge in pairs(icon.glowEdges) do
        edge:SetColorTexture(r, g, b, a)
    end
end

local function EnsureProcAlertFrame()
    if procAlertFrame then return procAlertFrame end
    procAlertFrame = CreateFrame("Frame", nil, UIParent)
    procAlertFrame:SetSize(320, 110)
    ApplySavedCenterOffset(procAlertFrame, "procAlertX", "procAlertY", 0, 150)
    procAlertFrame:EnableMouse(false)
    MakeMovableInMoveMode(procAlertFrame, "procAlertX", "procAlertY")
    if ns.ApplyProcAlertScale then ns.ApplyProcAlertScale() end
    procAlertPersistentIcon = CreateAlertIcon(26)
    procAlertPersistentIcon:SetPoint("TOP", procAlertFrame, "TOP", 0, 0)
    procAlertTransientIcon = CreateAlertIcon(44)
    procAlertTransientIcon:SetPoint("TOP", procAlertFrame, "TOP", 0, -38)
    procAlertFrame:Hide()
    return procAlertFrame
end

local function UpdateProcAlerts()
    if procAlertFrame then SyncMoveModeMouse(procAlertFrame) end
    SyncUtilityGroupMoveState()
    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and db.showProcAlerts == false then
        if procAlertFrame then procAlertFrame:Hide() end
        return
    end
    local now = GetCurrentTime()
    if now < nextProcAlertRefreshAt then return end
    nextProcAlertRefreshAt = now + 0.1
    local transient = GetProcAlertTransient()
    local persistent = GetProcAlertPersistent()
    if not transient and not persistent then
        if procAlertFrame then procAlertFrame:Hide() end
        return
    end
    local frame = EnsureProcAlertFrame()
    frame:Show()
    local tIcon = procAlertTransientIcon
    if transient and tIcon then
        SetAlertIconTexture(tIcon, transient.spellId, transient.spellName)
        local pulse = 0.75 + 0.25 * math.sin(now * 10)
        tIcon:SetScale(1 + 0.12 * math.sin(now * 10))
        tIcon:Show()
        local tint = transient.tint or { 1.0, 0.85, 0.25, 0.9 }
        SetAlertGlow(tIcon, tint[1], tint[2], tint[3], (tint[4] or 0.9) * pulse)
    elseif tIcon then
        tIcon:Hide()
    end
    local pIcon = procAlertPersistentIcon
    if persistent and pIcon then
        SetAlertIconTexture(pIcon, persistent.spellId, persistent.spellName)
        pIcon:SetScale(1)
        pIcon:Show()
        local tint = persistent.tint or { 1.0, 0.45, 0.15, 0.8 }
        SetAlertGlow(pIcon, tint[1], tint[2], tint[3], tint[4] or 0.8)
    elseif pIcon then
        pIcon:Hide()
    end
end
ns.UpdateProcAlerts = UpdateProcAlerts

local function SetupWarrior()
    ---@type (fun(spell: number|string):boolean)?
    local IsCurrentSpell = rawget(_G, "IsCurrentSpell")
    if not IsCurrentSpell then
        if C_Spell and C_Spell.IsCurrentSpell then
            IsCurrentSpell = C_Spell.IsCurrentSpell
        end
    end

    -- Resolved once at Setup scope: spell names are static after load and
    -- FindCurrentQueuedSpell() runs twice per frame from the core render hook
    -- (4 GetSpellInfo calls/frame otherwise). Same pattern the Hunter uses for
    -- its Raptor Strike name.
    local WARRIOR_HEROIC_STRIKE_NAME = ns.GetSpellInfo and ns.GetSpellInfo(78) or nil
    local WARRIOR_CLEAVE_NAME = ns.GetSpellInfo and ns.GetSpellInfo(845) or nil
    local nextWarriorQueuePollAt = 0
    local WARRIOR_QUEUE_POLL_INTERVAL = 0.05

    ---@param spellSet table<number|string, boolean>?
    ---@return number|string?
    local function FindCurrentQueuedSpell(spellSet)
        if not IsCurrentSpell or not spellSet then
            return nil
        end

        -- Priority 1: Check by name (most reliable for Heroic Strike/Cleave in TBC)
        -- We use rank 1 IDs to get the localized names
        local heroicName = WARRIOR_HEROIC_STRIKE_NAME
        local cleaveName = WARRIOR_CLEAVE_NAME

        if heroicName and spellSet == ns.WARRIOR_HEROIC_STRIKE_SPELLS and IsCurrentSpell(heroicName) then
            return heroicName
        end
        if cleaveName and spellSet == ns.WARRIOR_CLEAVE_SPELLS and IsCurrentSpell(cleaveName) then
            return cleaveName
        end

        -- Priority 2: Fallback to ID iteration if needed (for other abilities)
        for key in pairs(spellSet) do
            if type(key) == "number" and IsCurrentSpell(key) then
                return key
            end
        end

        return nil
    end

    local function RestoreMainHandColor()
        if not ns.mhBar then
            return
        end

        local c = ns.mhBarBaseColor or (ns.GetBarColor and ns.GetBarColor("mh"))
        if c then
            ns.mhBar:SetStatusBarColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
        else
            ns.mhBar:SetStatusBarColor(0, 0, 0, 1)
        end
    end

    ---@param force boolean?
    local function UpdateWarriorQueueTint(force)
        if ns.playerClass ~= "WARRIOR" or not ns.mhBar then
            return
        end

        -- Throttled to 20Hz (same cadence as the Hunter queue tint): this runs
        -- from the core render hook every frame and each pass costs two
        -- IsCurrentSpell probes plus a status-bar colour write.
        if not force then
            local now = GetCurrentTime()
            if now < nextWarriorQueuePollAt then
                return
            end
            nextWarriorQueuePollAt = now + WARRIOR_QUEUE_POLL_INTERVAL
        else
            nextWarriorQueuePollAt = 0
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        local queuedSpellId = FindCurrentQueuedSpell(ns.WARRIOR_HEROIC_STRIKE_SPELLS)
        if queuedSpellId then
            ns.warriorQueuedMeleeSpell = queuedSpellId
            local tintToken = "ws" .. tostring(queuedSpellId) .. ":" .. tostring(alpha)
            if ns.mhBar._sstQueueTintToken ~= tintToken then
                ns.mhBar._sstQueueTintToken = tintToken
                ns.mhBar:SetStatusBarColor(
                    WARRIOR_HEROIC_STRIKE_TINT.r, WARRIOR_HEROIC_STRIKE_TINT.g, WARRIOR_HEROIC_STRIKE_TINT.b, alpha
                )
            end
            return
        end

        queuedSpellId = FindCurrentQueuedSpell(ns.WARRIOR_CLEAVE_SPELLS)
        if queuedSpellId then
            ns.warriorQueuedMeleeSpell = queuedSpellId
            local tintToken = "wc" .. tostring(queuedSpellId) .. ":" .. tostring(alpha)
            if ns.mhBar._sstQueueTintToken ~= tintToken then
                ns.mhBar._sstQueueTintToken = tintToken
                ns.mhBar:SetStatusBarColor(WARRIOR_CLEAVE_TINT.r, WARRIOR_CLEAVE_TINT.g, WARRIOR_CLEAVE_TINT.b, alpha)
            end
            return
        end

        if ns.warriorQueuedMeleeSpell then
            ns.warriorQueuedMeleeSpell = nil
            ns.mhBar._sstQueueTintToken = nil
            RestoreMainHandColor()
        end
    end

    ns.UpdateWarriorQueueTint = UpdateWarriorQueueTint

    ---@param spellValue SSTLuaValue?
    local function ApplyWarriorQueueTint(spellValue)
        if not ns.mhBar then
            return
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        if spellValue ~= nil and ns.WARRIOR_HEROIC_STRIKE_SPELLS and ns.WARRIOR_HEROIC_STRIKE_SPELLS[spellValue] then
            ns.warriorQueuedMeleeSpell = spellValue
            ns.mhBar:SetStatusBarColor(
                WARRIOR_HEROIC_STRIKE_TINT.r, WARRIOR_HEROIC_STRIKE_TINT.g, WARRIOR_HEROIC_STRIKE_TINT.b, alpha
            ) -- Heroic Strike: yellow
        elseif spellValue ~= nil and ns.WARRIOR_CLEAVE_SPELLS and ns.WARRIOR_CLEAVE_SPELLS[spellValue] then
            ns.warriorQueuedMeleeSpell = spellValue
            ns.mhBar:SetStatusBarColor(WARRIOR_CLEAVE_TINT.r, WARRIOR_CLEAVE_TINT.g, WARRIOR_CLEAVE_TINT.b, alpha) -- Cleave: green
        else
            RestoreMainHandColor()
        end
    end

    ---@param spellValue SSTLuaValue?
    local function ApplyWarriorSlamTint(spellValue)
        if not ns.mhBar then
            return
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        if spellValue ~= nil and ns.PAUSE_SWING_SPELLS and ns.PAUSE_SWING_SPELLS[spellValue] then
            ns.mhBar:SetStatusBarColor(1.0, 1.0, 1.0, alpha) -- slam: white
        end
    end

    -- Queue indicator colors restore to the base MH tint on the next real swing.
    ---@param slot string
    function ns.OnMeleeSwing(slot)
        if slot == "mh" and ns.mhBar then
            ns.warriorQueuedMeleeSpell = nil
            RestoreMainHandColor()
        end
    end

    ns.ClearWarriorQueueTint = function()
        ns.warriorQueuedMeleeSpell = nil
        RestoreMainHandColor()
    end


    local shieldBlockBar = nil
    local shieldBlockUpdateTimer = 0
    local shieldBlockUpdateInterval = 0.05
    local warriorSlamBar = nil
    local warriorOverpowerGlow = nil
    local warriorVisualUpdateTimer = 0
    local WARRIOR_VISUAL_UPDATE_INTERVAL = 0.05
    local cachedWarriorProtectionSpec = nil
    local nextWarriorProtectionScanAt = 0

    local function GetShieldBlockAuraData()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.spellId == ns.SHIELD_BLOCK_ID or aura.name == ns.SHIELD_BLOCK_NAME then
                    return aura.duration, aura.expirationTime, aura.spellId, aura.name
                end
            end
            return nil
        end
        if IsPlayerAuraDataSecret() then
            return nil
        end
        for index = 1, 40 do
            local auraName, duration, expirationTime, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end

            if auraSpellId == ns.SHIELD_BLOCK_ID or auraName == ns.SHIELD_BLOCK_NAME then
                return duration, expirationTime, auraSpellId, auraName
            end
        end

        return nil
    end

    ---@param spellToken number|string?
    ---@return boolean
    local function IsWarriorSlamCast(spellToken)
        if not spellToken then
            return false
        end
        return ns.PAUSE_SWING_SPELLS
            and (ns.PAUSE_SWING_SPELLS[spellToken] or ns.PAUSE_SWING_SPELLS[tonumber(spellToken) or -1])
            or false
    end

    ---@param spellToken number|string
    ---@return number
    local function GetSpellCastDuration(spellToken)
        -- Legacy GetSpellInfo tuple: (name, rank, icon, powerCost, isFunnel,
        -- powerType, castTimeMS, ...) — cast time is the SEVENTH return.
        -- (The shipped code read the 4th slot, powerCost, as milliseconds,
        -- which made the slam bar expire instantly.)
        ---@type (fun(spell: number|string):string, string, number, number, number, number, number, number)?
        local legacyFn = rawget(_G, "GetSpellInfo")
        if type(legacyFn) == "function" then
            local ok, _, _, _, _, _, _, castTimeMs = pcall(legacyFn, spellToken)
            if ok then
                local ms = ns.SafeNumber(castTimeMs)
                if ms ~= nil and ms > 0 then
                    return ms / 1000
                end
            end
        end
        -- Modern shape: C_Spell.GetSpellInfo(spell).castTime (seconds).
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        ---@type (fun(spell: number|string):table?)?
        local cFn = type(cSpell) == "table" and cSpell.GetSpellInfo or nil
        if type(cFn) == "function" then
            local ok, info = pcall(cFn, spellToken)
            if ok and type(info) == "table" then
                local infoTable = info --[[@as { castTime: number? }]]
                local ct = ns.SafeNumber(infoTable.castTime)
                if ct ~= nil and ct > 0 then
                    -- Normalize: values above 20 can only be milliseconds.
                    return ct > 20 and ct / 1000 or ct
                end
            end
        end
        return 1.5
    end

    local function IsWarriorProtectionSpec()
        local now = GetCurrentTime()
        if cachedWarriorProtectionSpec ~= nil and now < nextWarriorProtectionScanAt then
            return cachedWarriorProtectionSpec
        end

        local isProtection = false
        if type(GetSpecialization) == "function" then
            local specId = GetSpecialization()
            isProtection = (specId == 3)
        else
            -- Classic/TBC fallback: infer primary talent tree from points spent.
            local numTabsFn = GetNumTalentTabs --[[@as (fun():number)?]]
            local tabInfoFn = GetTalentTabInfo --[[@as (fun(index: number):number, string, number)?]]
            if type(numTabsFn) == "function" and type(tabInfoFn) == "function" then
                local numTabs = tonumber(numTabsFn()) or 0
                local protPoints = 0
                local maxPoints = 0
                for tab = 1, numTabs do
                    local _, _, pointsSpent = tabInfoFn(tab)
                    local points = tonumber(pointsSpent) or 0
                    if tab == 3 then
                        protPoints = points
                    end
                    if points > maxPoints then
                        maxPoints = points
                    end
                end
                isProtection = protPoints > 0 and protPoints >= maxPoints
            end
        end

        cachedWarriorProtectionSpec = isProtection
        nextWarriorProtectionScanAt = now + 1.0
        return isProtection
    end
    ns.IsWarriorProtectionSpec = IsWarriorProtectionSpec



    local function UpdateWarriorSlamBar()
        if not ns.mhBar then
            return
        end

        local currentCast = ns.currentCastSpellId
        if not currentCast or not ns.casting or not IsWarriorSlamCast(currentCast) then
            if warriorSlamBar then
                warriorSlamBar:Hide()
            end
            return
        end

        if not warriorSlamBar then
            warriorSlamBar = CreateStatusBar(nil, ns.mhBar)
            warriorSlamBar:SetStatusBarTexture(
                ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            )
            warriorSlamBar:SetSize((ns.mhBar:GetWidth() or ns.BAR_WIDTH or 240), 4)
            warriorSlamBar:SetPoint("BOTTOM", ns.mhBar, "TOP", 0, 2)
            warriorSlamBar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
            warriorSlamBar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 1)
            warriorSlamBar:EnableMouse(false)
            warriorSlamBar:SetMinMaxValues(0, 1)
            warriorSlamBar:SetValue(0)
            local bg = warriorSlamBar:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(0, 0, 0, 0.5)
            bg:SetAllPoints()
            local label = warriorSlamBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            label:SetPoint("LEFT", warriorSlamBar, "RIGHT", 2, 0)
            label:SetJustifyH("LEFT")
            label:SetFont(GetFontPath(), 9, "OUTLINE")
            label:SetTextColor(1.0, 0.85, 0.15, 0.95)
            warriorSlamBar.label = label
        end

        local startTime = ns.currentCastStartTime or GetCurrentTime()
        local duration = GetSpellCastDuration(currentCast)
        local remaining = math.max((startTime + duration) - GetCurrentTime(), 0)
        if remaining <= 0 then
            warriorSlamBar:Hide()
            return
        end

        warriorSlamBar:SetMinMaxValues(0, duration)
        warriorSlamBar:SetValue(remaining)
        warriorSlamBar:Show()
        if warriorSlamBar.label then
            warriorSlamBar.label:SetText(string.format("SLAM %.1fs", remaining))
        end
    end

    local warriorOverpowerShown = false

    local function UpdateWarriorOverpowerFlash()
        if not ns.mhBar then
            return
        end

        if not warriorOverpowerGlow then
            local glowBorder = {}

            local glowTop = ns.mhBar:CreateTexture(nil, "OVERLAY")
            glowTop:SetPoint("TOPLEFT", ns.mhBar, "TOPLEFT", -1, 1)
            glowTop:SetPoint("TOPRIGHT", ns.mhBar, "TOPRIGHT", 1, 1)
            glowTop:SetHeight(1)
            glowTop:SetColorTexture(1, 0.85, 0.10, 0)
            glowTop:Hide()
            glowBorder[#glowBorder + 1] = glowTop

            local glowBottom = ns.mhBar:CreateTexture(nil, "OVERLAY")
            glowBottom:SetPoint("BOTTOMLEFT", ns.mhBar, "BOTTOMLEFT", -1, -1)
            glowBottom:SetPoint("BOTTOMRIGHT", ns.mhBar, "BOTTOMRIGHT", 1, -1)
            glowBottom:SetHeight(1)
            glowBottom:SetColorTexture(1, 0.85, 0.10, 0)
            glowBottom:Hide()
            glowBorder[#glowBorder + 1] = glowBottom

            local glowLeft = ns.mhBar:CreateTexture(nil, "OVERLAY")
            glowLeft:SetPoint("TOPLEFT", ns.mhBar, "TOPLEFT", -1, 1)
            glowLeft:SetPoint("BOTTOMLEFT", ns.mhBar, "BOTTOMLEFT", -1, -1)
            glowLeft:SetWidth(1)
            glowLeft:SetColorTexture(1, 0.85, 0.10, 0)
            glowLeft:Hide()
            glowBorder[#glowBorder + 1] = glowLeft

            local glowRight = ns.mhBar:CreateTexture(nil, "OVERLAY")
            glowRight:SetPoint("TOPRIGHT", ns.mhBar, "TOPRIGHT", 1, 1)
            glowRight:SetPoint("BOTTOMRIGHT", ns.mhBar, "BOTTOMRIGHT", 1, -1)
            glowRight:SetWidth(1)
            glowRight:SetColorTexture(1, 0.85, 0.10, 0)
            glowRight:Hide()
            glowBorder[#glowBorder + 1] = glowRight

            warriorOverpowerGlow = glowBorder
        end
        local procUntil = ns.warriorOverpowerProcUntil or 0
        if not ns.playerInCombat or procUntil <= GetCurrentTime() then
            if warriorOverpowerShown then
                warriorOverpowerShown = false
                for _, edge in ipairs(warriorOverpowerGlow) do
                    edge:Hide()
                end
                if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(ns.mhBar, "overpower", false) end
            end
            return
        end
        warriorOverpowerShown = true

        local pulse = 0.5 + (0.5 * math.sin(GetCurrentTime() * 10))
        local alpha = 0.25 + (0.45 * pulse)
        for _, edge in ipairs(warriorOverpowerGlow) do
            edge:SetColorTexture(1, 0.85, 0.10, alpha)
            edge:Show()
        end
        if ns.Glow and ns.Glow.SetBar then
            ns.Glow.SetBar(ns.mhBar, "overpower", true, GLOW_GOLD, "autocast")
        end
    end

    ---@param elapsed number?
    ---@param force boolean?
    function ns.UpdateWarriorShieldBlockBar(elapsed, force)
        if not ns.mhBar then
            return
        end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not db or db.showWarriorShieldBlockBar == false then
            if shieldBlockBar then
                shieldBlockBar:Hide()
            end
            return
        end

        if not shieldBlockBar then
            shieldBlockBar = CreateStatusBar(nil, ns.mhBar)
            shieldBlockBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
            shieldBlockBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
            shieldBlockBar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
            shieldBlockBar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 1)
            shieldBlockBar:EnableMouse(false)

            local backgroundTexture = shieldBlockBar.backgroundTexture
                or shieldBlockBar:CreateTexture(nil, "BACKGROUND")
            backgroundTexture:SetAllPoints()
            backgroundTexture:SetColorTexture(0, 0, 0, 0.85)
            shieldBlockBar.backgroundTexture = backgroundTexture

            if not shieldBlockBar.borderTextures then
                local borderTop = shieldBlockBar:CreateTexture(nil, "OVERLAY")
                borderTop:SetColorTexture(0, 0, 0, 1)
                borderTop:SetPoint("TOPLEFT", -1, 1)
                borderTop:SetPoint("TOPRIGHT", 1, 1)
                borderTop:SetHeight(1)

                local borderBottom = shieldBlockBar:CreateTexture(nil, "OVERLAY")
                borderBottom:SetColorTexture(0, 0, 0, 1)
                borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
                borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
                borderBottom:SetHeight(1)

                local borderLeft = shieldBlockBar:CreateTexture(nil, "OVERLAY")
                borderLeft:SetColorTexture(0, 0, 0, 1)
                borderLeft:SetPoint("TOPLEFT", -1, 1)
                borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
                borderLeft:SetWidth(1)

                local borderRight = shieldBlockBar:CreateTexture(nil, "OVERLAY")
                borderRight:SetColorTexture(0, 0, 0, 1)
                borderRight:SetPoint("TOPRIGHT", 1, 1)
                borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
                borderRight:SetWidth(1)

                shieldBlockBar.borderTextures = {
                    top = borderTop,
                    bottom = borderBottom,
                    left = borderLeft,
                    right = borderRight
                }
            end

            -- Spell icon (left side)
            local sbIconPath = GetSpellTexture and GetSpellTexture(2565)
            if sbIconPath then
                local sbIcon = shieldBlockBar:CreateTexture(nil, "OVERLAY")
                sbIcon:SetSize(ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT or 4, ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT or 4)
                sbIcon:SetPoint("RIGHT", shieldBlockBar, "LEFT", -2, 0)
                sbIcon:SetTexture(sbIconPath)
                sbIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                shieldBlockBar.icon = sbIcon
            end

            shieldBlockBar:SetMinMaxValues(0, 1)
            shieldBlockBar:SetValue(0)
            shieldBlockBar:Hide()
            -- Export for UI.lua apply-function access
            ns.warriorShieldBlockBar = shieldBlockBar
        end

        shieldBlockUpdateTimer = shieldBlockUpdateTimer + (elapsed or 0)
        if not force and shieldBlockUpdateTimer < shieldBlockUpdateInterval then
            return
        end
        shieldBlockUpdateTimer = 0

        -- Style sync is throttled with data updates to avoid per-frame churn.
        local shieldTex = ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
        if shieldBlockBar._sstSbTex ~= shieldTex then
            shieldBlockBar._sstSbTex = shieldTex
            shieldBlockBar:SetStatusBarTexture(shieldTex)
        end
        local shieldW = (ns.mhBar and ns.mhBar:GetWidth()) or ns.BAR_WIDTH or 240
        local shieldH = ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT or 4
        if shieldBlockBar._sstSbW ~= shieldW or shieldBlockBar._sstSbH ~= shieldH then
            shieldBlockBar._sstSbW = shieldW
            shieldBlockBar._sstSbH = shieldH
            shieldBlockBar:SetSize(shieldW, shieldH)
        end
        local shieldColor = ns.GetBarColor and ns.GetBarColor("shieldBlockBar")
            or { r = 0.20, g = 0.55, b = 1.00, a = 0.90 }
        local shieldR, shieldG, shieldB, shieldA = shieldColor.r or 0.20, shieldColor.g or 0.55, shieldColor.b or 1.00,
            shieldColor.a or 0.90
        if shieldBlockBar._sstSbR ~= shieldR or shieldBlockBar._sstSbG ~= shieldG or shieldBlockBar._sstSbB ~= shieldB or shieldBlockBar._sstSbA ~= shieldA then
            shieldBlockBar._sstSbR, shieldBlockBar._sstSbG, shieldBlockBar._sstSbB, shieldBlockBar._sstSbA = shieldR,
                shieldG, shieldB, shieldA
            shieldBlockBar:SetStatusBarColor(shieldR, shieldG, shieldB, shieldA)
        end

        local duration, expirationTime = GetShieldBlockAuraData()
        if type(duration) ~= "number" or type(expirationTime) ~= "number" then
            shieldBlockBar:Hide()
            return
        end
        ---@cast duration number
        ---@cast expirationTime number
        if duration <= 0 or expirationTime <= 0 then
            shieldBlockBar:Hide()
            return
        end

        local remaining = math.max(expirationTime - GetCurrentTime(), 0)
        shieldBlockBar:SetMinMaxValues(0, duration)
        shieldBlockBar:SetValue(remaining)
        shieldBlockBar:Show()
    end

    -- ============================================================
    -- Shield Wall (Warrior - 50% damage reduction, 10s)
    -- Last Stand (Warrior - 30% HP, 20s)
    -- Spell Reflection (Warrior TBC - reflect, 5s)
    -- ============================================================
    ---@type SSTStatusBar?
    local shieldWallBar = nil
    ---@type SSTStatusBar?
    local lastStandBar = nil
    ---@type SSTStatusBar?
    local spellReflectBar = nil
    local PROT_BUFF_UPDATE_INTERVAL = 0.1
    local protBuffTimer = 0

    ---@param spellId number?
    ---@param spellName string?
    ---@return number?, number?
    local function GetPlayerBuffData(spellId, spellName)
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.spellId == spellId or aura.name == spellName then
                    return aura.duration, aura.expirationTime
                end
            end
            return nil, nil
        end
        if IsPlayerAuraDataSecret() then
            return nil, nil
        end
        for index = 1, 40 do
            local auraName, duration, expirationTime, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then break end
            if auraSpellId == spellId or auraName == spellName then
                return duration, expirationTime
            end
        end
        return nil, nil
    end

    ---@param barVar SSTStatusBar?
    ---@param barName string
    ---@param defaultColor SSTColor
    ---@return SSTStatusBar?
    local function EnsureProtBuffBar(barVar, barName, defaultColor)
        if barVar then return barVar end
        if not ns.mhBar then return nil end
        local bar = CreateStatusBar(nil, ns.mhBar)
        bar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        bar:SetStatusBarColor(defaultColor.r, defaultColor.g, defaultColor.b, defaultColor.a)
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        bar:SetHeight(4)
        bar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        bar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        bar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
        bar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 2)
        bar:EnableMouse(false)
        local bg = bar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.5)
        bar.backgroundTexture = bg
        bar:Hide()
        return bar
    end

    ---@param barVar SSTStatusBar?
    ---@param spellId number?
    ---@param spellName string?
    ---@param barName string
    ---@param defaultColor SSTColor
    ---@param fallbackDuration number?
    ---@return SSTStatusBar?
    local function UpdateProtBuffBar(barVar, spellId, spellName, barName, defaultColor, fallbackDuration)
        local bar = barVar
        if not bar then
            bar = EnsureProtBuffBar(barVar, barName, defaultColor)
            if not bar then return nil end
        end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local showKey = "show" .. barName
        if db and db[showKey] == false then
            bar:Hide()
            return bar
        end

        bar:SetStatusBarTexture(
            ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
        )

        local duration, expirationTime = GetPlayerBuffData(spellId, spellName)
        if type(duration) ~= "number" or type(expirationTime) ~= "number" then
            bar:Hide()
            return bar
        end
        ---@cast duration number
        ---@cast expirationTime number
        if duration <= 0 or expirationTime <= 0 then
            bar:Hide()
            return bar
        end

        local remaining = math.max(expirationTime - GetCurrentTime(), 0)
        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        bar:SetStatusBarColor(defaultColor.r, defaultColor.g, defaultColor.b, defaultColor.a)
        bar:Show()
        return bar
    end

    local function UpdateWarriorShieldWallBar()
        shieldWallBar = UpdateProtBuffBar(
            shieldWallBar, ns.SHIELD_WALL_ID, ns.SHIELD_WALL_NAME,
            "ShieldWall", { r = 0.55, g = 0.55, b = 0.65, a = 0.90 }, 10
        )
    end
    ns.UpdateWarriorShieldWallBar = UpdateWarriorShieldWallBar

    local function UpdateWarriorLastStandBar()
        lastStandBar = UpdateProtBuffBar(
            lastStandBar, ns.LAST_STAND_ID, ns.LAST_STAND_NAME,
            "LastStand", { r = 0.80, g = 0.10, b = 0.10, a = 0.90 }, 20
        )
    end
    ns.UpdateWarriorLastStandBar = UpdateWarriorLastStandBar

    local function UpdateWarriorSpellReflectionBar()
        spellReflectBar = UpdateProtBuffBar(
            spellReflectBar, ns.SPELL_REFLECTION_ID, ns.SPELL_REFLECTION_NAME,
            "SpellReflection", { r = 0.30, g = 0.65, b = 1.00, a = 0.90 }, 5
        )
    end
    ns.UpdateWarriorSpellReflectionBar = UpdateWarriorSpellReflectionBar

    -- ============================================================
    -- Deep Wounds target debuff duration bar (Warrior)
    -- ============================================================
    local DEEP_WOUND_BAR_HEIGHT = 8
    local DEEP_WOUND_FALLBACK_DURATION = 12
    local DEEP_WOUND_GLOW_WINDOW = 4
    local deepWoundsBar = nil
    local nextDeepWoundsUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetDeepWoundsGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= DEEP_WOUND_GLOW_WINDOW
        for _, edge in ipairs(bar.glowBorder) do
            if shouldGlow then edge:Show() else edge:Hide() end
        end
    end

    local function EnsureDeepWoundsBar()
        if deepWoundsBar then return deepWoundsBar end
        if not ns.mhBar then return nil end

        deepWoundsBar = CreateStatusBar(nil, ns.mhBar)
        deepWoundsBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        deepWoundsBar:SetStatusBarColor(0.70, 0.15, 0.15, 0.90) -- dark red
        deepWoundsBar:SetMinMaxValues(0, 1)
        deepWoundsBar:SetValue(0)
        deepWoundsBar:SetHeight(DEEP_WOUND_BAR_HEIGHT)
        deepWoundsBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        deepWoundsBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        deepWoundsBar:EnableMouse(false)

        local bg = deepWoundsBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        deepWoundsBar.backgroundTexture = bg

        deepWoundsBar.glowBorder = CreateGlowBorderFrames(deepWoundsBar, 0.85, 0.20, 0.20, 0.85)

        -- Spell icon (left side)
        local dwIcon = deepWoundsBar:CreateTexture(nil, "OVERLAY")
        dwIcon:SetSize(DEEP_WOUND_BAR_HEIGHT, DEEP_WOUND_BAR_HEIGHT)
        dwIcon:SetPoint("RIGHT", deepWoundsBar, "LEFT", -2, 0)
        dwIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local dwTexPath = GetSpellTexture and GetSpellTexture(12721)
        if dwTexPath then dwIcon:SetTexture(dwTexPath) end
        deepWoundsBar.icon = dwIcon

        local label = deepWoundsBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", deepWoundsBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("DW")
        deepWoundsBar.label = label

        deepWoundsBar:Hide()
        ns.warriorDeepWoundsBar = deepWoundsBar
        return deepWoundsBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetDeepWoundsData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isDeepWound = false
            if type(auraSpellId) == "number" and ns.DEEP_WOUND_IDS and ns.DEEP_WOUND_IDS[auraSpellId] then
                isDeepWound = true
            elseif auraName == ns.DEEP_WOUND_NAME then
                isDeepWound = true
            end

            if isDeepWound and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateWarriorDeepWoundsBar(force)
        local now = GetCurrentTime()
        if not force and now < nextDeepWoundsUpdateAt then return end
        nextDeepWoundsUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showWarriorDeepWoundsBar == false then
            if deepWoundsBar then deepWoundsBar:Hide() end
            return
        end

        local bar = EnsureDeepWoundsBar()
        if not bar or not ns.mhBar then return end

        if not UnitExists or not UnitExists("target")
            or (UnitCanAttack and not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetDeepWoundsData(force)
        if not duration and not expirationTime then
            SetDeepWoundsGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = DEEP_WOUND_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetDeepWoundsGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end
        if bar.icon and bar.icon.SetTexture then
            local texPath = GetSpellTexture and GetSpellTexture(12721)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Rend target debuff bar (Warrior bleed, Blood Frenzy enhanced)
    -- ============================================================
    local REND_BAR_HEIGHT = 8
    local REND_FALLBACK_DURATION = 9
    local REND_GLOW_WINDOW = 4
    local rendBar = nil
    local nextRendUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetRendGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= REND_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureRendBar()
        if rendBar then return rendBar end
        if not ns.mhBar then return nil end

        rendBar = CreateStatusBar(nil, ns.mhBar)
        rendBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        rendBar:SetStatusBarColor(0.85, 0.15, 0.10, 0.90) -- deep red
        rendBar:SetMinMaxValues(0, 1)
        rendBar:SetValue(0)
        rendBar:SetHeight(REND_BAR_HEIGHT)
        rendBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        rendBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        rendBar:EnableMouse(false)

        local bg = rendBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        rendBar.backgroundTexture = bg

        rendBar.glowBorder = CreateGlowBorderFrames(rendBar, 0.85, 0.15, 0.10, 0.85)

        -- Spell icon (left side)
        local icon = rendBar:CreateTexture(nil, "OVERLAY")
        icon:SetSize(REND_BAR_HEIGHT, REND_BAR_HEIGHT)
        icon:SetPoint("RIGHT", rendBar, "LEFT", -2, 0)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(772)
        if texPath then icon:SetTexture(texPath) end
        rendBar.icon = icon

        -- Countdown label
        local label = rendBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", rendBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("Rend")
        rendBar.label = label

        rendBar:Hide()
        ns.warriorRendBar = rendBar
        return rendBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetRendData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isRend = false
            if type(auraSpellId) == "number" and ns.WARRIOR_REND_IDS and ns.WARRIOR_REND_IDS[auraSpellId] then
                isRend = true
            elseif auraName then
                -- Fallback: check by name for all known Rend ranks
                for id, _ in pairs(ns.WARRIOR_REND_IDS or {}) do
                    if type(id) == "string" and id == auraName then
                        isRend = true
                        break
                    end
                end
            end

            if isRend and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    function ns.GetWarriorRendData()
        return GetTargetRendData()
    end

    ---@param force boolean?
    local function UpdateWarriorRendBar(force)
        local now = GetCurrentTime()
        if not force and now < nextRendUpdateAt then return end
        nextRendUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showWarriorRendBar == false then
            if rendBar then rendBar:Hide() end
            return
        end

        local bar = EnsureRendBar()
        if not bar or not ns.mhBar then return end

        if not UnitExists or not UnitExists("target")
            or (UnitCanAttack and not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetRendData(force)
        if not duration and not expirationTime then
            SetRendGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = REND_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetRendGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end
        if bar.icon and bar.icon.SetTexture then
            local texPath = GetSpellTexture and GetSpellTexture(772)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end
    ns.UpdateWarriorRendBar = UpdateWarriorRendBar

    -- ============================================================
    -- Thunder Clap target debuff bar (Warrior attack speed reduction)
    -- ============================================================
    local THUNDER_CLAP_BAR_HEIGHT = 8
    local THUNDER_CLAP_FALLBACK_DURATION = 30
    local THUNDER_CLAP_GLOW_WINDOW = 4
    local thunderClapBar = nil
    local nextThunderClapUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetThunderClapGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= THUNDER_CLAP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureThunderClapBar()
        if thunderClapBar then return thunderClapBar end
        if not ns.mhBar then return nil end

        thunderClapBar = CreateStatusBar(nil, ns.mhBar)
        thunderClapBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        thunderClapBar:SetStatusBarColor(0.35, 0.55, 0.75, 0.90) -- steel blue
        thunderClapBar:SetMinMaxValues(0, 1)
        thunderClapBar:SetValue(0)
        thunderClapBar:SetHeight(THUNDER_CLAP_BAR_HEIGHT)
        thunderClapBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        thunderClapBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        thunderClapBar:EnableMouse(false)

        local bg = thunderClapBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        thunderClapBar.backgroundTexture = bg

        thunderClapBar.glowBorder = CreateGlowBorderFrames(thunderClapBar, 0.35, 0.55, 0.75, 0.85)

        local icon = thunderClapBar:CreateTexture(nil, "OVERLAY")
        icon:SetSize(THUNDER_CLAP_BAR_HEIGHT, THUNDER_CLAP_BAR_HEIGHT)
        icon:SetPoint("RIGHT", thunderClapBar, "LEFT", -2, 0)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(6343)
        if texPath then icon:SetTexture(texPath) end
        thunderClapBar.icon = icon

        local label = thunderClapBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", thunderClapBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("TC")
        thunderClapBar.label = label

        thunderClapBar:Hide()
        ns.warriorThunderClapBar = thunderClapBar
        return thunderClapBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetThunderClapData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isTC = false
            if type(auraSpellId) == "number" and ns.WARRIOR_THUNDER_CLAP_IDS and ns.WARRIOR_THUNDER_CLAP_IDS[auraSpellId] then
                isTC = true
            elseif auraName and ns.WARRIOR_THUNDER_CLAP_NAME and auraName == ns.WARRIOR_THUNDER_CLAP_NAME then
                isTC = true
            end

            if isTC and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateWarriorThunderClapBar(force)
        local now = GetCurrentTime()
        if not force and now < nextThunderClapUpdateAt then return end
        nextThunderClapUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showWarriorThunderClapBar == false then
            if thunderClapBar then thunderClapBar:Hide() end
            return
        end

        local bar = EnsureThunderClapBar()
        if not bar or not ns.mhBar then return end

        if not UnitExists or not UnitExists("target")
            or (UnitCanAttack and not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetThunderClapData(force)
        if not duration and not expirationTime then
            SetThunderClapGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = THUNDER_CLAP_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetThunderClapGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end
        if bar.icon and bar.icon.SetTexture then
            local texPath = GetSpellTexture and GetSpellTexture(6343)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end
    ns.UpdateWarriorThunderClapBar = UpdateWarriorThunderClapBar

    -- ============================================================
    -- Demoralizing Shout target debuff bar (Warrior attack power reduction)
    -- ============================================================
    local DEMO_SHOUT_BAR_HEIGHT = 8
    local DEMO_SHOUT_FALLBACK_DURATION = 30
    local DEMO_SHOUT_GLOW_WINDOW = 4
    local demoShoutBar = nil
    local nextDemoShoutUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetDemoShoutGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= DEMO_SHOUT_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureDemoShoutBar()
        if demoShoutBar then return demoShoutBar end
        if not ns.mhBar then return nil end

        demoShoutBar = CreateStatusBar(nil, ns.mhBar)
        demoShoutBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        demoShoutBar:SetStatusBarColor(0.65, 0.50, 0.30, 0.90) -- earth brown
        demoShoutBar:SetMinMaxValues(0, 1)
        demoShoutBar:SetValue(0)
        demoShoutBar:SetHeight(DEMO_SHOUT_BAR_HEIGHT)
        demoShoutBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        demoShoutBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        demoShoutBar:EnableMouse(false)

        local bg = demoShoutBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        demoShoutBar.backgroundTexture = bg

        demoShoutBar.glowBorder = CreateGlowBorderFrames(demoShoutBar, 0.65, 0.50, 0.30, 0.85)

        local icon = demoShoutBar:CreateTexture(nil, "OVERLAY")
        icon:SetSize(DEMO_SHOUT_BAR_HEIGHT, DEMO_SHOUT_BAR_HEIGHT)
        icon:SetPoint("RIGHT", demoShoutBar, "LEFT", -2, 0)
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(1160)
        if texPath then icon:SetTexture(texPath) end
        demoShoutBar.icon = icon

        local label = demoShoutBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", demoShoutBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("DS")
        demoShoutBar.label = label

        demoShoutBar:Hide()
        ns.warriorDemoShoutBar = demoShoutBar
        return demoShoutBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetDemoShoutData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isDS = false
            if type(auraSpellId) == "number" and ns.WARRIOR_DEMO_SHOUT_IDS and ns.WARRIOR_DEMO_SHOUT_IDS[auraSpellId] then
                isDS = true
            elseif auraName and ns.WARRIOR_DEMO_SHOUT_NAME and auraName == ns.WARRIOR_DEMO_SHOUT_NAME then
                isDS = true
            end

            if isDS and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateWarriorDemoShoutBar(force)
        local now = GetCurrentTime()
        if not force and now < nextDemoShoutUpdateAt then return end
        nextDemoShoutUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showWarriorDemoShoutBar == false then
            if demoShoutBar then demoShoutBar:Hide() end
            return
        end

        local bar = EnsureDemoShoutBar()
        if not bar or not ns.mhBar then return end

        if not UnitExists or not UnitExists("target")
            or (UnitCanAttack and not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetDemoShoutData(force)
        if not duration and not expirationTime then
            SetDemoShoutGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = DEMO_SHOUT_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetDemoShoutGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end
        if bar.icon and bar.icon.SetTexture then
            local texPath = GetSpellTexture and GetSpellTexture(1160)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end
    ns.UpdateWarriorDemoShoutBar = UpdateWarriorDemoShoutBar

    -- ============================================================
    -- Sunder Armor target debuff bar (Warrior armor reduction, stacks 1-5)
    -- ============================================================
    local SUNDER_ARMOR_BAR_HEIGHT = 8
    local SUNDER_ARMOR_GLOW_WINDOW = 4
    local sunderArmorBar = nil
    local nextSunderArmorUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetSunderArmorGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= SUNDER_ARMOR_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureSunderArmorBar()
        if sunderArmorBar then return sunderArmorBar end
        if not ns.mhBar then return nil end

        sunderArmorBar = CreateStatusBar(nil, ns.mhBar)
        sunderArmorBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        sunderArmorBar:SetStatusBarColor(0.55, 0.35, 0.15, 0.90) -- brown/earth
        sunderArmorBar:SetMinMaxValues(0, 1)
        sunderArmorBar:SetValue(0)
        sunderArmorBar:SetHeight(SUNDER_ARMOR_BAR_HEIGHT)
        sunderArmorBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        sunderArmorBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        sunderArmorBar:EnableMouse(false)

        local bg = sunderArmorBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        sunderArmorBar.backgroundTexture = bg

        sunderArmorBar.glowBorder = CreateGlowBorderFrames(sunderArmorBar, 0.55, 0.35, 0.15, 0.85)

        -- Stack count in center (1-5, large text)
        local stackText = sunderArmorBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        stackText:SetPoint("CENTER", sunderArmorBar, "CENTER", 0, 1)
        stackText:SetFont(GetFontPath(), 10, "OUTLINE")
        stackText:SetTextColor(1.0, 0.85, 0.25, 0.95)
        stackText:SetText("")
        sunderArmorBar.stackText = stackText

        -- Spell icon (left side)
        local spellIcon = sunderArmorBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(SUNDER_ARMOR_BAR_HEIGHT, SUNDER_ARMOR_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", sunderArmorBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(7386)
        if texPath then spellIcon:SetTexture(texPath) end
        sunderArmorBar.icon = spellIcon

        sunderArmorBar:Hide()
        return sunderArmorBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetSunderArmorData(force)
        local saName = ns.WARRIOR_SUNDER_ARMOR_NAME or (ns.GetSpellInfo and ns.GetSpellInfo(7386) or "Sunder Armor")
        if not saName then return nil end
        ---@type number?
        local saDuration = nil
        ---@type number?
        local saExpiration = nil
        ---@type number?
        local saStacks = nil
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local auraStackCount = _aura.count
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isSA = false
            if type(auraSpellId) == "number" and ns.WARRIOR_SUNDER_ARMOR_IDS and ns.WARRIOR_SUNDER_ARMOR_IDS[auraSpellId] then
                isSA = true
            elseif auraName == saName then
                isSA = true
            end
            if isSA and (caster == "player" or caster == nil) then
                saDuration = duration
                saExpiration = expirationTime
                saStacks = tonumber(auraStackCount) or 1
                break
            end
        end
        if saStacks then
            return saDuration, saExpiration, saStacks
        end
        return nil, nil, nil
    end

    ---@param force boolean?
    local function UpdateWarriorSunderArmorBar(force)
        local now = GetCurrentTime()
        if not force and now < nextSunderArmorUpdateAt then return end
        nextSunderArmorUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showWarriorSunderArmorBar == false then
            if sunderArmorBar then sunderArmorBar:Hide() end
            return
        end

        local bar = EnsureSunderArmorBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if ns.mhBar and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime, stacks = GetTargetSunderArmorData(force)
        if not stacks then
            SetSunderArmorGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 30 end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetSunderArmorGlow(bar, remaining)

        -- Show stack count 1-5 centered in bar
        if bar.stackText and bar.stackText.SetText then
            bar.stackText:SetText(tostring(stacks))
        end
        if bar.icon and bar.icon.SetTexture and not bar.icon:GetTexture() then
            local tex = GetSpellTexture and GetSpellTexture(7386)
            if tex then bar.icon:SetTexture(tex) end
        end

        bar:Show()
    end

    -- Hoisted debuff-bar list: RestackDebuffBars() runs every frame and a fresh
    -- literal there is a per-frame table allocation; re-writing the slots of this
    -- pre-allocated table costs a few field writes and no allocation. The slots
    -- are refreshed EVERY frame, never latched: the bars are created lazily by
    -- their Ensure* helpers behind their config toggles, so a bar can appear (or
    -- vanish) long after the first frame and the list must not go stale.
    -- The slot count is stated once here and passed to every RestackDebuffBars
    -- call for this class, so a nil slot is skipped rather than truncating the walk.
    local WARRIOR_RESTACK_COUNT = 5
    local warriorRestackBars = {}

    -- Register Warrior OnUpdate hook (shield block + cooldown badges)
    ns.RegisterNamedOnUpdateHook("warrior", function(elapsed)
        if ns.UpdateWarriorShieldBlockBar then
            ns.UpdateWarriorShieldBlockBar(elapsed)
        end
        protBuffTimer = protBuffTimer + (elapsed or 0)
        if protBuffTimer >= PROT_BUFF_UPDATE_INTERVAL then
            protBuffTimer = 0
            if ns.UpdateWarriorShieldWallBar then
                ns.UpdateWarriorShieldWallBar()
            end
            if ns.UpdateWarriorLastStandBar then
                ns.UpdateWarriorLastStandBar()
            end
            if ns.UpdateWarriorSpellReflectionBar then
                ns.UpdateWarriorSpellReflectionBar()
            end
        end
        warriorVisualUpdateTimer = warriorVisualUpdateTimer + (elapsed or 0)
        if warriorVisualUpdateTimer >= WARRIOR_VISUAL_UPDATE_INTERVAL then
            warriorVisualUpdateTimer = 0
            UpdateWarriorSlamBar()
        end
        UpdateWarriorOverpowerFlash()
        UpdateWarriorDeepWoundsBar(false)
        UpdateWarriorRendBar(false)
        UpdateWarriorThunderClapBar(false)
        UpdateWarriorDemoShoutBar(false)
        UpdateWarriorSunderArmorBar(false)
        -- Restack all visible debuff bars above MH dynamically
        warriorRestackBars[1] = deepWoundsBar
        warriorRestackBars[2] = sunderArmorBar
        warriorRestackBars[3] = rendBar
        warriorRestackBars[4] = thunderClapBar
        warriorRestackBars[5] = demoShoutBar
        RestackDebuffBars(warriorRestackBars, ns.mhBar, nil, WARRIOR_RESTACK_COUNT)
        if ns.UpdateWarriorRageBar then
            ns.UpdateWarriorRageBar()
        end
        if ns.UpdateWarriorBuffIcons then ns.UpdateWarriorBuffIcons(elapsed) end
    end)

    -- Warrior's own power-bar delegate (rage). Each class registers only its own
    -- updater; it forwards to the shared canonical renderer.
    ns.UpdateWarriorRageBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
    if ns.UpdateWarriorRageBar then
        ns.UpdateWarriorRageBar()
    end
    if ns.UpdateWarriorShieldBlockBar then ns.UpdateWarriorShieldBlockBar(0, true) end
    if ns.UpdateWarriorShieldWallBar then ns.UpdateWarriorShieldWallBar() end
    if ns.UpdateWarriorLastStandBar then ns.UpdateWarriorLastStandBar() end
    if ns.UpdateWarriorSpellReflectionBar then ns.UpdateWarriorSpellReflectionBar() end
    UpdateWarriorDeepWoundsBar(true)
    UpdateWarriorRendBar(true)
    UpdateWarriorThunderClapBar(true)
    UpdateWarriorDemoShoutBar(true)
    UpdateWarriorSunderArmorBar(true)
    -- Restack after initial force-update
    RestackDebuffBars({ deepWoundsBar, sunderArmorBar, rendBar, thunderClapBar, demoShoutBar }, ns.mhBar, nil,
        WARRIOR_RESTACK_COUNT)

    -- Hook warrior queued attacks so each special gets its own tint.
    if ns.RegisterSpellcastSucceededHook then
        ns.RegisterSpellcastSucceededHook(function(unit, castGUIDOrSpellName, spellId)
            local spellToken = spellId ~= nil and spellId or castGUIDOrSpellName
            if unit == "player" and spellToken ~= nil then
                if ns.WARRIOR_HEROIC_STRIKE_SPELLS and ns.WARRIOR_HEROIC_STRIKE_SPELLS[spellToken] then
                    ApplyWarriorQueueTint(spellToken)
                elseif ns.WARRIOR_CLEAVE_SPELLS and ns.WARRIOR_CLEAVE_SPELLS[spellToken] then
                    ApplyWarriorQueueTint(spellToken)
                elseif ns.PAUSE_SWING_SPELLS and ns.PAUSE_SWING_SPELLS[spellToken] then
                    ApplyWarriorSlamTint(spellToken)
                end
            end
            if ns.UpdateWarriorQueueTint then
                ns.UpdateWarriorQueueTint(true)
            end
        end)
    end

    -- ============================================================
    -- Phase 4: Warrior CD/Buff Duration Icon Group
    -- ============================================================
    local WARRIOR_RACIAL_SPELLS = {
        { spellId = 20572, name = "Blood Fury",           label = "BF",   kind = "buff" },
        { spellId = 26297, name = "Berserking",           label = "BZ",   kind = "buff" },
        { spellId = 20594, name = "Stoneform",            label = "SF",   kind = "buff" },
        { spellId = 58984, name = "Shadowmeld",           label = "SM",   kind = "buff" },
        { spellId = 20549, name = "War Stomp",            label = "WS",   kind = "cd" },
        { spellId = 28880, name = "Gift of the Naaru",    label = "GN",   kind = "buff" },
        { spellId = 20589, name = "Escape Artist",        label = "EA",   kind = "buff" },
        { spellId = 7744,  name = "Will of the Forsaken", label = "WotF", kind = "buff" },
        { spellId = 20600, name = "Perception",           label = "Per",  kind = "buff" },
        { spellId = 28730, name = "Arcane Torrent",       label = "AT",   kind = "buff" },
    }
    local WARRIOR_TRACKED_SPELLS = {
        -- v0.4.0: Battle Shout moved to the Class Utility row
        -- (ns.CLASS_UTILITY_SPELLS) — it is a 120-300s upkeep buff, not a proc.
        { spellId = 7384, name = "Overpower",    label = "OP", kind = "buff",
          altSpellIds = { [7887] = true, [11584] = true, [11585] = true } },
        { spellId = 6572, name = "Revenge",      label = "Rev", kind = "buff",
          altSpellIds = { [6574] = true, [7379] = true, [11600] = true, [11601] = true, [25288] = true, [30357] = true } },
        { spellId = 5308, name = "Execute",      label = "Exec", kind = "buff",
          altSpellIds = { [20658] = true, [20660] = true, [20661] = true, [20662] = true, [25234] = true, [25236] = true, [47470] = true, [47471] = true } },
        { spellId = 2565, name = "Shield Block", label = "SB", kind = "buff" },
        {
            spellId = 12319,
            name = "Flurry",
            label = "Flur",
            kind = "buff",
            altSpellIds = { [12320] = true, [12966] = true, [12967] = true, [12968] = true, [12969] = true, [12970] = true }
        },
        { spellId = 12292, name = "Death Wish",       label = "DW",    kind = "buff" },
        { spellId = 1719,  name = "Recklessness",     label = "Reck",  kind = "buff" },
        { spellId = 12328, name = "Sweeping Strikes", label = "Sweep", kind = "buff" },
        { spellId = 20230, name = "Retaliation",      label = "Retal", kind = "buff" },
        { spellId = 871,   name = "Shield Wall",      label = "SW",    kind = "buff" },
        { spellId = 12975, name = "Last Stand",       label = "LS",    kind = "buff" },
        { spellId = 23920, name = "Spell Reflection", label = "SR",    kind = "buff" },
        { spellId = 18499, name = "Berserker Rage",   label = "BR",    kind = "buff" },
        { spellId = 30033, name = "Rampage",          label = "Ramp",  kind = "buff" },
        { spellId = 2687,  name = "Bloodrage",        label = "BRg",   kind = "buff" },
        { spellId = 12317, name = "Enrage",           label = "ER",    kind = "buff" },
        -- External buffs (party/raid-wide, consumables, not learned spells):
        { spellId = 2825,  name = "Bloodlust",        label = "BL",    kind = "buff", external = true },
        { spellId = 32182, name = "Heroism",          label = "Hero",  kind = "buff", external = true },
        { spellId = 35476, name = "Drums of Battle",  label = "DoB",   kind = "buff", external = true },
        { spellId = 35477, name = "Drums of Speed",   label = "DoS",   kind = "buff", external = true },
        { spellId = 28507, name = "Haste Potion",     label = "HP",    kind = "buff", external = true },
    }
    MergeTrackedSpells(WARRIOR_TRACKED_SPELLS, WARRIOR_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.WARRIOR then
        MergeTrackedSpells(WARRIOR_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.WARRIOR)
    end

    local warriorBuffIcons = {}
    local WARRIOR_BUFF_UPDATE_INTERVAL = 0.15
    local WARRIOR_BUFF_ICON_GAP = 3

    local function GetWarriorSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, false)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras (debuffs)
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                        GetHarmfulAuraData(
                            "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId ~= nil and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            -- Filter out GCD (1.5s) from real cooldowns
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        -- Classic dodge-proc timer for Overpower (no self aura on Classic/TBC):
        -- feeds the Warrior Buff/Proc aura row instead of a separate badge.
        if info.spellId == 7384 and ns.playerInCombat and type(ns.warriorOverpowerProcUntil) == "number" then
            local rem = ns.warriorOverpowerProcUntil - GetCurrentTime()
            if rem > 0 then
                return rem, 5, 0
            end
        end
        if (info.spellId == 7384 or info.spellId == 6572 or info.spellId == 5308) and ns.IsReactiveProcActive then
            if ns.IsReactiveProcActive(info) then
                return 99999, 99999, 0
            end
        end
        return nil, nil, nil
    end

    local function CreateWarriorBuffIcons()
        if #warriorBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.warriorBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(WARRIOR_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(warriorBuffIcons, icon)
        end
    end

    local warriorBuffContext = {
        createIcons = CreateWarriorBuffIcons,
        icons = warriorBuffIcons,
        spells = WARRIOR_TRACKED_SPELLS,
        getRemaining = GetWarriorSpellRemaining,
        toggleKey = "showWarriorBuffIcons",
        sizeKey = "warriorBuffIconSize",
        interval = WARRIOR_BUFF_UPDATE_INTERVAL,
        gap = WARRIOR_BUFF_ICON_GAP,
        timer = 0,
        debuffBars = {},
        debuffCount = 5,
        fillDebuffBars = function(bars)
            bars[1] = deepWoundsBar
            bars[2] = sunderArmorBar
            bars[3] = rendBar
            bars[4] = thunderClapBar
            bars[5] = demoShoutBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdateWarriorBuffIcons(elapsed)
        RenderTrackedBuffIcons(warriorBuffContext, elapsed)
    end

    function ns.HideWarriorBuffIconsForForever()
        if not ns._foreverWarriorBuffsHidden then
            ns._foreverWarriorBuffsHidden = true
            for i = 1, #warriorBuffIcons do
                HideTrackedBuffIcon(warriorBuffIcons[i])
            end
        end
    end

    ns.UpdateWarriorSunderArmorBar = UpdateWarriorSunderArmorBar
end

local function SetupEnhShaman()
    ---@param texture Texture
    ---@param iconTexture (string|number)?
    ---@param fallbackTexture (string|number)
    ---@param size number
    ---@param alpha number
    ---@param color SSTColor?
    local function ApplyWeaveMarkerTexture(texture, iconTexture, fallbackTexture, size, alpha, color)
        if not texture then
            return
        end

        if texture._sstWeaveW ~= size then
            texture._sstWeaveW = size
            texture:SetWidth(size)
            texture:SetHeight(size)
        end
        if texture._sstWeaveAlpha ~= alpha then
            texture._sstWeaveAlpha = alpha
            texture:SetAlpha(alpha)
        end

        local tex = iconTexture or fallbackTexture
        local modeKey = iconTexture and "icon" or "fallback"
        if texture._sstWeaveTex ~= tex or texture._sstWeaveMode ~= modeKey then
            texture._sstWeaveTex = tex
            texture._sstWeaveMode = modeKey
            texture:SetTexture(tex)
            if iconTexture then
                texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                texture:SetBlendMode("BLEND")
                texture:SetVertexColor(1, 1, 1, 1)
                texture._sstWeaveR, texture._sstWeaveG, texture._sstWeaveB, texture._sstWeaveA = 1, 1, 1, 1
            else
                texture:SetTexCoord(0, 1, 0, 1)
                texture:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
                texture._sstWeaveR = nil
            end
        end
        if not iconTexture then
            local r = (color and color.r) or 1
            local g = (color and color.g) or 0
            local b = (color and color.b) or 0
            if texture._sstWeaveR ~= r or texture._sstWeaveG ~= g or texture._sstWeaveB ~= b then
                texture._sstWeaveR, texture._sstWeaveG, texture._sstWeaveB, texture._sstWeaveA = r, g, b, 1
                texture:SetVertexColor(r, g, b, 1)
            end
        end
    end

    ---@param texture Texture
    ---@param iconTexture (string|number)?
    ---@param fallbackTexture (string|number)
    ---@param width number
    ---@param height number
    ---@param alpha number
    ---@param color SSTColor?
    local function ApplyWeaveSparkTexture(texture, iconTexture, fallbackTexture, width, height, alpha, color)
        if not texture then
            return
        end

        if texture._sstWeaveW ~= width or texture._sstWeaveH ~= height then
            texture._sstWeaveW = width
            texture._sstWeaveH = height
            texture:SetWidth(width)
            texture:SetHeight(height)
        end
        if texture._sstWeaveAlpha ~= alpha then
            texture._sstWeaveAlpha = alpha
            texture:SetAlpha(alpha)
        end

        local tex = iconTexture or fallbackTexture
        local modeKey = iconTexture and "icon" or "fallback"
        if texture._sstWeaveTex ~= tex or texture._sstWeaveMode ~= modeKey then
            texture._sstWeaveTex = tex
            texture._sstWeaveMode = modeKey
            texture:SetTexture(tex)
            if iconTexture then
                texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                texture:SetBlendMode("BLEND")
                texture:SetVertexColor(1, 1, 1, 1)
                texture._sstWeaveR, texture._sstWeaveG, texture._sstWeaveB, texture._sstWeaveA = 1, 1, 1, 1
            else
                texture:SetTexCoord(0, 1, 0, 1)
                texture:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
                texture._sstWeaveR = nil
            end
        end
        if not iconTexture then
            local r = (color and color.r) or 1
            local g = (color and color.g) or 0
            local b = (color and color.b) or 0
            local a = (color and color.a) or 1
            if texture._sstWeaveR ~= r or texture._sstWeaveG ~= g or texture._sstWeaveB ~= b or texture._sstWeaveA ~= a then
                texture._sstWeaveR, texture._sstWeaveG, texture._sstWeaveB, texture._sstWeaveA = r, g, b, a
                texture:SetVertexColor(r, g, b, a)
            end
        end
    end

    local function UpdateWeaveVisuals()
        if (not ns.weaveSpark or not ns.weaveTriangleTop or not ns.weaveTriangleBottom) and ns.OnBarsCreated then
            ns.OnBarsCreated()
        end

        if not ns.weaveSpark or not ns.weaveTriangleTop or not ns.weaveTriangleBottom then
            return
        end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if (db and db.showWeaveAssist == false) or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            ns.weaveSpark:Hide()
            if ns.weaveSparkOH then ns.weaveSparkOH:Hide() end
            ns.weaveTriangleTop:Hide()
            ns.weaveTriangleBottom:Hide()
            if ns.Glow and ns.Glow.SetBar and ns.mhBar then ns.Glow.SetBar(ns.mhBar, "weave", false) end
            return
        end

        local info = ns.GetWeaveDisplayInfo and ns.GetWeaveDisplayInfo() or nil
        if not info then
            ns.weaveSpark:Hide()
            if ns.weaveSparkOH then ns.weaveSparkOH:Hide() end
            ns.weaveTriangleTop:Hide()
            ns.weaveTriangleBottom:Hide()
            if ns.Glow and ns.Glow.SetBar and ns.mhBar then ns.Glow.SetBar(ns.mhBar, "weave", false) end
            return
        end

        local timer = ns.timers and ns.timers.mh
        if not timer or timer.state ~= "swinging" or not timer.duration or timer.duration <= 0 then
            ns.weaveSpark:Hide()
            if ns.weaveSparkOH then ns.weaveSparkOH:Hide() end
            ns.weaveTriangleTop:Hide()
            ns.weaveTriangleBottom:Hide()
            if ns.Glow and ns.Glow.SetBar and ns.mhBar then ns.Glow.SetBar(ns.mhBar, "weave", false) end
            return
        end

        ---@cast info { markerFraction: number?, iconTexture: (string|number)?, sparkFraction: number?, castProgress: number?, isCasting: boolean?, color: SSTColor?, sparkColor: SSTColor?, clipAmount: number? }
        local showSpark = info.isCasting == true
        local barWidth = ns.SafeNumber(ns.mhBar and ns.mhBar:GetWidth()) or (ns.mhBar and ns.mhBar.barWidth) or
            ns.BAR_WIDTH or 0
        local barAnchor = GetOverlayParent(ns.mhBar)
        local ohVisible = ns.ohBar and ns.ohBar:IsShown() and (ns.SafeNumber(ns.ohBar:GetAlpha()) or 0) > 0
        local ohHeight = ns.ohBar and ohVisible and ns.ohBar:GetHeight() or 0
        local hasOffHand = ohVisible and ohHeight > 0

        -- An unknown marker fraction (unresolved cast time) hides the breakpoint
        -- markers: drawing them at 0 would read as "cast anytime".
        local markerFraction = info.markerFraction
        local markerKnown = type(markerFraction) == "number"
        local markerPos = 0
        if type(markerFraction) == "number" then
            markerPos = math.max(0, math.min(markerFraction, 1)) * barWidth
        end
        if markerPos < 0 then
            markerPos = 0
        elseif markerPos > (barWidth or markerPos) then
            markerPos = barWidth
        end

        local color = info.color or { r = 0.7, g = 0.8, b = 1, a = 1 }
        local sparkColor = info.sparkColor
            or (info.clipAmount and info.clipAmount > 0 and { r = 1, g = 0.15, b = 0.15, a = 1 })
            or (ns.GetPlayerClassColor and ns.GetPlayerClassColor())
            or { r = 0.0, g = 0.44, b = 0.87, a = 1 }
        -- LibCustomGlow: shimmer the MH bar while a weave cast is in flight.
        -- Red when the cast clips the swing, class color when safe.
        if ns.Glow and ns.Glow.SetBar and ns.mhBar then
            local glowColor = ns.mhBar._sstWeaveGlowColor
            if not glowColor then
                glowColor = {}
                ns.mhBar._sstWeaveGlowColor = glowColor
            end
            glowColor[1] = sparkColor.r or 0.0
            glowColor[2] = sparkColor.g or 0.44
            glowColor[3] = sparkColor.b or 0.87
            glowColor[4] = 1
            ns.Glow.SetBar(ns.mhBar, "weave", showSpark, glowColor, "autocast")
        end
        local iconTexture = info.iconTexture
        local triangleGap = ns.GetWeaveTriangleGap and ns.GetWeaveTriangleGap() or 2
        local triangleSize = ns.GetWeaveTriangleSize and ns.GetWeaveTriangleSize() or 14
        local topFallbackTexture = ns.GetWeaveTriangleTopTexture and ns.GetWeaveTriangleTopTexture()
            or "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Arrow"
        local bottomFallbackTexture = ns.GetWeaveTriangleBottomTexture and ns.GetWeaveTriangleBottomTexture()
            or "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Arrow"
        local sparkFallbackTexture = ns.GetWeaveSparkTexture and ns.GetWeaveSparkTexture()
            or "Interface\\CastingBar\\UI-CastingBar-Spark"
        local sparkWidth = ns.GetWeaveSparkWidth and ns.GetWeaveSparkWidth() or 14
        local sparkHeight = ns.GetWeaveSparkHeight and ns.GetWeaveSparkHeight() or 30
        local clampedSparkHeight = math.max(
            1, math.min(sparkHeight, (ns.mhBar and ns.mhBar:GetHeight()) or ns.BAR_HEIGHT or sparkHeight)
        )
        local sparkAlpha = ns.GetWeaveSparkAlpha and ns.GetWeaveSparkAlpha() or 0.95
        local triangleAlpha = ns.GetWeaveTriangleAlpha and ns.GetWeaveTriangleAlpha() or 1
        local sparkPos = 0
        local sparkVisualWidth = sparkWidth
        local sparkVisualHeight = clampedSparkHeight

        if showSpark then
            -- Travel from the cast's start fraction toward the projected impact,
            -- driven by the cast's own progress (0 -> 1) over the main bar. The
            -- fraction is computed by the weave engine; fall back to raw cast
            -- progress only when it is unknown.
            local travelFraction = info.sparkFraction
            if type(travelFraction) ~= "number" then
                travelFraction = math.max(0, math.min(info.castProgress or 0, 1))
            end
            sparkPos = (type(travelFraction) == "number" and travelFraction or 0) * barWidth
            -- Breakpoint icons stay anchored at markerPos so the player can see
            -- the target cutoff window they needed to cast before.
        end

        if sparkPos < 0 then
            sparkPos = 0
        elseif sparkPos > (barWidth or sparkPos) then
            sparkPos = barWidth
        end

        -- MH spark (overlay overtop of the main bar)
        if ns.weaveSpark._sstPtX ~= sparkPos or ns.weaveSpark._sstPtRel ~= ns.mhBar then
            ns.weaveSpark._sstPtX = sparkPos
            ns.weaveSpark._sstPtRel = ns.mhBar
            ns.weaveSpark:ClearAllPoints()
            ns.weaveSpark:SetPoint("CENTER", ns.mhBar, "LEFT", sparkPos, 0)
        end
        ApplyWeaveSparkTexture(
            ns.weaveSpark, nil, sparkFallbackTexture, sparkVisualWidth, sparkVisualHeight, sparkAlpha, sparkColor
        )
        ns.weaveSpark:SetShown(showSpark)

        -- OH spark (mirrors MH spark when dual-wielding)
        ---@type Texture?
        local sparkOH = ns.weaveSparkOH
        if sparkOH then
            local ohSparkHeight = math.max(1, math.min(sparkHeight, (ns.ohBar and ns.ohBar:GetHeight()) or sparkHeight))
            if sparkOH._sstPtX ~= sparkPos or sparkOH._sstPtRel ~= ns.ohBar then
                sparkOH._sstPtX = sparkPos
                sparkOH._sstPtRel = ns.ohBar
                sparkOH:ClearAllPoints()
                sparkOH:SetPoint("CENTER", ns.ohBar, "LEFT", sparkPos, 0)
            end
            ApplyWeaveSparkTexture(
                sparkOH, nil, sparkFallbackTexture, sparkVisualWidth, ohSparkHeight, sparkAlpha, sparkColor
            )
            sparkOH:SetShown(showSpark and hasOffHand)
        end

        -- Top triangle / icon: always above MH bar at the breakpoint location
        if ns.weaveTriangleTop._sstPtX ~= markerPos or ns.weaveTriangleTop._sstPtY ~= triangleGap or ns.weaveTriangleTop._sstPtRel ~= barAnchor then
            ns.weaveTriangleTop._sstPtX = markerPos
            ns.weaveTriangleTop._sstPtY = triangleGap
            ns.weaveTriangleTop._sstPtRel = barAnchor
            ns.weaveTriangleTop:ClearAllPoints()
            ns.weaveTriangleTop:SetPoint("BOTTOM", barAnchor, "TOPLEFT", markerPos, triangleGap)
        end
        ApplyWeaveMarkerTexture(
            ns.weaveTriangleTop, iconTexture, topFallbackTexture, triangleSize, triangleAlpha, color
        )
        ns.weaveTriangleTop:SetShown(markerKnown)

        -- Bottom triangle / icon: below OH when visible, below MH otherwise at the breakpoint location
        local bottomAnchor = hasOffHand and ns.ohBar and GetOverlayParent(ns.ohBar) or barAnchor
        if ns.weaveTriangleBottom._sstPtX ~= markerPos or ns.weaveTriangleBottom._sstPtY ~= -triangleGap or ns.weaveTriangleBottom._sstPtRel ~= bottomAnchor then
            ns.weaveTriangleBottom._sstPtX = markerPos
            ns.weaveTriangleBottom._sstPtY = -triangleGap
            ns.weaveTriangleBottom._sstPtRel = bottomAnchor
            ns.weaveTriangleBottom:ClearAllPoints()
            ns.weaveTriangleBottom:SetPoint("TOP", bottomAnchor, "BOTTOMLEFT", markerPos, -triangleGap)
        end
        ApplyWeaveMarkerTexture(
            ns.weaveTriangleBottom, iconTexture, bottomFallbackTexture, triangleSize, triangleAlpha, color
        )
        ns.weaveTriangleBottom:SetShown(markerKnown)
        if ns.weaveMarker then
            ns.weaveMarker:SetShown(showSpark)
        end
    end

    local LIGHTNING_SHIELD_RECT_WIDTH = 5
    local LIGHTNING_SHIELD_RECT_GAP = 1
    local LIGHTNING_SHIELD_NUM_RECTS = 3
    local LIGHTNING_SHIELD_BAR_GAP_DEFAULT = 6

    ns.OnBarsCreated = function()
        if not ns.mhBar then
            return
        end
        if ns.weaveSpark and ns.weaveTriangleTop and ns.weaveTriangleBottom and ns.shamanLightningContainer
            and ns.shamanLightningRects then
            return
        end

        local barParent = GetOverlayParent(ns.mhBar)
        if not barParent then return end
        local weaveOverlayFrame = CreateFrame("Frame", nil, barParent)
        weaveOverlayFrame:SetAllPoints(barParent)
        weaveOverlayFrame:SetFrameStrata(barParent:GetFrameStrata())
        weaveOverlayFrame:SetFrameLevel((ns.SafeNumber(barParent:GetFrameLevel()) or 0) + 6)
        weaveOverlayFrame:EnableMouse(false)

        -- Weave spark uses a dedicated overlay frame above the bars so it stays visible
        -- even when the bar fill / border draw layers are raised.
        local weaveSpark = weaveOverlayFrame:CreateTexture(nil, "OVERLAY")
        weaveSpark:SetTexture(
            ns.GetWeaveSparkTexture and ns.GetWeaveSparkTexture()
            or "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_FullWhite"
        )
        weaveSpark:SetDrawLayer("OVERLAY", 7)
        weaveSpark:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
        weaveSpark:SetAlpha(ns.GetWeaveSparkAlpha and ns.GetWeaveSparkAlpha() or 0.95)
        weaveSpark:SetWidth(ns.GetWeaveSparkWidth and ns.GetWeaveSparkWidth() or 14)
        weaveSpark:SetHeight(
            math.max(
                1,
                math.min(
                    (ns.GetWeaveSparkHeight and ns.GetWeaveSparkHeight() or 30),
                    (ns.mhBar and ns.mhBar:GetHeight()) or (ns.BAR_HEIGHT or 30)
                )
            )
        )
        weaveSpark:SetPoint("CENTER", weaveOverlayFrame, "LEFT", 0, 0)

        local weaveTriangleTop = weaveOverlayFrame:CreateTexture(nil, "OVERLAY")
        weaveTriangleTop:SetTexture(
            ns.GetWeaveTriangleTopTexture and ns.GetWeaveTriangleTopTexture()
            or "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Arrow"
        )
        if ns.SetTextureLayerAboveBar then
            ns.SetTextureLayerAboveBar(
                weaveTriangleTop, ns.GetWeaveTriangleLayer and ns.GetWeaveTriangleLayer() or "OVERLAY",
                ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK"
            )
        else
            weaveTriangleTop:SetDrawLayer(ns.GetWeaveTriangleLayer and ns.GetWeaveTriangleLayer() or "OVERLAY", 7)
        end
        weaveTriangleTop:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
        weaveTriangleTop:SetAlpha(ns.GetWeaveTriangleAlpha and ns.GetWeaveTriangleAlpha() or 1)
        weaveTriangleTop:SetWidth(ns.GetWeaveTriangleSize and ns.GetWeaveTriangleSize() or 14)
        weaveTriangleTop:SetHeight(ns.GetWeaveTriangleSize and ns.GetWeaveTriangleSize() or 14)

        local weaveTriangleBottom = weaveOverlayFrame:CreateTexture(nil, "OVERLAY")
        weaveTriangleBottom:SetTexture(
            ns.GetWeaveTriangleBottomTexture and ns.GetWeaveTriangleBottomTexture()
            or "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Arrow"
        )
        if ns.SetTextureLayerAboveBar then
            ns.SetTextureLayerAboveBar(
                weaveTriangleBottom, ns.GetWeaveTriangleLayer and ns.GetWeaveTriangleLayer() or "OVERLAY",
                ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK"
            )
        else
            weaveTriangleBottom:SetDrawLayer(ns.GetWeaveTriangleLayer and ns.GetWeaveTriangleLayer() or "OVERLAY", 7)
        end
        weaveTriangleBottom:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
        weaveTriangleBottom:SetAlpha(ns.GetWeaveTriangleAlpha and ns.GetWeaveTriangleAlpha() or 1)
        weaveTriangleBottom:SetWidth(ns.GetWeaveTriangleSize and ns.GetWeaveTriangleSize() or 14)
        weaveTriangleBottom:SetHeight(ns.GetWeaveTriangleSize and ns.GetWeaveTriangleSize() or 14)

        -- OH spark: mirrors MH spark when dual-wielding
        ---@type Texture?
        local weaveSparkOH = nil
        if ns.ohBar then
            local ohOverlayFrame = CreateFrame("Frame", nil, GetOverlayParent(ns.ohBar) or ns.ohBar)
            ohOverlayFrame:SetAllPoints(GetOverlayParent(ns.ohBar) or ns.ohBar)
            ohOverlayFrame:SetFrameStrata((GetOverlayParent(ns.ohBar) or ns.ohBar):GetFrameStrata())
            ohOverlayFrame:SetFrameLevel((ns.SafeNumber((GetOverlayParent(ns.ohBar) or ns.ohBar):GetFrameLevel()) or 0) +
                6)
            ohOverlayFrame:EnableMouse(false)

            weaveSparkOH = ohOverlayFrame:CreateTexture(nil, "OVERLAY")
            weaveSparkOH:SetTexture(
                ns.GetWeaveSparkTexture and ns.GetWeaveSparkTexture()
                or "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_FullWhite"
            )
            weaveSparkOH:SetDrawLayer("OVERLAY", 7)
            weaveSparkOH:SetBlendMode(ns.GetIndicatorBlendMode and ns.GetIndicatorBlendMode() or "ADD")
            weaveSparkOH:SetAlpha(ns.GetWeaveSparkAlpha and ns.GetWeaveSparkAlpha() or 0.95)
            weaveSparkOH:SetWidth(ns.GetWeaveSparkWidth and ns.GetWeaveSparkWidth() or 14)
            weaveSparkOH:SetHeight(
                math.max(
                    1,
                    math.min(
                        (ns.GetWeaveSparkHeight and ns.GetWeaveSparkHeight() or 30),
                        (ns.ohBar and ns.ohBar:GetHeight()) or (ns.BAR_HEIGHT or 30)
                    )
                )
            )
            weaveSparkOH:SetPoint("CENTER", ohOverlayFrame, "LEFT", 0, 0)
            weaveSparkOH:Hide()
        end

        weaveSpark:Hide()
        weaveTriangleTop:Hide()
        weaveTriangleBottom:Hide()

        ns.weaveSpark = weaveSpark
        ns.weaveSparkOH = weaveSparkOH
        ns.weaveTriangleTop = weaveTriangleTop
        ns.weaveTriangleBottom = weaveTriangleBottom
        ns.weaveMarker = weaveSpark

        -- Lightning Shield / Water Shield charge tracker: 3 thin vertical rects left of MH bar
        if not ns.shamanLightningContainer then
            local shieldParent = GetOverlayParent(ns.mhBar) or UIParent
            local shieldContainer = CreateFrame("Frame", nil, shieldParent)
            shieldContainer:SetWidth(1)
            shieldContainer:SetHeight(1)
            shieldContainer:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
            shieldContainer:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 3)
            shieldContainer:EnableMouse(false)
            shieldContainer:Hide()

            local rects = {}
            for shieldIdx = 1, LIGHTNING_SHIELD_NUM_RECTS do
                local rect = shieldContainer:CreateTexture(nil, "OVERLAY")
                rect:SetWidth(LIGHTNING_SHIELD_RECT_WIDTH)
                rect:SetHeight(1)
                if shieldIdx == 1 then
                    rect:SetPoint("LEFT", shieldContainer, "LEFT", 0, 0)
                else
                    rect:SetPoint("LEFT", rects[shieldIdx - 1], "RIGHT", LIGHTNING_SHIELD_RECT_GAP, 0)
                end
                rect:SetColorTexture(0.25, 0.72, 1.0, 0.9)
                rect:Hide()
                rects[shieldIdx] = rect
            end

            ns.shamanLightningContainer = shieldContainer
            ns.shamanLightningRects = rects
        end
    end

    -- Phase 2: Shaman Windfury ICD tracker — 3s internal cooldown bar
    local WINDFURY_BUFF_NAMES = { "Windfury Weapon", "Windfury" }
    local WINDFURY_BUFF_NAME_LOOKUP = {}
    for _, windfuryBuffName in ipairs(WINDFURY_BUFF_NAMES) do
        WINDFURY_BUFF_NAME_LOOKUP[windfuryBuffName] = true
    end
    local WINDFURY_BUFF_SPELL_IDS = {
        [8232] = true,
        [8233] = true,
        [8234] = true,
        [8235] = true,
        [16316] = true,
        [16317] = true,
        [25585] = true,
        [33757] = true
    }
    -- Windfury ICD window/duration: ns.GetWindfuryIcdSeconds() (family
    -- split, pending Era in-client verification). Tint buckets in
    -- UpdateShamanWindfuryIcd stay absolute: on a 1.5s window the red
    -- (>2s) band simply never shows, orange (>0.5s) still means waiting.
    local wfIcdBar = nil
    local wfLastSwingTime = 0
    local function PlayerHasWindfuryBuff()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.name and WINDFURY_BUFF_NAME_LOOKUP[aura.name] then
                    return true
                end

                if type(aura.spellId) == "number" and WINDFURY_BUFF_SPELL_IDS[aura.spellId] then
                    return true
                end
            end
            return false
        end
        if IsPlayerAuraDataSecret() then
            return false
        end
        for index = 1, 40 do
            local auraName, _, _, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end

            if WINDFURY_BUFF_NAME_LOOKUP[auraName] then
                return true
            end

            if type(auraSpellId) == "number" and WINDFURY_BUFF_SPELL_IDS[auraSpellId] then
                return true
            end
        end

        return false
    end

    local function GetLastMainHandSwingTime()
        local timer = ns.timers and ns.timers.mh
        local liveLastSwing = timer and timer.lastSwing
        if type(liveLastSwing) == "number" and liveLastSwing > 0 then
            wfLastSwingTime = liveLastSwing
        end

        if type(wfLastSwingTime) == "number" and wfLastSwingTime > 0 then
            return wfLastSwingTime
        end

        return nil
    end

    ns.UpdateShamanWindfuryIcd = function()
        if not ns.mhBar then return end
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not db or db.showShamanWindfuryIcd == false then
            if wfIcdBar then wfIcdBar:Hide() end
            return
        end
        if not wfIcdBar then
            wfIcdBar = CreateStatusBar(nil, ns.mhBar)
            wfIcdBar:SetSize(3, (ns.mhBar:GetHeight() or 15))
            wfIcdBar:SetPoint("LEFT", ns.mhBar, "RIGHT", -2, 0)
            wfIcdBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
            wfIcdBar:SetStatusBarColor(0, 1, 0, 0.85)
            wfIcdBar:SetMinMaxValues(0, ns.GetWindfuryIcdSeconds())
            wfIcdBar:SetValue(ns.GetWindfuryIcdSeconds())
            wfIcdBar:EnableMouse(false)
            local bg = wfIcdBar:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(0, 0, 0, 0.5)
            bg:SetAllPoints()
        end

        wfIcdBar:SetHeight((ns.mhBar:GetHeight() or 15))

        if not PlayerHasWindfuryBuff() then
            wfIcdBar:Hide()
            return
        end

        local lastSwingTime = GetLastMainHandSwingTime()
        if not lastSwingTime then
            wfIcdBar:Hide()
            return
        end

        local now = GetCurrentTime()
        local sinceLastSwing = math.max(now - lastSwingTime, 0)
        local icdSeconds = ns.GetWindfuryIcdSeconds()
        wfIcdBar:SetMinMaxValues(0, icdSeconds)
        local icdRemaining = math.max(icdSeconds - sinceLastSwing, 0)
        wfIcdBar:SetValue(icdRemaining)
        if icdRemaining > 2.0 then
            wfIcdBar:SetStatusBarColor(1, 0, 0, 0.85)    -- just procced, red
        elseif icdRemaining > 0.5 then
            wfIcdBar:SetStatusBarColor(1, 0.65, 0, 0.85) -- winding down, orange
        else
            wfIcdBar:SetStatusBarColor(0, 1, 0, 0.85)    -- ready, green
        end
        wfIcdBar:Show()
    end

    local FLAME_SHOCK_BAR_HEIGHT = 8
    local FLAME_SHOCK_FALLBACK_DURATION = 12
    local FLAME_SHOCK_GLOW_WINDOW = 4
    local flameShockBar = nil
    local nextFlameShockUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetFlameShockGlow(bar, remaining)
        if not bar then
            return
        end

        local glowBorder = bar.glowBorder
        if not glowBorder then
            return
        end

        local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= FLAME_SHOCK_GLOW_WINDOW
        for _, edge in ipairs(glowBorder) do
            if shouldGlow then
                edge:Show()
            else
                edge:Hide()
            end
        end
    end

    local function EnsureFlameShockBar()
        if flameShockBar then
            return flameShockBar
        end

        if not ns.mhBar then
            return nil
        end

        flameShockBar = CreateStatusBar(nil, ns.mhBar)
        -- All static setup is done once at creation and never touched again
        -- at runtime. Per-frame updates in UpdateShamanFlameShockBar only
        -- modify SetMinMaxValues, SetValue, glow Show/Hide, and the label
        -- text.  Eliminating per-frame ClearAllPoints / SetPoint /
        -- SetStatusBarTexture / SetColorTexture on glow edges fixes the
        -- visible flash these calls cause on Classic/TBC's rendering path.
        flameShockBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        flameShockBar:SetStatusBarColor(1.0, 0.35, 0.10, 0.90)
        flameShockBar:SetMinMaxValues(0, 1)
        flameShockBar:SetValue(0)
        flameShockBar:SetHeight(FLAME_SHOCK_BAR_HEIGHT)
        flameShockBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        flameShockBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        flameShockBar:EnableMouse(false)

        local bg = flameShockBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        flameShockBar.backgroundTexture = bg

        local glowBorder = {}
        -- Glow edges use the final steady alpha at creation time so
        -- SetFlameShockGlow only calls Show/Hide, never SetColorTexture.
        local glowTop = flameShockBar:CreateTexture(nil, "OVERLAY")
        glowTop:SetPoint("TOPLEFT", flameShockBar, "TOPLEFT", -1, 1)
        glowTop:SetPoint("TOPRIGHT", flameShockBar, "TOPRIGHT", 1, 1)
        glowTop:SetHeight(1)
        glowTop:SetColorTexture(1.0, 0.45, 0.08, 0.85)
        glowTop:Hide()
        glowBorder[#glowBorder + 1] = glowTop

        local glowBottom = flameShockBar:CreateTexture(nil, "OVERLAY")
        glowBottom:SetPoint("BOTTOMLEFT", flameShockBar, "BOTTOMLEFT", -1, -1)
        glowBottom:SetPoint("BOTTOMRIGHT", flameShockBar, "BOTTOMRIGHT", 1, -1)
        glowBottom:SetHeight(1)
        glowBottom:SetColorTexture(1.0, 0.45, 0.08, 0.85)
        glowBottom:Hide()
        glowBorder[#glowBorder + 1] = glowBottom

        local glowLeft = flameShockBar:CreateTexture(nil, "OVERLAY")
        glowLeft:SetPoint("TOPLEFT", flameShockBar, "TOPLEFT", -1, 1)
        glowLeft:SetPoint("BOTTOMLEFT", flameShockBar, "BOTTOMLEFT", -1, -1)
        glowLeft:SetWidth(1)
        glowLeft:SetColorTexture(1.0, 0.45, 0.08, 0.85)
        glowLeft:Hide()
        glowBorder[#glowBorder + 1] = glowLeft

        local glowRight = flameShockBar:CreateTexture(nil, "OVERLAY")
        glowRight:SetPoint("TOPRIGHT", flameShockBar, "TOPRIGHT", 1, 1)
        glowRight:SetPoint("BOTTOMRIGHT", flameShockBar, "BOTTOMRIGHT", 1, -1)
        glowRight:SetWidth(1)
        glowRight:SetColorTexture(1.0, 0.45, 0.08, 0.85)
        glowRight:Hide()
        glowBorder[#glowBorder + 1] = glowRight

        flameShockBar.glowBorder = glowBorder

        -- Spell icon (left side)
        local fsIcon = flameShockBar:CreateTexture(nil, "OVERLAY")
        fsIcon:SetSize(FLAME_SHOCK_BAR_HEIGHT, FLAME_SHOCK_BAR_HEIGHT)
        fsIcon:SetPoint("RIGHT", flameShockBar, "LEFT", -2, 0)
        fsIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local fsTexPath = GetSpellTexture and GetSpellTexture(8050)
        if fsTexPath then fsIcon:SetTexture(fsTexPath) end
        flameShockBar.icon = fsIcon

        local label = flameShockBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", flameShockBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("FS")
        flameShockBar.label = label

        flameShockBar:Hide()
        ns.shamanFlameShockBar = flameShockBar
        return flameShockBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetFlameShockData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isFlameShock = false
            if type(auraSpellId) == "number" and ns.SHAMAN_FLAME_SHOCK_IDS and ns.SHAMAN_FLAME_SHOCK_IDS[auraSpellId] then
                isFlameShock = true
            elseif auraName == ns.SHAMAN_FLAME_SHOCK_NAME then
                isFlameShock = true
            end

            if isFlameShock and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end

        return nil
    end

    ---@param force boolean?
    local function UpdateShamanFlameShockBar(force)
        local now = GetCurrentTime()
        if not force and now < nextFlameShockUpdateAt then
            return
        end
        nextFlameShockUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showShamanFlameShockBar == false then
            if flameShockBar then
                flameShockBar:Hide()
            end
            return
        end

        local bar = EnsureFlameShockBar()
        if not bar or not ns.mhBar then
            return
        end

        if not UnitExists or not UnitExists("target") or (UnitCanAttack and not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetFlameShockData(force)
        if not duration and not expirationTime then
            SetFlameShockGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = FLAME_SHOCK_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetFlameShockGlow(bar, remaining)
        -- Update the countdown label each frame. Matches the RapidFire /
        -- AdrenalineRush whole-second countdown pattern (no prefix, just
        -- the remaining seconds as a rounded whole number).
        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end
        if bar.icon and bar.icon.SetTexture then
            local texPath = GetSpellTexture and GetSpellTexture(8050)
            if texPath then bar.icon:SetTexture(texPath) end
        end
        bar:Show()
    end

    ---@param force boolean?
    function ns.UpdateShamanFlameShockBar(force)
        UpdateShamanFlameShockBar(force == true)
    end

    local WATER_SHIELD_OVERRIDE_COLOR = { r = 0.50, g = 0.80, b = 1.0, a = 0.90 }

    -- Stack count as the shield scan reports it: a positive number or nil.
    -- The count comes from the same aura tuple as the name match, never from
    -- a separate read at a possibly stale index.
    ---@param count number?
    ---@return number?
    local function NormalizeShieldCount(count)
        if type(count) == "number" and count > 0 then
            return count
        end
        return nil
    end

    ---@return string?, number?, boolean, number?, number?
    local function IsLightningShieldActive()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for index, aura in iter do
                local auraName, auraSpellId = aura.name, aura.spellId
                local auraCount = NormalizeShieldCount(aura.count)

                if type(auraSpellId) == "number" and ns.SHAMAN_LIGHTNING_SHIELD_IDS
                    and ns.SHAMAN_LIGHTNING_SHIELD_IDS[auraSpellId] then
                    return auraName, auraSpellId, true, index, auraCount
                end
                if type(auraSpellId) == "number" and ns.SHAMAN_WATER_SHIELD_IDS and ns.SHAMAN_WATER_SHIELD_IDS[auraSpellId] then
                    return auraName, auraSpellId, false, index, auraCount
                end
                if auraName and ns.SHAMAN_LIGHTNING_SHIELD_NAMES and ns.SHAMAN_LIGHTNING_SHIELD_NAMES[auraName] then
                    return auraName, auraSpellId, true, index, auraCount
                end
                if auraName and ns.SHAMAN_WATER_SHIELD_NAMES and ns.SHAMAN_WATER_SHIELD_NAMES[auraName] then
                    return auraName, auraSpellId, false, index, auraCount
                end
                -- Last-resort case-insensitive match on the English literals. Only
                -- reached once the spell-ID and exact-name tables have both failed,
                -- so the :lower() allocation is no longer paid for every one of the
                -- 40 aura slots on the common (shield present) path.
                local normalizedAuraName = type(auraName) == "string" and auraName:lower() or nil
                if normalizedAuraName == "lightning shield" then
                    return auraName, auraSpellId, true, index, auraCount
                end
                if normalizedAuraName == "water shield" or normalizedAuraName == "mana shield" then
                    return auraName, auraSpellId, false, index, auraCount
                end
            end
            return nil, nil, false, nil, nil
        end
        if IsPlayerAuraDataSecret() then
            return nil, nil, false, nil, nil
        end
        for index = 1, 40 do
            local auraName, _, _, auraSpellId, count = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end
            local auraCount = NormalizeShieldCount(count)

            if type(auraSpellId) == "number" and ns.SHAMAN_LIGHTNING_SHIELD_IDS
                and ns.SHAMAN_LIGHTNING_SHIELD_IDS[auraSpellId] then
                return auraName, auraSpellId, true, index, auraCount
            end
            if type(auraSpellId) == "number" and ns.SHAMAN_WATER_SHIELD_IDS and ns.SHAMAN_WATER_SHIELD_IDS[auraSpellId] then
                return auraName, auraSpellId, false, index, auraCount
            end
            if ns.SHAMAN_LIGHTNING_SHIELD_NAMES and ns.SHAMAN_LIGHTNING_SHIELD_NAMES[auraName] then
                return auraName, auraSpellId, true, index, auraCount
            end
            if ns.SHAMAN_WATER_SHIELD_NAMES and ns.SHAMAN_WATER_SHIELD_NAMES[auraName] then
                return auraName, auraSpellId, false, index, auraCount
            end
            -- Last-resort case-insensitive match on the English literals. Only
            -- reached once the spell-ID and exact-name tables have both failed,
            -- so the :lower() allocation is no longer paid for every one of the
            -- 40 aura slots on the common (shield present) path.
            local normalizedAuraName = type(auraName) == "string" and auraName:lower() or nil
            if normalizedAuraName == "lightning shield" then
                return auraName, auraSpellId, true, index, auraCount
            end
            if normalizedAuraName == "water shield" or normalizedAuraName == "mana shield" then
                return auraName, auraSpellId, false, index, auraCount
            end
        end
        return nil, nil, false, nil, nil
    end

    local lsScanAt = -1
    ---@type string?
    local lsScanName = nil
    ---@type boolean?
    local lsScanLightning = nil
    ---@type number?
    local lsScanIndex = nil
    ---@type number?
    local lsScanCount = nil
    ---@param force boolean?
    ---@return string?, boolean?, number?, number?
    local function GetLightningShieldScan(force)
        local now = GetCurrentTime()
        local lsScanAge = now - lsScanAt
        if force ~= true and lsScanAt >= 0 and lsScanAge >= 0 and lsScanAge < 0.05 then
            return lsScanName, lsScanLightning, lsScanIndex, lsScanCount
        end
        -- The charge count comes from the same scan that found the aura, so it
        -- can never be read from a different aura at a stale index.
        local shieldName, _, isLightning, auraIndex, count = IsLightningShieldActive()
        lsScanName, lsScanLightning, lsScanIndex, lsScanCount = shieldName, isLightning, auraIndex, count
        lsScanAt = now
        return shieldName, isLightning, auraIndex, count
    end

    ---@param force boolean?
    local function UpdateLightningShieldVisual(force)
        if (not ns.shamanLightningContainer or not ns.shamanLightningRects) and ns.OnBarsCreated then
            ns.OnBarsCreated()
        end

        if not ns.shamanLightningContainer or not ns.shamanLightningRects then
            return
        end

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db.showShamanLightningTracker == false then
            ns.shamanLightningContainer:Hide()
            return
        end

        if not ns.mhBar or (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            ns.shamanLightningContainer:Hide()
            return
        end

        local shieldName, isLightning, auraIndex, cachedChargeCount = GetLightningShieldScan(force)
        if not shieldName or not auraIndex then
            ns.shamanLightningContainer:Hide()
            return
        end

        local chargeCount = cachedChargeCount
        if not chargeCount then
            chargeCount = 3
        end

        -- Determine color: Water Shield always light blue, Lightning Shield uses swatch
        local rectColor
        if not isLightning then
            rectColor = WATER_SHIELD_OVERRIDE_COLOR
        else
            rectColor = ns.GetBarColor and ns.GetBarColor("shamanLightningShield")
            if not rectColor then
                local defaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors
                rectColor = defaults and defaults.shamanLightningShield or WATER_SHIELD_OVERRIDE_COLOR
            end
        end

        -- Size the rectangles to match the visible melee stack height.
        -- Single-bar mode: MH height.
        -- Dual-wield mode: MH + OH + the 2px inter-bar gap.
        local mhHeight = (ns.mhBar and ns.mhBar:GetHeight()) or ns.BAR_HEIGHT or 15
        local ohVisible = ns.ohBar and ns.ohBar:IsShown() and (ns.SafeNumber(ns.ohBar:GetAlpha()) or 0) > 0
        local ohHeight = ns.ohBar and ohVisible and ns.ohBar:GetHeight() or 0
        local hasOffHand = ohVisible and ohHeight > 0
        local rectHeight = mhHeight
        if hasOffHand then
            local offHandGap = 2
            rectHeight = mhHeight + offHandGap + ohHeight
        end

        -- Container spans all 3 rects + gaps horizontally
        local totalWidth = LIGHTNING_SHIELD_NUM_RECTS * LIGHTNING_SHIELD_RECT_WIDTH
            + (LIGHTNING_SHIELD_NUM_RECTS - 1) * LIGHTNING_SHIELD_RECT_GAP
        ns.shamanLightningContainer:SetSize(totalWidth, rectHeight)

        -- Update each rect: filled color or dimmed alpha
        local dimAlpha = 0.20
        for i = 1, LIGHTNING_SHIELD_NUM_RECTS do
            local rect = ns.shamanLightningRects[i]
            if rect then
                local filled = i <= chargeCount
                rect:SetHeight(rectHeight)
                rect:SetColorTexture(
                    rectColor.r or 0.25, rectColor.g or 0.72, rectColor.b or 1.0,
                    filled and (rectColor.a or 0.9) or dimAlpha
                )
                rect:Show()
            end
        end

        local trackerGap = tonumber(db.shamanLightningTrackerGap)
        if not trackerGap then
            trackerGap = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.shamanLightningTrackerGap)
                or LIGHTNING_SHIELD_BAR_GAP_DEFAULT
        end
        trackerGap = math.max(0, math.min(trackerGap, 40))

        -- Position: left of the MH/OH bar stack
        ns.shamanLightningContainer:ClearAllPoints()
        if hasOffHand then
            ns.shamanLightningContainer:SetPoint("TOPRIGHT", ns.mhBar, "TOPLEFT", -trackerGap, 0)
        else
            ns.shamanLightningContainer:SetPoint("RIGHT", ns.mhBar, "LEFT", -trackerGap, 0)
        end

        ns.shamanLightningContainer:Show()
    end

    ns.UpdateLightningShieldVisual = UpdateLightningShieldVisual

    -- ============================================================
    -- Phase 4: Shaman CD/Buff Duration Icon Group (configurable via shamanBuffIconSize)
    -- ============================================================
    -- v0.4.0: Lightning/Water Shield moved to the Class Utility row
    -- (ns.CLASS_UTILITY_SPELLS); Rockbiter/Windfury Weapon are weapon
    -- imbues, not auras, and now show on the enchant-presence widget.
    local SHAMAN_TRACKED_SPELLS = {
        { spellId = 30823, name = "Shamanistic Rage",      label = "SR",     kind = "buff" },
        { spellId = 32182, name = "Heroism",               label = "Hero",   kind = "buff" },
        { spellId = 17364, name = "Stormstrike",           label = "SS",     kind = "cd" },
        { spellId = 16280, name = "Flurry",                label = "Flurry", kind = "buff" },
        { spellId = 29180, name = "Elemental Devastation", label = "ED",     kind = "buff" },
        { spellId = 2825,  name = "Bloodlust",             label = "BL",     kind = "buff" },
    }
    -- Shaman racial buffs
    local SHAMAN_RACIAL_SPELLS = {
        { spellId = 20572, name = "Blood Fury",        label = "BF", kind = "buff" },
        { spellId = 26297, name = "Berserking",        label = "BZ", kind = "buff" },
        { spellId = 28880, name = "Gift of the Naaru", label = "GN", kind = "buff" },
        { spellId = 20549, name = "War Stomp",         label = "WS", kind = "cd" },
    }
    MergeTrackedSpells(SHAMAN_TRACKED_SPELLS, SHAMAN_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.SHAMAN then
        MergeTrackedSpells(SHAMAN_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.SHAMAN)
    end

    local shamanBuffIcons = {}
    local SHAMAN_BUFF_UPDATE_INTERVAL = 0.15
    local SHAMAN_BUFF_ICON_GAP = 3

    local function GetShamanSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, false)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras (debuffs like Stormstrike)
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                        GetHarmfulAuraData(
                            "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            -- Filter out GCD (1.5s) from real cooldowns
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        return nil, nil, nil
    end

    local function CreateShamanBuffIcons()
        if #shamanBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.shamanBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(SHAMAN_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(shamanBuffIcons, icon)
        end
    end

    local shamanBuffContext = {
        createIcons = CreateShamanBuffIcons,
        icons = shamanBuffIcons,
        spells = SHAMAN_TRACKED_SPELLS,
        getRemaining = GetShamanSpellRemaining,
        toggleKey = "showShamanBuffIcons",
        sizeKey = "shamanBuffIconSize",
        interval = SHAMAN_BUFF_UPDATE_INTERVAL,
        gap = SHAMAN_BUFF_ICON_GAP,
        timer = 0,
        debuffBars = {},
        debuffCount = 1,
        fillDebuffBars = function(bars)
            bars[1] = flameShockBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdateShamanBuffIcons(elapsed)
        RenderTrackedBuffIcons(shamanBuffContext, elapsed)
    end

    -- Register Shaman OnUpdate hook (weave + flame shock + flurry + shields)
    -- Hoisted debuff-bar list: RestackDebuffBars() runs every frame and a fresh
    -- literal there is a per-frame table allocation. flameShockBar is created
    -- lazily by its Ensure helper behind its config toggle, so the slot is
    -- re-read EVERY frame (never latched) and can pick the bar up whenever it
    -- is actually created.
    local SHAMAN_RESTACK_COUNT = 1
    local shamanRestackBars = {}
    ns.RegisterNamedOnUpdateHook("shaman", function(elapsed)
        if not ns._shamanHookLive then return end
        UpdateWeaveVisuals()
        UpdateShamanFlameShockBar(false)
        UpdateWeaponEnchantIcons()
        UpdateTotemIcons()
        UpdateLightningShieldVisual()
        -- Restack all visible debuff bars above MH dynamically
        shamanRestackBars[1] = flameShockBar
        RestackDebuffBars(shamanRestackBars, ns.mhBar, nil, SHAMAN_RESTACK_COUNT)
        if ns.UpdateShamanPowerBar then
            ns.UpdateShamanPowerBar()
        end
        if ns.UpdateShamanBuffIcons then ns.UpdateShamanBuffIcons(elapsed) end
    end)

    ---@param fn fun()
    local function SafeInitCall(fn)
        if type(fn) ~= "function" then
            return
        end
        pcall(fn)
    end

    SafeInitCall(UpdateWeaveVisuals)
    SafeInitCall(function()
        UpdateShamanFlameShockBar(true)
    end)
    ns.UpdateShamanPowerBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
    -- Only reached when setup completed without throwing: release the guard so the
    -- hook registered above starts running. Any failure aborts before this line and
    -- the flag stays false, leaving the already-registered hook inert.
    ns._shamanHookLive = true
end

local function SetupDruid()
    ---@type (fun(spell: number|string):boolean)?
    local IsCurrentSpell = rawget(_G, "IsCurrentSpell")
    local DRUID_ENERGY_TICK_DURATION = 2.0
    local DRUID_ENERGY_TICK_GAP = 2
    if not IsCurrentSpell then
        if C_Spell and C_Spell.IsCurrentSpell then
            IsCurrentSpell = C_Spell.IsCurrentSpell
        end
    end
    -- Resolved once at Setup scope: spell names are static after load and
    -- FindCurrentQueuedSpell() runs from the core render hook every frame.
    -- Same pattern the Hunter uses for its Raptor Strike name.
    local DRUID_MAUL_NAME = ns.GetSpellInfo and ns.GetSpellInfo(6807) or nil
    local nextDruidQueuePollAt = 0
    local DRUID_QUEUE_POLL_INTERVAL = 0.05

    local function GetDruidFormLabel()
        -- UnitPowerType's first return can be secret on restricted clients;
        -- never compare it raw.
        local powerType = type(UnitPowerType) == "function" and ns.SafeNumber(UnitPowerType("player")) or nil
        if powerType == 3 then
            return "Cat"
        elseif powerType == 1 then
            return "Bear"
        end
        return "Caster"
    end

    local function IsDruidCatFormActive()
        return type(UnitPowerType) == "function" and ns.SafeNumber(UnitPowerType("player")) == 3
    end

    ---@param delta number?
    local function IsLikelyNaturalDruidEnergyGain(delta)
        return type(delta) == "number" and delta >= 19 and delta <= 22
    end

    local function GetDruidEnergyTickColor()
        return ns.GetBarColor and ns.GetBarColor("druidEnergyTick") or { r = 1.0, g = 0.82, b = 0.18, a = 1 }
    end

    local function ApplyDruidEnergyTickColor()
        local tickBar = ns.druidEnergyTickBar
        if not tickBar then
            return
        end

        local tickColor = GetDruidEnergyTickColor()
        local r = tickColor.r or 1.0
        local g = tickColor.g or 0.82
        local b = tickColor.b or 0.18
        local a = tickColor.a or 1
        if tickBar._lastColorR == r and tickBar._lastColorG == g and tickBar._lastColorB == b and tickBar._lastColorA == a then
            return
        end
        tickBar._lastColorR = r
        tickBar._lastColorG = g
        tickBar._lastColorB = b
        tickBar._lastColorA = a
        tickBar:SetStatusBarColor(r, g, b, a)
    end

    ---@param spellSet table<number|string, boolean>?
    ---@return number|string?
    local function FindCurrentQueuedSpell(spellSet)
        if not IsCurrentSpell or not spellSet then
            return nil
        end

        local maulName = DRUID_MAUL_NAME
        if maulName and spellSet == ns.DRUID_MAUL_SPELLS and IsCurrentSpell(maulName) then
            return maulName
        end

        for key in pairs(spellSet) do
            if type(key) == "number" and IsCurrentSpell(key) then
                return key
            end
        end

        return nil
    end

    local function RestoreMainHandColor()
        if not ns.mhBar then
            return
        end

        local c = ns.mhBarBaseColor or (ns.GetBarColor and ns.GetBarColor("mh"))
        if c then
            ns.mhBar:SetStatusBarColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
        else
            ns.mhBar:SetStatusBarColor(0, 0, 0, 1)
        end
    end

    ---@param force boolean?
    local function UpdateDruidQueueTint(force)
        if ns.playerClass ~= "DRUID" or not ns.mhBar then
            return
        end

        -- Throttled to 20Hz (same cadence as the Hunter queue tint): this runs
        -- from the core render hook every frame and each pass costs an
        -- IsCurrentSpell probe plus a status-bar colour write.
        if not force then
            local now = GetCurrentTime()
            if now < nextDruidQueuePollAt then
                return
            end
            nextDruidQueuePollAt = now + DRUID_QUEUE_POLL_INTERVAL
        else
            nextDruidQueuePollAt = 0
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        local queuedSpellId = FindCurrentQueuedSpell(ns.DRUID_MAUL_SPELLS)
        if queuedSpellId then
            ns.druidQueuedMeleeSpell = queuedSpellId
            local tintToken = "dm" .. tostring(queuedSpellId) .. ":" .. tostring(alpha)
            if ns.mhBar._sstQueueTintToken ~= tintToken then
                ns.mhBar._sstQueueTintToken = tintToken
                ns.mhBar:SetStatusBarColor(DRUID_MAUL_TINT.r, DRUID_MAUL_TINT.g, DRUID_MAUL_TINT.b, alpha) -- Maul: bear yellow
            end
            return
        end

        if ns.druidQueuedMeleeSpell then
            ns.druidQueuedMeleeSpell = nil
            ns.mhBar._sstQueueTintToken = nil
            RestoreMainHandColor()
        end
    end

    ns.UpdateDruidQueueTint = UpdateDruidQueueTint
    ns.IsDruidCatFormActive = IsDruidCatFormActive

    -- Shred countdown + target time-to-die (Feral). Shred cost resolves
    -- once via C_Spell.GetSpellPowerCost (5221) with a 40 fallback; energy
    -- regenerates 20 per 2s, so seconds-to-shred = deficit / 10. TTD is an
    -- EMA of observed target HP loss, reset on target change.
    ---@type SSTBuffIcon?
    local druidShredIcon = nil
    local druidShredCostCached = nil

    local function EnsureDruidShredTexts()
        if druidShredIcon or not ns.mhBar then return end
        -- Icon cue, not text: desaturated Shred icon with a filling sweep
        -- while energy is short; full-color + gold glow when affordable.
        druidShredIcon = CreateFrame("Frame", nil, ns.mhBar) --[[@as SSTBuffIcon]]
        druidShredIcon:SetSize(18, 18)
        druidShredIcon:EnableMouse(false)
        druidShredIcon:SetPoint("TOPLEFT", ns.mhBar, "TOPRIGHT", 3, 2)
        druidShredIcon.texture = druidShredIcon:CreateTexture(nil, "ARTWORK")
        druidShredIcon.texture:SetAllPoints()
        druidShredIcon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        ---@type (fun(spell: number|string):number)?
        local getTex = rawget(_G, "GetSpellTexture")
        if type(getTex) == "function" then
            local ok, tex = pcall(getTex, "Shred")
            if ok and tex ~= nil then
                druidShredIcon.texture:SetTexture(tex)
            end
        end
        druidShredIcon.cooldown = CreateFrame("Cooldown", nil, druidShredIcon)
        druidShredIcon.cooldown:SetAllPoints()
        druidShredIcon.cooldown:SetHideCountdownNumbers(true)
        druidShredIcon.glowEdges = {}
        for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
            local edge = druidShredIcon:CreateTexture(nil, "OVERLAY", nil, 7)
            edge:SetBlendMode("ADD")
            if side == "TOP" then
                edge:SetPoint("TOPLEFT", -1, 1); edge:SetPoint("TOPRIGHT", 1, 1); edge:SetHeight(1)
            elseif side == "BOTTOM" then
                edge:SetPoint("BOTTOMLEFT", -1, -1); edge:SetPoint("BOTTOMRIGHT", 1, -1); edge:SetHeight(1)
            elseif side == "LEFT" then
                edge:SetPoint("TOPLEFT", -1, 1); edge:SetPoint("BOTTOMLEFT", -1, -1); edge:SetWidth(1)
            else
                edge:SetPoint("TOPRIGHT", 1, 1); edge:SetPoint("BOTTOMRIGHT", 1, -1); edge:SetWidth(1)
            end
            edge:SetColorTexture(1.0, 0.85, 0.25, 0)
            druidShredIcon.glowEdges[side] = edge
        end
        druidShredIcon:Hide()
    end

    local function GetDruidShredCost()
        if druidShredCostCached ~= nil then return druidShredCostCached end
        local cost = 40
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        if type(cSpell) == "table" and type(cSpell.GetSpellPowerCost) == "function" then
            local ok, costs = pcall(cSpell.GetSpellPowerCost, "Shred")
            if ok and type(costs) == "table" and type(costs[1]) == "table" then
                local resolved = ns.SafeNumber(costs[1].cost)
                if resolved ~= nil and resolved > 0 then cost = resolved end
            end
        end
        druidShredCostCached = cost
        return cost
    end

    local nextDruidShredRefreshAt = 0
    local function UpdateDruidShredCountdown()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local shredNow = GetCurrentTime()
        if shredNow < nextDruidShredRefreshAt then return end
        nextDruidShredRefreshAt = shredNow + 0.05
        EnsureDruidShredTexts()
        if not druidShredIcon then return end
        -- Anchor-based remaining time (SwedgeTimer druid_energy
        -- get_time_to_energy_cost math) painted as a filling sweep on the
        -- Shred icon. There is NO energy tick on WoW Forever (continuous
        -- regen; SST's tick bar is already Forever-gated), so the icon
        -- hides there instead of faking tick math. Unreadable reads hide.
        if (db and db.showDruidShredCountdown == false) or ns.isForever == true
            or not IsDruidCatFormActive() then
            druidShredIcon:Hide()
        else
            local energy = nil
            if type(UnitPower) == "function" then
                local ok, value = pcall(UnitPower, "player", 3)
                if ok then energy = ns.SafeNumber(value) end
            end
            local cost = GetDruidShredCost()
            local anchor = ns.SafeNumber(ns.druidEnergyTickStartTime)
            local remaining = nil
            local sweepTicks = nil
            local affordable = false
            if energy ~= nil and cost ~= nil and cost > 0 then
                if energy >= cost then
                    affordable = true
                elseif anchor ~= nil then
                    local deficit = cost - energy
                    local ticks = math.ceil(deficit / 20)
                    sweepTicks = ticks
                    local sinceTick = (GetCurrentTime() - anchor) % DRUID_ENERGY_TICK_DURATION
                    if sinceTick < 0 then sinceTick = 0 end
                    remaining = (DRUID_ENERGY_TICK_DURATION - sinceTick)
                        + (ticks - 1) * DRUID_ENERGY_TICK_DURATION
                end
            end
            if affordable then
                local shredTexture = druidShredIcon.texture
                if shredTexture and shredTexture.SetDesaturated then
                    shredTexture:SetDesaturated(false)
                end
                local shredCooldown = druidShredIcon.cooldown
                if shredCooldown and shredCooldown.Clear then shredCooldown:Clear() end
                for _, edge in pairs(druidShredIcon.glowEdges or {}) do
                    edge:SetColorTexture(1.0, 0.85, 0.25, 0.9)
                end
                druidShredIcon:Show()
            elseif remaining ~= nil and remaining > 0 then
                local shredTexture = druidShredIcon.texture
                if shredTexture and shredTexture.SetDesaturated then
                    shredTexture:SetDesaturated(true)
                end
                local shredCooldown = druidShredIcon.cooldown
                if shredCooldown and shredCooldown.SetCooldown and anchor ~= nil and sweepTicks ~= nil then
                    -- Anchor the sweep at the last tick: it completes exactly
                    -- when the deficit is paid (anchor + ticks*2s). Starting
                    -- it at "now" every 0.05s tick (the shipped form) would
                    -- restart the fill forever and it would never progress.
                    shredCooldown:SetCooldown(anchor, sweepTicks * DRUID_ENERGY_TICK_DURATION)
                end
                for _, edge in pairs(druidShredIcon.glowEdges or {}) do
                    edge:SetColorTexture(1.0, 0.85, 0.25, 0)
                end
                druidShredIcon:Show()
            else
                druidShredIcon:Hide()
            end
        end
    end

    local function UpdateDruidEnergyTickVisual()
        local tickBar = ns.druidEnergyTickBar
        local mhBar = ns.mhBar
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not tickBar or not mhBar then
            return
        end

        if ns.playerClass ~= "DRUID" or ns.isForever == true or db.showDruidEnergyTickBar == false or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            if tickBar._sstEnergyHidden ~= true then
                tickBar._sstEnergyHidden = true
                tickBar:SetAlpha(0)
                tickBar:SetValue(0)
            end
            return
        end

        local previewActive = ns.barTestActive == true
        local mhVisible = mhBar.GetAlpha and (ns.SafeNumber(mhBar:GetAlpha()) or 0) > 0
        if not previewActive and (not mhVisible or not IsDruidCatFormActive()) then
            if tickBar._sstEnergyHidden ~= true then
                tickBar._sstEnergyHidden = true
                tickBar:SetAlpha(0)
                tickBar:SetValue(0)
            end
            return
        end

        local tickWidth = ns.DRUID_ENERGY_TICK_BAR_WIDTH or ns.DB_DEFAULTS.druidEnergyTickBarWidth or 4
        local tickHeight = (mhBar:GetHeight() or ns.BAR_HEIGHT or 15)
        -- Anchor/size block only: these values change on resize, not per frame,
        -- and ClearAllPoints forces a full re-layout. The per-frame fill below
        -- (SetValue) is deliberately left outside the guard.
        if tickBar._lastTickW ~= tickWidth or tickBar._lastTickH ~= tickHeight or tickBar._lastTickRef ~= mhBar then
            tickBar:ClearAllPoints()
            tickBar:SetPoint("TOPRIGHT", mhBar, "TOPLEFT", -DRUID_ENERGY_TICK_GAP, 0)
            tickBar:SetWidth(tickWidth)
            tickBar:SetHeight(tickHeight)
            tickBar:SetMinMaxValues(0, 1)
            tickBar._lastTickW = tickWidth
            tickBar._lastTickH = tickHeight
            tickBar._lastTickRef = mhBar
        end

        local now = GetCurrentTime()
        if not ns.druidEnergyTickStartTime then
            ns.druidEnergyTickStartTime = now
        end

        local elapsed = now - ns.druidEnergyTickStartTime
        if elapsed < 0 then
            elapsed = 0
        end

        local tickProgress = (elapsed % DRUID_ENERGY_TICK_DURATION) / DRUID_ENERGY_TICK_DURATION
        tickBar:SetValue(tickProgress)
        ApplyDruidEnergyTickColor()
        tickBar._sstEnergyHidden = false
        tickBar:SetAlpha(1)
    end

    ---@param unit string
    ---@param powerType number
    local function HandleDruidEnergyPowerUpdate(unit, powerType)
        if ns.playerClass ~= "DRUID" or unit ~= "player" or type(UnitPower) ~= "function" then
            return
        end
        if powerType and powerType ~= "ENERGY" then
            return
        end

        local currentEnergy = type(UnitPower) == "function" and ns.SafeNumber(UnitPower("player")) or nil
        if currentEnergy == nil then
            -- Restricted power value: skip the tick estimate instead of
            -- treating the pool as empty.
            return
        end
        local previousEnergy = ns.druidLastEnergy
        if IsDruidCatFormActive() and previousEnergy ~= nil then
            local delta = currentEnergy - previousEnergy
            if IsLikelyNaturalDruidEnergyGain(delta) then
                ns.druidEnergyTickStartTime = GetCurrentTime()
            end
        end

        ns.druidLastEnergy = currentEnergy
        UpdateDruidEnergyTickVisual()
    end

    ns.UpdateDruidEnergyTickColor = ApplyDruidEnergyTickColor
    ns.UpdateDruidEnergyTickVisual = UpdateDruidEnergyTickVisual
    ns.HandleDruidEnergyPowerUpdate = HandleDruidEnergyPowerUpdate

    ---@param spellValue SSTLuaValue?
    local function ApplyDruidQueueTint(spellValue)
        if not ns.mhBar then
            return
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        if spellValue ~= nil and ns.DRUID_MAUL_SPELLS and ns.DRUID_MAUL_SPELLS[spellValue] then
            ns.druidQueuedMeleeSpell = spellValue
            ns.mhBar:SetStatusBarColor(DRUID_MAUL_TINT.r, DRUID_MAUL_TINT.g, DRUID_MAUL_TINT.b, alpha) -- Maul: bear yellow
        else
            RestoreMainHandColor()
        end
    end

    -- Queue indicator colors restore to the base MH tint on the next real swing.
    ---@param slot string
    function ns.OnMeleeSwing(slot)
        if slot == "mh" and ns.mhBar then
            ns.druidQueuedMeleeSpell = nil
            RestoreMainHandColor()
        end
    end

    ns.ClearDruidQueueTint = function()
        ns.druidQueuedMeleeSpell = nil
        RestoreMainHandColor()
    end

    ---@param _formSpellId number?
    function ns.OnDruidFormChange(_formSpellId)
        if ns.mhBar and ns.mhBar.labelText then
            ns.mhBar.labelText:SetText(GetDruidFormLabel())
        end
        ns.druidLastEnergy = (type(UnitPower) == "function" and ns.SafeNumber(UnitPower("player"))) or ns
            .druidLastEnergy
        ns.druidEnergyTickStartTime = GetCurrentTime()
        UpdateDruidEnergyTickVisual()
        UpdateDruidQueueTint(true)
    end

    ns.OnBarsCreated = function()
        if not ns.mhBar then
            return
        end

        if not ns.druidEnergyTickBar then
            ns.druidEnergyTickBar = EnsureVerticalHelperBar(
                "SuperSwingTimerDruidEnergyTickBar", ns.mhBar,
                ns.DRUID_ENERGY_TICK_BAR_WIDTH or ns.DB_DEFAULTS.druidEnergyTickBarWidth or 4
            )
        end

        ApplyDruidEnergyTickColor()
        ns.druidLastEnergy = (type(UnitPower) == "function" and ns.SafeNumber(UnitPower("player"))) or ns
            .druidLastEnergy
        if not ns.druidEnergyTickStartTime then
            ns.druidEnergyTickStartTime = GetCurrentTime()
        end
        if ns.mhBar.labelText then
            ns.mhBar.labelText:SetText(GetDruidFormLabel())
        end

        -- Register Druid OnUpdate hook (queue tint + energy tick)
        ns.RegisterNamedOnUpdateHook("druid-form", function(elapsed)
            UpdateDruidQueueTint()
            UpdateDruidEnergyTickVisual()
            UpdateDruidShredCountdown()
            if ns.UpdateComboPointVisual then ns.UpdateComboPointVisual() end
        end)

        UpdateDruidEnergyTickVisual()
        UpdateDruidQueueTint(true)
    end

    -- Hook druid queued attacks (Maul)
    if ns.RegisterSpellcastSucceededHook then
        ns.RegisterSpellcastSucceededHook(function(unit, castGUIDOrSpellName, spellId)
            local spellToken = spellId ~= nil and spellId or castGUIDOrSpellName
            if unit == "player" and spellToken ~= nil and ns.DRUID_MAUL_SPELLS and ns.DRUID_MAUL_SPELLS[spellToken] then
                ApplyDruidQueueTint(spellToken)
            end
            if ns.UpdateDruidQueueTint then
                ns.UpdateDruidQueueTint(true)
            end
        end)
    end

    -- ============================================================
    -- Mangle and Rip debuff duration bars (Druid Feral)
    -- ============================================================
    local MANGLE_BAR_HEIGHT = 8
    local MANGLE_FALLBACK_DURATION = 12
    local MANGLE_GLOW_WINDOW = 4
    local mangleBar = nil
    local nextMangleUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetMangleGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= MANGLE_GLOW_WINDOW
        for _, edge in ipairs(bar.glowBorder) do
            if shouldGlow then edge:Show() else edge:Hide() end
        end
    end

    local function EnsureMangleBar()
        if mangleBar then return mangleBar end
        if not ns.mhBar then return nil end

        mangleBar = CreateStatusBar(nil, ns.mhBar)
        mangleBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        mangleBar:SetStatusBarColor(0.90, 0.60, 0.10, 0.90) -- orange
        mangleBar:SetMinMaxValues(0, 1)
        mangleBar:SetValue(0)
        mangleBar:SetHeight(MANGLE_BAR_HEIGHT)
        mangleBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        mangleBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        mangleBar:EnableMouse(false)

        local bg = mangleBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        mangleBar.backgroundTexture = bg

        mangleBar.glowBorder = CreateGlowBorderFrames(mangleBar, 0.9, 0.6, 0.1, 0.85)

        local spellIcon = mangleBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(MANGLE_BAR_HEIGHT, MANGLE_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", mangleBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(33983)
        if texPath then spellIcon:SetTexture(texPath) end
        mangleBar.icon = spellIcon

        local label = mangleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", mangleBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("Mg")
        mangleBar.label = label

        mangleBar:Hide()
        return mangleBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetMangleData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isMangle = false
            if type(auraSpellId) == "number" and ns.DRUID_MANGLE_IDS and ns.DRUID_MANGLE_IDS[auraSpellId] then
                isMangle = true
            elseif auraName == ns.DRUID_MANGLE_NAME then
                isMangle = true
            end

            if isMangle and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateDruidMangleBar(force)
        local now = GetCurrentTime()
        if not force and now < nextMangleUpdateAt then return end
        nextMangleUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showDruidMangleBar == false then
            if mangleBar then mangleBar:Hide() end
            return
        end

        local bar = EnsureMangleBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetMangleData(force)
        if not duration and not expirationTime then
            SetMangleGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = MANGLE_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetMangleGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(33983)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Rip debuff duration bar (Druid Feral)
    -- ============================================================
    local RIP_BAR_HEIGHT = 8
    local RIP_FALLBACK_DURATION = 12
    local RIP_GLOW_WINDOW = 4
    local ripBar = nil
    local nextRipUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetRipGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= RIP_GLOW_WINDOW
        for _, edge in ipairs(bar.glowBorder) do
            if shouldGlow then edge:Show() else edge:Hide() end
        end
    end

    local function EnsureRipBar()
        if ripBar then return ripBar end
        if not ns.mhBar then return nil end

        ripBar = CreateStatusBar(nil, ns.mhBar)
        ripBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        ripBar:SetStatusBarColor(0.20, 0.75, 0.20, 0.90) -- green
        ripBar:SetMinMaxValues(0, 1)
        ripBar:SetValue(0)
        ripBar:SetHeight(RIP_BAR_HEIGHT)
        ripBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        ripBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        ripBar:EnableMouse(false)

        local bg = ripBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        ripBar.backgroundTexture = bg

        ripBar.glowBorder = CreateGlowBorderFrames(ripBar, 0.2, 0.75, 0.2, 0.85)

        local spellIcon = ripBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(RIP_BAR_HEIGHT, RIP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", ripBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(27008)
        if texPath then spellIcon:SetTexture(texPath) end
        ripBar.icon = spellIcon

        local label = ripBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", ripBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("Rp")
        ripBar.label = label

        ripBar:Hide()
        return ripBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetRipData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isRip = false
            if type(auraSpellId) == "number" and ns.DRUID_RIP_IDS and ns.DRUID_RIP_IDS[auraSpellId] then
                isRip = true
            elseif auraName == ns.DRUID_RIP_NAME then
                isRip = true
            end

            if isRip and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateDruidRipBar(force)
        local now = GetCurrentTime()
        if not force and now < nextRipUpdateAt then return end
        nextRipUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showDruidRipBar == false then
            if ripBar then ripBar:Hide() end
            return
        end

        local bar = EnsureRipBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetRipData(force)
        if not duration and not expirationTime then
            SetRipGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = RIP_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetRipGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(27008)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Rake debuff duration bar (Druid Feral Cat bleed, 9s)
    -- ============================================================
    local RAKE_BAR_HEIGHT = 8
    local RAKE_FALLBACK_DURATION = 9
    local RAKE_GLOW_WINDOW = 4
    local rakeBar = nil
    local nextRakeUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetRakeGlow(bar, remaining)
        if not bar or not bar.glowBorder then return end
        local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= RAKE_GLOW_WINDOW
        for _, edge in ipairs(bar.glowBorder) do
            if shouldGlow then edge:Show() else edge:Hide() end
        end
    end

    local function EnsureRakeBar()
        if rakeBar then return rakeBar end
        if not ns.mhBar then return nil end

        rakeBar = CreateStatusBar(nil, ns.mhBar)
        rakeBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        rakeBar:SetStatusBarColor(0.85, 0.40, 0.10, 0.90) -- burnt orange
        rakeBar:SetMinMaxValues(0, 1)
        rakeBar:SetValue(0)
        rakeBar:SetHeight(RAKE_BAR_HEIGHT)
        rakeBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        rakeBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        rakeBar:EnableMouse(false)

        local bg = rakeBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        rakeBar.backgroundTexture = bg

        rakeBar.glowBorder = CreateGlowBorderFrames(rakeBar, 0.85, 0.4, 0.1, 0.85)

        local spellIcon = rakeBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(RAKE_BAR_HEIGHT, RAKE_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", rakeBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(1822)
        if texPath then spellIcon:SetTexture(texPath) end
        rakeBar.icon = spellIcon

        local label = rakeBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", rakeBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("Rk")
        rakeBar.label = label

        rakeBar:Hide()
        return rakeBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetRakeData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isRake = false
            if type(auraSpellId) == "number" and ns.DRUID_RAKE_IDS and ns.DRUID_RAKE_IDS[auraSpellId] then
                isRake = true
            elseif auraName == ns.DRUID_RAKE_NAME then
                isRake = true
            end

            if isRake and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateDruidRakeBar(force)
        local now = GetCurrentTime()
        if not force and now < nextRakeUpdateAt then return end
        nextRakeUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showDruidRakeBar == false then
            if rakeBar then rakeBar:Hide() end
            return
        end

        local bar = EnsureRakeBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetRakeData(force)
        if not duration and not expirationTime then
            SetRakeGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = RAKE_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetRakeGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(1822)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Druid buff / CD icon tracking (same pattern as Warrior/Paladin)
    -- ============================================================
    local DRUID_RACIAL_SPELLS = {
        { spellId = 20572, name = "Blood Fury",        label = "BF", kind = "buff" },
        { spellId = 26297, name = "Berserking",        label = "BZ", kind = "buff" },
        { spellId = 58984, name = "Shadowmeld",        label = "SM", kind = "buff" },
        { spellId = 20549, name = "War Stomp",         label = "WS", kind = "cd" },
        { spellId = 28880, name = "Gift of the Naaru", label = "GN", kind = "buff" },
    }
    local DRUID_TRACKED_SPELLS = {
        { spellId = 16870, name = "Clearcasting",          label = "OoC",  kind = "buff" },
        { spellId = 5217,  name = "Tiger's Fury",          label = "TF",   kind = "buff" },
        { spellId = 22842, name = "Frenzied Regeneration", label = "FR",   kind = "buff" },
        { spellId = 22812, name = "Barkskin",              label = "Brk",  kind = "buff" },
        { spellId = 1850,  name = "Dash",                  label = "Dash", kind = "buff" },
        { spellId = 5229,  name = "Enrage",                label = "ER",   kind = "buff" },
        { spellId = 5211,  name = "Bash",                  label = "Bash", kind = "cd" },
        { spellId = 29166, name = "Innervate",             label = "Inn",  kind = "buff" },
        -- External buffs (party/raid-wide, consumables):
        { spellId = 2825,  name = "Bloodlust",             label = "BL",   kind = "buff", external = true },
        { spellId = 32182, name = "Heroism",               label = "Hero", kind = "buff", external = true },
        { spellId = 35476, name = "Drums of Battle",       label = "DoB",  kind = "buff", external = true },
        { spellId = 35477, name = "Drums of Speed",        label = "DoS",  kind = "buff", external = true },
        { spellId = 28507, name = "Haste Potion",          label = "HP",   kind = "buff", external = true },
    }
    MergeTrackedSpells(DRUID_TRACKED_SPELLS, DRUID_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.DRUID then
        MergeTrackedSpells(DRUID_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.DRUID)
    end

    local druidBuffIcons = {}
    local DRUID_BUFF_UPDATE_INTERVAL = 0.15
    local DRUID_BUFF_ICON_GAP = 3

    local function GetDruidSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, false)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                        GetHarmfulAuraData(
                            "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        return nil, nil, nil
    end

    local function CreateDruidBuffIcons()
        if #druidBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.druidBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(DRUID_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(druidBuffIcons, icon)
        end
    end

    local druidBuffContext = {
        createIcons = CreateDruidBuffIcons,
        icons = druidBuffIcons,
        spells = DRUID_TRACKED_SPELLS,
        getRemaining = GetDruidSpellRemaining,
        toggleKey = "showDruidBuffIcons",
        sizeKey = "druidBuffIconSize",
        interval = DRUID_BUFF_UPDATE_INTERVAL,
        gap = DRUID_BUFF_ICON_GAP,
        timer = 0,
        debuffBars = {},
        debuffCount = 3,
        fillDebuffBars = function(bars)
            bars[1] = mangleBar
            bars[2] = ripBar
            bars[3] = rakeBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdateDruidBuffIcons(elapsed)
        RenderTrackedBuffIcons(druidBuffContext, elapsed)
    end

    pcall(UpdateDruidMangleBar, true)
    pcall(UpdateDruidRipBar, true)
    pcall(UpdateDruidRakeBar, true)
    if ns.UpdateDruidBuffIcons then ns.UpdateDruidBuffIcons() end

    -- Export update functions
    ns.UpdateDruidMangleBar = UpdateDruidMangleBar
    ns.UpdateDruidRipBar = UpdateDruidRipBar
    ns.UpdateDruidRakeBar = UpdateDruidRakeBar

    -- Register Druid debuff bars + buff icons OnUpdate hook
    -- Hoisted debuff-bar list: RestackDebuffBars() runs every frame and a fresh
    -- literal there is a per-frame table allocation; re-writing the slots of this
    -- pre-allocated table costs a few field writes and no allocation. The slots
    -- are refreshed EVERY frame, never latched: the bars are created lazily by
    -- their Ensure* helpers behind their config toggles, so a bar can appear (or
    -- vanish) long after the first frame and the list must not go stale.
    -- The slot count is stated once here and passed to every RestackDebuffBars
    -- call for this class, so a nil slot is skipped rather than truncating the walk.
    local DRUID_RESTACK_COUNT = 3
    local druidRestackBars = {}
    ns.RegisterNamedOnUpdateHook("druid-dots", function(elapsed)
        UpdateDruidMangleBar(false)
        UpdateDruidRipBar(false)
        UpdateDruidRakeBar(false)
        -- Restack all visible debuff bars above MH dynamically
        druidRestackBars[1] = mangleBar
        druidRestackBars[2] = ripBar
        druidRestackBars[3] = rakeBar
        RestackDebuffBars(druidRestackBars, ns.mhBar, nil, DRUID_RESTACK_COUNT)
        if ns.UpdateDruidPowerBar then
            ns.UpdateDruidPowerBar()
        end
        if ns.UpdateDruidBuffIcons then ns.UpdateDruidBuffIcons(elapsed) end
    end)

    ns.UpdateDruidPowerBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
end

local function SetupHunter()
    ---@type (fun(spell: number|string):boolean)?
    local IsCurrentSpell = rawget(_G, "IsCurrentSpell")
    if not IsCurrentSpell then
        if C_Spell and C_Spell.IsCurrentSpell then
            IsCurrentSpell = C_Spell.IsCurrentSpell
        end
    end
    local raptorSpellName = ns.GetSpellInfo and ns.GetSpellInfo(2973) or nil
    local nextHunterQueuePollAt = 0
    local HUNTER_QUEUE_POLL_INTERVAL = 0.05
    local HUNTER_RANGE_HELPER_GAP = 3
    local HUNTER_SWEET_SPOT_INTERACT_INDEX = 3
    local HUNTER_RANGE_POLL_INTERVAL = 0.05
    local HUNTER_DEADZONE_SOUND_COOLDOWN = 2.5
    local hunterRangePollTimer = 0
    local nextDeadzoneSoundAt = 0
    ---@type (fun():boolean)?
    local InCombatLockdown = rawget(_G, "InCombatLockdown")
    ---@type table?
    local cachedCSpell = rawget(_G, "C_Spell")
    ---@type table?
    local cachedCSwingTimer = rawget(_G, "C_SwingTimer")
    ---@type { PlayerSwingType: { MainHand: number, Ranged: number } }?
    local cachedEnum = rawget(_G, "Enum")
    local mhSwingType = (cachedEnum and cachedEnum.PlayerSwingType and cachedEnum.PlayerSwingType.MainHand) or 0
    local rangedSwingType = (cachedEnum and cachedEnum.PlayerSwingType and cachedEnum.PlayerSwingType.Ranged) or 2

    local function HasAttackableTarget()
        if type(UnitExists) == "function" and not UnitExists("target") then
            return false
        end
        if type(UnitCanAttack) == "function" and not UnitCanAttack("player", "target") then
            return false
        end
        if type(UnitIsDead) == "function" and UnitIsDead("target") then
            return false
        end
        return true
    end

    ---@param spellToken number|string?
    ---@param unit string?
    ---@return boolean?
    local function IsSpellTokenInRange(spellToken, unit)
        if not spellToken or not unit then
            return nil
        end

        local checkSecrets = ns.IsForeverClient and ns.IsForeverClient()

        if type(SpellHasRange) == "function" then
            ---@type boolean, boolean?
            local okHasRange, hasRange = pcall(SpellHasRange, spellToken)
            if okHasRange then
                if checkSecrets and (not ns.CanAccessValue(hasRange) or ns.IsSecretValue(hasRange)) then
                    return nil
                end
                if hasRange == false then
                    return nil
                end
            end
        end

        if type(IsSpellInRange) == "function" then
            local ok, inRange = pcall(IsSpellInRange, spellToken --[[@as string]], unit)
            if ok and inRange ~= nil then
                if not checkSecrets or (ns.CanAccessValue(inRange) and not ns.IsSecretValue(inRange)) then
                    return inRange == 1 or inRange == true
                end
            end
        end

        ---@type table?
        local spellApi = cachedCSpell or rawget(_G, "C_Spell")
        if spellApi and type(spellApi.IsSpellInRange) == "function" then
            local ok, inRange = pcall(spellApi.IsSpellInRange, spellToken, unit)
            if ok and inRange ~= nil then
                if not checkSecrets or (ns.CanAccessValue(inRange) and not ns.IsSecretValue(inRange)) then
                    return inRange == true or inRange == 1
                end
            end
        end

        return nil
    end

    local function IsHunterTargetInSweetSpotBand()
        if not HasAttackableTarget() or type(CheckInteractDistance) ~= "function" then
            return nil
        end
        local isForever = ns.IsForeverClient and ns.IsForeverClient()
        if isForever and InCombatLockdown and InCombatLockdown() then
            return nil
        end

        local ok, inRange = pcall(CheckInteractDistance, "target", HUNTER_SWEET_SPOT_INTERACT_INDEX)
        if not ok or inRange == nil then
            return nil
        end
        if isForever and (not ns.CanAccessValue(inRange) or ns.IsSecretValue(inRange)) then
            return nil
        end

        return inRange == true or inRange == 1
    end

    ---@param swingType number
    local function QuerySwingRangeFallback(swingType)
        if not (ns.IsForeverClient and ns.IsForeverClient()) then
            return nil
        end
        local swingCache = ns.swingRangeCache
        if swingCache then
            local cached = swingCache[swingType]
            if cached ~= nil and ns.CanAccessValue(cached) and not ns.IsSecretValue(cached) then
                return cached
            end
        end
        ---@type table?
        local swingApi = cachedCSwingTimer or rawget(_G, "C_SwingTimer")
        if swingApi and type(swingApi.IsTargetWithinSwingRange) == "function" then
            -- nil means "no range check could be made" (no target, dead
            -- target, no weapon); never treat it as out of range.
            local ok, ranged = pcall(swingApi.IsTargetWithinSwingRange, swingType)
            if ok and ns.CanAccessValue(ranged) and not ns.IsSecretValue(ranged) then
                return ranged
            end
        end
        return nil
    end

    local function IsHunterTargetInMeleeRange()
        local inRange = IsSpellTokenInRange(ns.WING_CLIP_NAME, "target")
        if inRange == nil then
            inRange = IsSpellTokenInRange(2974, "target")
        end
        if inRange == nil and raptorSpellName and raptorSpellName ~= ns.WING_CLIP_NAME then
            inRange = IsSpellTokenInRange(raptorSpellName, "target")
        end
        if inRange == nil then
            inRange = IsSpellTokenInRange(2973, "target")
        end
        if inRange == nil then
            inRange = QuerySwingRangeFallback(mhSwingType)
        end
        return inRange
    end
    ns.IsHunterTargetInMeleeRange = IsHunterTargetInMeleeRange

    local function IsHunterTargetInRangedShotRange()
        local inRange = IsSpellTokenInRange(ns.AUTO_SHOT_NAME, "target")
        if inRange == nil then
            inRange = IsSpellTokenInRange(75, "target")
        end
        if inRange == nil then
            inRange = IsSpellTokenInRange(3044, "target")
        end
        if inRange == nil then
            inRange = QuerySwingRangeFallback(rangedSwingType)
        end
        return inRange
    end

    ---@param previewActive boolean?
    local function GetHunterRangeState(previewActive)
        if previewActive then
            return "ranged"
        end
        if not HasAttackableTarget() then
            return nil
        end

        if IsHunterTargetInMeleeRange() == true then
            return "melee"
        end

        if IsHunterTargetInSweetSpotBand() == true then
            return "sweetSpot"
        end

        if IsHunterTargetInRangedShotRange() == true then
            return "ranged"
        end

        return "outOfRange"
    end

    ---@param rangeState string?
    local function GetHunterRangeColorKey(rangeState)
        if rangeState == "melee" then
            return "hunterRangeMelee"
        elseif rangeState == "sweetSpot" then
            return "hunterRangeSweetSpot"
        elseif rangeState == "ranged" then
            return "hunterRangeRanged"
        end

        return "hunterRangeOutOfRange"
    end

    local function ResetHunterRangeHelperVisual(helperBar)
        if not helperBar then
            return
        end
        if helperBar._lastAlpha ~= 0 then
            helperBar._lastAlpha = 0
            helperBar._lastRangeState = nil
            helperBar:SetAlpha(0)
            helperBar:SetValue(0)
        end
    end

    local function InvalidateHunterRangeHelperCache()
        local helperBar = ns.hunterRangeHelperBar
        if helperBar then
            helperBar._lastAlpha = nil
            helperBar._lastRangeState = nil
            helperBar._lastTopAnchor = nil
            helperBar._lastBottomAnchor = nil
            helperBar._lastWidth = nil
            helperBar._lastColorR = nil
            helperBar._lastColorG = nil
            helperBar._lastColorB = nil
            helperBar._lastColorA = nil
        end
        hunterRangePollTimer = 0
    end
    ns.InvalidateHunterRangeHelperCache = InvalidateHunterRangeHelperCache

    ---@param rangeState string?
    local function ApplyHunterRangeHelperColor(rangeState)
        local helperBar = ns.hunterRangeHelperBar
        if not helperBar then
            return
        end

        local colorKey = GetHunterRangeColorKey(rangeState)
        local color = ns.GetBarColor and ns.GetBarColor(colorKey)
            or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors and ns.DB_DEFAULTS.colors[colorKey])
        if not color then
            return
        end

        local r = color.r or 1
        local g = color.g or 1
        local b = color.b or 1
        local a = color.a ~= nil and color.a or 1
        if helperBar._lastColorR ~= r or helperBar._lastColorG ~= g
            or helperBar._lastColorB ~= b or helperBar._lastColorA ~= a then
            helperBar._lastColorR = r
            helperBar._lastColorG = g
            helperBar._lastColorB = b
            helperBar._lastColorA = a
            helperBar:SetStatusBarColor(r, g, b, a)
        end
    end

    local function GetHunterRangeHelperAnchors()
        local previewActive = ns.barTestActive == true
        local topAnchor = ns.rangedBar
        local bottomAnchor = ns.rangedBar

        -- Cast bar extends below the ranged bar when visible (MH bar does NOT affect height)
        if ns.hunterCastBar
            and (previewActive or ((ns.hunterCastBar.GetAlpha and ns.SafeNumber(ns.hunterCastBar:GetAlpha())) or 0) > 0) then
            bottomAnchor = ns.hunterCastBar
        end

        return topAnchor, bottomAnchor
    end

    ---@param forcedRangeState string?
    ---@param elapsed number?
    local function UpdateHunterRangeHelperVisual(forcedRangeState, elapsed)
        local helperBar = ns.hunterRangeHelperBar
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local previewActive = ns.barTestActive == true
        local rangedVisible = ns.rangedBar
            and (previewActive or ((ns.rangedBar.GetAlpha and ns.SafeNumber(ns.rangedBar:GetAlpha())) or 0) > 0)
        if not helperBar or ns.playerClass ~= "HUNTER" or db.showHunterRangeHelper == false
            or (ns.IsMinimalMode and ns.IsMinimalMode()) or not rangedVisible then
            ResetHunterRangeHelperVisual(helperBar)
            hunterRangePollTimer = 0
            return
        end

        if forcedRangeState == nil and elapsed ~= nil then
            hunterRangePollTimer = hunterRangePollTimer + elapsed
            if hunterRangePollTimer < HUNTER_RANGE_POLL_INTERVAL then
                return
            end
        end
        hunterRangePollTimer = 0

        local rangeState = forcedRangeState or GetHunterRangeState(previewActive)
        if not rangeState then
            ResetHunterRangeHelperVisual(helperBar)
            return
        end

        local topAnchor, bottomAnchor = GetHunterRangeHelperAnchors()
        if not topAnchor or not bottomAnchor then
            ResetHunterRangeHelperVisual(helperBar)
            return
        end

        local width = ns.GetHunterRangeHelperWidth and ns.GetHunterRangeHelperWidth() or 7
        if helperBar._lastTopAnchor ~= topAnchor or helperBar._lastBottomAnchor ~= bottomAnchor then
            helperBar._lastTopAnchor = topAnchor
            helperBar._lastBottomAnchor = bottomAnchor
            helperBar:ClearAllPoints()
            helperBar:SetPoint("TOPRIGHT", topAnchor, "TOPLEFT", -HUNTER_RANGE_HELPER_GAP, 0)
            helperBar:SetPoint("BOTTOMRIGHT", bottomAnchor, "BOTTOMLEFT", -HUNTER_RANGE_HELPER_GAP, 0)
        end
        if helperBar._lastWidth ~= width then
            helperBar._lastWidth = width
            helperBar:SetWidth(width)
        end
        if helperBar._lastAlpha ~= 1 then
            helperBar:SetMinMaxValues(0, 1)
            helperBar:SetValue(1)
        end
        local prevRangeState = helperBar._lastRangeState
        helperBar._lastRangeState = rangeState
        ApplyHunterRangeHelperColor(rangeState)
        if not previewActive and db.hunterDeadzoneSound == true and (ns.playerInCombat == true)
            and rangeState == "sweetSpot" and prevRangeState ~= "sweetSpot" then
            local now = GetCurrentTime()
            if now >= nextDeadzoneSoundAt then
                nextDeadzoneSoundAt = now + HUNTER_DEADZONE_SOUND_COOLDOWN
                ---@type (fun(soundKitID: number, uiSoundSubType?: string):boolean)?
                local playSound = rawget(_G, "PlaySound")
                ---@type table?
                local sk = rawget(_G, "SOUNDKIT")
                if type(playSound) == "function" then
                    pcall(playSound, (sk and sk.IG_QUEST_LIST_ABANDON) or 847, "Master")
                end
            end
        end
        if helperBar._lastAlpha ~= 1 then
            helperBar._lastAlpha = 1
            helperBar:SetAlpha(1)
        end
    end

    local function RefreshHunterVisibility()
        if ns.ApplyVisibility then
            ns.ApplyVisibility()
        end
    end

    ---@param spellSet table<number|string, boolean>?
    ---@return number|string?
    local function FindCurrentQueuedSpell(spellSet)
        if not IsCurrentSpell or not spellSet then
            return nil
        end

        if raptorSpellName and spellSet == ns.HUNTER_RAPTOR_STRIKE_SPELLS and IsCurrentSpell(raptorSpellName) then
            return raptorSpellName
        end

        for key in pairs(spellSet) do
            if type(key) == "number" and IsCurrentSpell(key) then
                return key
            end
        end

        return nil
    end

    local function RestoreMainHandColor()
        ns.hunterQueueTintApplied = false
        if not ns.mhBar then
            return
        end

        local c = ns.mhBarBaseColor or (ns.GetBarColor and ns.GetBarColor("mh"))
        if c then
            ns.mhBar:SetStatusBarColor(c.r or 0, c.g or 0, c.b or 0, c.a or 1)
        else
            ns.mhBar:SetStatusBarColor(0, 0, 0, 1)
        end
    end

    ---@param force boolean?
    local function UpdateHunterQueueTint(force)
        if ns.playerClass ~= "HUNTER" or not ns.mhBar then
            return
        end

        if not force then
            local now = GetCurrentTime()
            if now < nextHunterQueuePollAt then
                return
            end
            nextHunterQueuePollAt = now + HUNTER_QUEUE_POLL_INTERVAL
        else
            nextHunterQueuePollAt = 0
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        local queuedSpellId = FindCurrentQueuedSpell(ns.HUNTER_RAPTOR_STRIKE_SPELLS)
        if queuedSpellId then
            local queueChanged = (ns.hunterQueuedMeleeSpell ~= queuedSpellId) and (not ns.hunterQueueTintApplied)
            ns.hunterQueuedMeleeSpell = queuedSpellId
            ns.hunterQueueTintApplied = true
            local tintToken = "hr" .. tostring(queuedSpellId) .. ":" .. tostring(alpha)
            if ns.mhBar._sstQueueTintToken ~= tintToken then
                ns.mhBar._sstQueueTintToken = tintToken
                ns.mhBar:SetStatusBarColor(HUNTER_RAPTOR_TINT.r, HUNTER_RAPTOR_TINT.g, HUNTER_RAPTOR_TINT.b, alpha)
            end
            if queueChanged then
                RefreshHunterVisibility()
            end
            return
        end

        if ns.hunterQueuedMeleeSpell or ns.hunterQueueTintApplied then
            ns.hunterQueuedMeleeSpell = nil
            ns.mhBar._sstQueueTintToken = nil
            RestoreMainHandColor()
            RefreshHunterVisibility()
        end
    end

    ns.UpdateHunterQueueTint = UpdateHunterQueueTint
    ---@param rangeState string?
    function ns.UpdateHunterRangeHelperColor(rangeState)
        ApplyHunterRangeHelperColor(rangeState or GetHunterRangeState(ns.barTestActive == true) or "ranged")
    end

    ns.UpdateHunterRangeHelperVisual = UpdateHunterRangeHelperVisual
    --- Current Hunter range band for consumers outside this setup closure.
    --  @param previewActive (boolean|nil) true while test bars are previewed
    --  @return (string|nil) melee / sweetSpot / ranged / outOfRange
    ---@param previewActive boolean?
    ---@return string?
    function ns.GetHunterRangeState(previewActive)
        return GetHunterRangeState(previewActive == true)
    end

    ---@param spellValue SSTLuaValue?
    local function ApplyHunterQueueTint(spellValue)
        if not ns.mhBar then
            return
        end

        local alpha = (ns.mhBarBaseColor and ns.mhBarBaseColor.a) or 1
        if spellValue ~= nil and ns.HUNTER_RAPTOR_STRIKE_SPELLS and ns.HUNTER_RAPTOR_STRIKE_SPELLS[spellValue] then
            local queueChanged = (ns.hunterQueuedMeleeSpell ~= spellValue) or (not ns.hunterQueueTintApplied)
            ns.hunterQueuedMeleeSpell = spellValue
            ns.hunterQueueTintApplied = true
            ns.mhBar:SetStatusBarColor(HUNTER_RAPTOR_TINT.r, HUNTER_RAPTOR_TINT.g, HUNTER_RAPTOR_TINT.b, alpha)
            if queueChanged then
                RefreshHunterVisibility()
            end
        else
            RestoreMainHandColor()
        end
    end

    -- Queue indicator colors restore to the base MH tint on the next real swing.
    ---@param slot string
    function ns.OnMeleeSwing(slot)
        if slot == "mh" and ns.mhBar then
            ns.hunterQueuedMeleeSpell = nil
            RestoreMainHandColor()
        end
    end

    ns.ClearHunterQueueTint = function()
        if ns.hunterQueuedMeleeSpell or ns.hunterQueueTintApplied then
            ns.hunterQueuedMeleeSpell = nil
            RestoreMainHandColor()
            RefreshHunterVisibility()
            return
        end
        RestoreMainHandColor()
    end

    -- Hook hunter queued attacks and armed traps so Raptor Strike owns its tint
    -- and Fire/Frost traps update immediately on cast success.
    if ns.RegisterSpellcastSucceededHook then
        ns.RegisterSpellcastSucceededHook(function(unit, castGUIDOrSpellName, spellId)
            local spellToken = spellId ~= nil and spellId or castGUIDOrSpellName
            if unit == "player" and spellToken ~= nil and ns.HUNTER_RAPTOR_STRIKE_SPELLS and ns.HUNTER_RAPTOR_STRIKE_SPELLS[spellToken] then
                ApplyHunterQueueTint(spellToken)
            end
            if ns.HandleHunterTrapSpellcast then
                ns.HandleHunterTrapSpellcast(unit, castGUIDOrSpellName, spellId)
            end
            if ns.UpdateHunterQueueTint then
                ns.UpdateHunterQueueTint(true)
            end
        end)
    end

    local hunterAspectIcon = nil
    local function CreateHunterAspectIcon()
        if hunterAspectIcon then return hunterAspectIcon end
        local icon = CreateFrame("Frame", nil, UIParent)
        icon:SetFrameStrata("DIALOG")
        icon:EnableMouse(false)
        icon.defaultSize = ns.GetHunterRangeHelperWidth and ns.GetHunterRangeHelperWidth() or 7
        icon:SetSize(icon.defaultSize, icon.defaultSize)
        icon.texture = icon:CreateTexture(nil, "BACKGROUND")
        icon.texture:SetAllPoints()
        icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        icon.border = icon:CreateTexture(nil, "OVERLAY")
        icon.border:SetDrawLayer("OVERLAY", -1)
        icon.border:SetColorTexture(0, 0, 0, 0.65)
        icon.border:SetPoint("TOPLEFT", -1, 1)
        icon.border:SetPoint("BOTTOMRIGHT", 1, -1)
        icon:Hide()
        hunterAspectIcon = icon
        ns.hunterAspectIcon = icon
        return icon
    end

    ns.OnBarsCreated = function()
        if not ns.rangedBar then
            return
        end

        if not ns.hunterRangeHelperBar then
            ns.hunterRangeHelperBar = EnsureVerticalHelperBar(
                "SuperSwingTimerHunterRangeHelperBar", ns.rangedBar,
                ns.GetHunterRangeHelperWidth and ns.GetHunterRangeHelperWidth() or 7,
                (ns.GetRangedBarTexture and ns.GetRangedBarTexture()) or (ns.GetBarTexture and ns.GetBarTexture())
                or "Interface\\TargetingFrame\\UI-StatusBar"
            )
        end

        UpdateHunterRangeHelperVisual()

        -- Phase 3: Create + anchor aspect icon to the left of range helper
        local icon = CreateHunterAspectIcon()
        if icon.ClearAllPoints then icon:ClearAllPoints() end
        if icon.SetPoint then
            if ns.hunterRangeHelperBar then
                icon:SetPoint("RIGHT", ns.hunterRangeHelperBar, "LEFT", -2, 0)
            else
                icon:SetPoint("TOPRIGHT", ns.rangedBar, "TOPLEFT", -2, 0)
            end
        end
        if icon.SetAlpha then icon:SetAlpha(0) end
    end

    -- Phase 2: Hunter Rapid Fire CD + duration bar
    local RAPID_FIRE_SPELL_ID = 3045
    local RAPID_FIRE_NAME = ns.GetSpellInfo and (ns.GetSpellInfo(RAPID_FIRE_SPELL_ID) or "Rapid Fire") or "Rapid Fire"
    local RAPID_FIRE_DURATION = 15
    local rapidFireBar = nil
    local rapidFireUpdateInterval = 0.1
    local rapidFireTimer = 0
    local rapidFireStyleCache = nil

    ---@param force boolean?
    local function SyncRapidFireBarStyle(force)
        if not rapidFireBar or not ns.rangedBar then
            return
        end

        local texture = (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        local width = (ns.rangedBar and ns.rangedBar:GetWidth()) or ns.BAR_WIDTH or 240
        local height = ns.HUNTER_RAPID_FIRE_BAR_HEIGHT or 4
        local color = ns.GetBarColor and ns.GetBarColor("rapidFireBar") or { r = 0.10, g = 0.80, b = 0.30, a = 0.85 }
        local r = color.r or 0.10
        local g = color.g or 0.80
        local b = color.b or 0.30
        local a = color.a or 0.85

        local cache = rapidFireStyleCache
        local changed = force == true or not cache
        if cache and not changed then
            changed = cache.texture ~= texture or cache.width ~= width
                or cache.height ~= height or cache.r ~= r
                or cache.g ~= g or cache.b ~= b
                or cache.a ~= a or cache.anchor ~= ns.rangedBar
        end

        if not changed then
            return
        end

        rapidFireBar:SetStatusBarTexture(texture)
        rapidFireBar:ClearAllPoints()
        rapidFireBar:SetPoint("BOTTOM", ns.rangedBar, "TOP", 0, 2)
        rapidFireBar:SetSize(width, height)
        rapidFireBar:SetStatusBarColor(r, g, b, a)
        if rapidFireBar.label then
            rapidFireBar.label:SetTextColor(r, g, b, a)
        end

        rapidFireStyleCache = {
            texture = texture,
            width = width,
            height = height,
            r = r,
            g = g,
            b = b,
            a = a,
            anchor = ns.rangedBar
        }
    end

    local function GetRapidFireAuraData()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.spellId == RAPID_FIRE_SPELL_ID or aura.name == RAPID_FIRE_NAME then
                    return aura.name, aura.duration, aura.expirationTime, aura.spellId
                end
            end
            return nil
        end
        if IsPlayerAuraDataSecret() then
            return nil
        end
        for index = 1, 40 do
            local auraName, duration, expirationTime, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end

            if auraSpellId == RAPID_FIRE_SPELL_ID or auraName == RAPID_FIRE_NAME then
                return auraName, duration, expirationTime, auraSpellId
            end
        end

        return nil
    end

    ns.ForceHunterRapidFireRefresh = function()
        rapidFireTimer = rapidFireUpdateInterval
        if ns.UpdateHunterRapidFire then
            ns.UpdateHunterRapidFire(rapidFireUpdateInterval, true)
        end
    end

    ---@param elapsed number?
    ---@param force boolean?
    function ns.UpdateHunterRapidFire(elapsed, force)
        if not ns.rangedBar then return end
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not db or db.showHunterRapidFireBar == false then
            if rapidFireBar then rapidFireBar:Hide() end
            if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(rapidFireBar, "rapidfire", false) end
            return
        end
        -- Create lazily
        if not rapidFireBar then
            rapidFireBar = CreateStatusBar(nil, ns.rangedBar)
            rapidFireBar:SetSize(
                (ns.rangedBar and ns.rangedBar:GetWidth()) or ns.BAR_WIDTH or 240, ns.HUNTER_RAPID_FIRE_BAR_HEIGHT or 4
            )
            rapidFireBar:SetPoint("BOTTOM", ns.rangedBar, "TOP", 0, 2)
            rapidFireBar:SetStatusBarTexture(
                ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            )
            local rfColor = ns.GetBarColor and ns.GetBarColor("rapidFireBar")
                or { r = 0.10, g = 0.80, b = 0.30, a = 0.85 }
            rapidFireBar:SetStatusBarColor(rfColor.r, rfColor.g, rfColor.b, rfColor.a)
            rapidFireBar:SetMinMaxValues(0, 1)
            rapidFireBar:SetValue(0)
            rapidFireBar:EnableMouse(false)
            -- Background
            local bg = rapidFireBar:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(0, 0, 0, 0.5)
            bg:SetAllPoints()
            rapidFireBar.bg = bg
            -- Label
            local label = rapidFireBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            label:SetPoint("LEFT", rapidFireBar, "RIGHT", 2, 0)
            label:SetJustifyH("LEFT")
            label:SetTextColor(0.10, 0.80, 0.30, 0.85)
            label:SetFont(GetFontPath(), 8, "OUTLINE")
            rapidFireBar.label = label
        end

        rapidFireTimer = rapidFireTimer + (elapsed or 0)
        if not force and rapidFireTimer < rapidFireUpdateInterval then return end
        rapidFireTimer = 0

        SyncRapidFireBarStyle(force)

        local now = GetCurrentTime()
        local auraName, auraDuration, auraExpirationTime = GetRapidFireAuraData()
        if auraName then
            local remaining = 0
            if type(auraExpirationTime) == "number" and auraExpirationTime > 0 then
                remaining = math.max(auraExpirationTime - now, 0)
            elseif type(auraDuration) == "number" and auraDuration > 0 then
                remaining = auraDuration
            end

            local duration = (type(auraDuration) == "number" and auraDuration > 0) and auraDuration
                or RAPID_FIRE_DURATION
            rapidFireBar:SetMinMaxValues(0, duration)
            rapidFireBar:SetValue(math.max(remaining, 0))
            rapidFireBar:Show()
            if rapidFireBar.label then
                rapidFireBar.label:SetText(string.format("%.0fs", math.max(remaining, 0)))
            end
            if ns.Glow and ns.Glow.SetBar then
                ns.Glow.SetBar(rapidFireBar, "rapidfire", remaining > 0 and remaining <= 4, GLOW_GOLD, "autocast")
            end
            return
        end

        -- No active aura — hide bar. Only show during Rapid Fire's DURATION, not its cooldown.
        if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(rapidFireBar, "rapidfire", false) end
        rapidFireBar:Hide()
    end

    -- ============================================================
    -- Phase 3: Hunter Stance Icon (Aspect indicator)
    -- ============================================================
    -- Maps aspect aura names to spell IDs for proper spell icon textures
    local HUNTER_ASPECT_SPELL_IDS = {
        [13165] = true,   -- Aspect of the Hawk (rank 1)
        [14318] = true,   -- Aspect of the Hawk (rank 2)
        [14319] = true,   -- Aspect of the Hawk (rank 3)
        [14320] = true,   -- Aspect of the Hawk (rank 4)
        [14321] = true,   -- Aspect of the Hawk (rank 5)
        [14322] = true,   -- Aspect of the Hawk (rank 6)
        [25296] = true,   -- Aspect of the Hawk (rank 7)
        [27044] = true,   -- Aspect of the Hawk (rank 8)
        [5118] = true,    -- Aspect of the Cheetah
        [13163] = true,   -- Aspect of the Monkey
        [13159] = true,   -- Aspect of the Pack
        [20043] = true,   -- Aspect of the Wild (rank 1)
        [20190] = true,   -- Aspect of the Wild (rank 2)
        [27045] = true,   -- Aspect of the Wild (rank 3)
        [49071] = true,   -- Aspect of the Wild (rank 4)
        [34074] = true,   -- Aspect of the Viper (TBC)
        [13161] = true,   -- Aspect of the Beast (rank 1)
        [13171] = true,   -- Aspect of the Beast (legacy/alt)
        [1299445] = true, -- Aspect of the Beast (Forever rank 2)
        [1299446] = true, -- Aspect of the Beast (Forever rank 3)
        [1299447] = true, -- Aspect of the Beast (Forever rank 4)
    }
    local HUNTER_ASPECT_NAMES = {}
    for spellId in pairs(HUNTER_ASPECT_SPELL_IDS) do
        local name = ns.GetSpellInfo and ns.GetSpellInfo(spellId)
        if name then
            HUNTER_ASPECT_NAMES[name] = true
        end
    end
    -- Fallback names for localized clients
    HUNTER_ASPECT_NAMES["Aspect of the Hawk"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Cheetah"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Monkey"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Pack"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Wild"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Viper"] = true
    HUNTER_ASPECT_NAMES["Aspect of the Beast"] = true

    local function GetCurrentAspectData()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if (aura.name and HUNTER_ASPECT_NAMES[aura.name]) or (type(aura.spellId) == "number" and HUNTER_ASPECT_SPELL_IDS[aura.spellId]) then
                    return aura.name, aura.spellId or aura.name, aura.icon
                end
            end
            return nil, nil, nil
        end
        if IsPlayerAuraDataSecret() then
            return nil, nil, nil
        end
        for index = 1, 40 do
            local auraName, _, _, auraSpellId, _, auraIcon = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end
            if HUNTER_ASPECT_NAMES[auraName] or (type(auraSpellId) == "number" and HUNTER_ASPECT_SPELL_IDS[auraSpellId]) then
                return auraName, auraSpellId or auraName, auraIcon
            end
        end
        return nil, nil, nil
    end

    -- Update aspect icon each frame via ns.UpdateHunterAspect
    local hunterAspectTimer = 0
    local HUNTER_ASPECT_UPDATE_INTERVAL = 0.2
    -- Summon Hawk recorder (same model as SwedgeTimer class_tools_hud
    -- CTH.record_hawk_cast / get_active_hawks): Summon Hawk casts apply no
    -- self aura, so active hawks are counted from cast successes with an
    -- 18s expiry, capped at 2. Display lives on the CD HUD summon_hawk
    -- utility icon (count + duration sweep), not beside the aspect icon.
    local HAWK_SPELL_IDS = { [1293527] = true, [1293526] = true, [1293525] = true, [1293241] = true }
    local HAWK_DURATION = 18
    local HAWK_MAX_ACTIVE = 2
    ---@type number[]
    local hawkCastTimes = {}

    ---@param now number
    local function PruneHawkCasts(now)
        local writeIdx = 0
        for i = 1, #hawkCastTimes do
            local startedAt = hawkCastTimes[i]
            if type(startedAt) == "number" and (now - startedAt) < HAWK_DURATION then
                writeIdx = writeIdx + 1
                hawkCastTimes[writeIdx] = startedAt
            end
        end
        for i = writeIdx + 1, #hawkCastTimes do
            hawkCastTimes[i] = nil
        end
        return hawkCastTimes
    end

    ---@param spellId number?
    function ns.RecordHunterHawkCast(spellId)
        if ns.playerClass ~= "HUNTER" then return end
        if type(spellId) ~= "number" then return end
        local isHawk = HAWK_SPELL_IDS[spellId] == true
        if not isHawk then
            ---@type table?
            local cSpell = rawget(_G, "C_Spell")
            ---@type (fun(spell: number|string):table?)?
            local getInfo = type(cSpell) == "table" and cSpell.GetSpellInfo or nil
            if type(getInfo) == "function" then
                local ok, info = pcall(getInfo, spellId)
                local infoTable = type(info) == "table" and info --[[@as { name: string? }]] or nil
                local spellName = ok and infoTable and ns.SafeString(infoTable.name) or nil
                isHawk = spellName == "Summon Hawk"
            end
        end
        if not isHawk then return end
        local now = GetCurrentTime()
        PruneHawkCasts(now)
        hawkCastTimes[#hawkCastTimes + 1] = now
        while #hawkCastTimes > HAWK_MAX_ACTIVE do
            table.remove(hawkCastTimes, 1)
        end
    end

    -- Returns (count, soonestRemaining, soonestStart, duration) mirroring
    -- SwedgeTimer CTH.get_active_hawks; count 0 when none are active.
    function ns.GetHunterHawkCount()
        local now = GetCurrentTime()
        local hawks = PruneHawkCasts(now)
        local count = #hawks
        if count == 0 then
            return 0, 0, nil, HAWK_DURATION
        end
        local soonestStart = hawks[1]
        local remaining = (soonestStart + HAWK_DURATION) - now
        if remaining < 0 then remaining = 0 end
        return count, remaining, soonestStart, HAWK_DURATION
    end

    --- Per-slot Summon Hawk timing so the Cooldown HUD can render each active
    --  hawk as its own independent aura icon with separate remaining time.
    --  @param slotIndex (number) 1 or 2
    --  @return (boolean) active
    --  @return (number) remaining seconds
    --  @return (number|nil) cast start timestamp
    --  @return (number) total hawk duration (18s)
    function ns.GetHunterHawkSlot(slotIndex)
        local now = GetCurrentTime()
        local hawks = PruneHawkCasts(now)
        local startedAt = hawks[slotIndex]
        if type(startedAt) ~= "number" then
            return false, 0, nil, HAWK_DURATION
        end
        local remaining = (startedAt + HAWK_DURATION) - now
        if remaining < 0 then remaining = 0 end
        return true, remaining, startedAt, HAWK_DURATION
    end

    function ns.ResetHunterHawkCasts()
        for i = #hawkCastTimes, 1, -1 do
            hawkCastTimes[i] = nil
        end
    end

    ---@param elapsed number?
    function ns.UpdateHunterAspect(elapsed)
        local icon = hunterAspectIcon
        if not icon or not ns.rangedBar then return end

        -- Guard: ranged bar may not be fully initialized
        local rangedGetAlpha = ns.rangedBar.GetAlpha
        if not rangedGetAlpha then
            icon:SetAlpha(0)
            return
        end
        local rangedVisible = (rangedGetAlpha(ns.rangedBar) or 0) > 0
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local helperDisabled = (db and db.showHunterRangeHelper == false)
        if not rangedVisible or helperDisabled or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            if icon.SetAlpha then
                icon:SetAlpha(0)
            end
            return
        end

        -- Throttle to avoid per-frame aura scan overhead
        hunterAspectTimer = hunterAspectTimer + (elapsed or 0)
        if hunterAspectTimer < HUNTER_ASPECT_UPDATE_INTERVAL then return end
        hunterAspectTimer = 0

        local aspectName, aspectToken, auraIcon = GetCurrentAspectData()
        if aspectName and not (db and db.showUtilityIcons == false) then
            -- Active Aspects display in the left Class Utility group; keep only
            -- the in-combat missing-aspect alert here so Aspect never duplicates.
            if icon.SetAlpha then
                icon:SetAlpha(0)
            end
            return
        end
        if not aspectName then
            local inCombat = (ns.playerInCombat == true)
            if not inCombat and type(UnitAffectingCombat) == "function" then
                local ok, affectingCombat = pcall(UnitAffectingCombat, "player")
                inCombat = ok and not ns.IsSecretValue(affectingCombat) and affectingCombat == true
            end
            if inCombat then
                -- In combat without any aspect active: display warning alert
                if icon.texture and icon.texture.SetTexture then
                    icon.texture:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
                end
                if icon.border and icon.border.SetColorTexture then
                    icon.border:SetColorTexture(0.9, 0.1, 0.1, 0.9)
                end
                local size = 7
                if type(ns.GetHunterRangeHelperWidth) == "function" then
                    size = ns.GetHunterRangeHelperWidth() or 7
                end
                if type(size) ~= "number" or size < 4 then
                    size = 4
                end
                if icon.SetSize then
                    icon:SetSize(size, size)
                end
                if icon.SetAlpha then
                    icon:SetAlpha(1)
                end
            else
                if icon.SetAlpha then
                    icon:SetAlpha(0)
                end
            end
            return
        end

        -- Restore standard border when aspect is active
        if icon.border and icon.border.SetColorTexture then
            icon.border:SetColorTexture(0, 0, 0, 0.65)
        end

        -- Resolve icon texture: prefer direct aura icon, then ns.GetSpellTexture / GetSpellTexture
        local tex = auraIcon
        if not tex or tex == "" then
            local spellId = tonumber(aspectToken)
            local resolvedSpellId = spellId or aspectName
            if type(GetSpellTexture) == "function" then
                local ok, texturePath = pcall(GetSpellTexture, resolvedSpellId)
                if ok and ((type(texturePath) == "string" and texturePath ~= "") or (type(texturePath) == "number" and texturePath > 0)) then
                    tex = texturePath
                end
            end
        end

        if tex and ((type(tex) == "string" and tex ~= "") or (type(tex) == "number" and tex > 0)) then
            if icon.texture and icon.texture.SetTexture then
                icon.texture:SetTexture(tex)
            end
        end

        -- Size: match the range helper width so it feels proportional
        local size = 7
        if type(ns.GetHunterRangeHelperWidth) == "function" then
            size = ns.GetHunterRangeHelperWidth() or 7
        end
        if type(size) ~= "number" or size < 4 then
            size = 4
        end
        if icon.SetSize then
            icon:SetSize(size, size)
        end

        if icon.SetAlpha then
            icon:SetAlpha(1)
        end
    end

    -- ============================================================
    -- Phase 3: Hunter CD/Buff Duration Icon Group (configurable via hunterBuffIconSize)
    -- ============================================================
    -- Racial ability spell IDs by race
    -- Orc: Blood Fury (20572), Troll: Berserking (26297), Dwarf: Stoneform (20594),
    -- Night Elf: Shadowmeld (58984), Tauren: War Stomp (20549), Draenei: Gift of the Naaru (28880)
    local HUNTER_RACIAL_SPELLS = {
        { spellId = 20572, name = "Blood Fury",        label = "BF",  kind = "buff" },
        { spellId = 26297, name = "Berserking",        label = "BZ",  kind = "buff" },
        { spellId = 20594, name = "Stoneform",         label = "SF",  kind = "buff" },
        { spellId = 58984, name = "Shadowmeld",        label = "SM",  kind = "buff" },
        { spellId = 20549, name = "War Stomp",         label = "WS",  kind = "cd" },
        { spellId = 28880, name = "Gift of the Naaru", label = "GN",  kind = "buff" },
        { spellId = 20600, name = "Perception",        label = "Per", kind = "buff" },
        { spellId = 28730, name = "Arcane Torrent",    label = "AT",  kind = "buff" },
    }
    local HUNTER_TRACKED_SPELLS = {
        -- v0.4.0: Aspect of the Hawk / Trueshot Aura moved to the Class
        -- Utility row (ns.CLASS_UTILITY_SPELLS). The dedicated aspect icon
        -- widget above still shows the active aspect on Classic.
        { spellId = 19574, name = "Bestial Wrath",    label = "BW",   kind = "buff" },
        { spellId = 3045,  name = "Rapid Fire",       label = "RF",   kind = "buff" },
        { spellId = 34692, name = "The Beast Within", label = "TBW",  kind = "buff" },
        { spellId = 6150,  name = "Quick Shots",      label = "QS",   kind = "buff" },
        { spellId = 34949, name = "Rapid Killing",    label = "RK",   kind = "buff" },
        { spellId = 34026, name = "Kill Command",     label = "KC",   kind = "cd" },
        { spellId = 23989, name = "Readiness",        label = "Read", kind = "cd" },
        { spellId = 34477, name = "Misdirection",     label = "MD",   kind = "cd" },
        -- Parry/dodge-gated attacks have no real cooldown; their only limit is
        -- the proc window, so they belong here instead of the Cooldowns HUD.
        {
            spellId = 19306,
            name = "Counterattack",
            label = "CAtk",
            kind = "buff",
            altSpellIds = { [20909] = true, [20910] = true, [27067] = true }
        },
        {
            spellId = 1495,
            name = "Mongoose Bite",
            label = "MB",
            kind = "buff",
            altSpellIds = { [14269] = true, [14270] = true, [14271] = true, [36916] = true }
        },
    }
    MergeTrackedSpells(HUNTER_TRACKED_SPELLS, HUNTER_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.HUNTER then
        MergeTrackedSpells(HUNTER_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.HUNTER)
    end
    local hunterBuffIcons = {}
    local HUNTER_BUFF_UPDATE_INTERVAL = 0.15
    local HUNTER_BUFF_ICON_GAP = 3

    local function GetHunterSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, false)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras (debuffs like Hunter's Mark, Serpent Sting)
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                        GetHarmfulAuraData(
                            "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            -- Filter out GCD (1.5s) from real cooldowns
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        if (info.spellId == 19306 or info.spellId == 1495) and ns.IsReactiveProcActive then
            if ns.IsReactiveProcActive(info) then
                return 99999, 99999, 0
            end
        end
        return nil, nil, nil
    end

    local function CreateHunterBuffIcons()
        if #hunterBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.hunterBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(HUNTER_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(hunterBuffIcons, icon)
        end
    end

    local hunterBuffContext = {
        createIcons = CreateHunterBuffIcons,
        icons = hunterBuffIcons,
        spells = HUNTER_TRACKED_SPELLS,
        getRemaining = GetHunterSpellRemaining,
        toggleKey = "showHunterBuffIcons",
        sizeKey = "hunterBuffIconSize",
        interval = HUNTER_BUFF_UPDATE_INTERVAL,
        gap = HUNTER_BUFF_ICON_GAP,
        timer = 0,
        requireRangedBar = true,
        getReferenceBar = GetDebuffAnchorBar,
        debuffBars = {},
        debuffCount = 7,
        fillDebuffBars = function(bars)
            bars[1] = serpentStingBar
            bars[2] = wingClipBar
            bars[3] = concussionShotBar
            bars[4] = immolationTrapBar
            bars[5] = explosiveTrapBar
            bars[6] = freezingTrapBar
            bars[7] = frostTrapBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdateHunterBuffIcons(elapsed)
        RenderTrackedBuffIcons(hunterBuffContext, elapsed)
    end

    -- ============================================================
    -- Serpent Sting debuff duration bar (Hunter)
    -- ============================================================
    local SERPENT_STING_BAR_HEIGHT = 8
    local SERPENT_STING_FALLBACK_DURATION = 15
    local SERPENT_STING_GLOW_WINDOW = 4
    local serpentStingBar = nil
    local nextSerpentStingUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetSerpentStingGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= SERPENT_STING_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureSerpentStingBar()
        if serpentStingBar then return serpentStingBar end

        serpentStingBar = CreateStatusBar(nil, UIParent)
        serpentStingBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        serpentStingBar:SetStatusBarColor(0.10, 0.85, 0.15, 0.90) -- bright serpent green
        serpentStingBar:SetMinMaxValues(0, 1)
        serpentStingBar:SetValue(0)
        serpentStingBar:SetHeight(SERPENT_STING_BAR_HEIGHT)
        serpentStingBar:EnableMouse(false)

        local bg = serpentStingBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        serpentStingBar.backgroundTexture = bg

        serpentStingBar.glowBorder = CreateGlowBorderFrames(serpentStingBar, 0.1, 0.85, 0.15, 0.85)

        local label = serpentStingBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", serpentStingBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("SS")
        serpentStingBar.label = label

        -- Spell icon (left side)
        local spellIcon = serpentStingBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(SERPENT_STING_BAR_HEIGHT, SERPENT_STING_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", serpentStingBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(27019)
        if texPath then spellIcon:SetTexture(texPath) end
        serpentStingBar.icon = spellIcon

        serpentStingBar:Hide()
        return serpentStingBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetSerpentStingData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isSerpentSting = false
            if type(auraSpellId) == "number" and ns.HUNTER_SERPENT_STING_IDS and ns.HUNTER_SERPENT_STING_IDS[auraSpellId] then
                isSerpentSting = true
            elseif auraName == ns.HUNTER_SERPENT_STING_NAME then
                isSerpentSting = true
            end

            if isSerpentSting and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterSerpentStingBar(force)
        local now = GetCurrentTime()
        if not force and now < nextSerpentStingUpdateAt then return end
        nextSerpentStingUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterSerpentStingBar == false then
            if serpentStingBar then serpentStingBar:Hide() end
            return
        end

        local bar = EnsureSerpentStingBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetSerpentStingData(force)
        if not duration and not expirationTime then
            SetSerpentStingGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = SERPENT_STING_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetSerpentStingGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(27019)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Wing Clip target debuff bar (Hunter melee snare)
    -- ============================================================
    local WING_CLIP_BAR_HEIGHT = 8
    local WING_CLIP_GLOW_WINDOW = 4
    local wingClipBar = nil
    local nextWingClipUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetWingClipGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= WING_CLIP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureWingClipBar()
        if wingClipBar then return wingClipBar end

        wingClipBar = CreateStatusBar(nil, UIParent)
        wingClipBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        wingClipBar:SetStatusBarColor(0.85, 0.75, 0.10, 0.90) -- yellow
        wingClipBar:SetMinMaxValues(0, 1)
        wingClipBar:SetValue(0)
        wingClipBar:SetHeight(WING_CLIP_BAR_HEIGHT)
        wingClipBar:EnableMouse(false)

        local bg = wingClipBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        wingClipBar.backgroundTexture = bg

        wingClipBar.glowBorder = CreateGlowBorderFrames(wingClipBar, 0.85, 0.75, 0.1, 0.85)

        local label = wingClipBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", wingClipBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("WC")
        wingClipBar.label = label

        -- Spell icon (left side)
        local spellIcon = wingClipBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(WING_CLIP_BAR_HEIGHT, WING_CLIP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", wingClipBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(2974)
        if texPath then spellIcon:SetTexture(texPath) end
        wingClipBar.icon = spellIcon

        wingClipBar:Hide()
        return wingClipBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetWingClipData(force)
        local wcName = ns.GetSpellInfo and ns.GetSpellInfo(2974) or "Wing Clip"
        if not wcName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isWC = false
            if type(auraSpellId) == "number" and auraSpellId == 2974 then
                isWC = true
            elseif auraName == wcName then
                isWC = true
            end
            if isWC and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterWingClipBar(force)
        local now = GetCurrentTime()
        if not force and now < nextWingClipUpdateAt then return end
        nextWingClipUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterWingClipBar == false then
            if wingClipBar then wingClipBar:Hide() end
            return
        end

        local bar = EnsureWingClipBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetWingClipData(force)
        if not duration and not expirationTime then
            SetWingClipGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 10 end -- WC has 10s duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetWingClipGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(2974)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Concussion Shot target debuff bar (Hunter ranged snare)
    -- ============================================================
    local CONCUSSION_SHOT_BAR_HEIGHT = 8
    local CONCUSSION_SHOT_GLOW_WINDOW = 4
    local concussionShotBar = nil
    local nextConcussionShotUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetConcussionShotGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= CONCUSSION_SHOT_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureConcussionShotBar()
        if concussionShotBar then return concussionShotBar end

        concussionShotBar = CreateStatusBar(nil, UIParent)
        concussionShotBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        concussionShotBar:SetStatusBarColor(0.55, 0.55, 0.55, 0.90) -- grey
        concussionShotBar:SetMinMaxValues(0, 1)
        concussionShotBar:SetValue(0)
        concussionShotBar:SetHeight(CONCUSSION_SHOT_BAR_HEIGHT)
        concussionShotBar:EnableMouse(false)

        local bg = concussionShotBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        concussionShotBar.backgroundTexture = bg

        concussionShotBar.glowBorder = CreateGlowBorderFrames(concussionShotBar, 0.55, 0.55, 0.55, 0.85)

        local label = concussionShotBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", concussionShotBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("CS")
        concussionShotBar.label = label

        -- Spell icon (left side)
        local spellIcon = concussionShotBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(CONCUSSION_SHOT_BAR_HEIGHT, CONCUSSION_SHOT_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", concussionShotBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local csTexPath = GetSpellTexture and GetSpellTexture(5116)
        if csTexPath then spellIcon:SetTexture(csTexPath) end
        concussionShotBar.icon = spellIcon

        concussionShotBar:Hide()
        return concussionShotBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetConcussionShotData(force)
        local csName = ns.HUNTER_CONCUSSION_SHOT_NAME or (ns.GetSpellInfo and ns.GetSpellInfo(5116) or "Concussion Shot")
        if not csName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isCS = false
            if type(auraSpellId) == "number" and ns.HUNTER_CONCUSSION_SHOT_IDS and ns.HUNTER_CONCUSSION_SHOT_IDS[auraSpellId] then
                isCS = true
            elseif auraName == csName then
                isCS = true
            end
            if isCS and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterConcussionShotBar(force)
        local now = GetCurrentTime()
        if not force and now < nextConcussionShotUpdateAt then return end
        nextConcussionShotUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterConcussionShotBar == false then
            if concussionShotBar then concussionShotBar:Hide() end
            return
        end

        local bar = EnsureConcussionShotBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetConcussionShotData(force)
        if not duration and not expirationTime then
            SetConcussionShotGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 4 end -- CS has 4s duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetConcussionShotGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(5116)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Immolation Trap target debuff bar (Hunter fire trap)
    -- ============================================================
    local IMMOLATION_TRAP_BAR_HEIGHT = 8
    local IMMOLATION_TRAP_GLOW_WINDOW = 4
    local immolationTrapBar = nil
    local nextImmolationTrapUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetImmolationTrapGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= IMMOLATION_TRAP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureImmolationTrapBar()
        if immolationTrapBar then return immolationTrapBar end

        immolationTrapBar = CreateStatusBar(nil, UIParent)
        immolationTrapBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        immolationTrapBar:SetStatusBarColor(0.85, 0.40, 0.10, 0.90) -- fire orange
        immolationTrapBar:SetMinMaxValues(0, 1)
        immolationTrapBar:SetValue(0)
        immolationTrapBar:SetHeight(IMMOLATION_TRAP_BAR_HEIGHT)
        immolationTrapBar:EnableMouse(false)

        local bg = immolationTrapBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        immolationTrapBar.backgroundTexture = bg

        immolationTrapBar.glowBorder = CreateGlowBorderFrames(immolationTrapBar, 0.85, 0.4, 0.1, 0.85)

        local label = immolationTrapBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", immolationTrapBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("IT")
        immolationTrapBar.label = label

        -- Spell icon (left side)
        local spellIcon = immolationTrapBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(IMMOLATION_TRAP_BAR_HEIGHT, IMMOLATION_TRAP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", immolationTrapBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local itFirstId = next(ns.HUNTER_IMMOLATION_TRAP_IDS)
        local itTexPath = itFirstId and GetSpellTexture and GetSpellTexture(itFirstId)
        if itTexPath then spellIcon:SetTexture(itTexPath) end
        immolationTrapBar.icon = spellIcon

        immolationTrapBar:Hide()
        return immolationTrapBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetImmolationTrapData(force)
        local trapName = ns.HUNTER_IMMOLATION_TRAP_NAME or
            (ns.GetSpellInfo and ns.GetSpellInfo(13795) or "Immolation Trap")
        if not trapName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isTrap = false
            if type(auraSpellId) == "number" and ns.HUNTER_IMMOLATION_TRAP_IDS and ns.HUNTER_IMMOLATION_TRAP_IDS[auraSpellId] then
                isTrap = true
            elseif auraName == trapName then
                isTrap = true
            end
            if isTrap and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterImmolationTrapBar(force)
        local now = GetCurrentTime()
        if not force and now < nextImmolationTrapUpdateAt then return end
        nextImmolationTrapUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterImmolationTrapBar == false then
            if immolationTrapBar then immolationTrapBar:Hide() end
            return
        end

        local bar = EnsureImmolationTrapBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetImmolationTrapData(force)
        if not duration and not expirationTime then
            SetImmolationTrapGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 15 end -- Immolation Trap has 15s duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetImmolationTrapGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        bar:Show()
    end

    -- ============================================================
    -- Explosive Trap target debuff bar (Hunter fire trap)
    -- ============================================================
    local EXPLOSIVE_TRAP_BAR_HEIGHT = 8
    local EXPLOSIVE_TRAP_GLOW_WINDOW = 4
    local explosiveTrapBar = nil
    local nextExplosiveTrapUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetExplosiveTrapGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= EXPLOSIVE_TRAP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureExplosiveTrapBar()
        if explosiveTrapBar then return explosiveTrapBar end

        explosiveTrapBar = CreateStatusBar(nil, UIParent)
        explosiveTrapBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        explosiveTrapBar:SetStatusBarColor(0.90, 0.30, 0.10, 0.90) -- red-orange
        explosiveTrapBar:SetMinMaxValues(0, 1)
        explosiveTrapBar:SetValue(0)
        explosiveTrapBar:SetHeight(EXPLOSIVE_TRAP_BAR_HEIGHT)
        explosiveTrapBar:EnableMouse(false)

        local bg = explosiveTrapBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        explosiveTrapBar.backgroundTexture = bg

        explosiveTrapBar.glowBorder = CreateGlowBorderFrames(explosiveTrapBar, 0.9, 0.3, 0.1, 0.85)

        local label = explosiveTrapBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", explosiveTrapBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("ET")
        explosiveTrapBar.label = label

        -- Spell icon (left side)
        local spellIcon = explosiveTrapBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(EXPLOSIVE_TRAP_BAR_HEIGHT, EXPLOSIVE_TRAP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", explosiveTrapBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local etFirstId = next(ns.HUNTER_EXPLOSIVE_TRAP_IDS)
        local etTexPath = etFirstId and GetSpellTexture and GetSpellTexture(etFirstId)
        if etTexPath then spellIcon:SetTexture(etTexPath) end
        explosiveTrapBar.icon = spellIcon

        explosiveTrapBar:Hide()
        return explosiveTrapBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetExplosiveTrapData(force)
        local trapName = ns.HUNTER_EXPLOSIVE_TRAP_NAME or
            (ns.GetSpellInfo and ns.GetSpellInfo(13813) or "Explosive Trap")
        if not trapName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isTrap = false
            if type(auraSpellId) == "number" and ns.HUNTER_EXPLOSIVE_TRAP_IDS and ns.HUNTER_EXPLOSIVE_TRAP_IDS[auraSpellId] then
                isTrap = true
            elseif auraName == trapName then
                isTrap = true
            end
            if isTrap and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterExplosiveTrapBar(force)
        local now = GetCurrentTime()
        if not force and now < nextExplosiveTrapUpdateAt then return end
        nextExplosiveTrapUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterExplosiveTrapBar == false then
            if explosiveTrapBar then explosiveTrapBar:Hide() end
            return
        end

        local bar = EnsureExplosiveTrapBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetExplosiveTrapData(force)
        if not duration and not expirationTime then
            SetExplosiveTrapGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 15 end -- Explosive Trap has 15s duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetExplosiveTrapGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        bar:Show()
    end

    -- ============================================================
    -- Freezing Trap target debuff bar (Hunter CC trap)
    -- ============================================================
    local FREEZING_TRAP_BAR_HEIGHT = 8
    local FREEZING_TRAP_GLOW_WINDOW = 4
    local freezingTrapBar = nil
    local nextFreezingTrapUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetFreezingTrapGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= FREEZING_TRAP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureFreezingTrapBar()
        if freezingTrapBar then return freezingTrapBar end

        freezingTrapBar = CreateStatusBar(nil, UIParent)
        freezingTrapBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        freezingTrapBar:SetStatusBarColor(0.30, 0.65, 0.95, 0.90) -- icy blue
        freezingTrapBar:SetMinMaxValues(0, 1)
        freezingTrapBar:SetValue(0)
        freezingTrapBar:SetHeight(FREEZING_TRAP_BAR_HEIGHT)
        freezingTrapBar:EnableMouse(false)

        local bg = freezingTrapBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        freezingTrapBar.backgroundTexture = bg

        freezingTrapBar.glowBorder = CreateGlowBorderFrames(freezingTrapBar, 0.3, 0.65, 0.95, 0.85)

        local label = freezingTrapBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", freezingTrapBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("FZ")
        freezingTrapBar.label = label

        -- Spell icon (left side)
        local spellIcon = freezingTrapBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(FREEZING_TRAP_BAR_HEIGHT, FREEZING_TRAP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", freezingTrapBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local ftFirstId = next(ns.HUNTER_FREEZING_TRAP_IDS)
        local ftTexPath = ftFirstId and GetSpellTexture and GetSpellTexture(ftFirstId)
        if ftTexPath then spellIcon:SetTexture(ftTexPath) end
        freezingTrapBar.icon = spellIcon

        freezingTrapBar:Hide()
        return freezingTrapBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetFreezingTrapData(force)
        local trapName = ns.HUNTER_FREEZING_TRAP_NAME or (ns.GetSpellInfo and ns.GetSpellInfo(1499) or "Freezing Trap")
        if not trapName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isTrap = false
            if type(auraSpellId) == "number" and ns.HUNTER_FREEZING_TRAP_IDS and ns.HUNTER_FREEZING_TRAP_IDS[auraSpellId] then
                isTrap = true
            elseif auraName == trapName then
                isTrap = true
            end
            if isTrap and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterFreezingTrapBar(force)
        local now = GetCurrentTime()
        if not force and now < nextFreezingTrapUpdateAt then return end
        nextFreezingTrapUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterFreezingTrapBar == false then
            if freezingTrapBar then freezingTrapBar:Hide() end
            return
        end

        local bar = EnsureFreezingTrapBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetFreezingTrapData(force)
        if not duration and not expirationTime then
            SetFreezingTrapGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 10 end -- Freezing Trap has 10s base duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetFreezingTrapGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        bar:Show()
    end

    -- ============================================================
    -- Frost Trap target debuff bar (Hunter slow trap)
    -- ============================================================
    local FROST_TRAP_BAR_HEIGHT = 8
    local FROST_TRAP_GLOW_WINDOW = 4
    local frostTrapBar = nil
    local nextFrostTrapUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetFrostTrapGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= FROST_TRAP_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureFrostTrapBar()
        if frostTrapBar then return frostTrapBar end

        frostTrapBar = CreateStatusBar(nil, UIParent)
        frostTrapBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        frostTrapBar:SetStatusBarColor(0.50, 0.70, 0.95, 0.90) -- pale blue
        frostTrapBar:SetMinMaxValues(0, 1)
        frostTrapBar:SetValue(0)
        frostTrapBar:SetHeight(FROST_TRAP_BAR_HEIGHT)
        frostTrapBar:EnableMouse(false)

        local bg = frostTrapBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        frostTrapBar.backgroundTexture = bg

        frostTrapBar.glowBorder = CreateGlowBorderFrames(frostTrapBar, 0.5, 0.7, 0.95, 0.85)

        local label = frostTrapBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", frostTrapBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("FT")
        frostTrapBar.label = label

        -- Spell icon (left side)
        local spellIcon = frostTrapBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(FROST_TRAP_BAR_HEIGHT, FROST_TRAP_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", frostTrapBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local froFirstId = next(ns.HUNTER_FROST_TRAP_IDS)
        local froTexPath = froFirstId and GetSpellTexture and GetSpellTexture(froFirstId)
        if froTexPath then spellIcon:SetTexture(froTexPath) end
        frostTrapBar.icon = spellIcon

        frostTrapBar:Hide()
        return frostTrapBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetFrostTrapData(force)
        local trapName = ns.HUNTER_FROST_TRAP_NAME or (ns.GetSpellInfo and ns.GetSpellInfo(13809) or "Frost Trap")
        if not trapName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isTrap = false
            if type(auraSpellId) == "number" and ns.HUNTER_FROST_TRAP_IDS and ns.HUNTER_FROST_TRAP_IDS[auraSpellId] then
                isTrap = true
            elseif auraName == trapName then
                isTrap = true
            end
            if isTrap and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateHunterFrostTrapBar(force)
        local now = GetCurrentTime()
        if not force and now < nextFrostTrapUpdateAt then return end
        nextFrostTrapUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showHunterFrostTrapBar == false then
            if frostTrapBar then frostTrapBar:Hide() end
            return
        end

        local bar = EnsureFrostTrapBar()
        if not bar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetFrostTrapData(force)
        if not duration and not expirationTime then
            SetFrostTrapGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 12 end -- Frost Trap has 12s duration

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetFrostTrapGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        bar:Show()
    end

    -- ============================================================
    -- 2-Slot Armed Trap Bar (1 Fire Trap + 1 Frost Trap, 60s arming window)
    -- Tracks armed Fire & Frost traps independently (WoW Forever allows one of
    -- each simultaneously in combat) and hides a slot automatically when its
    -- corresponding debuff lands on the target or the 60s window expires.
    -- ============================================================
    -- Placed (armed-to-despawn) window for the vertical bar. Web-verified
    -- against Wowhead Forever spell data (build 1.60.1): every trap reads
    -- "Trap will exist for 1 min" (placed lifetime 60s), while the trap
    -- SPELL cooldown is a separate shared 30s timer (Nov 2 development
    -- notes; Wowhead Forever Freezing Trap 14310) read live for the icon
    -- sweep below - never hardcoded. (Classic Era: placed 60s, cooldown
    -- 15s per school.)
    local HUNTER_TRAP_PLACED_DURATIONS = {
        immolation = 60,
        explosive = 60,
        freezing = 60,
        frost = 60,
    }
    local HUNTER_TRAP_ARMED_DURATION = 60 -- legacy alias (entry.duration default)
    local HUNTER_TRAP_EXPIRING_GLOW = 5
    local ARMED_TRAP_SLOTS = { "immolation", "explosive", "freezing", "frost" }
    ---@type table<string, number>
    local TRAP_DEFAULT_SPELL = {
        immolation = 13795,
        explosive = 13813,
        freezing = 1499,
        frost = 13809,
    }
    ---@type table<string, SSTTrapIconEntry>
    local trapIconFrames = {}
    local nextTrapIconUpdateAt = 0
    -- Forward-declared so the trap icons can lift above the visible debuff
    -- stack exactly like the proc row (refreshed by the hunter hook below).
    local hunterRestackBars = {}

    ---@type table<string, SSTArmedTrapEntry?>
    ns.hunterArmedTraps = ns.hunterArmedTraps or {
        immolation = nil, explosive = nil, freezing = nil, frost = nil,
    }

    local function GetTrapUtilityIconSize()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local size = db and ns.SafeNumber(db.utilityIconSize) or nil
        if size ~= nil and size >= 16 and size <= 40 then return size end
        return 25
    end

    ---@param slot string
    ---@return SSTTrapIconEntry
    local function EnsureTrapIcon(slot)
        local existing = trapIconFrames[slot]
        if existing then return existing end
        local isFire = (slot == "immolation" or slot == "explosive" or slot == "fire")
        local frame = CreateFrame("Frame", nil, UIParent)
        ---@cast frame SSTTrapFrame
        frame:SetSize(25, 25)
        frame:SetFrameStrata("DIALOG")
        frame:EnableMouse(false)
        local texture = frame:CreateTexture(nil, "ARTWORK")
        texture:SetAllPoints()
        texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local defaultId = TRAP_DEFAULT_SPELL[slot]
        if GetSpellTexture then
            local ok, texPath = pcall(GetSpellTexture, defaultId)
            if ok and texPath ~= nil then texture:SetTexture(texPath) end
        end
        local cooldown = CreateFrame("Cooldown", nil, frame)
        cooldown:SetAllPoints()
        cooldown:SetHideCountdownNumbers(true)
        -- Vertical placed-duration bar ABOVE the icon (own bounds, never
        -- overlapping the icon): full at placement, draining to empty.
        local vbarBg = frame:CreateTexture(nil, "BACKGROUND")
        vbarBg:SetColorTexture(0.05, 0.05, 0.05, 0.75)
        local vbar = CreateStatusBar(nil, frame)
        vbar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
        vbar:SetStatusBarColor(1.0, 0.85, 0.25, 0.95)
        if vbar.SetOrientation then vbar:SetOrientation("VERTICAL") end
        vbar:SetMinMaxValues(0, 1)
        vbar:SetValue(0)
        vbar:EnableMouse(false)
        local glowBorder = CreateGlowBorderFrames(frame, 1.0, 0.85, 0.25, 0.9)
        frame:Hide()
        ---@type SSTTrapIconEntry
        local entry = {
            frame = frame,
            texture = texture,
            cooldown = cooldown,
            vbar = vbar,
            vbarBg = vbarBg,
            glowBorder = glowBorder,
            isFire = isFire,
        }
        trapIconFrames[slot] = entry
        return entry
    end

    ---@param entry { glowBorder: Texture[]? }?
    ---@param remaining number?
    local function SetTrapIconGlow(entry, remaining)
        if not entry or not entry.glowBorder then return end
        local shouldGlow = type(remaining) == "number" and remaining > 0
            and remaining <= HUNTER_TRAP_EXPIRING_GLOW
        for _, edge in ipairs(entry.glowBorder) do
            if shouldGlow then edge:Show() else edge:Hide() end
        end
    end

    -- Trigger detection: springing a trap applies its effect aura to the victim
    -- and consumes the trap. Scan the target's harmful auras for the slot's
    -- effect set (cast by the player) instead of inferring it from the effect
    -- debuff bars' visibility, which itself depends on auras being readable
    -- (SwedgeTimer class_tools_hud parity).
    local TRAP_EFFECT_SCAN = {
        immolation = {
            ids = { 13797, 14298, 14299, 14300, 14301 },
            name = "Immolation Trap",
        },
        explosive = {
            ids = { 13812, 14314, 14315, 27026 },
            name = "Explosive Trap",
        },
        freezing = {
            ids = { 1499, 14310, 14311, 3355, 14308, 14309 },
            name = "Freezing Trap",
        },
        frost = {
            ids = { 13809, 13810 },
            name = "Frost Trap",
        },
    }

    ---@param slot string
    ---@param spellId number
    ---@return boolean
    local function IsTrapEffectId(slot, spellId)
        local scan = TRAP_EFFECT_SCAN[slot]
        if not scan or type(spellId) ~= "number" then return false end
        for i = 1, #scan.ids do
            if scan.ids[i] == spellId then return true end
        end
        return false
    end

    ---@param slot string
    ---@return boolean
    local function IsTrapSlotTriggered(slot)
        -- WoW Forever owns trap springing through TrapCooldownVerdict;
        -- the harmful-aura scan is a Classic/Titanforge signal only.
        if ns.isForever == true then
            return false
        end
        if type(UnitExists) ~= "function" or not UnitExists("target") then
            return false
        end
        local scan = TRAP_EFFECT_SCAN[slot]
        if not scan then
            return false
        end
        for index = 1, 40 do
            local auraName, _, _, _, caster, auraSpellId =
                GetHarmfulAuraData("target", index, "HARMFUL")
            if not auraName then break end
            if caster == "player" then
                if IsTrapEffectId(slot, (tonumber(auraSpellId) --[[@as number]])) or auraName == scan.name then
                    return true
                end
            end
        end
        return false
    end

    local TRAP_KNOWN_IDS = {
        immolation = { 13795, 14302, 14303, 14304, 14305 },
        explosive = { 13813, 14316, 14317, 27025 },
        freezing = { 1499, 14310, 14311 },
        frost = { 13809 },
    }

    ---@param spellID number
    ---@return boolean, boolean?
    local function IsTrapSpellKnown(spellID)
        ---@type table?
        local cSpellBook = rawget(_G, "C_SpellBook")
        ---@type table?
        local enumTbl = rawget(_G, "Enum")
        ---@type number
        local playerBank = enumTbl and enumTbl.SpellBookSpellBank and enumTbl.SpellBookSpellBank.Player or 0
        local lookupOk = true
        if type(cSpellBook) == "table" then
            if type(cSpellBook.IsSpellKnownOrInSpellBook) == "function" then
                local ok, known = pcall(cSpellBook.IsSpellKnownOrInSpellBook, spellID, playerBank, true)
                if ok then
                    if known == true then return true, true end
                else
                    lookupOk = false
                end
            end
            if type(cSpellBook.IsSpellKnown) == "function" then
                local ok, known = pcall(cSpellBook.IsSpellKnown, spellID, playerBank)
                if ok then
                    if known == true then return true, true end
                else
                    lookupOk = false
                end
            end
        end
        ---@type (fun(spellID: number):boolean)?
        local isPlayerSpell = rawget(_G, "IsPlayerSpell")
        if type(isPlayerSpell) == "function" then
            local ok, known = pcall(isPlayerSpell, spellID)
            if ok then
                if known == true then return true, true end
            else
                lookupOk = false
            end
        end
        ---@type (fun(spellID: number, isPet?: boolean):boolean)?
        local isSpellKnown = rawget(_G, "IsSpellKnown")
        if type(isSpellKnown) == "function" then
            local ok, known = pcall(isSpellKnown, spellID)
            if ok then
                if known == true then return true, true end
            else
                lookupOk = false
            end
        end
        return false, lookupOk
    end

    -- Spellbook probes cost up to four pcall'd API calls per candidate ID and
    -- ran for both slots 20 times a second. A short cache keeps the answer
    -- fresh enough for a rank learned mid-fight while cutting that ~20x.
    local TRAP_KNOWN_CACHE_TTL = 1.0
    local trapKnownCache = {}
    ---@param slot string
    ---@return boolean
    local function IsTrapSlotKnown(slot)
        local now = GetCurrentTime()
        local cached = trapKnownCache[slot]
        if cached ~= nil then
            local age = now - cached.at
            -- A negative age means the aligned clock rebased backwards; treat
            -- it as expired so a stale answer is not served until the clock
            -- catches up plus the full TTL.
            if age >= 0 and age < TRAP_KNOWN_CACHE_TTL then
                return cached.known
            end
        end
        local ids = TRAP_KNOWN_IDS[slot] or {}
        local known = false
        local probeOk = true
        for i = 1, #ids do
            local okProbe, probed, lookupOk = pcall(IsTrapSpellKnown, ids[i])
            if not okProbe then
                -- A throwing probe must not end the search or pin a false
                -- negative for the full TTL: mark the result uncached and keep
                -- checking later candidate IDs.
                probeOk = false
            elseif probed then
                known = true
                break
            elseif lookupOk == false then
                -- A failed spellbook lookup is not a clean negative: leave the
                -- result uncached but keep checking later candidate IDs.
                probeOk = false
            end
        end
        if probeOk then
            trapKnownCache[slot] = { at = now, known = known }
        end
        return known
    end
    -- Learning a new trap rank must show the icon immediately, not after TTL.
    function ns.InvalidateTrapKnownCache()
        for i = 1, #ARMED_TRAP_SLOTS do
            trapKnownCache[ARMED_TRAP_SLOTS[i]] = nil
        end
    end

    ---@param slot string
    ---@param entry SSTArmedTrapEntry?
    ---@param now number
    ---@param previewActive boolean?
    ---@param slotIndex integer?
    ---@return boolean
    local function UpdateSingleTrapIcon(slot, entry, now, previewActive, slotIndex)
        local iconEntry = trapIconFrames[slot]
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local utilityVisible = (db and db.showUtilityIcons ~= false)
            and not (ns.IsMinimalMode and ns.IsMinimalMode())
        if not utilityVisible or (db and db.showTrapUtilityIcons == false) then
            if iconEntry then iconEntry.frame:Hide() end
            return false
        end

        local iconSize = GetTrapUtilityIconSize()
        local gap = 3
        ---@type number
        local spellId = (entry and entry.spellId) or TRAP_DEFAULT_SPELL[slot]
        local cdStart, cdDur = QuerySpellCooldown(spellId)
        if cdStart ~= nil and cdDur ~= nil then
            cdStart = ns.SafeNumber(cdStart)
            cdDur = ns.SafeNumber(cdDur)
        end
        local cdRemaining = 0
        if type(cdStart) == "number" and type(cdDur) == "number" and cdDur > 0 and cdStart > 0 then
            cdRemaining = math.max((cdStart + cdDur) - now, 0)
        end
        local triggered = (not previewActive) and entry ~= nil and IsTrapSlotTriggered(slot)
        ---@type boolean
        local visible = previewActive == true or entry ~= nil or cdRemaining > 0 or IsTrapSlotKnown(slot)
        if not visible then
            if iconEntry then iconEntry.frame:Hide() end
            return false
        end

        iconEntry = EnsureTrapIcon(slot)
        if not iconEntry then return false end
        local frame = iconEntry.frame
        if frame._trapIconSize ~= iconSize then
            frame._trapIconSize = iconSize
            frame:SetSize(iconSize, iconSize)
        end

        -- Vertical duration bar size/anchor (above icon, clear of it).
        local vbarH = math.max(10, math.floor(iconSize * 0.6 + 0.5))
        local vbarW = 3
        iconEntry.vbarBg:ClearAllPoints()
        iconEntry.vbarBg:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 1, 1)
        iconEntry.vbarBg:SetSize(vbarW + 2, vbarH + 2)
        iconEntry.vbar:ClearAllPoints()
        iconEntry.vbar:SetPoint("BOTTOMLEFT", frame, "TOPLEFT", 2, 2)
        iconEntry.vbar:SetSize(vbarW, vbarH)

        -- Texture: placed trap's own spell icon wins; else slot default.
        ---@type (string|number)?
        local texPath = entry and entry.icon or nil
        if texPath == nil and GetSpellTexture then
            local ok, tex = pcall(GetSpellTexture, spellId)
            if ok then texPath = tex end
        end
        if texPath ~= nil and frame._trapLastTex ~= texPath then
            frame._trapLastTex = texPath
            iconEntry.texture:SetTexture(texPath)
        end

        -- Cooldown sweep: numeric path, else Forever duration object.
        local cdPainted = false
        if cdRemaining > 0 and type(cdStart) == "number" and type(cdDur) == "number" and cdDur > 0 then
            iconEntry.cooldown:SetCooldown(cdStart, cdDur)
            iconEntry.cooldown:Show()
            cdPainted = true
        else
            ---@type table?
            local cSpell = rawget(_G, "C_Spell")
            if type(cSpell) == "table" and type(cSpell.GetSpellCooldownDuration) == "function"
                and iconEntry.cooldown.SetCooldownFromDurationObject then
                local okObj, durObj = pcall(cSpell.GetSpellCooldownDuration, spellId, true)
                if okObj and durObj ~= nil then
                    local okSet = pcall(iconEntry.cooldown.SetCooldownFromDurationObject,
                        iconEntry.cooldown, durObj --[[@as DurationObject]], true)
                    if okSet then
                        iconEntry.cooldown:Show()
                        cdPainted = true
                    end
                end
            end
        end
        if not cdPainted then
            iconEntry.cooldown:Hide()
        end

        -- Placed-duration vertical bar + expiring glow.
        local remaining = nil
        if entry ~= nil then
            remaining = (entry.expiresAt or 0) - now
            if remaining <= 0 then
                ns.hunterArmedTraps[slot] = nil
                entry = nil
                remaining = nil
            end
        end
        if previewActive then
            if slot == "immolation" then
                remaining = 42
            elseif slot == "explosive" then
                remaining = 48
            elseif slot == "freezing" then
                remaining = 51
            else
                remaining = 55
            end
        end
        if entry ~= nil and remaining ~= nil and not triggered then
            local frac = ns.TrapDurationFraction(remaining, entry.duration or HUNTER_TRAP_ARMED_DURATION)
            if frac ~= nil then
                iconEntry.vbar:SetValue(frac)
                iconEntry.vbar:Show()
                iconEntry.vbarBg:Show()
            else
                iconEntry.vbar:Hide()
                iconEntry.vbarBg:Hide()
            end
            SetTrapIconGlow(iconEntry, remaining)
        else
            iconEntry.vbar:Hide()
            iconEntry.vbarBg:Hide()
            SetTrapIconGlow(iconEntry, 0)
        end

        -- Position beside the standalone Class Utility group on UIParent (never
        -- anchored to swing bars or Forever's native AuraContainer).
        local slotIdx = slotIndex or 0
        frame:ClearAllPoints()
        local offX, offY = 0, 0
        if ns.GetHudGroupOffset then
            offX, offY = ns.GetHudGroupOffset("classUtility")
        end
        frame:SetPoint("RIGHT", UIParent, "CENTER",
            -280 + offX - 24 - slotIdx * (iconSize + gap), -50 + offY)
        frame._trapTriggeredHidden = triggered == true
        frame:Show()
        if triggered then
            frame:Hide()
        end
        return true
    end

    -- Forever trap-spring detection (HunterTrapTimer probe mechanics,
    -- 2026-11-16): on WoW Forever the client fires SPELL_UPDATE_COOLDOWN
    -- with the trap's spell ID when a trap goes (sprung, run out, or taken
    -- out of range), in combat and at any distance, because addons there
    -- cannot read the combat log and enemy auras are secret in combat.
    -- Casts fire it too (GCD + trap-down), discarded by the 0.5s arming
    -- guard + 0.4s confirm window in ns.TrapCooldownVerdict. A second
    -- signal: SPELL_UPDATE_COOLDOWN for spell 1324500 fires exactly when a
    -- Freezing Trap catches an enemy.
    local FREEZE_TOOK_HOLD_SPELL_ID = 1324500
    local TRAP_ARMING_GUARD = 0.5
    local lastTrapSentAtBySlot = { immolation = nil, explosive = nil, freezing = nil, frost = nil }
    local ClearHunterArmedTrap -- forward: defined with the trap lifecycle below

    ---@param spellId number|string?
    ---@param baseSpellId number|string?
    function ns.HandleTrapCooldownEvent(spellId, baseSpellId)
        if ns.isForever ~= true or ns.playerClass ~= "HUNTER" then return end
        local numericId = ns.SafeNumber(spellId) or ns.SafeNumber(baseSpellId)
        if numericId == nil then return end
        local now = GetCurrentTime()
        local traps = ns.hunterArmedTraps
        if numericId == FREEZE_TOOK_HOLD_SPELL_ID then
            local freezingEntry = traps and traps.freezing
            if freezingEntry ~= nil
                and freezingEntry.spellId ~= nil
                and ns.HUNTER_FREEZING_TRAP_IDS
                and ns.HUNTER_FREEZING_TRAP_IDS[freezingEntry.spellId] then
                ClearHunterArmedTrap("freezing")
            end
            return
        end
        for i = 1, #ARMED_TRAP_SLOTS do
            local slot = ARMED_TRAP_SLOTS[i]
            local entry = traps and traps[slot]
            if entry ~= nil and entry.spellId == numericId and entry.goneAt == nil
                and type(entry.startTime) == "number"
                and (now - entry.startTime) >= TRAP_ARMING_GUARD then
                entry.goneAt = now
                entry.goneForStart = entry.startTime
            end
        end
    end

    ---@param slot string
    ---@param traps table<string, SSTArmedTrapEntry?>?
    ---@param now number
    ---@param previewActive boolean?
    ---@return boolean
    local function GetTrapSlotVisibleNow(slot, traps, now, previewActive)
        if previewActive then return true end
        local entry = traps and traps[slot] or nil
        if entry ~= nil then
            return true
        end
        ---@type number
        local spellId = (entry and entry.spellId) or TRAP_DEFAULT_SPELL[slot]
        local cdStart, cdDur = QuerySpellCooldown(spellId)
        cdStart = ns.SafeNumber(cdStart)
        cdDur = ns.SafeNumber(cdDur)
        return cdStart ~= nil and cdDur ~= nil and cdDur > 0 and cdStart > 0
            and ((cdStart + cdDur) - now) > 0
    end

    function ns.GetTrapUtilityExtraWidth()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and (db.showUtilityIcons == false or db.showTrapUtilityIcons == false) then
            return 0
        end
        local now = GetCurrentTime()
        local previewActive = (ns.barTestActive == true)
        local traps = ns.hunterArmedTraps
        local visibleCount = 0
        for i = 1, #ARMED_TRAP_SLOTS do
            if GetTrapSlotVisibleNow(ARMED_TRAP_SLOTS[i], traps, now, previewActive) then
                visibleCount = visibleCount + 1
            end
        end
        return ns.TrapUtilityExtraWidth(visibleCount, GetTrapUtilityIconSize(), 3)
    end

    ---@param force boolean?
    local function UpdateHunterTrapIcons(force)
        local now = GetCurrentTime()
        if not force and now < nextTrapIconUpdateAt then return end
        nextTrapIconUpdateAt = now + 0.05

        -- Forever SPELL_UPDATE_COOLDOWN verdicts: a confirmed sighting
        -- means the trap went (sprung in combat, run out at its last
        -- moment, or taken away out of combat) - clear the slot. The
        -- per-kind effect bars take over the post-spring visuals.
        if ns.isForever == true and ns.hunterArmedTraps then
            for i = 1, #ARMED_TRAP_SLOTS do
                local slot = ARMED_TRAP_SLOTS[i]
                local entry = ns.hunterArmedTraps[slot]
                if entry ~= nil and entry.goneAt ~= nil
                    and entry.goneForStart == entry.startTime then
                    local verdict = ns.TrapCooldownVerdict(
                        entry.expiresAt, entry.goneAt, now, ns.playerInCombat == true,
                        lastTrapSentAtBySlot[slot])
                    if verdict == "sprung" or verdict == "expired" then
                        ClearHunterArmedTrap(slot)
                    elseif verdict == "keep" then
                        entry.goneAt = nil
                        entry.goneForStart = nil
                    end
                end
            end
        end

        local previewActive = (ns.barTestActive == true)
        local traps = ns.hunterArmedTraps
        local nextSlotIdx = 0
        for i = 1, #ARMED_TRAP_SLOTS do
            local slot = ARMED_TRAP_SLOTS[i]
            if UpdateSingleTrapIcon(slot, traps and traps[slot], now, previewActive, nextSlotIdx) then
                nextSlotIdx = nextSlotIdx + 1
            end
        end
    end

    ---@param spellToken number|string?
    ---@return string?, number?
    local function ResolveHunterTrapSlot(spellToken)
        if spellToken == nil then return nil, nil end
        local numericId = tonumber(spellToken)
        if numericId then
            if ns.HUNTER_IMMOLATION_TRAP_IDS and ns.HUNTER_IMMOLATION_TRAP_IDS[numericId] then
                return "immolation", numericId
            end
            if ns.HUNTER_EXPLOSIVE_TRAP_IDS and ns.HUNTER_EXPLOSIVE_TRAP_IDS[numericId] then
                return "explosive", numericId
            end
            if ns.HUNTER_FREEZING_TRAP_IDS and ns.HUNTER_FREEZING_TRAP_IDS[numericId] then
                return "freezing", numericId
            end
            if ns.HUNTER_FROST_TRAP_IDS and ns.HUNTER_FROST_TRAP_IDS[numericId] then
                return "frost", numericId
            end
        end
        if type(spellToken) == "string" then
            if spellToken == ns.HUNTER_IMMOLATION_TRAP_NAME then
                return "immolation", 13795
            elseif spellToken == ns.HUNTER_EXPLOSIVE_TRAP_NAME then
                return "explosive", 13813
            elseif spellToken == ns.HUNTER_FREEZING_TRAP_NAME then
                return "freezing", 1499
            elseif spellToken == ns.HUNTER_FROST_TRAP_NAME then
                return "frost", 13809
            end
        end
        return nil, nil
    end

    ---@param slot string
    ---@param spellId number?
    ---@return string?
    local function NormalizeTrapSlotAlias(slot, spellId)
        if slot == "immolation" or slot == "explosive" or slot == "freezing" or slot == "frost" then
            if slot == "frost" and spellId and ns.HUNTER_FREEZING_TRAP_IDS and ns.HUNTER_FREEZING_TRAP_IDS[spellId] then
                return "freezing"
            end
            return slot
        elseif slot == "fire" then
            if spellId and ns.HUNTER_EXPLOSIVE_TRAP_IDS and ns.HUNTER_EXPLOSIVE_TRAP_IDS[spellId] then
                return "explosive"
            end
            return "immolation"
        end
        return nil
    end

    ---@param slot string
    ---@param spellId number?
    ---@param now number?
    function ns.ArmHunterTrap(slot, spellId, now)
        local normalized = NormalizeTrapSlotAlias(slot, spellId)
        if not normalized then return false end
        local ts = now or GetCurrentTime()
        local name = (ns.GetSpellInfo and spellId and ns.GetSpellInfo(spellId))
            or (normalized == "immolation" and "Immolation Trap")
            or (normalized == "explosive" and "Explosive Trap")
            or (normalized == "freezing" and "Freezing Trap")
            or "Frost Trap"
        local shortName = name:gsub("%s+Trap$", "")
        local icon = (GetSpellTexture and spellId and GetSpellTexture(spellId))
            or (GetSpellTexture and GetSpellTexture(TRAP_DEFAULT_SPELL[normalized] or 13795))
        ns.hunterArmedTraps = ns.hunterArmedTraps or {
            immolation = nil, explosive = nil, freezing = nil, frost = nil,
        }
        -- On WoW Forever only one trap is armed at a time; clear other slots.
        if ns.isForever == true then
            for i = 1, #ARMED_TRAP_SLOTS do
                local other = ARMED_TRAP_SLOTS[i]
                if other ~= normalized then
                    ns.hunterArmedTraps[other] = nil
                end
            end
        end
        local placedDuration = (spellId ~= nil and ns.GetTrapPlacedDuration(spellId) or nil)
            or HUNTER_TRAP_PLACED_DURATIONS[normalized] or HUNTER_TRAP_ARMED_DURATION
        ns.hunterArmedTraps[normalized] = {
            spellId = spellId,
            name = name,
            shortName = shortName,
            icon = icon,
            startTime = ts,
            duration = placedDuration,
            expiresAt = ts + placedDuration,
        }
        UpdateHunterTrapIcons(true)
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
        return true
    end

    ---@param slot string?
    function ClearHunterArmedTrap(slot)
        if not ns.hunterArmedTraps then return end
        if slot == "fire" then
            ns.hunterArmedTraps.immolation = nil
            ns.hunterArmedTraps.explosive = nil
        elseif slot == "frost" then
            ns.hunterArmedTraps.frost = nil
            ns.hunterArmedTraps.freezing = nil
        elseif slot == "immolation" or slot == "explosive" or slot == "freezing" then
            ns.hunterArmedTraps[slot] = nil
        else
            for i = 1, #ARMED_TRAP_SLOTS do
                ns.hunterArmedTraps[ARMED_TRAP_SLOTS[i]] = nil
            end
        end
        UpdateHunterTrapIcons(true)
    end

    ns.ClearHunterArmedTrap = ClearHunterArmedTrap

    ---@param now number?
    ---@return boolean
    function ns.HasActiveHunterArmedTrap(now)
        local traps = ns.hunterArmedTraps
        if not traps then return false end
        local ts = now or GetCurrentTime()
        local active = false
        for i = 1, #ARMED_TRAP_SLOTS do
            local slotName = ARMED_TRAP_SLOTS[i]
            local entry = traps[slotName]
            if entry then
                -- nil expiresAt (description unreadable): no timed expiry;
                -- active until triggered/recast replaces it.
                if entry.expiresAt == nil or entry.expiresAt > ts then
                    active = true
                else
                    traps[slotName] = nil
                end
            end
        end
        return active
    end

    ---@param unit SSTLuaValue?
    ---@param castGUIDOrSpellName SSTLuaValue?
    ---@param spellId SSTLuaValue?
    ---@return boolean
    function ns.HandleHunterTrapSpellcast(unit, castGUIDOrSpellName, spellId)
        if ns.playerClass ~= "HUNTER" then return false end
        ---@type SSTLuaValue?
        local safeUnit = unit
        ---@type SSTLuaValue?
        local safePrimary = castGUIDOrSpellName
        ---@type SSTLuaValue?
        local safeId = spellId
        if ns.Scrub then
            safeUnit, safePrimary, safeId = ns.Scrub(unit, castGUIDOrSpellName, spellId)
        end
        if ns.CanAccessAllValues and not ns.CanAccessAllValues(safeUnit, safePrimary, safeId) then
            return false
        end
        if safeUnit ~= "player" then return false end
        local token = (safeId ~= nil) and safeId or safePrimary
        if token == nil then return false end
        local slot, resolvedId = ResolveHunterTrapSlot(token --[[@as number|string?]])
        if not slot or not ns.ArmHunterTrap then return false end
        return ns.ArmHunterTrap(slot, resolvedId)
    end

    -- UNIT_SPELLCAST_SENT for a trap spell: stamps the slot so the Forever
    -- SPELL_UPDATE_COOLDOWN verdict can tell a fresh cast's own cooldown
    -- event from the standing trap going (HunterTrapTimer CONFIRM rule).
    ---@param spellId number?
    function ns.NoteTrapCastSent(spellId)
        if ns.playerClass ~= "HUNTER" then return end
        local slot = ResolveHunterTrapSlot(spellId)
        if slot ~= nil then
            lastTrapSentAtBySlot[slot] = GetCurrentTime()
        end
    end

    -- Armed traps survive a /reload (they stay in the world; GetTime()
    -- runs on): save on PLAYER_LOGOUT, restore on PLAYER_ENTERING_WORLD
    -- with isReloadingUi. A real logout/login never restores.
    function ns.SaveHunterArmedTraps()
        local db = SuperSwingTimerDB
        if type(db) ~= "table" or not ns.hunterArmedTraps then return end
        local saved = {}
        for i = 1, #ARMED_TRAP_SLOTS do
            local slot = ARMED_TRAP_SLOTS[i]
            local entry = ns.hunterArmedTraps[slot]
            if entry ~= nil and type(entry.spellId) == "number"
                and type(entry.startTime) == "number" then
                saved[#saved + 1] = {
                    slot = slot,
                    spellId = entry.spellId,
                    startTime = entry.startTime,
                    duration = entry.duration,
                }
            end
        end
        db.hunterArmedTrapsSaved = (#saved > 0) and saved or nil
    end

    ---@param isReloadingUi boolean?
    function ns.RestoreHunterArmedTraps(isReloadingUi)
        local db = SuperSwingTimerDB
        if type(db) ~= "table" then return end
        local saved = db.hunterArmedTrapsSaved
        db.hunterArmedTrapsSaved = nil
        if isReloadingUi ~= true or type(saved) ~= "table" or not ns.ArmHunterTrap then return end
        local now = GetCurrentTime()
        ---@type { slot: string, spellId: number, startTime: number }[]
        local validEntries = {}
        for i = 1, #saved do
            local one = saved[i]
            if type(one) == "table"
                and (one.slot == "immolation" or one.slot == "explosive" or one.slot == "freezing" or one.slot == "frost" or one.slot == "fire")
                and type(one.spellId) == "number" and type(one.startTime) == "number" then
                local restoredSlot = NormalizeTrapSlotAlias(one.slot, one.spellId) or one.slot
                local placedDuration = ns.GetTrapPlacedDuration(one.spellId)
                    or HUNTER_TRAP_PLACED_DURATIONS[restoredSlot] or HUNTER_TRAP_ARMED_DURATION
                if (one.startTime + placedDuration) > now then
                    validEntries[#validEntries + 1] = {
                        slot = restoredSlot,
                        spellId = one.spellId,
                        startTime = one.startTime,
                    }
                end
            end
        end
        if #validEntries == 0 then return end
        if ns.isForever == true then
            local newest = validEntries[1]
            for i = 2, #validEntries do
                if validEntries[i].startTime >= newest.startTime then
                    newest = validEntries[i]
                end
            end
            ns.ArmHunterTrap(newest.slot, newest.spellId, newest.startTime)
        else
            for i = 1, #validEntries do
                local entry = validEntries[i]
                ns.ArmHunterTrap(entry.slot, entry.spellId, entry.startTime)
            end
        end
    end

    ns.UpdateHunterTrapIcons = UpdateHunterTrapIcons
    ns.UpdateHunterArmedTrapBars = UpdateHunterTrapIcons -- compat alias (pre-v0.4.0 name)

    local HUNTER_RESTACK_COUNT = 7
    if not ns._hunterHookRegistered then
        ns.RegisterNamedOnUpdateHook("hunter", function(elapsed)
            if ns.UpdateHunterAspect then ns.UpdateHunterAspect(elapsed) end
            UpdateHunterSerpentStingBar(false)
            UpdateHunterWingClipBar(false)
            UpdateHunterConcussionShotBar(false)
            UpdateHunterImmolationTrapBar(false)
            UpdateHunterExplosiveTrapBar(false)
            UpdateHunterFreezingTrapBar(false)
            UpdateHunterFrostTrapBar(false)
            UpdateHunterTrapIcons(false)
            -- Restack all visible debuff bars above the anchor bar dynamically.
            -- Deliberately every frame: slots are rewritten unconditionally so a
            -- bar enabled mid-session is picked up on the next frame (pinned by
            -- ClassHook_RewritesEveryRestackSlot_EveryFrame_NeverLatches).
            hunterRestackBars[1] = serpentStingBar
            hunterRestackBars[2] = wingClipBar
            hunterRestackBars[3] = concussionShotBar
            hunterRestackBars[4] = immolationTrapBar
            hunterRestackBars[5] = explosiveTrapBar
            hunterRestackBars[6] = freezingTrapBar
            hunterRestackBars[7] = frostTrapBar
            RestackDebuffBars(hunterRestackBars, GetDebuffAnchorBar(), nil, HUNTER_RESTACK_COUNT)
            if ns.UpdateHunterPowerBar then
                ns.UpdateHunterPowerBar()
            end
            if ns.UpdateHunterBuffIcons then ns.UpdateHunterBuffIcons(elapsed) end
        end)
        ns._hunterHookRegistered = true
    end
    pcall(UpdateHunterSerpentStingBar, true)
    pcall(UpdateHunterWingClipBar, true)
    pcall(UpdateHunterConcussionShotBar, true)
    pcall(UpdateHunterImmolationTrapBar, true)
    pcall(UpdateHunterExplosiveTrapBar, true)
    pcall(UpdateHunterFreezingTrapBar, true)
    pcall(UpdateHunterFrostTrapBar, true)
    pcall(UpdateHunterTrapIcons, true)
    -- Restack after initial force-update
    RestackDebuffBars(
        { serpentStingBar, wingClipBar, concussionShotBar, immolationTrapBar, explosiveTrapBar, freezingTrapBar,
            frostTrapBar },
        GetDebuffAnchorBar(), nil, HUNTER_RESTACK_COUNT)
    ns.UpdateHunterSerpentStingBar = UpdateHunterSerpentStingBar
    ns.UpdateHunterWingClipBar = UpdateHunterWingClipBar
    ns.UpdateHunterConcussionShotBar = UpdateHunterConcussionShotBar
    ns.UpdateHunterImmolationTrapBar = UpdateHunterImmolationTrapBar
    ns.UpdateHunterExplosiveTrapBar = UpdateHunterExplosiveTrapBar
    ns.UpdateHunterFreezingTrapBar = UpdateHunterFreezingTrapBar
    ns.UpdateHunterFrostTrapBar = UpdateHunterFrostTrapBar
    ns.UpdateHunterPowerBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
end

local function SetupRogue()
    local DEFAULT_ROGUE_QUEUE_WINDOW = 0.08
    local ROGUE_QUEUE_INPUT_CUSHION = 0.03
    local MAX_ROGUE_QUEUE_WINDOW = 0.22
    local ROGUE_CUE_FALLBACK_ALPHA_MULTIPLIER = 0.82
    local ROGUE_SLICE_AND_DICE_BAR_GAP = 2
    local ROGUE_SLICE_AND_DICE_REFRESH_INTERVAL = 0.15
    local ROGUE_ENERGY_TICK_DURATION = 2.0
    local ROGUE_ENERGY_TICK_BAR_WIDTH = ns.ROGUE_ENERGY_TICK_BAR_WIDTH or 4
    local ROGUE_ENERGY_STACK_GAP = 3
    local SLICE_AND_DICE_SPELL_ID = ns.ROGUE_SLICE_AND_DICE_ID or 5171
    local SLICE_AND_DICE_NAME = ns.GetSpellInfo and ns.GetSpellInfo(SLICE_AND_DICE_SPELL_ID) or "Slice and Dice"

    local function GetRogueCueColor()
        return ns.GetBarColor and ns.GetBarColor("rogueSinister") or { r = 1, g = 0, b = 0, a = 0.35 }
    end

    local function GetRogueEnergyTickColor()
        return ns.GetBarColor and ns.GetBarColor("rogueEnergyTick") or { r = 1.0, g = 0.82, b = 0.18, a = 1 }
    end

    local function GetRogueSliceAndDiceColor()
        return ns.GetBarColor and ns.GetBarColor("rogueSliceAndDice") or { r = 0.95, g = 0.82, b = 0.22, a = 0.95 }
    end

    ---@param alphaScale number?
    local function ApplyRogueCueColor(alphaScale)
        local cue = ns.rogueSinisterAssistZone
        if not cue then
            return
        end

        local color = GetRogueCueColor()
        local alpha = color.a ~= nil and color.a or 0.35
        alphaScale = tonumber(alphaScale) or 1
        alpha = math.max(0, math.min(alpha * alphaScale, 1))
        cue:SetColorTexture(color.r or 1, color.g or 0, color.b or 0, alpha)
    end

    local function ApplyRogueEnergyTickColor()
        ---@type SSTStatusBar?
        local tickBar = ns.rogueEnergyTickBar
        if tickBar then
            local tickColor = GetRogueEnergyTickColor()
            tickBar:SetStatusBarColor(
                tickColor.r or 1, tickColor.g or 0.82, tickColor.b or 0.18, tickColor.a ~= nil and tickColor.a or 1
            )
        end

        local totalBar = ns.rogueEnergyTotalBar
        if totalBar then
            totalBar:SetAlpha(0)
            totalBar:SetValue(0)
        end
    end

    -- Combo points (Rogue + Feral Druid), resurrected in v0.4.0; this area
    -- was a hide-everything stub until then. Classic paints from the numeric
    -- GetComboPoints count. Forever makes that value secret while power is
    -- restricted (UnitDocumentation: SecretWhenUnitPowerRestricted), so the
    -- raw value is fed straight into the segment ranges (i-1, i) and is
    -- NEVER compared, floored or formatted in Lua; pips/bar styles show "?"
    -- for the unknown face instead of a fake 0.

    local COMBO_POINT_MAX = 5
    local comboPointSingleBar = nil
    local comboPointCountText = nil

    local function GetComboPointColor()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local colors = db and db.colors or nil
        if ns.playerClass == "DRUID" and colors and colors.druidComboPoints then
            return colors.druidComboPoints
        end
        return (colors and colors.rogueComboPoints) or { r = 1.0, g = 0.18, b = 0.12, a = 0.95 }
    end

    local function EnsureComboPointWidget()
        if ns.rogueComboPointContainer then return ns.rogueComboPointContainer end
        if not ns.mhBar then return nil end
        local container = CreateFrame("Frame", nil, ns.mhBar)
        container:EnableMouse(false)
        ns.rogueComboPointContainer = container
        ns.rogueComboPointBars = {}
        for i = 1, COMBO_POINT_MAX do
            local seg = CreateStatusBar(nil, container)
            seg:SetStatusBarTexture(
                (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
            )
            seg:SetMinMaxValues(i - 1, i)
            seg:SetValue(i - 1)
            seg:EnableMouse(false)
            local bg = seg:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(0, 0, 0, 0.55)
            bg:SetAllPoints()
            seg:Hide()
            ns.rogueComboPointBars[i] = seg
        end
        comboPointSingleBar = CreateStatusBar(nil, container)
        comboPointSingleBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        comboPointSingleBar:SetMinMaxValues(0, COMBO_POINT_MAX)
        comboPointSingleBar:SetValue(0)
        comboPointSingleBar:EnableMouse(false)
        local bg2 = comboPointSingleBar:CreateTexture(nil, "BACKGROUND")
        bg2:SetColorTexture(0, 0, 0, 0.55)
        bg2:SetAllPoints()
        comboPointCountText = comboPointSingleBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        comboPointCountText:SetPoint("CENTER")
        comboPointCountText:SetFont(GetFontPath(), 9, "OUTLINE")
        comboPointCountText:Hide()
        comboPointSingleBar:Hide()
        container:Hide()
        return container
    end

    local function HideComboPointWidget()
        if ns.rogueComboPointContainer then
            ns.rogueComboPointContainer:Hide()
        end
    end

    local nextComboPointRefreshAt = 0
    ---@param force boolean?
    local function UpdateComboPointVisual(force)
        local now = GetCurrentTime()
        if force ~= true and now < nextComboPointRefreshAt then
            return
        end
        nextComboPointRefreshAt = now + 0.05
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local class = ns.playerClass
        local enabled = false
        if class == "ROGUE" and db and db.showRogueComboPoints ~= false then
            enabled = true
        elseif class == "DRUID" and db and db.showDruidComboPoints ~= false then
            local powerType = nil
            if type(UnitPowerType) == "function" then
                local ok, value = pcall(UnitPowerType, "player")
                if ok then powerType = ns.SafeNumber(value) end
            end
            enabled = powerType == 3
        end
        if not enabled or not ns.mhBar or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            HideComboPointWidget()
            return
        end

        local container = EnsureComboPointWidget()
        if not container then return end

        ---@type (fun(unit: string, target: string):number)?
        local getCP = rawget(_G, "GetComboPoints")
        local raw = nil
        local readOk = false
        if type(getCP) == "function" then
            local ok, value = pcall(getCP, "player", "target")
            if ok and value ~= nil then
                raw = value
                readOk = true
            end
        end
        -- Unknown face: a failed/unreadable read paints dim grey + "--" instead
        -- of hiding (SwedgeTimer combo-point unknown-face parity), so an
        -- unreadable count never masquerades as 0. `raw` is still forwarded
        -- untouched to the segment ranges below when readable.
        local count = readOk and ns.GetComboPointCount(raw) or nil

        local anchor = ns.mhBar
        if class == "ROGUE" and ns.rogueSliceAndDiceBar
            and ns.rogueSliceAndDiceBar.GetAlpha and (ns.SafeNumber(ns.rogueSliceAndDiceBar:GetAlpha()) or 0) > 0 then
            anchor = ns.rogueSliceAndDiceBar
        end
        local mhWidth = ns.SafeNumber(ns.mhBar:GetWidth()) or ns.BAR_WIDTH or 240
        local segHeight = (ns.GetRogueComboPointBarHeight and ns.GetRogueComboPointBarHeight(ns.mhBar:GetHeight())) or 4
        local style = db.comboPointStyle or "segments"
        if style ~= "segments" and style ~= "pips" and style ~= "bar" then style = "segments" end
        local color = GetComboPointColor()

        local containerH = style == "bar" and segHeight * 2 or segHeight
        if container._sstCpAnchor ~= anchor or container._sstCpW ~= mhWidth or container._sstCpH ~= containerH then
            container._sstCpAnchor = anchor
            container._sstCpW = mhWidth
            container._sstCpH = containerH
            container:ClearAllPoints()
            container:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 2)
            container:SetSize(mhWidth, containerH)
        end
        container:Show()

        local singleBar = comboPointSingleBar
        local countText = comboPointCountText
        local segBars = ns.rogueComboPointBars
        if style == "segments" then
            if singleBar then singleBar:Hide() end
            local gap = 2
            local segWidth = (mhWidth - gap * (COMBO_POINT_MAX - 1)) / COMBO_POINT_MAX
            for i = 1, COMBO_POINT_MAX do
                local seg = segBars and segBars[i] or nil
                if seg then
                    local segX = (i - 1) * (segWidth + gap)
                    local segValue, segR, segG, segB, segA
                    if count ~= nil then
                        segR = color.r or 1; segG = color.g or 0.18; segB = color.b or 0.12; segA = color.a ~= nil and
                            color.a or 0.95
                        if i <= count then
                            segValue = i
                        else
                            segValue = i - 1
                            segR = segR * 0.25; segG = segG * 0.25; segB = segB * 0.25; segA = 0.95
                        end
                    elseif not readOk then
                        segR, segG, segB, segA = 0.55, 0.55, 0.55, 0.55
                        segValue = i - 1
                    else
                        segR = color.r or 1; segG = color.g or 0.18; segB = color.b or 0.12; segA = color.a ~= nil and
                            color.a or 0.95
                        segValue = raw
                    end
                    -- Secret counts (Forever) bypass the cache entirely: a secret
                    -- value is never compared, only handed to SetValue.
                    local bypassCache = readOk and count == nil and ns.IsSecretValue(raw)
                    if bypassCache or seg._sstSegX ~= segX or seg._sstSegW ~= segWidth or seg._sstSegH ~= segHeight
                        or seg._sstSegVal ~= segValue or seg._sstSegR ~= segR or seg._sstSegG ~= segG
                        or seg._sstSegB ~= segB or seg._sstSegA ~= segA then
                        seg._sstSegX = segX
                        seg._sstSegW = segWidth
                        seg._sstSegH = segHeight
                        seg._sstSegVal = (not bypassCache and type(segValue) == "number") and segValue or nil
                        seg._sstSegR, seg._sstSegG, seg._sstSegB, seg._sstSegA = segR, segG, segB, segA
                        seg:ClearAllPoints()
                        seg:SetPoint("LEFT", container, "LEFT", segX, 0)
                        seg:SetSize(segWidth, segHeight)
                        seg:SetValue(segValue --[[@as number]])
                        seg:SetStatusBarColor(segR, segG, segB, segA)
                    end
                    seg:Show()
                end
            end
        elseif singleBar then
            for i = 1, COMBO_POINT_MAX do
                local seg = ns.rogueComboPointBars[i]
                if seg then seg:Hide() end
            end
            local singleH = style == "bar" and segHeight * 2 or segHeight
            local baseR = color.r or 1; local baseG = color.g or 0.18; local baseB = color.b or 0.12
            local baseA = color.a ~= nil and color.a or 0.95
            local singleR, singleG, singleB, singleA = baseR, baseG, baseB, baseA
            local singleValue
            local textToken = nil
            local textR, textG, textB, textA = baseR, baseG, baseB, baseA
            local textShown = false
            if count ~= nil then
                singleValue = count
                if style == "pips" then
                    textToken = tostring(count)
                    textR, textG, textB, textA = baseR, baseG, baseB, 1
                    textShown = true
                end
            elseif not readOk then
                singleR, singleG, singleB, singleA = 0.55, 0.55, 0.55, 0.55
                singleValue = 0
                if style == "pips" then
                    textToken = "--"
                    textR, textG, textB, textA = 0.6, 0.6, 0.6, 1
                    textShown = true
                end
            else
                singleValue = raw
                if style == "pips" then
                    textToken = "?"
                    textR, textG, textB, textA = 0.6, 0.6, 0.6, 1
                    textShown = true
                end
            end
            -- Secret counts (Forever) bypass the value cache: never compared.
            local bypassCache = readOk and count == nil and ns.IsSecretValue(raw)
            local layoutOrColorChanged = singleBar._sstSingleStyle ~= style
                or singleBar._sstSingleW ~= mhWidth
                or singleBar._sstSingleH ~= singleH
                or singleBar._sstSingleR ~= singleR or singleBar._sstSingleG ~= singleG
                or singleBar._sstSingleB ~= singleB or singleBar._sstSingleA ~= singleA
            if layoutOrColorChanged then
                singleBar._sstSingleStyle = style
                singleBar._sstSingleW = mhWidth
                singleBar._sstSingleH = singleH
                singleBar._sstSingleR, singleBar._sstSingleG, singleBar._sstSingleB, singleBar._sstSingleA = singleR,
                    singleG, singleB, singleA
                singleBar:ClearAllPoints()
                singleBar:SetPoint("LEFT", container, "LEFT", 0, 0)
                singleBar:SetSize(mhWidth, singleH)
                singleBar:SetMinMaxValues(0, COMBO_POINT_MAX)
                singleBar:SetStatusBarColor(singleR, singleG, singleB, singleA)
                singleBar._sstSingleVal = (not bypassCache and type(singleValue) == "number") and singleValue or nil
                singleBar:SetValue(singleValue --[[@as number]])
            elseif bypassCache or singleBar._sstSingleVal ~= singleValue then
                singleBar._sstSingleVal = (not bypassCache and type(singleValue) == "number") and singleValue or nil
                singleBar:SetValue(singleValue --[[@as number]])
            end
            if countText then
                if textShown then
                    if countText._sstCpText ~= textToken or countText._sstCpTextR ~= textR
                        or countText._sstCpTextG ~= textG or countText._sstCpTextB ~= textB then
                        countText._sstCpText = textToken
                        countText._sstCpTextR, countText._sstCpTextG, countText._sstCpTextB, countText._sstCpTextA =
                            textR, textG, textB, textA
                        countText:SetText(textToken)
                        countText:SetTextColor(textR, textG, textB, textA)
                    end
                    countText:Show()
                else
                    if countText._sstCpTextShown ~= false then
                        countText._sstCpTextShown = false
                        countText:Hide()
                    end
                end
            end
            singleBar:Show()
        end
    end
    ns.UpdateComboPointVisual = UpdateComboPointVisual

    local function ApplyRogueComboPointColor()
        UpdateComboPointVisual(true)
    end

    local function ApplyRogueSliceAndDiceColor()
        ---@type SSTStatusBar?
        local sndBar = ns.rogueSliceAndDiceBar
        if not sndBar then
            return
        end

        local color = GetRogueSliceAndDiceColor()
        sndBar:SetStatusBarColor(color.r or 0.95, color.g or 0.82, color.b or 0.22, color.a ~= nil and color.a or 0.95)
    end

    ---@param frameName string
    ---@param width number
    ---@return SSTStatusBar
    local function EnsureRogueVerticalHelperBar(frameName, width)
        ---@type SSTStatusBar?
        local bar = rawget(_G, frameName)
        if not bar then
            bar = CreateStatusBar(frameName, UIParent)
        end
        ---@cast bar SSTStatusBar

        bar:SetStatusBarTexture(ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar")
        if bar.SetOrientation then
            bar:SetOrientation("VERTICAL")
        end
        if bar.SetReverseFill then
            bar:SetReverseFill(false)
        end
        bar:SetSize(width, (ns.mhBar and ns.mhBar:GetHeight()) or ns.BAR_HEIGHT or 15)
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(0)
        bar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
        bar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 1)
        bar:EnableMouse(false)

        ---@type Texture?
        local statusBarTexture = bar:GetStatusBarTexture()
        if statusBarTexture then
            statusBarTexture:SetDrawLayer(ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK")
        end

        local backgroundTexture = bar.backgroundTexture or bar:CreateTexture(nil, "BACKGROUND")
        backgroundTexture:SetAllPoints()
        local backgroundColor = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor()
            or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor)
        backgroundColor = backgroundColor or { r = 0, g = 0, b = 0, a = 0.5 }
        backgroundTexture:SetColorTexture(backgroundColor.r or 0, backgroundColor.g or 0, backgroundColor.b or 0, 1)
        backgroundTexture:SetAlpha(backgroundColor.a ~= nil and backgroundColor.a or 0.5)

        if not bar.borderTextures then
            local borderColor = ns.GetBarBorderColor and ns.GetBarBorderColor()
                or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBorderColor)
            borderColor = borderColor or { r = 0, g = 0, b = 0, a = 1 }
            local borderTop = bar:CreateTexture(nil, "OVERLAY")
            borderTop:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
            borderTop:SetPoint("TOPLEFT", -1, 1)
            borderTop:SetPoint("TOPRIGHT", 1, 1)
            borderTop:SetHeight(1)

            local borderBottom = bar:CreateTexture(nil, "OVERLAY")
            borderBottom:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
            borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
            borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
            borderBottom:SetHeight(1)

            local borderLeft = bar:CreateTexture(nil, "OVERLAY")
            borderLeft:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
            borderLeft:SetPoint("TOPLEFT", -1, 1)
            borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
            borderLeft:SetWidth(1)

            local borderRight = bar:CreateTexture(nil, "OVERLAY")
            borderRight:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
            borderRight:SetPoint("TOPRIGHT", 1, 1)
            borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
            borderRight:SetWidth(1)

            bar.borderTextures = { top = borderTop, bottom = borderBottom, left = borderLeft, right = borderRight }
        end

        bar.backgroundTexture = backgroundTexture
        bar.statusBarTexture = statusBarTexture
        bar:SetAlpha(0)
        return bar
    end

    local function GetPreviewMeleeDuration()
        local mainHandSpeed
        if type(UnitAttackSpeed) == "function" then
            mainHandSpeed = UnitAttackSpeed("player")
        end
        mainHandSpeed = ns.SafeNumber(mainHandSpeed)
        if mainHandSpeed and mainHandSpeed > 0 then
            return mainHandSpeed
        end

        local timer = ns.timers and ns.timers.mh
        if timer and timer.duration and timer.duration > 0 then
            return timer.duration
        end

        return 2.0
    end

    local function GetRogueCueWindow(timerDuration)
        if not timerDuration or timerDuration <= 0 then
            return 0
        end
        local latency = math.max(ns.cachedLatency or 0, 0)
        local window = latency + ROGUE_QUEUE_INPUT_CUSHION
        local maxWindow = math.max(math.min(timerDuration * 0.35, MAX_ROGUE_QUEUE_WINDOW), DEFAULT_ROGUE_QUEUE_WINDOW)
        if window < DEFAULT_ROGUE_QUEUE_WINDOW then
            window = DEFAULT_ROGUE_QUEUE_WINDOW
        elseif window > maxWindow then
            window = maxWindow
        end

        return window
    end

    ---@param delta number?
    local function IsLikelyNaturalRogueEnergyGain(delta)
        delta = tonumber(delta)
        if not delta or delta <= 0 then
            return false
        end

        return (delta >= 18 and delta <= 22) or (delta >= 38 and delta <= 42)
    end

    local function GetRogueEnergyAnchorBar()
        return ns.mhBar
    end

    local function GetRogueEnergyBarHeight(mhBar)
        return (mhBar and mhBar:GetHeight()) or ns.BAR_HEIGHT or 15
    end

    local function GetRogueSliceAndDiceAura()
        if not UnitAura and not UnitBuff then
            return nil
        end

        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.spellId == SLICE_AND_DICE_SPELL_ID or aura.name == SLICE_AND_DICE_NAME then
                    return aura.duration, aura.expirationTime, aura.spellId, aura.name
                end
            end
            return nil
        end
        if IsPlayerAuraDataSecret() then
            return nil
        end
        for index = 1, 40 do
            local auraName, duration, expirationTime, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end

            if auraSpellId == SLICE_AND_DICE_SPELL_ID or auraName == SLICE_AND_DICE_NAME then
                return duration, expirationTime, auraSpellId, auraName
            end
        end

        return nil
    end

    local function SyncRogueSliceAndDiceAura()
        local duration, expirationTime = GetRogueSliceAndDiceAura()
        if type(duration) == "number" and duration > 0 and type(expirationTime) == "number" and expirationTime > 0 then
            ns.rogueSliceAndDiceDuration = duration
            ns.rogueSliceAndDiceExpirationTime = expirationTime
            return true
        end

        ns.rogueSliceAndDiceDuration = nil
        ns.rogueSliceAndDiceExpirationTime = nil
        return false
    end

    ---@param mhBar Frame?
    ---@return Frame?
    local function GetRogueSliceAndDiceAnchorFrame(mhBar)
        return mhBar
    end

    -- UpdateRogueComboPointVisual is UpdateComboPointVisual above (shared
    -- Rogue/Feral widget); alias kept for the existing call sites.
    local UpdateRogueComboPointVisual = UpdateComboPointVisual

    -- Energy pooling wash on the MH bar (SwedgeTimer rogue.lua pooling
    -- tint): a whole-bar ADD wash, full strength at/above the post line,
    -- scaled (0.55) at/above pre while a tick is predicted (anchor known).
    -- There is no energy tick on WoW Forever, so the pre level can never
    -- light there; the post level still applies. Bands come from
    -- ns.GetRoguePoolBand (Swedge rogue_guide.POOL_BANDS data).
    local roguePoolWashTexture = nil
    local roguePoolLastLevel = nil
    local nextRoguePoolRefreshAt = 0
    local function UpdateRoguePoolTint()
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        local function hideWash()
            if roguePoolWashTexture then roguePoolWashTexture:Hide() end
        end
        if db and db.showRoguePoolTint == false then
            roguePoolLastLevel = nil
            hideWash()
            return
        end
        local mhBar = ns.mhBar
        if not mhBar then return end
        if not roguePoolWashTexture then
            roguePoolWashTexture = mhBar:CreateTexture(nil, "OVERLAY", nil, 1)
            roguePoolWashTexture:SetAllPoints()
            roguePoolWashTexture:SetBlendMode("ADD")
            roguePoolWashTexture:Hide()
        end
        local poolNow = GetCurrentTime()
        if poolNow < nextRoguePoolRefreshAt then return end
        nextRoguePoolRefreshAt = poolNow + 0.05
        local energy = nil
        if type(UnitPower) == "function" then
            local ok, value = pcall(UnitPower, "player", 3)
            if ok then energy = ns.SafeNumber(value) end
        end
        if energy == nil then
            roguePoolLastLevel = nil
            hideWash()
            return
        end
        local pre, post = ns.GetRoguePoolBand()
        local level = nil
        if energy >= post then
            level = 1.0
        elseif energy >= pre and ns.rogueEnergyTickStartTime ~= nil then
            level = 0.55
        end
        if level == nil then
            roguePoolLastLevel = nil
            hideWash()
            return
        end
        if roguePoolLastLevel == level then
            roguePoolWashTexture:Show()
            return
        end
        roguePoolLastLevel = level
        roguePoolWashTexture:SetColorTexture(1.0, 0.85, 0.25, 0.35 * level)
        roguePoolWashTexture:Show()
    end

    local ROGUE_TICK_PHASE = { prev = nil, prevAt = nil, anchor = nil, unknown = true }
    local ROGUE_KNOWN_GRANTS = { [15] = true, [25] = true }

    local function UpdateRogueEnergyTickVisual()
        local tickBar = ns.rogueEnergyTickBar
        local mhBar = ns.mhBar
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not tickBar or not mhBar then
            return
        end

        if ns.rogueEnergyTotalBar then
            if ns.rogueEnergyTotalBar._sstEnergyHidden ~= true then
                ns.rogueEnergyTotalBar._sstEnergyHidden = true
                ns.rogueEnergyTotalBar:SetAlpha(0)
                ns.rogueEnergyTotalBar:SetValue(0)
            end
        end

        if ns.playerClass ~= "ROGUE" or ns.isForever == true or db.showRogueEnergyTick == false or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            if tickBar._sstEnergyHidden ~= true then
                tickBar._sstEnergyHidden = true
                tickBar:SetAlpha(0)
                tickBar:SetValue(0)
            end
            return
        end

        local previewActive = ns.barTestActive == true
        local mhVisible = mhBar.GetAlpha and (ns.SafeNumber(mhBar:GetAlpha()) or 0) > 0
        if not previewActive and not mhVisible then
            if tickBar._sstEnergyHidden ~= true then
                tickBar._sstEnergyHidden = true
                tickBar:SetAlpha(0)
                tickBar:SetValue(0)
            end
            return
        end

        local anchorBar = GetRogueEnergyAnchorBar() or mhBar
        local energyHeight = GetRogueEnergyBarHeight(anchorBar)
        -- Anchor/size block only: these values change on resize, not per frame,
        -- and ClearAllPoints forces a full re-layout. The per-frame fill below
        -- (SetValue) is deliberately left outside the guard.
        if tickBar._lastTickW ~= ROGUE_ENERGY_TICK_BAR_WIDTH or tickBar._lastTickH ~= energyHeight
            or tickBar._lastTickRef ~= mhBar then
            tickBar:ClearAllPoints()
            tickBar:SetPoint("TOPRIGHT", mhBar, "TOPLEFT", -ROGUE_ENERGY_STACK_GAP, 0)
            tickBar:SetWidth(ROGUE_ENERGY_TICK_BAR_WIDTH)
            tickBar:SetHeight(energyHeight)
            tickBar:SetMinMaxValues(0, 1)
            tickBar._lastTickW = ROGUE_ENERGY_TICK_BAR_WIDTH
            tickBar._lastTickH = energyHeight
            tickBar._lastTickRef = mhBar
        end

        local now = GetCurrentTime()
        local currentEnergy = UnitPower and ns.SafeNumber(UnitPower("player")) or nil
        local maxEnergy = UnitPowerMax and ns.SafeNumber(UnitPowerMax("player")) or nil
        -- Proven phase only: drive the bar from the predictor. While the phase
        -- is unprovable (just enabled, a spend masked a tick, a proc muddied
        -- the picture) the bar hides instead of showing a drifting estimate.
        local tickIn = ns.PredictEnergyTickIn(ROGUE_TICK_PHASE, now, currentEnergy, maxEnergy,
            ROGUE_ENERGY_TICK_DURATION, 20, ROGUE_KNOWN_GRANTS)
        if tickIn == nil and not previewActive then
            tickBar:SetAlpha(0)
            if tickBar.countdownText then tickBar.countdownText:Hide() end
            return
        end

        local elapsed = now - (ROGUE_TICK_PHASE.anchor or now)
        if elapsed < 0 then
            elapsed = 0
        end
        local tickProgress = (elapsed % ROGUE_ENERGY_TICK_DURATION) / ROGUE_ENERGY_TICK_DURATION
        tickBar:SetValue(tickProgress)
        tickBar._sstEnergyHidden = false
        if currentEnergy == nil then
            -- Restricted power value: keep the existing colour.
            ApplyRogueEnergyTickColor()
        elseif currentEnergy >= 100 then
            tickBar:SetStatusBarColor(1.0, 0.2, 0.2, 1)
        elseif currentEnergy >= 90 then
            tickBar:SetStatusBarColor(1.0, 0.6, 0.2, 1)
        else
            ApplyRogueEnergyTickColor()
        end
        tickBar:SetAlpha(1)

        -- Rogue energy countdown text: show seconds until next tick
        local db2 = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db2.showRogueEnergyCountdown ~= false then
            if not tickBar.countdownText then
                tickBar.countdownText = tickBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                tickBar.countdownText:SetPoint("LEFT", tickBar, "RIGHT", 2, 0)
                tickBar.countdownText:SetJustifyH("LEFT")
                tickBar.countdownText:SetTextColor(1, 1, 1, 0.7)
                tickBar.countdownText:SetFont(GetFontPath(), 9, "OUTLINE")
            end
            local remainingTick = tickIn or (ROGUE_ENERGY_TICK_DURATION - (elapsed % ROGUE_ENERGY_TICK_DURATION))
            tickBar.countdownText:SetText(string.format("%.1f", math.max(remainingTick, 0)))
            tickBar.countdownText:Show()
        elseif tickBar.countdownText then
            tickBar.countdownText:Hide()
        end
    end

    local function UpdateRogueSliceAndDiceVisual()
        local sndBar = ns.rogueSliceAndDiceBar
        local mhBar = ns.mhBar
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not sndBar or not mhBar then
            return
        end

        if ns.playerClass ~= "ROGUE" or db.showRogueSliceAndDice == false or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            sndBar:SetAlpha(0)
            sndBar:SetValue(0)
            if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(sndBar, "snd", false) end
            return
        end

        local previewActive = ns.barTestActive == true
        local mhVisible = mhBar.GetAlpha and (ns.SafeNumber(mhBar:GetAlpha()) or 0) > 0
        if not previewActive and not mhVisible then
            sndBar:SetAlpha(0)
            sndBar:SetValue(0)
            if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(sndBar, "snd", false) end
            return
        end

        local isActive = false
        local progress = 0
        local sndRemaining = 0
        local now = GetCurrentTime()
        if previewActive then
            isActive = true
            progress = 0.66
        else
            if not ns.rogueSliceAndDiceNextRefreshAt or now >= ns.rogueSliceAndDiceNextRefreshAt
                or not ns.rogueSliceAndDiceExpirationTime then
                SyncRogueSliceAndDiceAura()
                ns.rogueSliceAndDiceNextRefreshAt = now + ROGUE_SLICE_AND_DICE_REFRESH_INTERVAL
            end

            local duration = ns.rogueSliceAndDiceDuration
            local expirationTime = ns.rogueSliceAndDiceExpirationTime
            if type(duration) == "number" and duration > 0 and type(expirationTime) == "number" and expirationTime > 0 then
                local remaining = expirationTime - now
                if remaining > 0 then
                    isActive = true
                    sndRemaining = remaining
                    progress = remaining / duration
                else
                    ns.rogueSliceAndDiceDuration = nil
                    ns.rogueSliceAndDiceExpirationTime = nil
                    ns.rogueSliceAndDiceNextRefreshAt = nil
                end
            end
        end

        if not isActive then
            sndBar:SetAlpha(0)
            sndBar:SetValue(0)
            if ns.Glow and ns.Glow.SetBar then ns.Glow.SetBar(sndBar, "snd", false) end
            return
        end

        local anchorFrame = GetRogueSliceAndDiceAnchorFrame(mhBar)
        sndBar:ClearAllPoints()
        sndBar:SetPoint("BOTTOMLEFT", anchorFrame, "TOPLEFT", 0, ROGUE_SLICE_AND_DICE_BAR_GAP)
        sndBar:SetPoint("BOTTOMRIGHT", anchorFrame, "TOPRIGHT", 0, ROGUE_SLICE_AND_DICE_BAR_GAP)
        sndBar:SetHeight(ns.ROGUE_SLICE_AND_DICE_BAR_HEIGHT or 4)
        sndBar:SetMinMaxValues(0, 1)
        sndBar:SetValue(math.max(0, math.min(progress, 1)))
        ApplyRogueSliceAndDiceColor()
        sndBar:SetAlpha(1)
        if ns.Glow and ns.Glow.SetBar then
            local color = GetRogueSliceAndDiceColor()
            ---@type number[]?
            local glowColor = sndBar._sstGlowColor
            if not glowColor then
                glowColor = {}
                sndBar._sstGlowColor = glowColor
            end
            glowColor[1] = color.r or 0.95
            glowColor[2] = color.g or 0.82
            glowColor[3] = color.b or 0.22
            glowColor[4] = color.a or 1
            ns.Glow.SetBar(sndBar, "snd", sndRemaining > 0 and sndRemaining <= 4, glowColor, "autocast")
        end
    end

    ---@param unit string
    local function HandleRogueComboPointsChanged(unit)
        UpdateRogueComboPointVisual()
        UpdateRogueSliceAndDiceVisual()
    end

    ---@param unit string
    ---@param powerType number
    local function HandleRogueEnergyPowerUpdate(unit, powerType)
        if ns.playerClass ~= "ROGUE" or unit ~= "player" or type(UnitPower) ~= "function" then
            return
        end
        if powerType and powerType ~= "ENERGY" then
            return
        end

        local currentEnergy = type(UnitPower) == "function" and ns.SafeNumber(UnitPower("player")) or nil
        if currentEnergy == nil then
            -- Restricted power value: skip the tick estimate instead of
            -- treating the pool as empty.
            return
        end
        local previousEnergy = ns.rogueLastEnergy
        if previousEnergy ~= nil then
            local delta = currentEnergy - previousEnergy
            if IsLikelyNaturalRogueEnergyGain(delta) then
                ns.rogueEnergyTickStartTime = GetCurrentTime()
            end
        end

        ns.rogueLastEnergy = currentEnergy
        UpdateRogueEnergyTickVisual()
    end

    ---@param unit string
    local function HandleRogueSliceAndDiceAura(unit)
        if ns.playerClass ~= "ROGUE" or unit ~= "player" then
            return
        end

        SyncRogueSliceAndDiceAura()
        ns.rogueSliceAndDiceNextRefreshAt = nil
        UpdateRogueSliceAndDiceVisual()
    end

    local function UpdateRogueSinisterAssistVisual()
        local cue = ns.rogueSinisterAssistZone
        local mhBar = ns.mhBar
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not cue or not mhBar then
            return
        end

        if ns.playerClass ~= "ROGUE" or db.showRogueSinisterAssist == false or (ns.IsMinimalMode and ns.IsMinimalMode()) then
            cue:Hide()
            return
        end

        local timer = ns.timers and ns.timers.mh or nil
        local duration = timer and timer.duration or nil
        local activeSwing = timer and timer.state == "swinging" and duration and duration > 0
        local previewActive = ns.barTestActive == true
        if not activeSwing then
            duration = GetPreviewMeleeDuration()
        end

        if (mhBar.GetAlpha and (ns.SafeNumber(mhBar:GetAlpha()) or 0) <= 0) or not duration or duration <= 0 then
            cue:Hide()
            return
        end

        local barWidth = mhBar:GetWidth() or mhBar.barWidth or ns.BAR_WIDTH or 0
        if barWidth <= 0 then
            cue:Hide()
            return
        end

        local cueWindow = GetRogueCueWindow(duration)
        if cueWindow <= 0 then
            cue:Hide()
            return
        end

        local cueWidth = math.min((cueWindow / duration) * barWidth, barWidth)
        cueWidth = math.max(cueWidth, 1)
        local barAnchor = GetOverlayParent(mhBar)
        cue:ClearAllPoints()
        cue:SetPoint("TOPRIGHT", barAnchor, "TOPRIGHT", 0, 0)
        cue:SetPoint("BOTTOMRIGHT", barAnchor, "BOTTOMRIGHT", 0, 0)
        cue:SetWidth(cueWidth)
        local alphaScale = 1
        if not activeSwing and not previewActive then
            alphaScale = ROGUE_CUE_FALLBACK_ALPHA_MULTIPLIER
        end
        ApplyRogueCueColor(alphaScale)
        cue:Show()
    end

    ns.UpdateRogueSinisterAssistColor = ApplyRogueCueColor
    ns.UpdateRogueSinisterAssistVisual = UpdateRogueSinisterAssistVisual
    ns.UpdateRogueEnergyTickColor = ApplyRogueEnergyTickColor
    ns.UpdateRogueEnergyTickVisual = UpdateRogueEnergyTickVisual
    ns.UpdateRogueComboPointColor = ApplyRogueComboPointColor
    ns.UpdateRogueComboPointVisual = UpdateRogueComboPointVisual
    ns.UpdateRogueSliceAndDiceColor = ApplyRogueSliceAndDiceColor
    ns.UpdateRogueSliceAndDiceVisual = UpdateRogueSliceAndDiceVisual
    ns.HandleRogueComboPointsChanged = HandleRogueComboPointsChanged
    ns.HandleRogueEnergyPowerUpdate = HandleRogueEnergyPowerUpdate
    ns.HandleRogueSliceAndDiceAura = HandleRogueSliceAndDiceAura
    -- ============================================================
    -- Rupture target debuff duration bar (Rogue)
    -- ============================================================
    local RUPTURE_BAR_HEIGHT = 8
    local RUPTURE_FALLBACK_DURATION = 16
    local RUPTURE_GLOW_WINDOW = 4
    local ruptureBar = nil
    local nextRuptureUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetRuptureGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= RUPTURE_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureRuptureBar()
        if ruptureBar then return ruptureBar end
        if not ns.mhBar then return nil end

        ruptureBar = CreateStatusBar(nil, ns.mhBar)
        ruptureBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        ruptureBar:SetStatusBarColor(0.60, 0.20, 0.80, 0.90) -- purple
        ruptureBar:SetMinMaxValues(0, 1)
        ruptureBar:SetValue(0)
        ruptureBar:SetHeight(RUPTURE_BAR_HEIGHT)
        ruptureBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        ruptureBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        ruptureBar:EnableMouse(false)

        local bg = ruptureBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.45)
        ruptureBar.backgroundTexture = bg

        ruptureBar.glowBorder = CreateGlowBorderFrames(ruptureBar, 0.6, 0.2, 0.8, 0.85)

        local label = ruptureBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        label:SetPoint("CENTER", ruptureBar, "CENTER", 0, 0)
        label:SetFont(GetFontPath(), 8, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("Rp")
        ruptureBar.label = label

        -- Spell icon (outside left)
        local spellIcon = ruptureBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(RUPTURE_BAR_HEIGHT, RUPTURE_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", ruptureBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(26867)
        if texPath then spellIcon:SetTexture(texPath) end
        ruptureBar.icon = spellIcon

        ruptureBar:Hide()
        ns.rogueRuptureBar = ruptureBar
        return ruptureBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetRuptureData(force)
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId

            local isRupture = false
            if type(auraSpellId) == "number" and ns.ROGUE_RUPTURE_IDS and ns.ROGUE_RUPTURE_IDS[auraSpellId] then
                isRupture = true
            elseif auraName == ns.ROGUE_RUPTURE_NAME then
                isRupture = true
            end

            if isRupture and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateRogueRuptureBar(force)
        local now = GetCurrentTime()
        if not force and now < nextRuptureUpdateAt then return end
        nextRuptureUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showRogueRuptureBar == false then
            if ruptureBar then ruptureBar:Hide() end
            return
        end

        local bar = EnsureRuptureBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if ns.mhBar and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetRuptureData(force)
        if not duration and not expirationTime then
            SetRuptureGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then
            duration = RUPTURE_FALLBACK_DURATION
        end

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetRuptureGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            local _labelTenth = math.floor(math.max(remaining or 0, 0) * 10)
            if bar._sstLabelTenth ~= _labelTenth then
                bar._sstLabelTenth = _labelTenth
                bar.label:SetText(string.format("%.0f", math.max(remaining, 0)))
            end
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(26867)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- ============================================================
    -- Expose Armor target debuff bar (Rogue armor reduction)
    -- ============================================================
    local EXPOSE_ARMOR_BAR_HEIGHT = 8
    local EXPOSE_ARMOR_GLOW_WINDOW = 4
    local exposeArmorBar = nil
    local nextExposeArmorUpdateAt = 0

    ---@param bar SSTStatusBar?
    ---@param remaining number?
    local function SetExposeArmorGlow(bar, remaining)
        if not bar then return end
        if bar.glowBorder then
            local shouldGlow = type(remaining) == "number" and remaining > 0 and remaining <= EXPOSE_ARMOR_GLOW_WINDOW
            for _, edge in ipairs(bar.glowBorder) do
                if shouldGlow then edge:Show() else edge:Hide() end
            end
        end
    end

    local function EnsureExposeArmorBar()
        if exposeArmorBar then return exposeArmorBar end
        if not ns.mhBar then return nil end

        exposeArmorBar = CreateStatusBar(nil, ns.mhBar)
        exposeArmorBar:SetStatusBarTexture(
            (ns.GetBarTexture and ns.GetBarTexture()) or "Interface\\TargetingFrame\\UI-StatusBar"
        )
        exposeArmorBar:SetStatusBarColor(0.50, 0.40, 0.20, 0.90) -- bronze
        exposeArmorBar:SetMinMaxValues(0, 1)
        exposeArmorBar:SetValue(0)
        exposeArmorBar:SetHeight(EXPOSE_ARMOR_BAR_HEIGHT)
        exposeArmorBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        exposeArmorBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
        exposeArmorBar:EnableMouse(false)

        local bg = exposeArmorBar:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0, 0, 0, 0.85)
        exposeArmorBar.backgroundTexture = bg

        exposeArmorBar.glowBorder = CreateGlowBorderFrames(exposeArmorBar, 0.5, 0.4, 0.2, 0.85)

        -- Center label shows "EA" when active
        local label = exposeArmorBar:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        label:SetPoint("CENTER", exposeArmorBar, "CENTER", 0, 1)
        label:SetFont(GetFontPath(), 10, "OUTLINE")
        label:SetTextColor(1.0, 0.85, 0.25, 0.95)
        label:SetText("")
        exposeArmorBar.label = label

        -- Spell icon (outside left)
        local spellIcon = exposeArmorBar:CreateTexture(nil, "OVERLAY")
        spellIcon:SetSize(EXPOSE_ARMOR_BAR_HEIGHT, EXPOSE_ARMOR_BAR_HEIGHT)
        spellIcon:SetPoint("RIGHT", exposeArmorBar, "LEFT", -2, 0)
        spellIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        local texPath = GetSpellTexture and GetSpellTexture(8647)
        if texPath then spellIcon:SetTexture(texPath) end
        exposeArmorBar.icon = spellIcon

        exposeArmorBar:Hide()
        return exposeArmorBar
    end

    ---@param force boolean?
    ---@return number?, number?, number?
    local function GetTargetExposeArmorData(force)
        local eaName = ns.ROGUE_EXPOSE_ARMOR_NAME or (ns.GetSpellInfo and ns.GetSpellInfo(8647) or "Expose Armor")
        if not eaName then return nil end
        for _, _aura in IterateTargetAuras(force) do
            local auraName = _aura.name
            local duration = _aura.duration
            local expirationTime = _aura.expirationTime
            local caster = _aura.caster
            local auraSpellId = _aura.spellId
            local isEA = false
            if type(auraSpellId) == "number" and ns.ROGUE_EXPOSE_ARMOR_IDS and ns.ROGUE_EXPOSE_ARMOR_IDS[auraSpellId] then
                isEA = true
            elseif auraName == eaName then
                isEA = true
            end
            if isEA and (caster == "player" or caster == nil) then
                return duration, expirationTime
            end
        end
        return nil
    end

    ---@param force boolean?
    local function UpdateRogueExposeArmorBar(force)
        local now = GetCurrentTime()
        if not force and now < nextExposeArmorUpdateAt then return end
        nextExposeArmorUpdateAt = now + 0.05

        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if db and db.showRogueExposeArmorBar == false then
            if exposeArmorBar then exposeArmorBar:Hide() end
            return
        end

        local bar = EnsureExposeArmorBar()
        if not bar or not ns.mhBar then return end

        if type(UnitExists) ~= "function" or not UnitExists("target")
            or (type(UnitCanAttack) ~= "function" or not UnitCanAttack("player", "target")) then
            bar:Hide()
            return
        end

        if ns.mhBar and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) <= 0 then
            bar:Hide()
            return
        end

        local duration, expirationTime = GetTargetExposeArmorData(force)
        if not duration and not expirationTime then
            SetExposeArmorGlow(bar, 0)
            bar:Hide()
            return
        end

        duration = tonumber(duration)
        if not duration or duration <= 0 then duration = 30 end -- EA has 30s base, ~6s per CP

        local remaining = duration
        if type(expirationTime) == "number" and expirationTime > 0 then
            remaining = math.max(expirationTime - now, 0)
        end

        ---@cast duration number
        ---@cast remaining number
        bar:SetMinMaxValues(0, duration)
        bar:SetValue(remaining)
        SetExposeArmorGlow(bar, remaining)

        if bar.label and bar.label.SetText then
            bar.label:SetText("EA")
        end

        if bar.icon and not bar.icon:GetTexture() then
            local texPath = GetSpellTexture and GetSpellTexture(8647)
            if texPath then bar.icon:SetTexture(texPath) end
        end

        bar:Show()
    end

    -- Export
    ns.UpdateRogueRuptureBar = UpdateRogueRuptureBar
    ns.UpdateRogueExposeArmorBar = UpdateRogueExposeArmorBar

    ns.OnBarsCreated = function()
        if not ns.mhBar then
            return
        end

        if not ns.rogueSinisterAssistZone then
            local barParent = GetOverlayParent(ns.mhBar)
            if not barParent then return end
            local cue = barParent:CreateTexture(nil, "ARTWORK")
            cue:SetColorTexture(1, 0, 0, 0.35)
            cue:SetPoint("TOPRIGHT", barParent, "TOPRIGHT", 0, 0)
            cue:SetPoint("BOTTOMRIGHT", barParent, "BOTTOMRIGHT", 0, 0)
            cue:SetWidth(0)
            cue:Hide()
            ns.rogueSinisterAssistZone = cue
            if ns.ApplyRogueCueLayer then
                ns.ApplyRogueCueLayer()
            elseif cue.SetDrawLayer then
                cue:SetDrawLayer("OVERLAY", 0)
            end
        end

        if not ns.rogueEnergyTickBar then
            ns.rogueEnergyTickBar = EnsureRogueVerticalHelperBar(
                "SuperSwingTimerRogueEnergyTickBar", ROGUE_ENERGY_TICK_BAR_WIDTH
            )
        end

        if ns.rogueEnergyTotalBar then
            ns.rogueEnergyTotalBar:SetAlpha(0)
            ns.rogueEnergyTotalBar:SetValue(0)
        end
        if ns.rogueComboPointContainer then
            ns.rogueComboPointContainer:Hide()
        end
        if ns.rogueComboPointBars then
            for _, bar in ipairs(ns.rogueComboPointBars) do
                if bar then
                    bar:SetAlpha(0)
                    bar:SetValue(0)
                end
            end
        end

        if not ns.rogueSliceAndDiceBar then
            ---@type SSTStatusBar?
            local sndBar = rawget(_G, "SuperSwingTimerRogueSliceAndDiceBar")
            if not sndBar then
                sndBar = CreateStatusBar("SuperSwingTimerRogueSliceAndDiceBar", UIParent)
            end
            ---@cast sndBar SSTStatusBar
            sndBar:SetStatusBarTexture(
                ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            )
            sndBar:SetSize(
                (ns.mhBar and ns.mhBar:GetWidth()) or ns.BAR_WIDTH or 240, ns.ROGUE_SLICE_AND_DICE_BAR_HEIGHT or 4
            )
            sndBar:SetMinMaxValues(0, 1)
            sndBar:SetValue(0)
            sndBar:SetFrameStrata((ns.mhBar and ns.mhBar:GetFrameStrata()) or "MEDIUM")
            sndBar:SetFrameLevel(((ns.mhBar and ns.SafeNumber(ns.mhBar:GetFrameLevel())) or 0) + 1)
            sndBar:EnableMouse(false)
            ---@type Texture?
            local statusBarTexture = sndBar:GetStatusBarTexture()
            if statusBarTexture then
                statusBarTexture:SetDrawLayer(ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK")
            end

            local backgroundTexture = sndBar.backgroundTexture or sndBar:CreateTexture(nil, "BACKGROUND")
            backgroundTexture:SetAllPoints()
            local backgroundColor = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor()
                or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor)
            backgroundColor = backgroundColor or { r = 0, g = 0, b = 0, a = 0.5 }
            backgroundTexture:SetColorTexture(backgroundColor.r or 0, backgroundColor.g or 0, backgroundColor.b or 0, 1)
            backgroundTexture:SetAlpha(backgroundColor.a ~= nil and backgroundColor.a or 0.5)

            if not sndBar.borderTextures then
                local borderColor = ns.GetBarBorderColor and ns.GetBarBorderColor()
                    or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBorderColor)
                borderColor = borderColor or { r = 0, g = 0, b = 0, a = 1 }
                local borderTop = sndBar:CreateTexture(nil, "OVERLAY")
                borderTop:SetColorTexture(
                    borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1
                )
                borderTop:SetPoint("TOPLEFT", -1, 1)
                borderTop:SetPoint("TOPRIGHT", 1, 1)
                borderTop:SetHeight(1)

                local borderBottom = sndBar:CreateTexture(nil, "OVERLAY")
                borderBottom:SetColorTexture(
                    borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1
                )
                borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
                borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
                borderBottom:SetHeight(1)

                local borderLeft = sndBar:CreateTexture(nil, "OVERLAY")
                borderLeft:SetColorTexture(
                    borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1
                )
                borderLeft:SetPoint("TOPLEFT", -1, 1)
                borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
                borderLeft:SetWidth(1)

                local borderRight = sndBar:CreateTexture(nil, "OVERLAY")
                borderRight:SetColorTexture(
                    borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1
                )
                borderRight:SetPoint("TOPRIGHT", 1, 1)
                borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
                borderRight:SetWidth(1)

                sndBar.borderTextures = {
                    top = borderTop,
                    bottom = borderBottom,
                    left = borderLeft,
                    right = borderRight
                }
            end

            sndBar.backgroundTexture = backgroundTexture
            sndBar.statusBarTexture = statusBarTexture
            sndBar:SetAlpha(0)
            ns.rogueSliceAndDiceBar = sndBar
        end

        ApplyRogueCueColor()
        if ns.ApplyRogueCueLayer then
            ns.ApplyRogueCueLayer()
        end
        ApplyRogueEnergyTickColor()
        ApplyRogueSliceAndDiceColor()
        ns.rogueLastEnergy = (UnitPower and ns.SafeNumber(UnitPower("player"))) or ns.rogueLastEnergy
        if not ns.rogueEnergyTickStartTime then
            ns.rogueEnergyTickStartTime = GetCurrentTime()
        end
        ns.rogueSliceAndDiceNextRefreshAt = nil
        SyncRogueSliceAndDiceAura()

        -- Register Rogue OnUpdate hook (sinister assist + energy + SnD + rupture + expose)
        -- Hoisted debuff-bar list: RestackDebuffBars() runs every frame and a fresh
        -- literal there is a per-frame table allocation; re-writing the slots of
        -- this pre-allocated table costs a few field writes and no allocation. The
        -- slots are refreshed EVERY frame, never latched: the bars are created
        -- lazily by their Ensure* helpers behind their config toggles, so a bar
        -- enabled mid-session must still be picked up here.
        -- The slot count is stated once here and passed to every RestackDebuffBars
        -- call for this class, so a nil slot is skipped rather than truncating the walk.
        local ROGUE_RESTACK_COUNT = 2
        local rogueRestackBars = {}
        ns.RegisterNamedOnUpdateHook("rogue", function(elapsed)
            UpdateRogueSinisterAssistVisual()
            UpdateComboPointVisual()
            UpdateRoguePoolTint()
            UpdateWeaponEnchantIcons()
            UpdateRogueEnergyTickVisual()
            UpdateRogueSliceAndDiceVisual()
            UpdateRogueRuptureBar(false)
            UpdateRogueExposeArmorBar(false)
            if ns.UpdateRoguePowerBar then
                ns.UpdateRoguePowerBar()
            end
            -- Restack all visible debuff bars above MH dynamically
            rogueRestackBars[1] = ruptureBar
            rogueRestackBars[2] = exposeArmorBar
            RestackDebuffBars(rogueRestackBars, ns.mhBar, nil, ROGUE_RESTACK_COUNT)
            if ns.UpdateRogueBuffIcons then ns.UpdateRogueBuffIcons(elapsed) end
        end)

        pcall(UpdateRogueRuptureBar, true)
        pcall(UpdateRogueExposeArmorBar, true)
        -- Restack after initial force-update
        RestackDebuffBars({ ruptureBar, exposeArmorBar }, ns.mhBar, nil, ROGUE_RESTACK_COUNT)
        -- Update power bar immediately on bars creation (also driven by OnUpdate hook above)
        if ns.UpdateRoguePowerBar then
            ns.UpdateRoguePowerBar()
        end
    end

    -- Phase 2: Rogue Adrenaline Rush CD + duration bar
    local ADRENALINE_RUSH_SPELL_ID = ns.ROGUE_ADRENALINE_RUSH_ID or 13750
    local ADRENALINE_RUSH_NAME = ns.ROGUE_ADRENALINE_RUSH_NAME or (ns.GetSpellInfo
            and ns.GetSpellInfo(ADRENALINE_RUSH_SPELL_ID))
        or "Adrenaline Rush"
    local adrenalineRushBar = nil
    local adrenalineRushTimer = 0
    local ADRENALINE_RUSH_REFRESH_INTERVAL = 0.1

    local function GetAdrenalineRushAuraData()
        local iter = ns.IteratePlayerAuras(false)
        if iter then
            for _, aura in iter do
                if aura.spellId == ADRENALINE_RUSH_SPELL_ID or aura.name == ADRENALINE_RUSH_NAME then
                    return aura.name, aura.duration, aura.expirationTime, aura.spellId
                end
            end
            return nil
        end
        if IsPlayerAuraDataSecret() then
            return nil
        end
        for index = 1, 40 do
            local auraName, duration, expirationTime, auraSpellId = GetHelpfulAuraData("player", index)
            if not auraName then
                break
            end

            if auraSpellId == ADRENALINE_RUSH_SPELL_ID or auraName == ADRENALINE_RUSH_NAME then
                return auraName, duration, expirationTime, auraSpellId
            end
        end

        return nil
    end

    ns.ForceRogueAdrenalineRushRefresh = function()
        adrenalineRushTimer = ADRENALINE_RUSH_REFRESH_INTERVAL
        if ns.UpdateRogueAdrenalineRush then
            ns.UpdateRogueAdrenalineRush(ADRENALINE_RUSH_REFRESH_INTERVAL)
        end
    end

    ---@param elapsed number?
    function ns.UpdateRogueAdrenalineRush(elapsed)
        if not ns.mhBar then return end
        ---@type SSTSavedDB
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if not db or db.showRogueAdrenalineRushBar == false then
            if adrenalineRushBar then adrenalineRushBar:Hide() end
            return
        end
        if not adrenalineRushBar then
            adrenalineRushBar = CreateStatusBar(nil, UIParent)
            adrenalineRushBar:SetSize(60, ns.ROGUE_ADRENALINE_RUSH_BAR_HEIGHT or 4)
            adrenalineRushBar:SetPoint("TOP", ns.rogueSliceAndDiceBar or ns.mhBar, "BOTTOM", 0, -2)
            adrenalineRushBar:SetStatusBarTexture(
                ns.GetBarTexture and ns.GetBarTexture() or "Interface\\TargetingFrame\\UI-StatusBar"
            )
            local arColor = ns.GetBarColor and ns.GetBarColor("adrenalineRushBar")
                or { r = 1.0, g = 0.30, b = 0.30, a = 0.85 }
            adrenalineRushBar:SetStatusBarColor(arColor.r, arColor.g, arColor.b, arColor.a)
            adrenalineRushBar:SetMinMaxValues(0, 1)
            adrenalineRushBar:SetValue(0)
            adrenalineRushBar:EnableMouse(false)
            local bg = adrenalineRushBar:CreateTexture(nil, "BACKGROUND")
            bg:SetColorTexture(0, 0, 0, 0.5)
            bg:SetAllPoints()
            local label = adrenalineRushBar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            label:SetPoint("LEFT", adrenalineRushBar, "RIGHT", 2, 0)
            label:SetJustifyH("LEFT")
            label:SetTextColor(1.0, 0.30, 0.30, 0.85)
            label:SetFont(GetFontPath(), 8, "OUTLINE")
            adrenalineRushBar.label = label
        end

        adrenalineRushTimer = adrenalineRushTimer + (elapsed or 0)
        if adrenalineRushTimer < ADRENALINE_RUSH_REFRESH_INTERVAL then return end
        adrenalineRushTimer = 0

        local now = GetCurrentTime()
        local auraName, auraDuration, auraExpirationTime = GetAdrenalineRushAuraData()
        if auraName then
            local remaining = 0
            if type(auraExpirationTime) == "number" and auraExpirationTime > 0 then
                remaining = math.max(auraExpirationTime - now, 0)
            elseif type(auraDuration) == "number" and auraDuration > 0 then
                remaining = auraDuration
            end

            local duration = (type(auraDuration) == "number" and auraDuration > 0) and auraDuration or 15
            adrenalineRushBar:SetMinMaxValues(0, duration)
            adrenalineRushBar:SetValue(math.max(remaining, 0))
            adrenalineRushBar:Show()
            if adrenalineRushBar.label then
                adrenalineRushBar.label:SetText(string.format("%.0fs", math.max(remaining, 0)))
            end
            return
        end

        local start, duration = QuerySpellCooldown(ADRENALINE_RUSH_SPELL_ID)
        if not start or not duration or duration <= 2.5 then
            adrenalineRushBar:Hide()
            return
        end
        local remaining = math.max((start + duration) - now, 0)
        adrenalineRushBar:SetMinMaxValues(0, duration)
        adrenalineRushBar:SetValue(remaining)
        adrenalineRushBar:Show()
        if adrenalineRushBar.label then
            adrenalineRushBar.label:SetText(string.format("%.0fs", remaining))
        end
    end

    -- ============================================================
    -- Phase 3: Rogue CD/Buff Duration Icon Group
    -- ============================================================
    local ROGUE_RACIAL_SPELLS = {
        { spellId = 20572, name = "Blood Fury",           label = "BF",   kind = "buff" },
        { spellId = 26297, name = "Berserking",           label = "BZ",   kind = "buff" },
        { spellId = 20594, name = "Stoneform",            label = "SF",   kind = "buff" },
        { spellId = 58984, name = "Shadowmeld",           label = "SM",   kind = "buff" },
        { spellId = 20589, name = "Escape Artist",        label = "EA",   kind = "buff" },
        { spellId = 7744,  name = "Will of the Forsaken", label = "WotF", kind = "buff" },
        { spellId = 20600, name = "Perception",           label = "Per",  kind = "buff" },
        { spellId = 28730, name = "Arcane Torrent",       label = "AT",   kind = "buff" },
    }
    local ROGUE_TRACKED_SPELLS = {
        { spellId = 5171,  name = "Slice and Dice",   label = "SnD",  kind = "buff" },
        { spellId = 13750, name = "Adrenaline Rush",  label = "AR",   kind = "buff" },
        { spellId = 13877, name = "Blade Flurry",     label = "BF",   kind = "buff" },
        { spellId = 14177, name = "Cold Blood",       label = "CB",   kind = "buff", allowUntimed = true },
        { spellId = 5277,  name = "Evasion",          label = "Eva",  kind = "buff" },
        { spellId = 2983,  name = "Sprint",           label = "Spr",  kind = "buff" },
        { spellId = 1856,  name = "Vanish",           label = "Van",  kind = "buff" },
        { spellId = 14179, name = "Premeditation",    label = "Pre",  kind = "buff" },
        { spellId = 36554, name = "Shadowstep",       label = "ShS",  kind = "buff" },
        { spellId = 31209, name = "Cloak of Shadows", label = "CoS",  kind = "buff" },
        -- Parry-gated, no real cooldown: the proc window is the only limit.
        { spellId = 14251, name = "Riposte",          label = "Rip",  kind = "buff" },
        -- External buffs (party/raid-wide, consumables, not learned spells):
        { spellId = 2825,  name = "Bloodlust",        label = "BL",   kind = "buff", external = true },
        { spellId = 32182, name = "Heroism",          label = "Hero", kind = "buff", external = true },
        { spellId = 35476, name = "Drums of Battle",  label = "DoB",  kind = "buff", external = true },
        { spellId = 35477, name = "Drums of Speed",   label = "DoS",  kind = "buff", external = true },
        { spellId = 28507, name = "Haste Potion",     label = "HP",   kind = "buff", external = true },
    }
    MergeTrackedSpells(ROGUE_TRACKED_SPELLS, ROGUE_RACIAL_SPELLS)
    if ns.SOD_TRACKED_SPELLS and ns.SOD_TRACKED_SPELLS.ROGUE then
        MergeTrackedSpells(ROGUE_TRACKED_SPELLS, ns.SOD_TRACKED_SPELLS.ROGUE)
    end

    local rogueBuffIcons = {}
    local ROGUE_BUFF_UPDATE_INTERVAL = 0.15
    local ROGUE_BUFF_ICON_GAP = 3

    local function GetRogueSpellRemaining(info)
        -- Step 1: Match against the shared player-aura snapshot (one scan per
        -- tick serves every tracked spell instead of one scan per spell).
        local remaining, total, stacks, matched = GetTrackedSpellRemaining(info, info.allowUntimed == true)
        if matched then
            return remaining, total, stacks
        end
        -- Step 2: For CD-type, scan target harmful auras (debuffs like Rupture)
        if info.kind == "cd" then
            if type(UnitExists) == "function" and UnitExists("target")
                and type(UnitCanAttack) == "function" and UnitCanAttack("player", "target") then
                for index = 1, 40 do
                    local debuffName, debuffCount, debuffDuration, debuffExpiration, caster, debuffSpellId =
                    GetHarmfulAuraData(
                        "target", index)
                    if not debuffName then break end
                    if caster == "player" and (debuffSpellId == info.spellId or (info.altSpellIds and debuffSpellId and info.altSpellIds[debuffSpellId]) or debuffName == info.name) then
                        if type(debuffExpiration) == "number" and debuffExpiration > 0 then
                            return math.max(debuffExpiration - GetCurrentTime(), 0), math.max(debuffDuration or 1, 1),
                                debuffCount or 0
                        end
                        return nil, nil, nil
                    end
                end
            end
            -- Step 3: Fall back to cooldown tracking
            local startTime, cdDuration = QuerySpellCooldown(info.spellId --[[@as number|string]])
            if type(startTime) ~= "number" or type(cdDuration) ~= "number" or (cdDuration or 0) <= 0 then
                return nil, nil, nil
            end
            -- Filter out GCD (1.5s) from real cooldowns
            if cdDuration <= 2.5 then
                return nil, nil, nil
            end
            local cdRemaining = math.max((startTime + cdDuration) - GetCurrentTime(), 0)
            if cdRemaining <= 0 then return nil, nil, nil end
            return cdRemaining, cdDuration, 0
        end
        if info.spellId == 14251 and ns.IsReactiveProcActive then
            if ns.IsReactiveProcActive(info) then
                return 99999, 99999, 0
            end
        end
        return nil, nil, nil
    end

    local function CreateRogueBuffIcons()
        if #rogueBuffIcons > 0 then return end
        local iconSize = SuperSwingTimerDB and SuperSwingTimerDB.rogueBuffIconSize or 25
        if type(iconSize) ~= "number" or iconSize <= 0 then iconSize = 25 end

        for _, spell in ipairs(ROGUE_TRACKED_SPELLS) do
            local icon = CreateFrame("Frame", nil, UIParent)
            icon:SetSize(iconSize, iconSize)
            icon:SetFrameStrata("DIALOG")
            icon:EnableMouse(false)
            icon.texture = icon:CreateTexture(nil, "BACKGROUND")
            icon.texture:SetAllPoints()
            icon.texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            local texPath = GetSpellTexture and GetSpellTexture(spell.spellId)
            if texPath then icon.texture:SetTexture(texPath) end
            icon.glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
            icon.glow:SetAllPoints()
            icon.glow:SetColorTexture(1, 0.85, 0, 0)
            icon.glow:SetBlendMode("ADD")
            -- 4-edge outline border (not a full-face overlay)
            icon.border = {}
            icon.border.top = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.top:SetPoint("TOPLEFT", -1, 1)
            icon.border.top:SetPoint("TOPRIGHT", 1, 1)
            icon.border.top:SetHeight(1)
            icon.border.top:SetColorTexture(0, 0, 0, 0.65)
            icon.border.bottom = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.bottom:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.bottom:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.bottom:SetHeight(1)
            icon.border.bottom:SetColorTexture(0, 0, 0, 0.65)
            icon.border.left = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.left:SetPoint("TOPLEFT", -1, 1)
            icon.border.left:SetPoint("BOTTOMLEFT", -1, -1)
            icon.border.left:SetWidth(1)
            icon.border.left:SetColorTexture(0, 0, 0, 0.65)
            icon.border.right = icon:CreateTexture(nil, "OVERLAY", nil, -1)
            icon.border.right:SetPoint("TOPRIGHT", 1, 1)
            icon.border.right:SetPoint("BOTTOMRIGHT", 1, -1)
            icon.border.right:SetWidth(1)
            icon.border.right:SetColorTexture(0, 0, 0, 0.65)
            icon.durationText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
            icon.durationText:SetJustifyH("CENTER")
            icon.durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            icon.durationText:SetTextColor(1, 1, 1, 0.95)
            icon.durationText:Hide()
            icon.countText = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
            icon.countText:SetJustifyH("RIGHT")
            icon.countText:SetFont(GetFontPath(), 11, "OUTLINE")
            icon.countText:SetTextColor(1, 1, 1, 1)
            icon.countText:Hide()
            icon:Hide()
            icon.spellId = spell.spellId
            icon.label = spell.label
            icon.kind = spell.kind
            table.insert(rogueBuffIcons, icon)
        end
    end

    local rogueBuffContext = {
        createIcons = CreateRogueBuffIcons,
        icons = rogueBuffIcons,
        spells = ROGUE_TRACKED_SPELLS,
        getRemaining = GetRogueSpellRemaining,
        toggleKey = "showRogueBuffIcons",
        sizeKey = "rogueBuffIconSize",
        interval = ROGUE_BUFF_UPDATE_INTERVAL,
        gap = ROGUE_BUFF_ICON_GAP,
        timer = 0,
        debuffBars = {},
        debuffCount = 2,
        fillDebuffBars = function(bars)
            bars[1] = ruptureBar
            bars[2] = exposeArmorBar
        end,
    }

    ---@param elapsed number?
    function ns.UpdateRogueBuffIcons(elapsed)
        RenderTrackedBuffIcons(rogueBuffContext, elapsed)
    end

    -- ============================================================
    -- Rogue: power bar update (energy).
    -- ============================================================
    ns.UpdateRoguePowerBar = function()
        if ns.UpdatePlayerPowerBarFromFrame then
            ns.UpdatePlayerPowerBarFromFrame()
        elseif ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
end

-- ============================================================
-- Unified Multi-Class Resource/Power Bar Engine
-- ============================================================

---@param powerType number?
---@param powerToken string?
---@param customColor SSTColor?
---@return SSTColor
local function ResolvePowerBarColor(powerType, powerToken, customColor)
    if customColor and (customColor.r ~= nil) then
        return customColor
    end
    ---@type { r: number?, g: number?, b: number?, a: number? }?
    local pColor = nil
    ---@type table?
    local PowerBarColorTable = rawget(_G, "PowerBarColor")
    if type(PowerBarColorTable) == "table" then
        ---@cast PowerBarColorTable table<number|string, { r: number?, g: number?, b: number?, a: number? }>
        pColor = (powerToken and PowerBarColorTable[powerToken]) or (powerType and PowerBarColorTable[powerType])
    end
    if not pColor then
        ---@type (fun(powerType: number?):table|number, number?, number?)?
        local GetPowerBarColorFn = rawget(_G, "GetPowerBarColor")
        if type(GetPowerBarColorFn) == "function" then
            local res1, res2, res3 = GetPowerBarColorFn(powerType)
            if type(res1) == "table" and res1.r then
                pColor = res1 --[[@as { r: number?, g: number?, b: number?, a: number? }]]
            elseif type(res1) == "number" and res2 and res3 then
                pColor = { r = res1, g = res2, b = res3 }
            end
        end
    end
    if pColor and pColor.r and pColor.g and pColor.b then
        return { r = pColor.r, g = pColor.g, b = pColor.b, a = (customColor and customColor.a) or 0.85 }
    end
    if powerType == 1 or powerToken == "RAGE" then
        return { r = 0.80, g = 0.20, b = 0.10, a = 0.85 }
    elseif powerType == 3 or powerToken == "ENERGY" then
        return { r = 1.00, g = 0.82, b = 0.18, a = 0.85 }
    else
        return { r = 0.20, g = 0.45, b = 1.00, a = 0.85 }
    end
end
ns.ResolvePowerBarColor = ResolvePowerBarColor

---@param bar SSTStatusBar
local function HidePlayerPowerBar(bar)
    if bar._lastPowerVisible ~= false then
        bar._lastPowerVisible = false
        bar._lastCurPower = nil
        bar._lastMaxPower = nil
        bar._lastPowerType = nil
        bar._lastMinMaxVal = nil
        bar._lastBarValue = nil
        bar:SetAlpha(0)
        bar:Hide()
        if ns.UpdateCooldownHUDAnchor then
            ns.UpdateCooldownHUDAnchor()
        end
    end
end

--- Select the power-cost entry for the ghost segment (SwedgeTimer
--- power_bar.select_cost_entry semantics, numeric-safe): a zero flat cost
--- with a positive costPercent reads as a percent cost; otherwise the
--- first entry with a positive readable flat cost wins. Unreadable lists
--- select nothing (ghost hidden) - never a fabricated segment.
---@param costs table[]? # unreadable lists select nothing (never fabricated)
---@return {mode: "flat"|"percent", cost: number}?
function ns.SelectSpellCost(costs)
    if type(costs) ~= "table" then return nil end
    for i = 1, #costs do
        local info = costs[i]
        if type(info) == "table" then
            local infoTable = info --[[@as { cost: number?, costPercent: number? }]]
            local cost = ns.SafeNumber(infoTable.cost)
            local pct = ns.SafeNumber(infoTable.costPercent)
            if cost == 0 and pct ~= nil and pct > 0 then
                return { mode = "percent", cost = pct }
            end
            if cost ~= nil and cost > 0 then
                return { mode = "flat", cost = cost }
            end
        end
    end
    return nil
end

local POWER_COSTSEG_BACKSTOP = {
    WARRIOR = 23881,
    ROGUE = 1752,
    DRUID = "Shred",
    PALADIN = "Judgement",
    SHAMAN = 17364,
    HUNTER = 3044,
}

---@param bar SSTStatusBar
---@param db SSTSavedDB?
---@param maxPower number?
local function UpdatePowerCostSeg(bar, db, maxPower)
    if not bar then return end
    if db and db.showPowerCostSeg ~= true then
        if bar._costSeg then bar._costSeg:Hide() end
        return
    end
    local query = ns.SafeNumber(ns.currentCastSpellId)
    if query == nil then
        -- Poll backstop: the cast latch misses casts announced by another
        -- addon's tunnel or by a channel start; the client knows the live cast.
        -- There is no UnitCastingSpell global on any supported client; the
        -- live cast spell id is UnitCastingInfo's 9th return
        -- (name, displayName, textureID, startTimeMs, endTimeMs,
        -- isTradeskill, castID, notInterruptible, castingSpellID).
        -- Provenance: MCP-verified on WoW Forever and Classic Era; the
        -- classic_anniversary tuple was verified against the local
        -- wow-ui-source branch.
        ---@type (fun(unit: string):string?, string?, number?, number?, number?, boolean?, string?, boolean?, number?)?
        local unitCastingInfo = rawget(_G, "UnitCastingInfo")
        if type(unitCastingInfo) == "function" then
            local okC, _, _, _, _, _, _, _, _, castSpellId = pcall(unitCastingInfo, "player")
            if okC then
                query = ns.SafeNumber(castSpellId)
            end
        end
    end
    if query == nil and type(ns.playerClass) == "string" then
        query = POWER_COSTSEG_BACKSTOP[ns.playerClass]
    end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    ---@type (fun(spell: number|string):table?)?
    local getCost = type(cSpell) == "table" and cSpell.GetSpellPowerCost or nil
    if query == nil or type(getCost) ~= "function" then
        if bar._costSeg then bar._costSeg:Hide() end
        return
    end
    local ok, costs = pcall(getCost, query)
    if not ok then
        if bar._costSeg then bar._costSeg:Hide() end
        return
    end
    local selected = ns.SelectSpellCost(costs --[[@as table[]?]])
    if selected == nil then
        if bar._costSeg then bar._costSeg:Hide() end
        return
    end
    if not bar._costSeg then
        local seg = CreateStatusBar(nil, bar)
        seg:SetAllPoints()
        seg:SetFrameLevel(((bar.GetFrameLevel and ns.SafeNumber(bar:GetFrameLevel())) or 0) + 2)
        if seg.SetStatusBarTexture and bar.GetStatusBarTexture then
            local tok, tex = pcall(bar.GetStatusBarTexture, bar)
            if tok and tex ~= nil then
                pcall(seg.SetStatusBarTexture, seg, tex)
            end
        end
        seg:Hide()
        bar._costSeg = seg
    end
    ---@type StatusBar
    local seg = bar._costSeg
    local insufficient = false
    ---@type (fun(spell: number|string):boolean, boolean?, boolean?)?
    local isUsable = rawget(_G, "IsSpellUsable")
    if type(isUsable) == "function" then
        local uok, _, notEnough = pcall(isUsable, query)
        if uok and not (ns.IsSecretValue and ns.IsSecretValue(notEnough))
            and notEnough == true then
            insufficient = true
        end
    end
    if insufficient then
        seg:SetStatusBarColor(0.50, 0.08, 0.08, 0.95)
    else
        local r, g, b = 1, 1, 1
        if bar.GetStatusBarColor then
            ---@type boolean, number?, number?, number?
            local cok, cr, cg, cb = pcall(bar.GetStatusBarColor, bar)
            if cok and cr and cg and cb then r, g, b = cr, cg, cb end
        end
        seg:SetStatusBarColor(r * 0.45, g * 0.45, b * 0.45, 0.95)
    end
    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    ---@type number?
    local immediate = nil
    if type(enumTbl) == "table" and type(enumTbl.StatusBarInterpolation) == "table" then
        immediate = enumTbl.StatusBarInterpolation.Immediate --[[@as number?]]
    end
    if selected.mode == "percent" then
        seg:SetMinMaxValues(0, 100)
        seg:SetValue(selected.cost, immediate)
    else
        local maxNum = ns.SafeNumber(maxPower)
        if maxNum == nil or maxNum <= 0 then
            seg:Hide()
            return
        end
        seg:SetMinMaxValues(0, maxNum)
        seg:SetValue(selected.cost, immediate)
    end
    seg:Show()
end

local powerBarNextPollAt = 0
local POWER_BAR_POLL_INTERVAL = 0.10

local function UpdatePlayerPowerBar()
    ---@type SSTStatusBar?
    local bar = ns.playerPowerBar
    if not bar then return end
    powerBarNextPollAt = GetCurrentTime() + POWER_BAR_POLL_INTERVAL

    ---@type SSTSavedDB
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local enabled = (not db) or (db.showPowerBar ~= false)
    if not enabled then
        HidePlayerPowerBar(bar)
        return
    end

    local class = ns.playerClass
    if class == nil and type(UnitClass) == "function" then
        -- UnitClass can be identity-restricted; never use the raw token.
        class = ns.SafeString(select(2, UnitClass("player")))
    end
    if not class or not POWER_BAR_CLASSES[class] then
        HidePlayerPowerBar(bar)
        return
    end

    if class == "WARRIOR" and not (db and db.showWarriorRageProtection) and ns.IsWarriorProtectionSpec and ns.IsWarriorProtectionSpec() then
        HidePlayerPowerBar(bar)
        return
    end

    local powerType, powerToken
    if type(UnitPowerType) == "function" then
        -- Both returns can be secret; resolve them before any comparison and
        -- before passing powerType back into UnitPower/UnitPowerMax.
        local rawPowerType, rawPowerToken = UnitPowerType("player")
        powerType = ns.SafeNumber(rawPowerType)
        powerToken = ns.SafeString(rawPowerToken)
    end

    if powerType == nil then
        if class == "WARRIOR" then
            powerType = 1; powerToken = "RAGE"
        elseif class == "ROGUE" then
            powerType = 3; powerToken = "ENERGY"
        else
            powerType = 0; powerToken = "MANA"
        end
    end

    local unitPowerFn = UnitPower or rawget(_G, "UnitPower")
    local rawCurPower, rawMaxPower
    if type(unitPowerFn) == "function" then
        rawCurPower = unitPowerFn("player", powerType)
    end
    if type(UnitPowerMax) == "function" then
        rawMaxPower = UnitPowerMax("player", powerType)
    end
    local curAccessible = not ns.IsSecretValue(rawCurPower)
    local maxAccessible = not ns.IsSecretValue(rawMaxPower)
    local curPower = curAccessible and ns.SafeNumber(rawCurPower) or nil
    local maxPower = maxAccessible and ns.SafeNumber(rawMaxPower) or nil

    -- Secret power is not dropped: status bars and font strings accept secret
    -- arguments from tainted code (SecretArguments = AllowedWhenTainted), so the
    -- raw values are handed straight to SetMinMaxValues/SetValue/SetText. Only
    -- the numeric threshold and cache comparisons are skipped.
    local powerIsSecret = (not curAccessible) or (not maxAccessible)
    local displayCurPower, displayMaxPower
    if powerIsSecret then
        -- A plain nil current value cannot be displayed; a secret one can.
        if curAccessible and rawCurPower == nil then
            return
        end
        displayCurPower = rawCurPower
        if not maxAccessible then
            displayMaxPower = rawMaxPower
        elseif maxPower and maxPower > 0 then
            displayMaxPower = maxPower
        else
            displayMaxPower = 100
        end
    else
        if curPower == nil then
            return
        end
        displayCurPower = curPower
        displayMaxPower = (maxPower and maxPower > 0) and maxPower or 100
    end

    local customColor
    if powerType == 1 or powerToken == "RAGE" then
        customColor = db and db.colors and db.colors.warriorRageBarColor
    elseif powerType == 3 or powerToken == "ENERGY" then
        customColor = db and db.colors and db.colors.rogueEnergyBarColor
    else
        if class == "PALADIN" then
            customColor = db and db.colors and db.colors.paladinManaBarColor
        elseif class == "SHAMAN" then
            customColor = db and db.colors and db.colors.shamanManaBarColor
        elseif class == "HUNTER" then
            customColor = db and db.colors and db.colors.hunterManaBarColor
        elseif class == "DRUID" then
            customColor = db and db.colors and db.colors.druidManaBarColor
        end
    end

    local finalColor = ResolvePowerBarColor(powerType, powerToken, customColor)
    local r = finalColor.r
    local g = finalColor.g
    local b = finalColor.b
    local a = finalColor.a or 0.85

    if powerIsSecret then
        bar._lastMinMaxVal = nil
        bar._lastBarValue = nil
        bar:SetMinMaxValues(0, displayMaxPower)
        bar:SetValue(displayCurPower)
    else
        local safeMax = ns.SafeNumber(displayMaxPower)
        if safeMax ~= nil and bar._lastMinMaxVal ~= safeMax then
            bar._lastMinMaxVal = safeMax
            bar:SetMinMaxValues(0, safeMax)
        end
        local lastBarValue = bar._lastBarValue
        if ns.CanAccessValue(displayCurPower) then
            local safeCur = ns.SafeNumber(displayCurPower)
            if safeCur ~= nil and (not ns.CanAccessValue(lastBarValue) or lastBarValue ~= safeCur) then
                bar._lastBarValue = safeCur
                bar:SetValue(safeCur)
            end
        end
    end
    if bar._lastColorR ~= r or bar._lastColorG ~= g or bar._lastColorB ~= b or bar._lastColorA ~= a then
        bar._lastColorR = r
        bar._lastColorG = g
        bar._lastColorB = b
        bar._lastColorA = a
        bar:SetStatusBarColor(r, g, b, a)
    end
    if bar._lastPowerVisible ~= true then
        bar._lastPowerVisible = true
        bar:SetAlpha(1)
        bar:Show()
        if ns.UpdateCooldownHUDAnchor then
            ns.UpdateCooldownHUDAnchor()
        end
    end

    if bar.label then
        if powerIsSecret then
            -- Pass the secret values through the text API; never format them
            -- with concatenation or compare them with the cached numbers.
            -- Forever only: throttle the label rewrite to 0.15s (the bar
            -- value above still updates every frame).
            local labelNow = GetCurrentTime()
            local labelDue = ns.isForever ~= true
                or bar._lastSecretLabelAt == nil
                or (labelNow - bar._lastSecretLabelAt) >= 0.15
            if labelDue then
                bar._lastSecretLabelAt = labelNow
                if powerType == 1 or powerType == 3 then
                    bar.label:SetText(displayCurPower --[[@as string]])
                else
                    bar.label:SetFormattedText("%s/%s", displayCurPower, displayMaxPower)
                end
            end
            bar._lastCurPower = nil
            bar._lastMaxPower = nil
            bar._lastPowerType = powerType
        elseif bar._lastCurPower ~= curPower or bar._lastMaxPower ~= maxPower or bar._lastPowerType ~= powerType then
            bar._lastCurPower = curPower
            bar._lastMaxPower = maxPower
            bar._lastPowerType = powerType
            if powerType == 1 or powerType == 3 then
                bar.label:SetText(tostring(curPower))
            elseif maxPower ~= nil then
                bar.label:SetText(tostring(curPower) .. "/" .. tostring(maxPower))
            else
                bar.label:SetText(tostring(curPower))
            end
        end
    end

    if class == "WARRIOR" then
        local rawTargetHealth = type(UnitHealth) == "function" and UnitHealth("target") or nil
        local rawTargetMaxHealth = type(UnitHealthMax) == "function" and UnitHealthMax("target") or nil
        local targetHealth, targetMaxHealth
        if ns.CanAccessAllValues(rawTargetHealth, rawTargetMaxHealth) then
            targetHealth = ns.SafeNumber(rawTargetHealth)
            targetMaxHealth = ns.SafeNumber(rawTargetMaxHealth)
        end
        -- Restricted health values must not read as 0 (which would look like a
        -- dead target); leave the Execute highlight off instead.
        local executeActive = targetHealth ~= nil and targetMaxHealth ~= nil
            and targetHealth > 0 and targetMaxHealth > 0
            and (targetHealth / targetMaxHealth) <= 0.20
        if executeActive then
            if not bar.executeIcon then
                local iconSize = 14
                local icon = CreateFrame("Frame", nil, bar) --[[@as SSTExecuteIconFrame]]
                icon:SetSize(iconSize, iconSize)
                icon:SetPoint("LEFT", bar, "RIGHT", 4, 0)
                icon:EnableMouse(false)

                local tex = icon:CreateTexture(nil, "ARTWORK")
                tex:SetAllPoints()
                tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                local spellTex = (GetSpellTexture and (GetSpellTexture(5308) or GetSpellTexture("Execute")))
                    or "Interface\\Icons\\INV_Sword_48"
                tex:SetTexture(spellTex)
                icon.texture = tex

                local glow = icon:CreateTexture(nil, "OVERLAY", nil, 7)
                glow:SetAllPoints()
                glow:SetColorTexture(1.0, 0.35, 0.10, 0.35)
                glow:SetBlendMode("ADD")
                icon.glow = glow

                local borderTop = icon:CreateTexture(nil, "OVERLAY")
                borderTop:SetColorTexture(0, 0, 0, 0.8)
                borderTop:SetPoint("TOPLEFT", -1, 1)
                borderTop:SetPoint("TOPRIGHT", 1, 1)
                borderTop:SetHeight(1)

                local borderBottom = icon:CreateTexture(nil, "OVERLAY")
                borderBottom:SetColorTexture(0, 0, 0, 0.8)
                borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
                borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
                borderBottom:SetHeight(1)

                local borderLeft = icon:CreateTexture(nil, "OVERLAY")
                borderLeft:SetColorTexture(0, 0, 0, 0.8)
                borderLeft:SetPoint("TOPLEFT", -1, 1)
                borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
                borderLeft:SetWidth(1)

                local borderRight = icon:CreateTexture(nil, "OVERLAY")
                borderRight:SetColorTexture(0, 0, 0, 0.8)
                borderRight:SetPoint("TOPRIGHT", 1, 1)
                borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
                borderRight:SetWidth(1)

                bar.executeIcon = icon
            end
            if bar.executeIcon.glow then
                local nowSec = (GetTime and GetTime()) or 0
                local pulse = 0.35 + 0.25 * math.sin(nowSec * 6)
                bar.executeIcon.glow:SetAlpha(pulse)
            end
            bar.executeIcon:Show()
            if bar.executeText then bar.executeText:Hide() end
        else
            if bar.executeIcon then bar.executeIcon:Hide() end
            if bar.executeText then bar.executeText:Hide() end
        end
    else
        if bar.executeIcon then bar.executeIcon:Hide() end
        if bar.executeText then bar.executeText:Hide() end
    end

    UpdatePowerCostSeg(bar, db, displayMaxPower)
end
ns.UpdatePlayerPowerBar = UpdatePlayerPowerBar
ns.UpdateWarriorRageBar = UpdatePlayerPowerBar -- backward-compatibility alias

local function UpdatePlayerPowerBarFromFrame()
    local bar = ns.playerPowerBar
    if bar and bar.executeIcon and bar.executeIcon.IsShown and bar.executeIcon:IsShown() then
        UpdatePlayerPowerBar()
        return
    end
    local now = GetCurrentTime()
    if now < powerBarNextPollAt then
        return
    end
    UpdatePlayerPowerBar()
end
ns.UpdatePlayerPowerBarFromFrame = UpdatePlayerPowerBarFromFrame

--- Re-anchor and re-size the player power bar so it is ALWAYS the very
--  bottom bar of the class stack and matches the swing bars' width.
--  Height is the fixed 10px resource-bar height (global-scale aware).
--  Anchors beneath the bottom-most visible bar: Hunter cast bar for
--  Hunters, OH bar when present otherwise MH bar for everyone else.
--  Called on bar creation, equipment changes (OH appear/disappear),
--  size changes, and position restores.
--  @return (nil)
function ns.UpdatePowerBarAnchor()
    local bar = ns.playerPowerBar
    if not bar then
        return
    end

    local width = (ns.mhBar and ns.mhBar:GetWidth()) or ns.Scale(ns.BAR_WIDTH or 240)
    local height = ns.Scale(ns.POWER_BAR_HEIGHT or 14)
    if bar:GetWidth() ~= width or bar:GetHeight() ~= height then
        bar:SetSize(width, height)
    end

    local anchor
    if ns.playerClass == "HUNTER" then
        anchor = (ns.hunterCastBar and ns.hunterCastBar:IsShown() and ns.hunterCastBar)
            or (ns.rangedBar and ns.rangedBar:IsShown() and ns.rangedBar)
            or ns.mhBar
    else
        anchor = (ns.ohBar and ns.ohBar:IsShown() and ns.ohBar) or ns.mhBar
    end
    if not anchor then
        return
    end

    if bar._lastAnchor ~= anchor or bar._lastAnchorW ~= width or bar._lastAnchorH ~= height then
        bar._lastAnchor = anchor
        bar._lastAnchorW = width
        bar._lastAnchorH = height
        bar:ClearAllPoints()
        bar:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
        bar:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -4)
        if ns.UpdateCooldownHUDAnchor then
            ns.UpdateCooldownHUDAnchor()
        end
    end
end

-- ============================================================
-- Dispatch: pick class mods for the current class
-- ============================================================

--- Initialize class-specific mods for the current player class.
--  Dispatches to the correct Setup*() function. Nil-clears all
--  class-specific ns.Update* symbols before setup so stale closures
--  from a previous init never call into the wrong class's helpers.
--  @return (nil)
--  @usage Called during OnAddonLoaded before InitBars()
function ns.InitClassMods()
    if ns.Glow and ns.Glow.StopAll then ns.Glow.StopAll() end
    ns.OnBarsCreated = nil
    ns.OnDruidFormChange = nil
    ns.OnMeleeSwing = nil
    ns.OnRangedSwing = nil
    ns.IsHunterTargetInMeleeRange = nil
    ns.UpdateWarriorQueueTint = nil
    ns.ClearWarriorQueueTint = nil
    -- NOTE: ns.UpdatePlayerPowerBar / ns.UpdateWarriorRageBar are the SHARED
    -- canonical power-bar updater (assigned at file scope). It is class-agnostic
    -- and reads the live class/power type on every call, so it must NOT be
    -- nil-cleared here. Every runtime call site is guarded with
    -- `if ns.UpdatePlayerPowerBar then`, so clearing it permanently disabled
    -- power-bar rendering for all classes.
    ns.UpdateRoguePowerBar = nil
    ns.UpdateDruidPowerBar = nil
    ns.UpdatePaladinPowerBar = nil
    ns.UpdateShamanPowerBar = nil
    ns.UpdateHunterPowerBar = nil
    ns.UpdateWarriorShieldBlockBar = nil
    ns.UpdateWarriorDeepWoundsBar = nil
    ns.UpdateDruidQueueTint = nil
    ns.ClearDruidQueueTint = nil
    ns.IsDruidCatFormActive = nil
    ns.UpdateDruidEnergyTickColor = nil
    ns.UpdateDruidEnergyTickVisual = nil
    ns.HandleDruidEnergyPowerUpdate = nil
    ns.UpdateDruidRavageCue = nil
    ns.UpdateDruidMangleTimer = nil
    ns.UpdateDruidRipTracker = nil
    ns.UpdateDruidMangleBar = nil
    ns.UpdateDruidRipBar = nil
    ns.UpdateDruidRakeBar = nil
    ns.UpdateDruidBuffIcons = nil
    ns.UpdateHunterQueueTint = nil
    ns.ClearHunterQueueTint = nil
    ns.UpdateHunterRangeHelperColor = nil
    ns.UpdateHunterRangeHelperVisual = nil
    ns.UpdateRogueSinisterAssistColor = nil
    ns.UpdateRogueSinisterAssistVisual = nil
    ns.UpdateRogueEnergyTickColor = nil
    ns.UpdateRogueEnergyTickVisual = nil
    ns.UpdateRogueComboPointColor = nil
    ns.UpdateRogueComboPointVisual = nil
    ns.UpdateRogueSliceAndDiceColor = nil
    ns.UpdateRogueSliceAndDiceVisual = nil
    ns.UpdatePaladinJudgementBar = nil
    ns.UpdatePaladinSealVengeanceBar = nil
    ns.UpdateShamanFlameShockBar = nil
    ns.UpdateHunterAspect = nil
    ns.UpdateHunterBuffIcons = nil
    ns.UpdateHunterSerpentStingBar = nil
    ns.UpdateHunterWingClipBar = nil
    ns.UpdateHunterConcussionShotBar = nil
    ns.UpdateHunterImmolationTrapBar = nil
    ns.UpdateHunterExplosiveTrapBar = nil
    ns.UpdateHunterFreezingTrapBar = nil
    ns.UpdateHunterFrostTrapBar = nil
    ns.UpdateHunterArmedTrapBars = nil
    ns.UpdateHunterTrapIcons = nil
    ns.GetTrapUtilityExtraWidth = nil
    ns.ArmHunterTrap = nil
    ns.ClearHunterArmedTrap = nil
    ns.HasActiveHunterArmedTrap = nil
    ns.HandleHunterTrapSpellcast = nil
    ns.hunterArmedTraps = {}
    ns.UpdateRogueRuptureBar = nil
    ns.UpdateRogueExposeArmorBar = nil
    ns.UpdateWarriorSunderArmorBar = nil
    ns.HideWarriorBuffIconsForForever = nil
    ns._foreverWarriorBuffsHidden = nil
    ns._hunterOnUpdateWrapped = nil
    ns.HandleRogueComboPointsChanged = nil
    ns.HandleRogueEnergyPowerUpdate = nil
    ns.HandleRogueSliceAndDiceAura = nil
    ns.warriorQueuedMeleeSpell = nil
    ns.druidQueuedMeleeSpell = nil
    ns.hunterQueuedMeleeSpell = nil
    ns.hunterQueueTintApplied = false
    ns.druidLastEnergy = nil
    ns.druidEnergyTickStartTime = nil
    ns.rogueLastEnergy = nil
    ns.rogueEnergyTickStartTime = nil
    ns.rogueComboPointCount = nil
    ns.rogueSliceAndDiceDuration = nil
    ns.rogueSliceAndDiceExpirationTime = nil
    ns.rogueSliceAndDiceNextRefreshAt = nil
    if ns.rogueSinisterAssistZone then
        ns.rogueSinisterAssistZone:Hide()
    end
    if ns.rogueEnergyTickBar then
        ns.rogueEnergyTickBar:SetAlpha(0)
    end
    if ns.druidEnergyTickBar then
        ns.druidEnergyTickBar:SetAlpha(0)
    end
    if ns.rogueEnergyTotalBar then
        ns.rogueEnergyTotalBar:SetAlpha(0)
    end
    if ns.rogueComboPointContainer then
        ns.rogueComboPointContainer:Hide()
    end
    if ns.rogueComboPointBars then
        for _, bar in ipairs(ns.rogueComboPointBars) do
            if bar then
                bar:SetAlpha(0)
            end
        end
    end
    if ns.rogueSliceAndDiceBar then
        ns.rogueSliceAndDiceBar:SetAlpha(0)
    end
    if ns.hunterRangeHelperBar then
        ns.hunterRangeHelperBar:SetAlpha(0)
        ns.hunterRangeHelperBar:SetValue(0)
        if ns.InvalidateHunterRangeHelperCache then
            ns.InvalidateHunterRangeHelperCache()
        end
    end
    if ns.playerPowerBar then
        ns.playerPowerBar._lastPowerVisible = nil
        ns.playerPowerBar:SetAlpha(0)
    end
    if ns.shamanFlameShockBar then
        ns.shamanFlameShockBar:Hide()
    end

    local class = ns.playerClass
    -- Tracks whether the loaded class's own Setup*() completed. Every supported
    -- class registers an OnUpdate hook that calls its own power-bar delegate
    -- (which forwards to ns.UpdatePlayerPowerBar), so the extra per-frame
    -- fallback updater below is only needed when that Setup*() aborted.
    -- Run a class initializer and record any failure in /sst diag. These used
    -- to be bare pcalls whose result was discarded, so a class whose setup
    -- threw rendered nothing with no trace of why.
    ---@param label string
    ---@param setupFn fun()
    local function RunClassSetup(label, setupFn)
        local ok, err = pcall(setupFn)
        if not ok and ns.Diag and ns.Diag.Record then
            pcall(ns.Diag.Record, "class setup " .. label .. ": " .. tostring(err), nil, "init")
        end
        return ok
    end

    local classSetupOk = true
    if class == "PALADIN" then
        classSetupOk = RunClassSetup("PALADIN", SetupRetPaladin)
    elseif class == "WARRIOR" then
        classSetupOk = RunClassSetup("WARRIOR", SetupWarrior)
    elseif class == "ROGUE" then
        classSetupOk = RunClassSetup("ROGUE", SetupRogue)
    elseif class == "HUNTER" then
        classSetupOk = RunClassSetup("HUNTER", SetupHunter)
    elseif class == "SHAMAN" then
        -- Save base OnUpdate before SetupEnhShaman wraps it, so we can restore
        -- the chain if the initializer fails silently (e.g. from a weave catalog
        -- lookup error on Anniversary 2.5.5).
        local ok = RunClassSetup("SHAMAN", SetupEnhShaman)
        classSetupOk = ok
        if not ok then
            -- Fail-open for production safety: keep core bars operational even if a
            -- class helper initializer throws in edge client/API states.
            -- Clear ALL partial Shaman state so OnUpdate doesn't call broken upvalues.
            -- The Shaman OnUpdate hook was already registered before the failure and
            -- captures its helpers directly, so ns._shamanHookLive is what flags it
            -- dead; the hook checks that flag before doing any work.
            ns._shamanHookLive = false
            ns.OnBarsCreated = nil
            ns.UpdateLightningShieldVisual = nil
            ns.UpdateShamanFlameShockBar = nil
            ns.UpdateShamanWindfuryIcd = nil
            ns.UpdateShamanBuffIcons = nil
        end
    elseif class == "DRUID" then
        classSetupOk = RunClassSetup("DRUID", SetupDruid)
    end

    -- Class Utility row: class-agnostic (melee setups above do not cover
    -- casters), driven by ns.CLASS_UTILITY_SPELLS. Runs for every class
    -- that has utility spells; a no-op for classes without a list.
    RunClassSetup("UTILITY", SetupUtilityIcons)

    local powerOk, powerErr = pcall(function()
        local supported = { WARRIOR = true, SHAMAN = true, ROGUE = true, HUNTER = true, DRUID = true, PALADIN = true }
        if not class or not supported[class] then return end

        local pBar = CreatePlayerPowerBar()
        if class == "WARRIOR" then
            ns.warriorRageBar = pBar
        end

        -- The power bar uses the shared canonical implementation
        -- (ns.UpdatePlayerPowerBar, defined at file scope). It is class-agnostic
        -- and reads the live class/power type on every call. Each class's own
        -- Setup*() may wrap it in a per-class delegate (e.g.
        -- ns.UpdateRoguePowerBar) that only exists for the loaded class.

        local prevOnBarsCreated = ns.OnBarsCreated
        ns.OnBarsCreated = function()
            if prevOnBarsCreated then prevOnBarsCreated() end
            if ns.UpdatePowerBarAnchor then
                ns.UpdatePowerBarAnchor()
            end
            if ns.UpdatePlayerPowerBar then
                ns.UpdatePlayerPowerBar()
            end
        end

        -- Per-frame power-bar refresh. Every supported class's own OnUpdate hook
        -- already calls its class power-bar delegate (which forwards here), so an
        -- unconditional second call duplicated the unit-power query plus five frame
        -- setters every frame. Register this as a FALLBACK only: when the class's
        -- Setup*() aborted before registering its hook, this hook is the sole
        -- per-frame updater and the power bar must keep refreshing (fail-open).
        if not classSetupOk then
            ns.RegisterNamedOnUpdateHook("power-fallback", function()
                if ns.UpdatePlayerPowerBarFromFrame then
                    ns.UpdatePlayerPowerBarFromFrame()
                elseif ns.UpdatePlayerPowerBar then
                    ns.UpdatePlayerPowerBar()
                end
            end)
        end

        if ns.mhBar and ns.OnBarsCreated then
            ns.OnBarsCreated()
        end
    end)

    if not powerOk and ns.Diag and ns.Diag.Record then
        pcall(ns.Diag.Record, "power bar setup: " .. tostring(powerErr), nil, "init")
    end
end

-- ============================================================
-- WoWUnit test harness: expose internal functions for in-game
-- unit tests. Only loaded when WoWUnit addon is present.
-- ============================================================
if WoWUnit then ---@diagnostic disable-line: undefined-global
    ns._Test = {}
    ns._Test.GetHarmfulAuraData = GetHarmfulAuraData
    ns._Test.GetHelpfulAuraData = GetHelpfulAuraData
    ns._Test.GetDebuffStackOffset = GetDebuffStackOffset
    ns._Test.ComputeBuffIconOffset = ComputeBuffIconOffset
    ns._Test.RestackDebuffBars = RestackDebuffBars
    ns._Test.ResolvePowerBarColor = ResolvePowerBarColor
    ns._Test.SetupRetPaladin = SetupRetPaladin
    ns._Test.SetupHunter = SetupHunter
end
