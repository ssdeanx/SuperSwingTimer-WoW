-- ============================================================
-- SuperSwingTimer_Forever.lua
-- WoW Forever (1.60.x) isolated feature module.
--
-- WHY THIS FILE EXISTS
--   WoW Forever exposes the modern secret-value system: while addon
--   restrictions are active (combat, encounter, challenge mode, PvP) every
--   AuraData field except auraInstanceID / isHelpful / isHarmful /
--   isFromPlayerOrPlayerPet / isNameplateOnly / isRaid can be a secret value.
--   Tainted addon code may not compare, index, or do arithmetic on a secret,
--   so the classic "scan UnitAura and match spellId" path cannot identify an
--   aura while restricted.
--
--   The client ships the sanctioned replacement: intrinsic AuraContainer /
--   AuraButton frames (CustomAuraContainerTemplate / CustomAuraButtonTemplate).
--   The addon declares the spell IDs it cares about and the *client* performs
--   the matching and writes icon, duration, stacks and duration-bar values
--   through secret-safe widget APIs. No secret value ever enters addon logic.
--
--   This file is loaded last and is a no-op on every non-Forever client:
--   ns.isForever is false, no frames are created, and the classic icon groups
--   in SuperSwingTimer_ClassMods.lua keep working exactly as before.
--
-- GATING
--   * ns.isForever            - client exposes C_SwingTimer + Enum.PlayerSwingType
--   * ns.hasAuraContainer     - client exposes C_AuraContainerUtil + sort enums
--   * every container call is pcall-protected; a failure falls back to the
--     classic icon groups (ns.foreverNativeAuraIcons stays false).
-- ============================================================

local _, ns = ...

---@class SSTGlowEntry
---@field auraFrame Frame?
---@field overlay Frame?
---@field durationObj table?
---@field durationBar table?
---@field groupKey string?
---@field lastPlainAlpha number?

---@class SSTForeverAuraButton : Frame
---@field SetIcon fun(self: SSTForeverAuraButton, icon: Texture)
---@field SetDurationText fun(self: SSTForeverAuraButton, text: FontString, options: table?)
---@field SetApplicationCount fun(self: SSTForeverAuraButton, text: FontString)
---@field SetDurationBar fun(self: SSTForeverAuraButton, bar: Frame, options: table?)
---@field SetDurationCooldown fun(self: SSTForeverAuraButton, cooldown: Frame)
---@field GetAuraDuration fun(self: SSTForeverAuraButton):table?
---@field AddPandemicRegion fun(self: SSTForeverAuraButton, region: Frame)?
---@field AddPandemicActiveAnimation fun(self: SSTForeverAuraButton, ag: table)?

---@class SSTForeverAuraContainer : Frame
---@field SetUnit fun(self: SSTForeverAuraContainer, unit: string)
---@field AddAuraGroup fun(self: SSTForeverAuraContainer, groupKey: string, filter: string, options: table)
---@field SetFlowLayoutAnchorPoint fun(self: SSTForeverAuraContainer, point: string)
---@field SetEnabled fun(self: SSTForeverAuraContainer, enabled: boolean)
---@field GetAuraGroupFrameCount fun(self: SSTForeverAuraContainer, groupKey: string):number
---@field GetAuraGroupFrame fun(self: SSTForeverAuraContainer, groupKey: string, index: integer):Frame?
---@field SetAuraGroupLayout fun(self: SSTForeverAuraContainer, groupKey: string, layout: table)

---@class SSTShapeshiftIconFrame : Frame
---@field icon Texture?
---@field edges Texture[]

---@class SSTStanceState
---@field texture (string|number)?
---@field spellID number?

---@class SSTForeverAuraOptions
---@field width number?
---@field height number?
---@field size number?
---@field withBar boolean?
---@field withCooldown boolean?
---@field withGlow boolean?
---@field isSlot boolean?
---@field hideDurationText boolean?
---@field glowGroupKey string?
---@field maxDuration number?

---@class SSTForeverAuraState
---@field buffContainer SSTForeverAuraContainer?
---@field debuffContainer SSTForeverAuraContainer?
---@field utilityContainer SSTForeverAuraContainer?
---@field reactiveContainer Frame?
---@field reactiveIcons SSTForeverReactiveIcon[]?
---@field stanceContainer Frame?
---@field stanceSlot Frame?
---@field utilityWidth number?
---@field utilityHeight number?
---@field stanceIconHidden boolean?
---@field stanceIconBar Frame?
---@field stanceIconSize number?
---@field stanceIconTarget Frame?
---@field stanceIconRelPoint string?
---@field stanceIconX number?
---@field stanceIconY number?
---@field stanceIconSlotShown boolean?
---@field stanceIconTexture (string|number)?
---@field stanceIconSpellID number?
---@field shapeshiftIcon SSTShapeshiftIconFrame?
---@field icon Frame?
---@field edges Frame[]?
---@field cheetahGlow Frame?
---@field cheetahGlowAnchor Frame?
---@field buffSize number?
---@field buffWidth number?
---@field buffHeight number?
---@field debuffSize number?
---@field debuffWidth number?
---@field debuffHeight number?
---@field lastYOffset number?
---@field lastBuffWidth number?
---@field lastBuffHeight number?
---@field lastDebuffWidth number?
---@field lastDebuffHeight number?
---@field lastDebuffSize number?
---@field lastDebuffPopulated boolean?
---@field lastBuffVisible boolean?
---@field lastAnchorBar Frame?
---@field initAttempts number
---@field initError string?
---@field initComplete boolean?
---@field initFrame Frame?
---@field auraIconSpacing number?
---@field _recreating boolean?
---@field _shownBuff boolean?
---@field _shownDebuff boolean?
---@field _shownUtility boolean?
---@field needsBuff boolean?
---@field needsDebuff boolean?
---@field needsUtility boolean?
---@field needsStance boolean?
---@field lastDebuffVisible boolean?
---@field stanceIconGlowEnabled boolean?

-- ============================================================
-- 1. Client detection
-- ============================================================
local function IsForeverClient()
    return (ns.IsForeverClient and ns.IsForeverClient())
        or (type(ns.HasNativeSwingTimer) == "function" and ns.HasNativeSwingTimer() == true)
end

ns.isForever = IsForeverClient()

---@param name string
---@return SSTLuaValue?
local function GetGlobal(name)
    ---@type SSTLuaValue?
    local value = rawget(_G, name)
    return value
end

--- True when the client ships the 12.1 custom aura container intrinsics.
--  The sort enums are exported to _G by Blizzard_AuraContainerShared.lua and
--  C_AuraContainerUtil is the namespace that processes the display options.
--  @return (boolean) true when AuraContainer frames can be created
local function HasAuraContainerSupport()
    if type(GetGlobal("C_AuraContainerUtil")) ~= "table" then
        return false
    end
    if type(GetGlobal("AuraContainerSortMethod")) ~= "table" then
        return false
    end
    return type(GetGlobal("AuraContainerSortDirection")) == "table"
end

ns.hasAuraContainer = HasAuraContainerSupport()

-- ============================================================
-- 2. Aura secrecy helpers
-- ============================================================

--- True when aura queries currently produce secret values.
--  C_Secrets.ShouldAurasBeSecret() is the authoritative query. When it is
--  missing (Classic Era, TBC Anniversary, Titanforge) auras are never secret.
--  When it raises, fail closed: the caller must not touch aura fields.
--  @return (boolean) true when aura data must be treated as secret
local auraSecretCacheAt = -1
local auraSecretCacheValue = false
---@return boolean
function ns.IsAuraDataSecret()
    local now = 0
    if ns.GetAlignedTime then
        local okNow, t = pcall(ns.GetAlignedTime)
        if okNow and type(t) == "number" then now = t end
    end
    if auraSecretCacheAt >= 0 and (now - auraSecretCacheAt) >= 0 and (now - auraSecretCacheAt) < 0.15 then
        return auraSecretCacheValue
    end
    local result
    local cSecrets = GetGlobal("C_Secrets") --[[@as table?]]
    if type(cSecrets) ~= "table" then
        result = false
    else
        ---@type (fun():boolean)?
        local shouldAurasBeSecret = cSecrets.ShouldAurasBeSecret
        if type(shouldAurasBeSecret) ~= "function" then
            result = false
        else
            local ok, secret = pcall(shouldAurasBeSecret)
            if not ok then
                result = true
            else
                result = secret == true
            end
        end
    end
    auraSecretCacheAt = now
    auraSecretCacheValue = result
    return result
end

--- Per-spell aura secrecy.
--  Enum.SecrecyLevel: 0 = NeverSecret, 1 = AlwaysSecret, 2 = ContextuallySecret.
--  A "NeverSecret" answer proves that spell's aura data is plain even while
--  restrictions are active, so the classic scan path is safe for that spell.
--  @param spellID (number) spell identifier
--  @return (number|nil) secrecy level, or nil when the client cannot answer
---@param spellID integer
---@return integer?
function ns.GetSpellAuraSecrecy(spellID)
    if type(spellID) ~= "number" then
        return nil
    end
    local cSecrets = GetGlobal("C_Secrets") --[[@as table?]]
    if type(cSecrets) ~= "table" then
        return nil
    end
    local getSecrecy = cSecrets.GetSpellAuraSecrecy --[[@as (fun(spellID: number):number)?]]
    if type(getSecrecy) ~= "function" then
        return nil
    end
    local ok, secrecy = pcall(getSecrecy, spellID)
    if not ok or type(secrecy) ~= "number" then
        return nil
    end
    return secrecy
end

--- True when the given spell's aura can be read by tainted code right now.
--  NeverSecret always passes; ContextuallySecret passes only while no aura
--  restriction is active; AlwaysSecret never passes.
--  @param spellID (number) spell identifier
--  @return (boolean) true when a plain UnitAura scan is safe for this spell
---@param spellID integer
---@return boolean
function ns.IsSpellAuraReadable(spellID)
    local secrecy = ns.GetSpellAuraSecrecy(spellID)
    if secrecy == nil then
        -- No secrecy query on this client: the classic path is always plain.
        return not ns.IsAuraDataSecret()
    end
    -- Enum.SecrecyLevel.NeverSecret == 0
    if secrecy == 0 then
        return true
    end
    -- Enum.SecrecyLevel.AlwaysSecret == 1
    if secrecy == 1 then
        return false
    end
    -- ContextuallySecret: readable only while auras are not restricted.
    return not ns.IsAuraDataSecret()
end

--- Read one helpful player aura by spell ID on Forever.
--  The AuraData table and every field used here are probed before use; a
--  secret or forbidden value returns nil instead of entering addon logic.
--  This is the Forever path; it uses C_UnitAuras directly.
--  @param spellID (number) aura spell ID
--  @return (table|nil) { spellID, stacks, duration, expirationTime }
---@param spellID integer
---@return {spellID: integer, stacks: number, duration: number, expirationTime: number}?
function ns.GetForeverPlayerAura(spellID)
    if not IsForeverClient() or type(spellID) ~= "number" then
        return nil
    end
    local cUnitAuras = GetGlobal("C_UnitAuras") --[[@as table?]]
    if type(cUnitAuras) ~= "table" then
        return nil
    end
    if type(cUnitAuras.GetPlayerAuraBySpellID) ~= "function" then
        return nil
    end
    -- GetPlayerAuraBySpellID is RequiresNonSecretAura: an AlwaysSecret aura
    -- returns nothing, so skip the call when the client already says so.
    if not ns.IsSpellAuraReadable(spellID) then
        return nil
    end
    local ok, auraData = pcall(cUnitAuras.GetPlayerAuraBySpellID, spellID)
    if not ok or not ns.CanAccessTable(auraData) or ns.IsSecretValue(auraData) then
        return nil
    end
    if not ns.CanAccessAllValues(
            auraData.spellId, auraData.applications, auraData.duration, auraData.expirationTime
        ) then
        return nil
    end
    if ns.IsSecretValue(auraData.spellId) or ns.IsSecretValue(auraData.applications)
        or ns.IsSecretValue(auraData.duration) or ns.IsSecretValue(auraData.expirationTime) then
        return nil
    end
    return {
        spellID = ns.SafeNumber(auraData.spellId) or spellID,
        stacks = ns.SafeNumber(auraData.applications) or 1,
        duration = ns.SafeNumber(auraData.duration) or 0,
        expirationTime = ns.SafeNumber(auraData.expirationTime) or 0,
    }
end

--- Maelstrom Weapon on Forever: 408505 is the aura, 408498 the talent record.
--  @return (table|nil) normalized aura data with stacks clamped to 1..5
---@return {spellID: integer, stacks: number, duration: number, expirationTime: number}?
function ns.GetForeverMaelstromData()
    if not ns.isForever then
        return nil
    end
    local data = ns.GetForeverPlayerAura(408505) or ns.GetForeverPlayerAura(408498)
    if not data then
        return nil
    end
    local rawStacks = ns.SafeNumber(data.stacks)
    if rawStacks == nil then
        rawStacks = 1
    elseif rawStacks <= 0 then
        -- A zero-application aura means no stacks at all; returning it would
        -- clamp to one stack and invent a 20% cast-time reduction.
        return nil
    end
    local stacks = rawStacks
    if stacks > 5 then stacks = 5 end
    data.stacks = stacks
    return data
end

-- ============================================================
-- 2b. Forever Maelstrom Weapon (weaving input)
-- ============================================================
ns.FOREVER_MAELSTROM_AURA_ID = 408505
ns.FOREVER_MAELSTROM_TALENT_ID = 408498
ns.foreverMaelstromStacks = 0
ns.foreverMaelstromMultiplier = 1.0

--- How long a consumed stack count is ignored while the client aura catches up.
local FOREVER_MAELSTROM_CONSUME_WINDOW = 1.0

--- Read the live Maelstrom Weapon stacks on Forever.
--  Returns nil when the aura is absent or unreadable. An unreadable read
--  clears the cached value so the weave math can never use stale stacks.
---@return number? # stacks in 1..5
function ns.GetForeverMaelstromStacks()
    local data = ns.GetForeverMaelstromData()
    if data and ns.foreverMaelstromConsumedAt then
        -- After a Lightning Bolt the client aura can keep reporting the
        -- pre-cast stack count until the server update lands. Treat that read
        -- as consumed instead of feeding stale stacks into the weave math.
        if (ns.GetAlignedTime() - ns.foreverMaelstromConsumedAt) < FOREVER_MAELSTROM_CONSUME_WINDOW
            and data.stacks == (ns.foreverMaelstromConsumedStacks or 0) then
            data = nil
        else
            ns.foreverMaelstromConsumedAt = nil
            ns.foreverMaelstromConsumedStacks = nil
        end
    elseif not data then
        ns.foreverMaelstromConsumedAt = nil
        ns.foreverMaelstromConsumedStacks = nil
    end
    if not data then
        ns.foreverMaelstromStacks = 0
        ns.foreverMaelstromMultiplier = 1.0
        ns.maelstromStacks = 0
        ns.maelstromCastTimeMultiplier = 1.0
        return nil
    end
    local multiplier = 1.0 - (0.20 * data.stacks)
    if multiplier < 0 then
        multiplier = 0
    end
    ns.foreverMaelstromStacks = data.stacks
    ns.foreverMaelstromMultiplier = multiplier
    ns.maelstromStacks = data.stacks
    ns.maelstromCastTimeMultiplier = multiplier
    return data.stacks
end

--- Cast-time multiplier from Maelstrom Weapon for one weave spell.
--  Only Lightning Bolt is reduced; Chain Lightning and the heals return 1.0.
---@param abbrev string?
---@return number # multiplier in [0, 1]
function ns.ForeverMaelstromMultiplier(abbrev)
    if not ns.isForever or abbrev ~= "LB" then
        return 1.0
    end
    if not ns.GetForeverMaelstromStacks() then
        return 1.0
    end
    return ns.foreverMaelstromMultiplier
end

--- A successful Lightning Bolt consumes every Maelstrom Weapon stack.
--  The consumed count is remembered so a stale pre-cast aura read is ignored.
function ns.ForeverMaelstromConsume()
    ns.foreverMaelstromConsumedStacks = ns.foreverMaelstromStacks or 0
    ns.foreverMaelstromConsumedAt = ns.GetAlignedTime()
    ns.foreverMaelstromStacks = 0
    ns.foreverMaelstromMultiplier = 1.0
    ns.maelstromStacks = 0
    ns.maelstromCastTimeMultiplier = 1.0
end

-- ============================================================
-- 2b-2. Forever swing-delay rules
-- ============================================================
--- True when a Forever Slam cast should still delay the melee swing.
--  Improved Slam (12862) explicitly removes Slam's swing delay; without the
--  talent the cast still pushes the next swing. Non-Forever clients are never
--  affected because the helper returns false when ns.isForever is false.
---@param spellId number?
---@return boolean # true when the swing should pause for this cast
function ns.ForeverSlamPausesSwing(spellId)
    if not ns.isForever or tonumber(spellId) ~= 1240193 then
        return false
    end
    ---@type (fun(spellID: number):boolean)?
    local isPlayerSpell = rawget(_G, "IsPlayerSpell")
    if type(isPlayerSpell) == "function" then
        local ok, known = pcall(isPlayerSpell, 12862)
        if ok then
            return known ~= true
        end
    end
    -- Unknown talent state: keep the delay rather than dropping it.
    return true
end

-- ============================================================
-- 2c. Forever weave spell families
-- ============================================================
-- Ranks verified on ForeverDB (build 1.60.1.70862). The live GetSpellInfo
-- supplies each rank's cast time, so the weave marker uses the real Forever
-- value: LB r1 1.5 s, r2 2.0 s, r3-r10 2.5 s (Classic r4+ is 3.0 s);
-- CL 2.5 s for every rank (Forever changed it from 2.0 s); HW 2.5 s;
-- LHW 1.5 s; CH 2.5 s. TBC-only rank IDs do not exist on Forever and are
-- intentionally absent.
ns.FOREVER_WEAVE_SPELL_GROUPS = {
    {
        abbrev = "LB",
        label = "Lightning Bolt",
        castTime = 2.5,
        ids = { 403, 529, 548, 915, 943, 6041, 10391, 10392, 15207, 15208 },
    },
    {
        abbrev = "CL",
        label = "Chain Lightning",
        castTime = 2.5,
        ids = { 421, 930, 2860, 10605 },
    },
    {
        abbrev = "HW",
        label = "Healing Wave",
        castTime = 2.5,
        ids = { 331, 332, 547, 913, 939, 959, 8005, 10395, 10396, 25357 },
    },
    {
        abbrev = "LHW",
        label = "Lesser Healing Wave",
        castTime = 1.5,
        ids = { 8004, 8008, 8010, 10466, 10467, 10468 },
    },
    {
        abbrev = "CH",
        label = "Chain Heal",
        castTime = 2.5,
        ids = { 1064, 10622, 10623 },
    },
}

-- ============================================================
-- 3. Forever tracked spell data
-- ============================================================
-- Separated into three distinct visual tiers on WoW Forever:
--   1. FOREVER_STANCE_SPELLS : Permanent/long-duration active states (Aspects,
--      Stances, Forms, Seals, Shields, Stealth) anchored to the LEFT of the
--      primary swing bar so only the 1 active state is shown.
--   2. FOREVER_BUFF_SPELLS   : Temporary combat procs & short cooldown buffs
--      rendered in the Dynamic Priority Stack ABOVE the target debuffs, just
--      clear of their duration text, collapsing to 0px when no procs are active.
--   3. FOREVER_DEBUFF_SPELLS : Player-cast target debuffs (HARMFUL|PLAYER)
--      pinned directly above the bar with a 3px high-contrast duration bar
--      underneath each icon.
-- ============================================================

-- Active Stance / Aspect / Form / Seal / Shield spells (LEFT-side single slot).
-- Ordered from highest to lowest priority so AddAuraSlot("forever_stance")
-- always displays the primary active state without duration-text clutter.
ns.FOREVER_STANCE_SPELLS = {
    HUNTER = {
        -- Hunter Aspects live in the left Class Utility container
        -- (FOREVER_UTILITY_SPELLS.HUNTER) so they are never double-shown.
    },
    WARRIOR = {
        2457, -- Battle Stance
        71,   -- Defensive Stance
        2458, -- Berserker Stance
    },
    PALADIN = {
        -- Seal of Command r1-r5
        20920, 20919, 20918, 20915, 20375,
        -- Seal of Fury: ability + triggered buff ranks
        1311649, 1311656, 1311647, 20423, 20422, 20421, 20419, 20163,
        -- Seal of the Crusader r1-r6
        20308, 20307, 20306, 20305, 20162, 21082,
        -- Seal of Righteousness r1-r8
        20293, 20292, 20291, 20290, 20289, 20288, 20287, 21084, 20154,
        -- Seal of Wisdom r1-r3 / Seal of Light r1-r4 / Seal of Justice
        20357, 20356, 20166, 20349, 20348, 20347, 20165, 20164,
    },
    SHAMAN = {
        -- Lightning Shield and Water Shield live in the left Class Utility
        -- container (FOREVER_UTILITY_SPELLS.SHAMAN) so they are never double-shown.
    },
    DRUID = {
        9634,  -- Dire Bear Form
        5487,  -- Bear Form
        768,   -- Cat Form
        24858, -- Moonkin Form
        783,   -- Travel Form
        1066,  -- Aquatic Form
    },
    ROGUE = {
        -- Stealth r1-r4
        1787, 1786, 1785, 1784,
    },
}

-- Temporary combat procs & short cooldown buffs on the player (HELPFUL auras).
-- Permanent/passive/stance buffs (Aspects, Trueshot Aura, Seals, Shields,
-- Battle Shout, Totems, Weapon Imbues) are intentionally excluded so this row
-- stays completely empty (0x0 size) until an actual combat proc or CD fires.
ns.FOREVER_BUFF_SPELLS = {
    WARRIOR = {
        -- Overpower r1-r4
        7384, 7887, 11584, 11585,
        2565,                                            -- Shield Block (Forever: 7 s)
        12319, 12320, 12966, 12967, 12968, 12969, 12970, -- Flurry talent + buff aura ranks
        29131,                                           -- Bloodrage buff aura (triggered by 2687)
        402913,                                          -- Enraged Regeneration (Forever: new)
        12292,                                           -- Death Wish (Forever: 30 s)
        1719,                                            -- Recklessness (Forever: 15 s)
        12328,                                           -- Sweeping Strikes
        20230,                                           -- Retaliation
        871,                                             -- Shield Wall (Forever: 12 s)
        12975,                                           -- Last Stand
        23920,                                           -- Spell Reflection
        18499,                                           -- Berserker Rage
        30033,                                           -- Rampage
        2687,                                            -- Bloodrage
        12317,                                           -- Enrage
        -- Bloodthirst r1-r4 (Forever: new 10 s self buff)
        23881, 23892, 23893, 23894,
        1329555, -- Reckless Swings (Forever: new, 8 s)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        2048, 12880, 12976, 14201, 14202, 14203, 14204, 16488, 47436, 402974,
        402975, 1282733, 1289681, 1289682, 1310318, 1323966, 1323969,
    },
    PALADIN = {
        31884, 407788,                -- Avenging Wrath (Classic + Forever rank)
        20178,                        -- Reckoning (proc)
        20216,                        -- Divine Favor
        642, 1020,                    -- Divine Shield r1-r2
        10278, 1022, 5599,            -- Blessing of Protection r1-r3
        20925, 20927, 20928, 1239570, -- Holy Shield r1-r4 (r4 new in Forever)
        498, 5573,                    -- Divine Protection r1-r2
        20049, 20050,                 -- Vengeance talent + rank-1 buff aura
        1310735,                      -- Unsealed Wrath (Forever: new, 15 s / 3 stacks)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        1044, 20052, 20053, 20054, 20055, 20128, 54149, 425600, 437063, 456544,
        1280353, 1310909, 1310911, 1310912, 1310925, 1311015, 1311033, 1311590, 1311591, 1311593,
        1311595, 1311596, 1311597, 1311701, 1311703, 1311704, 1311705, 1326084, 1328198, 1328206,
        1328551,
    },
    SHAMAN = {
        30823,   -- Shamanistic Rage
        16280,   -- Flurry (Classic rank)
        16256,   -- Flurry (Forever talent; buff aura is server-side)
        29180,   -- Elemental Devastation
        425336,  -- Rage of the Farseer (Forever: new, +30% attack speed, 25 s)
        408505,  -- Maelstrom Weapon aura (Instant, 30 s, -20% Lightning Bolt)
        408498,  -- Maelstrom Weapon talent/buff record (passive; harmless if not an aura)
        1223031, -- Improved Stormstrike (Forever: 15 s mana-regen buff)
        16166,   -- Elemental Mastery
        16188,   -- Nature's Swiftness
        16246,   -- Clearcasting (Nature's Swiftness chain proc)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        8179, 16177, 16257, 16277, 16278, 16279, 29177, 29178, 29179, 30165,
        408501, 408521, 1238931, 1239242, 1239243,
    },
    DRUID = {
        16870,                             -- Clearcasting
        5217, 6793, 9845, 9846,            -- Tiger's Fury r1-r4
        22842, 22895, 22896,               -- Frenzied Regeneration r1-r3
        22812,                             -- Barkskin
        1850, 9821, 9820,                  -- Dash r1-r3
        5229,                              -- Enrage
        29166,                             -- Innervate
        16689, 16810, 16811, 16812, 16813, -- Nature's Grasp r1-r5
        408024,                            -- Survival Instincts (Forever)
        417141,                            -- Berserk (Forever rank)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        9913, 16886, 17080, 17081, 17116, 17329, 27009, 408120, 408255, 417053,
        1238214, 1238215, 1322605, 1328829, 1330763,
    },
    HUNTER = {
        19574, -- Bestial Wrath
        3045,  -- Rapid Fire
        34692, -- The Beast Within
        6150,  -- Quick Shots
        34949, -- Rapid Killing
        34477, -- Misdirection
        19552, -- Deadly Aspects (Forever: new, +30% melee haste, 12 s)
        19577, -- Intimidation
        19263, -- Deterrence
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        136, 3111, 3661, 3662, 13542, 13543, 13544, 19615, 24597, 24603,
        24604, 24605, 34460, 34471, 34501, 34839, 35098, 35099, 409580, 409583,
        415320, 415407, 1221416, 1242512, 1242688, 1310532, 1310612, 1310617, 1310726,
    },
    ROGUE = {
        5171, 6774,        -- Slice and Dice r1-r2 (Forever: 9-21 s by CP)
        13750,             -- Adrenaline Rush
        13877,             -- Blade Flurry (Forever: +20% attack speed, 15 s)
        14177,             -- Cold Blood
        5277,              -- Evasion
        2983, 8696, 11305, -- Sprint r1-r3
        1856, 1857,        -- Vanish r1-r2
        14179,             -- Premeditation (Classic rank)
        14183,             -- Premeditation (Forever: 20 s)
        36554,             -- Shadowstep
        31209,             -- Cloak of Shadows
        14278,             -- Ghostly Strike (Forever: 7 s)
        1329328, 1310703,  -- Venom ability + triggered buff aura
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        5302, 11327, 11329, 14143, 14149, 18461, 26669, 30918, 462707, 1310710,
        1310711, 1329282, 1329326,
    },
}

-- Debuffs on the current target (HARMFUL auras). Values are merged from the
-- authoritative ID tables in SuperSwingTimer_Constants.lua so rank variants
-- stay in sync with the classic debuff bars.
--
-- AURA-ID NOTE: for a direct "Apply Aura" debuff the client exposes the same
-- spell ID as the cast. Verified against the Wowhead Forever buff tooltip
-- records: Serpent Sting 25295, Flame Shock 29228, Rend 11574, Thunder Clap
-- 6343, Demoralizing Shout 1160, Sunder Armor 7386. Talents that *trigger* a
-- separate aura do differ, so both IDs are listed: Flurry 12320, Vengeance
-- 20050, Seal of Fury 1311647, Venom 1310703, Deep Wounds 12721.
ns.FOREVER_DEBUFF_SPELLS = {
    WARRIOR = {
        772, 6546, 6547, 6548, 11572, 11573, 11574, -- Rend (Forever: unchanged)
        12721, 12834,                               -- Deep Wounds aura + talent candidate
        7386, 7405, 8380, 11596, 11597, 25225,      -- Sunder Armor (unchanged, 5 stacks)
        6343, 8198, 8204, 8205, 11580, 11581,       -- Thunder Clap (10 s, 20% slow)
        1160, 6190, 11554, 11555, 11556,            -- Demoralizing Shout (Forever: 45 s)
        12294, 21551, 25269,                        -- Mortal Strike debuff r1-r3
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        355, 676, 694, 1161, 1715, 5246, 7372, 7373, 7400, 7402,
        12162, 12323, 12809, 20253, 20511, 20559, 20560, 20614, 20615, 21552,
        21553, 23694, 25208, 47465, 412609,
    },
    ROGUE = {
        1943, 8637, 8639, 8640, 11273, 11274, 11275, 26867, -- Rupture (Forever r6 = 11275)
        8647, 8649, 8650, 11197, 11198, 26996,              -- Expose Armor (Forever: 30 s)
        16511,                                              -- Hemorrhage (Forever: 15 s)
        1094, 703, 707, 11113, 11114, 11115, 26889,         -- Garrote r1-r7
        1833,                                               -- Cheap Shot
        8643,                                               -- Kidney Shot
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        408, 1776, 1777, 2070, 2094, 2818, 2819, 3409, 5760, 6770,
        8629, 8631, 8632, 8633, 8692, 11201, 11285, 11286, 11289, 11290,
        11297, 11353, 11354, 11398, 13218, 13222, 13223, 13224, 18425, 25349,
        439471, 439472, 439473, 458820, 1214170, 1310697, 1316709, 1325756, 1325757, 1325758,
        1329549,
    },
    DRUID = {
        1079, 9492, 9493, 9752, 9894, 9896, 27008,  -- Rip (Forever: 12 s)
        1822, 1823, 1824, 9904, 27006,              -- Rake (r4 = 9904; 9907 is Faerie Fire)
        1328617, 1328616, 414644, 1235826, 1235827, -- Lacerate (Forever r1-r5, 15 s / 5)
        770, 778, 9749, 9907,                       -- Faerie Fire (Forever: usable in forms, 40 s)
        99, 1735, 9490, 9747, 9898,                 -- Demoralizing Roar (Forever: 30 s)
        -- Mangle 33876/33878 and Faerie Fire (Feral) 16857 were removed from
        -- Forever 1.60.1 (Primal Bite 407995 replaces Mangle and has no
        -- debuff); do not add them back.
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        339, 1062, 2637, 5195, 5196, 5209, 5211, 5570, 6795, 6798,
        8921, 8924, 8925, 8926, 8927, 8928, 8929, 8983, 9005, 9007,
        9823, 9824, 9826, 9827, 9833, 9834, 9835, 9852, 9853, 18657,
        18658, 19675, 24974, 24975, 24976, 24977, 414684, 414687, 414689, 1299332,
    },
    SHAMAN = {
        8050, 8052, 8053, 10447, 10448, 29228, -- Flame Shock (Forever: 12 s)
        17364,                                 -- Stormstrike (Forever: 12 s)
        8056, 8058, 10472, 10473,              -- Frost Shock (Forever: 8 s slow)
        -- Earth Shock r1-r7 (2 s school lockout; harmless if the client
        -- exposes it as a plain debuff aura).
        8042, 8044, 8045, 8046, 10412, 10413, 10414,
        3600, -- Earthbind slow aura
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        25457, 425339, 1238289,
    },
    PALADIN = {
        -- Judgement of the Crusader r2-r6 (Forever: 40 s)
        20188, 20300, 20301, 20302, 20303,
        -- Judgement of Light r1-r4 (Forever: 40 s)
        20185, 20344, 20345, 20346,
        -- Judgement of Wisdom r1-r3 (Forever: 40 s)
        20186, 20354, 20355,
        -- Judgement of Fury r3-r7 (Forever: new 3 s taunt)
        20183, 20411, 20412, 20413, 20414,
        -- Seal of Vengeance / Seal of Corruption do not exist in Forever.
        440667, -- Vindication (attack-power debuff)
        31803,  -- Judgement of the Just (TBC id; harmless no-op where absent)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        853, 5588, 5589, 10308, 20066, 20184, 21183,
    },
    HUNTER = {
        -- Serpent Sting: Classic ranks + Forever rank 9 (25295) + the Forever
        -- re-ranked ladder 1-9 (425728-425737). The TBC rank 27019 is NOT
        -- listed here (this list only ever paints on Forever) - it stays in
        -- the Classic hunter debuff bars for TBC Anniversary.
        1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295,
        425728, 425729, 425730, 425731, 425732, 425733, 425734, 425735, 425736, 425737,
        -- Wing Clip: Forever ranks 2/3 are 14267/14268.
        2974, 14267, 14268,
        5116, 13585, 13586, 13587, 13588, 13589, 13590, 27068, -- Concussion Shot
        13795, 14302, 14303, 14304, 14305,                     -- Immolation Trap cast r1-r5
        13797, 14298, 14299, 14300, 14301,                     -- Immolation Trap Effect r1-r5
        13813, 14316, 14317,                                   -- Explosive Trap cast r1-r3
        13812, 14314, 14315,                                   -- Explosive Trap Effect r1-r3
        1499, 14310, 14311, 3355, 14308, 14309,                -- Freezing Trap
        13809, 13810,                                          -- Frost Trap
        -- Hunter's Mark: Forever ranks 1-4 are 1130/14323/14324/14325 (120 s).
        1130, 14323, 14324, 14325,
        1310533, -- Lacerating Strikes (Forever: 21 s bleed)
        1265831, -- Savage Rend (Forever pet bleed, 18 s)
        -- Full ladder ported from SwedgeTimer aura_icons (Forever-verified);
        -- utility-owned IDs excluded (utility container owns those).
        3034, 3043, 3674, 14275, 14276, 14277, 14279, 14280, 14296, 19185,
        19229, 19386, 19410, 19434, 19503, 20900, 20901, 20902, 20903, 20904,
        20909, 20910, 24131, 24132, 24133, 24134, 24135, 24394, 24423, 24577,
        24578, 24579, 24583, 24586, 24587, 24640, 1242634, 1265065, 1265066, 1265067,
        1265068, 1265069, 1310536,
    },
}

-- New Forever abilities that may or may not apply an aura. The native groups
-- match by spell ID, and includeSpellIDs is a set, so a non-aura ID is a
-- harmless no-op. If the client exposes an aura under one of these IDs the
-- row picks it up without another data pass.
ns.FOREVER_NEW_ABILITY_CANDIDATES = {
    WARRIOR = {
        402927,  -- Victory Rush
        1310222, -- Spearing Strike
        1240193, -- Slam (Forever rebuild)
    },
    ROGUE = {
        1329283, -- Shank (off-hand strike, not a swing)
        399956,  -- Mutilate
        1329256, -- Blood Splatter (passive; no aura, harmless)
        1328825, -- Poised (passive; no aura, harmless)
    },
    DRUID = {
        407995,  -- Primal Bite (replaces Mangle)
        16958,   -- Blood Frenzy (passive; no aura, harmless)
        1223246, -- Rend and Tear (passive; no aura, harmless)
        417051,  -- Natural Reaction (passive; no aura, harmless)
    },
    SHAMAN = {
        408341, -- Fire Nova
    },
    PALADIN = {
        679,     -- Holy Strike
        1311606, -- Holy Shock (Forever: 10 s cooldown)
    },
    HUNTER = {
        1317257, -- Strider Kick
        19306,   -- Counterattack
        1495,    -- Mongoose Bite
        2973,    -- Raptor Strike
    },
}

-- Shared buffs are deliberately NOT merged into a class list: they can be
-- on any class and are combined with the class list only when the native
-- container is created. That keeps each class list pure.
ns.FOREVER_SHARED_BUFFS = {
    2825,  -- Bloodlust
    32182, -- Heroism
    35476, -- Drums of Battle
    35477, -- Drums of Speed
    28507, -- Haste Potion
    -- Weapon enchants, trinkets and potion auras (DB2-verified on Forever;
    -- a wrong/absent ID is a harmless no-op in includeSpellIDs).
    20007,                                                -- Holy Strength (Crusader weapon proc)
    28093,                                                -- Lightning Speed (Mongoose weapon proc)
    25891,                                                -- Earthstrike
    26480, 26481,                                         -- Badge of the Swarmguard
    28866,                                                -- Kiss of the Spider
    28777,                                                -- Slayer's Crest
    29602, 29604,                                         -- Jom Gabbar
    24352,                                                -- Devilsaur Fury (Devilsaur Eye)
    24658, 24659, 24662,                                  -- Zandalarian Hero Charm / Medallion
    24427,                                                -- Diamond Flask
    21153,                                                -- Bonereaver's Edge
    24388,                                                -- Brain Hacker / Fury of Forgewright
    17528,                                                -- Mighty Rage Potion aura
    6615,                                                 -- Free Action Potion
    24364,                                                -- Living Action Potion
    1251919, 1251922, 1251923, 1251924, 1251931, 1251932, -- Spellblasting Potion auras
    1251933, 1251935, 1251936, 1251937, 1251938, 1251940, -- Frenzy Potion auras
}

-- Long shared buffs (flasks 7200s, elixirs 1800-3600s). These never belong
-- in the capped proc row (180s); they paint in the Class Utility container
-- (7200s cap) instead. IDs DB2-verified on Forever.
ns.FOREVER_SHARED_LONG_BUFFS = {
    17628,   -- Flask of Supreme Power
    17626,   -- Flask of the Titans
    17627,   -- Flask of Distilled Wisdom
    1293741, -- Flask of Natural Aggression
    17538,   -- Elixir of the Mongoose
    1250931, -- Elixir of Greater Fortitude
    11405,   -- Greater Strength (Elixir of Greater Strength)
    1250920, -- Elixir of the Phalanx
    11348,   -- Greater Armor (Elixir of Greater Defense)
    7844,    -- Fire Power (Elixir of Fire Power)
    1250972, -- Elixir of Nature Power
    11474,   -- Shadow Power (Elixir of Shadow Power)
    1310077, -- Holy Power (Elixir of Holy Power)
    1250985, -- Elixir of Ferocity
    17539,   -- Greater Arcane Elixir
    1250948, -- Greater Mageblood Elixir
    1250940, -- Elixir of the Owl
    1250941, -- Elixir of Sages
    11371,   -- Gift of Arthas
    3223,    -- Troll's Blood Elixir
    1245249, -- ported from SwedgeTimer SHARED_LONG
}

-- Racial buffs are keyed by race token (UnitRace second return, then the
-- localized name as a fallback). A class list never carries another race's
-- racial.
ns.FOREVER_RACIAL_BUFFS = {
    Orc = { 20572, 33697, 33702, 23234, 1299026 },                    -- Blood Fury, Shatter Curse
    Troll = { 20554, 26297, 26635, 20555, 20557, 20558, 1260270 },    -- Berserking, Rapid Regeneration
    Draenei = { 28880 },                                              -- Gift of the Naaru
    BloodElf = { 28730 },                                             -- Arcane Torrent
    Human = { 20600, 1259718 },                                       -- Perception, Will to Survive
    Dwarf = { 20594 },                                                -- Stoneform
    Gnome = { 20589, 1259812, 1259813, 1259817, 1259821, 1259823 },   -- Escape Artist, Eureka!
    Undead = { 7744, 20577 },                                         -- Will of the Forsaken, Cannibalize
    Scourge = { 7744, 20577 },                                        -- UnitRace file token for Undead
    NightElf = { 20580, 58984, 1259799 },                             -- Shadowmeld, Elune's Light
    Skyborne = { 1259416, 1259686, 1259705, 1259691 },                -- Walk on Air, Skysight, Read Leyline, Attuned
}

---@param list number[]
---@param values number[]
local function AppendUnique(list, values)
    local seen = {}
    for _, value in ipairs(list) do
        seen[value] = true
    end
    for _, value in ipairs(values) do
        if type(value) == "number" and not seen[value] then
            seen[value] = true
            list[#list + 1] = value
        end
    end
end

for class, classList in pairs(ns.FOREVER_BUFF_SPELLS) do
    local candidates = ns.FOREVER_NEW_ABILITY_CANDIDATES[class]
    if candidates then
        AppendUnique(classList, candidates)
    end
end
-- Candidates go to the buff row only. Appending them here too put every
-- ability ID in the HARMFUL|PLAYER container, inflating the 16-frame cap and
-- starving real debuffs; an ability with a target debuff is already listed in
-- FOREVER_DEBUFF_SPELLS under its aura ID.

-- Per-class utility (long buff) spell IDs for the native utility
-- container, flattened from ns.CLASS_UTILITY_SPELLS (Constants) minus the
-- entries Forever already owns in the stance slot (foreverExclude).
-- Built here (after AppendUnique is in scope) because Forever.lua loads
-- last and can read the Constants table.
ns.FOREVER_UTILITY_SPELLS = {}
if ns.CLASS_UTILITY_SPELLS then
    for class, entries in pairs(ns.CLASS_UTILITY_SPELLS) do
        local flat = {}
        for _, entry in ipairs(entries) do
            if not entry.foreverExclude then
                AppendUnique(flat, { entry.spellId })
                if entry.altSpellIds then
                    local alts = {}
                    for aid in pairs(entry.altSpellIds) do
                        alts[#alts + 1] = aid
                    end
                    AppendUnique(flat, alts)
                end
            end
        end
        ns.FOREVER_UTILITY_SPELLS[class] = flat
    end
end

-- ============================================================
-- 4. Forever class/spec additions
-- ============================================================
-- Populated from the Forever class-change research. Each entry is a plain
-- spell ID added to the matching list above. Kept separate so the base lists
-- stay auditable against the classic modules.
-- ============================================================

---@type table<string, number[]>
ns.FOREVER_EXTRA_BUFFS = {
    -- WARRIOR = { ... },
    -- ROGUE = { ... },
}

---@type table<string, number[]>
ns.FOREVER_EXTRA_DEBUFFS = {
    -- WARRIOR = { ... },
    -- ROGUE = { ... },
}

for class, ids in pairs(ns.FOREVER_EXTRA_BUFFS) do
    ---@cast class string
    ---@cast ids number[]
    local list = ns.FOREVER_BUFF_SPELLS[class]
    if list then
        AppendUnique(list, ids)
    end
end

for class, ids in pairs(ns.FOREVER_EXTRA_DEBUFFS) do
    ---@cast class string
    ---@cast ids number[]
    local list = ns.FOREVER_DEBUFF_SPELLS[class]
    if list then
        AppendUnique(list, ids)
    end
end

--- Build the includeSpellIDs map the native container expects.
---@param list integer[]?
---@return table<integer, boolean>
function ns.BuildAuraSpellIDMap(list)
    local map = {}
    for _, spellID in ipairs(list or {}) do
        if type(spellID) == "number" then
            map[spellID] = true
        end
    end
    return map
end

-- ============================================================
-- 5. Native aura icon groups
-- ============================================================
local BUFF_TOGGLE_BY_CLASS = {
    WARRIOR = "showWarriorBuffIcons",
    PALADIN = "showPaladinBuffIcons",
    SHAMAN = "showShamanBuffIcons",
    DRUID = "showDruidBuffIcons",
    HUNTER = "showHunterBuffIcons",
    ROGUE = "showRogueBuffIcons",
}

local BUFF_SIZE_BY_CLASS = {
    WARRIOR = "warriorBuffIconSize",
    PALADIN = "paladinBuffIconSize",
    SHAMAN = "shamanBuffIconSize",
    DRUID = "druidBuffIconSize",
    HUNTER = "hunterBuffIconSize",
    ROGUE = "rogueBuffIconSize",
}

local AURA_FRAME_STRATA = "DIALOG"
-- Proc-row cap with a one-second margin: a 180s aura read a moment after it was
-- applied would otherwise be filtered out by a strict 180 cap.
local PROC_MAX_DURATION = 181
local LEFT_STANCE_MIN_SIZE = 18
local LEFT_STANCE_MAX_SIZE = 24
-- Steps larger than the bar-derived stance size so the aspect / stance / form
-- slot beside the bar reads clearly (the user-facing stance icon used to be
-- +2; +5 gives a 23-25 px icon on the stock bars).
local LEFT_STANCE_SIZE_BONUS = 5
-- Native buff and debuff rows share one icon shape: the configured size is the
-- WIDTH and the height follows at a 30x25 default ratio, so both rows stay
-- identical whatever the per-class slider says.
local ICON_DEFAULT_WIDTH = 30
local ICON_HEIGHT_PER_WIDTH = 25 / 30
local MIN_BUFF_ICON_SIZE = 8

-- Gap between the top of the debuff row and the bottom of the buff row:
-- 2 px duration-text offset + ~12 px font height + 2 px breathing room.
local DEBUFF_TEXT_CLEARANCE = 16
local QUESTION_MARK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

---@return SSTSavedDB
local function GetDB()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    return db or ns.DB_DEFAULTS
end

---@return string
local function GetFontPath()
    return (ns.GetDefaultFont and ns.GetDefaultFont())
        or rawget(_G, "STANDARD_TEXT_FONT")
        or "Fonts\\FRIZQT__.TTF"
end

---@return string
local function GetBarTexture()
    return (ns.GetBarTexture and ns.GetBarTexture())
        or "Interface\\TargetingFrame\\UI-StatusBar"
end

-- Debuff bars exposed by the classic modules. The Forever module counts the
-- visible ones itself so it never needs a base-file hook (and never reads
-- aura data to place the rows).
local DEBUFF_BARS_BY_CLASS = {
    WARRIOR = { "warriorDeepWoundsBar", "warriorRendBar", "warriorThunderClapBar",
        "warriorDemoShoutBar", "warriorSunderArmorBar" },
    ROGUE = { "rogueRuptureBar" },
    PALADIN = { "paladinJudgementBar", "paladinSealVengeanceBar" },
    SHAMAN = { "shamanFlameShockBar" },
    DRUID = {},
    HUNTER = {},
}

--- Count the classic debuff bars that are currently visible for this class.
--  The bars are addon-owned frames, so IsShown() is a plain boolean.
--  @return (number) visible debuff bar count
local function CountVisibleDebuffBars()
    local playerClass = ns.playerClass
    if type(playerClass) ~= "string" then
        return 0
    end
    local names = DEBUFF_BARS_BY_CLASS[playerClass]
    if not names then
        return 0
    end
    local count = 0
    for _, name in ipairs(names) do
        local bar = ns[name]
        if bar and bar.IsShown and bar:IsShown() then
            count = count + 1
        end
    end
    return count
end

--- Vertical offset (above the primary bar) for the native icon rows.
--  Icons sit above the tallest visible debuff bar, with a fixed gap when no
--  bar is visible. Self-contained: no base-file hook is required.
--  @return (number) offset in pixels
local function ComputeIconYOffset()
    local barHeight = ns.DEBUFF_BAR_HEIGHT or 8
    return 8 + (CountVisibleDebuffBars() * (barHeight + 2))
end

--- Build a colour curve that turns the duration text red below 4 seconds.
--  The classic icon groups pulse a glow in the last 4 seconds, which requires
--  reading the remaining duration. With secret auras that read is illegal, so
--  the client's DurationTextBinding evaluates the curve against the secret
--  duration internally and only the resulting colour reaches the font string.
--  @return (table|nil) { curve = ..., property = ... } or nil when unsupported
---@return table?
local function CreateLowTimeTextColor()
    local curveUtil = GetGlobal("C_CurveUtil") --[[@as table?]]
    local enumTable = GetGlobal("Enum") --[[@as table?]]
    ---@type table?
    local propertyEnum = enumTable and enumTable.DurationTextBindingProperty
    ---@cast propertyEnum table
    if type(curveUtil) ~= "table" then
        return nil
    end
    if type(propertyEnum) ~= "table" then
        return nil
    end
    if type(curveUtil.CreateColorCurve) ~= "function" or propertyEnum.RemainingDuration == nil then
        return nil
    end

    local ok, curve = pcall(curveUtil.CreateColorCurve)
    if not ok or not curve then
        return nil
    end

    -- RemainingDuration is expressed in seconds. Red at 0-4s, white above.
    local createColor = GetGlobal("CreateColor") --[[@as (fun(r: number, g: number, b: number, a: number):SSTColor)?]]
    local pointsOk = pcall(function()
        local red = createColor and createColor(1, 0.25, 0.25, 1) or { r = 1, g = 0.25, b = 0.25, a = 1 }
        local white = createColor and createColor(1, 1, 1, 0.95) or { r = 1, g = 1, b = 1, a = 0.95 }
        curve:AddPoint(0, red)
        curve:AddPoint(4, red)
        curve:AddPoint(4.01, white)
        curve:AddPoint(3600, white)
    end)
    if not pointsOk then
        return nil
    end
    return { curve = curve, property = propertyEnum.RemainingDuration }
end

---@type table?
local LOW_TIME_TEXT_COLOR = nil
local lowTimeColorInitialized = false

---@return table?
local function GetLowTimeTextColor()
    if not lowTimeColorInitialized then
        lowTimeColorInitialized = true
        LOW_TIME_TEXT_COLOR = CreateLowTimeTextColor()
    end
    return LOW_TIME_TEXT_COLOR
end

-- Final-seconds window in which the native buff/proc and target-debuff rows
-- glow gold. Matches the tracked-icon glow window in SuperSwingTimer_ClassMods.lua
-- so every aura icon row on every client expires with the same 5-second cue.
local FOREVER_AURA_GLOW_SECONDS = 5.0
local FOREVER_AURA_GLOW_INTERVAL = 0.05
local FOREVER_GLOW_TEXTURE = "Interface\\Buttons\\WHITE8X8"
---@type table?
local expiringGlowCurve = nil
---@type Frame?
local foreverGlowHost = nil
---@type table?
local foreverGlowPulseAg = nil
---@type SSTGlowEntry[]
local foreverGlowEntries = {}
---@type table<Frame, Frame>
local foreverPandemicArtByFrame = setmetatable({}, { __mode = "k" })
---@type (fun(spellID: number?))?
local UpdateCheetahGlow
local glowUpdateTimer = 0
local glowProbeBackoffUntil = 0

-- Draw order used when the anchored AuraButton's level cannot be read as a
-- plain number. Our own aura containers sit at the default level inside the
-- AURA_FRAME_STRATA band, so this keeps the rim above them.
local FOREVER_GLOW_FALLBACK_LEVEL = 100

-- Counts overlays whose rim could not be built, and update passes that threw.
-- /sst diag auraGroup reports both, because a bare overlay frame has alpha but
-- no rim, which looks exactly like "the icon just doesn't glow".
local glowArtFailures = 0
local glowUpdateFailures = 0

local function IsForeverAuraGlowEnabled()
    local db = GetDB()
    if db and db.showForeverAuraGlow == false then
        return false
    end
    if db and db.showGlowEffects == false then
        return false
    end
    return true
end

---@param groupKey string
---@return boolean
local function IsForeverGlowGroupVisible(groupKey)
    local db = GetDB()
    if not db then
        return true
    end
    if groupKey == "forever_debuffs" then
        return db.showForeverDebuffIcons ~= false
    end
    if groupKey == "forever_utility" then
        return db.showUtilityIcons ~= false
    end
    if groupKey == "forever_buffs" then
        local playerClass = ns.playerClass
        if type(playerClass) ~= "string" then
            return true
        end
        local key = BUFF_TOGGLE_BY_CLASS[playerClass]
        if key then
            return db[key] ~= false
        end
    end
    return true
end

--- Step curve returning 0 for empty/cleared/permanent auras (0s) and above
--  FOREVER_AURA_GLOW_SECONDS, and 1 during that final window before expiry.
--  Uses CreateCurve (LuaCurveObject) so LuaDurationObject:EvaluateRemainingDuration
--  outputs an AllowedWhenTainted scalar suitable for Frame:SetAlpha without Lua branching.
---@return table?
local function GetForeverExpiringGlowCurve()
    if expiringGlowCurve then
        return expiringGlowCurve
    end
    local curveUtil = GetGlobal("C_CurveUtil") --[[@as table?]]
    if type(curveUtil) ~= "table" then
        return nil
    end
    if type(curveUtil.CreateCurve) ~= "function" then
        return nil
    end
    ---@type boolean, table?
    local ok, curve = pcall(curveUtil.CreateCurve)
    if not ok or not curve then
        return nil
    end
    local enumTbl = GetGlobal("Enum") --[[@as table?]]
    ---@type number?
    local stepType = enumTbl and enumTbl.LuaCurveType and enumTbl.LuaCurveType.Step
    if stepType ~= nil and type(curve.SetType) == "function" then
        pcall(curve.SetType, curve, stepType)
    end
    local addOk = pcall(function()
        curve:AddPoint(0, 0)
        curve:AddPoint(0.01, 1)
        curve:AddPoint(FOREVER_AURA_GLOW_SECONDS + 0.01, 0)
    end)
    if not addOk then
        return nil
    end
    expiringGlowCurve = curve
    return curve
end

---@param entry SSTGlowEntry?
---@return table?
local function ResolveEntryDurationObj(entry)
    local dur = entry and entry.durationObj or nil
    if dur then
        return dur
    end
    local durBar = entry and entry.durationBar or nil
    if durBar and type(durBar.GetTimerDuration) == "function" then
        ---@type boolean, table?
        local ok, fetched = pcall(durBar.GetTimerDuration, durBar)
        if ok and fetched then
            entry.durationObj = fetched
            return fetched
        end
    end
    return nil
end

local function ApplyForeverGlowHostState()
    if not foreverGlowHost then
        return
    end
    local shouldRun = IsForeverAuraGlowEnabled()
        and #foreverGlowEntries > 0
        and (IsForeverGlowGroupVisible("forever_buffs")
            or IsForeverGlowGroupVisible("forever_debuffs")
            or IsForeverGlowGroupVisible("forever_utility"))
    if shouldRun then
        glowProbeBackoffUntil = 0
        pcall(foreverGlowHost.Show, foreverGlowHost)
        if foreverGlowPulseAg and type(foreverGlowPulseAg.Play) == "function" then
            local isPlaying = false
            if type(foreverGlowPulseAg.IsPlaying) == "function" then
                local okPlay, playing = pcall(foreverGlowPulseAg.IsPlaying, foreverGlowPulseAg)
                isPlaying = okPlay and playing == true
            end
            if not isPlaying then
                pcall(foreverGlowPulseAg.Play, foreverGlowPulseAg)
            end
        end
    else
        if foreverGlowPulseAg and type(foreverGlowPulseAg.Stop) == "function" then
            pcall(foreverGlowPulseAg.Stop, foreverGlowPulseAg)
        end
        pcall(foreverGlowHost.Hide, foreverGlowHost)
    end
end

---@param entry SSTGlowEntry
---@param alpha SSTLuaValue
---@param isPlain boolean
local function SetEntryOverlayAlpha(entry, alpha, isPlain)
    ---@cast alpha number
    local overlay = entry.overlay
    if not overlay or not overlay.SetAlpha then
        return
    end
    if isPlain then
        if entry.lastPlainAlpha == alpha then
            return
        end
        entry.lastPlainAlpha = alpha
    else
        entry.lastPlainAlpha = nil
    end
    pcall(overlay.SetAlpha, overlay, alpha)
end

--- Refresh one overlay from its duration object.
--  Kept as a named function (not a per-tick closure) so the isolated call below
--  allocates nothing. A secret alpha is handed straight to SetAlpha, which is
--  SecretArguments = AllowedWhenTainted for the Alpha aspect; it is never
--  compared, formatted or cached.
--  @param entry (table) Registered glow entry
--  @param curve (LuaCurveObject|nil) Step curve, nil when the client has none
--  @param buffVisible (boolean) Player buff row toggle state
--  @param debuffVisible (boolean) Target debuff row toggle state
---@param entry SSTGlowEntry?
---@param curve table?
---@param buffVisible boolean
---@param debuffVisible boolean
---@param utilityVisible boolean
---@return boolean?
local function UpdateGlowEntry(entry, curve, buffVisible, debuffVisible, utilityVisible)
    if not entry then
        return nil
    end
    local dur = ResolveEntryDurationObj(entry)
    local resolved = dur ~= nil
    local auraFrame = entry.auraFrame
    if auraFrame and type(auraFrame.IsShown) == "function" then
        local shownOk, shown = pcall(auraFrame.IsShown, auraFrame)
        if shownOk and not ns.IsSecretValue(shown) and shown == false then
            SetEntryOverlayAlpha(entry, 0, true)
            return resolved
        end
    end
    local groupVisible = true
    if entry.groupKey == "forever_buffs" then
        groupVisible = buffVisible
    elseif entry.groupKey == "forever_debuffs" then
        groupVisible = debuffVisible
    elseif entry.groupKey == "forever_utility" then
        groupVisible = utilityVisible
    end
    if not groupVisible or not curve or not dur
        or type(dur.EvaluateRemainingDuration) ~= "function" then
        SetEntryOverlayAlpha(entry, 0, true)
        return resolved
    end
    local evalOk, alpha = pcall(dur.EvaluateRemainingDuration, dur, curve)
    if not evalOk then
        SetEntryOverlayAlpha(entry, 0, true)
    elseif ns.IsSecretValue(alpha) then
        SetEntryOverlayAlpha(entry, alpha, false)
    elseif type(alpha) == "number" then
        SetEntryOverlayAlpha(entry, alpha, true)
    else
        SetEntryOverlayAlpha(entry, 0, true)
    end
    return resolved
end

local function UpdateForeverGlowEntries()
    if #foreverGlowEntries == 0 then
        return
    end
    if not IsForeverAuraGlowEnabled() then
        for i = 1, #foreverGlowEntries do
            SetEntryOverlayAlpha(foreverGlowEntries[i], 0, true)
        end
        return
    end

    local curve = GetForeverExpiringGlowCurve()
    local buffVisible = IsForeverGlowGroupVisible("forever_buffs")
    local debuffVisible = IsForeverGlowGroupVisible("forever_debuffs")
    local utilityVisible = IsForeverGlowGroupVisible("forever_utility")

    local anyResolved = false
    for i = 1, #foreverGlowEntries do
        -- Per-entry isolation: one restricted overlay must not stop the rows
        -- behind it from updating. Buff entries are registered first, so a
        -- raise here used to leave the whole target-debuff row unglowing.
        local entryOk, entryResolved = pcall(UpdateGlowEntry, foreverGlowEntries[i], curve, buffVisible, debuffVisible, utilityVisible)
        if not entryOk then
            glowUpdateFailures = glowUpdateFailures + 1
            SetEntryOverlayAlpha(foreverGlowEntries[i], 0, true)
        elseif entryResolved == true then
            anyResolved = true
        end
    end
    return anyResolved
end

---@param _ Frame?
---@param elapsed number?
local function OnForeverGlowHostUpdate(_, elapsed)
    if #foreverGlowEntries == 0 then
        return
    end
    glowUpdateTimer = glowUpdateTimer + (elapsed or 0)
    if glowUpdateTimer < FOREVER_AURA_GLOW_INTERVAL then
        return
    end
    glowUpdateTimer = glowUpdateTimer - FOREVER_AURA_GLOW_INTERVAL
    if glowUpdateTimer < 0 then
        glowUpdateTimer = 0
    end
    local now = 0
    if ns.GetAlignedTime then
        local okNow, t = pcall(ns.GetAlignedTime)
        if okNow and type(t) == "number" then now = t end
    end
    -- No entry resolves a duration object: nothing can glow this pass.
    -- Throttle probes with a 0.5s backoff while keeping the host shown so
    -- OnUpdate continues to run and recovers as soon as a duration resolves.
    if now > 0 and now < glowProbeBackoffUntil then
        return
    end
    local anyResolved = UpdateForeverGlowEntries()
    if anyResolved ~= true then
        glowProbeBackoffUntil = now + 0.5
    end
end

---@return Frame?
local function EnsureForeverGlowHost()
    if foreverGlowHost then
        return foreverGlowHost
    end
    local ok, host = pcall(CreateFrame, "Frame", nil, UIParent)
    if not ok or not host then
        return nil
    end
    pcall(function()
        host:SetSize(1, 1)
        host:SetPoint("CENTER")
        host:SetFrameStrata(AURA_FRAME_STRATA)
        host:EnableMouse(false)
        host:SetScript("OnUpdate", OnForeverGlowHostUpdate)
        if type(host.RegisterUnitEvent) == "function" then
            pcall(host.RegisterUnitEvent, host, "UNIT_AURA", "player", "target")
        elseif type(host.RegisterEvent) == "function" then
            pcall(host.RegisterEvent, host, "UNIT_AURA")
        end
        if type(host.RegisterEvent) == "function" then
            pcall(host.RegisterEvent, host, "PLAYER_TARGET_CHANGED")
        end
        if type(host.SetScript) == "function" then
            host:SetScript("OnEvent", function()
                if not IsForeverAuraGlowEnabled() or not (host.IsShown and host:IsShown()) then
                    return
                end
                glowProbeBackoffUntil = 0
                UpdateForeverGlowEntries()
                glowUpdateTimer = FOREVER_AURA_GLOW_INTERVAL
            end)
        end
        if type(host.CreateAnimationGroup) == "function" then
            local agOk, ag = pcall(host.CreateAnimationGroup, host)
            if agOk and ag and type(ag.CreateAnimation) == "function" then
                local animOk, anim = pcall(ag.CreateAnimation, ag, "Alpha")
                if animOk and anim then
                    if anim.SetFromAlpha then anim:SetFromAlpha(1.0) end
                    if anim.SetToAlpha then anim:SetToAlpha(0.35) end
                    if anim.SetDuration then anim:SetDuration(0.4) end
                    if anim.SetOrder then anim:SetOrder(1) end
                    if ag.SetLooping then ag:SetLooping("BOUNCE") end
                    foreverGlowPulseAg = ag
                end
            end
        end
        host:Hide()
    end)
    foreverGlowHost = host
    return host
end

---@param parent Frame
---@param padOuter number
---@param thickness number
---@param r number
---@param g number
---@param b number
---@param a number
local function AddGlowRimEdges(parent, padOuter, thickness, r, g, b, a)
    local top = parent:CreateTexture(nil, "OVERLAY", nil, 6)
    top:SetColorTexture(r, g, b, a)
    top:SetBlendMode("ADD")
    top:SetPoint("TOPLEFT", parent, "TOPLEFT", -padOuter, padOuter)
    top:SetPoint("TOPRIGHT", parent, "TOPRIGHT", padOuter, padOuter)
    top:SetHeight(thickness)

    local bottom = parent:CreateTexture(nil, "OVERLAY", nil, 6)
    bottom:SetColorTexture(r, g, b, a)
    bottom:SetBlendMode("ADD")
    bottom:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", -padOuter, -padOuter)
    bottom:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", padOuter, -padOuter)
    bottom:SetHeight(thickness)

    local left = parent:CreateTexture(nil, "OVERLAY", nil, 6)
    left:SetColorTexture(r, g, b, a)
    left:SetBlendMode("ADD")
    left:SetPoint("TOPLEFT", parent, "TOPLEFT", -padOuter, padOuter - thickness)
    left:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", -padOuter, -padOuter + thickness)
    left:SetWidth(thickness)

    local right = parent:CreateTexture(nil, "OVERLAY", nil, 6)
    right:SetColorTexture(r, g, b, a)
    right:SetBlendMode("ADD")
    right:SetPoint("TOPRIGHT", parent, "TOPRIGHT", padOuter, padOuter - thickness)
    right:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", padOuter, -padOuter + thickness)
    right:SetWidth(thickness)
end

--- Resolve the draw-order level for a glow overlay.
--  An AuraButton's frame level is SecretReturnsForAspect FrameLevel on Forever
--  (SimpleFrameAPIDocumentation), so it can come back as a restricted number
--  that raises on math.max. ns.SafeNumber probes the value behaviourally and
--  answers nil, and the caller then uses a constant instead of guessing.
--  @param auraFrame (Frame|nil) Anchored AuraButton
--  @return (number) Plain frame level for the overlay
---@param auraFrame Frame?
---@return number
local function ResolveGlowOverlayLevel(auraFrame)
    local getFrameLevel = auraFrame and auraFrame.GetFrameLevel
    if type(getFrameLevel) ~= "function" then
        return FOREVER_GLOW_FALLBACK_LEVEL
    end
    local ok, level = pcall(getFrameLevel, auraFrame)
    if not ok then
        return FOREVER_GLOW_FALLBACK_LEVEL
    end
    local plainLevel = ns.SafeNumber(level, nil)
    if type(plainLevel) ~= "number" then
        return FOREVER_GLOW_FALLBACK_LEVEL
    end
    return math.max(plainLevel + 8, 12)
end

--- Create an addon-owned expiring glow overlay anchored to an AuraButton.
--  IMPORTANT (anti-taint): this frame is parented to EnsureForeverGlowHost()
--  (UIParent), NEVER to Blizzard's AuraButton, and owns zero Lua scripts on the
--  anchored frame so ForbiddenAspect.UntrustedScriptExecution and
--  UntrustedLayoutScriptExecution cannot break or taint the AuraContainer.
---@param auraFrame Frame?
---@param width number
---@param height number
---@param groupKey string?
---@param durationObj table?
---@param durationBar table?
---@return Frame?
local function CreateForeverGlowOverlay(auraFrame, width, height, groupKey, durationObj, durationBar)
    local host = EnsureForeverGlowHost()
    if not host or not auraFrame or (not durationObj and not durationBar) then
        return nil
    end
    local ok, overlay = pcall(CreateFrame, "Frame", nil, host, "DisableUntrustedLayoutScriptsTemplate")
    if not ok or not overlay then
        ok, overlay = pcall(CreateFrame, "Frame", nil, host)
    end
    if not ok or not overlay then
        return nil
    end
    ---@cast overlay Frame

    -- Step 1: the container frame. Its own operations cannot raise on secret
    -- aura data, so they stay out of the rim's pcall. Anchor via SetAllPoints
    -- so the overlay tracks both position and size of auraFrame in C++
    -- whenever CustomAuraContainer recomputes layout.
    pcall(function()
        overlay:ClearAllPoints()
        overlay:SetSize(width, height)
        overlay:SetAllPoints(auraFrame)
        overlay:SetFrameStrata(AURA_FRAME_STRATA)
        overlay:EnableMouse(false)
        overlay:SetAlpha(0)
    end)

    -- Step 2: draw order, on its own. This used to sit in the middle of the
    -- single setup pcall with math.max on the button's level, so a restricted
    -- level aborted the rim and left a bare, invisible overlay.
    local overlayLevel = ResolveGlowOverlayLevel(auraFrame)
    pcall(overlay.SetFrameLevel, overlay, overlayLevel)

    -- Step 3: the visible rim. The shared AnimationGroup on foreverGlowHost
    -- drives the synchronized pulse for all child overlays.
    local artOk = pcall(function()
        local frameOk, artFrame = pcall(CreateFrame, "Frame", nil, overlay)
        local texTarget = (frameOk and artFrame) or overlay
        ---@cast texTarget Frame
        if frameOk and artFrame then
            ---@cast artFrame Frame
            artFrame:SetAllPoints(overlay)
            artFrame:EnableMouse(false)
            if artFrame.SetFrameLevel then
                artFrame:SetFrameLevel(overlayLevel)
            end
        end

        if texTarget.CreateTexture then
            -- Outer warm gold halo + crisp bright additive gold rim.
            AddGlowRimEdges(texTarget, 3, 2, 1.0, 0.72, 0.12, 0.55)
            AddGlowRimEdges(texTarget, 1, 2, 1.0, 0.92, 0.35, 1.0)
            local cornerWash = texTarget:CreateTexture(nil, "OVERLAY", nil, 5)
            if cornerWash and cornerWash.SetTexture then
                cornerWash:SetAllPoints(texTarget)
                cornerWash:SetColorTexture(1.0, 0.85, 0.25, 0.18)
                cornerWash:SetBlendMode("ADD")
            end
        end
    end)
    if not artOk then
        glowArtFailures = glowArtFailures + 1
    end

    -- AuraContainer recycles its buttons, so the same aura frame can be
    -- initialized again with a fresh overlay. Key by frame and replace the old
    -- entry: appending instead grew this list without bound, making the
    -- glow tick slower every fight.
    local entry = nil
    for i = 1, #foreverGlowEntries do
        if foreverGlowEntries[i].auraFrame == auraFrame then
            entry = foreverGlowEntries[i]
            break
        end
    end
    if entry then
        if entry.overlay and entry.overlay ~= overlay then
            pcall(entry.overlay.Hide, entry.overlay)
            pcall(entry.overlay.ClearAllPoints, entry.overlay)
        end
        entry.overlay = overlay
        entry.durationObj = durationObj
        entry.durationBar = durationBar
        entry.groupKey = groupKey
        entry.lastPlainAlpha = 0
    else
        foreverGlowEntries[#foreverGlowEntries + 1] = {
            auraFrame = auraFrame,
            overlay = overlay,
            durationObj = durationObj,
            durationBar = durationBar,
            groupKey = groupKey,
            lastPlainAlpha = 0,
        }
    end
    ApplyForeverGlowHostState()
    return overlay
end

---@param groupKey string?
---@param width number
---@param height number
local function ResizeForeverGlowOverlays(groupKey, width, height)
    for i = 1, #foreverGlowEntries do
        local entry = foreverGlowEntries[i]
        if entry.groupKey == groupKey and entry.overlay and entry.overlay.SetSize then
            pcall(entry.overlay.SetSize, entry.overlay, width, height)
        end
    end
end

local function RefreshForeverPandemicArtAlpha()
    local alpha = IsForeverAuraGlowEnabled() and 1 or 0
    for _, art in pairs(foreverPandemicArtByFrame) do
        if art and art.SetAlpha then
            pcall(art.SetAlpha, art, alpha)
        end
    end
end

function ns.RefreshForeverAuraGlows()
    glowProbeBackoffUntil = 0
    ApplyForeverGlowHostState()
    UpdateForeverGlowEntries()
    RefreshForeverPandemicArtAlpha()
    if UpdateCheetahGlow then
        UpdateCheetahGlow(ns.foreverAura and ns.foreverAura.stanceIconSpellID or nil)
    end
end

---@return integer
function ns.GetForeverAuraGlowCount()
    return #foreverGlowEntries
end

--- Report glow overlay failures: rim builds that threw, then update passes that
--  threw. /sst diag uses this to tell "the glow is disabled" apart from "the
--  rim never got built on this client".
---@return integer rimFailures, integer updateFailures
function ns.GetForeverAuraGlowFailures()
    return glowArtFailures, glowUpdateFailures
end

ns.GetForeverExpiringGlowCurve = GetForeverExpiringGlowCurve
ns.FOREVER_GLOW_TEXTURE = FOREVER_GLOW_TEXTURE

--- Read the expiring-glow window so the settings label and the headless suite
--  report the value the curve actually uses.
---@return number
function ns.GetForeverAuraGlowSeconds()
    return FOREVER_AURA_GLOW_SECONDS
end

--- Create and register one styled aura button.
--  Runs inside securecallfunction from the frame provider BEFORE
--  ApplyAccessRestrictions locks the button; every setup call must happen here.
--  @param frame (Frame) AuraButton created by the container
--  @param options (table) size / withBar / withCooldown / withGlow / isSlot flags
---@param frame SSTForeverAuraButton
---@param options SSTForeverAuraOptions
local function StyleAuraButton(frame, options)
    ---@type SSTForeverAuraOptions
    local opts = type(options) == "table" and options or {}
    local width = opts.width or opts.size
    local height = opts.height or opts.size
    ---@cast width number
    ---@cast height number
    if not frame or not frame.SetSize then
        return
    end
    local ok = pcall(function()
        frame:SetSize(width, height)
        if opts.isSlot then
            -- Anchor the single-slot indicator to its container BEFORE
            -- ApplyAccessRestrictions locks it, and hide until an aura assigns.
            local parent = frame.GetParent and frame:GetParent() or nil
            if parent then
                frame:ClearAllPoints()
                frame:SetAllPoints(parent)
            end
            if frame.Hide then
                frame:Hide()
            end
        end
    end)
    if not ok then
        return
    end

    -- Icon texture: the client writes the aura's icon into it (secret-safe).
    pcall(function()
        local icon = frame:CreateTexture(nil, "BACKGROUND")
        icon:SetAllPoints()
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        frame:SetIcon(icon)
    end)

    -- 4-edge outline border, matching the classic icon groups.
    pcall(function()
        local edges = {
            { "TOPLEFT",    -1, 1,  "TOPRIGHT",    1,  1,  "HEIGHT" },
            { "BOTTOMLEFT", -1, -1, "BOTTOMRIGHT", 1,  -1, "HEIGHT" },
            { "TOPLEFT",    -1, 1,  "BOTTOMLEFT",  -1, -1, "WIDTH" },
            { "TOPRIGHT",   1,  1,  "BOTTOMRIGHT", 1,  -1, "WIDTH" },
        }
        for _, edge in ipairs(edges) do
            local texture = frame:CreateTexture(nil, "OVERLAY", nil, -1)
            texture:SetPoint(edge[1], edge[2], edge[3])
            texture:SetPoint(edge[4], edge[5], edge[6])
            if edge[7] == "HEIGHT" then
                texture:SetHeight(1)
            else
                texture:SetWidth(1)
            end
            texture:SetColorTexture(0, 0, 0, 0.65)
        end
    end)

    -- Remaining-duration text above the icon (suppressed for permanent stance slots).
    if not options.hideDurationText then
        pcall(function()
            local durationText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            durationText:SetPoint("BOTTOM", frame, "TOP", 0, 2)
            durationText:SetJustifyH("CENTER")
            durationText:SetFont(GetFontPath(), 12, "OUTLINE")
            durationText:SetTextColor(1, 1, 1, 0.95)
            local lowTimeColor = GetLowTimeTextColor()
            local textOpts = lowTimeColor and { textColor = lowTimeColor } or nil
            frame:SetDurationText(durationText, textOpts)
        end)
    end

    -- Stack / application count in the bottom-right corner.
    pcall(function()
        local countText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        countText:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
        countText:SetJustifyH("RIGHT")
        countText:SetFont(GetFontPath(), 11, "OUTLINE")
        countText:SetTextColor(1, 1, 1, 1)
        frame:SetApplicationCount(countText)
    end)

    local durationBar = nil
    -- Optional thin duration bar under the icon (debuff group).
    if options.withBar then
        pcall(function()
            local bar = CreateFrame("StatusBar", nil, frame)
            bar:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -2)
            bar:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -2)
            bar:SetHeight(3)
            bar:SetStatusBarTexture(GetBarTexture())
            if bar.SetStatusBarColor then
                bar:SetStatusBarColor(0.95, 0.25, 0.20, 0.95)
            end
            if bar.CreateTexture then
                local bg = bar:CreateTexture(nil, "BACKGROUND")
                bg:SetAllPoints()
                bg:SetColorTexture(0, 0, 0, 0.65)
            end
            bar:SetMinMaxValues(0, 1)
            bar:SetValue(0)
            -- Register the duration bar before touching the frame level:
            -- AuraButton frame levels are secret on Forever and raise on
            -- arithmetic, and a failure here must never skip the hand-over.
            local directionEnum = GetGlobal("Enum") --[[@as table?]]
            ---@type table?
            local direction = directionEnum and directionEnum.StatusBarTimerDirection
            ---@type table?
            local timerOpts
            if direction and direction.RemainingTime ~= nil then
                timerOpts = { direction = direction.RemainingTime }
            end
            frame:SetDurationBar(bar, timerOpts)
            durationBar = bar
            bar:SetFrameLevel(ResolveGlowOverlayLevel(frame))
        end)
    end

    -- Optional cooldown sweep (buff/debuff groups), matching the classic urgency cue.
    if options.withCooldown then
        pcall(function()
            local cooldown
            local templateOk, templated = pcall(CreateFrame, "Cooldown", nil, frame,
                "CooldownFrameTemplate")
            if templateOk and templated then
                cooldown = templated
                if cooldown.SetReverse then cooldown:SetReverse(true) end
                if cooldown.SetHideCountdownNumbers then
                    cooldown:SetHideCountdownNumbers(true)
                end
            else
                cooldown = CreateFrame("Cooldown", nil, frame)
            end
            cooldown:SetAllPoints()
            frame:SetDurationCooldown(cooldown)
        end)
    end

    -- Secret-safe expiring glow via external UIParent-owned overlay (never
    -- for permanent stance/aspect slots). CustomAuraButtonInboundMixin does NOT
    -- expose private GetAuraDuration(), so read the persistent LuaDurationObject
    -- from a StatusBar attached via SetDurationBar() (creating an invisible 1x1
    -- proxy bar on buff rows that omit the visible duration strip).
    if options.withGlow and not options.isSlot then
        ---@type table?
        local durationObj = nil
        if type(frame.GetAuraDuration) == "function" then
            local durOk, dur = pcall(frame.GetAuraDuration, frame)
            if durOk and dur then
                durationObj = dur
            end
        end
        if not durationObj and not durationBar and type(frame.SetDurationBar) == "function" then
            pcall(function()
                local proxy = CreateFrame("StatusBar", nil, frame)
                proxy:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
                proxy:SetSize(1, 1)
                proxy:SetAlpha(0)
                if proxy.EnableMouse then
                    proxy:EnableMouse(false)
                end
                proxy:SetMinMaxValues(0, 1)
                proxy:SetValue(0)
                frame:SetDurationBar(proxy)
                durationBar = proxy
            end)
        end
        if not durationObj and durationBar and type(durationBar.GetTimerDuration) == "function" then
            local timerOk, dur = pcall(durationBar.GetTimerDuration, durationBar)
            if timerOk and dur then
                durationObj = dur
            end
        end
        if durationObj or (durationBar and type(durationBar.GetTimerDuration) == "function") then
            CreateForeverGlowOverlay(frame, width, height, options.glowGroupKey, durationObj, durationBar)
        end
        -- Native pandemic refresh highlight on Forever target debuffs
        -- (Blizzard_CustomAuraButton handles enter/leave timing via
        -- C_UnitAuras.GetRefreshCarryOverDuration without Lua polling).
        if options.glowGroupKey == "forever_debuffs"
            and type(frame.AddPandemicRegion) == "function" then
            pcall(function()
                local pandemicFrame = CreateFrame("Frame", nil, frame)
                pandemicFrame:SetAllPoints(frame)
                pandemicFrame:EnableMouse(false)
                pandemicFrame:Hide()
                local pandemicArt = CreateFrame("Frame", nil, pandemicFrame)
                pandemicArt:SetAllPoints(pandemicFrame)
                pandemicArt:EnableMouse(false)
                pandemicArt:SetAlpha(IsForeverAuraGlowEnabled() and 1 or 0)
                AddGlowRimEdges(pandemicArt, 0, 1.5, 0.25, 0.90, 1.0, 0.95)
                foreverPandemicArtByFrame[frame] = pandemicArt
                frame:AddPandemicRegion(pandemicFrame)
                if type(frame.AddPandemicActiveAnimation) == "function"
                    and type(pandemicFrame.CreateAnimationGroup) == "function" then
                    local agOk, ag = pcall(pandemicFrame.CreateAnimationGroup, pandemicFrame)
                    if agOk and ag and type(ag.CreateAnimation) == "function" then
                        local animOk, anim = pcall(ag.CreateAnimation, ag, "Alpha")
                        if animOk and anim then
                            if anim.SetFromAlpha then anim:SetFromAlpha(1.0) end
                            if anim.SetToAlpha then anim:SetToAlpha(0.45) end
                            if anim.SetDuration then anim:SetDuration(0.5) end
                            if anim.SetOrder then anim:SetOrder(1) end
                            if ag.SetLooping then ag:SetLooping("BOUNCE") end
                            frame:AddPandemicActiveAnimation(ag)
                        end
                    end
                end
            end)
        end
    end
end

--- Create an AuraContainer frame, preferring DisableUntrustedLayoutScriptsTemplate.
--  Frames anchored to a container with groups inherit untrusted script execution
--  restrictions on WoW Forever.
--  @return (Frame|nil) container frame
---@return SSTForeverAuraContainer?
local function CreateAuraContainerFrame()
    ---@type boolean, SSTForeverAuraContainer?
    local ok, container = pcall(CreateFrame, "AuraContainer", nil, UIParent,
        "CustomAuraContainerTemplate, DisableUntrustedLayoutScriptsTemplate")
    if ok and container then
        return container
    end
    ---@type boolean, SSTForeverAuraContainer?
    local ok2, container2 = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    if ok2 and container2 then
        return container2
    end
    return nil
end

--- Create one native aura group container.
--  @param groupKey (string) unique group key inside the container
--  @param unitToken (string) "player" or "target"
--  @param filter (string) "HELPFUL" or "HARMFUL"
--  @param spellList (table) array of spell IDs to match
--  @param options (table) size / withBar / withCooldown / maxDuration
--  @return (Frame|nil) the container, or nil when creation failed
-- Forward declaration: the spacing reader lives with the maintenance pass
-- below, but container creation (above it) also needs the configured gap.
---@type (fun():number)?
local GetAuraIconSpacing

---@param groupKey string
---@param unitToken string
---@param filter string
---@param spellList number[]?
---@param options SSTForeverAuraOptions
---@return SSTForeverAuraContainer?
local function CreateAuraGroupContainer(groupKey, unitToken, filter, spellList, options)
    -- Aura container frames are secure: creating them in combat is refused by
    -- the client. The 0.5s init retry loop picks this up once combat ends
    -- (SwedgeTimer aura_icons defers the same way).
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        return nil
    end
    local container = CreateAuraContainerFrame()
    if not container then
        return nil
    end
    ---@cast container SSTForeverAuraContainer

    local spellMap = ns.BuildAuraSpellIDMap(spellList)
    local spellCount = 0
    for _ in pairs(spellMap) do
        spellCount = spellCount + 1
    end
    if spellCount == 0 then
        return nil
    end

    local setupOk = pcall(function()
        container:SetSize(1, 1)
        container:SetFrameStrata(AURA_FRAME_STRATA)
        container:SetUnit(unitToken)

        local maxFrames = spellCount
        if maxFrames > 16 then
            maxFrames = 16
        end

        local candidateFilters = { includeSpellIDs = spellMap }
        if options.maxDuration then
            candidateFilters.maxDuration = options.maxDuration
        end

        local groupOptions = {
            candidateFilters = candidateFilters,
            maxFrameCount = maxFrames,
            layout = {
                elementWidth = options.width or options.size,
                elementHeight = options.height or options.size,
                elementSpacing = (GetAuraIconSpacing and GetAuraIconSpacing()) or 3,
            },
            initializeFrame = function(frame)
                ---@cast frame SSTForeverAuraButton
                StyleAuraButton(frame, options)
            end,
        }

        local sortMethod = GetGlobal("AuraContainerSortMethod") --[[@as table?]]
        local sortDirection = GetGlobal("AuraContainerSortDirection") --[[@as table?]]
        if sortMethod and sortMethod.Expiration ~= nil then
            groupOptions.sortMethod = sortMethod.Expiration
        end
        if sortDirection and sortDirection.Normal ~= nil then
            groupOptions.sortDirection = sortDirection.Normal
        end

        container:AddAuraGroup(groupKey, filter, groupOptions)
        -- Grow from the bottom-left, then anchor the container bottom-center
        -- to the bar. The container width is the row width, so the row is
        -- centered above the bar instead of starting at its center and
        -- extending right.
        container:SetFlowLayoutAnchorPoint("BOTTOMLEFT")
        container:SetEnabled(true)
        container:Show()
    end)

    if not setupOk then
        return nil
    end
    return container
end

-- ============================================================
-- 6. Runtime state
-- ============================================================
---@type SSTForeverAuraState
ns.foreverAura = {
    buffContainer = nil,
    debuffContainer = nil,
    utilityContainer = nil,
    utilityWidth = nil,
    utilityHeight = nil,
    stanceSlot = nil,
    shapeshiftIcon = nil,
    cheetahGlow = nil,
    cheetahGlowAnchor = nil,
    buffSize = 30,
    buffWidth = 30,
    buffHeight = 25,
    debuffSize = 30,
    debuffWidth = 30,
    debuffHeight = 25,
    lastYOffset = nil,
    lastBuffWidth = nil,
    lastBuffHeight = nil,
    lastDebuffWidth = nil,
    lastDebuffHeight = nil,
    lastDebuffSize = nil,
    lastDebuffPopulated = nil,
    lastBuffVisible = nil,
    lastAnchorBar = nil,
    initAttempts = 0,
    initError = nil,
}

--- True once the native groups are live; the classic updaters then stand down.
ns.foreverNativeAuraIcons = false

-- Mirrors GetDebuffAnchorBar() in SuperSwingTimer_ClassMods.lua: Hunters
-- prefer the visible MH bar, everyone else uses the MH bar.
---@return Frame?
local function GetAnchorBar()
    if ns.playerClass == "HUNTER" then
        if ns.mhBar and ns.mhBar.IsShown and ns.mhBar:IsShown()
            and ns.mhBar.GetAlpha and (ns.SafeNumber(ns.mhBar:GetAlpha()) or 0) > 0 then
            return (ns.mhBar --[[@as Frame]])
        end
        if ns.rangedBar and ns.rangedBar.GetAlpha and (ns.SafeNumber(ns.rangedBar:GetAlpha()) or 0) > 0 then
            return (ns.rangedBar --[[@as Frame]])
        end
        return ((ns.rangedBar or ns.mhBar) --[[@as Frame?]])
    end
    -- Casters have no swing bars: anchor native rows to the Cooldown HUD
    -- frame so their utility container can still init and paint.
    return ((ns.mhBar or ns.rangedBar or ns.cooldownHudFrame) --[[@as Frame?]])
end

---@return boolean
local function GetBuffToggle()
    ---@type SSTSavedDB
    local db = GetDB()
    local playerClass = ns.playerClass
    if type(playerClass) ~= "string" then
        return true
    end
    local key = BUFF_TOGGLE_BY_CLASS[playerClass]
    if not key or not db then
        return true
    end
    return db[key] ~= false
end

---@return boolean
local function GetDebuffToggle()
    ---@type SSTSavedDB
    local db = GetDB()
    if not db then
        return true
    end
    return db.showForeverDebuffIcons ~= false
end

---@return boolean
local function GetStanceToggle()
    ---@type SSTSavedDB
    local db = GetDB()
    if not db then
        return true
    end
    return db.showForeverStanceIcon ~= false
end

--- Buffs for the player's own race only. UnitRace returns (localizedName,
-- raceFile); either token may be used, and an unknown race simply adds nothing.
--  @return (table|nil) array of racial buff spell IDs
---@return number[]?
local function GetPlayerRacialBuffList()
    ---@type (fun(unit: UnitToken):string, string)?
    local unitRace = rawget(_G, "UnitRace")
    if type(unitRace) ~= "function" then
        return nil
    end
    local ok, raceName, raceFile = pcall(unitRace, "player")
    if not ok then
        return nil
    end
    -- A secret race token cannot be used as a table key; SafeString turns it
    -- into nil and the racial list is simply skipped.
    ---@type SSTLuaValue?
    local safeName = ns.SafeString and ns.SafeString(raceName) or raceName
    ---@type SSTLuaValue?
    local safeFile = ns.SafeString and ns.SafeString(raceFile) or raceFile
    if type(safeFile) == "string" then
        local byFile = ns.FOREVER_RACIAL_BUFFS[safeFile]
        if byFile then
            return byFile
        end
    end
    if type(safeName) == "string" then
        return ns.FOREVER_RACIAL_BUFFS[safeName]
    end
    return nil
end

---@return number
local function GetBuffSize()
    ---@type SSTSavedDB
    local db = GetDB()
    local playerClass = ns.playerClass
    local key = nil
    if type(playerClass) == "string" then
        key = BUFF_SIZE_BY_CLASS[playerClass]
    end
    local size = key and db and db[key] or nil
    if type(size) ~= "number" then
        size = ICON_DEFAULT_WIDTH
    end
    ---@cast size number
    if size <= 0 then
        size = ICON_DEFAULT_WIDTH
    end
    return size
end

--- Width and height for a native icon row.
--  The configured value is the WIDTH; the height follows the 30x25 default
--  aspect so the buff and debuff rows always match. Tiny configured values
--  clamp so the icons stay readable.
---@param iconWidth number?
---@return number width, number height
function ns.GetForeverIconDimensions(iconWidth)
    local width = iconWidth
    if type(width) ~= "number" then
        width = ICON_DEFAULT_WIDTH
    end
    ---@cast width number
    if width <= 0 then
        width = ICON_DEFAULT_WIDTH
    end
    local height = width * ICON_HEIGHT_PER_WIDTH
    width = math.floor(width + 0.5)
    height = math.floor(height + 0.5)
    if width < MIN_BUFF_ICON_SIZE then
        width = MIN_BUFF_ICON_SIZE
    end
    if height < MIN_BUFF_ICON_SIZE then
        height = MIN_BUFF_ICON_SIZE
    end
    return width, height
end

--- Buff proc icon width and height.
---@param baseSize number?
---@return number width, number height
function ns.GetForeverBuffIconDimensions(baseSize)
    local base = baseSize
    if type(base) ~= "number" then
        base = GetBuffSize()
    end
    ---@cast base number
    if base <= 0 then
        base = GetBuffSize()
    end
    ---@cast base number?
    return ns.GetForeverIconDimensions(base)
end

---@return number
local function GetDebuffSize()
    ---@type SSTSavedDB
    local db = GetDB()
    local size = db and db.foreverDebuffIconSize or nil
    if type(size) ~= "number" then
        size = ICON_DEFAULT_WIDTH
    end
    ---@cast size number
    if size <= 0 then
        size = ICON_DEFAULT_WIDTH
    end
    return size
end

--- Size of the left-side aspect / stance / form / seal / shield slot.
--  Tracks the primary swing bar height, clamped to the stance icon range,
--  plus one icon step (LEFT_STANCE_SIZE_BONUS) so the active state is easy to
--  read next to the bar.
---@param bar Frame? # anchor bar (defensively probed: only GetHeight is read, under pcall)
---@return number # square icon size in pixels
function ns.GetForeverStanceIconSize(bar)
    local barH = (bar and bar.GetHeight and ns.SafeNumber(bar:GetHeight())) or 18
    if type(barH) ~= "number" or barH <= 0 then barH = 18 end
    if barH < LEFT_STANCE_MIN_SIZE then barH = LEFT_STANCE_MIN_SIZE end
    if barH > LEFT_STANCE_MAX_SIZE then barH = LEFT_STANCE_MAX_SIZE end
    return barH + LEFT_STANCE_SIZE_BONUS
end

--- Determine the left-hand anchor target frame and relative offset.
--  Respects class helper bars on the left (Hunter range helper, Rogue/Druid
--  energy tick, Shaman lightning tracker) so the stance icon never overlaps.
--  @param bar (Frame) anchor bar
--  @return targetFrame, relPoint, xOff, yOff
---@param bar Frame?
---@return Frame?, string, number, number
local function GetLeftAnchorTarget(bar)
    if ns.playerClass == "HUNTER" then
        if ns.hunterRangeHelperBar and ns.hunterRangeHelperBar.IsShown and ns.hunterRangeHelperBar:IsShown()
            and ns.hunterRangeHelperBar.GetAlpha and (ns.SafeNumber(ns.hunterRangeHelperBar:GetAlpha()) or 0) > 0 then
            return (ns.hunterRangeHelperBar --[[@as Frame]]), "LEFT", -3, 0
        end
    elseif ns.playerClass == "ROGUE" then
        if ns.rogueEnergyTickBar and ns.rogueEnergyTickBar.IsShown and ns.rogueEnergyTickBar:IsShown()
            and ns.rogueEnergyTickBar.GetAlpha and (ns.SafeNumber(ns.rogueEnergyTickBar:GetAlpha()) or 0) > 0 then
            return (ns.rogueEnergyTickBar --[[@as Frame]]), "LEFT", -3, 0
        end
    elseif ns.playerClass == "DRUID" then
        if ns.druidEnergyTickBar and ns.druidEnergyTickBar.IsShown and ns.druidEnergyTickBar:IsShown()
            and ns.druidEnergyTickBar.GetAlpha and (ns.SafeNumber(ns.druidEnergyTickBar:GetAlpha()) or 0) > 0 then
            return (ns.druidEnergyTickBar --[[@as Frame]]), "LEFT", -3, 0
        end
    elseif ns.playerClass == "SHAMAN" then
        if ns.shamanLightningContainer and ns.shamanLightningContainer.IsShown and ns.shamanLightningContainer:IsShown()
            and ns.shamanLightningContainer.GetAlpha and (ns.SafeNumber(ns.shamanLightningContainer:GetAlpha()) or 0) > 0 then
            return (ns.shamanLightningContainer --[[@as Frame]]), "LEFT", -3, 0
        end
    end
    return bar, "LEFT", -4, 0
end

---@param frame SSTShapeshiftIconFrame?
---@param r number
---@param g number
---@param b number
---@param a number
local function SetShapeshiftBorderColor(frame, r, g, b, a)
    if not frame or not frame.edges then return end
    for _, edge in ipairs(frame.edges) do
        if edge and edge.SetColorTexture then
            edge:SetColorTexture(r, g, b, a)
        end
    end
end

--- Create the fallback shapeshift/stance icon frame.
--  Used for Warrior stances and Druid forms (from GetShapeshiftFormInfo)
--  and Hunter in-combat missing-aspect alerts.
---@return SSTShapeshiftIconFrame?
local function EnsureShapeshiftIcon()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    if state.shapeshiftIcon then
        return state.shapeshiftIcon
    end
    ---@type boolean, SSTShapeshiftIconFrame?
    local ok, frame = pcall(CreateFrame, "Frame", nil, UIParent)
    if not ok or not frame then
        return nil
    end
    pcall(function()
        frame:SetFrameStrata(AURA_FRAME_STRATA)
        frame:EnableMouse(false)
        local icon = frame:CreateTexture(nil, "BACKGROUND")
        icon:SetAllPoints()
        icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        frame.icon = icon

        local edges = {
            { "TOPLEFT",    -1, 1,  "TOPRIGHT",    1,  1,  "HEIGHT" },
            { "BOTTOMLEFT", -1, -1, "BOTTOMRIGHT", 1,  -1, "HEIGHT" },
            { "TOPLEFT",    -1, 1,  "BOTTOMLEFT",  -1, -1, "WIDTH" },
            { "TOPRIGHT",   1,  1,  "BOTTOMRIGHT", 1,  -1, "WIDTH" },
        }
        frame.edges = {}
        for _, edge in ipairs(edges) do
            local texture = frame:CreateTexture(nil, "OVERLAY", nil, -1)
            texture:SetPoint(edge[1], edge[2], edge[3])
            texture:SetPoint(edge[4], edge[5], edge[6])
            if edge[7] == "HEIGHT" then
                texture:SetHeight(1)
            else
                texture:SetWidth(1)
            end
            texture:SetColorTexture(0, 0, 0, 0.65)
            table.insert(frame.edges, texture)
        end
        frame:Hide()
    end)
    state.shapeshiftIcon = frame
    return frame
end

local STANCE_SPELL_PATTERNS_BY_CLASS = {
    HUNTER = { "^Aspect of " },
    PALADIN = { "^Seal of " },
    WARRIOR = { " Stance$" },
    DRUID = { " Form$", "^Tree of Life" },
    ROGUE = { "^Stealth" },
}

---@param name string?
---@param patterns string[]?
---@return boolean
local function MatchesAnyPattern(name, patterns)
    if type(name) ~= "string" or not patterns then
        return false
    end
    for _, pat in ipairs(patterns) do
        if string.find(name, pat) then
            return true
        end
    end
    return false
end

--- Merge static class stance/aspect IDs with dynamically discovered spellbook and
--  shapeshift-bar IDs so custom WoW Forever ranks/aspects are always included.
---@param className string
---@param baseList number[]?
---@return number[]
local function DiscoverPlayerStanceSpells(className, baseList)
    local merged = {}
    if type(baseList) == "table" then
        AppendUnique(merged, baseList)
    end

    local getNumForms = GetGlobal("GetNumShapeshiftForms") --[[@as (fun():number)?]]
    local getFormInfo = GetGlobal("GetShapeshiftFormInfo") --[[@as (fun(index: number):string, boolean, boolean, number)?]]
    if type(getNumForms) == "function" and type(getFormInfo) == "function" then
        local okNum, numForms = pcall(getNumForms)
        if okNum and not ns.IsSecretValue(numForms) and type(numForms) == "number" and numForms > 0 then
            for i = 1, numForms do
                local ok, _, _, _, spellID = pcall(getFormInfo, i)
                local safeID = ok and ns.SafeNumber and ns.SafeNumber(spellID) or nil
                if type(safeID) == "number" and safeID > 0 then
                    AppendUnique(merged, { safeID })
                end
            end
        end
    end

    local patterns = STANCE_SPELL_PATTERNS_BY_CLASS[className]
    if not patterns then
        return merged
    end

    local cSpellBook = GetGlobal("C_SpellBook") --[[@as table?]]
    if type(cSpellBook) == "table" and type(cSpellBook.GetNumSpellBookSkillLines) == "function"
        and type(cSpellBook.GetSpellBookSkillLineInfo) == "function"
        and type(cSpellBook.GetSpellBookItemInfo) == "function" then
        local bankEnum = GetGlobal("Enum") --[[@as table?]]
        ---@type number
        local playerBank = bankEnum and bankEnum.SpellBookSpellBank and bankEnum.SpellBookSpellBank.Player or 0
        local okLines, numLines = pcall(cSpellBook.GetNumSpellBookSkillLines)
        if okLines and type(numLines) == "number" then
            for lineIdx = 1, numLines do
                local okLine, lineInfo = pcall(cSpellBook.GetSpellBookSkillLineInfo, lineIdx)
                if okLine and type(lineInfo) == "table" and not lineInfo.isGuild and not lineInfo.offSpecID then
                    ---@cast lineInfo table
                    ---@type number
                    local offset = lineInfo.itemIndexOffset or 0
                    ---@type number
                    local count = lineInfo.numSpellBookItems or 0
                    for slot = offset + 1, offset + count do
                        local okItem, itemInfo = pcall(cSpellBook.GetSpellBookItemInfo, slot, playerBank)
                        if okItem and type(itemInfo) == "table" and not itemInfo.isPassive then
                            ---@type number?
                            local sID = ns.SafeNumber and ns.SafeNumber(itemInfo.spellID or itemInfo.actionID) or nil
                            ---@type string?
                            local sName = ns.SafeString and ns.SafeString(itemInfo.name) or nil
                            if not sName and sID and ns.GetSpellInfo then
                                sName = ns.GetSpellInfo(sID)
                            end
                            if type(sID) == "number" and sID > 0 and MatchesAnyPattern(sName, patterns) then
                                AppendUnique(merged, { sID })
                            end
                        end
                    end
                end
            end
        end
    else
        local getNumTabs = GetGlobal("GetNumSpellTabs") --[[@as (fun():number)?]]
        local getTabInfo = GetGlobal("GetSpellTabInfo") --[[@as (fun(tabIndex: number):string, string, number, number, boolean, number, boolean?, number?)?]]
        local getItemInfo = GetGlobal("GetSpellBookItemInfo") --[[@as (fun(slot: number, bookType: string):string, number)?]]
        local getItemName = GetGlobal("GetSpellBookItemName") --[[@as (fun(index: number, bookType: string):string, string, number)?]]
        if type(getNumTabs) == "function" and type(getTabInfo) == "function"
            and type(getItemInfo) == "function" then
            local rawBookSpell = GetGlobal("BOOKTYPE_SPELL")
            local bookSpell = type(rawBookSpell) == "string" and rawBookSpell or "spell"
            local okTabs, numTabs = pcall(getNumTabs)
            if okTabs and type(numTabs) == "number" then
                for tabIdx = 1, numTabs do
                    local okTab, _, _, offset, count = pcall(getTabInfo, tabIdx)
                    if okTab and type(offset) == "number" and type(count) == "number" then
                        for slot = offset + 1, offset + count do
                            local okItem, _, sID = pcall(getItemInfo, slot, bookSpell)
                            local safeID = okItem and ns.SafeNumber and ns.SafeNumber(sID) or nil
                            if type(safeID) == "number" and safeID > 0 then
                                local sName = nil
                                if type(getItemName) == "function" then
                                    local okName, rawName = pcall(getItemName, slot, bookSpell)
                                    if okName then
                                        sName = rawName
                                    end
                                end
                                sName = ns.SafeString and ns.SafeString(sName) or sName
                                if not sName and ns.GetSpellInfo then
                                    sName = ns.GetSpellInfo(safeID)
                                end
                                if MatchesAnyPattern(sName, patterns) then
                                    AppendUnique(merged, { safeID })
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    return merged
end

--- Scan ShapeshiftBar forms for the active form and return its identifying
--  data when readable. On Forever, GetShapeshiftFormInfo returns
--  (texture, isActive, isCastable, spellID), so the 4th return is the active
--  form's spell ID — allowing the cheetah-glow path to detect "Aspect of the
--  Cheetah" (5118) even when the texture is secret in combat.
--  Returns a tri-state so "cannot answer" never reads as "no stance":
--    * a table                      - a verified active form was identified
--    * false                        - the scan ran and found no active form
--    * nil                          - the client could not answer (missing API,
--                                     secret count, or a secret isActive flag)
--  @return (table|boolean|nil) { texture = string|number|nil, spellID = number|nil } | false | nil
---@return SSTStanceState|boolean?
local function GetActiveStanceState()
    local getNumForms = GetGlobal("GetNumShapeshiftForms") --[[@as (fun():number)?]]
    local getFormInfo = GetGlobal("GetShapeshiftFormInfo") --[[@as (fun(index: number):string, boolean, boolean, number)?]]
    if type(getNumForms) ~= "function" or type(getFormInfo) ~= "function" then
        return nil
    end
    local okNum, numForms = pcall(getNumForms)
    if not okNum or not ns.CanAccessValue(numForms) or ns.IsSecretValue(numForms)
        or type(numForms) ~= "number" or numForms <= 0 then
        return nil
    end
    -- Only a scan where every row answered readably may conclude "no
    -- stance" (false). Any failed or unanswerable row means the scan as a
    -- whole cannot prove it, so the result is unknown (nil) unless a
    -- verified active form was already found.
    local scanUnanswerable = false
    for i = 1, numForms do
        local ok, texture, isActive, _, spellID = pcall(getFormInfo, i)
        if not ok then
            scanUnanswerable = true
        elseif ns.IsSecretValue(isActive) or not ns.CanAccessValue(isActive) then
            -- Gate only on the isActive readability; the other fields are
            -- read individually below.
            scanUnanswerable = true
        elseif isActive == true then
            ---@type SSTStanceState
            local state = {}
            if texture ~= nil and not ns.IsSecretValue(texture) and ns.CanAccessValue(texture)
                and texture ~= QUESTION_MARK_ICON then
                state.texture = texture
            end
            local safeSpellID = ns.SafeNumber and ns.SafeNumber(spellID) or nil
            if safeSpellID ~= nil and safeSpellID > 0 then
                state.spellID = safeSpellID
            end
            if state.texture ~= nil or state.spellID ~= nil then
                return state
            end
            -- Active but unidentifiable on either field: unknown, not "no stance".
            scanUnanswerable = true
        end
    end
    if scanUnanswerable then
        return nil
    end
    return false
end

--- Position the stance container. Hoisted so the 150 ms maintenance pass does
--  not allocate a fresh closure on every call.
---@param container Frame
---@param targetFrame Frame?
---@param relPoint string
---@param xOff number
---@param yOff number
---@param size number
local function PositionStanceContainer(container, targetFrame, relPoint, xOff, yOff, size)
    container:ClearAllPoints()
    container:SetPoint("RIGHT", targetFrame, relPoint, xOff, yOff)
    container:SetSize(size, size)
    container:Show()
end

--- Position the shapeshift fallback icon (same rationale as above).
---@param iconFrame SSTShapeshiftIconFrame
---@param targetFrame Frame?
---@param relPoint string
---@param xOff number
---@param yOff number
---@param size number
---@param texture (string|number)?
local function PositionShapeshiftIcon(iconFrame, targetFrame, relPoint, xOff, yOff, size, texture)
    iconFrame:ClearAllPoints()
    iconFrame:SetPoint("RIGHT", targetFrame, relPoint, xOff, yOff)
    iconFrame:SetSize(size, size)
    if iconFrame.icon and iconFrame.icon.SetTexture then
        iconFrame.icon:SetTexture(texture)
    end
    SetShapeshiftBorderColor(iconFrame, 0, 0, 0, 0.65)
    iconFrame:Show()
end

--- Create the Aspect of the Cheetah glow overlay (Forever only).
--  Parented to UIParent (independent of foreverGlowHost's shared bounce
--  animation) and anchored to the stance container or shapeshift icon.
--  @return (Frame|nil) the glow frame
---@return Frame?
local function EnsureCheetahGlow()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    if state.cheetahGlow then
        return state.cheetahGlow
    end
    ---@type boolean, Frame?
    local ok, glow = pcall(CreateFrame, "Frame", nil, UIParent)
    if not ok or not glow then
        return nil
    end
    pcall(function()
        glow:SetFrameStrata(AURA_FRAME_STRATA)
        glow:EnableMouse(false)
        -- Full-square warm rim (the same style the expiring-glow overlays use).
        AddGlowRimEdges(glow, 3, 2, 1.0, 0.85, 0.15, 0.65)
    end)
    local agOk, ag = pcall(glow.CreateAnimationGroup, glow)
    if agOk and ag then
        local aOk, anim = pcall(ag.CreateAnimation, ag, "Alpha")
        if aOk and anim then
            pcall(anim.SetFromAlpha, anim, 0.15)
            pcall(anim.SetToAlpha, anim, 0.65)
            pcall(anim.SetDuration, anim, 0.6)
            pcall(anim.SetOrder, anim, 1)
            pcall(ag.SetLooping, ag, "BOUNCE")
            pcall(ag.Play, ag)
        end
    end
    state.cheetahGlow = glow
    return glow
end

--- Show or hide the cheetah/pack daze-warning glow for the active stance spell ID.
--  @param spellID (number|nil) resolved active stance spell ID, or nil
---@param spellID number?
UpdateCheetahGlow = function(spellID)
    local db = GetDB()
    if (spellID ~= 5118 and spellID ~= 13159) or (db and db.showGlowEffects == false) then -- Aspect of the Cheetah / Pack
        local glow = ns.foreverAura.cheetahGlow
        if glow and glow.Hide then
            glow:Hide()
        end
        return
    end
    ---@type Frame?
    local anchor = ns.foreverAura.stanceContainer or ns.foreverAura.shapeshiftIcon
    if not anchor then
        local glow = ns.foreverAura.cheetahGlow
        if glow and glow.Hide then
            glow:Hide()
        end
        return
    end
    local glow = EnsureCheetahGlow()
    if not glow or not glow.Show then
        return
    end
    if ns.foreverAura.cheetahGlowAnchor ~= anchor then
        pcall(glow.ClearAllPoints, glow)
        pcall(glow.SetAllPoints, glow, anchor)
        ns.foreverAura.cheetahGlowAnchor = anchor
    end
    glow:Show()
end

--- Update the left-side stance icon (native aura slot or shapeshift fallback).
--  Never touches restricted stanceSlot post-creation and never adds a glow to
--  the native stance/aspect slot itself. A verified active form (readable
--  texture or spell ID) shows the fallback icon even while the native slot is
--  unverifiable, so the stance icon displays in and out of combat; the
--  Aspect of the Cheetah additionally pulses a gold rim. Skips every widget
--  write when the layout and icon selection are unchanged.
--  @param bar (Frame) anchor bar
---@param bar Frame?
local function UpdateLeftStanceIcon(bar)
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    if not bar then
        return
    end

    -- Hunter Aspects live in the left Class Utility container unless the user
    -- turned Class Utility off, so never show a second Aspect in the stance slot.
    local stanceVisible = GetStanceToggle()
        and not (ns.playerClass == "HUNTER" and not (SuperSwingTimerDB and SuperSwingTimerDB.showUtilityIcons == false))
    if not stanceVisible then
        if state.stanceIconHidden then
            return
        end
        state.stanceIconHidden = true
        -- Invalidate the layout cache so the row repositions when shown again.
        state.stanceIconBar = nil
        state.stanceIconTexture = nil
        state.stanceIconSpellID = nil
        state.stanceIconGlowEnabled = nil
        if state.stanceContainer and state.stanceContainer.Hide then
            pcall(state.stanceContainer.Hide, state.stanceContainer)
        end
        if state.shapeshiftIcon and state.shapeshiftIcon.Hide then
            state.shapeshiftIcon:Hide()
        end
        UpdateCheetahGlow(nil)
        return
    end
    state.stanceIconHidden = false

    local stanceSize = ns.GetForeverStanceIconSize(bar)
    local targetFrame, relPoint, xOff, yOff = GetLeftAnchorTarget(bar)

    -- Check native stance slot state safely: out of combat when native slot is
    -- confirmed plain shown, stand down so only one icon renders. In combat
    -- (where IsShown() may fail or return a secret boolean), fall through to
    -- the verified form scan below.
    local slotPlainShown = false
    if state.stanceSlot and state.stanceSlot.IsShown then
        local slotShownOk, slotIsShown = pcall(state.stanceSlot.IsShown, state.stanceSlot)
        if slotShownOk and not ns.IsSecretValue(slotIsShown) and slotIsShown == true then
            slotPlainShown = true
        end
    end
    -- Always-display: accept any verified active form while the native slot is
    -- not confirmed shown, so the stance icon reads in and out of combat even
    -- when aura data is restricted. Uses strictly non-secret flags; on Forever
    -- the 4th GetShapeshiftFormInfo return is the active form's spell ID.
    -- Unknown (nil): keep the last confirmed stance instead of blanking the
    -- icon, so a secret read never flashes as "no stance".
    local stanceState = GetActiveStanceState()
    if stanceState == nil and (state.stanceIconTexture ~= nil or state.stanceIconSpellID ~= nil) then
        stanceState = { texture = state.stanceIconTexture, spellID = state.stanceIconSpellID }
    end
    local stanceTexture = type(stanceState) == "table" and stanceState.texture or nil
    local stanceSpellID = type(stanceState) == "table" and stanceState.spellID or nil

    local stanceDb = GetDB()
    local glowEffectsEnabled = not (stanceDb and stanceDb.showGlowEffects == false)

    -- Skip every widget write when the layout and icon selection are unchanged.
    -- ClearAllPoints/SetPoint/SetSize each invalidate the anchor graph, so
    -- rewriting them ~7 times a second for no state change is pure churn.
    if state.stanceIconBar == bar
        and state.stanceIconSize == stanceSize
        and state.stanceIconTarget == targetFrame
        and state.stanceIconRelPoint == relPoint
        and state.stanceIconX == xOff
        and state.stanceIconY == yOff
        and state.stanceIconSlotShown == slotPlainShown
        and state.stanceIconTexture == stanceTexture
        and state.stanceIconSpellID == stanceSpellID
        and state.stanceIconGlowEnabled == glowEffectsEnabled then
        return
    end
    state.stanceIconBar = bar
    state.stanceIconSize = stanceSize
    state.stanceIconTarget = targetFrame
    state.stanceIconRelPoint = relPoint
    state.stanceIconX = xOff
    state.stanceIconY = yOff
    state.stanceIconSlotShown = slotPlainShown
    state.stanceIconTexture = stanceTexture
    state.stanceIconSpellID = stanceSpellID
    state.stanceIconGlowEnabled = glowEffectsEnabled

    -- Reposition and resize ONLY our container frame; the slot child was
    -- anchored via SetAllPoints(stanceContainer) before access restrictions.
    if state.stanceContainer then
        pcall(PositionStanceContainer, state.stanceContainer, targetFrame, relPoint, xOff, yOff, stanceSize)
    end

    if slotPlainShown then
        if state.shapeshiftIcon and state.shapeshiftIcon.Hide then
            state.shapeshiftIcon:Hide()
        end
        UpdateCheetahGlow(stanceSpellID)
        return
    end

    -- Verified active form (Warrior stances, Druid forms, and clients where
    -- Hunter Aspects are exposed as ShapeshiftForms). The stance slot itself
    -- never gets a glow; the cheetah pulses separately.
    if type(stanceState) == "table" then
        local iconFrame = EnsureShapeshiftIcon()
        if iconFrame then
            pcall(PositionShapeshiftIcon, iconFrame, targetFrame, relPoint, xOff, yOff, stanceSize, stanceTexture)
        end
        UpdateCheetahGlow(stanceSpellID)
        return
    end

    if state.shapeshiftIcon and state.shapeshiftIcon.Hide then
        state.shapeshiftIcon:Hide()
    end
    UpdateCheetahGlow(nil)
end

-- Exposed for the headless test suite (same pattern as the other _Test seams).
ns.UpdateLeftStanceIcon = UpdateLeftStanceIcon

--- True when the debuff row currently holds frames.
--  The container's height is derived from its aura frames, so the client hands
--  it back as a SECRET number while the row is populated; an empty flow layout
--  collapses to a plain 1. Comparing that height raises ("attempt to compare a
--  secret number"), so the secrecy probe must always run first. A secret height
--  therefore means "populated" and the buff row anchors to the container
--  instead of computing a pixel offset.
---@param probeOk boolean
---@param height SSTLuaValue # raw GetHeight result, possibly secret
---@return boolean # true when the debuff row reserves space
function ns.IsForeverDebuffRowPopulated(probeOk, height)
    if not probeOk then
        return false
    end
    if not ns.CanAccessValue(height) or ns.IsSecretValue(height) then
        return true
    end
    return type(height) == "number" and height > 1
end

--- Probe the native debuff container for a populated row.
--  @param container (Frame|nil) debuff container
--  @return (boolean) true when the debuff row is populated
---@param container Frame?
---@return boolean
local function IsDebuffRowPopulated(container)
    if not container then
        return false
    end
    local ok, height = pcall(container.GetHeight, container)
    return ns.IsForeverDebuffRowPopulated(ok, height)
end

--- Reposition the native aura rows and the stance icon.
--  Stack order (bottom to top): bar -> target debuffs -> debuff duration text
--  -> player buff procs. Debuffs never move when procs appear; the proc row
--  appears above their text instead of pushing them up.
local function ApplyContainerAnchors()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    local bar = GetAnchorBar()
    if not bar then
        return
    end
    local yOffset = ComputeIconYOffset()
    local buffVisible = GetBuffToggle()
    local debuffPopulated = GetDebuffToggle() and IsDebuffRowPopulated(state.debuffContainer) or false

    -- Target debuffs stay pinned to the bar; the proc row clears their
    -- duration text by anchoring to the debuff container itself. An empty
    -- debuff row collapses the proc row back onto the bar.
    if state.debuffContainer then
        pcall(function()
            state.debuffContainer:ClearAllPoints()
            state.debuffContainer:SetPoint("BOTTOM", bar, "TOP", 0, yOffset)
        end)
    end
    if state.buffContainer then
        local anchorTarget = debuffPopulated and state.debuffContainer or bar
        local anchorOffset = debuffPopulated and DEBUFF_TEXT_CLEARANCE or yOffset
        pcall(function()
            state.buffContainer:ClearAllPoints()
            state.buffContainer:SetPoint("BOTTOM", anchorTarget, "TOP", 0, anchorOffset)
        end)
    end
    if state.utilityContainer then
        -- Standalone Class Utility group anchored directly to UIParent (never
        -- anchored to swing bars), using positions.classUtilityHud offset.
        local offX, offY = 0, 0
        if ns.GetHudGroupOffset then
            offX, offY = ns.GetHudGroupOffset("classUtility")
        end
        pcall(function()
            state.utilityContainer:ClearAllPoints()
            state.utilityContainer:SetPoint("CENTER", UIParent, "CENTER", -280 + offX, -50 + offY)
        end)
    end
    if state.reactiveContainer then
        if state.buffContainer and buffVisible then
            local spacing = GetAuraIconSpacing and GetAuraIconSpacing() or 3
            pcall(function()
                state.reactiveContainer:ClearAllPoints()
                state.reactiveContainer:SetPoint("BOTTOMLEFT", state.buffContainer, "BOTTOMRIGHT", spacing, 0)
            end)
        else
            local anchorTarget = debuffPopulated and state.debuffContainer or bar
            local anchorOffset = debuffPopulated and DEBUFF_TEXT_CLEARANCE or yOffset
            pcall(function()
                state.reactiveContainer:ClearAllPoints()
                state.reactiveContainer:SetPoint("BOTTOM", anchorTarget, "TOP", 0, anchorOffset)
            end)
        end
    end

    UpdateLeftStanceIcon(bar)

    state.lastYOffset = yOffset
    state.lastBuffWidth = state.buffWidth
    state.lastBuffHeight = state.buffHeight
    state.lastDebuffSize = state.debuffSize
    state.lastDebuffPopulated = debuffPopulated
    state.lastBuffVisible = buffVisible
    state.lastAnchorBar = bar
    UpdateForeverGlowEntries()
end

--- Immediately re-anchor the Forever Class Utility AuraContainer to its saved
--- drag offset (called live while dragging in Move Mode).
function ns.RefreshForeverUtilityAnchor()
    local state = ns.foreverAura
    if not state or not state.utilityContainer then return end
    local offX, offY = 0, 0
    if ns.GetHudGroupOffset then
        offX, offY = ns.GetHudGroupOffset("classUtility")
    end
    pcall(function()
        state.utilityContainer:ClearAllPoints()
        state.utilityContainer:SetPoint("CENTER", UIParent, "CENTER", -280 + offX, -50 + offY)
    end)
end

--- Wrap classic icon updaters so they stand down while native Forever containers
-- are live. Functions cannot carry fields in Lua 5.1, so the "already wrapped"
-- state lives in this name-keyed table instead of on the function itself.
local wrappedLegacyUpdaters = {}
local wrappedLegacyComplete = false
local LEGACY_WRAPPED_ICON_UPDATERS = {
    "UpdateHunterAspect",
    "UpdateHunterBuffIcons",
    "UpdateWarriorBuffIcons",
    "UpdatePaladinBuffIcons",
    "UpdateShamanBuffIcons",
    "UpdateDruidBuffIcons",
    "UpdateRogueBuffIcons",
    "UpdateUtilityIcons",
}
function ns.WrapLegacyIconUpdaters()
    if wrappedLegacyComplete then
        return
    end
    local allWrapped = true
    for _, fnName in ipairs(LEGACY_WRAPPED_ICON_UPDATERS) do
        ---@type (fun(...: SSTLuaValue):SSTLuaValue?)
        local orig = ns[fnName]
        if type(orig) == "function" then
            if not wrappedLegacyUpdaters[fnName] then
                ---@type (fun(...: SSTLuaValue):SSTLuaValue?)?
                local wrapped
                wrapped = function(...)
                    -- Only stand down while aura data is actually secret. With a
                    -- readable aura the classic groups keep rendering, which
                    -- preserves the cooldown-only icons the native lists omit.
                    if ns.foreverNativeAuraIcons and ns.IsAuraDataSecret() then
                        if fnName == "UpdateHunterAspect" and ns.hunterAspectIcon and ns.hunterAspectIcon.Hide then
                            ns.hunterAspectIcon:Hide()
                        elseif fnName == "UpdateWarriorBuffIcons" and ns.HideWarriorBuffIconsForForever then
                            ns.HideWarriorBuffIconsForForever()
                        elseif fnName == "UpdateUtilityIcons" and ns.HideUtilityIconsForForever then
                            ns.HideUtilityIconsForForever()
                        end
                        local hadActive = (ns.activeBuffIconCount or 0) ~= 0 or (ns.activeUtilityIconCount or 0) ~= 0
                        ns.activeBuffIconCount = 0
                        ns.activeUtilityIconCount = 0
                        if hadActive and ns.RefreshUpdateLoop then ns.RefreshUpdateLoop() end
                        return
                    end
                    ns._foreverUtilityHidden = false
                    ns._foreverWarriorBuffsHidden = false
                    return orig(...)
                end
                wrappedLegacyUpdaters[fnName] = true
                ns[fnName] = wrapped
            end
        elseif not wrappedLegacyUpdaters[fnName] then
            allWrapped = false
        end
    end
    if allWrapped then
        wrappedLegacyComplete = true
    end
end

--- Create the native groups once the bars and class are known.
--  Safe to call repeatedly; only the first successful call creates frames.
---@return boolean
function ns.InitForeverAuraIcons()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    if ns.foreverNativeAuraIcons and state.initComplete then
        return true
    end
    if not ns.isForever or not ns.hasAuraContainer then
        return false
    end
    if not ns.playerClass or not GetAnchorBar() then
        return false
    end

    state.initAttempts = state.initAttempts + 1
    local buffList = ns.FOREVER_BUFF_SPELLS[ns.playerClass]
    local debuffList = ns.FOREVER_DEBUFF_SPELLS[ns.playerClass]
    local utilityList = ns.FOREVER_UTILITY_SPELLS and ns.FOREVER_UTILITY_SPELLS[ns.playerClass]
    local stanceList = DiscoverPlayerStanceSpells(ns.playerClass,
        ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS[ns.playerClass])
    if stanceList and #stanceList > 0 and ns.FOREVER_STANCE_SPELLS and ns.playerClass then
        ns.FOREVER_STANCE_SPELLS[ns.playerClass] = stanceList
    end
    if not buffList and not debuffList and (#stanceList == 0)
        and not (utilityList and #utilityList > 0) then
        return false
    end

    state.buffSize = GetBuffSize() --[[@as number]]
    state.buffWidth, state.buffHeight = ns.GetForeverBuffIconDimensions(state.buffSize)
    state.debuffSize = GetDebuffSize() --[[@as number]]
    state.debuffWidth, state.debuffHeight = ns.GetForeverIconDimensions(state.debuffSize)

    -- Class list + shared buffs + the player's own racials. The class list
    -- itself stays pure; nothing from another class is merged into it.
    local containerBuffList = nil
    if buffList then
        containerBuffList = {}
        AppendUnique(containerBuffList, buffList)
        AppendUnique(containerBuffList, ns.FOREVER_SHARED_BUFFS)
        local racials = GetPlayerRacialBuffList()
        if racials then
            AppendUnique(containerBuffList, racials)
        end
    end

    state.needsBuff = containerBuffList ~= nil and #containerBuffList > 0
    if state.needsBuff and not state.buffContainer then
        local container = CreateAuraGroupContainer("forever_buffs", "player", "HELPFUL", containerBuffList, {
            size = state.buffSize,
            width = state.buffWidth,
            height = state.buffHeight,
            withBar = false,
            withCooldown = true,
            withGlow = true,
            glowGroupKey = "forever_buffs",
            maxDuration = PROC_MAX_DURATION,
        })
        if container then
            state.buffContainer = container
        else
            state.initError = "buff container creation failed"
        end
    end

    -- Add native single-slot stance icon in its own container if available (zero glow).
    state.needsStance = stanceList ~= nil and #stanceList > 0
    if state.needsStance and not state.stanceContainer then
        -- Secure container: creation is refused in combat lockdown, the
        -- same deferral CreateAuraGroupContainer applies; the bounded
        -- retry / maintenance recreation picks it up out of lockdown.
        local stanceLockdown = false
        if type(InCombatLockdown) == "function" then
            local lockOk, lockVal = pcall(InCombatLockdown)
            stanceLockdown = lockOk and lockVal == true
        end
        local stanceContainer = nil
        if not stanceLockdown then
            stanceContainer = CreateAuraContainerFrame()
        else
            state.initError = (state.initError and (state.initError .. "; ") or "")
                .. "stance container deferred (combat lockdown)"
        end
        if stanceContainer then
            local stanceSize = ns.GetForeverStanceIconSize(GetAnchorBar())
            pcall(function()
                stanceContainer:SetSize(stanceSize, stanceSize)
                stanceContainer:SetFrameStrata(AURA_FRAME_STRATA)
                stanceContainer:SetUnit("player")
                stanceContainer:SetEnabled(true)
                stanceContainer:Show()
            end)
            state.stanceContainer = stanceContainer

            if stanceContainer.AddAuraSlot then
                local stanceMap = ns.BuildAuraSpellIDMap(stanceList)
                local slotOk, slotFrame = pcall(stanceContainer.AddAuraSlot, stanceContainer, "forever_stance", "HELPFUL",
                    {
                        candidateFilters = { includeSpellIDs = stanceMap },
                        initializeFrame = function(frame)
                            StyleAuraButton(frame, {
                                size = stanceSize,
                                isSlot = true,
                                withBar = false,
                                withCooldown = false,
                                withGlow = false,
                                hideDurationText = true,
                            })
                        end,
                    })
                if slotOk and slotFrame then
                    state.stanceSlot = slotFrame
                end
            end
        end
    end

    state.needsDebuff = debuffList ~= nil and #debuffList > 0
    if state.needsDebuff and not state.debuffContainer then
        -- "PLAYER" is the client's own-caster filter (AuraUtil.lua:274:
        -- "Include only auras that were cast by the player, or by the player's
        -- pet or vehicle"). That is what keeps another hunter's Serpent Sting
        -- or another shaman's Flame Shock off this row when several are on the
        -- same mob.
        local container = CreateAuraGroupContainer("forever_debuffs", "target", "HARMFUL|PLAYER", debuffList, {
            size = state.debuffSize,
            width = state.debuffWidth,
            height = state.debuffHeight,
            withBar = true,
            withCooldown = true,
            withGlow = true,
            glowGroupKey = "forever_debuffs",
        })
        if container then
            state.debuffContainer = container
        else
            state.initError = (state.initError and (state.initError .. "; ") or "")
                .. "debuff container creation failed"
        end
    end

    -- Class Utility container: long buffs (shouts/blessings/flasks/elixirs)
    -- at the 7200s cap, stacked above the proc row. Always created when the
    -- class has utility spells or shared longs exist (casters included).
    local containerUtilityList = {}
    if utilityList then
        AppendUnique(containerUtilityList, utilityList)
    end
    AppendUnique(containerUtilityList, ns.FOREVER_SHARED_LONG_BUFFS)
    state.needsUtility = #containerUtilityList > 0
    if state.needsUtility and not state.utilityContainer then
        -- Omit maxDuration: Blizzard_AuraContainerUtil implicitly rejects all
        -- permanent auras (duration == 0) when maxDuration ~= nil, which would
        -- hide Aspect of the Beast and other permanent utility buffs. The
        -- container already filters strictly via includeSpellIDs.
        local container = CreateAuraGroupContainer("forever_utility", "player", "HELPFUL", containerUtilityList, {
            size = state.buffSize,
            width = state.buffWidth,
            height = state.buffHeight,
            withBar = false,
            withCooldown = true,
            withGlow = true,
            glowGroupKey = "forever_utility",
        })
        if container then
            state.utilityContainer = container
            state.utilityWidth = state.buffWidth
            state.utilityHeight = state.buffHeight
        else
            state.initError = (state.initError and (state.initError .. "; ") or "")
                .. "utility container creation failed"
        end
    end

    if not state.buffContainer and not state.debuffContainer and not state.stanceContainer
        and not state.utilityContainer then
        return false
    end

    state.initComplete = (not state.needsBuff or state.buffContainer ~= nil)
        and (not state.needsDebuff or state.debuffContainer ~= nil)
        and (not state.needsUtility or state.utilityContainer ~= nil)
        and (not state.needsStance or state.stanceContainer ~= nil)
    if not ns.foreverNativeAuraIcons then
        ns.foreverNativeAuraIcons = true
        ns.WrapLegacyIconUpdaters()
    end
    -- The native containers drive their own updates. Zero the classic counter
    -- so ns.HasActiveTimers does not keep the swing loop alive for icons that
    -- are no longer rendered by the legacy path.
    ns.activeBuffIconCount = 0
    ApplyContainerAnchors()
    ns.UpdateForeverAuraIcons(0)
    return state.initComplete == true
end

--- Resize every frame the container has allocated for a group.
--  Layout options control spacing, but the button frames keep their own size,
--  so a settings change must resize the allocated frames as well. Each call is
--  pcall-protected: frames are inaccessible to tainted code while aura data is
--  secret, and the next unrestricted tick picks the new size up.
--  @param container (Frame) aura container
--  @param groupKey (string) registered group key
--  @param width (number) new icon width
--  @param height (number) new icon height
---@param container SSTForeverAuraContainer?
---@param groupKey string
---@param width number
---@param height number
local function ResizeGroupFrames(container, groupKey, width, height)
    if not container or not container.GetAuraGroupFrameCount
        or not container.GetAuraGroupFrame then
        return
    end
    local ok, count = pcall(container.GetAuraGroupFrameCount, container, groupKey)
    if not ok then
        return
    end
    -- The count is derived from aura frames and can be secret; a numeric for
    -- limit would raise, so scrub it before the loop.
    local frameCount = ns.SafeNumber and ns.SafeNumber(count) or nil
    if type(frameCount) ~= "number" then
        return
    end
    for index = 1, frameCount do
        local frameOk, frame = pcall(container.GetAuraGroupFrame, container, groupKey, index)
        if frameOk and frame and frame.SetSize then
            pcall(frame.SetSize, frame, width, height)
        end
    end
end

local maintainTimer = 0
local MAINTAIN_INTERVAL = 0.15

--- Gap between native aura icons, from the settings (3 px shipped default).
--  Clamped to 0..12 so a corrupted DB value cannot collapse or explode the row.
--  @return (number) spacing in pixels
GetAuraIconSpacing = function()
    ---@type SSTSavedDB
    local db = GetDB()
    local spacing = db and ns.SafeNumber(db.foreverAuraIconSpacing)
    if spacing == nil then
        return 3
    end
    if spacing < 0 then return 0 end
    if spacing > 12 then return 12 end
    return spacing
end

--- Per-frame maintenance for the native groups and left stance slot.
--  Accumulates elapsed time to throttle periodic maintenance passes.
--  Pass 0 or nil to force an immediate un-throttled update.
---@param elapsed number?
function ns.UpdateForeverAuraIcons(elapsed)
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    if not ns.foreverNativeAuraIcons then
        return
    end

    if type(elapsed) == "number" and elapsed > 0 then
        maintainTimer = maintainTimer + elapsed
        if maintainTimer < MAINTAIN_INTERVAL then
            return
        end
        maintainTimer = maintainTimer - MAINTAIN_INTERVAL
        if maintainTimer < 0 then
            maintainTimer = 0
        end
    else
        maintainTimer = 0
    end

    ns.WrapLegacyIconUpdaters()

    -- Recreate any container whose first creation failed or was deferred
    -- (combat lockdown) once creation is safe again. Init is idempotent
    -- per container; _recreating stops its trailing maintenance pass from
    -- recursing back into this check.
    if not state._recreating then
        local lockdownNow = false
        if type(InCombatLockdown) == "function" then
            local lockOk, lockVal = pcall(InCombatLockdown)
            lockdownNow = lockOk and lockVal == true
        end
        local missingContainer = (state.needsBuff and not state.buffContainer)
            or (state.needsDebuff and not state.debuffContainer)
            or (state.needsUtility and not state.utilityContainer)
            or (state.needsStance and not state.stanceContainer)
        if missingContainer and not lockdownNow then
            state._recreating = true
            ns.InitForeverAuraIcons()
            state._recreating = false
        end
    end

    local buffVisible = GetBuffToggle() and ns.IsAuraDataSecret()
    local debuffVisible = GetDebuffToggle()
    local utilityDb = GetDB()
    local utilityVisible = (not utilityDb or utilityDb.showUtilityIcons ~= false) and ns.IsAuraDataSecret()

    if state.buffContainer and state._shownBuff ~= buffVisible then
        local fn = buffVisible and state.buffContainer.Show or state.buffContainer.Hide
        if fn and pcall(fn, state.buffContainer) then
            state._shownBuff = buffVisible
        end
    end
    if state.debuffContainer and state._shownDebuff ~= debuffVisible then
        local fn = debuffVisible and state.debuffContainer.Show or state.debuffContainer.Hide
        if fn and pcall(fn, state.debuffContainer) then
            state._shownDebuff = debuffVisible
        end
    end
    if state.utilityContainer and state._shownUtility ~= utilityVisible then
        local fn = utilityVisible and state.utilityContainer.Show or state.utilityContainer.Hide
        if fn and pcall(fn, state.utilityContainer) then
            state._shownUtility = utilityVisible
        end
    end

    -- Size or spacing changes require a fresh layout definition. Both rows share
    -- the same 30x25 icon shape, so each row resizes with its own width/height pair.
    local buffSize = GetBuffSize()
    local buffWidth, buffHeight = ns.GetForeverBuffIconDimensions(buffSize)
    local debuffSize = GetDebuffSize()
    local debuffWidth, debuffHeight = ns.GetForeverIconDimensions(debuffSize)
    local auraSpacing = GetAuraIconSpacing()
    local spacingChanged = auraSpacing ~= state.auraIconSpacing
    -- Recorded as applied only after every layout branch below succeeds;
    -- a failed pcall must retry next pass instead of looking applied.
    local spacingLayoutOk = true
    if (buffWidth ~= state.buffWidth or buffHeight ~= state.buffHeight or spacingChanged)
        and state.buffContainer then
        local ok = pcall(function()
            state.buffContainer:SetAuraGroupLayout("forever_buffs", {
                elementWidth = buffWidth,
                elementHeight = buffHeight,
                elementSpacing = auraSpacing,
            })
            ResizeGroupFrames(state.buffContainer, "forever_buffs", buffWidth, buffHeight)
            ResizeForeverGlowOverlays("forever_buffs", buffWidth, buffHeight)
        end)
        if ok then
            state.buffSize = buffSize --[[@as number]]
            state.buffWidth = buffWidth
            state.buffHeight = buffHeight
        else
            spacingLayoutOk = false
        end
    end
    if (debuffWidth ~= state.debuffWidth or debuffHeight ~= state.debuffHeight or spacingChanged)
        and state.debuffContainer then
        local ok = pcall(function()
            state.debuffContainer:SetAuraGroupLayout("forever_debuffs", {
                elementWidth = debuffWidth,
                elementHeight = debuffHeight,
                elementSpacing = auraSpacing,
            })
            ResizeGroupFrames(state.debuffContainer, "forever_debuffs", debuffWidth, debuffHeight)
            ResizeForeverGlowOverlays("forever_debuffs", debuffWidth, debuffHeight)
        end)
        if ok then
            state.debuffSize = debuffSize --[[@as number]]
            state.debuffWidth = debuffWidth
            state.debuffHeight = debuffHeight
        else
            spacingLayoutOk = false
        end
    end
    if state.utilityContainer and (buffWidth ~= state.utilityWidth or buffHeight ~= state.utilityHeight or spacingChanged) then
        local ok = pcall(function()
            state.utilityContainer:SetAuraGroupLayout("forever_utility", {
                elementWidth = buffWidth,
                elementHeight = buffHeight,
                elementSpacing = auraSpacing,
            })
            ResizeGroupFrames(state.utilityContainer, "forever_utility", buffWidth, buffHeight)
            ResizeForeverGlowOverlays("forever_utility", buffWidth, buffHeight)
        end)
        if ok then
            state.utilityWidth = buffWidth
            state.utilityHeight = buffHeight
        else
            spacingLayoutOk = false
        end
    end
    if spacingLayoutOk then
        state.auraIconSpacing = auraSpacing
    end

    -- Re-anchor only when something that affects the layout changed. The
    -- debuff row contributes a populated flag, never a secret height.
    local yOffset = ComputeIconYOffset()
    local anchorBar = GetAnchorBar()
    local debuffPopulated = GetDebuffToggle() and IsDebuffRowPopulated(state.debuffContainer) or false
    local buffChanged = buffVisible ~= state.lastBuffVisible
    local debuffVisChanged = debuffVisible ~= state.lastDebuffVisible
    if buffChanged or debuffVisChanged then
        state.lastBuffVisible = buffVisible
        state.lastDebuffVisible = debuffVisible
        ns.RefreshForeverAuraGlows()
    end
    if anchorBar and (anchorBar ~= state.lastAnchorBar
            or yOffset ~= state.lastYOffset
            or buffWidth ~= state.lastBuffWidth
            or buffHeight ~= state.lastBuffHeight
            or debuffSize ~= state.lastDebuffSize
            or debuffPopulated ~= state.lastDebuffPopulated
            or spacingChanged
            or buffChanged) then
        ApplyContainerAnchors()
    else
        UpdateLeftStanceIcon(anchorBar)
    end
    if ns.UpdateForeverReactiveProcs then
        ns.UpdateForeverReactiveProcs()
    end
end

-- ============================================================
-- 6b. Secret-Safe Reactive Proc Row (Counterattack, Mongoose Bite, Overpower, Revenge, Riposte)
-- ============================================================
-- Native AuraContainers filter HELPFUL unit auras and never render reactive
-- parry/dodge abilities. This row uses C_SpellActivationOverlay and
-- C_Spell.IsSpellUsable (both plain non-secret booleans on Forever) so
-- reactive procs appear immediately alongside the Forever buff row.

---@class SSTForeverReactiveIcon : Frame
---@field texture Texture
---@field glowEdges Texture[]?
---@field _lastTex (string|number)?
---@field _lastSpellId integer?

---@type SSTForeverReactiveIcon[]
local reactiveIconPool = {}
local REACTIVE_FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"
---@type integer[]
local activeReactiveSpellIds = {}

---@param spellId integer
---@return (string|number)?
local function ResolveReactiveTexture(spellId)
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellTexture) == "function" then
        ---@type boolean, (string|number)?
        local ok, tex = pcall(cSpell.GetSpellTexture, spellId)
        if ok and tex and not (ns.IsSecretValue and ns.IsSecretValue(tex)) then
            return tex
        end
    end
    if type(GetSpellTexture) == "function" then
        ---@type boolean, (string|number)?
        local ok, tex = pcall(GetSpellTexture, spellId)
        if ok and tex and not (ns.IsSecretValue and ns.IsSecretValue(tex)) then
            return tex
        end
    end
    return nil
end

---@param parent Frame
---@return SSTForeverReactiveIcon
local function CreateReactiveIcon(parent)
    ---@type SSTForeverReactiveIcon
    local icon = CreateFrame("Frame", nil, parent)
    icon:EnableMouse(false)
    local tex = icon:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(icon)
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon.texture = tex

    -- Gold 1px reactive rim
    local function makeEdge()
        local e = icon:CreateTexture(nil, "OVERLAY", nil, 6)
        e:SetColorTexture(1.0, 0.82, 0.15, 0.95)
        if e.SetBlendMode then pcall(e.SetBlendMode, e, "ADD") end
        return e
    end
    local top = makeEdge()
    top:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
    top:SetPoint("TOPRIGHT", icon, "TOPRIGHT", 1, 1)
    top:SetHeight(1.5)
    local bottom = makeEdge()
    bottom:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT", -1, -1)
    bottom:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
    bottom:SetHeight(1.5)
    local left = makeEdge()
    left:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
    left:SetPoint("BOTTOMLEFT", icon, "BOTTOMLEFT", -1, -1)
    left:SetWidth(1.5)
    local right = makeEdge()
    right:SetPoint("TOPRIGHT", icon, "TOPRIGHT", 1, 1)
    right:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
    right:SetWidth(1.5)
    icon.glowEdges = { top, bottom, left, right }
    icon:Hide()
    return icon
end

function ns.UpdateForeverReactiveProcs()
    if not ns.isForever or not ns.foreverNativeAuraIcons then
        return
    end
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    local db = GetDB()
    local showProcs = GetBuffToggle() and ns.IsAuraDataSecret()
    local reactiveList = ns.REACTIVE_PROC_SPELLS and ns.playerClass and ns.REACTIVE_PROC_SPELLS[ns.playerClass] or nil
    if not showProcs or type(reactiveList) ~= "table" or not ns.IsReactiveProcActive then
        for i = 1, #reactiveIconPool do
            reactiveIconPool[i]:Hide()
        end
        if state.reactiveContainer and state.reactiveContainer.Hide then
            state.reactiveContainer:Hide()
        end
        return
    end

    local count = 0
    for i = 1, #reactiveList do
        local entry = reactiveList[i]
        local active, activeId = ns.IsReactiveProcActive(entry)
        if active then
            count = count + 1
            activeReactiveSpellIds[count] = activeId or entry.spellId
        end
    end

    if count == 0 then
        for i = 1, #reactiveIconPool do
            reactiveIconPool[i]:Hide()
        end
        if state.reactiveContainer and state.reactiveContainer.Hide then
            state.reactiveContainer:Hide()
        end
        return
    end

    if not state.reactiveContainer then
        local c = CreateFrame("Frame", "SuperSwingTimerForeverReactiveRow", UIParent)
        c:SetFrameStrata(AURA_FRAME_STRATA)
        c:EnableMouse(false)
        state.reactiveContainer = c
        ApplyContainerAnchors()
    end

    local container = state.reactiveContainer
    if not container then return end
    state.reactiveIcons = reactiveIconPool

    local iconW = state.buffWidth or 30
    local iconH = state.buffHeight or 25
    local spacing = GetAuraIconSpacing()
    local totalW = (count * iconW) + ((count - 1) * spacing)
    container:SetSize(math.max(1, totalW), math.max(1, iconH))
    local glowOn = not db or db.showGlowEffects ~= false

    for i = 1, count do
        local slot = reactiveIconPool[i]
        if not slot then
            slot = CreateReactiveIcon(container)
            reactiveIconPool[i] = slot
        end
        local spellId = activeReactiveSpellIds[i]
        local resolvedTex = ResolveReactiveTexture(spellId) or REACTIVE_FALLBACK_ICON
        if slot._lastSpellId ~= spellId or slot._lastTex ~= resolvedTex then
            slot._lastSpellId = spellId
            slot._lastTex = resolvedTex
            slot.texture:SetTexture(resolvedTex)
        end
        slot:SetSize(iconW, iconH)
        slot:ClearAllPoints()
        slot:SetPoint("LEFT", container, "LEFT", (i - 1) * (iconW + spacing), 0)
        if slot.glowEdges then
            for j = 1, #slot.glowEdges do
                if glowOn then slot.glowEdges[j]:Show() else slot.glowEdges[j]:Hide() end
            end
        end
        slot:Show()
    end
    for i = count + 1, #reactiveIconPool do
        reactiveIconPool[i]:Hide()
    end
    container:Show()
end

-- ============================================================
-- 7. Hand-over between the classic and native icon rows
-- ============================================================
-- The classic per-class icon groups are NOT wrapped or disabled. They keep
-- running exactly as before and simply hide themselves while aura data is
-- secret, because ns.UnitAura correctly returns nil instead of reading a
-- restricted field. That preserves every classic feature while auras are
-- readable (cooldown-only icons such as Kill Command / Readiness / Lay on
-- Hands, the 4 s glow, the exact duration formatting).
--
-- The native buff row is shown only while ns.IsAuraDataSecret() is true, so
-- the two rows never display the same aura at the same time. The native
-- debuff row is additive: it is the requested "own icon group" for target
-- debuffs and is shown independently of the classic thin bars.

-- ============================================================
-- 8. Initialization events
-- ============================================================
-- The swing bars are created during the addon's ADDON_LOADED handler, so the
-- containers are created on PLAYER_LOGIN / PLAYER_ENTERING_WORLD once the
-- bars and the player class exist. A light OnUpdate retries a bounded number
-- of times (for load-order and target-frame timing) and then keeps the two
-- rows anchored above the primary bar.
if ns.isForever and ns.hasAuraContainer then
    local initFrame = CreateFrame("Frame")
    initFrame:RegisterEvent("PLAYER_LOGIN")
    initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    initFrame:SetScript("OnEvent", function()
        ns.InitForeverAuraIcons()
    end)

    local elapsedSinceRetry = 0
    local maintainAccum = 0
    local maintainHookRegistered = false
    if type(ns.RegisterNamedOnUpdateHook) == "function" then
        maintainHookRegistered = true
        ns.RegisterNamedOnUpdateHook("forever-maintain", function(elapsed)
            maintainAccum = maintainAccum + (elapsed or 0)
            if maintainAccum < 0.15 then return end
            local dt = maintainAccum
            maintainAccum = 0
            if ns.foreverNativeAuraIcons and ns.UpdateForeverAuraIcons then
                ns.UpdateForeverAuraIcons(dt)
            end
        end)
    end
    initFrame:SetScript("OnUpdate", function(_, elapsed)
        if ns.foreverNativeAuraIcons then
            ns.UpdateForeverAuraIcons(elapsed)
            if maintainHookRegistered and ns.foreverAura and ns.foreverAura.initComplete == true then
                initFrame:SetScript("OnUpdate", nil)
            end
            return
        end
        -- Secure containers cannot be created in combat lockdown; defer
        -- before counting this as an init attempt.
        if type(InCombatLockdown) == "function" then
            local lockOk, lockVal = pcall(InCombatLockdown)
            if lockOk and lockVal == true then
                return
            end
        end
        elapsedSinceRetry = elapsedSinceRetry + (elapsed or 0)
        if elapsedSinceRetry < 0.5 then
            return
        end
        elapsedSinceRetry = 0
        if ns.foreverAura.initAttempts >= 20 then
            -- Native setup failed permanently: the classic groups were never
            -- suppressed, so nothing else needs to be restored.
            if maintainHookRegistered then
                initFrame:SetScript("OnUpdate", nil)
            end
            return
        end
        ns.InitForeverAuraIcons()
    end)
    ns.foreverAura.initFrame = initFrame
end

-- ============================================================
-- 9. Diagnostics
-- ============================================================
--- Safe display value for the debuff container height.
--  Never compares a secret number: the probe is classified first.
--  @return (number|string) plain height in pixels, or "secret"/"none"/"unreadable"
local function GetDebuffRowProbe()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    local container = state.debuffContainer
    if not container then
        return "none"
    end
    local ok, height = pcall(container.GetHeight, container)
    if not ok then
        return "unreadable"
    end
    if ns.IsSecretValue(height) then
        return "secret"
    end
    return type(height) == "number" and height or "nil"
end

--- Snapshot of the Forever aura subsystem for /sst diag.
---@return table # plain diagnostic values
function ns.GetForeverAuraDiagnostics()
    ---@type SSTForeverAuraState
    local state = ns.foreverAura
    ---@type integer|string?
    local buffCount = nil
    ---@type integer|string?
    local debuffCount = nil
    if state.buffContainer and state.buffContainer.GetAuraGroupFrameCount then
        local ok, count = pcall(state.buffContainer.GetAuraGroupFrameCount, state.buffContainer,
            "forever_buffs")
        if ok then
            if ns.SafeNumber then
                local plain = ns.SafeNumber(count)
                buffCount = plain ~= nil and plain or "secret"
            else
                buffCount = count
            end
        end
    end
    if state.debuffContainer and state.debuffContainer.GetAuraGroupFrameCount then
        local ok, count = pcall(state.debuffContainer.GetAuraGroupFrameCount, state.debuffContainer,
            "forever_debuffs")
        if ok then
            if ns.SafeNumber then
                local plain = ns.SafeNumber(count)
                debuffCount = plain ~= nil and plain or "secret"
            else
                debuffCount = count
            end
        end
    end
    local buffSpells = 0
    local debuffSpells = 0
    local stanceSpells = 0
    if ns.playerClass then
        local buffList = ns.FOREVER_BUFF_SPELLS[ns.playerClass]
        local debuffList = ns.FOREVER_DEBUFF_SPELLS[ns.playerClass]
        local stanceList = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS[ns.playerClass]
        buffSpells = buffList and #buffList or 0
        debuffSpells = debuffList and #debuffList or 0
        stanceSpells = stanceList and #stanceList or 0
    end
    -- Glow diagnostics: what the overlay chain is actually doing, so /sst diag
    -- can tell "glow disabled" from "overlay registered but never animated".
    local glowAlphaMax = 0
    local glowAlphaSecret = false
    local glowDurObjCount = 0
    for i = 1, #foreverGlowEntries do
        local entry = foreverGlowEntries[i]
        local overlay = entry and entry.overlay
        if overlay and overlay.GetAlpha then
            local ok, alpha = pcall(overlay.GetAlpha, overlay)
            if ok and alpha then
                if ns.IsSecretValue(alpha) then
                    glowAlphaSecret = true
                    if glowAlphaMax < 1 then
                        glowAlphaMax = 1
                    end
                elseif type(alpha) == "number" and alpha > glowAlphaMax then
                    glowAlphaMax = alpha
                end
            end
        end
        if entry and entry.durationObj then
            glowDurObjCount = glowDurObjCount + 1
        end
    end
    local glowHostShown = false
    if foreverGlowHost and pcall(foreverGlowHost.IsShown, foreverGlowHost) then
        local ok, shown = pcall(foreverGlowHost.IsShown, foreverGlowHost)
        glowHostShown = ok and shown == true
    end

    return {
        isForever = ns.isForever,
        hasAuraContainer = ns.hasAuraContainer,
        nativeActive = ns.foreverNativeAuraIcons,
        buffContainer = state.buffContainer ~= nil,
        debuffContainer = state.debuffContainer ~= nil,
        stanceContainer = state.stanceContainer ~= nil,
        stanceSlot = state.stanceSlot ~= nil,
        shapeshiftIcon = state.shapeshiftIcon ~= nil,
        buffFrames = buffCount,
        debuffFrames = debuffCount,
        buffWidth = state.buffWidth,
        buffHeight = state.buffHeight,
        debuffWidth = state.debuffWidth,
        debuffHeight = state.debuffHeight,
        debuffRow = GetDebuffRowProbe(),
        stanceIconSize = ns.GetForeverStanceIconSize(GetAnchorBar()),
        buffSpells = buffSpells,
        debuffSpells = debuffSpells,
        stanceSpells = stanceSpells,
        auraSecret = ns.IsAuraDataSecret(),
        initAttempts = state.initAttempts,
        initError = state.initError,
        glowHostShown = glowHostShown,
        curveReady = GetForeverExpiringGlowCurve() ~= nil,
        glowAlphaMax = glowAlphaMax,
        glowAlphaSecret = glowAlphaSecret,
        glowEntriesWithDurationObj = glowDurObjCount,
    }
end

if WoWUnit then ---@diagnostic disable-line: undefined-global
    ns._TestForeverStyleAuraButton = StyleAuraButton
    ns._TestForeverGlowTick = UpdateForeverGlowEntries
    ns._TestUpdateCheetahGlow = UpdateCheetahGlow
    ---@param entries SSTGlowEntry[]
    ---@return SSTGlowEntry[]
    ns._TestSwapForeverGlowEntries = function(entries)
        local prev = foreverGlowEntries
        foreverGlowEntries = entries
        return prev
    end
    ns._TestGetForeverGlowHost = function()
        return foreverGlowHost
    end
end
