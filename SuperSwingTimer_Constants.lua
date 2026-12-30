local addonName, ns = ...

---@alias SSTLuaValue string|number|boolean|table|function|userdata|thread|nil
---@alias SSTDrawLayer "BACKGROUND"|"BORDER"|"ARTWORK"|"OVERLAY"|"HIGHLIGHT"

---@class SSTPosition
---@field point string?
---@field relativePoint string?
---@field x number?
---@field y number?

---@class SSTArmedTrapSave
---@field slot string
---@field spellId number
---@field startTime number
---@field duration number?

---@class SSTSavedDB
---@field [string] SSTLuaValue
---@field classUtilityHudLocked boolean?
---@field cooldownHudDesaturateOnCd boolean?
---@field cooldownHudHideOoc boolean?
---@field cooldownHudLocked boolean?
---@field locked boolean?
---@field cooldownHudManaTint boolean?
---@field cooldownHudMatchBarWidth boolean?
---@field cooldownHudRangeTint boolean?
---@field cooldownHudShowCharges boolean?
---@field cooldownHudShowGlow boolean?
---@field cooldownHudShowNumbers boolean?
---@field cooldownHudShowReady boolean?
---@field cooldownHudSplitUtility boolean?
---@field cooldownHudZoomIcons boolean?
---@field hideBlizzardSwingBars boolean?
---@field hunterDeadzoneSound boolean?
---@field lockBars boolean?
---@field minimalMode boolean?
---@field showAdvanced boolean?
---@field showBarEntryFade boolean?
---@field showCooldownHud boolean?
---@field showDKRunes boolean?
---@field showDruidBuffIcons boolean?
---@field showDruidComboPoints boolean?
---@field showDruidEnergyTickBar boolean?
---@field showDruidFaerieFireBadge boolean?
---@field showDruidFormColors boolean?
---@field showDruidMangleBar boolean?
---@field showDruidMangleTimer boolean?
---@field showDruidOmenGlow boolean?
---@field showDruidPowerShiftBar boolean?
---@field showDruidRageDim boolean?
---@field showDruidRakeBar boolean?
---@field showDruidRavageCue boolean?
---@field showDruidRipBar boolean?
---@field showDruidRipTracker boolean?
---@field showDruidShredCountdown boolean?
---@field showDruidTigerFuryBadge boolean?
---@field showEnchantIcons boolean?
---@field showEnemy boolean?
---@field showForeverAuraGlow boolean?
---@field showForeverBuffIcons boolean?
---@field showForeverDebuffIcons boolean?
---@field showForeverStanceIcon boolean?
---@field showGCDMarkers boolean?
---@field showGcdTicker boolean?
---@field showGenericCastBar boolean?
---@field showGlowEffects boolean?
---@field showHunterBuffIcons boolean?
---@field showHunterConcussionShotBar boolean?
---@field showHunterExplosiveTrapBar boolean?
---@field showHunterFreezingTrapBar boolean?
---@field showHunterFrostTrapBar boolean?
---@field showHunterImmolationTrapBar boolean?
---@field showHunterRangeHelper boolean?
---@field showHunterRapidFireBar boolean?
---@field showHunterSerpentStingBar boolean?
---@field showHunterTrapBar boolean?
---@field showHunterWingClipBar boolean?
---@field showInCompartment boolean?
---@field showMH boolean?
---@field showOH boolean?
---@field showPaladinBuffIcons boolean?
---@field showPaladinImpossibleTwist boolean?
---@field showPaladinJudgementBar boolean?
---@field showPaladinJudgementMarker boolean?
---@field showPaladinSealColor boolean?
---@field showPaladinSealLabel boolean?
---@field showPaladinSealVengeanceBar boolean?
---@field showPaladinTwistFlash boolean?
---@field showPaladinTwistGlow boolean?
---@field showPowerBar boolean?
---@field showPowerCostSeg boolean?
---@field showProcAlerts boolean?
---@field showRanged boolean?
---@field showRogueAdrenalineRushBar boolean?
---@field showRogueBuffIcons boolean?
---@field showRogueComboPoints boolean?
---@field showRogueEnergyCountdown boolean?
---@field showRogueEnergyTick boolean?
---@field showRogueExposeArmorBar boolean?
---@field showRoguePoolTint boolean?
---@field showRogueRuptureBar boolean?
---@field showRogueSinisterAssist boolean?
---@field showRogueSliceAndDice boolean?
---@field showShamanBuffIcons boolean?
---@field showShamanFlameShockBar boolean?
---@field showShamanLightningTracker boolean?
---@field showShamanWindfuryIcd boolean?
---@field showSwingFlash boolean?
---@field showTotemIcons boolean?
---@field showTrapUtilityIcons boolean?
---@field showUtilityIcons boolean?
---@field showWarriorBuffIcons boolean?
---@field showWarriorDeepWoundsBar boolean?
---@field showWarriorDemoShoutBar boolean?
---@field showWarriorFlurryCounter boolean?
---@field showWarriorRageBar boolean?
---@field showWarriorRageProtection boolean?
---@field showWarriorRendBar boolean?
---@field showWarriorShieldBlockBar boolean?
---@field showWarriorSunderArmorBar boolean?
---@field showWarriorThunderClapBar boolean?
---@field showWeaveAssist boolean?
---@field useClassColors boolean?
---@field utilityHudLocked boolean?
---@field barBackgroundAlpha number?
---@field barBorderSize number?
---@field barHeight number?
---@field barWidth number?
---@field cooldownHudBorderSize number?
---@field cooldownHudFontScale number?
---@field cooldownHudGap number?
---@field cooldownHudGlowSeconds number?
---@field cooldownHudIconSize number?
---@field cooldownHudIconSpacing number?
---@field cooldownHudMaxPerRow number?
---@field cooldownHudUtilityMaxPerRow number?
---@field cooldownHudOocAlpha number?
---@field druidBuffIconSize number?
---@field druidEnergyTickBarWidth number?
---@field druidPowerShiftBarHeight number?
---@field foreverAuraIconSpacing number?
---@field foreverDebuffIconSize number?
---@field globalScale number?
---@field hunterBuffIconSize number?
---@field hunterCastBarHeight number?
---@field hunterRangeHelperWidth number?
---@field hunterRapidFireBarHeight number?
---@field paladinBuffIconSize number?
---@field paladinTwistFixedPaddingMs number?
---@field paladinTwistLagMultiplier number?
---@field paladinTwistLagOffsetMs number?
---@field powerBarHeight number?
---@field procAlertScale number?
---@field rogueAdrenalineRushBarHeight number?
---@field rogueBuffIconSize number?
---@field rogueEnergyTickBarWidth number?
---@field rogueSliceAndDiceBarHeight number?
---@field shamanBuffIconSize number?
---@field shamanLightningTrackerGap number?
---@field sparkAlpha number?
---@field sparkHeight number?
---@field sparkWidth number?
---@field swingFlashDuration number?
---@field utilityIconSize number?
---@field utilityIconSpacing number?
---@field version number?
---@field warriorBuffIconSize number?
---@field warriorShieldBlockBarHeight number?
---@field weaveSparkAlpha number?
---@field weaveSparkHeight number?
---@field weaveSparkWidth number?
---@field weaveTriangleAlpha number?
---@field weaveTriangleGap number?
---@field weaveTriangleSize number?
---@field barTexture string?
---@field barTextureLayer string?
---@field blizzardSwingTimerOriginal string?
---@field comboPointStyle string?
---@field cooldownHudAnchorMode string?
---@field cooldownHudVisibility string?
---@field hunterRangedBarLabel string?
---@field indicatorBlendMode string?
---@field paladinTwistPaddingMode string?
---@field rangedBarTexture string?
---@field sparkTexture string?
---@field sparkTextureLayer string?
---@field weaveMarkerLayer string?
---@field weaveSparkTexture string?
---@field weaveSparkTextureLayer string?
---@field weaveTriangleBottomTexture string?
---@field weaveTriangleTextureLayer string?
---@field weaveTriangleTopTexture string?
---@field _preClassColors table<string, SSTColor>?
---@field barBackgroundColor SSTColor?
---@field barBorderColor SSTColor?
---@field colors table<string, SSTColor>
---@field configPos SSTPosition?
---@field cooldownHudDisabledSpells table<number, boolean>?
---@field cooldownHudShowCategories table<string, boolean>?
---@field enemyPos SSTPosition?
---@field hunterArmedTrapsSaved SSTArmedTrapSave[]?
---@field mhPos SSTPosition?
---@field minimapPos SSTPosition?
---@field positions table<string, SSTPosition>?
---@field powerBarPos SSTPosition?
---@field rangedPos SSTPosition?
---@field sparkColor SSTColor?
---@field utilityIconsHidden table<number, boolean>?
---@field weaveSpellFamilies table<string, boolean>?

---@class SSTSharedMedia
---@field List fun(self: SSTSharedMedia, mediaType: string):string[]?
---@field Fetch fun(self: SSTSharedMedia, mediaType: string, name: string):string?

---@class SSTSpellInfoCacheEntry
---@field g (fun(spell: number|string):(string?, string?, (number|string)?, number?, number?, number?, number?, number?))?
---@field cFn (fun(spell: number|string):SSTSpellInfoData)?
---@field name string?
---@field rank string?
---@field icon (number|string)?
---@field castTime number?
---@field minRange number?
---@field maxRange number?
---@field spellID number?

---@class SSTSpellInfoData
---@field name string?
---@field iconID number?
---@field castTime number?
---@field minRange number?
---@field maxRange number?
---@field spellID number?

---@class SSTAuraData
---@field name string?
---@field icon (number|string)?
---@field applications number?
---@field dispelName string?
---@field duration number?
---@field expirationTime number?
---@field sourceUnit string?
---@field isStealable boolean?
---@field spellId number?

---@class SSTSpellTextureCacheEntry
---@field cTexFn (fun(spell: number|string):(number|string?))?
---@field gTexFn (fun(spell: number|string):(number|string?))?
---@field tex (number|string)
---@type fun(name: uiAddon):string, string, string, boolean, string, string, boolean
local GetAddOnInfo = rawget(_G, "GetAddOnInfo")
---@type fun():number
local GetTimePreciseSec = rawget(_G, "GetTimePreciseSec")
---@type fun():number
local GetTime = rawget(_G, "GetTime")
---@type fun(unit: UnitTokenPvPRestrictedForAddOns):secret<string>, secret<string>, secret<number>, secret<number>, secret<number>, boolean, secret<string>, secret<boolean>?, secret<number>, number?, number
local UnitCastingInfo = rawget(_G, "UnitCastingInfo")
---@type fun(unit: UnitTokenPvPRestrictedForAddOns):secret<string>, secret<string>, secret<number>, secret<number>, secret<number>, boolean, secret<boolean>?, secret<number>, boolean, number, number?
local UnitChannelInfo = rawget(_G, "UnitChannelInfo")

--- Precise-clock offset, re-anchored whenever the two clocks drift apart.
--  GetTimePreciseSec and GetTime share one domain, but a loading screen (or
--  any long hitch) desyncs them; a one-shot offset would then stay wrong for
--  the rest of the session. 0.05s of tolerated drift matches SwedgeTimer's
--  CLOCK_RENEW.
local PRECISE_CLOCK_DRIFT_TOLERANCE = 0.05
local PRECISE_CLOCK_CHECK_INTERVAL = 0.25

---@param preciseNow number?
---@return number
local function EnsurePreciseClockOffset(preciseNow)
    if ns.preciseClockOffset ~= nil and preciseNow ~= nil then
        local lastCheck = ns._preciseClockLastCheck
        if lastCheck ~= nil and (preciseNow - lastCheck) < PRECISE_CLOCK_CHECK_INTERVAL then
            return ns.preciseClockOffset
        end
        if GetTime then
            local now = GetTime()
            ns._preciseClockLastCheck = preciseNow
            local drift = now ~= nil and ((preciseNow + ns.preciseClockOffset) - now) or nil
            if drift ~= nil and drift > -PRECISE_CLOCK_DRIFT_TOLERANCE and drift < PRECISE_CLOCK_DRIFT_TOLERANCE then
                return ns.preciseClockOffset
            end
        end
    end
    if GetTimePreciseSec and GetTime then
        local pNow = preciseNow or GetTimePreciseSec()
        ns.preciseClockOffset = (GetTime() or 0) - pNow
        ns._preciseClockLastCheck = pNow
    end

    return ns.preciseClockOffset or 0
end

if GetTimePreciseSec and GetTime then
    EnsurePreciseClockOffset(GetTimePreciseSec())
end

--- Return the addon's canonical clock time.
--  Uses GetTimePreciseSec() aligned to the GetTime() domain so that
--  cooldown, cast, and channel timestamps are directly comparable.
--  Falls back to GetTime() if GetTimePreciseSec is unavailable.
--  @return (number) Current time in seconds, aligned to the GetTime() domain
--  @usage local now = ns.GetAlignedTime()
--  @see ns.RefreshLatencyCache
---@return number
local function GetAlignedTime()
    if GetTimePreciseSec and GetTime then
        local preciseNow = GetTimePreciseSec()
        return preciseNow + EnsurePreciseClockOffset(preciseNow)
    end

    return GetTime and GetTime() or 0
end
ns.GetAlignedTime = GetAlignedTime

--- Return the addon version from TOC metadata, with a static fallback.
--  Using the TOC as the single source prevents the settings panel from
--  drifting behind the release (it previously hardcoded v0.2.5 while the
--  TOC shipped v0.2.7).
--  @return (string) Version string including the leading "v"
---@return string # display version, never empty
function ns.GetDisplayVersion()
    ---@type table?
    local cAddOns = rawget(_G, "C_AddOns")
    if cAddOns and type(cAddOns.GetAddOnMetadata) == "function" then
        local ok, value = pcall(cAddOns.GetAddOnMetadata, addonName, "Version")
        if ok and type(value) == "string" and value ~= "" then
            return value
        end
    end

    ---@type fun(name: string, field: string):string?
    local legacy = rawget(_G, "GetAddOnMetadata")
    if type(legacy) == "function" then
        local ok, value = pcall(legacy, addonName, "Version")
        if ok and type(value) == "string" and value ~= "" then
            return value
        end
    end

    return "v0.4.9"
end

--- Return true when the client exposes the native C_SwingTimer API (WoW Forever).
--  Presence alone is not enough: a future client could ship the namespace for
--  something else. Require the Forever interface range or project id to
--  corroborate it (the same rule SwedgeTimer's compat detection applies), so a
--  stray global can never flip the whole addon into Forever mode.
---@return boolean # true if C_SwingTimer and Enum.PlayerSwingType are available
function ns.HasNativeSwingTimer()
    ---@type table?
    local cSwing = rawget(_G, "C_SwingTimer")
    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    if not (type(cSwing) == "table" and type(enumTbl) == "table" and type(enumTbl.PlayerSwingType) == "table") then
        return false
    end
    ---@type number?
    local toc = nil
    ---@type fun():string, string, string, number, string, string, SSTLuaValue
    local getBuildInfo = rawget(_G, "GetBuildInfo")
    if type(getBuildInfo) == "function" then
        local ok, _, _, _, buildToc = pcall(getBuildInfo)
        if ok and type(buildToc) == "number" then
            toc = buildToc
        end
    end
    if type(toc) == "number" and toc >= 16000 and toc < 20000 then
        return true
    end
    -- The CAMELOT project id corroborates on its own: a Forever-lineage
    -- client whose reported TOC falls outside [16000, 20000) is still native.
    ---@type number?
    local projectId = rawget(_G, "WOW_PROJECT_ID")
    ---@type number
    local camelotProjectId = rawget(_G, "WOW_PROJECT_CAMELOT") or 18
    return projectId == camelotProjectId
end

--- Detect which of the four supported WoW client families is running.
--  Must check GetBuildInfo() interface TOC version before WOW_PROJECT_ID
--  because Titanforge WotLK (38002) reuses WOW_PROJECT_CLASSIC (2).
--  Populates ns.isClassicEra, ns.isSoD, ns.isTBC, ns.isTitanforge,
--  ns.isWotLK, ns.isForever, and ns.clientFamily.
--  @return (string) Detected client family ("CLASSIC_ERA", "TBC", "TITANFORGE", "FOREVER")
---@return string # detected client family token (CLASSIC_ERA/TBC/TITANFORGE/FOREVER)
function ns.DetectClientFlavor()
    ns.isClassicEra = false
    ns.isSoD = false
    ns.isTBC = false
    ns.isTitanforge = false
    ns.isWotLK = false
    ns.isForever = false
    ns.clientFamily = "CLASSIC_ERA"

    ---@type number?
    local toc = nil
    ---@type fun():string, string, string, number, string, string, SSTLuaValue
    local getBuildInfo = rawget(_G, "GetBuildInfo")
    if type(getBuildInfo) == "function" then
        local ok, _, _, _, buildToc = pcall(getBuildInfo)
        if ok and type(buildToc) == "number" then
            toc = buildToc
        end
    end

    ---@type number?
    local projectId = rawget(_G, "WOW_PROJECT_ID")
    ---@type number
    local tbcProjectId = rawget(_G, "WOW_PROJECT_BURNING_CRUSADE_CLASSIC") or 5
    ---@type number
    local wrathProjectId = rawget(_G, "WOW_PROJECT_WRATH_CLASSIC") or 11
    ---@type number
    local camelotProjectId = rawget(_G, "WOW_PROJECT_CAMELOT") or 18

    if ns.HasNativeSwingTimer()
        or projectId == camelotProjectId
        or (type(toc) == "number" and toc >= 16000 and toc < 17000) then
        ns.isForever = true
        ns.clientFamily = "FOREVER"
    elseif (type(toc) == "number" and toc >= 30000 and toc < 40000)
        or projectId == wrathProjectId then
        ns.isTitanforge = true
        ns.isWotLK = true
        ns.clientFamily = "TITANFORGE"
    elseif (type(toc) == "number" and toc >= 20000 and toc < 30000)
        or projectId == tbcProjectId then
        ns.isTBC = true
        ns.clientFamily = "TBC"
    else
        ns.isClassicEra = true
        ns.clientFamily = "CLASSIC_ERA"
        ---@type C_Seasons?
        local cSeasons = rawget(_G, "C_Seasons")
        if type(cSeasons) == "table" and type(cSeasons.GetActiveSeason) == "function" then
            local ok, seasonId = pcall(cSeasons.GetActiveSeason)
            if ok and seasonId == 2 then
                ns.isSoD = true
            end
        end
        if not ns.isSoD then
            ---@type C_Engraving?
            local cEngraving = rawget(_G, "C_Engraving")
            if type(cEngraving) == "table" and type(cEngraving.IsEngravingEnabled) == "function" then
                local ok, enabled = pcall(cEngraving.IsEngravingEnabled)
                if ok and enabled == true then
                    ns.isSoD = true
                end
            end
        end
    end

    return ns.clientFamily
end

ns.DetectClientFlavor()

--- Return true when running on the WoW Forever client.
--  Checks both the detected flavor flag and runtime C_SwingTimer presence
--  so tests that stub ns.isForever or C_SwingTimer work consistently.
---@return boolean
function ns.IsForeverClient()
    return ns.isForever == true or ns.HasNativeSwingTimer()
end

--- Return true when running on Classic Era, SoD, TBC Anniversary, or Titanforge.
---@return boolean
function ns.IsStandardClassic()
    return not ns.IsForeverClient()
end

--- GCD probe spell id for the current client.
--  The probe spell has no cooldown of its own, so its cooldown reading mirrors
--  the global cooldown. 29515 ("TEST Scorch") exists on every classic client;
--  61304 ("Global Cooldown") is Blizzard's dummy on Mainline-derived clients
--  (WoW Forever). Querying the wrong one silently returns nothing and every
--  GCD consumer falls back to a constant.
---@return number # GCD probe spell id for the current client
function ns.GetGcdProbeSpellID()
    if ns.IsForeverClient() then
        return 61304
    end
    return 29515
end

---@return boolean
local function ShouldCheckSecrets()
    if ns.IsForeverClient() then
        return true
    end
    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    if type(cSecrets) == "table" and type(cSecrets.HasSecretRestrictions) == "function" then
        local ok, restricted = pcall(cSecrets.HasSecretRestrictions)
        if ok then
            return restricted == true
        end
        return true
    end
    ---@type fun():boolean
    local canSecretsFn = rawget(_G, "canaccesssecrets")
    if type(canSecretsFn) == "function" then
        local ok, allowed = pcall(canSecretsFn)
        if not ok or allowed == false then
            return true
        end
        return false
    end
    return type(rawget(_G, "issecretvalue")) == "function"
        or type(rawget(_G, "canaccessvalue")) == "function"
        or type(rawget(_G, "canaccesstable")) == "function"
        or type(rawget(_G, "canaccessallvalues")) == "function"
        or type(rawget(_G, "scrubsecretvalues")) == "function"
end

---@param value string
---@return string
local function ProbeStringConcat(value)
    return value .. ""
end

--- Return true when the caller context currently has permission to read secrets.
---@return boolean
function ns.CanAccessSecrets()
    ---@type fun():boolean
    local fn = rawget(_G, "canaccesssecrets")
    if type(fn) == "function" then
        local ok, allowed = pcall(fn)
        if ok then
            return allowed == true
        end
        return false
    end
    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    if type(cSecrets) == "table" and type(cSecrets.HasSecretRestrictions) == "function" then
        local ok, restricted = pcall(cSecrets.HasSecretRestrictions)
        if ok then
            return restricted ~= true
        end
        return false
    end
    return not ns.IsForeverClient()
end

--- Return true when a specific value can be safely read and operated on.
--- On Classic Era, SoD, TBC Anniversary, and Titanforge this is always true.
---@secret-guard value accessible
---@param value SSTLuaValue
---@return boolean
function ns.CanAccessValue(value)
    if value == nil or not ShouldCheckSecrets() then
        return true
    end
    ---@type fun(value: SSTLuaValue):boolean
    local canVal = rawget(_G, "canaccessvalue")
    if type(canVal) == "function" then
        local ok, allowed = pcall(canVal, value)
        if not ok or allowed ~= true then
            return false
        end
    end
    ---@type fun(value: SSTLuaValue):boolean
    local probe = rawget(_G, "issecretvalue")
    if type(probe) == "function" then
        local ok, secret = pcall(probe, value)
        if ok and secret == true then
            return false
        end
    end
    return true
end

--- Return true when a table can be safely indexed and iterated.
---@secret-guard tbl accessible
---@param tbl SSTLuaValue
---@return boolean
function ns.CanAccessTable(tbl)
    if type(tbl) ~= "table" then
        return false
    end
    if not ShouldCheckSecrets() then
        return true
    end
    ---@type fun(tbl: SSTLuaValue):boolean
    local canTbl = rawget(_G, "canaccesstable")
    if type(canTbl) == "function" then
        local ok, allowed = pcall(canTbl, tbl)
        if not ok or allowed ~= true then
            return false
        end
    end
    if not ns.CanAccessValue(tbl) then
        return false
    end
    return true
end

--- Return true when all supplied values can be safely accessed.
---@secret-guard ... accessible
---@param ... SSTLuaValue
---@return boolean
function ns.CanAccessAllValues(...)
    local count = select("#", ...)
    if count == 0 or not ShouldCheckSecrets() then
        return true
    end
    local hasNil = false
    for i = 1, count do
        if select(i, ...) == nil then
            hasNil = true
            break
        end
    end
    ---@type fun(...: SSTLuaValue):boolean
    local canAll = rawget(_G, "canaccessallvalues")
    if not hasNil and type(canAll) == "function" then
        local ok, allowed = pcall(canAll, ...)
        if not ok or allowed ~= true then
            return false
        end
    end
    for i = 1, count do
        if not ns.CanAccessValue((select(i, ...))) then
            return false
        end
    end
    return true
end

--- Return true when a value is a restricted/secret value on modern clients.
--- Fast-paths to false on Classic Era, SoD, TBC Anniversary, and Titanforge.
--- On WoW Forever, uses canaccesstable/canaccessvalue/issecretvalue first and
--- verifies behaviourally inside pcall (without storing secret keys).
---@secret-guard value is-secret
---@param value SSTLuaValue # value to inspect
---@return boolean # true if the value must not be used in addon logic
function ns.IsSecretValue(value)
    if value == nil or not ShouldCheckSecrets() then
        return false
    end
    local valueType = type(value)
    if valueType == "table" then
        if not ns.CanAccessTable(value) then
            return true
        end
        return not pcall(next, value)
    end
    if not ns.CanAccessValue(value) then
        return true
    end
    if valueType == "boolean" or valueType == "function" or valueType == "userdata" then
        return false
    end
    if valueType == "number" then
        -- math.max is the operation that raises in-game on a restricted number;
        -- if it survives, the value is plain.
        return not pcall(math.max, value, value)
    end
    if valueType == "string" then
        if not pcall(string.upper, value) then
            return true
        end
        return not pcall(ProbeStringConcat, value)
    end
    return false
end

--- Convert a value to a plain number inside pcall and verify with math.max.
---@param value SSTLuaValue # Value to convert
---@return number?
local function ToPlainNumber(value)
    if value == nil then
        return nil
    end
    local number = tonumber(value)
    if number == nil then
        return nil
    end
    return math.max(number, number)
end

---@param value SSTLuaValue
---@param fallback number?
---@return number?
function ns.SafeNumber(value, fallback)
    if value == nil then
        return fallback
    end
    local valueType = type(value)
    if valueType == "boolean" or valueType == "table" or valueType == "function" or valueType == "userdata" then
        return fallback
    end
    if not ShouldCheckSecrets() then
        if valueType == "number" then
            return value
        end
        if valueType == "string" then
            return tonumber(value) or fallback
        end
        return fallback
    end
    if valueType == "number" then
        ---@type (fun(v: SSTLuaValue):boolean)?
        local isSecretFn = rawget(_G, "issecretvalue")
        if type(isSecretFn) == "function" then
            local okS, sec = pcall(isSecretFn, value)
            if not okS or sec == true then
                return fallback
            end
        end
        ---@type (fun(v: SSTLuaValue):boolean)?
        local canAccessFn = rawget(_G, "canaccessvalue")
        if type(canAccessFn) == "function" then
            local okA, acc = pcall(canAccessFn, value)
            if not okA or acc ~= true then
                return fallback
            end
        end
        local okM, plain = pcall(math.max, value, value)
        if not okM or plain == nil then
            return fallback
        end
        return plain
    end
    -- Documented sanitizer: replaces a secret value with nil without any
    -- arithmetic. If it is unavailable the conversion guard below still runs.
    ---@type SSTLuaValue?
    local scrubbed = ns.Scrub(value)
    if scrubbed == nil then
        return fallback
    end
    local ok, num = pcall(ToPlainNumber, scrubbed)
    if not ok or num == nil then
        return fallback
    end
    return num
end

---@param value SSTLuaValue
---@param fallback string?
---@return string?
function ns.SafeString(value, fallback)
    if type(value) ~= "string" then
        return fallback
    end
    if not ShouldCheckSecrets() then
        return value
    end
    if ns.IsSecretValue(value) then
        return fallback
    end
    return value
end

---@param ... SSTLuaValue
---@return SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
function ns.Scrub(...)
    ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
    local a, b, c, d, e, f, g, h, i, j, k = ...
    if not ShouldCheckSecrets() then
        return a, b, c, d, e, f, g, h, i, j, k
    end
    ---@type fun(...: SSTLuaValue):SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
    local scrubber = rawget(_G, "scrubsecretvalues")
    if type(scrubber) == "function" then
        ---@type boolean, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
        local ok, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11 = pcall(scrubber, ...)
        if ok then
            return s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11
        end
    end
    -- Fallback when the scrubber is unavailable: replace secrets with nil
    -- individually. Fixed arity (11) covers every payload the addon scrubs;
    -- extra arguments beyond that are not used by any caller.
    local count = select("#", ...)
    if count >= 1 and ns.IsSecretValue(a) then a = nil end
    if count >= 2 and ns.IsSecretValue(b) then b = nil end
    if count >= 3 and ns.IsSecretValue(c) then c = nil end
    if count >= 4 and ns.IsSecretValue(d) then d = nil end
    if count >= 5 and ns.IsSecretValue(e) then e = nil end
    if count >= 6 and ns.IsSecretValue(f) then f = nil end
    if count >= 7 and ns.IsSecretValue(g) then g = nil end
    if count >= 8 and ns.IsSecretValue(h) then h = nil end
    if count >= 9 and ns.IsSecretValue(i) then i = nil end
    if count >= 10 and ns.IsSecretValue(j) then j = nil end
    if count >= 11 and ns.IsSecretValue(k) then k = nil end
    return a, b, c, d, e, f, g, h, i, j, k
end

--- Return true when COMBAT_LOG_EVENT_UNFILTERED is restricted on this client.
--  Uses the authoritative C_CombatLog.IsCombatLogRestricted() query on clients
--  that expose it (WoW Forever). A native C_SwingTimer is NOT proof that the
--  combat log is restricted: that assumption silently disabled every CLEU
--  feature (extra attacks, parry haste, enemy swing bar) on Forever.
--  Classic Era, TBC Anniversary, and Titanforge expose the same query and
--  report false, so their behaviour is unchanged.
---@return boolean # true only when the client reports the combat log restricted
function ns.IsRestrictedCombatLog()
    ---@type table?
    local cCombatLog = rawget(_G, "C_CombatLog")
    if type(cCombatLog) == "table" and type(cCombatLog.IsCombatLogRestricted) == "function" then
        local ok, restricted = pcall(cCombatLog.IsCombatLogRestricted)
        if ok then
            return restricted == true
        end
        -- Fail closed: an unreadable restriction query must not enable CLEU.
        return true
    end
    return false
end

--- Toggle Blizzard's built-in WoW Forever swing timer bars ("showSwingTimer" CVar).
--  No-op on clients without native C_SwingTimer (Classic Era, TBC Anniversary,
--  Titanforge), so their behaviour is untouched.
--  The user's pre-addon value is captured once and restored when the toggle is
--  switched off, instead of forcing Blizzard's bars to "1" unconditionally.
--  @param hideBlizzard (boolean|nil) When true (default), disables Blizzard's default swing bars
--- Ensure C_SwingTimer range tracking stays enabled for MainHand (and Ranged
--  when applicable) even when Blizzard's built-in swing bars are hidden via
--  CVar showSwingTimer = "0".
function ns.EnsureSwingRangeTracking()
    if not (ns.HasNativeSwingTimer and ns.HasNativeSwingTimer()) then
        return
    end
    ---@type table?
    local cSwingTimer = rawget(_G, "C_SwingTimer")
    if type(cSwingTimer) ~= "table" then
        return
    end
    if type(cSwingTimer.EnableRangeCheck) ~= "function" then
        return
    end
    ---@type table?
    local enum = rawget(_G, "Enum")
    ---@type number
    local mhType = (enum and enum.PlayerSwingType and enum.PlayerSwingType.MainHand) or 0
    ---@type number
    local rangedType = (enum and enum.PlayerSwingType and enum.PlayerSwingType.Ranged) or 2
    pcall(cSwingTimer.EnableRangeCheck, mhType, true)
    local cfg = ns.classConfig
    if (cfg and cfg.ranged) or ns.playerClass == "HUNTER" then
        pcall(cSwingTimer.EnableRangeCheck, rangedType, true)
    end
end

---@param hideBlizzard boolean?
function ns.ApplyBlizzardSwingTimerVisibility(hideBlizzard)
    if not (ns.HasNativeSwingTimer and ns.HasNativeSwingTimer()) then
        return
    end
    ---@type table?
    local cCVar = rawget(_G, "C_CVar")
    ---@type function?
    local setCVar = (type(cCVar) == "table" and type(cCVar.SetCVar) == "function") and cCVar.SetCVar
        or rawget(_G, "SetCVar")
    if type(setCVar) ~= "function" then
        return
    end
    ---@type SSTSavedDB?
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if hideBlizzard == nil then
        hideBlizzard = (not db) or (db.hideBlizzardSwingBars ~= false)
    end
    if type(db) == "table" and db.blizzardSwingTimerOriginal == nil then
        ---@type function?
        local getCVar = (type(cCVar) == "table" and type(cCVar.GetCVar) == "function") and cCVar.GetCVar
            or rawget(_G, "GetCVar")
        if type(getCVar) == "function" then
            local ok, original = pcall(getCVar, "showSwingTimer")
            if ok and not ns.IsSecretValue(original) and original ~= nil then
                db.blizzardSwingTimerOriginal = tostring(original)
            end
        end
    end
    ---@type string
    local cvarVal
    if hideBlizzard then
        cvarVal = "0"
    elseif type(db) == "table" and db.blizzardSwingTimerOriginal ~= nil then
        cvarVal = db.blizzardSwingTimerOriginal
    else
        cvarVal = "1"
    end
    pcall(setCVar, "showSwingTimer", cvarVal)
    if ns.EnsureSwingRangeTracking then
        ns.EnsureSwingRangeTracking()
    end
end

--- Authoritative GetSpellInfo wrapper for Classic/TBC Anniversary (1.15+).
---@type table<number|string, SSTSpellInfoCacheEntry>
local spellInfoCache = {}
---@type table<number|string, SSTSpellTextureCacheEntry>
local spellTextureCache = {}

---@param spellIdentifier number|string # spell ID or localized spell name
---@return string? name, string? rank, (number|string)? icon, number? castTime, number? minRange, number? maxRange, number? spellID
function ns.GetSpellInfo(spellIdentifier)
    if not spellIdentifier then return nil, nil, nil, nil, nil, nil, nil end
    ---@type (fun(spell: number|string):(string?, string?, (number|string)?, number?, number?, number?, number?, number?))?
    local g = rawget(_G, "GetSpellInfo")
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    ---@type (fun(spell: number|string):SSTSpellInfoData)?
    local cFn = cSpell and cSpell.GetSpellInfo or nil
    local cached = spellInfoCache[spellIdentifier]
    if cached and cached.g == g and cached.cFn == cFn then
        return cached.name, cached.rank, cached.icon, cached.castTime, cached.minRange, cached.maxRange, cached.spellID
    end

    if type(g) == "function" then
        local ok, r1, r2, r3, r4, r5, r6, r7 = pcall(g, spellIdentifier)
        if ok and r1 and not ns.IsSecretValue(r1) then
            spellInfoCache[spellIdentifier] = {
                g = g,
                cFn = cFn,
                name = r1,
                rank = r2,
                icon = r3,
                castTime = r4,
                minRange = r5,
                maxRange = r6,
                spellID = r7,
            }
            return r1, r2, r3, r4, r5, r6, r7
        end
    end
    if type(cFn) == "function" then
        local ok, info = pcall(cFn, spellIdentifier)
        if ok and info and not ns.IsSecretValue(info) and info.name then
            spellInfoCache[spellIdentifier] = {
                g = g,
                cFn = cFn,
                name = info.name,
                icon = info.iconID,
                castTime = info.castTime,
                minRange = info.minRange,
                maxRange = info.maxRange,
                spellID = info.spellID,
            }
            return info.name, nil, info.iconID, info.castTime, info.minRange, info.maxRange, info.spellID
        end
    end
    return nil, nil, nil, nil, nil, nil, nil
end

--- Authoritative GetSpellTexture wrapper for Classic Era / TBC Anniversary.
---@param spellIdentifier number|string # spell ID or localized spell name
---@return (string|number)? # FileID or texture path
function ns.GetSpellTexture(spellIdentifier)
    if not spellIdentifier then return nil end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    ---@type (fun(spell: number|string):(number|string?))?
    local cTexFn = cSpell and cSpell.GetSpellTexture or nil
    ---@type (fun(spell: number|string):(number|string?))?
    local gTexFn = rawget(_G, "GetSpellTexture")
    local cached = spellTextureCache[spellIdentifier]
    if cached and cached.cTexFn == cTexFn and cached.gTexFn == gTexFn then
        return cached.tex
    end

    if type(cTexFn) == "function" then
        local ok, tex = pcall(cTexFn, spellIdentifier)
        if ok and tex and not ns.IsSecretValue(tex) then
            spellTextureCache[spellIdentifier] = { cTexFn = cTexFn, gTexFn = gTexFn, tex = tex }
            return tex
        end
    end
    if type(gTexFn) == "function" then
        local ok, tex = pcall(gTexFn, spellIdentifier)
        if ok and tex and not ns.IsSecretValue(tex) then
            spellTextureCache[spellIdentifier] = { cTexFn = cTexFn, gTexFn = gTexFn, tex = tex }
            return tex
        end
    end
    local _, _, icon = ns.GetSpellInfo(spellIdentifier)
    if icon and not ns.IsSecretValue(icon) then
        spellTextureCache[spellIdentifier] = { cTexFn = cTexFn, gTexFn = gTexFn, tex = icon }
        return icon
    end
    return nil
end

--- Pixel-grid rounding helper (prevents subpixel shimmer).
---@param value SSTLuaValue
---@param customScale number?
---@return SSTLuaValue
function ns.PixelSnap(value, customScale)
    if type(value) ~= "number" then return value end
    local effScale = customScale
    if type(customScale) ~= "number" or customScale == nil or customScale <= 0 then
        ---@type table?
        local uip = rawget(_G, "UIParent")
        effScale = (uip and uip.GetEffectiveScale and uip:GetEffectiveScale()) or 1.0
        if type(effScale) ~= "number" or effScale <= 0 then effScale = 1.0 end
    end
    ---@cast effScale number
    return math.floor(value * effScale + 0.5) / effScale
end

--- Classic/TBC-safe UnitCastingInfo wrapper (falls back to UnitChannelInfo).
---@param unit string
---@return (string|number)? token, string? name, number? startMs, number? endMs, string? castId, number? spellId
function ns.GetUnitCastingSpellInfo(unit)
    if type(UnitCastingInfo) ~= "function" or not unit then
        return nil, nil, nil, nil, nil, nil
    end

    local spellName, _, _, startTimeMs, endTimeMs, _, castId, _, spellId = UnitCastingInfo(unit)
    local isChannel = false
    if not spellName and type(UnitChannelInfo) == "function" then
        local channelSpellId
        spellName, _, _, startTimeMs, endTimeMs, _, _, channelSpellId = UnitChannelInfo(unit)
        isChannel = true
        spellId = channelSpellId
    end
    -- Restricted clients (WoW Forever) can return secret cast fields; scrub
    -- before any comparison so the addon degrades to "no cast info" instead of
    -- raising on a secret value.
    local cleanName, cleanStartMs, cleanEndMs, cleanCastId, cleanSpellId =
        ns.Scrub(spellName, startTimeMs, endTimeMs, isChannel and nil or castId, spellId)
    local finalName = type(cleanName) == "string" and cleanName or nil
    if not finalName then
        return nil, nil, nil, nil, nil, nil
    end

    local finalStartMs = type(cleanStartMs) == "number" and cleanStartMs or nil
    local finalEndMs = type(cleanEndMs) == "number" and cleanEndMs or nil
    local finalCastId = type(cleanCastId) == "string" and cleanCastId or nil
    local finalSpellId = type(cleanSpellId) == "number" and cleanSpellId or nil

    return finalSpellId or finalName, finalName, finalStartMs, finalEndMs, finalCastId, finalSpellId
end

--- Classic/TBC-safe UnitAura wrapper. Normalizes all known client return
--  shapes into a canonical 11-value tuple:
--    name, rank, icon, count, debuffType, duration, expirationTime,
--    unitCaster, isStealable, shouldConsolidate, spellID
--  Handles Classic 1.13.x (9 ret, no icon), Classic 1.15.x (10 ret, icon),
--  TBC Anniversary 2.5.5 (AuraUtil.UnpackAuraData, 15+ ret), and Retail.
--  Missing fields are nil. Intended as the ONLY call site for raw UnitAura
--  in the addon — all callers use this wrapper or ns.UnitBuff/ns.UnitDebuff.
--  @param unit (string) Unit token, e.g. "target"
--  @param index (number) Aura slot index, 1-based
--  @param filter (string|nil) "HELPFUL", "HARMFUL", or nil (all)
--  @return (string|nil) name, (nil) rank, (string|number|nil) icon,
--          (number) count, (string|nil) debuffType, (number|nil) duration,
--          (number|nil) expirationTime, (string|nil) unitCaster,
--          (boolean|nil) isStealable, (number|nil) shouldConsolidate,
--          (number|nil) spellID
--  @usage local name, _, _, _, _, dur, expT, caster, _, _, sId = ns.UnitAura("target", 1, "HARMFUL")
---@param r1 SSTLuaValue
---@param r2 SSTLuaValue
---@param r3 SSTLuaValue
---@param r4 SSTLuaValue
---@param r5 SSTLuaValue
---@param r6 SSTLuaValue
---@param r7 SSTLuaValue
---@param r8 SSTLuaValue
---@param r9 SSTLuaValue
---@param r10 SSTLuaValue
---@param r11 SSTLuaValue
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
local function NormalizeLegacyAuraTuple(r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11)
    if not r1 then return nil end

    -- Four shapes across Classic 1.13.x / 1.15.x / TBC Anniv / Retail-Forever:
    --   A. Classic 1.13.x:  r3=count(num), r4=debuffType, r9=spellID, r10=nil
    --   B. Classic 1.15.x:  r3=icon(str),  r4=count,       r10=spellID
    --   C. TBC Anniv:       r3=apps(num),  r4=dispelName,  r10=spellID(num), r11=canApplyAura(bool)
    --   D. Retail:          r3=icon(str),  r4=count,       r11=spellID
    if type(r3) == "string" then
        ---@cast r1 string
        ---@cast r2 string?
        ---@cast r5 string?
        ---@cast r6 number?
        ---@cast r7 number?
        ---@cast r8 string?
        ---@cast r9 boolean?
        ---@cast r10 number|boolean?
        ---@cast r11 number|boolean?
        ---@type number?
        local sid = nil
        if type(r11) == "number" then
            sid = r11
        elseif type(r10) == "number" then
            sid = r10
        end
        return r1, r2, r3, tonumber(r4) or 0, r5, r6, r7, r8, r9, r10, sid
    elseif type(r3) == "number" and (type(r10) == "number" or type(r9) == "boolean") then
        ---@cast r1 string
        ---@cast r2 (string|number)?
        ---@cast r4 string?
        ---@cast r5 number?
        ---@cast r6 number?
        ---@cast r7 string?
        ---@cast r8 boolean?
        ---@cast r10 number|boolean?
        local sid = type(r10) == "number" and r10 or nil
        return r1, nil, r2, tonumber(r3) or 0, r4, r5, r6, r7, r8, nil, sid
    else
        ---@cast r1 string
        ---@cast r4 string?
        ---@cast r5 number?
        ---@cast r6 number?
        ---@cast r7 string?
        ---@cast r8 boolean?
        ---@cast r9 number|boolean?
        local sid = type(r9) == "number" and r9 or nil
        return r1, nil, nil, tonumber(r3) or 0, r4, r5, r6, r7, r8, nil, sid
    end
end

---@param unit string
---@param index integer
---@param filter string?
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
local function UnitAuraClassic(unit, index, filter)
    ---@type table?
    local cUnitAuras = rawget(_G, "C_UnitAuras")
    if cUnitAuras and cUnitAuras.GetAuraDataByIndex then
        local ok, aura = pcall(cUnitAuras.GetAuraDataByIndex, unit, index, filter)
        if not ok or type(aura) ~= "table" then
            return nil
        end
        ---@cast aura SSTAuraData
        return aura.name, nil, aura.icon, tonumber(aura.applications) or 0,
            aura.dispelName, ns.SafeNumber(aura.duration), ns.SafeNumber(aura.expirationTime),
            aura.sourceUnit, aura.isStealable, nil, ns.SafeNumber(aura.spellId)
    end

    if not UnitAura then return nil end
    local ok, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11 = pcall(UnitAura, unit, index, filter)
    if not ok then return nil end
    return NormalizeLegacyAuraTuple(r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11)
end

---@param unit string
---@param index integer
---@param filter string?
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
local function UnitAuraForever(unit, index, filter)
    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    if type(cSecrets) == "table" and type(cSecrets.ShouldUnitAuraIndexBeSecret) == "function" then
        local sOk, isSecret = pcall(cSecrets.ShouldUnitAuraIndexBeSecret, unit, index, filter)
        if sOk and isSecret == true then
            return nil
        end
    end

    ---@type table?
    local cUnitAuras = rawget(_G, "C_UnitAuras")
    if cUnitAuras and cUnitAuras.GetAuraDataByIndex then
        local ok, aura = pcall(cUnitAuras.GetAuraDataByIndex, unit, index, filter)
        if not ok or not ns.CanAccessTable(aura) or ns.IsSecretValue(aura) then
            return nil
        end
        ---@cast aura SSTAuraData
        if not ns.CanAccessAllValues(
                aura.name, aura.icon, aura.spellId, aura.duration, aura.expirationTime, aura.sourceUnit
            ) then
            return nil
        end
        if ns.IsSecretValue(aura.name) or ns.IsSecretValue(aura.icon)
            or ns.IsSecretValue(aura.spellId) or ns.IsSecretValue(aura.duration)
            or ns.IsSecretValue(aura.expirationTime) or ns.IsSecretValue(aura.sourceUnit) then
            return nil
        end
        return ns.SafeString(aura.name), nil, aura.icon, ns.SafeNumber(aura.applications, 0),
            ns.SafeString(aura.dispelName), ns.SafeNumber(aura.duration),
            ns.SafeNumber(aura.expirationTime), ns.SafeString(aura.sourceUnit),
            aura.isStealable, nil, ns.SafeNumber(aura.spellId)
    end

    if not UnitAura then return nil end
    local ok, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11 = pcall(UnitAura, unit, index, filter)
    if not ok then return nil end
    local s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11 =
        ns.Scrub(r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11)
    if not ns.CanAccessAllValues(s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11) then
        return nil
    end
    return NormalizeLegacyAuraTuple(s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11)
end

---@param unit string
---@param index integer
---@param filter ("HELPFUL"|"HARMFUL")?
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
function ns.UnitAura(unit, index, filter)
    if not unit or not index then return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil end
    if ShouldCheckSecrets() then
        return UnitAuraForever(unit, index, filter)
    end
    return UnitAuraClassic(unit, index, filter)
end

--- Convenience: ns.UnitBuff(unit, index) = ns.UnitAura(unit, index, "HELPFUL")
---@param unit string
---@param index integer
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
function ns.UnitBuff(unit, index)
    return ns.UnitAura(unit, index, "HELPFUL")
end

--- Convenience: ns.UnitDebuff(unit, index) = ns.UnitAura(unit, index, "HARMFUL")
---@param unit string
---@param index integer
---@return string? name, string? rank, (string|number)? icon, number? count, string? debuffType, number? duration, number? expirationTime, string? unitCaster, boolean? isStealable, SSTLuaValue shouldConsolidate, number? spellID
function ns.UnitDebuff(unit, index)
    return ns.UnitAura(unit, index, "HARMFUL")
end

-- ============================================================
-- UI constants
-- ============================================================
ns.BAR_WIDTH = 240
ns.BAR_HEIGHT = 15
ns.HUNTER_CAST_BAR_HEIGHT = 15
ns.POWER_BAR_HEIGHT = 14
ns.DEBUFF_BAR_HEIGHT = 8
ns.HUNTER_CAST_BAR_GAP = 2
ns.HUNTER_RANGE_HELPER_WIDTH = 7
ns.ROGUE_SLICE_AND_DICE_BAR_HEIGHT = 4
ns.ROGUE_ENERGY_TICK_BAR_WIDTH = 4
ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT = 4
ns.HUNTER_RAPID_FIRE_BAR_HEIGHT = 4
ns.CAST_WINDOW = 0.5 -- shared hidden hunter / ranged cast window in TBC

-- ============================================================
-- Spell IDs
-- ============================================================
ns.AUTO_SHOT_ID = 75
ns.AUTO_SHOT_NAME = ns.GetSpellInfo(ns.AUTO_SHOT_ID) or "Auto Shot"

-- Auto Shot is reported inconsistently across the supported clients. Classic Era
-- and TBC Anniversary disagree on whether CLEU / UNIT_SPELLCAST_* payloads carry
-- the numeric ID or the localized spell name, and spell 75 resolves as "Shoot" on
-- some builds and "Auto Shot" on others. ("Auto Shot" or "Shoot" always evaluated
-- to "Auto Shot", so the "Shoot" alias was unreachable.) Collect every observed
-- shape here so IsAutoShotSpell() cannot miss the shot. A miss is not cosmetic:
-- melee swings are only skipped for a recognised Auto Shot, so an unrecognised
-- token restarts MH/OH and flashes the MH bar right after a ranged swing.
ns.AUTO_SHOT_NAMES = {
    ["Auto Shot"] = true,
    ["Shoot"] = true,
}
if type(ns.AUTO_SHOT_NAME) == "string" then
    ns.AUTO_SHOT_NAMES[ns.AUTO_SHOT_NAME] = true
end
ns.WING_CLIP_ID = 2974
ns.WING_CLIP_NAME = ns.GetSpellInfo(ns.WING_CLIP_ID) or "Wing Clip"
ns.STEADY_SHOT_ID = 34120
ns.STEADY_SHOT_NAME = ns.GetSpellInfo(ns.STEADY_SHOT_ID) or "Steady Shot"
ns.STEADY_SHOT_CAST_TIME = 1.5 -- TBC Steady Shot cast time (unaffected by haste)
ns.STEADY_SHOT_GRACE = 0.5     -- Auto Shot fires during the last 0.5s of SS without clipping
-- Steady Shot arrives as an ID on Era and as a localized NAME on some
-- Anniversary payloads, so every observed shape is collected here the same way
-- AUTO_SHOT_NAMES does it.
ns.STEADY_SHOT_NAMES = { ["Steady Shot"] = true }
if type(ns.STEADY_SHOT_NAME) == "string" then
    ns.STEADY_SHOT_NAMES[ns.STEADY_SHOT_NAME] = true
end
ns.HUNTER_READINESS_ID = 23989
ns.HUNTER_READINESS_NAME = ns.GetSpellInfo(ns.HUNTER_READINESS_ID) or "Readiness"
ns.ROGUE_ADRENALINE_RUSH_ID = 13750
ns.ROGUE_ADRENALINE_RUSH_NAME = ns.GetSpellInfo(ns.ROGUE_ADRENALINE_RUSH_ID) or "Adrenaline Rush"
ns.WARRIOR_BLOODTHIRST_ID = 23881
ns.WARRIOR_BLOODTHIRST_NAME = ns.GetSpellInfo(ns.WARRIOR_BLOODTHIRST_ID) or "Bloodthirst"
ns.WARRIOR_WHIRLWIND_ID = 1680
ns.WARRIOR_WHIRLWIND_NAME = ns.GetSpellInfo(ns.WARRIOR_WHIRLWIND_ID) or "Whirlwind"
ns.WARRIOR_OVERPOWER_ID = 7384
ns.WARRIOR_OVERPOWER_NAME = ns.GetSpellInfo(ns.WARRIOR_OVERPOWER_ID) or "Overpower"
ns.DRUID_TIGER_FURY_ID = 5217
ns.DRUID_TIGER_FURY_NAME = ns.GetSpellInfo(ns.DRUID_TIGER_FURY_ID) or "Tiger's Fury"
ns.SHAMAN_STORMSTRIKE_ID = 17364
ns.SHAMAN_STORMSTRIKE_NAME = ns.GetSpellInfo(ns.SHAMAN_STORMSTRIKE_ID) or "Stormstrike"
ns.SHAMANISTIC_RAGE_ID = 30823
ns.SHAMANISTIC_RAGE_NAME = ns.GetSpellInfo(ns.SHAMANISTIC_RAGE_ID) or "Shamanistic Rage"
ns.SHAMAN_FLAME_SHOCK_IDS = {
    [8050] = true,  -- Rank 1
    [8052] = true,  -- Rank 2
    [8053] = true,  -- Rank 3
    [10447] = true, -- Rank 4
    [10448] = true, -- Rank 5
    [29228] = true, -- Rank 6
    [25457] = true  -- Rank 7 (TBC)
}
ns.SHAMAN_FLAME_SHOCK_NAME = ns.GetSpellInfo(8050) or "Flame Shock"

-- Lightning Shield spell IDs (Classic/TBC)
ns.SHAMAN_LIGHTNING_SHIELD_IDS = {
    [324] = true,   -- Rank 1
    [325] = true,   -- Rank 2
    [905] = true,   -- Rank 3
    [945] = true,   -- Rank 4
    [8134] = true,  -- Rank 5
    [10431] = true, -- Rank 6
    [10432] = true, -- Rank 7
    [25469] = true, -- Rank 8 (TBC)
    [25472] = true  -- Rank 6 (TBC)
}
ns.SHAMAN_LIGHTNING_SHIELD_NAME = ns.GetSpellInfo(324) or "Lightning Shield"

-- Water Shield spell IDs (TBC)
ns.SHAMAN_WATER_SHIELD_IDS = {
    [52127] = true, -- Rank 1
    [52129] = true, -- Rank 2
    [52131] = true, -- Rank 3
    [24398] = true, -- alternate aura mapping observed on some clients
    [33736] = true, -- alternate aura mapping observed on some clients
    [33737] = true, -- alternate aura mapping observed on some clients
    [34827] = true, -- alternate aura mapping observed on some clients
    [57960] = true  -- legacy-safe fallback mapping
}
ns.SHAMAN_WATER_SHIELD_NAME = ns.GetSpellInfo(52127) or ns.GetSpellInfo(57960) or "Water Shield"

do
    local lightningNames = {}
    for spellId in pairs(ns.SHAMAN_LIGHTNING_SHIELD_IDS) do
        local spellName = ns.GetSpellInfo(spellId)
        if spellName then
            lightningNames[spellName] = true
        end
    end
    if ns.SHAMAN_LIGHTNING_SHIELD_NAME then
        lightningNames[ns.SHAMAN_LIGHTNING_SHIELD_NAME] = true
    end
    ns.SHAMAN_LIGHTNING_SHIELD_NAMES = lightningNames

    local waterNames = { ["Water Shield"] = true, ["Mana Shield"] = true }
    for spellId in pairs(ns.SHAMAN_WATER_SHIELD_IDS) do
        local spellName = ns.GetSpellInfo(spellId)
        if spellName then
            waterNames[spellName] = true
        end
    end
    if ns.SHAMAN_WATER_SHIELD_NAME then
        waterNames[ns.SHAMAN_WATER_SHIELD_NAME] = true
    end
    ns.SHAMAN_WATER_SHIELD_NAMES = waterNames
end
ns.ROGUE_SLICE_AND_DICE_ID = 5171
ns.SHIELD_BLOCK_ID = 2565
ns.SHIELD_BLOCK_NAME = ns.GetSpellInfo(ns.SHIELD_BLOCK_ID) or "Shield Block"
-- Shield Wall (Warrior - 50% damage reduction, 10s duration)
ns.SHIELD_WALL_ID = 871
ns.SHIELD_WALL_NAME = ns.GetSpellInfo(ns.SHIELD_WALL_ID) or "Shield Wall"
-- Last Stand (Warrior - 30% HP increase, 20s duration)
ns.LAST_STAND_ID = 12975
ns.LAST_STAND_NAME = ns.GetSpellInfo(ns.LAST_STAND_ID) or "Last Stand"
-- Spell Reflection (Warrior TBC - reflects spells, 5s duration)
ns.SPELL_REFLECTION_ID = 23920
ns.SPELL_REFLECTION_NAME = ns.GetSpellInfo(ns.SPELL_REFLECTION_ID) or "Spell Reflection"
ns.RAVAGE_ID = 6785
ns.RAVAGE_NAME = ns.GetSpellInfo(ns.RAVAGE_ID) or "Ravage"
-- Deep Wounds (Warrior bleed debuff from Mortal Strike talent crit proc)
ns.DEEP_WOUND_IDS = { [12721] = true }
ns.DEEP_WOUND_NAME = ns.GetSpellInfo(12721) or "Deep Wound"
-- Judgement of the Crusader (Paladin Ret debuff on target - Holy damage taken + crit chance)
ns.PALADIN_JUDGEMENT_CRUSADER_IDS = { [21183] = true }
ns.PALADIN_JUDGEMENT_CRUSADER_NAME = ns.GetSpellInfo(21183) or "Judgement of the Crusader"
-- Seal of Vengeance / Seal of Corruption (Ret Paladin stacking Holy DoT debuff on target)
-- Each stack level has a separate spell ID; all share the same display name.
ns.PALADIN_SEAL_VENGEANCE_IDS = {
    [31803] = true, -- Seal of Vengeance 1 stack
    [31804] = true, -- Seal of Vengeance 2 stacks
    [53736] = true, -- Seal of Vengeance 3 stacks
    [53737] = true, -- Seal of Vengeance 4 stacks
    [53738] = true, -- Seal of Vengeance 5 stacks
    [53739] = true, -- Seal of Corruption 1 stack
    [53740] = true, -- Seal of Corruption 2 stacks
    [53741] = true, -- Seal of Corruption 3 stacks
    [53742] = true, -- Seal of Corruption 4 stacks
    [53743] = true, -- Seal of Corruption 5 stacks
}
ns.PALADIN_SEAL_VENGEANCE_NAME = ns.GetSpellInfo(31803) or ns.GetSpellInfo(53739) or "Seal of Vengeance"
-- Mangle (Druid Feral debuff - Cat/Bear TBC talent)
ns.DRUID_MANGLE_IDS = { [33983] = true, [33987] = true }
ns.DRUID_MANGLE_NAME = ns.GetSpellInfo(33983) or ns.GetSpellInfo(33987) or "Mangle"
-- Rip (Druid Feral cat finisher bleed)
ns.DRUID_RIP_IDS = { [1079] = true, [9492] = true, [9493] = true, [9752] = true, [9894] = true, [9896] = true, [27008] = true }
ns.DRUID_RIP_NAME = ns.GetSpellInfo(27008) or ns.GetSpellInfo(1079) or "Rip"
-- Rake (Druid Feral Cat bleed, 9s duration)
ns.DRUID_RAKE_IDS = { [1822] = true, [1823] = true, [1824] = true, [9907] = true, [27006] = true }
ns.DRUID_RAKE_NAME = ns.GetSpellInfo(1822) or "Rake"
-- Rupture (Rogue finisher bleed)
ns.ROGUE_RUPTURE_IDS = {
    [1943] = true,
    [8637] = true,
    [8639] = true,
    [8640] = true,
    [11273] = true,
    [11274] = true,
    [26867] = true
}
ns.ROGUE_RUPTURE_NAME = ns.GetSpellInfo(26867) or ns.GetSpellInfo(1943) or "Rupture"
-- Serpent Sting (Hunter nature DoT)
ns.HUNTER_SERPENT_STING_IDS = {
    [1978] = true,
    [13549] = true,
    [13550] = true,
    [13551] = true,
    [13552] = true,
    [13553] = true,
    [13554] = true,
    [13555] = true,
    [27019] = true
}
ns.HUNTER_SERPENT_STING_NAME = ns.GetSpellInfo(27019) or "Serpent Sting"
-- Concussion Shot (Hunter ranged snare debuff)
ns.HUNTER_CONCUSSION_SHOT_IDS = {
    [5116] = true,
    [13585] = true,
    [13586] = true,
    [13587] = true,
    [13588] = true,
    [13589] = true,
    [13590] = true,
    [27068] = true
}
ns.HUNTER_CONCUSSION_SHOT_NAME = ns.GetSpellInfo(5116) or "Concussion Shot"
-- Misdirection (Hunter threat-transfer buff)
ns.HUNTER_MISDIRECTION_ID = 34477
ns.HUNTER_MISDIRECTION_NAME = ns.GetSpellInfo(34477) or "Misdirection"
-- Wing Clip (Hunter melee snare) — spell ID 2974 already defined for cast tracking
ns.HUNTER_WING_CLIP_NAME = ns.GetSpellInfo(2974) or "Wing Clip"
-- Immolation Trap (Hunter fire trap cast ranks 1-5 + DoT effect IDs)
ns.HUNTER_IMMOLATION_TRAP_IDS = {
    [13795] = true,
    [14302] = true,
    [14303] = true,
    [14304] = true,
    [14305] = true,
    [13797] = true,
    [14298] = true,
    [14299] = true,
    [14300] = true,
    [14301] = true,
}
ns.HUNTER_IMMOLATION_TRAP_NAME = ns.GetSpellInfo(13795) or "Immolation Trap"
-- Explosive Trap (Hunter fire trap cast ranks 1-3 + TBC rank 4 + DoT effect IDs)
ns.HUNTER_EXPLOSIVE_TRAP_IDS = {
    [13813] = true,
    [14316] = true,
    [14317] = true,
    [27025] = true,
    [13812] = true,
    [14314] = true,
    [14315] = true,
    [27026] = true,
}
ns.HUNTER_EXPLOSIVE_TRAP_NAME = ns.GetSpellInfo(13813) or "Explosive Trap"
-- Freezing Trap (Hunter CC trap debuff on target - Freezing Trap Effect)
ns.HUNTER_FREEZING_TRAP_IDS = { [1499] = true, [14310] = true, [14311] = true, [3355] = true, [14308] = true, [14309] = true }
ns.HUNTER_FREEZING_TRAP_NAME = ns.GetSpellInfo(1499) or "Freezing Trap"
-- Frost Trap (Hunter slow trap debuff on target)
ns.HUNTER_FROST_TRAP_IDS = { [13809] = true, [13810] = true }
ns.HUNTER_FROST_TRAP_NAME = ns.GetSpellInfo(13809) or "Frost Trap"
-- Cast spell IDs for Hunter armed-trap classification (1 Fire + 1 Frost slot)
ns.HUNTER_FIRE_TRAP_CAST_IDS = {
    [13795] = true,
    [14302] = true,
    [14303] = true,
    [14304] = true,
    [14305] = true,
    [13813] = true,
    [14316] = true,
    [14317] = true,
    [27025] = true,
}
ns.HUNTER_FROST_TRAP_CAST_IDS = {
    [1499] = true, [14310] = true, [14311] = true, [13809] = true,
}
-- Sunder Armor (Warrior armor reduction debuff, stacks 1-5)
ns.WARRIOR_SUNDER_ARMOR_IDS = { [7386] = true, [7405] = true, [8380] = true, [11596] = true, [11597] = true, [25225] = true }
ns.WARRIOR_SUNDER_ARMOR_NAME = ns.GetSpellInfo(7386) or "Sunder Armor"
-- Thunder Clap (Warrior attack speed reduction debuff)
ns.WARRIOR_THUNDER_CLAP_IDS = {}
for _, id in ipairs({ 6343, 8198, 8204, 8205, 11580, 11581 }) do
    ns.WARRIOR_THUNDER_CLAP_IDS[id] = true
end
ns.WARRIOR_THUNDER_CLAP_NAME = ns.GetSpellInfo(6343) or "Thunder Clap"
-- Demoralizing Shout (Warrior attack power reduction debuff)
ns.WARRIOR_DEMO_SHOUT_IDS = {}
for _, id in ipairs({ 1160, 6190, 11554, 11555, 11556 }) do
    ns.WARRIOR_DEMO_SHOUT_IDS[id] = true
end
ns.WARRIOR_DEMO_SHOUT_NAME = ns.GetSpellInfo(1160) or "Demoralizing Shout"
-- Expose Armor (Rogue armor reduction finisher)
ns.ROGUE_EXPOSE_ARMOR_IDS = { [8647] = true, [8649] = true, [8650] = true, [11197] = true, [11198] = true, [26996] = true }
ns.ROGUE_EXPOSE_ARMOR_NAME = ns.GetSpellInfo(8647) or "Expose Armor"
ns.HUNTER_CAST_SPELLS = {
    [75] = true,    -- Auto Shot
    [2643] = true,  -- Multi-Shot rank 1
    [14288] = true, -- Multi-Shot rank 2
    [14289] = true, -- Multi-Shot rank 3
    [14290] = true, -- Multi-Shot rank 4
    [25294] = true, -- Multi-Shot rank 5
    [27021] = true, -- Multi-Shot rank 6
    [34120] = true, -- Steady Shot (TBC)
    [19434] = true, -- Aimed Shot rank 1
    [20900] = true, -- Aimed Shot rank 2
    [20901] = true, -- Aimed Shot rank 3
    [20902] = true, -- Aimed Shot rank 4
    [20903] = true, -- Aimed Shot rank 5
    [20904] = true, -- Aimed Shot rank 6
    [27065] = true  -- Aimed Shot rank 7
}

ns.HUNTER_CAST_SPELL_NAMES = {}
for spellId in pairs(ns.HUNTER_CAST_SPELLS) do
    local spellName = ns.GetSpellInfo(spellId)
    if spellName then
        ns.HUNTER_CAST_SPELL_NAMES[spellName] = true
    end
end
ns.HUNTER_CAST_SPELL_NAMES["Volley"] = true

ns.HUNTER_ACTUAL_CAST_SPELLS = {
    [34120] = true, -- Steady Shot (TBC)
    [19434] = true, -- Aimed Shot rank 1
    [20900] = true, -- Aimed Shot rank 2
    [20901] = true, -- Aimed Shot rank 3
    [20902] = true, -- Aimed Shot rank 4
    [20903] = true, -- Aimed Shot rank 5
    [20904] = true, -- Aimed Shot rank 6
    [27065] = true  -- Aimed Shot rank 7
}

ns.HUNTER_ACTUAL_CAST_SPELL_NAMES = {}
for spellId in pairs(ns.HUNTER_ACTUAL_CAST_SPELLS) do
    local spellName = ns.GetSpellInfo(spellId)
    if spellName then
        ns.HUNTER_ACTUAL_CAST_SPELL_NAMES[spellName] = true
    end
end
ns.HUNTER_ACTUAL_CAST_SPELL_NAMES["Volley"] = true

--- Check if a spell value corresponds to the Auto Shot spell.
--  Accepts both numeric IDs and localized spell names.
--  @param spellValue (number|string|nil) Spell ID or name to check
--  @return (boolean) true if the value matches Auto Shot
---@param spellValue SSTLuaValue?
---@return boolean
function ns.IsAutoShotSpell(spellValue)
    if spellValue == nil then
        return false
    end
    if type(spellValue) ~= "number" and type(spellValue) ~= "string" then
        return false
    end

    local spellId = tonumber(spellValue)
    if spellId and spellId == ns.AUTO_SHOT_ID then
        return true
    end
    return type(spellValue) == "string" and ns.AUTO_SHOT_NAMES[spellValue] == true
end

--- Check if a spell value corresponds to Steady Shot.
--  Additive match on the numeric ID, its string form and the localized name —
--  the same contract as ns.IsAutoShotSpell. Without the name branch a non-enUS
--  client whose payload carries no ID never registers the shot, and the
--  red-zone hold that depends on it never engages.
--  @param spellValue (number|string|nil) Spell ID or localized spell name
--  @return (boolean) true if the value matches Steady Shot
---@param spellValue SSTLuaValue?
---@return boolean
function ns.IsSteadyShotSpell(spellValue)
    if spellValue == nil then
        return false
    end
    if type(spellValue) ~= "number" and type(spellValue) ~= "string" then
        return false
    end

    local spellId = tonumber(spellValue)
    if spellId and spellId == ns.STEADY_SHOT_ID then
        return true
    end
    return type(spellValue) == "string" and ns.STEADY_SHOT_NAMES[spellValue] == true
end

--- Check if a spell value is a hunter casting spell (Auto Shot, Multi-Shot,
--  Steady Shot, Aimed Shot, or Volley). Accepts IDs and names.
--  @param spellValue (number|string|nil) Spell ID or name
--  @return (boolean) true if the value is a hunter cast spell
--  @see ns.IsAutoShotSpell
---@param spellValue SSTLuaValue?
---@return boolean
function ns.IsHunterCastSpell(spellValue)
    if spellValue == nil then
        return false
    end
    if type(spellValue) ~= "number" and type(spellValue) ~= "string" then
        return false
    end

    local spellId = tonumber(spellValue)
    return (ns.HUNTER_CAST_SPELLS[spellValue] == true or (spellId and ns.HUNTER_CAST_SPELLS[spellId] == true)
        or ns.HUNTER_CAST_SPELL_NAMES[spellValue] == true)
end

--- Check if a spell value is a hunter actual cast spell (Steady Shot,
--  Aimed Shot, or Volley — excludes Auto Shot and Multi-Shot).
--  @param spellValue (number|string|nil) Spell ID or name
--  @return (boolean) true if the value is an actual cast spell
---@param spellValue SSTLuaValue?
---@return boolean
function ns.IsHunterActualCastSpell(spellValue)
    if spellValue == nil then
        return false
    end
    if type(spellValue) ~= "number" and type(spellValue) ~= "string" then
        return false
    end

    local spellId = tonumber(spellValue)
    return (ns.HUNTER_ACTUAL_CAST_SPELLS[spellValue] == true or (spellId
        and ns.HUNTER_ACTUAL_CAST_SPELLS[spellId] == true) or ns.HUNTER_ACTUAL_CAST_SPELL_NAMES[spellValue] == true)
end

-- ============================================================
-- Multi-Shot detection (TBC instant-shot hidden window)
-- ============================================================
-- Multi-Shot is instant in TBC (0 cast time) but has a ~0.5s hidden
-- shot-firing window identical to Auto Shot's, during which the next
-- Auto Shot is delayed. Treat it as a first-class spell with dedicated
-- detection, label, and clip-safety tinting.

ns.MULTI_SHOT_IDS = {
    [2643] = true,  -- Multi-Shot rank 1
    [14288] = true, -- Multi-Shot rank 2
    [14289] = true, -- Multi-Shot rank 3
    [14290] = true, -- Multi-Shot rank 4
    [25294] = true, -- Multi-Shot rank 5 (TBC)
    [27021] = true  -- Multi-Shot rank 6 (TBC)
}

ns.MULTI_SHOT_NAMES = {}
for spellId in pairs(ns.MULTI_SHOT_IDS) do
    local spellName = ns.GetSpellInfo(spellId)
    if spellName then
        ns.MULTI_SHOT_NAMES[spellName] = true
    end
end

--- Check if a spell value is Multi-Shot (all TBC ranks).
--  Accepts numeric IDs and localized names.
--  @param spellValue (number|string|nil) Spell ID or name
--  @return (boolean) true if the value is Multi-Shot
---@param spellValue SSTLuaValue?
---@return boolean
function ns.IsMultiShotSpell(spellValue)
    if spellValue == nil then
        return false
    end
    if type(spellValue) ~= "number" and type(spellValue) ~= "string" then
        return false
    end

    local spellId = tonumber(spellValue)
    return (ns.MULTI_SHOT_IDS[spellValue] == true or (spellId and ns.MULTI_SHOT_IDS[spellId] == true)
        or ns.MULTI_SHOT_NAMES[spellValue] == true)
end

-- Paladin seal spell IDs used for UnitAura-aware breakpoint logic.
-- The lookup prefers verified TBC/Classic spell IDs and also keeps literal
-- seal names so aura detection stays resilient across rank gaps and client
-- spell-ID availability.
ns.PALADIN_SEAL_FAMILIES = {
    COMMAND = {
        label = "Seal of Command",
        ids = { 20375, 20915, 20918, 20919, 20920, 27170 },
        names = { "Seal of Command" }
    },
    CORRUPTION = {
        label = "Seal of Corruption",
        ids = { 348704 },
        names = { "Seal of Corruption" }
    },
    BLOOD = {
        label = "Seal of Blood",
        ids = { 31892 },
        names = { "Seal of Blood" }
    },
    MARTYR = {
        label = "Seal of the Martyr",
        ids = { 348700 },
        names = { "Seal of the Martyr" }
    },
    VENGEANCE = {
        label = "Seal of Vengeance",
        ids = { 31801 },
        names = { "Seal of Vengeance" }
    },
    JUSTICE = {
        label = "Seal of Justice",
        ids = { 20165, 31895 },
        names = { "Seal of Justice" }
    },
    WISDOM = {
        label = "Seal of Wisdom",
        ids = { 20166, 20356, 20357, 27166 },
        names = { "Seal of Wisdom" }
    },
    RIGHTEOUSNESS = {
        label = "Seal of Righteousness",
        ids = { 20154, 20287, 20288, 20289, 20290, 20291, 20292, 20293, 27155 },
        names = { "Seal of Righteousness" }
    },
    LIGHT = {
        label = "Seal of Light",
        ids = { 20166, 20347, 20348, 20349, 27160 },
        names = { "Seal of Light" }
    },
    CRUSADER = {
        label = "Seal of the Crusader",
        ids = { 21082, 20162, 20305, 20306, 20307, 20308, 27158 },
        names = { "Seal of the Crusader" }
    }
}

ns.PALADIN_SEAL_LOOKUP = {}
ns.PALADIN_SEAL_NAME_LOOKUP = {}
-- Twist families identify which active seal should trigger the end-of-swing
-- twist zone and reseal marker. You can twist FROM Command or Righteousness,
-- and when Blood/Martyr is active you're mid-cycle and still need the zone
-- to time the next Command → Blood resequence.
ns.PALADIN_SEAL_TWIST_FAMILIES = {
    COMMAND = true,       -- twist to Blood/Martyr in 0.4s window
    RIGHTEOUSNESS = true, -- twist to Command in 0.4s window
    BLOOD = true,         -- mid-cycle: reseal Command at GCD, Blood at window
    MARTYR = true         -- mid-cycle: reseal at GCD, twist at window
}

-- PALADIN_JUDGEMENT_SPELLS: spell IDs for the Judgement ability.
-- These are the spells cast when a paladin presses Judgement.
-- The actual effect depends on the currently active seal.
ns.PALADIN_JUDGEMENT_SPELLS = {}
for _, id in ipairs({ 20271, 20272, 34413, 54158 }) do
    ns.PALADIN_JUDGEMENT_SPELLS[id] = true
end
ns.PALADIN_JUDGEMENT_COOLDOWN = 10 -- base CD in seconds; talents reduce it

ns.PALADIN_SEAL_FAMILY_ORDER = {
    "COMMAND", "CORRUPTION", "BLOOD", "MARTYR", "VENGEANCE", "JUSTICE", "WISDOM", "RIGHTEOUSNESS", "LIGHT", "CRUSADER"
}

for _, familyKey in ipairs(ns.PALADIN_SEAL_FAMILY_ORDER) do
    local family = ns.PALADIN_SEAL_FAMILIES[familyKey]
    if family then
        for _, spellName in ipairs(family.names or {}) do
            if not ns.PALADIN_SEAL_NAME_LOOKUP[spellName] then
                ns.PALADIN_SEAL_NAME_LOOKUP[spellName] = familyKey
            end
            local localizedName = ns.GetSpellInfo and ns.GetSpellInfo(spellName)
            if localizedName and not ns.PALADIN_SEAL_NAME_LOOKUP[localizedName] then
                ns.PALADIN_SEAL_NAME_LOOKUP[localizedName] = familyKey
            end
        end

        for _, spellId in ipairs(family.ids) do
            if not ns.PALADIN_SEAL_LOOKUP[spellId] then
                ns.PALADIN_SEAL_LOOKUP[spellId] = familyKey
            end

            local spellName = ns.GetSpellInfo and ns.GetSpellInfo(spellId)
            if spellName and not ns.PALADIN_SEAL_NAME_LOOKUP[spellName] then
                ns.PALADIN_SEAL_NAME_LOOKUP[spellName] = familyKey
            end
        end
    end
end

---@param spellId integer?
---@return string?
function ns.GetPaladinSealFamilyBySpellId(spellId)
    if not spellId then
        return nil
    end
    return ns.PALADIN_SEAL_LOOKUP and ns.PALADIN_SEAL_LOOKUP[spellId] or nil
end

---@param auraName string?
---@return string?
function ns.GetPaladinSealFamilyByAuraName(auraName)
    if not auraName then
        return nil
    end
    return ns.PALADIN_SEAL_NAME_LOOKUP and ns.PALADIN_SEAL_NAME_LOOKUP[auraName] or nil
end

-- Per-seal static color map (used for seal-based MH bar tinting)
-- These are defaults; user can override per-seal in SavedVariables.
ns.PALADIN_SEAL_COLORS = {
    COMMAND = { r = 1.00, g = 0.85, b = 0.00, a = 1 },
    BLOOD = { r = 0.80, g = 0.10, b = 0.10, a = 1 },
    MARTYR = { r = 0.50, g = 0.30, b = 0.90, a = 1 },
    VENGEANCE = { r = 1.00, g = 0.60, b = 0.10, a = 1 },
    CORRUPTION = { r = 0.85, g = 0.20, b = 0.60, a = 1 },
    JUSTICE = { r = 0.60, g = 0.60, b = 0.60, a = 1 },
    WISDOM = { r = 0.30, g = 0.50, b = 1.00, a = 1 },
    RIGHTEOUSNESS = { r = 1.00, g = 0.95, b = 0.70, a = 1 },
    LIGHT = { r = 0.20, g = 0.80, b = 0.30, a = 1 },
    CRUSADER = { r = 0.60, g = 0.80, b = 1.00, a = 1 }
}

-- PALADIN_SEAL_COLOR_KEYS: list of color keys under DB_DEFAULTS.colors for per-seal customization.
ns.PALADIN_SEAL_COLOR_KEYS = {}
for familyKey in pairs(ns.PALADIN_SEAL_COLORS) do
    ns.PALADIN_SEAL_COLOR_KEYS[#ns.PALADIN_SEAL_COLOR_KEYS + 1] = "sealColor" .. familyKey
end
table.sort(ns.PALADIN_SEAL_COLOR_KEYS)

-- Next-Melee-Attack abilities stay separated by class. Landed-hit reset
-- detection is handled in the state module against the active class table.

---@param lookup table<number|string, boolean>
local function addSpellNamesToLookup(lookup)
    if type(ns.GetSpellInfo) ~= "function" then
        return
    end

    ---@type string[]
    local names = {}
    for spellId in pairs(lookup) do
        if type(spellId) == "number" then
            local spellName = ns.GetSpellInfo(spellId)
            if spellName then
                names[#names + 1] = spellName
            end
        end
    end

    for _, spellName in ipairs(names) do
        lookup[spellName] = true
    end
end

-- Heroic Strike (Warrior)
ns.WARRIOR_HEROIC_STRIKE_SPELLS = {}
for _, id in ipairs({ 78, 284, 285, 1608, 11564, 11565, 11566, 11567, 25286, 29707, 30324 }) do
    ns.WARRIOR_HEROIC_STRIKE_SPELLS[id] = true
end

-- Cleave (Warrior)
ns.WARRIOR_CLEAVE_SPELLS = {}
for _, id in ipairs({ 845, 7369, 11608, 11609, 20569, 25231 }) do
    ns.WARRIOR_CLEAVE_SPELLS[id] = true
end

-- Maul (Druid — Bear)
ns.DRUID_MAUL_SPELLS = {}
for _, id in ipairs({ 6807, 6808, 6809, 8972, 9745, 9880, 9881, 26996, 48479, 48480 }) do
    ns.DRUID_MAUL_SPELLS[id] = true
end

-- Raptor Strike (Hunter)
ns.HUNTER_RAPTOR_STRIKE_SPELLS = {}
for _, id in ipairs({ 2973, 14260, 14261, 14262, 14263, 14264, 14265, 14266, 27014 }) do
    ns.HUNTER_RAPTOR_STRIKE_SPELLS[id] = true
end

-- Spell-ID rules adapted from the reference swingtimer library.
-- RESET_SWING_SPELLS: casts that should reset melee/ranged swing flow.
-- Registered with BOTH numeric IDs and localized names so lookups work on
-- Classic Era (ID-based CLEU) and TBC Anniversary (name-based CLEU).
ns.RESET_SWING_SPELLS = {}
---@param ids number[]
local function registerResetSwingSpells(ids)
    for _, id in ipairs(ids) do
        ns.RESET_SWING_SPELLS[id] = true
        local name = ns.GetSpellInfo(id)
        if name then
            ns.RESET_SWING_SPELLS[name] = true
        end
    end
end

registerResetSwingSpells({
    16589,
    2645,
    51533,
    2764,
    3018,
    5384,
    5019,
    20066, -- Repentance
    853,
    5588,
    5589,
    10308, -- Hammer of Justice (TBC ranks 1-4)
    2812,
    10318,
    27139 -- Holy Wrath (TBC ranks 1-3)
})

-- NO_RESET_SWING_SPELLS: casts that should not reset swing state.
ns.NO_RESET_SWING_SPELLS = {}
---@param ids number[]
local function registerNoResetSwingSpells(ids)
    for _, id in ipairs(ids) do
        ns.NO_RESET_SWING_SPELLS[id] = true
        local name = ns.GetSpellInfo(id)
        if name then
            ns.NO_RESET_SWING_SPELLS[name] = true
        end
    end
end

registerNoResetSwingSpells({
    30310,
    30311,
    23063,
    4054,
    4064,
    4061,
    8331,
    4065,
    4066,
    4062,
    4067,
    4068,
    23000,
    12421,
    4069,
    12562,
    12543,
    19769,
    19784,
    19821,
    34120,
    27022,
    2643,
    14288,
    14289,
    14290,
    25294,
    27021,
    19434,
    20900,
    20901,
    20902,
    20903,
    20904,
    27065
})

-- PAUSE_SWING_SPELLS: casts that should pause and then resume swing timing.
-- Slam uses the pause/extend path rather than a hard MH reset.
ns.PAUSE_SWING_SPELLS = {}
for _, id in ipairs({ 1464, 8820, 11604, 11605, 25241, 25242 }) do
    ns.PAUSE_SWING_SPELLS[id] = true
    local name = ns.GetSpellInfo(id)
    if name then
        ns.PAUSE_SWING_SPELLS[name] = true
    end
end

-- RESET_RANGED_SWING_SPELLS: landed spell effects that should restart ranged.
ns.RESET_RANGED_SWING_SPELLS = {}
for _, id in ipairs({ 14295, 11925, 11951 }) do
    ns.RESET_RANGED_SWING_SPELLS[id] = true
    local name = ns.GetSpellInfo(id)
    if name then
        ns.RESET_RANGED_SWING_SPELLS[name] = true
    end
end

addSpellNamesToLookup(ns.PALADIN_JUDGEMENT_SPELLS)
addSpellNamesToLookup(ns.WARRIOR_HEROIC_STRIKE_SPELLS)
addSpellNamesToLookup(ns.WARRIOR_CLEAVE_SPELLS)
addSpellNamesToLookup(ns.DRUID_MAUL_SPELLS)
addSpellNamesToLookup(ns.HUNTER_RAPTOR_STRIKE_SPELLS)
addSpellNamesToLookup(ns.RESET_SWING_SPELLS)
addSpellNamesToLookup(ns.NO_RESET_SWING_SPELLS)
addSpellNamesToLookup(ns.PAUSE_SWING_SPELLS)
addSpellNamesToLookup(ns.RESET_RANGED_SWING_SPELLS)
addSpellNamesToLookup(ns.WARRIOR_THUNDER_CLAP_IDS)
addSpellNamesToLookup(ns.WARRIOR_DEMO_SHOUT_IDS)

-- Druid form aura IDs (trigger MH timer reset on apply)
ns.DRUID_FORM_IDS = {
    [768] = "Cat",       -- Cat Form
    [5487] = "Bear",     -- Bear Form
    [9634] = "DireBear", -- Dire Bear Form
    [24858] = "Moonkin"  -- Moonkin Form (TBC)
}

-- Druid form bar colors (form ID -> color). Uses GetShapeshiftForm() return values.
ns.DRUID_FORM_COLORS = {
    [0] = nil,                              -- No form / Caster -> keep default
    [1] = { r = 0.80, g = 0.15, b = 0.10 }, -- Bear / Dire Bear -> red
    [2] = { r = 0.90, g = 0.70, b = 0.10 }, -- Cat -> gold/orange
    [4] = { r = 0.30, g = 0.55, b = 0.90 }  -- Moonkin -> blue
}

-- Shaman weaving spell groups.
-- IDs are listed from low rank to high rank; runtime selection resolves the
-- highest known rank for the active character.
ns.WEAVE_SPELL_FAMILY_COLORS = {
    LB = { r = 0.45, g = 0.75, b = 1.00, a = 1 },  -- light blue
    CL = { r = 0.15, g = 0.45, b = 0.95, a = 1 },  -- dark blue
    HW = { r = 0.25, g = 0.90, b = 0.35, a = 1 },  -- green
    LHW = { r = 0.55, g = 1.00, b = 0.55, a = 1 }, -- light green
    CH = { r = 1.00, g = 0.90, b = 0.20, a = 1 }   -- yellow
}

ns.WEAVE_SPELL_GROUPS = {
    {
        abbrev = "LB",
        label = "Lightning Bolt",
        ids = { 403, 529, 548, 915, 943, 6041, 10391, 10392, 15207, 15208, 25448, 25449 }
    },
    { abbrev = "CL",  label = "Chain Lightning",     ids = { 421, 930, 2860, 10605, 25439, 25442 } },
    {
        abbrev = "HW",
        label = "Healing Wave",
        ids = { 331, 332, 547, 913, 939, 959, 8005, 10395, 10396, 25357, 25391, 25396 }
    },
    { abbrev = "LHW", label = "Lesser Healing Wave", ids = { 8004, 8008, 8010, 10466, 10467, 10468, 25420 } },
    { abbrev = "CH",  label = "Chain Heal",          ids = { 1064, 10622, 10623, 25422, 25423 } }
}

-- ============================================================
-- Class configuration
-- ============================================================
-- Determines which bars to create and which events to register.
ns.CLASS_CONFIG = {
    HUNTER = { ranged = true, melee = true, dualWield = false, hunterCastBar = true },
    WARRIOR = { ranged = false, melee = true, dualWield = true },
    ROGUE = { ranged = false, melee = true, dualWield = true },
    PALADIN = { ranged = false, melee = true, dualWield = false },
    SHAMAN = { ranged = false, melee = true, dualWield = true },
    DRUID = { ranged = false, melee = true, dualWield = false },
    MAGE = { ranged = false, melee = false, dualWield = false },
    PRIEST = { ranged = false, melee = false, dualWield = false },
    WARLOCK = { ranged = false, melee = false, dualWield = false }
}

-- ============================================================
-- Class Utility spells (long buffs: shouts, blessings, party buffs)
-- ============================================================
-- ONE list drives both surfaces: the Classic scan row (ClassMods generic
-- utility context) and the Forever native utility container (7200s cap).
-- These are long/timed class buffs that must NEVER sit in the short proc
-- rows: Battle/Commanding Shout, blessings, Mark of the Wild, Thorns,
-- caster self-buffs. Entries the Forever stance slot already owns
-- (Hunter Aspects, Shaman Shields) are flagged foreverExclude so the
-- native container does not double-show them; the Classic row has no
-- stance slot, so it still paints them there.
-- Entry shape matches the tracked-icon engine:
--   { spellId = <base>, name = <localized name>, label = <short>,
--     altSpellIds = { [rankId] = true, ... }, foreverExclude = <bool?> }
-- Forever-only rank IDs are harmless no-ops on Classic scans (and vice
-- versa); caster ladder IDs are best-effort pending in-client verification.
ns.CLASS_UTILITY_SPELLS = {
    WARRIOR = {
        {
            spellId = 6673,
            name = "Battle Shout",
            label = "BS",
            altSpellIds = { [5242] = true, [6192] = true, [6193] = true, [11549] = true, [11550] = true, [11551] = true, [25289] = true, [30357] = true }
        },
        {
            spellId = 469,
            name = "Commanding Shout",
            label = "CS",
            altSpellIds = { [470] = true, [474] = true, [475] = true, [676] = true, [3411] = true, [11752] = true, [12964] = true, [12965] = true, [20480] = true, [20481] = true, [25261] = true, [25264] = true, [47440] = true, [403215] = true }
        },
        { spellId = 1328548, name = "Oath of Light", label = "OATH" },
    },
    PALADIN = {
        {
            spellId = 19740,
            name = "Blessing of Might",
            label = "BOM",
            altSpellIds = { [19834] = true, [19835] = true, [19836] = true, [19837] = true, [19838] = true, [25291] = true, [25782] = true, [25916] = true }
        },
        {
            spellId = 19742,
            name = "Blessing of Wisdom",
            label = "BOW",
            altSpellIds = { [19850] = true, [19853] = true, [19854] = true, [25290] = true, [25894] = true, [25918] = true }
        },
        {
            spellId = 20217,
            name = "Blessing of Kings",
            label = "BOK",
            altSpellIds = { [25898] = true }
        },
        {
            spellId = 1038,
            name = "Blessing of Salvation",
            label = "BOS",
            altSpellIds = { [25895] = true }
        },
        {
            spellId = 20911,
            name = "Blessing of Sanctuary",
            label = "BOSAN",
            altSpellIds = { [20912] = true, [20913] = true, [20914] = true, [25899] = true, [27168] = true, [27169] = true }
        },
        {
            spellId = 19977,
            name = "Blessing of Light",
            label = "BOL",
            altSpellIds = { [19978] = true, [19979] = true, [25890] = true, [27144] = true, [27145] = true }
        },
        {
            spellId = 25780,
            name = "Righteous Fury",
            label = "RF",
            altSpellIds = { [407627] = true }
        },
        {
            spellId = 7294,
            name = "Retribution Aura",
            label = "RET",
            altSpellIds = { [8990] = true, [10298] = true, [10299] = true, [10300] = true, [10301] = true, [13008] = true }
        },
        { spellId = 1328548, name = "Oath of Light", label = "OATH" },
    },
    DRUID = {
        {
            spellId = 1126,
            name = "Mark of the Wild",
            label = "MOTW",
            altSpellIds = { [5232] = true, [5234] = true, [6756] = true, [8907] = true, [9884] = true, [9885] = true, [21849] = true, [21850] = true }
        },
        {
            spellId = 467,
            name = "Thorns",
            label = "THORNS",
            altSpellIds = { [782] = true, [1075] = true, [8914] = true, [9756] = true, [9910] = true }
        },
        { spellId = 16864, name = "Omen of Clarity", label = "OOC" },
    },
    HUNTER = {
        {
            spellId = 13165,
            name = "Aspect of the Hawk",
            label = "HAWK",
            altSpellIds = { [14318] = true, [14319] = true, [14320] = true, [14321] = true, [14322] = true, [25296] = true, [27044] = true }
        },
        {
            spellId = 61846,
            name = "Aspect of the Dragonhawk",
            label = "DHAWK",
            altSpellIds = { [61847] = true }
        },
        { spellId = 82661, name = "Aspect of the Fox",     label = "FOX" },
        { spellId = 13163, name = "Aspect of the Monkey",  label = "MONK" },
        { spellId = 5118,  name = "Aspect of the Cheetah", label = "CHEE" },
        { spellId = 13159, name = "Aspect of the Pack",    label = "PACK" },
        {
            spellId = 20043,
            name = "Aspect of the Wild",
            label = "WILD",
            altSpellIds = { [20190] = true, [27045] = true, [49071] = true }
        },
        {
            spellId = 13161,
            name = "Aspect of the Beast",
            label = "BEAST",
            altSpellIds = { [13171] = true, [1299445] = true, [1299446] = true, [1299447] = true }
        },
        { spellId = 34074, name = "Aspect of the Viper", label = "VIPER" },
        { spellId = 19506, name = "Trueshot Aura",       label = "TS" },
        -- Feign Death: 360s owner aura (SwedgeTimer long-buff list parity);
        -- paints on both the Classic scan row and the Forever utility container.
        { spellId = 5384,  name = "Feign Death",         label = "FD" },
    },
    SHAMAN = {
        {
            spellId = 324,
            name = "Lightning Shield",
            label = "LS",
            altSpellIds = { [325] = true, [905] = true, [945] = true, [8134] = true, [10431] = true, [10432] = true }
        },
        { spellId = 52127, name = "Water Shield", label = "WS" },
    },
    PRIEST = {
        {
            spellId = 588,
            name = "Inner Fire",
            label = "IF",
            altSpellIds = { [34430] = true, [34433] = true, [1006] = true, [10952] = true, [10953] = true, [10954] = true, [10955] = true, [10956] = true, [10957] = true, [10958] = true, [10959] = true }
        },
        {
            spellId = 1243,
            name = "Power Word: Fortitude",
            label = "FORT",
            altSpellIds = {
                [1244] = true,
                [9750] = true,
                [10707] = true,
                [10708] = true,
                [10709] = true,
                [10710] = true,
                [10711] = true,
                [10712] = true,
                [10713] = true,
                [10714] = true,
                [10715] = true,
                [10716] = true,
                [10717] = true,
                [10718] = true,
                [10719] = true,
                [10938] = true,
                [25389] = true,
                [25390] = true,
                [25391] = true,
                [25392] = true,
                [25393] = true,
                [25394] = true,
                [25395] = true,
            }
        },
        {
            spellId = 14752,
            name = "Divine Spirit",
            label = "SPIRIT",
            altSpellIds = { [14818] = true, [14819] = true, [25312] = true, [27681] = true, [27841] = true }
        },
        {
            spellId = 976,
            name = "Shadow Protection",
            label = "SP",
            altSpellIds = { [10957] = true, [10958] = true, [25433] = true, [27683] = true, [39374] = true }
        },
        { spellId = 15473, name = "Shadowform", label = "SHAD" },
    },
    MAGE = {
        {
            spellId = 1459,
            name = "Arcane Intellect",
            label = "AI",
            altSpellIds = { [1460] = true, [1461] = true, [10156] = true, [10157] = true, [23028] = true, [27126] = true, [27127] = true }
        },
        {
            spellId = 168,
            name = "Frost Armor",
            label = "FROST",
            altSpellIds = { [7302] = true, [7320] = true, [10219] = true, [10220] = true, [27124] = true, [27125] = true }
        },
        {
            spellId = 7307,
            name = "Ice Armor",
            label = "ICE",
            altSpellIds = { [10219] = true, [10220] = true, [27124] = true, [27125] = true }
        },
        {
            spellId = 6117,
            name = "Mage Armor",
            label = "MAGE",
            altSpellIds = { [22782] = true, [22783] = true, [22784] = true }
        },
        {
            spellId = 30482,
            name = "Molten Armor",
            label = "MOLTEN",
            altSpellIds = { [30483] = true, [30484] = true, [30485] = true }
        },
    },
    WARLOCK = {
        {
            spellId = 696,
            name = "Demon Skin",
            label = "DSKIN",
            altSpellIds = {
                [699] = true,
                [702] = true,
                [705] = true,
                [10843] = true,
                [10844] = true,
                [10845] = true,
                [10846] = true,
                [10847] = true,
                [10848] = true,
                [10849] = true,
                [10850] = true,
                [10851] = true,
                [10852] = true,
                [10853] = true,
                [10854] = true,
                [10855] = true,
                [10856] = true,
                [25328] = true,
                [25329] = true,
            }
        },
        {
            spellId = 687,
            name = "Demon Armor",
            label = "DARMOR",
            altSpellIds = {
                [7060] = true,
                [7644] = true,
                [7980] = true,
                [10860] = true,
                [10861] = true,
                [10862] = true,
                [10863] = true,
                [10864] = true,
                [11735] = true,
                [11736] = true,
                [11737] = true,
                [11738] = true,
                [18660] = true,
                [18661] = true,
                [18662] = true,
                [18663] = true,
                [25227] = true,
                [25228] = true,
                [25229] = true,
                [25230] = true,
                [25231] = true,
            }
        },
        {
            spellId = 9782,
            name = "Fel Armor",
            label = "FEL",
            altSpellIds = { [18501] = true, [18502] = true, [18503] = true, [18504] = true, [18505] = true, [18506] = true, [25234] = true, [25235] = true, [25236] = true, [25237] = true, [25238] = true, [25239] = true, [25240] = true }
        },
    },
    DEATHKNIGHT = {
        { spellId = 48263, name = "Frost Presence",  label = "FROST" },
        { spellId = 48266, name = "Blood Presence",  label = "BLOOD" },
        { spellId = 48265, name = "Unholy Presence", label = "UNHOLY" },
    },
}

-- ============================================================
-- SavedVariables defaults
-- ============================================================
ns.DB_DEFAULTS = {
    version = 77, -- keep in lockstep with ns.DB_CURRENT_VERSION (SuperSwingTimer_Migrations.lua)
    showMH = true,
    showOH = true,
    showGlowEffects = true,
    showRanged = true,
    showHunterRangeHelper = true,
    showEnemy = true,
    showRogueSinisterAssist = true,
    showRogueEnergyTick = true,
    showRogueComboPoints = true,
    showDruidComboPoints = true,
    comboPointStyle = "segments",
    showUtilityIcons = true,
    utilityIconSize = 25,
    utilityIconsHidden = {},
    foreverAuraIconSpacing = 3,
    showEnchantIcons = true,
    showProcAlerts = true,
    showTotemIcons = true,
    showRoguePoolTint = true,
    showDruidShredCountdown = true,
    showBarEntryFade = false,
    showGenericCastBar = false,
    procAlertScale = 1,
    showDKRunes = true,
    showRogueSliceAndDice = true,
    showWeaveAssist = true,
    showPaladinSealColor = true,
    showPaladinSealLabel = true,
    showPaladinJudgementMarker = true,
    showPaladinTwistFlash = true,
    paladinTwistPaddingMode = "Dynamic",
    paladinTwistFixedPaddingMs = 0,
    showPaladinImpossibleTwist = true,
    showPaladinTwistGlow = true,
    paladinTwistLagMultiplier = 1.4,
    paladinTwistLagOffsetMs = 0,
    showPowerBar = true,
    powerBarHeight = 14,
    showWarriorRageBar = true,
    showDruidEnergyTickBar = true,
    showWarriorRageProtection = true,
    showWarriorShieldBlockBar = true,
    showSwingFlash = true,
    swingFlashDuration = 0.15,
    hideBlizzardSwingBars = true,
    showForeverDebuffIcons = true,
    showForeverStanceIcon = true,
    showForeverAuraGlow = true,
    showGcdTicker = true,
    showRogueEnergyCountdown = true,
    -- Phase 2 defaults (v39→v40)
    showHunterRapidFireBar = true,
    showHunterBuffIcons = true,
    showWarriorFlurryCounter = true,
    showWarriorDeepWoundsBar = true,
    showDruidMangleBar = true,
    showDruidRipBar = true,
    showDruidRakeBar = true,
    showDruidBuffIcons = true,
    druidBuffIconSize = 30,
    showRogueRuptureBar = true,
    showHunterSerpentStingBar = true,
    showPaladinJudgementBar = true,
    showPaladinSealVengeanceBar = true,
    showRogueAdrenalineRushBar = true,
    showShamanWindfuryIcd = true,
    showShamanLightningTracker = true,
    showShamanFlameShockBar = true,
    showShamanBuffIcons = true,
    showWarriorBuffIcons = true,
    showPaladinBuffIcons = true,
    showRogueBuffIcons = true,
    showHunterWingClipBar = true,
    showHunterConcussionShotBar = true,
    showHunterImmolationTrapBar = true,
    showHunterExplosiveTrapBar = true,
    showHunterFreezingTrapBar = true,
    showHunterFrostTrapBar = true,
    showHunterTrapBar = true,
    showTrapUtilityIcons = true,
    hunterDeadzoneSound = false,
    showWarriorSunderArmorBar = true,
    showRogueExposeArmorBar = true,
    -- Off by default: SuperSwingTimer.lua's post-migration pass enforces
    -- "false unless explicitly true" (a custom per-bar color is the shipped
    -- look). Keep this table in agreement so ResetConfigDefaults cannot flip
    -- it behind the toggle's back.
    useClassColors = false,
    weaveSpellFamilies = {

        LB = true,
        CL = true,
        HW = true,
        LHW = true,
        CH = true
    },
    indicatorBlendMode = "ADD",
    barWidth = 240,
    barHeight = 15,
    hunterCastBarHeight = 15,
    rogueSliceAndDiceBarHeight = 4,
    rogueEnergyTickBarWidth = 4,
    druidEnergyTickBarWidth = 4,
    warriorShieldBlockBarHeight = 4,
    hunterRapidFireBarHeight = 4,
    hunterRangeHelperWidth = 7,
    hunterBuffIconSize = 30,
    shamanBuffIconSize = 30,
    warriorBuffIconSize = 30,
    rogueBuffIconSize = 30,
    paladinBuffIconSize = 30,
    foreverDebuffIconSize = 30,
    rogueAdrenalineRushBarHeight = 4,
    shamanLightningTrackerGap = 6,
    -- Global scale multiplier (0.5x–3.0x): proportionally scales all bars, icons, and fonts
    globalScale = 1.0,
    barTexture = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\Wglass.tga",
    rangedBarTexture = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\Wglass.tga",
    barTextureLayer = "ARTWORK",
    sparkTexture = "Interface\\Buttons\\WHITE8X8",
    sparkTextureLayer = "OVERLAY",
    weaveSparkTexture = "Interface\\Buttons\\WHITE8X8",
    weaveSparkTextureLayer = "OVERLAY",
    weaveSparkWidth = 4,
    weaveSparkHeight = 15,
    weaveSparkAlpha = 0.95,
    sparkColor = { r = 1, g = 1, b = 1, a = 1 },
    weaveTriangleTopTexture = "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Arrow",
    weaveTriangleBottomTexture = "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Arrow",
    weaveTriangleTextureLayer = "OVERLAY",
    weaveTriangleSize = 6,
    weaveTriangleGap = 1,
    weaveTriangleAlpha = 1,
    weaveMarkerLayer = "OVERLAY",
    sparkWidth = 4,
    sparkHeight = 15,
    barBorderSize = 1,
    barBackgroundAlpha = 0.85,
    barBackgroundColor = { r = 0, g = 0, b = 0, a = 0.85 },
    barBorderColor = { r = 0, g = 0, b = 0, a = 1 },
    sparkAlpha = 1,
    showAdvanced = false,
    minimalMode = false,
    lockBars = true,
    showCooldownHud = true,
    cooldownHudAnchorMode = "below_power",
    cooldownHudIconSize = 25,
    cooldownHudMatchBarWidth = false,
    cooldownHudZoomIcons = true,
    cooldownHudBorderSize = 1,
    utilityIconSpacing = 3,
    cooldownHudIconSpacing = 0,
    cooldownHudGap = 4,
    cooldownHudMaxPerRow = 6,
    cooldownHudUtilityMaxPerRow = 6,
    cooldownHudSplitUtility = true,
    cooldownHudVisibility = "always",
    cooldownHudFontScale = 1,
    cooldownHudManaTint = true,
    cooldownHudRangeTint = true,
    showGCDMarkers = true,
    showPowerCostSeg = false,
    cooldownHudShowReady = true,
    cooldownHudShowGlow = true,
    cooldownHudGlowSeconds = 5,
    cooldownHudDesaturateOnCd = false,
    cooldownHudShowNumbers = true,
    cooldownHudShowCharges = true,
    cooldownHudHideOoc = false,
    cooldownHudOocAlpha = 0.75,
    cooldownHudShowCategories = {
        offensive = true,
        defensive = true,
        utility = true,
    },
    cooldownHudDisabledSpells = {},
    colors = {
        mh = { r = 0.25, g = 0.72, b = 1.00, a = 1 },
        oh = { r = 0.25, g = 0.72, b = 1.00, a = 1 },
        ranged = { r = 0.25, g = 0.72, b = 1.00, a = 1 },
        hunterCastBar = { r = 0.35, g = 0.65, b = 0.95, a = 1 },
        hunterRangeMelee = { r = 0.20, g = 0.85, b = 0.25, a = 1 },
        hunterRangeSweetSpot = { r = 0.98, g = 0.82, b = 0.18, a = 1 },
        hunterRangeRanged = { r = 0.20, g = 0.55, b = 1.00, a = 1 },
        hunterRangeOutOfRange = { r = 0.50, g = 0.50, b = 0.50, a = 1 },
        autoShotSafe = { r = 0.2, g = 0.78, b = 0.25, a = 0.4 },
        autoShotUnsafe = { r = 1, g = 0, b = 0, a = 0.4 },
        clipZone = { r = 1, g = 0, b = 0, a = 0.4 },
        clipSafe = { r = 0.2, g = 0.78, b = 0.25, a = 0.4 },
        enemy = { r = 1, g = 0, b = 0, a = 1 },
        rogueSinister = { r = 1, g = 0, b = 0, a = 0.35 },
        rogueEnergyTick = { r = 1.0, g = 0.82, b = 0.18, a = 1 },
        druidEnergyTick = { r = 1.0, g = 0.82, b = 0.18, a = 1 },
        rogueEnergyTotal = { r = 0.98, g = 0.90, b = 0.24, a = 0.9 },
        rogueComboPoints = { r = 1.0, g = 0.18, b = 0.12, a = 0.95 },
        druidComboPoints = { r = 1.0, g = 0.82, b = 0.18, a = 0.95 },
        rogueSliceAndDice = { r = 0.95, g = 0.82, b = 0.22, a = 0.95 },
        sealTwist = { r = 1, g = 0, b = 0, a = 0.35 },
        -- Per-seal colors for seal-based MH bar tinting.
        -- Keyed by seal family name (COMMAND, BLOOD, MARTYR, etc.)
        sealColorCOMMAND = { r = 1.00, g = 0.85, b = 0.00, a = 1 },
        sealColorBLOOD = { r = 0.80, g = 0.10, b = 0.10, a = 1 },
        sealColorMARTYR = { r = 0.50, g = 0.30, b = 0.90, a = 1 },
        sealColorVENGEANCE = { r = 1.00, g = 0.60, b = 0.10, a = 1 },
        sealColorCORRUPTION = { r = 0.85, g = 0.20, b = 0.60, a = 1 },
        sealColorJUSTICE = { r = 0.60, g = 0.60, b = 0.60, a = 1 },
        sealColorWISDOM = { r = 0.30, g = 0.50, b = 1.00, a = 1 },
        sealColorRIGHTEOUSNESS = { r = 1.00, g = 0.95, b = 0.70, a = 1 },
        sealColorLIGHT = { r = 0.20, g = 0.80, b = 0.30, a = 1 },
        sealColorCRUSADER = { r = 0.60, g = 0.80, b = 1.00, a = 1 },
        gcdTickerColor = { r = 0.30, g = 0.70, b = 1.00, a = 0.85 },
        warriorRageBarColor = { r = 0.80, g = 0.20, b = 0.10, a = 0.85 },
        shamanManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 },
        rogueEnergyBarColor = { r = 1.00, g = 0.82, b = 0.18, a = 0.85 },
        hunterManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 },
        druidManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 },
        paladinManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 },
        shieldBlockBar = { r = 0.20, g = 0.55, b = 1.00, a = 0.90 },
        ravageCue = { r = 1.00, g = 0.72, b = 0.16, a = 0.28 },
        gcdTicker = { r = 0.90, g = 0.90, b = 0.95, a = 0.70 },
        rogueEnergyText = { r = 1.0, g = 0.82, b = 0.18, a = 0.85 },
        rapidFireBar = { r = 0.15, g = 0.85, b = 0.45, a = 0.85 },
        flurryCounter = { r = 1.0, g = 0.75, b = 0.10, a = 1.0 },
        adrenalineRushBar = { r = 1.0, g = 0.40, b = 0.10, a = 0.85 },
        omenGlow = { r = 0.20, g = 1.0, b = 0.30, a = 0.80 },
        windfuryIcd = { r = 0.85, g = 0.45, b = 0.0, a = 0.80 },
        shamanLightningShield = { r = 0.25, g = 0.72, b = 1.0, a = 0.90 }
    },
    positions = {
        mh = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -120 },
        oh = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -145 },
        ranged = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -100 },
        enemy = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -50 },
        cooldownHud = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -165 },
        -- Group offsets are relative to the group's normal anchor (the CD HUD
        -- container for the utility split, the reference bar for the class
        -- utility row): 0,0 keeps the shipped layout byte-identical.
        utilityHud = { x = 0, y = 0 },
        classUtilityHud = { x = 0, y = 0 }
    },
    utilityHudLocked = true,
    classUtilityHudLocked = true,
    cooldownHudLocked = true
}

-- Shared font resolution for all class-mod overlay text, labels, and badges.
-- Resolves Blizzard's client-localized STANDARD_TEXT_FONT (e.g., Cyrillic, Korean, Chinese)
-- with fallback to "Fonts\FRIZQT__.TTF" on Western clients.
---@return string
function ns.GetDefaultFont()
    ---@type string?
    local standardFont = rawget(_G, "STANDARD_TEXT_FONT")
    if type(standardFont) == "string" and standardFont ~= "" then
        return standardFont
    end
    return "Fonts\\FRIZQT__.TTF"
end

ns.FONT_PATH = ns.GetDefaultFont()

ns.TEXTURE_LAYER_OPTIONS = {
    { label = "Background", value = "BACKGROUND" }, { label = "Border", value = "BORDER" },
    { label = "Artwork",    value = "ARTWORK" }, { label = "Overlay", value = "OVERLAY" },
    { label = "Highlight", value = "HIGHLIGHT" }
}

local function IsAddOnInstalled(addonKey)
    if type(GetAddOnInfo) ~= "function" then
        return true
    end

    return GetAddOnInfo(addonKey) ~= nil
end

---@param entry table?
---@return string
function ns.GetTextureBrowserDisplayCategory(entry)
    if not entry then
        return ""
    end

    local category = entry.category or ""
    local style = entry.style or ""

    if category == "WeakAuras" then
        if style == "bar" then
            return "WeakAuras / Bars"
        end
        return "WeakAuras / Shapes"
    elseif category == "SharedMedia" then
        return string.format("SharedMedia / %s", style ~= "" and style or "media")
    elseif category == "Platynator" then
        return string.format("Platynator / %s", style ~= "" and style or "preset")
    elseif category == "Blizzard" then
        return string.format("Blizzard / %s", style ~= "" and style or "fallback")
    end

    return category
end

ns.TEXTURE_LIBRARY = nil

---@return table[]
function ns.BuildTextureLibrary()
    local entries = {}
    local seen = {}

    ---@param category string
    ---@param label string
    ---@param path string?
    ---@param style string?
    ---@param usage string?
    local function addEntry(category, label, path, style, usage)
        if not path or path == "" or seen[path] then
            return
        end
        seen[path] = true
        entries[#entries + 1] = {
            category = category,
            style = style or category,
            usage = usage or "both",
            label = label,
            path = path
        }
    end

    local weakAurasInstalled = IsAddOnInstalled("WeakAuras")
    local platynatorInstalled = IsAddOnInstalled("Platynator")

    ---@type LibStub?
    local libStub = rawget(_G, "LibStub")
    ---@type SSTSharedMedia?
    local lsm = libStub and libStub("LibSharedMedia-3.0", true)
    if lsm and lsm.List and lsm.Fetch then
        for _, mediaType in ipairs({ "statusbar", "background", "border" }) do
            for _, name in ipairs(lsm:List(mediaType) or {}) do
                local usage = (mediaType == "statusbar") and "both" or "spark"
                addEntry("SharedMedia", name, lsm:Fetch(mediaType, name), mediaType, usage)
            end
        end
    end

    if weakAurasInstalled then
        local weakAurasShapeTextures = {
            { label = "Square Full White", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_FullWhite" },
            { label = "Target Indicator",  path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\target_indicator.tga" },
            {
                label = "Target Indicator Glow",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\target_indicator_glow.tga"
            },
            { label = "Triangle",        path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\triangle.tga" },
            { label = "Triangle Border", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\triangle-border.tga" },
            { label = "Triangle 45",     path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Triangle45.tga" },
            {
                label = "Square Alpha Gradient",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_AlphaGradient.tga"
            },
            { label = "Square White",  path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_White.tga" },
            {
                label = "Square White Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_White_Border.tga"
            },
            { label = "Square Smooth", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_Smooth.tga" },
            {
                label = "Square Smooth Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_Smooth_Border.tga"
            },
            {
                label = "Square Smooth Border 2",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_Smooth_Border2.tga"
            },
            { label = "Square Squirrel", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_Squirrel.tga" },
            {
                label = "Square Squirrel Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_Squirrel_Border.tga"
            },
            {
                label = "Circle Alpha Gradient In",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_AlphaGradient_In.tga"
            },
            {
                label = "Circle Alpha Gradient Out",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_AlphaGradient_Out.tga"
            },
            { label = "Circle Smooth",   path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_Smooth.tga" },
            { label = "Circle Smooth 2", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_Smooth2.tga" },
            {
                label = "Circle Smooth Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_Smooth_Border.tga"
            },
            { label = "Circle Squirrel", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_Squirrel.tga" },
            {
                label = "Circle Squirrel Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_Squirrel_Border.tga"
            },
            { label = "Circle White",    path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_White.tga" },
            {
                label = "Circle White Border",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Circle_White_Border.tga"
            },
            { label = "Ring 10px",       path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Ring_10px.tga" },
            { label = "Ring 20px",       path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Ring_20px.tga" },
            { label = "Ring 30px",       path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Ring_30px.tga" },
            { label = "Ring 40px",       path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Ring_40px.tga" },
            { label = "Trapezoid",       path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Trapezoid.tga" },
            { label = "Striped Texture", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\StripedTexture.tga" },
            { label = "Arrows Target",   path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\arrows_target.tga" },
            { label = "Targeting Mark",  path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\targeting-mark.tga" }
        }

        for _, texture in ipairs(weakAurasShapeTextures) do
            addEntry("WeakAuras", texture.label, texture.path, "shape", "spark")
        end

        local weakAurasBarTextures = {
            { label = "Statusbar Clean", path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Statusbar_Clean.blp" },
            {
                label = "Statusbar Stripes",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Statusbar_Stripes.blp"
            },
            {
                label = "Statusbar Stripes Thick",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Statusbar_Stripes_Thick.blp"
            },
            {
                label = "Statusbar Stripes Thin",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Statusbar_Stripes_Thin.blp"
            },
            { label = "Rainbow Bar",     path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\rainbowbar.tga" },
            { label = "Striped Bar",     path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\stripe-bar.tga" },
            {
                label = "Striped Rainbow Bar",
                path = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\stripe-rainbow-bar.tga"
            }
        }

        for _, texture in ipairs(weakAurasBarTextures) do
            addEntry("WeakAuras", texture.label, texture.path, "bar", "both")
        end
    end

    if platynatorInstalled then
        -- Texture packs from other installed addons can be good bar-skin sources.
        addEntry("Platynator", "GW2", "Interface\\AddOns\\Platynator\\Assets\\gw2.png", "preset", "both")
        addEntry("Platynator", "ToxiUI G2", "Interface\\AddOns\\Platynator\\Assets\\ToxiUI-g2.tga", "preset", "both")
    end

    addEntry("Blizzard", "Status Bar", "Interface\\TargetingFrame\\UI-StatusBar", "fallback", "both")
    addEntry("Blizzard", "Casting Spark", "Interface\\CastingBar\\UI-CastingBar-Spark", "fallback", "spark")
    addEntry("Blizzard", "Casting Shield", "Interface\\CastingBar\\UI-CastingBar-Shield", "fallback", "spark")
    addEntry("Blizzard", "Tooltip Background", "Interface\\Tooltips\\UI-Tooltip-Background", "fallback", "spark")
    addEntry("Blizzard", "Tooltip Border", "Interface\\Tooltips\\UI-Tooltip-Border", "fallback", "spark")
    addEntry("Blizzard", "Dialog Background", "Interface\\DialogFrame\\UI-DialogBox-Background", "fallback", "spark")
    addEntry(
        "Blizzard", "Dialog Dark Background", "Interface\\DialogFrame\\UI-DialogBox-Background-Dark", "fallback",
        "spark"
    )
    addEntry("Blizzard", "Dialog Border", "Interface\\DialogFrame\\UI-DialogBox-Border", "fallback", "spark")
    addEntry(
        "Blizzard", "Scroll Arrow Down", "Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Arrow", "fallback", "spark"
    )
    addEntry(
        "Blizzard", "Scroll Arrow Up", "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Arrow", "fallback", "spark"
    )
    addEntry("Blizzard", "White 8x8", "Interface\\Buttons\\WHITE8X8", "fallback", "both")

    table.sort(entries, function(a, b)
        if (a.category or "") ~= (b.category or "") then
            return (a.category or "") < (b.category or "")
        end
        if (a.label or "") ~= (b.label or "") then
            return (a.label or "") < (b.label or "")
        end
        return (a.path or "") < (b.path or "")
    end)

    ns.TEXTURE_LIBRARY = entries
    return entries
end

---@param texturePath (string|number)?
---@return string
function ns.GetTextureDisplayText(texturePath)
    if not texturePath or texturePath == "" then
        return "Select texture"
    end

    if texturePath == ns.DB_DEFAULTS.sparkTexture then
        return "Normal"
    end

    if texturePath == ns.DB_DEFAULTS.weaveSparkTexture then
        return "Target Indicator"
    end

    local displayFallback = tostring(texturePath)
    local library = ns.TEXTURE_LIBRARY or ns.BuildTextureLibrary()
    if library then
        for _, entry in ipairs(library) do
            if entry.path == texturePath then
                if entry.category and entry.label then
                    return string.format("%s / %s", entry.category, entry.label)
                end
                return entry.label or displayFallback
            end
        end
    end

    return displayFallback
end

---@param texturePath string?
---@return string
function ns.GetTextureSummaryText(texturePath)
    local textureLabel = ns.GetTextureDisplayText(texturePath)
    local barLabel = ns.GetTextureDisplayText(ns.GetBarTexture and ns.GetBarTexture() or nil)
    return string.format("%s | Bar: %s", textureLabel, barLabel)
end

---@alias SSTColor {r: number, g: number, b: number, a: number}
---@return SSTColor
function ns.GetPlayerClassColor()
    local class = ns.playerClass
    ---@type table<string, { r: number?, g: number?, b: number? }>?
    local classColors = rawget(_G, "RAID_CLASS_COLORS")
    ---@type { r: number?, g: number?, b: number? }?
    local color = class and classColors and classColors[class] or nil
    if color then
        return { r = color.r or 1, g = color.g or 1, b = color.b or 1, a = 1 }
    end

    return { r = 0.25, g = 0.72, b = 1.0, a = 1 }
end

---@param colorKey string
---@return SSTColor?
function ns.GetBarColor(colorKey)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    local useClassColors = db and db.useClassColors == true
    if useClassColors and (colorKey == "mh" or colorKey == "oh" or colorKey == "ranged") then
        local classColor = ns.GetPlayerClassColor()
        local alpha = 1
        if db and db.colors and db.colors[colorKey] and db.colors[colorKey].a ~= nil then
            alpha = db.colors[colorKey].a
        end
        return { r = classColor.r or 1, g = classColor.g or 1, b = classColor.b or 1, a = alpha }
    end

    local colors = db and db.colors
    if colors and colors[colorKey] then
        return colors[colorKey]
    end

    if colorKey == "clipZone" and colors and colors.autoShotUnsafe then
        return colors.autoShotUnsafe
    elseif colorKey == "autoShotUnsafe" and colors and colors.clipZone then
        return colors.clipZone
    elseif colorKey == "clipSafe" and colors and colors.autoShotSafe then
        return colors.autoShotSafe
    elseif colorKey == "autoShotSafe" and colors and colors.clipSafe then
        return colors.clipSafe
    end

    return ns.DB_DEFAULTS.colors and ns.DB_DEFAULTS.colors[colorKey] or nil
end

---@return number
function ns.GetBarWidth()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barWidth then
        return db.barWidth
    end
    return ns.BAR_WIDTH or ns.DB_DEFAULTS.barWidth
end

---@return number
function ns.GetBarHeight()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barHeight then
        return db.barHeight
    end
    return ns.BAR_HEIGHT or ns.DB_DEFAULTS.barHeight
end

---@return string
function ns.GetIndicatorBlendMode()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.indicatorBlendMode and db.indicatorBlendMode ~= "" then
        return db.indicatorBlendMode
    end
    return ns.DB_DEFAULTS.indicatorBlendMode
end

---@return string
function ns.GetBarTextureLayer()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barTextureLayer then
        return db.barTextureLayer
    end
    return ns.DB_DEFAULTS.barTextureLayer
end

---@return string
function ns.GetSparkTextureLayer()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkTextureLayer then
        return db.sparkTextureLayer
    end
    return ns.DB_DEFAULTS.sparkTextureLayer
end

-- ============================================================
-- Global Scale
-- ============================================================
-- Master scale multiplier (0.5x–3.0x) that proportionally adjusts
-- all bar dimensions, icon sizes, font sizes, sparks, borders,
-- and inter-element gaps relative to their saved/default base pixel values.
ns.GLOBAL_SCALE_MIN = 0.5
ns.GLOBAL_SCALE_MAX = 3.0
ns.GLOBAL_SCALE_STEP = 0.1

--- Read the current global scale multiplier from SavedVariables.
--  Clamped to [GLOBAL_SCALE_MIN, GLOBAL_SCALE_MAX]. Falls back to 1.0
--  (no scaling) if the DB key is missing, nil, or non-numeric.
--  @return (number) Scale factor between 0.5 and 3.0, always ≥ 0.5
--  @see ns.Scale
--  @usage local s = ns.GetGlobalScale()  -- e.g. 1.5 for 150% size
---@return number
function ns.GetGlobalScale()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    local scale = db and db.globalScale
    if type(scale) ~= "number" then
        return 1.0
    end
    if scale <= 0 then
        return 1.0
    end
    return math.max(ns.GLOBAL_SCALE_MIN, math.min(scale, ns.GLOBAL_SCALE_MAX))
end

--- Multiply a base pixel value by the current global scale, rounded to nearest int.
--- @param value number  The base pixel size (at 1.0× scale).
--- @return number  The scaled pixel size, min 1.
function ns.Scale(value)
    if type(value) ~= "number" then
        return value --[[@as number]]
    end
    return math.max(1, math.floor(value * ns.GetGlobalScale() + 0.5))
end

---@return string
function ns.GetWeaveSparkTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSparkTexture then
        return db.weaveSparkTexture
    end
    return ns.DB_DEFAULTS.weaveSparkTexture
end

---@return string
function ns.GetWeaveSparkLayer()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSparkTextureLayer then
        return db.weaveSparkTextureLayer
    end
    return ns.DB_DEFAULTS.weaveSparkTextureLayer
end

---@return string
function ns.GetWeaveTriangleTopTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleTopTexture then
        return db.weaveTriangleTopTexture
    end
    return ns.DB_DEFAULTS.weaveTriangleTopTexture
end

---@return string
function ns.GetWeaveTriangleBottomTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleBottomTexture then
        return db.weaveTriangleBottomTexture
    end
    return ns.DB_DEFAULTS.weaveTriangleBottomTexture
end

---@return string
function ns.GetWeaveTriangleLayer()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleTextureLayer then
        return db.weaveTriangleTextureLayer
    end
    return ns.DB_DEFAULTS.weaveTriangleTextureLayer
end

---@return string
function ns.GetWeaveMarkerLayer()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveMarkerLayer then
        return db.weaveMarkerLayer
    end
    return ns.DB_DEFAULTS.weaveMarkerLayer
end

-- Overlay textures live on a dedicated non-mouse frame above the bar, so the
-- requested draw layer can be preserved directly while still using a positive
-- sublayer to keep same-frame ordering predictable.
---@param requestedLayer string?
---@param barLayer string?
---@return string layer, integer subLayer
function ns.ResolveTextureLayerAboveBar(requestedLayer, barLayer)
    local layer = requestedLayer or "OVERLAY"
    return layer, 1
end

---@param texture table
---@param requestedLayer string?
---@param barLayer string?
function ns.SetTextureLayerAboveBar(texture, requestedLayer, barLayer)
    if texture and texture.SetDrawLayer then
        local layer, subLayer = ns.ResolveTextureLayerAboveBar(requestedLayer, barLayer)
        texture:SetDrawLayer(layer, subLayer)
    end
end

---@param abbrev string
---@return SSTColor?
function ns.GetWeaveFamilyColor(abbrev)
    return ns.WEAVE_SPELL_FAMILY_COLORS and ns.WEAVE_SPELL_FAMILY_COLORS[abbrev] or nil
end

---@param abbrev string
---@return boolean
function ns.GetWeaveFamilyEnabled(abbrev)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSpellFamilies and db.weaveSpellFamilies[abbrev] ~= nil then
        return db.weaveSpellFamilies[abbrev] == true
    end
    return ns.DB_DEFAULTS.weaveSpellFamilies and ns.DB_DEFAULTS.weaveSpellFamilies[abbrev] ~= false
end

---@param abbrev string
---@param enabled boolean
function ns.SetWeaveFamilyEnabled(abbrev, enabled)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if not db then
        return
    end

    db.weaveSpellFamilies = db.weaveSpellFamilies or {}
    db.weaveSpellFamilies[abbrev] = enabled == true

    if ns.weaveState then
        ns.weaveState.spellCatalogDirty = true
    end
end

---@return number
function ns.GetBarBackgroundAlpha()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barBackgroundColor and db.barBackgroundColor.a ~= nil then
        return db.barBackgroundColor.a
    end
    if db and db.barBackgroundAlpha ~= nil then
        return db.barBackgroundAlpha
    end
    return ns.DB_DEFAULTS.barBackgroundAlpha
end

---@return SSTColor?
function ns.GetBarBackgroundColor()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barBackgroundColor then
        return db.barBackgroundColor
    end
    return ns.DB_DEFAULTS.barBackgroundColor
end

---@return number
function ns.GetBarBorderSize()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barBorderSize ~= nil then
        return db.barBorderSize
    end
    return ns.DB_DEFAULTS.barBorderSize
end

---@return SSTColor?
function ns.GetBarBorderColor()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barBorderColor then
        return db.barBorderColor
    end
    return ns.DB_DEFAULTS.barBorderColor
end

---@return number
function ns.GetSparkAlpha()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkColor and db.sparkColor.a ~= nil then
        return db.sparkColor.a
    end
    if db and db.sparkAlpha ~= nil then
        return db.sparkAlpha
    end
    return ns.DB_DEFAULTS.sparkAlpha
end

---@return SSTColor
function ns.GetSparkColor()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkColor then
        return db.sparkColor
    end
    return ns.DB_DEFAULTS.sparkColor
end

---@return boolean?
function ns.IsMinimalMode()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    return db and db.minimalMode == true
end

---@return boolean?
function ns.AreBarsLocked()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if ns.combatLocked == true then
        return true
    end
    return db and db.lockBars == true
end

local HUD_GROUP_LOCK_KEYS = {
    main = "cooldownHudLocked",
    utility = "utilityHudLocked",
    classUtility = "classUtilityHudLocked",
}

--- Lock state of one HUD group ("main" | "utility" | "classUtility").
--  A group is movable only in move mode, out of combat, with its own lock
--  off. The main bars keep the master `lockBars` toggle; the Cooldown HUD
--  ("main" group) has its own finer lock for detached dragging.
--  @param group (string) group key
--  @return (boolean) true when the group cannot be dragged
---@param group string
---@return boolean?
function ns.IsHudGroupLocked(group)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if ns.combatLocked == true then
        return true
    end
    local key = HUD_GROUP_LOCK_KEYS[group]
    if key ~= nil then
        return not db or db[key] ~= false
    end
    return ns.AreBarsLocked()
end

--- Can this HUD group be dragged at all on the current client?
--  The class-utility group is the native aura container on WoW Forever and
--  cannot be rebuilt or dragged there, so its lock toggle is inert.
--  @param group (string) group key
--  @return (boolean) true when the group has a draggable surface
---@param group string
---@return boolean?
function ns.IsHudGroupDraggable(group)
    local _ = group
    return true
end

--- Set every draggable HUD group's lock at once. Move mode calls this so
--  one unlock frees the swing bars and all cooldown groups together. Keys
--  the client cannot drag are left untouched.
--  @param locked (boolean) true locks every group
---@param locked boolean
function ns.SetAllHudGroupsLocked(locked)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if not db then return end
    for group, key in pairs(HUD_GROUP_LOCK_KEYS) do
        if ns.IsHudGroupDraggable(group) then
            db[key] = locked
        end
    end
end

--- Snapshot the draggable HUD groups that are currently unlocked, so move
--  mode can put them back after it force-unlocks every group.
--  @return (table) map of lock key -> false for each unlocked group
---@return table
function ns.SnapshotUnlockedHudGroups()
    local snapshot = {}
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if not db then return snapshot end
    for group, key in pairs(HUD_GROUP_LOCK_KEYS) do
        if ns.IsHudGroupDraggable(group) and db[key] == false then
            snapshot[key] = false
        end
    end
    return snapshot
end

--- Re-apply a snapshot from ns.SnapshotUnlockedHudGroups.
--  @param snapshot (table) lock key -> false pairs to restore
---@param snapshot table<string, boolean>?
function ns.RestoreUnlockedHudGroups(snapshot)
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if not db or type(snapshot) ~= "table" then return end
    for key in pairs(snapshot) do
        db[key] = false
    end
end

-- Per-group lock values the user chose while inside move mode. A dashboard
-- pill toggle during move mode is a deliberate, current choice: it must win
-- over both the pre-move-mode snapshot and the bulk re-lock on stop.
local moveModeGroupLockChoices

--- Record the user's own choice for one group while move mode is active.
--  @param group (string) "main" | "utility" | "classUtility"
--  @param locked (boolean) the value the user chose
---@param group string
---@param locked boolean
function ns.RecordMoveModeGroupLockChoice(group, locked)
    local key = HUD_GROUP_LOCK_KEYS[group]
    if key == nil then return end
    if not moveModeGroupLockChoices then moveModeGroupLockChoices = {} end
    moveModeGroupLockChoices[key] = locked
end

--- The groups explicitly toggled during this move-mode session.
--  @return (table|nil) map of lock key -> locked, or nil when none
---@return table?
function ns.MoveModeGroupLockChoices()
    return moveModeGroupLockChoices
end

--- End a move-mode group session: re-lock everything move mode unlocked,
--  restore groups that were unlocked before it started, then apply any
--  choices the user made inside the session.
--  @param priorUnlocked (table) snapshot from ns.SnapshotUnlockedHudGroups
--  @param choices (table|nil) map of lock key -> locked from in-session toggles
---@param priorUnlocked table<string, boolean>?
---@param choices table<string, boolean>?
function ns.SetMoveModeGroupLockChoice(priorUnlocked, choices)
    ns.SetAllHudGroupsLocked(true)
    if priorUnlocked then ns.RestoreUnlockedHudGroups(priorUnlocked) end
    if choices then
        ---@type SSTSavedDB?
        local db = rawget(_G, "SuperSwingTimerDB")
        if db then
            for key, locked in pairs(choices) do
                db[key] = locked
            end
        end
    end
    moveModeGroupLockChoices = nil
end

--- Read a group's saved drag offset from the anchor.
--  @param group (string) group key
--  @return (number) x offset
--  @return (number) y offset
local HUD_GROUP_POSITION_KEYS = {
    utility = "utilityHud",
    classUtility = "classUtilityHud",
}

---@param group string
---@return number x, number y
function ns.GetHudGroupOffset(group)
    local key = HUD_GROUP_POSITION_KEYS[group]
    if key == nil then
        return 0, 0
    end
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    local positions = db and db.positions
    local pos = positions and positions[key]
    if type(pos) ~= "table" then
        return 0, 0
    end
    return ns.SafeNumber(pos.x) or 0, ns.SafeNumber(pos.y) or 0
end

--- Persist a group's drag offset.
--  @param group (string) group key
--  @param x (number) x offset from the anchor
--  @param y (number) y offset from the anchor
---@param group string
---@param x number?
---@param y number?
function ns.SaveHudGroupOffset(group, x, y)
    local key = HUD_GROUP_POSITION_KEYS[group]
    if key == nil then return end
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if not db then return end
    db.positions = db.positions or {}
    db.positions[key] = {
        x = math.floor((ns.SafeNumber(x) or 0) + 0.5),
        y = math.floor((ns.SafeNumber(y) or 0) + 0.5),
    }
end

---@return string
function ns.GetBarTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.barTexture and db.barTexture ~= "Interface\\CastingBar\\UI-CastingBar-Fill" then
        return db.barTexture
    end
    return ns.DB_DEFAULTS.barTexture
end

---@return string
function ns.GetRangedBarTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.rangedBarTexture and db.rangedBarTexture ~= "Interface\\CastingBar\\UI-CastingBar-Fill" then
        return db.rangedBarTexture
    end
    return ns.GetBarTexture()
end

---@return string
function ns.GetSparkTexture()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkTexture then
        return db.sparkTexture
    end
    return ns.DB_DEFAULTS.sparkTexture
end

---@return number
function ns.GetSparkWidth()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkWidth then
        return db.sparkWidth
    end
    return ns.DB_DEFAULTS.sparkWidth
end

---@return number
function ns.GetSparkHeight()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.sparkHeight then
        return db.sparkHeight
    end
    return ns.DB_DEFAULTS.sparkHeight
end

---@return number
function ns.GetHunterRangeHelperWidth()
    return ns.HUNTER_RANGE_HELPER_WIDTH or 7
end

---@param mainHeight number?
---@return number
function ns.GetOffHandBarHeight(mainHeight)
    local baseHeight = tonumber(mainHeight) or ns.BAR_HEIGHT or ns.DB_DEFAULTS.barHeight or 15
    return math.max(6, baseHeight - 7)
end

---@param mainHeight number?
---@return number
function ns.GetRogueSliceAndDiceBarHeight(mainHeight)
    local baseHeight = tonumber(mainHeight) or ns.BAR_HEIGHT or ns.DB_DEFAULTS.barHeight or 15
    return math.max(3, math.min(4, math.floor((baseHeight * 0.3) + 0.5)))
end

---@param mainHeight number?
---@return number
function ns.GetRogueComboPointBarHeight(mainHeight)
    local baseHeight = tonumber(mainHeight) or ns.BAR_HEIGHT or ns.DB_DEFAULTS.barHeight or 15
    return math.max(2, math.min(4, math.floor((baseHeight * 0.27) + 0.5)))
end

---@return number
function ns.GetWeaveSparkWidth()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSparkWidth then
        return db.weaveSparkWidth
    end
    return ns.DB_DEFAULTS.weaveSparkWidth
end

---@return number
function ns.GetWeaveSparkHeight()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSparkHeight then
        return db.weaveSparkHeight
    end
    return ns.DB_DEFAULTS.weaveSparkHeight
end

---@return number
function ns.GetWeaveSparkAlpha()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveSparkAlpha ~= nil then
        return db.weaveSparkAlpha
    end
    return ns.DB_DEFAULTS.weaveSparkAlpha
end

---@return number
function ns.GetWeaveTriangleSize()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleSize then
        return db.weaveTriangleSize
    end
    return ns.DB_DEFAULTS.weaveTriangleSize
end

---@return number
function ns.GetWeaveTriangleGap()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleGap then
        return db.weaveTriangleGap
    end
    return ns.DB_DEFAULTS.weaveTriangleGap
end

---@return number
function ns.GetWeaveTriangleAlpha()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db and db.weaveTriangleAlpha ~= nil then
        return db.weaveTriangleAlpha
    end
    return ns.DB_DEFAULTS.weaveTriangleAlpha
end

-- ============================================================
-- Cross-Client Reactive Proc Engine (Secret-Safe on Forever)
-- ============================================================
-- Reactive parry/dodge/proc abilities are NOT player buffs on WoW Forever
-- (and Counterattack / Mongoose Bite / Revenge / Riposte have no self-buff on
-- Classic either). They are detected via C_SpellActivationOverlay and
-- C_Spell.IsSpellUsable / IsUsableSpell, which return plain booleans even when
-- aura data is secret.
---@class SSTReactiveProcEntry
---@field spellId integer
---@field spellIDs integer[]
---@field name string
---@field label string

---@type table<string, SSTReactiveProcEntry[]>
ns.REACTIVE_PROC_SPELLS = {
    HUNTER = {
        {
            spellId = 19306,
            spellIDs = { 19306, 20909, 20910, 27067 },
            name = "Counterattack",
            label = "CAtk",
        },
        {
            spellId = 1495,
            spellIDs = { 1495, 14269, 14270, 14271, 36916 },
            name = "Mongoose Bite",
            label = "MB",
        },
    },
    WARRIOR = {
        {
            spellId = 7384,
            spellIDs = { 7384, 7887, 11584, 11585 },
            name = "Overpower",
            label = "OP",
        },
        {
            spellId = 6572,
            spellIDs = { 6572, 6574, 7379, 11600, 11601, 25288, 30357 },
            name = "Revenge",
            label = "Rev",
        },
        {
            spellId = 34428,
            spellIDs = { 34428, 402927 },
            name = "Victory Rush",
            label = "VR",
        },
        {
            spellId = 5308,
            spellIDs = { 5308, 20658, 20660, 20661, 20662, 25234, 25236, 47470, 47471 },
            name = "Execute",
            label = "Exec",
        },
    },
    ROGUE = {
        {
            spellId = 14251,
            spellIDs = { 14251 },
            name = "Riposte",
            label = "Rip",
        },
    },
}

---@type table<integer, boolean>
ns.activeSpellOverlays = ns.activeSpellOverlays or {}

---@param event string
---@param rawSpellId SSTLuaValue?
function ns.OnSpellActivationOverlayEvent(event, rawSpellId)
    local spellId = ns.SafeNumber and ns.SafeNumber(rawSpellId) or nil
    if not spellId or type(spellId) ~= "number" or spellId <= 0 then
        return
    end
    if event == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" then
        ns.activeSpellOverlays[spellId] = true
    elseif event == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
        ns.activeSpellOverlays[spellId] = nil
    end
end

---@param spellId integer?
---@return boolean
function ns.IsSpellKnownSafe(spellId)
    if not spellId or type(spellId) ~= "number" or spellId <= 0 then
        return false
    end
    ---@type table?
    local cSpellBook = rawget(_G, "C_SpellBook")
    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    ---@type number
    local playerBank = enumTbl and enumTbl.SpellBookSpellBank and enumTbl.SpellBookSpellBank.Player or 0
    if type(cSpellBook) == "table" then
        if type(cSpellBook.IsSpellKnownOrInSpellBook) == "function" then
            local ok, known = pcall(cSpellBook.IsSpellKnownOrInSpellBook, spellId, playerBank, true)
            if ok and known == true then return true end
        end
        if type(cSpellBook.IsSpellKnown) == "function" then
            local ok, known = pcall(cSpellBook.IsSpellKnown, spellId, playerBank)
            if ok and known == true then return true end
        end
    end
    ---@type (fun(spellID: number):boolean)?
    local isPlayerSpell = rawget(_G, "IsPlayerSpell")
    if type(isPlayerSpell) == "function" then
        local ok, known = pcall(isPlayerSpell, spellId)
        if ok and known == true then return true end
    end
    ---@type (fun(spellID: number, isPet?: boolean):boolean)?
    local isSpellKnown = rawget(_G, "IsSpellKnown")
    if type(isSpellKnown) == "function" then
        local ok, known = pcall(isSpellKnown, spellId)
        if ok and known == true then return true end
        ok, known = pcall(isSpellKnown, spellId, false)
        if ok and known == true then return true end
    end
    return false
end

---@param spellId integer?
---@return boolean, boolean
function ns.IsSpellUsableSafe(spellId)
    if not spellId or type(spellId) ~= "number" or spellId <= 0 then
        return false, false
    end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.IsSpellUsable) == "function" then
        ---@type boolean, SSTLuaValue, SSTLuaValue
        local ok, usable, noPower = pcall(cSpell.IsSpellUsable, spellId)
        if ok then
            local u = (not ns.IsSecretValue(usable)) and usable == true
            local p = (not ns.IsSecretValue(noPower)) and noPower == true
            return u, p
        end
    end
    ---@type (fun(spell: number|string):(boolean, boolean))?
    local usableFn = rawget(_G, "IsUsableSpell")
    if type(usableFn) == "function" then
        ---@type boolean, SSTLuaValue, SSTLuaValue
        local ok, usable, noPower = pcall(usableFn, spellId)
        if ok then
            local u = (not ns.IsSecretValue(usable)) and usable == true
            local p = (not ns.IsSecretValue(noPower)) and noPower == true
            return u, p
        end
    end
    return false, false
end

---@param spellId integer?
---@return boolean
function ns.IsSpellOverlayActiveSafe(spellId)
    if not spellId or type(spellId) ~= "number" or spellId <= 0 then
        return false
    end
    if ns.activeSpellOverlays and ns.activeSpellOverlays[spellId] == true then
        return true
    end
    ---@type table?
    local overlay = rawget(_G, "C_SpellActivationOverlay")
    ---@type (fun(spellId: number|string):boolean)?
    local fn = type(overlay) == "table" and overlay.IsSpellOverlayed or nil
    if type(fn) == "function" then
        local ok, value = pcall(fn, spellId)
        if ok and not ns.IsSecretValue(value) and value == true then
            return true
        end
    end
    return false
end

---@param spellId integer
---@return boolean
local function IsReactiveSpellOnLongCooldown(spellId)
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellCooldown) == "function" then
        ---@type boolean, SSTLuaValue
        local ok, info = pcall(cSpell.GetSpellCooldown, spellId)
        if ok and type(info) == "table" and ns.CanAccessTable(info) then
            local start = ns.SafeNumber(info.startTime)
            local dur = ns.SafeNumber(info.duration)
            if start and dur and start > 0 and dur > 2.5 then
                local now = (ns.GetAlignedTime and ns.GetAlignedTime()) or GetTime() or 0
                if (start + dur) > now then
                    return true
                end
            end
        end
    elseif type(GetSpellCooldown) == "function" then
        local ok, rawStart, rawDur = pcall(GetSpellCooldown, spellId)
        if ok then
            local start = ns.SafeNumber(rawStart)
            local dur = ns.SafeNumber(rawDur)
            if start and dur and start > 0 and dur > 2.5 then
                local now = (ns.GetAlignedTime and ns.GetAlignedTime()) or GetTime() or 0
                if (start + dur) > now then
                    return true
                end
            end
        end
    end
    return false
end

--- Return true and the active spell ID when a reactive proc ability is currently
--- available via SpellActivationOverlay or IsSpellUsable (known-spell gated).
---@param entry SSTReactiveProcEntry|{ spellId: integer?, spellIDs: integer[]?, altSpellIds: table<integer, boolean>? }?
---@return boolean active, integer? activeSpellId
function ns.IsReactiveProcActive(entry)
    if type(entry) ~= "table" then
        return false, nil
    end
    local ids = entry.spellIDs
    if type(ids) == "table" then
        for i = #ids, 1, -1 do
            local id = ids[i]
            if ns.IsSpellOverlayActiveSafe(id) then
                return true, id
            end
        end
        for i = #ids, 1, -1 do
            local id = ids[i]
            if ns.IsSpellKnownSafe(id) then
                local usable, insufficientPower = ns.IsSpellUsableSafe(id)
                if (usable or insufficientPower) and not IsReactiveSpellOnLongCooldown(id) then
                    return true, id
                end
            end
        end
    else
        local baseId = entry.spellId
        if type(baseId) == "number" then
            local id = baseId --[[@as integer]]
            if ns.IsSpellOverlayActiveSafe(id) then
                return true, id
            end
        end
        local alts = entry.altSpellIds
        if type(alts) == "table" then
            for altId in pairs(alts) do
                if type(altId) == "number" and ns.IsSpellOverlayActiveSafe(altId) then
                    return true, altId
                end
            end
        end
        if type(baseId) == "number" then
            local id = baseId --[[@as integer]]
            if ns.IsSpellKnownSafe(id) then
                local usable, insufficientPower = ns.IsSpellUsableSafe(id)
                if (usable or insufficientPower) and not IsReactiveSpellOnLongCooldown(id) then
                    return true, id
                end
            end
        end
        if type(alts) == "table" then
            for altId in pairs(alts) do
                if type(altId) == "number" and ns.IsSpellKnownSafe(altId) then
                    local usable, insufficientPower = ns.IsSpellUsableSafe(altId)
                    if (usable or insufficientPower) and not IsReactiveSpellOnLongCooldown(altId) then
                        return true, altId
                    end
                end
            end
        end
    end
    return false, nil
end
