local _, ns = ...

-- ============================================================
-- SavedVariables migration
-- ============================================================
---Migrate a SavedVariables table up to `ns.DB_CURRENT_VERSION`.
---@param targetDb table? Table to migrate in place; the global is used when nil.
---@return table migratedDb Always a real table, even when the client supplied none.
local function MigrateDB(targetDb)
    ---@type table?
    local legacyAddonDB = rawget(_G, "SwangThangDB")
    ---@type table?
    local legacyHunterDB = rawget(_G, "HunterTimerDB")

    ---@param t table<string, string|number|boolean|table>
    ---@return table<string, string|number|boolean|table>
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
            rawset(_G, "SwangThangDB", nil)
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
            rawset(_G, "HunterTimerDB", nil) -- clear legacy SavedVariable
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
        activeDb.sparkColor.a = tonumber(activeDb.sparkAlpha) or tonumber(ns.DB_DEFAULTS.sparkColor.a) or 0.9
    end
    local sparkAlphaNum = tonumber(activeDb.sparkColor.a) or tonumber(activeDb.sparkAlpha)
        or tonumber(ns.DB_DEFAULTS.sparkAlpha) or 0.9
    activeDb.sparkAlpha = sparkAlphaNum

    local migrations = {
        {
            version = 3,
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.barTexture = db.barTexture or ns.DB_DEFAULTS.barTexture
            end
        },
        {
            version = 6,
            ---@param db table
            apply = function (db)
                db.sparkTexture = db.sparkTexture or ns.DB_DEFAULTS.sparkTexture
                db.weaveMarkerLayer = db.weaveMarkerLayer or ns.DB_DEFAULTS.weaveMarkerLayer
                db.sparkWidth = db.sparkWidth or ns.DB_DEFAULTS.sparkWidth
                db.sparkHeight = db.sparkHeight or ns.DB_DEFAULTS.sparkHeight
            end
        },
        {
            version = 7,
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                for key, def in pairs(ns.DB_DEFAULTS.colors) do
                    ---@type table?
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table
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
            ---@param db table
            apply = function (db)
                ---@param currentValue number?
                ---@param oldDefault number
                ---@param newDefault number?
                ---@return number?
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
            ---@param db table
            apply = function (db)
                db.useClassColors = (db.useClassColors ~= false)
                db.indicatorBlendMode = db.indicatorBlendMode or ns.DB_DEFAULTS.indicatorBlendMode
            end
        },
        {
            version = 13,
            ---@param db table
            apply = function (db)
                db.rangedBarTexture = db.rangedBarTexture or ns.DB_DEFAULTS.rangedBarTexture
            end
        },
        {
            version = 14,
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table?
                local sealTwist = db.colors.sealTwist
                ---@type boolean?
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                ---@param currentValue number?
                ---@param oldDefault number
                ---@param newDefault number?
                ---@return number?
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
            ---@param db table
            apply = function (db)
                if db.sparkWidth == nil or db.sparkWidth == 3 then db.sparkWidth = ns.DB_DEFAULTS.sparkWidth end
            end
        },
        {
            version = 18,
            ---@param db table
            apply = function (db)
                if db.sparkWidth == nil or db.sparkWidth == 3 then db.sparkWidth = ns.DB_DEFAULTS.sparkWidth end
            end
        },
        {
            version = 19,
            ---@param db table
            apply = function (db)
                db.barBorderSize = db.barBorderSize or ns.DB_DEFAULTS.barBorderSize
            end
        },
        {
            version = 20,
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table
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
            ---@param db table
            apply = function (db)
                if db.sparkWidth == nil or math.abs((db.sparkWidth or 0) - 4) < 0.001 then
                    db.sparkWidth = ns.DB_DEFAULTS.sparkWidth
                end
            end
        },
        {
            version = 26,
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table?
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table?
                local sealTwist = db.colors.sealTwist
                ---@type boolean?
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                if db.showWarriorRageProtection == nil then db.showWarriorRageProtection = false end
            end
        },
        {
            version = 39,
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                if db.hunterCastBarHeight == nil then db.hunterCastBarHeight = ns.DB_DEFAULTS.hunterCastBarHeight or 10 end
            end
        },
        {
            version = 43,
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                if db.shamanLightningTrackerGap == nil then
                    db.shamanLightningTrackerGap = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.shamanLightningTrackerGap) or 6
                end
            end
        },
        {
            version = 49,
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                if db.showPaladinSealVengeanceBar == nil then db.showPaladinSealVengeanceBar = true end
                if db.showDruidRakeBar == nil then db.showDruidRakeBar = true end
                if db.showDruidBuffIcons == nil then db.showDruidBuffIcons = true end
                if db.druidBuffIconSize == nil then db.druidBuffIconSize = 25 end
            end
        },
        {
            version = 52,
            ---@param db table
            apply = function (db)
                if db.showHunterWingClipBar == nil then db.showHunterWingClipBar = true end
                if db.showHunterConcussionShotBar == nil then db.showHunterConcussionShotBar = true end
                if db.showWarriorSunderArmorBar == nil then db.showWarriorSunderArmorBar = true end
                if db.showRogueExposeArmorBar == nil then db.showRogueExposeArmorBar = true end
            end
        },
        {
            version = 53,
            ---@param db table
            apply = function (db)
                if db.showHunterImmolationTrapBar == nil then db.showHunterImmolationTrapBar = true end
                if db.showHunterExplosiveTrapBar == nil then db.showHunterExplosiveTrapBar = true end
            end
        },
        {
            version = 54,
            ---@param db table
            apply = function (db)
                if db.showHunterFreezingTrapBar == nil then db.showHunterFreezingTrapBar = true end
                if db.showHunterFrostTrapBar == nil then db.showHunterFrostTrapBar = true end
            end
        },
        {
            version = 55,
            ---@param db table
            apply = function (db)
                -- Enable rage bar for Protection spec by default
                if db.showWarriorRageProtection ~= nil then
                    db.showWarriorRageProtection = true
                end
            end
        },
        {
            version = 56,
            ---@param db table
            apply = function (db)
                -- Class colors on by default
                db.useClassColors = true
            end
        },
        {
            version = 57,
            ---@param db table
            apply = function (db)
                -- Repair invisible bars: earlier migrations (v10/v22) force the
                -- mh/oh/ranged fill to pure black, which renders as an invisible
                -- bar when class colors are off. Restore a visible default fill.
                db.colors = db.colors or {}
                local visible = { r = 0.25, g = 0.72, b = 1.00, a = 1 }
                for _, key in ipairs({ "mh", "oh", "ranged" }) do
                    ---@type table?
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
            ---@param db table
            apply = function (db)
                -- Repair invisible bars caused by a stored statusbar texture that
                -- renders blank on a StatusBar (e.g. Blizzard "Casting Fill"
                -- = Interface\CastingBar\UI-CastingBar-Fill, or any path the
                -- current Media folder no longer ships). v57 fixed the *fill color*
                -- but not the *texture path*, and since v57 already ran on this
                -- profile it will never re-run. Force the bundled SuperSwingTimer
                -- fill so every bar is visible by default.
                local goodTexture = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga"
                ---@param path string?
                ---@return boolean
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
                    ---@type table?
                    local c = db.colors[key]
                    if not c or (c.r == 0 and c.g == 0 and c.b == 0) then
                        db.colors[key] = { r = visible.r, g = visible.g, b = visible.b, a = visible.a }
                    end
                end
            end
        },
        {
            version = 59,
            ---@param db table
            apply = function (db)
                local CASTING_FILL = "Interface\\CastingBar\\UI-CastingBar-Fill"
                local GOOD = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga"
                if db.barTexture == CASTING_FILL then db.barTexture = GOOD end
                if db.rangedBarTexture == CASTING_FILL then db.rangedBarTexture = GOOD end
                db.colors = db.colors or {}
                local visible = { r = 0.25, g = 0.72, b = 1.00, a = 1 }
                for _, key in ipairs({ "mh", "oh", "ranged" }) do
                    ---@type table?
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                db.colors = db.colors or {}
                ---@type table?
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
            apply = function (db)
                -- Migrate powerBarHeight from previous 10px default to enhanced 14px default
                if db.powerBarHeight == nil or db.powerBarHeight <= 0 or db.powerBarHeight == 10 then
                    db.powerBarHeight = 14
                end
            end
        },
        {
            version = 67,
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
            ---@param db table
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
        },
        {
            version = 77,
            ---@param db SSTSavedDB
            apply = function(db)
                -- v0.4.7: seed-if-unset only (never rewrite existing player values).
                if db.cooldownHudMaxPerRow == nil then
                    db.cooldownHudMaxPerRow = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.cooldownHudMaxPerRow) or 6
                end
                if db.cooldownHudUtilityMaxPerRow == nil then
                    db.cooldownHudUtilityMaxPerRow = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.cooldownHudUtilityMaxPerRow) or 6
                end
                if db.barBackgroundAlpha == nil then
                    db.barBackgroundAlpha = (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundAlpha) or 0.85
                end
                if db.barBackgroundColor == nil and ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor then
                    local defBg = ns.DB_DEFAULTS.barBackgroundColor
                    db.barBackgroundColor = {
                        r = defBg.r,
                        g = defBg.g,
                        b = defBg.b,
                        a = db.barBackgroundAlpha ~= nil and db.barBackgroundAlpha or defBg.a,
                    }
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
ns.DB_CURRENT_VERSION = 77

-- Expose the migration entrypoint for the WoWUnit test harness
-- (SST-MigrateDB group) and for the addon bootstrap.
ns.MigrateDB = MigrateDB
