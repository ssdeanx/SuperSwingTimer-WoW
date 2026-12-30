---@diagnostic disable: unused-vararg
-- ============================================================
-- SuperSwingTimer Standalone Headless Test Runner
-- Run: lua run_tests.lua  OR  luajit run_tests.lua
-- ============================================================

local startTime = os.clock and os.clock() or 0
local unpack = rawget(_G, "unpack") or rawget(table, "unpack")

-- The single shared addon namespace table. Declared here (and assigned in
-- section 3) so the per-test isolation helpers defined in section 2 can close
-- over it.
local ns

-- ANSI color codes (disabled if NO_COLOR is set)
local useColor = not os.getenv("NO_COLOR")
local function color(code, text)
    if not useColor then return text end
    return "\27[" .. code .. "m" .. text .. "\27[0m"
end
local function green(t) return color("32", t) end
local function red(t) return color("31", t) end
local function cyan(t) return color("36", t) end
local function yellow(t) return color("33", t) end
local function bold(t) return color("1", t) end

print(bold(cyan("============================================================")))
print(bold(cyan("   SuperSwingTimer Headless Test Suite (TBC / Classic)      ")))
print(bold(cyan("============================================================")))

-- ============================================================
-- 1. Mock WoW C/Lua Environment
-- ============================================================
local nowSec = 1000.0
_G.GetTime = function() return nowSec end
_G.GetTimePreciseSec = function() return nowSec end
-- Deterministic clock control for tests: SetMockTime / AdvanceMockTime move the
-- same nowSec the WoW API mocks read. No sleeps, no os.clock in test bodies.
local function SetMockTime(t) nowSec = t end
local function AdvanceMockTime(dt) nowSec = nowSec + dt return nowSec end
local function GetMockTime() return nowSec end
_G.SetMockTime = SetMockTime
_G.AdvanceMockTime = AdvanceMockTime
_G.GetMockTime = GetMockTime
_G.UnitClass = function(u) return "Hunter", "HUNTER" end
_G.UnitName = function(u) return "Player" end
_G.UnitGUID = function(u) return "Player-001" end
local function GetPlayerGUID() return "Player-001" end
_G.GetPlayerGUID = GetPlayerGUID
_G.UnitExists = function(u) return true end
_G.UnitIsDead = function(u) return false end
_G.UnitCanAttack = function(u1, u2) return false end
_G.UnitHealth = function(u) return 100 end
_G.UnitHealthMax = function(u) return 100 end
_G.UnitPowerType = function(u) return 0, "MANA" end
_G.UnitPowerMax = function(u) return 100 end
_G.UnitAttackSpeed = function(u) return 2.6, 2.6 end
_G.UnitRangedDamage = function(u) return 2.8 end
_G.InCombatLockdown = function() return false end
_G.UnitAffectingCombat = function(u) return false end
_G.GetNetStats = function() return 0, 0, 45, 45 end
_G.GetSpellInfo = function(id)
    -- Real legacy tuple: (name, rank, icon, powerCost, isFunnel, powerType,
    -- castTimeMS, minRange, maxRange, spellID). The previous mock put
    -- castTimeMs at slot 4 (powerCost), encoding a production bug as truth.
    local castTimeMs = 1500
    if id == 403 then castTimeMs = 2000 end
    return "Spell-" .. tostring(id), "", "Interface\\Icons\\INV_Misc_QuestionMark", 0, 0, 30, castTimeMs, 0, 0, id
end
_G.GetItemInfo = function(id) return "Item-" .. tostring(id) end
_G.GetInventoryItemLink = function(u, slot) return nil end
_G.GetInventoryItemID = function(u, slot) return nil end
_G.GetSpellCooldown = function(id) return 0, 0 end
_G.GetComboPoints = function(u1, u2) return 0 end
_G.UnitAttackPower = function(u) return 100, 0, 0 end
_G.UnitDamage = function(u) return 50, 70, 0, 0, 0, 0, 0 end
_G.GetWeaponEnchantInfo = function() return false end
_G.PlaySound = function(id) end
_G.PlaySoundFile = function(f) end
_G.SlashCmdList = {}
_G.hooksecurefunc = function(tbl, name, fn)
    if type(tbl) == "string" then
        fn = name
        name = tbl
        tbl = _G
    end
    local orig = tbl[name]
    tbl[name] = function(...)
        if orig then orig(...) end
        return fn(...)
    end
end
local currentErrorHandler = function(err) return err end
_G.geterrorhandler = function() return currentErrorHandler end
_G.seterrorhandler = function(fn) currentErrorHandler = fn end
_G.debugstack = function(level)
    return "\nSuperSwingTimer.lua:1 in function 'mockStack'"
end
local profileStartedAt = 0
_G.debugprofilestart = function() profileStartedAt = os.clock() * 1000 end
_G.debugprofilestop = function() return math.max(0, os.clock() * 1000 - profileStartedAt) end
_G.GetBuildInfo = function() return "2.5.6", "70006", "Oct 25 2026", 20506 end
_G.GetFramerate = function() return 60 end
_G.UpdateAddOnMemoryUsage = function() end
_G.GetAddOnMemoryUsage = function(name) return 512 end
_G.UpdateAddOnCPUUsage = function() end
_G.GetAddOnCPUUsage = function(name) return 0.5 end
_G.WOW_PROJECT_MAINLINE = 1
_G.WOW_PROJECT_CLASSIC = 2
_G.WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 5
_G.WOW_PROJECT_WRATH_CLASSIC = 11
_G.WOW_PROJECT_CATACLYSM_CLASSIC = 14
_G.WOW_PROJECT_MISTS_CLASSIC = 19
_G.WOW_PROJECT_ID = _G.WOW_PROJECT_BURNING_CRUSADE_CLASSIC
_G.C_AddOns = {
    GetAddOnMetadata = function(name, field)
        if field == "Version" then return "v0.4.9" end
        if field == "Title" then return "Super Swing Timer" end
        return nil
    end,
}
_G.UnitAura = function(unit, index, filter) return nil end
_G.C_Timer = {
    After = function(sec, cb) end,
    NewTicker = function(sec, cb, count) return { Cancel = function() end } end,
}
-- Forever Enum.WeaponSlot: MainHand=0, OffHand=1, Ranged=2 (MCP-verified).
_G.Enum = { WeaponSlot = { MainHand = 0, OffHand = 1, Ranged = 2 } }

local allCreatedFrames = {}

local function createMockObject()
    local obj = {
        _points = {},
        _scripts = {},
        _shown = true,
        _width = 100,
        _height = 20,
        _alpha = 1.0,
    }
    function obj:SetScript(name, handler) self._scripts[name] = handler end
    function obj:GetScript(name) return self._scripts[name] end
    function obj:HookScript(name, handler)
        local orig = self._scripts[name]
        self._scripts[name] = function(...)
            if orig then orig(...) end
            return handler(...)
        end
    end
    function obj:SetPoint(pt, rel, relPt, x, y)
        table.insert(self._points, { pt, rel, relPt, x or 0, y or 0 })
    end
    function obj:SetAllPoints(...) end
    function obj:ClearAllPoints() self._points = {} end
    function obj:GetPoint(i)
        local p = self._points[i or 1]
        if p then return unpack(p) end
    end
    function obj:SetWidth(w) self._width = w end
    function obj:SetHeight(h) self._height = h end
    function obj:GetWidth() return self._width end
    function obj:GetHeight() return self._height end
    function obj:SetSize(w, h) self._width = w; self._height = h end
    function obj:SetScale(s) self._scale = s end
    function obj:GetScale() return self._scale or 1.0 end
    function obj:Show() self._shown = true end
    function obj:Hide() self._shown = false end
    function obj:IsShown() return self._shown end
    function obj:SetShown(s) self._shown = not not s end
    function obj:SetAlpha(a) self._alpha = a end
    function obj:GetAlpha() return self._alpha end
    function obj:GetTop() return 500 end
    function obj:GetBottom() return 480 end
    function obj:GetLeft() return 200 end
    function obj:GetRight() return 300 end
    function obj:SetText(t) self._text = t end
    function obj:GetText() return self._text end
    function obj:SetTextColor(r, g, b, a) self._textColor = { r or 1, g or 1, b or 1, a or 1 } end
    function obj:GetTextColor()
        local c = self._textColor or { 1, 1, 1, 1 }
        return c[1], c[2], c[3], c[4]
    end
    function obj:SetFont(...) end
    function obj:SetFontObject(...) end
    function obj:GetFont() return "Fonts\\FRIZQT__.TTF", 10, "" end
    function obj:SetJustifyH(j) self._justifyH = j end
    function obj:SetJustifyV(j) self._justifyV = j end
    function obj:GetStringHeight() return 12 end
    function obj:GetStringWidth() return 50 end
    function obj:SetWordWrap(...) end
    function obj:CanWordWrap() return true end
    function obj:SetShadowColor(...) end
    function obj:SetShadowOffset(...) end
    function obj:SetNormalTexture(...) end
    function obj:SetPushedTexture(...) end
    function obj:SetHighlightTexture(...) end
    function obj:SetDisabledTexture(...) end
    function obj:SetTexture(t) self._texture = t end
    function obj:GetTexture() return self._texture end
    function obj:SetColorTexture(r, g, b, a) self._colorTexture = { r or 0, g or 0, b or 0, a or 1 } end
    function obj:GetColorTexture()
        if self._colorTexture then
            return self._colorTexture[1], self._colorTexture[2], self._colorTexture[3], self._colorTexture[4]
        end
    end
    function obj:SetVertexColor(...) end
    function obj:SetDesaturated(b) self._desaturated = (b == true) end
    function obj:IsDesaturated() return self._desaturated == true end
    function obj:SetTexCoord(...) end
    function obj:SetReverse(r) self._reverse = (r == true) end
    function obj:GetReverse() return self._reverse == true end
    function obj:SetDrawSwipe(b) self._drawSwipe = (b ~= false) end
    function obj:SetDrawEdge(b) self._drawEdge = (b ~= false) end
    function obj:SetDrawBling(b) self._drawBling = (b ~= false) end
    function obj:SetSwipeColor(r, g, b, a) self._swipeColor = { r or 0, g or 0, b or 0, a or 1 } end
    function obj:GetSwipeColor()
        local c = self._swipeColor or { 0, 0, 0, 1 }
        return c[1], c[2], c[3], c[4]
    end
    function obj:SetHideCountdownNumbers(h) self._hideCountdownNumbers = (h == true) end
    function obj:SetCountdownMillisecondsThreshold(t) self._msThreshold = t end
    function obj:SetCooldown(start, duration, modRate)
        self._cdStart = start
        self._cdDuration = duration
        self._cdModRate = modRate
    end
    function obj:SetCooldownFromDurationObject(durObj, clearIfZero)
        self._cdDurationObj = durObj
        self._cdClearIfZero = clearIfZero
    end
    function obj:Clear()
        self._cdStart = 0
        self._cdDuration = 0
        self._cdDurationObj = nil
    end
    function obj:SetMouseClickEnabled(...) end
    function obj:SetBlendMode(...) end
    function obj:SetDrawLayer(...) end
    function obj:SetMinMaxValues(...) end
    function obj:GetMinMaxValues() return 0, 100 end
    function obj:SetValue(...) end
    function obj:GetValue() return 0 end
    function obj:SetValueStep(...) end
    function obj:GetValueStep() return 1 end
    function obj:SetObeyStepOnDrag(...) end
    function obj:SetStatusBarTexture(...) end
    function obj:SetStatusBarColor(...) end
    function obj:GetStatusBarTexture() return createMockObject() end
    function obj:RegisterEvent(e) self._events = self._events or {}; self._events[e] = true end
    function obj:UnregisterEvent(e) if self._events then self._events[e] = nil end end
    function obj:IsEventRegistered(e) return self._events and self._events[e] or false end
    function obj:RegisterUnitEvent(e, ...) self:RegisterEvent(e) end
    function obj:SetFrameStrata(s) self._strata = s end
    function obj:GetFrameStrata() return self._strata or "MEDIUM" end
    function obj:SetFrameLevel(...) end
    function obj:GetFrameLevel() return 1 end
    function obj:EnableMouse(b) self._mouseEnabled = (b ~= false) end
    function obj:IsMouseEnabled() return self._mouseEnabled == true end
    function obj:EnableKeyboard(...) end
    function obj:EnableMouseWheel(...) end
    function obj:GetVerticalScroll() return 0 end
    function obj:SetVerticalScroll(...) end
    function obj:GetScrollChild() return createMockObject() end
    function obj:SetScrollChild(...) end
    function obj:SetAutoFocus(...) end
    function obj:SetMultiLine(...) end
    function obj:SetToplevel(...) end
    function obj:Raise() end
    function obj:SetTextInsets(...) end
    function obj:SetMaxLetters(...) end
    function obj:GetMaxLetters() return 0 end
    function obj:SetNumeric(...) end
    function obj:IsNumeric() return false end
    function obj:SetNumber(...) end
    function obj:GetNumber() return 0 end
    function obj:ClearFocus(...) end
    function obj:SetFocus(...) end
    function obj:HighlightText(...) end
    function obj:SetChecked(...) end
    function obj:GetChecked() return false end
    function obj:SetHitRectInsets(...) end
    function obj:GetHitRectInsets() return 0, 0, 0, 0 end
    function obj:SetMovable(...) end
    function obj:RegisterForDrag(...) end
    function obj:RegisterForClicks(...) end
    function obj:Click(...) if self._scripts and self._scripts["OnClick"] then self._scripts["OnClick"](self, ...) end end
    function obj:SetClampedToScreen(...) end
    function obj:IsClampedToScreen() return true end
    function obj:SetClipsChildren(...) end
    function obj:SetResizable(...) end
    function obj:IsResizable() return true end
    function obj:StartMoving() end
    function obj:StopMovingOrSizing() end
    function obj:StartSizing(...) end
    function obj:GetParent() return self._parent end
    function obj:SetParent(p) self._parent = p end
    function obj:GetName() return self._name end
    function obj:GetNumPoints() return #self._points end
    function obj:HasFocus() return false end
    function obj:IsEnabled() return true end
    function obj:Enable() end
    function obj:Disable() end
    function obj:SetEnabled(...) end
    function obj:SetFormattedText(fmt, ...) self._text = string.format(fmt, ...) end
    function obj:GetChildren() return end
    function obj:GetNumChildren() return 0 end
    function obj:GetRegions() return end
    function obj:GetNumRegions() return 0 end
    function obj:CreateTexture(...) return createMockObject() end
    function obj:CreateFontString(...) return createMockObject() end
    return obj
end

_G.CreateFrame = function(frameType, name, parent, template)
    local f = createMockObject()
    f._type = frameType
    f._name = name
    f._parent = parent
    if name then
        _G[name] = f
    end
    table.insert(allCreatedFrames, f)
    return f
end
_G.UIParent = createMockObject()
_G.UIParent:SetSize(1366, 768)

-- ============================================================
-- 2. Mock WoWUnit Framework Implementation
-- ============================================================
-- Two integrity guarantees this mock provides, because a silently-green
-- suite is worse than a red one:
--   (a) No silent test loss. Non-function assignments to a group used to be
--       dropped with no error, so a typo'd `function X:Foo()`-style mistake
--       (or assigning a non-function) vanished and the suite stayed green.
--       Every assignment to a group is now counted; function-valued ones are
--       collected, and any gap is reported and fails the run.
--   (b) Per-test isolation. All groups share one global `ns`, so a test that
--       mutates ns.gcdActive / ns.timers / SuperSwingTimerDB leaks into every
--       later test. The scalars below are snapshotted before each test body and
--       restored after. Frames, the OnUpdate hook registry and the rest of the
--       addon namespace are deliberately NOT touched: those are genuine
--       cross-file state, not per-test scratch.
-- ============================================================

-- ns scalar fields snapshotted/restored around every test. Keep this list in
-- sync with the fields the regression tests mutate.
local ISOLATED_NS_FIELDS = {
    "gcdActive",
    "lastGcdTime",
    "gcdDuration",
    "gcdTickerBar",
    "timers",
    "casting",
    "channeling",
    "playerInCombat",
    "playerClass",
    "activeBuffIconCount",
    "hunterCastActive",
    "hunterCastSpellId",
    "hunterCastStartTime",
    "hunterCastDuration",
    "currentCastSpellId",
    "maelstromCastTimeMultiplier",
    "RefreshUpdateLoop",
    "lastSpellCastStart",
    "barTestActive",
    "isMoveModeActive",
}

-- Recursive copy used for the state snapshot. Depth-bounded so a cyclic
-- SavedVariables graph can't hang the harness; values are plain config data.
local function deepCopy(value, depth)
    if type(value) ~= "table" or (depth or 0) > 6 then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[deepCopy(k, (depth or 0) + 1)] = deepCopy(v, (depth or 0) + 1)
    end
    return setmetatable(out, getmetatable(value))
end

-- Restores a table's contents IN PLACE (same identity) from a snapshot copy.
-- In-place matters: addon closures may hold a reference to the live
-- SuperSwingTimerDB / ns.timers table, so replacing the table object would
-- desync them.
local function restoreInPlace(live, snap)
    if type(live) ~= "table" or type(snap) ~= "table" then
        return
    end
    for k in pairs(live) do
        if snap[k] == nil then
            live[k] = nil
        end
    end
    for k, v in pairs(snap) do
        if type(v) == "table" and type(live[k]) == "table" then
            restoreInPlace(live[k], v)
        else
            live[k] = deepCopy(v, 1)
        end
    end
end

local function takeStateSnapshot()
    -- nowSec is snapshotted too: a test that advances the mocked clock must not
    -- shift the baseline for every test after it.
    local snap = { ns = {}, db = nil, dbExisted = SuperSwingTimerDB ~= nil, nowSec = nowSec }
    for _, key in ipairs(ISOLATED_NS_FIELDS) do
        snap.ns[key] = { present = ns[key] ~= nil, value = deepCopy(ns[key], 0) }
    end
    if SuperSwingTimerDB ~= nil then
        snap.db = deepCopy(SuperSwingTimerDB, 0)
    end
    return snap
end

local function restoreStateSnapshot(snap)
    for _, key in ipairs(ISOLATED_NS_FIELDS) do
        local entry = snap.ns[key]
        if entry.present then
            if type(ns[key]) == "table" and type(entry.value) == "table" then
                restoreInPlace(ns[key], entry.value)
            else
                ns[key] = entry.value
            end
        else
            ns[key] = nil
        end
    end
    if snap.db ~= nil then
        if type(SuperSwingTimerDB) == "table" then
            restoreInPlace(SuperSwingTimerDB, snap.db)
        else
            SuperSwingTimerDB = snap.db
        end
    elseif not snap.dbExisted then
        SuperSwingTimerDB = nil
    end
    nowSec = snap.nowSec
end

-- Assertion bookkeeping: lets the runner flag a test that executed without
-- ever asserting anything, which is how a no-op test body hides a regression.
local assertionCount = 0
local function countAssertion()
    assertionCount = assertionCount + 1
end

local WoWUnitMock = {
    children = {},
    _replaces = {},
}

setmetatable(WoWUnitMock, {
    __call = function(self, name, event)
        local group = { name = name, event = event, tests = {} }
        -- Integrity counters for this group. See the note at the top of this
        -- section: `assigned` counts every write to the group table, while
        -- `tests` holds only the function-valued ones. A divergence means a
        -- test was silently dropped.
        local assigned, collected, dropped = 0, 0, {}
        setmetatable(group, {
            __newindex = function(t, k, v)
                assigned = assigned + 1
                if type(v) == "function" then
                    table.insert(t.tests, { name = k, fn = v })
                    collected = collected + 1
                else
                    dropped[#dropped + 1] = string.format("%s=%s", tostring(k), type(v))
                end
                rawset(t, k, v)
            end,
            __call = function(t)
                local gPass, gFail = 0, 0
                io.write(cyan(string.format("  [%s]\n", t.name)))
                for _, test in ipairs(t.tests) do
                    local snap = takeStateSnapshot()
                    assertionCount = 0
                    local ok, err = pcall(test.fn, t)
                    local errText = ok and nil or tostring(err)
                    -- Isolation runs even when the body failed, so a failing
                    -- test cannot leave state behind for the next one.
                    local rok, rerr = pcall(restoreStateSnapshot, snap)
                    if ok and not rok then
                        ok, errText = false, "state restore failed: " .. tostring(rerr)
                    end
                    if ok then
                        gPass = gPass + 1
                        local tag = (assertionCount == 0) and yellow("  (no assertions)") or ""
                        io.write(string.format("    %s %s%s\n", green("✓"), test.name, tag))
                    else
                        gFail = gFail + 1
                        io.write(string.format("    %s %s\n", red("✗"), test.name))
                        io.write(string.format("      %s\n", red(errText)))
                    end
                end
                -- rawset, not `group.x =`: the harness's own bookkeeping must
                -- not register as a dropped assignment on the group.
                rawset(group, "_integrity", {
                    assigned = assigned,
                    collected = #t.tests,
                    dropped = dropped,
                })
                return gPass, gFail
            end,
        })
        table.insert(self.children, group)
        return group
    end
})

--- Group factory, addressed the way the suite calls it: `WoWUnit:New(name, event)`.
--  The `__call` metamethod above implements the same factory, so both spellings
--  register a group. Without this method every registration raised
--  "attempt to call method 'New' (a nil value)" and the run discovered 0 tests.
---@param name string
---@param event string?
---@return table
function WoWUnitMock:New(name, event)
    return WoWUnitMock(name, event)
end

---@param cond any
---@param msg string?
function WoWUnitMock.IsTrue(cond, msg)
    countAssertion()
    assert(cond, msg or "Expected true, got " .. tostring(cond))
end

---@param cond any
---@param msg string?
function WoWUnitMock.IsFalse(cond, msg)
    countAssertion()
    assert(not cond, msg or "Expected false, got " .. tostring(cond))
end

---@param val any
---@param msg string?
function WoWUnitMock.Exists(val, msg)
    countAssertion()
    assert(val ~= nil, msg or "Expected non-nil value")
end

---@param a any
---@param b any
---@param msg string?
function WoWUnitMock.AreEqual(a, b, msg)
    countAssertion()
    assert(a == b, (msg and (msg .. ": ") or "") .. string.format("expected '%s', got '%s'", tostring(b), tostring(a)))
end

---@param key string
---@param mockFn any
function WoWUnitMock.Replace(key, mockFn)
    if WoWUnitMock._replaces[key] == nil then
        WoWUnitMock._replaces[key] = _G[key] or false
    end
    _G[key] = mockFn
end

function WoWUnitMock.ClearReplaces()
    -- The shared player-aura snapshot is cached on the mock clock, which often
    -- does not advance between tests. Without this, a test that swaps
    -- UnitAura/UnitBuff would see the previous test's auras.
    if ns and ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
    for k, v in pairs(WoWUnitMock._replaces) do
        if v == false then
            _G[k] = nil
        else
            _G[k] = v
        end
    end
    WoWUnitMock._replaces = {}
end

_G.WoWUnit = WoWUnitMock

-- ============================================================
-- 3. Load Addon Files in TOC Order
-- ============================================================
ns = {}
local files = {
    "SuperSwingTimer_Diag.lua",
    "SuperSwingTimer_Constants.lua",
    "Media/SuperSwingTimer_Media.lua",
    "SuperSwingTimer_Glow.lua",
    "SuperSwingTimer_State.lua",
    "SuperSwingTimer_Weaving.lua",
    "SuperSwingTimer_Hooks.lua",
    "SuperSwingTimer_UI.lua",
    "SuperSwingTimer_ClassMods.lua",
    "SuperSwingTimer_CooldownHUD.lua",
    "SuperSwingTimer_Config.lua",
    "SuperSwingTimer_Migrations.lua",
    "SuperSwingTimer.lua",
    "SuperSwingTimer_SoD.lua",
    "SuperSwingTimer_Forever.lua",
    "SuperSwingTimer_Tests.lua",
}

for _, file in ipairs(files) do
    local chunk, err = loadfile(file)
    if not chunk then
        error("Failed to compile " .. file .. ": " .. tostring(err))
    end
    local ok, lerr = pcall(chunk, "SuperSwingTimer", ns)
    if not ok then
        error("Failed to execute " .. file .. ": " .. tostring(lerr))
    end
end

-- ============================================================
-- 4. Pump Lifecycle Events
-- ============================================================
-- Pump initial OnUpdate to register WoWUnit tests
for _, f in ipairs(allCreatedFrames) do
    local onUpdate = f:GetScript("OnUpdate")
    if onUpdate then
        onUpdate(f, 0.016)
    end
end

-- Fire ADDON_LOADED to initialize DB and layout
for _, f in ipairs(allCreatedFrames) do
    local onEvent = f:GetScript("OnEvent")
    if onEvent then
        onEvent(f, "ADDON_LOADED", "SuperSwingTimer")
    end
end

-- 5. Execute Test Suite
-- ============================================================
print(string.format("\nDiscovered %d test groups. Executing...\n", #WoWUnitMock.children))

local totalPass, totalFail = 0, 0
local integrityProblems = 0
print(bold(cyan("\n--- test collection integrity ---")))
for _, group in ipairs(WoWUnitMock.children) do
    if group.name and group.name:match("^SST%-") then
        local p, f = group()
        totalPass = totalPass + p
        totalFail = totalFail + f
        -- Every function-valued assignment to a group must have been collected
        -- as a runnable test. A dropped entry means a test silently vanished.
        local info = group._integrity or {}
        local droppedList = info.dropped or {}
        if (info.assigned or 0) > 0 and (info.collected or 0) == 0 then
            integrityProblems = integrityProblems + 1
            io.write(string.format("    %s %s: %d assignment(s), 0 tests collected -- group ran nothing\n",
                red("✗"), group.name, info.assigned or 0))
        elseif #droppedList > 0 then
            integrityProblems = integrityProblems + 1
            io.write(string.format("    %s %s: %d assignment(s), %d test(s) collected; dropped non-function assignment(s): %s\n",
                red("✗"), group.name, info.assigned or 0, info.collected or 0, table.concat(droppedList, ", ")))
        else
            io.write(string.format("    %s %s: %d/%d assignments collected as tests\n",
                green("✓"), group.name, info.collected or 0, info.assigned or 0))
        end
    end
end

local elapsed = (os.clock and os.clock() or 0) - startTime

print(bold(cyan("\n============================================================")))
print(bold(string.format("RESULTS: %d Total | %s Passed | %s Failed (%.3fs)",
    totalPass + totalFail,
    green(tostring(totalPass)),
    (totalFail > 0 and red(tostring(totalFail)) or green("0")),
    elapsed
)))
if integrityProblems > 0 then
    print(bold(red(string.format("INTEGRITY: %d test-collection problem(s) -- tests were dropped, not run.", integrityProblems))))
end
print(bold(cyan("============================================================")))

if totalFail > 0 or integrityProblems > 0 then
    print(bold(red("\nTEST SUITE FAILED!\n")))
    os.exit(1)
else
    print(bold(green("\nALL TESTS PASSED SUCCESSFULLY!\n")))
    os.exit(0)
end
