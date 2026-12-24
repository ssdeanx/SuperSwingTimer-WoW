local addonName, ns = ...
local CreateFrame = rawget(_G, "CreateFrame")
local UIParent = rawget(_G, "UIParent")
local SlashCmdList = rawget(_G, "SlashCmdList")
local UnitClass = rawget(_G, "UnitClass")
---@param s string?
---@return string
local strtrimFallback = function(s) return s and s:match("^%s*(.-)%s*$") or "" end
local strtrim = rawget(_G, "strtrim") or strtrimFallback
local GetShapeshiftForm = rawget(_G, "GetShapeshiftForm")
local InCombatLockdown = rawget(_G, "InCombatLockdown")

local LATENCY_REFRESH_INTERVAL = 0.05
local nextLatencyRefreshAt = 0
local POWER_CLASSES = { WARRIOR = true, PALADIN = true, SHAMAN = true, ROGUE = true, DRUID = true, HUNTER = true }
ns.POWER_CLASSES = POWER_CLASSES

-- ============================================================
-- Bootstrap: event frame, SavedVariables init, dispatch
-- ============================================================
-- This file wires everything together. Logic lives in:
--   SuperSwingTimer_Constants.lua  - spell IDs, class config, defaults
--   SuperSwingTimer_State.lua      - detection engine, timer state
--   SuperSwingTimer_Weaving.lua    - shaman breakpoint / cast helper
--   SuperSwingTimer_UI.lua         - bars, visuals, drag, show/hide
--   SuperSwingTimer_ClassMods.lua  - class-specific overlays

-- ============================================================
-- Runtime globals
-- ============================================================
ns.isMoving = false
ns.lastStoppedMovingAt = nil
ns.barTestActive = false
ns.barTestTimer = nil
ns.playerClass = nil
ns.classConfig = nil
ns.druidFormChangeTime = nil
ns.playerInCombat = false
ns.hunterAutoRepeatActive = false

-- ============================================================
-- SavedVariables migration
-- ============================================================
---Migrate a SavedVariables table up to `ns.DB_CURRENT_VERSION`.
---@param targetDb table? Table to migrate in place; the global is used when nil.
---@return table migratedDb Always a real table, even when the client supplied none.
local function MigrateDB(targetDb)
    local legacyAddonDB = rawget(_G, "SwangThangDB")
    local legacyHunterDB = rawget(_G, "HunterTimerDB")

    local function DeepCopyDefaults(t)
        local copy = {}
        for k, v in pairs(t) do
            if type(v) == "table" then
                copy[k] = DeepCopyDefaults(v)
            else
                copy[k] = v
            end
        end
        return copy
    end

    -- v2: SuperSwingTimerDB with nested positions
    -- Migrate from v1: HunterTimerDB = {point, relativePoint, x, y}
    if not targetDb and not SuperSwingTimerDB then
        if legacyAddonDB then
            _G.SuperSwingTimerDB = legacyAddonDB
            _G.SwangThangDB = nil
        elseif legacyHunterDB then
            _G.SuperSwingTimerDB = {
                version = 2,
                showMH = true,
                showOH = true,
                positions = {
                    mh = ns.DB_DEFAULTS.positions.mh,
                    oh = ns.DB_DEFAULTS.positions.oh,
                    ranged = {
                        point = legacyHunterDB.point or "CENTER",
                        relativePoint = legacyHunterDB.relativePoint or "CENTER",
                        x = legacyHunterDB.x or 0,
                        y = legacyHunterDB.y or -100
                    }
                }
            }
            _G.HunterTimerDB = nil -- clear legacy SavedVariable
        end
    end

    -- Fresh install
    if not targetDb and not SuperSwingTimerDB then
        _G.SuperSwingTimerDB = DeepCopyDefaults(ns.DB_DEFAULTS)
    end

    local activeDb = targetDb or _G.SuperSwingTimerDB
    if targetDb and next(targetDb) == nil then
        for k, v in pairs(DeepCopyDefaults(ns.DB_DEFAULTS)) do
            targetDb[k] = v
        end
    end

    -- Last-resort safety net. Every caller below assumes a table, so a client
    -- that hands back no SavedVariable at all (blocked/refused variable, or a
    -- load where ADDON_LOADED fired before the defaults were seeded) must get
    -- a real table here instead of an index error on the first `activeDb.x`.
    if not activeDb then
        activeDb = DeepCopyDefaults(ns.DB_DEFAULTS)
        _G.SuperSwingTimerDB = activeDb
    end

    -- Fill any missing fields for upgrades
    activeDb.version = activeDb.version or 10

    local function IsVisibleDefaultColor(color)
        return color and math.abs((color.r or 0) - 0.25) < 0.001
            and math.abs((color.g or 0) - 0.72) < 0.001 and math.abs((color.b or 0) - 1.00) < 0.001
    end
    activeDb.showMH = (activeDb.showMH ~= false)
    activeDb.showOH = (activeDb.showOH ~= false)
    activeDb.showRanged = (activeDb.showRanged ~= false)
    activeDb.showHunterRangeHelper = (activeDb.showHunterRangeHelper ~= false)
    activeDb.showEnemy = (activeDb.showEnemy ~= false)
    activeDb.showRogueSinisterAssist = (activeDb.showRogueSinisterAssist ~= false)
    activeDb.showRogueEnergyTick = (activeDb.showRogueEnergyTick ~= false)
    activeDb.showRogueComboPoints = (activeDb.showRogueComboPoints ~= false)
    activeDb.showDruidComboPoints = (activeDb.showDruidComboPoints ~= false)
    activeDb.showUtilityIcons = (activeDb.showUtilityIcons ~= false)
    activeDb.showEnchantIcons = (activeDb.showEnchantIcons ~= false)
    activeDb.showProcAlerts = (activeDb.showProcAlerts ~= false)
    activeDb.showTotemIcons = (activeDb.showTotemIcons ~= false)
    activeDb.showRoguePoolTint = (activeDb.showRoguePoolTint ~= false)
    activeDb.showDruidShredCountdown = (activeDb.showDruidShredCountdown ~= false)
    if activeDb.showBarEntryFade ~= nil then
        activeDb.showBarEntryFade = (activeDb.showBarEntryFade ~= false)
    end
    activeDb.showGenericCastBar = (activeDb.showGenericCastBar == true)
    activeDb.showDKRunes = (activeDb.showDKRunes ~= false)
    activeDb.showTrapUtilityIcons = (activeDb.showTrapUtilityIcons ~= false)
    if activeDb.cooldownHudVisibility ~= "combat" and activeDb.cooldownHudVisibility ~= "combat_target"
        and activeDb.cooldownHudVisibility ~= "always" then
        activeDb.cooldownHudVisibility = "always"
    end
    do
        local fontScale = ns.SafeNumber(activeDb.cooldownHudFontScale)
        activeDb.cooldownHudFontScale = (fontScale ~= nil and fontScale >= 0.5 and fontScale <= 2.5) and fontScale or 1
    end
    activeDb.cooldownHudManaTint = (activeDb.cooldownHudManaTint ~= false)
    activeDb.cooldownHudRangeTint = (activeDb.cooldownHudRangeTint ~= false)
    activeDb.showGCDMarkers = (activeDb.showGCDMarkers ~= false)
    activeDb.showPowerCostSeg = (activeDb.showPowerCostSeg == true)
    do
        local alertScale = ns.SafeNumber(activeDb.procAlertScale)
        activeDb.procAlertScale = (alertScale ~= nil and alertScale >= 0.5 and alertScale <= 2.5) and alertScale or 1
    end
    if activeDb.utilityIconSize == nil then
        activeDb.utilityIconSize = ns.DB_DEFAULTS.utilityIconSize or 25
    end
    if activeDb.comboPointStyle ~= "segments" and activeDb.comboPointStyle ~= "pips"
        and activeDb.comboPointStyle ~= "bar" then
        activeDb.comboPointStyle = "segments"
    end
    activeDb.showRogueSliceAndDice = (activeDb.showRogueSliceAndDice ~= false)
    activeDb.showWeaveAssist = (activeDb.showWeaveAssist ~= false)
    activeDb.showPaladinSealColor = (activeDb.showPaladinSealColor ~= false)
    activeDb.showPaladinSealLabel = (activeDb.showPaladinSealLabel ~= false)
    activeDb.showPaladinJudgementMarker = (activeDb.showPaladinJudgementMarker ~= false)
    activeDb.showPaladinTwistFlash = (activeDb.showPaladinTwistFlash ~= false)
    if activeDb.showPowerBar == nil then
        activeDb.showPowerBar = (activeDb.showWarriorRageBar ~= false)
    else
        activeDb.showPowerBar = (activeDb.showPowerBar ~= false)
    end
    activeDb.showWarriorShieldBlockBar = (activeDb.showWarriorShieldBlockBar ~= false)
    -- Phase 1 toggle defaults
    activeDb.showSwingFlash = (activeDb.showSwingFlash ~= false)
    activeDb.showGcdTicker = (activeDb.showGcdTicker ~= false)
    activeDb.showDruidEnergyTickBar = (activeDb.showDruidEnergyTickBar ~= false)
    activeDb.showRogueEnergyCountdown = (activeDb.showRogueEnergyCountdown ~= false)
    -- Phase 2 toggle defaults
    activeDb.showHunterRapidFireBar = (activeDb.showHunterRapidFireBar ~= false)
    activeDb.showWarriorFlurryCounter = (activeDb.showWarriorFlurryCounter ~= false)
    activeDb.showRogueAdrenalineRushBar = (activeDb.showRogueAdrenalineRushBar ~= false)
    activeDb.showShamanWindfuryIcd = (activeDb.showShamanWindfuryIcd ~= false)
    activeDb.showShamanLightningTracker = (activeDb.showShamanLightningTracker ~= false)
    activeDb.showShamanFlameShockBar = (activeDb.showShamanFlameShockBar ~= false)
    activeDb.showShamanBuffIcons = (activeDb.showShamanBuffIcons ~= false)
    if activeDb.shamanBuffIconSize == nil then
        activeDb.shamanBuffIconSize = ns.DB_DEFAULTS.shamanBuffIconSize or 25
    end
    activeDb.showWarriorBuffIcons = (activeDb.showWarriorBuffIcons ~= false)
    if activeDb.warriorBuffIconSize == nil then
        activeDb.warriorBuffIconSize = ns.DB_DEFAULTS.warriorBuffIconSize or 25
    end
    activeDb.showRogueBuffIcons = (activeDb.showRogueBuffIcons ~= false)
    if activeDb.rogueBuffIconSize == nil then
        activeDb.rogueBuffIconSize = ns.DB_DEFAULTS.rogueBuffIconSize or 25
    end
    activeDb.showPaladinBuffIcons = (activeDb.showPaladinBuffIcons ~= false)
    if activeDb.paladinBuffIconSize == nil then
        activeDb.paladinBuffIconSize = ns.DB_DEFAULTS.paladinBuffIconSize or 25
    end
    if activeDb.shamanLightningTrackerGap == nil then
        activeDb.shamanLightningTrackerGap = ns.DB_DEFAULTS.shamanLightningTrackerGap or 6
    end
    -- useClassColors strictly defaults to false unless explicitly true in the DB
    if activeDb.useClassColors == nil then
        activeDb.useClassColors = false
    end
    activeDb.showAdvanced = (activeDb.showAdvanced == true)
    activeDb.indicatorBlendMode = activeDb.indicatorBlendMode or ns.DB_DEFAULTS.indicatorBlendMode
    if activeDb.globalScale == nil then
        activeDb.globalScale = ns.DB_DEFAULTS.globalScale
    end
    activeDb.weaveSpellFamilies = activeDb.weaveSpellFamilies or {}
    for key, def in pairs(ns.DB_DEFAULTS.weaveSpellFamilies) do
        if activeDb.weaveSpellFamilies[key] == nil then
            activeDb.weaveSpellFamilies[key] = def
        end
    end
    activeDb.weaveMarkerLayer = activeDb.weaveMarkerLayer or ns.DB_DEFAULTS.weaveMarkerLayer
    activeDb.positions = activeDb.positions or {}
    for slot, def in pairs(ns.DB_DEFAULTS.positions) do
        if not activeDb.positions[slot] then
            activeDb.positions[slot] = {
                point = def.point,
                relativePoint = def.relativePoint,
                x = def.x,
                y = def.y
            }
        end
    end
    activeDb.colors = activeDb.colors or {}
    for key, def in pairs(ns.DB_DEFAULTS.colors) do
        if not activeDb.colors[key] then
            activeDb.colors[key] = { r = def.r, g = def.g, b = def.b, a = def.a }
        end
    end
    activeDb.sparkColor = activeDb.sparkColor
        or {
            r = ns.DB_DEFAULTS.sparkColor.r,
            g = ns.DB_DEFAULTS.sparkColor.g,
            b = ns.DB_DEFAULTS.sparkColor.b,
            a = activeDb.sparkAlpha ~= nil and activeDb.sparkAlpha or ns.DB_DEFAULTS.sparkColor.a
        }
    if activeDb.sparkColor.a == nil then
        activeDb.sparkColor.a = activeDb.sparkAlpha or ns.DB_DEFAULTS.sparkColor.a
    end
    activeDb.sparkAlpha = activeDb.sparkColor.a or activeDb.sparkAlpha
        or ns.DB_DEFAULTS.sparkAlpha

    local migrations = {
        {
            version = 3,
            apply = function (db)
                db.barWidth = db.barWidth or ns.DB_DEFAULTS.barWidth
                db.barHeight = db.barHeight or ns.DB_DEFAULTS.barHeight
                db.colors = db.colors or {}
                for key, def in pairs(ns.DB_DEFAULTS.colors) do
                    if not db.colors[key] then
                        db.colors[key] = { r = def.r, g = def.g, b = def.b, a = def.a }
                    end
                end
            end
        },
        {
            version = 5,
            apply = function (db)
                db.barTexture = db.barTexture or ns.DB_DEFAULTS.barTexture
            end
        },
        {
            version = 6,
            apply = function (db)
                db.sparkTexture = db.sparkTexture or ns.DB_DEFAULTS.sparkTexture
                db.weaveMarkerLayer = db.weaveMarkerLayer or ns.DB_DEFAULTS.weaveMarkerLayer
                db.sparkWidth = db.sparkWidth or ns.DB_DEFAULTS.sparkWidth
                db.sparkHeight = db.sparkHeight or ns.DB_DEFAULTS.sparkHeight
            end
        },
        {
            version = 7,
            apply = function (db)
                db.barTextureLayer = db.barTextureLayer or ns.DB_DEFAULTS.barTextureLayer
                db.sparkTextureLayer = db.sparkTextureLayer or ns.DB_DEFAULTS.sparkTextureLayer
                db.barBackgroundAlpha = db.barBackgroundAlpha ~= nil and db.barBackgroundAlpha
                    or ns.DB_DEFAULTS.barBackgroundAlpha
                db.sparkAlpha = db.sparkAlpha ~= nil and db.sparkAlpha or ns.DB_DEFAULTS.sparkAlpha
                db.minimalMode = db.minimalMode == true
                db.lockBars = db.lockBars == true
            end
        },
        {
            version = 8,
            apply = function (db)
                db.weaveSparkTexture = db.weaveSparkTexture or ns.DB_DEFAULTS.weaveSparkTexture
                db.weaveSparkTextureLayer = db.weaveSparkTextureLayer or ns.DB_DEFAULTS.weaveSparkTextureLayer
                db.weaveSparkWidth = db.weaveSparkWidth or ns.DB_DEFAULTS.weaveSparkWidth
                db.weaveSparkHeight = db.weaveSparkHeight or ns.DB_DEFAULTS.weaveSparkHeight
                db.weaveSparkAlpha = db.weaveSparkAlpha ~= nil and db.weaveSparkAlpha or ns.DB_DEFAULTS.weaveSparkAlpha
                db.weaveTriangleTopTexture = db.weaveTriangleTopTexture or ns.DB_DEFAULTS.weaveTriangleTopTexture
                db.weaveTriangleBottomTexture = db.weaveTriangleBottomTexture
                    or ns.DB_DEFAULTS.weaveTriangleBottomTexture
                db.weaveTriangleTextureLayer = db.weaveTriangleTextureLayer or ns.DB_DEFAULTS.weaveTriangleTextureLayer
                db.weaveTriangleSize = db.weaveTriangleSize or ns.DB_DEFAULTS.weaveTriangleSize
                db.weaveTriangleGap = db.weaveTriangleGap or ns.DB_DEFAULTS.weaveTriangleGap
                db.weaveTriangleAlpha = db.weaveTriangleAlpha ~= nil and db.weaveTriangleAlpha
                    or ns.DB_DEFAULTS.weaveTriangleAlpha
            end
        },
        {
            version = 9,
            apply = function (db)
                db.colors = db.colors or {}
                for key, def in pairs(ns.DB_DEFAULTS.colors) do
                    local color = db.colors[key]
                    if not color
                        or (color.r == 0 and color.g == 0 and color.b == 0 and (color.a == nil or color.a == 1)) then
                        db.colors[key] = { r = def.r, g = def.g, b = def.b, a = def.a }
                    end
                end
            end
        },
        {
            version = 10,
            apply = function (db)
                db.colors = db.colors or {}
                local colors = db.colors
                if IsVisibleDefaultColor(colors.mh) or not colors.mh then
                    colors.mh = { r = 0, g = 0, b = 0, a = 1 }
                end
                if IsVisibleDefaultColor(colors.oh) or not colors.oh then
                    colors.oh = { r = 0, g = 0, b = 0, a = 1 }
                end
                if IsVisibleDefaultColor(colors.ranged) or not colors.ranged then
                    colors.ranged = { r = 0, g = 0, b = 0, a = 1 }
                end
            end
        },
        {
            version = 11,
            apply = function (db)
                local function UpgradeWeaveDefault(currentValue, oldDefault, newDefault)
                    if currentValue == nil or currentValue == oldDefault then return newDefault end
                    return currentValue
                end
                db.weaveSparkWidth = UpgradeWeaveDefault(db.weaveSparkWidth, 14, ns.DB_DEFAULTS.weaveSparkWidth)
                db.weaveSparkHeight = UpgradeWeaveDefault(db.weaveSparkHeight, 30, ns.DB_DEFAULTS.weaveSparkHeight)
                db.weaveTriangleSize = UpgradeWeaveDefault(db.weaveTriangleSize, 14, ns.DB_DEFAULTS.weaveTriangleSize)
                db.weaveTriangleGap = UpgradeWeaveDefault(db.weaveTriangleGap, 2, ns.DB_DEFAULTS.weaveTriangleGap)
                db.weaveSpellFamilies = db.weaveSpellFamilies or {}
                for key, def in pairs(ns.DB_DEFAULTS.weaveSpellFamilies) do
                    if db.weaveSpellFamilies[key] == nil then db.weaveSpellFamilies[key] = def end
                end
            end
        },
        {
            version = 12,
            apply = function (db)
                db.useClassColors = (db.useClassColors ~= false)
                db.indicatorBlendMode = db.indicatorBlendMode or ns.DB_DEFAULTS.indicatorBlendMode
            end
        },
        {
            version = 13,
            apply = function (db)
                db.rangedBarTexture = db.rangedBarTexture or ns.DB_DEFAULTS.rangedBarTexture
            end
        },
        {
            version = 14,
            apply = function (db)
                db.colors = db.colors or {}
                local sealTwist = db.colors.sealTwist
                local isLegacySealTwist = sealTwist and math.abs((sealTwist.r or 0) - 0) < 0.001
                    and math.abs((sealTwist.g or 0) - 0.8) < 0.001 and math.abs((sealTwist.b or 0) - 1) < 0.001
                    and math.abs((sealTwist.a or 0) - 0.4) < 0.001
                if not sealTwist or isLegacySealTwist then
                    db.colors.sealTwist = { r = 0, g = 0, b = 0, a = 1 }
                elseif sealTwist.a == nil then
                    sealTwist.a = 1
                end
            end
        },
        {
            version = 15,
            apply = function (db)
                if db.sparkTexture == nil or db.sparkTexture == "Interface\\CastingBar\\UI-CastingBar-Spark" then
                    db.sparkTexture = ns.DB_DEFAULTS.sparkTexture
                end
                if db.weaveSparkTexture == nil or db.weaveSparkTexture == "Interface\\CastingBar\\UI-CastingBar-Spark" then
                    db.weaveSparkTexture = ns.DB_DEFAULTS.weaveSparkTexture
                end
                if not db.sparkColor then
                    db.sparkColor = {
                        r = ns.DB_DEFAULTS.sparkColor.r,
                        g = ns.DB_DEFAULTS.sparkColor.g,
                        b = ns.DB_DEFAULTS.sparkColor.b,
                        a = db.sparkAlpha or ns.DB_DEFAULTS.sparkColor.a
                    }
                elseif db.sparkColor.a == nil then
                    db.sparkColor.a = db.sparkAlpha or ns.DB_DEFAULTS.sparkColor.a
                end
                db.sparkAlpha = db.sparkColor.a or db.sparkAlpha or ns.DB_DEFAULTS.sparkAlpha
            end
        },
        {
            version = 16,
            apply = function (db)
                local function UpgradeThinDefault(currentValue, oldDefault, newDefault)
                    if currentValue == nil or currentValue == oldDefault then return newDefault end
                    return currentValue
                end
                db.sparkWidth = UpgradeThinDefault(db.sparkWidth, 20, ns.DB_DEFAULTS.sparkWidth)
                db.sparkHeight = UpgradeThinDefault(db.sparkHeight, 44, ns.DB_DEFAULTS.sparkHeight)
                db.weaveSparkWidth = UpgradeThinDefault(db.weaveSparkWidth, 10, ns.DB_DEFAULTS.weaveSparkWidth)
                db.weaveSparkHeight = UpgradeThinDefault(db.weaveSparkHeight, 24, ns.DB_DEFAULTS.weaveSparkHeight)
                db.weaveTriangleSize = UpgradeThinDefault(db.weaveTriangleSize, 10, ns.DB_DEFAULTS.weaveTriangleSize)
            end
        },
        {
            version = 17,
            apply = function (db)
                if db.sparkWidth == nil or db.sparkWidth == 3 then db.sparkWidth = ns.DB_DEFAULTS.sparkWidth end
            end
        },
        {
            version = 18,
            apply = function (db)
                if db.sparkWidth == nil or db.sparkWidth == 3 then db.sparkWidth = ns.DB_DEFAULTS.sparkWidth end
            end
        },
        {
            version = 19,
            apply = function (db)
                db.barBorderSize = db.barBorderSize or ns.DB_DEFAULTS.barBorderSize
            end
        },
        {
            version = 20,
            apply = function (db)
                db.barBackgroundColor = db.barBackgroundColor
                    or {
                        r = ns.DB_DEFAULTS.barBackgroundColor.r,
                        g = ns.DB_DEFAULTS.barBackgroundColor.g,
                        b = ns.DB_DEFAULTS.barBackgroundColor.b,
                        a = db.barBackgroundAlpha ~= nil and db.barBackgroundAlpha
                            or ns.DB_DEFAULTS.barBackgroundColor.a
                    }
                db.barBorderColor = db.barBorderColor
                    or {
                        r = ns.DB_DEFAULTS.barBorderColor.r,
                        g = ns.DB_DEFAULTS.barBorderColor.g,
                        b = ns.DB_DEFAULTS.barBorderColor.b,
                        a = ns.DB_DEFAULTS.barBorderColor.a
                    }
            end
        },
        {
            version = 22,
            apply = function (db)
                db.colors = db.colors or {}
                local colors = db.colors
                colors.mh = { r = 0, g = 0, b = 0, a = 1 }
                colors.oh = { r = 0, g = 0, b = 0, a = 1 }
                colors.ranged = { r = 0, g = 0, b = 0, a = 1 }
                db.sparkColor = { r = 1, g = 1, b = 1, a = 1 }
                db.useClassColors = false
            end
        },
        {
            version = 25,
            apply = function (db)
                if db.sparkWidth == nil or math.abs((db.sparkWidth or 0) - 4) < 0.001 then
                    db.sparkWidth = ns.DB_DEFAULTS.sparkWidth
                end
            end
        },
        {
            version = 26,
            apply = function (db)
                db.colors = db.colors or {}
                local colors = db.colors
                colors.autoShotSafe = colors.autoShotSafe
                    or {
                        r = ns.DB_DEFAULTS.colors.autoShotSafe.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotSafe
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotSafe
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotSafe
                            .a
                    }
                colors.autoShotUnsafe = colors.autoShotUnsafe
                    or {
                        r = ns.DB_DEFAULTS.colors.autoShotUnsafe.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotUnsafe
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotUnsafe
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .autoShotUnsafe
                            .a
                    }
            end
        },
        {
            version = 27,
            apply = function (db)
                db.showRogueSinisterAssist = (db.showRogueSinisterAssist ~= false)
                db.colors = db.colors or {}
                db.colors.rogueSinister = db.colors.rogueSinister
                    or {
                        r = ns.DB_DEFAULTS.colors.rogueSinister.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSinister
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSinister
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSinister
                            .a
                    }
            end
        },
        {
            version = 28,
            apply = function (db)
                if db.barHeight == nil or math.abs((db.barHeight or 0) - 20) < 0.001 then
                    db.barHeight = ns.DB_DEFAULTS.barHeight
                end
                if db.sparkHeight == nil or math.abs((db.sparkHeight or 0) - 20) < 0.001 then
                    db.sparkHeight = ns.DB_DEFAULTS.sparkHeight
                end
                db.showRogueEnergyTick = (db.showRogueEnergyTick ~= false)
                db.colors = db.colors or {}
                db.colors.rogueEnergyTick = db.colors.rogueEnergyTick
                    or {
                        r = ns.DB_DEFAULTS.colors.rogueEnergyTick.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTick
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTick
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTick
                            .a
                    }
            end
        },
        {
            version = 29,
            apply = function (db)
                db.colors = db.colors or {}
                local rogueCue = db.colors.rogueSinister
                if rogueCue and math.abs((rogueCue.r or 0) - 1) < 0.001 and math.abs((rogueCue.g or 0) - 0) < 0.001
                    and math.abs((rogueCue.b or 0) - 0) < 0.001 and math.abs((rogueCue.a or 0) - 0.45) < 0.001 then
                    rogueCue.a = ns
                        .DB_DEFAULTS
                        .colors
                        .rogueSinister
                        .a
                end
            end
        },
        {
            version = 30,
            apply = function (db)
                db.showRogueSliceAndDice = (db.showRogueSliceAndDice ~= false)
                db.colors = db.colors or {}
                db.colors.rogueSliceAndDice = db.colors.rogueSliceAndDice
                    or {
                        r = ns.DB_DEFAULTS.colors.rogueSliceAndDice.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSliceAndDice
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSliceAndDice
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueSliceAndDice
                            .a
                    }
            end
        },
        {
            version = 31,
            apply = function (db)
                db.colors = db.colors or {}
                db.colors.rogueEnergyTotal = db.colors.rogueEnergyTotal
                    or {
                        r = ns.DB_DEFAULTS.colors.rogueEnergyTotal.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTotal
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTotal
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueEnergyTotal
                            .a
                    }
            end
        },
        {
            version = 32,
            apply = function (db)
                db.showRogueComboPoints = (db.showRogueComboPoints ~= false)
                db.colors = db.colors or {}
                db.colors.rogueComboPoints = db.colors.rogueComboPoints
                    or {
                        r = ns.DB_DEFAULTS.colors.rogueComboPoints.r,
                        g = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueComboPoints
                            .g,
                        b = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueComboPoints
                            .b,
                        a = ns
                            .DB_DEFAULTS
                            .colors
                            .rogueComboPoints
                            .a
                    }
            end
        },
        {
            version = 33,
            apply = function (db)
                db.showHunterRangeHelper = (db.showHunterRangeHelper ~= false)
                db.colors = db.colors or {}
                for _, colorKey in ipairs(
                    { "hunterRangeMelee", "hunterRangeSweetSpot", "hunterRangeRanged", "hunterRangeOutOfRange" }
                ) do
                    if not db.colors[colorKey] then
                        local def = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors and ns.DB_DEFAULTS.colors[colorKey]
                        if def then
                            db.colors[colorKey] = { r = def.r, g = def.g, b = def.b, a = def.a }
                        else
                            db.colors[colorKey] = { r = 1, g = 1, b = 1, a = 1 }
                        end
                    end
                end
            end
        },
        {
            version = 34,
            apply = function (db)
                db.colors = db.colors or {}
                local sealTwist = db.colors.sealTwist
                local isLegacyBlack = sealTwist and math.abs((sealTwist.r or 0) - 0) < 0.001
                    and math.abs((sealTwist.g or 0) - 0) < 0.001 and math.abs((sealTwist.b or 0) - 0) < 0.001
                    and math.abs((sealTwist.a or 1) - 1) < 0.001
                if not sealTwist or isLegacyBlack then
                    db.colors.sealTwist = { r = 1, g = 0, b = 0, a = 0.35 }
                end
            end
        },
        {
            version = 35,
            apply = function (db)
                db.colors = db.colors or {}
                for familyKey, defaultColor in pairs(ns.PALADIN_SEAL_COLORS or {}) do
                    local colorKey = "sealColor" .. familyKey
                    if not db.colors[colorKey] then
                        db.colors[colorKey] = {
                            r = defaultColor.r,
                            g = defaultColor.g,
                            b = defaultColor.b,
                            a = defaultColor.a
                        }
                    end
                end
            end
        },
        {
            version = 36,
            apply = function (db)
                db.showWarriorRageBar = ns.DB_DEFAULTS and ns.DB_DEFAULTS.showWarriorRageBar
                if db.showWarriorRageBar == nil then db.showWarriorRageBar = true end
                db.colors = db.colors or {}
                if not db.colors.warriorRageBarColor then
                    local default = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors
                        and ns.DB_DEFAULTS.colors.warriorRageBarColor
                    db.colors.warriorRageBarColor = default or { r = 0.80, g = 0.20, b = 0.10, a = 0.85 }
                end
            end
        },
        {
            version = 37,
            apply = function (db)
                db.showDruidFormColors = true
                db.colors = db.colors or {}
                if not db.colors.druidFormBear then
                    db.colors.druidFormBear = { r = 0.80, g = 0.15, b = 0.10, a = 1.0 }
                end
                if not db.colors.druidFormCat then
                    db.colors.druidFormCat = { r = 0.90, g = 0.70, b = 0.10, a = 1.0 }
                end
                if not db.colors.druidFormMoonkin then
                    db.colors.druidFormMoonkin = { r = 0.30, g = 0.55, b = 0.90, a = 1.0 }
                end
            end
        },
        {
            version = 38,
            apply = function (db)
                if db.showWarriorRageProtection == nil then db.showWarriorRageProtection = false end
            end
        },
        {
            version = 39,
            apply = function (db)
                if db.showSwingFlash == nil then db.showSwingFlash = true end
                if db.showGcdTicker == nil then db.showGcdTicker = true end
                if db.showDruidRageDim == nil then db.showDruidRageDim = true end
                if db.showRogueEnergyCountdown == nil then db.showRogueEnergyCountdown = true end
                db.colors = db.colors or {}
                if not db.colors.gcdTickerColor then
                    db.colors.gcdTickerColor = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors
                        and ns.DB_DEFAULTS.colors.gcdTickerColor)
                        or { r = 0.30, g = 0.70, b = 1.00, a = 0.85 }
                end
            end
        },
        {
            version = 40,
            apply = function (db)
                if db.showHunterRapidFireBar == nil then db.showHunterRapidFireBar = true end
                if db.showWarriorFlurryCounter == nil then db.showWarriorFlurryCounter = true end
                if db.showRogueAdrenalineRushBar == nil then db.showRogueAdrenalineRushBar = true end
                if db.showDruidOmenGlow == nil then db.showDruidOmenGlow = true end
                if db.showShamanWindfuryIcd == nil then db.showShamanWindfuryIcd = true end
                if db.showWarriorShieldBlockBar == nil then db.showWarriorShieldBlockBar = true end
                if db.showDruidRavageCue == nil then db.showDruidRavageCue = true end
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                for _, key in ipairs(
                    { "rapidFireBar", "flurryCounter", "adrenalineRushBar", "omenGlow", "windfuryIcd" }
                ) do
                    if not db.colors[key] and colorDefaults[key] then
                        db.colors[key] = {
                            r = colorDefaults[key].r,
                            g = colorDefaults[key].g,
                            b = colorDefaults[key].b,
                            a = colorDefaults[key].a
                        }
                    end
                end
            end
        },
        {
            version = 41,
            apply = function (db)
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                for _, key in ipairs({ "shieldBlockBar", "ravageCue" }) do
                    if not db.colors[key] and colorDefaults[key] then
                        db.colors[key] = {
                            r = colorDefaults[key].r,
                            g = colorDefaults[key].g,
                            b = colorDefaults[key].b,
                            a = colorDefaults[key].a
                        }
                    end
                end
            end
        },
        {
            version = 42,
            apply = function (db)
                if db.hunterCastBarHeight == nil then db.hunterCastBarHeight = ns.DB_DEFAULTS.hunterCastBarHeight or 10 end
            end
        },
        {
            version = 43,
            apply = function (db)
                if db.rogueSliceAndDiceBarHeight == nil then
                    db.rogueSliceAndDiceBarHeight = ns.DB_DEFAULTS.rogueSliceAndDiceBarHeight or 4
                end
                if db.rogueEnergyTickBarWidth == nil then
                    db.rogueEnergyTickBarWidth = ns.DB_DEFAULTS.rogueEnergyTickBarWidth or 4
                end
                if db.warriorShieldBlockBarHeight == nil then
                    db.warriorShieldBlockBarHeight = ns.DB_DEFAULTS.warriorShieldBlockBarHeight or 4
                end
                if db.hunterRangeHelperWidth == nil then
                    db.hunterRangeHelperWidth = ns.DB_DEFAULTS.hunterRangeHelperWidth or 7
                end
                if db.hunterRapidFireBarHeight == nil then
                    db.hunterRapidFireBarHeight = ns.DB_DEFAULTS.hunterRapidFireBarHeight or 4
                end
                if db.druidPowerShiftBarHeight == nil then
                    db.druidPowerShiftBarHeight = ns.DB_DEFAULTS.druidPowerShiftBarHeight or 4
                end
                if db.druidEnergyTickBarWidth == nil then
                    db.druidEnergyTickBarWidth = ns.DB_DEFAULTS.druidEnergyTickBarWidth or 4
                end
                if db.rogueAdrenalineRushBarHeight == nil then
                    db.rogueAdrenalineRushBarHeight = ns.DB_DEFAULTS.rogueAdrenalineRushBarHeight or 4
                end
            end
        },
        {
            version = 44,
            apply = function (db)
                db.showDruidTigerFuryBadge = (db.showDruidTigerFuryBadge ~= false)
                db.showDruidFaerieFireBadge = (db.showDruidFaerieFireBadge ~= false)
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                if not db.colors.druidEnergyTick and colorDefaults.druidEnergyTick then
                    db.colors.druidEnergyTick = {
                        r = colorDefaults.druidEnergyTick.r,
                        g = colorDefaults.druidEnergyTick.g,
                        b = colorDefaults.druidEnergyTick.b,
                        a = colorDefaults.druidEnergyTick.a
                    }
                end
            end
        },
        {
            version = 45,
            apply = function (db)
                db.showDruidMangleTimer = (db.showDruidMangleTimer ~= false)
                db.showDruidRipTracker = (db.showDruidRipTracker ~= false)
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                for _, key in ipairs({ "druidMangleTimer", "druidRipTracker" }) do
                    if not db.colors[key] and colorDefaults[key] then
                        db.colors[key] = {
                            r = colorDefaults[key].r,
                            g = colorDefaults[key].g,
                            b = colorDefaults[key].b,
                            a = colorDefaults[key].a
                        }
                    end
                end
            end
        },
        {
            version = 46,
            apply = function (db)
                if db.showShamanLightningTracker == nil then db.showShamanLightningTracker = true end
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                if not db.colors.shamanLightningShield and colorDefaults.shamanLightningShield then
                    db.colors.shamanLightningShield = {
                        r = colorDefaults.shamanLightningShield.r,
                        g = colorDefaults.shamanLightningShield.g,
                        b = colorDefaults.shamanLightningShield.b,
                        a = colorDefaults.shamanLightningShield.a
                    }
                end
            end
        },
        {
            version = 47,
            apply = function (db)
                if db.showShamanFlameShockBar == nil then db.showShamanFlameShockBar = true end
                if db.showDruidEnergyTickBar == nil then db.showDruidEnergyTickBar = true end
                if db.druidEnergyTickBarWidth == nil then
                    db.druidEnergyTickBarWidth = ns.DB_DEFAULTS.druidEnergyTickBarWidth or 4
                end
                db.colors = db.colors or {}
                local colorDefaults = ns.DB_DEFAULTS and ns.DB_DEFAULTS.colors or {}
                if not db.colors.druidEnergyTick and colorDefaults.druidEnergyTick then
                    db.colors.druidEnergyTick = {
                        r = colorDefaults.druidEnergyTick.r,
                        g = colorDefaults.druidEnergyTick.g,
                        b = colorDefaults.druidEnergyTick.b,
                        a = colorDefaults.druidEnergyTick.a
                    }
                end
                db.showDruidTigerFuryBadge = nil
                db.showDruidFaerieFireBadge = nil
                db.showDruidMangleTimer = nil
                db.showDruidRipTracker = nil
                db.showDruidFormColors = nil
                db.showDruidRageDim = nil
                db.showDruidPowerShiftBar = nil
                db.showDruidOmenGlow = nil
                db.showDruidRavageCue = nil
                db.druidPowerShiftBarHeight = nil
                db.colors.druidFormBear = nil
                db.colors.druidFormCat = nil
                db.colors.druidFormMoonkin = nil
                db.colors.omenGlow = nil
                db.colors.ravageCue = nil
                db.colors.druidMangleTimer = nil
                db.colors.druidRipTracker = nil
            end
        },
        {
            version = 48,
            apply = function (db)
                if db.shamanLightningTrackerGap == nil then
                    db.shamanLightningTrackerGap = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.shamanLightningTrackerGap) or 6
                end
            end
        },
        {
            version = 49,
            apply = function (db)
                db.colors = db.colors or {}
                if not db.colors.hunterCastBar then
                    db.colors.hunterCastBar = {
                        r = ns.DB_DEFAULTS.colors.hunterCastBar.r,
                        g = ns.DB_DEFAULTS.colors.hunterCastBar.g,
                        b = ns.DB_DEFAULTS.colors.hunterCastBar.b,
                        a = ns.DB_DEFAULTS.colors.hunterCastBar.a
                    }
                end
            end
        },
        {
            version = 50,
            apply = function (db)
                if db.showWarriorDeepWoundsBar == nil then db.showWarriorDeepWoundsBar = true end
                if db.showDruidMangleBar == nil then db.showDruidMangleBar = true end
                if db.showDruidRipBar == nil then db.showDruidRipBar = true end
                if db.showRogueRuptureBar == nil then db.showRogueRuptureBar = true end
                if db.showHunterSerpentStingBar == nil then db.showHunterSerpentStingBar = true end
                if db.showPaladinJudgementBar == nil then db.showPaladinJudgementBar = true end
            end
        },
        {
            version = 51,
            apply = function (db)
                if db.showPaladinSealVengeanceBar == nil then db.showPaladinSealVengeanceBar = true end
                if db.showDruidRakeBar == nil then db.showDruidRakeBar = true end
                if db.showDruidBuffIcons == nil then db.showDruidBuffIcons = true end
                if db.druidBuffIconSize == nil then db.druidBuffIconSize = 25 end
            end
        },
        {
            version = 52,
            apply = function (db)
                if db.showHunterWingClipBar == nil then db.showHunterWingClipBar = true end
                if db.showHunterConcussionShotBar == nil then db.showHunterConcussionShotBar = true end
                if db.showWarriorSunderArmorBar == nil then db.showWarriorSunderArmorBar = true end
                if db.showRogueExposeArmorBar == nil then db.showRogueExposeArmorBar = true end
            end
        },
        {
            version = 53,
            apply = function (db)
                if db.showHunterImmolationTrapBar == nil then db.showHunterImmolationTrapBar = true end
                if db.showHunterExplosiveTrapBar == nil then db.showHunterExplosiveTrapBar = true end
            end
        },
        {
            version = 54,
            apply = function (db)
                if db.showHunterFreezingTrapBar == nil then db.showHunterFreezingTrapBar = true end
                if db.showHunterFrostTrapBar == nil then db.showHunterFrostTrapBar = true end
            end
        },
        {
            version = 55,
            apply = function (db)
                -- Enable rage bar for Protection spec by default
                if db.showWarriorRageProtection ~= nil then
                    db.showWarriorRageProtection = true
                end
            end
        },
        {
            version = 56,
            apply = function (db)
                -- Class colors on by default
                db.useClassColors = true
            end
        },
        {
            version = 57,
            apply = function (db)
                -- Repair invisible bars: earlier migrations (v10/v22) force the
                -- mh/oh/ranged fill to pure black, which renders as an invisible
                -- bar when class colors are off. Restore a visible default fill.
                db.colors = db.colors or {}
                local visible = { r = 0.25, g = 0.72, b = 1.00, a = 1 }
                for _, key in ipairs({ "mh", "oh", "ranged" }) do
                    local c = db.colors[key]
                    if not c or (c.r == 0 and c.g == 0 and c.b == 0) then
                        db.colors[key] = { r = visible.r, g = visible.g, b = visible.b, a = visible.a }
                    end
                end
                -- Re-enable class colors if the old forced-black migration
                -- disabled them (v22).
                if db.useClassColors == false then
                    db.useClassColors = true
                end
            end
        },
        {
            version = 58,
            apply = function (db)
                -- Repair invisible bars caused by a stored statusbar texture that
                -- renders blank on a StatusBar (e.g. Blizzard "Casting Fill"
                -- = Interface\CastingBar\UI-CastingBar-Fill, or any path the
                -- current Media folder no longer ships). v57 fixed the *fill color*
                -- but not the *texture path*, and since v57 already ran on this
                -- profile it will never re-run. Force the bundled SuperSwingTimer
                -- fill so every bar is visible by default.
                local goodTexture = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga"
                local function isVisibleBarTexture(path)
                    if not path or path == "" then return false end
                    if path:find("SuperSwingTimer\\Media\\statusbar\\", 1, true) then return true end
                    if path:find("TargetingFrame\\UI-StatusBar", 1, true) then return true end
                    if path:find("Statusbar_", 1, true) or path:find("Statusbar-", 1, true) then return true end
                    if path:find("CastingBar\\UI-CastingBar-", 1, true) then return false end
                    if path:find("UI-StatusBar", 1, true) then return true end
                    return false
                end
                for _, key in ipairs({ "barTexture", "rangedBarTexture" }) do
                    if not isVisibleBarTexture(db[key]) then
                        db[key] = goodTexture
                    end
                end
                -- Re-assert a visible fill color on the main bars.
                db.colors = db.colors or {}
                local visible = { r = 0.25, g = 0.72, b = 1.00, a = 1 }
                for _, key in ipairs({ "mh", "oh", "ranged" }) do
                    local c = db.colors[key]
                    if not c or (c.r == 0 and c.g == 0 and c.b == 0) then
                        db.colors[key] = { r = visible.r, g = visible.g, b = visible.b, a = visible.a }
                    end
                end
            end
        },
        {
            version = 59,
            apply = function (db)
                local CASTING_FILL = "Interface\\CastingBar\\UI-CastingBar-Fill"
                local GOOD = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga"
                if db.barTexture == CASTING_FILL then db.barTexture = GOOD end
                if db.rangedBarTexture == CASTING_FILL then db.rangedBarTexture = GOOD end
                db.colors = db.colors or {}
                local visible = { r = 0.25, g = 0.72, b = 1.00, a = 1 }
                for _, key in ipairs({ "mh", "oh", "ranged" }) do
                    local c = db.colors[key]
                    if not c or (c.r == 0 and c.g == 0 and c.b == 0) then
                        db.colors[key] = { r = visible.r, g = visible.g, b = visible.b, a = visible.a }
                    end
                end
                db.useClassColors = true
            end
        },
        {
            version = 60,
            apply = function (db)
                db.colors = db.colors or {}
                if not db.colors.shamanManaBarColor then
                    db.colors.shamanManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 }
                end
                if not db.colors.rogueEnergyBarColor then
                    db.colors.rogueEnergyBarColor = { r = 1.00, g = 0.82, b = 0.18, a = 0.85 }
                end
                if not db.colors.hunterManaBarColor then
                    db.colors.hunterManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 }
                end
                if not db.colors.druidManaBarColor then
                    db.colors.druidManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 }
                end
                if not db.colors.paladinManaBarColor then
                    db.colors.paladinManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 }
                end
            end
        },
        {
            version = 61,
            apply = function (db)
                if db.showWarriorRageBar == nil then db.showWarriorRageBar = true end
                if db.showWarriorBuffIcons == nil then db.showWarriorBuffIcons = true end
                if not db.warriorBuffIconSize then db.warriorBuffIconSize = 25 end
                db.colors = db.colors or {}
                if not db.colors.shamanManaBarColor then db.colors.shamanManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.rogueEnergyBarColor then db.colors.rogueEnergyBarColor = { r = 1.00, g = 0.82, b = 0.18, a = 0.85 } end
                if not db.colors.hunterManaBarColor then db.colors.hunterManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.druidManaBarColor then db.colors.druidManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.paladinManaBarColor then db.colors.paladinManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
            end
        },
        {
            version = 62,
            apply = function (db)
                if db.showPowerBar == nil then
                    db.showPowerBar = (db.showWarriorRageBar ~= false)
                end
                if db.showWarriorRageBar == nil then
                    db.showWarriorRageBar = (db.showPowerBar ~= false)
                end
                if db.hunterCastBarHeight == nil or db.hunterCastBarHeight == 10 or db.hunterCastBarHeight == 13 then
                    db.hunterCastBarHeight = 15
                end
                db.colors = db.colors or {}
                if not db.colors.warriorRageBarColor then db.colors.warriorRageBarColor = { r = 0.80, g = 0.20, b = 0.10, a = 0.85 } end
                if not db.colors.shamanManaBarColor then db.colors.shamanManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.rogueEnergyBarColor then db.colors.rogueEnergyBarColor = { r = 1.00, g = 0.82, b = 0.18, a = 0.85 } end
                if not db.colors.hunterManaBarColor then db.colors.hunterManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.druidManaBarColor then db.colors.druidManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
                if not db.colors.paladinManaBarColor then db.colors.paladinManaBarColor = { r = 0.20, g = 0.45, b = 1.00, a = 0.85 } end
            end
        },
        {
            version = 63,
            apply = function (db)
                db.colors = db.colors or {}
                local unsafe = db.colors.autoShotUnsafe
                if not unsafe or (unsafe.r == 1 and unsafe.g == 1 and unsafe.b == 1) then
                    db.colors.autoShotUnsafe = { r = 1, g = 0, b = 0, a = 0.4 }
                end
                db.colors.clipZone = {
                    r = db.colors.autoShotUnsafe.r,
                    g = db.colors.autoShotUnsafe.g,
                    b = db.colors.autoShotUnsafe.b,
                    a = db.colors.autoShotUnsafe.a,
                }
                if not db.colors.autoShotSafe then
                    db.colors.autoShotSafe = { r = 0.2, g = 0.78, b = 0.25, a = 0.4 }
                end
                db.colors.clipSafe = {
                    r = db.colors.autoShotSafe.r,
                    g = db.colors.autoShotSafe.g,
                    b = db.colors.autoShotSafe.b,
                    a = db.colors.autoShotSafe.a,
                }
                if not db.colors.hunterCastBar then
                    db.colors.hunterCastBar = { r = 0.35, g = 0.65, b = 0.95, a = 1 }
                end
            end
        },
        {
            version = 64,
            apply = function (db)
                if db.hunterCastBarHeight == nil or db.hunterCastBarHeight <= 0 then
                    db.hunterCastBarHeight = 15
                end
                if db.powerBarHeight == nil or db.powerBarHeight <= 0 then
                    db.powerBarHeight = 10
                end
                db.colors = db.colors or {}
                if not db.colors.warriorRageBarColor then
                    db.colors.warriorRageBarColor = { r = 0.78, g = 0.25, b = 0.25, a = 1.0 }
                end
                if not db.colors.paladinManaBarColor then
                    db.colors.paladinManaBarColor = { r = 0.25, g = 0.55, b = 0.90, a = 1.0 }
                end
                if not db.colors.shamanManaBarColor then
                    db.colors.shamanManaBarColor = { r = 0.00, g = 0.44, b = 0.87, a = 1.0 }
                end
                if not db.colors.rogueEnergyBarColor then
                    db.colors.rogueEnergyBarColor = { r = 0.95, g = 0.85, b = 0.20, a = 1.0 }
                end
                if not db.colors.hunterManaBarColor then
                    db.colors.hunterManaBarColor = { r = 0.25, g = 0.55, b = 0.90, a = 1.0 }
                end
                if not db.colors.druidManaBarColor then
                    db.colors.druidManaBarColor = { r = 0.25, g = 0.55, b = 0.90, a = 1.0 }
                end
            end
        },
        {
            version = 65,
            apply = function (db)
                local OLD_DEFAULT = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga"
                local NEW_DEFAULT = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\Wglass.tga"
                if db.barTexture == nil or db.barTexture == OLD_DEFAULT or db.barTexture == "Interface\\CastingBar\\UI-CastingBar-Fill" then
                    db.barTexture = NEW_DEFAULT
                end
                if db.rangedBarTexture == nil or db.rangedBarTexture == OLD_DEFAULT or db.rangedBarTexture == "Interface\\CastingBar\\UI-CastingBar-Fill" then
                    db.rangedBarTexture = NEW_DEFAULT
                end
            end
        },
        {
            version = 66,
            apply = function (db)
                -- Migrate powerBarHeight from previous 10px default to enhanced 14px default
                if db.powerBarHeight == nil or db.powerBarHeight <= 0 or db.powerBarHeight == 10 then
                    db.powerBarHeight = 14
                end
            end
        },
        {
            version = 67,
            apply = function (db)
                -- v0.3.4: the native buff and debuff rows render 30x25. Only move
                -- a stored value that is still an old default; a size the player
                -- chose is left alone.
                for _, key in ipairs({
                    "warriorBuffIconSize", "paladinBuffIconSize", "shamanBuffIconSize",
                    "druidBuffIconSize", "hunterBuffIconSize", "rogueBuffIconSize",
                }) do
                    if db[key] == nil or db[key] == 25 then
                        db[key] = 30
                    end
                end
                if db.foreverDebuffIconSize == nil or db.foreverDebuffIconSize == 22 then
                    db.foreverDebuffIconSize = 30
                end
            end
        },
        {
            version = 68,
            apply = function (db)
                if db.showCooldownHud == nil then db.showCooldownHud = true end
                if not db.cooldownHudAnchorMode then db.cooldownHudAnchorMode = "below_power" end
                if db.cooldownHudIconSize == nil then db.cooldownHudIconSize = 32 end
                if db.cooldownHudIconSpacing == nil then db.cooldownHudIconSpacing = 6 end
                if db.cooldownHudGap == nil then db.cooldownHudGap = 10 end
                if db.cooldownHudMaxPerRow == nil then db.cooldownHudMaxPerRow = 8 end
                if db.cooldownHudShowReady == nil then db.cooldownHudShowReady = true end
                if db.cooldownHudShowGlow == nil then db.cooldownHudShowGlow = true end
                if db.cooldownHudGlowSeconds == nil then db.cooldownHudGlowSeconds = 5 end
                if db.cooldownHudDesaturateOnCd == nil then db.cooldownHudDesaturateOnCd = false end
                if db.cooldownHudShowNumbers == nil then db.cooldownHudShowNumbers = true end
                if db.cooldownHudShowCharges == nil then db.cooldownHudShowCharges = true end
                if db.cooldownHudHideOoc == nil then db.cooldownHudHideOoc = false end
                if db.cooldownHudOocAlpha == nil then db.cooldownHudOocAlpha = 0.75 end
                if type(db.cooldownHudShowCategories) ~= "table" then
                    db.cooldownHudShowCategories = { offensive = true, defensive = true, utility = true }
                else
                    if db.cooldownHudShowCategories.offensive == nil then db.cooldownHudShowCategories.offensive = true end
                    if db.cooldownHudShowCategories.defensive == nil then db.cooldownHudShowCategories.defensive = true end
                    if db.cooldownHudShowCategories.utility == nil then db.cooldownHudShowCategories.utility = true end
                end
                if type(db.cooldownHudDisabledSpells) ~= "table" then
                    db.cooldownHudDisabledSpells = {}
                end
                db.positions = db.positions or {}
                if not db.positions.cooldownHud then
                    db.positions.cooldownHud = { point = "CENTER", relativePoint = "CENTER", x = 0, y = -165 }
                end
            end
        },
        {
            version = 69,
            apply = function (db)
                -- Tighten Cooldown HUD defaults to flush 25x25 icons with 0px gap,
                -- leaving any player-chosen custom values untouched.
                if db.cooldownHudIconSize == nil or db.cooldownHudIconSize == 32 then
                    db.cooldownHudIconSize = 25
                end
                if db.cooldownHudIconSpacing == nil or db.cooldownHudIconSpacing == 6 then
                    db.cooldownHudIconSpacing = 0
                end
            end
        },
        {
            version = 70,
            apply = function (db)
                -- Align Cooldown HUD vertical gap with the 4px bar stack beneath the power bar,
                -- leaving any player-chosen custom gap untouched.
                if db.cooldownHudGap == nil or db.cooldownHudGap == 10 then
                    db.cooldownHudGap = 4
                end
            end
        },
        {
            version = 71,
            apply = function (db)
                if db.showHunterTrapBar == nil then
                    db.showHunterTrapBar = true
                end
                if db.hunterDeadzoneSound == nil then
                    db.hunterDeadzoneSound = false
                end
            end
        },
        {
            version = 72,
            apply = function (db)
                -- v0.4.0: combo points resurrect for Rogue + Feral Druid.
                -- Seed only values the player has never chosen; existing
                -- showRogueComboPoints / colors.rogueComboPoints are kept.
                if db.showDruidComboPoints == nil then
                    db.showDruidComboPoints = true
                end
                if db.comboPointStyle == nil then
                    db.comboPointStyle = "segments"
                end
                db.colors = db.colors or {}
                if db.colors.druidComboPoints == nil then
                    db.colors.druidComboPoints = { r = 1.0, g = 0.82, b = 0.18, a = 0.95 }
                end
            end
        },
        {
            version = 73,
            apply = function (db)
                -- v0.4.0: Class Utility icon row (long buffs) for Classic,
                -- native utility container on Forever, plus weapon-enchant
                -- presence icons (Rogue poisons / Shaman imbues).
                -- Seed-if-unset only.
                if db.showUtilityIcons == nil then
                    db.showUtilityIcons = true
                end
                if db.utilityIconSize == nil then
                    db.utilityIconSize = 25
                end
                if db.showEnchantIcons == nil then
                    db.showEnchantIcons = true
                end
                if db.swingFlashDuration == nil then
                    db.swingFlashDuration = 0.15
                end
                if db.showProcAlerts == nil then
                    db.showProcAlerts = true
                end
                if db.showTotemIcons == nil then
                    db.showTotemIcons = true
                end
                if db.showRoguePoolTint == nil then
                    db.showRoguePoolTint = true
                end
                if db.showDruidShredCountdown == nil then
                    db.showDruidShredCountdown = true
                end
                if db.showBarEntryFade == nil then
                    db.showBarEntryFade = true
                end
                if db.showGenericCastBar == nil then
                    db.showGenericCastBar = false
                end
                if db.showDKRunes == nil then
                    db.showDKRunes = true
                end
                if db.cooldownHudSplitUtility == nil then
                    db.cooldownHudSplitUtility = false
                end
                if db.showTrapUtilityIcons == nil then
                    db.showTrapUtilityIcons = db.showHunterTrapBar ~= false
                end
                if db.procAlertScale == nil then
                    db.procAlertScale = 1
                end
                if db.cooldownHudVisibility == nil then
                    db.cooldownHudVisibility = db.cooldownHudHideOoc == true and "combat" or "always"
                end
                if db.cooldownHudFontScale == nil then db.cooldownHudFontScale = 1 end
                if db.cooldownHudManaTint == nil then db.cooldownHudManaTint = true end
                if db.cooldownHudRangeTint == nil then db.cooldownHudRangeTint = true end
                if db.showGCDMarkers == nil then db.showGCDMarkers = true end
                if db.showPowerCostSeg == nil then db.showPowerCostSeg = false end
            end
        },
        {
            version = 74,
            apply = function (db)
                -- v0.4.1: per-group HUD locks/offsets, match-bar-width, icon
                -- zoom/border, class-utility spacing + per-spell hides, and
                -- Forever aura-row spacing. Seed-if-unset only; existing
                -- custom values are preserved.
                if db.utilityHudLocked == nil then db.utilityHudLocked = true end
                if db.classUtilityHudLocked == nil then db.classUtilityHudLocked = true end
                if db.cooldownHudLocked == nil then db.cooldownHudLocked = true end
                if db.cooldownHudMatchBarWidth == nil then db.cooldownHudMatchBarWidth = false end
                if db.cooldownHudZoomIcons == nil then db.cooldownHudZoomIcons = true end
                if db.cooldownHudBorderSize == nil then db.cooldownHudBorderSize = 1 end
                if db.utilityIconSpacing == nil then db.utilityIconSpacing = 3 end
                if db.utilityIconsHidden == nil then db.utilityIconsHidden = {} end
                if db.foreverAuraIconSpacing == nil then db.foreverAuraIconSpacing = 3 end
                db.positions = db.positions or {}
                if db.positions.utilityHud == nil then
                    db.positions.utilityHud = { x = 0, y = 0 }
                end
                if db.positions.classUtilityHud == nil then
                    db.positions.classUtilityHud = { x = 0, y = 0 }
                end
            end
        },
        {
            version = 75,
            apply = function (db)
                -- v0.4.1: split defensive/utility cooldowns into the standalone
                -- Utility Cooldown HUD by default and disable entry alpha fade so
                -- swing bars stay full-alpha immediately on combat entry.
                if db.cooldownHudSplitUtility == nil then
                    db.cooldownHudSplitUtility = true
                end
                if db.showBarEntryFade == nil then
                    db.showBarEntryFade = false
                end
            end
        },
        {
            version = 76,
            apply = function (db)
                -- v0.4.5: swing/weave sparks default to the always-available
                -- Blizzard WHITE8X8 texture. Unset widths seed to 4px and
                -- unset heights seed to the profile's bar height
                -- (full-height spark); explicit choices are preserved
                -- (an explicit width of 3 equals the old default and may
                -- be deliberate). Texture moves only from nil/legacy.
                -- Heights/widths here are UNSCALED settings: GetSparkHeight
                -- returns this value; every application site (CreateBar,
                -- CreateOHBar, ApplySparkSettings, ApplyBarSize resize)
                -- scales it via ns.Scale() and ClampSparkHeightForBar then
                -- caps it at each bar's drawn height (MH full, OH/hunter-cast shorter).
                local legacySpark = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\Square_FullWhite"
                if db.sparkTexture == nil or db.sparkTexture == legacySpark then
                    db.sparkTexture = "Interface\\Buttons\\WHITE8X8"
                end
                if db.weaveSparkTexture == nil or db.weaveSparkTexture == legacySpark then
                    db.weaveSparkTexture = "Interface\\Buttons\\WHITE8X8"
                end
                if db.sparkWidth == nil then
                    db.sparkWidth = 4
                end
                if db.weaveSparkWidth == nil then
                    db.weaveSparkWidth = 4
                end
                local sparkFullHeight = db.barHeight or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barHeight) or 15
                if db.sparkHeight == nil then
                    db.sparkHeight = sparkFullHeight
                end
                if db.weaveSparkHeight == nil then
                    db.weaveSparkHeight = sparkFullHeight
                end
            end
        }
    }

    local currentVersion = tonumber(activeDb.version) or 0
    for _, migration in ipairs(migrations) do
        if currentVersion < migration.version then
            migration.apply(activeDb)
            currentVersion = migration.version
            activeDb.version = migration.version
        end
    end

    -- Hand the migrated table back so callers read the same table this
    -- function just normalized instead of re-resolving the global.
    return activeDb
end

-- Highest migration version currently defined. Tests assert against this
-- instead of a hard-coded number so they don't go stale when the
-- migration ladder grows.
ns.DB_CURRENT_VERSION = 76

-- ============================================================
-- Initialization
-- ============================================================
local RegisterSlashCommands

local function OnAddonLoaded()
    -- MigrateDB returns the migrated table (creating one when the client had
    -- none), so every read below uses the same already-migrated table.
    local db = MigrateDB()

    -- Apply DB dimensions to runtime constants
    ns.BAR_WIDTH = db.barWidth or ns.DB_DEFAULTS.barWidth
    ns.BAR_HEIGHT = db.barHeight or ns.DB_DEFAULTS.barHeight
    ns.HUNTER_CAST_BAR_HEIGHT = db.hunterCastBarHeight or ns.HUNTER_CAST_BAR_HEIGHT
        or ns.DB_DEFAULTS.hunterCastBarHeight or 15
    ns.POWER_BAR_HEIGHT = db.powerBarHeight or ns.POWER_BAR_HEIGHT
        or ns.DB_DEFAULTS.powerBarHeight or 14
    ns.ROGUE_SLICE_AND_DICE_BAR_HEIGHT = db.rogueSliceAndDiceBarHeight or ns.ROGUE_SLICE_AND_DICE_BAR_HEIGHT
        or ns.DB_DEFAULTS.rogueSliceAndDiceBarHeight or 4
    ns.ROGUE_ENERGY_TICK_BAR_WIDTH = db.rogueEnergyTickBarWidth or ns.ROGUE_ENERGY_TICK_BAR_WIDTH
        or ns.DB_DEFAULTS.rogueEnergyTickBarWidth or 4
    ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT = db.warriorShieldBlockBarHeight or ns.WARRIOR_SHIELD_BLOCK_BAR_HEIGHT
        or ns.DB_DEFAULTS.warriorShieldBlockBarHeight or 4
    ns.HUNTER_RANGE_HELPER_WIDTH = db.hunterRangeHelperWidth or ns.HUNTER_RANGE_HELPER_WIDTH
        or ns.DB_DEFAULTS.hunterRangeHelperWidth or 7
    ns.HUNTER_RAPID_FIRE_BAR_HEIGHT = db.hunterRapidFireBarHeight or ns.HUNTER_RAPID_FIRE_BAR_HEIGHT
        or ns.DB_DEFAULTS.hunterRapidFireBarHeight or 4
    ns.DRUID_ENERGY_TICK_BAR_WIDTH = db.druidEnergyTickBarWidth or ns.DRUID_ENERGY_TICK_BAR_WIDTH
        or ns.DB_DEFAULTS.druidEnergyTickBarWidth or 4
    ns.ROGUE_ADRENALINE_RUSH_BAR_HEIGHT = db.rogueAdrenalineRushBarHeight or ns.ROGUE_ADRENALINE_RUSH_BAR_HEIGHT
        or ns.DB_DEFAULTS.rogueAdrenalineRushBarHeight or 4

    -- Detect class once. UnitClass is identity-restricted on some clients, so
    -- fall back to the class token when the returned class is secret.
    local _, class = UnitClass("player")
    class = ns.SafeString(class)
    local unitClassBase = rawget(_G, "UnitClassBase")
    if class == nil and type(unitClassBase) == "function" then
        class = ns.SafeString(unitClassBase("player"))
    end
    ns.playerClass = class
    ns.classConfig = (class ~= nil and ns.CLASS_CONFIG[class]) or { ranged = false, melee = false, dualWield = false }
    if ns.InitWeaving then
        ns.InitWeaving()
    end
    -- Class-specific mods first (registers callbacks before bars are created)
    ns.InitClassMods()

    -- Create bars for this class
    ns.InitBars()

    -- Apply global scale before other visual settings
    if ns.ApplyGlobalScale then
        ns.ApplyGlobalScale()
    end

    -- Apply DB colors after bars + class mods are set up
    ns.ApplyBarColors()
    ns.ApplyBarBackgroundColor(db.barBackgroundColor or ns.DB_DEFAULTS.barBackgroundColor)
    ns.ApplyBarBorderColor(db.barBorderColor or ns.DB_DEFAULTS.barBorderColor)
    ns.ApplyBarBorderSize(db.barBorderSize or ns.DB_DEFAULTS.barBorderSize)

    -- Create centered Class Cooldowns HUD below power bar
    if ns.InitCooldownHUD then
        ns.InitCooldownHUD()
    end

    -- Create config panel (hidden)
    ns.InitConfig()
    if ns.ApplyBlizzardSwingTimerVisibility then
        ns.ApplyBlizzardSwingTimerVisibility()
    end
end

RegisterSlashCommands = function ()
    SLASH_SUPERSWINGTIMER1 = "/sst"
    SLASH_SUPERSWINGTIMER2 = "/super"
    SLASH_SUPERSWINGTIMER3 = "/superswingtimer"
    SLASH_SUPERSWINGTIMER4 = "/swang"
    SLASH_SUPERSWINGTIMER5 = "/stt"
    SlashCmdList["SUPERSWINGTIMER"] = function (msg)
        msg = strtrim(msg or ""):lower()
        if ns.Diag and ns.Diag.HandleSlash and ns.Diag.HandleSlash(msg) then
            return
        end
        if msg == "glow" or msg == "glow on" or msg == "glow off" then
            if type(SuperSwingTimerDB) ~= "table" then
                print("|cff00ccffSuper Swing Timer:|r Not initialized yet.")
                return
            end
            local enable
            if msg == "glow" then
                enable = SuperSwingTimerDB.showGlowEffects == false
            else
                enable = msg == "glow on"
            end
            SuperSwingTimerDB.showGlowEffects = enable
            if ns.Glow and ns.Glow.Refresh then ns.Glow.Refresh() end
            if ns.RefreshForeverAuraGlows then ns.RefreshForeverAuraGlows() end
            if ns.panel and ns.panel.RefreshAll then ns.panel.RefreshAll() end
            print("|cff00ccffSuper Swing Timer:|r Glow effects " .. (enable and "enabled." or "disabled."))
        elseif msg == "reset" then
            local ok, err = pcall(ns.ResetConfigDefaults)
            if ok then
                print("|cff00ccffSuper Swing Timer:|r Settings reset to defaults.")
            else
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, "reset: " .. tostring(err), nil, "slash")
                end
                print("|cff00ccffSuper Swing Timer:|r Could not reset settings: " .. tostring(err))
            end
        elseif msg == "move" or msg == "unlock" then
            if ns.StartMoveMode then
                ns.StartMoveMode()
            end
        elseif msg == "lock" then
            if ns.StopMoveMode then
                ns.StopMoveMode()
            end
        elseif msg == "test" then
            if ns.barTestActive then
                if ns.barTestTimer and ns.barTestTimer.Cancel then
                    ns.barTestTimer:Cancel()
                    ns.barTestTimer = nil
                end
                ns.barTestActive = false
                ns.barTestStartTime = nil
                if ns.HideBarPreview then ns.HideBarPreview() end
                if ns.RefreshCooldownHUD then ns.RefreshCooldownHUD() end
                print("|cff00ccffSuper Swing Timer:|r Test preview stopped.")
            else
                if ns.StartBarTestPreview then
                    ns.StartBarTestPreview(20)
                elseif ns.ShowBarPreview then
                    ns.ShowBarPreview()
                end
                print("|cff00ccffSuper Swing Timer:|r Test preview running (20s). Type |cff00ff00/sst test|r to stop early.")
            end
        elseif msg == "cd" or msg == "cooldown" or msg == "cooldowns" then
            local ok, err = pcall(ns.ShowDashboard, "cooldowns")
            if not ok then
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, "config: " .. tostring(err), nil, "slash")
                end
                print("|cff00ccffSuper Swing Timer:|r Could not open cooldowns tab: " .. tostring(err))
            end
        elseif msg == "general" or msg == "sizing" or msg == "visuals" or msg == "colors"
            or msg == "class" or msg == "forever" or msg == "diagnostics" then
            local ok, err = pcall(ns.ShowDashboard, msg)
            if not ok then
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, "config: " .. tostring(err), nil, "slash")
                end
                print("|cff00ccffSuper Swing Timer:|r Could not open dashboard tab: " .. tostring(err))
            end
        elseif msg == "help" then
            print("|cff00ccffSuper Swing Timer (/sst):|r")
            print("  |cff888888Aliases: /sst, /stt, /super, /superswingtimer, /swang|r")
            print("  |cff00ff00/sst|r - Open/close settings dashboard (1080x760)")
            print("  |cff00ff00/sst <tab>|r - Open tab (general, sizing, visuals, colors, class, cooldowns, forever, diagnostics)")
            print("  |cff00ff00/sst move|r or |cff00ff00/sst unlock|r - Unlock bars and show reposition anchors")
            print("  |cff00ff00/sst lock|r - Lock bars in current position")
            print("  |cff00ff00/sst test|r - Toggle test bars preview")
            print("  |cff00ff00/sst glow|r - Toggle LibCustomGlow effects")
            print("  |cff00ff00/sst diag|r [ui] - Diagnostics in chat or dashboard Diagnostics tab")
            print("  |cff00ff00/sst reset|r - Restore all default settings")
        else
            local ok, err = pcall(ns.ToggleConfig)
            if not ok then
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, "config: " .. tostring(err), nil, "slash")
                end
                print("|cff00ccffSuper Swing Timer:|r Could not open config: " .. tostring(err))
            end
        end
    end
end

RegisterSlashCommands()

-- ============================================================
-- Event frame
-- ============================================================
local frame = CreateFrame("Frame", "SuperSwingTimerFrame", UIParent)
ns.eventFrame = frame

local function RegisterUnitEventSafe(targetFrame, event, unit1, unit2)
    if not targetFrame then return end
    if targetFrame.RegisterUnitEvent and unit1 then
        if unit2 then
            targetFrame:RegisterUnitEvent(event, unit1, unit2)
        else
            targetFrame:RegisterUnitEvent(event, unit1)
        end
    else
        targetFrame:RegisterEvent(event)
    end
end
ns.RegisterUnitEventSafe = RegisterUnitEventSafe

local function RegisterOptionalEvent(targetFrame, event)
    if not targetFrame or not targetFrame.RegisterEvent then return end
    pcall(targetFrame.RegisterEvent, targetFrame, event)
end

-- Register events conditionally in ADDON_LOADED once class is known
local function RegisterEvents()
    local cfg = ns.classConfig or {}

    -- Core events for all classes (gate CLEU vs native C_SwingTimer PLAYER_SWING)
    if ns.HasNativeSwingTimer and ns.HasNativeSwingTimer() then
        frame:RegisterEvent("PLAYER_SWING")
        frame:RegisterEvent("PLAYER_SWING_RANGE_UPDATE")
        if ns.EnsureSwingRangeTracking then
            ns.EnsureSwingRangeTracking()
        end
    end
    if not (ns.IsRestrictedCombatLog and ns.IsRestrictedCombatLog()) then
        frame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
    RegisterUnitEventSafe(frame, "UNIT_ATTACK_SPEED", "player", "target")
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")

    -- Class Cooldowns HUD events (known-spell discovery while leveling + live swipe/glow updates)
    frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    frame:RegisterEvent("SPELLS_CHANGED")
    frame:RegisterEvent("PLAYER_LEVEL_UP")
    RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_SUCCEEDED", "player")
    RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_SENT", "player")
    RegisterOptionalEvent(frame, "PLAYER_LOGOUT")
    RegisterOptionalEvent(frame, "SPELL_UPDATE_CHARGES")
    RegisterOptionalEvent(frame, "LEARNED_SPELL_IN_TAB")
    RegisterOptionalEvent(frame, "PLAYER_TALENT_UPDATE")
    RegisterOptionalEvent(frame, "ACTIVE_TALENT_GROUP_CHANGED")
    RegisterOptionalEvent(frame, "RUNE_UPDATED")
    RegisterOptionalEvent(frame, "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
    RegisterOptionalEvent(frame, "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
    -- Item slots (trinkets/consumables) appear/disappear with bags/gear.
    RegisterOptionalEvent(frame, "BAG_UPDATE_DELAYED")
    RegisterOptionalEvent(frame, "PLAYER_EQUIPMENT_CHANGED")
    RegisterOptionalEvent(frame, "ACTIONBAR_UPDATE_COOLDOWN")
    RegisterOptionalEvent(frame, "DISPLAY_SIZE_CHANGED")

    if cfg.melee then
        RegisterUnitEventSafe(frame, "UNIT_AURA", "player", "target")
        frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
        frame:RegisterEvent("WEAPON_SLOT_CHANGED")
        RegisterUnitEventSafe(frame, "UNIT_INVENTORY_CHANGED", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_SUCCEEDED", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_START", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_STOP", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_INTERRUPTED", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_FAILED", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_DELAYED", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_CHANNEL_START", "player")
        RegisterUnitEventSafe(frame, "UNIT_SPELLCAST_CHANNEL_STOP", "player")
    end

    if ns.playerClass and POWER_CLASSES[ns.playerClass] then
        RegisterUnitEventSafe(frame, "UNIT_POWER_UPDATE", "player")
        RegisterUnitEventSafe(frame, "UNIT_POWER_FREQUENT", "player")
        RegisterUnitEventSafe(frame, "UNIT_DISPLAYPOWER", "player")
        RegisterUnitEventSafe(frame, "UNIT_MAXPOWER", "player")
    end

    if ns.playerClass == "DRUID" then
        frame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
    end

    if cfg.ranged then
        RegisterUnitEventSafe(frame, "UNIT_RANGEDDAMAGE", "player")
        frame:RegisterEvent("START_AUTOREPEAT_SPELL")
        frame:RegisterEvent("STOP_AUTOREPEAT_SPELL")
        frame:RegisterEvent("PLAYER_STARTED_MOVING")
        frame:RegisterEvent("PLAYER_STOPPED_MOVING")
    end

    frame:RegisterEvent("PLAYER_ENTERING_WORLD")

    -- WoW Forever restricts the combat log for the whole session, and toggling
    -- the CLEU subscription on that client is a forbidden action (RegisterEvent
    -- and UnregisterEvent gate on Enum.ForbiddenAspect.EventRegistrations), so
    -- the subscription is decided once at load and never touched again: the
    -- only thing a runtime toggle could ever do there is raise
    -- ADDON_ACTION_FORBIDDEN, which pcall cannot suppress.
    -- Forever reports swing resolution through UNIT_COMBAT instead of CLEU.
    -- Every other client keeps its existing event set byte for byte.
    if ns.isForever then
        RegisterUnitEventSafe(frame, "UNIT_COMBAT", "player", "target")
    end
end

local function UpdateFrameOnUpdate(self, elapsed)
    if ns.RefreshLatencyCache then
        local rawNow = ns.GetAlignedTime()
        if rawNow >= nextLatencyRefreshAt then
            ns.RefreshLatencyCache()
            nextLatencyRefreshAt = rawNow + LATENCY_REFRESH_INTERVAL
        end
    end
    ns.OnUpdate(elapsed)
end

local isUpdateLoopEnabled = nil

---@param enabled boolean
function ns.SetUpdateEnabled(enabled)
    local desired = enabled == true
    if desired == isUpdateLoopEnabled then
        return
    end
    isUpdateLoopEnabled = desired
    if desired then
        if ns.RefreshLatencyCache then
            ns.RefreshLatencyCache()
        end
        nextLatencyRefreshAt = 0
        frame:SetScript("OnUpdate", UpdateFrameOnUpdate)
    else
        -- Stop library glow animations when the render loop goes idle.
        -- Hidden glow frames otherwise keep their own OnUpdate running.
        if ns.Glow and ns.Glow.StopAll then ns.Glow.StopAll() end
        nextLatencyRefreshAt = 0
        frame:SetScript("OnUpdate", nil)
    end
end

frame:RegisterEvent("ADDON_LOADED")

frame:SetScript("OnEvent", function (_, event, ...)
    if event == "ADDON_LOADED" then
        local name = ...
        if name == addonName then
            local function onInitError(err)
                local stack = ns.Diag and ns.Diag.Stack and ns.Diag.Stack(3) or nil
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, err, stack, "init")
                end
                return stack or tostring(err)
            end
            local initOk, initErr = xpcall(OnAddonLoaded, onInitError)
            if not initOk then
                local handler = geterrorhandler()
                handler(string.format("SuperSwingTimer init: %s", tostring(initErr)))
                print("|cffff4444SuperSwingTimer failed to initialize.|r Type |cffffffff/sst diag|r for details.")
            else
                RegisterEvents()
            end
        end
    elseif event == "PLAYER_SWING" then
        if ns.HandlePlayerSwing then
            ns.HandlePlayerSwing(...)
        end
    elseif event == "PLAYER_SWING_RANGE_UPDATE" then
        local swingType, isInRange, checksRange = ...
        if not ns.IsSecretValue(swingType) and swingType ~= nil then
            ns.swingRangeCache = ns.swingRangeCache or {}
            if not ns.IsSecretValue(checksRange) and not ns.IsSecretValue(isInRange) and checksRange then
                ns.swingRangeCache[swingType] = (isInRange == true)
            else
                ns.swingRangeCache[swingType] = nil
            end
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        ns.HandleCLEU()
    elseif event == "UNIT_COMBAT" then
        -- WoW Forever only (registered in RegisterEvents when ns.isForever):
        -- the restricted combat log is replaced by UNIT_COMBAT for swing
        -- resolution. The payload is (unitTarget, event, flagText, amount,
        -- schoolMask) and `amount` is a secret value, so `amount` is skipped.
        local unitTarget, combatEvent, flagText, _, schoolMask = ...
        if ns.HandleUnitCombat then
            ns.HandleUnitCombat(unitTarget, combatEvent, flagText, schoolMask)
        end
    elseif event == "UNIT_SPELLCAST_SENT" then
        if ns.playerClass == "HUNTER" and ns.NoteTrapCastSent then
            local sentUnit, _, _, sentSpellId = ...
            -- Spellcast args are SecretWhenUnitSpellCastRestricted on
            -- Forever: compare through SafeString, never raw.
            if ns.SafeString and ns.SafeString(sentUnit) == "player" then
                ns.NoteTrapCastSent(sentSpellId)
            end
        end
    elseif event == "PLAYER_LOGOUT" then
        if ns.SaveHunterArmedTraps then
            ns.SaveHunterArmedTraps()
        end
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        ns.HandleSpellcastSucceeded(...)
        if ns.RecordHunterHawkCast then
            local castUnit, _, castSpellId = ...
            if ns.SafeString and ns.SafeString(castUnit) == "player" then
                ns.RecordHunterHawkCast(castSpellId)
            end
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "UNIT_SPELLCAST_START" then
        if ns.HandleSpellcastStart then
            ns.HandleSpellcastStart(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        if ns.HandleSpellcastChannelStart then
            ns.HandleSpellcastChannelStart(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "UNIT_SPELLCAST_STOP" then
        if ns.HandleSpellcastStop then
            ns.HandleSpellcastStop(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        if ns.HandleSpellcastChannelStop then
            ns.HandleSpellcastChannelStop(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
        if ns.HandleSpellcastInterruptedOrFailed then
            ns.HandleSpellcastInterruptedOrFailed(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "UNIT_SPELLCAST_DELAYED" then
        if ns.HandleSpellcastDelayed then
            ns.HandleSpellcastDelayed(...)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, ...)
        end
    elseif event == "PLAYER_STARTED_MOVING" then
        ns.isMoving = true
        if ns.UpdateCastZoneVisual then
            ns.UpdateCastZoneVisual()
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
    elseif event == "PLAYER_STOPPED_MOVING" then
        ns.isMoving = false
        if ns.RefreshLatencyCache then
            ns.RefreshLatencyCache()
        end
        ns.lastStoppedMovingAt = ns.GetAlignedTime()
        if ns.UpdateCastZoneVisual then
            ns.UpdateCastZoneVisual()
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
    elseif event == "PLAYER_TARGET_CHANGED" then
        ns.swingRangeCache = nil
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
        if ns.RefreshEnemyTarget then
            ns.RefreshEnemyTarget()
        end
        if ns.UpdateComboPointVisual then
            ns.UpdateComboPointVisual(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
        if ns.playerClass == "SHAMAN" and ns.UpdateShamanFlameShockBar then
            ns.UpdateShamanFlameShockBar(true)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorDeepWoundsBar then
            ns.UpdateWarriorDeepWoundsBar(true)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorRendBar then
            ns.UpdateWarriorRendBar(true)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorThunderClapBar then
            ns.UpdateWarriorThunderClapBar(true)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorDemoShoutBar then
            ns.UpdateWarriorDemoShoutBar(true)
        end
        if ns.playerClass == "DRUID" and ns.UpdateDruidMangleBar then
            ns.UpdateDruidMangleBar(true)
        end
        if ns.playerClass == "DRUID" and ns.UpdateDruidRipBar then
            ns.UpdateDruidRipBar(true)
        end
        if ns.playerClass == "DRUID" and ns.UpdateDruidRakeBar then
            ns.UpdateDruidRakeBar(true)
        end
        if ns.playerClass == "ROGUE" and ns.UpdateRogueRuptureBar then
            ns.UpdateRogueRuptureBar(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterSerpentStingBar then
            ns.UpdateHunterSerpentStingBar(true)
        end
        if ns.playerClass == "PALADIN" and ns.UpdatePaladinJudgementBar then
            ns.UpdatePaladinJudgementBar(true)
        end
        if ns.playerClass == "PALADIN" and ns.UpdatePaladinSealVengeanceBar then
            ns.UpdatePaladinSealVengeanceBar(true)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorSunderArmorBar then
            ns.UpdateWarriorSunderArmorBar(true)
        end
        if ns.playerClass == "ROGUE" and ns.UpdateRogueExposeArmorBar then
            ns.UpdateRogueExposeArmorBar(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterWingClipBar then
            ns.UpdateHunterWingClipBar(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterConcussionShotBar then
            ns.UpdateHunterConcussionShotBar(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterImmolationTrapBar then
            ns.UpdateHunterImmolationTrapBar(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterExplosiveTrapBar then
            ns.UpdateHunterExplosiveTrapBar(true)
        end
        if ((ns.playerInCombat == true) or (InCombatLockdown and InCombatLockdown())) and ns.ApplyVisibility then
            ns.ApplyVisibility()
        end
    elseif event == "UNIT_ATTACK_SPEED" then
        local unit = ...
        if unit == "player" then
            ns.SyncMeleeTimerSpeed("mh", nil, true)
            ns.SyncMeleeTimerSpeed("oh", nil, true)
        elseif unit == "target" and ns.SyncMeleeTimerSpeed then
            ns.SyncMeleeTimerSpeed("enemy", nil, true)
        end
    elseif event == "UNIT_AURA" then
        local unit = ...
        if unit == "target" and ns.InvalidateTargetAuraSnapshot then
            ns.InvalidateTargetAuraSnapshot()
        end
        if unit == "player" then
            ns.SanityCheckTimers()
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            if ns.playerClass == "SHAMAN" and ns.UpdateLightningShieldVisual then
                ns.UpdateLightningShieldVisual()
            end
            if ns.playerClass == "WARRIOR" and ns.UpdateWarriorShieldBlockBar then
                ns.UpdateWarriorShieldBlockBar(0, true)
            end
            if ns.playerClass == "ROGUE" and ns.HandleRogueSliceAndDiceAura then
                ns.HandleRogueSliceAndDiceAura(unit)
            end
            if ns.playerClass == "WARRIOR" and ns.UpdateWarriorBuffIcons then
                ns.UpdateWarriorBuffIcons(0)
            elseif ns.playerClass == "PALADIN" and ns.UpdatePaladinBuffIcons then
                ns.UpdatePaladinBuffIcons(0)
            elseif ns.playerClass == "SHAMAN" and ns.UpdateShamanBuffIcons then
                ns.UpdateShamanBuffIcons(0)
            elseif ns.playerClass == "DRUID" and ns.UpdateDruidBuffIcons then
                ns.UpdateDruidBuffIcons(0)
            elseif ns.playerClass == "HUNTER" and ns.UpdateHunterBuffIcons then
                ns.UpdateHunterBuffIcons(0)
            elseif ns.playerClass == "ROGUE" and ns.UpdateRogueBuffIcons then
                ns.UpdateRogueBuffIcons(0)
            end
            if ns.SetUpdateEnabled and ns.HasActiveTimers then
                ns.SetUpdateEnabled(ns.HasActiveTimers())
            end
        elseif unit == "target" then
            local playerClass = ns.playerClass
            if playerClass == "SHAMAN" then
                if ns.UpdateShamanFlameShockBar then ns.UpdateShamanFlameShockBar(true) end
            elseif playerClass == "WARRIOR" then
                if ns.UpdateWarriorDeepWoundsBar then ns.UpdateWarriorDeepWoundsBar(true) end
                if ns.UpdateWarriorRendBar then ns.UpdateWarriorRendBar(true) end
                if ns.UpdateWarriorThunderClapBar then ns.UpdateWarriorThunderClapBar(true) end
                if ns.UpdateWarriorDemoShoutBar then ns.UpdateWarriorDemoShoutBar(true) end
                if ns.UpdateWarriorSunderArmorBar then ns.UpdateWarriorSunderArmorBar(true) end
            elseif playerClass == "DRUID" then
                if ns.UpdateDruidMangleBar then ns.UpdateDruidMangleBar(true) end
                if ns.UpdateDruidRipBar then ns.UpdateDruidRipBar(true) end
                if ns.UpdateDruidRakeBar then ns.UpdateDruidRakeBar(true) end
            elseif playerClass == "ROGUE" then
                if ns.UpdateRogueRuptureBar then ns.UpdateRogueRuptureBar(true) end
                if ns.UpdateRogueExposeArmorBar then ns.UpdateRogueExposeArmorBar(true) end
            elseif playerClass == "HUNTER" then
                if ns.UpdateHunterSerpentStingBar then ns.UpdateHunterSerpentStingBar(true) end
                if ns.UpdateHunterWingClipBar then ns.UpdateHunterWingClipBar(true) end
                if ns.UpdateHunterConcussionShotBar then ns.UpdateHunterConcussionShotBar(true) end
                if ns.UpdateHunterImmolationTrapBar then ns.UpdateHunterImmolationTrapBar(true) end
                if ns.UpdateHunterExplosiveTrapBar then ns.UpdateHunterExplosiveTrapBar(true) end
            elseif playerClass == "PALADIN" then
                if ns.UpdatePaladinJudgementBar then ns.UpdatePaladinJudgementBar(true) end
                if ns.UpdatePaladinSealVengeanceBar then ns.UpdatePaladinSealVengeanceBar(true) end
            end
        end
    elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_POWER_FREQUENT"
        or event == "UNIT_DISPLAYPOWER" or event == "UNIT_MAXPOWER" then
        local unit, powerType = ...
        if unit == "player" then
            if ns.playerClass == "ROGUE" and ns.HandleRogueEnergyPowerUpdate and (powerType == nil or powerType == "ENERGY") then
                ns.HandleRogueEnergyPowerUpdate(unit, powerType)
            elseif ns.playerClass == "DRUID" and ns.HandleDruidEnergyPowerUpdate and (powerType == nil or powerType == "ENERGY") then
                ns.HandleDruidEnergyPowerUpdate(unit, powerType)
            end
            if ns.UpdateComboPointVisual and (powerType == nil or powerType == "COMBO_POINTS") then
                ns.UpdateComboPointVisual(true)
            end
            if ns.UpdatePlayerPowerBar then
                ns.UpdatePlayerPowerBar()
            end
        end
    elseif event == "UNIT_RANGEDDAMAGE" then
        local unit = ...
        if unit == "player" then
            ns.SyncRangedTimerSpeed(nil, true)
        end
    elseif event == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or event == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "SPELL_UPDATE_COOLDOWN" then
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
        -- Item uses and GCDs that raise no cast event are only visible here.
        if ns.PollGcd then
            ns.PollGcd()
        end
        if ns.playerClass == "HUNTER" and ns.HandleTrapCooldownEvent then
            -- Payload: (spellID, baseSpellID, category, ...) - override
            -- spells report the base ID second.
            local trapSpellId, trapBaseSpellId = ...
            ns.HandleTrapCooldownEvent(trapSpellId, trapBaseSpellId)
        end
        if ns.playerClass == "HUNTER" and ns.GetAutoShotCooldown then
            if ns.IsHunterRangedPinnedByMovement and ns.IsHunterRangedPinnedByMovement() then
                if ns.UpdateCastZoneVisual then
                    ns.UpdateCastZoneVisual()
                end
                return
            end
            local autoRepeatActive = ns.IsHunterAutoRepeatActive and ns.IsHunterAutoRepeatActive()
                or (ns.hunterAutoRepeatActive == true)
            ns.hunterAutoRepeatActive = autoRepeatActive
            local _, autoShotDuration = ns.GetAutoShotCooldown()
            local rangedTimerActive = ns.timers.ranged and ns.timers.ranged.state == "swinging"
            if autoShotDuration and autoShotDuration > 0 and (autoRepeatActive or rangedTimerActive) then
                if ns.timers.ranged and ns.timers.ranged.state == "swinging" then
                    ns.SyncRangedTimerSpeed(nil, true)
                elseif autoRepeatActive then
                    ns.StartRangedSwing()
                end
                if ns.ApplyVisibility then
                    ns.ApplyVisibility()
                end
            end
        end
    elseif event == "SPELL_UPDATE_CHARGES" or event == "ACTIONBAR_UPDATE_COOLDOWN" then
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "DISPLAY_SIZE_CHANGED" then
        -- Resolution/UI-scale changed: re-apply bar scale and relayout HUD.
        if ns.ApplyGlobalScale then
            ns.ApplyGlobalScale()
        end
        if ns.RefreshCooldownHUD then
            ns.RefreshCooldownHUD()
        end
    elseif event == "UNIT_INVENTORY_CHANGED" then
        ns.UpdateOHBar()
        ns.SanityCheckTimers()
        if ns.UpdateWeaponEnchantIcons then
            ns.UpdateWeaponEnchantIcons(true)
        end
    elseif event == "WEAPON_SLOT_CHANGED" then
        -- Blizzard resets the swing cycle on weapon swap; mirror it.
        if ns.HandleWeaponSlotChanged then
            ns.HandleWeaponSlotChanged()
        end
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        local slot = ...
        ns.UpdateOHBar()
        ns.SanityCheckTimers(true)
        -- Invalidate cached ranged speed on weapon swap so the hunter bar
        -- re-resolves from GetSpellCooldown(75) / UnitRangedDamage instead
        -- of using a stale value from the previous weapon.
        if ns.playerClass == "HUNTER" and ns.timers and ns.timers.ranged then
            if slot == 18 or slot == 16 or slot == 17 then
                ns.timers.ranged.speed = nil
                ns.timers.ranged.hastePercent = nil
            end
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        local isInitialLogin, isReloadingUi = ...
        ns.playerInCombat = false
        ns.OnPlayerEnteringWorld(isInitialLogin, isReloadingUi)
        if ns.playerClass == "HUNTER" and ns.RestoreHunterArmedTraps then
            ns.RestoreHunterArmedTraps(isReloadingUi == true)
        end
        if ns.ApplyBlizzardSwingTimerVisibility then
            ns.ApplyBlizzardSwingTimerVisibility()
        end
        if ns.playerClass == "HUNTER" and ns.IsHunterAutoRepeatActive then
            ns.hunterAutoRepeatActive = ns.IsHunterAutoRepeatActive()
        end
        ns.swingRangeCache = nil
        if ns.RefreshEnemyTarget then
            ns.RefreshEnemyTarget()
        end
        if ns.UpdateComboPointVisual then
            ns.UpdateComboPointVisual(true)
        end
        if ns.playerClass == "HUNTER" and ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
        if ns.playerClass == "ROGUE" and ns.HandleRogueEnergyPowerUpdate then
            ns.HandleRogueEnergyPowerUpdate("player", "ENERGY")
        elseif ns.playerClass == "DRUID" and ns.HandleDruidEnergyPowerUpdate then
            ns.HandleDruidEnergyPowerUpdate("player", "ENERGY")
        end
        if ns.ClearWeavePreview then
            ns.ClearWeavePreview()
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
        if ns.SetUpdateEnabled and ns.HasActiveTimers then
            ns.SetUpdateEnabled(ns.HasActiveTimers())
        end
    elseif event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" or event == "PLAYER_TALENT_UPDATE"
        or event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_LEVEL_UP" or event == "RUNE_UPDATED" then
        if event == "SPELLS_CHANGED" and ns.playerClass == "SHAMAN" and ns.RebuildWeaveSpellCatalog then
            ns.RebuildWeaveSpellCatalog()
        end
        -- Every event in this branch can change which trap ranks are known
        -- (learned spells, level-ups, talent swaps, rune changes), so clear
        -- the cached spellbook answer for all of them, not just SPELLS_CHANGED.
        if ns.InvalidateTrapKnownCache then
            ns.InvalidateTrapKnownCache()
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "START_AUTOREPEAT_SPELL" then
        -- Hunter starts auto-shooting
        if ns.playerClass == "HUNTER" then
            ns.hunterAutoRepeatActive = true
            if ns.timers.ranged and ns.timers.ranged.state ~= "swinging" then
                ns.StartRangedSwing()
            end
            if ns.ApplyVisibility then
                ns.ApplyVisibility()
            elseif ns.rangedBar then
                ns.rangedBar:SetAlpha(1)
            end
        end
    elseif event == "STOP_AUTOREPEAT_SPELL" then
        if ns.playerClass == "HUNTER" then
            ns.hunterAutoRepeatActive = ns.IsHunterAutoRepeatActive and ns.IsHunterAutoRepeatActive(false) or false
            if ns.UpdateCastZoneVisual then
                ns.UpdateCastZoneVisual()
            end
        end
        if ns.ApplyVisibility then
            ns.ApplyVisibility()
        elseif ns.rangedBar then
            ns.rangedBar:SetAlpha(0)
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if ns.isMoveModeActive and ns.StopMoveMode then
            ns.StopMoveMode()
        end
        ns.isMoveModeActive = false
        -- Lock the frames for the duration of the fight only. Writing
        -- lockBars=true here persisted a combat artefact into SavedVariables and
        -- permanently destroyed an unlocked preference chosen with /sst move.
        ns.combatLocked = true
        if ns.ApplyLockBars then
            ns.ApplyLockBars()
        end
        if ns.HideAllDragOverlays then
            ns.HideAllDragOverlays()
        else
            if ns.mhBar and ns.mhBar._dragOverlay then ns.mhBar._dragOverlay:Hide() end
            if ns.ohBar and ns.ohBar._dragOverlay then ns.ohBar._dragOverlay:Hide() end
            if ns.rangedBar and ns.rangedBar._dragOverlay then ns.rangedBar._dragOverlay:Hide() end
            if ns.enemyBar and ns.enemyBar._dragOverlay then ns.enemyBar._dragOverlay:Hide() end
        end
        ns.playerInCombat = true
        ns.ShowBars()
        if ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
        if ns.playerClass == "WARRIOR" and ns.UpdateWarriorShieldBlockBar then
            ns.UpdateWarriorShieldBlockBar(0, true)
        end
        ns.StartSanityTicker()
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        ns.playerInCombat = false
        -- Release the combat-only frame lock so an unlocked preference is
        -- restored the moment the fight ends.
        ns.combatLocked = false
        if ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
        ns.warriorOverpowerProcUntil = nil
        ns.casting = false
        ns.channeling = false
        ns.channelingSpellId = nil
        ns.currentCastSpellId = nil
        ns.currentCastStartTime = nil
        ns.lastGcdTime = nil
        ns.gcdDuration = ns.GetGcdDuration and ns.GetGcdDuration() or 1.5
        ns.gcdActive = false
        ns.preventSwingReset = false
        ns.pauseSwingTime = nil
        if ns.ClearHunterCastState then
            ns.ClearHunterCastState(true)
        end
        ns.hunterAutoRepeatActive = false
        ns.StopSanityTicker()
        ns.HideBars()
        if ns.ClearPendingMeleeQueueState then
            ns.ClearPendingMeleeQueueState()
        end
        ns.ResetTimer("mh")
        ns.ResetTimer("oh")
        ns.ResetTimer("ranged")
        ns.ResetTimer("enemy")
        ns.lastStoppedMovingAt = nil
        ns.extraAttackPending = 0
        if ns.ClearWeavePreview then
            ns.ClearWeavePreview()
        end
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
    elseif event == "BAG_UPDATE_DELAYED" then
        -- Item slots (trinkets/consumables) appear/dissolve with bag contents.
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "UPDATE_SHAPESHIFT_FORM" then
        -- Druid form label update: fire for ALL forms, not just Caster.
        -- CLEU also fires for form changes but UPDATE_SHAPESHIFT_FORM is more
        -- reliable for immediate feedback. Pass the form index directly;
        -- OnDruidFormChange handles both spell IDs (from CLEU) and form indices.
        if ns.OnDruidFormChange then
            local form = GetShapeshiftForm and GetShapeshiftForm() or 0
            ns.OnDruidFormChange(form)
        end
        if ns.UpdatePlayerPowerBar then
            ns.UpdatePlayerPowerBar()
        end
    end
end)

ns.SetUpdateEnabled(ns.HasActiveTimers())

-- Expose the migration entrypoint for the WoWUnit test harness
-- (SST-MigrateDB group). Production load still calls the local directly.
ns.MigrateDB = MigrateDB
