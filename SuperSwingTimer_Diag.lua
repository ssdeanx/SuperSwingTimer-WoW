-- ============================================================
-- SuperSwingTimer_Diag.lua
-- Enterprise diagnostics: error capture, compact health report,
-- copyable export, and opt-in per-hook profiling.
--
-- This file is intentionally loaded FIRST (before Constants/State/UI)
-- so /sst diag still works when a later addon file fails to load.
-- It must never depend on anything defined by later SST files at load
-- time. All checks run lazily, inside pcall.
-- ============================================================
local addonName, ns = ...

local rawget = rawget
local type = type
local tostring = tostring
local tonumber = tonumber
local pcall = pcall
local ipairs = ipairs
local pairs = pairs
local table_insert = table.insert
local table_remove = table.remove
local table_concat = table.concat
local string_format = string.format
local string_match = string.match
local math_floor = math.floor
---@type fun():number
local GetTime = rawget(_G, "GetTime")
---@type fun():number
local GetTimePreciseSec = rawget(_G, "GetTimePreciseSec")
---@type (fun():string, string, string, number)?
local GetBuildInfo = rawget(_G, "GetBuildInfo")
---@type fun():number
local GetFramerate = rawget(_G, "GetFramerate")
---@type fun()
local UpdateAddOnMemoryUsage = rawget(_G, "UpdateAddOnMemoryUsage")
---@type fun(name: string):number
local GetAddOnMemoryUsage = rawget(_G, "GetAddOnMemoryUsage")
---@type fun()
local UpdateAddOnCPUUsage = rawget(_G, "UpdateAddOnCPUUsage")
---@type fun(name: string):number
local GetAddOnCPUUsage = rawget(_G, "GetAddOnCPUUsage")
---@type fun(start?: number, count1?: number, count2?: number):string
local debugstack = rawget(_G, "debugstack")
---@type fun()
local debugprofilestart = rawget(_G, "debugprofilestart")
---@type fun():number
local debugprofilestop = rawget(_G, "debugprofilestop")
---@type table?
local SlashCmdList = rawget(_G, "SlashCmdList")
---@type (fun(frameType: string, name?: string, parent?: table?, template?: string, id?: number): Frame)?
local CreateFrame = rawget(_G, "CreateFrame")
---@type UIParent?
local UIParent = rawget(_G, "UIParent")
---@type table?
local C_Timer = rawget(_G, "C_Timer")

---@class SSTDiagTraceEntry
---@field t number?
---@field kind string?
---@field source string?
---@field message string?

---@class SSTDiagEntry
---@field message SSTLuaValue?
---@field stack string?
---@field source string
---@field signature string?
---@field kind string?
---@field count number
---@field firstSeen number?
---@field lastSeen number?
---@field attributed boolean?
---@field notified boolean?
---@field sources table<string, boolean>?
---@field context SSTDiagTraceEntry[]?
---@field t number?

---@class SSTDiagCounts
---@field sstErr number
---@field extErr number
---@field sstErrSig number
---@field sstWarn number
---@field extWarn number
---@field sstWarnSig number
---@field sstTaint number
---@field extTaint number
---@field sstTaintSig number
---@field latestErr SSTDiagEntry?
---@field latestWarn SSTDiagEntry?
---@field latestTaint SSTDiagEntry?
---@field totalSst number
---@field totalExt number
---@field totalWarn number
---@field totalTaint number
---@field totalErr number

---@class SSTDiagCheckDef
---@field id string
---@field label string
---@field run fun():string, string?

---@class SSTDiagCheck
---@field id string
---@field label string?
---@field status string
---@field detail string

---@class SSTDiagHookStats
---@field name string?
---@field total number
---@field count number
---@field max number
---@field skipped number?

---@class SSTDiagProfile
---@field active boolean?
---@field startedAt number?
---@field endsAt number
---@field endedAt number?
---@field seconds number?
---@field frames number
---@field hooks table<integer, SSTDiagHookStats>

---@class SSTDiagExportFrame : Frame
---@field editBox EditBox

local D = {}
ns.Diag = D

D.addonName = addonName or "SuperSwingTimer"
D.maxErrors = 60
---@type SSTDiagEntry[]
D.errors = {}
D.errorTotal = 0
D.errorUnique = 0
D.lastErrorAt = nil
D.installed = false
D.fallbackSlashRegistered = false
---@type SSTDiagProfile?
D.profile = nil
D._chatAlertCount = 0
-- Bounded structured trace ring: timestamped events (captures, hook
-- quarantines, profile start/stop) so an error entry can carry the moments
-- just before it failed. Append-only; zero cost when nothing is traced.
D.maxTrace = 300
---@type SSTDiagTraceEntry[]
D.trace = {}

local COLORS = {
    ok = "|cff44ff44",
    warn = "|cffffcc00",
    fail = "|cffff4444",
    info = "|cff888888",
    reset = "|r",
    accent = "|cff00ccff",
}

local STATUS_TAG = {
    ok = COLORS.ok .. "[OK]" .. COLORS.reset,
    warn = COLORS.warn .. "[!!]" .. COLORS.reset,
    fail = COLORS.fail .. "[XX]" .. COLORS.reset,
    skip = COLORS.info .. "[--]" .. COLORS.reset,
}

local function now()
    -- Prefer the addon aligned clock so diag timestamps join to addon event
    -- times; before Constants loads (or if it fails) fall back to raw clocks.
    local aligned = ns.GetAlignedTime
    if type(aligned) == "function" then
        local ok, value = pcall(aligned)
        if ok and type(value) == "number" then return value end
    end
    if GetTime then
        local ok, value = pcall(GetTime)
        if ok and type(value) == "number" then return value end
    end
    if GetTimePreciseSec then
        local ok, value = pcall(GetTimePreciseSec)
        if ok and type(value) == "number" then return value end
    end
    return 0
end

---@param level number?
---@return string?
local function safeStack(level)
    if type(debugstack) ~= "function" then return nil end
    local ok, stack = pcall(debugstack, level or 3)
    if ok and type(stack) == "string" then return stack end
    return nil
end
D.Stack = safeStack

---@param text SSTLuaValue
---@return string
local function firstLine(text)
    text = tostring(text or "unknown error")
    return string_match(text, "^[^\n]*") or text
end

---@param message SSTLuaValue?
---@param stack string?
---@return string
local function signatureFor(message, stack)
    -- The first line of a WoW Lua error already contains file:line plus the
    -- failing expression, so it is the most stable dedupe key. Messages that
    -- lack a file:line anchor get the top stack frame appended so two generic
    -- failures at different sites do not collapse into one entry.
    local line = string_match(firstLine(message), "^%s*(.-)%s*$")
    local topFrame = string_match(tostring(stack or ""), "^%s*([^\n]+)")
    if line and line ~= "" and line ~= "unknown error" then
        if line:find("%.lua:%d+") or line:find(":%d+:") then
            return line
        end
        return topFrame and (line .. " @ " .. topFrame) or line
    end
    return topFrame or "unknown error"
end

--- Record one captured error/warning/taint event.
-- Deduplicates by signature so a per-frame failure does not create
-- thousands of entries. The ring buffer keeps the newest 40 signatures.
-- @param message (string) Error text
-- @param stack (string|nil) Stack trace
-- @param source (string|nil) "lua" | "warning" | "taint" | "init" | "slash" | "diag"
-- @return (table) stored entry
---@param sourceKey string?
---@return string
local function entryKindForSource(sourceKey)
    if sourceKey == "warning" then return "warning" end
    if sourceKey == "taint" then return "taint" end
    return "error"
end

---@param message SSTLuaValue?
---@param stack string?
---@param source string?
---@return boolean
local function isAttributed(message, stack, source)
    if source == "init" or source == "slash" or source == "diag" or source == "glow" or source == "cooldown" then
        return true
    end
    local msgLower = tostring(message or ""):lower()
    if msgLower:find("superswingtimer", 1, true) then
        return true
    end
    if stack ~= nil and tostring(stack):lower():find("superswingtimer", 1, true) ~= nil then
        return true
    end
    return false
end

local CHAT_ALERT_CAP = 8

---@param kind string?
---@param useColor boolean?
---@return string
local function formatKindTag(kind, useColor)
    if kind == "taint" then
        return useColor and (COLORS.fail .. "[TAINT]" .. COLORS.reset) or "[TAINT]"
    elseif kind == "warning" then
        return useColor and (COLORS.warn .. "[WARN]" .. COLORS.reset) or "[WARN]"
    end
    return useColor and (COLORS.fail .. "[ERROR]" .. COLORS.reset) or "[ERROR]"
end

-- Capture versioning for the single-snapshot report cache (see
-- collectCaptureCounts): bumped on every capture mutation so memoized
-- counts/results can never serve stale error data. Declared before Record
-- because Record is where captures happen.
local captureVersion = 0
---@type SSTDiagCounts?
local countsCache = nil
local countsCacheVersion = -1
local countsCacheAt = -1

--- Append one event to the trace ring (oldest evicted past D.maxTrace).
-- @param kind (string) e.g. "error"|"warning"|"taint"|"profile"|"hook"
-- @param source (string) capture source key
-- @param message (string) short label
---@param kind string?
---@param source string?
---@param message string?
function D.Trace(kind, source, message)
    local ring = D.trace
    ring[#ring + 1] = {
        t = now(),
        kind = tostring(kind or "event"),
        source = tostring(source or "diag"),
        message = tostring(message or ""):sub(1, 160),
    }
    while #ring > D.maxTrace do
        table_remove(ring, 1)
    end
end

--- Copy of the last n trace entries (for freezing into an error entry).
---@param n number?
---@return table[]
local function traceTail(n)
    local ring = D.trace
    local out = {}
    local first = math.max(1, #ring - (n or 8) + 1)
    for i = first, #ring do
        local e = ring[i]
        out[#out + 1] = { t = e.t, kind = e.kind, source = e.source, message = e.message }
    end
    return out
end

---@param message SSTLuaValue?
---@param stack string?
---@param source string?
---@return table?
local function recordImpl(message, stack, source)
    local text = tostring(message or "unknown error")
    local sig = signatureFor(text, stack)
    local stamp = now()
    local sourceKey = source or "lua"
    local kind = entryKindForSource(sourceKey)
    local attributed = isAttributed(text, stack, sourceKey)

    for _, entry in ipairs(D.errors) do
        if entry.signature == sig then
            entry.count = entry.count + 1
            entry.lastSeen = stamp
            entry.attributed = entry.attributed or attributed
            entry.kind = entry.kind or kind
            if sourceKey ~= entry.source then
                entry.sources = entry.sources or { [entry.source] = true }
                entry.sources[sourceKey] = true
            end
            D.errorTotal = D.errorTotal + 1
            D.lastErrorAt = stamp
            captureVersion = captureVersion + 1
            -- Trace is best-effort: its failure must never drop a capture that
            -- already landed (D.Record's outer pcall would otherwise swallow
            -- the throw and report failure for a recorded entry).
            pcall(D.Trace, kind, sourceKey, firstLine(text))
            return entry
        end
    end

    local entry = {
        signature = sig,
        message = text:sub(1, 500),
        stack = stack and tostring(stack):sub(1, 2500) or nil,
        source = sourceKey,
        kind = kind,
        attributed = attributed,
        count = 1,
        firstSeen = stamp,
        lastSeen = stamp,
        context = traceTail(8),
    }
    table_insert(D.errors, 1, entry)
    while #D.errors > D.maxErrors do
        -- Keep SST's own errors for longer: evict the oldest external entry
        -- first, then fall back to the oldest entry overall.
        local removed = false
        for index = #D.errors, 1, -1 do
            if not D.errors[index].attributed then
                table_remove(D.errors, index)
                removed = true
                break
            end
        end
        if not removed then
            table_remove(D.errors)
        end
    end
    D.errorTotal = D.errorTotal + 1
    D.errorUnique = D.errorUnique + 1
    D.lastErrorAt = stamp
    captureVersion = captureVersion + 1
    pcall(D.Trace, kind, sourceKey, firstLine(text))
    if attributed and not entry.notified then
        entry.notified = true
        D._errorHintShown = true
        local alertCount = (D._chatAlertCount or 0)
        if alertCount < CHAT_ALERT_CAP then
            D._chatAlertCount = alertCount + 1
            local snippet = firstLine(text)
            if #snippet > 110 then
                snippet = snippet:sub(1, 107) .. "..."
            end
            local suffix = (D._chatAlertCount == CHAT_ALERT_CAP)
                and " (alert cap reached; view all in |cffffffff/sst diag errors|r)"
                or " (|cffffffff/sst diag errors|r)"
            pcall(D.Print, string_format("%s %s%s", formatKindTag(kind, true), snippet, suffix))
        end
    end
    return entry
end

--- Record an OnUpdate hook failure captured by the UI dispatcher guard.
--  Routed through Record (deduped by signature) so `/sst diag errors`
--  shows the failure with the hook name attached instead of only a
--  one-off chat line.
--  @param hookName (string|nil) registered hook name, when known
--  @param err (any) the value thrown by the hook
--  @return (table) stored entry
local recordActive = false

--- Guarded capture entry point. A throw inside the capture path must never
--- propagate into the (possibly foreign) error handler chain.
---@param message SSTLuaValue?
---@param stack string?
---@param source string?
---@return table?
function D.Record(message, stack, source)
    if recordActive then return nil end
    recordActive = true
    local ok, entry = pcall(recordImpl, message, stack, source)
    recordActive = false
    if not ok then return nil end
    ---@cast entry table?
    return entry
end

---@param hookName string?
---@param err SSTLuaValue
---@return table?
function D.RecordHookFailure(hookName, err)
    local label = hookName and ("update hook [" .. tostring(hookName) .. "]") or "update hook"
    return D.Record(label .. " failed: " .. tostring(err), nil, "hook")
end

--- Wrap the Blizzard/client error handler so SST can observe errors that
-- reach the top level without replacing the user's normal error display.
-- Safe to call more than once; pass forceRewrap=true to re-chain if another
-- addon replaced seterrorhandler later in load order.
---@param forceRewrap boolean?
---@return boolean
function D.Install(forceRewrap)
    if D.installed and not forceRewrap then return true end
    ---@type (fun():function)?
    local getHandler = rawget(_G, "geterrorhandler")
    ---@type (fun(errFunc: function))?
    local setHandler = rawget(_G, "seterrorhandler")
    if type(getHandler) ~= "function" or type(setHandler) ~= "function" then
        return false
    end

    local ok, rawCurrent = pcall(getHandler)
    ---@type function?
    local current = (ok and type(rawCurrent) == "function") and rawCurrent or nil
    if current and current == D.wrapper then
        D.installed = true
        return true
    end

    ---@param message SSTLuaValue
    local function wrapper(message)
        if D._activeErrorMessage ~= message then
            local prev = D._activeErrorMessage
            D._activeErrorMessage = message
            pcall(D.Record, message, safeStack(3), "lua")
            D._activeErrorMessage = prev
        end
        if current and current ~= wrapper then
            pcall(current, message)
        end
    end

    local installedOk = pcall(setHandler, wrapper)
    if not installedOk then return false end
    D.previousHandler = current
    D.wrapper = wrapper
    D.installed = true
    return true
end

---@return boolean
function D.EnsureInstalled()
    ---@type (fun():function)?
    local getHandler = rawget(_G, "geterrorhandler")
    if type(getHandler) ~= "function" then return false end
    local ok, current = pcall(getHandler)
    if ok and D.wrapper and current == D.wrapper then
        D.installed = true
        return true
    end
    return D.Install(true)
end

---@param field string
---@return SSTLuaValue?
local function getMetadata(field)
    ---@type table?
    local cAddOns = rawget(_G, "C_AddOns")
    if type(cAddOns) == "table" and type(cAddOns.GetAddOnMetadata) == "function" then
        local ok, value = pcall(cAddOns.GetAddOnMetadata, D.addonName, field)
        if ok and value ~= nil then return value end
    end
    ---@type (fun(index: string, field: string):string?)?
    local legacy = rawget(_G, "GetAddOnMetadata")
    if type(legacy) == "function" then
        local ok, value = pcall(legacy, D.addonName, field)
        if ok and value ~= nil then return value end
    end
    return nil
end
D.GetMetadata = getMetadata

local function projectName()
    -- Prefer the TOC interface number: Titanforge reuses WOW_PROJECT_CLASSIC
    -- (2), so the project ID alone would mislabel it as Classic Era.
    if type(GetBuildInfo) == "function" then
        local ok, _, _, _, toc = pcall(GetBuildInfo)
        if ok then
            if toc == 11509 then return "Classic Era" end
            if toc == 20506 then return "TBC Anniversary" end
            if toc == 38002 then return "Titanforge" end
            if toc == 16001 then return "WoW Forever" end
        end
    end
    ---@type number?
    local id = rawget(_G, "WOW_PROJECT_ID")
    ---@type number
    local camelot = rawget(_G, "WOW_PROJECT_CAMELOT") or 18
    if id ~= nil and id == camelot then
        return "WoW Forever"
    end
    local projects = {
        { "WOW_PROJECT_MAINLINE", "Retail" },
        { "WOW_PROJECT_CLASSIC", "Classic Era" },
        { "WOW_PROJECT_BURNING_CRUSADE_CLASSIC", "TBC Anniversary" },
        { "WOW_PROJECT_WRATH_CLASSIC", "Wrath Classic" },
        { "WOW_PROJECT_CATACLYSM_CLASSIC", "Cata Classic" },
        { "WOW_PROJECT_MISTS_CLASSIC", "Mists Classic" },
    }
    for _, project in ipairs(projects) do
        ---@type number?
        local value = rawget(_G, project[1])
        if value ~= nil and value == id then
            return project[2]
        end
    end
    return id ~= nil and ("project " .. tostring(id)) or "unknown client"
end
D.GetClientDisplayLabel = projectName

local function clientHeader()
    local version, build, _, toc = nil, nil, nil, nil
    if type(GetBuildInfo) == "function" then
        local ok, v, b, _, t = pcall(GetBuildInfo)
        if ok then
            version, build, toc = v, b, t
        end
    end
    local client = projectName()
    local buildText = version and (tostring(version) .. (build and ("." .. tostring(build)) or "")) or "build ?"
    local tocText = toc and (" | toc " .. tostring(toc)) or ""
    return string_format("%s  |  %s%s", buildText, client, tocText)
end

local function addonVersion()
    local version = getMetadata("Version")
    if version and version ~= "" then return tostring(version) end
    return "v?"
end

-- ============================================================
-- Checks
-- Each check returns: status ("ok"|"warn"|"fail"|"skip"), detail
-- ============================================================
---@type SSTDiagCheckDef[]
local CHECKS = {}
---@param id string
---@param label string
---@param run fun():string, string?
local function addCheck(id, label, run)
    CHECKS[#CHECKS + 1] = { id = id, label = label, run = run }
end

-- Single-snapshot reporting: BuildReport/GetSummary/Export previously ran
-- the full check set and re-walked the error buffer up to 5x per user action
-- (errors/warnings/taints checks each re-collected counts, then BuildReport
-- and GetSummary each collected again). Check results themselves are NOT
-- cached (they embed live state); only the buffer counts are memoized,
-- bounded by captureVersion + the TTL below.
local SNAPSHOT_TTL = 0.25

---@return SSTDiagCounts
local function collectCaptureCounts()
    -- Bounded by BOTH version and TTL: version invalidates instantly on any
    -- capture-path mutation, and the TTL bounds staleness from mutations that
    -- bypass Record/Clear (direct D.errors edits by other code or tests), so
    -- counts can never lag indefinitely behind the buffer they summarize.
    local stamp = now()
    if countsCache ~= nil and countsCacheVersion == captureVersion
        and countsCacheAt >= 0 and (stamp - countsCacheAt) >= 0 and (stamp - countsCacheAt) < SNAPSHOT_TTL then
        return countsCache
    end
    local c = {
        sstErr = 0, extErr = 0, sstErrSig = 0,
        sstWarn = 0, extWarn = 0, sstWarnSig = 0,
        sstTaint = 0, extTaint = 0, sstTaintSig = 0,
        latestErr = nil, latestWarn = nil, latestTaint = nil,
    }
    ---@cast c SSTDiagCounts
    for _, entry in ipairs(D.errors) do
        local kind = entry.kind or entryKindForSource(entry.source)
        local n = entry.count or 1
        local isSst = (entry.attributed == true)
        if kind == "warning" then
            if isSst then
                c.sstWarn = c.sstWarn + n
                c.sstWarnSig = c.sstWarnSig + 1
            else
                c.extWarn = c.extWarn + n
            end
            if not c.latestWarn then c.latestWarn = entry end
        elseif kind == "taint" then
            if isSst then
                c.sstTaint = c.sstTaint + n
                c.sstTaintSig = c.sstTaintSig + 1
            else
                c.extTaint = c.extTaint + n
            end
            if not c.latestTaint then c.latestTaint = entry end
        else
            if isSst then
                c.sstErr = c.sstErr + n
                c.sstErrSig = c.sstErrSig + 1
            else
                c.extErr = c.extErr + n
            end
            if not c.latestErr then c.latestErr = entry end
        end
    end
    c.totalSst = c.sstErr + c.sstWarn + c.sstTaint
    c.totalExt = c.extErr + c.extWarn + c.extTaint
    c.totalWarn = c.sstWarn + c.extWarn
    c.totalTaint = c.sstTaint + c.extTaint
    c.totalErr = c.sstErr + c.extErr
    countsCache = c
    countsCacheVersion = captureVersion
    countsCacheAt = stamp
    return c
end

---@param entry SSTDiagEntry?
---@param maxLen number?
---@return string
local function shortSnippet(entry, maxLen)
    if not entry then return "" end
    local msg = firstLine(entry.message)
    local limit = maxLen or 72
    if #msg > limit then
        msg = msg:sub(1, limit - 3) .. "..."
    end
    return msg
end

addCheck("client", "client", function()
    local version, build, _, toc = nil, nil, nil, nil
    if type(GetBuildInfo) == "function" then
        local ok, v, b, _, t = pcall(GetBuildInfo)
        if ok then version, build, toc = v, b, t end
    end
    if not version then return "skip", "GetBuildInfo unavailable" end
    ---@type (fun():string)?
    local localeFn = rawget(_G, "GetLocale")
    local locale = type(localeFn) == "function" and select(2, pcall(localeFn)) or "?"
    ---@type number?
    local projId = rawget(_G, "WOW_PROJECT_ID")
    return "ok", string_format("%s.%s | %s | toc %s | family=%s sod=%s proj=%s locale=%s",
        tostring(version), tostring(build or "?"), projectName(), tostring(toc or "?"),
        tostring(ns.clientFamily or "?"), tostring(ns.isSoD == true),
        tostring(projId or "?"), tostring(locale or "?"))
end)

addCheck("addon", "addon", function()
    local version = getMetadata("Version")
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    local scale = (type(ns.GetGlobalScale) == "function" and ns.GetGlobalScale()) or (type(db) == "table" and db.globalScale) or 1
    local locked = (type(ns.AreBarsLocked) == "function" and ns.AreBarsLocked()) or (type(db) == "table" and db.locked == true)
    local minimal = type(db) == "table" and db.minimalMode == true
    local barW = ns.BAR_WIDTH or (type(db) == "table" and db.barWidth) or "?"
    local barH = ns.BAR_HEIGHT or (type(db) == "table" and db.barHeight) or "?"
    local pwrH = ns.POWER_BAR_HEIGHT or (type(db) == "table" and db.powerBarHeight) or "?"
    local detail = string_format("%s | db v%s | scale %.2f | lock=%s minimal=%s | bar %sx%s pwr=%s",
        tostring(version or "v?"),
        tostring(type(db) == "table" and db.version or "?"),
        tonumber(scale) or 1,
        tostring(locked == true),
        tostring(minimal),
        tostring(barW), tostring(barH), tostring(pwrH))
    if not version then return "warn", "version metadata unavailable | " .. detail end
    return "ok", detail
end)

addCheck("libs", "libs", function()
    ---@type LibStub?
    local libStub = rawget(_G, "LibStub")
    if libStub == nil then
        return "warn", "LibStub missing (glow disabled)"
    end
    ---@type boolean, table?, number?
    local ok, lib, minor = pcall(libStub, "LibCustomGlow-1.0", true)
    if not ok then return "warn", "LibStub lookup failed" end
    local libStubMinor = (type(libStub) == "table" and libStub.minor) or "?"
    if not lib then
        return "warn", "LibStub " .. tostring(libStubMinor) .. ", LCG missing (fallback)"
    end
    return "ok", string_format("LibStub %s | LCG %s", tostring(libStubMinor), tostring(minor or "?"))
end)

addCheck("db", "db", function()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if type(db) ~= "table" then return "fail", "SuperSwingTimerDB missing" end
    local current = ns.DB_CURRENT_VERSION
    local version = tonumber(db.version)
    if not current then return "warn", "DB_CURRENT_VERSION unavailable" end
    if version ~= current then
        return "warn", string_format("db v%s != current v%s", tostring(version), tostring(current))
    end
    return "ok", "v" .. tostring(version)
end)

addCheck("class", "class", function()
    local class = ns.playerClass
    if not class then return "fail", "player class not detected" end
    local cfg = ns.classConfig
    if type(cfg) ~= "table" then return "fail", class .. " has no class config" end
    local bars = 0
    for _, key in ipairs({ "mhBar", "ohBar", "rangedBar", "enemyBar" }) do
        if ns[key] then bars = bars + 1 end
    end
    local hooks = type(ns.OnUpdateHooks) == "table" and #ns.OnUpdateHooks or 0
    return "ok", string_format("%s | %d bars | %d hooks", class, bars, hooks)
end)

addCheck("aura", "aura", function()
    ---@type table?
    local cUnitAuras = rawget(_G, "C_UnitAuras")
    local modern = type(cUnitAuras) == "table" and type(cUnitAuras.GetAuraDataByIndex) == "function"
    local legacy = type(rawget(_G, "UnitAura")) == "function"
    if not modern and not legacy then return "fail", "no aura API available" end

    local path = modern and "C_UnitAuras" or "UnitAura"
    local elapsedMs = nil
    -- Safe to use the shared debugprofile timer here: this start/stop pair
    -- wraps only synchronous pcall'd API reads, so no other Lua (hooks or
    -- foreign addons) can interleave inside the window. The OnUpdate
    -- dispatcher cross-checks its samples (UI.lua RunHookGuarded) because
    -- hooks DO run arbitrary code inside their timed windows.
    if modern and cUnitAuras and type(debugprofilestart) == "function" and type(debugprofilestop) == "function" then
        local ok = pcall(debugprofilestart)
        if ok then
            for _ = 1, 10 do
                pcall(cUnitAuras.GetAuraDataByIndex, "player", 1, "HELPFUL")
            end
            local okStop, ms = pcall(debugprofilestop)
            if okStop and type(ms) == "number" then elapsedMs = ms / 10 end
        end
    end
    if elapsedMs then
        return "ok", string_format("%s | %.3f ms/scan", path, elapsedMs)
    end
    return "ok", path
end)

addCheck("secrets", "secrets", function()
    -- Report whether the client is handing the addon restricted values and
    -- whether the guard detects them. This is the in-game proof that the
    -- Forever gate is engaging instead of failing open.
    ---@type (fun(value: SSTLuaValue):boolean)?
    local probe = rawget(_G, "issecretvalue")
    if type(probe) ~= "function" then
        return "skip", "issecretvalue not exposed"
    end

    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    local buildFlag = "?"
    if type(cSecrets) == "table" and type(cSecrets.HasSecretRestrictions) == "function" then
        local ok, active = pcall(cSecrets.HasSecretRestrictions)
        if ok then buildFlag = tostring(active) end
    end

    local samples = {}
    ---@param label string
    ---@param fn fun():SSTLuaValue
    local function sample(label, fn)
        local ok, value = pcall(fn)
        if not ok then
            samples[#samples + 1] = label .. "=error"
        elseif ns.IsSecretValue(value) then
            samples[#samples + 1] = label .. "=secret"
        elseif value == nil then
            samples[#samples + 1] = label .. "=nil"
        else
            samples[#samples + 1] = label .. "=plain"
        end
    end

    ---@type (fun():secret<number>, secret<number>?)?
    local getRangedHaste = rawget(_G, "GetRangedHaste")
    if type(getRangedHaste) == "function" then
        sample("rangedHaste", function() return getRangedHaste() end)
    end
    ---@type (fun(unit: UnitToken):secret<number>, secret<number>?, secret<number>?)?
    local unitAttackSpeed = rawget(_G, "UnitAttackSpeed")
    if type(unitAttackSpeed) == "function" then
        sample("attackSpeed", function() return (select(2, unitAttackSpeed("player"))) end)
    end
    ---@type (fun(unitToken: UnitTokenPvPRestrictedForAddOns, powerType?: Enum.PowerType, unmodified?: boolean):secret<number>)?
    local unitPower = rawget(_G, "UnitPower")
    if type(unitPower) == "function" then
        sample("power", function() return unitPower("player") end)
    end

    local detail = string_format("restrictions=%s | %s", buildFlag, table_concat(samples, " "))
    ---@type table?
    local cSec = rawget(_G, "C_Secrets")
    local extra = {}
    if ns.CanAccessSecrets then
        extra[#extra + 1] = "canAccess=" .. tostring(ns.CanAccessSecrets())
    end
    if type(cSec) == "table" then
        if type(cSec.ShouldCooldownsBeSecret) == "function" then
            local ok, v = pcall(cSec.ShouldCooldownsBeSecret)
            if ok then extra[#extra + 1] = "cdSecret=" .. tostring(v) end
        end
        if type(cSec.ShouldAurasBeSecret) == "function" then
            local ok, v = pcall(cSec.ShouldAurasBeSecret)
            if ok then extra[#extra + 1] = "auraSecret=" .. tostring(v) end
        end
    end
    if #extra > 0 then
        detail = detail .. " | " .. table_concat(extra, " ")
    end
    if detail:find("=error", 1, true) then
        return "warn", detail
    end
    return "ok", detail
end)

addCheck("timers", "timers", function()
    local timers = ns.timers
    if type(timers) ~= "table" then
        return "warn", "ns.timers not initialized"
    end
    ---@param label string
    ---@param t table?
    local function fmtTimer(label, t)
        if type(t) ~= "table" then return label .. "=nil" end
        return string_format("%s=%s(%.2fs)", label, tostring(t.state or "?"), tonumber(t.duration) or 0)
    end
    local parts = {
        fmtTimer("MH", timers.mh),
        fmtTimer("OH", timers.oh),
        fmtTimer("Rng", timers.ranged),
        fmtTimer("En", timers.enemy),
        "combat=" .. tostring(ns.playerInCombat == true),
        "native=" .. tostring(type(ns.HasNativeSwingTimer) == "function" and ns.HasNativeSwingTimer() or false),
        "cleuRestricted=" .. tostring(type(ns.IsRestrictedCombatLog) == "function" and ns.IsRestrictedCombatLog() or false),
    }
    return "ok", table_concat(parts, " ")
end)

addCheck("auraGroup", "aura groups", function()
    if not ns.isForever then
        return "skip", "not a Forever client"
    end
    if type(ns.GetForeverAuraDiagnostics) ~= "function" then
        return "skip", "Forever module not loaded"
    end
    local d = ns.GetForeverAuraDiagnostics()
    if type(d) ~= "table" then
        return "fail", "no diagnostics"
    end
    local parts = {
        "native=" .. tostring(d.nativeActive),
        "buffContainer=" .. tostring(d.buffContainer),
        "debuffContainer=" .. tostring(d.debuffContainer),
        "stanceContainer=" .. tostring(d.stanceContainer),
        "stanceSlot=" .. tostring(d.stanceSlot),
        "shapeshiftIcon=" .. tostring(d.shapeshiftIcon),
        "buffFrames=" .. tostring(d.buffFrames),
        "debuffFrames=" .. tostring(d.debuffFrames),
        "buffIcon=" .. tostring(d.buffWidth) .. "x" .. tostring(d.buffHeight),
        "debuffIcon=" .. tostring(d.debuffWidth) .. "x" .. tostring(d.debuffHeight),
        "debuffRow=" .. tostring(d.debuffRow),
        "stanceIcon=" .. tostring(d.stanceIconSize),
        "buffSpells=" .. tostring(d.buffSpells),
        "debuffSpells=" .. tostring(d.debuffSpells),
        "stanceSpells=" .. tostring(d.stanceSpells),
        "auraSecret=" .. tostring(d.auraSecret),
        "attempts=" .. tostring(d.initAttempts),
    }
    if d.initError then
        parts[#parts + 1] = "err=" .. tostring(d.initError)
    end
    if type(ns.GetForeverAuraGlowCount) == "function" then
        parts[#parts + 1] = "glowCount=" .. tostring(ns.GetForeverAuraGlowCount())
    end
    -- Glow-state diagnostics: distinguishes "glow disabled" from "overlay
    -- registered but never animated" (missing duration object, restricted
    -- frame reads, missing curve, secret alpha).
    if d.glowHostShown ~= nil then
        parts[#parts + 1] = "glowHost=" .. tostring(d.glowHostShown)
        parts[#parts + 1] = "curve=" .. tostring(d.curveReady)
        parts[#parts + 1] = "glowAlphaMax=" .. tostring(d.glowAlphaMax)
        if d.glowAlphaSecret then
            parts[#parts + 1] = "glowAlphaSecret"
        end
        parts[#parts + 1] = "glowDurObj=" .. tostring(d.glowEntriesWithDurationObj) .. "/"
            .. tostring(ns.GetForeverAuraGlowCount() or 0)
    end
    -- Separate "glow is off" from "the rim never got built": a bare overlay
    -- frame carries alpha but no rim, which looks identical to a dead glow.
    if type(ns.GetForeverAuraGlowFailures) == "function" then
        local artFailures, updateFailures = ns.GetForeverAuraGlowFailures()
        if (artFailures or 0) > 0 or (updateFailures or 0) > 0 then
            parts[#parts + 1] = "glowFail=" .. tostring(artFailures) .. "/" .. tostring(updateFailures)
        end
    end
    if d.nativeActive then
        return "ok", table_concat(parts, " ")
    end
    return "warn", table_concat(parts, " ")
end)

addCheck("distance", "hunter range", function()
    if ns.playerClass ~= "HUNTER" then
        return "skip", "not a Hunter"
    end
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    local enabled = not (db and db.showHunterRangeHelper == false)
    ---@type table?
    local bar = ns.hunterRangeHelperBar
    local visible = false
    if bar and bar.GetAlpha then
        local ok, alpha = pcall(bar.GetAlpha, bar)
        if ok and not ns.IsSecretValue(alpha) and type(alpha) == "number" then
            visible = alpha > 0
        end
    end
    local band = nil
    if type(ns.GetHunterRangeState) == "function" then
        local ok, value = pcall(ns.GetHunterRangeState, false)
        if ok then
            band = value
        end
    end
    ---@type table?
    local cSwingTimer = rawget(_G, "C_SwingTimer")
    local swingRangeApi = type(cSwingTimer) == "table" and type(cSwingTimer.IsTargetWithinSwingRange) == "function"
    local detail = string_format(
        "enabled=%s visible=%s band=%s swingRangeApi=%s",
        tostring(enabled), tostring(visible), tostring(band), tostring(swingRangeApi))
    if not enabled or visible then
        return "ok", detail
    end
    return "warn", detail
end)

addCheck("maelstrom", "maelstrom", function()
    if not (ns.isForever and ns.playerClass == "SHAMAN") then
        return "skip", "not a Forever Shaman"
    end
    local readable505 = ns.IsSpellAuraReadable and ns.IsSpellAuraReadable(408505) or false
    local readable498 = ns.IsSpellAuraReadable and ns.IsSpellAuraReadable(408498) or false
    local data = ns.GetForeverMaelstromData and ns.GetForeverMaelstromData()
    local stacks = data and data.stacks or nil
    return "ok", string_format("aura505=%s aura498=%s stacks=%s mult=%s",
        tostring(readable505), tostring(readable498), tostring(stacks),
        ns.foreverMaelstromMultiplier and string_format("%.2f", ns.foreverMaelstromMultiplier) or "nil")
end)

addCheck("weave", "weave", function()
    if not (ns.isForever and ns.playerClass == "SHAMAN") then
        return "skip", "not a Forever Shaman"
    end
    local info = ns.GetWeaveDisplayInfo and ns.GetWeaveDisplayInfo()
    if type(info) ~= "table" then
        return "warn", "no active weave window (swing idle or assist disabled)"
    end
    return "ok", string_format("spell=%s cast=%.2f marker=%.2f safe=%s",
        tostring(info.spellAbbrev), info.castTime or 0, info.markerFraction or 0,
        tostring(info.safe))
end)

addCheck("ranged", "ranged", function()
    -- Which source is driving the Hunter ranged cycle: the native PLAYER_SWING
    -- event, the combat-log Auto Shot signal, or the Auto Shot cooldown.
    if ns.playerClass ~= "HUNTER" then
        return "skip", "not a Hunter"
    end
    local t = ns.timers and ns.timers.ranged
    if not t then
        return "fail", "ranged timer missing"
    end

    local currentTime = ns.GetAlignedTime()
    ---@param ts number?
    local function age(ts)
        if type(ts) ~= "number" then
            return "never"
        end
        if ts <= 0 then
            return "never"
        end
        return string_format("%.1fs", currentTime - ts)
    end

    local _, autoShotDuration = ns.GetAutoShotCooldown()
    local cleuRestricted = ns.IsRestrictedCombatLog and ns.IsRestrictedCombatLog() or false
    local parts = {
        string_format("state=%s", tostring(t.state)),
        string_format("dur=%.2f", t.duration or 0),
        string_format("lastSwing=%s", age(t.lastSwing)),
        string_format("repeat=%s", tostring(ns.hunterAutoRepeatActive == true)),
        string_format("cd=%s", autoShotDuration and string_format("%.2f", autoShotDuration) or "none"),
        string_format("swingEvent=%s", age(t.lastNativeStartAt)),
        string_format("cleuAutoShot=%s", age(ns.lastAutoShotCLEUAt)),
        string_format("cleuRestricted=%s", tostring(cleuRestricted)),
    }
    local swingStats = ns.swingSourceStats
    if type(swingStats) == "table" then
        parts[#parts + 1] = string_format("swingSrc=rej%d/fbk%d/keep%d",
            swingStats.payloadRejects or 0, swingStats.speedFallbacks or 0, swingStats.speedReadKeeps or 0)
    end
    return "ok", table_concat(parts, " ")
end)

addCheck("textures", "textures", function()
    if not ns.GetTextureSummaryText then
        return "skip", "texture summary helper unavailable"
    end
    local barTex = ns.GetBarTexture and ns.GetBarTexture() or nil
    local summary = ns.GetTextureSummaryText(barTex)
    if type(summary) ~= "string" or summary == "" then
        return "warn", "texture summary empty"
    end
    return "ok", summary
end)

addCheck("timing", "timing", function()
    local precise = type(GetTimePreciseSec) == "function"
    local aligned = ns.GetAlignedTime
    if type(aligned) ~= "function" then return "fail", "GetAlignedTime missing" end
    local okA, a = pcall(aligned)
    local okB, b = pcall(aligned)
    if not okA or not okB or type(a) ~= "number" or type(b) ~= "number" then
        return "fail", "aligned clock returned non-number"
    end
    if b < a then return "fail", "aligned clock moved backwards" end
    local latencyMs = math_floor((ns.cachedLatency or 0) * 1000 + 0.5)
    return "ok", string_format("%s | offset %.4f | latency %d ms",
        precise and "precise" or "GetTime", ns.preciseClockOffset or 0, latencyMs)
end)

addCheck("events", "events", function()
    ---@type table?
    local frame = ns.eventFrame
    if not frame or type(frame.IsEventRegistered) ~= "function" then
        return "skip", "event frame not exposed"
    end
    -- PLAYER_SWING and CLEU are independent capabilities: a client can expose
    -- the native swing timer and still keep a readable combat log, so report
    -- each registration separately instead of treating them as exclusive.
    local required = {
        "PLAYER_TARGET_CHANGED",
        "PLAYER_REGEN_DISABLED",
        "PLAYER_REGEN_ENABLED",
    }
    if ns.HasNativeSwingTimer and ns.HasNativeSwingTimer() then
        required[#required + 1] = "PLAYER_SWING"
    end
    if not (ns.IsRestrictedCombatLog and ns.IsRestrictedCombatLog()) then
        required[#required + 1] = "COMBAT_LOG_EVENT_UNFILTERED"
    end
    local missing = {}
    for _, event in ipairs(required) do
        if not frame:IsEventRegistered(event) then
            missing[#missing + 1] = event
        end
    end
    if #missing > 0 then
        return "fail", "missing " .. table_concat(missing, ", ")
    end
    ---@type (fun():function)?
    local getHandler = rawget(_G, "geterrorhandler")
    local okErr, curErr = false, nil
    if type(getHandler) == "function" then
        okErr, curErr = pcall(getHandler)
    end
    local hookState = (okErr and D.wrapper and curErr == D.wrapper) and "top"
        or (D.installed and "chained/overridden" or "unhooked")
    local optEvents = {}
    for _, ev in ipairs({ "PLAYER_SWING", "COMBAT_LOG_EVENT_UNFILTERED", "SPELL_UPDATE_COOLDOWN", "UNIT_SPELLCAST_SUCCEEDED" }) do
        if frame:IsEventRegistered(ev) then
            optEvents[#optEvents + 1] = ev
        end
    end
    return "ok", string_format("%d/%d core | errHook=%s | opt=%d", #required, #required, hookState, #optEvents)
end)

addCheck("render", "render", function()
    ---@type table?
    local frame = ns.eventFrame
    local loopOn = frame and type(frame.GetScript) == "function" and frame:GetScript("OnUpdate") ~= nil
    local active = type(ns.HasActiveTimers) == "function" and ns.HasActiveTimers() or false
    local hooks = type(ns.OnUpdateHooks) == "table" and #ns.OnUpdateHooks or 0
    local detail = string_format("loop %s | active %s | %d hooks",
        loopOn and "ON" or "off", active and "yes" or "no", hooks)
    if loopOn and not active then
        return "warn", detail .. " | loop on while idle"
    end
    return "ok", detail
end)

addCheck("cooldownHud", "cooldownHud", function()
    if type(ns.GetCooldownHUDState) ~= "function" then
        return "skip", "Cooldown HUD not loaded"
    end
    ---@type SSTSavedDB
    local db = rawget(_G, "SuperSwingTimerDB") or {}
    if db.showCooldownHud == false then
        return "skip", "disabled in config"
    end
    ---@type table
    local st = ns.GetCooldownHUDState()
    if not st.initialized then
        return "warn", "container not initialized yet"
    end
    local mode = db.cooldownHudAnchorMode or "below_power"
    local iconSz = (db.cooldownHudIconSize ~= nil) and db.cooldownHudIconSize or 25
    local iconSp = (db.cooldownHudIconSpacing ~= nil) and db.cooldownHudIconSpacing or 0
    local yGap = (db.cooldownHudGap ~= nil) and db.cooldownHudGap or 4
    local knownLabels = {}
    if type(st.knownEntries) == "table" then
        local cap = math.min(#st.knownEntries, 6)
        for i = 1, cap do
            ---@type table?
            local entry = st.knownEntries[i]
            if type(entry) == "table" then
                knownLabels[#knownLabels + 1] = tostring(entry.name or entry.key or entry.spellID or "?")
            end
        end
        if #st.knownEntries > cap then
            knownLabels[#knownLabels + 1] = "+" .. tostring(#st.knownEntries - cap) .. " more"
        end
    end
    local knownText = (#knownLabels > 0) and (" [" .. table_concat(knownLabels, ", ") .. "]") or ""
    return "ok", string_format(
        "known=%d%s | visible=%d | %sx%s gap=%s yGap=%s | mode=%s (%s) | ready=%s hideOoc=%s glow=%ss | secret=%s ticker=%s",
        tonumber(st.knownCount) or 0,
        knownText,
        tonumber(st.visibleCount) or 0,
        tostring(iconSz), tostring(iconSz), tostring(iconSp), tostring(yGap),
        tostring(mode),
        tostring(st.lastAnchorSig or "none"),
        tostring(db.cooldownHudShowReady ~= false),
        tostring(db.cooldownHudHideOoc == true),
        tostring(db.cooldownHudGlowSeconds or 5),
        st.secretMode and "yes" or "no",
        st.tickerActive and "on" or "idle")
end)

addCheck("perf", "perf", function()
    -- pcall's second result is typed as the error message (string), so every
    -- value read out of it must be coerced with tonumber before arithmetic.
    local fps = nil
    if type(GetFramerate) == "function" then
        local ok, value = pcall(GetFramerate)
        if ok then fps = tonumber(value) end
    end
    local memKb = nil
    if type(UpdateAddOnMemoryUsage) == "function" and type(GetAddOnMemoryUsage) == "function" then
        pcall(UpdateAddOnMemoryUsage)
        local ok, value = pcall(GetAddOnMemoryUsage, D.addonName)
        if ok then memKb = tonumber(value) end
    end
    local cpuMs = nil
    if type(UpdateAddOnCPUUsage) == "function" and type(GetAddOnCPUUsage) == "function" then
        pcall(UpdateAddOnCPUUsage)
        local ok, value = pcall(GetAddOnCPUUsage, D.addonName)
        if ok then cpuMs = tonumber(value) end
    end
    local parts = {}
    if fps then parts[#parts + 1] = string_format("fps %d", math_floor(fps + 0.5)) end
    if memKb then parts[#parts + 1] = string_format("mem %d KB", math_floor(memKb + 0.5)) end
    if cpuMs and cpuMs > 0 then
        parts[#parts + 1] = string_format("cpu %.2f ms", cpuMs)
    elseif type(UpdateAddOnCPUUsage) == "function" and type(GetAddOnCPUUsage) == "function" then
        -- 0 from GetAddOnCPUUsage means the client has script profiling off:
        -- unknown, not free. Never present it as a measured zero.
        parts[#parts + 1] = "cpu unknown (script profiling off)"
    end
    if #parts == 0 then return "skip", "performance APIs unavailable" end
    return "ok", table_concat(parts, " | ")
end)

addCheck("glow", "glow", function()
    local glow = ns.Glow
    if type(glow) ~= "table" then return "warn", "glow adapter missing" end
    if not glow.available then
        return "warn", "LibCustomGlow unavailable (fallback active)"
    end
    local required = {
        "ProcGlow_Start", "ProcGlow_Stop",
        "AutoCastGlow_Start", "AutoCastGlow_Stop",
        "ButtonGlow_Start", "ButtonGlow_Stop",
    }
    for _, name in ipairs(required) do
        if type(glow.lib and glow.lib[name]) ~= "function" then
            return "warn", "LibCustomGlow missing " .. name
        end
    end
    if glow.lastError then
        return "warn", "last glow error: " .. tostring(glow.lastError):sub(1, 80)
    end
    return "ok", "LibCustomGlow " .. tostring(glow.minor or "?")
end)

addCheck("sod", "sod", function()
    ---@type table?
    local tracked = rawget(ns, "SOD_TRACKED_SPELLS")
    if not tracked then return "warn", "SoD module not loaded" end
    if ns.isSoD == true then return "ok", "loaded (active season)" end
    return "ok", "loaded (inactive season)"
end)

addCheck("slash", "slash", function()
    ---@type table?
    local list = rawget(_G, "SlashCmdList")
    if type(list) ~= "table" then
        return "fail", "slash handler missing"
    end
    if type(list["SUPERSWINGTIMER"]) ~= "function" then
        return "fail", "slash handler missing"
    end
    return "ok", "/sst /super /superswingtimer /swang"
end)

addCheck("errors", "errors", function()
    local c = collectCaptureCounts()
    if c.sstErr > 0 then
        return "fail", string_format("%d SST (%d sig)%s | latest: %s",
            c.sstErr, c.sstErrSig,
            c.extErr > 0 and (" + " .. tostring(c.extErr) .. " ext") or "",
            shortSnippet(c.latestErr, 72))
    end
    if c.extErr > 0 then
        return "warn", string_format("0 SST | %d external | latest: %s",
            c.extErr, shortSnippet(c.latestErr, 72))
    end
    return "ok", "0 Lua errors captured"
end)

addCheck("warnings", "warnings", function()
    local c = collectCaptureCounts()
    if c.sstWarn > 0 then
        return "warn", string_format("%d SST (%d sig)%s | latest: %s",
            c.sstWarn, c.sstWarnSig,
            c.extWarn > 0 and (" + " .. tostring(c.extWarn) .. " ext") or "",
            shortSnippet(c.latestWarn, 72))
    end
    if c.extWarn > 0 then
        return "warn", string_format("0 SST | %d external | latest: %s",
            c.extWarn, shortSnippet(c.latestWarn, 72))
    end
    return "ok", "0 LUA_WARNING captured"
end)

addCheck("taints", "taints", function()
    local c = collectCaptureCounts()
    if c.sstTaint > 0 then
        return "fail", string_format("%d SST blocked/forbidden | latest: %s",
            c.sstTaint, shortSnippet(c.latestTaint, 72))
    end
    if c.extTaint > 0 then
        return "warn", string_format("0 SST | %d external blocked/forbidden | latest: %s",
            c.extTaint, shortSnippet(c.latestTaint, 72))
    end
    return "ok", "0 ADDON_ACTION_BLOCKED/FORBIDDEN"
end)

---@return SSTDiagCheck[]
local function runChecks()
    -- Deliberately NOT cached across calls: check results embed live state
    -- (timers, casting, combat, target, profiling) that changes with no
    -- capture in between. Within one user action the counts memo above still
    -- dedupes the buffer walks; re-running checks per report is the honest
    -- cost of a current answer.
    local results = {}
    for _, check in ipairs(CHECKS) do
        local ok, status, detail = pcall(check.run)
        if not ok then
            status, detail = "fail", "check crashed: " .. tostring(status)
        end
        results[#results + 1] = {
            id = check.id,
            label = check.label,
            status = status or "skip",
            detail = detail or "",
        }
    end
    return results
end

---@param check SSTDiagCheck
---@return string
local function formatCheck(check)
    return string_format("%s %-12s %s", STATUS_TAG[check.status] or STATUS_TAG.skip,
        check.label or check.id or "?", check.detail or "")
end

---@param results SSTDiagCheck[]
---@return integer, integer, integer, integer
local function countCheckStatuses(results)
    local okCount, warnCount, failCount, skipCount = 0, 0, 0, 0
    for _, check in ipairs(results) do
        if check.status == "ok" then
            okCount = okCount + 1
        elseif check.status == "warn" then
            warnCount = warnCount + 1
        elseif check.status == "fail" then
            failCount = failCount + 1
        else
            skipCount = skipCount + 1
        end
    end
    return okCount, warnCount, failCount, skipCount
end

---@param results SSTDiagCheck[]
---@param counts SSTDiagCounts
---@return string
local function summaryLine(results, counts)
    ---@type table<string, SSTDiagCheck>
    local byId = {}
    for _, check in ipairs(results) do byId[check.id] = check end

    local okCount, warnCount, failCount = countCheckStatuses(results)
    local parts = {
        string_format("checks %d ok/%d warn/%d fail", okCount, warnCount, failCount),
        string_format("err %d warn %d taint %d", counts.totalErr, counts.totalWarn, counts.totalTaint),
    }
    local class = byId["class"]
    if class and class.status == "ok" then
        parts[#parts + 1] = string_match(class.detail, "^%S+") or class.detail
    end
    local perf = byId.perf
    if perf and perf.status == "ok" then parts[#parts + 1] = perf.detail end
    local render = byId.render
    if render and render.detail then
        local loop = string_match(render.detail, "loop (%S+)") or "?"
        parts[#parts + 1] = "loop " .. loop
    end
    local worst = {}
    for _, check in ipairs(results) do
        if check.status == "fail" then
            worst[#worst + 1] = check.id
        elseif check.status == "warn" then
            worst[#worst + 1] = check.id .. "?"
        end
    end
    if #worst > 0 then
        parts[#parts + 1] = "worst: " .. table_concat(worst, ",")
    end
    return table_concat(parts, "  |  ")
end

---@param entry SSTDiagEntry
---@param showExternal boolean?
---@return string
local function errorLine(entry, showExternal)
    local when = tonumber(entry.lastSeen) or 0
    local age = math.max(0, now() - when)
    local ageText = age < 60 and string_format("%ds", math_floor(age + 0.5))
        or string_format("%dm", math_floor(age / 60 + 0.5))
    local kind = entry.kind or entryKindForSource(entry.source)
    local kindBadge = formatKindTag(kind, true)
    local ownerTag = ""
    if showExternal then
        ownerTag = entry.attributed
            and (COLORS.accent .. "[SST]" .. COLORS.reset .. " ")
            or (COLORS.info .. "[ext]" .. COLORS.reset .. " ")
    elseif not entry.attributed then
        ownerTag = COLORS.info .. "[external]" .. COLORS.reset .. " "
    end
    local message = firstLine(entry.message)
    if #message > 160 then
        message = message:sub(1, 157) .. "..."
    end
    return string_format("%s %sx%d  %s  (%s ago)", kindBadge, ownerTag,
        entry.count, message, ageText)
end

--- Build the diagnostic report as text.
-- @param mode (string|nil) "compact" | "full" | "errors"
-- @return (string) report text, (table) lines
---@param e SSTDiagTraceEntry
---@return string
local function formatTraceLine(e)
    local age = math.max(0, now() - (tonumber(e.t) or 0))
    local ageText = age < 60 and string_format("%.0fs ago", age)
        or string_format("%.0fm ago", age / 60)
    return string_format("%s [%s] %s (%s)", tostring(e.kind), tostring(e.source), tostring(e.message), ageText)
end

--- Print the trace ring tail (oldest first). Default 20 entries.
---@param n integer?
function D.RunTrace(n)
    n = tonumber(n) or 20
    if n < 1 then n = 20 end
    if n > D.maxTrace then n = D.maxTrace end
    D.Print(string_format("trace (%d/%d)", math.min(n, #D.trace), #D.trace))
    local ring = D.trace
    for i = math.max(1, #ring - n + 1), #ring do
        print("  " .. formatTraceLine(ring[i]))
    end
    if #ring == 0 then
        print("  " .. COLORS.info .. "trace empty" .. COLORS.reset)
    end
end

---@param mode string?
---@return string report, string[] lines
function D.BuildReport(mode)
    mode = mode or "compact"
    local results = runChecks()
    local counts = collectCaptureCounts()
    local lines = {}

    ---@param line string
    local function push(line) lines[#lines + 1] = line end

    push(string_format("%sSST diag%s  %s  |  %s  |  family %s", COLORS.accent, COLORS.reset,
        tostring(addonVersion()), clientHeader(), tostring(ns.clientFamily or "?")))
    push(summaryLine(results, counts))

    if mode == "errors" then
        push(string_format("Totals: %d SST err / %d ext err  |  %d warn  |  %d taint  (buffer %d/%d)",
            counts.sstErr, counts.extErr, counts.totalWarn, counts.totalTaint, #D.errors, D.maxErrors))
        if #D.errors == 0 then
            push(STATUS_TAG.ok .. " captures    0 errors, 0 warnings, 0 taint blocks captured")
        else
            for _, entry in ipairs(D.errors) do
                push(errorLine(entry, true) .. " [src=" .. tostring(entry.source or "lua") .. "]")
                if entry.context and #entry.context > 0 then
                    push("    " .. COLORS.info .. "before:" .. COLORS.reset)
                    for _, ce in ipairs(entry.context) do
                        push("      " .. formatTraceLine(ce))
                    end
                end
                if entry.stack and entry.stack ~= "" then
                    for stackLine in tostring(entry.stack):gmatch("[^\n]+") do
                        push("    " .. COLORS.info .. stackLine .. COLORS.reset)
                    end
                end
            end
        end
        return table_concat(lines, "\n"), lines
    end

    if mode == "compact" then
        local baseline = { client = true, addon = true, timers = true, cooldownHud = true, secrets = true }
        local hidden = 0
        local shown = 0
        for _, check in ipairs(results) do
            local isIssue = (check.status ~= "ok" and check.status ~= "skip")
            if isIssue or baseline[check.id] then
                if not isIssue and shown >= 10 then
                    hidden = hidden + 1
                else
                    push(formatCheck(check))
                    shown = shown + 1
                end
            else
                hidden = hidden + 1
            end
        end
        if hidden > 0 then
            push(COLORS.info .. string_format("... %d other healthy/skipped check(s) (use /sst diag full)", hidden) .. COLORS.reset)
        end
    else
        for _, check in ipairs(results) do
            push(formatCheck(check))
        end
    end

    if #D.errors > 0 then
        local limit = (mode == "full") and 10 or 5
        if mode == "full" then
            push(COLORS.accent .. string_format("--- Captured Issues (%d unique / %d total) ---", #D.errors, D.errorTotal or 0) .. COLORS.reset)
        end
        for index = 1, math.min(limit, #D.errors) do
            local entry = D.errors[index]
            push(errorLine(entry, true))
            if mode == "full" and entry.stack and entry.stack ~= "" then
                local topFrame = string_match(tostring(entry.stack), "^%s*([^\n]+)")
                if topFrame then
                    push("    " .. COLORS.info .. topFrame .. COLORS.reset)
                end
            end
        end
        if #D.errors > limit then
            push(COLORS.info .. string_format("... %d more signature(s) (use /sst diag errors)",
                #D.errors - limit) .. COLORS.reset)
        end
    elseif mode == "full" then
        push(COLORS.info .. "--- Captured Issues: none (0 errors, 0 warnings, 0 taint blocks) ---" .. COLORS.reset)
    end

    if mode == "full" then
        local profState = (D.profile and D.profile.active) and "ACTIVE" or "Idle"
        push(COLORS.info .. string_format("hooks %d | buffer %d/%d | db current v%s | profiler %s",
            type(ns.OnUpdateHooks) == "table" and #ns.OnUpdateHooks or 0,
            #D.errors, D.maxErrors, tostring(ns.DB_CURRENT_VERSION or "?"), profState) .. COLORS.reset)
    end

    if mode == "full" then
        push(COLORS.accent .. string_format("--- Trace (last %d/%d) ---", math.min(10, #D.trace), #D.trace) .. COLORS.reset)
        local ring = D.trace
        for i = math.max(1, #ring - 9), #ring do
            push("  " .. formatTraceLine(ring[i]))
        end
        if #ring == 0 then
            push("  " .. COLORS.info .. "trace empty" .. COLORS.reset)
        end
    end

    push(COLORS.info .. "/sst diag full | errors | export | clear | test | profile [sec] | trace [n] | ui" .. COLORS.reset)
    return table_concat(lines, "\n"), lines
end

---@param message SSTLuaValue
function D.Print(message)
    print(COLORS.accent .. "SST|r " .. tostring(message))
end

---@param mode string?
function D.Run(mode)
    if D.EnsureInstalled then pcall(D.EnsureInstalled) end
    local text = D.BuildReport(mode)
    print(text)
end

function D.Clear()
    D.errors = {}
    D.errorTotal = 0
    D.errorUnique = 0
    D.lastErrorAt = nil
    D._errorHintShown = nil
    D._chatAlertCount = 0
    D._loadReported = nil
    D._activeErrorMessage = nil
    D.trace = {}
    captureVersion = captureVersion + 1
end

--- Strip WoW color escape sequences so diagnostic reports paste cleanly
--  into Markdown, GitHub issues, or Discord.
--  @param text (string)
--  @return (string)
---@param text string?
---@return string
function D.StripColors(text)
    if type(text) ~= "string" then
        return tostring(text or "")
    end
    local cleaned = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    return cleaned
end

--- Summarize live diagnostic checks and captured errors for the Dashboard UI.
--  @return (table) summary with status ("ok"|"warn"|"fail"), counts, and results
---@return table
function D.GetSummary()
    if D.EnsureInstalled then pcall(D.EnsureInstalled) end
    local results = runChecks()
    local okCount, warnCount, failCount, skipCount = countCheckStatuses(results)
    local c = collectCaptureCounts()
    local status = "ok"
    if failCount > 0 or c.sstErr > 0 or c.sstTaint > 0 then
        status = "fail"
    elseif warnCount > 0 or c.totalWarn > 0 or c.totalExt > 0 or c.totalTaint > 0 then
        status = "warn"
    end
    local client = projectName()
    return {
        status = status,
        okCount = okCount,
        warnCount = warnCount,
        failCount = failCount,
        skipCount = skipCount,
        sstErrors = c.sstErr,
        externalErrors = c.totalExt,
        sstWarnings = c.sstWarn,
        sstTaints = c.sstTaint,
        luaWarnings = c.totalWarn,
        taintCount = c.totalTaint,
        warningCount = warnCount + c.totalWarn,
        errorUnique = #D.errors,
        errorTotal = D.errorTotal or 0,
        client = client,
        clientLabel = client,
        family = ns.clientFamily or "?",
        profiling = (D.profile ~= nil and D.profile.active == true),
        version = addonVersion(),
        results = results,
    }
end

--- Build a plain-text Markdown diagnostic report with WoW color codes removed.
--  @return (string)
---@return string
function D.BuildMarkdownExport()
    local full = D.StripColors(D.BuildReport("full"))
    local errs = D.StripColors(D.BuildReport("errors"))
    return "## SuperSwingTimer Diagnostic Bundle\n```text\n" .. full .. "\n\n" .. errs .. "\n```"
end

-- ============================================================
-- Self-test probes
-- ============================================================
---@return integer passed, integer failed, string report
function D.RunTests()
    local probes = {
        {
            name = "clock",
            run = function()
                return type(ns.GetAlignedTime) == "function" and type(ns.GetAlignedTime()) == "number"
            end,
        },
        {
            name = "spell",
            run = function()
                return type(ns.GetSpellInfo) == "function" and ns.GetSpellInfo(75) ~= nil
            end,
        },
        {
            name = "aura",
            run = function()
                if type(ns.UnitAura) ~= "function" then return false end
                ns.UnitAura("player", 1, "HELPFUL")
                return true
            end,
        },
        {
            name = "metadata",
            run = function()
                return getMetadata("Version") ~= nil
            end,
        },
        {
            name = "glow",
            run = function()
                if not (ns.Glow and ns.Glow.available) then return true end
                if type(CreateFrame) ~= "function" or not UIParent then return false end
                ns.Glow.lastError = nil
                local probe = CreateFrame("Frame", nil, UIParent)
                if not probe then return false end
                probe:SetSize(40, 40)
                ns.Glow.SetBar(probe, "selftest", true, { 1, 1, 1, 1 }, "proc")
                ns.Glow.SetBar(probe, "selftest", false)
                probe:Hide()
                return ns.Glow.lastError == nil
            end,
        },
    }

    local passed, failed = 0, 0
    local reportLines = {}
    D.Print("self-test")
    reportLines[#reportLines + 1] = string_format("%sSST Self-Test Probes%s (%s  |  %s)",
        COLORS.accent, COLORS.reset, tostring(addonVersion()), clientHeader())
    for _, probe in ipairs(probes) do
        local ok, result = pcall(probe.run)
        if ok and result then
            passed = passed + 1
            local line = string_format("  %s %s", STATUS_TAG.ok, probe.name)
            print(line)
            reportLines[#reportLines + 1] = line
        else
            failed = failed + 1
            local line = string_format("  %s %s  %s", STATUS_TAG.fail, probe.name,
                tostring(not ok and result or "returned false"))
            print(line)
            reportLines[#reportLines + 1] = line
        end
    end
    local summary = string_format("  %s %d passed, %d failed",
        failed == 0 and STATUS_TAG.ok or STATUS_TAG.warn, passed, failed)
    print(summary)
    reportLines[#reportLines + 1] = summary
    return passed, failed, table_concat(reportLines, "\n")
end

-- ============================================================
-- Export (copyable EditBox; no file I/O)
-- ============================================================
---@param text string
function D.ShowExport(text)
    if type(CreateFrame) ~= "function" or not UIParent then
        print(text)
        return
    end

    ---@type SSTDiagExportFrame?
    local frame = D.exportFrame or rawget(_G, "SuperSwingTimerDiagExportFrame")
    if not frame then
        ---@type Frame
        local created = CreateFrame("Frame", "SuperSwingTimerDiagExportFrame", UIParent)
        ---@cast created SSTDiagExportFrame
        frame = created
        frame:SetSize(660, 440)
        frame:SetPoint("CENTER")
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        frame:SetToplevel(true)
        frame:SetClampedToScreen(true)
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)

        local background = frame:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints()
        background:SetColorTexture(0.04, 0.04, 0.04, 0.96)

        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOP", frame, "TOP", 0, -12)
        title:SetText("SuperSwingTimer diagnostic report")

        local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        hint:SetPoint("TOP", title, "BOTTOM", 0, -6)
        hint:SetText("Ctrl+A, then Ctrl+C to copy")

        local editBox = CreateFrame("EditBox", nil, frame)
        ---@cast editBox EditBox
        editBox:SetMultiLine(true)
        editBox:SetSize(620, 350)
        editBox:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -58)
        editBox:SetAutoFocus(false)
        editBox:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
        editBox:SetText(text)
        frame.editBox = editBox

        local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
        ---@cast close Button
        close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
        frame:SetScript("OnShow", function(self)
            self.editBox:SetFocus()
            self.editBox:HighlightText()
        end)
        D.exportFrame = frame
    else
        frame.editBox:SetText(text)
    end

    frame:Show()
    frame.editBox:SetFocus()
    frame.editBox:HighlightText()
end

function D.Export()
    local full = D.BuildReport("full")
    local errors = D.BuildReport("errors")
    local text = full .. "\n\n" .. errors
    D.ShowExport(text)
end

-- ============================================================
-- Profiler (opt-in, explicit /sst diag profile)
-- ============================================================
local PROFILE_DEFAULT_SECONDS = 10

---@param seconds number?
function D.StartProfile(seconds)
    seconds = tonumber(seconds) or PROFILE_DEFAULT_SECONDS
    if seconds <= 0 then seconds = PROFILE_DEFAULT_SECONDS end
    local startedAt = now()
    D.profile = {
        active = true,
        startedAt = startedAt,
        endsAt = startedAt + seconds,
        seconds = seconds,
        frames = 0,
        hooks = {},
    }
    D.Trace("profile", "diag", "profile start " .. tostring(seconds) .. "s")
    D.Print(string_format("profiling for %ds... type /sst diag profile again to stop early",
        math_floor(seconds + 0.5)))
    -- Guarantee the profile ends even when the render loop is idle and
    -- TickProfile never runs. startedAt prevents an older timer from
    -- stopping a newer profile.
    if type(C_Timer) == "table" and type(C_Timer.After) == "function" then
        C_Timer.After(seconds, function()
            local profile = D.profile
            if profile and profile.active and profile.startedAt == startedAt then
                D.StopProfile()
            end
        end)
    end
end

function D.StopProfile()
    ---@type SSTDiagProfile?
    local profile = D.profile
    if not profile or not profile.active then return end
    profile.active = false

    local rows = {}
    local skippedRows = {}
    for index, stats in pairs(profile.hooks) do
        if stats.count > 0 or (stats.skipped or 0) > 0 then
            local name = stats.name
            if not name or name == "" then
                -- The dispatcher keys samples by hook INDEX; names are keyed
                -- by hook FUNCTION. Resolve the name at report time so a
                -- late-named hook still prints its label instead of hook#N.
                local hooks = ns.OnUpdateHooks
                ---@type function?
                local hookFn = type(hooks) == "table" and hooks[index] or nil
                ---@type string?
                local byFn = hookFn and ns.OnUpdateHookNames and ns.OnUpdateHookNames[hookFn] or nil
                name = byFn or ("hook#" .. tostring(index))
            end
            local row = {
                index = index,
                name = name,
                total = stats.total,
                count = stats.count,
                max = stats.max,
                skipped = stats.skipped or 0,
            }
            if stats.count > 0 then
                rows[#rows + 1] = row
            else
                -- Never sampled (skipped every frame): still report it.
                skippedRows[#skippedRows + 1] = row
            end
        end
    end
    table.sort(rows, function(a, b) return a.total > b.total end)

    local totalMs = 0
    for _, row in ipairs(rows) do totalMs = totalMs + row.total end

    -- Actual elapsed window (TickProfile may stop early, C_Timer may stop
    -- late): derive it from the stamps so per-second rates are honest.
    local elapsed = tonumber(profile.seconds) or 0
    if type(profile.startedAt) == "number" and profile.endedAt == nil then
        profile.endedAt = now()
    end
    if type(profile.startedAt) == "number" and type(profile.endedAt) == "number" then
        local span = profile.endedAt - profile.startedAt
        if span > 0 then elapsed = span end
    end
    if elapsed <= 0 then elapsed = 1 end

    D.Trace("profile", "diag", "profile stop " .. tostring(profile.frames) .. " frames")
    D.Print(string_format("profile %.1fs | %d frames | %.2f ms total | %.2f ms/s",
        elapsed, profile.frames, totalMs, totalMs / elapsed))
    for index = 1, math.min(#rows, 8) do
        local row = rows[index]
        local share = totalMs > 0 and (row.total / totalMs * 100) or 0
        local perSec = row.total / elapsed
        local avg = row.count > 0 and (row.total / row.count) or 0
        -- Share of the frame budget (16.67ms @60fps): the number that
        -- actually matters for "is this hook expensive?".
        local budgetPct = row.total / (elapsed * 1000) * 100
        local line = string_format("  %-14s %6.3f ms/call %5.1f%% tot | %5.2f ms/s (%4.1f%% budget) max %.3f",
            tostring(row.name):sub(1, 14), avg, share, perSec, budgetPct, row.max)
        if row.skipped and row.skipped > 0 then
            line = line .. string_format(" | %d skipped", row.skipped)
        end
        print(line)
    end
    for _, row in ipairs(skippedRows) do
        print(string_format("  %-14s %d skipped (never sampled)",
            tostring(row.name):sub(1, 14), row.skipped))
    end
    if #rows == 0 and #skippedRows == 0 then
        print("  " .. STATUS_TAG.info .. " no samples captured")
    end
    if profile.frames == 0 then
        print("  " .. COLORS.warn .. "warning: 0 frames ticked — profile ran while the render loop was idle/blocked; swing a target and retry" .. COLORS.reset)
    end
    print("  " .. COLORS.info .. "tip: run /sst diag profile while actively swinging" .. COLORS.reset)
end

---@param index integer
---@param ms number
---@param name string?
function D.RecordHookTime(index, ms, name)
    local profile = D.profile
    if not profile or not profile.active then return end
    if type(index) ~= "number" then return end
    local msNum = tonumber(ms)
    if msNum == nil or msNum < 0 then return end
    local stats = profile.hooks[index]
    if not stats then
        stats = { total = 0, count = 0, max = 0, name = name, skipped = 0 }
        profile.hooks[index] = stats
    end
    if name and name ~= "" and not stats.name then stats.name = name end
    stats.total = stats.total + msNum
    stats.count = stats.count + 1
    if msNum > stats.max then stats.max = msNum end
end

--- Record one frame where a hook was NOT sampled (e.g. quarantined by the
--- dispatcher guard). Kept separate from timing samples so a quarantined
--- hook shows up in the report as "skipped" instead of vanishing silently.
---@param index integer
---@param name string?
function D.RecordHookSkipped(index, name)
    local profile = D.profile
    if not profile or not profile.active then return end
    if type(index) ~= "number" then return end
    local stats = profile.hooks[index]
    if not stats then
        stats = { total = 0, count = 0, max = 0, name = name, skipped = 0 }
        profile.hooks[index] = stats
    end
    if name and name ~= "" and not stats.name then stats.name = name end
    stats.skipped = (stats.skipped or 0) + 1
end

---@return boolean
function D.TickProfile()
    local profile = D.profile
    if not profile or not profile.active then return false end
    profile.frames = profile.frames + 1
    -- Stamp the actual stop time so StopProfile's elapsed span is honest
    -- (TickProfile fires per render frame; C_Timer may fire late).
    if now() >= profile.endsAt then
        profile.endedAt = now()
        D.StopProfile()
        return false
    end
    return true
end

---@param seconds number?
function D.ToggleProfile(seconds)
    if D.profile and D.profile.active then
        D.StopProfile()
    else
        D.StartProfile(seconds)
    end
end

-- ============================================================
-- Slash integration
-- ============================================================
local function handleSlashInner(text)
    text = tostring(text or ""):lower()
    text = string_match(text, "^%s*(.-)%s*$") or text

    if text == "diag" then
        D.Run("compact")
        return true
    end

    local sub = string_match(text, "^diag%s+(.+)$")
    if not sub then return false end

    sub = string_match(sub, "^%s*(.-)%s*$") or sub
    if sub == "full" then
        D.Run("full")
    elseif sub == "errors" or sub == "warnings" or sub == "warns" or sub == "taint" or sub == "taints" then
        D.Run("errors")
    elseif sub == "export" then
        D.Export()
    elseif sub == "clear" then
        D.Clear()
        D.Print("error buffer cleared.")
    elseif sub == "test" then
        D.RunTests()
    elseif sub == "trace" then
        D.RunTrace()
    elseif string_match(sub, "^trace%s+%d+$") then
        D.RunTrace(tonumber(string_match(sub, "(%d+)")))
    elseif sub == "profile" then
        D.ToggleProfile()
    elseif string_match(sub, "^profile%s+%d+$") then
        local seconds = tonumber(string_match(sub, "(%d+)"))
        D.StartProfile(seconds)
    elseif sub == "ui" or sub == "open" then
        if ns.ShowDashboard then
            ns.ShowDashboard("diagnostics")
        else
            D.Run("full")
        end
    elseif sub == "help" then
        D.Print("/sst diag [full|errors|export|clear|test|profile [sec]|trace [n]|ui]")
    else
        D.Print("usage: /sst diag [full|errors|export|clear|test|profile [sec]|trace [n]|ui]")
    end
    return true
end

--- Handle the "diag" branch of the /sst command.
-- Returns true when the message was consumed.
---@param message string?
---@return boolean
function D.HandleSlash(message)
    local ok, handled = pcall(handleSlashInner, message)
    if not ok then
        pcall(D.Record, handled, safeStack(3), "diag")
        D.Print(COLORS.fail .. "diag error:" .. COLORS.reset .. " " .. tostring(handled))
        return true
    end
    return handled == true
end

--- Register a minimal /sst fallback at load so diagnostics remain reachable
-- even if a later SuperSwingTimer file fails. The main file replaces this
-- handler with the full command dispatcher once it loads.
function D.RegisterSlashFallback()
    if D.fallbackSlashRegistered then return end
    if type(SlashCmdList) ~= "table" then return end
    ---@cast SlashCmdList table
    _G.SLASH_SUPERSWINGTIMER1 = "/sst"
    _G.SLASH_SUPERSWINGTIMER2 = "/super"
    _G.SLASH_SUPERSWINGTIMER3 = "/superswingtimer"
    _G.SLASH_SUPERSWINGTIMER4 = "/swang"
    _G.SLASH_SUPERSWINGTIMER5 = "/stt"
    ---@param message string?
    local function onSlash(message)
        if D.HandleSlash(message) then return end
        D.Print("still initializing. Try |cffffffff/sst diag|r.")
    end
    ---@type table
    local slashList = SlashCmdList
    slashList["SUPERSWINGTIMER"] = onSlash
    D.fallbackSlashRegistered = true
end

-- ============================================================
-- Event capture: warnings and tainted/blocked actions
-- ============================================================
---@type Frame?
local eventFrame
---@return Frame?
local function ensureEventFrame()
    if eventFrame then return eventFrame end
    if type(CreateFrame) ~= "function" or not UIParent then return nil end
    ---@type Frame?
    local cached = rawget(_G, "SuperSwingTimerDiagFrame")
    eventFrame = cached
    if not eventFrame then
        eventFrame = CreateFrame("Frame", "SuperSwingTimerDiagFrame", UIParent)
    end
    for _, ev in ipairs({
        "LUA_WARNING",
        "ADDON_ACTION_BLOCKED",
        "ADDON_ACTION_FORBIDDEN",
        "PLAYER_ENTERING_WORLD",
    }) do
        pcall(eventFrame.RegisterEvent, eventFrame, ev)
    end
    ---@param _ Frame
    ---@param event string
    ---@param ... SSTLuaValue
    local function onDiagEvent(_, event, ...)
        if event == "LUA_WARNING" then
            ---@type SSTLuaValue, SSTLuaValue
            local arg1, arg2 = ...
            ---@type SSTLuaValue
            local warning = (arg2 ~= nil and tostring(arg2) ~= "") and arg2 or arg1
            pcall(D.Record, warning, safeStack(3), "warning")
        elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
            ---@type SSTLuaValue, SSTLuaValue, SSTLuaValue
            local arg1, arg2, arg3 = ...
            ---@type SSTLuaValue, SSTLuaValue
            local culprit, action = arg1, arg2
            if type(arg1) == "boolean" and arg2 ~= nil then
                culprit, action = arg2, arg3
            end
            local text = string_format("%s: %s (%s)", tostring(event), tostring(action), tostring(culprit))
            pcall(D.Record, text, safeStack(3), "taint")
        elseif event == "PLAYER_ENTERING_WORLD" then
            D.EnsureInstalled()
            if not D._loadReported then
                D._loadReported = true
                local c = collectCaptureCounts()
                if c.totalSst > 0 then
                    D.Print(string_format(
                        "%d SST issue(s) captured since load (%d err, %d warn, %d taint). Type |cffffffff/sst diag errors|r.",
                        c.totalSst, c.sstErr, c.sstWarn, c.sstTaint))
                end
            end
            if D._glowRefresh then D._glowRefresh() end
        end
    end
    eventFrame:SetScript("OnEvent", onDiagEvent)
    return eventFrame
end

-- ============================================================
-- Boot
-- ============================================================
D.Install()
D.RegisterSlashFallback()
ensureEventFrame()

return D
