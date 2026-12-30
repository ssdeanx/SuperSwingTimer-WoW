local addonName, ns = ...
---@type fun(frameType: string, name?: string, parent?: table?, template?: string, id?: number): Frame
local CreateFrame = rawget(_G, "CreateFrame")
---@type UIParent?
local UIParent = rawget(_G, "UIParent")
---@type table?
local SlashCmdList = rawget(_G, "SlashCmdList")
---@type fun(unit: UnitToken):secret<string>, secret<string>, secret<number>
local UnitClass = rawget(_G, "UnitClass")
---@param s string?
---@return string
local strtrimFallback = function(s) return s and s:match("^%s*(.-)%s*$") or "" end
---@type fun(str: string, chars?: string):string
local strtrim = rawget(_G, "strtrim") or strtrimFallback
---@type fun(flag?: boolean):number
local GetShapeshiftForm = rawget(_G, "GetShapeshiftForm")
---@type fun():boolean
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
-- Initialization
-- ============================================================
local RegisterSlashCommands

local function OnAddonLoaded()
    -- MigrateDB returns the migrated table (creating one when the client had
    -- none), so every read below uses the same already-migrated table.
    local db = ns.MigrateDB()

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
    ---@type secret<string>, secret<string>
    local _, rawClass = UnitClass("player")
    ---@type string?
    local class = ns.SafeString(rawClass)
    ---@type (fun(unit: UnitToken):secret<string>, secret<number>)?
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
    ---@param msg string?
    local function handleSlash(msg)
        msg = strtrim(msg or ""):lower()
        if ns.Diag and ns.Diag.HandleSlash and ns.Diag.HandleSlash(msg) then
            return
        end
        if msg == "glow" or msg == "glow on" or msg == "glow off" then
            local db = SuperSwingTimerDB
            if type(db) ~= "table" then
                print("|cff00ccffSuper Swing Timer:|r Not initialized yet.")
                return
            end
            local enable
            if msg == "glow" then
                enable = db.showGlowEffects == false
            else
                enable = msg == "glow on"
            end
            db.showGlowEffects = enable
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
    local slashList = SlashCmdList
    if type(slashList) == "table" then
        slashList["SUPERSWINGTIMER"] = handleSlash
    end
end

RegisterSlashCommands()

-- ============================================================
-- Event frame
-- ============================================================
---@type Frame
local frame = CreateFrame("Frame", "SuperSwingTimerFrame", UIParent)
ns.eventFrame = frame

---@param targetFrame Frame?
---@param event string
---@param unit1 string?
---@param unit2 string?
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

---@param targetFrame Frame?
---@param event string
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
    RegisterOptionalEvent(frame, "SPELL_UPDATE_USABLE")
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

---@param self Frame
---@param elapsed number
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

---@param _ Frame?
---@param event string
---@param ... SSTLuaValue
local function OnEvent(_, event, ...)
    if event == "ADDON_LOADED" then
        ---@type SSTLuaValue
        local name = ...
        local nameStr = name --[[@as string?]]
        if nameStr == addonName then
            ---@param err SSTLuaValue
            ---@return string
            local function onInitError(err)
                local stack = ns.Diag and ns.Diag.Stack and ns.Diag.Stack(3) or nil
                if ns.Diag and ns.Diag.Record then
                    pcall(ns.Diag.Record, err, stack, "init")
                end
                return stack or tostring(err)
            end
            ---@type boolean, string?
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
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawType, rawInRange, rawChecks = ...
        local swingType = rawType --[[@as number?]]
        local isInRange = rawInRange --[[@as boolean?]]
        local checksRange = rawChecks --[[@as boolean?]]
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
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawTarget, rawEvent, rawFlag, _, rawMask = ...
        local unitTarget = rawTarget --[[@as string?]]
        local combatEvent = rawEvent --[[@as string?]]
        local flagText = rawFlag --[[@as string?]]
        local schoolMask = rawMask --[[@as number?]]
        if ns.HandleUnitCombat then
            ns.HandleUnitCombat(unitTarget, combatEvent, flagText, schoolMask)
        end
    elseif event == "UNIT_SPELLCAST_SENT" then
        if ns.playerClass == "HUNTER" and ns.NoteTrapCastSent then
            ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue, SSTLuaValue
            local rawUnit, _, _, rawSpellId = ...
            local sentUnit = rawUnit --[[@as string?]]
            local sentSpellId = rawSpellId --[[@as number?]]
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
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        ns.HandleSpellcastSucceeded(castUnit, castGuid, castSpellId)
        if ns.RecordHunterHawkCast and castUnit == "player" then
            ns.RecordHunterHawkCast(castSpellId)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
    elseif event == "UNIT_SPELLCAST_START" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastStart then
            ns.HandleSpellcastStart(castUnit, castGuid, castSpellId)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastChannelStart then
            ns.HandleSpellcastChannelStart(castUnit, castGuid, castSpellId)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
    elseif event == "UNIT_SPELLCAST_STOP" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastStop then
            ns.HandleSpellcastStop(castUnit)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastChannelStop then
            ns.HandleSpellcastChannelStop(castUnit)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
    elseif event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastInterruptedOrFailed then
            ns.HandleSpellcastInterruptedOrFailed(castUnit, castGuid, castSpellId)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
        end
    elseif event == "UNIT_SPELLCAST_DELAYED" then
        ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
        local rawUnit, rawGuidOrName, rawSpellId = ...
        local castUnit = (ns.SafeString and ns.SafeString(rawUnit)) or ""
        local castGuid = (ns.SafeString and ns.SafeString(rawGuidOrName)) or nil
        local castSpellId = (ns.SafeNumber and ns.SafeNumber(rawSpellId)) or nil
        if ns.HandleSpellcastDelayed then
            ns.HandleSpellcastDelayed(castUnit, castGuid, castSpellId)
        end
        if ns.playerClass == "SHAMAN" and ns.HandleWeavingSpellcast then
            ns.HandleWeavingSpellcast(event, castUnit, castGuid, castSpellId)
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
        ---@type SSTLuaValue
        local rawUnit = ...
        local unit = rawUnit --[[@as string?]]
        if unit == "player" then
            ns.SyncMeleeTimerSpeed("mh", nil, true)
            ns.SyncMeleeTimerSpeed("oh", nil, true)
        elseif unit == "target" and ns.SyncMeleeTimerSpeed then
            ns.SyncMeleeTimerSpeed("enemy", nil, true)
        end
    elseif event == "UNIT_AURA" then
        ---@type SSTLuaValue
        local rawUnit = ...
        local unit = rawUnit --[[@as string?]]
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
        ---@type SSTLuaValue, SSTLuaValue
        local rawUnit, rawPower = ...
        local unit = rawUnit --[[@as string?]]
        local powerType = rawPower --[[@as string?]]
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
        ---@type SSTLuaValue
        local rawUnit = ...
        local unit = rawUnit --[[@as string?]]
        if unit == "player" then
            ns.SyncRangedTimerSpeed(nil, true)
        end
    elseif event == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" or event == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
        if ns.OnSpellActivationOverlayEvent then
            ns.OnSpellActivationOverlayEvent(event, (...))
        end
        if ns.OnCooldownHUDEvent then
            ns.OnCooldownHUDEvent(event)
        end
        if ns.UpdateForeverReactiveProcs then
            ns.UpdateForeverReactiveProcs()
        end
        if ns.UpdateProcAlerts then
            ns.UpdateProcAlerts()
        end
    elseif event == "SPELL_UPDATE_USABLE" then
        if ns.UpdateForeverReactiveProcs then
            ns.UpdateForeverReactiveProcs()
        end
        if ns.UpdateProcAlerts then
            ns.UpdateProcAlerts()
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
            ---@type SSTLuaValue, SSTLuaValue
            local rawTrapId, rawBaseId = ...
            local trapSpellId = rawTrapId --[[@as number?]]
            local trapBaseSpellId = rawBaseId --[[@as number?]]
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
        ---@type SSTLuaValue
        local rawSlot = ...
        local slot = rawSlot --[[@as number?]]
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
        ---@type SSTLuaValue, SSTLuaValue
        local rawInitial, rawReload = ...
        local isInitialLogin = rawInitial --[[@as boolean?]]
        local isReloadingUi = rawReload --[[@as boolean?]]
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
end
frame:SetScript("OnEvent", OnEvent)

ns.SetUpdateEnabled(ns.HasActiveTimers())
