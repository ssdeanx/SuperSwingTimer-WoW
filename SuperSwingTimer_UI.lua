local _, ns = ...

local CreateFrame = CreateFrame
local UIParent = UIParent
local InCombatLockdown = InCombatLockdown
local UnitAttackSpeed = UnitAttackSpeed
local UnitChannelInfo = UnitChannelInfo
local strtrim = strtrim
---@type fun(...: SSTLuaValue)
local print = print or function () end
local BackdropTemplateMixin = BackdropTemplateMixin
local UISpecialFrames = UISpecialFrames
local debugprofilestart = debugprofilestart
local debugprofilestop = debugprofilestop
local GetTimePreciseSec = GetTimePreciseSec

local function GetSparkBlendMode()
    -- Keep the main swing spark color-preserving so a white/manual spark does
    -- not visually warm itself from the colored bar fill underneath.
    return "BLEND"
end

local function GetRangedCastWindow()
    -- The red zone is the client's fixed 0.5s Auto Shot cast window, not a
    -- latency-inflated one (SwedgeTimer hunter_window parity: latency only
    -- enters the SAFETY judgement, never the zone's width).
    local castWindow = ns.CAST_WINDOW or 0
    if castWindow < 0 then
        return 0
    end
    return castWindow
end

local ShouldShowHunterCastBar
---@param _ SSTLuaValue
---@param force boolean?
local UpdateHunterMeleeBarAnchor = function (_, force)
    if ns.playerClass ~= "HUNTER" or not ns.mhBar or not ns.rangedBar then
        return
    end

    if not force and ns.mhBar.hunterAnchorTarget == ns.rangedBar then
        return
    end

    ns.mhBar:ClearAllPoints()
    ns.mhBar:SetPoint("BOTTOMLEFT", ns.rangedBar, "TOPLEFT", 0, 2)
    ns.mhBar:SetPoint("BOTTOMRIGHT", ns.rangedBar, "TOPRIGHT", 0, 2)
    ns.mhBar.hunterAnchorTarget = ns.rangedBar
end

local function IsHunterMeleeActive()
    if ns.IsHunterMeleeActive then
        return ns.IsHunterMeleeActive()
    end
    return false
end

local function IsHunterMeleeBarVisible()
    if ns.IsHunterMeleeBarVisible then
        return ns.IsHunterMeleeBarVisible()
    end
    return IsHunterMeleeActive()
end

---@param now number?
---@return boolean
local function ShouldKeepHunterRangedTimerActive(now)
    if ns.playerClass ~= "HUNTER" then
        return false
    end

    now = now or ns.GetAlignedTime()

    -- If Steady Shot landed in or near the red zone recently, keep the ranged timer active
    -- so the upcoming Auto Shot is cleanly rendered and not clipped by early reset.
    if ns.hunterSteadyShotEndedInRedZone and (now - ns.hunterSteadyShotEndedInRedZone) <= 1.0 then
        return true
    end

    -- Only treat melee as authoritative while the target is ACTUALLY in melee
    -- range. The MH timer state stays "swinging" for the rest of combat after
    -- any melee swing, so keying off it alone reset the ranged timer at every
    -- cycle end for hunters who meleed earlier in the fight — that reset
    -- flashed the MH bar and made the ranged bar disappear/jump each cycle.
    if IsHunterMeleeActive() and type(ns.IsHunterTargetInMeleeRange) == "function"
        and ns.IsHunterTargetInMeleeRange() == true then
        return false
    end

    -- Auto Shot is due at the END of the ranged cycle, not when the hunter's cast
    -- finished. Anchoring this hold to the cast (a fixed 1.0s window) tore the
    -- timer down before the shot fired whenever Steady/Arcane/Multi-Shot ended
    -- more than a second ahead of the cycle end. For the ranged slot lastSwing
    -- tracks the client's Auto Shot cooldown start, so cycleEnd is the true due
    -- time: hold through it plus latency/grace so the CLEU or SPELL_UPDATE_COOLDOWN
    -- event that restarts the cycle always lands first.
    local tRanged = ns.timers and ns.timers.ranged
    if tRanged and tRanged.state == "swinging" and tRanged.duration and tRanged.duration > 0
        and tRanged.lastSwing and tRanged.lastSwing > 0 then
        local cycleEnd = tRanged.lastSwing + tRanged.duration
        local cycleGrace = math.max(ns.cachedLatency or 0, 0.05) + (ns.STEADY_SHOT_GRACE or 0.5)
        if now <= (cycleEnd + cycleGrace) then
            return true
        end
    end

    if ns.IsHunterAutoRepeatActive and ns.IsHunterAutoRepeatActive() then
        return true
    end

    if ns.GetAutoShotCooldown then
        local cooldownStart, cooldownDuration = ns.GetAutoShotCooldown()
        if cooldownStart and cooldownDuration and cooldownDuration > 0 then
            local graceWindow = math.max(ns.cachedLatency or 0, 0.05) + (ns.STEADY_SHOT_GRACE or 0.5)
            if now <= (cooldownStart + cooldownDuration + graceWindow) then
                return true
            end
        end
    end

    -- ShouldShowHunterCastBar is assigned later in this file (forward declaration pattern)
    if type(ShouldShowHunterCastBar) == "function" and ShouldShowHunterCastBar() then
        return true
    end

    return false
end
ns.ShouldKeepHunterRangedTimerActive = ShouldKeepHunterRangedTimerActive

---@param colorKey string
---@param fallback SSTColor?
---@return SSTColor
local function GetAutoShotWindowColor(colorKey, fallback)
    local color = ns.GetBarColor and ns.GetBarColor(colorKey) or nil
    if color then
        return color
    end

    local fallbackColor = fallback or { r = 1, g = 1, b = 1, a = 1 }
    return {
        r = fallbackColor.r or 1,
        g = fallbackColor.g or 1,
        b = fallbackColor.b or 1,
        a = fallbackColor.a ~= nil and fallbackColor.a or 1
    }
end

---@param bar Frame?
---@param requestedHeight number?
---@return number
local function ClampSparkHeightForBar(bar, requestedHeight)
    local targetHeight = tonumber(requestedHeight) or 1
    local barHeight = bar and bar:GetHeight() or targetHeight
    if not barHeight or barHeight <= 0 then
        barHeight = targetHeight
    end
    return math.max(1, math.min(targetHeight, barHeight))
end

---@param mainHeight number?
---@return number
local function GetOffHandBarHeight(mainHeight)
    if ns.GetOffHandBarHeight then
        return ns.GetOffHandBarHeight(mainHeight)
    end

    local baseHeight = tonumber(mainHeight) or ns.BAR_HEIGHT or 15
    return math.max(6, baseHeight - 7)
end

---@param mainHeight number?
---@return number
local function GetRogueSliceAndDiceBarHeight(mainHeight)
    if ns.GetRogueSliceAndDiceBarHeight then
        return ns.GetRogueSliceAndDiceBarHeight(mainHeight)
    end

    local baseHeight = tonumber(mainHeight) or ns.BAR_HEIGHT or 15
    return math.max(3, math.min(4, math.floor((baseHeight * 0.3) + 0.5)))
end

---@param bar StatusBar
---@return number
local function GetBarProgressFraction(bar)
    if not bar or not bar.GetMinMaxValues or not bar.GetValue then
        return 0
    end

    local minValue, maxValue = bar:GetMinMaxValues()
    -- A bar fed secret power values reports secret min/max/value back
    -- (SecretAspect.BarValue); arithmetic on them would raise, so the spark
    -- simply stays at the start.
    if not ns.CanAccessAllValues(minValue, maxValue) or ns.IsSecretValue(minValue) or ns.IsSecretValue(maxValue) then
        return 0
    end
    if type(minValue) ~= "number" or type(maxValue) ~= "number" or maxValue <= minValue then
        return 0
    end

    ---@type number?
    local value = bar:GetValue()
    if not ns.CanAccessValue(value) or ns.IsSecretValue(value) then
        return 0
    end
    value = value or minValue
    local fraction = (value - minValue) / (maxValue - minValue)
    if fraction < 0 then
        return 0
    elseif fraction > 1 then
        return 1
    end

    return fraction
end

---@param bar table
---@param explicitFraction number?
local function UpdateSparkPosition(bar, explicitFraction)
    if not bar or not bar.sparkTexture then
        return
    end

    ---@type Frame
    local sparkAnchor = ns.GetOverlayFrame and ns.GetOverlayFrame(bar) or bar
    local barWidth = bar:GetWidth() or bar.barWidth or ns.BAR_WIDTH or 0
    local sparkWidth = (bar.sparkTexture.GetWidth and bar.sparkTexture:GetWidth()) or (ns.GetSparkWidth
        and ns.GetSparkWidth())
        or 0
    ---@type number?
    local sparkPos
    ---@type Texture?
    local fill = bar.statusBarTexture or (bar.GetStatusBarTexture and bar:GetStatusBarTexture()) or nil
    if fill and sparkAnchor.GetLeft and fill.GetRight and barWidth > 0 then
        local anchorLeft = sparkAnchor:GetLeft()
        local fillRight = fill:GetRight()
        if anchorLeft and fillRight then
            sparkPos = fillRight - anchorLeft
        end
    end

    if type(sparkPos) ~= "number" then
        local fraction = explicitFraction
        if fraction == nil then
            fraction = GetBarProgressFraction(bar)
        end
        sparkPos = (fraction or 0) * barWidth
    end

    ---@cast sparkPos number
    if sparkWidth > 1 then
        sparkPos = sparkPos + math.min((sparkWidth - 1) * 0.25, 1)
    end
    sparkPos = math.floor((sparkPos or 0) + 0.5)

    if sparkPos < 0 then
        sparkPos = 0
    elseif sparkPos > barWidth then
        sparkPos = barWidth
    end

    if bar._lastSparkPos ~= sparkPos or bar._lastSparkAnchor ~= sparkAnchor then
        bar._lastSparkPos = sparkPos
        bar._lastSparkAnchor = sparkAnchor
        bar.sparkTexture:ClearAllPoints()
        bar.sparkTexture:SetPoint("CENTER", sparkAnchor, "LEFT", sparkPos, 0)
    end
end

ns.RefreshBarSparkPosition = UpdateSparkPosition

-- Green means the player stopped before the breakpoint.
-- Red means the player is still moving through the cast window, or stopped too late.
---@param t table?
---@param castWindow number?
---@return boolean
local function IsRangedCastWindowSafe(t, castWindow)
    if not t or t.state ~= "swinging" or not t.duration or t.duration <= 0 then
        return false
    end
    if not castWindow or castWindow <= 0 then
        return false
    end

    local cooldownEnd = t.lastSwing + t.duration - castWindow
    if ns.isMoving then
        return false
    end

    local stoppedAt = ns.lastStoppedMovingAt
    if stoppedAt and stoppedAt > cooldownEnd then
        return false
    end

    return true
end

---@param parent Frame
---@return Frame
local function CreateOverlayFrame(parent)
    local overlayFrame = CreateFrame("Frame", nil, parent)
    overlayFrame:SetAllPoints(parent)
    overlayFrame:SetFrameStrata(parent:GetFrameStrata())
    overlayFrame:SetFrameLevel((ns.SafeNumber(parent:GetFrameLevel()) or 0) + 1)
    overlayFrame:EnableMouse(false)
    return overlayFrame
end

---@param frame Frame?
---@return Frame?
function ns.GetOverlayFrame(frame)
    if frame and frame.overlayFrame then
        ---@type Frame?
        local overlayFrame = frame.overlayFrame
        if overlayFrame then
            return overlayFrame
        end
    end
    return frame
end

---@param bar table?
---@return boolean
local function UsesInvertedClassLabelStyle(bar)
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if not db or db.useClassColors ~= true then
        return false
    end

    return bar == ns.mhBar or bar == ns.ohBar or bar == ns.rangedBar or bar == ns.hunterCastBar
end

---@param bar table?
---@param text SSTLuaValue?
local function SyncBarLabelText(bar, text)
    if not bar or not bar.labelText then
        return
    end

    -- Secret text may be handed to SetText (SecretArguments = AllowedWhenTainted)
    -- so the value is displayed instead of dropped, but it must never be
    -- compared with the cached string.
    if not ns.CanAccessValue(text) or ns.IsSecretValue(text) then
        bar._renderedLabelText = nil
        bar.labelText:SetText(text)
        if bar.labelOutlineText then
            bar.labelOutlineText:SetText(text)
        end
        return
    end

    text = text or ""
    if bar._renderedLabelText == text then
        return
    end
    bar._renderedLabelText = text

    bar.labelText:SetText(text)
    if bar.labelOutlineText then
        bar.labelOutlineText:SetText(text)
    end
end

---@param bar table?
local function ApplyBarLabelStyle(bar)
    if not bar or not bar.labelText then
        return
    end

    local useInverted = UsesInvertedClassLabelStyle(bar)
    if useInverted then
        bar.labelText:SetTextColor(0, 0, 0, 1)
        bar.labelText:SetShadowColor(0, 0, 0, 0)
        bar.labelText:SetShadowOffset(0, 0)
        if bar.labelOutlineText then
            ---@type string?, number?
            local fontPath, fontSize = bar.labelText:GetFont()
            if fontPath and fontSize then
                bar.labelOutlineText:SetFont(fontPath, fontSize, "OUTLINE")
            end
            bar.labelOutlineText:SetTextColor(1, 1, 1, 1)
        end
    else
        bar.labelText:SetTextColor(1, 1, 1, 1)
        bar.labelText:SetShadowColor(0, 0, 0, 1)
        bar.labelText:SetShadowOffset(1, -1)
        if bar.labelOutlineText then
            bar.labelOutlineText:Hide()
        end
    end
end

---@param bar table?
---@param shown boolean?
---@param forceStyle boolean?
local function SetBarLabelShown(bar, shown, forceStyle)
    if not bar or not bar.labelText then
        return
    end

    shown = shown == true
    local useInverted = UsesInvertedClassLabelStyle(bar)
    if not forceStyle and bar._labelShownState == shown and bar._labelInvertedStyle == useInverted then
        return
    end
    bar._labelShownState = shown
    bar._labelInvertedStyle = useInverted

    if shown then
        bar.labelText:Show()
    else
        bar.labelText:Hide()
    end

    if bar.labelOutlineText then
        bar.labelOutlineText:SetShown(shown and useInverted)
    end

    ApplyBarLabelStyle(bar)
end

---@param bar table?
---@param text SSTLuaValue?
---@param shown boolean?
local function SetBarLabelText(bar, text, shown)
    if not bar or not bar.labelText then
        return
    end

    SyncBarLabelText(bar, text)
    if shown == nil then
        if not ns.CanAccessValue(text) or ns.IsSecretValue(text) then
            shown = true
        else
            shown = (text or "") ~= ""
        end
    end
    SetBarLabelShown(bar, shown)
end

---@param bar table?
local function RestoreBarDefaultLabel(bar)
    if not bar then
        return
    end

    local text = bar.defaultLabelText or ""
    SetBarLabelText(bar, text, text ~= "")
end

---@param bar table?
---@param text SSTLuaValue? # secret text passes through to SetText (AllowedWhenTainted)
---@param shown boolean?
function ns.SetBarLabelText(bar, text, shown)
    SetBarLabelText(bar, text, shown)
end

---@param bar table?
function ns.RestoreBarDefaultLabel(bar)
    RestoreBarDefaultLabel(bar)
end

---@param fn fun(bar: Frame)
local function ForEachAllBar(fn)
    if ns.enemyBar then fn(ns.enemyBar) end
    if ns.mhBar then fn(ns.mhBar) end
    if ns.ohBar then fn(ns.ohBar) end
    if ns.rangedBar then fn(ns.rangedBar) end
    if ns.hunterCastBar then fn(ns.hunterCastBar) end
    if ns.hunterRangeHelperBar then fn(ns.hunterRangeHelperBar) end
    if ns.rogueEnergyTickBar then fn(ns.rogueEnergyTickBar) end
    if ns.rogueEnergyTotalBar then fn((ns.rogueEnergyTotalBar --[[@as Frame]])) end
    if ns.rogueSliceAndDiceBar then fn(ns.rogueSliceAndDiceBar) end
    if ns.playerPowerBar then fn(ns.playerPowerBar) end
end
ns.ForEachAllBar = ForEachAllBar

function ns.RefreshBarLabelStyles()
    ForEachAllBar(function(bar)
        if bar.labelText then
            SetBarLabelShown(bar, bar.labelText:IsShown(), true)
        end
    end)
    if ns.enemyBar and ns.enemyBar.labelText then
        SyncBarLabelText(ns.enemyBar, ns.enemyBar.labelText:GetText())
    end
    if ns.hunterCastBar and ns.hunterCastBar.labelText then
        SyncBarLabelText(ns.hunterCastBar, ns.hunterCastBar.labelText:GetText())
    end
    if ns.rangedBar and ns.rangedBar.labelText then
        SyncBarLabelText(ns.rangedBar, ns.rangedBar.labelText:GetText())
    end
    if ns.mhBar and ns.mhBar.labelText then
        SyncBarLabelText(ns.mhBar, ns.mhBar.labelText:GetText())
    end
    if ns.ohBar and ns.ohBar.labelText then
        SyncBarLabelText(ns.ohBar, ns.ohBar.labelText:GetText())
    end
end

---@param spellId SSTLuaValue?
---@return boolean
local function IsHunterCastSpell(spellId)
    return spellId ~= nil and ns.IsHunterCastSpell and ns.IsHunterCastSpell(spellId)
end

---@return (string|number)?, string?, number?, number?
local function GetLiveHunterCastInfo()
    if type(ns.GetUnitCastingSpellInfo) ~= "function" then
        return nil, nil, nil, nil
    end

    return ns.GetUnitCastingSpellInfo("player")
end

---@param now number
---@return number?, number?
local function GetHunterHiddenCastWindowFromRangedTimer(now)
    -- NOTE: The hidden cast window depends only on the ranged timer, not melee state.
    -- Hunters can have both MH and ranged swings active simultaneously, and the
    -- Auto Shot cast window should always be available for the cast bar to render.
    local t = ns.timers and ns.timers.ranged
    if not t or t.state ~= "swinging" or not t.duration or t.duration <= 0 then
        return nil, nil
    end

    if t.hiddenCastWindowStart and t.hiddenCastWindowDuration and t.hiddenCastWindowDuration > 0 then
        local storedWindowStart = t.hiddenCastWindowStart
        local storedWindowEnd = storedWindowStart + t.hiddenCastWindowDuration
        -- The cache is only trusted while it still describes the live cycle:
        -- a swing restart (weapon swap, extra attack) moves lastSwing, and a
        -- stale window would otherwise end on the old cycle's instant.
        local liveWindowEnd = t.lastSwing + t.duration
        local windowDrifted = math.abs(storedWindowEnd - liveWindowEnd) > 0.05
        if windowDrifted then
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
        elseif now < storedWindowStart then
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
        elseif now <= storedWindowEnd then
            return storedWindowStart, t.hiddenCastWindowDuration
        elseif ns.isMoving == true and now >= storedWindowStart then
            -- Moving past cached window: recompute from live timer instead of
            -- shifting the start forward, which can push the window past the real swing end
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
        else
            t.hiddenCastWindowStart = nil
            t.hiddenCastWindowDuration = nil
        end
    end

    local castWindow = math.max(GetRangedCastWindow() or 0.5, 0.01)
    local windowEnd = t.lastSwing + t.duration
    local windowStart = windowEnd - castWindow
    local latencyBuffer = math.max(ns.cachedLatency or 0, 0.05) + 0.15
    local graceAllowance = (ns.hunterSteadyShotEndedInRedZone and (now - ns.hunterSteadyShotEndedInRedZone) <= 1.0) and (ns.STEADY_SHOT_GRACE or 0.5) or 0
    local maxWindowEnd = windowEnd + latencyBuffer + graceAllowance

    if now < windowStart or now > maxWindowEnd then
        return nil, nil
    end

    t.hiddenCastWindowStart = windowStart
    t.hiddenCastWindowDuration = castWindow

    return windowStart, castWindow
end
ns.GetHunterHiddenCastWindowFromRangedTimer = GetHunterHiddenCastWindowFromRangedTimer

---@param now number?
---@return boolean
local function IsStoredHunterCastDisplayStateActive(now)
    if ns.hunterCastActive ~= true or not IsHunterCastSpell(ns.hunterCastSpellId) then
        return false
    end

    if ns.IsAutoShotSpell and ns.IsAutoShotSpell(ns.hunterCastSpellId) then
        return false
    end

    ---@type number?
    local startTime = ns.hunterCastStartTime
    ---@type number?
    local duration = ns.hunterCastDuration
    if not startTime or not duration or duration <= 0 then
        return false
    end

    if now and now >= (startTime + duration) then
        if ns.ClearHunterCastState then
            ns.ClearHunterCastState()
        end
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
        return false
    end

    return true
end

ShouldShowHunterCastBar = function ()
    local cfg = ns.classConfig or {}
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if ns.playerClass ~= "HUNTER" or not ns.hunterCastBar or not cfg.ranged or db.showRanged == false then
        return false
    end

    local now = ns.GetAlignedTime()
    local rangedWindowStart = GetHunterHiddenCastWindowFromRangedTimer(now)

    if IsStoredHunterCastDisplayStateActive(now) then
        return true
    end

    if type(ns.GetUnitCastingSpellInfo) == "function" then
        local liveSpell = GetLiveHunterCastInfo()
        if IsHunterCastSpell(liveSpell) then
            if ns.IsAutoShotSpell and ns.IsAutoShotSpell(liveSpell) then
                if rangedWindowStart then
                    return true
                end
            else
                return true
            end
        end
    end

    if rangedWindowStart then
        return true
    end

    return false
end
ns.ShouldShowHunterCastBar = ShouldShowHunterCastBar

-- ============================================================
-- Bar factory
-- ============================================================
---@param frameName string?
---@param width number?
---@param height number?
---@return SSTStatusBar
local function CreateBar(frameName, width, height)
    local f = CreateFrame("StatusBar", frameName, UIParent)
    ---@cast f SSTStatusBar
    f:SetSize(ns.Scale(width or ns.BAR_WIDTH), ns.Scale(height or ns.BAR_HEIGHT))
    f:SetPoint("CENTER", UIParent, "CENTER", 0, -100)
    f:SetMovable(true)
    f:EnableMouse(false) -- mouse enabled later by ns.ApplyLockBars() when unlocked
    f:SetClampedToScreen(true)
    f:SetHitRectInsets(-50, -50, -50, -50)
    f:SetStatusBarTexture(ns.GetBarTexture())
    f:SetStatusBarColor(0, 0, 0, 1)
    f:SetAlpha(0)

    local overlayFrame = CreateOverlayFrame(f)
    f.overlayFrame = overlayFrame

    local statusBarTexture = f:GetStatusBarTexture()
    if statusBarTexture then
        statusBarTexture:SetDrawLayer(ns.GetBarTextureLayer())
    end

    local backgroundTexture = f:CreateTexture(nil, "BACKGROUND")
    backgroundTexture:SetAllPoints(f)
    local backgroundColor = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor()
        or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBackgroundColor)
    backgroundColor = backgroundColor or { r = 0, g = 0, b = 0, a = 0.5 }
    backgroundTexture:SetColorTexture(backgroundColor.r or 0, backgroundColor.g or 0, backgroundColor.b or 0, 1)
    backgroundTexture:SetAlpha(backgroundColor.a ~= nil and backgroundColor.a or (ns.GetBarBackgroundAlpha() or 1))

    -- Border: 4 thin edges so the fill remains visible
    local borderColor = ns.GetBarBorderColor and ns.GetBarBorderColor()
        or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.barBorderColor)
    borderColor = borderColor or { r = 0, g = 0, b = 0, a = 1 }
    local borderTop = f:CreateTexture(nil, "OVERLAY")
    borderTop:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
    borderTop:SetPoint("TOPLEFT", -1, 1)
    borderTop:SetPoint("TOPRIGHT", 1, 1)
    borderTop:SetHeight(1)

    local borderBottom = f:CreateTexture(nil, "OVERLAY")
    borderBottom:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
    borderBottom:SetPoint("BOTTOMLEFT", -1, -1)
    borderBottom:SetPoint("BOTTOMRIGHT", 1, -1)
    borderBottom:SetHeight(1)

    local borderLeft = f:CreateTexture(nil, "OVERLAY")
    borderLeft:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
    borderLeft:SetPoint("TOPLEFT", -1, 1)
    borderLeft:SetPoint("BOTTOMLEFT", -1, -1)
    borderLeft:SetWidth(1)

    local borderRight = f:CreateTexture(nil, "OVERLAY")
    borderRight:SetColorTexture(borderColor.r or 0, borderColor.g or 0, borderColor.b or 0, borderColor.a or 1)
    borderRight:SetPoint("TOPRIGHT", 1, 1)
    borderRight:SetPoint("BOTTOMRIGHT", 1, -1)
    borderRight:SetWidth(1)

    f.borderTextures = { top = borderTop, bottom = borderBottom, left = borderLeft, right = borderRight }

    local sparkTexture = overlayFrame:CreateTexture(nil, "OVERLAY")
    sparkTexture:SetTexture(ns.GetSparkTexture())
    if ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(sparkTexture, ns.GetSparkTextureLayer(), ns.GetBarTextureLayer())
    else
        sparkTexture:SetDrawLayer(ns.GetSparkTextureLayer())
    end
    sparkTexture:SetBlendMode(GetSparkBlendMode())
    -- Scaled like ApplyBarSize's resize path: settings are unscaled base
    -- pixels, every application site scales identically or the spark size
    -- depends on which path ran last.
    sparkTexture:SetWidth(ns.Scale(ns.GetSparkWidth()))
    local sparkHeight = ClampSparkHeightForBar(f, ns.Scale(ns.GetSparkHeight()))
    sparkTexture:SetHeight(sparkHeight)
    local sparkColor = ns.GetSparkColor() or ns.DB_DEFAULTS.sparkColor
    if sparkColor then
        sparkTexture:SetVertexColor(sparkColor.r or 1, sparkColor.g or 1, sparkColor.b or 1, sparkColor.a or 1)
    else
        sparkTexture:SetVertexColor(1, 1, 1, 1)
    end
    sparkTexture:SetAlpha(1)
    sparkTexture:SetPoint("CENTER", overlayFrame, "LEFT", 0, 0)

    local labelOutlineText = overlayFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    labelOutlineText:SetPoint("CENTER")
    local outlineFontPath, outlineFontSize = labelOutlineText:GetFont()
    if outlineFontPath and outlineFontSize then
        labelOutlineText:SetFont(outlineFontPath, outlineFontSize, "OUTLINE")
    end
    labelOutlineText:SetTextColor(1, 1, 1, 1)
    labelOutlineText:Hide()

    local labelText = overlayFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    labelText:SetPoint("CENTER")
    labelText:SetShadowColor(0, 0, 0, 1)
    labelText:SetShadowOffset(1, -1)
    labelText:Show()

    f.backgroundTexture = backgroundTexture
    f.statusBarTexture = statusBarTexture
    f.sparkTexture = sparkTexture
    f.labelOutlineText = labelOutlineText
    f.labelText = labelText
    f.barWidth = f:GetWidth()
    return f
end

---@return SSTStatusBar
local function CreateEnemyBar()
    local f = CreateBar("SuperSwingTimerEnemyBar")
    ---@type SSTColor?
    local c = ns.GetBarColor and ns.GetBarColor("enemy")
        or (SuperSwingTimerDB and SuperSwingTimerDB.colors and SuperSwingTimerDB.colors.enemy)
    if c then
        f:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
    else
        f:SetStatusBarColor(1, 0, 0, 1)
    end
    f.defaultLabelText = "Enemy"
    RestoreBarDefaultLabel(f)
    f:SetMinMaxValues(0, 1)
    ns.enemyBar = f
    return f
end

-- ============================================================
-- Ranged bar (preserves v1.x behavior exactly)
-- ============================================================
---@return SSTStatusBar
local function CreateRangedBar()
    local f = CreateBar("SuperSwingTimerRangedBar")
    local overlayFrame = ns.GetOverlayFrame and ns.GetOverlayFrame(f) or f

    -- Cast-window overlay (red while moving, green when stopped before the breakpoint)
    local castOverlay = overlayFrame:CreateTexture(nil, "ARTWORK")
    local autoShotUnsafeColor = GetAutoShotWindowColor("autoShotUnsafe", { r = 1, g = 0, b = 0, a = 0.4 })
    castOverlay:SetColorTexture(
        autoShotUnsafeColor.r or 1, autoShotUnsafeColor.g or 0, autoShotUnsafeColor.b or 0,
        autoShotUnsafeColor.a ~= nil and autoShotUnsafeColor.a or 0.4
    )
    castOverlay:SetPoint("TOPRIGHT")
    castOverlay:SetPoint("BOTTOMRIGHT")
    if ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(
            castOverlay, ns.GetWeaveMarkerLayer and ns.GetWeaveMarkerLayer() or "OVERLAY",
            ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK"
        )
    end
    castOverlay:SetWidth(0)
    f.castOverlay = castOverlay

    -- Opaque marker showing where the bar will switch into the cast window.
    local castThresholdMarker = overlayFrame:CreateTexture(nil, "OVERLAY")
    castThresholdMarker:SetColorTexture(0, 0, 0, 1)
    castThresholdMarker:SetWidth(3)
    castThresholdMarker:SetPoint("TOPLEFT")
    castThresholdMarker:SetPoint("BOTTOMLEFT")
    if ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(castThresholdMarker, ns.GetWeaveTriangleLayer(), ns.GetBarTextureLayer())
    end
    castThresholdMarker:Hide()
    f.castThresholdMarker = castThresholdMarker

    f.defaultLabelText = ""
    RestoreBarDefaultLabel(f)
    f:SetMinMaxValues(0, 1)
    ns.rangedBar = f
    return f
end

---@return string
local function GetHunterRangedBarLabel()
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local label = db and db.hunterRangedBarLabel or (ns.DB_DEFAULTS and ns.DB_DEFAULTS.hunterRangedBarLabel) or ""
    return strtrim(label or "")
end

---@param labelText string|nil
function ns.ApplyHunterRangedBarLabel(labelText)
    local normalized = strtrim(labelText or "")
    if SuperSwingTimerDB then
        SuperSwingTimerDB.hunterRangedBarLabel = normalized
    end
    if ns.rangedBar then
        ns.rangedBar.defaultLabelText = normalized
        RestoreBarDefaultLabel(ns.rangedBar)
    end
end

---@return SSTStatusBar
local function CreateHunterCastBar()
    local f = CreateBar("SuperSwingTimerHunterCastBar", nil, ns.HUNTER_CAST_BAR_HEIGHT or 15)
    local rangedBar = ns.rangedBar
    if not rangedBar then
        -- No ranged bar yet — hide until bars are fully initialized
        f:SetAlpha(0)
        ns.hunterCastBar = f
        return f
    end
    local overlayFrame = ns.GetOverlayFrame and ns.GetOverlayFrame(f) or f

    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", rangedBar, "BOTTOMLEFT", 0, -(ns.HUNTER_CAST_BAR_GAP or 2))
    f:SetPoint("TOPRIGHT", rangedBar, "BOTTOMRIGHT", 0, -(ns.HUNTER_CAST_BAR_GAP or 2))
    f:SetMovable(false)
    f:EnableMouse(false)
    f.defaultLabelText = ""
    RestoreBarDefaultLabel(f)
    if f.labelText then
        f.labelText:ClearAllPoints()
        f.labelText:SetPoint("LEFT", f, "LEFT", 4, 0)
        f.labelText:SetPoint("RIGHT", f, "RIGHT", -60, 0)
        f.labelText:SetJustifyH("LEFT")
    end
    if f.labelOutlineText then
        f.labelOutlineText:ClearAllPoints()
        f.labelOutlineText:SetPoint("LEFT", f, "LEFT", 4, 0)
        f.labelOutlineText:SetPoint("RIGHT", f, "RIGHT", -60, 0)
        f.labelOutlineText:SetJustifyH("LEFT")
    end
    local countdownText = overlayFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countdownText:SetPoint("RIGHT", f, "RIGHT", -4, 0)
    countdownText:SetJustifyH("RIGHT")
    countdownText:SetTextColor(1, 1, 1, 1)
    f.countdownText = countdownText
    if ns.GetRangedBarTexture then
        f:SetStatusBarTexture(ns.GetRangedBarTexture())
    end
    if ns.GetBarColor then
        local c = ns.GetBarColor("hunterCastBar")
        if c then
            f:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
    end
    f:SetAlpha(0)

    local latencyOverlay = overlayFrame:CreateTexture(nil, "ARTWORK")
    latencyOverlay:SetPoint("TOPRIGHT")
    latencyOverlay:SetPoint("BOTTOMRIGHT")
    latencyOverlay:SetWidth(0)
    if ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(
            latencyOverlay, ns.GetWeaveMarkerLayer and ns.GetWeaveMarkerLayer() or "OVERLAY",
            ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK"
        )
    end
    f.latencyOverlay = latencyOverlay

    local latencyMarker = overlayFrame:CreateTexture(nil, "OVERLAY")
    latencyMarker:SetColorTexture(1, 1, 1, 1)
    latencyMarker:SetPoint("TOPLEFT")
    latencyMarker:SetPoint("BOTTOMLEFT")
    latencyMarker:SetWidth(2)
    if ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(
            latencyMarker, ns.GetWeaveTriangleLayer and ns.GetWeaveTriangleLayer() or "OVERLAY",
            ns.GetBarTextureLayer and ns.GetBarTextureLayer() or "ARTWORK"
        )
    end
    latencyMarker:Hide()
    f.latencyMarker = latencyMarker

    f:SetMinMaxValues(0, 1)
    f:SetValue(0)
    f:SetAlpha(0)
    ns.hunterCastBar = f
    return f
end

-- ============================================================
-- Melee bars (MH and optional OH)
-- ============================================================
---@return SSTStatusBar
local function CreateMHBar()
    local f = CreateBar("SuperSwingTimerMHBar")
    ---@type SSTColor?
    local c = ns.GetBarColor and ns.GetBarColor("mh")
        or (SuperSwingTimerDB and SuperSwingTimerDB.colors and SuperSwingTimerDB.colors.mh)
    if c then
        f:SetStatusBarColor(c.r, c.g, c.b, c.a)
    else
        f:SetStatusBarColor(0, 0, 0, 1)
    end
    f.defaultLabelText = "Main Hand"
    RestoreBarDefaultLabel(f)
    f:SetMinMaxValues(0, 1)
    ns.mhBar = f
    return f
end

---@return SSTStatusBar
local function CreateOHBar()
    local mh = ns.mhBar
    local f = ns.ohBar or rawget(_G, "SuperSwingTimerOHBar")
    local offHandHeight = GetOffHandBarHeight((mh and mh:GetHeight()) or ns.BAR_HEIGHT)
    local offHandWidth = (mh and mh:GetWidth()) or ns.BAR_WIDTH
    if not f then
        f = CreateBar("SuperSwingTimerOHBar", offHandWidth, offHandHeight)
    end
    ---@type SSTColor?
    local c = ns.GetBarColor and ns.GetBarColor("oh")
        or (SuperSwingTimerDB and SuperSwingTimerDB.colors and SuperSwingTimerDB.colors.oh)
    if c then
        f:SetStatusBarColor(c.r, c.g, c.b, c.a)
    else
        f:SetStatusBarColor(0, 0, 0, 1)
    end
    f.defaultLabelText = "Off Hand"
    RestoreBarDefaultLabel(f)
    f:SetMinMaxValues(0, 1)
    f:SetSize(offHandWidth, offHandHeight)
    if f.sparkTexture then
        f.sparkTexture:SetHeight(ClampSparkHeightForBar(f, ns.Scale(ns.GetSparkHeight())))
    end
    -- Anchor OH below MH with 2px gap
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", mh, "BOTTOMLEFT", 0, -2)
    f:SetPoint("TOPRIGHT", mh, "BOTTOMRIGHT", 0, -2)
    f:Show()
    ns.ohBar = f
    return f
end

-- ============================================================
-- Cast-zone visual for ranged bar
-- ============================================================
---@param castWindow number?
---@param isSafeStop boolean?
local function UpdateCastZoneVisual(castWindow, isSafeStop)
    local f = ns.rangedBar
    if not f then return end
    ---@type Texture?
    local castOverlay = f.castOverlay
    if not castOverlay then return end
    local t = ns.timers.ranged
    local duration = t and t.duration or 0
    local barWidth = f:GetWidth() or f.barWidth or ns.BAR_WIDTH or 0
    castWindow = castWindow or GetRangedCastWindow()
    if t and t.state == "swinging" and duration > 0 and castWindow > 0 then
        local width = math.min((castWindow / duration) * barWidth, barWidth)
        if width < 0 then width = 0 end
        if castOverlay._sstZoneW ~= width then
            castOverlay._sstZoneW = width
            castOverlay:SetWidth(width)
        end

        if isSafeStop == nil then
            isSafeStop = IsRangedCastWindowSafe(t, castWindow)
        end
        local zoneColor
        if isSafeStop then
            zoneColor = GetAutoShotWindowColor("autoShotSafe", { r = 0.2, g = 0.78, b = 0.25, a = 0.4 })
        else
            zoneColor = GetAutoShotWindowColor("autoShotUnsafe", { r = 1, g = 0, b = 0, a = 0.4 })
        end
        local zoneR = zoneColor.r or (isSafeStop and 0.2 or 1)
        local zoneG = zoneColor.g or (isSafeStop and 0.78 or 0)
        local zoneB = zoneColor.b or (isSafeStop and 0.25 or 0)
        local zoneA = zoneColor.a ~= nil and zoneColor.a or 0.4
        if castOverlay._sstZoneR ~= zoneR or castOverlay._sstZoneG ~= zoneG
            or castOverlay._sstZoneB ~= zoneB or castOverlay._sstZoneA ~= zoneA then
            castOverlay._sstZoneR, castOverlay._sstZoneG = zoneR, zoneG
            castOverlay._sstZoneB, castOverlay._sstZoneA = zoneB, zoneA
            castOverlay:SetColorTexture(zoneR, zoneG, zoneB, zoneA)
        end

        if f.castThresholdMarker then
            local markerWidth = math.min(3, barWidth)
            local markerLeft = math.max(barWidth - width - (markerWidth * 0.5), 0)
            ---@type Frame
            local markerAnchor = ns.GetOverlayFrame and ns.GetOverlayFrame(f) or f
            ---@type Texture
            local marker = f.castThresholdMarker
            if marker._sstMarkerLeft ~= markerLeft or marker._sstMarkerW ~= markerWidth or marker._sstMarkerAnchor ~= markerAnchor then
                marker._sstMarkerLeft = markerLeft
                marker._sstMarkerW = markerWidth
                marker._sstMarkerAnchor = markerAnchor
                marker:ClearAllPoints()
                marker:SetPoint("TOPLEFT", markerAnchor, "LEFT", markerLeft, 0)
                marker:SetPoint("BOTTOMLEFT", markerAnchor, "LEFT", markerLeft, 0)
                marker:SetWidth(markerWidth)
            end
            marker._sstMarkerShown = true
            marker:Show()
        end
    else
        if castOverlay._sstZoneW ~= 0 then
            castOverlay._sstZoneW = 0
            castOverlay:SetWidth(0)
        end
        if f.castThresholdMarker and f.castThresholdMarker._sstMarkerShown ~= false then
            f.castThresholdMarker._sstMarkerShown = false
            f.castThresholdMarker:Hide()
        end
    end
end
ns.UpdateCastZoneVisual = UpdateCastZoneVisual

--- Pick the hunter cast-bar colour for a clip verdict.
--  Pure: true -> the safe tint, false -> the clip tint, nil (unknown) -> the base
--  fill colour. Missing colour tables fall back to the shipped defaults so a
--  half-initialised DB never paints a nil colour.
--  @param clipSafe (boolean|nil) verdict from the cast-window maths
--  @param baseColor (table) default cast-bar colour
--  @return (number) r
--  @return (number) g
--  @return (number) b
--  @return (number) a
---@param clipSafe SSTLuaValue?
---@param baseColor SSTColor?
---@return number r, number g, number b, number a
function ns.ResolveHunterCastBarColor(clipSafe, baseColor)
    local base = type(baseColor) == "table" and baseColor or {}
    local alpha = base.a ~= nil and base.a or 1
    if clipSafe == true then
        local safe = ns.GetBarColor and ns.GetBarColor("clipSafe") or nil
        local safeAlpha = (safe and safe.a ~= nil) and safe.a or alpha
        return (safe and safe.r) or 0.2, (safe and safe.g) or 0.78, (safe and safe.b) or 0.25, safeAlpha
    elseif clipSafe == false then
        local zone = ns.GetBarColor and ns.GetBarColor("clipZone") or nil
        local zoneAlpha = (zone and zone.a ~= nil) and zone.a or alpha
        return (zone and zone.r) or 1, (zone and zone.g) or 0, (zone and zone.b) or 0, zoneAlpha
    end
    return base.r or 0.35, base.g or 0.65, base.b or 0.95, alpha
end

---@param spellId SSTLuaValue?
---@param remainingCastTime number?
---@param now number?
local function ApplyHunterCastBarColor(spellId, remainingCastTime, now)
    local f = ns.hunterCastBar
    if not f then
        return nil
    end

    -- Use the dedicated hunter cast bar color, not the ranged bar fill color
    -- This allows users to set the cast bar color independently from the ranged bar
    local baseColor = (ns.GetBarColor and ns.GetBarColor("hunterCastBar")) or { r = 0.35, g = 0.65, b = 0.95, a = 1 }
    local clipSafe = nil
    if spellId and remainingCastTime and remainingCastTime > 0 then
        local isSpellEligible = (ns.IsHunterActualCastSpell and ns.IsHunterActualCastSpell(spellId))
            or (ns.IsMultiShotSpell and ns.IsMultiShotSpell(spellId))
        if isSpellEligible then
            local timeUntilNextShot = ns.GetTimeUntilNextHunterRangedShot and ns.GetTimeUntilNextHunterRangedShot(now)
                or nil
            if timeUntilNextShot ~= nil then
                local safetyBuffer = math.max(ns.cachedLatency or 0, 0.03)
                local isMultiShot = ns.IsMultiShotSpell and ns.IsMultiShotSpell(spellId)
                -- Multi-Shot has 0 grace: its hidden window delays Auto Shot on overlap.
                -- Steady Shot has a 0.5s grace period: Auto Shot fires during the last 0.5s
                -- of the cast without clipping. This makes the green/red tint match real
                -- TBC hunter clip behavior for both spell types.
                local gracePeriod = isMultiShot and 0 or (ns.STEADY_SHOT_GRACE or 0.5)
                clipSafe = remainingCastTime <= math.max(timeUntilNextShot + gracePeriod - safetyBuffer, 0)
                local r, g, b, a = ns.ResolveHunterCastBarColor(clipSafe, baseColor)
                f:SetStatusBarColor(r, g, b, a)
                return clipSafe
            end
        end
    end

    local r, g, b, a = ns.ResolveHunterCastBarColor(clipSafe, baseColor)
    f:SetStatusBarColor(r, g, b, a)
    return clipSafe
end

---@param duration number?
---@param showVisual boolean?
local function UpdateHunterCastLatencyVisual(duration, showVisual)
    local f = ns.hunterCastBar
    if not f or not f.latencyOverlay then
        return
    end

    if not showVisual or not duration or duration <= 0 then
        if f.latencyOverlay._sstZoneW ~= 0 then
            f.latencyOverlay._sstZoneW = 0
            f.latencyOverlay:SetWidth(0)
        end
        if f.latencyMarker and f.latencyMarker._sstMarkerShown ~= false then
            f.latencyMarker._sstMarkerShown = false
            f.latencyMarker:Hide()
        end
        return
    end

    local latencyWindow = math.max(ns.cachedLatency or 0, 0)
    local barWidth = f:GetWidth() or f.barWidth or ns.BAR_WIDTH or 0
    if latencyWindow <= 0 or barWidth <= 0 then
        if f.latencyOverlay._sstZoneW ~= 0 then
            f.latencyOverlay._sstZoneW = 0
            f.latencyOverlay:SetWidth(0)
        end
        if f.latencyMarker and f.latencyMarker._sstMarkerShown ~= false then
            f.latencyMarker._sstMarkerShown = false
            f.latencyMarker:Hide()
        end
        return
    end

    local overlayColor = GetAutoShotWindowColor("autoShotUnsafe", { r = 1, g = 0, b = 0, a = 0.4 })
    local overlayAlpha = overlayColor.a ~= nil and overlayColor.a or 0.4
    local latR = overlayColor.r or 1
    local latG = overlayColor.g or 0
    local latB = overlayColor.b or 0
    local latA = math.max(math.min(overlayAlpha * 0.6, 0.35), 0.12)
    if f.latencyOverlay._sstZoneR ~= latR or f.latencyOverlay._sstZoneG ~= latG
        or f.latencyOverlay._sstZoneB ~= latB or f.latencyOverlay._sstZoneA ~= latA then
        f.latencyOverlay._sstZoneR, f.latencyOverlay._sstZoneG = latR, latG
        f.latencyOverlay._sstZoneB, f.latencyOverlay._sstZoneA = latB, latA
        f.latencyOverlay:SetColorTexture(latR, latG, latB, latA)
    end

    local width = math.min((latencyWindow / duration) * barWidth, barWidth)
    if width <= 0 then
        if f.latencyOverlay._sstZoneW ~= 0 then
            f.latencyOverlay._sstZoneW = 0
            f.latencyOverlay:SetWidth(0)
        end
        if f.latencyMarker and f.latencyMarker._sstMarkerShown ~= false then
            f.latencyMarker._sstMarkerShown = false
            f.latencyMarker:Hide()
        end
        return
    end

    if f.latencyOverlay._sstZoneW ~= width then
        f.latencyOverlay._sstZoneW = width
        f.latencyOverlay:SetWidth(width)
    end
    if f.latencyMarker then
        ---@type Frame
        local markerAnchor = ns.GetOverlayFrame and ns.GetOverlayFrame(f) or f
        local markerWidth = math.min(2, barWidth)
        local markerLeft = math.max(barWidth - width - (markerWidth * 0.5), 0)
        ---@type Texture
        local marker = f.latencyMarker
        if marker._sstMarkerLeft ~= markerLeft or marker._sstMarkerW ~= markerWidth or marker._sstMarkerAnchor ~= markerAnchor then
            marker._sstMarkerLeft = markerLeft
            marker._sstMarkerW = markerWidth
            marker._sstMarkerAnchor = markerAnchor
            marker:ClearAllPoints()
            marker:SetPoint("TOPLEFT", markerAnchor, "LEFT", markerLeft, 0)
            marker:SetPoint("BOTTOMLEFT", markerAnchor, "LEFT", markerLeft, 0)
            marker:SetWidth(markerWidth)
        end
        marker._sstMarkerShown = true
        marker:Show()
    end
end

local function UpdateHunterCastBar()
    local f = ns.hunterCastBar
    if not f then
        return
    end

    if not ShouldShowHunterCastBar() then
        RestoreBarDefaultLabel(f)
        f:SetAlpha(0)
        f:SetMinMaxValues(0, 1)
        f:SetValue(0)
        UpdateHunterCastLatencyVisual(nil, false)
        UpdateHunterMeleeBarAnchor(false)
        return
    end

    local now = ns.GetAlignedTime()
    local castWindow = math.max(GetRangedCastWindow() or 0.5, 0.01)
    -- ns.CAST_WINDOW is a constant defined in Constants.lua
    local elapsedTime
    ---@type number?
    local duration
    local rangedWindowStart, rangedWindowDuration = GetHunterHiddenCastWindowFromRangedTimer(now)
    local usingStoredHunterCast = false
    local usingLiveHunterCast = false
    local isAutoShotHiddenWindow = false

    ---@type SSTLuaValue?
    local spellId = ns.hunterCastSpellId or ns.currentCastSpellId
    ---@type number?
    local startTime = nil
    if type(ns.GetUnitCastingSpellInfo) == "function" then
        local liveSpell, liveSpellName, startTimeMs, endTimeMs = GetLiveHunterCastInfo()
        if IsHunterCastSpell(liveSpell) then
            local isAutoShotSpell = ns.IsAutoShotSpell and ns.IsAutoShotSpell(liveSpell)
            spellId = liveSpell
            if isAutoShotSpell then
                if rangedWindowStart and rangedWindowDuration and rangedWindowDuration > 0 then
                    usingLiveHunterCast = true
                    startTime = rangedWindowStart
                    duration = rangedWindowDuration
                end
            else
                usingLiveHunterCast = true
                spellId = liveSpell or liveSpellName
                if type(startTimeMs) == "number" and startTimeMs > 0 then
                    startTime = (startTimeMs / 1000)
                end
                if type(startTimeMs) == "number" and type(endTimeMs) == "number" and endTimeMs > startTimeMs then
                    duration = math.max((endTimeMs - startTimeMs) / 1000, 0.01)
                end
            end
        end
    end
    if usingLiveHunterCast and not startTime then
        startTime = now
    end

    if usingLiveHunterCast and (not duration or duration <= 0) then
        duration = math.max(ns.hunterCastDuration or castWindow, 0.01)
    end

    if not startTime and IsStoredHunterCastDisplayStateActive(now) then
        usingStoredHunterCast = true
        spellId = ns.hunterCastSpellId --[[@as SSTLuaValue?]]
        startTime = ns.hunterCastStartTime --[[@as number?]]
        duration = math.max(ns.hunterCastDuration or castWindow, 0.01)
    end

    if not startTime and rangedWindowStart and rangedWindowDuration and rangedWindowDuration > 0 then
        spellId = ns.AUTO_SHOT_ID
        startTime = rangedWindowStart
        duration = rangedWindowDuration
        isAutoShotHiddenWindow = true
    end

    local persistSpellState = spellId and not (ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellId))
    if usingLiveHunterCast and persistSpellState and startTime and duration and duration > 0 then
        ns.hunterCastStartTime = startTime
        ns.hunterCastDuration = duration
        ns.hunterCastSpellId = spellId
        ns.hunterCastActive = true
    end

    if startTime and duration and duration > 0 then
        elapsedTime = now - startTime
    end

    if not startTime or not duration or duration <= 0 then
        RestoreBarDefaultLabel(f)
        f:SetAlpha(0)
        f:SetMinMaxValues(0, 1)
        f:SetValue(0)
        UpdateHunterCastLatencyVisual(nil, false)
        UpdateHunterMeleeBarAnchor(false)
        return
    end

    if elapsedTime == nil then
        elapsedTime = 0
    elseif elapsedTime < 0 then
        elapsedTime = 0
    elseif elapsedTime > duration then
        elapsedTime = duration
    end

    if elapsedTime >= duration and usingStoredHunterCast then
        if ns.ClearHunterCastState then
            ns.ClearHunterCastState()
        end
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
    end

    local showActualCastLabel = spellId and ns.IsHunterActualCastSpell
        and ns.IsHunterActualCastSpell(spellId) and not (ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellId))
    local showMultiShotLabel = spellId and ns.IsMultiShotSpell and ns.IsMultiShotSpell(spellId)
        and not (ns.IsAutoShotSpell and ns.IsAutoShotSpell(spellId))
    local showAutoShotLabel = spellId and isAutoShotHiddenWindow
    local remainingTime = math.max(duration - elapsedTime, 0)
    local remTenth = math.floor(remainingTime * 10 + 0.5)
    if showActualCastLabel or showMultiShotLabel then
        if f._lastRemTenth ~= remTenth or f._lastCastSpellId ~= spellId then
            f._lastRemTenth = remTenth
            f._lastCastSpellId = spellId
            local spellName = (type(spellId) == "string" and spellId) or (ns.GetSpellInfo and ns.GetSpellInfo(spellId --[[@as number|string]]))
                or "Cast"
            SetBarLabelText(f, string.format("%s %.1f", spellName or "Cast", remainingTime), true)
        end
    elseif showAutoShotLabel then
        if f._lastRemTenth ~= remTenth or f._lastCastSpellId ~= "AUTOSHOT" then
            f._lastRemTenth = remTenth
            f._lastCastSpellId = "AUTOSHOT"
            SetBarLabelText(f, string.format("Auto Shot %.1f", remainingTime), true)
        end
    else
        f._lastRemTenth = nil
        f._lastCastSpellId = nil
        RestoreBarDefaultLabel(f)
    end

    if showAutoShotLabel then
        local baseColor = (ns.GetBarColor and ns.GetBarColor("hunterCastBar")) or { r = 0.35, g = 0.65, b = 0.95, a = 1 }
        f:SetStatusBarColor(baseColor.r or 0.35, baseColor.g or 0.65, baseColor.b or 0.95, baseColor.a or 1)
    else
        ApplyHunterCastBarColor(spellId, (showActualCastLabel or showMultiShotLabel) and remainingTime or nil, now)
    end
    UpdateHunterCastLatencyVisual(duration, (showActualCastLabel or showMultiShotLabel or showAutoShotLabel) == true)

    f:SetAlpha(1)
    f:SetMinMaxValues(0, duration)
    f:SetValue(elapsedTime)
    UpdateSparkPosition(f, duration > 0 and (elapsedTime / duration) or 0)
    UpdateHunterMeleeBarAnchor(true)
end

-- ============================================================
-- Bar position save/restore
-- ============================================================
---@param slot string
---@param frame Frame?
local function SavePosition(slot, frame)
    if not frame then return end
    local point, _, relativePoint, x, y = frame:GetPoint()
    if SuperSwingTimerDB then
        local positions = SuperSwingTimerDB.positions
        if not positions then
            positions = {}
            SuperSwingTimerDB.positions = positions
        end
        -- Store in UIParent space: the frame may be scaled (per-group scale),
        -- and a raw offset would no longer denote where the user placed it.
        local frameScale = (frame.GetEffectiveScale and frame:GetEffectiveScale()) or 1
        local uiScale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        local ratio = (uiScale ~= 0) and (frameScale / uiScale) or 1
        positions[slot] = {
            point = point,
            relativePoint = relativePoint,
            x = (x or 0) * ratio,
            y = (y or 0) * ratio,
        }
    end
    if ns.UpdatePowerBarAnchor then
        ns.UpdatePowerBarAnchor()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
end

---@param slot string
---@param frame Frame?
local function RestorePosition(slot, frame)
    if not frame then return end
    local positions = SuperSwingTimerDB and SuperSwingTimerDB.positions
    if not positions then return end
    local pos = positions[slot]
    if type(pos) == "table" and pos.point then
        -- Inverse of SavePosition's UIParent-space conversion.
        local frameScale = (frame.GetEffectiveScale and frame:GetEffectiveScale()) or 1
        local uiScale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        local ratio = (frameScale ~= 0) and (uiScale / frameScale) or 1
        frame:ClearAllPoints()
        frame:SetPoint(pos.point, UIParent, pos.relativePoint, (pos.x or 0) * ratio, (pos.y or 0) * ratio)
    end
end

function ns.RestoreAllBarPositions()
    RestorePosition("enemy", ns.enemyBar)
    RestorePosition("ranged", ns.rangedBar)
    if ns.playerClass ~= "HUNTER" then
        RestorePosition("mh", ns.mhBar)
    end

    if ns.ohBar and ns.mhBar then
        ns.ohBar:ClearAllPoints()
        ns.ohBar:SetPoint("TOPLEFT", ns.mhBar, "BOTTOMLEFT", 0, -2)
        ns.ohBar:SetPoint("TOPRIGHT", ns.mhBar, "BOTTOMRIGHT", 0, -2)
    end

    if ns.hunterCastBar and ns.rangedBar then
        ns.hunterCastBar:ClearAllPoints()
        ns.hunterCastBar:SetPoint("TOPLEFT", ns.rangedBar, "BOTTOMLEFT", 0, -(ns.HUNTER_CAST_BAR_GAP or 2))
        ns.hunterCastBar:SetPoint("TOPRIGHT", ns.rangedBar, "BOTTOMRIGHT", 0, -(ns.HUNTER_CAST_BAR_GAP or 2))
    end
    if ns.playerClass == "HUNTER" then
        UpdateHunterMeleeBarAnchor(nil, true)
        if ns.UpdateHunterRangeHelperVisual then
            ns.UpdateHunterRangeHelperVisual()
        end
    end

    if ns.rogueSliceAndDiceBar and ns.mhBar then
        ns.rogueSliceAndDiceBar:ClearAllPoints()
        ns.rogueSliceAndDiceBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        ns.rogueSliceAndDiceBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
    end

    if ns.UpdatePowerBarAnchor then
        ns.UpdatePowerBarAnchor()
    end

    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.UpdateCooldownHUDAnchor then
        ns.UpdateCooldownHUDAnchor(true)
    end
    -- Group drag offsets back to their anchors (positions.*Hud = 0,0).
    if SuperSwingTimerDB and SuperSwingTimerDB.positions then
        SuperSwingTimerDB.positions.utilityHud = { x = 0, y = 0 }
        SuperSwingTimerDB.positions.classUtilityHud = { x = 0, y = 0 }
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
    if ns.UpdateUtilityIcons then
        ns.UpdateUtilityIcons(0)
    end
end

-- ============================================================
-- Lock/unlock bars â€" controls mouse capture to prevent blocked
-- right-click camera movement when bars are locked.
-- Right-click passthrough uses SetMouseClickEnabled("RightButton", false)
-- (available since WotLK 3.1) rather than SetPropagateMouseClicks (11.0.0+)
-- which does not exist on TBC Anniversary 2.5.5 or Classic Era.
-- ============================================================
local function HideAllDragOverlays()
    if ns.mhBar and ns.mhBar._dragOverlay then ns.mhBar._dragOverlay:Hide() end
    if ns.ohBar and ns.ohBar._dragOverlay then ns.ohBar._dragOverlay:Hide() end
    if ns.rangedBar and ns.rangedBar._dragOverlay then ns.rangedBar._dragOverlay:Hide() end
    if ns.enemyBar and ns.enemyBar._dragOverlay then ns.enemyBar._dragOverlay:Hide() end
    if ns.SetCooldownHUDMoveOverlay then
        ns.SetCooldownHUDMoveOverlay(false)
    end
end
ns.HideAllDragOverlays = HideAllDragOverlays

---@param fn fun(bar: Frame)
local function ForEachSwingBar(fn)
    if ns.mhBar then fn(ns.mhBar) end
    if ns.ohBar then fn(ns.ohBar) end
    if ns.rangedBar then fn(ns.rangedBar) end
    if ns.enemyBar then fn(ns.enemyBar) end
end
ns.ForEachSwingBar = ForEachSwingBar

-- ============================================================
-- Forward-declared: move-mode group-lock restore is defined with the move
-- mode functions below, but ApplyLockBars / ApplyVisibility call it too.
local RestoreMoveModeGroupLocks

--- Lock or unlock all draggable bars. When locked, bars are
--  mouse-disabled to prevent accidental drag or camera interference.
--  During combat, bars are force-disabled regardless of lock state.
--  @return (nil)
function ns.ApplyLockBars()
    local locked = ns.AreBarsLocked()
    if locked or not ns.isMoveModeActive then
        if locked and ns.isMoveModeActive then
            ns.isMoveModeActive = false
            ns.barTestActive = false
            RestoreMoveModeGroupLocks()
        end
        if ns.moveHUD and ns.moveHUD.Hide then
            ns.moveHUD:Hide()
        end
        HideAllDragOverlays()
    elseif ns.isMoveModeActive and ns.SetCooldownHUDMoveOverlay then
        -- Move mode keeps the HUD handles up even when the HUD itself is
        -- hidden in the current context (showCooldownHud off, no visible
        -- buttons), since the unlock exists to let the user drag them.
        -- Only in move mode: a plain unlock must not leave a stale handle.
        ns.SetCooldownHUDMoveOverlay(true)
    end
    ForEachSwingBar(function(bar)
        local isHunterMH = (ns.playerClass == "HUNTER" and bar == ns.mhBar)
        -- Only enable mouse when unlocked AND the bar is actually visible.
        -- During combat, left-click drag uses manual mouse tracking since
        -- StartMoving() is a protected function blocked by combat lockdown.
        local isVisible = ((bar:IsShown() and (ns.SafeNumber(bar:GetAlpha()) or 0) > 0) or ns.barTestActive)
        if locked or isHunterMH or not isVisible then
            bar:EnableMouse(false)
        elseif not (bar.IsMouseEnabled and bar:IsMouseEnabled()) then
            bar:EnableMouse(true)
            -- EnableMouse(true) resets per-button click state; re-apply
            -- right-click passthrough so right-click always passes through
            -- to the game world for normal camera rotation.
            local setMouseClickEnabled = bar.SetMouseClickEnabled --[[@as fun(self: Frame, button: string, enabled: boolean)]]
            pcall(setMouseClickEnabled, bar, "RightButton", false)
        end
    end)
    -- Group drag surfaces follow move mode and their own per-group locks.
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
    if ns.UpdateUtilityIcons then
        ns.UpdateUtilityIcons(0)
    end
    if ns.SyncUtilityGroupMoveState then
        ns.SyncUtilityGroupMoveState()
    end
    if ns.RefreshConfigLockControls then
        ns.RefreshConfigLockControls()
    end
end

-- ============================================================
-- Drag handling (anchor bar only — OH follows MH automatically)
-- Uses manual cursor tracking for all drags (no StartMoving which
-- causes cursor lock on Classic/TBC). Left-button = drag bar.
-- Right-click is not handled here — SetMouseClickEnabled in
-- ApplyLockBars makes it pass through to the game world.
-- ============================================================
---@param frame Frame
---@param slot string
local function AttachDrag(frame, slot)
    ---@param self Frame
    local function StartDrag(self)
        if ns.AreBarsLocked() or self.isMoving then return end
        if type(GetCursorPosition) ~= "function" then return end
        local cursorX, cursorY = GetCursorPosition()
        cursorX, cursorY = ns.SafeNumber(cursorX), ns.SafeNumber(cursorY)
        if not cursorX or not cursorY then return end
        local scale = (self.GetEffectiveScale and self:GetEffectiveScale())
            or (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        if scale == 0 then scale = 1 end
        self.isMoving = true
        self.dragData = { cursorX = cursorX / scale, cursorY = cursorY / scale }
    end

    ---@param self Frame
    local function StopDrag(self)
        if not self.isMoving then return end
        self.isMoving = false
        self.dragData = nil
        SavePosition(slot, self)
    end

    -- OnUpdate: tracks cursor deltas and repositions frame during drag
    frame:HookScript("OnUpdate", function (self, elapsed)
        if self.isMoving and self.dragData then
            ---@type (fun(button?: string):boolean)?
            local isMouseDown = rawget(_G, "IsMouseButtonDown")
            if isMouseDown and not isMouseDown("LeftButton") then
                StopDrag(self)
                return
            end
            if type(GetCursorPosition) ~= "function" then return end
            local cursorX, cursorY = GetCursorPosition()
            cursorX, cursorY = ns.SafeNumber(cursorX), ns.SafeNumber(cursorY)
            if not cursorX or not cursorY then return end
            local scale = (self.GetEffectiveScale and self:GetEffectiveScale())
                or (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
            if scale == 0 then scale = 1 end
            cursorX = cursorX / scale
            cursorY = cursorY / scale

            local dx = cursorX - self.dragData.cursorX
            local dy = cursorY - self.dragData.cursorY

            local point, _, relativePoint, x, y = self:GetPoint()
            self:ClearAllPoints()
            self:SetPoint(point or "CENTER", UIParent, relativePoint or "CENTER", (x or 0) + dx, (y or 0) + dy)

            self.dragData.cursorX = cursorX
            self.dragData.cursorY = cursorY
        end
    end)

-- Left button: drag bar. Right button is NOT handled — SetMouseClickEnabled
-- in ApplyLockBars disables right-click so it passes through to the game
-- world for normal camera rotation.
frame:SetScript("OnMouseDown", function (self, button)
    if ns.AreBarsLocked() then return end
    if button == "LeftButton" then
        StartDrag(self)
    end
end)
frame:SetScript("OnMouseUp", function (self, button)
    if button == "LeftButton" then
        StopDrag(self)
    end
end)
frame:SetScript("OnHide", function (self)
    if self.isMoving then
        self.isMoving = false
        self.dragData = nil
    end
end)
end

-- ============================================================
-- Interactive Move Mode & Floating Reposition HUD
-- ============================================================
ns.isMoveModeActive = false

---@param frameType string
---@param name string?
---@param parent Frame?
---@param template string?
---@return SSTBackdropFrame
local function CreateBackdropFrame(frameType, name, parent, template)
    if BackdropTemplateMixin then
        if template and template ~= "" then
            return CreateFrame(frameType, name, parent, template .. ",BackdropTemplate")
        else
            return CreateFrame(frameType, name, parent, "BackdropTemplate")
        end
    end
    return CreateFrame(frameType, name, parent, template)
end

---@param frame SSTBackdropFrame
---@param backdropInfo table?
---@param backgroundColor number[]?
---@param borderColor number[]?
local function SetFrameBackdropSafe(frame, backdropInfo, backgroundColor, borderColor)
    if not frame or not backdropInfo or not frame.SetBackdrop then
        return
    end
    frame:SetBackdrop(backdropInfo)
    if backgroundColor and frame.SetBackdropColor then
        frame:SetBackdropColor(backgroundColor[1], backgroundColor[2], backgroundColor[3], backgroundColor[4])
    end
    if borderColor and frame.SetBackdropBorderColor then
        frame:SetBackdropBorderColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4])
    end
end

---@param bar Frame?
---@param labelText string?
---@return Frame?
local function EnsureDragOverlay(bar, labelText)
    if not bar then return nil end
    if bar._dragOverlay then
        if bar._dragOverlay.text then
            bar._dragOverlay.text:SetText(labelText)
        end
        return bar._dragOverlay
    end
    local overlay = CreateFrame("Frame", nil, bar)
    overlay:SetAllPoints(bar)
    overlay:EnableMouse(false)
    if overlay.SetFrameLevel and bar.GetFrameLevel then
        overlay:SetFrameLevel((ns.SafeNumber(bar:GetFrameLevel()) or 0) + 25)
    end
    local bg = overlay:CreateTexture(nil, "OVERLAY")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0.45, 0.85, 0.38)

    local border = overlay:CreateTexture(nil, "OVERLAY")
    border:SetColorTexture(0.25, 0.85, 1.0, 0.85)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:SetDrawLayer("OVERLAY", 1)

    local text = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    text:SetText(labelText)
    if text.SetTextColor then
        text:SetTextColor(1, 1, 1, 1)
    end
    overlay.text = text
    overlay:Hide()
    bar._dragOverlay = overlay
    return overlay
end

local moveHUD = nil
---@return Frame
local function EnsureMoveHUD()
    if moveHUD then return moveHUD end
    local f = CreateBackdropFrame("Frame", "SuperSwingTimerMoveHUD", UIParent)
    f:SetSize(340, 68)
    f:SetPoint("TOP", UIParent, "TOP", 0, -60)
    f:SetFrameStrata("DIALOG")
    if f.SetClampedToScreen then
        f:SetClampedToScreen(true)
    end
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    SetFrameBackdropSafe(f, {
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    }, { 0.08, 0.08, 0.1, 0.95 }, { 0.3, 0.6, 1.0, 0.9 })

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", f, "TOP", 0, -8)
    title:SetText("Super Swing Timer: Move Mode")
    if title.SetTextColor then
        title:SetTextColor(0.2, 0.8, 1, 1)
    end

    local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOP", title, "BOTTOM", 0, -2)
    sub:SetText("Left-click and drag bars to reposition.")
    if sub.SetTextColor then
        sub:SetTextColor(0.8, 0.8, 0.8, 0.9)
    end

    local lockBtn = CreateFrame("Button", nil, f)
    lockBtn:SetSize(140, 22)
    lockBtn:SetPoint("BOTTOM", f, "BOTTOM", 0, 8)
    local btnBg = lockBtn:CreateTexture(nil, "BACKGROUND")
    btnBg:SetAllPoints()
    btnBg:SetColorTexture(0.15, 0.45, 0.15, 0.9)
    local btnBorder = lockBtn:CreateTexture(nil, "OVERLAY")
    btnBorder:SetPoint("TOPLEFT", -1, 1)
    btnBorder:SetPoint("BOTTOMRIGHT", 1, -1)
    btnBorder:SetColorTexture(0.3, 0.85, 0.3, 0.9)
    btnBorder:SetDrawLayer("OVERLAY", -1)
    local btnText = lockBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btnText:SetPoint("CENTER")
    btnText:SetText("Lock Bars & Save")
    if btnText.SetTextColor then
        btnText:SetTextColor(1, 1, 1, 1)
    end
    lockBtn:SetScript("OnClick", function ()
        ns.StopMoveMode()
    end)

    f:SetScript("OnHide", function ()
        if ns.isMoveModeActive and ns.StopMoveMode then
            ns.StopMoveMode()
        end
    end)

    if UISpecialFrames then
        table.insert(UISpecialFrames, "SuperSwingTimerMoveHUD")
    end

    moveHUD = f
    ns.moveHUD = f
    return f
end

-- Groups move mode itself unlocked, restored to their prior locks on stop so
-- a deliberate per-group unlock (or lock) is never overwritten by moving.
local moveModePriorGroupLocks

--- End any move-mode group session: re-lock the groups move mode unlocked,
--  restore groups that were already unlocked before it started, and keep
--  groups the user toggled while inside move mode at their chosen value.
--  Every exit path (StopMoveMode, ApplyLockBars, ApplyVisibility, combat)
--  must go through here so locks never leak out of a cancelled move mode.
RestoreMoveModeGroupLocks = function()
    if not moveModePriorGroupLocks then return end
    if ns.SetMoveModeGroupLockChoice then
        ns.SetMoveModeGroupLockChoice(moveModePriorGroupLocks, ns.MoveModeGroupLockChoices and ns.MoveModeGroupLockChoices())
    else
        if ns.SetAllHudGroupsLocked then ns.SetAllHudGroupsLocked(true) end
        if ns.RestoreUnlockedHudGroups then ns.RestoreUnlockedHudGroups(moveModePriorGroupLocks) end
    end
    moveModePriorGroupLocks = nil
end

function ns.StartMoveMode()
    local db = SuperSwingTimerDB or {}
    SuperSwingTimerDB = db
    db.lockBars = false
    if not ns.isMoveModeActive then
        moveModePriorGroupLocks = (ns.SnapshotUnlockedHudGroups and ns.SnapshotUnlockedHudGroups()) or {}
    end
    if ns.SetAllHudGroupsLocked then ns.SetAllHudGroupsLocked(false) end
    ns.isMoveModeActive = true
    ns.barTestActive = true
    if ns.ShowBarPreview then
        ns.ShowBarPreview()
    end
    ns.ApplyLockBars()

    local mhLabel = (ns.playerClass == "HUNTER" and "Main Hand (Follows Ranged)" or "Main Hand (Drag)")
    local mh = EnsureDragOverlay(ns.mhBar, mhLabel)
    if mh then mh:Show() end
    local oh = EnsureDragOverlay(ns.ohBar, "Off Hand (Follows MH)")
    if oh then oh:Show() end
    local ranged = EnsureDragOverlay(ns.rangedBar, "Ranged (Drag)")
    if ranged then ranged:Show() end
    local enemy = EnsureDragOverlay(ns.enemyBar, "Enemy (Drag)")
    if enemy then enemy:Show() end
    if ns.SetCooldownHUDMoveOverlay then
        ns.SetCooldownHUDMoveOverlay(true)
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
    if ns.UpdateUtilityIcons then
        ns.UpdateUtilityIcons(0)
    end

    local hud = EnsureMoveHUD()
    if hud then hud:Show() end

    if ns.RefreshConfigLockControls then
        ns.RefreshConfigLockControls()
    end

    print("|cff00ccffSuper Swing Timer:|r Bars unlocked. Left-click and drag bars to reposition. Type |cff00ff00/sst lock|r or click [Lock Bars & Save] when finished.")
end

function ns.StopMoveMode()
    if not SuperSwingTimerDB then
        SuperSwingTimerDB = {}
    end
    SuperSwingTimerDB.lockBars = true
    RestoreMoveModeGroupLocks()
    ns.isMoveModeActive = false
    ns.barTestActive = false

    HideAllDragOverlays()

    if ns.moveHUD and ns.moveHUD.Hide then
        ns.moveHUD:Hide()
    end
    local panelFrame = ns.panel or rawget(_G, "SuperSwingTimerConfigPanel")
    if panelFrame and panelFrame.IsShown and panelFrame:IsShown() then
        if ns.ShowBarPreview then
            ns.ShowBarPreview()
        end
    else
        if ns.HideBarPreview then
            ns.HideBarPreview()
        end
    end
    ns.ApplyLockBars()

    if ns.RefreshConfigLockControls then
        ns.RefreshConfigLockControls()
    end

    print("|cff00ccffSuper Swing Timer:|r Bars locked in position.")
end

function ns.ToggleMoveMode()
    if ns.isMoveModeActive then
        ns.StopMoveMode()
    else
        ns.StartMoveMode()
    end
end

-- ============================================================
-- Combat show/hide
-- ============================================================
local function ShowBars()
    if ns.ApplyVisibility then
        ns.ApplyVisibility()
        return
    end

    local cfg = ns.classConfig
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local _, ohSpeed = UnitAttackSpeed("player")
    ohSpeed = ns.SafeNumber(ohSpeed)
    local hasOffHand = ohSpeed and ohSpeed > 0
    local showEnemy = db.showEnemy ~= false and ns.enemyBar
        and (ns.enemyTargetGUID ~= nil or (ns.timers.enemy and ns.timers.enemy.state == "swinging"))
    if showEnemy and ns.enemyBar then
        ns.enemyBar:SetAlpha(1)
    elseif ns.enemyBar then
        ns.enemyBar:SetAlpha(0)
    end
    if cfg and cfg.ranged and db.showRanged ~= false and ns.rangedBar then
        ns.rangedBar:SetAlpha(1)
    end
    if ns.hunterCastBar then
        ns.hunterCastBar:SetAlpha(ShouldShowHunterCastBar() and 1 or 0)
    end
    if cfg and cfg.melee and db.showMH ~= false and ns.mhBar then
        ns.mhBar:SetAlpha(1)
    end
    if cfg and cfg.dualWield and db.showOH ~= false and hasOffHand and ns.ohBar then
        ns.ohBar:SetAlpha(1)
    elseif ns.ohBar then
        ns.ohBar:SetAlpha(0)
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
end

---@param bar SSTStatusBar?
local function ResetBarDisplay(bar)
    if not bar then
        return
    end

    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar._lastMinMaxDuration = nil
    bar._lastRangedColorR = nil
    bar._lastRangedColorG = nil
    bar._lastRangedColorB = nil
    bar._lastRangedColorA = nil
    bar._lastChannelName = nil
    bar._lastChannelRemTenth = nil
    bar._renderedLabelText = nil
    bar._lastRemTenth = nil
    bar._lastRangedLabel = nil
    bar._lastCastSpellId = nil
    bar._lastSparkPos = nil
    bar._lastSparkAnchor = nil
    RestoreBarDefaultLabel(bar)
    if bar.castOverlay then
        bar.castOverlay:SetWidth(0)
    end
    if bar.castThresholdMarker then
        bar.castThresholdMarker:Hide()
    end
    UpdateSparkPosition(bar, 0)
    -- Idempotence guard: the idle render path calls this every frame.
    -- UpdateMeleeBar/UpdateRangedBar skip the call while this is true.
    bar._sstResetDone = true
end
ns.ResetBarDisplay = ResetBarDisplay

local function HideBars()
    if ns.enemyBar then
        ns.enemyBar:SetAlpha(0)
        ResetBarDisplay(ns.enemyBar)
    end
    if ns.rangedBar then
        ns.rangedBar:SetAlpha(0)
        ResetBarDisplay(ns.rangedBar)
    end
    if ns.hunterCastBar then
        ns.hunterCastBar:SetAlpha(0)
        ResetBarDisplay(ns.hunterCastBar)
    end
    if ns.hunterRangeHelperBar then
        ns.hunterRangeHelperBar:SetAlpha(0)
        ns.hunterRangeHelperBar:SetValue(0)
        if ns.InvalidateHunterRangeHelperCache then
            ns.InvalidateHunterRangeHelperCache()
        end
    end
    if ns.mhBar then
        ns.mhBar:SetAlpha(0)
        ResetBarDisplay(ns.mhBar)
    end
    if ns.ohBar then
        ns.ohBar:SetAlpha(0)
        ResetBarDisplay(ns.ohBar)
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
end

ns.ShowBars = ShowBars
ns.HideBars = HideBars

-- ============================================================
-- OnUpdate tick for ranged bar
-- ============================================================
---@param elapsed number
local function UpdateRangedBar(elapsed)
    local t = ns.timers and ns.timers.ranged
    local f = ns.rangedBar
    if not f or not t then return end

    if ns.channeling and UnitChannelInfo then
        local rawChannelName, _, _, rawStartMs, rawEndMs = ns.Scrub(UnitChannelInfo("player"))
        ---@type string?
        local channelName = rawChannelName --[[@as string?]]
        ---@type number?
        local startTimeMs = rawStartMs --[[@as number?]]
        ---@type number?
        local endTimeMs = rawEndMs --[[@as number?]]
        if not channelName and ns.channelingSpellId and ns.GetSpellInfo then
            channelName = ns.GetSpellInfo(ns.channelingSpellId)
        end
        channelName = channelName or "Channel"
        if startTimeMs and endTimeMs and endTimeMs > startTimeMs then
            f._sstResetDone = false
            local channelNow = ns.GetAlignedTime()
            local channelDuration = (endTimeMs - startTimeMs) / 1000
            local elapsedChannel = channelNow - (startTimeMs / 1000)
            if elapsedChannel < 0 then elapsedChannel = 0 end
            if elapsedChannel > channelDuration then elapsedChannel = channelDuration end
            local remainingChannel = channelDuration - elapsedChannel
            if remainingChannel < 0 then remainingChannel = 0 end

            if f.castOverlay then f.castOverlay:SetWidth(0) end
            if f.castThresholdMarker then
                f.castThresholdMarker:Hide()
            end
            if f._lastMinMaxDuration ~= channelDuration then
                f._lastMinMaxDuration = channelDuration
                f:SetMinMaxValues(0, channelDuration)
            end
            f:SetValue(elapsedChannel)
            local remTenth = math.floor(remainingChannel * 10 + 0.5)
            if f._lastChannelRemTenth ~= remTenth or f._lastChannelName ~= channelName then
                f._lastChannelRemTenth = remTenth
                f._lastChannelName = channelName
                SetBarLabelText(f, string.format("%s %.1f", channelName, remainingChannel), true)
            end
            UpdateSparkPosition(f, channelDuration > 0 and (elapsedChannel / channelDuration) or 0)
            return
        end
    end

    if not t or t.state ~= "swinging" then
        if not f._sstResetDone then ResetBarDisplay(f) end
        return
    end
    f._sstResetDone = false

    local now = ns.GetAlignedTime()
    if not t.duration or t.duration <= 0 then return end

    -- Haste rescaling: throttled sync + event fallback
    ns.SyncRangedTimerSpeed(now)
    local rangedWindowLead = GetRangedCastWindow()
    -- The painted zone is the fixed client window; the safety judgement
    -- widens it by latency (a cast started now lands latency later).
    local safeStop = IsRangedCastWindowSafe(t, rangedWindowLead + (ns.cachedLatency or 0))
    UpdateCastZoneVisual(rangedWindowLead, safeStop)

    -- Movement clipping in cast window
    local cooldownEnd = t.lastSwing + t.duration - rangedWindowLead
    local elapsed_time = now - t.lastSwing
    -- Grace buffer prevents the timer from resetting before the hunter cast window
    -- has a chance to display, or before CLEU auto shot damage arrives over the network.
    local resetGraceBuffer = math.max(ns.cachedLatency or 0, 0.1) + 0.25
    if elapsed_time >= t.duration + resetGraceBuffer and not ShouldKeepHunterRangedTimerActive(now) then
        ns.ResetTimer("ranged")
        ResetBarDisplay(f)
        return
    end
    -- Keep the ranged bar's own fill color; cast overlay handles safe/unsafe tint
    local c = ns.rangedBarBaseColor
    local cr = c and c.r or 0
    local cg = c and c.g or 0
    local cb = c and c.b or 0
    local ca = c and c.a or 1
    if f._lastRangedColorR ~= cr or f._lastRangedColorG ~= cg or f._lastRangedColorB ~= cb or f._lastRangedColorA ~= ca then
        f._lastRangedColorR = cr
        f._lastRangedColorG = cg
        f._lastRangedColorB = cb
        f._lastRangedColorA = ca
        f:SetStatusBarColor(cr, cg, cb, ca)
    end
    if now >= cooldownEnd and ns.isMoving then
        local castBoundaryElapsed = math.max(t.duration - rangedWindowLead, 0)
        if elapsed_time > castBoundaryElapsed then
            elapsed_time = castBoundaryElapsed
        end
    end

    if elapsed_time < 0 then elapsed_time = 0 end
    if elapsed_time > t.duration then elapsed_time = t.duration end
    local remaining = t.duration - elapsed_time
    if remaining < 0 then remaining = 0 end
    local rangedLabel = GetHunterRangedBarLabel()
    local remTenth = math.floor(remaining * 10 + 0.5)
    if f._lastRemTenth ~= remTenth or f._lastRangedLabel ~= rangedLabel then
        f._lastRemTenth = remTenth
        f._lastRangedLabel = rangedLabel
        local countdownLabel = rangedLabel ~= "" and string.format("%s %.1f", rangedLabel, remaining)
            or string.format("%.1f", remaining)
        SetBarLabelText(f, countdownLabel, true)
    end

    if f._lastMinMaxDuration ~= t.duration then
        f._lastMinMaxDuration = t.duration
        f:SetMinMaxValues(0, t.duration)
    end
    f:SetValue(elapsed_time)
    UpdateSparkPosition(f, t.duration > 0 and (elapsed_time / t.duration) or 0)
end

-- ============================================================
-- OnUpdate tick for melee bars
-- ============================================================
---@param slot string
---@param frame SSTStatusBar
local function UpdateMeleeBar(slot, frame)
    local t = ns.timers[slot]
    if not frame then return end
    if not t or t.state ~= "swinging" then
        if not frame._sstResetDone then ResetBarDisplay(frame) end
        return
    end
    frame._sstResetDone = false

    local now = ns.GetAlignedTime()
    if ns.pauseSwingTime and (slot == "mh" or slot == "oh") then
        now = ns.pauseSwingTime
    end
    if not t.duration or t.duration <= 0 then return end

    -- Haste rescaling: throttled sync + event fallback
    local skipUntil = ns.druidFormChangeTime and (ns.druidFormChangeTime + 0.05)
    if not skipUntil or now > skipUntil then
        ns.SyncMeleeTimerSpeed(slot, now)
    end

    local elapsed_time = now - t.lastSwing
    if elapsed_time < 0 then elapsed_time = 0 end
    if elapsed_time > t.duration then elapsed_time = t.duration end
    local remaining = t.duration - elapsed_time
    if remaining < 0 then remaining = 0 end

    local remTenth = math.floor(remaining * 10 + 0.5)
    if frame._lastRemTenth ~= remTenth or frame._lastSpeedSource ~= t.speedSource then
        frame._lastRemTenth = remTenth
        frame._lastSpeedSource = t.speedSource
        if slot == "enemy" and t.speedSource == "fallback" then
            -- A guessed speed is not a real countdown: name the target and dim
            -- the bar instead of pretending the number means something
            -- (SwedgeTimer enemy_swing parity).
            local enemyName = ns.enemyTargetName
            if not ns.CanAccessValue(enemyName) or ns.IsSecretValue(enemyName) then
                SetBarLabelText(frame, enemyName, true)
            elseif type(enemyName) == "string" and enemyName ~= "" then
                SetBarLabelText(frame, enemyName, true)
            else
                SetBarLabelText(frame, "Enemy", true)
            end
            frame:SetAlpha(0.5)
        else
            if slot == "enemy" then frame:SetAlpha(1) end
            SetBarLabelText(frame, string.format("%.1f", remaining), true)
        end
    end

    if frame._lastMinMaxDuration ~= t.duration then
        frame._lastMinMaxDuration = t.duration
        frame:SetMinMaxValues(0, t.duration)
    end
    -- Display smoothing latch (SwedgeTimer bars parity): within one swing
    -- the displayed progress never moves backwards on a clock re-anchor /
    -- rescale, and catches up at most 4x the physical rate. A new swing
    -- (lastSwing changed) or a large legitimate jump resyncs instantly.
    local dispElapsed = elapsed_time
    if ns.isForever == true and frame._dispSwingKey ~= t.lastSwing then
        frame._dispSwingKey = t.lastSwing
        frame._dispElapsed = elapsed_time
        frame._dispAt = now
    elseif ns.isForever == true then
        local dt = now - (frame._dispAt or now)
        if dt < 0 then dt = 0 end
        local prev = frame._dispElapsed or elapsed_time
        local advanced = math.min(elapsed_time, prev + dt * 4)
        if advanced < prev then advanced = prev end
        if elapsed_time - advanced > t.duration * 0.05 then advanced = elapsed_time end
        frame._dispElapsed = advanced
        frame._dispAt = now
        dispElapsed = advanced
    end
    frame:SetValue(dispElapsed)
    UpdateSparkPosition(frame, t.duration > 0 and (dispElapsed / t.duration) or 0)

    -- GCD expiry markers (SwedgeTimer bars 1a/1b parity): half-height
    -- ticks at the swing-relative point where the current GCD ends.
    -- Hidden unless a GCD is running and its expiry falls inside this
    -- swing; positions track the live bar width.
    local gcdDb = SuperSwingTimerDB or ns.DB_DEFAULTS
    if gcdDb and gcdDb.showGCDMarkers ~= false and ns.gcdActive
        and type(ns.gcdDuration) == "number" and ns.gcdDuration > 0
        and type(ns.lastGcdTime) == "number" and t.duration > 0 then
        if not frame._gcdMarkA then
            frame._gcdMarkA = frame:CreateTexture(nil, "OVERLAY", nil, 6)
            frame._gcdMarkA:SetColorTexture(1.0, 0.85, 0.25, 0.9)
            frame._gcdMarkB = frame:CreateTexture(nil, "OVERLAY", nil, 6)
            frame._gcdMarkB:SetColorTexture(1.0, 0.85, 0.25, 0.9)
        end
        local gcdExpiryFrac = ((ns.lastGcdTime + ns.gcdDuration) - t.lastSwing) / t.duration
        local barW = ns.SafeNumber(frame:GetWidth())
        local barH = ns.SafeNumber(frame:GetHeight())
        if barW ~= nil and barH ~= nil and gcdExpiryFrac > 0 and gcdExpiryFrac < 1 then
            local xOff = -barW / 2 + gcdExpiryFrac * barW
            local markH = barH / 2
            if frame._gcdLastX ~= xOff or frame._gcdLastH ~= markH then
                frame._gcdLastX = xOff
                frame._gcdLastH = markH
                frame._gcdMarkA:ClearAllPoints()
                frame._gcdMarkA:SetPoint("TOPLEFT", frame, "TOPLEFT", xOff, 0)
                frame._gcdMarkA:SetSize(1, markH)
                frame._gcdMarkB:ClearAllPoints()
                frame._gcdMarkB:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", xOff, 0)
                frame._gcdMarkB:SetSize(1, markH)
            end
            frame._gcdMarkA:Show()
            frame._gcdMarkB:Show()
        else
            frame._gcdMarkA:Hide()
            frame._gcdMarkB:Hide()
        end
    elseif frame._gcdMarkA then
        frame._gcdMarkA:Hide()
        frame._gcdMarkB:Hide()
    end
end

-- ============================================================
-- Runtime apply functions (called from the config panel and at init)
-- ============================================================

--- Apply the current global scale to every visual element in the addon.
--  Reads ns.GetGlobalScale(), then re-sizes all bars (via ApplyBarSize),
--  refreshes all 6 class helper overlays (Rogue energy tick, Warrior
--  Shield Block, etc.), re-anchors the GCD ticker, and refreshes the
--  ranged cast-zone visual. Every helper that reads a saved pixel size
--  from DB will have that size multiplied by scale internally.
--  @param ... (none) — scale factor is read from SuperSwingTimerDB.globalScale
--  @return (nil) — operates entirely through side effects on frame objects
--  @usage Called when the scale slider fires OnValueChanged, or once
--         during OnAddonLoaded after InitBars() creates the initial frames.
--  @see ns.GetGlobalScale, ns.Scale, ns.ApplyBarSize
function ns.ApplyGlobalScale()
    local baseWidth = (ns.GetBarWidth and ns.GetBarWidth()) or 240
    local baseHeight = (ns.GetBarHeight and ns.GetBarHeight()) or 15
    if ns.ApplyBarSize then
        ns.ApplyBarSize(baseWidth, baseHeight)
    end

    -- Refresh class-specific helpers and their sizes
    if ns.InvalidateHunterRangeHelperCache then ns.InvalidateHunterRangeHelperCache() end
    if ns.UpdateHunterRapidFire then ns.UpdateHunterRapidFire(0, true) end
    if ns.UpdateHunterRangeHelperVisual then ns.UpdateHunterRangeHelperVisual() end
    if ns.UpdateHunterBuffIcons then ns.UpdateHunterBuffIcons(0) end
    if ns.UpdateWarriorShieldBlockBar then ns.UpdateWarriorShieldBlockBar(0, true) end
    if ns.UpdatePlayerPowerBar then ns.UpdatePlayerPowerBar() end
    if ns.UpdateWarriorBuffIcons then ns.UpdateWarriorBuffIcons(0) end
    if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end
    if ns.UpdateRogueComboPointVisual then ns.UpdateRogueComboPointVisual() end
    if ns.UpdateRogueSliceAndDiceVisual then ns.UpdateRogueSliceAndDiceVisual() end
    if ns.UpdateRogueBuffIcons then ns.UpdateRogueBuffIcons(0) end
    if ns.UpdatePaladinSealZone then ns.UpdatePaladinSealZone() end
    if ns.UpdatePaladinJudgementBar then ns.UpdatePaladinJudgementBar(true) end
    if ns.UpdatePaladinSealVengeanceBar then ns.UpdatePaladinSealVengeanceBar(true) end
    if ns.UpdatePaladinBuffIcons then ns.UpdatePaladinBuffIcons(0) end
    if ns.UpdateShamanBuffIcons then ns.UpdateShamanBuffIcons(0) end
    if ns.UpdateLightningShieldVisual then ns.UpdateLightningShieldVisual() end
    if ns.UpdateShamanFlameShockBar then ns.UpdateShamanFlameShockBar() end
    if ns.UpdateDruidEnergyTickVisual then ns.UpdateDruidEnergyTickVisual() end
    if ns.UpdateDruidBuffIcons then ns.UpdateDruidBuffIcons(0) end
    if ns.UpdateRogueBuffIcons then ns.UpdateRogueBuffIcons(0) end

    -- Re-anchor GCD ticker to the BOTTOM of the resource/power bar (lowest bar).
    -- Falls back to OH then MH when no resource bar exists.
    if ns.gcdTickerBar then
        local anchorBar = ns.playerPowerBar or ns.ohBar or ns.mhBar
        if anchorBar then
            ns.gcdTickerBar:ClearAllPoints()
            ns.gcdTickerBar:SetPoint("BOTTOMLEFT", anchorBar, "BOTTOMLEFT", 0, -ns.Scale(6))
            ns.gcdTickerBar:SetPoint("BOTTOMRIGHT", anchorBar, "BOTTOMRIGHT", 0, -ns.Scale(6))
        end
    end

    -- Refresh cast zone visual
    ns.UpdateCastZoneVisual()
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
end

--- Apply width and height to all main swing bars, scaled by globalScale.
--  Computes scaledWidth = ns.Scale(width) and scaledHeight =
--  ns.Scale(height), then calls SetSize on mhBar, ohBar, rangedBar,
--  and enemyBar. Also resizes the bar spark texture to match and
--  updates derived bar positions (GCD ticker, cast zone).
--  @param width (number) Base bar width in pixels at 1.0x scale
--  @param height (number) Base bar height in pixels at 1.0x scale
--  @return (nil) Side-effect: re-sizes all swing bar frames
--  @see ns.ApplyGlobalScale
--  @see ns.Scale
--- Apply bar width and height to all frames, scaling by
--  the current global scale multiplier via ns.Scale().
--  Re-anchors OH, hunter MH, rogue SnD, and warrior rage
--  bars that depend on the main bar dimensions.
--  @param width (number) Base bar width before scale
--  @param height (number) Base bar height before scale
--  @return (nil)
--  @see ns.Scale, ns.GetGlobalScale
---@param width number
---@param height number
function ns.ApplyBarSize(width, height)
    local scaledWidth = ns.Scale(width)
    local scaledHeight = ns.Scale(height)

    ns.BAR_WIDTH = scaledWidth
    ns.BAR_HEIGHT = scaledHeight
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if db then
        db.barWidth = width
        db.barHeight = height
    end

    local function resizeBar(bar)
        if not bar then return end
        local barHeight = scaledHeight
        if bar == ns.hunterCastBar then
            barHeight = ns.Scale(ns.HUNTER_CAST_BAR_HEIGHT or 15)
        elseif bar == ns.ohBar then
            barHeight = GetOffHandBarHeight(scaledHeight)
        elseif bar == ns.rogueSliceAndDiceBar then
            barHeight = GetRogueSliceAndDiceBarHeight(scaledHeight)
        elseif bar == ns.playerPowerBar then
            barHeight = ns.Scale(ns.POWER_BAR_HEIGHT or 14)
        end
        bar:SetSize(scaledWidth, barHeight)
        bar.barWidth = scaledWidth
        if bar.sparkTexture then
            bar.sparkTexture:SetWidth(ns.Scale(ns.GetSparkWidth()))
            bar.sparkTexture:SetHeight(ClampSparkHeightForBar(bar, ns.Scale(ns.GetSparkHeight())))
            UpdateSparkPosition(bar)
        end
    end
    resizeBar(ns.enemyBar)
    resizeBar(ns.mhBar)
    resizeBar(ns.ohBar)
    resizeBar(ns.rangedBar)
    resizeBar(ns.hunterCastBar)
    resizeBar(ns.rogueSliceAndDiceBar)
    resizeBar(ns.playerPowerBar)
    -- OH anchors to MH via two-point, so width follows automatically.
    -- Re-anchor to ensure the gap is correct after height change.
    if ns.ohBar and ns.mhBar then
        ns.ohBar:ClearAllPoints()
        ns.ohBar:SetPoint("TOPLEFT", ns.mhBar, "BOTTOMLEFT", 0, -2)
        ns.ohBar:SetPoint("TOPRIGHT", ns.mhBar, "BOTTOMRIGHT", 0, -2)
    end
    if ns.playerClass == "HUNTER" then
        UpdateHunterMeleeBarAnchor(nil, true)
    end
    if ns.rogueSliceAndDiceBar and ns.mhBar then
        ns.rogueSliceAndDiceBar:ClearAllPoints()
        ns.rogueSliceAndDiceBar:SetPoint("BOTTOMLEFT", ns.mhBar, "TOPLEFT", 0, 2)
        ns.rogueSliceAndDiceBar:SetPoint("BOTTOMRIGHT", ns.mhBar, "TOPRIGHT", 0, 2)
    end
    if ns.UpdatePowerBarAnchor then
        ns.UpdatePowerBarAnchor()
    end
    ns.UpdateCastZoneVisual()
    if ns.UpdateRogueSinisterAssistVisual then
        ns.UpdateRogueSinisterAssistVisual()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
    if ns.UpdatePaladinSealZone then
        ns.UpdatePaladinSealZone()
    end
    if ns.UpdateWarriorShieldBlockBar then
        ns.UpdateWarriorShieldBlockBar(0, true)
    end
    if ns.UpdateHunterRapidFire then
        ns.UpdateHunterRapidFire(0, true)
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
end

---@param borderSize number?
function ns.ApplyBarBorderSize(borderSize)
    borderSize = math.floor(tonumber(borderSize) or ns.DB_DEFAULTS.barBorderSize or 1)
    if borderSize < 0 then
        borderSize = 0
    end

    SuperSwingTimerDB = SuperSwingTimerDB or {}
    SuperSwingTimerDB.barBorderSize = borderSize
    local scaledBorder = ns.Scale(borderSize)

    ForEachAllBar(function(bar)
        ---@type table<string, Texture>?
        local borderTextures = bar and bar.borderTextures or nil
        if borderTextures then
            local showBorder = borderSize > 0
            for _, texture in pairs(borderTextures) do
                if texture then
                    if showBorder then
                        texture:Show()
                    else
                        texture:Hide()
                    end
                end
            end
            if showBorder then
                borderTextures.top:SetHeight(scaledBorder)
                borderTextures.bottom:SetHeight(scaledBorder)
                borderTextures.left:SetWidth(scaledBorder)
                borderTextures.right:SetWidth(scaledBorder)
            end
        end
    end)
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.UpdateCooldownHUDAnchor then
        ns.UpdateCooldownHUDAnchor(true)
    end
end

---@param texturePath (string|number)?
---@param layer string?
function ns.ApplyBarTexture(texturePath, layer)
    if not texturePath or texturePath == "" then
        texturePath = ns.DB_DEFAULTS.barTexture
    end
    if not layer or layer == "" then
        layer = ns.GetBarTextureLayer()
    end

    SuperSwingTimerDB = SuperSwingTimerDB or {}
    SuperSwingTimerDB.barTexture = texturePath
    SuperSwingTimerDB.barTextureLayer = layer
    local function applyTextureToBar(bar)
        if bar then
            bar:SetStatusBarTexture(texturePath)
            bar.statusBarTexture = bar.statusBarTexture or bar:GetStatusBarTexture()
            if bar.statusBarTexture then
                bar.statusBarTexture:SetDrawLayer(layer)
            end
        end
    end
    applyTextureToBar(ns.enemyBar)
    applyTextureToBar(ns.mhBar)
    applyTextureToBar(ns.ohBar)
    applyTextureToBar(ns.rogueEnergyTickBar)
    applyTextureToBar(ns.rogueEnergyTotalBar)
    applyTextureToBar(ns.rogueSliceAndDiceBar)
    applyTextureToBar(ns.playerPowerBar)
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateHunterRapidFire then
        ns.UpdateHunterRapidFire(0, true)
    end
    if ns.UpdateWarriorShieldBlockBar then
        ns.UpdateWarriorShieldBlockBar(0, true)
    end
end

---@param texturePath (string|number)?
---@param layer string?
function ns.ApplyRangedBarTexture(texturePath, layer)
    if not texturePath or texturePath == "" then
        texturePath = ns.DB_DEFAULTS.rangedBarTexture or ns.DB_DEFAULTS.barTexture
    end
    if not layer or layer == "" then
        layer = ns.GetBarTextureLayer()
    end

    SuperSwingTimerDB = SuperSwingTimerDB or {}
    SuperSwingTimerDB.rangedBarTexture = texturePath
    local function applyRangedTextureToBar(bar)
        if bar then
            bar:SetStatusBarTexture(texturePath)
            bar.statusBarTexture = bar.statusBarTexture or bar:GetStatusBarTexture()
            if bar.statusBarTexture then
                bar.statusBarTexture:SetDrawLayer(layer)
            end
        end
    end
    applyRangedTextureToBar(ns.rangedBar)
    applyRangedTextureToBar(ns.hunterCastBar)
    applyRangedTextureToBar(ns.hunterRangeHelperBar)
    ns.UpdateCastZoneVisual()
    if ns.UpdateHunterRapidFire then
        ns.UpdateHunterRapidFire(0, true)
    end
end

---@param layer string?
function ns.ApplyBarTextureLayer(layer)
    local defaults = ns.DB_DEFAULTS or {}
    if not layer or layer == "" then
        layer = defaults.barTextureLayer
    end
    layer = layer or defaults.barTextureLayer or "ARTWORK"
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    SuperSwingTimerDB.barTextureLayer = layer
    ForEachAllBar(function(bar)
        if bar.statusBarTexture then
            bar.statusBarTexture:SetDrawLayer(layer)
        end
    end)
    if ns.ApplySparkTextureLayer then
        ns.ApplySparkTextureLayer(SuperSwingTimerDB.sparkTextureLayer or defaults.sparkTextureLayer)
    end
    if ns.ApplyWeaveSparkTextureLayer then
        ns.ApplyWeaveSparkTextureLayer(SuperSwingTimerDB.weaveSparkTextureLayer or defaults.weaveSparkTextureLayer)
    end
    if ns.ApplyWeaveMarkerLayer then
        ns.ApplyWeaveMarkerLayer(SuperSwingTimerDB.weaveTriangleTextureLayer or defaults.weaveTriangleTextureLayer)
    end
    if ns.rangedBar and ns.rangedBar.castOverlay and ns.SetTextureLayerAboveBar then
        ns.SetTextureLayerAboveBar(
            ns.rangedBar.castOverlay, SuperSwingTimerDB.weaveMarkerLayer or defaults.weaveMarkerLayer, layer
        )
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
end

---@param color SSTColor?
function ns.ApplyBarBackgroundColor(color)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    color = color or ns.GetBarBackgroundColor() or ns.DB_DEFAULTS.barBackgroundColor
    local r = tonumber(color and color.r)
    local g = tonumber(color and color.g)
    local b = tonumber(color and color.b)
    local alpha = tonumber(color and color.a)
    if r == nil then r = 0 end
    if g == nil then g = 0 end
    if b == nil then b = 0 end
    if alpha == nil then
        alpha = ns.GetBarBackgroundAlpha() or ns.DB_DEFAULTS.barBackgroundAlpha or 1
    elseif alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end

    SuperSwingTimerDB.barBackgroundColor = { r = r, g = g, b = b, a = alpha }
    SuperSwingTimerDB.barBackgroundAlpha = alpha
    ForEachAllBar(function(bar)
        if bar.backgroundTexture then
            bar.backgroundTexture:SetColorTexture(r, g, b, 1)
            bar.backgroundTexture:SetAlpha(alpha)
        end
    end)
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
end

---@param alpha number?
function ns.ApplyBarBackgroundAlpha(alpha)
    alpha = tonumber(alpha) or ns.DB_DEFAULTS.barBackgroundAlpha
    if alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end
    local color = ns.GetBarBackgroundColor and ns.GetBarBackgroundColor() or ns.DB_DEFAULTS.barBackgroundColor
    color = color or { r = 0, g = 0, b = 0, a = 1 }
    color = { r = color.r or 0, g = color.g or 0, b = color.b or 0, a = alpha }
    ns.ApplyBarBackgroundColor(color)
end

---@param color SSTColor?
function ns.ApplyBarBorderColor(color)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    color = color or ns.GetBarBorderColor() or ns.DB_DEFAULTS.barBorderColor
    local r = tonumber(color and color.r)
    local g = tonumber(color and color.g)
    local b = tonumber(color and color.b)
    local alpha = tonumber(color and color.a)
    if r == nil then r = 0 end
    if g == nil then g = 0 end
    if b == nil then b = 0 end
    if alpha == nil then
        alpha = 1
    elseif alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end

    SuperSwingTimerDB.barBorderColor = { r = r, g = g, b = b, a = alpha }
    ForEachAllBar(function(bar)
        ---@type table<string, Texture>?
        local borderTextures = bar and bar.borderTextures or nil
        if borderTextures then
            for _, texture in pairs(borderTextures) do
                if texture then
                    texture:SetColorTexture(r, g, b, alpha)
                end
            end
        end
    end)
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
end

---@param texturePath (string|number)?
---@param width number?
---@param height number?
---@param layer string?
---@param alpha number?
---@param color SSTColor?
function ns.ApplySparkSettings(texturePath, width, height, layer, alpha, color)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not texturePath or texturePath == "" then
        texturePath = ns.DB_DEFAULTS.sparkTexture
    end
    if not layer or layer == "" then
        layer = ns.GetSparkTextureLayer()
    end
    width = width or ns.DB_DEFAULTS.sparkWidth
    height = height or ns.DB_DEFAULTS.sparkHeight
    local currentColor = ns.GetSparkColor() or ns.DB_DEFAULTS.sparkColor
    color = color or currentColor
    local r, g, b = tonumber(color and color.r) or (currentColor and currentColor.r) or 1,
        tonumber(color and color.g) or (currentColor and currentColor.g) or 1,
        tonumber(color and color.b) or (currentColor and currentColor.b) or 1

    alpha = tonumber(alpha)
    if alpha == nil then
        alpha = tonumber(color and color.a)
    end
    if alpha == nil then
        alpha = (currentColor and currentColor.a) or ns.DB_DEFAULTS.sparkColor.a or 1
    elseif alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end

    SuperSwingTimerDB.sparkTexture = texturePath
    SuperSwingTimerDB.sparkTextureLayer = layer
    SuperSwingTimerDB.sparkWidth = width
    SuperSwingTimerDB.sparkHeight = height
    SuperSwingTimerDB.sparkAlpha = alpha
    -- Spark tint stays independent from MH/OH/ranged class colors and queued-attack fill tints.
    SuperSwingTimerDB.sparkColor = { r = r, g = g, b = b, a = alpha }

    local function applySparkToBar(bar)
        if bar and bar.sparkTexture then
            bar.sparkTexture:SetTexture(texturePath)
            if ns.SetTextureLayerAboveBar then
                ns.SetTextureLayerAboveBar(bar.sparkTexture, layer, ns.GetBarTextureLayer())
            else
                bar.sparkTexture:SetDrawLayer(layer)
            end
            bar.sparkTexture:SetBlendMode(GetSparkBlendMode())
            -- Scale at application only; the DB writes above stay unscaled
            -- (same convention as ApplyBarSize's resize path).
            bar.sparkTexture:SetWidth(ns.Scale(width))
            local targetHeight = ClampSparkHeightForBar(bar, ns.Scale(height))
            bar.sparkTexture:SetHeight(targetHeight)
            bar.sparkTexture:SetVertexColor(r, g, b, alpha)
        end
    end
    applySparkToBar(ns.enemyBar)
    applySparkToBar(ns.mhBar)
    applySparkToBar(ns.ohBar)
    applySparkToBar(ns.rangedBar)
    applySparkToBar(ns.hunterCastBar)
end

-- ============================================================
-- Swing landing flash: pool per bar slot, triggered from CLEU handler
-- ============================================================
ns.swingFlash = {}
local SWING_FLASH_BASE_DURATION = 0.15

---@param slot string
---@return Frame?
local function GetSwingFlashBar(slot)
    if slot == "mh" then return ns.mhBar end
    if slot == "oh" then return ns.ohBar end
    if slot == "ranged" then return ns.rangedBar end
    if slot == "enemy" then return ns.enemyBar end
    return nil
end

-- Dedicated full-bar ADD overlay (v0.4.0). The old implementation tinted
-- the 2px spark texture, which sits at the far edge at landing and was
-- effectively invisible. The overlay covers the whole bar and fades out.
---@param bar Frame?
---@return Texture?
local function GetSwingFlashTexture(bar)
    if not bar then return nil end
    if bar.swingFlashTexture then return bar.swingFlashTexture end
    local tex = bar:CreateTexture(nil, "OVERLAY", nil, 7)
    tex:SetAllPoints(bar)
    tex:SetBlendMode("ADD")
    tex:SetColorTexture(1, 1, 1, 0)
    tex:Hide()
    bar.swingFlashTexture = tex
    return tex
end

---@param slot string
---@return { remaining: number, duration: number }
local function EnsureSwingFlashSlot(slot)
    if not ns.swingFlash[slot] then
        ns.swingFlash[slot] = { remaining = 0.0, duration = SWING_FLASH_BASE_DURATION }
    end
    return ns.swingFlash[slot]
end

---@return number
local function GetSwingFlashDuration()
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local value = db and ns.SafeNumber and ns.SafeNumber(db.swingFlashDuration) or nil
    if value == nil or value <= 0 then return SWING_FLASH_BASE_DURATION end
    if value < 0.03 then return 0.03 end
    if value > 1.0 then return 1.0 end
    return value
end

---@param slot string
local function TriggerSwingLandingFlash(slot)
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and db.showSwingFlash == false then return end
    local state = EnsureSwingFlashSlot(slot)
    state.duration = GetSwingFlashDuration()
    state.remaining = state.duration + 0.0
end
ns.TriggerSwingLandingFlash = TriggerSwingLandingFlash

---@param elapsed number?
local function UpdateSwingFlash(elapsed)
    for slot, state in pairs(ns.swingFlash) do
        if state.remaining > 0 then
            state.remaining = state.remaining - (elapsed or 0)
            if state.remaining <= 0 then
                state.remaining = 0.0
                local tex = GetSwingFlashTexture(GetSwingFlashBar(slot))
                if tex then tex:Hide() end
            end
        end
    end
end

-- Bar entry fade (0.25s): bars ease in on a hidden -> visible transition
-- instead of popping. Runs after the per-bar alpha writes each frame and
-- only multiplies alpha while a fade is running; idle bars are untouched.
local barEntryFadeState = {}
local BAR_ENTRY_FADE_SECONDS = 0.25

--- Pure entry-fade alpha fraction: 0 at fade start, 1 when done.
---@param remaining number?
---@param total number?
---@return number
function ns.BarEntryFadeFraction(remaining, total)
    local rem = ns.SafeNumber(remaining)
    local tot = ns.SafeNumber(total)
    if rem == nil or tot == nil or tot <= 0 then return 1 end
    local frac = 1 - (rem / tot)
    if frac < 0 then return 0 end
    if frac > 1 then return 1 end
    return frac
end

local BAR_ENTRY_FADE_SLOTS = { "mh", "oh", "ranged", "enemy" }

---@param slot string
---@return Frame?
local function GetBarForFadeSlot(slot)
    if slot == "mh" then return ns.mhBar
    elseif slot == "oh" then return ns.ohBar
    elseif slot == "ranged" then return ns.rangedBar
    elseif slot == "enemy" then return ns.enemyBar
    end
    return nil
end

---@param elapsed number?
local function UpdateBarEntryFades(elapsed)
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if db and db.showBarEntryFade == false then return end
    for i = 1, #BAR_ENTRY_FADE_SLOTS do
        local slot = BAR_ENTRY_FADE_SLOTS[i]
        local bar = GetBarForFadeSlot(slot)
        if bar then
            local state = barEntryFadeState[slot]
            if not state then
                state = { wasVisible = false, active = false, remaining = 0, targetAlpha = 1 }
                barEntryFadeState[slot] = state
            end
            local alpha = (ns.SafeNumber(bar:GetAlpha()) or 0)
            local shown = bar:IsShown() == true
            if state.active then
                if not shown or alpha <= 0 then
                    state.active = false
                    state.remaining = 0
                    state.wasVisible = false
                else
                    state.remaining = math.max(state.remaining - (elapsed or 0), 0)
                    if state.remaining <= 0 then
                        bar:SetAlpha(state.targetAlpha)
                        state.active = false
                    else
                        local frac = ns.BarEntryFadeFraction(state.remaining, BAR_ENTRY_FADE_SECONDS)
                        bar:SetAlpha(math.max(state.targetAlpha * frac, 0.01))
                    end
                end
            else
                local visible = shown and alpha > 0.01
                if visible and not state.wasVisible then
                    state.active = true
                    state.targetAlpha = alpha
                    state.remaining = BAR_ENTRY_FADE_SECONDS
                    state.wasVisible = true
                    local frac = ns.BarEntryFadeFraction(state.remaining, BAR_ENTRY_FADE_SECONDS)
                    bar:SetAlpha(math.max(state.targetAlpha * frac, 0.01))
                else
                    state.wasVisible = visible
                end
            end
        end
    end
end
ns._UpdateBarEntryFades = UpdateBarEntryFades

local function RenderSwingFlash()
    for slot, state in pairs(ns.swingFlash) do
        local tex = GetSwingFlashTexture(GetSwingFlashBar(slot))
        if tex then
            if state.remaining > 0 and state.duration and state.duration > 0 then
                local frac = math.max(state.remaining / state.duration, 0)
                tex:SetColorTexture(1, 1, 1, 0.55 * frac)
                tex:Show()
            else
                tex:Hide()
            end
        end
    end
end

-- GCD ticker bar: thin bar above MH showing 1.5s GCD remaining
---@return Frame
local function CreateGcdTickerBar()
    if ns.gcdTickerBar then return ns.gcdTickerBar end
    local f = CreateFrame("StatusBar", "SuperSwingTimerGcdTicker", UIParent)
    f:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local color = db and db.colors and db.colors.gcdTickerColor or { r = 0.30, g = 0.70, b = 1.00, a = 0.85 }
    f:SetStatusBarColor(color.r, color.g, color.b, color.a)
    f:SetSize(ns.Scale(ns.BAR_WIDTH or 240), ns.Scale(3))
    f:SetMinMaxValues(0, 1)
    f:SetValue(0)
    f:SetAlpha(0)
    f:SetFrameStrata("BACKGROUND")
    f:SetFrameLevel(0)
    -- Sit BELOW the resource/power bar chain (bottom of the entire stack).
    -- GCD ticker is the lowest bar on screen. Falls back to OH then MH.
    local anchorBar = ns.playerPowerBar or ns.ohBar or ns.mhBar
    if anchorBar then
        f:ClearAllPoints()
        f:SetPoint("BOTTOMLEFT", anchorBar, "BOTTOMLEFT", 0, -ns.Scale(6))
        f:SetPoint("BOTTOMRIGHT", anchorBar, "BOTTOMRIGHT", 0, -ns.Scale(6))
    end
    f:Hide()
    ns.gcdTickerBar = f
    return f
end

---@param elapsed number?
local function UpdateGcdTicker(elapsed)
    -- Expire the GCD-active flag before any visibility early-return below.
    -- ns.HasActiveTimers keys the update loop on ns.gcdActive, so if the flag is
    -- only cleared when the ticker is actually rendering, the OnUpdate script
    -- stays attached for the rest of the session for Hunters (no ticker bar at
    -- all) and for anyone who disables the ticker or uses minimal mode.
    local now = ns.GetAlignedTime()
    local gcdStart = ns.lastGcdTime
    if ns.gcdActive and gcdStart and (now - gcdStart) >= (ns.gcdDuration or 1.5) then
        ns.gcdActive = false
        -- Edge-only: guarded on gcdActive being true and cleared before the
        -- call, so this fires once per GCD rather than on every frame.
        if ns.RefreshUpdateLoop then
            ns.RefreshUpdateLoop()
        end
    end

    local f = ns.gcdTickerBar
    if not f then return end
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    if not db or db.showGcdTicker == false or ns.playerClass == "HUNTER" or (ns.IsMinimalMode and ns.IsMinimalMode()) then
        if f._gcdShown ~= false then
            f._gcdShown = false
            f:SetAlpha(0)
            f:Hide()
        end
        if f._gcdCooldown then
            f._gcdCooldown:Hide()
            f._gcdObjFedFor = nil
        end
        return
    end
    if not gcdStart or not ns.gcdActive or (now - gcdStart) >= (ns.gcdDuration or 1.5) then
        if f._gcdShown ~= false then
            f._gcdShown = false
            f:SetAlpha(0)
            f:Hide()
        end
        if f._gcdCooldown then
            f._gcdCooldown:Hide()
            f._gcdObjFedFor = nil
        end
        return
    end
    -- WoW Forever secret path: an opaque DurationObject drives a native
    -- Cooldown widget anchored exactly like the ticker bar. Set once per
    -- GCD (the object updates client-side); the numeric StatusBar hides
    -- while the object path is live.
    if ns.gcdDurationObject ~= nil then
        if not f._gcdCooldown then
            local cd = CreateFrame("Cooldown", nil, UIParent)
            cd:SetHideCountdownNumbers(true)
            local anchorBar = ns.playerPowerBar or ns.ohBar or ns.mhBar
            if anchorBar then
                cd:ClearAllPoints()
                cd:SetHeight(ns.Scale(3))
                cd:SetPoint("BOTTOMLEFT", anchorBar, "BOTTOMLEFT", 0, -ns.Scale(6))
                cd:SetPoint("BOTTOMRIGHT", anchorBar, "BOTTOMRIGHT", 0, -ns.Scale(6))
            else
                cd:SetSize(ns.Scale(ns.BAR_WIDTH or 240), ns.Scale(3))
            end
            cd:Hide()
            f._gcdCooldown = cd
        end
        local cd = f._gcdCooldown
        if cd and cd.SetCooldownFromDurationObject and f._gcdObjFedFor ~= gcdStart then
            local ok = pcall(cd.SetCooldownFromDurationObject, cd, ns.gcdDurationObject, true)
            if ok then
                f._gcdObjFedFor = gcdStart
                if cd.SetDrawEdge then pcall(cd.SetDrawEdge, cd, false) end
                if cd.SetDrawSwipe then pcall(cd.SetDrawSwipe, cd, true) end
                if cd.SetDrawBling then pcall(cd.SetDrawBling, cd, false) end
            end
        end
        if cd and f._gcdObjFedFor == gcdStart then
            cd:Show()
            if f._gcdShown ~= true then
                f._gcdShown = true
                f:SetAlpha(1)
                f:Show()
            end
            return
        end
    elseif f._gcdCooldown then
        f._gcdCooldown:Hide()
        f._gcdObjFedFor = nil
    end

    local elapsedGcd = now - gcdStart
    local fraction = 1 - math.min(elapsedGcd / (ns.gcdDuration or 1.5), 1)
    f:SetValue(fraction)
    if f._gcdShown ~= true then
        f._gcdShown = true
        f:SetAlpha(1)
        f:Show()
    end
end

---@param color SSTColor?
function ns.ApplySparkColor(color)
    color = color or ns.GetSparkColor() or ns.DB_DEFAULTS.sparkColor
    local currentTexture = ns.GetSparkTexture()
    local currentWidth = ns.GetSparkWidth()
    local currentHeight = ns.GetSparkHeight()
    local currentLayer = ns.GetSparkTextureLayer()
    local alpha = tonumber(color and color.a) or (ns.GetSparkAlpha() or 1)
    ns.ApplySparkSettings(currentTexture, currentWidth, currentHeight, currentLayer, alpha, color)
end

---@param blendMode string?
function ns.ApplyIndicatorBlendMode(blendMode)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    blendMode = blendMode or ns.GetIndicatorBlendMode()
    if blendMode ~= "ADD" and blendMode ~= "BLEND" then
        blendMode = ns.DB_DEFAULTS.indicatorBlendMode
    end

    SuperSwingTimerDB.indicatorBlendMode = blendMode

    local function applySparkBlend(bar)
        if bar and bar.sparkTexture then
            bar.sparkTexture:SetBlendMode(GetSparkBlendMode())
        end
    end
    applySparkBlend(ns.enemyBar)
    applySparkBlend(ns.mhBar)
    applySparkBlend(ns.ohBar)
    applySparkBlend(ns.rangedBar)
    applySparkBlend(ns.hunterCastBar)

    for _, texture in ipairs({ ns.weaveSpark, ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
        if texture then
            texture:SetBlendMode(blendMode)
        end
    end
end

---@param layer string?
function ns.ApplySparkTextureLayer(layer)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not layer or layer == "" then
        layer = ns.DB_DEFAULTS.sparkTextureLayer
    end
    SuperSwingTimerDB.sparkTextureLayer = layer
    local function applySparkLayer(bar)
        if bar and bar.sparkTexture then
            if ns.SetTextureLayerAboveBar then
                ns.SetTextureLayerAboveBar(bar.sparkTexture, layer, ns.GetBarTextureLayer())
            else
                bar.sparkTexture:SetDrawLayer(layer)
            end
        end
    end
    applySparkLayer(ns.enemyBar)
    applySparkLayer(ns.mhBar)
    applySparkLayer(ns.ohBar)
    applySparkLayer(ns.rangedBar)
    applySparkLayer(ns.hunterCastBar)
    if ns.ApplyRogueCueLayer then
        ns.ApplyRogueCueLayer()
    end
    -- Direct layer refresh for Paladin seal zone (independent of weave marker system)
    local function refreshPaladinSealLayer(texture)
        if texture and texture.SetDrawLayer then
            texture:SetDrawLayer("OVERLAY", 0)
        end
    end
    refreshPaladinSealLayer(ns.sealTwistBreakpoint)
    refreshPaladinSealLayer(ns.sealTwistResealBreakpoint)
    refreshPaladinSealLayer(ns.paladinJudgementMarker)
end

function ns.ApplyRogueCueLayer()
    if not ns.rogueSinisterAssistZone or not ns.rogueSinisterAssistZone.SetDrawLayer then
        return
    end

    local sparkLayer = ns.GetSparkTextureLayer and ns.GetSparkTextureLayer() or "OVERLAY"
    ns.rogueSinisterAssistZone:SetDrawLayer(sparkLayer, 0)
end

---@param layer string?
function ns.ApplyWeaveMarkerLayer(layer)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not layer or layer == "" then
        layer = ns.DB_DEFAULTS.weaveMarkerLayer
    end
    ---@cast layer SSTDrawLayer
    SuperSwingTimerDB.weaveMarkerLayer = layer
    for _, texture in ipairs({ ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
        if texture and texture.SetDrawLayer then
            if ns.SetTextureLayerAboveBar then
                ns.SetTextureLayerAboveBar(texture, layer, ns.GetBarTextureLayer())
            else
                texture:SetDrawLayer(layer)
            end
        end
    end
    -- Also apply layer to the canonical weave marker if present
    if ns.weaveMarker and ns.weaveMarker.SetDrawLayer then
        if ns.SetTextureLayerAboveBar then
            ns.SetTextureLayerAboveBar(ns.weaveMarker, layer, ns.GetBarTextureLayer())
        else
            ns.weaveMarker:SetDrawLayer(layer)
        end
    end
    if ns.rangedBar and ns.rangedBar.castThresholdMarker and ns.rangedBar.castThresholdMarker.SetDrawLayer then
        if ns.SetTextureLayerAboveBar then
            ns.SetTextureLayerAboveBar(ns.rangedBar.castThresholdMarker, layer, ns.GetBarTextureLayer())
        else
            ns.rangedBar.castThresholdMarker:SetDrawLayer(layer)
        end
    end
    if ns.rangedBar and ns.rangedBar.castOverlay and ns.rangedBar.castOverlay.SetDrawLayer then
        if ns.SetTextureLayerAboveBar then
            ns.SetTextureLayerAboveBar(ns.rangedBar.castOverlay, layer, ns.GetBarTextureLayer())
        else
            ns.rangedBar.castOverlay:SetDrawLayer(layer)
        end
    end
end

---@param texturePath (string|number)?
---@param width number?
---@param height number?
---@param layer string?
---@param alpha number?
function ns.ApplyWeaveSparkSettings(texturePath, width, height, layer, alpha)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not texturePath or texturePath == "" then
        texturePath = ns.DB_DEFAULTS.weaveSparkTexture
    end
    if not layer or layer == "" then
        layer = ns.GetWeaveSparkLayer()
    end
    ---@cast layer SSTDrawLayer
    width = tonumber(width) or ns.DB_DEFAULTS.weaveSparkWidth
    height = tonumber(height) or ns.DB_DEFAULTS.weaveSparkHeight
    alpha = tonumber(alpha)
    if alpha == nil then
        alpha = ns.GetWeaveSparkAlpha()
    elseif alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end

    SuperSwingTimerDB.weaveSparkTexture = texturePath
    SuperSwingTimerDB.weaveSparkTextureLayer = layer
    SuperSwingTimerDB.weaveSparkWidth = width
    SuperSwingTimerDB.weaveSparkHeight = height
    SuperSwingTimerDB.weaveSparkAlpha = alpha

    for _, texture in ipairs({ ns.weaveSpark }) do
        if texture then
            texture:SetTexture(texturePath)
            texture:SetDrawLayer(layer, 5) -- high sublayer so spark renders above bar fill
            texture:SetBlendMode(ns.GetIndicatorBlendMode())
            texture:SetWidth(width)
            local targetHeight = math.max(1, math.min(height, (ns.mhBar and ns.mhBar:GetHeight()) or height))
            texture:SetHeight(targetHeight)
            texture:SetAlpha(alpha)
        end
    end
end

---@param layer string?
function ns.ApplyWeaveSparkTextureLayer(layer)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not layer or layer == "" then
        layer = ns.DB_DEFAULTS.weaveSparkTextureLayer
    end
    ---@cast layer SSTDrawLayer
    SuperSwingTimerDB.weaveSparkTextureLayer = layer
    if ns.weaveSpark then
        ns.weaveSpark:SetDrawLayer(layer, 5) -- high sublayer so spark renders above bar fill
    end
end

---@param alpha number?
function ns.ApplyWeaveSparkAlpha(alpha)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    alpha = tonumber(alpha) or ns.DB_DEFAULTS.weaveSparkAlpha
    if alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end
    SuperSwingTimerDB.weaveSparkAlpha = alpha
    if ns.weaveSpark then
        ns.weaveSpark:SetAlpha(alpha)
    end
end

---@param topTexture (string|number)?
---@param bottomTexture (string|number)?
---@param size number?
---@param gap number?
---@param layer string?
---@param alpha number?
function ns.ApplyWeaveTriangleSettings(topTexture, bottomTexture, size, gap, layer, alpha)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    if not topTexture or topTexture == "" then
        topTexture = ns.DB_DEFAULTS.weaveTriangleTopTexture
    end
    if not bottomTexture or bottomTexture == "" then
        bottomTexture = ns.DB_DEFAULTS.weaveTriangleBottomTexture
    end
    if not layer or layer == "" then
        layer = ns.GetWeaveTriangleLayer()
    end
    ---@cast layer SSTDrawLayer
    size = tonumber(size) or ns.DB_DEFAULTS.weaveTriangleSize
    gap = tonumber(gap) or ns.DB_DEFAULTS.weaveTriangleGap
    alpha = tonumber(alpha)
    if alpha == nil then
        alpha = ns.GetWeaveTriangleAlpha()
    elseif alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end

    SuperSwingTimerDB.weaveTriangleTopTexture = topTexture
    SuperSwingTimerDB.weaveTriangleBottomTexture = bottomTexture
    SuperSwingTimerDB.weaveTriangleTextureLayer = layer
    SuperSwingTimerDB.weaveTriangleSize = size
    SuperSwingTimerDB.weaveTriangleGap = gap
    SuperSwingTimerDB.weaveTriangleAlpha = alpha

    for _, texture in ipairs({ ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
        if texture then
            texture:SetDrawLayer(layer)
            texture:SetBlendMode(ns.GetIndicatorBlendMode())
            texture:SetWidth(size)
            texture:SetHeight(size)
            texture:SetAlpha(alpha)
        end
    end
    if ns.ApplyWeaveMarkerLayer then
        ns.ApplyWeaveMarkerLayer(layer)
    end
    if ns.weaveTriangleTop then
        ns.weaveTriangleTop:SetTexture(topTexture)
    end
    if ns.weaveTriangleBottom then
        ns.weaveTriangleBottom:SetTexture(bottomTexture)
    end
end

---@param alpha number?
function ns.ApplySparkAlpha(alpha)
    alpha = tonumber(alpha) or ns.DB_DEFAULTS.sparkAlpha
    if alpha < 0 then
        alpha = 0
    elseif alpha > 1 then
        alpha = 1
    end
    local color = ns.GetSparkColor() or ns.DB_DEFAULTS.sparkColor
    ns.ApplySparkColor({ r = color.r or 1, g = color.g or 1, b = color.b or 1, a = alpha })
end

---@param enabled boolean?
function ns.ApplyMinimalMode(enabled)
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    -- nil means "apply the stored setting". Coercing nil straight to false let
    -- the Blizzard-settings checkbox switch minimal mode back off, because that
    -- setter stored the new value and then called this with no argument.
    if enabled == nil then
        enabled = ns.IsMinimalMode()
    end
    enabled = enabled == true
    SuperSwingTimerDB.minimalMode = enabled
    for _, texture in ipairs({ ns.weaveSpark, ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
        if texture then
            texture:SetShown(not enabled)
        end
    end
    if ns.UpdateRogueSinisterAssistVisual then
        ns.UpdateRogueSinisterAssistVisual()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.UpdatePaladinSealZone then
        ns.UpdatePaladinSealZone()
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
end

--- Show or hide all swing bars and class-specific helpers based on
--  SavedVariables, class config, and combat state. Called whenever a
--  visibility toggle changes, combat state flips, or the player zones
--  in. Bars in combat are shown/hidden by the OnUpdate hook; this
--  function sets the visibility policy (Show/Hide) that OnUpdate
--  enforces each frame.
--  @return (nil) Side-effect: calls Show()/Hide() on bar frames
--  @see ns.OnUpdate
function ns.ApplyVisibility()
    if not ns.isMoveModeActive or (SuperSwingTimerDB and SuperSwingTimerDB.lockBars == true) then
        if ns.isMoveModeActive and (SuperSwingTimerDB and SuperSwingTimerDB.lockBars == true) then
            ns.isMoveModeActive = false
            RestoreMoveModeGroupLocks()
        end
        HideAllDragOverlays()
    end

    local cfg = ns.classConfig or {}
    local db = SuperSwingTimerDB or ns.DB_DEFAULTS
    local hasOffHand = false
    if cfg.dualWield then
        local _, ohSpeed = UnitAttackSpeed("player")
        ohSpeed = ns.SafeNumber(ohSpeed)
        hasOffHand = ohSpeed and ohSpeed > 0
    end
    local inCombat = (ns.playerInCombat == true) or (InCombatLockdown and InCombatLockdown() or false)
    local previewActive = ns.barTestActive == true
    local meleeMHActive = ns.timers and ns.timers.mh and ns.timers.mh.state == "swinging"
    local meleeOHActive = ns.timers and ns.timers.oh and ns.timers.oh.state == "swinging"
    local rangedActive = ns.timers and ns.timers.ranged and ns.timers.ranged.state == "swinging"
    local isHunter = ns.playerClass == "HUNTER"
    local hunterCastVisible = isHunter and ShouldShowHunterCastBar() or false
    local hunterMeleeActive = isHunter and IsHunterMeleeActive() or false
    -- Clear stale Raptor Strike queue if MH isn't actively swinging — prevents
    -- the MH bar from popping up during ranged-only auto shot transitions when
    -- effectiveRangedActive briefly dips.
    if isHunter and not hunterMeleeActive and ns.hunterQueuedMeleeSpell ~= nil then
        ns.hunterQueuedMeleeSpell = nil
    end
    local hunterMeleeVisible = isHunter and IsHunterMeleeBarVisible() or false
    local hunterAutoRepeatActive = isHunter and ns.IsHunterAutoRepeatActive
        and ns.IsHunterAutoRepeatActive() or false
    local hunterAutoRepeatVisual = hunterAutoRepeatActive and not hunterMeleeActive
    local showEnemy = db.showEnemy ~= false and (previewActive or (inCombat and ns.enemyTargetGUID ~= nil))
    local showMH = cfg.melee and db.showMH ~= false and (previewActive or inCombat)
    local showOH = cfg.dualWield and db.showOH ~= false and hasOffHand and (previewActive or inCombat)
    local showRanged = cfg.ranged and db.showRanged ~= false and (previewActive or inCombat)
    local effectiveRangedActive = rangedActive
    if ns.playerClass == "HUNTER" then
        -- CRITICAL: Prevent MH bar flicker during ranged-only transitions.
        -- When the ranged timer resets and immediately restarts (auto shot cycle),
        -- rangedActive briefly becomes false. Without a holdover, the condition
        -- (hunterMeleeVisible and not (rangedActive or hunterCastVisible)) would
        -- briefly become true and show the MH bar when it should stay hidden.
        -- Use a 0.1s holdover to smooth this transition.
        local now = ns.GetAlignedTime()
        if ns.rangedTimerHoldEnd == nil or now > ns.rangedTimerHoldEnd then
            ns.rangedTimerHoldEnd = nil
        end
        if rangedActive then
            ns.rangedTimerHoldEnd = now + 0.1
        end
        effectiveRangedActive = rangedActive or (ns.rangedTimerHoldEnd ~= nil)
        showMH = cfg.melee and db.showMH ~= false
            and (previewActive or (hunterMeleeVisible and not (effectiveRangedActive or hunterCastVisible)))
        showRanged = cfg.ranged and db.showRanged ~= false and (previewActive or effectiveRangedActive
                or hunterCastVisible or hunterAutoRepeatVisual)
    end

    if ns.playerClass == "HUNTER" then
        UpdateHunterMeleeBarAnchor(hunterCastVisible)
    end

    if ns.enemyBar then
        ns.enemyBar:SetAlpha(showEnemy and 1 or 0)
        if not showEnemy then
            ResetBarDisplay(ns.enemyBar)
        end
    end

    if ns.mhBar then
        ns.mhBar:SetAlpha(showMH and 1 or 0)
        if not previewActive and not meleeMHActive then
            ResetBarDisplay(ns.mhBar)
        end
    end
    if ns.ohBar then
        ns.ohBar:SetAlpha(showOH and 1 or 0)
        if not previewActive and not meleeOHActive then
            ResetBarDisplay(ns.ohBar)
        end
    end
    if ns.rangedBar then
        ns.rangedBar:SetAlpha(showRanged and 1 or 0)
        -- For Hunters, use the holdover-aware effective ranged state so the bar
        -- display does not flicker during auto-shot cycle transitions.
        if not previewActive and not effectiveRangedActive and not ns.channeling and not hunterAutoRepeatVisual then
            ResetBarDisplay(ns.rangedBar)
        end
    end
    if ns.hunterCastBar then
        ns.hunterCastBar:SetAlpha((showRanged and hunterCastVisible) and 1 or 0)
        if not hunterCastVisible then
            ResetBarDisplay(ns.hunterCastBar)
        end
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.weaveSpark or ns.weaveSparkOH or ns.weaveTriangleTop or ns.weaveTriangleBottom or ns.weaveMarker then
        local showWeave = db.showWeaveAssist ~= false and ns.playerClass == "SHAMAN" and not ns.IsMinimalMode()
        for _, texture in ipairs({ ns.weaveSpark, ns.weaveSparkOH, ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
            if texture then
                texture:SetBlendMode(ns.GetIndicatorBlendMode())
                texture:SetShown(showWeave)
            end
        end
    end
    if ns.UpdateRogueSinisterAssistVisual then
        ns.UpdateRogueSinisterAssistVisual()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
    if ns.UpdatePaladinSealZone then
        ns.UpdatePaladinSealZone()
    end
    if ns.UpdateLightningShieldVisual then
        ns.UpdateLightningShieldVisual()
    end
    if ns.UpdateShamanFlameShockBar then
        ns.UpdateShamanFlameShockBar(true)
    end
    if ns.UpdateWarriorDeepWoundsBar then
        ns.UpdateWarriorDeepWoundsBar(true)
    end
    if ns.UpdateDruidMangleBar then
        ns.UpdateDruidMangleBar(true)
    end
    if ns.UpdateDruidRipBar then
        ns.UpdateDruidRipBar(true)
    end
    if ns.UpdateDruidRakeBar then
        ns.UpdateDruidRakeBar(true)
    end
    if ns.UpdateRogueRuptureBar then
        ns.UpdateRogueRuptureBar(true)
    end
    if ns.UpdateHunterSerpentStingBar then
        ns.UpdateHunterSerpentStingBar(true)
    end
    if ns.UpdatePaladinJudgementBar then
        ns.UpdatePaladinJudgementBar(true)
    end
    if ns.UpdatePaladinSealVengeanceBar then
        ns.UpdatePaladinSealVengeanceBar(true)
    end
    if ns.UpdateWarriorSunderArmorBar then
        ns.UpdateWarriorSunderArmorBar(true)
    end
    if ns.UpdateRogueExposeArmorBar then
        ns.UpdateRogueExposeArmorBar(true)
    end
    if ns.UpdateHunterWingClipBar then
        ns.UpdateHunterWingClipBar(true)
    end
    if ns.UpdateHunterConcussionShotBar then
        ns.UpdateHunterConcussionShotBar(true)
    end
    if ns.UpdateHunterImmolationTrapBar then
        ns.UpdateHunterImmolationTrapBar(true)
    end
    if ns.UpdateHunterExplosiveTrapBar then
        ns.UpdateHunterExplosiveTrapBar(true)
    end
    if ns.UpdateHunterFreezingTrapBar then
        ns.UpdateHunterFreezingTrapBar(true)
    end
    if ns.UpdateHunterFrostTrapBar then
        ns.UpdateHunterFrostTrapBar(true)
    end
    if ns.UpdatePlayerPowerBar then
        ns.UpdatePlayerPowerBar()
    end
    if ns.UpdateForeverAuraIcons then
        ns.UpdateForeverAuraIcons(0)
    end
    if ns.UpdateCooldownHUD then
        ns.UpdateCooldownHUD(true)
    end
    ns.ApplyLockBars()
end

function ns.ApplyBarColors()
    ---@type table<string, SSTColor>?
    local colors = SuperSwingTimerDB and SuperSwingTimerDB.colors
    if not colors then return end

    ---@type SSTColor?
    local enemyColor = ns.GetBarColor and ns.GetBarColor("enemy") or colors.enemy
    if ns.enemyBar and enemyColor then
        ---@type SSTColor
        local c = enemyColor
        ns.enemyBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        ns.enemyBarBaseColor = { r = c.r, g = c.g, b = c.b, a = c.a or 1 }
    end
    ---@type SSTColor?
    local mhColor = ns.GetBarColor and ns.GetBarColor("mh") or colors.mh
    if ns.mhBar and mhColor then
        ---@type SSTColor
        local c = mhColor
        ns.mhBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        ns.mhBarBaseColor = { r = c.r, g = c.g, b = c.b, a = c.a or 1 }
    end
    ---@type SSTColor?
    local ohColor = ns.GetBarColor and ns.GetBarColor("oh") or colors.oh
    if ns.ohBar and ohColor then
        ---@type SSTColor
        local c = ohColor
        ns.ohBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        ns.ohBarBaseColor = { r = c.r, g = c.g, b = c.b, a = c.a or 1 }
    end
    ---@type SSTColor?
    local rangedColor = ns.GetBarColor and ns.GetBarColor("ranged") or colors.ranged
    if rangedColor then
        ---@type SSTColor
        local c = rangedColor
        ns.rangedBarBaseColor = { r = c.r, g = c.g, b = c.b, a = c.a or 1 }
        if ns.rangedBar then
            ns.rangedBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
    end
    ---@type SSTColor?
    local hunterCastBarColor = ns.GetBarColor and ns.GetBarColor("hunterCastBar") or colors.hunterCastBar
    if ns.hunterCastBar and hunterCastBarColor then
        ---@type SSTColor
        local c = hunterCastBarColor
        if c.r and c.g and c.b then
            ns.hunterCastBar:SetStatusBarColor(c.r, c.g, c.b, c.a or 1)
        end
    end
    ns.UpdateCastZoneVisual()
    -- Paladin seal twist line: attached to MH bar when seal is active
    local sealLine = ns.sealTwistBreakpoint or ns.sealTwistZone
    if sealLine and type(sealLine.SetColorTexture) == "function" and colors.sealTwist then
        sealLine:SetColorTexture(
            colors.sealTwist.r or 1, colors.sealTwist.g or 0, colors.sealTwist.b or 0, colors.sealTwist.a or 1
        )
    end
    -- NOTE: The reseal marker keeps its opaque-black creation color from
    -- OnBarsCreated instead of inheriting the sealTwist (red) zone color,
    -- so it stays visually distinct as a thin sharp line.

    if ns.UpdateWarriorQueueTint then
        ns.UpdateWarriorQueueTint()
    end
    if ns.UpdatePlayerPowerBar then
        ns.UpdatePlayerPowerBar()
    end
    if ns.UpdateWarriorShieldBlockBar then
        ns.UpdateWarriorShieldBlockBar(0, true)
    end
    if ns.UpdateDruidQueueTint then
        ns.UpdateDruidQueueTint()
    end
    if ns.UpdateHunterQueueTint then
        ns.UpdateHunterQueueTint()
    end
    if ns.UpdateHunterRangeHelperColor then
        ns.UpdateHunterRangeHelperColor()
    end
    if ns.UpdateHunterRangeHelperVisual then
        ns.UpdateHunterRangeHelperVisual()
    end
    if ns.UpdateRogueSinisterAssistColor then
        ns.UpdateRogueSinisterAssistColor()
    end
    if ns.UpdateRogueSinisterAssistVisual then
        ns.UpdateRogueSinisterAssistVisual()
    end
    if ns.UpdateRogueEnergyTickColor then
        ns.UpdateRogueEnergyTickColor()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
    if ns.UpdateRogueComboPointColor then
        ns.UpdateRogueComboPointColor()
    end
    if ns.UpdateRogueComboPointVisual then
        ns.UpdateRogueComboPointVisual()
    end
    if ns.UpdateRogueSliceAndDiceColor then
        ns.UpdateRogueSliceAndDiceColor()
    end
    if ns.UpdateRogueSliceAndDiceVisual then
        ns.UpdateRogueSliceAndDiceVisual()
    end
    if ns.ApplySparkColor then
        ns.ApplySparkColor()
    end
    if ns.UpdatePaladinSealVisual then
        ns.UpdatePaladinSealVisual()
    end
    -- Also refresh the paladin seal twist zone position (matches Rogue pattern)
    if ns.UpdatePaladinSealZone then
        ns.UpdatePaladinSealZone()
    end
    if ns.UpdateDruidEnergyTickColor then
        ns.UpdateDruidEnergyTickColor()
    end
    if ns.UpdateHunterRapidFire then
        ns.UpdateHunterRapidFire(0, true)
    end
    if ns.UpdateLightningShieldVisual then
        ns.UpdateLightningShieldVisual()
    end
    if ns.RefreshBarLabelStyles then
        ns.RefreshBarLabelStyles()
    end
end

-- ============================================================
-- Phase 1: Druid rage dim live refresh (throttled every ~200ms)
-- NOTE: ApplyBarColors also applies rage dim on config change;
-- this per-frame path handles dynamic rage changes in combat.
-- ============================================================
-- ============================================================
-- Core OnUpdate render hook (registered as the first hook).
-- This replaces the old inline OnUpdate body. Frame-render
-- logic that was previously hardcoded here is now the first
-- entry in ns.OnUpdateHooks, and class-specific logic is
-- added via ns.RegisterOnUpdateHook() in ClassMods.lua.
-- ============================================================

-- Per-hook failure isolation: a hook that throws is reported once, and
-- quarantined for the session after repeated throws so one broken hook cannot
-- flood the error handler every frame or starve the hooks after it.
local HOOK_QUARANTINE_THROWS = 25
local hookFailures = {}

---@param hook fun(elapsed: number?)
---@param elapsed number?
---@param onTimed boolean?
---@param hookIndex number
local function RunHookGuarded(hook, elapsed, onTimed, hookIndex)
    local record = hookFailures[hook]
    if record and record.quarantined then
        -- Quarantined hooks never run, so there is nothing to time; tell the
        -- profiler instead of silently dropping the sample.
        if onTimed and ns.Diag and ns.Diag.RecordHookSkipped then
            local names = ns.OnUpdateHookNames
            ns.Diag.RecordHookSkipped(hookIndex, names and names[hook] or nil)
        end
        return
    end
    local ok, err
    if onTimed and debugprofilestart and debugprofilestop then
        -- debugprofile* is ONE global timer slot: if the hook (or foreign
        -- addon code it calls) touches it mid-run, our stop measures a
        -- foreign interval. Cross-check against the precise clock around
        -- the same window and record corrupted samples as skipped instead
        -- of timing garbage. Tolerance is generous (2ms + 50%) so legit
        -- samples never trip it; only a foreign start/stop diverges that far.
        local preciseStart = GetTimePreciseSec and GetTimePreciseSec() or nil
        debugprofilestart()
        ok, err = pcall(hook, elapsed)
        local ms = debugprofilestop()
        local preciseMs = nil
        if preciseStart ~= nil and GetTimePreciseSec then
            local preciseEnd = GetTimePreciseSec()
            if type(preciseEnd) == "number" then
                preciseMs = (preciseEnd - preciseStart) * 1000
            end
        end
        local corrupted = type(ms) ~= "number"
            or (preciseMs ~= nil and math.abs(ms - preciseMs) > math.max(2, preciseMs * 0.5))
        if corrupted then
            if ns.Diag and ns.Diag.RecordHookSkipped then
                local names = ns.OnUpdateHookNames
                ns.Diag.RecordHookSkipped(hookIndex, names and names[hook] or nil)
            end
        elseif ns.Diag and ns.Diag.RecordHookTime then
            local names = ns.OnUpdateHookNames
            ns.Diag.RecordHookTime(hookIndex, ms, names and names[hook] or nil)
        end
    else
        ok, err = pcall(hook, elapsed)
    end
    if ok then
        -- A success clears the failure streak, so intermittent throws
        -- spaced by healthy frames never accumulate toward quarantine.
        if record then
            record.count = 0
        end
        return
    end
    record = record or { count = 0 }
    hookFailures[hook] = record
    record.count = record.count + 1
    record.lastError = err
    ---@type string?
    local hookName = ns.OnUpdateHookNames and ns.OnUpdateHookNames[hook] or nil
    if ns.Diag and ns.Diag.RecordHookFailure then
        pcall(ns.Diag.RecordHookFailure, hookName, err)
    elseif ns.Diag and ns.Diag.Record then
        pcall(ns.Diag.Record, tostring(err), nil, "hook")
    end
    if record.count == 1 then
        local message = (ns.Diag and ns.Diag.Print) or print
        message(string.format("|cffff4444Super Swing Timer:|r update hook%s failed: %s",
            hookName and (" [" .. hookName .. "]") or "", tostring(err)))
    elseif record.count >= HOOK_QUARANTINE_THROWS then
        record.quarantined = true
        local message = (ns.Diag and ns.Diag.Print) or print
        message("|cffff4444Super Swing Timer:|r update hook" .. (hookName and (" [" .. hookName .. "]") or "")
            .. " quarantined after repeated failures. Type |cffffffff/sst diag errors|r for details.")
    end
end

--- Main OnUpdate dispatcher — iterates all registered hooks.
--  Hooks are stored in ns.OnUpdateHooks in registration order.
--  The core bar-render hook is registered first during UI init;
--  class-specific hooks are added by ClassMods.lua Setup*()
--  functions via ns.RegisterOnUpdateHook().
--  Each hook runs isolated (see RunHookGuarded): a throwing hook is reported
--  once and quarantined after repeated failures, never breaking the rest.
--  @param elapsed (number) Time since last frame in seconds
--  @return (nil)
--  @see ns.RegisterOnUpdateHook
--  @see ns.OnUpdateHooks
---@param elapsed number
function ns.OnUpdate(elapsed)
    -- The player-aura snapshot is NOT invalidated per frame: it has its own
    -- short TTL (ClassMods PLAYER_AURA_SNAPSHOT_TTL) so one scan is shared by
    -- every icon row and across frames inside the window; UNIT_AURA(player)
    -- invalidates it eagerly. Invalidating here would defeat the sharing.
    local hooks = ns.OnUpdateHooks
    local n = #hooks
    local diag = ns.Diag
    ---@type boolean?
    local profiling = diag and diag.profile and diag.profile.active
        and debugprofilestart and debugprofilestop
    for i = 1, n do
        local hook = hooks[i]
        if hook then
            RunHookGuarded(hook, elapsed, profiling, i)
        elseif profiling and diag.RecordHookSkipped then
            diag.RecordHookSkipped(i, nil)
        end
    end
    if profiling and diag.TickProfile then
        diag.TickProfile()
    end
end

--- Core render path — registered as the first hook so it runs
--  before any class-specific OnUpdate logic. This function was
--  originally the body of ns.OnUpdate before the hook system.
--  @param elapsed (number) Time since last frame in seconds
--  @local
---@param elapsed number
local function CoreRenderHook(elapsed)
    if ns.isMoveModeActive and (SuperSwingTimerDB and SuperSwingTimerDB.lockBars == true) then
        if ns.StopMoveMode then
            ns.StopMoveMode()
        else
            ns.isMoveModeActive = false
            RestoreMoveModeGroupLocks()
            HideAllDragOverlays()
        end
    end

    if ns.rangedBar then UpdateRangedBar(elapsed) end
    if ns.hunterCastBar then UpdateHunterCastBar() end
    if ns.enemyBar then UpdateMeleeBar("enemy", ns.enemyBar) end

    if ns.mhBar then UpdateMeleeBar("mh", ns.mhBar) end
    if ns.ohBar then UpdateMeleeBar("oh", ns.ohBar) end
    -- Native swing landing fallback: fires the class/flash callbacks when the
    -- combat log is restricted and cannot deliver SWING_DAMAGE.
    if ns.UpdatePendingSwingLandings then ns.UpdatePendingSwingLandings() end
    -- Phase 1: GCD ticker + swing flash + spark flash render
    UpdateGcdTicker(elapsed)
    UpdateSwingFlash(elapsed)
    RenderSwingFlash()
    UpdateBarEntryFades(elapsed)

    local playerClass = ns.playerClass
    if playerClass == "WARRIOR" then
        if ns.UpdateWarriorQueueTint then ns.UpdateWarriorQueueTint() end
    elseif playerClass == "DRUID" then
        if ns.UpdateDruidQueueTint then ns.UpdateDruidQueueTint() end
    elseif playerClass == "HUNTER" then
        if ns.UpdateHunterQueueTint then ns.UpdateHunterQueueTint() end
        if ns.UpdateHunterRangeHelperVisual then ns.UpdateHunterRangeHelperVisual(nil, elapsed) end
        if ns.UpdateHunterRapidFire then ns.UpdateHunterRapidFire(elapsed) end
    elseif playerClass == "ROGUE" then
        if ns.UpdateRogueAdrenalineRush then ns.UpdateRogueAdrenalineRush(elapsed) end
    elseif playerClass == "SHAMAN" then
        if ns.UpdateShamanWindfuryIcd then ns.UpdateShamanWindfuryIcd() end
    end
end

-- Register the core render hook as the first hook (priority 1)
if ns.RegisterNamedOnUpdateHook then
    ns.RegisterNamedOnUpdateHook("core", CoreRenderHook, 1)
else
    ns.RegisterOnUpdateHook(CoreRenderHook, 1)
end

--- Create all swing bar frames and helper overlays. Called once after
--  SavedVariables are loaded and the class config is resolved. Creates
--  mhBar, ohBar, rangedBar, enemyBar, hunterCastBar, gcdTickerBar,
--  and registers all OnUpdate hooks. Must be called before any
--  Apply* function or the config panel /sst.
--  @return (nil) Side-effect: creates frames, registers hooks
--  @see ns.ApplyBarSize
--  @see ns.ApplyVisibility
--- Create all bar frames for the current class configuration.
--  Called once during OnAddonLoaded after InitClassMods().
--  Creates enemy, ranged, hunter cast, MH, OH bars and attaches
--  drag handlers. Also creates the GCD ticker bar.
--  @return (nil)
function ns.InitBars()
    SuperSwingTimerDB = SuperSwingTimerDB or {}
    local cfg = ns.classConfig
    if not cfg then return end

    SuperSwingTimerDB.barTexture = SuperSwingTimerDB.barTexture or ns.DB_DEFAULTS.barTexture
    CreateEnemyBar()
    RestorePosition("enemy", ns.enemyBar)
    AttachDrag(ns.enemyBar, "enemy")

    if cfg.ranged then
        CreateRangedBar()
        if cfg.hunterCastBar and ns.playerClass == "HUNTER" then
            CreateHunterCastBar()
        end
        RestorePosition("ranged", ns.rangedBar)
        AttachDrag(ns.rangedBar, "ranged")
    end

    if cfg.melee then
        CreateMHBar()
        if ns.playerClass == "HUNTER" and cfg.ranged then
            UpdateHunterMeleeBarAnchor(false, true)
            ns.mhBar:SetMovable(false)
            ns.mhBar:EnableMouse(false)
        else
            RestorePosition("mh", ns.mhBar)
            AttachDrag(ns.mhBar, "mh")
        end
    end

    if cfg.melee and cfg.dualWield then
        -- Only create OH bar if player has an OH weapon equipped
        -- (checked via UnitAttackSpeed returning a non-nil ohSpeed)
        local _, ohSpeed = UnitAttackSpeed("player")
        ohSpeed = ns.SafeNumber(ohSpeed)
        if ohSpeed then
            CreateOHBar()
            -- OH doesn't need drag â€” it follows MH automatically
        end
    end

    -- Phase 1: GCD ticker bar (all melee classes except Hunter)
    if cfg.melee and ns.playerClass ~= "HUNTER" then
        CreateGcdTickerBar()
    end

    -- Notify ClassMods that bars exist
    if ns.OnBarsCreated then ns.OnBarsCreated() end

    -- Apply the persisted bar texture after the bars exist.
    ns.ApplyBarTexture(ns.GetBarTexture())
    ns.ApplyBarTextureLayer(ns.GetBarTextureLayer())
    ns.ApplySparkSettings(ns.GetSparkTexture(), ns.GetSparkWidth(), ns.GetSparkHeight())
    ns.ApplySparkTextureLayer(ns.GetSparkTextureLayer())
    ns.ApplyBarBackgroundAlpha(ns.GetBarBackgroundAlpha())
    ns.ApplyBarBorderSize(ns.GetBarBorderSize())
    ns.ApplySparkColor(ns.GetSparkColor())
    ns.ApplyMinimalMode(ns.IsMinimalMode())
    ns.ApplyVisibility()
    ns.ApplyLockBars()
end

-- ============================================================
-- OH bar creation on equipment change
-- ============================================================
function ns.UpdateOHBar()
    local cfg = ns.classConfig
    if not cfg or not cfg.dualWield then return end

    local _, ohSpeed = UnitAttackSpeed("player")
    ohSpeed = ns.SafeNumber(ohSpeed)
    if ohSpeed and ohSpeed > 0 then
        CreateOHBar()
        if ns.ApplyVisibility then
            ns.ApplyVisibility()
        end
    elseif ns.ohBar then
        ns.ohBar:Hide()
        ns.ResetTimer("oh")
    end
    -- OH appearing/disappearing changes the bottom of the bar stack; keep
    -- the power bar anchored as the very bottom bar.
    if ns.UpdatePowerBarAnchor then
        ns.UpdatePowerBarAnchor()
    end
    if ns.UpdateRogueEnergyTickVisual then
        ns.UpdateRogueEnergyTickVisual()
    end
end

-- Callbacks set by ClassMods (optional)
ns.OnMeleeSwing = nil
ns.OnRangedSwing = nil
ns.OnBarsCreated = nil
ns.OnDruidFormChange = nil
