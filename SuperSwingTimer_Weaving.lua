local _, ns = ...

local math_max = math.max
local math_min = math.min
---@type fun():number
local GetTimePreciseSec = rawget(_G, "GetTimePreciseSec")
---@type fun():number
local GetTime = rawget(_G, "GetTime")
---@type fun():number, number, number, number
local GetNetStats = rawget(_G, "GetNetStats")
---@type fun(unit: UnitToken):secret<number>
local UnitSpellHaste = rawget(_G, "UnitSpellHaste")
---@type fun():number
local GetSpellHaste = rawget(_G, "GetSpellHaste")
---@type fun(unit: UnitTokenPvPRestrictedForAddOns):secret<string>, secret<string>, secret<number>, secret<number>, secret<number>, boolean, secret<string>, secret<boolean>?, secret<number>, number?, number
local UnitCastingInfo = rawget(_G, "UnitCastingInfo")
---@type fun(unit: UnitTokenPvPRestrictedForAddOns):secret<string>, secret<string>, secret<number>, secret<number>, secret<number>, boolean, secret<boolean>?, secret<number>, boolean, number, number?
local UnitChannelInfo = rawget(_G, "UnitChannelInfo")
---@type fun(spellID: number, isPet?: boolean):boolean
local IsSpellKnownOrOverridesKnown = rawget(_G, "IsSpellKnownOrOverridesKnown")
---@type fun(spellID: number, isPet?: boolean):boolean
local IsSpellKnown = rawget(_G, "IsSpellKnown")
---@type fun(spellID: number):boolean
local IsPlayerSpell = rawget(_G, "IsPlayerSpell")

---@class SSTWeaveSpellGroup
---@field abbrev string
---@field label string
---@field ids number[]
---@field castTime number?

---@class SSTWeaveSpellInfo
---@field spellId number
---@field spellName string?
---@field iconTexture (number|string)?
---@field castTime number
---@field abbrev string
---@field label string

---@class SSTWeaveState
---@field spellCatalogDirty boolean?
---@field trackedSpellCatalog SSTWeaveSpellInfo[]
---@field trackedSpellLookup table<number|string, SSTWeaveSpellInfo>
---@field trackedSpellNameLookup table<string, SSTWeaveSpellInfo>?
---@field defaultSpellId number?
---@field currentSpellId number?
---@field lastSpellId number?
---@field currentSpellName string?
---@field isCasting boolean?
---@field spellCastTime number?
---@field baseSpellCastTime number?
---@field spellExpirationTime number?
---@field castStartTime number?
---@field castStartSwingFraction number?
---@field castSwingStart number?
---@field castSwingDuration number?
---@field spellHaste number?
---@field cachedLatency number?

---@return number
local function GetClock()
	if ns.GetAlignedTime then
		return ns.GetAlignedTime()
	end
	if GetTimePreciseSec then
		return GetTimePreciseSec()
	end
	return GetTime()
end

GetClock()

-- Forever uses its own secret-safe reader (ns.GetForeverPlayerAura, defined in
-- SuperSwingTimer_Forever.lua). Every other client keeps its existing reader
-- unchanged.
---@param spellID number
---@return table?
local function GetPlayerBuffAura(spellID)
	if (ns.IsForeverClient and ns.IsForeverClient() or ns.isForever) and ns.GetForeverPlayerAura then
		return ns.GetForeverPlayerAura(spellID)
	end
	if ns.isSoD and ns.GetSoDAuraData then
		return ns.GetSoDAuraData("player", spellID, "HELPFUL")
	end
	return nil
end

local function GetLatencySeconds()
	if ns.cachedLatency and ns.cachedLatency > 0 then
		return ns.cachedLatency
	end
	if type(GetNetStats) == "function" then
		local _, _, homeLatency, worldLatency = GetNetStats()
		local latencyMs = (worldLatency and worldLatency > 0) and worldLatency or homeLatency or 0
		return math_max(latencyMs / 1000, 0)
	end
	return 0
end

local function GetSpellHastePercent()
	if type(UnitSpellHaste) == "function" then
		-- Restricted stats return a secret value; treat it as "unknown" (0)
		-- instead of doing arithmetic on it.
		local haste = ns.SafeNumber(UnitSpellHaste("player")) or 0
		return math_max(haste, 0)
	end

	if type(GetSpellHaste) == "function" then
		local haste = ns.SafeNumber(GetSpellHaste()) or 0
		return math_max(haste, 0)
	end

	return 0
end

local function GetLiveSpellHasteMultiplier()
	local spellHaste = GetSpellHastePercent()
	local hasteMultiplier = 1 + (math_max(spellHaste, 0) / 100)

	-- Check active player buffs in case API returns 0 (e.g. Classic Era / SoD)
	-- Bloodlust (2825) / Heroism (32182): +30% haste (multiplier 1.30)
	-- Berserking (20554, 26285): 10% - 30%
	local isForever = (ns.IsForeverClient and ns.IsForeverClient()) or (ns.isForever == true)
	local useSoD = (ns.isSoD == true) and not isForever
	local buffHasteMult = 1.0
	if type(ns.UnitBuff) == "function" or isForever or useSoD then
		local bl = false
		if isForever or useSoD then
			bl = (GetPlayerBuffAura(2825) ~= nil) or (GetPlayerBuffAura(32182) ~= nil)
		end

		local berserk = false
		if type(ns.UnitBuff) == "function" then
			local idx = 1
			while idx <= 40 do
				local name, _, _, _, _, _, _, _, _, _, sId = ns.UnitBuff("player", idx)
				if not name then break end
				if not bl and (sId == 2825 or sId == 32182 or name == "Bloodlust" or name == "Heroism") then
					bl = true
				end
				if not berserk and (sId == 20554 or sId == 26285 or sId == 26284 or name == "Berserking") then
					berserk = true
				end
				if bl and berserk then
					break
				end
				idx = idx + 1
			end
		end
		if bl then
			buffHasteMult = buffHasteMult * 1.30
		end
		if berserk then
			buffHasteMult = buffHasteMult * 1.10
		end
	end

	return math_max(hasteMultiplier, buffHasteMult)
end

-- Cast time in milliseconds via direct probes. ns.GetSpellInfo's 4th slot is
-- powerCost on the legacy tuple and castTime (seconds) on the C_Spell-backed
-- tuple, so it can never be read as castTimeMs (the shipped weave math did).
---@param spellId number
---@return number?
local function GetSpellCastTimeMs(spellId)
	---@type (fun(spell: number|string):string, string, number, number, number, number, number, number)?
	local legacyFn = rawget(_G, "GetSpellInfo")
	if type(legacyFn) == "function" then
		local ok, _, _, _, _, _, _, castTimeMs = pcall(legacyFn, spellId)
		if ok then
			local ms = ns.SafeNumber(castTimeMs)
			if ms ~= nil and ms >= 0 then
				return ms
			end
		end
	end
	---@type table?
	local cSpell = rawget(_G, "C_Spell")
	---@type (fun(spell: number|string):{ castTime: number? })?
	local cFn = type(cSpell) == "table" and cSpell.GetSpellInfo or nil
	if type(cFn) == "function" then
		local ok, info = pcall(cFn, spellId)
		if ok and type(info) == "table" then
			local ct = ns.SafeNumber(info.castTime)
			if ct ~= nil and ct >= 0 then
				return ct > 20 and ct or ct * 1000
			end
		end
	end
	return nil
end

---@param spellInfo SSTWeaveSpellInfo?
---@return number?
local function GetEffectiveSpellCastTime(spellInfo)
	if not spellInfo then
		return nil
	end

	local baseCastTime = tonumber(spellInfo.castTime) or 0
	local liveCastTime = baseCastTime
	-- Resolved only by a positive catalog cast time or a live probe hit;
	-- instant-cast buffs below still return a hard 0.0.
	local resolved = baseCastTime > 0

	-- Query current spell time directly via GetSpellInfo
	if spellInfo.spellId then
		local castTimeMs = GetSpellCastTimeMs(spellInfo.spellId)
		if castTimeMs ~= nil then
			liveCastTime = castTimeMs / 1000
			resolved = true
		end
	end

	local isForever = (ns.IsForeverClient and ns.IsForeverClient()) or (ns.isForever == true)
	local useSoD = (ns.isSoD == true) and not isForever
	-- Check for instant-cast buffs
	if type(ns.UnitBuff) == "function" or isForever or useSoD then
		-- Nature's Swiftness (16188): next Nature spell is instant
		local nsBuff = false
		if isForever or useSoD then
			nsBuff = (GetPlayerBuffAura(16188) ~= nil)
		end
		if not nsBuff and type(ns.UnitBuff) == "function" then
			local idx = 1
			while idx <= 40 do
				local name, _, _, _, _, _, _, _, _, _, sId = ns.UnitBuff("player", idx)
				if not name then break end
				if sId == 16188 or name == "Nature's Swiftness" then
					nsBuff = true
					break
				end
				idx = idx + 1
			end
		end
		if nsBuff then
			return 0.0
		end

		-- Elemental Mastery (16166): next Fire/Frost/Nature damage spell is instant
		local isDamageSpell = (spellInfo.abbrev == "LB" or spellInfo.abbrev == "CL")
		if isDamageSpell then
			local emBuff = false
			if isForever or useSoD then
				emBuff = (GetPlayerBuffAura(16166) ~= nil)
			end
			if not emBuff and type(ns.UnitBuff) == "function" then
				local idx = 1
				while idx <= 40 do
					local name, _, _, _, _, _, _, _, _, _, sId = ns.UnitBuff("player", idx)
					if not name then break end
					if sId == 16166 or name == "Elemental Mastery" then
						emBuff = true
						break
					end
					idx = idx + 1
				end
			end
			if emBuff then
				return 0.0
			end
		end

		-- Power Surge (415100): Chain Lightning / Lava Burst / Healing Wave instant
		local isPowerSurgeSpell = (spellInfo.abbrev == "CL" or spellInfo.abbrev == "HW" or spellInfo.abbrev == "LHW" or spellInfo.abbrev == "CH")
		if isPowerSurgeSpell then
			local psBuff = false
			if isForever or useSoD then
				psBuff = (GetPlayerBuffAura(415100) ~= nil)
			end
			if not psBuff and type(ns.UnitBuff) == "function" then
				local idx = 1
				while idx <= 40 do
					local name, _, _, _, _, _, _, _, _, _, sId = ns.UnitBuff("player", idx)
					if not name then break end
					if sId == 415100 or name == "Power Surge" then
						psBuff = true
						break
					end
					idx = idx + 1
				end
			end
			if psBuff then
				return 0.0
			end
		end
	end

	-- Maelstrom Weapon.
	-- Forever: the read, stack clamp and cast-time multiplier all live in
	-- SuperSwingTimer_Forever.lua (ns.ForeverMaelstromMultiplier). This path
	-- does not call any other client's aura module.
	-- Every other client: existing path unchanged.
	local maelstromMult = 1.0
	if isForever and ns.ForeverMaelstromMultiplier then
		maelstromMult = ns.ForeverMaelstromMultiplier(spellInfo.abbrev)
	elseif useSoD or type(ns.UnitBuff) == "function" then
		local mswData = (useSoD and ns.GetSoDAuraData and ns.GetSoDAuraData("player", 408505, "HELPFUL"))
		if mswData then
			-- Unknown stack count (secret or absent) must not invent a 20%
			-- reduction: leave the multiplier at 1.0 for this tick.
			local count = ns.SafeNumber(mswData.count)
			if count ~= nil then
				local stacks = math_max(0, math_min(count, 5))
				maelstromMult = math_max(1.0 - (0.20 * stacks), 0.0)
				ns.maelstromStacks = stacks
				ns.maelstromCastTimeMultiplier = maelstromMult
			else
				ns.maelstromStacks = 0
				ns.maelstromCastTimeMultiplier = 1.0
			end
		elseif type(ns.UnitBuff) == "function" then
			local idx = 1
			local found = false
			while idx <= 40 do
				local name, _, _, count, _, _, _, _, _, _, sId = ns.UnitBuff("player", idx)
				if not name then break end
				if sId == 408505 or name == "Maelstrom Weapon" then
					found = true
					local stacks = math_max(1, math_min(count or 1, 5))
					maelstromMult = math_max(1.0 - (0.20 * stacks), 0.0)
					ns.maelstromStacks = stacks
					ns.maelstromCastTimeMultiplier = maelstromMult
					break
				end
				idx = idx + 1
			end
			if not found and ns.isSoD and (ns.maelstromStacks or 0) > 0 then
				ns.maelstromStacks = 0
				ns.maelstromCastTimeMultiplier = 1.0
			end
		end
	end
	-- Legacy fallback, unchanged for every non-Forever client.
	if not ns.isForever and maelstromMult == 1.0 and ns.maelstromCastTimeMultiplier ~= nil then
		maelstromMult = ns.maelstromCastTimeMultiplier
	end

	-- If Maelstrom is 5 stacks, it's instant cast (0 cast time)
	if maelstromMult <= 0 then
		return 0.0
	end

	-- Unresolved cast time (no positive catalog time, no live probe):
	-- nil, so callers hide markers instead of treating the cast as free.
	if not resolved then
		return nil
	end

	local hasteMult = GetLiveSpellHasteMultiplier()

	-- If GetSpellInfo already reduced cast time below base, apply any unapplied Maelstrom multiplier
	if liveCastTime < baseCastTime and baseCastTime > 0 then
		if maelstromMult < 1.0 and liveCastTime > 0 then
			return math_max(0, liveCastTime * maelstromMult)
		end
		return math_max(0, liveCastTime)
	end

	return math_max(0, (liveCastTime / hasteMult) * maelstromMult)
end
ns.GetEffectiveSpellCastTime = GetEffectiveSpellCastTime
ns.GetLiveSpellHasteMultiplier = GetLiveSpellHasteMultiplier
ns.GetLatencySeconds = GetLatencySeconds

---@param group SSTWeaveSpellGroup
---@return SSTWeaveSpellInfo?
local function ResolveSpellInfo(group)
	local hasKnownCheck =
		type(IsSpellKnownOrOverridesKnown) == "function"
		or type(IsSpellKnown) == "function"
		or type(IsPlayerSpell) == "function"

	-- A secret boolean must never be compared: treat any secret read as
	-- "probe unavailable" (nil) and fall through to the next probe.
	---@param probeFn (fun(spellID: number, isPet?: boolean):boolean)?
	---@param spellId number
	---@return boolean?
	local function ReadKnown(probeFn, spellId)
		if type(probeFn) ~= "function" then
			return nil
		end
		local ok, known = pcall(probeFn, spellId)
		if not ok or known == nil then
			return nil
		end
		if ns.IsSecretValue and ns.IsSecretValue(known) then
			return nil
		end
		return known == true
	end

	---@param spellId number
	---@return boolean
	local function IsKnownSpellRank(spellId)
		local known = ReadKnown(IsSpellKnownOrOverridesKnown, spellId)
		if known ~= nil then
			return known
		end

		known = ReadKnown(IsSpellKnown, spellId)
		if known ~= nil then
			return known
		end

		known = ReadKnown(IsPlayerSpell, spellId)
		if known ~= nil then
			return known
		end

		return false
	end

	-- Rank lists in constants are low -> high. Iterate backward so weave tracking
	-- locks to the highest known rank for leveling profiles.
	for idx = #group.ids, 1, -1 do
		local spellId = group.ids[idx]
		if (not hasKnownCheck) or IsKnownSpellRank(spellId) then
			local spellName, spellIcon = nil, nil
			local castTime = GetSpellCastTimeMs(spellId)
			if ns.GetSpellInfo then
				local spellInfo = { ns.GetSpellInfo(spellId) }
				spellName = spellInfo[1]
				spellIcon = spellInfo[3]
			end
			-- Data-driven fallback for families that carry a base cast time
			-- (the Forever table does; the shared table does not).
			if (not castTime or castTime <= 0) and group.castTime then
				castTime = group.castTime * 1000
			end
			if spellName and castTime and castTime > 0 then
				return {
					spellId = spellId,
					spellName = spellName,
					iconTexture = spellIcon,
					castTime = castTime / 1000,
					abbrev = group.abbrev,
					label = group.label,
				}
			end
		end
	end
end

local function GetNextSwingExpiration()
	local timer = ns.timers and ns.timers.mh
	if timer and timer.state == "swinging" and timer.duration > 0 then
		return timer.lastSwing + timer.duration
	end

	return nil
end

local weaveDisplayColor = { r = 0.8, g = 0.8, b = 0.8, a = 1 }
local weaveDisplayResult = {}

---@param spellInfo SSTWeaveSpellInfo?
---@param safe boolean?
---@return SSTColor
local function GetSpellFamilyColor(spellInfo, safe)
	local baseColor
	if spellInfo and spellInfo.abbrev and ns.WEAVE_SPELL_FAMILY_COLORS then
		baseColor = (ns.GetWeaveFamilyColor and ns.GetWeaveFamilyColor(spellInfo.abbrev)) or (ns.WEAVE_SPELL_FAMILY_COLORS and ns.WEAVE_SPELL_FAMILY_COLORS[spellInfo.abbrev])
	end
	baseColor = baseColor or { r = 0.8, g = 0.8, b = 0.8, a = 1 }

	weaveDisplayColor.r = baseColor.r or 0.8
	weaveDisplayColor.g = baseColor.g or 0.8
	weaveDisplayColor.b = baseColor.b or 0.8
	weaveDisplayColor.a = safe == false and 0.65 or (baseColor.a or 1)

	return weaveDisplayColor
end

ns.weaveState = ns.weaveState or {
	spellCatalogDirty = true,
	trackedSpellCatalog = {},
	trackedSpellLookup = {},
	defaultSpellId = nil,
	currentSpellId = nil,
	lastSpellId = nil,
	isCasting = false,
	spellCastTime = 0,
	baseSpellCastTime = 0,
	spellExpirationTime = nil,
	castStartTime = nil,
	castStartSwingFraction = nil,
	castSwingStart = nil,
	castSwingDuration = nil,
	spellHaste = 0,
	cachedLatency = 0,
}

function ns.RebuildWeaveSpellCatalog()
	local state = ns.weaveState
	if not state then
		return
	end

	state.trackedSpellCatalog = {}
	state.trackedSpellLookup = {}
	state.trackedSpellNameLookup = {}  -- name → spellInfo for Classic TBC events
	state.defaultSpellId = nil

	-- Forever uses its own verified rank list; every other client keeps the
	-- existing family table unchanged.
	local groups = (ns.isForever and ns.FOREVER_WEAVE_SPELL_GROUPS) or ns.WEAVE_SPELL_GROUPS or {}
	for _, group in ipairs(groups) do
		local familyEnabled = true
		if ns.GetWeaveFamilyEnabled then
			familyEnabled = ns.GetWeaveFamilyEnabled(group.abbrev)
		end

		local info = nil
		if familyEnabled then
			info = ResolveSpellInfo(group)
		end
		if familyEnabled and info then
			state.trackedSpellCatalog[#state.trackedSpellCatalog + 1] = info
			state.trackedSpellLookup[info.spellId] = info
			-- Also index by localized spell name for Classic events that deliver names not IDs
			if info.spellName then
				state.trackedSpellNameLookup[info.spellName] = info
			end
			if not state.defaultSpellId then
				state.defaultSpellId = info.spellId
			end
		end
	end

	state.spellCatalogDirty = false
end

--- Initialize the weave state and rebuild the spell catalog.
--  Must be called once during addon load after ns.DB_DEFAULTS is ready.
--  @return (nil)
function ns.InitWeaving()
	if not ns.weaveState then
		return
	end

	ns.RebuildWeaveSpellCatalog()
	ns.weaveState.cachedLatency = GetLatencySeconds()
	ns.weaveState.spellHaste = GetSpellHastePercent()
end

function ns.RefreshWeavingState()
	local state = ns.weaveState
	if not state then
		return
	end

	state.cachedLatency = GetLatencySeconds()
	state.spellHaste = GetSpellHastePercent()

	if state.spellCatalogDirty then
		ns.RebuildWeaveSpellCatalog()
	end
end

---@param spellValue number|string?
---@return SSTWeaveSpellInfo?
local function GetTrackedSpellInfo(spellValue)
	local state = ns.weaveState
	if not state or not spellValue then
		return nil
	end
	-- Try numeric ID first (CLEU path), then localized name (Classic spellcast events)
	return state.trackedSpellLookup[spellValue]
		or (state.trackedSpellNameLookup and state.trackedSpellNameLookup[spellValue])
end

---@return SSTWeaveSpellInfo?
local function GetDefaultSpellInfo()
	local state = ns.weaveState
	if not state then
		return nil
	end

	if state.currentSpellId then
		local current = GetTrackedSpellInfo(state.currentSpellId)
		if current then
			return current
		end
	end

	if state.lastSpellId then
		local last = GetTrackedSpellInfo(state.lastSpellId)
		if last then
			return last
		end
	end

	if state.defaultSpellId then
		return GetTrackedSpellInfo(state.defaultSpellId)
	end

	return state.trackedSpellCatalog[1]
end

---@param value SSTLuaValue
---@return number
local function ClampFraction(value)
	if type(value) ~= "number" then
		return 0
	end

	return math_max(0, math_min(value, 1))
end

---@return number?, number?
local function GetLivePlayerCastTiming()
	if type(UnitCastingInfo) == "function" then
		local _, _, _, startTimeMs, endTimeMs = ns.Scrub(UnitCastingInfo("player"))
		if type(startTimeMs) == "number" and type(endTimeMs) == "number" and endTimeMs > startTimeMs then
			return startTimeMs / 1000, endTimeMs / 1000
		end
	end

	if type(UnitChannelInfo) == "function" then
		local _, _, _, startTimeMs, endTimeMs = ns.Scrub(UnitChannelInfo("player"))
		if type(startTimeMs) == "number" and type(endTimeMs) == "number" and endTimeMs > startTimeMs then
			return startTimeMs / 1000, endTimeMs / 1000
		end
	end

	return nil, nil
end

---@param state SSTWeaveState?
---@param spellInfo SSTWeaveSpellInfo?
local function CaptureWeaveCastTiming(state, spellInfo)
	if not state or not spellInfo then
		return
	end

	local now = GetClock()
	local startTime, endTime = GetLivePlayerCastTiming()

	local castStartTime = startTime or now
	state.castStartTime = castStartTime
	state.baseSpellCastTime = math_max(spellInfo.castTime or 0, 0)

	if type(endTime) == "number" and endTime > castStartTime then
		state.spellExpirationTime = endTime
	else
		local effectiveCastTime = GetEffectiveSpellCastTime(spellInfo)
		state.spellExpirationTime = type(effectiveCastTime) == "number"
			and (castStartTime + effectiveCastTime) or nil
	end

	---@type { state: string?, duration: number?, lastSwing: number }?
	local timer = ns.timers and ns.timers.mh
	if timer and timer.state == "swinging" and timer.duration and timer.duration > 0 then
		-- Hold the swing anchor for the whole cast: after a swing rollover the
		-- live lastSwing belongs to the NEXT swing, and recomputing against it
		-- made the projected impact go negative (spark jumped back to 0).
		-- Anchor once per cast: DELAYED recaptures must not move the anchor
		-- to a later swing mid-cast.
		if state.castSwingStart == nil then
			state.castSwingStart = timer.lastSwing
		end
		if state.castSwingDuration == nil then
			state.castSwingDuration = timer.duration
		end
		if state.castStartSwingFraction == nil then
			state.castStartSwingFraction = ClampFraction((castStartTime - state.castSwingStart) / state.castSwingDuration)
		end
	else
		state.castStartSwingFraction = nil
		state.castSwingStart = nil
		state.castSwingDuration = nil
	end
end

---@param spellInfo SSTWeaveSpellInfo?
---@return table?
local function BuildDisplayInfo(spellInfo)
	if not spellInfo then
		return nil
	end

	local state = ns.weaveState
	---@type { state: string?, duration: number?, lastSwing: number }?
	local timer = ns.timers and ns.timers.mh
	if not timer or timer.state ~= "swinging" or not timer.duration or timer.duration <= 0 then
		return nil
	end

	local nextSwingExpiration = GetNextSwingExpiration()
	if not nextSwingExpiration then
		return nil
	end

	local now = GetClock()
	local latency = state.cachedLatency or GetLatencySeconds()
	local effectiveCastTime = GetEffectiveSpellCastTime(spellInfo)
	local isCasting = state.isCasting and state.currentSpellId == spellInfo.spellId
	local castStartTime = type(state.castStartTime) == "number" and state.castStartTime or nil
	local castElapsed = castStartTime and math_max(now - castStartTime, 0) or 0
	local castRemaining = effectiveCastTime
	local liveCastDuration = nil

	if isCasting then
		local liveCastStart, liveCastEnd = GetLivePlayerCastTiming()
		if liveCastStart and liveCastEnd and liveCastEnd > liveCastStart then
			castStartTime = liveCastStart
			state.castStartTime = castStartTime
			castElapsed = math_max(now - castStartTime, 0)
			castRemaining = math_max(liveCastEnd - now, 0)
			liveCastDuration = math_max(liveCastEnd - liveCastStart, 0)
			effectiveCastTime = liveCastDuration
		elseif type(state.baseSpellCastTime) == "number" and state.baseSpellCastTime > 0
			and type(effectiveCastTime) == "number" then
			castRemaining = math_max(effectiveCastTime - castElapsed, 0)
		elseif type(state.spellExpirationTime) == "number" then
			castRemaining = math_max(0, state.spellExpirationTime - now)
		else
			castRemaining = nil
		end
	end

	local safeStartIn = type(effectiveCastTime) == "number"
		and (nextSwingExpiration - now - latency - effectiveCastTime) or nil
	local clipAmount = type(castRemaining) == "number"
		and math_max(0, (now + latency + castRemaining) - nextSwingExpiration) or nil
	local safe = nil
	if type(safeStartIn) == "number" and type(clipAmount) == "number" then
		safe = safeStartIn > 0 and clipAmount <= 0
	end
	local castProgress = 0
	if isCasting then
		local progressDuration = liveCastDuration or effectiveCastTime
		if progressDuration and progressDuration > 0 then
			castProgress = ClampFraction(castElapsed / progressDuration)
		end
	end

	-- Unresolved cast time (unknown rank, secret data) has no honest marker
	-- position: hide it instead of drawing at the swing end as if it were free.
	local markerFraction = nil
	if type(effectiveCastTime) == "number" and timer.duration and timer.duration > 0 then
		markerFraction = ClampFraction((timer.duration - (effectiveCastTime + latency)) / timer.duration)
	end
	local currentSwingFraction = ClampFraction((now - timer.lastSwing) / timer.duration)
	-- While a cast is in flight, both ends of the projection use the anchor
	-- captured at cast start: the live swing may already have rolled over.
	local anchorStart = state.castSwingStart
	local anchorDuration = state.castSwingDuration
	---@type number
	local projAnchorStart = timer.lastSwing
	---@type number
	local projAnchorDuration = timer.duration
	if isCasting and type(anchorStart) == "number"
		and type(anchorDuration) == "number" and anchorDuration > 0 then
		---@cast anchorStart number
		---@cast anchorDuration number
		projAnchorStart = anchorStart
		projAnchorDuration = anchorDuration
		currentSwingFraction = ClampFraction((now - anchorStart) / anchorDuration)
	end
	local projectedImpactFraction = nil
	if type(castRemaining) == "number" then
		projectedImpactFraction = ClampFraction(((now + castRemaining + latency)
			- projAnchorStart) / projAnchorDuration)
	end
	local castStartSwingFraction = state.castStartSwingFraction
	if castStartSwingFraction == nil and type(state.castStartTime) == "number" then
		castStartSwingFraction = ClampFraction((state.castStartTime - timer.lastSwing) / timer.duration)
	end

	local sparkFraction = nil
	if isCasting and type(projectedImpactFraction) == "number" then
		local liveStartFraction = castStartSwingFraction or currentSwingFraction
		sparkFraction = ClampFraction(liveStartFraction + ((projectedImpactFraction - liveStartFraction) * castProgress))
	end

	local color = GetSpellFamilyColor(spellInfo, safe)

	-- Spark color: Shaman class color if cast before breakpoint (safe, won't clip),
	-- bright red if cast after breakpoint (will clip MH swing)
	local isClipped = (type(clipAmount) == "number" and clipAmount > 0)
		or (markerFraction ~= nil and castStartSwingFraction and castStartSwingFraction > markerFraction)
	local shamanClassColor = (ns.GetPlayerClassColor and ns.GetPlayerClassColor())
		or (rawget(_G, "RAID_CLASS_COLORS") and rawget(_G, "RAID_CLASS_COLORS")["SHAMAN"])
		or { r = 0.0, g = 0.44, b = 0.87, a = 1.0 }
	local redColor = { r = 1.0, g = 0.15, b = 0.15, a = 1.0 }
	local sparkColor = isClipped and redColor or shamanClassColor

	weaveDisplayResult.spellId = spellInfo.spellId
	weaveDisplayResult.spellName = spellInfo.spellName
	weaveDisplayResult.iconTexture = spellInfo.iconTexture
	weaveDisplayResult.spellAbbrev = spellInfo.abbrev
	weaveDisplayResult.castTime = effectiveCastTime
	weaveDisplayResult.baseSpellCastTime = state.baseSpellCastTime
	weaveDisplayResult.castRemaining = castRemaining
	weaveDisplayResult.castProgress = castProgress
	weaveDisplayResult.castElapsed = castElapsed
	weaveDisplayResult.latency = latency
	weaveDisplayResult.nextSwingExpiration = nextSwingExpiration
	weaveDisplayResult.safeStartIn = safeStartIn
	weaveDisplayResult.clipAmount = clipAmount
	weaveDisplayResult.safe = safe
	weaveDisplayResult.isCasting = isCasting
	weaveDisplayResult.markerFraction = markerFraction
	weaveDisplayResult.currentSwingFraction = currentSwingFraction
	weaveDisplayResult.castStartSwingFraction = castStartSwingFraction
	weaveDisplayResult.projectedImpactFraction = projectedImpactFraction
	weaveDisplayResult.sparkFraction = sparkFraction
	weaveDisplayResult.color = color
	weaveDisplayResult.sparkColor = sparkColor
	return weaveDisplayResult
end

--- Get the current weave display info for Shaman class.
--  Returns nil for non-Shaman or when weave assist is disabled.
---@return table?
function ns.GetWeaveDisplayInfo()
	if ns.playerClass ~= "SHAMAN" then
		return nil
	end

	if SuperSwingTimerDB and SuperSwingTimerDB.showWeaveAssist == false then
		return nil
	end

	ns.RefreshWeavingState()
	local state = ns.weaveState
	local spellInfo = GetTrackedSpellInfo(state.currentSpellId) or GetTrackedSpellInfo(state.lastSpellId) or GetDefaultSpellInfo()
	return BuildDisplayInfo(spellInfo)
end

--- Handle spellcast events for the weave system (Shaman only).
--  Routes UNIT_SPELLCAST_START/SUCCEEDED/STOP/FAILED events to
--  update the tracked spell state and capture cast timing.
---@param event string
---@param unit string?
---@param castGUIDOrSpellName string?
---@param spellId number?
function ns.HandleWeavingSpellcast(event, unit, castGUIDOrSpellName, spellId)
	-- Classic/BCC spellcast events prefer castGUID + spellID, but keep support for
	-- older spellName payloads by falling back when no spellID is present.
	-- Spellcast unit args are secret-restricted on WoW Forever: compare via
	-- SafeString, never raw.
	if not ns.SafeString or ns.SafeString(unit) ~= "player" then
		return
	end

	local state = ns.weaveState
	if not state then
		return
	end

	local spellToken = spellId ~= nil and spellId or castGUIDOrSpellName
	local spellInfo = GetTrackedSpellInfo(spellToken)
	if not spellInfo and type(ns.GetUnitCastingSpellInfo) == "function" and
		(event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_START") then
		local liveSpellToken = ns.GetUnitCastingSpellInfo("player")
		if liveSpellToken then
			spellInfo = GetTrackedSpellInfo(liveSpellToken)
		end
	end

	if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_DELAYED" or event == "UNIT_SPELLCAST_CHANNEL_START" then
		if spellInfo then
			state.isCasting = true
			state.currentSpellId = spellInfo.spellId
			state.lastSpellId = spellInfo.spellId
			CaptureWeaveCastTiming(state, spellInfo)
		elseif event == "UNIT_SPELLCAST_DELAYED" and state.isCasting and state.currentSpellId then
			local currentSpellInfo = GetTrackedSpellInfo(state.currentSpellId)
			if currentSpellInfo then
				CaptureWeaveCastTiming(state, currentSpellInfo)
			end
		else
			state.isCasting = false
			state.currentSpellId = nil
			state.currentSpellName = nil
			state.spellCastTime = 0
			state.castStartTime = nil
			state.castStartSwingFraction = nil
			state.castSwingStart = nil
			state.castSwingDuration = nil
			state.spellExpirationTime = nil
			state.baseSpellCastTime = 0
		end
	elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
		if spellInfo then
			state.isCasting = false
			state.lastSpellId = spellInfo.spellId
			-- Forever: a successful Lightning Bolt consumes every Maelstrom
			-- Weapon stack. Reading the aura is illegal in combat, so clear the
			-- cached value from the event instead of trusting a stale scan.
			if ns.isForever and spellInfo.abbrev == "LB" and ns.ForeverMaelstromConsume then
				ns.ForeverMaelstromConsume()
			end
		end
		state.currentSpellId = nil
		state.currentSpellName = nil
		state.spellCastTime = 0
		state.castStartTime = nil
		state.castStartSwingFraction = nil
		state.castSwingStart = nil
		state.castSwingDuration = nil
		state.spellExpirationTime = nil
		state.baseSpellCastTime = 0
	elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
		state.isCasting = false
		if spellInfo then
			state.lastSpellId = spellInfo.spellId
		end
		state.currentSpellId = nil
		state.currentSpellName = nil
		state.spellCastTime = 0
		state.castStartTime = nil
		state.castStartSwingFraction = nil
		state.castSwingStart = nil
		state.castSwingDuration = nil
		state.spellExpirationTime = nil
		state.baseSpellCastTime = 0
	end

	if spellInfo then
		state.currentSpellName = spellInfo.spellName
		state.spellCastTime = spellInfo.castTime
	elseif not state.isCasting then
		state.spellCastTime = 0
	end
end

function ns.ClearWeavePreview()
	if not ns.weaveState then
		return
	end

	ns.weaveState.isCasting = false
	ns.weaveState.currentSpellId = nil
	ns.weaveState.currentSpellName = nil
	ns.weaveState.spellCastTime = 0
	ns.weaveState.baseSpellCastTime = 0
	ns.weaveState.spellExpirationTime = nil
	ns.weaveState.castStartTime = nil
	ns.weaveState.castStartSwingFraction = nil
	ns.weaveState.castSwingStart = nil
	ns.weaveState.castSwingDuration = nil
	for _, texture in ipairs({ ns.weaveSpark, ns.weaveTriangleTop, ns.weaveTriangleBottom }) do
		if texture then
			texture:Hide()
		end
	end
end