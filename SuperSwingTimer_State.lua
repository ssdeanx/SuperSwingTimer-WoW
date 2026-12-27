local _, ns = ...

---@type fun():number
local GetTimePreciseSec = rawget(_G, "GetTimePreciseSec")
---@type fun(unit: UnitToken):secret<number>, secret<number>?, secret<number>?
local UnitAttackSpeed = rawget(_G, "UnitAttackSpeed")
---@type fun(unit: UnitToken):secret<number>, secret<number>, secret<number>, secret<number>, secret<number>, secret<number>
local UnitRangedDamage = rawget(_G, "UnitRangedDamage")
---@type fun(spell: number|string):number, number, number, number
local GetSpellCooldown = rawget(_G, "GetSpellCooldown")
---@type table?
local C_Spell = rawget(_G, "C_Spell")
---@alias SSTCombatLogEventInfo fun():number, string, boolean, string, string, number, number, string, string, number, number, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
---@type SSTCombatLogEventInfo?
local CombatLogGetCurrentEventInfo = rawget(_G, "CombatLogGetCurrentEventInfo")
---@type table?
local C_Timer = rawget(_G, "C_Timer")
---@type fun(unit: UnitTokenPvPRestrictedForAddOns):secret<string>?
local UnitGUID = rawget(_G, "UnitGUID")
---@type fun(unit?: UnitToken):boolean
local UnitExists = rawget(_G, "UnitExists")
---@type fun(unit: UnitToken, target: UnitToken):boolean
local UnitCanAttack = rawget(_G, "UnitCanAttack")
---@type fun(unit: UnitToken):secret<string>, secret<string>
local UnitName = rawget(_G, "UnitName")
---@type fun():number, number, number, number
local GetNetStats = rawget(_G, "GetNetStats")
---@type fun():secret<number>, secret<number>?
local GetRangedHaste = rawget(_G, "GetRangedHaste") -- GetHaste() is melee haste, not a valid fallback
---@type fun():boolean
local IsMounted = rawget(_G, "IsMounted")
---@class SSTSpellCooldownInfo
---@field startTime number?
---@field start_time number?
---@field duration number?
---@field isEnabled boolean|number?
---@field enabled boolean|number?

local pcall = pcall

if GetTimePreciseSec then
    GetTimePreciseSec()
end

ns.cachedLatency = ns.cachedLatency or 0
local RANGED_START_DEDUPE_WINDOW = 0.25
local WARRIOR_OVERPOWER_PROC_WINDOW = 5.0
-- An extra attack (Windfury, Sword Specialization, Hand of Justice) lands
-- almost immediately after it is granted. This deadline exists only so that a
-- granted attack which never produces its own swing event cannot pin the
-- suppression counter and swallow every later real swing for the whole fight.
local EXTRA_ATTACK_SUPPRESS_WINDOW = 3.0
local POWER_CLASSES = { WARRIOR = true, PALADIN = true, SHAMAN = true, ROGUE = true, DRUID = true, HUNTER = true }
ns.POWER_CLASSES = POWER_CLASSES

-- ============================================================
-- Timer State
-- ============================================================
-- Four independent timers: mh (main hand), oh (off hand), ranged, enemy.
-- Each timer struct:
--   state              "idle" | "swinging"
--   lastSwing          ns.GetAlignedTime() / combat-log timestamp at swing start
--   duration           weapon speed at swing start
--   speed              cached speed (for haste change detection)
--   nextSpeedCheckAt   ns.GetAlignedTime() when next haste check should occur

ns.timers = {
    mh = { state = "idle", lastSwing = 0.0, duration = 0.0, speed = 0.0, nextSpeedCheckAt = 0.0 },
    oh = { state = "idle", lastSwing = 0.0, duration = 0.0, speed = 0.0, nextSpeedCheckAt = 0.0 },
    ranged = {
        state = "idle",
        lastSwing = 0.0,
        duration = 0.0,
        speed = 0.0,
        nextSpeedCheckAt = 0.0,
        lastRangedStartTime = 0.0
    },
    enemy = { state = "idle", lastSwing = 0.0, duration = 0.0, speed = 0.0, nextSpeedCheckAt = 0.0 }
}

ns.extraAttackPending = 0
ns.extraAttackExpiresAt = nil
ns.casting = false
ns.channeling = false
ns.channelingSpellId = nil
ns.currentCastSpellId = nil
ns.currentCastStartTime = nil
ns.hunterCastActive = false
ns.hunterCastSpellId = nil
ns.hunterCastStartTime = nil
ns.hunterCastDuration = nil
ns.lastResolvedHunterCastToken = nil
ns.lastResolvedHunterCastAt = nil
ns.preventSwingReset = false
ns.pauseSwingTime = nil
ns.lastGcdTime = nil
ns.gcdDuration = 1.5
ns.gcdActive = false
ns.warriorQueuedMeleeSpell = nil
ns.druidQueuedMeleeSpell = nil
ns.hunterQueuedMeleeSpell = nil
ns.warriorOverpowerProcUntil = nil
ns.paladinLibramSwapStartTime = nil
ns.paladinLibramLastItemId = nil
ns.druidPowerShiftStartTime = nil
ns.druidLastEnergy = nil
ns.druidEnergyTickStartTime = nil
ns.enemyTargetGUID = nil
ns.enemyTargetName = nil

-- ============================================================
-- State helpers
-- ============================================================

--- Refresh the cached network latency from GetNetStats().
--  Called every 0.05s from UpdateFrameOnUpdate. Stores the worst of
--  homeLatency / worldLatency in ns.cachedLatency for use by weave
--  safe-window and clip calculations.
--  @return (number) the cached latency in seconds (unchanged when unreadable)
---@return number
function ns.RefreshLatencyCache()
    if type(GetNetStats) ~= "function" then
        return ns.cachedLatency
    end
    local ok, _, _, homeLatency, worldLatency = pcall(GetNetStats)
    if not ok then
        return ns.cachedLatency
    end
    homeLatency = ns.SafeNumber(homeLatency)
    worldLatency = ns.SafeNumber(worldLatency)
    local activeLatency = (worldLatency and worldLatency > 0) and worldLatency or homeLatency or 0
    ns.cachedLatency = math.max(activeLatency / 1000, 0)
    return ns.cachedLatency
end

--- Get the cooldown start and duration for Auto Shot (spell 75).
--  Prefers C_Spell.GetSpellCooldown() with legacy GetSpellCooldown()
--  fallback. Also tries name-based lookup if ID fails.
--  @return (number|nil) cooldownStart, cooldownDuration, or nil/nil if not cooling
---@return number? startTime, number? duration
function ns.GetAutoShotCooldown()
    local startTime
    local duration
    local enabled

    if C_Spell and type(C_Spell.GetSpellCooldown) == "function" then
        local ok, cooldownInfo = pcall(C_Spell.GetSpellCooldown, ns.AUTO_SHOT_ID)
        if ok and type(cooldownInfo) == "table" and not ns.IsSecretValue(cooldownInfo) then
            ---@cast cooldownInfo SSTSpellCooldownInfo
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

    if (not duration or duration <= 0) and type(GetSpellCooldown) == "function" then
        local rawStart, rawDuration, rawEnabled = GetSpellCooldown(ns.AUTO_SHOT_ID)
        startTime = ns.SafeNumber(rawStart)
        duration = ns.SafeNumber(rawDuration)
        enabled = rawEnabled
        if ns.IsSecretValue(enabled) then
            enabled = nil
        end
        if (not duration or duration <= 0) and ns.GetSpellInfo then
            local autoShotName = ns.GetSpellInfo(ns.AUTO_SHOT_ID)
            if autoShotName then
                local rawStart2, rawDuration2, rawEnabled2 = GetSpellCooldown(autoShotName)
                startTime = ns.SafeNumber(rawStart2)
                duration = ns.SafeNumber(rawDuration2)
                enabled = rawEnabled2
                if ns.IsSecretValue(enabled) then
                    enabled = nil
                end
            end
        end
    end

    local isEnabled = enabled == nil or enabled == 1 or enabled == true
    if isEnabled and startTime and duration and duration > 0 then
        return startTime, duration
    end

    return nil, nil
end

--- Check whether the Hunter's auto-repeat (Auto Shot) is currently active.
--  Uses C_Spell.IsAutoRepeatSpell() with legacy fallback. Mounted
--  hunters always return false. The fallbackState parameter allows
--  callers to provide a cached value when the API is unavailable.
--  @param fallbackState (boolean|nil) Optional cached auto-repeat state
--  @return (boolean) true if auto-repeat is active
---@param fallbackState boolean?
---@return boolean
local function IsHunterAutoRepeatActive(fallbackState)
    if ns.playerClass ~= "HUNTER" then
        return false
    end

    if IsMounted and IsMounted() then
        ns.hunterAutoRepeatActive = false
        return false
    end

    -- If the hunter is actively casting another spell (e.g. Steady Shot), the WoW client
    -- API C_Spell.IsAutoRepeatSpell returns false temporarily during the cast.
    -- Preserve true if auto-repeat was active before/during the cast.
    local isCastingHunterSpell = (ns.casting == true or ns.hunterCastActive == true)
        and (ns.currentCastSpellId and ns.IsHunterCastSpell and ns.IsHunterCastSpell(ns.currentCastSpellId))

    local autoRepeatActive = nil
    if C_Spell and type(C_Spell.IsAutoRepeatSpell) == "function" then
        local ok, isRepeating = pcall(C_Spell.IsAutoRepeatSpell, ns.AUTO_SHOT_ID)
        if ok and not ns.IsSecretValue(isRepeating) and isRepeating ~= nil then
            autoRepeatActive = isRepeating == true
        elseif type(ns.GetSpellInfo) == "function" then
            local autoShotName = ns.GetSpellInfo(ns.AUTO_SHOT_ID)
            if autoShotName then
                ok, isRepeating = pcall(C_Spell.IsAutoRepeatSpell, autoShotName)
                if ok and not ns.IsSecretValue(isRepeating) and isRepeating ~= nil then
                    autoRepeatActive = isRepeating == true
                end
            end
        end
    elseif type(rawget(_G, "IsAutoRepeatSpell")) == "function" then
        local ok, isRepeating = pcall(rawget(_G, "IsAutoRepeatSpell"), ns.AUTO_SHOT_ID)
        if ok and not ns.IsSecretValue(isRepeating) and isRepeating ~= nil then
            autoRepeatActive = isRepeating == true
        end
    end

    if isCastingHunterSpell and ns.hunterAutoRepeatActive == true then
        autoRepeatActive = true
    end

    if autoRepeatActive == nil then
        if fallbackState ~= nil then
            autoRepeatActive = fallbackState == true
        else
            autoRepeatActive = ns.hunterAutoRepeatActive == true
        end
    end

    ns.hunterAutoRepeatActive = autoRepeatActive == true
    return ns.hunterAutoRepeatActive
end
ns.IsHunterAutoRepeatActive = IsHunterAutoRepeatActive


---@param now number?
---@return boolean
function ns.IsHunterRangedPinnedByMovement(now)
    if ns.playerClass ~= "HUNTER" or ns.isMoving ~= true then
        return false
    end

    local t = ns.timers and ns.timers.ranged
    if not t or t.state ~= "swinging" or not t.duration or t.duration <= 0 then
        return false
    end

    local castWindow = math.max((ns.CAST_WINDOW or 0) + (ns.cachedLatency or 0), 0)
    if castWindow <= 0 then
        return false
    end

    now = now or ns.GetAlignedTime()
    return now >= ((t.lastSwing + t.duration) - castWindow)
end

---@return number
local function ReadRangedHasteSafe()
    local value = GetRangedHaste()
    local number = tonumber(value)
    if number == nil then
        return 0
    end
    return math.max(number, 0)
end

local function GetPlayerRangedHastePercent()
    if type(GetRangedHaste) ~= "function" then
        return 0
    end
    -- Ranged haste is a restricted stat on WoW Forever. The getter, the
    -- conversion and the clamp all run inside pcall: any restricted value
    -- means "unknown haste" and the addon must fall back to 0 rather than let
    -- a secret reach arithmetic.
    local ok, clamped = pcall(ReadRangedHasteSafe)
    if not ok or type(clamped) ~= "number" then
        return 0
    end
    return clamped
end

---@param lastSpeed number?
---@param lastHastePercent number?
---@param currentHastePercent number?
---@return number?
local function EstimateSpeedFromHaste(lastSpeed, lastHastePercent, currentHastePercent)
    if not lastSpeed or lastSpeed <= 0 then
        return nil
    end

    if type(lastHastePercent) ~= "number" or type(currentHastePercent) ~= "number" then
        return nil
    end

    local lastMultiplier = 1 + (lastHastePercent / 100)
    local currentMultiplier = 1 + (currentHastePercent / 100)
    if lastMultiplier <= 0 or currentMultiplier <= 0 then
        return nil
    end

    return lastSpeed * (lastMultiplier / currentMultiplier)
end

local ClearHunterCastState

--- Helper to check if any tracked buff icon is actively shown/counting down.
--  Returns true initially (before first scan completes) to ensure clean bootstrap.
--  @return (boolean) true if active buff icons are rendered
---@return boolean
function ns.HasActiveBuffIcons()
    if ns.activeBuffIconCount == nil and ns.activeUtilityIconCount == nil then
        return true
    end
    return (ns.activeBuffIconCount or 0) > 0 or (ns.activeUtilityIconCount or 0) > 0
end

--- Returns true if any swing timer, cast, or channel is currently active.
--  Used to decide whether the OnUpdate loop should keep running.
--  Also keeps the update loop alive for Warrior combat visuals (rage bar,
--  shield block) and Druid Cat energy tick even when no timer is swinging.
--  @return (boolean) true if any timer, cast, or channel is active
---@return boolean
function ns.HasActiveTimers()
    local timers = ns.timers
    if timers then
        local mh = timers.mh
        if mh and mh.state == "swinging" then return true end
        local oh = timers.oh
        if oh and oh.state == "swinging" then return true end
        local ranged = timers.ranged
        if ranged and ranged.state == "swinging" then return true end
        local enemy = timers.enemy
        if enemy and enemy.state == "swinging" then return true end
    end

    -- Normal spellcasting must also keep the update loop alive so cast-driven
    -- visuals (especially Shaman weave assist) continue to animate even when no
    -- melee/ranged swing timer is currently active.
    if ns.casting then
        return true
    end

    -- Combat visuals (power bar + class-specific overlays) need the update loop
    -- even when no swing timer is active yet; otherwise the bars can fail to
    -- refresh during combat until another timer starts.
    if ns.playerInCombat == true then
        local db = SuperSwingTimerDB or ns.DB_DEFAULTS
        if ns.playerClass and POWER_CLASSES[ns.playerClass] and db and db.showPowerBar ~= false then
            return true
        end
        if ns.playerClass == "WARRIOR" and db and db.showWarriorShieldBlockBar ~= false then
            return true
        end
        if ns.playerClass == "DRUID" and not ns.isForever and ns.IsDruidCatFormActive and ns.IsDruidCatFormActive() then
            if db and db.showDruidEnergyTickBar ~= false then
                return true
            end
        end
        -- Rogue energy tick sweeps on a continuous 2.0s cycle and Slice and Dice
        -- on aura expiry, so both need the update loop alive even when no swing
        -- timer, cast, or buff icon is running. Forever uses continuous regen,
        -- so the 2s energy tick does not pin the loop there.
        if ns.playerClass == "ROGUE" then
            if not ns.isForever and db and db.showRogueEnergyTick ~= false then
                return true
            end
            if db and db.showRogueSliceAndDice ~= false then
                return true
            end
        end
    end

    if ns.channeling then
        return true
    end

    -- Active GCD: keep the update loop running so the GCD ticker animates
    -- even outside combat (it has no swing/cast timer to keep the loop alive).
    if ns.gcdActive then
        return true
    end

    -- Buff/CD icons: keep the update loop alive when any class has buff icons
    -- enabled AND at least one icon is currently active, so tracked auras
    -- render and count down outside combat without wasting CPU when idle.
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and ns.playerClass then
        local class = ns.playerClass
        if (class == "WARRIOR" and db.showWarriorBuffIcons ~= false)
            or (class == "PALADIN" and db.showPaladinBuffIcons ~= false)
            or (class == "SHAMAN" and db.showShamanBuffIcons ~= false)
            or (class == "DRUID" and db.showDruidBuffIcons ~= false)
            or (class == "HUNTER" and db.showHunterBuffIcons ~= false)
            or (class == "ROGUE" and db.showRogueBuffIcons ~= false) then
            if ns.HasActiveBuffIcons and ns.HasActiveBuffIcons() then
                return true
            end
        end
    end

    if ns.playerClass == "HUNTER" and ns.HasActiveHunterArmedTrap and ns.HasActiveHunterArmedTrap() then
        return true
    end

    if ns.playerClass == "HUNTER" and ns.hunterCastActive and ns.hunterCastSpellId and ns.IsHunterCastSpell
        and ns.IsHunterCastSpell(ns.hunterCastSpellId --[[@as number|string]]) then
        local startTime = ns.hunterCastStartTime
        local duration = ns.hunterCastDuration
        if startTime and duration and duration > 0 and ns.GetAlignedTime() < (startTime + duration) then
            return true
        end
        if ClearHunterCastState then
            ClearHunterCastState()
        end
    end
    return false
end

---@param clearResolvedSpell boolean?
local function ClearHunterCastStateImpl(clearResolvedSpell)
    ns.hunterCastActive = false
    ns.hunterCastSpellId = nil
    ns.hunterCastStartTime = nil
    ns.hunterCastDuration = nil
    if clearResolvedSpell == true then
        ns.currentCastSpellId = nil
        ns.lastResolvedHunterCastToken = nil
        ns.lastResolvedHunterCastAt = nil
    end
    if ns.hunterCastBar then
        ns.hunterCastBar:SetAlpha(0)
        ns.hunterCastBar:SetMinMaxValues(0, 1)
        ns.hunterCastBar:SetValue(0)
        if ns.hunterCastBar.latencyOverlay then
            ns.hunterCastBar.latencyOverlay:SetWidth(0)
        end
        if ns.hunterCastBar.latencyMarker then
            ns.hunterCastBar.latencyMarker:Hide()
        end
    end
end
ClearHunterCastState = ClearHunterCastStateImpl
ns.spellcastSucceededHooks = ns.spellcastSucceededHooks or {}

--- Register a callback to fire when a spellcast succeeds.
--  This is used by class modules (Warrior, Druid, Hunter) to apply
--  next-melee queue tints after a queued spell lands.
--  @param callback (function) The function(unit, castGUIDOrSpellName, spellId) to call
--  @return (nil)
--  @usage ns.RegisterSpellcastSucceededHook(function(u, token, id) ... end)
---@param callback fun(unit: string, castGUIDOrSpellName: string?, spellId: number?)
function ns.RegisterSpellcastSucceededHook(callback)
    if type(callback) ~= "function" then
        return
    end

    ns.spellcastSucceededHooks[#ns.spellcastSucceededHooks + 1] = callback
end

---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
local function RunSpellcastSucceededHooks(unit, castGUIDOrSpellName, spellId)
    local hooks = ns.spellcastSucceededHooks
    if not hooks then
        return
    end

    for i = 1, #hooks do
        local hook = hooks[i]
        if hook then
            hook(unit, castGUIDOrSpellName, spellId)
        end
    end
end

ns.ClearHunterCastState = ClearHunterCastState

local function ClearPendingMeleeQueueState()
    if ns.playerClass == "WARRIOR" and ns.ClearWarriorQueueTint then
        ns.ClearWarriorQueueTint()
    elseif ns.playerClass == "DRUID" and ns.ClearDruidQueueTint then
        ns.ClearDruidQueueTint()
    elseif ns.playerClass == "HUNTER" and ns.ClearHunterQueueTint then
        ns.ClearHunterQueueTint()
    end

    -- Always hard-clear queue state so stale values cannot survive callback drift.
    ns.warriorQueuedMeleeSpell = nil
    ns.druidQueuedMeleeSpell = nil
    ns.hunterQueuedMeleeSpell = nil
end

---@param lookup table<number|string, boolean>?
---@param spellValue number|string?
---@return boolean
local function LookupContains(lookup, spellValue)
    if not lookup or spellValue == nil then
        return false
    end

    if lookup[spellValue] then
        return true
    end

    local spellId = tonumber(spellValue)
    return spellId ~= nil and lookup[spellId] == true
end

---@param spellName number|string?
---@return boolean
local function IsWarriorQueuedMeleeSpell(spellName)
    return LookupContains(ns.WARRIOR_HEROIC_STRIKE_SPELLS, spellName)
        or LookupContains(ns.WARRIOR_CLEAVE_SPELLS, spellName)
end

---@param spellName number|string?
---@return boolean
local function IsDruidQueuedMeleeSpell(spellName)
    return LookupContains(ns.DRUID_MAUL_SPELLS, spellName)
end

---@param spellName number|string?
---@return boolean
local function IsHunterQueuedMeleeSpell(spellName)
    return LookupContains(ns.HUNTER_RAPTOR_STRIKE_SPELLS, spellName)
end

---@return boolean
function ns.IsHunterMeleeActive()
    if ns.playerClass ~= "HUNTER" then
        return false
    end

    if ns.playerInCombat ~= true then
        return false
    end

    local hunterTimer = ns.timers and ns.timers.mh
    return hunterTimer and hunterTimer.state == "swinging" or false
end

---@return boolean
function ns.IsHunterMeleeBarVisible()
    if ns.playerClass ~= "HUNTER" then
        return false
    end

    return ns.IsHunterMeleeActive() or ns.hunterQueuedMeleeSpell ~= nil
end

---@param now number?
---@return number?
function ns.GetTimeUntilNextHunterRangedShot(now)
    if ns.playerClass ~= "HUNTER" then
        return nil
    end

    now = tonumber(now) or ns.GetAlignedTime()

    local rangedTimer = ns.timers and ns.timers.ranged
    if rangedTimer and rangedTimer.state == "swinging" and rangedTimer.duration and rangedTimer.duration > 0 then
        return math.max((rangedTimer.lastSwing + rangedTimer.duration) - now, 0)
    end

    if ns.GetAutoShotCooldown then
        local cooldownStart, cooldownDuration = ns.GetAutoShotCooldown()
        if cooldownStart and cooldownDuration and cooldownDuration > 0 then
            return math.max((cooldownStart + cooldownDuration) - now, 0)
        end
    end

    return nil
end

---@param spellValue number|string?
---@return boolean
local function IsQueuedMeleeHitForPlayerClass(spellValue)
    if ns.playerClass == "WARRIOR" then
        return IsWarriorQueuedMeleeSpell(spellValue)
    elseif ns.playerClass == "DRUID" then
        return IsDruidQueuedMeleeSpell(spellValue)
    elseif ns.playerClass == "HUNTER" then
        return IsHunterQueuedMeleeSpell(spellValue)
    end

    return false
end

ns.ClearPendingMeleeQueueState = ClearPendingMeleeQueueState

function ns.RefreshUpdateLoop()
    if ns.SetUpdateEnabled then
        ns.SetUpdateEnabled(ns.HasActiveTimers())
    end
end

local function HasAttackableTarget()
    if type(UnitExists) == "function" and not UnitExists("target") then
        return false
    end
    if type(UnitCanAttack) == "function" and not UnitCanAttack("player", "target") then
        return false
    end
    if type(UnitGUID) ~= "function" then
        return false
    end
    local targetGUID = UnitGUID("target")
    -- A restricted GUID cannot be compared or tested against nil. The
    -- existence and hostility checks above already proved an attackable
    -- target, so a secret GUID still means "target present".
    if ns.IsSecretValue(targetGUID) then
        return true
    end
    return targetGUID ~= nil
end

local function GetEnemySwingSpeed()
    if not ns.enemyTargetGUID or type(UnitGUID) ~= "function" then
        return nil
    end

    local targetGUID = UnitGUID("target")
    -- Restricted identity values cannot be compared; without a comparable
    -- GUID the enemy swing cannot be attributed safely, so skip it.
    if ns.IsSecretValue(targetGUID) or ns.IsSecretValue(ns.enemyTargetGUID) then
        return nil
    end
    if ns.CanAccessValue(targetGUID) and ns.CanAccessValue(ns.enemyTargetGUID) then
        if targetGUID ~= ns.enemyTargetGUID then
            return nil
        end
    end

    local enemySpeed = type(UnitAttackSpeed) == "function" and ns.SafeNumber(UnitAttackSpeed("target")) or nil
    if enemySpeed and enemySpeed > 0 then
        return enemySpeed
    end

    return nil
end

function ns.RefreshEnemyTarget()
    local enemyTimer = ns.timers and ns.timers.enemy
    local hadTrackedTarget = ns.enemyTargetGUID ~= nil
    if (ns.IsRestrictedCombatLog and ns.IsRestrictedCombatLog()) or not HasAttackableTarget() then
        ns.enemyTargetGUID = nil
        ns.enemyTargetName = nil
        if hadTrackedTarget then
            ns.ResetTimer("enemy")
        end
        if ns.enemyBar and ns.enemyBar.labelText then
            if ns.SetBarLabelText then
                ns.SetBarLabelText(ns.enemyBar, "Enemy", true)
            else
                ns.enemyBar.labelText:SetText("Enemy")
            end
        end
        return
    end

    local targetGUID = UnitGUID("target")
    -- Restricted identity: keep the enemy bar alive without a comparable GUID.
    if ns.IsSecretValue(targetGUID) then
        targetGUID = nil
    end
    local targetChanged = ns.enemyTargetGUID ~= targetGUID
    ns.enemyTargetGUID = targetGUID
    -- Keep the raw name. A secret name can still be displayed by SetText
    -- (AllowedWhenTainted); it must never be compared or concatenated.
    local targetName
    if type(UnitName) == "function" then
        targetName = UnitName("target")
    end
    if not ns.IsSecretValue(targetName) and targetName == nil then
        targetName = "Enemy"
    end
    ns.enemyTargetName = targetName

    if targetChanged then
        ns.ResetTimer("enemy")
    end

    local targetSpeed = GetEnemySwingSpeed()
    if enemyTimer and targetSpeed and targetSpeed > 0 then
        enemyTimer.speed = targetSpeed
        enemyTimer.speedSource = "live"
        if enemyTimer.state ~= "swinging" then
            enemyTimer.duration = targetSpeed
        end
    end

    if ns.enemyBar and enemyTimer and enemyTimer.state ~= "swinging" and ns.enemyBar.labelText then
        local enemyName = ns.enemyTargetName
        if not ns.IsSecretValue(enemyName) and enemyName == nil then
            enemyName = "Enemy"
        end
        if ns.SetBarLabelText then
            ns.SetBarLabelText(ns.enemyBar, enemyName, true)
        else
            ns.enemyBar.labelText:SetText(enemyName)
        end
    end
end

---@param force boolean?
function ns.SyncAllTimerSpeeds(force)
    local now = ns.GetAlignedTime()
    if ns.timers.mh and ns.timers.mh.state == "swinging" then
        ns.SyncMeleeTimerSpeed("mh", now, force)
    end
    if ns.timers.oh and ns.timers.oh.state == "swinging" then
        ns.SyncMeleeTimerSpeed("oh", now, force)
    end
    if ns.timers.enemy and ns.timers.enemy.state == "swinging" then
        ns.SyncMeleeTimerSpeed("enemy", now, force)
    end
    if ns.timers.ranged and ns.timers.ranged.state == "swinging" then
        ns.SyncRangedTimerSpeed(now, force)
    end
end

---@param force boolean?
function ns.SanityCheckTimers(force)
    ns.SyncAllTimerSpeeds(force == true)
end

function ns.StartSanityTicker()
    if ns.sanityTicker then return end
    if not C_Timer or not C_Timer.NewTicker then return end
    ns.sanityTicker = C_Timer.NewTicker(1.0, function()
        ns.RefreshLatencyCache()
        if ns.HasActiveTimers() then
            ns.SanityCheckTimers(true)
        end
    end)
end

---@return nil
function ns.StopSanityTicker()
    if ns.sanityTicker then
        ns.sanityTicker:Cancel()
        ns.sanityTicker = nil
    end
end

---@param isInitialLogin boolean?
---@param isReloadingUi boolean?
function ns.OnPlayerEnteringWorld(isInitialLogin, isReloadingUi)
    ns.isMoving = false
    ns.lastStoppedMovingAt = nil
    ns.druidFormChangeTime = nil
    ns.casting = false
    ns.channeling = false
    ns.channelingSpellId = nil
    ns.currentCastSpellId = nil
    ns.currentCastStartTime = nil
    ns.lastGcdTime = nil
    ns.gcdDuration = 1.5
    ns.gcdActive = false
    ns.preventSwingReset = false
    ns.pauseSwingTime = nil
    ns.warriorOverpowerProcUntil = nil
    ns.RefreshLatencyCache()
    ClearHunterCastState(true)
    if ns.ClearWeavePreview then
        ns.ClearWeavePreview()
    end
    ns.extraAttackPending = 0
    ns.extraAttackExpiresAt = nil
    ClearPendingMeleeQueueState()
    ns.StopSanityTicker()
    ns.enemyTargetGUID = nil
    ns.enemyTargetName = nil
    ns.ResetTimer("mh")
    ns.ResetTimer("oh")
    ns.ResetTimer("ranged")
    ns.ResetTimer("enemy")
    ns.HideBars()
    if ns.UpdateOHBar then
        ns.UpdateOHBar()
    end
    if ns.ApplyBarTexture then
        ns.ApplyBarTexture(ns.GetBarTexture())
    end
    if ns.ApplyRangedBarTexture then
        ns.ApplyRangedBarTexture(ns.GetRangedBarTexture(), ns.GetBarTextureLayer())
    end
    if ns.ApplySparkSettings then
        ns.ApplySparkSettings(ns.GetSparkTexture(), ns.GetSparkWidth(), ns.GetSparkHeight())
    end
    if ns.ApplyBarBackgroundAlpha then
        ns.ApplyBarBackgroundAlpha(ns.GetBarBackgroundAlpha())
    end
    if ns.ApplyMinimalMode then
        ns.ApplyMinimalMode(ns.IsMinimalMode())
    end
    if ns.ApplyBarColors then
        ns.ApplyBarColors()
    end
    ns.RefreshUpdateLoop()
end

local SPEED_CHECK_INTERVAL = 0.10

-- Swing-source observability counters (diag only; never read for logic).
-- payloadRejects: PLAYER_SWING arrived with an unreadable duration.
-- speedFallbacks: a swing started without a native duration (equipped /
-- cached speed used). speedReadKeeps: throttled speed sync skipped while
-- a native PLAYER_SWING duration was authoritative.
ns.swingSourceStats = { payloadRejects = 0, speedFallbacks = 0, speedReadKeeps = 0 }

---@param field string
local function BumpSwingStat(field)
    local stats = ns.swingSourceStats
    if type(stats) == "table" and type(stats[field]) == "number" then
        stats[field] = stats[field] + 1
    end
end

--- Throttled sync of melee swing speed to the player's current
--  weapon speed. Used to detect and apply haste changes mid-swing.
--  @param slot (string) "mh", "oh", or "enemy"
--  @param now (number|nil) Current timestamp; defaults to GetAlignedTime()
--  @param force (boolean|nil) If true, skip the throttle check
--  @return (nil)
---@param slot string
---@param now number?
---@param force boolean?
function ns.SyncMeleeTimerSpeed(slot, now, force)
    local t = ns.timers[slot]
    if not t or t.state ~= "swinging" then return end

    now = now or ns.GetAlignedTime()
    if not force and now < (t.nextSpeedCheckAt or 0) then return end
    t.nextSpeedCheckAt = now + SPEED_CHECK_INTERVAL

    -- While a native PLAYER_SWING duration is authoritative for the current
    -- cycle, do not overwrite it from UnitAttackSpeed mid-swing.
    if t.nativeSwingUntil and now < t.nativeSwingUntil then
        BumpSwingStat("speedReadKeeps")
        return
    end

    local currentSpeed
    if slot == "enemy" then
        currentSpeed = GetEnemySwingSpeed()
    else
        local mhSpeed, ohSpeed = UnitAttackSpeed("player")
        currentSpeed = (slot == "oh") and ohSpeed or mhSpeed
        currentSpeed = ns.SafeNumber(currentSpeed)
    end
    if currentSpeed and currentSpeed > 0 then
        ns.RescaleTimer(slot, currentSpeed)
        if slot == "enemy" then
            t.speedSource = "live"
        end
    end
end

---@param now number?
---@param force boolean?
function ns.SyncRangedTimerSpeed(now, force)
    local t = ns.timers.ranged
    if not t or t.state ~= "swinging" then return end

    now = now or ns.GetAlignedTime()
    if ns.IsHunterRangedPinnedByMovement and ns.IsHunterRangedPinnedByMovement(now) then
        return
    end
    if not force and now < (t.nextSpeedCheckAt or 0) then return end
    t.nextSpeedCheckAt = now + SPEED_CHECK_INTERVAL

    -- Native PLAYER_SWING duration wins for the current ranged cycle.
    if t.nativeSwingUntil and now < t.nativeSwingUntil then
        BumpSwingStat("speedReadKeeps")
        return
    end

    local currentRangedHaste = GetPlayerRangedHastePercent()
    local autoShotStart, autoShotDuration = ns.GetAutoShotCooldown()
    if autoShotDuration and autoShotDuration > 0 then
        if autoShotStart and autoShotStart > 0 then
            local drift = math.abs((t.lastSwing or autoShotStart) - autoShotStart)
            t.duration = autoShotDuration
            t.speed = autoShotDuration
            -- Always invalidate hidden cast window cache on speed change;
            -- stale window bounds from old duration cause the hunter bar to miss its window
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
            if drift > 0.01 then
                t.lastSwing = autoShotStart
                if t.landingExpectedAt ~= nil then
                    t.landingExpectedAt = autoShotStart + autoShotDuration
                end
            end
        else
            -- Invalidate hidden cast window cache on speed change.
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
            ns.RescaleTimer("ranged", autoShotDuration)
        end
        t.hastePercent = currentRangedHaste
        return
    end

    -- On TBC Classic 2.5.5 (Legion-based client) UnitRangedDamage may return
    -- min damage (not weapon speed). Prefer the cached t.speed which was last
    -- set from GetSpellCooldown(75), then the 3rd return of UnitAttackSpeed("player")
    -- on WoW Forever, and fall back to UnitRangedDamage only when no cached speed exists.
    local _, _, unitAttackRangedSpeed = UnitAttackSpeed("player")
    unitAttackRangedSpeed = ns.SafeNumber(unitAttackRangedSpeed)
    local rangedDamageSpeed
    if type(UnitRangedDamage) == "function" then
        rangedDamageSpeed = UnitRangedDamage("player")
    end
    rangedDamageSpeed = ns.SafeNumber(rangedDamageSpeed)
    local rangedSpeedValue = (t.speed and t.speed > 0 and t.speed)
        or (unitAttackRangedSpeed and unitAttackRangedSpeed > 0 and unitAttackRangedSpeed)
        or rangedDamageSpeed
    if rangedSpeedValue and rangedSpeedValue > 0 then
        -- Invalidate hidden cast window cache on speed change (see above).
        t.hiddenCastWindowStart = nil
        t.hiddenCastWindowDuration = nil
        ns.RescaleTimer("ranged", rangedSpeedValue)
        t.hastePercent = currentRangedHaste
        return
    end

    local estimatedSpeed = EstimateSpeedFromHaste(t.speed, t.hastePercent, currentRangedHaste)
    if estimatedSpeed and estimatedSpeed > 0 then
        -- Invalidate hidden cast window cache on speed change (see above).
        t.hiddenCastWindowStart = nil
        t.hiddenCastWindowDuration = nil
        ns.RescaleTimer("ranged", estimatedSpeed)
        t.hastePercent = currentRangedHaste
    end
end

--- Start or restart a swing timer for the given slot.
--  Resolves weapon speed from UnitAttackSpeed() (melee and enemy) or from
--  GetAutoShotCooldown() / UnitRangedDamage() (ranged), stores it as the swing
--  duration and transitions the timer to "swinging". When startTime is given (a
--  combat-log timestamp) it becomes the swing base so the bar matches server
--  time; otherwise GetAlignedTime() is used.
--  @param slot (string) One of "mh", "oh", "ranged", "enemy"
--  @param _ (nil) Unused legacy parameter; kept so existing call sites stay valid
--  @param startTime (number|nil) Optional swing-start timestamp
--  @return (nil) Side-effect: updates ns.timers[slot]
--  @see ns.ResetTimer, ns.RescaleTimer
---@param slot string
---@param _ nil
---@param startTime number?
---@param explicitDuration SSTLuaValue? # secret durations are scrubbed via SafeNumber
function ns.StartSwing(slot, _, startTime, explicitDuration)
    local t = ns.timers[slot]
    if not t then return end

    local now = startTime or ns.GetAlignedTime()
    local explicitSpeed = ns.SafeNumber(explicitDuration)
    local speed

    if slot == "ranged" then
        local rangedHastePercent = GetPlayerRangedHastePercent()
        local autoShotStart, autoShotDuration = ns.GetAutoShotCooldown()
        if explicitSpeed and explicitSpeed > 0 then
            speed = explicitSpeed
            t.lastSwing = now
            t.hastePercent = rangedHastePercent
        elseif autoShotDuration and autoShotDuration > 0 then
            speed = autoShotDuration
            t.lastSwing = (autoShotStart and autoShotStart > 0) and autoShotStart or now
            t.hastePercent = rangedHastePercent
        else
            -- Prefer cached speed; UnitRangedDamage may return min damage on TBC Classic 2.5.6
            local _, _, unitAttackRangedSpeed = UnitAttackSpeed("player")
            unitAttackRangedSpeed = ns.SafeNumber(unitAttackRangedSpeed)
            local rangedDmgSpeed
            if type(UnitRangedDamage) == "function" then
                rangedDmgSpeed = UnitRangedDamage("player")
            end
            rangedDmgSpeed = ns.SafeNumber(rangedDmgSpeed)
            local s = (t.speed and t.speed > 0 and t.speed)
                or (unitAttackRangedSpeed and unitAttackRangedSpeed > 0 and unitAttackRangedSpeed)
                or rangedDmgSpeed
            speed = (s and s > 0) and s or 2.0
            t.lastSwing = now
            t.hastePercent = rangedHastePercent
        end
        t.hiddenCastWindowStart = nil
        t.hiddenCastWindowDuration = nil
    elseif slot == "enemy" then
        local enemySpeed = GetEnemySwingSpeed()
        if enemySpeed and enemySpeed > 0 then
            speed = enemySpeed
            t.speedSource = "live"
        elseif t.speed and t.speed > 0 then
            speed = t.speed
            t.speedSource = "cached"
        else
            speed = 2.0
            t.speedSource = "fallback"
        end
        t.lastSwing = now
    else
        if not explicitSpeed then
            BumpSwingStat("speedFallbacks")
        end
        local mhSpeed, ohSpeed = UnitAttackSpeed("player")
        mhSpeed = ns.SafeNumber(mhSpeed)
        ohSpeed = ns.SafeNumber(ohSpeed)
        if slot == "mh" then
            speed = (explicitSpeed and explicitSpeed > 0 and explicitSpeed)
                or ((mhSpeed and mhSpeed > 0) and mhSpeed)
                or ((t.speed and t.speed > 0) and t.speed or 2.0)
        else
            local resolvedOhSpeed = (explicitSpeed and explicitSpeed > 0 and explicitSpeed) or ohSpeed
            if not resolvedOhSpeed or resolvedOhSpeed <= 0 then
                ns.ResetTimer("oh")
                return
            end
            speed = resolvedOhSpeed
        end
        t.lastSwing = now
    end

    t.duration = speed
    t.speed = speed
    t.state = "swinging"
    t.nextSpeedCheckAt = now
    -- PLAYER_SWING hands us the real cycle duration; keep it authoritative
    -- until this swing ends instead of letting the throttled speed sync
    -- overwrite it (Blizzard only re-derives speed on weapon change).
    t.nativeSwingUntil = (explicitSpeed and explicitSpeed > 0) and (now + speed) or nil

    if t.nativeSwingUntil then
        t.nextSpeedCheckAt = now + SPEED_CHECK_INTERVAL
    elseif slot == "ranged" then
        ns.SyncRangedTimerSpeed(now, true)
    else
        ns.SyncMeleeTimerSpeed(slot, now, true)
    end

    ns.RefreshUpdateLoop()
    if ns.ApplyVisibility then
        ns.ApplyVisibility()
    end
end

---@param startTime number?
---@return boolean
function ns.StartEnemySwing(startTime)
    if not ns.enemyTargetGUID then
        return false
    end

    ns.StartSwing("enemy", nil, startTime or ns.GetAlignedTime())
    return ns.timers.enemy and ns.timers.enemy.state == "swinging"
end

---@param startTime number?
---@param explicitDuration SSTLuaValue? # secret durations are scrubbed via SafeNumber
---@return boolean
function ns.StartRangedSwing(startTime, explicitDuration)
    local t = ns.timers.ranged
    if not t then
        return false
    end

    local now = startTime or ns.GetAlignedTime()
    local dedupeWindow = math.max(RANGED_START_DEDUPE_WINDOW, (ns.cachedLatency or 0) + 0.05)
    if t.state == "swinging" and t.lastRangedStartTime and t.lastRangedStartTime > 0 then
        local elapsed = now - t.lastRangedStartTime
        if elapsed >= 0 and elapsed < dedupeWindow then
            return false
        end
    end

    ns.StartSwing("ranged", nil, now, explicitDuration)
    t.lastRangedStartTime = now
    ns.hunterSteadyShotEndedInRedZone = nil
    if ns.UpdateCastZoneVisual then
        ns.UpdateCastZoneVisual()
    end
    return true
end

--- Slots that can carry a deferred native landing (hoisted: the fallback runs
--  every frame, so it must not allocate).
local SWING_LANDING_SLOTS = { "mh", "oh", "ranged" }

--- Schedule the landing callbacks for a native PLAYER_SWING start.
--  PLAYER_SWING fires at swing *start*; the class callbacks and the landing
--  flash expect the swing *land* instant. The CLEU path fires them at landing
--  when the combat log is readable; this schedule is both the restricted-log
--  fallback and the de-duplication guard.
--  @param slot (string) Timer slot ("mh", "oh", or "ranged")
--  @param startTime (number) Swing start timestamp
--  @param duration (number|nil) Native cycle duration in seconds
--  @return (nil)
---@param slot string
---@param startTime number?
---@param duration number?
function ns.ScheduleSwingLanding(slot, startTime, duration)
    local t = ns.timers and ns.timers[slot]
    -- A slot that did not actually start (no off-hand weapon, phantom ranged
    -- timer) must not fire a landing callback for a swing that never happened.
    if not t or t.state ~= "swinging" then return end
    local span = ns.SafeNumber(duration) or t.duration or t.speed
    if not span or span <= 0 then return end
    t.landingPending = true
    t.landingFired = false
    t.landingExpectedAt = (startTime or ns.GetAlignedTime()) + span
end

--- Fire the landing callbacks for a native swing exactly once.
--  No-op when no landing is pending or it already fired, so the combat-log
--  and timer-based signals can never double-fire the same swing.
--  @param slot (string) Timer slot ("mh", "oh", or "ranged")
--  @return (nil)
---@param slot string
---@param succeeded boolean?
function ns.FireSwingLanding(slot, succeeded)
    local t = ns.timers and ns.timers[slot]
    if t then
        if t.landingFired or not t.landingPending then return end
        t.landingPending = false
        t.landingFired = true
        t.landingExpectedAt = nil
    end
    if slot == "ranged" then
        if ns.OnRangedSwing then ns.OnRangedSwing() end
    elseif ns.OnMeleeSwing then
        ns.OnMeleeSwing(slot)
    end
    if succeeded == true and ns.TriggerSwingLandingFlash then
        ns.TriggerSwingLandingFlash(slot)
    end
end

--- Fire any landing whose expected time has arrived.
--  Fallback for pages where the combat log is restricted, so a swing cannot
--  land without its class callbacks running.
--  @param now (number|nil) Current aligned time
--  @return (nil)
---@param now number?
function ns.UpdatePendingSwingLandings(now)
    local timers = ns.timers
    if not timers then return end
    now = now or ns.GetAlignedTime()
    for i = 1, #SWING_LANDING_SLOTS do
        local slot = SWING_LANDING_SLOTS[i]
        local t = timers[slot]
        if t and t.landingPending and t.landingExpectedAt and now >= t.landingExpectedAt then
            ns.FireSwingLanding(slot)
        end
    end
end

--- Native PLAYER_SWING event handler for WoW Forever (C_SwingTimer).
--  Maps Enum.PlayerSwingType (0=MainHand, 1=OffHand, 2=Ranged) to SST's
--  existing timer slots. PLAYER_SWING fires at swing *start*, so the timer is
--  started here while the landing callbacks are deferred to the land instant.
--  @param swingDuration (number) Weapon swing duration in seconds from the event
--  @param swingType (number) Enum.PlayerSwingType value (0, 1, or 2)
--  @return (nil)
---@param slot string
---@param now number
local function FlushPriorPendingLanding(slot, now)
    local t = ns.timers and ns.timers[slot]
    if t and t.landingPending and not t.landingFired
        and t.lastSwing and (now - t.lastSwing) >= 0.15
        and ns.FireSwingLanding then
        ns.FireSwingLanding(slot)
    end
end

---@param swingDuration SSTLuaValue
---@param swingType SSTLuaValue
function ns.HandlePlayerSwing(swingDuration, swingType)
    local duration = ns.SafeNumber(swingDuration)
    local sType = ns.SafeNumber(swingType)
    if not sType then return end
    if duration == nil then
        -- Secret/malformed PLAYER_SWING duration: the swing still starts
        -- from equipped speed (StartSwing fallback), counted for diag.
        BumpSwingStat("payloadRejects")
    end

    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    ---@type table?
    local swingEnum = enumTbl and enumTbl.PlayerSwingType
    ---@type number
    local mhType = (swingEnum and swingEnum.MainHand) or 0
    ---@type number
    local ohType = (swingEnum and swingEnum.OffHand) or 1
    ---@type number
    local rangedType = (swingEnum and swingEnum.Ranged) or 2
    local now = ns.GetAlignedTime()

    if sType == mhType then
        FlushPriorPendingLanding("mh", now)
        ns.StartSwing("mh", nil, now, duration)
        ns.ScheduleSwingLanding("mh", now, duration)
    elseif sType == ohType then
        FlushPriorPendingLanding("oh", now)
        ns.StartSwing("oh", nil, now, duration)
        ns.ScheduleSwingLanding("oh", now, duration)
    elseif sType == rangedType then
        FlushPriorPendingLanding("ranged", now)
        if ns.StartRangedSwing(now, duration) then
            local rangedTimer = ns.timers and ns.timers.ranged
            if rangedTimer then
                rangedTimer.lastNativeStartAt = now
            end
            ns.lastPlayerSwingAt = now
            ns.ScheduleSwingLanding("ranged", now, duration)
        end
    end
end

--- WEAPON_SLOT_CHANGED restart: Blizzard resets the swing cycle on weapon
--- swap at the newly equipped speed (SwedgeTimer swing_source parity).
--- SST previously only resynced speed via SanityCheckTimers, leaving a
--- stale-duration bar until the next swing. A slot whose weapon vanished
--- (no readable speed) clears its cycle.
function ns.HandleWeaponSlotChanged()
    -- Forever-only behavior change: Classic keeps its shipped
    -- SanityCheckTimers resync path untouched.
    if ns.isForever ~= true then return end
    if type(UnitAttackSpeed) ~= "function" then return end
    local now = ns.GetAlignedTime()
    local mhSpeed, ohSpeed = UnitAttackSpeed("player")
    mhSpeed = ns.SafeNumber(mhSpeed)
    ohSpeed = ns.SafeNumber(ohSpeed)
    local mhTimer = ns.timers and ns.timers.mh
    if mhTimer and mhTimer.state == "swinging" then
        if mhSpeed ~= nil and mhSpeed > 0 then
            ns.StartSwing("mh", nil, now, mhSpeed)
            ns.ScheduleSwingLanding("mh", now, mhSpeed)
        else
            ns.ResetTimer("mh")
        end
    end
    local ohTimer = ns.timers and ns.timers.oh
    if ohTimer and ohTimer.state == "swinging" then
        if ohSpeed ~= nil and ohSpeed > 0 then
            ns.StartSwing("oh", nil, now, ohSpeed)
            ns.ScheduleSwingLanding("oh", now, ohSpeed)
        else
            ns.ResetTimer("oh")
        end
    end
end

---@param now number
function ns.AdjustSwingTimesAfterPause(now)
    if not ns.pauseSwingTime then
        return
    end

    local offset = now - ns.pauseSwingTime
    ns.pauseSwingTime = nil

    if ns.timers.mh.state == "swinging" then
        ns.timers.mh.lastSwing = ns.timers.mh.lastSwing + offset
        if ns.timers.mh.landingExpectedAt ~= nil then
            ns.timers.mh.landingExpectedAt = ns.timers.mh.landingExpectedAt + offset
        end
        if ns.timers.mh.nativeSwingUntil ~= nil then
            ns.timers.mh.nativeSwingUntil = ns.timers.mh.nativeSwingUntil + offset
        end
    end
    if ns.timers.oh.state == "swinging" then
        ns.timers.oh.lastSwing = ns.timers.oh.lastSwing + offset
        if ns.timers.oh.landingExpectedAt ~= nil then
            ns.timers.oh.landingExpectedAt = ns.timers.oh.landingExpectedAt + offset
        end
        if ns.timers.oh.nativeSwingUntil ~= nil then
            ns.timers.oh.nativeSwingUntil = ns.timers.oh.nativeSwingUntil + offset
        end
    end
end

---@param primaryArg SSTLuaValue
---@param spellId SSTLuaValue
---@return number|string?
local function ResolveSpellcastEventSpell(primaryArg, spellId)
    -- UNIT_SPELLCAST_* payload fields can be secret on restricted clients
    -- (SecretWhenUnitSpellCastRestricted). Scrub first so none of the checks
    -- below can ever compare or pattern-match a secret value.
    local safeSpellId, safePrimary = ns.Scrub(spellId, primaryArg)
    ---@cast safeSpellId number|string?
    ---@cast safePrimary number|string?
    -- Defence in depth: if the scrubber was unavailable, never let a secret
    -- reach the comparisons below.
    if ns.IsSecretValue(safeSpellId) then
        safeSpellId = nil
    end
    if ns.IsSecretValue(safePrimary) then
        safePrimary = nil
    end

    if safeSpellId ~= nil then
        return safeSpellId
    end

    if type(safePrimary) == "number" then
        return safePrimary
    end

    if type(safePrimary) ~= "string" or safePrimary == "" then
        return nil
    end

    -- Modern/Anniversary UNIT_SPELLCAST_* payloads can provide castGUID as the
    -- primary argument when spellId is absent. Never treat castGUID as a spell token.
    if safePrimary:match("^Cast%-%") then
        return nil
    end

    return safePrimary
end

local HUNTER_FEIGN_DEATH_ID = 5384
local HUNTER_FEIGN_DEATH_NAME = ns.GetSpellInfo and (ns.GetSpellInfo(HUNTER_FEIGN_DEATH_ID) or "Feign Death")
    or "Feign Death"
-- Resolved at query time (not cached at load) so the probe always matches
-- the client family detected for this session.
---@return number
local function GetGcdQuerySpellId()
    return (ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()) or 61304
end

---@param spellToken number|string
---@return number?, number?
local function QuerySpellCooldown(spellToken)
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellCooldown) == "function" then
        local ok, cooldownInfo = pcall(cSpell.GetSpellCooldown, spellToken)
        if ok and type(cooldownInfo) == "table" and not ns.IsSecretValue(cooldownInfo) then
            ---@cast cooldownInfo SSTSpellCooldownInfo
            local startTime = ns.SafeNumber(cooldownInfo.startTime or cooldownInfo.start_time)
            local duration = ns.SafeNumber(cooldownInfo.duration)
            local enabled = cooldownInfo.isEnabled
            if enabled == nil then
                enabled = cooldownInfo.enabled
            end
            if ns.IsSecretValue(enabled) then
                enabled = nil
            end
            if (enabled == nil or enabled == true or enabled == 1) and type(startTime) == "number"
                and type(duration) == "number" and duration > 0 then
                return startTime, duration
            end
        end
    end

    if type(GetSpellCooldown) == "function" then
        local rawStart, rawDuration, rawEnabled = GetSpellCooldown(spellToken)
        local startTime = ns.SafeNumber(rawStart)
        local duration = ns.SafeNumber(rawDuration)
        ---@type (number|boolean)?
        local enabled = rawEnabled
        if ns.IsSecretValue(enabled) then
            enabled = nil
        end
        if (enabled == nil or enabled == true or enabled == 1) and type(startTime) == "number"
            and type(duration) == "number" and duration > 0 then
            return startTime, duration
        end
    end

    return nil, nil
end

---@param now number?
---@param allowFallback boolean?
local function RefreshGcdWindow(now, allowFallback)
    local queryNow = now or ns.GetAlignedTime()
    -- Never re-arm a GCD that is still running (SwedgeTimer's LibGlobalCooldown
    -- rule): cast events fire several times per GCD (start, success, stop), and
    -- re-stamping lastGcdTime on each one stretched the displayed window.
    local gcdLocked = ns.gcdActive == true
        and type(ns.lastGcdTime) == "number"
        and type(ns.gcdDuration) == "number"
        and queryNow < ns.lastGcdTime + ns.gcdDuration
    local startTime, duration = QuerySpellCooldown(GetGcdQuerySpellId())
    if type(startTime) == "number" and type(duration) == "number" and duration > 0 then
        local startedAt = (startTime > 0 and startTime) or queryNow
        -- A fallback/object stamp may be re-stamped to the numeric start;
        -- a genuine numeric stamp is never re-stamped while locked.
        local prevGcdTime = ns.lastGcdTime
        if gcdLocked and ns.gcdStampFallback ~= true and type(prevGcdTime) == "number" and startedAt <= prevGcdTime then
            return
        end
        ns.lastGcdTime = startedAt
        ns.gcdDuration = duration
        ns.gcdActive = true
        ns.gcdDurationObject = nil
        ns.gcdStampFallback = false
        return
    end

    -- WoW Forever shrouds the numeric GCD read; the opaque DurationObject
    -- is the secret-safe source (widget sink in the UI GCD ticker).
    -- On Classic/Anniversary/Titanforge, numeric QuerySpellCooldown is
    -- authoritative, so nil there genuinely means no active GCD.
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if ns.isForever == true and type(cSpell) == "table" and type(cSpell.GetSpellCooldownDuration) == "function" then
        local ok, durObj = pcall(cSpell.GetSpellCooldownDuration, GetGcdQuerySpellId(), false)
        if ok and type(durObj) == "table" then
            local durKnownZero = false
            local durKnownActive = false
            ---@cast durObj { IsZero?: fun(self: table): boolean }
            if type(durObj.IsZero) == "function" then
                local okZ, isZero = pcall(durObj.IsZero, durObj)
                if okZ and not ns.IsSecretValue(isZero) then
                    if isZero == true then
                        durKnownZero = true
                    elseif isZero == false then
                        durKnownActive = true
                    end
                end
            end
            if not durKnownZero and (allowFallback == true or durKnownActive) then
                if gcdLocked then
                    return
                end
                ns.gcdDurationObject = durObj
                ns.lastGcdTime = queryNow
                ns.gcdDuration = ns.GetPhysicalGcdDuration and ns.GetPhysicalGcdDuration() or 1.5
                ns.gcdActive = true
                ns.gcdStampFallback = true
                return
            end
        end
    end
    if not gcdLocked then
        ns.gcdDurationObject = nil
    end

    if allowFallback then
        if gcdLocked then
            return
        end
        ns.lastGcdTime = queryNow
        ns.gcdDuration = ns.GetPhysicalGcdDuration and ns.GetPhysicalGcdDuration() or 1.5
        ns.gcdActive = true
        ns.gcdStampFallback = true
    elseif not gcdLocked then
        ns.gcdActive = false
    end
end

---@param spellValue number|string?
---@return boolean
local function IsHunterFeignDeathSpell(spellValue)
    if spellValue == nil then
        return false
    end

    local spellId = tonumber(spellValue)
    if spellValue == HUNTER_FEIGN_DEATH_ID or spellValue == HUNTER_FEIGN_DEATH_NAME then
        return true
    end
    return spellId ~= nil and spellId == HUNTER_FEIGN_DEATH_ID
end

---@param spellToken number|string
---@param fallbackDuration number?
---@return number
local function GetHunterStoredCastDuration(spellToken, fallbackDuration)
    local resolvedDuration = tonumber(fallbackDuration)

    -- Probe cast time the Weaving way (GetSpellCastTimeMs): ns.GetSpellInfo
    -- slot 4 is powerCost on the legacy tuple and castTime in seconds on
    -- the C_Spell-backed tuple, so it can never be read as castTimeMs.
    local castTimeSec = nil
    ---@type (fun(spell: number|string):string, string, number, number, number, number, number, number)?
    local legacyFn = rawget(_G, "GetSpellInfo")
    if type(legacyFn) == "function" then
        local ok, _, _, _, _, _, _, castTimeMs = pcall(legacyFn, spellToken)
        if ok then
            local ms = ns.SafeNumber(castTimeMs)
            if ms ~= nil and ms > 0 then
                castTimeSec = ms / 1000
            end
        end
    end
    if castTimeSec == nil then
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        ---@type (fun(spell: number|string):{ castTime: number? })?
        local cFn = type(cSpell) == "table" and cSpell.GetSpellInfo or nil
        if type(cFn) == "function" then
            local ok, info = pcall(cFn, spellToken)
            if ok and type(info) == "table" then
                local ct = ns.SafeNumber(info.castTime)
                if ct ~= nil and ct > 0 then
                    castTimeSec = ct > 20 and ct / 1000 or ct
                end
            end
        end
    end
    if castTimeSec ~= nil and castTimeSec > 0 then
        resolvedDuration = math.max(castTimeSec, 0.01)
    end

    if not resolvedDuration or resolvedDuration <= 0 then
        resolvedDuration = math.max(ns.CAST_WINDOW or 0.5, 0.01)
    end

    return math.max(resolvedDuration, 0.01)
end
ns.GetHunterStoredCastDuration = GetHunterStoredCastDuration

---@param spellToken number|string?
---@param fallbackStartTime number?
---@param fallbackDuration number?
---@return boolean
local function SeedHunterStoredCastState(spellToken, fallbackStartTime, fallbackDuration)
    if spellToken == nil then
        return false
    end
    if ns.playerClass ~= "HUNTER" or not ns.IsHunterCastSpell or not ns.IsHunterCastSpell(spellToken) then
        return false
    end

    if ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellToken) then
        return false
    end

    local storedSpell = spellToken
    local startTime = tonumber(fallbackStartTime) or ns.GetAlignedTime()
    local duration = GetHunterStoredCastDuration(spellToken, fallbackDuration)

    if type(ns.GetUnitCastingSpellInfo) == "function" then
        local liveSpell, _, startTimeMs, endTimeMs = ns.GetUnitCastingSpellInfo("player")
        if liveSpell and ns.IsHunterCastSpell(liveSpell) and not (ns.IsAutoShotSpell and ns.IsAutoShotSpell(liveSpell)) then
            storedSpell = liveSpell
            if startTimeMs and startTimeMs > 0 then
                startTime = (startTimeMs / 1000)
            end
            if endTimeMs and startTimeMs and endTimeMs > startTimeMs then
                duration = math.max((endTimeMs - startTimeMs) / 1000, 0.01)
            end
        end
    end

    ns.hunterCastActive = true
    ns.hunterCastSpellId = storedSpell
    ns.hunterCastStartTime = startTime
    ns.hunterCastDuration = duration
    return true
end

-- Pause rules: the shared list, plus Forever's Slam rule (Improved Slam
-- removes the swing delay; without the talent the cast still pushes the swing).
---@param spellToken number|string?
---@param spellIdNumber number?
---@return boolean
local function ShouldPauseSwingForSpell(spellToken, spellIdNumber)
    if ns.PAUSE_SWING_SPELLS and ((spellToken ~= nil and ns.PAUSE_SWING_SPELLS[spellToken])
            or (spellIdNumber ~= nil and ns.PAUSE_SWING_SPELLS[spellIdNumber])) then
        return true
    end
    return ns.isForever == true and ns.ForeverSlamPausesSwing ~= nil
        and ns.ForeverSlamPausesSwing(spellIdNumber) == true
end

---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleSpellcastStart(unit, castGUIDOrSpellName, spellId)
    -- Classic/BCC payloads provide castGUID + spellID; older paths may still pass
    -- spellName/rank, so resolve whichever spell token is actually present.
    if unit ~= "player" then return end
    ns.RefreshLatencyCache()
    local now = ns.GetAlignedTime()

    -- Track the live GCD window with Anniversary-safe cooldown queries and a
    -- fixed-duration fallback only when the API has not populated yet.
    RefreshGcdWindow(now, true)
    local castWindow = math.max(ns.CAST_WINDOW or 0.5, 0.01)
    local spellToken = ResolveSpellcastEventSpell(castGUIDOrSpellName, spellId)
    local isHunterCastSpell = ns.playerClass == "HUNTER" and ns.IsHunterCastSpell and ns.IsHunterCastSpell(spellToken)
    if ns.playerClass == "HUNTER" and not isHunterCastSpell and type(ns.GetUnitCastingSpellInfo) == "function" then
        local liveSpell = ns.GetUnitCastingSpellInfo("player")
        if liveSpell and ns.IsHunterCastSpell and ns.IsHunterCastSpell(liveSpell) then
            spellToken = liveSpell
            isHunterCastSpell = true
        end
    end
    local spellIdNumber = tonumber(spellToken)
    local isAutoShotSpell = isHunterCastSpell and ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellToken)
    ns.casting = true
    ns.currentCastSpellId = spellToken
    ns.currentCastStartTime = now
    ns.lastResolvedHunterCastToken = isHunterCastSpell and spellToken or nil
    ns.lastResolvedHunterCastAt = isHunterCastSpell and now or nil
    if isHunterCastSpell and not isAutoShotSpell then
        SeedHunterStoredCastState(spellToken, now, castWindow)
    else
        ns.hunterCastStartTime = nil
        ns.hunterCastDuration = nil
    end
    ns.preventSwingReset = ns.preventSwingReset
        or (ns.NO_RESET_SWING_SPELLS
            and ((spellToken and ns.NO_RESET_SWING_SPELLS[spellToken]) or (spellIdNumber and ns.NO_RESET_SWING_SPELLS[spellIdNumber])))
    if ShouldPauseSwingForSpell(spellToken, spellIdNumber) and not ns.pauseSwingTime then
        ns.pauseSwingTime = ns.GetAlignedTime()
    end
    ns.RefreshUpdateLoop()
end

-- Track GCD for the GCD ticker bar.
-- Prefer the live cooldown query for the client's GCD probe spell, with a 1.5s
-- fallback when the client has not populated the cooldown yet.
local GCD_DURATION = 1.5
---@return number
function ns.GetGcdDuration()
    -- Prefer the duration measured from the client cooldown query; the constant
    -- is only the pre-query fallback. Returning the constant unconditionally let
    -- the GCD ticker and the state machine disagree about the current GCD.
    return ns.gcdDuration or GCD_DURATION
end

--- GCD length that actually governs an instant cast.
--  Rogues and cat-form druids have a 1-second physical GCD; every caster
--  (and every other melee) is on the 1.5s spell GCD. Used for the swing-bar
--  markers and the fallback window, so a rogue's marker is not 0.5s late.
--  @return (number) GCD length in seconds
---@return number
function ns.GetPhysicalGcdDuration()
    local short = ns.playerClass == "ROGUE"
        or (ns.playerClass == "DRUID" and ns.IsDruidCatFormActive and ns.IsDruidCatFormActive())
    if short then
        return 1.0
    end
    return GCD_DURATION
end

--- Re-read the GCD from the client on a cooldown update.
--  Item uses and any GCD that does not raise a cast event are only visible
--  through SPELL_UPDATE_COOLDOWN. No fallback: a read that returns nothing
--  leaves the previous window alone instead of inventing a new one.
function ns.PollGcd()
    RefreshGcdWindow(ns.GetAlignedTime(), false)
end

---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleSpellcastChannelStart(unit, castGUIDOrSpellName, spellId)
    if unit ~= "player" then return end
    ns.RefreshLatencyCache()
    RefreshGcdWindow(ns.GetAlignedTime(), true)
    local spellToken = ResolveSpellcastEventSpell(castGUIDOrSpellName, spellId)
    local spellIdNumber = tonumber(spellToken)
    ns.casting = true
    ns.channeling = true
    ns.channelingSpellId = spellToken
    ns.currentCastSpellId = spellToken
    if ns.playerClass == "HUNTER" and ns.IsHunterCastSpell and ns.IsHunterCastSpell(spellToken) then
        ns.hunterCastActive = true
        ns.hunterCastSpellId = spellToken
    end
    ns.preventSwingReset = ns.NO_RESET_SWING_SPELLS
        and
        ((spellToken and ns.NO_RESET_SWING_SPELLS[spellToken]) or (spellIdNumber and ns.NO_RESET_SWING_SPELLS[spellIdNumber]))
    ns.RefreshUpdateLoop()
end

--- End a player cast. UNIT_SPELLCAST_STOP and UNIT_SPELLCAST_CHANNEL_STOP
--  need identical cleanup, so both names point at this one implementation
--  rather than at two copies that can drift apart.
--  @param unit (string) Unit token from the event payload
--  @return (nil)
---@param unit string
local function EndPlayerCast(unit)
    if unit ~= "player" then return end
    ns.casting = false
    ns.channeling = false
    ns.channelingSpellId = nil
    ns.currentCastSpellId = nil
    ns.currentCastStartTime = nil
    -- A hunter's stored cast window survives the stop event and is cleared by
    -- the success/failure handlers instead; everything else clears immediately.
    if not (ns.playerClass == "HUNTER" and ns.hunterCastActive and ns.hunterCastSpellId and ns.IsHunterCastSpell
            and ns.IsHunterCastSpell(ns.hunterCastSpellId --[[@as number|string]]) and ns.hunterCastDuration and ns.hunterCastDuration > 0) then
        ClearHunterCastState(false)
    end
    -- A cancelled cast (movement, /stopcasting) ends here without FAILED/INTERRUPTED.
    -- Leaving pauseSwingTime set pins the melee display to the pause stamp until
    -- combat ends, so always settle the pause from the stop path too.
    if ns.pauseSwingTime then
        ns.AdjustSwingTimesAfterPause(ns.GetAlignedTime())
    end
    ns.preventSwingReset = false
    ns.RefreshUpdateLoop()
end

ns.HandleSpellcastStop = EndPlayerCast
ns.HandleSpellcastChannelStop = EndPlayerCast

---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleSpellcastDelayed(unit, castGUIDOrSpellName, spellId)
    ns.RefreshLatencyCache()
    if unit ~= "player" or ns.playerClass ~= "HUNTER" then
        return
    end

    local spellToken = ResolveSpellcastEventSpell(castGUIDOrSpellName, spellId)
    if not (ns.IsHunterActualCastSpell and ns.IsHunterActualCastSpell(spellToken)) then
        if type(ns.GetUnitCastingSpellInfo) == "function" then
            spellToken = ns.GetUnitCastingSpellInfo("player")
        end
    end

    if not (spellToken and ns.IsHunterActualCastSpell and ns.IsHunterActualCastSpell(spellToken)) then
        return
    end

    ns.currentCastSpellId = spellToken
    ns.lastResolvedHunterCastToken = spellToken
    ns.lastResolvedHunterCastAt = ns.GetAlignedTime()
    SeedHunterStoredCastState(spellToken, ns.GetAlignedTime(), ns.hunterCastDuration)
    ns.RefreshUpdateLoop()
end

---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleSpellcastInterruptedOrFailed(unit, castGUIDOrSpellName, spellId)
    if unit ~= "player" then return end
    ns.RefreshLatencyCache()
    local now = ns.GetAlignedTime()
    local spellToken = ResolveSpellcastEventSpell(castGUIDOrSpellName, spellId)
    local spellIdNumber = tonumber(spellToken)
    if ShouldPauseSwingForSpell(spellToken, spellIdNumber) and ns.pauseSwingTime then
        ns.AdjustSwingTimesAfterPause(now)
    end
    if ns.playerClass == "WARRIOR" and ns.warriorQueuedMeleeSpell then
        if not spellToken or IsWarriorQueuedMeleeSpell(spellToken) then
            ClearPendingMeleeQueueState()
        end
    elseif ns.playerClass == "DRUID" and ns.druidQueuedMeleeSpell then
        if not spellToken or IsDruidQueuedMeleeSpell(spellToken) then
            ClearPendingMeleeQueueState()
        end
    elseif ns.playerClass == "HUNTER" and ns.hunterQueuedMeleeSpell then
        if not spellToken or IsHunterQueuedMeleeSpell(spellToken) then
            ClearPendingMeleeQueueState()
        end
    end
    ns.casting = false
    ns.channeling = false
    ns.channelingSpellId = nil
    if ns.playerClass == "HUNTER" then
        -- Match ID, numeric string and localized name through the shared
        -- helper: a name-only payload on a non-enUS client must still register.
        local isSteady = ns.IsSteadyShotSpell and (ns.IsSteadyShotSpell(spellToken)
            or ns.IsSteadyShotSpell(ns.currentCastSpellId)
            or ns.IsSteadyShotSpell(ns.hunterCastSpellId --[[@as number|string?]]))
        if isSteady then
            local tRanged = ns.timers and ns.timers.ranged
            if tRanged and tRanged.duration and tRanged.duration > 0 then
                local windowEnd = tRanged.lastSwing + tRanged.duration
                local latencyBuffer = math.max(ns.cachedLatency or 0, 0.05) + 0.15
                local graceAllowance = ns.STEADY_SHOT_GRACE or 0.5
                if now <= (windowEnd + latencyBuffer + graceAllowance) then
                    ns.hunterSteadyShotEndedInRedZone = now
                end
            end
        end
        if ns.hunterCastActive then
            ClearHunterCastState(true)
        end
    end
    -- A failed or interrupted cast must not leave cast identity behind. A stale
    -- token otherwise survives into HandleSpellcastSucceeded, which re-attributes
    -- it to the next successful cast and fabricates a red-zone Steady Shot that
    -- never landed. This also restores the pre-existing cleanup for all classes.
    ns.currentCastSpellId = nil
    ns.currentCastStartTime = nil
    ns.lastResolvedHunterCastToken = nil
    ns.lastResolvedHunterCastAt = nil
    ns.preventSwingReset = false
    RefreshGcdWindow(now, false)
    ns.RefreshUpdateLoop()
end

--- Apply parry haste to a melee timer when the player parries an incoming
--  attack. Classic rule: reduce the remaining time by 40% of the current swing
--  duration, but never below 20% remaining.
--  @param slot (string) The timer slot ("mh" or "oh")
--  @param eventTime (number|nil) Timestamp of the parry event
--  @return (nil)
---@param slot string
---@param eventTime number?
function ns.ApplyParryHaste(slot, eventTime)
    local t = ns.timers[slot]
    if not t or t.state ~= "swinging" then return end

    local now = eventTime or ns.GetAlignedTime()
    local remaining = (t.lastSwing + t.duration) - now
    local floor = 0.2 * t.duration

    if remaining <= floor then
        return -- already nearly ready; no change
    end

    local reduction = 0.4 * t.duration
    local newRemaining = math.max(remaining - reduction, floor)
    -- Shift lastSwing so the bar reflects the new remaining time
    t.lastSwing = now + newRemaining - t.duration
    if t.landingExpectedAt ~= nil then
        -- Keep the scheduled landing in step with the hastened bar
        -- (same rule as RescaleTimer; Forever native landings only).
        t.landingExpectedAt = t.lastSwing + t.duration
    end
    t.nextSpeedCheckAt = now
end

-- Reset a timer slot to idle.
---@param slot string
function ns.ResetTimer(slot)
    local t = ns.timers[slot]
    if not t then return end
    t.state = "idle"
    t.lastSwing = 0.0
    t.duration = 0.0
    t.speed = 0.0
    t.hastePercent = nil
    t.speedSource = nil
    t.nextSpeedCheckAt = 0.0
    t.hiddenCastWindowStart = nil
    t.hiddenCastWindowDuration = nil
    t.lastRangedStartTime = 0.0
    t.nativeSwingUntil = nil
    t.lastNativeStartAt = nil
    t.landingPending = false
    t.landingFired = false
    t.landingExpectedAt = nil

    ns.RefreshUpdateLoop()
    if slot == "ranged" then
        if ns.ClearHunterCastState then
            ns.ClearHunterCastState(true)
        end
        if ns.UpdateCastZoneVisual then
            ns.UpdateCastZoneVisual()
        end
    end
    if ns.ApplyVisibility then
        ns.ApplyVisibility()
    end
end

-- Rescale remaining time proportionally when weapon speed changes mid-swing.
-- Called by event-driven sync helpers and their throttled fallback.
---@param slot string
---@param newSpeed number
function ns.RescaleTimer(slot, newSpeed)
    local t = ns.timers[slot]
    if not t or t.state ~= "swinging" or t.duration <= 0 then return end
    if math.abs(t.duration - newSpeed) < 0.01 then return end

    local now = ns.GetAlignedTime()
    local remaining = (t.lastSwing + t.duration) - now
    if remaining < 0 then remaining = 0 end
    local ratio = newSpeed / t.duration
    local newRemaining = remaining * ratio

    t.duration = newSpeed
    t.speed = newSpeed
    t.lastSwing = now + newRemaining - newSpeed
    if t.landingExpectedAt ~= nil then
        -- Keep the scheduled landing in step with the rescaled bar
        -- (Forever native landings only; field is nil on Classic paths).
        t.landingExpectedAt = t.lastSwing + newSpeed
    end
end

-- ============================================================
-- CLEU dispatch
-- ============================================================

-- Returns the current player GUID. Cached at first call since it never changes.
---@type string?
local playerGUID
---@return string?
local function GetPlayerGUID()
    if not playerGUID then
        playerGUID = ns.SafeString(UnitGUID("player"))
    end
    return playerGUID
end

-- ============================================================
-- UNIT_COMBAT (WoW Forever)
-- ============================================================
-- WoW Forever restricts the combat log for the whole session, so the swing
-- resolution CLEU would normally carry (SWING_DAMAGE / SWING_MISSED) arrives as
-- UNIT_COMBAT on that client. The payload is
-- (unitTarget, event, flagText, amount, schoolMask) and `amount` is a secret
-- value, so this handler reads only the unit token and the event tag.
-- Registered on Forever only (see RegisterEvents); Classic Era, TBC Anniversary
-- and Titanforge keep their CLEU path untouched.
ns.UNIT_COMBAT_MELEE_EVENTS = {
    WOUND = true,
    MISS = true,
    DODGE = true,
    PARRY = true,
    BLOCK = true,
    IMMUNE = true,
    ABSORB = true,
}

-- How far ahead of its scheduled instant a pending landing may be resolved by a
-- UNIT_COMBAT result. Keeps a spell hit on the target (which also arrives as
-- WOUND combat text) from resolving a swing that only just started.
local UNIT_COMBAT_BASE_WINDOW = 0.15
local UNIT_COMBAT_MAX_WINDOW = 0.35

--- Resolve a melee swing from WoW Forever's UNIT_COMBAT event.
--  A "target" physical combat-text result means the player's own swing resolved,
--  so the closest due pending melee landing fires now. Resolving is idempotent
--  (FireSwingLanding refuses a landing that already fired), so CLEU, this event
--  and the timed fallback can never double-fire the same swing.
--  Incoming damage ("player") is deliberately ignored: Forever suppresses live
--  enemy-swing target tracking while the combat log is restricted.
--  @param unitTarget (string) unit the combat text belongs to
--  @param combatEvent (string) outcome tag, for example WOUND or PARRY
--  @param _flagText (string|nil) optional combat flag text (unused)
--  @param schoolMask (number|nil) optional combat school mask (1 or 0 for physical)
--  @return (nil)
--  @see ns.FireSwingLanding, ns.UpdatePendingSwingLandings
---@param unitTarget string?
---@param combatEvent string?
---@param _flagText string?
---@param schoolMask number?
function ns.HandleUnitCombat(unitTarget, combatEvent, _flagText, schoolMask)
    local unit, tag, rawMask = ns.Scrub(unitTarget, combatEvent, schoolMask)
    if type(tag) ~= "string" then
        return
    end
    -- Incoming parry: the player parried, so the mainhand cycle gains parry
    -- haste. On WoW Forever the combat log is restricted, so this
    -- UNIT_COMBAT tag is the only parry signal that reaches the addon
    -- (SwedgeTimer handles the same case through its own UNIT_COMBAT hook).
    if unit == "player" then
        if tag == "PARRY" and ns.ApplyParryHaste then
            ns.ApplyParryHaste("mh", ns.GetAlignedTime())
        end
        return
    end
    if unit ~= "target" then
        return
    end
    if not ns.UNIT_COMBAT_MELEE_EVENTS[tag] then
        return
    end
    if rawMask ~= nil then
        local mask = ns.SafeNumber(rawMask)
        if mask ~= nil and mask ~= 0 and mask ~= 1 then
            return
        end
    end
    if not (ns.FireSwingLanding and ns.timers) then
        return
    end
    local now = ns.GetAlignedTime()
    local latency = ns.SafeNumber(ns.cachedLatency) or 0
    local window = math.min(UNIT_COMBAT_MAX_WINDOW, UNIT_COMBAT_BASE_WINDOW + math.max(0, latency))
    local bestSlot = nil
    local bestDelta = nil
    for i = 1, #SWING_LANDING_SLOTS do
        local slot = SWING_LANDING_SLOTS[i]
        if slot ~= "ranged" then
            local t = ns.timers[slot]
            if t and t.landingPending and not t.landingFired
                and t.landingExpectedAt
                and now + window >= t.landingExpectedAt then
                local delta = math.abs(now - t.landingExpectedAt)
                if not bestDelta or delta < bestDelta then
                    bestDelta = delta
                    bestSlot = slot
                end
            end
        end
    end
    if bestSlot then
        local hitSucceeded = (tag == "WOUND" or tag == "BLOCK" or tag == "ABSORB")
        ns.FireSwingLanding(bestSlot, hitSucceeded)
    end
end

--- Main combat-log event handler, called by the bootstrap OnEvent frame for
--  every CLEU payload. Dispatches SWING_DAMAGE, SWING_MISSED,
--  SPELL_CAST_SUCCESS, SPELL_EXTRA_ATTACKS, SPELL_DAMAGE, SPELL_MISSED and
--  SPELL_AURA_APPLIED, routes swings to the correct timer slot (mh, oh,
--  enemy), and handles off-hand detection, extra-attack suppression, parry
--  haste and Overpower proc detection. Accepts numeric spell IDs (Classic Era)
--  and localized string payloads (Anniversary).
--  @return (nil) Operates entirely through side effects on ns.timers
--  @usage Called automatically by the addon event frame; no manual calls needed
--  @see ns.StartSwing, ns.ApplyParryHaste
function ns.HandleCLEU()
    -- The legacy global only exists while the deprecated-API CVar is enabled
    -- (Blizzard_DeprecatedCombatLog on WoW Forever); prefer the C API when the
    -- legacy name is absent so CLEU keeps working when the log is readable.
    ---@type SSTCombatLogEventInfo?
    local cleuFn = CombatLogGetCurrentEventInfo or _G.CombatLogGetCurrentEventInfo
    if type(cleuFn) ~= "function" then
        ---@type { GetCurrentEventInfo: SSTCombatLogEventInfo }?
        local cCombatLog = rawget(_G, "C_CombatLog")
        if type(cCombatLog) == "table" and type(cCombatLog.GetCurrentEventInfo) == "function" then
            cleuFn = cCombatLog.GetCurrentEventInfo
        end
    end
    if type(cleuFn) ~= "function" then
        return
    end
    ---@cast cleuFn SSTCombatLogEventInfo

    -- Latency is refreshed periodically in the OnUpdate loop via
    -- LATENCY_REFRESH_INTERVAL (0.05s).  Calling GetNetStats() on every
    -- CLEU event (hundreds/sec in raids) would be wasteful.

    local _, subEvent, _, sourceGUID, _, _, _, targetGUID, _, _, _, cleuArg12, cleuArg13, _, cleuArg15, _, _, _, _, _, cleuArg21 =
        cleuFn()
    -- On Forever/secret-capable clients, scrub and verify every field this
    -- dispatcher reads before comparing; Classic/TBC/Titanforge fast-paths past.
    if (ns.IsForeverClient and ns.IsForeverClient())
        or type(rawget(_G, "issecretvalue")) == "function"
        or type(rawget(_G, "canaccessvalue")) == "function"
        or type(rawget(_G, "canaccessallvalues")) == "function"
        or type(rawget(_G, "scrubsecretvalues")) == "function" then
        subEvent, sourceGUID, targetGUID, cleuArg12, cleuArg13, cleuArg15, cleuArg21 =
            ns.Scrub(subEvent, sourceGUID, targetGUID, cleuArg12, cleuArg13, cleuArg15, cleuArg21)
        if not ns.CanAccessAllValues(subEvent, sourceGUID, targetGUID, cleuArg12, cleuArg13, cleuArg15, cleuArg21)
            or ns.IsSecretValue(subEvent) or ns.IsSecretValue(sourceGUID) or ns.IsSecretValue(targetGUID)
            or ns.IsSecretValue(cleuArg12) or ns.IsSecretValue(cleuArg13)
            or ns.IsSecretValue(cleuArg15) or ns.IsSecretValue(cleuArg21) then
            return
        end
    end
    ---@cast subEvent string
    ---@cast sourceGUID string
    ---@cast targetGUID string
    ---@cast cleuArg12 string|number?
    ---@cast cleuArg13 boolean?
    ---@cast cleuArg15 string|number?
    ---@cast cleuArg21 boolean?
    if not subEvent then
        return
    end

    local currentPlayerGUID = GetPlayerGUID()
    local currentEnemyGUID = ns.enemyTargetGUID

    -- Fast-path early filter: discard events that do not involve player or target enemy
    if sourceGUID ~= currentPlayerGUID and sourceGUID ~= currentEnemyGUID
        and targetGUID ~= currentPlayerGUID and targetGUID ~= currentEnemyGUID then
        return
    end

    local eventTime = ns.GetAlignedTime()

    -- When the client exposes PLAYER_SWING, that event owns swing restarts and
    -- landing flashes. The combat log still supplies extra attacks and
    -- queued-spell bookkeeping (parry haste arrives via UNIT_COMBAT on
    -- native clients), but must not double-start the same swing.
    local nativeSwingOwnsSwings = ns.HasNativeSwingTimer and ns.HasNativeSwingTimer()

    -- Expire a stale extra-attack credit. Without this, an extra attack whose
    -- own swing event never arrived left the counter positive, so the next real
    -- swing was discarded as "that extra attack" and the MH/OH bar stopped
    -- restarting until combat ended.
    if (ns.extraAttackPending or 0) > 0 and ns.extraAttackExpiresAt
        and eventTime > ns.extraAttackExpiresAt then
        ns.extraAttackPending = 0
        ns.extraAttackExpiresAt = nil
    end

    if currentEnemyGUID and sourceGUID == currentEnemyGUID then
        if subEvent == "SWING_DAMAGE" then
            local isOffHandAttack = cleuArg21
            if not isOffHandAttack then
                ns.StartEnemySwing(eventTime)
            end
        elseif subEvent == "SWING_MISSED" then
            local isOffHandAttack = cleuArg13
            if not isOffHandAttack then
                ns.StartEnemySwing(eventTime)
            end
        end
    end

    if sourceGUID == currentPlayerGUID then
        if subEvent == "SWING_DAMAGE" then
            local isOffHandAttack = cleuArg21
            local slot = isOffHandAttack and "oh" or "mh"
            if (ns.extraAttackPending or 0) > 0 then
                ns.extraAttackPending = ns.extraAttackPending - 1
            else
                if not nativeSwingOwnsSwings then
                    ns.StartSwing(slot, nil, eventTime)
                    if ns.OnMeleeSwing then ns.OnMeleeSwing(slot) end
                    if ns.TriggerSwingLandingFlash then
                        ns.TriggerSwingLandingFlash(slot)
                    end
                elseif ns.FireSwingLanding then
                    ns.FireSwingLanding(slot, true)
                end
            end
        elseif subEvent == "SWING_MISSED" then
            local missType = cleuArg12
            local isOffHandAttack = cleuArg13
            local slot = isOffHandAttack and "oh" or "mh"
            if ns.playerClass == "WARRIOR" and missType == "DODGE" then
                ns.warriorOverpowerProcUntil = eventTime + WARRIOR_OVERPOWER_PROC_WINDOW
            end
            if (ns.extraAttackPending or 0) > 0 then
                ns.extraAttackPending = ns.extraAttackPending - 1
            else
                if not nativeSwingOwnsSwings then
                    ns.StartSwing(slot, nil, eventTime)
                    if ns.OnMeleeSwing then ns.OnMeleeSwing(slot) end
                elseif ns.FireSwingLanding then
                    ns.FireSwingLanding(slot, false)
                end
            end
        elseif subEvent == "RANGE_DAMAGE" then
            if nativeSwingOwnsSwings and ns.FireSwingLanding then
                ns.FireSwingLanding("ranged", true)
            elseif ns.TriggerSwingLandingFlash then
                ns.TriggerSwingLandingFlash("ranged")
            end
        elseif subEvent == "SPELL_CAST_SUCCESS" then
            local spellId = cleuArg12
            if ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellId) then
                -- PLAYER_SWING is authoritative when it fired for this cycle;
                -- the combat-log signal is the fallback for clients where the
                -- native ranged swing event is not delivered. The 1s window
                -- keeps a cycle from being started twice.
                local rangedTimer = ns.timers and ns.timers.ranged
                local nativeStartedAt = rangedTimer and rangedTimer.lastNativeStartAt
                local nativeOwnsCycle = nativeStartedAt and (eventTime - nativeStartedAt) < 1.0
                if not nativeOwnsCycle then
                    ns.lastAutoShotCLEUAt = eventTime
                    if ns.StartRangedSwing(eventTime) and ns.OnRangedSwing then
                        ns.OnRangedSwing()
                        if ns.TriggerSwingLandingFlash then ns.TriggerSwingLandingFlash("ranged") end
                    end
                end
            end
        elseif subEvent == "SPELL_EXTRA_ATTACKS" then
            local extraAttackAmount = type(cleuArg15) == "number" and cleuArg15 or nil
            ns.extraAttackPending = (ns.extraAttackPending or 0) + (extraAttackAmount or 1)
            ns.extraAttackExpiresAt = eventTime + EXTRA_ATTACK_SUPPRESS_WINDOW
        elseif (subEvent == "SPELL_DAMAGE" or subEvent == "SPELL_MISSED") then
            local spellId = cleuArg12
            local missType = type(cleuArg15) == "string" and cleuArg15 or nil
            local hitSucceeded = (subEvent == "SPELL_DAMAGE")
            if IsQueuedMeleeHitForPlayerClass(spellId) then
                -- A queued melee hit lands on the swing PLAYER_SWING already
                -- owns; start the timer only where the native event is absent,
                -- but always run the landing callbacks exactly once.
                if not nativeSwingOwnsSwings then
                    ns.StartSwing("mh", nil, eventTime)
                    if ns.OnMeleeSwing then ns.OnMeleeSwing("mh") end
                    if hitSucceeded and ns.TriggerSwingLandingFlash then
                        ns.TriggerSwingLandingFlash("mh")
                    end
                elseif ns.FireSwingLanding then
                    ns.FireSwingLanding("mh", hitSucceeded)
                end
                if ns.playerClass == "WARRIOR" and subEvent == "SPELL_MISSED" and missType == "DODGE" then
                    ns.warriorOverpowerProcUntil = eventTime + WARRIOR_OVERPOWER_PROC_WINDOW
                end
            elseif ns.RESET_RANGED_SWING_SPELLS and ns.RESET_RANGED_SWING_SPELLS[spellId] then
                -- The native cycle owns the ranged restart on Forever; the
                -- combat-log signal is only the fallback for other clients.
                if not nativeSwingOwnsSwings
                    and ns.StartRangedSwing(eventTime) and ns.OnRangedSwing then
                    ns.OnRangedSwing()
                    if hitSucceeded and ns.TriggerSwingLandingFlash then
                        ns.TriggerSwingLandingFlash("ranged")
                    end
                elseif nativeSwingOwnsSwings and ns.FireSwingLanding then
                    ns.FireSwingLanding("ranged", hitSucceeded)
                end
            end
        elseif subEvent == "SPELL_AURA_APPLIED" then
            local spellId = cleuArg12
            if ns.DRUID_FORM_IDS and ns.DRUID_FORM_IDS[spellId] then
                ns.ResetTimer("mh")
                ns.druidFormChangeTime = eventTime
                if ns.OnDruidFormChange then ns.OnDruidFormChange(spellId) end
            end
        end
    elseif targetGUID == currentPlayerGUID then
        if subEvent == "SWING_MISSED" then
            local missType = cleuArg12
            -- Gated like the swing-restart branches above: on native-swing
            -- clients UNIT_COMBAT owns parry haste, and applying both would
            -- hasten the same swing twice.
            if not nativeSwingOwnsSwings and missType == "PARRY" then
                ns.ApplyParryHaste("mh", eventTime)
            end
        end
    end

    if currentEnemyGUID and targetGUID == currentEnemyGUID then
        if subEvent == "UNIT_DIED" or subEvent == "UNIT_DESTROYED" then
            ns.enemyTargetGUID = nil
            ns.enemyTargetName = nil
            -- The pending extra attack died with the target; keeping the credit
            -- would silently discard the player's next swing on the new target.
            ns.extraAttackPending = 0
            ns.extraAttackExpiresAt = nil
            ns.ResetTimer("enemy")
        end
    end
end

-- ============================================================
-- UNIT_SPELLCAST_SUCCEEDED handler
-- ============================================================
-- Slam detection still uses the pause/extend path, while queued melee specials
-- keep their tint until the combat-log hit restarts the MH swing.
---@param unit string
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleSpellcastSucceeded(unit, castGUIDOrSpellName, spellId)
    if unit ~= "player" then return end
    ns.RefreshLatencyCache()
    local now = ns.GetAlignedTime()
    -- Native PLAYER_SWING owns swing restarts on clients that ship it.
    local nativeSwingOwnsSwings = ns.HasNativeSwingTimer and ns.HasNativeSwingTimer()
    RefreshGcdWindow(now, true)
    local spellToken = ResolveSpellcastEventSpell(castGUIDOrSpellName, spellId)
    if ns.playerClass == "HUNTER" and not (ns.IsHunterCastSpell and ns.IsHunterCastSpell(spellToken)) then
        local liveSpell = ns.currentCastSpellId
        if not (liveSpell and ns.IsHunterCastSpell and ns.IsHunterCastSpell(liveSpell)) then
            local resolvedAt = ns.lastResolvedHunterCastAt
            local maxResolvedAge = math.max(ns.hunterCastDuration or 0, 2.5)
            if ns.lastResolvedHunterCastToken and resolvedAt and (now - resolvedAt) <= (maxResolvedAge + 0.25) then
                liveSpell = ns.lastResolvedHunterCastToken
            else
                ns.lastResolvedHunterCastToken = nil
                ns.lastResolvedHunterCastAt = nil
            end
        end
        if not (liveSpell and ns.IsHunterCastSpell and ns.IsHunterCastSpell(liveSpell))
            and type(ns.GetUnitCastingSpellInfo) == "function" then
            liveSpell = ns.GetUnitCastingSpellInfo("player")
        end
        if liveSpell and ns.IsHunterCastSpell and ns.IsHunterCastSpell(liveSpell) then
            spellToken = liveSpell
        end
    end
    local spellIdNumber = tonumber(spellToken)

    if ShouldPauseSwingForSpell(spellToken, spellIdNumber) and ns.pauseSwingTime then
        ns.AdjustSwingTimesAfterPause(now)
    elseif ns.playerClass == "WARRIOR" and ns.WARRIOR_OVERPOWER_ID
        and (spellToken == ns.WARRIOR_OVERPOWER_ID or spellIdNumber == ns.WARRIOR_OVERPOWER_ID
            or spellToken == ns.WARRIOR_OVERPOWER_NAME) then
        ns.warriorOverpowerProcUntil = nil
    elseif ns.playerClass == "HUNTER" and ns.IsHunterCastSpell and ns.IsHunterCastSpell(spellToken) then
        local isAutoShotSpell = ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellToken)
        if not isAutoShotSpell then
            if ns.IsHunterActualCastSpell and ns.IsHunterActualCastSpell(spellToken) then
                -- Real cast (Steady Shot / Aimed Shot / Volley) landed
                local isSteady = ns.IsSteadyShotSpell and ns.IsSteadyShotSpell(spellToken)
                if isSteady then
                    local tRanged = ns.timers and ns.timers.ranged
                    if tRanged and tRanged.duration and tRanged.duration > 0 then
                        local windowEnd = tRanged.lastSwing + tRanged.duration
                        local latencyBuffer = math.max(ns.cachedLatency or 0, 0.05) + 0.15
                        local graceAllowance = ns.STEADY_SHOT_GRACE or 0.5
                        -- Allow Steady Shot to land anywhere through the end of the clip zone
                        if now <= (windowEnd + latencyBuffer + graceAllowance) then
                            ns.hunterSteadyShotEndedInRedZone = now
                        end
                    end
                end
                ClearHunterCastState(false)
            else
                -- Instant Multi-Shot: seed the short stored helper window (the
                -- client does not expose live cast info for it).
                SeedHunterStoredCastState(spellToken, ns.hunterCastStartTime or now, ns.hunterCastDuration)
            end
        end
    elseif ns.playerClass == "HUNTER" and IsHunterFeignDeathSpell(spellToken) then
        -- Must precede RESET_SWING_SPELLS: Feign Death (5384) is registered
        -- there, so this branch used to be unreachable and a Feign Death
        -- restarted the ranged cycle instead of cancelling auto-shot.
        ns.hunterAutoRepeatActive = false
        ns.ResetTimer("ranged")
    elseif ns.RESET_SWING_SPELLS
        and ((spellToken and ns.RESET_SWING_SPELLS[spellToken]) or (spellIdNumber and ns.RESET_SWING_SPELLS[spellIdNumber])) then
        -- With PLAYER_SWING present the native event owns the restart; doing
        -- it here too replaced the authoritative native duration with a guess.
        if not nativeSwingOwnsSwings then
            ns.StartSwing("mh", nil, now)
            ns.StartSwing("oh", nil, now)
            -- Only a class with a ranged slot may start the ranged timer; see the
            -- phantom-timer note on the generic cast branch below.
            if ns.classConfig and ns.classConfig.ranged == true
                and ns.StartRangedSwing(now) and ns.OnRangedSwing then
                ns.OnRangedSwing()
            end
            if ns.OnMeleeSwing then ns.OnMeleeSwing("mh") end
        end
    elseif ns.playerClass == "HUNTER" and ns.HUNTER_READINESS_ID
        and (spellToken == ns.HUNTER_READINESS_ID or spellIdNumber == ns.HUNTER_READINESS_ID
            or spellToken == ns.HUNTER_READINESS_NAME) then
        if ns.ForceHunterRapidFireRefresh then
            ns.ForceHunterRapidFireRefresh()
        end
    elseif ns.playerClass == "ROGUE" and ns.ROGUE_ADRENALINE_RUSH_ID
        and (spellToken == ns.ROGUE_ADRENALINE_RUSH_ID or spellIdNumber == ns.ROGUE_ADRENALINE_RUSH_ID
            or spellToken == ns.ROGUE_ADRENALINE_RUSH_NAME) then
        if ns.ForceRogueAdrenalineRushRefresh then
            ns.ForceRogueAdrenalineRushRefresh()
        end
    elseif ns.casting and not ns.preventSwingReset then
        -- Auto Shot must not reset the MH swing when the Hunter is at range;
        -- only reset MH/OH when the target is actually in melee range.
        local isHunterAutoShot = ns.playerClass == "HUNTER" and ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellToken)
        local skipMeleeReset = false
        if isHunterAutoShot and ns.IsHunterTargetInMeleeRange then
            skipMeleeReset = ns.IsHunterTargetInMeleeRange() ~= true
        end
        if not skipMeleeReset and not nativeSwingOwnsSwings then
            ns.StartSwing("mh", nil, now)
            ns.StartSwing("oh", nil, now)
        end
        -- Only classes with a ranged slot get a ranged timer. Starting one for
        -- every melee class left a phantom "swinging" ranged timer after each
        -- spellcast: it pinned the per-frame hook and ran ranged speed sync for
        -- a bar the class never renders.
        local shouldResetRanged = ns.classConfig and ns.classConfig.ranged == true
        if shouldResetRanged and ns.playerClass == "HUNTER" then
            -- The Hunter ranged cycle belongs to Auto Shot alone. Every other
            -- Hunter success that reaches this generic branch (Raptor Strike,
            -- Wing Clip, Hunter's Mark, ...) must not start or restart it.
            shouldResetRanged = (ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellToken)) == true
        end
        if not nativeSwingOwnsSwings and shouldResetRanged
            and ns.StartRangedSwing(now) and ns.OnRangedSwing then
            ns.OnRangedSwing()
        end
    end

    ns.casting = false
    ns.channeling = false
    ns.channelingSpellId = nil
    ns.currentCastSpellId = nil
    ns.lastResolvedHunterCastToken = nil
    ns.lastResolvedHunterCastAt = nil
    ns.preventSwingReset = false
    RunSpellcastSucceededHooks(unit, castGUIDOrSpellName, spellId)
    ns.RefreshUpdateLoop()
end
