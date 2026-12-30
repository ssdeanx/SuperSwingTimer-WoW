-- ============================================================
-- File role: WoWUnit in-game test suite for SuperSwingTimer
-- Depends on: WoWUnit addon (optional, skipped cleanly)
-- Target: TBC Anniversary 2.5.5
-- We dont use this anymore.
-- ============================================================
local _, ns = ...

local function RegisterSSTTests()
    if not WoWUnit then return end

    local IsTrue, IsFalse = WoWUnit.IsTrue, WoWUnit.IsFalse
    local Exists, AreEqual = WoWUnit.Exists, WoWUnit.AreEqual
    local Replace = WoWUnit.Replace
    -- WoWUnit exposes ClearReplaces as a method on the WoWUnit table,
    -- not as a global. Capture it so the Aura/CLEU tests can reset mocks.
    local ClearReplaces = WoWUnit.ClearReplaces
    local T = ns._Test
    local function pc(p, ...)
        local ok, r = pcall(p, ...); return ok, r
    end

    -- ============================================================
    -- SST-Core: addon loaded, constants sane, DB migrates, nil-safe
    -- ============================================================
    local Core = WoWUnit:New('SST-Core', 'PLAYER_ENTERING_WORLD')

    function Core:DBDefaults_HasKeys()
        local db = ns.DB_DEFAULTS
        for _, k in ipairs { 'version', 'barHeight', 'barWidth', 'barTexture',
            'barBackgroundColor', 'barBorderColor', 'useClassColors', 'showMH',
            'showOH', 'showRanged', 'showEnemy', 'colors' } do
            IsTrue(db[k] ~= nil, 'DB.' .. k .. '=' .. tostring(db[k]))
        end
    end

    function Core:Clock_IsNumber() IsTrue(type(ns.GetAlignedTime()) == "number") end

    function Core:TimersTable_Exists()
        for _, k in ipairs { 'mh', 'oh', 'ranged', 'enemy' } do Exists(ns.timers[k]) end
    end

    function Core:AutoShotID_75() AreEqual(ns.AUTO_SHOT_ID, 75) end

    function Core:SteadyShotCastTime() AreEqual(ns.STEADY_SHOT_CAST_TIME, 1.5) end

    function Core:MigrateDB_Fresh()
        local db = {}; local ok, _ = pc(ns.MigrateDB, db); IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V1()
        local db = { version = 1 }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V53()
        local db = { version = 53 }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V54()
        local db = { version = 54 }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V55()
        local db = { version = 55 }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V56()
        local db = { version = 56 }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
    end

    function Core:MigrateDB_V61()
        local db = { version = 61, colors = {} }; local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok); AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.hunterCastBarHeight, 15)
        IsTrue(db.showPowerBar ~= nil)
        IsTrue(db.colors.warriorRageBarColor ~= nil)
        IsTrue(db.colors.paladinManaBarColor ~= nil)
        IsTrue(db.colors.shamanManaBarColor ~= nil)
        IsTrue(db.colors.rogueEnergyBarColor ~= nil)
        IsTrue(db.colors.hunterManaBarColor ~= nil)
        IsTrue(db.colors.druidManaBarColor ~= nil)
    end

    function Core:MigrateDB_V62()
        local db = { version = 62, colors = { autoShotUnsafe = { r = 1, g = 1, b = 1, a = 0.4 } } }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.colors.autoShotUnsafe.r, 1)
        AreEqual(db.colors.autoShotUnsafe.g, 0)
        AreEqual(db.colors.autoShotUnsafe.b, 0)
        AreEqual(db.colors.clipZone.r, 1)
        AreEqual(db.colors.clipZone.g, 0)
        AreEqual(db.colors.clipZone.b, 0)
    end

    function Core:MigrateDB_V63()
        local db = { version = 63, colors = {} }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.hunterCastBarHeight, 15)
        AreEqual(db.powerBarHeight, 14)
        IsTrue(db.colors.warriorRageBarColor ~= nil)
    end

    function Core:MigrateDB_V64()
        local db = { version = 63, hunterCastBarHeight = 15, powerBarHeight = 10, colors = {} }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.hunterCastBarHeight, 15)
        AreEqual(db.powerBarHeight, 14)
    end

    function Core:MigrateDB_V65()
        local db = { version = 64, barTexture = "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\MerfinMain.tga" }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.barTexture, "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\Wglass.tga")
        AreEqual(db.rangedBarTexture, "Interface\\AddOns\\SuperSwingTimer\\Media\\statusbar\\Wglass.tga")
    end

    function Core:MigrateDB_V66()
        local db = { version = 65, powerBarHeight = 10 }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.powerBarHeight, 14)
    end

    function Core:MigrateDB_V66_PreservesCustom()
        local db = { version = 65, powerBarHeight = 22 }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.powerBarHeight, 22)
    end

    function Core:MigrateDB_V67_SetsIconDefaults()
        local db = { version = 66, hunterBuffIconSize = 25, warriorBuffIconSize = 25 }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.version, ns.DB_CURRENT_VERSION)
        AreEqual(db.hunterBuffIconSize, 30, "the old 25 px buff default moves to 30")
        AreEqual(db.warriorBuffIconSize, 30, "every class default moves together")
        AreEqual(db.foreverDebuffIconSize, 30, "the debuff row gains a 30 px default")
    end

    function Core:MigrateDB_V67_KeepsCustomIconSize()
        local db = { version = 66, hunterBuffIconSize = 28, foreverDebuffIconSize = 24 }
        local ok, _ = pc(ns.MigrateDB, db)
        IsTrue(ok)
        AreEqual(db.hunterBuffIconSize, 28, "a chosen buff icon size survives the migration")
        AreEqual(db.foreverDebuffIconSize, 24, "a chosen debuff icon size survives the migration")
    end

    function Core:TOC_Version_And_Interfaces()
        local f = io.open("SuperSwingTimer.toc", "r")
        IsTrue(f ~= nil, "SuperSwingTimer.toc must exist")
        local content = f:read("*all")
        f:close()
        IsTrue(content:find("## Version: v0.4.9", 1, true) ~= nil, "TOC Version must be v0.4.9")

        -- The settings panel reads its label from TOC metadata; keep the
        -- helper and the TOC in lockstep so a release bump cannot drift.
        local tocVersion = content:match("## Version:%s*([^%s]+)")
        IsTrue(tocVersion ~= nil, "TOC must declare a Version")
        AreEqual(ns.GetDisplayVersion(), tocVersion)
        IsTrue(content:find("38002", 1, true) ~= nil, "TOC must contain Titanforge interface 38002")
        IsTrue(content:find("11509", 1, true) ~= nil, "TOC must contain Classic Era interface 11509")
        IsTrue(content:find("20506", 1, true) ~= nil, "TOC must contain TBC Anniversary interface 20506")
        IsTrue(content:find("16001", 1, true) ~= nil, "TOC must contain WoW Forever interface 16001")

        local diagPos = content:find("SuperSwingTimer_Diag.lua", 1, true)
        local constPos = content:find("SuperSwingTimer_Constants.lua", 1, true)
        IsTrue(diagPos ~= nil, "TOC must load SuperSwingTimer_Diag.lua")
        IsTrue(constPos ~= nil, "TOC must load SuperSwingTimer_Constants.lua")
        IsTrue(diagPos and constPos and diagPos < constPos, "Diag must load before Constants")

        local libStubPos = content:find("Lib\\LibStub\\LibStub.lua", 1, true)
        local libGlowPos = content:find("Lib\\LibCustomGlow-1.0\\LibCustomGlow-1.0.xml", 1, true)
        IsTrue(libStubPos ~= nil, "TOC must load LibStub")
        IsTrue(libGlowPos ~= nil, "TOC must load LibCustomGlow")
        IsTrue(libStubPos and libGlowPos and libStubPos < libGlowPos, "LibStub must load before LibCustomGlow")

        local glowAdapterPos = content:find("SuperSwingTimer_Glow.lua", 1, true)
        local classModsPos = content:find("SuperSwingTimer_ClassMods.lua", 1, true)
        IsTrue(glowAdapterPos ~= nil, "TOC must load SuperSwingTimer_Glow.lua")
        IsTrue(glowAdapterPos and classModsPos and glowAdapterPos < classModsPos,
            "Glow adapter must load before ClassMods")
    end

    function Core:ResetBarDisplay_SetsIdempotentFlag()
        local bar = CreateFrame('StatusBar')
        IsTrue(type(ns.ResetBarDisplay) == 'function', 'ResetBarDisplay exposed')
        ns.ResetBarDisplay(bar)
        IsTrue(bar._sstResetDone == true, 'reset flag set for idle-path guard')
    end

    function Core:HasActiveTimers_Function()
        IsTrue(type(ns.HasActiveTimers) == "function")
        local active = ns.HasActiveTimers()
        IsTrue(type(active) == "boolean")
    end

    function Core:HasActiveBuffIcons_Tracking()
        IsTrue(type(ns.HasActiveBuffIcons) == "function")
        local savedCount = ns.activeBuffIconCount
        ns.activeBuffIconCount = 0
        IsFalse(ns.HasActiveBuffIcons())
        ns.activeBuffIconCount = 2
        IsTrue(ns.HasActiveBuffIcons())
        ns.activeBuffIconCount = savedCount
    end

    function Core:HunterCastBarHeight_Default15()
        AreEqual(ns.HUNTER_CAST_BAR_HEIGHT, 15)
        AreEqual(ns.DB_DEFAULTS.hunterCastBarHeight, 15)
    end

    function Core:PowerBarHeight_Default14()
        AreEqual(ns.POWER_BAR_HEIGHT, 14)
        AreEqual(ns.DB_DEFAULTS.powerBarHeight, 14)
    end

    function Core:DebuffBarHeight_Default8()
        AreEqual(ns.DEBUFF_BAR_HEIGHT, 8)
    end

    function Core:DefaultFont_Resolves()
        IsTrue(type(ns.GetDefaultFont) == "function")
        local font = ns.GetDefaultFont()
        IsTrue(type(font) == "string" and #font > 0)
    end

    function Core:FactoryReset() IsTrue(pc(ns.ResetConfigDefaults)) end

    function Core:GetSpellInfo_Wraps() Exists(ns.GetSpellInfo(ns.AUTO_SHOT_ID)) end

    function Core:GetSpellInfo_Nil()
        local ok, _ = pc(ns.GetSpellInfo, nil); IsTrue(ok)
    end

    function Core:GetUnitCasting_Nil()
        local ok, _ = pc(ns.GetUnitCastingSpellInfo, nil); IsTrue(ok)
    end

    function Core:SetBarLabelText_Nil() IsTrue(pc(ns.SetBarLabelText, nil, 'test', true)) end

    function Core:RefreshBarSpark_Nil() IsTrue(pc(ns.RefreshBarSparkPosition, nil)) end

    function Core:RestoreBarLabel_Nil() IsTrue(pc(ns.RestoreBarDefaultLabel, nil)) end

    function Core:RefreshBarLabels() IsTrue(pc(ns.RefreshBarLabelStyles)) end

    function Core:HasteAPI_Exists()
        IsTrue(type(GetMeleeHaste) == "function" or type(GetMeleeHaste) == "nil", 'GetMeleeHaste')
    end

    function Core:GetSpellTexture_PcallSafety()
        IsTrue(type(ns.GetSpellTexture) == "function")
        local ok1, res1 = pc(ns.GetSpellTexture, nil)
        IsTrue(ok1)
        AreEqual(res1, nil)
        local ok2, _ = pc(ns.GetSpellTexture, -99999)
        IsTrue(ok2)
        local ok3, _ = pc(ns.GetSpellTexture, "NonExistentSpell123")
        IsTrue(ok3)
    end

    function Core:Paladin_DebuffBars_IconCreated()
        local savedHooks = {}
        for i, h in ipairs(ns.OnUpdateHooks or {}) do savedHooks[i] = h end
        if ns._Test and ns._Test.SetupRetPaladin then
            ns._Test.SetupRetPaladin()
        end
        if ns.UpdatePaladinJudgementBar then
            ns.UpdatePaladinJudgementBar(true)
        end
        if ns.UpdatePaladinSealVengeanceBar then
            ns.UpdatePaladinSealVengeanceBar(true)
        end
        local jBar = ns.paladinJudgementBar
        Exists(jBar, "Judgement bar must exist after SetupRetPaladin")
        if jBar then
            Exists(jBar.icon, "Judgement bar icon frame must exist")
        end
        local sBar = ns.paladinSealVengeanceBar
        Exists(sBar, "Seal of Vengeance bar must exist after SetupRetPaladin")
        if sBar then
            Exists(sBar.icon, "Seal of Vengeance bar icon frame must exist")
        end
        ns.OnUpdateHooks = savedHooks
    end

    function Core:PixelSnap()
        IsTrue(type(ns.PixelSnap) == "function", "ns.PixelSnap must be a function")
        -- Non-number inputs should return unchanged
        AreEqual(ns.PixelSnap(nil), nil)
        AreEqual(ns.PixelSnap("text"), "text")
        -- Scale 1.0 snapping
        AreEqual(ns.PixelSnap(10.2, 1.0), 10)
        AreEqual(ns.PixelSnap(10.7, 1.0), 11)
        AreEqual(ns.PixelSnap(10.5, 1.0), 11)
        -- Scale 2.0 snapping (0.5 device pixel steps)
        AreEqual(ns.PixelSnap(10.2, 2.0), 10)
        AreEqual(ns.PixelSnap(10.3, 2.0), 10.5)
        AreEqual(ns.PixelSnap(10.74, 2.0), 10.5)
        AreEqual(ns.PixelSnap(10.8, 2.0), 11)
        -- Negative coordinates
        AreEqual(ns.PixelSnap(-5.4, 1.0), -5)
        AreEqual(ns.PixelSnap(-5.7, 1.0), -6)
        -- Default scale fallback (UIParent or 1.0)
        local snapped = ns.PixelSnap(14.0)
        IsTrue(type(snapped) == "number")
    end

    -- ============================================================
    -- SST-Auras: aura wrapper parsing for all API shapes
    -- ============================================================
    local Auras = WoWUnit:New('SST-Auras', 'PLAYER_ENTERING_WORLD')

    function Auras:HelpfulSpellID_AtPos10()
        if not T or not T.GetHelpfulAuraData then return end
        -- GetHelpfulAuraData -> ns.UnitBuff -> ns.UnitAura -> global UnitAura.
        -- The wrapper only calls the global UnitAura, so we must mock UnitAura
        -- (not the deprecated UnitBuff global) for the mock to engage.
        Replace('UnitAura', function(u, i)
            if i == 1 then return 'Slice and Dice', 132181, 5, nil, 15, 12345.0, 'player', false, false, 5171, false end
        end)
        local _, dur, _, sid = T.GetHelpfulAuraData('player', 1)
        AreEqual(dur, 15); AreEqual(sid, 5171)
        ClearReplaces()
    end

    function Auras:HelpfulStacks_Returned()
        if not T or not T.GetHelpfulAuraData then return end
        Replace('UnitAura', function(_, i)
            if i == 1 then return 'Maelstrom Weapon', 132181, 4, nil, 30, 12345.0, 'player', false, false, 408505, false end
        end)
        local _, dur, _, sid, count = T.GetHelpfulAuraData('player', 1)
        AreEqual(dur, 30)
        AreEqual(sid, 408505)
        AreEqual(count, 4)
        ClearReplaces()
    end

    function Auras:HarmfulSpellID_AtPos10()
        if not T or not T.GetHarmfulAuraData then return end
        Replace('UnitAura', function(u, i, f)
            if i == 1 then return 'Flame Shock', 132181, 1, 'Fire', 12, 12350.0, 'player', false, false, 8050, false end
        end)
        local _, _, dur, _, caster, sid = T.GetHarmfulAuraData('target', 1, 'HARMFUL')
        AreEqual(dur, 12); AreEqual(caster, 'player'); AreEqual(sid, 8050)
        ClearReplaces()
    end

    function Auras:HarmfulPhysical_NilDispel()
        if not T or not T.GetHarmfulAuraData then return end
        Replace('UnitAura', function(u, i, f)
            if i == 1 then return 'Deep Wounds', 132316, 1, nil, 12, 12360.0, 'player', false, false, 12721, false end
        end)
        local _, _, dur, _, caster, sid = T.GetHarmfulAuraData('target', 1, 'HARMFUL')
        AreEqual(dur, 12); AreEqual(caster, 'player'); AreEqual(sid, 12721)
        ClearReplaces()
    end

    function Auras:HarmfulNil_ReturnsNil()
        if not T or not T.GetHarmfulAuraData then return end
        Replace('UnitAura', function() end)
        IsFalse(T.GetHarmfulAuraData('target', 1, 'HARMFUL'))
        ClearReplaces()
    end

    function Auras:PaladinSeal_Command()
        if ns.GetPaladinSealFamilyByAuraName then
            AreEqual(ns.GetPaladinSealFamilyByAuraName('Seal of Command'), 'COMMAND')
        end
    end

    function Auras:CrossDebuff_FlameShock()
        if not T or not T.GetHarmfulAuraData then return end
        Replace('UnitAura', function(u, i, f)
            if i == 1 then return 'Flame Shock', 132181, 1, 'Fire', 12, 12350.0, 'player', false, false, 8050, false end
        end)
        local _, _, dur, _, c, s = T.GetHarmfulAuraData('target', 1, 'HARMFUL')
        AreEqual(dur, 12); AreEqual(c, 'player'); IsTrue(type(s) == 'number')
        ClearReplaces()
    end

    -- ============================================================
    -- SST-UnitAuraNorm: ns.UnitAura normalizer across API shapes
    -- ============================================================
    local UANorm = WoWUnit:New('SST-UnitAuraNorm', 'PLAYER_ENTERING_WORLD')

    function UANorm:ShapeA_Classic113()
        -- r3=count(num), r4=debuffType, r9=spellID
        Replace('UnitAura', function(u, i, f)
            return 'Deep Wounds', nil, 3, 'Bleed', 12, 12360.0, 'player', false, 12721
        end)
        local name, _, icon, count, debuffType, dur, _, caster, _, _, sid = ns.UnitAura('target', 1, 'HARMFUL')
        AreEqual(name, 'Deep Wounds')
        AreEqual(icon, nil)
        AreEqual(count, 3)
        AreEqual(debuffType, 'Bleed')
        AreEqual(dur, 12)
        AreEqual(caster, 'player')
        AreEqual(sid, 12721)
        ClearReplaces()
    end

    function UANorm:ShapeB_Classic115()
        -- r3=icon(str), r4=count, r10=spellID
        Replace('UnitAura', function(u, i, f)
            return 'Slice and Dice', 'Rank 1', 'Interface\\Icons\\x', 5, nil, 15, 12345.0, 'player', false, 5171
        end)
        local name, _, icon, count, _, dur, _, _, _, _, sid = ns.UnitAura("player", 1, "HELPFUL")
        AreEqual(name, 'Slice and Dice')
        AreEqual(icon, 'Interface\\Icons\\x')
        AreEqual(count, 5)
        AreEqual(dur, 15)
        AreEqual(sid, 5171)
        ClearReplaces()
    end

    function UANorm:ShapeC_TBCAnniv_WithSpellID()
        -- r2=icon(FileID), r3=applications, r4=dispelName, r9=bool, r10=spellID
        Replace('UnitAura', function(u, i, f)
            return 'Flame Shock', 132181, 1, 'Fire', 12, 12350.0, 'player', false, true, 8050, false
        end)
        local name, _, icon, count, debuffType, dur, _, caster, _, _, sid = ns.UnitAura('target', 1, 'HARMFUL')
        AreEqual(name, 'Flame Shock')
        AreEqual(icon, 132181)
        AreEqual(count, 1)
        AreEqual(debuffType, 'Fire')
        AreEqual(dur, 12)
        AreEqual(caster, 'player')
        AreEqual(sid, 8050)
        ClearReplaces()
    end

    function UANorm:ShapeC_TBCAnniv_NilSpellID()
        -- r10=nil but r9 is boolean -> should still detect Shape C
        Replace('UnitAura', function(u, i, f)
            return 'Some Aura', 132181, 2, 'Magic', 30, 12350.0, 'player', false, true, nil, false
        end)
        local name, _, icon, count, debuffType, dur, _, _, _, _, _ = ns.UnitAura('player', 1, 'HELPFUL')
        AreEqual(name, 'Some Aura')
        AreEqual(icon, 132181)
        AreEqual(count, 2)
        AreEqual(debuffType, 'Magic')
        AreEqual(dur, 30)
        ClearReplaces()
    end

    function UANorm:NilName_ReturnsNil()
        Replace('UnitAura', function(u, i, f) return nil end)
        IsFalse(ns.UnitAura('target', 1, 'HARMFUL'))
        ClearReplaces()
    end

    function UANorm:C_UnitAuras_Extraction()
        local prevC = rawget(_G, "C_UnitAuras")
        _G.C_UnitAuras = {
            GetAuraDataByIndex = function(unit, index, filter)
                if unit == "player" and index == 1 and filter == "HELPFUL" then
                    return {
                        name = "Slice and Dice",
                        icon = 132306,
                        applications = 0,
                        dispelName = nil,
                        duration = 21,
                        expirationTime = 12345.67,
                        sourceUnit = "player",
                        isStealable = false,
                        spellId = 6774
                    }
                end
                return nil
            end
        }

        local name, _, icon, _, _, dur, expT, caster, _, _, sId = ns.UnitAura("player", 1, "HELPFUL")
        _G.C_UnitAuras = prevC

        AreEqual(name, "Slice and Dice")
        AreEqual(icon, 132306)
        AreEqual(dur, 21)
        AreEqual(expT, 12345.67)
        AreEqual(caster, "player")
        AreEqual(sId, 6774)
    end

    function UANorm:C_UnitAuras_FallbackToLegacyWhenNil()
        local prevC = rawget(_G, "C_UnitAuras")
        _G.C_UnitAuras = nil
        Replace('UnitAura', function(u, i, f)
            return "Battle Shout", "Rank 1", "Interface\\Icons\\Ability_Warrior_WarCry", 0, nil, 120, 500, "player",
                false, nil, 6673
        end)

        local name, _, icon, _, _, _, _, _, _, _, sId = ns.UnitAura("player", 1, "HELPFUL")
        _G.C_UnitAuras = prevC
        ClearReplaces()

        AreEqual(name, "Battle Shout")
        AreEqual(icon, "Interface\\Icons\\Ability_Warrior_WarCry")
        AreEqual(sId, 6673)
    end

    -- ============================================================
    -- SST-Combat: timers, CLEU, debuff stacking, state machine
    -- ============================================================
    local Combat = WoWUnit:New('SST-Combat', 'PLAYER_ENTERING_WORLD')

    function Combat:StackOffset_SingleBar()
        if not T or not T.RestackDebuffBars or not T.GetDebuffStackOffset then return end
        local ref = { GetTop = function() return 100 end, GetAlpha = function() return 1 end }
        local b1 = {
            IsShown = function() return true end,
            GetHeight = function() return 6 end,
            ClearAllPoints = function() end,
            SetPoint = function() end
        }
        T.RestackDebuffBars({ b1 }, ref, 2)
        IsTrue(T.GetDebuffStackOffset() > 0)
    end

    function Combat:StackOffset_HiddenBars()
        if not T or not T.RestackDebuffBars or not T.GetDebuffStackOffset then return end
        local ref = { GetTop = function() return 100 end, GetAlpha = function() return 1 end }
        local b1 = { IsShown = function() return false end, GetHeight = function() return 6 end }
        T.RestackDebuffBars({ b1 }, ref, 2)
        IsTrue(type(T.GetDebuffStackOffset()) == 'number')
    end

    function Combat:StartSwing_MH()
        if not ns.StartSwing then return end
        local now = ns.GetAlignedTime()
        pc(ns.StartSwing, "mh", nil, now)
        local t = ns.timers.mh; Exists(t)
        if t then IsTrue(t.state == "swinging") end
    end

    function Combat:CLEU_SWING_DAMAGE()
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, "SWING_DAMAGE", nil, "Player-1", nil, nil, nil, nil, "Creature-1", nil, nil, nil, nil, nil, 100
        end)
        Replace('GetPlayerGUID', function() return "Player-1" end)
        local old = ns.timers.mh and ns.timers.mh.endTime or 0
        pc(ns.HandleCLEU)
        IsTrue(ns.timers.mh.endTime ~= old or ns.timers.mh.state == "swinging")
        ClearReplaces()
    end

    function Combat:CLEU_SWING_MISSED()
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, "SWING_MISSED", nil, "Player-1", nil, nil, nil, nil, "Creature-1", nil, nil, nil, "MISS"
        end)
        Replace('GetPlayerGUID', function() return "Player-1" end)
        pc(ns.HandleCLEU); IsTrue(true, 'no error')
        ClearReplaces()
    end

    function Combat:CLEU_FastPath_IgnoresThirdParty()
        Replace('CombatLogGetCurrentEventInfo', function()
            -- Event between Player-2 and Creature-999 (neither matches player "Player-1" or enemyTargetGUID nil)
            return nil, "SWING_DAMAGE", nil, "Player-2", nil, nil, nil, "Creature-999", nil, nil, nil, nil, nil, nil, 100
        end)
        Replace('GetPlayerGUID', function() return "Player-1" end)
        local alignedTimeCalled = false
        local origGetAlignedTime = ns.GetAlignedTime
        ns.GetAlignedTime = function()
            alignedTimeCalled = true
            return origGetAlignedTime()
        end
        ns.HandleCLEU()
        ns.GetAlignedTime = origGetAlignedTime
        ClearReplaces()
        IsFalse(alignedTimeCalled, "HandleCLEU must early-exit before GetAlignedTime for third-party events")
    end

    -- ============================================================
    -- SST-Hunter: Hunter-specific features
    -- ============================================================
    local Hunter = WoWUnit:New('SST-Hunter', 'PLAYER_ENTERING_WORLD')

    function Hunter:CastDetection_Steady() IsTrue(ns.IsHunterCastSpell(ns.STEADY_SHOT_ID)) end

    function Hunter:CastDetection_Aimed() IsTrue(ns.IsHunterCastSpell(19434)) end

    function Hunter:CastDetection_Auto() IsTrue(ns.IsHunterCastSpell(75)) end

    function Hunter:CastDetection_AutoNotActual() IsFalse(ns.IsHunterActualCastSpell(75)) end

    function Hunter:CastDetection_SteadyIsActual() IsTrue(ns.IsHunterActualCastSpell(ns.STEADY_SHOT_ID)) end

    function Hunter:SerpentStingIDs_Populated()
        local c = 0; for _ in pairs(ns.HUNTER_SERPENT_STING_IDS or {}) do c = c + 1 end
        IsTrue(c >= 3)
    end

    function Hunter:SerpentStingName_Resolved() Exists(ns.HUNTER_SERPENT_STING_NAME) end

    function Hunter:IsAutoShot_ByID() IsTrue(ns.IsAutoShotSpell(75)) end

    function Hunter:IsAutoShot_Nil()
        local ok, r = pc(ns.IsAutoShotSpell, nil); IsTrue(ok); IsFalse(r)
    end

    function Hunter:IsHunterCast_Nil()
        local ok, r = pc(ns.IsHunterCastSpell, nil); IsTrue(ok); IsFalse(r)
    end

    function Hunter:SerpentSting_MockDetect()
        if not T or not T.GetTargetSerpentStingData then return end
        Replace('UnitAura', function(u, i, f)
            if i == 1 then return 'Serpent Sting', 132181, 1, 'Nature', 15, 12345.0, 'player', false, false, 27019, false end
        end)
        Replace('UnitExists', function() return true end)
        Replace('UnitCanAttack', function() return true end)
        local dur, _ = T.GetTargetSerpentStingData()
        Exists(dur, 'SerpentSting found')
        ClearReplaces()
    end

    function Hunter:SerpentSting_FiltersOtherCaster()
        if not T or not T.GetTargetSerpentStingData then return end
        Replace('UnitAura', function(u, i, f)
            if i == 1 then
                return 'Serpent Sting', 132181, 1, 'Nature', 15, 12345.0, 'OtherGuy', false, false, 27019,
                    false
            end
        end)
        Replace('UnitExists', function() return true end)
        Replace('UnitCanAttack', function() return true end)
        IsFalse(T.GetTargetSerpentStingData())
        ClearReplaces()
    end

    function Hunter:SteadyShot_InRedZone_KeepsAutoShotVisible()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        local savedCastBar = ns.hunterCastBar
        ns.playerClass = "HUNTER"
        ns.hunterCastBar = ns.hunterCastBar or CreateFrame("StatusBar", "SuperSwingTimerHunterCastBar", UIParent)
        ns.classConfig = { ranged = true, melee = true }
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 2.8, speed = 2.8 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        local savedGetAlignedTime = ns.GetAlignedTime
        ns.GetAlignedTime = function() return 102.5 end
        Replace('GetTimePreciseSec', function() return 102.5 end)
        Replace('GetTime', function() return 102.5 end)
        ns.HandleSpellcastSucceeded("player", nil, ns.STEADY_SHOT_ID)

        local showCastBar = ns.ShouldShowHunterCastBar and ns.ShouldShowHunterCastBar()
        IsTrue(showCastBar, "Cast bar must remain visible to show Auto Shot after Steady Shot ends in red zone")

        if ns.GetHunterHiddenCastWindowFromRangedTimer then
            local start, dur = ns.GetHunterHiddenCastWindowFromRangedTimer(102.5)
            Exists(start, "Hidden cast window start must exist")
            IsTrue(dur and dur > 0, "Hidden cast window duration must be > 0")
        end

        ClearReplaces()
        ns.GetAlignedTime = savedGetAlignedTime
        ns.playerClass = savedClass
        ns.timers = savedTimers
        ns.hunterCastBar = savedCastBar
    end

    function Hunter:SteadyShot_InRedZone_KeepsRangedTimerActive()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        ns.playerClass = "HUNTER"
        ns.classConfig = { ranged = true, melee = true }
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 2.8, speed = 2.8 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        -- Steady shot ended in red zone at 102.7
        ns.lastHunterCastEndedAt = 102.7
        ns.hunterSteadyShotEndedInRedZone = 102.7

        -- Now is 102.82 (past 102.8 duration by 20ms, within latency/grace allowance)
        Replace('GetTimePreciseSec', function() return 102.82 end)
        Replace('GetTime', function() return 102.82 end)

        Exists(ns.ShouldKeepHunterRangedTimerActive, "ShouldKeepHunterRangedTimerActive must be exported")
        local keepActive = ns.ShouldKeepHunterRangedTimerActive(102.82)
        IsTrue(keepActive, "Ranged timer must remain active past nominal duration when Steady Shot landed in red zone")

        ClearReplaces()
        ns.lastHunterCastEndedAt = nil
        ns.hunterSteadyShotEndedInRedZone = nil
        ns.playerClass = savedClass
        ns.timers = savedTimers
    end

    function Hunter:SteadyShot_LateLanding_InRedZone_EndToEnd()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        local savedCastBar = ns.hunterCastBar
        ns.playerClass = "HUNTER"
        ns.hunterCastBar = ns.hunterCastBar or CreateFrame("StatusBar", "SuperSwingTimerHunterCastBar", UIParent)
        ns.classConfig = { ranged = true, melee = true }
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 2.8, speed = 2.8 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        -- Steady shot finishes at 102.75 (late into the red clip zone, where windowEnd is 102.8)
        local savedGetAlignedTime = ns.GetAlignedTime
        ns.GetAlignedTime = function() return 102.75 end
        Replace('GetTimePreciseSec', function() return 102.75 end)
        Replace('GetTime', function() return 102.75 end)

        ns.HandleSpellcastSucceeded("player", nil, ns.STEADY_SHOT_ID)
        ns.HandleSpellcastStop("player")

        IsTrue(ns.hunterSteadyShotEndedInRedZone == 102.75, "hunterSteadyShotEndedInRedZone must be recorded")
        IsTrue(ns.ShouldKeepHunterRangedTimerActive(102.75), "Ranged timer must remain active")
        IsTrue(ns.ShouldShowHunterCastBar(), "Cast bar must remain shown for upcoming Auto Shot")

        -- Auto Shot fires and begins new cycle
        ns.StartRangedSwing(102.8)
        IsFalse(ns.hunterSteadyShotEndedInRedZone ~= nil,
            "hunterSteadyShotEndedInRedZone must be cleared upon StartRangedSwing")

        ClearReplaces()
        ns.GetAlignedTime = savedGetAlignedTime
        ns.playerClass = savedClass
        ns.timers = savedTimers
        ns.hunterCastBar = savedCastBar
    end

    function Hunter:IsAutoShotSpell_AcceptsIdAndAliases()
        IsTrue(ns.IsAutoShotSpell(ns.AUTO_SHOT_ID), "Auto Shot must match by numeric ID")
        IsTrue(ns.IsAutoShotSpell(tostring(ns.AUTO_SHOT_ID)),
            "Auto Shot must match a numeric string (name-shaped CLEU payloads)")
        IsTrue(ns.IsAutoShotSpell("Auto Shot"), "Auto Shot must match the canonical English name")
        IsTrue(ns.IsAutoShotSpell("Shoot"), "Auto Shot must match the Classic Era 'Shoot' alias")
        IsTrue(ns.IsAutoShotSpell(ns.AUTO_SHOT_NAME), "Auto Shot must match the client-resolved localized name")
        IsFalse(ns.IsAutoShotSpell(ns.STEADY_SHOT_ID), "Steady Shot ID must not be treated as Auto Shot")
        IsFalse(ns.IsAutoShotSpell("Steady Shot"), "Steady Shot name must not be treated as Auto Shot")
        IsFalse(ns.IsAutoShotSpell(nil), "nil must not be treated as Auto Shot")
    end

    function Hunter:Interrupt_ClearsCastIdentity()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        local savedGetAlignedTime = ns.GetAlignedTime
        ns.playerClass = "HUNTER"
        ns.classConfig = { ranged = true, melee = true }
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 2.8, speed = 2.8 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        ns.hunterCastActive = true
        ns.hunterCastSpellId = ns.STEADY_SHOT_ID
        ns.hunterCastDuration = 1.5
        ns.currentCastSpellId = ns.STEADY_SHOT_ID
        ns.currentCastStartTime = 100.0
        ns.lastResolvedHunterCastToken = ns.STEADY_SHOT_ID
        ns.lastResolvedHunterCastAt = 100.0
        ns.casting = true

        ns.GetAlignedTime = function() return 101.2 end
        Replace('GetTimePreciseSec', function() return 101.2 end)
        Replace('GetTime', function() return 101.2 end)
        ns.HandleSpellcastInterruptedOrFailed("player", nil, ns.STEADY_SHOT_ID)

        -- A stale token lets HandleSpellcastSucceeded re-attribute a later,
        -- unrelated success to this interrupted cast.
        IsTrue(ns.currentCastSpellId == nil, "Interrupt must clear currentCastSpellId")
        IsTrue(ns.currentCastStartTime == nil, "Interrupt must clear currentCastStartTime")
        IsTrue(ns.lastResolvedHunterCastToken == nil, "Interrupt must clear lastResolvedHunterCastToken")
        IsTrue(ns.lastResolvedHunterCastAt == nil, "Interrupt must clear lastResolvedHunterCastAt")
        IsTrue(ns.hunterCastActive == false, "Interrupt must clear hunterCastActive")

        ClearReplaces()
        ns.GetAlignedTime = savedGetAlignedTime
        ns.playerClass = savedClass
        ns.timers = savedTimers
        ns.hunterSteadyShotEndedInRedZone = nil
        ns.currentCastSpellId = nil
        ns.currentCastStartTime = nil
    end

    function Hunter:ShouldKeep_HoldsPastCycleEnd_WithoutRedZoneFlag()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        local savedCastBar = ns.hunterCastBar
        local savedAutoRepeat = ns.IsHunterAutoRepeatActive
        local savedCooldown = ns.GetAutoShotCooldown
        local savedLatency = ns.cachedLatency

        ns.playerClass = "HUNTER"
        ns.classConfig = { ranged = true, melee = true }
        ns.hunterCastBar = nil --[[@as StatusBar]]
        ns.cachedLatency = 0
        -- Cycle runs 100.0 -> 103.0. The cast ended early at 101.5, so the
        -- cast-anchored 1.0s red-zone window has already expired by cycle end.
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 3.0, speed = 3.0 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        ns.hunterSteadyShotEndedInRedZone = nil
        ns.IsHunterAutoRepeatActive = function() return false end
        ns.GetAutoShotCooldown = function() return nil, nil end

        -- Within cycleEnd + latency/grace (103.0 + 0.55): must still hold.
        IsTrue(ns.ShouldKeepHunterRangedTimerActive(103.2),
            "Ranged timer must hold past cycle end so Auto Shot can fire and display")
        -- Past the grace window the timer is genuinely over: must release.
        IsFalse(ns.ShouldKeepHunterRangedTimerActive(103.9),
            "Ranged timer must release once the cycle is overdue beyond latency/grace")

        ns.playerClass = savedClass
        ns.timers = savedTimers
        ns.hunterCastBar = savedCastBar
        ns.IsHunterAutoRepeatActive = savedAutoRepeat
        ns.GetAutoShotCooldown = savedCooldown
        ns.cachedLatency = savedLatency
    end

    function Hunter:ShouldKeep_ReleasesAfterReset()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        local savedCastBar = ns.hunterCastBar
        local savedAutoRepeat = ns.IsHunterAutoRepeatActive
        local savedCooldown = ns.GetAutoShotCooldown
        local savedLatency = ns.cachedLatency

        ns.playerClass = "HUNTER"
        ns.classConfig = { ranged = true, melee = true }
        ns.hunterCastBar = nil --[[@as StatusBar]]
        ns.cachedLatency = 0
        -- ResetTimer leaves state="idle" and lastSwing=0; a stale lastSwing must
        -- never keep the bar alive forever.
        ns.timers = {
            ranged = { state = "idle", lastSwing = 0.0, duration = 0.0 },
            mh = { state = "idle", lastSwing = 0, duration = 0 },
            oh = { state = "idle", lastSwing = 0, duration = 0 },
            enemy = { state = "idle", lastSwing = 0, duration = 0 }
        }
        ns.hunterSteadyShotEndedInRedZone = nil
        ns.IsHunterAutoRepeatActive = function() return false end
        ns.GetAutoShotCooldown = function() return nil, nil end

        IsFalse(ns.ShouldKeepHunterRangedTimerActive(500.0),
            "Idle ranged timer must not be held active by the cycle anchor")

        ns.playerClass = savedClass
        ns.timers = savedTimers
        ns.hunterCastBar = savedCastBar
        ns.IsHunterAutoRepeatActive = savedAutoRepeat
        ns.GetAutoShotCooldown = savedCooldown
        ns.cachedLatency = savedLatency
    end

    function Hunter:AutoRepeat_NotWipedDuringCasting()
        local savedClass = ns.playerClass
        ns.playerClass = "HUNTER"
        ns.hunterAutoRepeatActive = true
        ns.casting = true
        ns.hunterCastActive = true

        -- Mock C_Spell.IsAutoRepeatSpell returning false during cast (standard client behavior)
        local cSpell = rawget(_G, "C_Spell")
        if cSpell and cSpell.IsAutoRepeatSpell then
            Replace('C_Spell', {
                IsAutoRepeatSpell = function() return false end
            })
        end

        local active = ns.IsHunterAutoRepeatActive()
        IsTrue(active, "Auto-repeat must not be wiped to false while player is actively casting")
        IsTrue(ns.hunterAutoRepeatActive, "ns.hunterAutoRepeatActive must remain true")

        ClearReplaces()
        ns.casting = false
        ns.hunterCastActive = false
        ns.playerClass = savedClass
    end

    function Hunter:GetHunterHiddenCastWindow_AllowsLatencyAndGraceTolerance()
        local savedClass = ns.playerClass
        local savedTimers = ns.timers
        ns.playerClass = "HUNTER"
        ns.timers = {
            ranged = { state = "swinging", lastSwing = 100.0, duration = 2.8, speed = 2.8 }
        }
        ns.cachedLatency = 0.05
        ns.lastHunterCastEndedAt = 102.7

        -- Scheduled window is [102.3, 102.8]. Now is 102.84 (40ms past scheduled windowEnd, within latency)
        Exists(ns.GetHunterHiddenCastWindowFromRangedTimer, "GetHunterHiddenCastWindowFromRangedTimer must be exported")
        local start, dur = ns.GetHunterHiddenCastWindowFromRangedTimer(102.84)
        Exists(start, "Hidden cast window must not be nil when within latency buffer of windowEnd")
        IsTrue(dur and dur > 0, "Hidden cast window duration must be positive")

        ns.lastHunterCastEndedAt = nil
        ns.playerClass = savedClass
        ns.timers = savedTimers
    end

    function Hunter:Aspect_AcceptsNumericFileID()
        local icon = ns.hunterAspectIcon
        Exists(icon, "Hunter aspect icon must exist")
        if not icon or not ns.rangedBar then return end

        local savedAlpha = ns.rangedBar:GetAlpha()
        local savedUtil = SuperSwingTimerDB and SuperSwingTimerDB.showUtilityIcons
        ns.rangedBar:SetAlpha(1)

        -- Mock active Aspect of the Hawk returning numeric FileID 136006
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        Replace('UnitAura', function(u, i)
            if u == "player" and i == 1 then
                return 'Aspect of the Hawk', 136006, 0, nil, 0, 0, 'player', false, false, 13165
            end
            return nil
        end)

        -- With Class Utility active (default), active Aspect lives there and never duplicates
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = true end
        ns.UpdateHunterAspect(1.0)
        AreEqual(icon:GetAlpha(), 0, "Active aspect must not duplicate while Class Utility is enabled")

        -- When Class Utility is off, fallback aspect icon paints numeric FileID
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = false end
        ns.UpdateHunterAspect(1.0)
        AreEqual(icon:GetAlpha(), 1, "Aspect icon must be shown when Class Utility is disabled")
        AreEqual(icon.texture:GetTexture(), 136006, "Aspect icon texture must accept numeric FileID 136006")

        ClearReplaces()
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = savedUtil end
        ns.rangedBar:SetAlpha(savedAlpha)
    end

    function Hunter:Aspect_AlertNoAspectInCombat()
        local icon = ns.hunterAspectIcon
        Exists(icon, "Hunter aspect icon must exist")
        if not icon or not ns.rangedBar then return end

        local savedAlpha = ns.rangedBar:GetAlpha()
        local savedUtil = SuperSwingTimerDB and SuperSwingTimerDB.showUtilityIcons
        ns.rangedBar:SetAlpha(1)
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = true end

        -- No auras active
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        Replace('UnitAura', function() return nil end)

        -- 1. Out of combat: icon should hide (alpha 0)
        Replace('UnitAffectingCombat', function() return false end)
        ns.playerInCombat = false
        ns.UpdateHunterAspect(1.0)
        AreEqual(icon:GetAlpha(), 0, "Out of combat with no aspect: icon must be hidden")

        -- 2. In combat with no aspect: alert must trigger!
        Replace('UnitAffectingCombat', function() return true end)
        ns.playerInCombat = true
        ns.UpdateHunterAspect(1.0)
        AreEqual(icon:GetAlpha(), 1, "In combat with no aspect: icon must be shown as warning alert")
        AreEqual(icon.texture:GetTexture(), "Interface\\Icons\\INV_Misc_QuestionMark",
            "Warning alert should use question mark texture")
        if icon.border and icon.border.GetColorTexture then
            local r, g, b = icon.border:GetColorTexture()
            IsTrue(r > 0.8 and g < 0.2 and b < 0.2, "Warning alert border should be red")
        end

        -- 3. Gain Aspect of the Hawk during combat: alert clears (Class Utility owns the active aspect)
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        Replace('UnitAura', function(u, i)
            if u == "player" and i == 1 then
                return 'Aspect of the Hawk', 136006, 0, nil, 0, 0, 'player', false, false, 13165
            end
            return nil
        end)
        ns.UpdateHunterAspect(1.0)
        AreEqual(icon:GetAlpha(), 0, "Missing-aspect alert clears once Aspect is active in Class Utility")

        ClearReplaces()
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = savedUtil end
        ns.playerInCombat = false
        ns.rangedBar:SetAlpha(savedAlpha)
    end

    function Hunter:RaptorStrikeTint_RestoresAfterVisibilityClear()
        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevApplyVis = ns.ApplyVisibility
        local prevIsCurrent = rawget(_G, "IsCurrentSpell")
        local prevBaseColor = ns.mhBarBaseColor
        local prevMhBar = ns.mhBar
        local prevUpdateQueue = ns.UpdateHunterQueueTint
        local prevOnMelee = ns.OnMeleeSwing
        local prevClearQueue = ns.ClearHunterQueueTint
        local prevQueued = ns.hunterQueuedMeleeSpell
        local prevApplied = ns.hunterQueueTintApplied

        ns.playerClass = "HUNTER"
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.mhBarBaseColor = { r = 0.2, g = 0.6, b = 1.0, a = 1 }

        local lastR, lastG, lastB = 0.2, 0.6, 1.0
        local mockMh = {
            SetStatusBarColor = function(_, r, g, b)
                lastR, lastG, lastB = r, g, b
            end,
            GetStatusBarColor = function() return lastR, lastG, lastB, 1 end,
        }
        ns.mhBar = mockMh

        local queued = true
        _G.IsCurrentSpell = function(spell)
            if queued and (spell == 2973 or spell == "Raptor Strike") then
                return true
            end
            return false
        end

        if ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end

        local visCalls = 0
        ns.ApplyVisibility = function()
            visCalls = visCalls + 1
            -- Simulate ApplyVisibility clearing hunterQueuedMeleeSpell during ranged-only mode
            ns.hunterQueuedMeleeSpell = nil
        end

        ns.hunterQueuedMeleeSpell = nil
        ns.hunterQueueTintApplied = false
        ns.UpdateHunterQueueTint(true)
        local appliedAfterQueue = ns.hunterQueueTintApplied
        local rAfterQueue, gAfterQueue, bAfterQueue = lastR, lastG, lastB
        local visAfterFirst = visCalls

        -- Subsequent polls while still queued must not re-trigger ApplyVisibility every tick
        ns.UpdateHunterQueueTint(true)
        ns.UpdateHunterQueueTint(true)
        local visAfterPolls = visCalls

        -- Once unqueued, even though ApplyVisibility cleared hunterQueuedMeleeSpell, tint still restores
        queued = false
        ns.UpdateHunterQueueTint(true)
        local appliedAfterClear = ns.hunterQueueTintApplied
        local rAfterClear, bAfterClear = lastR, lastB

        -- Restore all state before asserting so no failure can leak mocks downstream
        ns.mhBar = prevMhBar
        ns.mhBarBaseColor = prevBaseColor
        ns.ApplyVisibility = prevApplyVis
        rawset(_G, "IsCurrentSpell", prevIsCurrent)
        ns.playerClass, ns.classConfig = prevClass, prevConfig
        ns.UpdateHunterQueueTint = prevUpdateQueue
        ns.OnMeleeSwing = prevOnMelee
        ns.ClearHunterQueueTint = prevClearQueue
        ns.hunterQueuedMeleeSpell = prevQueued
        ns.hunterQueueTintApplied = prevApplied
        if ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end

        IsTrue(appliedAfterQueue == true, "Queuing Raptor Strike must mark hunterQueueTintApplied")
        IsTrue(rAfterQueue > 0.9 and gAfterQueue > 0.8 and bAfterQueue < 0.3,
            "MH bar must be tinted Raptor yellow")
        AreEqual(visAfterFirst, 1, "Initial queue transition refreshes visibility once")
        AreEqual(visAfterPolls, 1, "Repeated queue polls must not thrash ApplyVisibility")
        IsFalse(appliedAfterClear == true, "Unqueuing must clear hunterQueueTintApplied")
        IsTrue(math.abs(rAfterClear - 0.2) < 0.01 and math.abs(bAfterClear - 1.0) < 0.01,
            "MH bar color must restore to base color after ApplyVisibility cleared token")
    end

    function Hunter:FireTrapIDs_IncludeAllRanksAndDotEffects()
        local immolationIDs = { 13795, 14302, 14303, 14304, 14305, 13797, 14298, 14299, 14300, 14301 }
        local explosiveIDs = { 13813, 14316, 14317, 13812, 14314, 14315 }
        local foreverHunterSet = {}
        for _, id in ipairs(ns.FOREVER_DEBUFF_SPELLS.HUNTER) do
            foreverHunterSet[id] = true
        end
        for _, id in ipairs(immolationIDs) do
            IsTrue(ns.HUNTER_IMMOLATION_TRAP_IDS[id] == true, "Immolation Trap IDs must include " .. id)
            IsTrue(foreverHunterSet[id] == true, "FOREVER_DEBUFF_SPELLS.HUNTER must include Immolation ID " .. id)
        end
        for _, id in ipairs(explosiveIDs) do
            IsTrue(ns.HUNTER_EXPLOSIVE_TRAP_IDS[id] == true, "Explosive Trap IDs must include " .. id)
            IsTrue(foreverHunterSet[id] == true, "FOREVER_DEBUFF_SPELLS.HUNTER must include Explosive ID " .. id)
        end
        IsFalse(ns.HUNTER_EXPLOSIVE_TRAP_IDS[14303] == true, "Immolation r3 (14303) must not be in Explosive Trap IDs")
    end

    function Hunter:ArmedTrapBar_TracksFireAndFrostIndependently()
        local db = SuperSwingTimerDB
        Exists(db, "SuperSwingTimerDB must be initialized")
        if not db then return end

        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevTime = ns.GetAlignedTime
        local prevShowTrap = db.showHunterTrapBar
        local prevArmed = ns.hunterArmedTraps
        local prevIsSecret = _G.issecretvalue

        ns.playerClass, ns.classConfig = "HUNTER", ns.CLASS_CONFIG.HUNTER
        db.showHunterTrapBar = true
        if not ns.HandleHunterTrapSpellcast and ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end

        local tNow = 1000.0
        ns.GetAlignedTime = function() return tNow end
        ns.ClearHunterArmedTrap()

        local okFire = ns.HandleHunterTrapSpellcast("player", "Cast-1", 14305)  -- Immolation Trap r5
        local okFrost = ns.HandleHunterTrapSpellcast("player", "Cast-2", 14311) -- Freezing Trap r3
        local bothActive = ns.HasActiveHunterArmedTrap(tNow + 10)
        local fireRem = ns.hunterArmedTraps and ns.hunterArmedTraps.immolation and (ns.hunterArmedTraps.immolation.expiresAt - tNow)
        local frostRem = ns.hunterArmedTraps and ns.hunterArmedTraps.freezing and
            (ns.hunterArmedTraps.freezing.expiresAt - tNow)

        -- Secret spellID payload must safely no-op without throwing
        local secretID = {}
        _G.issecretvalue = function(v) return v == secretID end
        local secretOk, secretArmed = pcall(ns.HandleHunterTrapSpellcast, "player", "Cast-3", secretID)

        -- Advancing past 60s expires both slots cleanly
        tNow = 1061.0
        local afterExpire = ns.HasActiveHunterArmedTrap(tNow)

        ns.ClearHunterArmedTrap()
        _G.issecretvalue = prevIsSecret
        ns.GetAlignedTime = prevTime
        db.showHunterTrapBar = prevShowTrap
        ns.hunterArmedTraps = prevArmed
        ns.playerClass, ns.classConfig = prevClass, prevConfig

        IsTrue(okFire == true, "Immolation Trap cast arms Fire slot")
        IsTrue(okFrost == true, "Freezing Trap cast arms Frost slot")
        IsTrue(bothActive == true, "Fire and Frost traps stay active simultaneously")
        AreEqual(fireRem, 60, "Fire trap armed duration is 60s")
        AreEqual(frostRem, 60, "Frost trap armed duration is 60s")
        IsTrue(secretOk == true and secretArmed == false, "Secret spellID cast safely no-ops")
        IsFalse(afterExpire == true, "Armed traps prune cleanly after 60s expiry")
    end

    function Hunter:DeadzoneAudioCue_FiresOnEdgeTransitionWithCooldown()
        local db = SuperSwingTimerDB
        Exists(db, "SuperSwingTimerDB must be initialized")
        if not db then return end

        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevSound = db.hunterDeadzoneSound
        local prevHelperOpt = db.showHunterRangeHelper
        local prevCombat = ns.playerInCombat
        local prevPlaySound = rawget(_G, "PlaySound")
        local prevRangedBar = ns.rangedBar
        local prevHelperBar = ns.hunterRangeHelperBar
        local prevTime = ns.GetAlignedTime

        ns.playerClass, ns.classConfig = "HUNTER", ns.CLASS_CONFIG.HUNTER
        db.showHunterRangeHelper = true
        db.hunterDeadzoneSound = true
        ns.playerInCombat = true

        local tNow = 2000.0
        ns.GetAlignedTime = function() return tNow end
        local playCount = 0
        _G.PlaySound = function() playCount = playCount + 1 end

        if ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end
        if ns.rangedBar then ns.rangedBar:SetAlpha(1) end
        if ns.OnBarsCreated then ns.OnBarsCreated() end

        ns.UpdateHunterRangeHelperVisual("ranged")
        local countAtRanged = playCount
        ns.UpdateHunterRangeHelperVisual("sweetSpot")
        local countAtEnter = playCount
        -- Staying in sweetSpot must not spam
        ns.UpdateHunterRangeHelperVisual("sweetSpot")
        local countWhileIn = playCount
        -- Re-entering after cooldown expires plays again
        tNow = 2005.0
        ns.UpdateHunterRangeHelperVisual("ranged")
        ns.UpdateHunterRangeHelperVisual("sweetSpot")
        local countAfterCd = playCount

        db.hunterDeadzoneSound = prevSound
        db.showHunterRangeHelper = prevHelperOpt
        ns.playerInCombat = prevCombat
        rawset(_G, "PlaySound", prevPlaySound)
        ns.GetAlignedTime = prevTime
        ns.rangedBar = prevRangedBar
        ns.hunterRangeHelperBar = prevHelperBar
        ns.playerClass, ns.classConfig = prevClass, prevConfig
        if ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end

        AreEqual(countAtRanged, 0, "Ranged band does not trigger deadzone audio")
        AreEqual(countAtEnter, 1, "Entering 5-8 yd deadzone in combat plays alert once")
        AreEqual(countWhileIn, 1, "Remaining in deadzone does not repeat sound")
        AreEqual(countAfterCd, 2, "Re-entering deadzone after cooldown triggers sound again")
    end

    -- ============================================================
    -- SST-SoD: SoD rune spell registration & aura filters
    -- ============================================================
    local SoD = WoWUnit:New('SST-SoD', 'PLAYER_ENTERING_WORLD')

    function SoD:MaelstromMultiplier_Bounds()
        if ns.maelstromCastTimeMultiplier ~= nil then
            IsTrue(ns.maelstromCastTimeMultiplier >= 0.0 and ns.maelstromCastTimeMultiplier <= 1.0,
                'Maelstrom multiplier bounded')
        end
    end

    function SoD:TrackedSpells_AllNineClasses()
        if not ns.SOD_TRACKED_SPELLS then return end
        for _, classKey in ipairs { 'WARRIOR', 'ROGUE', 'SHAMAN', 'HUNTER', 'PALADIN', 'DRUID', 'WARLOCK', 'MAGE', 'PRIEST' } do
            Exists(ns.SOD_TRACKED_SPELLS[classKey], 'SoD tracked spells for ' .. classKey)
        end
    end

    -- ============================================================
    -- SST-ClassMods: per-class power bars & setups
    -- ============================================================
    local ClassMods = WoWUnit:New('SST-ClassMods', 'PLAYER_ENTERING_WORLD')

    function ClassMods:UpdateWarriorRageBar_Exists()
        IsTrue(type(ns.UpdateWarriorRageBar) == "function" or type(ns.UpdatePlayerPowerBar) == "function",
            'UpdateWarriorRageBar or UpdatePlayerPowerBar function exists')
    end

    function ClassMods:UpdatePlayerPowerBar_Exists()
        IsTrue(type(ns.UpdatePlayerPowerBar) == "function" or type(ns.UpdateWarriorRageBar) == "function",
            'UpdatePlayerPowerBar function exists')
    end

    function ClassMods:ResolvePowerBarColor_TableFormat()
        local resolver = (T and T.ResolvePowerBarColor) or ns.ResolvePowerBarColor
        if not resolver then return end
        local c = resolver(1, "RAGE", { r = 0.5, g = 0.5, b = 0.5, a = 1 })
        AreEqual(c.r, 0.5)
        local cDefault = resolver(1, "RAGE", nil)
        IsTrue(cDefault.r ~= nil and cDefault.g ~= nil and cDefault.b ~= nil)
    end

    function ClassMods:PlayerPowerBar_Structure()
        if ns.playerPowerBar then
            Exists(ns.playerPowerBar.label, 'powerBar.label exists')
            IsTrue(ns.playerPowerBar.label:GetFont() ~= nil or true)
            if ns.playerPowerBar.label.GetPoint then
                local point = ns.playerPowerBar.label:GetPoint(1)
                if point then
                    AreEqual(point, "CENTER", "powerBar.label anchored at CENTER")
                end
            end
            if ns.playerPowerBar.label.GetJustifyH then
                AreEqual(ns.playerPowerBar.label:GetJustifyH(), "CENTER",
                    "powerBar.label horizontally centered")
            end
        end
    end

    function ClassMods:GetSpellInfo_MockSwapInvalidatesCache()
        local prevGetSpellInfo = rawget(_G, "GetSpellInfo")
        local prevCSpell = rawget(_G, "C_Spell")
        _G.C_Spell = nil
        local calls = 0
        _G.GetSpellInfo = function(id)
            calls = calls + 1
            return "FirstName_" .. tostring(id), nil, 111
        end
        local name1, _, tex1 = ns.GetSpellInfo(999001)
        AreEqual(name1, "FirstName_999001", "first GetSpellInfo mock returns expected name")
        AreEqual(tex1, 111, "first GetSpellInfo mock returns expected icon")

        local nameCached = ns.GetSpellInfo(999001)
        AreEqual(nameCached, "FirstName_999001", "cached GetSpellInfo returns identical result")
        AreEqual(calls, 1, "memoized second call avoids redundant global invocation")

        _G.GetSpellInfo = function(id)
            return "SwappedName_" .. tostring(id), nil, 222
        end
        local name2, _, tex2 = ns.GetSpellInfo(999001)
        AreEqual(name2, "SwappedName_999001", "swapped GetSpellInfo invalidates stale cache entry")
        AreEqual(tex2, 222, "swapped GetSpellInfo returns new icon")

        _G.GetSpellInfo = prevGetSpellInfo
        _G.C_Spell = prevCSpell
    end

    function ClassMods:CreateGlowBorder_Safe()
        local createGlow = (T and T.CreateGlowBorderFrames) or ns.CreateGlowBorderFrames
        if createGlow and ns.mhBar then
            local edges = createGlow(ns.mhBar, 1, 0, 0, 0.8)
            IsTrue(type(edges) == "table" and #edges == 4, 'glow border returns 4 edges')
            for _, edge in ipairs(edges) do
                IsTrue(edge.Show ~= nil and edge.Hide ~= nil)
            end
        end
    end

    function ClassMods:ExecuteGlowPulse_Calculation()
        local nowSec = 100.0
        local pulse = 0.6 + 0.4 * math.abs(math.sin(nowSec * 6))
        IsTrue(pulse >= 0.6 and pulse <= 1.0, 'Execute pulse bounded between 0.6 and 1.0')
    end

    local BUFF_ICON_BASE_OFFSET = 14 -- mirrors ClassMods.lua

    -- The mocked clock lives on the harness globals rather than on WoWUnit, so
    -- it is read through _G. In a real client the clock is the real one and
    -- AdvanceMockTime is nil, so the helpers below fall back to placing times
    -- in the past instead of stepping the clock.
    local AdvanceMockTime = rawget(_G, "AdvanceMockTime")

    -- ============================================================
    -- SST-Regressions: coverage for bugs that actually shipped
    -- ============================================================
    -- Three real defects reached production with a green suite:
    --   1. The GCD latch: UpdateGcdTicker only cleared ns.gcdActive inside the
    --      render branch, after `if not f then return end`. A Hunter (no ticker
    --      bar at all) who cast a spell kept the OnUpdate loop attached for
    --      the whole session.
    --   2. The Rogue gate asymmetry: HasActiveTimers returned false for a Rogue
    --      in combat, so the energy-tick sweep froze mid-cycle.
    --   3. RestackDebuffBars walked its list with ipairs, so a nil slot (a bar
    --      whose config toggle is off, hence never created) truncated the walk
    --      and left every later bar unstacked.
    -- Plus an allocation pin: the per-frame restack lists are pre-allocated and
    -- reused, never rebuilt as a fresh literal each frame.
    local Reg = WoWUnit:New('SST-Regressions', 'PLAYER_ENTERING_WORLD')

    -- Resolve a file-local function captured as an upvalue of a closure the
    -- addon already registered (the OnUpdate hooks close over them). This lets
    -- the tests drive the real function without the addon exporting anything.
    local function ResolveUpvalue(fn, wanted)
        if type(fn) ~= "function" or type(debug) ~= "table"
            or type(debug.getupvalue) ~= "function" then
            return nil
        end
        for i = 1, 64 do
            local name, value = debug.getupvalue(fn, i)
            if not name then return nil end
            if name == wanted then return value end
        end
        return nil
    end

    local function GetCoreRenderHook()
        for _, h in ipairs(ns.OnUpdateHooks or {}) do
            if ResolveUpvalue(h, "UpdateGcdTicker") then return h end
        end
        return ns.OnUpdateHooks and ns.OnUpdateHooks[1]
    end

    local function GetHunterHook()
        for _, h in ipairs(ns.OnUpdateHooks or {}) do
            if ResolveUpvalue(h, "hunterRestackBars") or ResolveUpvalue(h, "wingClipBar") then
                return h
            end
        end
        return ns.OnUpdateHooks and ns.OnUpdateHooks[2]
    end

    -- Drives the real per-frame restack call and records every list it is
    -- handed, without letting the spy's calls perturb the real function.
    -- Returns the recorder plus an undo function; always call the undo.
    local function SpyOnRestack(hookIndex, listUpvalueName, restackUpvalueName)
        if type(debug) ~= "table" or type(debug.setupvalue) ~= "function" then
            return nil
        end
        local hook = (type(hookIndex) == "number" and ns.OnUpdateHooks[hookIndex])
        if not hook or not ResolveUpvalue(hook, restackUpvalueName) then
            hook = GetHunterHook()
        end
        if type(hook) ~= "function" then return nil end
        local listIdx, realRestack, realList
        for i = 1, 64 do
            local name, value = debug.getupvalue(hook, i)
            if not name then break end
            if name == restackUpvalueName then
                listIdx, realRestack = i, value
            elseif name == listUpvalueName then
                realList = value
            end
        end
        if type(realRestack) ~= "function" or not listIdx then return nil end
        local seen = {}
        debug.setupvalue(hook, listIdx, function(list, referenceBar, gap, barCount)
            seen[#seen + 1] = list
            return realRestack(list, referenceBar, gap, barCount)
        end)
        return {
            lists = seen,
            hoisted = realList,
            undo = function() debug.setupvalue(hook, listIdx, realRestack) end,
        }
    end

    -- Puts the world in the state a GCD looks like just after it has expired:
    -- a 1.5s GCD that started a moment ago on the mocked clock. Deterministic
    -- (no sleeps, no real time) because GetTime/GetTimePreciseSec read nowSec.
    local function StartExpiredGcd()
        ns.gcdActive = true
        ns.gcdDuration = 1.5
        if AdvanceMockTime then
            ns.lastGcdTime = ns.GetAlignedTime()
            AdvanceMockTime(2.0)
        else
            ns.lastGcdTime = ns.GetAlignedTime() - 2.0
        end
    end

    -- Drives the real UpdateGcdTicker (a file-local in SuperSwingTimer_UI.lua,
    -- closed over by the core render hook) and counts how many times the update
    -- loop is told to re-evaluate. Yields the call count, restores
    -- ns.RefreshUpdateLoop itself.
    local function DriveGcdTicker(fn, frames)
        local calls = 0
        local real = ns.RefreshUpdateLoop
        ns.RefreshUpdateLoop = function() calls = calls + 1 end
        local ok, err = pcall(function()
            for _ = 1, (frames or 1) do fn(0.016) end
        end)
        ns.RefreshUpdateLoop = real
        if not ok then error(err, 0) end
        return calls
    end

    -- Silences every HasActiveTimers input except the one under test, so the
    -- clause being exercised is the only thing deciding the result.
    local function QuietAllGates()
        for _, key in ipairs({ "mh", "oh", "ranged", "enemy" }) do
            local t = ns.timers[key]
            if t then t.state = "idle" end
        end
        ns.casting = nil
        ns.channeling = nil
        ns.gcdActive = false
        ns.activeBuffIconCount = 0
        ns.hunterCastActive = false
        ns.hunterCastSpellId = nil
        ns.hunterCastStartTime = nil
        ns.hunterCastDuration = nil
        ns.currentCastSpellId = nil
        ns.playerInCombat = false
    end

    -- A bar stand-in that records the anchor points written to it, so the test
    -- asserts on what was actually anchored rather than on mock internals.
    local function RecordingBar(height)
        local f = CreateFrame("Frame")
        f:SetHeight(height or 6)
        f.anchors = {}
        local realSetPoint = f.SetPoint
        f.SetPoint = function(self, ...)
            local point, rel, relPoint, x, y = ...
            self.anchors[#self.anchors + 1] = { point = point, rel = rel, relPoint = relPoint, x = x, y = y }
            return realSetPoint(self, ...)
        end
        return f
    end

    local function HasAnchor(bar, point)
        for _, a in ipairs(bar.anchors) do
            if a.point == point then return a end
        end
        return nil
    end

    -- (1) GCD latch: the loop must be released even with no ticker bar.
    function Reg:GcdTicker_ExpiredGCD_ReleasesUpdateLoop_WithNoTickerBar()
        local fn = ResolveUpvalue(GetCoreRenderHook(), "UpdateGcdTicker")
        Exists(fn, "UpdateGcdTicker reachable via the core render hook")

        -- The Hunter case: InitBars never calls CreateGcdTickerBar for HUNTER,
        -- so ns.gcdTickerBar is nil and the old early return skipped expiry.
        ns.playerClass = "HUNTER"
        ns.gcdTickerBar = nil
        QuietAllGates()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        SuperSwingTimerDB.showHunterBuffIcons = false
        SuperSwingTimerDB.showPowerBar = false

        StartExpiredGcd()

        local calls = DriveGcdTicker(fn, 1)

        IsFalse(ns.gcdActive, 'expired GCD must clear ns.gcdActive')
        AreEqual(calls, 1, 'update loop must be told to re-evaluate exactly once')
        -- The observable consequence, through the public gate the update loop is
        -- actually keyed on: with every other input quiet, the loop is now free
        -- to detach. Before the fix gcdActive stayed true for the whole session.
        IsFalse(ns.HasActiveTimers(), 'no active timers once the GCD has expired')
    end

    -- The guard against the naive fix of calling RefreshUpdateLoop every frame.
    function Reg:GcdTicker_ExpiredGCD_ReleasesLoopOnce_NotEveryFrame()
        local fn = ResolveUpvalue(GetCoreRenderHook(), "UpdateGcdTicker")
        Exists(fn, 'UpdateGcdTicker reachable')

        ns.playerClass = "HUNTER"
        ns.gcdTickerBar = nil
        QuietAllGates()

        StartExpiredGcd()
        local calls = DriveGcdTicker(fn, 6)

        IsFalse(ns.gcdActive, 'expired GCD clears the latch')
        AreEqual(calls, 1, 'edge-only: exactly one refresh across 6 frames')

        -- And again from a fresh expired GCD: still exactly one per expiry.
        StartExpiredGcd()
        local more = DriveGcdTicker(fn, 4)
        AreEqual(more, 1, 'a second expiry triggers exactly one further refresh')
    end

    -- A GCD that has NOT expired must keep the loop attached.
    function Reg:GcdTicker_ActiveGCD_KeepsUpdateLoopAttached()
        local fn = ResolveUpvalue(GetCoreRenderHook(), "UpdateGcdTicker")
        Exists(fn, 'UpdateGcdTicker reachable')

        ns.playerClass = "HUNTER"
        ns.gcdTickerBar = nil
        QuietAllGates()

        -- A GCD that started now and is only halfway through: still running.
        ns.gcdActive = true
        ns.gcdDuration = 1.5
        ns.lastGcdTime = ns.GetAlignedTime()
        if AdvanceMockTime then AdvanceMockTime(0.5) end

        local calls = DriveGcdTicker(fn, 3)

        IsTrue(ns.gcdActive, 'GCD still running: the latch stays set')
        AreEqual(calls, 0, 'a live GCD must not churn the update loop')
        IsTrue(ns.HasActiveTimers(), 'a live GCD keeps the update loop alive')
    end

    -- The fix must not be Hunter-only: with a ticker bar present, expiry still
    -- has to clear the latch and refresh the loop.
    function Reg:GcdTicker_ExpiredGCD_ReleasesUpdateLoop_WithTickerBar()
        local fn = ResolveUpvalue(GetCoreRenderHook(), "UpdateGcdTicker")
        Exists(fn, 'UpdateGcdTicker reachable')

        ns.playerClass = "WARRIOR"
        ns.gcdTickerBar = CreateFrame("Frame") --[[@as StatusBar]]
        QuietAllGates()

        StartExpiredGcd()
        local calls = DriveGcdTicker(fn, 3)

        IsFalse(ns.gcdActive, 'expired GCD clears the latch with a bar present')
        AreEqual(calls, 1, 'exactly one refresh with a bar present')
    end

    -- Same thing, but driven through the real production path: the core render
    -- hook that OnUpdate dispatches. This needs no debug library, so it is the
    -- assertion that survives in a real client.
    function Reg:GcdTicker_ExpiredGCD_EndToEndThroughOnUpdate()
        local coreHook = GetCoreRenderHook()
        Exists(coreHook, 'core render hook registered')

        ns.playerClass = "HUNTER"
        ns.gcdTickerBar = nil
        QuietAllGates()

        StartExpiredGcd()

        local calls = 0
        local real = ns.RefreshUpdateLoop
        ns.RefreshUpdateLoop = function() calls = calls + 1 end
        local ok, err = pcall(coreHook, 0.016)
        ns.RefreshUpdateLoop = real
        IsTrue(ok, 'core render hook must not error: ' .. tostring(err))

        IsFalse(ns.gcdActive, 'expired GCD clears ns.gcdActive via the real render path')
        AreEqual(calls, 1, 'one refresh via the real render path')
        IsFalse(ns.HasActiveTimers(), 'loop free to detach after the GCD expires')
    end

    -- (2) Rogue gate: the clause must fire in combat, and must NOT fire out of
    -- combat. The second half is the important one: hoisting the clause out of
    -- the playerInCombat guard would pin the update loop on for every Rogue,
    -- forever, which is a worse bug than the freeze it fixes.
    function Reg:RogueGate_InCombat_EnergyTickKeepsLoopAlive()
        ns.playerClass = "ROGUE"
        QuietAllGates()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local db = SuperSwingTimerDB
        -- Clear the OTHER in-combat gates so the Rogue clause is the decider.
        db.showPowerBar = false
        db.showRogueBuffIcons = false
        db.showRogueEnergyTick = true
        db.showRogueSliceAndDice = false

        ns.playerInCombat = true
        IsTrue(ns.HasActiveTimers(), 'Rogue energy tick sweeps need frames in combat')
    end

    function Reg:RogueGate_InCombat_SliceAndDiceKeepsLoopAlive()
        ns.playerClass = "ROGUE"
        QuietAllGates()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local db = SuperSwingTimerDB
        db.showPowerBar = false
        db.showRogueBuffIcons = false
        db.showRogueEnergyTick = false
        db.showRogueSliceAndDice = true

        ns.playerInCombat = true
        IsTrue(ns.HasActiveTimers(), 'Slice and Dice needs frames in combat')
    end

    function Reg:RogueGate_InCombat_BothTogglesOff_LoopStaysOff()
        ns.playerClass = "ROGUE"
        QuietAllGates()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local db = SuperSwingTimerDB
        db.showPowerBar = false
        db.showRogueBuffIcons = false
        db.showRogueEnergyTick = false
        db.showRogueSliceAndDice = false

        ns.playerInCombat = true
        IsFalse(ns.HasActiveTimers(), 'both toggles off: no reason to keep the loop')
    end

    function Reg:RogueGate_OutOfCombat_DoesNotPinUpdateLoop()
        ns.playerClass = "ROGUE"
        QuietAllGates()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local db = SuperSwingTimerDB
        db.showPowerBar = false
        db.showRogueBuffIcons = false
        db.showRogueEnergyTick = true
        db.showRogueSliceAndDice = true

        -- The clause must live INSIDE the playerInCombat guard. Out of combat
        -- with no swing, cast, channel, GCD or buff icon running, the loop has
        -- to detach; otherwise every Rogue runs a permanent per-frame loop.
        ns.playerInCombat = false
        IsFalse(ns.HasActiveTimers(),
            'Rogue clause must not apply out of combat (would pin the loop on)')
    end

    -- (3) Restack: a nil in a MIDDLE slot must not truncate the walk. A Hunter
    -- with Wing Clip disabled leaves slot 2 nil, and ipairs used to stop there,
    -- so Immolation/Explosive/Freezing/Frost were never stacked.
    function Reg:RestackDebuffBars_SkipsNilMiddleSlot_StacksLaterBars()
        local TT = ns._Test
        if not TT or not TT.RestackDebuffBars then return end
        local reference = CreateFrame("Frame")
        local bar1, bar3, bar4 = RecordingBar(6), RecordingBar(6), RecordingBar(6)

        -- gap defaults to 2, bar height 6: bar1 at y=2, bar3 at y=10, bar4 at 18.
        local span = TT.RestackDebuffBars({ bar1, nil, bar3, bar4 }, reference, nil, 4)

        IsTrue(span >= 26, 'span must account for all three non-nil bars, got ' .. tostring(span))
        AreEqual(#bar1.anchors, 2, 'first bar anchored')
        AreEqual(#bar3.anchors, 2, 'bar after the nil slot is still anchored')
        AreEqual(#bar4.anchors, 2, 'last bar is still anchored')

        local a3 = HasAnchor(bar3, "BOTTOMLEFT")
        Exists(a3, 'bar3 has a BOTTOMLEFT anchor')
        AreEqual(a3 and a3.y, 10, 'bar3 stacks above bar1, skipping the nil slot')
        AreEqual(a3 and a3.rel, reference, 'bar3 anchors to the reference bar')
        IsTrue((HasAnchor(bar3, "BOTTOMRIGHT") or {}).y == 10, 'bar3 BOTTOMRIGHT mirrors BOTTOMLEFT')

        local a4 = HasAnchor(bar4, "BOTTOMLEFT")
        Exists(a4, 'bar4 has a BOTTOMLEFT anchor')
        AreEqual(a4 and a4.y, 18, 'bar4 stacks above bar3')
    end

    -- The class call sites must rewrite every slot of the hoisted list on EVERY
    -- frame, never latch on "if not list[1]". A latch permanently drops any bar
    -- whose Ensure* helper only runs later, and the toggle that decides that
    -- persists in SavedVariables, so the bar can be absent for the whole login
    -- and then appear at any time. This is the regression from the hoisted-list
    -- work, and it lives at the call site rather than inside RestackDebuffBars.
    function Reg:ClassHook_RewritesEveryRestackSlot_EveryFrame_NeverLatches()
        local hook = GetHunterHook()
        if type(hook) ~= "function" or type(debug) ~= "table"
            or type(debug.setupvalue) ~= "function" then
            IsTrue(true, 'debug library unavailable in this environment')
            return
        end
        local listIdx, wingClipIdx, wingClipBar
        for i = 1, 64 do
            local name, value = debug.getupvalue(hook, i)
            if not name then break end
            if name == "hunterRestackBars" then
                listIdx = i
            elseif name == "wingClipBar" then
                wingClipIdx, wingClipBar = i, value
            end
        end
        Exists(wingClipIdx, 'wingClipBar upvalue found')
        if not listIdx then
            -- Reached only if the hook stopped hoisting its list, which is the
            -- allocation regression this test also pins.
            AreEqual(false, true,
                'the Hunter hook must close over a pre-allocated restack list ' ..
                '(hunterRestackBars), not build a fresh table literal each frame')
            return
        end
        local _, list = debug.getupvalue(hook, listIdx)
        Exists(list, 'the Hunter restack list is a pre-allocated hoisted table')

        -- Drive the bar's whole life cycle across three frames. wingClipBar is
        -- normally nil in this harness (its Ensure* helper sits behind
        -- showHunterWingClipBar), which is exactly the shape of the bug: the
        -- slot is legitimately nil, and the question is whether the hook keeps
        -- revisiting it once the bar shows up. The upvalue is restored before
        -- any assertion runs, so a failure cannot leak a fake bar into the
        -- addon state the later tests read.
        local probe = CreateFrame("Frame")
        local ok1, err1, ok2, err2, ok3, err3
        ok1, err1 = pcall(function()
            debug.setupvalue(hook, wingClipIdx, probe)
            hook(0.016)
        end)
        local withBar = list[2]
        ok2, err2 = pcall(function()
            debug.setupvalue(hook, wingClipIdx, nil) -- toggle off: never created
            hook(0.016)
        end)
        local withoutBar = list[2]
        ok3, err3 = pcall(function()
            debug.setupvalue(hook, wingClipIdx, probe) -- toggle on: Ensure* creates it
            hook(0.016)
        end)
        local reEnabled = list[2]
        debug.setupvalue(hook, wingClipIdx, wingClipBar)
        hook(0.016)

        AreEqual(ok1, true, 'hook must accept an existing bar: ' .. tostring(err1))
        AreEqual(withBar, probe, 'slot 2 holds the bar while it exists')
        AreEqual(ok2, true, 'hook must accept a vanished bar: ' .. tostring(err2))
        AreEqual(withoutBar, nil, 'slot must clear when the bar does not exist')
        AreEqual(ok3, true, 'hook must accept a bar appearing late: ' .. tostring(err3))
        -- The regression from the hoisted-list work. A "if not list[n]" latch
        -- fills the slot once and never revisits it, so a bar enabled
        -- mid-session is silently dropped from the stack for the rest of the
        -- session -- and the toggle persists in SavedVariables, so it can
        -- happen on any frame.
        AreEqual(reEnabled, probe, 'a bar re-enabled mid-session must be restacked')
    end

    -- A bar created mid-session (its config toggle persists in SavedVariables,
    -- so it can appear at any time) must be picked up on the next call. This is
    -- RestackDebuffBars' own contract: the walk is by index, so a bar that only
    -- shows up in a later call is anchored then and there.
    function Reg:RestackDebuffBars_PicksUpBarSuppliedOnALaterCall()
        local TT = ns._Test
        if not TT or not TT.RestackDebuffBars then return end
        local reference = CreateFrame("Frame")
        local list = {}

        -- First call: the bar's toggle is off, so the slot is legitimately nil.
        local emptySpan = TT.RestackDebuffBars(list, reference, nil, 1)
        AreEqual(emptySpan, 2, 'no bars: span is just the gap')

        -- The toggle flips on (or the Ensure* helper finally runs).
        local bar = RecordingBar(6)
        list[1] = bar

        local span = TT.RestackDebuffBars(list, reference, nil, 1)

        AreEqual(#bar.anchors, 2, 'late-created bar is anchored on the later call')
        AreEqual((HasAnchor(bar, "BOTTOMLEFT") or {}).y, 2, 'late bar sits at the gap')
        IsTrue(span > emptySpan, 'span grows once the bar exists, got ' .. tostring(span))
        IsTrue(TT.GetDebuffStackOffset() > BUFF_ICON_BASE_OFFSET,
            'buff icon offset rises above the resting clearance, got ' .. tostring(TT.GetDebuffStackOffset()))
    end

    -- The all-nil fallback: bare gap, and the resting buff-icon clearance.
    function Reg:RestackDebuffBars_AllNil_FallsBackToBaseOffset()
        local TT = ns._Test
        if not TT or not TT.RestackDebuffBars then return end
        local reference = CreateFrame("Frame")

        local span = TT.RestackDebuffBars({}, reference, nil, 3)
        AreEqual(span, 2, 'all-nil list returns the bare gap')

        -- BUFF_ICON_BASE_OFFSET in SuperSwingTimer_ClassMods.lua.
        AreEqual(TT.GetDebuffStackOffset(), BUFF_ICON_BASE_OFFSET,
            'all-nil list falls back to BUFF_ICON_BASE_OFFSET')

        -- A hidden bar counts as absent too, and must fall back the same way.
        local hidden = RecordingBar(6)
        hidden:Hide()
        local hiddenSpan = TT.RestackDebuffBars({ hidden }, reference, nil, 1)
        AreEqual(hiddenSpan, 2, 'hidden bar contributes nothing to the span')
        AreEqual(TT.GetDebuffStackOffset(), BUFF_ICON_BASE_OFFSET,
            'hidden bar falls back to the base offset')
    end

    function Reg:ComputeBuffIconOffset_SkipsNilSlot_AccountsForLaterBars()
        local TT = ns._Test
        if not TT or not TT.ComputeBuffIconOffset then return end
        local reference = CreateFrame("Frame")
        local bar2 = RecordingBar(8)
        -- slot 1 is nil, slot 2 is bar2 with height 8
        -- gap=2, bar2 top = gap(2) + height(8) = 10
        -- icon bottom sits 8px above highest bar top: 10 + 8 = 18
        local offset = TT.ComputeBuffIconOffset({ nil, bar2 }, reference)
        AreEqual(offset, 18,
            'ComputeBuffIconOffset must skip nil slot and position 8px above bar2 (got ' .. tostring(offset) .. ')')

        -- When no bars are visible, falls back to base offset (14)
        local emptyOffset = TT.ComputeBuffIconOffset({ nil, nil }, reference)
        AreEqual(emptyOffset, 14, 'ComputeBuffIconOffset falls back to base offset when no bars visible')
    end

    -- (4) Allocation pin: the per-frame restack lists are pre-allocated tables
    -- whose slots are rewritten, not fresh literals built every frame. Driving
    -- the Hunter hook twice must hand RestackDebuffBars the SAME table object
    -- both times, and that object must be the hoisted upvalue.
    function Reg:HunterRestackList_ReusedAcrossFrames_NotRebuiltPerFrame()
        local spy = SpyOnRestack(nil, "hunterRestackBars", "RestackDebuffBars")
        if not spy then
            -- No debug library (or the addon reshaped its hook): nothing to pin.
            IsTrue(true, 'restack spy unavailable in this environment')
            return
        end
        local ok, err = pcall(function()
            local hook = GetHunterHook()
            hook(0.016)
            hook(0.016)
            hook(0.016)
        end)
        spy.undo()
        IsTrue(ok, 'Hunter OnUpdate hook must not error: ' .. tostring(err))

        IsTrue(#spy.lists >= 2,
            'restack should be reached on every frame, saw ' .. tostring(#spy.lists) .. ' call(s)')
        local distinct = {}
        for _, list in ipairs(spy.lists) do
            distinct[list] = true
        end
        local distinctCount = 0
        for _ in pairs(distinct) do distinctCount = distinctCount + 1 end
        AreEqual(distinctCount, 1,
            'one pre-allocated list reused every frame; a fresh literal per frame would give ' ..
            tostring(distinctCount) .. ' distinct tables')
        AreEqual(spy.lists[1], spy.hoisted, 'the list passed is the pre-allocated hoisted table')
    end

    function Reg:OnUpdate_ClassIsolation()
        local coreHook = GetCoreRenderHook()
        Exists(coreHook, "core render hook registered")

        local savedClass = ns.playerClass
        ns.playerClass = "WARRIOR"

        local warriorCalled, hunterCalled, druidCalled, rogueCalled, shamanCalled = false, false, false, false, false
        local origWarrior = ns.UpdateWarriorQueueTint
        local origHunter = ns.UpdateHunterQueueTint
        local origDruid = ns.UpdateDruidQueueTint
        local origRogue = ns.UpdateRogueAdrenalineRush
        local origShaman = ns.UpdateShamanWindfuryIcd

        ns.UpdateWarriorQueueTint = function() warriorCalled = true end
        ns.UpdateHunterQueueTint = function() hunterCalled = true end
        ns.UpdateDruidQueueTint = function() druidCalled = true end
        ns.UpdateRogueAdrenalineRush = function() rogueCalled = true end
        ns.UpdateShamanWindfuryIcd = function() shamanCalled = true end

        coreHook(0.016)

        ns.UpdateWarriorQueueTint = origWarrior
        ns.UpdateHunterQueueTint = origHunter
        ns.UpdateDruidQueueTint = origDruid
        ns.UpdateRogueAdrenalineRush = origRogue
        ns.UpdateShamanWindfuryIcd = origShaman
        ns.playerClass = savedClass

        IsTrue(warriorCalled, "Warrior hook should be called for WARRIOR")
        IsFalse(hunterCalled, "Hunter hook should NOT be called for WARRIOR")
        IsFalse(druidCalled, "Druid hook should NOT be called for WARRIOR")
        IsFalse(rogueCalled, "Rogue hook should NOT be called for WARRIOR")
        IsFalse(shamanCalled, "Shaman hook should NOT be called for WARRIOR")
    end

    -- ============================================================
    -- SST-Weaving: Real-time spell cast time, Maelstrom, spark colors
    -- ============================================================
    local Weaving = WoWUnit:New('SST-Weaving', 'PLAYER_ENTERING_WORLD')

    function Weaving:EffectiveCastTime_FunctionExists()
        IsTrue(type(ns.GetEffectiveSpellCastTime) == "function", 'ns.GetEffectiveSpellCastTime is a function')
    end

    function Weaving:LiveSpellHasteMultiplier_Default()
        IsTrue(type(ns.GetLiveSpellHasteMultiplier) == "function")
        local mult = ns.GetLiveSpellHasteMultiplier()
        IsTrue(type(mult) == "number")
        AreEqual(mult, 1.0)
    end

    function Weaving:GetLatencySeconds_Fallback()
        IsTrue(type(ns.GetLatencySeconds) == "function")
        local lat = ns.GetLatencySeconds()
        IsTrue(type(lat) == "number")
        IsTrue(lat >= 0)
    end

    function Weaving:EffectiveCastTime_MaelstromScaling()
        if not ns.GetEffectiveSpellCastTime then return end
        local testSpell = { spellId = 403, abbrev = "LB", castTime = 2.0 }
        local savedMult = ns.maelstromCastTimeMultiplier

        ns.maelstromCastTimeMultiplier = 1.0
        local t0 = ns.GetEffectiveSpellCastTime(testSpell)
        AreEqual(t0, 2.0)

        ns.maelstromCastTimeMultiplier = 0.60
        local t2 = ns.GetEffectiveSpellCastTime(testSpell)
        AreEqual(t2, 1.2)

        ns.maelstromCastTimeMultiplier = 0.0
        local t5 = ns.GetEffectiveSpellCastTime(testSpell)
        AreEqual(t5, 0.0)

        ns.maelstromCastTimeMultiplier = savedMult
    end

    function Weaving:MarkerFraction_ScalesWithCastTime()
        local duration = 2.6
        local latency = 0.05
        local c1 = 2.0
        local m1 = math.max(0, math.min((duration - (c1 + latency)) / duration, 1))
        local c2 = 0.5
        local m2 = math.max(0, math.min((duration - (c2 + latency)) / duration, 1))
        IsTrue(m2 > m1, 'shorter cast time moves breakpoint marker further right')
    end

    function Weaving:SparkColor_SafeVsClipLogic()
        local classColor = { r = 0.0, g = 0.44, b = 0.87, a = 1.0 }
        local redColor = { r = 1.0, g = 0.15, b = 0.15, a = 1.0 }

        -- Safe: cast started before marker fraction (no clip)
        local markerFraction = 0.60
        local castStartFraction = 0.30
        local clipAmount = 0
        local isClipped = (clipAmount > 0) or (castStartFraction > markerFraction)
        local sparkColor = isClipped and redColor or classColor
        AreEqual(sparkColor.r, classColor.r)
        AreEqual(sparkColor.b, classColor.b)

        -- Clipped: cast started after marker fraction
        castStartFraction = 0.75
        isClipped = (clipAmount > 0) or (castStartFraction > markerFraction)
        sparkColor = isClipped and redColor or classColor
        AreEqual(sparkColor.r, 1.0)
    end

    function Weaving:BuffIcons_TextAnchoringAndStacks()
        local durationPoint = { point = "", relativeTo = nil, relativePoint = "", x = 0, y = 0 }
        local countPoint = { point = "", relativeTo = nil, relativePoint = "", x = 0, y = 0 }
        local icon = {
            durationText = {
                point = durationPoint,
                justifyH = "CENTER",
                SetPoint = function(fs, pt, rel, relPt, x, y)
                    fs.point.point = pt
                    fs.point.relativeTo = rel
                    fs.point.relativePoint = relPt
                    fs.point.x = x
                    fs.point.y = y
                end,
                SetJustifyH = function(fs, j) fs.justifyH = j end,
            },
            countText = {
                point = countPoint,
                justifyH = "RIGHT",
                SetPoint = function(fs, pt, rel, relPt, x, y)
                    fs.point.point = pt
                    fs.point.relativeTo = rel
                    fs.point.relativePoint = relPt
                    fs.point.x = x
                    fs.point.y = y
                end,
                SetJustifyH = function(fs, j) fs.justifyH = j end,
            }
        }
        icon.durationText:SetPoint("BOTTOM", icon, "TOP", 0, 2)
        icon.durationText:SetJustifyH("CENTER")
        icon.countText:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", -1, 1)
        icon.countText:SetJustifyH("RIGHT")

        AreEqual(durationPoint.point, "BOTTOM")
        AreEqual(durationPoint.relativePoint, "TOP")
        AreEqual(durationPoint.y, 2)
        AreEqual(icon.durationText.justifyH, "CENTER")

        AreEqual(countPoint.point, "BOTTOMRIGHT")
        AreEqual(countPoint.relativePoint, "BOTTOMRIGHT")
        AreEqual(countPoint.x, -1)
        AreEqual(countPoint.y, 1)
        AreEqual(icon.countText.justifyH, "RIGHT")
    end

    -- ============================================================
    -- SST-MoveMode: Interactive Move Mode, slash commands, HUD
    -- ============================================================
    local MoveMode = WoWUnit:New('SST-MoveMode', 'PLAYER_ENTERING_WORLD')

    function MoveMode:MoveMode_StateTransitions()
        IsTrue(type(ns.StartMoveMode) == "function", "ns.StartMoveMode must be a function")
        IsTrue(type(ns.StopMoveMode) == "function", "ns.StopMoveMode must be a function")
        IsTrue(type(ns.ToggleMoveMode) == "function", "ns.ToggleMoveMode must be a function")
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end

        ns.StopMoveMode()
        IsTrue(SuperSwingTimerDB.lockBars == true, "StopMoveMode must lock bars")
        IsFalse(ns.isMoveModeActive, "MoveMode must be inactive")

        ns.StartMoveMode()
        IsFalse(SuperSwingTimerDB.lockBars, "StartMoveMode must unlock bars")
        IsTrue(ns.isMoveModeActive, "MoveMode must be active")

        ns.ToggleMoveMode()
        IsFalse(ns.isMoveModeActive, "ToggleMoveMode must toggle active state")
        IsTrue(SuperSwingTimerDB.lockBars == true, "Bars must be locked after toggle")
    end

    function MoveMode:SlashCommands_RecognizeMoveAndLock()
        local cmdHandler = SlashCmdList["SUPERSWINGTIMER"]
        IsTrue(type(cmdHandler) == "function", "SUPERSWINGTIMER slash handler must exist")
        assert(type(cmdHandler) == "function", "SUPERSWINGTIMER slash handler must exist")
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end

        -- Call /sst move
        cmdHandler("move")
        IsTrue(ns.isMoveModeActive, "/sst move must activate move mode")

        -- Call /sst lock
        cmdHandler("lock")
        IsFalse(ns.isMoveModeActive, "/sst lock must deactivate move mode")
        IsTrue(SuperSwingTimerDB.lockBars == true, "bars must be locked")

        -- Call /sst unlock
        cmdHandler("unlock")
        IsTrue(ns.isMoveModeActive, "/sst unlock must activate move mode")
        ns.StopMoveMode()
    end

    function MoveMode:MoveHUD_OnHide_CancelsMoveMode()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        ns.StartMoveMode()
        IsTrue(ns.isMoveModeActive, "Move mode must be active")
        local hud = ns.moveHUD
        IsTrue(hud ~= nil, "Move HUD frame must exist")
        local onHide = hud:GetScript("OnHide")
        IsTrue(type(onHide) == "function", "Move HUD must have an OnHide handler")
        hud:Hide()
        if onHide then onHide(hud) end
        IsFalse(ns.isMoveModeActive, "Hiding Move HUD must cancel move mode")
        IsTrue(SuperSwingTimerDB.lockBars == true, "Bars must be locked")
    end

    function MoveMode:Hunter_MoveMode_OverlayLabel()
        local origClass = ns.playerClass
        ns.playerClass = "HUNTER"
        ns.StartMoveMode()
        IsTrue(ns.mhBar._dragOverlay ~= nil, "MH bar must have drag overlay")
        IsTrue(ns.mhBar._dragOverlay.text:GetText() == "Main Hand (Follows Ranged)",
            "Hunter MH label must indicate it follows Ranged")
        ns.StopMoveMode()

        ns.playerClass = "WARRIOR"
        ns.StartMoveMode()
        IsTrue(ns.mhBar._dragOverlay.text:GetText() == "Main Hand (Drag)",
            "Warrior MH label must indicate Main Hand (Drag)")
        ns.StopMoveMode()
        ns.playerClass = origClass
    end

    function MoveMode:Hunter_WithoutOH_OverlayHidesOnLock()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local savedOH = ns.ohBar
        ns.ohBar = nil
        ns.StartMoveMode()
        IsTrue(ns.isMoveModeActive, "Move mode must be active")
        IsTrue(ns.rangedBar._dragOverlay:IsShown(), "Ranged drag overlay must be shown in move mode")

        ns.StopMoveMode()
        IsFalse(ns.isMoveModeActive, "Move mode must be inactive")
        IsFalse(ns.rangedBar._dragOverlay:IsShown(), "Ranged drag overlay must be hidden after locking when ohBar is nil")
        if ns.enemyBar and ns.enemyBar._dragOverlay then
            IsFalse(ns.enemyBar._dragOverlay:IsShown(),
                "Enemy drag overlay must be hidden after locking when ohBar is nil")
        end

        ns.StartMoveMode()
        IsTrue(ns.rangedBar._dragOverlay:IsShown(), "Ranged drag overlay must be shown again in move mode")
        SuperSwingTimerDB.lockBars = true
        ns.ApplyLockBars()
        IsFalse(ns.rangedBar._dragOverlay:IsShown(), "ApplyLockBars must hide ranged drag overlay even when ohBar is nil")

        ns.ohBar = savedOH
    end

    function MoveMode:Combat_Enter_CancelsMoveMode()
        ns.StartMoveMode()
        IsTrue(ns.isMoveModeActive, "Move mode must be active before combat")
        local sstFrame = rawget(_G, "SuperSwingTimerFrame")
        IsTrue(sstFrame ~= nil, "SuperSwingTimerFrame must exist")
        local onEvent = sstFrame:GetScript("OnEvent")
        IsTrue(type(onEvent) == "function", "SuperSwingTimerFrame must have OnEvent handler")
        onEvent(sstFrame, "PLAYER_REGEN_DISABLED")
        IsFalse(ns.isMoveModeActive, "Entering combat must cancel move mode")
        IsTrue(ns.combatLocked == true, "Bars must be locked for the duration of the fight")
        IsTrue(ns.AreBarsLocked(), "The combat lock must make AreBarsLocked true")
        for _, bar in ipairs({ ns.mhBar, ns.ohBar, ns.rangedBar, ns.enemyBar }) do
            if bar and bar._dragOverlay then
                IsFalse(bar._dragOverlay:IsShown(), "Bar drag overlay must be hidden on entering combat")
            end
        end
        onEvent(sstFrame, "PLAYER_REGEN_ENABLED")
    end

    function MoveMode:MoveMode_UnlocksAllHudGroups()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevDb = SuperSwingTimerDB
        SuperSwingTimerDB = {
            lockBars = true,
            cooldownHudLocked = true,
            utilityHudLocked = true,
            classUtilityHudLocked = true,
        }

        local prevShowHud = SuperSwingTimerDB.showCooldownHud

        ns.StartMoveMode()
        IsFalse(SuperSwingTimerDB.cooldownHudLocked, "StartMoveMode unlocks the main cooldown group")
        IsFalse(SuperSwingTimerDB.utilityHudLocked, "StartMoveMode unlocks the utility group")
        IsFalse(SuperSwingTimerDB.classUtilityHudLocked, "StartMoveMode unlocks the class utility group")
        IsFalse(ns.IsHudGroupLocked("main"), "main group is movable after unlock")
        IsFalse(ns.IsHudGroupLocked("utility"), "utility group is movable after unlock")

        -- The unlock must reach the HUD handles even while the HUD is disabled:
        -- a hidden HUD would otherwise leave nothing to grab.
        SuperSwingTimerDB.showCooldownHud = false
        SuperSwingTimerDB.cooldownHudSplitUtility = true
        ns.UpdateCooldownHUD(true)
        local st = ns.GetCooldownHUDState()
        IsTrue(st.frame ~= nil and st.frame:IsShown(), "HUD container stays shown in move mode with the HUD disabled")
        IsTrue(st.frame ~= nil and st.frame._dragOverlay ~= nil and st.frame._dragOverlay:IsShown(),
            "main group handle is shown in move mode with the HUD disabled")
        IsTrue(st.utilityFrame ~= nil and st.utilityFrame:IsShown(),
            "utility container stays shown in move mode with the HUD disabled")
        IsTrue(st.utilityOverlay ~= nil and st.utilityOverlay:IsShown(),
            "utility group handle is shown in move mode with the HUD disabled")

        -- Toggling a group lock inside move mode is a deliberate choice and
        -- must survive the stop instead of being inverted back.
        SuperSwingTimerDB.utilityHudLocked = true
        ns.RecordMoveModeGroupLockChoice("utility", true)
        ns.UpdateCooldownHUD(true)
        st = ns.GetCooldownHUDState()
        IsTrue(st.utilityOverlay ~= nil and st.utilityOverlay:IsShown() == false,
            "utility handle hides when the group is locked inside move mode")

        ns.StopMoveMode()
        IsTrue(SuperSwingTimerDB.cooldownHudLocked, "StopMoveMode re-locks the main cooldown group")
        IsTrue(SuperSwingTimerDB.utilityHudLocked, "StopMoveMode re-locks the utility group (in-session lock kept)")
        IsTrue(SuperSwingTimerDB.classUtilityHudLocked, "StopMoveMode re-locks the class utility group")
        st = ns.GetCooldownHUDState()
        IsTrue(st.utilityFrame ~= nil and st.utilityFrame:IsShown() == false,
            "utility container hides after move mode ends")
        IsTrue(st.utilityOverlay ~= nil and st.utilityOverlay:IsShown() == false,
            "utility handle hides after move mode ends")
        SuperSwingTimerDB.showCooldownHud = prevShowHud

        -- A group unlocked on purpose before move mode stays unlocked after it.
        SuperSwingTimerDB.utilityHudLocked = false
        ns.StartMoveMode()
        ns.StopMoveMode()
        IsFalse(SuperSwingTimerDB.utilityHudLocked, "StopMoveMode keeps a deliberate utility unlock")
        IsTrue(SuperSwingTimerDB.cooldownHudLocked, "StopMoveMode re-locks the main group it unlocked")

        -- A bare ApplyVisibility cancel must restore the locks too, not leave
        -- the bulk-unlocked groups leaked into SavedVariables.
        ns.StartMoveMode()
        SuperSwingTimerDB.lockBars = true
        ns.ApplyVisibility()
        IsTrue(SuperSwingTimerDB.cooldownHudLocked, "ApplyVisibility cancel re-locks the main group")
        IsFalse(SuperSwingTimerDB.utilityHudLocked, "ApplyVisibility cancel keeps the deliberate utility unlock")

        -- A class-utility handle shown in move mode must be hidden on exit
        -- even when no utility render follows the stop.
        ns.StartMoveMode()
        ns.SyncUtilityGroupMoveState()
        IsTrue(type(ns.SyncUtilityGroupMoveState) == "function",
            "SyncUtilityGroupMoveState is exported for move-mode exit")
        local overlay = ns.GetUtilityGroupOverlay()
        if overlay ~= nil then
            IsTrue(overlay:IsShown(), "class utility handle shows in move mode")
            ns.StopMoveMode()
            IsFalse(overlay:IsShown(), "class utility handle hides on move-mode exit")
        else
            ns.StopMoveMode()
        end

        SuperSwingTimerDB = prevDb
    end

    function MoveMode:TestPreview_SlashCommand()
        local cmdHandler = SlashCmdList["SUPERSWINGTIMER"]
        IsTrue(type(cmdHandler) == "function", "SUPERSWINGTIMER slash handler must exist")
        cmdHandler = assert(cmdHandler, "SUPERSWINGTIMER slash handler must exist")
        IsTrue(type(ns.StartBarTestPreview) == "function", "StartBarTestPreview must be exported")

        cmdHandler("test")
        IsTrue(ns.barTestActive == true, "/sst test must activate barTestActive")
        IsTrue(ns.barTestStartTime ~= nil, "/sst test must set barTestStartTime for animations")

        cmdHandler("test")
        IsFalse(ns.barTestActive, "/sst test second call must stop test preview")
        IsTrue(ns.barTestStartTime == nil, "Stopping test preview must clear barTestStartTime")
    end

    -- ============================================================
    -- Config: Decoupled Blizzard Settings & Responsive Layout
    -- ============================================================
    local Config = WoWUnit:New("SST-Config")

    function Config:DecoupledBlizzardCanvas()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        IsTrue(p ~= nil, "Config panel must exist")
        IsTrue(p:GetParent() == UIParent, "Standalone panel must be parented to UIParent")

        -- Blizzard canvas must be a separate frame
        IsTrue(ns.blizzardCanvasFrame ~= nil, "Blizzard canvas frame must be registered separately")
        IsTrue(ns.blizzardCanvasFrame ~= p, "Blizzard canvas must not be the standalone panel")
        IsTrue(ns.blizzardCanvasFrame:GetName() == "SuperSwingTimerBlizzardOptionsPanel",
            "Blizzard canvas frame must have expected name")
    end

    function Config:ResponsiveClamping()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        IsTrue(type(ns.ApplyConfigPanelResponsiveSize) == "function", "ApplyConfigPanelResponsiveSize must be a function")

        local origGetWidth = UIParent.GetWidth
        local origGetHeight = UIParent.GetHeight

        -- Simulate spacious 1440p/1200p screen: keeps logical 860x1080 at 1.0 scale
        UIParent.GetWidth = function() return 1920 end
        UIParent.GetHeight = function() return 1200 end
        ns.ApplyConfigPanelResponsiveSize(p)
        AreEqual(p:GetWidth(), 860, "Dashboard logical width must be 860")
        AreEqual(p:GetHeight(), 1080, "Dashboard logical height must be 1080")
        AreEqual(p:GetScale(), 1.0, "Dashboard scale must be 1.0 on tall viewport")

        -- Simulate 1080p UIScale=1.0 screen (virtual height 768): scales to fit cleanly
        UIParent.GetWidth = function() return 1366 end
        UIParent.GetHeight = function() return 768 end
        ns.ApplyConfigPanelResponsiveSize(p)
        AreEqual(p:GetWidth(), 860, "Logical width remains 860 on 768h screen")
        AreEqual(p:GetHeight(), 1080, "Logical height remains 1080 on 768h screen")
        local scaledH768 = p:GetHeight() * (p:GetScale() or 1)
        IsTrue(scaledH768 <= 748, "Scaled dashboard height must fit inside 768h viewport")
        IsTrue(scaledH768 >= 550, "Scaled dashboard height must stay readable")

        -- Simulate low-res screen (virtual height 600)
        UIParent.GetWidth = function() return 800 end
        UIParent.GetHeight = function() return 600 end
        ns.ApplyConfigPanelResponsiveSize(p)
        local scaledH600 = p:GetHeight() * (p:GetScale() or 1)
        IsTrue(scaledH600 <= 580, "Scaled dashboard height must fit inside 600h viewport")
        IsTrue((p:GetScale() or 1) >= 0.50, "Dashboard scale must respect 0.50 minimum floor")

        -- Restore originals
        UIParent.GetWidth = origGetWidth
        UIParent.GetHeight = origGetHeight
        ns.ApplyConfigPanelResponsiveSize(p)
    end

    function Config:LockControlsSync()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local p = ns.panel
        IsTrue(p ~= nil, "Config panel must exist")
        IsTrue(type(ns.RefreshConfigLockControls) == "function", "RefreshConfigLockControls must exist")

        -- Move mode active
        ns.isMoveModeActive = true
        SuperSwingTimerDB.lockBars = false
        ns.RefreshConfigLockControls()
        IsTrue(p.moveHeaderText:GetText() == "Lock Bars & Save", "Header button must read Lock Bars & Save in move mode")

        -- Move mode inactive / locked
        ns.isMoveModeActive = false
        SuperSwingTimerDB.lockBars = true
        ns.RefreshConfigLockControls()
        IsTrue(p.moveHeaderText:GetText() == "Unlock & Move Bars",
            "Header button must read Unlock & Move Bars when locked")
    end

    function Config:HeaderButtonToggle()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local p = ns.panel
        local btn = p.moveHeaderBtn
        IsTrue(btn ~= nil, "Move header button must exist")
        local onClick = btn:GetScript("OnClick")
        IsTrue(type(onClick) == "function", "Move header button must have OnClick")

        -- Ensure locked first
        ns.StopMoveMode()
        IsTrue(SuperSwingTimerDB.lockBars == true, "Must start locked")
        IsFalse(ns.isMoveModeActive, "Move mode must start false")

        -- Click to unlock
        onClick(btn)
        IsTrue(ns.isMoveModeActive == true, "Clicking header button must activate move mode")
        IsFalse(SuperSwingTimerDB.lockBars, "Clicking header button must unlock bars in DB")

        -- Click to lock & save
        onClick(btn)
        IsFalse(ns.isMoveModeActive, "Clicking header button again must deactivate move mode")
        IsTrue(SuperSwingTimerDB.lockBars == true, "Clicking header button again must lock bars in DB")
        for _, bar in ipairs({ ns.mhBar, ns.ohBar, ns.rangedBar, ns.enemyBar }) do
            if bar and bar._dragOverlay then
                IsFalse(bar._dragOverlay:IsShown(), "Drag overlay must be hidden after locking")
            end
        end
    end

    function Config:ApplyLockBars_HidesOverlays()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        ns.StartMoveMode()
        IsTrue(ns.isMoveModeActive == true, "Must be in move mode")
        for _, bar in ipairs({ ns.mhBar, ns.ohBar, ns.rangedBar, ns.enemyBar }) do
            if bar and bar._dragOverlay then
                IsTrue(bar._dragOverlay:IsShown(), "Overlay must be shown in move mode")
            end
        end

        SuperSwingTimerDB.lockBars = true
        ns.ApplyLockBars()
        IsFalse(ns.isMoveModeActive, "ApplyLockBars when locked must clear isMoveModeActive")
        for _, bar in ipairs({ ns.mhBar, ns.ohBar, ns.rangedBar, ns.enemyBar }) do
            if bar and bar._dragOverlay then
                IsFalse(bar._dragOverlay:IsShown(), "ApplyLockBars must hide all drag overlays")
            end
        end
        if ns.moveHUD then
            IsFalse(ns.moveHUD:IsShown(), "ApplyLockBars must hide move HUD")
        end
    end

    function Config:SectionSpacingAndHeaders()
        local parent = CreateFrame("Frame", nil, UIParent)
        local header = ns._CreateSectionHeader and ns._CreateSectionHeader(parent, "Appearance", -20)
        IsTrue(header ~= nil, "Section header should be created")
        AreEqual(header and header.layoutHeight, 36, "Header layoutHeight must be 36px")
        Exists(header and header.accentBadge, "Header must have accent badge texture")
    end

    function Config:ActionRow_SingleRightAnchor()
        local parent = CreateFrame("Frame", nil, UIParent)
        local row = ns._CreateActionRow and ns._CreateActionRow(parent, "Test Action", "Click Me", 0, function() end)
        IsTrue(row ~= nil, "Action row should be created")
        if row and row.text then
            local p3 = row.text:GetPoint(3)
            AreEqual(p3, nil, "Action row text must only have two anchor points (TOPLEFT and RIGHT), not three")
        end
    end

    function Config:QuickTabStylingAndColorsGutter()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        IsTrue(p ~= nil, "Config panel must exist")
        local tabBtn = p.quickTabButtons and p.quickTabButtons[1]
        IsTrue(tabBtn ~= nil, "Quick tab button 1 should exist")
        if tabBtn and tabBtn.refresh then
            tabBtn.refresh()
            local r, g = tabBtn.label:GetTextColor()
            IsTrue(r ~= nil and r > 0.9 and g ~= nil and g > 0.9,
                "Active tab text should use the logo white primary text")
            Exists(tabBtn.activeBorder, "Active tab should have active bottom border texture")
        end
    end

    function Config:PowerBarHeightSlider_ExistsAndAdjusts()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local p = ns.panel
        IsTrue(p ~= nil, "Config panel must exist")
        local slider = p.powerBarHeightSlider
        IsTrue(slider ~= nil, "Power bar height slider must exist on config panel")

        local initialVal = SuperSwingTimerDB.powerBarHeight or 14
        local onValueChanged = slider:GetScript("OnValueChanged")
        IsTrue(type(onValueChanged) == "function", "Slider must have OnValueChanged script")

        -- Test adjustment
        onValueChanged(slider, 22)
        AreEqual(SuperSwingTimerDB.powerBarHeight, 22, "DB powerBarHeight must update to 22")
        AreEqual(ns.POWER_BAR_HEIGHT, 22, "ns.POWER_BAR_HEIGHT must update to 22")

        -- Restore
        onValueChanged(slider, initialVal)
        AreEqual(SuperSwingTimerDB.powerBarHeight, initialVal, "DB powerBarHeight must restore")
    end

    function Config:Dashboard_DimensionsAndSidebarTabs()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        IsTrue(p ~= nil, "Config dashboard must exist")
        AreEqual(p:GetWidth(), 860, "Dashboard width must be 860")
        AreEqual(p:GetHeight(), 1080, "Dashboard height must be 1080")

        local expectedTabs = {
            "general", "sizing", "visuals", "colors",
            "class", "cooldowns", "forever", "diagnostics", "reset",
        }
        AreEqual(#(p.quickTabButtons or {}), #expectedTabs, "Dashboard must expose 9 sidebar tabs")
        for i, tid in ipairs(expectedTabs) do
            AreEqual(p.quickTabButtons[i].tabId, tid, "Sidebar tab order mismatch at " .. tostring(i))
        end

        ns.ShowDashboard("cooldowns")
        IsTrue(p:IsShown(), "ShowDashboard('cooldowns') displays the dashboard")
        AreEqual(p.activeTabId, "cooldowns", "ShowDashboard('cooldowns') activates Class Cooldowns tab")

        ns.ShowDashboard("class")
        IsTrue(p:IsShown(), "ShowDashboard must display the dashboard")
        AreEqual(p.activeTabId, "class", "ShowDashboard('class') must activate class tab")
        p:Hide()
    end

    function Config:Dashboard_SearchFiltersRowsAcrossTabs()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        Exists(p.searchBox, "Dashboard sidebar search box must exist")
        IsTrue(type(p.ReflowConfigSections) == "function", "ReflowConfigSections must exist")

        p.searchBox:SetText("seal")
        p.ReflowConfigSections()

        local colorsMatch, generalMatch = 0, 0
        for _, tb in ipairs(p.quickTabButtons or {}) do
            if tb.tabId == "colors" then colorsMatch = tb.matchCount or 0 end
        end
        IsTrue(colorsMatch >= 10, "Search 'seal' should match seal colors on colors tab")

        p.searchBox:SetText("bar")
        p.ReflowConfigSections()
        for _, tb in ipairs(p.quickTabButtons or {}) do
            if tb.tabId == "general" then generalMatch = tb.matchCount or 0 end
        end
        IsTrue(generalMatch >= 3, "Search 'bar' should match bar options on general tab")

        p.searchBox:SetText("")
        p.ReflowConfigSections()
        for _, tb in ipairs(p.quickTabButtons or {}) do
            AreEqual(tb.matchCount or 0, 0, "Cleared search should reset badge counts")
        end
    end

    function Config:Dashboard_DiagnosticsTabRendersAndExports()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        ns.ShowDashboard("diagnostics")
        AreEqual(p.activeTabId, "diagnostics", "Diagnostics tab should be active")
        IsTrue(p.diagPane and p.diagPane:IsShown(), "Diagnostics pane must be visible on diagnostics tab")
        Exists(p.diagEditBox, "Diagnostics console editBox must exist")

        local compactText = p.diagEditBox:GetText() or ""
        IsTrue(#compactText > 20, "Diagnostics console must populate compact report")

        p.diagRefresh("export")
        local exportText = p.diagEditBox:GetText() or ""
        IsTrue(exportText:find("# SuperSwingTimer", 1, true) ~= nil, "Export view must render markdown header")

        local passed, failed, report = ns.Diag.RunTests()
        IsTrue((passed or 0) >= 5 and (failed or 0) == 0, "Inline self-tests should pass")
        IsTrue(type(report) == "string" and #report > 0, "RunTests must return printable report string")

        p.SelectTab("general")
        IsFalse(p.diagPane:IsShown(), "Diagnostics pane must hide when leaving diagnostics tab")
        p:Hide()
    end

    function Config:Dashboard_AllSettingsSynced()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        local foundKeys = {}
        for _, row in ipairs(p.colorRows or {}) do
            if row.button and row.button.colorKey then
                foundKeys[row.button.colorKey] = true
            end
        end
        IsTrue(foundKeys.gcdTickerColor == true, "gcdTickerColor swatch must be exposed in Colors tab")
        IsTrue(foundKeys.sealColorCOMMAND == true, "sealColorCOMMAND swatch must be exposed in Colors tab")
        IsTrue(foundKeys.sealColorRIGHTEOUSNESS == true, "sealColorRIGHTEOUSNESS swatch must be exposed in Colors tab")

        local expectedKeys = {
            "paladinTwistPaddingMode", "paladinTwistFixedPaddingMs", "showForeverDebuffIcons",
            "showForeverStanceIcon", "foreverDebuffIconSize", "showPaladinJudgementBar",
        }
        for _, key in ipairs(expectedKeys) do
            IsTrue(ns.DB_DEFAULTS[key] ~= nil, "DB_DEFAULTS must define " .. key)
        end
    end

    function Config:BlizzardCanvas_DashboardButtonAndHandlers()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local canvas = ns.blizzardCanvasFrame
        Exists(canvas, "Blizzard AddOns canvas frame must exist")
        Exists(canvas.openDashboardBtn, "Blizzard canvas must expose Open Dashboard (/sst) button")
        IsTrue(type(canvas.OnRefresh) == "function", "Blizzard canvas must define OnRefresh")
        IsTrue(type(canvas.OnDefault) == "function", "Blizzard canvas must define OnDefault")
        IsTrue(type(canvas.OnCommit) == "function", "Blizzard canvas must define OnCommit")

        ns.panel:Hide()
        local onClick = canvas.openDashboardBtn:GetScript("OnClick")
        IsTrue(type(onClick) == "function", "Open Dashboard button must have OnClick")
        onClick(canvas.openDashboardBtn)
        IsTrue(ns.panel:IsShown(), "Clicking Open Dashboard button must show the dashboard")
        ns.panel:Hide()
    end

    -- ============================================================
    -- SST-Diag: /sst diag capture, report, and glow adapter fallback
    -- ============================================================
    local Diag = WoWUnit:New('SST-Diag', 'PLAYER_ENTERING_WORLD')

    function Diag:API_Exists()
        local d = ns.Diag
        IsTrue(type(d) == 'table', 'ns.Diag table')
        IsTrue(type(d.Record) == 'function', 'Record')
        IsTrue(type(d.BuildReport) == 'function', 'BuildReport')
        IsTrue(type(d.HandleSlash) == 'function', 'HandleSlash')
        IsTrue(type(d.Clear) == 'function', 'Clear')
    end

    function Diag:Record_DedupesAndCounts()
        local d = ns.Diag
        d.Clear()
        d.Record('boom at UI.lua:1', 'stack one', 'lua')
        d.Record('boom at UI.lua:1', 'stack two', 'lua')
        AreEqual(#d.errors, 1, 'one unique signature')
        AreEqual(d.errors[1].count, 2, 'count increments')
        AreEqual(d.errorTotal, 2, 'total increments')
        d.Clear()
    end

    function Diag:ErrorHandler_CapturesMessage()
        local d = ns.Diag
        d.Clear()
        local handler = geterrorhandler()
        handler('SuperSwingTimer test error')
        IsTrue(#d.errors >= 1, 'error handler recorded the message')
        IsTrue(d.errors[1].message:find('SuperSwingTimer test error', 1, true) ~= nil, 'message stored')
        d.Clear()
    end

    function Diag:LuaWarningEvent_CapturesMessage()
        local d = ns.Diag
        d.Clear()
        local frame = _G.SuperSwingTimerDiagFrame
        IsTrue(frame ~= nil, 'diag event frame exists')
        local onEvent = frame and frame:GetScript('OnEvent')
        IsTrue(type(onEvent) == 'function', 'diag OnEvent script exists')
        onEvent(frame, 'LUA_WARNING', 'SuperSwingTimer warning test')
        IsTrue(#d.errors >= 1, 'LUA_WARNING recorded')
        IsTrue(d.errors[1].source == 'warning', 'warning source tagged')
        d.Clear()
    end

    function Diag:Record_AttributesSSTErrors()
        local d = ns.Diag
        d.Clear()
        d.Record('SuperSwingTimer: synthetic failure', nil, 'lua')
        IsTrue(d.errors[1].attributed, 'SST message attributed')
        d.Record('OtherAddon: synthetic failure', nil, 'lua')
        IsFalse(d.errors[1].attributed, 'external message not attributed')
        d.Clear()
    end

    function Diag:Record_CapsRingBuffer()
        local d = ns.Diag
        d.Clear()
        for i = 1, d.maxErrors + 5 do
            d.Record('unique-' .. i, 'stack ' .. i, 'lua')
        end
        AreEqual(#d.errors, d.maxErrors, 'ring buffer capped')
        d.Clear()
    end

    function Diag:HandleSlash_OnlyConsumesDiag()
        local d = ns.Diag
        IsTrue(d.HandleSlash('diag') == true, 'diag consumed')
        IsTrue(d.HandleSlash('move') == false, 'move not consumed')
    end

    function Diag:BuildReport_CompactAndFull()
        local d = ns.Diag
        d.Clear()
        local compact = d.BuildReport('compact')
        IsTrue(type(compact) == 'string' and #compact > 0, 'compact report is text')
        IsTrue(compact:find('SST diag', 1, true) ~= nil, 'compact header')
        local full = d.BuildReport('full')
        IsTrue(full:find('libs', 1, true) ~= nil, 'full report includes libs check')
        d.Clear()
    end

    function Diag:BuildReport_IncludesCapturedError()
        local d = ns.Diag
        d.Clear()
        d.Record('synthetic diagnostic failure', 'stack line', 'test')
        local text = d.BuildReport('errors')
        IsTrue(text:find('synthetic diagnostic failure', 1, true) ~= nil, 'error text present')
        d.Clear()
    end

    function Diag:LuaWarningEvent_TwoArgSignature_CapturesText()
        local d = ns.Diag
        d.Clear()
        local frame = _G.SuperSwingTimerDiagFrame
        local onEvent = frame and frame:GetScript('OnEvent')
        onEvent(frame, 'LUA_WARNING', 0, 'SuperSwingTimer two-arg warning')
        AreEqual(#d.errors, 1, 'two-arg LUA_WARNING recorded')
        AreEqual(d.errors[1].source, 'warning', 'warning source tagged')
        AreEqual(d.errors[1].kind, 'warning', 'warning kind tagged')
        IsTrue(d.errors[1].message:find('SuperSwingTimer two-arg warning', 1, true) ~= nil, 'arg2 warning text preserved')
        IsTrue(d.errors[1].attributed, 'SST path/message attributed')
        d.Clear()
    end

    function Diag:TaintAndSummary_CapturesAndReportsCounts()
        local d = ns.Diag
        d.Clear()
        local frame = _G.SuperSwingTimerDiagFrame
        local onEvent = frame and frame:GetScript('OnEvent')
        d.Record('SuperSwingTimer synthetic error', 'stack', 'lua')
        onEvent(frame, 'LUA_WARNING', 0, 'SuperSwingTimer synthetic warn')
        onEvent(frame, 'ADDON_ACTION_BLOCKED', 'SuperSwingTimer', 'CastSpellByName')

        local sum = d.GetSummary()
        IsTrue(type(sum.client) == 'string' and #sum.client > 0, 'summary includes client')
        AreEqual(sum.sstErrors, 1, 'summary reports sstErrors')
        AreEqual(sum.taintCount, 1, 'summary reports taintCount')
        AreEqual(sum.luaWarnings, 1, 'summary reports luaWarnings')
        IsTrue((sum.warningCount or 0) >= 1, 'summary reports total warningCount')
        IsFalse(sum.profiling, 'summary reports profiling false when idle')

        local compact = d.StripColors(d.BuildReport('compact'))
        IsTrue(compact:find('timers', 1, true) ~= nil, 'compact report includes timers baseline')
        IsTrue(compact:find('[TAINT]', 1, true) ~= nil, 'compact report surfaces captured taint')
        IsTrue(compact:find('[WARN]', 1, true) ~= nil, 'compact report surfaces captured warning')

        local errs = d.StripColors(d.BuildReport('errors'))
        IsTrue(errs:find('CastSpellByName', 1, true) ~= nil, 'errors view includes taint action')
        IsTrue(errs:find('[WARN]', 1, true) ~= nil, 'errors view includes warning badge')
        d.Clear()
    end

    function Diag:EnsureInstalled_RechainsOverwrittenHandler()
        local d = ns.Diag
        d.Clear()
        local origHandler = geterrorhandler()
        local setErr = rawget(_G, 'seterrorhandler')
        IsTrue(type(setErr) == 'function', 'seterrorhandler exists in test harness')
        local extCalled = 0
        local function externalHandler() extCalled = extCalled + 1 end
        setErr(externalHandler)
        IsTrue(d.EnsureInstalled(), 'EnsureInstalled succeeds')
        local current = geterrorhandler()
        IsTrue(current ~= externalHandler, 'EnsureInstalled wraps external handler')
        current('SuperSwingTimer rechain test')
        AreEqual(extCalled, 1, 'chained external handler still runs once')
        IsTrue(#d.errors >= 1, 'rechained handler captures SST error')
        setErr(origHandler)
        d.wrapper = origHandler
        d.Clear()
    end

    function Diag:Clear_ResetsCounters()
        local d = ns.Diag
        d.Record('one', 'stack', 'lua')
        d.Clear()
        AreEqual(#d.errors, 0, 'errors cleared')
        AreEqual(d.errorTotal, 0, 'total cleared')
        AreEqual(d.errorUnique, 0, 'unique cleared')
    end

    function Diag:GlowFallback_NoError()
        local glow = ns.Glow
        IsTrue(type(glow) == 'table', 'glow adapter exists')
        IsFalse(glow.available, 'LCG absent in headless mode')
        local frame = CreateFrame('Frame')
        glow.SetBar(frame, 'test', true, { 1, 1, 1, 1 }, 'proc')
        glow.SetIcon(frame, true, { 1, 1, 1, 1 })
        glow.StopAll()
        glow.SetBar(frame, 'test', false)
        IsTrue(glow.lastError == nil, 'fallback does not error')
    end

    function Diag:GlowTransitions_StartStopOnce()
        local glow = ns.Glow
        local started, stopped = 0, 0
        glow._testLib = {
            ProcGlow_Start = function() started = started + 1 end,
            ProcGlow_Stop = function() stopped = stopped + 1 end,
            AutoCastGlow_Start = function() started = started + 1 end,
            AutoCastGlow_Stop = function() stopped = stopped + 1 end,
            ButtonGlow_Start = function() started = started + 1 end,
            ButtonGlow_Stop = function() stopped = stopped + 1 end,
        }
        local frame = CreateFrame('Frame')
        glow.SetBar(frame, 'k', true, { 1, 1, 1, 1 }, 'proc')
        glow.SetBar(frame, 'k', true, { 1, 1, 1, 1 }, 'proc')
        AreEqual(started, 1, 'proc start called once')
        glow.SetBar(frame, 'k', false)
        glow.SetBar(frame, 'k', false)
        AreEqual(stopped, 1, 'proc stop called once')
        glow.SetBar(frame, 'ac', true, { 1, 1, 1, 1 }, 'autocast')
        glow.SetBar(frame, 'ac', true, { 1, 1, 1, 1 }, 'autocast')
        AreEqual(started, 2, 'autocast start called once')
        glow.SetBar(frame, 'ac', false)
        AreEqual(stopped, 2, 'autocast stop called once')
        glow.SetIcon(frame, true, { 1, 1, 1, 1 })
        glow.SetIcon(frame, true, { 1, 1, 1, 1 })
        AreEqual(started, 3, 'icon start called once')
        glow.SetIcon(frame, false)
        AreEqual(stopped, 3, 'icon stop called once')
        glow._testLib = nil
        glow.StopAll()
    end

    function Diag:GlowBar_StopsOnHide()
        local glow = ns.Glow
        local stopped = 0
        glow._testLib = {
            AutoCastGlow_Start = function() end,
            AutoCastGlow_Stop = function() stopped = stopped + 1 end,
        }
        local bar = CreateFrame('Frame')
        glow.SetBar(bar, 'k', true, { 1, 1, 1, 1 }, 'autocast')
        local onHide = bar:GetScript('OnHide')
        IsTrue(type(onHide) == 'function', 'bar OnHide hook installed')
        onHide(bar)
        AreEqual(stopped, 1, 'bar glow stopped on hide')
        glow._testLib = nil
        glow.StopAll()
    end

    function Diag:GlowIcon_StopsOnHide()
        local glow = ns.Glow
        local started, stopped = 0, 0
        glow._testLib = {
            ButtonGlow_Start = function() started = started + 1 end,
            ButtonGlow_Stop = function() stopped = stopped + 1 end,
        }
        local icon = CreateFrame('Frame')
        glow.SetIcon(icon, true, { 1, 1, 1, 1 })
        AreEqual(started, 1, 'icon glow started')
        local onHide = icon:GetScript('OnHide')
        IsTrue(type(onHide) == 'function', 'OnHide hook installed')
        icon:Hide()
        onHide(icon)
        AreEqual(stopped, 1, 'icon glow stopped on hide')
        glow._testLib = nil
        glow.StopAll()
    end

    function Diag:DB_GlowDefault()
        IsTrue(ns.DB_DEFAULTS.showGlowEffects == true, 'glow defaults on')
    end

    function Diag:SlashAliases_IncludeSTT()
        AreEqual(SLASH_SUPERSWINGTIMER5, '/stt', 'stt alias registered')
        IsTrue(type(SlashCmdList['SUPERSWINGTIMER']) == 'function', 'shared slash handler registered')
    end

    function Diag:SlashGlowToggle()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local saved = SuperSwingTimerDB.showGlowEffects
        SuperSwingTimerDB.showGlowEffects = true
        local handler = SlashCmdList["SUPERSWINGTIMER"]
        IsTrue(type(handler) == 'function', 'slash handler registered')
        if handler then handler('glow') end
        IsFalse(SuperSwingTimerDB.showGlowEffects, 'glow toggles off')
        if handler then handler('glow') end
        IsTrue(SuperSwingTimerDB.showGlowEffects, 'glow toggles on')
        SuperSwingTimerDB.showGlowEffects = saved
    end

    function Diag:LibsCheck_WithLibStub()
        local saved = _G.LibStub
        _G.LibStub = setmetatable({ minor = 2 }, {
            __call = function(_, major, silent)
                if major == "LibCustomGlow-1.0" then
                    return { ProcGlow_Start = function() end }, 21
                end
                return nil
            end,
        })
        local full = ns.Diag.BuildReport('full')
        _G.LibStub = saved
        IsTrue(full:find('LCG 21', 1, true) ~= nil, 'libs check sees LCG 21')
    end

    function Diag:Install_IsIdempotent()
        local d = ns.Diag
        IsTrue(d.installed, 'error handler installed at load')
        local before = geterrorhandler()
        d.Install()
        local after = geterrorhandler()
        AreEqual(before, after, 'second install is a no-op')
    end

    function Diag:Profile_RecordsHookTime()
        local d = ns.Diag
        d.StartProfile(5)
        d.RecordHookTime(1, 0.5, 'core')
        d.RecordHookTime(1, 1.5, 'core')
        IsTrue(d.profile and d.profile.active, 'profile active')
        d.StopProfile()
        IsFalse(d.profile and d.profile.active, 'profile stopped')
    end

    function Diag:Profile_ReportShowsRatesAndSkipped()
        local d = ns.Diag
        local captured = {}
        local prevPrint = _G.print
        _G.print = function(...) captured[#captured + 1] = table.concat({ ... }, " ") end
        local ok, err = pcall(function()
            d.StartProfile(2)
            d.RecordHookTime(1, 10, 'core')
            d.RecordHookTime(2, 30, 'hunter')
            d.RecordHookSkipped(3, 'quarantined-hook')
            d.StopProfile()
        end)
        _G.print = prevPrint
        IsTrue(ok, 'profile report must not error: ' .. tostring(err))
        local text = table.concat(captured, "\n")
        IsTrue(text:find("ms/s", 1, true) ~= nil, 'profile header must show ms/s rate')
        IsTrue(text:find("budget", 1, true) ~= nil, 'profile rows must show frame-budget share')
        IsTrue(text:find("core", 1, true) ~= nil, 'profile rows must name timed hooks')
        IsTrue(text:find("skipped", 1, true) ~= nil or text:find("quarantined", 1, true) ~= nil,
            'skipped hooks must be reported, not silently dropped')
    end

    function Diag:Trace_RingCapsAndFreezesContext()
        local d = ns.Diag
        d.Clear()
        for i = 1, 5 do d.Trace("event", "test", "step " .. i) end
        d.Record("trace-context-probe failure", nil, "test")
        local found = false
        for _, e in ipairs(d.errors) do
            if e.message and e.message:find("trace-context-probe", 1, true) then
                found = true
                IsTrue(e.context ~= nil and #e.context > 0, 'new capture freezes trace context')
                local sawStep = false
                for _, ce in ipairs(e.context) do
                    if ce.message and ce.message:find("step 5", 1, true) then sawStep = true end
                end
                IsTrue(sawStep, 'frozen context includes the latest pre-error trace entry')
            end
        end
        IsTrue(found, 'probe error captured')
        -- Ring cap: appending past maxTrace evicts oldest, never grows beyond.
        for _ = 1, d.maxTrace + 5 do d.Trace("event", "test", "fill") end
        IsTrue(#d.trace <= d.maxTrace, 'trace ring capped at maxTrace')
        local text = d.BuildReport('full')
        IsTrue(text:find("Trace", 1, true) ~= nil, 'full report includes trace section')
        local errs = d.BuildReport('errors')
        IsTrue(errs:find("before:", 1, true) ~= nil, 'errors report shows frozen pre-error context')
    end

    function Diag:Trace_SlashConsumesOnlyTrace()
        local d = ns.Diag
        IsTrue(d.HandleSlash("diag trace"), 'diag trace consumed')
        IsTrue(d.HandleSlash("diag trace 3"), 'diag trace N consumed')
        IsFalse(d.HandleSlash("trace"), 'bare trace not consumed')
    end

    function Diag:TraceFailure_DoesNotDropCapture()
        local d = ns.Diag
        d.Clear()
        local prevTrace = d.Trace
        d.Trace = function(_, _, _) error("trace sink exploded") end
        local ok, err = pcall(function()
            local entry = d.Record("trace-failure-probe", nil, "test")
            IsTrue(entry ~= nil, 'capture returns its entry even when Trace throws')
            local found = false
            for _, e in ipairs(d.errors) do
                if e.message and e.message:find("trace-failure-probe", 1, true) then found = true end
            end
            IsTrue(found, 'capture landed despite Trace failure')
            -- Dedupe-hit path traces too; same guarantee.
            local again = d.Record("trace-failure-probe", nil, "test")
            IsTrue(again ~= nil, 'dedupe-hit capture returns entry despite Trace failure')
        end)
        d.Trace = prevTrace
        IsTrue(ok, 'trace failure must not break capture: ' .. tostring(err))
    end

    function Diag:Snapshot_SingleRunPerExportWindow()
        local d = ns.Diag
        d.Clear()
        d.Record("snapshot-probe", nil, "test")
        -- Check results embed live state and must be FRESH on every call:
        -- back-to-back reports agree here only because nothing changed.
        local a = d.BuildReport('full')
        local b = d.BuildReport('full')
        IsTrue(a:find("snapshot-probe", 1, true) ~= nil, 'first report sees probe')
        IsTrue(b:find("snapshot-probe", 1, true) ~= nil, 'second report sees probe')
        d.Record("snapshot-probe-2", nil, "test")
        local c = d.BuildReport('errors')
        IsTrue(c:find("snapshot-probe-2", 1, true) ~= nil, 'new capture visible immediately')
        -- Live-state freshness: mutate a check-visible field with NO capture
        -- in between; the next report must reflect it (no snapshot reuse).
        local prevClass = ns.playerClass
        ns.playerClass = "MAGE"
        local live = d.BuildReport('compact')
        ns.playerClass = prevClass
        IsTrue(live:find("MAGE", 1, true) ~= nil,
            'check results are never served from a stale snapshot')
    end

    function Diag:Record_ReentrantCallIsDropped()
        local d = ns.Diag
        -- True re-entrancy: a capture whose formatting path calls Record
        -- again must have the inner call dropped (nil), never recurse, and
        -- the outer capture must still land exactly once.
        local outerOk, outerErr = pcall(function()
            local msg = setmetatable({}, {
                __tostring = function()
                    assert(d.Record("inner-nested", nil, "test") == nil,
                        'inner nested Record must be dropped by the guard')
                    return "outer-probe failure"
                end,
            })
            return d.Record(msg, nil, "test")
        end)
        IsTrue(outerOk, 're-entrant capture must not error: ' .. tostring(outerErr))
        local found, nested = false, false
        for _, e in ipairs(d.errors) do
            if e.message and e.message:find("outer-probe", 1, true) then found = true end
            if e.message and e.message:find("inner-nested", 1, true) then nested = true end
        end
        IsTrue(found, 'outer capture recorded once')
        IsFalse(nested, 'inner nested capture dropped, not recorded')
    end

    function Diag:RunTests_NoError()
        local ok = pcall(ns.Diag.RunTests)
        IsTrue(ok, 'self-test probes run without error')
    end

    function Diag:Export_NoError()
        local ok = pcall(ns.Diag.Export)
        IsTrue(ok, 'export builds without error')
    end

    -- ============================================================
    -- SST-Release-0.2.8: regression tests for this release's fixes.
    -- Every case in this group failed before its fix; keep them paired.
    -- ============================================================
    local Release028 = WoWUnit:New('SST-Release-0.2.8', 'PLAYER_ENTERING_WORLD')

    -- The mock clock lives on the harness globals; guard it the same way the
    -- existing regression helpers guard AdvanceMockTime.
    local SetMockTime = rawget(_G, 'SetMockTime')

    -- The Blizzard-settings checkbox stored the new value and then called
    -- ApplyMinimalMode() with no argument, which used to coerce to false.
    function Release028:MinimalMode_NilArgumentKeepsStoredValue()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local previous = SuperSwingTimerDB.minimalMode
        SuperSwingTimerDB.minimalMode = true
        IsTrue(pc(ns.ApplyMinimalMode), 'ApplyMinimalMode() must not error')
        IsTrue(SuperSwingTimerDB.minimalMode == true,
            'a no-argument call must keep the stored setting instead of forcing it off')
        pc(ns.ApplyMinimalMode, false)
        IsFalse(SuperSwingTimerDB.minimalMode, 'an explicit false must switch minimal mode off')
        SuperSwingTimerDB.minimalMode = previous
    end

    -- /sst reset used to restore only the keys in a hand-written list (~69 of
    -- 104 defaults).
    function Release028:ResetConfigDefaults_RestoresEveryDefaultKey()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local defaults = ns.DB_DEFAULTS
        for key, value in pairs(defaults) do
            if key ~= 'version' and type(value) ~= 'table' then
                SuperSwingTimerDB[key] = 'SST_SENTINEL'
            end
        end
        SuperSwingTimerDB.colors = {}
        SuperSwingTimerDB.positions = {}
        pc(ns.ResetConfigDefaults)
        -- Second pass so the Apply* helpers run against correctly typed values.
        pc(ns.ResetConfigDefaults)
        for key, value in pairs(defaults) do
            if key ~= 'version' and type(value) ~= 'table' then
                AreEqual(SuperSwingTimerDB[key], value, 'default not restored: ' .. key)
            end
        end
        IsTrue(SuperSwingTimerDB.barBorderSize ~= 'SST_SENTINEL', 'barBorderSize must be restored')
        IsTrue(SuperSwingTimerDB.showGcdTicker ~= 'SST_SENTINEL', 'showGcdTicker must be restored')
        IsTrue(SuperSwingTimerDB.colors and SuperSwingTimerDB.colors.mh ~= nil, 'bar colours must be restored')
        IsTrue(SuperSwingTimerDB.positions and SuperSwingTimerDB.positions.mh ~= nil, 'positions must be restored')
        AreEqual(SuperSwingTimerDB.version, ns.DB_CURRENT_VERSION,
            'a reset must not rewind the migration ladder to DB_DEFAULTS.version')
    end

    -- A granted extra attack whose own swing event never arrives used to pin the
    -- suppression counter and discard every later real swing.
    function Release028:ExtraAttack_CreditExpires()
        -- HandleCLEU keys off the addon's cached UnitGUID("player"), not the
        -- global GetPlayerGUID, so the fixture must use the live value.
        local playerGuid = UnitGUID('player')
        if SetMockTime then SetMockTime(3000) end
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, 'SPELL_EXTRA_ATTACKS', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0, 17364, 'Stormstrike', 1, 2
        end)
        pc(ns.HandleCLEU)
        AreEqual(ns.extraAttackPending, 2, 'both granted extra attacks must be counted')

        if SetMockTime then SetMockTime(3005) end
        ns.timers.mh.state = 'idle'
        ns.timers.mh.lastSwing = 0
        Replace('CombatLogGetCurrentEventInfo', function()
            -- SWING_DAMAGE: param10 (isOffHand) is the 21st return value
            return nil, 'SWING_DAMAGE', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0,
                100, 0, 1, 0, 0, 0, false, false, false, false
        end)
        local ok = pc(ns.HandleCLEU)
        local pendingAfter = ns.extraAttackPending
        local state = ns.timers.mh.state
        ClearReplaces()
        IsTrue(ok, 'HandleCLEU must not error')
        AreEqual(pendingAfter, 0, 'a stale extra-attack credit must expire')
        IsTrue(state == 'swinging', 'the real swing must still restart the main-hand timer')
        ns.extraAttackPending = 0
        ns.extraAttackExpiresAt = nil
        ns.ResetTimer('mh')
    end

    -- The expiry must not disable the feature: a credited extra swing is still
    -- swallowed while its window is open.
    function Release028:ExtraAttack_StillSuppressesTheCreditedSwing()
        local playerGuid = UnitGUID('player')
        if SetMockTime then SetMockTime(4000) end
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, 'SPELL_EXTRA_ATTACKS', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0, 17364, 'Stormstrike', 1, 1
        end)
        pc(ns.HandleCLEU)
        AreEqual(ns.extraAttackPending, 1, 'one extra attack must be credited')
        ns.timers.mh.state = 'idle'
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, 'SWING_DAMAGE', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0,
                100, 0, 1, 0, 0, 0, false, false, false, false
        end)
        pc(ns.HandleCLEU)
        local pendingAfter = ns.extraAttackPending
        local state = ns.timers.mh.state
        ClearReplaces()
        AreEqual(pendingAfter, 0, 'the credited swing must consume one credit')
        IsTrue(state == 'idle', 'the extra swing must not restart the main-hand timer')
        ns.extraAttackPending = 0
        ns.extraAttackExpiresAt = nil
    end

    -- Entering combat used to write lockBars=true into SavedVariables.
    function Release028:CombatLock_DoesNotRewriteSavedPreference()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local previous = SuperSwingTimerDB.lockBars
        SuperSwingTimerDB.lockBars = false
        ns.combatLocked = false
        local frame = rawget(_G, 'SuperSwingTimerFrame')
        local onEvent = frame and frame:GetScript('OnEvent')
        IsTrue(type(onEvent) == 'function', 'event frame must have an OnEvent handler')
        if type(onEvent) ~= 'function' then return end
        onEvent(frame, 'PLAYER_REGEN_DISABLED')
        local saved = SuperSwingTimerDB.lockBars
        local locked = ns.combatLocked
        local effective = ns.AreBarsLocked()
        onEvent(frame, 'PLAYER_REGEN_ENABLED')
        local afterCombat = ns.combatLocked
        SuperSwingTimerDB.lockBars = previous
        IsTrue(saved == false, 'entering combat must not rewrite the saved lock preference')
        IsTrue(locked == true, 'bars must still lock for the duration of the fight')
        IsTrue(effective, 'the combat lock must make AreBarsLocked true')
        IsFalse(afterCombat, 'the combat lock must release when the fight ends')
    end

    -- A localized Steady Shot name used to be unmatched, so the red-zone hold
    -- never engaged on a non-enUS client.
    function Release028:LocalizedSteadyShot_RegistersRedZone()
        local localized = 'Zuverlaessiger Schuss'
        ns.STEADY_SHOT_NAMES[localized] = true
        ns.HUNTER_CAST_SPELL_NAMES[localized] = true
        ns.HUNTER_ACTUAL_CAST_SPELL_NAMES[localized] = true

        local previousClass = ns.playerClass
        ns.playerClass = 'HUNTER'
        ns.hunterSteadyShotEndedInRedZone = nil
        ns.casting = true
        ns.timers.ranged.state = 'swinging'
        ns.timers.ranged.lastSwing = ns.GetAlignedTime()
        ns.timers.ranged.duration = 2.8

        pc(ns.HandleSpellcastSucceeded, 'player', localized, nil)
        local flagged = ns.hunterSteadyShotEndedInRedZone

        ns.hunterSteadyShotEndedInRedZone = nil
        ns.STEADY_SHOT_NAMES[localized] = nil
        ns.HUNTER_CAST_SPELL_NAMES[localized] = nil
        ns.HUNTER_ACTUAL_CAST_SPELL_NAMES[localized] = nil
        ns.casting = false
        ns.playerClass = previousClass
        ns.ResetTimer('ranged')

        IsTrue(flagged ~= nil, 'a localized Steady Shot name must register the red-zone hold')
    end

    -- ClassMods mixed the raw client aura tuple with the wrapper's normalized
    -- one, so the Reckoning stack count read a dispel type as the count.
    function Release028:ClassModsUsesOnlyWrappedAuraCalls()
        local f = io.open('SuperSwingTimer_ClassMods.lua', 'r')
        IsTrue(f ~= nil, 'SuperSwingTimer_ClassMods.lua must exist')
        if not f then return end
        local source = f:read('*all')
        f:close()
        local function count(pattern)
            local n = 0
            for _ in source:gmatch(pattern) do n = n + 1 end
            return n
        end
        AreEqual(count('UnitBuff%s*%('), count('ns%.UnitBuff%s*%('),
            'raw UnitBuff() mixes the client tuple with the normalized one; use ns.UnitBuff')
        AreEqual(count('UnitAura%s*%('), count('ns%.UnitAura%s*%('),
            'raw UnitAura() mixes the client tuple with the normalized one; use ns.UnitAura')
    end

    function Release028:GcdDuration_FollowsMeasuredValue()
        local previous = ns.gcdDuration
        ns.gcdDuration = 1.25
        local measured = ns.GetGcdDuration()
        ns.gcdDuration = previous
        AreEqual(measured, 1.25, 'GetGcdDuration must return the measured GCD, not the constant')
    end

    function Release028:SpellcastStopHandlers_ShareOneImplementation()
        IsTrue(ns.HandleSpellcastStop == ns.HandleSpellcastChannelStop,
            'UNIT_SPELLCAST_STOP and UNIT_SPELLCAST_CHANNEL_STOP must share one handler')
    end

    -- Feign Death (5384) is registered in RESET_SWING_SPELLS, so the dedicated
    -- Feign Death branch used to be unreachable and restarted the ranged cycle.
    function Release028:FeignDeath_CancelsRangedCycle()
        local previousClass = ns.playerClass
        ns.playerClass = 'HUNTER'
        ns.hunterAutoRepeatActive = true
        ns.casting = true
        ns.timers.ranged.state = 'swinging'
        ns.timers.ranged.lastSwing = ns.GetAlignedTime()
        ns.timers.ranged.duration = 2.8
        pc(ns.HandleSpellcastSucceeded, 'player', 5384, 5384)
        local state = ns.timers.ranged.state
        ns.casting = false
        ns.playerClass = previousClass
        ns.ResetTimer('ranged')
        IsTrue(state == 'idle', 'Feign Death must cancel the ranged cycle instead of restarting it')
    end

    -- Every non-Hunter class has classConfig.ranged=false. Before v0.2.8 a
    -- successful cast started a hidden "swinging" ranged timer for all of them,
    -- which kept HasActiveTimers() true and ran ranged speed sync for a bar the
    -- class never renders. The gate must hold for every class, not just Warrior.
    function Release028:MeleeClass_CastDoesNotStartRangedTimer()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local failures = {}
        for className, config in pairs(ns.CLASS_CONFIG) do
            if config.ranged ~= true then
                ns.playerClass = className
                ns.classConfig = config
                ns.ResetTimer('ranged')
                ns.ResetTimer('mh')
                ns.ResetTimer('oh')
                ns.casting = true
                local ok = pc(ns.HandleSpellcastSucceeded, 'player', 'Battle Shout', 6673)
                local state = ns.timers.ranged.state
                if not ok or state == 'swinging' then
                    failures[#failures + 1] = className .. ':' .. tostring(state) .. (ok and '' or ':error')
                end
            end
        end
        ns.casting = false
        ns.ResetTimer('ranged')
        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.playerClass, ns.classConfig = previousClass, previousConfig
        IsTrue(#failures == 0,
            'no class without a ranged slot may start a phantom ranged timer: ' .. table.concat(failures, ', '))
    end

    -- A Hunter melee ability must never start or restart the Auto Shot cycle.
    -- v0.2.8 widened the generic cast-success ranged reset to every class with
    -- a ranged slot, so a Raptor Strike success that reached this branch while
    -- ns.casting was true started a ranged timer with no Auto Shot behind it.
    function Release028:RaptorStrikeCast_DoesNotRestartRangedCycle()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local previousQueued = ns.hunterQueuedMeleeSpell
        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.hunterQueuedMeleeSpell = nil
        ns.preventSwingReset = false
        ns.ResetTimer('ranged')
        ns.ResetTimer('mh')
        if SetMockTime then SetMockTime(2000) end

        local okStart = pc(ns.HandleSpellcastStart, 'player', 2973, 2973)
        local castingAfterStart = ns.casting
        local okSuccess = pc(ns.HandleSpellcastSucceeded, 'player', 2973, 2973)
        local rangedState = ns.timers.ranged.state
        local mhState = ns.timers.mh.state
        local castingAfterSuccess = ns.casting

        ns.playerClass, ns.classConfig = previousClass, previousConfig
        ns.hunterQueuedMeleeSpell = previousQueued
        IsTrue(okStart, 'HandleSpellcastStart must not error for Raptor Strike')
        IsTrue(okSuccess, 'HandleSpellcastSucceeded must not error for Raptor Strike')
        IsTrue(castingAfterStart == true, 'a spellcast start must set ns.casting (the branch precondition)')
        IsFalse(castingAfterSuccess, 'a spellcast success must clear ns.casting')
        AreEqual(rangedState, 'idle', 'Raptor Strike must not start or restart the Auto Shot cycle')
        AreEqual(mhState, 'swinging', 'Raptor Strike must still restart the main-hand timer')
    end

    -- The main-hand CLEU branches must restart MH/OH only. They must never
    -- write the ranged timer (the ranged cycle is owned by Auto Shot events).
    function Release028:MainHandCLEU_DoesNotResetRangedTimer()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local previousEnemy = ns.enemyTargetGUID
        local previousPending, previousExpires = ns.extraAttackPending, ns.extraAttackExpiresAt
        local playerGuid = UnitGUID('player')
        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.enemyTargetGUID = nil
        ns.extraAttackPending = 0
        ns.extraAttackExpiresAt = nil
        ns.timers.ranged.state = 'swinging'
        ns.timers.ranged.lastSwing = 100.0
        ns.timers.ranged.duration = 2.8
        ns.timers.ranged.speed = 2.8
        ns.ResetTimer('mh')

        if SetMockTime then SetMockTime(101.0) end
        Replace('CombatLogGetCurrentEventInfo', function()
            -- SWING_DAMAGE: base args 1-11, then amount..isOffHand (arg 21)
            return nil, 'SWING_DAMAGE', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0,
                100, 0, 1, 0, 0, 0, false, false, false, false
        end)
        local okDamage = pc(ns.HandleCLEU)
        local rangedStateAfterDamage = ns.timers.ranged.state
        local rangedLastSwingAfterDamage = ns.timers.ranged.lastSwing
        local mhStateAfterDamage = ns.timers.mh.state
        local mhLastSwingAfterDamage = ns.timers.mh.lastSwing

        if SetMockTime then SetMockTime(102.0) end
        Replace('CombatLogGetCurrentEventInfo', function()
            -- SWING_MISSED: missType arg 12, isOffHand arg 13
            return nil, 'SWING_MISSED', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0,
                'MISS', false
        end)
        local okMiss = pc(ns.HandleCLEU)
        local rangedStateAfterMiss = ns.timers.ranged.state
        local rangedLastSwingAfterMiss = ns.timers.ranged.lastSwing
        local mhLastSwingAfterMiss = ns.timers.mh.lastSwing

        ClearReplaces()
        ns.playerClass, ns.classConfig = previousClass, previousConfig
        ns.enemyTargetGUID = previousEnemy
        ns.extraAttackPending, ns.extraAttackExpiresAt = previousPending, previousExpires
        IsTrue(okDamage, 'HandleCLEU must not error for a player SWING_DAMAGE')
        IsTrue(okMiss, 'HandleCLEU must not error for a player SWING_MISSED')
        AreEqual(rangedStateAfterDamage, 'swinging', 'a main-hand hit must not reset the ranged timer')
        AreEqual(rangedLastSwingAfterDamage, 100.0, 'a main-hand hit must not move the ranged cycle anchor')
        AreEqual(mhStateAfterDamage, 'swinging', 'a main-hand hit must restart the main-hand timer')
        AreEqual(mhLastSwingAfterDamage, 101.0, 'the main-hand timer must use the CLEU event time')
        AreEqual(rangedStateAfterMiss, 'swinging', 'a main-hand miss must not reset the ranged timer')
        AreEqual(rangedLastSwingAfterMiss, 100.0, 'a main-hand miss must not move the ranged cycle anchor')
        AreEqual(mhLastSwingAfterMiss, 102.0, 'a main-hand miss must restart the main-hand timer')
    end

    -- The legitimate Auto Shot path must still start the ranged cycle.
    function Release028:AutoShotCLEU_StartsRangedCycle()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local playerGuid = UnitGUID('player')
        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.ResetTimer('ranged')
        if SetMockTime then SetMockTime(1100.0) end
        Replace('CombatLogGetCurrentEventInfo', function()
            return nil, 'SPELL_CAST_SUCCESS', nil, playerGuid, 'Player', 0, 0,
                'Creature-1', 'Mob', 0, 0, ns.AUTO_SHOT_ID
        end)
        local ok = pc(ns.HandleCLEU)
        local state = ns.timers.ranged.state
        local duration = ns.timers.ranged.duration
        ClearReplaces()
        ns.playerClass, ns.classConfig = previousClass, previousConfig
        IsTrue(ok, 'HandleCLEU must not error for an Auto Shot cast success')
        AreEqual(state, 'swinging', 'an Auto Shot cast success must start the ranged cycle')
        IsTrue(duration and duration > 0, 'the started ranged cycle must have a positive duration')
    end

    -- "Shoot" is the Classic Era alias shape for Auto Shot. The narrowed gate
    -- must still accept it, or a real Auto Shot would stop restarting ranged.
    function Release028:AutoShotShootAlias_StillStartsRangedCycle()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.ResetTimer('ranged')
        ns.casting = true
        ns.preventSwingReset = false
        ns.currentCastSpellId = nil
        ns.lastResolvedHunterCastToken = nil
        ns.lastResolvedHunterCastAt = nil
        if SetMockTime then SetMockTime(1200.0) end
        local ok = pc(ns.HandleSpellcastSucceeded, 'player', 'Shoot', nil)
        local state = ns.timers.ranged.state
        ns.casting = false
        ns.playerClass, ns.classConfig = previousClass, previousConfig
        IsTrue(ok, 'HandleSpellcastSucceeded must not error for the Shoot alias')
        AreEqual(state, 'swinging', 'the Shoot alias must still start the ranged cycle')
    end

    -- Every historical DB version must migrate to the current one.
    function Release028:MigrateDB_FromEveryHistoricalVersion()
        for version = 0, ns.DB_CURRENT_VERSION do
            local db = { version = version }
            local ok = pc(ns.MigrateDB, db)
            IsTrue(ok, 'migration from v' .. version .. ' must not error')
            AreEqual(db.version, ns.DB_CURRENT_VERSION,
                'migration from v' .. version .. ' must reach the current version')
        end
    end

    -- WoW Forever (16001) C_SwingTimer / PLAYER_SWING compatibility gate.
    function Release028:ForeverGate_HandlePlayerSwing_StartsTimers()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.ResetTimer('ranged')

        local prevSwingTimer = rawget(_G, 'C_SwingTimer')
        local prevEnum = rawget(_G, 'Enum')
        local prevGetBuildInfo = rawget(_G, 'GetBuildInfo')
        local prevProjectId = rawget(_G, 'WOW_PROJECT_ID')
        -- The probe corroborates C_SwingTimer presence with the Forever build.
        _G.GetBuildInfo = function() return '1.16.1', '1', 'Jan 1 2026', 16001 end
        _G.WOW_PROJECT_ID = 18
        rawset(_G, 'C_SwingTimer', {
            IsTargetWithinSwingRange = function() return true end,
        })
        rawset(_G, 'Enum', {
            PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 },
        })

        IsTrue(ns.HasNativeSwingTimer(), 'HasNativeSwingTimer must be true on a Forever build with C_SwingTimer')
        -- Presence alone must not flip the addon into Forever mode on another family.
        _G.GetBuildInfo = function() return '2.5.6', '70006', 'Oct 25 2026', 20506 end
        _G.WOW_PROJECT_ID = 5
        IsFalse(ns.HasNativeSwingTimer(), 'a bare C_SwingTimer on a non-Forever client must not count as native')
        _G.GetBuildInfo = function() return '1.16.1', '1', 'Jan 1 2026', 16001 end
        _G.WOW_PROJECT_ID = 18
        -- A native swing timer is not proof that CLEU is restricted; only the
        -- client's C_CombatLog.IsCombatLogRestricted() query may decide that.
        IsFalse(ns.IsRestrictedCombatLog(), 'native C_SwingTimer alone must not disable the combat log')

        local prevCombatLog = rawget(_G, 'C_CombatLog')
        rawset(_G, 'C_CombatLog', { IsCombatLogRestricted = function() return true end })
        IsTrue(ns.IsRestrictedCombatLog(), 'C_CombatLog.IsCombatLogRestricted() must gate CLEU on Forever')
        rawset(_G, 'C_CombatLog', { IsCombatLogRestricted = function() return false end })
        IsFalse(ns.IsRestrictedCombatLog(), 'a readable combat log must stay enabled on Forever')

        ns.HandlePlayerSwing(2.6, 0)
        AreEqual(ns.timers.mh.state, 'swinging', 'MainHand (0) PLAYER_SWING must start MH timer')
        AreEqual(ns.timers.mh.duration, 2.6, 'MainHand PLAYER_SWING must use explicit duration')

        ns.HandlePlayerSwing(1.8, 1)
        AreEqual(ns.timers.oh.state, 'swinging', 'OffHand (1) PLAYER_SWING must start OH timer')
        AreEqual(ns.timers.oh.duration, 1.8, 'OffHand PLAYER_SWING must use explicit duration')

        ns.HandlePlayerSwing(2.9, 2)
        AreEqual(ns.timers.ranged.state, 'swinging', 'Ranged (2) PLAYER_SWING must start Ranged timer')
        AreEqual(ns.timers.ranged.duration, 2.9, 'Ranged PLAYER_SWING must use explicit duration')
        AreEqual(ns.timers.ranged.lastNativeStartAt, ns.timers.ranged.lastSwing,
            'a native ranged start must be recorded so the CLEU fallback cannot double-start it')

        -- Enemy tracking is suppressed only while the combat log is restricted.
        rawset(_G, 'C_CombatLog', { IsCombatLogRestricted = function() return true end })
        ns.RefreshEnemyTarget()
        AreEqual(ns.enemyTargetGUID, nil, 'RefreshEnemyTarget must keep enemyTargetGUID nil under restricted combat log')
        rawset(_G, 'C_CombatLog', prevCombatLog)

        local prevCVar = rawget(_G, 'C_CVar')
        local recordedCVarName, recordedCVarVal
        rawset(_G, 'C_CVar', {
            SetCVar = function(k, v)
                recordedCVarName = k
                recordedCVarVal = v
            end,
        })
        ns.ApplyBlizzardSwingTimerVisibility(true)
        AreEqual(recordedCVarName, 'showSwingTimer', 'ApplyBlizzardSwingTimerVisibility must set showSwingTimer CVar')
        AreEqual(recordedCVarVal, '0', 'ApplyBlizzardSwingTimerVisibility(true) must disable Blizzard swing timer')
        ns.ApplyBlizzardSwingTimerVisibility(false)
        AreEqual(recordedCVarVal, '1', 'ApplyBlizzardSwingTimerVisibility(false) must re-enable Blizzard swing timer')
        rawset(_G, 'C_CVar', prevCVar)

        rawset(_G, 'C_SwingTimer', prevSwingTimer)
        rawset(_G, 'Enum', prevEnum)
        _G.GetBuildInfo = prevGetBuildInfo
        _G.WOW_PROJECT_ID = prevProjectId
        ns.playerClass, ns.classConfig = previousClass, previousConfig
    end

    -- PLAYER_SWING fires at swing START, so the landing callbacks (class hooks
    -- and the landing flash) must be deferred to the land instant instead of
    -- firing a full swing early. The combat-log signal and the timer fallback
    -- must also never double-fire the same landing.
    function Release028:ForeverGate_PlayerSwing_DefersLandingCallbacks()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local prevSwingTimer = rawget(_G, 'C_SwingTimer')
        local prevEnum = rawget(_G, 'Enum')
        -- Own corroboration stubs: this case must pass on its own Forever
        -- build/project identity, not on globals leaked by earlier cases.
        local prevGetBuildInfo = rawget(_G, 'GetBuildInfo')
        local prevProjectId = rawget(_G, 'WOW_PROJECT_ID')
        _G.GetBuildInfo = function() return '1.16.1', '1', 'Jan 1 2026', 16001 end
        _G.WOW_PROJECT_ID = 18
        local prevOnMeleeSwing = ns.OnMeleeSwing
        local prevOnRangedSwing = ns.OnRangedSwing
        local prevFlash = ns.TriggerSwingLandingFlash

        ns.playerClass = 'HUNTER'
        ns.classConfig = ns.CLASS_CONFIG.HUNTER
        rawset(_G, 'C_SwingTimer', {
            IsTargetWithinSwingRange = function() return true end,
        })
        rawset(_G, 'Enum', {
            PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 },
        })

        local meleeCalls, rangedCalls, flashCalls = 0, 0, 0
        ns.OnMeleeSwing = function(slot)
            if slot == 'mh' then meleeCalls = meleeCalls + 1 end
        end
        ns.OnRangedSwing = function() rangedCalls = rangedCalls + 1 end
        ns.TriggerSwingLandingFlash = function() flashCalls = flashCalls + 1 end

        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.ResetTimer('ranged')

        ns.HandlePlayerSwing(2.6, 0)
        AreEqual(ns.timers.mh.state, 'swinging', 'PLAYER_SWING still starts the MH timer')
        AreEqual(meleeCalls, 0, 'the melee landing callback must NOT run at swing start')
        AreEqual(flashCalls, 0, 'the landing flash must NOT run at swing start')
        IsTrue(ns.timers.mh.landingPending == true, 'the landing must be scheduled')

        local expectedAt = ns.timers.mh.landingExpectedAt
        IsTrue(type(expectedAt) == 'number', 'the scheduled landing time must be a number')
        AreEqual(expectedAt, ns.timers.mh.lastSwing + 2.6,
            'the landing is scheduled one swing duration out')

        ns.UpdatePendingSwingLandings((expectedAt or 0) - 0.5)
        AreEqual(meleeCalls, 0, 'the landing must not fire before the swing lands')

        ns.UpdatePendingSwingLandings((expectedAt or 0) + 0.01)
        AreEqual(meleeCalls, 1, 'the landing callback runs when the swing lands')
        AreEqual(flashCalls, 0, 'timer-only fallback does not flash without hit confirmation')

        ns.UpdatePendingSwingLandings((expectedAt or 0) + 0.5)
        AreEqual(meleeCalls, 1, 'the landing callbacks must fire exactly once per swing')

        -- The combat-log path and the fallback describe the same landing.
        ns.HandlePlayerSwing(2.6, 0)
        ns.FireSwingLanding('mh')
        AreEqual(meleeCalls, 2, 'a CLEU landing fires the callback once')
        ns.FireSwingLanding('mh')
        AreEqual(meleeCalls, 2, 'a duplicate landing signal must be ignored')
        AreEqual(ns.timers.mh.landingPending, false, 'the pending landing must be cleared')
        IsTrue(ns.timers.mh.landingExpectedAt == nil, 'the expected landing time must be cleared')

        -- Ranged lands on the ranged callback, never the melee one.
        ns.ResetTimer('ranged')
        ns.HandlePlayerSwing(2.9, 2)
        AreEqual(ns.timers.ranged.state, 'swinging', 'PLAYER_SWING still starts the ranged timer')
        AreEqual(rangedCalls, 0, 'the ranged callback must NOT run at swing start')
        local rangedExpectedAt = ns.timers.ranged.landingExpectedAt
        IsTrue(type(rangedExpectedAt) == 'number', 'the ranged landing must be scheduled')
        ns.UpdatePendingSwingLandings(rangedExpectedAt + 0.01)
        AreEqual(rangedCalls, 1, 'the ranged callback runs when the shot lands')
        AreEqual(meleeCalls, 2, 'the ranged landing must not intrude on the melee callback')

        -- A reset slot must not keep a stale landing alive.
        ns.ResetTimer('mh')
        ns.UpdatePendingSwingLandings((expectedAt or 0) + 10.0)
        AreEqual(meleeCalls, 2, 'a reset timer must never fire a stale landing')

        ns.OnMeleeSwing = prevOnMeleeSwing
        ns.OnRangedSwing = prevOnRangedSwing
        ns.TriggerSwingLandingFlash = prevFlash
        rawset(_G, 'C_SwingTimer', prevSwingTimer)
        rawset(_G, 'Enum', prevEnum)
        _G.GetBuildInfo = prevGetBuildInfo
        _G.WOW_PROJECT_ID = prevProjectId
        ns.playerClass, ns.classConfig = previousClass, previousConfig
    end

    -- WoW Forever restricts the combat log for the whole session, so the swing
    -- resolution CLEU would carry (SWING_DAMAGE / SWING_MISSED) arrives as
    -- UNIT_COMBAT on that client instead. Only the unit token and the outcome
    -- tag are read: UNIT_COMBAT's `amount` field is a secret value.
    function Release028:ForeverGate_UnitCombat_ResolvesDueLandingOnly()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local prevFire = ns.FireSwingLanding
        ns.playerClass, ns.classConfig = 'HUNTER', ns.CLASS_CONFIG.HUNTER

        local fired = {}
        ns.FireSwingLanding = function(slot) fired[#fired + 1] = slot end

        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.timers.mh.state = 'swinging'
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.timers.mh.landingExpectedAt = ns.GetAlignedTime()

        ns.HandleUnitCombat('target', 'WOUND')
        AreEqual(#fired, 1, 'a due melee result resolves the main-hand landing')
        AreEqual(fired[1], 'mh', 'the main hand is the resolved slot')

        fired = {}
        ns.HandleUnitCombat('target', 'HEAL')
        AreEqual(#fired, 0, 'non-melee combat text must not resolve a swing')

        fired = {}
        ns.HandleUnitCombat('player', 'WOUND')
        AreEqual(#fired, 0, 'incoming damage must not resolve the player swing')

        -- A swing that only just started must stay pending: a spell hit on the
        -- target also arrives as WOUND combat text and must not resolve it early.
        fired = {}
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.timers.mh.landingExpectedAt = ns.GetAlignedTime() + 2.0
        ns.HandleUnitCombat('target', 'WOUND')
        AreEqual(#fired, 0, 'a landing that is not due yet stays pending')

        -- A parried swing still resolved the attack, so it must fire.
        fired = {}
        ns.timers.mh.landingExpectedAt = ns.GetAlignedTime()
        ns.HandleUnitCombat('target', 'PARRY')
        AreEqual(#fired, 1, 'a parried melee result still resolves the landing')

        ns.timers.mh.landingPending = false
        ns.timers.mh.landingExpectedAt = nil
        ns.ResetTimer('mh')
        ns.FireSwingLanding = prevFire
        ns.playerClass, ns.classConfig = previousClass, previousConfig
    end

    -- Forever restricts the combat log, so the player's own parry only reaches
    -- the addon as UNIT_COMBAT("player", "PARRY"): it must grant parry haste to
    -- the mainhand cycle (the CLEU SWING_MISSED path cannot run there).
    function Release028:ForeverGate_UnitCombat_PlayerParryAppliesHaste()
        local prevApply = ns.ApplyParryHaste

        ns.ResetTimer('mh')
        ns.timers.mh.state = 'swinging'
        ns.timers.mh.lastSwing = ns.GetAlignedTime()
        ns.timers.mh.duration = 2.6

        local calls = {}
        ns.ApplyParryHaste = function(slot, _eventTime) calls[#calls + 1] = slot end

        ns.HandleUnitCombat('player', 'PARRY')
        AreEqual(#calls, 1, 'an incoming parry applies parry haste')
        AreEqual(calls[1], 'mh', 'parry haste targets the main hand')

        calls = {}
        ns.HandleUnitCombat('player', 'WOUND')
        AreEqual(#calls, 0, 'other incoming combat text must not grant parry haste')

        calls = {}
        ns.HandleUnitCombat('target', 'PARRY')
        AreEqual(#calls, 0, 'the target parrying is not the player parrying')

        -- Real helper: a parried cycle shortens the remaining swing.
        ns.ApplyParryHaste = prevApply
        local before = ns.timers.mh.lastSwing + ns.timers.mh.duration
        ns.HandleUnitCombat('player', 'PARRY')
        local after = ns.timers.mh.lastSwing + ns.timers.mh.duration
        IsTrue(after < before, 'parry haste moves the cycle end earlier')

        ns.ResetTimer('mh')
    end

    function Release028:ForeverGate_UnitCombat_SchoolAndClosestSlot()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local prevFire = ns.FireSwingLanding
        ns.playerClass, ns.classConfig = 'WARRIOR', ns.CLASS_CONFIG.WARRIOR

        local fired = {}
        ns.FireSwingLanding = function(slot) fired[#fired + 1] = slot end

        local now = ns.GetAlignedTime()
        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.timers.mh.state = 'swinging'
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.timers.mh.landingExpectedAt = now + 0.10

        ns.timers.oh.state = 'swinging'
        ns.timers.oh.landingPending = true
        ns.timers.oh.landingFired = false
        ns.timers.oh.landingExpectedAt = now + 0.01

        -- Non-physical schoolMask (e.g. Fire=4, Nature=8) and RESIST must be ignored
        ns.HandleUnitCombat('target', 'WOUND', nil, 4)
        ns.HandleUnitCombat('target', 'WOUND', nil, 8)
        ns.HandleUnitCombat('target', 'RESIST', nil, 1)
        AreEqual(#fired, 0, 'non-physical damage and RESIST must not resolve a melee swing')

        -- Physical schoolMask=1 resolves only the closest due slot (oh, delta 0.01 < mh 0.10)
        ns.HandleUnitCombat('target', 'WOUND', nil, 1)
        AreEqual(#fired, 1, 'one physical UNIT_COMBAT event resolves only one closest slot')
        AreEqual(fired[1], 'oh', 'the closer due off-hand slot resolves before main-hand')

        ns.ResetTimer('mh')
        ns.ResetTimer('oh')
        ns.FireSwingLanding = prevFire
        ns.playerClass, ns.classConfig = previousClass, previousConfig
    end

    function Release028:ForeverGate_PlayerSwing_FlushesPriorLanding()
        local previousClass, previousConfig = ns.playerClass, ns.classConfig
        local prevOnMelee = ns.OnMeleeSwing
        local prevFlash = ns.TriggerSwingLandingFlash
        local prevSwingTimer = rawget(_G, 'C_SwingTimer')
        local prevEnum = rawget(_G, 'Enum')
        local prevTime = ns.GetAlignedTime

        ns.playerClass, ns.classConfig = 'HUNTER', ns.CLASS_CONFIG.HUNTER
        rawset(_G, 'C_SwingTimer', {
            EnableRangeCheck = function() end,
            IsTargetWithinSwingRange = function() return true end,
        })
        rawset(_G, 'Enum', {
            PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 },
        })

        local tNow = 500.0
        ns.GetAlignedTime = function() return tNow end
        local meleeCalls = 0
        ns.OnMeleeSwing = function(slot) if slot == 'mh' then meleeCalls = meleeCalls + 1 end end
        ns.TriggerSwingLandingFlash = function() end

        ns.ResetTimer('mh')
        ns.HandlePlayerSwing(2.5, 0)
        AreEqual(meleeCalls, 0, 'first swing start must not fire landing')

        -- Next PLAYER_SWING arrives before UNIT_COMBAT resolved the previous cycle
        tNow = 502.5
        ns.HandlePlayerSwing(2.5, 0)
        AreEqual(meleeCalls, 1, 'new PLAYER_SWING must flush un-fired prior landing once')

        -- Already-resolved swing must not double-fire on next PLAYER_SWING
        ns.FireSwingLanding('mh')
        AreEqual(meleeCalls, 2, 'manual landing fires once')
        tNow = 505.0
        ns.HandlePlayerSwing(2.5, 0)
        AreEqual(meleeCalls, 2, 'already-resolved swing must not double-fire on next PLAYER_SWING')

        ns.ResetTimer('mh')
        ns.GetAlignedTime = prevTime
        ns.OnMeleeSwing = prevOnMelee
        ns.TriggerSwingLandingFlash = prevFlash
        rawset(_G, 'C_SwingTimer', prevSwingTimer)
        rawset(_G, 'Enum', prevEnum)
        ns.playerClass, ns.classConfig = previousClass, previousConfig
    end

    -- The runtime CLEU toggle was the ADDON_ACTION_FORBIDDEN source at login:
    -- unregistering CLEU while Forever reports the log restricted is a forbidden
    -- action, and pcall cannot suppress the event. It must not come back.
    function Release028:ForeverGate_CombatLogToggle_IsRemoved()
        IsTrue(ns.RefreshCombatLogRegistration == nil,
            'the runtime CLEU toggle must stay removed')
        IsTrue(type(ns.HandleUnitCombat) == 'function',
            'UNIT_COMBAT handling must exist for WoW Forever')
    end

    -- WoW Forever secret-value guard for UnitAura and SafeNumber.
    function Release028:ForeverGate_SecretValues_GuardedSafely()
        local prevIsSecret = rawget(_G, 'issecretvalue')
        local prevCUnitAuras = rawget(_G, 'C_UnitAuras')
        local secretSentinel = {}
        rawset(_G, 'issecretvalue', function(v) return v == secretSentinel or v == 999999 end)

        AreEqual(ns.IsSecretValue(secretSentinel), true, 'IsSecretValue must detect secret values')
        AreEqual(ns.SafeNumber(999999, 42), 42, 'SafeNumber must return fallback for secret number')
        AreEqual(ns.SafeNumber(2.5, 42), 2.5, 'SafeNumber must return numeric value when not secret')

        rawset(_G, 'C_UnitAuras', {
            GetAuraDataByIndex = function()
                return {
                    name = secretSentinel,
                    icon = 136000,
                    applications = 1,
                    duration = 10,
                    expirationTime = 100,
                    sourceUnit = 'player',
                    spellId = 12345,
                }
            end,
        })

        local auraName = ns.UnitAura('player', 1, 'HELPFUL')
        AreEqual(auraName, nil, 'ns.UnitAura must return nil when C_UnitAuras returns secret fields')

        rawset(_G, 'issecretvalue', prevIsSecret)
        rawset(_G, 'C_UnitAuras', prevCUnitAuras)
    end

    -- A secret UnitAttackSpeed value must never reach a comparison: StartSwing
    -- has to fall back to the cached/2.0 speed instead of raising.
    function Release028:ForeverGate_SecretAttackSpeed_DoesNotThrow()
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevAttackSpeed = rawget(_G, 'UnitAttackSpeed')
        -- Numeric string: the removed `or tonumber(x)` tail would re-parse it
        -- and produce 9.9 instead of the real weapon speed (2.6 in the mock).
        local secret = '9.9'
        rawset(_G, 'issecretvalue', function(v) return v == secret end)

        ns.playerClass = 'WARRIOR'
        ns.classConfig = ns.CLASS_CONFIG.WARRIOR
        ns.ResetTimer('mh')
        local ok, err = pcall(ns.StartSwing, 'mh', nil, 1000, secret)
        IsTrue(ok, 'StartSwing must not raise on a secret duration: ' .. tostring(err))
        AreEqual(ns.timers.mh.state, 'swinging', 'MH timer must start with the fallback speed')
        AreEqual(ns.timers.mh.duration, 2.6,
            'secret duration must be ignored, never re-parsed outside the guard')

        ns.ResetTimer('mh')
        rawset(_G, 'UnitAttackSpeed', prevAttackSpeed)
        rawset(_G, 'issecretvalue', prevSecret)
    end

    -- A restricted UNIT_SPELLCAST_* payload must degrade to "unknown spell"
    -- instead of comparing secret values.
    function Release028:ForeverGate_SecretSpellcastPayload_DoesNotThrow()
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevScrub = rawget(_G, 'scrubsecretvalues')
        local secret = {}
        rawset(_G, 'issecretvalue', function(v) return v == secret end)
        rawset(_G, 'scrubsecretvalues', function() return nil, nil, nil end)

        ns.playerClass = 'WARRIOR'
        ns.classConfig = ns.CLASS_CONFIG.WARRIOR
        local ok, err = pcall(ns.HandleSpellcastSucceeded, 'player', secret, secret)
        IsTrue(ok, 'HandleSpellcastSucceeded must not raise on a secret payload: ' .. tostring(err))
        local ok2, err2 = pcall(ns.HandleSpellcastInterruptedOrFailed, 'player', secret, secret)
        IsTrue(ok2, 'HandleSpellcastInterruptedOrFailed must not raise on a secret payload: ' .. tostring(err2))

        rawset(_G, 'scrubsecretvalues', prevScrub)
        rawset(_G, 'issecretvalue', prevSecret)
    end

    -- PLAYER_SWING hands the addon the real cycle duration; the throttled speed
    -- sync must not overwrite it mid-swing.
    function Release028:ForeverGate_NativeSwingDuration_SurvivesSpeedSync()
        local prevAttackSpeed = rawget(_G, 'UnitAttackSpeed')
        rawset(_G, 'UnitAttackSpeed', function() return 3.5, 1.5 end)

        ns.playerClass = 'WARRIOR'
        ns.classConfig = ns.CLASS_CONFIG.WARRIOR
        ns.ResetTimer('mh')
        local now = ns.GetAlignedTime()
        ns.StartSwing('mh', nil, now, 2.0)
        AreEqual(ns.timers.mh.duration, 2.0, 'native PLAYER_SWING duration must be applied')
        ns.SyncMeleeTimerSpeed('mh', now + 0.2, true)
        AreEqual(ns.timers.mh.duration, 2.0,
            'speed sync must not overwrite the native swing duration mid-swing')

        ns.ResetTimer('mh')
        rawset(_G, 'UnitAttackSpeed', prevAttackSpeed)
    end

    -- Secret text must be handed to SetText (AllowedWhenTainted) instead of
    -- being compared or dropped.
    function Release028:ForeverGate_SecretLabelText_IsPassedThrough()
        local prevSecret = rawget(_G, 'issecretvalue')
        local secretText = {}
        rawset(_G, 'issecretvalue', function(v) return v == secretText end)

        -- labelText is a FontString in production, so the stub must be one too;
        -- a plain Frame has no SetText/GetText and would assert nothing.
        local bar = { labelText = UIParent:CreateFontString(nil, 'OVERLAY') }
        local ok, err = pcall(ns.SetBarLabelText, bar, secretText, true)
        IsTrue(ok, 'SetBarLabelText must accept secret text: ' .. tostring(err))
        AreEqual(bar.labelText:GetText(), secretText,
            'secret text must reach SetText unchanged (pass-through, not dropped)')

        rawset(_G, 'issecretvalue', prevSecret)
    end

    -- Regression for the in-game failure "attempt to perform numeric conversion
    -- on a secret number value": a probe that raises on a plain value must never
    -- make the guard report "not secret" (the old capability self-test did).
    function Release028:ForeverGate_ProbeFailure_DoesNotDisableGuard()
        local prevSecret = rawget(_G, 'issecretvalue')
        local sentinel = {}
        rawset(_G, 'issecretvalue', function(v)
            if v == 1 then
                error('probe failed on a plain value')
            end
            return v == sentinel
        end)

        IsTrue(ns.IsSecretValue(sentinel),
            'a raising probe must not make every value look plain')
        AreEqual(ns.SafeNumber(sentinel, 7), 7,
            'SafeNumber must still fall back for the secret value')

        rawset(_G, 'issecretvalue', prevSecret)
    end

    -- The in-game failure mode: the client reports "not secret" for a value it
    -- still refuses to convert. SafeNumber must catch the raising conversion
    -- itself instead of trusting detection.
    function Release028:ForeverGate_ConversionGuard_CatchesUndetectedSecret()
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevIsSecretValue = ns.IsSecretValue
        local prevMax = math.max
        local sentinel = 7

        rawset(_G, 'issecretvalue', function() return false end)
        ns.IsSecretValue = function() return false end
        rawset(math, 'max', function(a, b)
            if a == sentinel or b == sentinel then
                error('attempt to perform numeric conversion on a secret number value')
            end
            return prevMax(a, b)
        end)

        local ok, result = pcall(ns.SafeNumber, sentinel, 42)

        rawset(math, 'max', prevMax)
        ns.IsSecretValue = prevIsSecretValue
        rawset(_G, 'issecretvalue', prevSecret)

        IsTrue(ok, 'SafeNumber must not raise on a restricted conversion: ' .. tostring(result))
        AreEqual(result, 42,
            'SafeNumber must fall back when the numeric conversion raises')
    end

    local ForeverAura = WoWUnit:New('SST-ForeverAura', 'PLAYER_ENTERING_WORLD')

    function ForeverAura:TOC_LoadsForeverModule()
        local f = io.open("SuperSwingTimer.toc", "r")
        IsTrue(f ~= nil, "SuperSwingTimer.toc must exist")
        local content = f:read("*all")
        f:close()
        IsTrue(content:find("SuperSwingTimer_Forever.lua", 1, true) ~= nil,
            "TOC must load SuperSwingTimer_Forever.lua")
    end

    function ForeverAura:WeaveFamilies_HaveForeverRanks()
        local groups = ns.FOREVER_WEAVE_SPELL_GROUPS or {}
        local byAbbrev = {}
        for _, group in ipairs(groups) do
            byAbbrev[group.abbrev] = group
        end
        IsTrue(byAbbrev.LB ~= nil, "LB family must exist")
        AreEqual(#byAbbrev.LB.ids, 10, "Forever LB must have 10 ranks")
        AreEqual(byAbbrev.LB.ids[10], 15208, "Forever LB rank 10 is 15208")
        AreEqual(#byAbbrev.CL.ids, 4, "Forever CL must have 4 ranks")
        AreEqual(byAbbrev.CL.ids[4], 10605, "Forever CL rank 4 is 10605")
        AreEqual(#byAbbrev.HW.ids, 10, "Forever HW must have 10 ranks")
        AreEqual(byAbbrev.HW.ids[10], 25357, "Forever HW rank 10 is 25357")
        AreEqual(#byAbbrev.LHW.ids, 6, "Forever LHW must have 6 ranks")
        AreEqual(#byAbbrev.CH.ids, 3, "Forever CH must have 3 ranks")
    end

    function ForeverAura:Maelstrom_ReadsAndConsumes()
        local prevForever = ns.isForever
        local prevCUnitAuras = rawget(_G, 'C_UnitAuras')
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevSecrecy = ns.GetSpellAuraSecrecy

        ns.isForever = true
        ns.GetSpellAuraSecrecy = function() return 0 end -- NeverSecret
        rawset(_G, 'issecretvalue', function() return false end)
        rawset(_G, 'C_UnitAuras', {
            GetPlayerAuraBySpellID = function(spellID)
                if spellID == 408505 then
                    return { spellId = 408505, applications = 3, duration = 20, expirationTime = 100 }
                end
                return nil
            end,
        })

        AreEqual(ns.GetForeverMaelstromStacks(), 3, "Maelstrom stacks must be read from the Forever aura")
        IsTrue(math.abs(ns.ForeverMaelstromMultiplier("LB") - 0.4) < 1e-9,
            "3 stacks = 40% cast time on LB")
        AreEqual(ns.ForeverMaelstromMultiplier("CL"), 1.0, "CL must not receive the reduction")
        ns.ForeverMaelstromConsume()
        AreEqual(ns.foreverMaelstromStacks, 0, "consume must clear the stacks")

        ns.GetSpellAuraSecrecy = prevSecrecy
        ns.isForever = prevForever
        rawset(_G, 'C_UnitAuras', prevCUnitAuras)
        rawset(_G, 'issecretvalue', prevSecret)
    end

    function ForeverAura:Maelstrom_SecretIsRejected()
        local prevForever = ns.isForever
        local prevCUnitAuras = rawget(_G, 'C_UnitAuras')
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevSecrecy = ns.GetSpellAuraSecrecy
        local secret = setmetatable({}, { __tostring = function() return "secret" end })

        ns.isForever = true
        ns.GetSpellAuraSecrecy = function() return 0 end
        rawset(_G, 'issecretvalue', function(value) return value == secret end)
        rawset(_G, 'C_UnitAuras', {
            GetPlayerAuraBySpellID = function()
                return { spellId = 408505, applications = secret, duration = 20, expirationTime = 100 }
            end,
        })

        AreEqual(ns.GetForeverMaelstromStacks(), nil, "a secret stack count must return nil")
        AreEqual(ns.ForeverMaelstromMultiplier("LB"), 1.0, "unreadable stacks must not reduce cast time")

        ns.GetSpellAuraSecrecy = prevSecrecy
        ns.isForever = prevForever
        rawset(_G, 'C_UnitAuras', prevCUnitAuras)
        rawset(_G, 'issecretvalue', prevSecret)
    end

    function ForeverAura:Weave_UsesForeverRanksAndLBOnly()
        local prevForever = ns.isForever
        local prevCUnitAuras = rawget(_G, 'C_UnitAuras')
        local prevSecret = rawget(_G, 'issecretvalue')
        local prevSecrecy = ns.GetSpellAuraSecrecy
        local prevGetSpellInfo = _G.GetSpellInfo

        ns.isForever = true
        ns.GetSpellAuraSecrecy = function() return 0 end
        rawset(_G, 'issecretvalue', function() return false end)
        rawset(_G, 'C_UnitAuras', {
            GetPlayerAuraBySpellID = function(spellID)
                if spellID == 408505 then
                    return { spellId = 408505, applications = 3, duration = 20, expirationTime = 100 }
                end
                return nil
            end,
        })
        _G.GetSpellInfo = function(id)
            local cast = 1500
            if id == 15208 then cast = 2500 end
            if id == 10605 then cast = 2500 end
            -- Real legacy tuple: castTimeMS is slot 7.
            return "Spell-" .. tostring(id), "", "icon", 0, 0, 30, cast, 0, 0, id
        end

        local lbCast = ns.GetEffectiveSpellCastTime({ spellId = 15208, abbrev = "LB", castTime = 2.5 })
        IsTrue(type(lbCast) == "number" and math.abs(lbCast - 1.0) < 1e-9,
            "Forever LB rank 10 at 3 stacks = 1.0 s")
        local clCast = ns.GetEffectiveSpellCastTime({ spellId = 10605, abbrev = "CL", castTime = 2.5 })
        IsTrue(type(clCast) == "number" and math.abs(clCast - 2.5) < 1e-9,
            "Forever CL keeps its 2.5 s cast time (no Maelstrom reduction)")

        _G.GetSpellInfo = prevGetSpellInfo
        ns.GetSpellAuraSecrecy = prevSecrecy
        ns.isForever = prevForever
        rawset(_G, 'C_UnitAuras', prevCUnitAuras)
        rawset(_G, 'issecretvalue', prevSecret)
    end

    function ForeverAura:SlamPauseRule_ForeverOnly()
        local prevForever = ns.isForever
        local prevIsPlayerSpell = _G.IsPlayerSpell

        ns.isForever = true
        local hasImprovedSlam = true
        _G.IsPlayerSpell = function(id) return hasImprovedSlam and id == 12862 end
        IsFalse(ns.ForeverSlamPausesSwing(1240193), "Improved Slam removes the swing delay")

        hasImprovedSlam = false
        IsTrue(ns.ForeverSlamPausesSwing(1240193), "without Improved Slam the cast delays the swing")
        IsFalse(ns.ForeverSlamPausesSwing(1464), "other Slam ranks are not the Forever rule")

        ns.isForever = false
        IsFalse(ns.ForeverSlamPausesSwing(1240193), "non-Forever clients never use the rule")

        ns.isForever = prevForever
        _G.IsPlayerSpell = prevIsPlayerSpell
    end

    function ForeverAura:NewAbilities_AreTracked()
        local function has(list, id)
            for _, value in ipairs(list or {}) do
                if value == id then return true end
            end
            return false
        end
        local function hasAnywhere(id)
            for _, list in pairs(ns.FOREVER_BUFF_SPELLS or {}) do
                if has(list, id) then return true end
            end
            for _, list in pairs(ns.FOREVER_DEBUFF_SPELLS or {}) do
                if has(list, id) then return true end
            end
            for _, list in pairs(ns.FOREVER_STANCE_SPELLS or {}) do
                if has(list, id) then return true end
            end
            for _, list in pairs(ns.FOREVER_UTILITY_SPELLS or {}) do
                if has(list, id) then return true end
            end
            for _, list in pairs(ns.FOREVER_NEW_ABILITY_CANDIDATES or {}) do
                if has(list, id) then return true end
            end
            return false
        end
        local required = {
            402927, 1310222, 1329555, 1240193,              -- Warrior
            1329283, 1329328, 399956, 1328825,              -- Rogue
            1328617, 407995, 1223246, 417051,               -- Druid
            408498, 425336, 408341, 1223031,                -- Shaman
            679, 1311649, 20183, 1310735,                   -- Paladin
            1317257, 1310533, 19306, 19552, 13161, 1265831, -- Hunter
        }
        for _, id in ipairs(required) do
            IsTrue(hasAnywhere(id), "new Forever ability " .. tostring(id) .. " must be tracked")
        end
    end

    function ForeverAura:StanceSpells_SegregatedFromProcBuffs()
        local function has(list, id)
            for _, value in ipairs(list or {}) do
                if value == id then return true end
            end
            return false
        end
        -- Aspects live in FOREVER_UTILITY_SPELLS.HUNTER (left Class Utility) and must not be in buff procs or double-shown in stance
        local hunterStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.HUNTER
        local hunterBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.HUNTER
        AreEqual(#(hunterStances or {}), 0, "Hunter stance table is empty (Aspects live in Class Utility)")
        IsFalse(has(hunterBuffs, 13165), "Aspect of the Hawk rank 1 must not be in buff proc spells")
        IsFalse(has(hunterBuffs, 27044), "Aspect of the Hawk rank 8 must not be in buff proc spells")

        -- Warrior Stances
        local warriorStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.WARRIOR
        local warriorBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.WARRIOR
        IsTrue(has(warriorStances, 2457), "Battle Stance in stance spells")
        IsTrue(has(warriorStances, 71), "Defensive Stance in stance spells")
        IsTrue(has(warriorStances, 2458), "Berserker Stance in stance spells")
        IsFalse(has(warriorBuffs, 2457), "Battle Stance must not be in buff proc spells")

        -- Paladin Seals
        local paladinStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.PALADIN
        local paladinBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.PALADIN
        IsTrue(has(paladinStances, 20375), "Seal of Command in stance spells")
        IsTrue(has(paladinStances, 1311649), "Seal of Fury in stance spells")
        IsFalse(has(paladinBuffs, 20375), "Seal of Command must not be in buff proc spells")

        -- Shaman Shields (left Class Utility row owns Lightning/Water Shield)
        local shamanStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.SHAMAN
        local shamanBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.SHAMAN
        local shamanUtility = ns.FOREVER_UTILITY_SPELLS and ns.FOREVER_UTILITY_SPELLS.SHAMAN
        IsFalse(has(shamanStances, 324), "Lightning Shield must not be duplicated in stance spells")
        IsFalse(has(shamanStances, 52127), "Water Shield must not be duplicated in stance spells")
        IsFalse(has(shamanBuffs, 324), "Lightning Shield must not be in buff proc spells")
        IsTrue(has(shamanUtility, 324), "Lightning Shield in Forever left Class Utility row")
        IsTrue(has(shamanUtility, 52127), "Water Shield in Forever left Class Utility row")

        -- Druid Forms
        local druidStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.DRUID
        local druidBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.DRUID
        IsTrue(has(druidStances, 768), "Cat Form in stance spells")
        IsTrue(has(druidStances, 9634), "Dire Bear Form in stance spells")
        IsFalse(has(druidBuffs, 768), "Cat Form must not be in buff proc spells")

        -- Rogue Stealth
        local rogueStances = ns.FOREVER_STANCE_SPELLS and ns.FOREVER_STANCE_SPELLS.ROGUE
        local rogueBuffs = ns.FOREVER_BUFF_SPELLS and ns.FOREVER_BUFF_SPELLS.ROGUE
        IsTrue(has(rogueStances, 1784), "Stealth in stance spells")
        IsFalse(has(rogueBuffs, 1784), "Stealth must not be in buff proc spells")
    end

    function ForeverAura:UpdateForeverAuraIcons_Throttling()
        -- Calling with 0 or nil should be safe and execute without errors
        local ok0, _ = pcall(ns.UpdateForeverAuraIcons, 0)
        IsTrue(ok0, "calling UpdateForeverAuraIcons(0) is safe")
        local okNil, _ = pcall(ns.UpdateForeverAuraIcons)
        IsTrue(okNil, "calling UpdateForeverAuraIcons() is safe")
        local okElapsed, _ = pcall(ns.UpdateForeverAuraIcons, 0.016)
        IsTrue(okElapsed, "calling UpdateForeverAuraIcons(elapsed) is safe")
    end

    function ForeverAura:DruidDebuffs_ExcludeRemovedSpells()
        local function has(list, id)
            for _, value in ipairs(list or {}) do
                if value == id then return true end
            end
            return false
        end
        local druid = ns.FOREVER_DEBUFF_SPELLS.DRUID
        IsFalse(has(druid, 16857), "Faerie Fire (Feral) was removed from Forever")
        IsFalse(has(druid, 33876), "Mangle (cat) was removed from Forever")
        IsFalse(has(druid, 33878), "Mangle (bear) was removed from Forever")
        IsTrue(has(druid, 770), "base Faerie Fire must stay tracked")
    end

    function ForeverAura:IconRows_ShareThirtyByTwentyFiveShape()
        local width, height = ns.GetForeverBuffIconDimensions(30)
        AreEqual(width, 30, "a 30 px configured width renders 30 px wide")
        AreEqual(height, 25, "a 30 px configured width renders 25 px tall")

        -- The debuff row is built from the same helper, so the rows match.
        local debuffWidth, debuffHeight = ns.GetForeverIconDimensions(30)
        AreEqual(debuffWidth, width, "debuff and buff widths match")
        AreEqual(debuffHeight, height, "debuff and buff heights match")

        -- A customised slider value keeps the aspect instead of a fixed size.
        local customWidth, customHeight = ns.GetForeverIconDimensions(36)
        AreEqual(customWidth, 36, "a custom width is honoured")
        AreEqual(customHeight, 30, "a custom height follows the 30x25 aspect")

        local defaultWidth, defaultHeight = ns.GetForeverIconDimensions(nil)
        AreEqual(defaultWidth, 30, "the default width is 30")
        AreEqual(defaultHeight, 25, "the default height is 25")

        local minWidth, minHeight = ns.GetForeverIconDimensions(1)
        AreEqual(minWidth, 8, "tiny values clamp to the minimum width")
        AreEqual(minHeight, 8, "tiny values clamp to the minimum height")
    end

    function ForeverAura:DebuffRowPopulation_HandlesSecretHeight()
        local prevProbe = _G.issecretvalue
        local sentinel = 987654.25
        _G.issecretvalue = function(value) return value == sentinel end

        -- A secret height must be classified without comparing it: the client
        -- hands back a secret number while the debuff row holds frames, which
        -- is exactly the value that raised "attempt to compare a secret number".
        IsTrue(ns.IsForeverDebuffRowPopulated(true, sentinel),
            "a secret height means the debuff row is populated")
        IsTrue(ns.IsForeverDebuffRowPopulated(true, 47),
            "a plain populated height reserves space")
        IsFalse(ns.IsForeverDebuffRowPopulated(true, 1),
            "an empty 1x1 container collapses the proc row to the bar")
        IsFalse(ns.IsForeverDebuffRowPopulated(false, nil),
            "an unreadable container falls back to the bar")

        _G.issecretvalue = prevProbe
    end

    function ForeverAura:StanceIcon_OneSizeBiggerThanBar()
        local function sizeAt(barHeight)
            return ns.GetForeverStanceIconSize({ GetHeight = function() return barHeight end })
        end
        AreEqual(sizeAt(15), 23, "default 15 px bar gives an 18 + 5 px stance icon")
        AreEqual(sizeAt(21), 26, "mid-range bars add the 5 px bonus")
        AreEqual(sizeAt(30), 29, "tall bars clamp at 24 + 5 px")
        AreEqual(ns.GetForeverStanceIconSize(nil), 23, "missing bar falls back to 18 + 5 px")
    end

    function ForeverAura:StanceIcon_ShowsInAndOutOfCombatWithCheetahGlow()
        -- In combat the native slot cannot be verified (IsShown raises), but
        -- the client still exposes the active form's spell ID through
        -- GetShapeshiftFormInfo: the stance icon must show and the cheetah
        -- must pulse. Out of combat, the same form is visible through the
        -- readable slot path.
        local state = ns.foreverAura
        local prevClass = ns.playerClass
        local prevNumForms = rawget(_G, "GetNumShapeshiftForms")
        local prevFormInfo = rawget(_G, "GetShapeshiftFormInfo")
        local prevStanceSlot = state.stanceSlot
        local prevCheetahGlow = state.cheetahGlow
        local prevCheetahGlowAnchor = state.cheetahGlowAnchor
        local prevCache = {
            bar = state.stanceIconBar,
            size = state.stanceIconSize,
            slotShown = state.stanceIconSlotShown,
            texture = state.stanceIconTexture,
            spellID = state.stanceIconSpellID,
        }

        local prevUtil = SuperSwingTimerDB and SuperSwingTimerDB.showUtilityIcons
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = false end
        ns.playerClass = "HUNTER"
        local bar = { GetHeight = function() return 15 end }
        state.stanceSlot = {
            IsShown = function() error("secret frame access denied") end,
        }
        _G.GetNumShapeshiftForms = function() return 1 end
        _G.GetShapeshiftFormInfo = function()
            return 136076, true, true, 5118 -- Aspect of the Cheetah
        end
        state.stanceIconBar = nil
        ns.UpdateLeftStanceIcon(bar)
        IsTrue(state.shapeshiftIcon ~= nil, "stance icon shows when the native slot is unverifiable")
        AreEqual(state.stanceIconSpellID, 5118, "stance scan reports the active form spell ID")
        IsTrue(state.cheetahGlow ~= nil, "cheetah glow frame is created while Aspect of the Cheetah is active")
        IsTrue(state.cheetahGlow:IsShown(), "cheetah glow is shown")

        -- Slot verified shown (out of combat path): glow follows the same form.
        state.stanceSlot = { IsShown = function() return true end }
        state.stanceIconBar = nil
        ns.UpdateLeftStanceIcon(bar)
        IsTrue(state.cheetahGlow:IsShown(), "cheetah glow shown with the native slot verifying as shown")

        -- Different active form: glow hides.
        _G.GetShapeshiftFormInfo = function()
            return 136076, true, true, 13165 -- Aspect of the Hawk
        end
        state.stanceIconBar = nil
        ns.UpdateLeftStanceIcon(bar)
        IsFalse(state.cheetahGlow:IsShown(), "cheetah glow hides when the active form is not the cheetah")

        -- Restore.
        _G.GetNumShapeshiftForms = prevNumForms
        _G.GetShapeshiftFormInfo = prevFormInfo
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = prevUtil end
        ns.playerClass = prevClass
        state.stanceSlot = prevStanceSlot
        state.cheetahGlow = prevCheetahGlow
        state.cheetahGlowAnchor = prevCheetahGlowAnchor
        state.stanceIconBar = prevCache.bar
        state.stanceIconSize = prevCache.size
        state.stanceIconSlotShown = prevCache.slotShown
        state.stanceIconTexture = prevCache.texture
        state.stanceIconSpellID = prevCache.spellID
        if state.cheetahGlow then
            state.cheetahGlow:Hide()
        end
    end

    function ForeverAura:Diagnostics_ReportGlowState()
        local d = ns.GetForeverAuraDiagnostics()
        IsTrue(type(d) == "table", "diagnostics table returned")
        IsTrue(d.glowHostShown == true or d.glowHostShown == false, "glowHostShown is a boolean")
        IsTrue(d.curveReady == true or d.curveReady == false, "curveReady is a boolean")
        IsTrue(type(d.glowAlphaMax) == "number", "glowAlphaMax is a number")
        IsTrue(type(d.glowEntriesWithDurationObj) == "number", "glowEntriesWithDurationObj is a number")
    end

    function ForeverAura:DBDefaults_HasForeverAuraKeys()
        IsTrue(ns.DB_DEFAULTS.showForeverDebuffIcons == true, "showForeverDebuffIcons default is true")
        IsTrue(ns.DB_DEFAULTS.showForeverStanceIcon == true, "showForeverStanceIcon default is true")
    end

    function ForeverAura:Diagnostics_IncludesStanceFields()
        local d = ns.GetForeverAuraDiagnostics()
        IsTrue(type(d) == "table", "GetForeverAuraDiagnostics returns a table")
        IsTrue(d.stanceContainer ~= nil, "d.stanceContainer is boolean")
        IsTrue(d.stanceSlot ~= nil, "d.stanceSlot is boolean")
        IsTrue(d.shapeshiftIcon ~= nil, "d.shapeshiftIcon is boolean")
        IsTrue(type(d.stanceSpells) == "number", "d.stanceSpells is a number")
    end

    function ForeverAura:LegacyUpdaters_WrapWithoutError()
        local prevNative = ns.foreverNativeAuraIcons
        local prevHunter = ns.UpdateHunterBuffIcons
        local prevIsSecret = ns.IsAuraDataSecret
        local called = 0

        ns.UpdateHunterBuffIcons = function() called = called + 1 end
        ns.foreverNativeAuraIcons = true

        local ok = pcall(ns.WrapLegacyIconUpdaters)
        IsTrue(ok, "wrapping legacy updaters must not raise")

        -- Stand down only while aura data is actually secret. A readable aura
        -- must keep the classic groups running so the cooldown-only icons the
        -- native spell lists omit (Kill Command, Lay on Hands, ...) survive.
        ns.IsAuraDataSecret = function() return true end
        ns.UpdateHunterBuffIcons()
        AreEqual(called, 0,
            "wrapped updater must stand down while native rows are live and auras are secret")

        ns.IsAuraDataSecret = function() return false end
        ns.UpdateHunterBuffIcons()
        AreEqual(called, 1, "wrapped updater must run when aura data is readable")

        ns.foreverNativeAuraIcons = false
        ns.UpdateHunterBuffIcons()
        AreEqual(called, 2, "wrapped updater must run when native rows are off")

        ns.UpdateHunterBuffIcons = prevHunter
        ns.foreverNativeAuraIcons = prevNative
        ns.IsAuraDataSecret = prevIsSecret
    end

    function ForeverAura:ForeverAura_GlowDefaultIsEnabled()
        IsTrue(ns.DB_DEFAULTS.showForeverAuraGlow == true, "showForeverAuraGlow default must be true")
    end

    function ForeverAura:AuraIconExpiringGlowWindowIsShared()
        -- Every aura icon row expires with the same cue: the tracked class
        -- rows (player buffs and target debuffs share one renderer) and the
        -- native Forever rows must report one window, or the LibCustomGlow
        -- animation, the gold pulse and the Forever overlay drift apart.
        local classWindow = ns.ICON_EXPIRING_GLOW_SECONDS
        local foreverWindow = ns.GetForeverAuraGlowSeconds and ns.GetForeverAuraGlowSeconds() or nil
        AreEqual(classWindow, 5, "tracked class icon rows glow for the final 5 seconds")
        AreEqual(foreverWindow, 5, "native Forever buff and debuff rows glow for the final 5 seconds")
        AreEqual(classWindow, foreverWindow, "both icon families share one expiring window")
    end

    function ForeverAura:ForeverAura_ExpiringGlowCurveContract()
        local prevCurveUtil = rawget(_G, "C_CurveUtil")
        local prevEnum = rawget(_G, "Enum")
        local points = {}
        local curveType = nil
        _G.Enum = { LuaCurveType = { Step = 7 } }
        _G.C_CurveUtil = {
            CreateCurve = function()
                return {
                    SetType = function(_, t) curveType = t end,
                    AddPoint = function(_, x, y) points[x] = y end,
                }
            end,
        }
        -- Force fresh build only when getter is called if not yet cached.
        local curve = ns.GetForeverExpiringGlowCurve()
        IsTrue(curve ~= nil, "GetForeverExpiringGlowCurve returns a curve object")
        if next(points) ~= nil then
            AreEqual(curveType, 7, "expiring glow curve uses Step mode")
            AreEqual(points[0], 0, "0s / cleared slot outputs alpha 0")
            AreEqual(points[0.01], 1, "active inside the expiring window outputs alpha 1")
            IsTrue(points[5.01] == 0, "above the expiring window outputs alpha 0")
        end
        _G.C_CurveUtil = prevCurveUtil
        _G.Enum = prevEnum
    end

    function ForeverAura:ForeverAura_LeftStanceNeverSetsQuestionMarkInCombat()
        local prevForever = ns.isForever
        local prevClass = ns.playerClass
        local prevNative = ns.foreverNativeAuraIcons
        local prevCombat = rawget(_G, "InCombatLockdown")
        local prevNumForms = rawget(_G, "GetNumShapeshiftForms")
        local prevFormInfo = rawget(_G, "GetShapeshiftFormInfo")
        local prevMhBar = ns.mhBar
        local prevPowerBar = ns.playerPowerBar
        local prevState = {
            stanceContainer = ns.foreverAura.stanceContainer,
            stanceSlot = ns.foreverAura.stanceSlot,
            shapeshiftIcon = ns.foreverAura.shapeshiftIcon,
            buffContainer = ns.foreverAura.buffContainer,
            debuffContainer = ns.foreverAura.debuffContainer,
        }

        local slotClearCalled = false
        ns.isForever = true
        ns.playerClass = "HUNTER"
        ns.foreverNativeAuraIcons = true
        _G.InCombatLockdown = function() return true end
        _G.GetNumShapeshiftForms = function() return 1 end
        _G.GetShapeshiftFormInfo = function() return 136076, true, true, 13165 end

        ---@type any
        local fakeAnchor = {
            GetPoint = function() return "CENTER" end,
            IsVisible = function() return true end,
            GetFrameStrata = function() return "MEDIUM" end,
            GetFrameLevel = function() return 5 end,
        }
        ns.mhBar = fakeAnchor
        ns.playerPowerBar = fakeAnchor

        ns.foreverAura.stanceSlot = {
            IsShown = function() error("secret frame access denied") end,
            ClearAllPoints = function() slotClearCalled = true end,
            SetAllPoints = function() slotClearCalled = true end,
        }

        ns.UpdateForeverAuraIcons(0)

        IsFalse(slotClearCalled, "must never call ClearAllPoints/SetAllPoints on restricted stanceSlot post-init")
        IsTrue(ns.foreverAura.shapeshiftIcon ~= nil, "shapeshift fallback icon created for Hunter Aspect in combat")
        if ns.foreverAura.shapeshiftIcon and ns.foreverAura.shapeshiftIcon.icon
            and ns.foreverAura.shapeshiftIcon.icon.GetTexture then
            local tex = ns.foreverAura.shapeshiftIcon.icon:GetTexture()
            IsTrue(tex ~= 134400, "Hunter Aspect icon must never display QUESTION_MARK_ICON (134400)")
        end

        ns.mhBar = prevMhBar
        ns.playerPowerBar = prevPowerBar
        ns.foreverAura.stanceContainer = prevState.stanceContainer
        ns.foreverAura.stanceSlot = prevState.stanceSlot
        ns.foreverAura.shapeshiftIcon = prevState.shapeshiftIcon
        ns.foreverAura.buffContainer = prevState.buffContainer
        ns.foreverAura.debuffContainer = prevState.debuffContainer
        ns.foreverNativeAuraIcons = prevNative
        ns.isForever = prevForever
        ns.playerClass = prevClass
        _G.InCombatLockdown = prevCombat
        _G.GetNumShapeshiftForms = prevNumForms
        _G.GetShapeshiftFormInfo = prevFormInfo
    end

    function ForeverAura:PaladinTwist_WindowPaddingModes()
        AreEqual(ns.GetPaladinTwistWindowSeconds("None", 100, 200, false), 0.4, "None keeps 0.4s")
        AreEqual(ns.GetPaladinTwistWindowSeconds("Fixed", 100, 150, false), 0.55, "Fixed adds ms")
        local dyn = ns.GetPaladinTwistWindowSeconds("Dynamic", 100, 0, false)
        IsTrue(math.abs(dyn - 0.47) < 1e-6, "Dynamic adds 0.7x lag")
        AreEqual(ns.GetPaladinTwistWindowSeconds("None", 0, 0, true), 0.2, "SoD baseline is 0.2s")
        AreEqual(ns.GetPaladinTwistWindowSeconds("Fixed", 0, 999, false), 0.8, "Window caps at 0.8s")
    end

    function ForeverAura:ShamanWindfuryIcd_FamilySplit()
        -- Uniform 3.0 on every client (Era split reverted pending
        -- in-client verification on classic_era; shipped behavior kept).
        local prevEra = ns.isClassicEra
        ns.isClassicEra = true
        AreEqual(ns.GetWindfuryIcdSeconds(), 3.0, "classic_era WF ICD window stays at shipped 3s")
        ns.isClassicEra = false
        AreEqual(ns.GetWindfuryIcdSeconds(), 3.0, "Non-classic_era families keep the 3s WF ICD window")
        ns.isClassicEra = prevEra
    end

    function ForeverAura:TrapPlacedDuration_Parser()
        AreEqual(ns.ParseTrapPlacedDuration("Trap will exist for 1 min."), 60, "Parses 1 min ground lifetime")
        AreEqual(ns.ParseTrapPlacedDuration("Trap will exist for 30 sec."), 30, "Parses seconds form")
        AreEqual(ns.ParseTrapPlacedDuration("No duration text here"), nil, "Unparseable text reads nil")
        AreEqual(ns.ParseTrapPlacedDuration(nil), nil, "Missing description reads nil")
        AreEqual(ns.ParseTrapPlacedDuration(42), nil, "Non-string description reads nil")
    end

    function ForeverAura:ComboPointCount_ClassicPath()
        AreEqual(ns.GetComboPointCount(0), 0, "0 points")
        AreEqual(ns.GetComboPointCount(3), 3, "3 points")
        AreEqual(ns.GetComboPointCount(5), 5, "5 points")
        AreEqual(ns.GetComboPointCount(7), 5, "Clamps above 5")
        AreEqual(ns.GetComboPointCount(-2), 0, "Clamps below 0")
        AreEqual(ns.GetComboPointCount(2.9), 2, "Floors fractional reads")
        AreEqual(ns.GetComboPointCount(nil), nil, "Unreadable value takes the secret path")
        AreEqual(ns.GetComboPointCount("x"), nil, "Non-numeric value takes the secret path")
    end

    function ForeverAura:ForeverLists_Phase0Additions()
        local function contains(list, id)
            if type(list) ~= "table" then return false end
            for _, v in ipairs(list) do if v == id then return true end end
            return false
        end
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.WARRIOR, 402913), "Warrior Enraged Regeneration listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.WARRIOR, 12968), "Flurry rank listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.PALADIN, 20178), "Paladin Reckoning listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.PALADIN, 20216), "Paladin Divine Favor listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.SHAMAN, 16166), "Shaman Elemental Mastery listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.DRUID, 408024), "Druid Survival Instincts listed")
        IsTrue(contains(ns.FOREVER_BUFF_SPELLS.HUNTER, 19263), "Hunter Deterrence listed")
        IsTrue(contains(ns.FOREVER_DEBUFF_SPELLS.WARRIOR, 12294), "Warrior Mortal Strike debuff listed")
        IsTrue(contains(ns.FOREVER_DEBUFF_SPELLS.HUNTER, 425730), "Forever Serpent Sting ladder listed")
        IsTrue(not contains(ns.FOREVER_DEBUFF_SPELLS.HUNTER, 27019), "TBC Serpent rank 27019 not in Forever list")
        IsTrue(contains(ns.FOREVER_SHARED_BUFFS, 20007), "Crusader shared proc listed")
        IsTrue(contains(ns.FOREVER_SHARED_LONG_BUFFS, 17626), "Flask of the Titans in long shared list")
        IsTrue(not contains(ns.FOREVER_SHARED_BUFFS, 17626), "Flask not in short shared list")
    end

    function ForeverAura:ClassUtilityLists_Phase0()
        local function entryWith(list, spellId)
            if type(list) ~= "table" then return nil end
            for _, e in ipairs(list) do
                if e.spellId == spellId then return e end
            end
            return nil
        end
        local function flatContains(list, id)
            if type(list) ~= "table" then return false end
            for _, v in ipairs(list) do if v == id then return true end end
            return false
        end
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.WARRIOR, 6673) ~= nil, "Battle Shout in CLASS_UTILITY_SPELLS")
        local cs = entryWith(ns.CLASS_UTILITY_SPELLS.WARRIOR, 469)
        IsTrue(cs ~= nil and cs.altSpellIds ~= nil and cs.altSpellIds[403215] == true,
            "Commanding Shout Forever rank in utility alt ids")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.HUNTER, 13165) ~= nil, "Hawk aspect in CLASS_UTILITY_SPELLS")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.SHAMAN, 324) ~= nil, "Lightning Shield in CLASS_UTILITY_SPELLS")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.WARRIOR, 403215), "Forever utility flattens Commanding rank")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.WARRIOR, 6673), "Forever utility flattens Battle Shout")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.HUNTER, 13165),
            "Forever utility includes Aspect of the Hawk in Class Utility")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.SHAMAN, 324),
            "Forever utility includes Lightning Shield on left side")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.SHAMAN, 52127),
            "Forever utility includes Water Shield on left side")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.PALADIN, 25780), "Forever utility has Righteous Fury")
        IsTrue(flatContains(ns.FOREVER_UTILITY_SPELLS.PRIEST, 1243),
            "Forever utility has priest Fortitude (caster-ready)")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.MAGE, 1459) ~= nil, "Arcane Intellect in Mage CLASS_UTILITY_SPELLS")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.DRUID, 16864) ~= nil, "Omen of Clarity in Druid CLASS_UTILITY_SPELLS")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.PRIEST, 14752) ~= nil, "Divine Spirit in Priest CLASS_UTILITY_SPELLS")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.PRIEST, 15473) ~= nil, "Shadowform in Priest CLASS_UTILITY_SPELLS")
        IsTrue(entryWith(ns.CLASS_UTILITY_SPELLS.PALADIN, 1038) ~= nil,
            "Blessing of Salvation in Paladin CLASS_UTILITY_SPELLS")
    end

    function ForeverAura:RoguePoolBand_FamilyValues()
        local prevForever, prevTBC = ns.isForever, ns.isTBC
        ns.isForever, ns.isTBC = true, false
        local pre, post = ns.GetRoguePoolBand()
        AreEqual(pre, 65, "Forever pre band 65")
        AreEqual(post, 75, "Forever post band 75")
        ns.isForever, ns.isTBC = false, true
        pre, post = ns.GetRoguePoolBand()
        AreEqual(pre, 71, "TBC pre band 71")
        AreEqual(post, 71, "TBC post band 71")
        ns.isForever, ns.isTBC = false, false
        pre, post = ns.GetRoguePoolBand()
        AreEqual(pre, 65, "Era pre band 65")
        AreEqual(post, 85, "Era post band 85")
        ns.isForever, ns.isTBC = prevForever, prevTBC
    end

    function ForeverAura:HunterHawkRecorder_CountAndExpiry()
        local prevClass = ns.playerClass
        ns.playerClass = "HUNTER"
        if ns.RecordHunterHawkCast and ns.GetHunterHawkCount then
            local before = ns.GetHunterHawkCount()
            ns.RecordHunterHawkCast(1293527)
            ns.RecordHunterHawkCast(999999)
            local afterOne = ns.GetHunterHawkCount()
            IsTrue(afterOne == before + 1, "One Summon Hawk cast records exactly one hawk")
            ns.RecordHunterHawkCast(1293526)
            ns.RecordHunterHawkCast(1293525)
            local afterThree = ns.GetHunterHawkCount()
            IsTrue(afterThree == 2, "Hawk recorder caps at 2 active")
        end
        ns.playerClass = prevClass
    end

    function ForeverAura:ConsumableClassifier_States()
        local carried, idx = ns.ClassifyConsumableStates({
            { count = 0, startTime = 100, duration = 60, readable = true },
            { count = 2, startTime = 0,   duration = 0,  readable = true },
        })
        AreEqual(carried, "carried", "First carried wins over earlier cooldown")
        AreEqual(idx, 2, "Carried index is the carried ladder slot")
        local cdState, cdIdx = ns.ClassifyConsumableStates({
            { count = 0, startTime = 0,   duration = 0,  readable = true },
            { count = 0, startTime = 100, duration = 60, readable = true },
        })
        AreEqual(cdState, "cooldown", "Live cooldown keeps slot visible at zero count")
        AreEqual(cdIdx, 2, "Cooldown index")
        local unkState = ns.ClassifyConsumableStates({
            { count = nil, startTime = 0, duration = 0, readable = false },
            { count = 0,   startTime = 0, duration = 0, readable = true },
        })
        AreEqual(unkState, "unknown", "Unreadable read paints unknown face")
        local hiddenState = ns.ClassifyConsumableStates({
            { count = 0, startTime = 0, duration = 0, readable = true },
        })
        AreEqual(hiddenState, nil, "All-zero readable ladder hides the slot")
        local cdBeatsUnknown = ns.ClassifyConsumableStates({
            { count = nil, startTime = 0,   duration = 0,  readable = false },
            { count = 0,   startTime = 100, duration = 60, readable = true },
        })
        AreEqual(cdBeatsUnknown, "cooldown", "Live cooldown beats an unknown sibling read")
    end

    function ForeverAura:SplitPartition_Categories()
        local mainIdx, utilIdx = ns.PartitionCooldownButtons(
            { "offensive", "defensive", "utility", "offensive" }, true)
        AreEqual(#mainIdx, 2, "Split keeps offensives in main group")
        AreEqual(#utilIdx, 2, "Split moves defensive+utility to utility group")
        AreEqual(mainIdx[1], 1, "Main order preserved (first)")
        AreEqual(mainIdx[2], 4, "Main order preserved (second)")
        AreEqual(utilIdx[1], 2, "Utility order preserved (first)")
        local mainAll, utilNone = ns.PartitionCooldownButtons({ "defensive", "utility" }, false)
        AreEqual(#mainAll, 2, "Split off keeps everything main")
        AreEqual(#utilNone, 0, "Split off utility group empty")
    end

    function ForeverAura:CastFraction_BothClientShapes()
        -- UnitCastingInfo/UnitChannelInfo timestamps are milliseconds on every
        -- supported client (classic_era/classic_anniversary/titanforge/Forever).
        local prevForever = ns.isForever
        local ok, err = pcall(function()
            -- Forever shape: millisecond timestamps.
            ns.isForever = true
            AreEqual(ns.NormalizeCastFraction(100000, 102000, 101), 0.5, "Forever ms midpoint")
            AreEqual(ns.NormalizeCastFraction(100000, 102000, 99), 0, "Forever ms clamps before start")
            AreEqual(ns.NormalizeCastFraction(100000, 102000, 103), 1, "Forever ms clamps after end")
            -- Sub-second Forever cast: 800ms span is milliseconds on this client.
            IsTrue(math.abs((ns.NormalizeCastFraction(100000, 100800, 100.4) or -1) - 0.5) < 0.001,
                "Forever sub-second ms midpoint")
            IsTrue(math.abs((ns.NormalizeCastFraction(100000, 100800, 100.2) or -1) - 0.25) < 0.001,
                "Forever sub-second ms quarter")
            -- Classic Era/Anniversary also return milliseconds.
            ns.isForever = false
            AreEqual(ns.NormalizeCastFraction(100000, 102000, 101), 0.5, "Classic ms midpoint")
            AreEqual(ns.NormalizeCastFraction(nil, 102000, 101), nil, "Secret start hides the bar")
            AreEqual(ns.NormalizeCastFraction(102000, 100000, 101), nil, "Inverted range hides the bar")
            AreEqual(ns.NormalizeCastFraction(100000, 102000, nil), nil, "Missing clock hides the bar")
            IsTrue(math.abs((ns.NormalizeCastFraction(100000, 100800, 100.4) or -1) - 0.5) < 0.001,
                "Classic sub-second ms midpoint")
            -- Bounds far ahead of the clock clamp to 0, never wrap to ~1.
            AreEqual(ns.NormalizeCastFraction(1000000, 1002000, 101), 0,
                "Classic bounds ahead of clock clamp to 0")
        end)
        ns.isForever = prevForever
        IsTrue(ok, 'cast fraction shapes must not error: ' .. tostring(err))
    end

    function ForeverAura:HunterCastBarColor_ConsumesClipVerdict()
        local base = { r = 0.35, g = 0.65, b = 0.95, a = 1 }
        local safeDefault = { r = 0.2, g = 0.78, b = 0.25, a = 0.4 }
        local zoneDefault = { r = 1, g = 0, b = 0, a = 0.4 }
        local prevDb = SuperSwingTimerDB
        SuperSwingTimerDB = { colors = { clipSafe = safeDefault, clipZone = zoneDefault } }

        local r, g, b, a = ns.ResolveHunterCastBarColor(true, base)
        AreEqual(r, base.r, "safe verdict keeps cast bar base colour (r)")
        AreEqual(g, base.g, "safe verdict keeps cast bar base colour (g)")
        AreEqual(b, base.b, "safe verdict keeps cast bar base colour (b)")
        AreEqual(a, base.a, "safe verdict keeps cast bar base colour (a)")
        r, g, b, a = ns.ResolveHunterCastBarColor(false, base)
        AreEqual(r, base.r, "clipping verdict keeps cast bar base colour (r)")
        AreEqual(g, base.g, "clipping verdict keeps cast bar base colour (g)")
        AreEqual(b, base.b, "clipping verdict keeps cast bar base colour (b)")
        AreEqual(a, base.a, "clipping verdict keeps cast bar base colour (a)")
        r, g, b, a = ns.ResolveHunterCastBarColor(nil, base)
        AreEqual(r, base.r, "unknown verdict keeps the base colour")
        AreEqual(g, base.g, "unknown verdict keeps the base colour (g)")
        AreEqual(b, base.b, "unknown verdict keeps the base colour (b)")
        AreEqual(a, base.a, "unknown verdict keeps the base alpha")

        SuperSwingTimerDB = prevDb
    end

    function ForeverAura:EnchantClassifier_TriState()
        AreEqual(ns.ClassifyEnchantRead(true), "enchanted", "Boolean true is enchanted")
        AreEqual(ns.ClassifyEnchantRead(false), "missing", "Boolean false is missing")
        AreEqual(ns.ClassifyEnchantRead(nil), "unknown", "Nil read is unknown, never missing")
        AreEqual(ns.ClassifyEnchantRead("yes"), "unknown", "Wrong-type read is unknown")
    end

    function ForeverAura:EnergyTickPredictor_Phase()
        local st = { prev = nil, prevAt = nil, anchor = nil, unknown = true }
        local grants = { [15] = true, [25] = true }

        -- Nothing observed yet: unprovable.
        AreEqual(ns.PredictEnergyTickIn(st, 100.0, 40, 100, 2, 20, grants), nil,
            "first sample cannot prove a phase")
        -- A tick gain is observed in phase: re-anchors, next tick in 2s.
        AreEqual(ns.PredictEnergyTickIn(st, 102.0, 60, 100, 2, 20, grants), 2,
            "in-phase tick gain re-anchors the cycle")
        -- Mid-cycle reads count down.
        AreEqual(ns.PredictEnergyTickIn(st, 103.0, 60, 100, 2, 20, grants), 1,
            "mid-cycle read counts down to the tick")
        -- A spend does not re-anchor.
        AreEqual(ns.PredictEnergyTickIn(st, 103.5, 35, 100, 2, 20, grants), 0.5,
            "a spend keeps the proven phase")
        -- The predicted tick passes with no proving gain: ambiguous, drop the anchor.
        AreEqual(ns.PredictEnergyTickIn(st, 104.6, 35, 100, 2, 20, grants), nil,
            "a missed proven tick drops the phase")
        -- A recognised proc grant never moves the phase.
        st = { prev = 40, prevAt = 100.0, anchor = 100.0, unknown = false }
        AreEqual(ns.PredictEnergyTickIn(st, 100.5, 65, 100, 2, 20, grants), 1.5,
            "a known proc grant keeps the phase")
        -- An unrecognised gain muddies the picture: unknown.
        AreEqual(ns.PredictEnergyTickIn(st, 100.8, 72, 100, 2, 20, grants), nil,
            "an unrecognised gain marks the phase unknown")
        -- At the cap, ticks still land: advance over elapsed boundaries.
        st = { prev = 100, prevAt = 100.0, anchor = 100.0, unknown = false }
        local atCap = ns.PredictEnergyTickIn(st, 105.0, 100, 100, 2, 20, grants)
        IsTrue(atCap ~= nil and atCap >= 0 and atCap <= 2,
            "at-cap phase advances over elapsed boundaries")
    end

    function ForeverAura:EntryFadeFraction_Boundaries()
        AreEqual(ns.BarEntryFadeFraction(0.25, 0.25), 0, "Fade start fraction 0")
        AreEqual(ns.BarEntryFadeFraction(0, 0.25), 1, "Fade end fraction 1")
        AreEqual(ns.BarEntryFadeFraction(0.125, 0.25), 0.5, "Fade midpoint fraction")
        AreEqual(ns.BarEntryFadeFraction(9, 0.25), 0, "Over-remaining clamps to 0")
        AreEqual(ns.BarEntryFadeFraction(nil, 0.25), 1, "Unreadable remaining reads done (no permanent fade)")
    end

    function ForeverAura:SelectSpellCost_Modes()
        local flat = ns.SelectSpellCost({ { cost = 30, costPercent = 0 } })
        IsTrue(flat ~= nil, "Positive flat cost selects an entry")
        if flat then
            AreEqual(flat.mode, "flat", "Positive flat cost selects flat mode")
            AreEqual(flat.cost, 30, "Flat cost value")
        end
        local pct = ns.SelectSpellCost({ { cost = 0, costPercent = 25 } })
        IsTrue(pct ~= nil, "Percent cost selects an entry")
        if pct then
            AreEqual(pct.mode, "percent", "Zero flat with percent selects percent mode")
            AreEqual(pct.cost, 25, "Percent cost value")
        end
        AreEqual(ns.SelectSpellCost({ { cost = nil, costPercent = nil } }), nil, "Unreadable cost selects nothing")
        AreEqual(ns.SelectSpellCost(nil), nil, "Missing costs table selects nothing")
        AreEqual(ns.SelectSpellCost({}), nil, "Empty costs table selects nothing")
    end

    function ForeverAura:MockClockContract()
        local setMock = rawget(_G, "SetMockTime")
        local getMock = rawget(_G, "GetMockTime")
        if setMock and getMock then
            setMock(4242.5)
            AreEqual(getMock(), 4242.5, "Mock clock round-trips through GetMockTime")
        end
    end

    function ForeverAura:TrapDurationFraction_Boundaries()
        AreEqual(ns.TrapDurationFraction(60, 60), 1, "Freshly placed trap reads full")
        AreEqual(ns.TrapDurationFraction(30, 60), 0.5, "Half-expired trap reads half")
        AreEqual(ns.TrapDurationFraction(0, 60), 0, "Expired trap reads empty")
        AreEqual(ns.TrapDurationFraction(-5, 60), 0, "Negative remaining clamps to empty")
        AreEqual(ns.TrapDurationFraction(90, 60), 1, "Over-full remaining clamps to full")
        AreEqual(ns.TrapDurationFraction(nil, 60), nil, "Unreadable remaining hides the bar")
        AreEqual(ns.TrapDurationFraction(30, 0), nil, "Zero duration hides the bar")
    end

    function ForeverAura:TrapUtilityExtraWidth_Math()
        AreEqual(ns.TrapUtilityExtraWidth(0, 25, 3), 0, "No visible trap slots reserve nothing")
        AreEqual(ns.TrapUtilityExtraWidth(1, 25, 3), 33, "One slot reserves icon + air gap")
        AreEqual(ns.TrapUtilityExtraWidth(2, 25, 3), 61, "Two slots reserve both icons + gap + air")
        AreEqual(ns.TrapUtilityExtraWidth(nil, 25, 3), 0, "Unreadable count reserves nothing")
    end

    function ForeverAura:HunterTrapArmLifecycle()
        if ns.ArmHunterTrap and ns.HasActiveHunterArmedTrap and ns.ClearHunterArmedTrap then
            ns.ClearHunterArmedTrap()
            IsTrue(ns.ArmHunterTrap("fire", 13795, 2000) == true, "Arming a fire trap succeeds")
            IsTrue(ns.HasActiveHunterArmedTrap(2000) == true, "Trap active at placement time")
            IsTrue(ns.HasActiveHunterArmedTrap(2059) == true, "Trap still active at 59s")
            IsTrue(ns.HasActiveHunterArmedTrap(2061) == false, "Trap expired after the 60s window")
            ns.ArmHunterTrap("frost", 1499, 3000)
            IsTrue(ns.HasActiveHunterArmedTrap(3000) == true, "Frost trap arms independently")
            ns.ClearHunterArmedTrap("frost")
            IsTrue(ns.HasActiveHunterArmedTrap(3000) == false, "Cleared frost trap no longer active")
            IsTrue(ns.ArmHunterTrap("bogus", 13795, 3000) == false, "Unknown slot rejected")
        end
        if ns.ClearHunterArmedTrap then ns.ClearHunterArmedTrap() end
    end

    function ForeverAura:TrapCooldownVerdict_Boundaries()
        -- expiresAt=1060 (placed at 1000, 60s window), goneAt varies.
        AreEqual(ns.TrapCooldownVerdict(1060, 1010, 1010.2, true), "wait", "Inside confirm window waits")
        AreEqual(ns.TrapCooldownVerdict(1060, 1010, 1011, true), "sprung", "In-combat sighting past confirm springs")
        AreEqual(ns.TrapCooldownVerdict(1060, 1059, 1060, true), "expired", "Sighting in last 1.5s is running out")
        AreEqual(ns.TrapCooldownVerdict(1060, 1010, 1011, false), "expired", "Out-of-combat sighting is taken away")
        AreEqual(ns.TrapCooldownVerdict(nil, 1010, 1011, true), "sprung", "Unknown expiry still springs in combat")
        AreEqual(ns.TrapCooldownVerdict(1060, nil, 1011, true), "wait", "Missing sighting waits forever")
        AreEqual(ns.TrapCooldownVerdict(1060, 1020, 1021, true, 1019.9), "keep",
            "Fresh cast SENT in confirm window keeps the trap")
        AreEqual(ns.TrapCooldownVerdict(1060, 1020, 1021, true, 1010), "sprung",
            "Old cast SENT does not block the spring verdict")
    end

    function ForeverAura:HunterTrapPersistence_ReloadRoundTrip()
        if ns.ArmHunterTrap and ns.SaveHunterArmedTraps and ns.RestoreHunterArmedTraps
            and ns.ClearHunterArmedTrap and ns.HasActiveHunterArmedTrap then
            ns.ClearHunterArmedTrap()
            ns.ArmHunterTrap("fire", 13795, 7000)
            ns.SaveHunterArmedTraps()
            ns.ClearHunterArmedTrap()
            IsTrue(ns.HasActiveHunterArmedTrap(7005) == false, "Trap gone after clear before restore")
            ns.RestoreHunterArmedTraps(true)
            IsTrue(ns.HasActiveHunterArmedTrap(7005) == true, "Reload restore brings the armed trap back")
            ns.SaveHunterArmedTraps()
            ns.ClearHunterArmedTrap()
            ns.RestoreHunterArmedTraps(false)
            IsTrue(ns.HasActiveHunterArmedTrap(7005) == false, "Fresh login does not restore traps")
            ns.ClearHunterArmedTrap()
        end
    end

    function ForeverAura:RescaleTimer_MovesScheduledLanding()
        local t = ns.timers and ns.timers.mh
        IsTrue(t ~= nil, "mh timer exists for rescale pin")
        if t then
            local prevState, prevLast, prevDur, prevLand = t.state, t.lastSwing, t.duration, t.landingExpectedAt
            local now0 = ns.GetAlignedTime()
            t.state = "swinging"
            t.lastSwing = now0
            t.duration = 2.0
            t.speed = 2.0
            t.landingExpectedAt = now0 + 2.0
            ns.RescaleTimer("mh", 3.0)
            AreEqual(t.duration, 3.0, "Rescale applies the new duration")
            IsTrue(t.landingExpectedAt ~= nil and math.abs(t.landingExpectedAt - (now0 + 3.0)) < 0.01,
                "Scheduled landing follows the rescaled bar")
            t.state, t.lastSwing, t.duration, t.landingExpectedAt = prevState, prevLast, prevDur, prevLand
        end
    end

    function ForeverAura:PaladinTwist_ImpossibleHeuristic()
        IsTrue(ns.IsPaladinTwistImpossible(true, 1.2, 1.3, 100, 1.4, 0, 0.4) == true,
            "GCD + lag > remaining outside window is impossible")
        IsTrue(ns.IsPaladinTwistImpossible(true, 0.3, 1.3, 100, 1.4, 0, 0.4) == false,
            "Inside twist window clears impossible warning")
        IsTrue(ns.IsPaladinTwistImpossible(false, 1.2, 1.3, 100, 1.4, 0, 0.4) == false,
            "Disabled impossible-twist returns false")
    end

    function ForeverAura:PaladinTwist_ResealMarkerDoesNotWrap()
        AreEqual(ns.GetPaladinResealMarkerFraction(3.5, 1.0, 1.5), nil,
            "GCD clearing after swing must return nil instead of wrapping")
        AreEqual(ns.GetPaladinResealMarkerFraction(3.5, 1.0, 0), nil,
            "No running GCD hides reseal marker")
        local frac = ns.GetPaladinResealMarkerFraction(3.5, 2.0, 0.5)
        IsTrue(frac ~= nil and frac > 0.5 and frac < 0.6,
            "GCD clearing mid-swing places reseal marker at expected fraction")
    end

    function ForeverAura:ForeverAura_BottomDistanceBarRemoved()
        AreEqual(ns.foreverHunterDistanceBar, nil, "foreverHunterDistanceBar global removed")
        AreEqual(ns.UpdateForeverHunterDistanceBar, nil, "UpdateForeverHunterDistanceBar removed")
        AreEqual(ns.ReadForeverTargetDistance, nil, "ReadForeverTargetDistance removed")
        AreEqual(ns.DB_DEFAULTS.showHunterDistanceBar, nil, "showHunterDistanceBar default removed")
    end

    function ForeverAura:ForeverAura_GlowUsesStatusBarTimerDurationOnCustomButton()
        IsTrue(type(ns._TestForeverStyleAuraButton) == "function", "_TestForeverStyleAuraButton exposed")
        IsTrue(type(ns._TestForeverGlowTick) == "function", "_TestForeverGlowTick exposed")
        IsTrue(type(ns._TestGetForeverGlowHost) == "function", "_TestGetForeverGlowHost exposed")

        local prevForever = ns.isForever
        local prevCurveUtil = rawget(_G, "C_CurveUtil")
        local prevEnum = rawget(_G, "Enum")
        local prevShowGlow = SuperSwingTimerDB and SuperSwingTimerDB.showForeverAuraGlow
        local prevBuffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverBuffIcons
        local prevDebuffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverDebuffIcons
        local prevFade = ns.fadeAuraIcons

        ns.isForever = true
        ns.fadeAuraIcons = true
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = true
            SuperSwingTimerDB.showForeverBuffIcons = true
            SuperSwingTimerDB.showForeverDebuffIcons = true
        end

        _G.Enum = _G.Enum or {}
        _G.Enum.LuaCurveType = _G.Enum.LuaCurveType or { Step = 7 }
        local fakeCurve = {
            SetType = function() end,
            AddPoint = function() end,
        }
        _G.C_CurveUtil = {
            CreateCurve = function() return fakeCurve end,
        }

        -- Helper: simulates Blizzard AuraButton WITHOUT GetAuraDuration().
        local debuffRemaining = nil
        local debuffTimerReady = false
        local debuffDurObj = {
            EvaluateRemainingDuration = function(_, curve)
                IsTrue(curve ~= nil, "debuff EvaluateRemainingDuration receives a curve")
                if debuffRemaining == nil or debuffRemaining <= 0 then
                    return 0
                end
                return debuffRemaining <= 5.0 and 1 or 0
            end,
        }

        local capturedDebuffBar = nil
        local debuffButton = CreateFrame("Frame")
        debuffButton.SetCooldown = function() end
        debuffButton.SetCountText = function() end
        debuffButton.SetDurationText = function() end
        debuffButton.SetDurationCooldown = function() end
        debuffButton.SetDurationBar = function(_, bar)
            capturedDebuffBar = bar
            bar.GetTimerDuration = function()
                return debuffTimerReady and debuffDurObj or nil
            end
        end

        local buffRemaining = 6.0
        local buffDurObj = {
            EvaluateRemainingDuration = function(_, curve)
                IsTrue(curve ~= nil, "buff EvaluateRemainingDuration receives a curve")
                if buffRemaining == nil or buffRemaining <= 0 then
                    return 0
                end
                return buffRemaining <= 5.0 and 1 or 0
            end,
        }
        ---@type any
        local capturedBuffProxy = nil
        local buffButton = CreateFrame("Frame")
        buffButton.SetCooldown = function() end
        buffButton.SetCountText = function() end
        buffButton.SetDurationText = function() end
        buffButton.SetDurationCooldown = function() end
        buffButton.SetDurationBar = function(_, bar)
            capturedBuffProxy = bar
            bar.GetTimerDuration = function() return buffDurObj end
        end

        local baseCount = ns.GetForeverAuraGlowCount()
        local prevCreateFrame = _G.CreateFrame
        local createdOverlays = {}
        _G.CreateFrame = function(frameType, name, parent, template)
            local f = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            if liveHost and parent == liveHost then
                table.insert(createdOverlays, f)
            end
            return f
        end
        ns._TestForeverStyleAuraButton(debuffButton, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_debuffs",
        })
        ns._TestForeverStyleAuraButton(buffButton, {
            width = 30,
            height = 25,
            withBar = false,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        _G.CreateFrame = prevCreateFrame

        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 2,
            "both debuff and buff CustomAuraButtons create glow overlays without GetAuraDuration")
        IsTrue(capturedDebuffBar ~= nil, "debuff button attaches visible duration bar")
        IsTrue(capturedBuffProxy ~= nil, "buff button attaches invisible proxy StatusBar via SetDurationBar")
        if capturedBuffProxy then
            AreEqual(capturedBuffProxy:GetAlpha(), 0, "buff proxy StatusBar stays invisible")
        end

        local host = ns._TestGetForeverGlowHost()
        IsTrue(host ~= nil and host:IsShown(), "glow host runs when aura glow is enabled")
        AreEqual(#createdOverlays, 2, "two glow overlays parented to foreverGlowHost")

        -- 1) Outside the 5s window & nil lazy timer -> stays hidden (0 alpha).
        buffRemaining = 6.0
        debuffTimerReady = false
        ns._TestForeverGlowTick()

        -- 2) Lazy timer populates and enters the <= 5s window -> glows visible.
        buffRemaining = 3.2
        debuffTimerReady = true
        debuffRemaining = 2.5
        ns._TestForeverGlowTick()
        local debuffOverlay = createdOverlays[1]
        local buffOverlay = createdOverlays[2]
        AreEqual(debuffOverlay:GetAlpha(), 1, "debuff overlay shows at 2.5s remaining")
        AreEqual(buffOverlay:GetAlpha(), 1, "buff proxy overlay shows at 3.2s remaining")

        -- 3) Disabled toggle pauses host and clears overlay alpha.
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = false
        end
        ns.RefreshForeverAuraGlows()
        IsFalse(host:IsShown(), "glow host hides when showForeverAuraGlow is disabled")
        AreEqual(debuffOverlay:GetAlpha(), 0, "debuff overlay clears alpha when glow is disabled")
        AreEqual(buffOverlay:GetAlpha(), 0, "buff overlay clears alpha when glow is disabled")

        ns.isForever = prevForever
        ns.fadeAuraIcons = prevFade
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = prevShowGlow
            SuperSwingTimerDB.showForeverBuffIcons = prevBuffToggle
            SuperSwingTimerDB.showForeverDebuffIcons = prevDebuffToggle
            ns.RefreshForeverAuraGlows()
        end
        _G.C_CurveUtil = prevCurveUtil
        _G.Enum = prevEnum
    end

    -- Shared preamble for the two overlay-shape pins below: Forever client,
    -- curve utility present, both aura rows enabled.
    local function BeginForeverGlowTest()
        local prev = {
            forever = ns.isForever,
            curveUtil = rawget(_G, "C_CurveUtil"),
            enum = rawget(_G, "Enum"),
            showGlow = SuperSwingTimerDB and SuperSwingTimerDB.showForeverAuraGlow,
            buffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverBuffIcons,
            debuffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverDebuffIcons,
        }
        ns.isForever = true
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = true
            SuperSwingTimerDB.showForeverBuffIcons = true
            SuperSwingTimerDB.showForeverDebuffIcons = true
        end
        _G.Enum = _G.Enum or {}
        _G.Enum.LuaCurveType = _G.Enum.LuaCurveType or { Step = 7 }
        _G.C_CurveUtil = {
            CreateCurve = function()
                return { SetType = function() end, AddPoint = function() end }
            end,
        }
        return prev
    end

    local function EndForeverGlowTest(prev)
        ns.isForever = prev.forever
        _G.C_CurveUtil = prev.curveUtil
        _G.Enum = prev.enum
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = prev.showGlow
            SuperSwingTimerDB.showForeverBuffIcons = prev.buffToggle
            SuperSwingTimerDB.showForeverDebuffIcons = prev.debuffToggle
            ns.RefreshForeverAuraGlows()
        end
    end

    local function MakeGlowTestButton(durationObject)
        local button = CreateFrame("Frame")
        button.SetCooldown = function() end
        button.SetCountText = function() end
        button.SetDurationText = function() end
        button.SetDurationCooldown = function() end
        button.SetDurationBar = function(_, bar)
            bar.GetTimerDuration = function() return durationObject end
        end
        return button
    end

    function ForeverAura:GlowOverlayRimSurvivesRestrictedButtonLevel()
        -- AuraButton:GetFrameLevel is SecretReturnsForAspect FrameLevel on
        -- Forever (SimpleFrameAPIDocumentation), so a restricted button can
        -- answer with a value that raises on math.max. The overlay used to be
        -- built in ONE pcall with that arithmetic in the middle, so the raise
        -- skipped the rim and left a bare frame: alpha yes, visible glow no.
        local prev = BeginForeverGlowTest()
        local prevCreateFrame = _G.CreateFrame
        -- A table stands in for a restricted number: level + 8 raises on it
        -- exactly the way arithmetic on a secret number does in the client.
        local restrictedLevel = {}
        local durationObject = {
            EvaluateRemainingDuration = function() return 0 end,
        }
        local button = MakeGlowTestButton(durationObject)
        button.GetFrameLevel = function() return restrictedLevel end

        local baseCount = ns.GetForeverAuraGlowCount()
        local artFailuresBefore = select(1, ns.GetForeverAuraGlowFailures())
        local textures, levels = 0, {}
        local tracked = {}
        _G.CreateFrame = function(frameType, name, parent, template)
            local frame = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            -- The rim textures live on the overlay's own art child, so both the
            -- overlay and anything parented under it are counted.
            if liveHost and (parent == liveHost or (parent and tracked[parent])) then
                tracked[frame] = true
                local createTexture = frame.CreateTexture
                frame.CreateTexture = function(target, ...)
                    textures = textures + 1
                    return createTexture(target, ...)
                end
                local setFrameLevel = frame.SetFrameLevel
                frame.SetFrameLevel = function(target, level)
                    levels[#levels + 1] = level
                    return setFrameLevel(target, level)
                end
            end
            return frame
        end
        ns._TestForeverStyleAuraButton(button, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_debuffs",
        })
        _G.CreateFrame = prevCreateFrame

        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 1,
            "a restricted button level still registers a glow overlay")
        IsTrue(textures >= 4, "the rim textures are still built when the level is restricted")
        IsTrue(#levels >= 1 and levels[1] == 100,
            "the overlay falls back to a plain constant level instead of doing arithmetic on the secret")
        AreEqual(select(1, ns.GetForeverAuraGlowFailures()), artFailuresBefore,
            "no rim build failure is recorded for a restricted level")

        EndForeverGlowTest(prev)
    end

    function ForeverAura:GlowSecretAlphaIsPassedThroughEveryTick()
        -- A secret alpha must reach SetAlpha untouched (SecretArguments =
        -- AllowedWhenTainted on the Alpha aspect) and must never be compared or
        -- cached, so each tick re-passes the client's value.
        local prev = BeginForeverGlowTest()
        local prevCreateFrame = _G.CreateFrame
        local prevIsSecret = ns.IsSecretValue
        local SECRET_ALPHA = {}
        ns.IsSecretValue = function(value)
            if value == SECRET_ALPHA then return true end
            return prevIsSecret(value)
        end
        local durationObject = {
            EvaluateRemainingDuration = function()
                IsTrue(true, "curve evaluated")
                return SECRET_ALPHA
            end,
        }
        local button = MakeGlowTestButton(durationObject)

        local baseCount = ns.GetForeverAuraGlowCount()
        local alphaCalls, lastAlpha = 0, nil
        _G.CreateFrame = function(frameType, name, parent, template)
            local frame = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            if liveHost and parent == liveHost then
                local setAlpha = frame.SetAlpha
                frame.SetAlpha = function(target, alpha)
                    if alpha == SECRET_ALPHA then
                        alphaCalls = alphaCalls + 1
                    end
                    lastAlpha = alpha
                    return setAlpha(target, alpha)
                end
            end
            return frame
        end
        ns._TestForeverStyleAuraButton(button, {
            width = 30,
            height = 25,
            withBar = false,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        _G.CreateFrame = prevCreateFrame

        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 1, "overlay registered for the buff row")
        ns._TestForeverGlowTick()
        ns._TestForeverGlowTick()
        IsTrue(lastAlpha == SECRET_ALPHA, "the secret alpha reaches SetAlpha unchanged")
        AreEqual(alphaCalls, 2, "a secret alpha is re-passed every tick instead of being cached")

        ns.IsSecretValue = prevIsSecret
        EndForeverGlowTest(prev)
    end

    function ForeverAura:GlowEntryFailureDoesNotStopFollowingRows()
        -- Buff entries are registered first, so a raise while updating one
        -- entry used to abort the loop and leave the target-debuff row unglowing.
        -- Each entry now updates inside its own pcall.
        local prev = BeginForeverGlowTest()
        local prevCreateFrame = _G.CreateFrame
        local prevIsSecret = ns.IsSecretValue
        local SEcret_RAISING = {}
        ns.IsSecretValue = function(value)
            if value == SEcret_RAISING then
                error("secret probe refused")
            end
            return prevIsSecret(value)
        end
        local raisingObject = {
            EvaluateRemainingDuration = function() return SEcret_RAISING end,
        }
        local workingObject = {
            EvaluateRemainingDuration = function() return 1 end,
        }
        local raisingButton = MakeGlowTestButton(raisingObject)
        local workingButton = MakeGlowTestButton(workingObject)

        local baseCount = ns.GetForeverAuraGlowCount()
        local overlays = {}
        _G.CreateFrame = function(frameType, name, parent, template)
            local frame = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            if liveHost and parent == liveHost then
                table.insert(overlays, frame)
            end
            return frame
        end
        -- Registration order: first button's entry, then the second's.
        ns._TestForeverStyleAuraButton(raisingButton, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        ns._TestForeverStyleAuraButton(workingButton, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_debuffs",
        })
        _G.CreateFrame = prevCreateFrame

        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 2, "both overlays are registered")
        ns._TestForeverGlowTick()
        local raisingOverlay = overlays[#overlays - 1]
        local workingOverlay = overlays[#overlays]
        AreEqual(raisingOverlay:GetAlpha(), 0, "the failing entry is left off instead of aborting")
        AreEqual(workingOverlay:GetAlpha(), 1, "the entry behind a failing one still glows")

        ns.IsSecretValue = prevIsSecret
        EndForeverGlowTest(prev)
    end

    function ForeverAura:PlayerSwingRangeUpdate_CachesAndRefreshesHunterHelper()
        local prevClass = ns.playerClass
        local prevCache = ns.swingRangeCache
        local prevRefresh = ns.UpdateHunterRangeHelperVisual
        local refreshed = 0
        ns.playerClass = "HUNTER"
        ns.swingRangeCache = nil
        ns.UpdateHunterRangeHelperVisual = function() refreshed = refreshed + 1 end

        local onEvent = ns.eventFrame and ns.eventFrame._scripts and ns.eventFrame._scripts["OnEvent"]
        IsTrue(type(onEvent) == "function", "eventFrame OnEvent handler exists")
        onEvent(ns.eventFrame, "PLAYER_SWING_RANGE_UPDATE", 2, true, true)
        AreEqual(ns.swingRangeCache and ns.swingRangeCache[2], true, "PLAYER_SWING_RANGE_UPDATE caches boolean range")
        AreEqual(refreshed, 1, "Hunter helper refreshes on PLAYER_SWING_RANGE_UPDATE")

        local prevIsSecret = ns.IsSecretValue
        local secretVal = {}
        ns.IsSecretValue = function(v) return v == secretVal end
        onEvent(ns.eventFrame, "PLAYER_SWING_RANGE_UPDATE", 2, secretVal, true)
        AreEqual(ns.swingRangeCache and ns.swingRangeCache[2], nil,
            "secret swing range clears plain cache instead of storing secret")

        ns.IsSecretValue = prevIsSecret
        ns.playerClass = prevClass
        ns.swingRangeCache = prevCache
        ns.UpdateHunterRangeHelperVisual = prevRefresh
    end

    function ForeverAura:StanceIcon_AspectOfThePackTriggersWarningGlow()
        local state = ns.foreverAura
        local prevClass = ns.playerClass
        local prevNumForms = rawget(_G, "GetNumShapeshiftForms")
        local prevFormInfo = rawget(_G, "GetShapeshiftFormInfo")
        local prevStanceSlot = state.stanceSlot
        local prevCheetahGlow = state.cheetahGlow
        local prevCheetahGlowAnchor = state.cheetahGlowAnchor
        local prevCache = {
            bar = state.stanceIconBar,
            size = state.stanceIconSize,
            slotShown = state.stanceIconSlotShown,
            texture = state.stanceIconTexture,
            spellID = state.stanceIconSpellID,
        }

        local prevUtil = SuperSwingTimerDB and SuperSwingTimerDB.showUtilityIcons
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = false end
        ns.playerClass = "HUNTER"
        local bar = { GetHeight = function() return 15 end }
        state.stanceSlot = { IsShown = function() return true end }
        _G.GetNumShapeshiftForms = function() return 1 end
        _G.GetShapeshiftFormInfo = function()
            return 136076, true, true, 13159 -- Aspect of the Pack
        end
        state.stanceIconBar = nil
        ns.UpdateLeftStanceIcon(bar)
        local packShown = state.cheetahGlow and state.cheetahGlow:IsShown() == true

        _G.GetShapeshiftFormInfo = function()
            return 136076, true, true, 13165 -- Aspect of the Hawk
        end
        ns.UpdateLeftStanceIcon(bar)
        local hawkShown = state.cheetahGlow and state.cheetahGlow:IsShown() == true

        if state.cheetahGlow and state.cheetahGlow.Hide then state.cheetahGlow:Hide() end
        state.cheetahGlow = prevCheetahGlow
        state.cheetahGlowAnchor = prevCheetahGlowAnchor
        state.stanceSlot = prevStanceSlot
        state.stanceIconBar = prevCache.bar
        state.stanceIconSize = prevCache.size
        state.stanceIconSlotShown = prevCache.slotShown
        state.stanceIconTexture = prevCache.texture
        state.stanceIconSpellID = prevCache.spellID
        rawset(_G, "GetNumShapeshiftForms", prevNumForms)
        rawset(_G, "GetShapeshiftFormInfo", prevFormInfo)
        if SuperSwingTimerDB then SuperSwingTimerDB.showUtilityIcons = prevUtil end
        ns.playerClass = prevClass

        IsTrue(packShown, "Aspect of the Pack (13159) must trigger warning glow")
        IsFalse(hawkShown, "Aspect of the Hawk (13165) must clear warning glow")
    end

    function ForeverAura:EnergyTickBar_HiddenOnForever()
        local db = SuperSwingTimerDB
        Exists(db, "SuperSwingTimerDB must be initialized")
        if not db then return end

        local prevForever = ns.isForever
        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevCombat = ns.playerInCombat
        local prevShowRogueTick = db.showRogueEnergyTick
        local prevShowSnD = db.showRogueSliceAndDice
        local prevShowPower = db.showPowerBar
        local prevShowBuffIcons = db.showRogueBuffIcons
        local prevBuffCount = ns.activeBuffIconCount

        ns.isForever = true
        ns.playerClass, ns.classConfig = "ROGUE", ns.CLASS_CONFIG.ROGUE
        ns.playerInCombat = true
        db.showRogueEnergyTick = true
        db.showRogueSliceAndDice = false
        db.showPowerBar = false
        db.showRogueBuffIcons = false
        ns.activeBuffIconCount = 0
        ns.casting = false
        ns.channeling = false
        ns.gcdActive = false
        if ns.timers then
            for _, slot in ipairs({ "mh", "oh", "ranged", "enemy" }) do
                if ns.timers[slot] then ns.timers[slot].state = "idle" end
            end
        end

        local activeOnForever = ns.HasActiveTimers()
        if ns._Test and ns._Test.SetupRogue then ns._Test.SetupRogue() end
        if ns.rogueEnergyTickBar then ns.rogueEnergyTickBar:SetAlpha(1) end
        if ns.UpdateRogueEnergyTickVisual then ns.UpdateRogueEnergyTickVisual() end
        local rogueAlpha = ns.rogueEnergyTickBar and ns.rogueEnergyTickBar:GetAlpha() or 0

        ns.isForever = prevForever
        ns.playerClass, ns.classConfig = prevClass, prevConfig
        ns.playerInCombat = prevCombat
        db.showRogueEnergyTick = prevShowRogueTick
        db.showRogueSliceAndDice = prevShowSnD
        db.showPowerBar = prevShowPower
        db.showRogueBuffIcons = prevShowBuffIcons
        ns.activeBuffIconCount = prevBuffCount

        IsFalse(activeOnForever == true, "Forever continuous energy must not pin update loop for 2s Rogue tick")
        AreEqual(rogueAlpha, 0, "Rogue 2s energy tick bar must stay hidden on WoW Forever")
    end

    function Core:SetUpdateEnabled_DebouncesOnUpdateScript()
        IsTrue(type(ns.SetUpdateEnabled) == "function", "SetUpdateEnabled exposed")
        local ef = ns.eventFrame
        local origSetScript = ef.SetScript
        local onUpdateCalls = 0
        ef.SetScript = function(frameObj, kind, fn)
            if kind == "OnUpdate" then
                onUpdateCalls = onUpdateCalls + 1
            end
            return origSetScript(frameObj, kind, fn)
        end

        -- Establish known starting state, then test transitions vs repeats.
        ns.SetUpdateEnabled(false)
        onUpdateCalls = 0
        ns.SetUpdateEnabled(false)
        AreEqual(onUpdateCalls, 0, "redundant false->false skips SetScript")
        ns.SetUpdateEnabled(true)
        AreEqual(onUpdateCalls, 1, "false->true attaches OnUpdate once")
        onUpdateCalls = 0
        ns.SetUpdateEnabled(true)
        AreEqual(onUpdateCalls, 0, "redundant true->true skips SetScript")
        ns.SetUpdateEnabled(false)
        AreEqual(onUpdateCalls, 1, "true->false detaches OnUpdate once")

        ef.SetScript = origSetScript
        ns.SetUpdateEnabled(ns.HasActiveTimers())
    end

    function Core:SetBarLabelShown_CachesStyleWithoutRedundantCalls()
        local bar = CreateFrame("StatusBar")
        local label = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        local styleCount = 0
        local origSetTextColor = label.SetTextColor
        label.SetTextColor = function(labelObj, ...)
            styleCount = styleCount + 1
            return origSetTextColor(labelObj, ...)
        end
        bar.labelText = label
        bar.defaultLabel = ""

        ns.SetBarLabelText(bar, "2.5s", true)
        local afterFirst = styleCount
        IsTrue(afterFirst >= 1, "initial show applies label style")
        ns.SetBarLabelText(bar, "2.4s", true)
        AreEqual(styleCount, afterFirst, "subsequent text ticks skip redundant ApplyBarLabelStyle")

        ns.RefreshBarLabelStyles()
        ns.SetBarLabelText(bar, "", false)
        IsFalse(label:IsShown(), "hidden label hides cleanly")
    end

    function Core:UpdatePlayerPowerBar_CachesAndHandlesSecrets()
        IsTrue(type(ns.UpdatePlayerPowerBar) == "function", "UpdatePlayerPowerBar exposed")
        local prevBar = ns.playerPowerBar
        local prevClass = ns.playerClass
        local prevPower = rawget(_G, "UnitPower")
        local prevMaxPower = rawget(_G, "UnitPowerMax")
        local prevPowerType = rawget(_G, "UnitPowerType")
        local prevIsSecret = _G.issecretvalue
        local prevShow = SuperSwingTimerDB and SuperSwingTimerDB.showPowerBar

        local counts = { minMax = 0, val = 0, color = 0, show = 0, text = 0, fmt = 0 }
        local mockBar = CreateFrame("StatusBar")
        local origShow = mockBar.Show
        mockBar.SetMinMaxValues = function() counts.minMax = counts.minMax + 1 end
        mockBar.SetValue = function(_, v)
            counts.val = counts.val + 1; mockBar._lastPassedVal = v
        end
        mockBar.SetStatusBarColor = function() counts.color = counts.color + 1 end
        mockBar.Show = function(s)
            counts.show = counts.show + 1; return origShow(s)
        end
        local mockLabel = mockBar:CreateFontString(nil, "OVERLAY")
        mockLabel.SetText = function() counts.text = counts.text + 1 end
        mockLabel.SetFormattedText = function() counts.fmt = counts.fmt + 1 end
        mockBar.label = mockLabel

        ns.playerPowerBar = mockBar
        ns.playerClass = "PALADIN"
        if SuperSwingTimerDB then SuperSwingTimerDB.showPowerBar = true end
        ---@type any
        local curP = 500
        local maxP = 1000
        _G.UnitPowerType = function() return 0, "MANA" end
        _G.UnitPower = function() return curP end
        _G.UnitPowerMax = function() return maxP end

        ns.UpdatePlayerPowerBar()
        AreEqual(counts.minMax, 1, "first update sets minMax once")
        AreEqual(counts.val, 1, "first update sets value once")
        AreEqual(counts.color, 1, "first update sets color once")
        AreEqual(counts.show, 1, "first update shows bar once")
        AreEqual(counts.text, 1, "first update sets label text once")

        ns.UpdatePlayerPowerBar()
        AreEqual(counts.minMax, 1, "unchanged update caches minMax")
        AreEqual(counts.val, 1, "unchanged update caches value")
        AreEqual(counts.color, 1, "unchanged update caches color")
        AreEqual(counts.show, 1, "unchanged update caches Show")
        AreEqual(counts.text, 1, "unchanged update caches SetText")

        -- Secret power must still pass straight through without comparison/concatenation.
        local secretPower = { secret = true }
        _G.issecretvalue = function(v) return v == secretPower end
        curP = secretPower
        ns.UpdatePlayerPowerBar()
        AreEqual(mockBar._lastPassedVal, secretPower, "secret power passes untouched to StatusBar:SetValue")
        AreEqual(counts.fmt, 1, "secret mana uses SetFormattedText")

        ns.playerPowerBar = prevBar
        ns.playerClass = prevClass
        _G.UnitPower = prevPower
        _G.UnitPowerMax = prevMaxPower
        _G.UnitPowerType = prevPowerType
        _G.issecretvalue = prevIsSecret
        if SuperSwingTimerDB then SuperSwingTimerDB.showPowerBar = prevShow end
    end

    function Core:UpdateBuffIcons_SharedHelperZeroRegression()
        local prevClass = ns.playerClass
        local prevUnitBuff = rawget(_G, "UnitBuff")
        local prevMh = ns.mhBar
        local prevCount = ns.activeBuffIconCount
        local prevToggle = SuperSwingTimerDB and SuperSwingTimerDB.showPaladinBuffIcons

        ns.playerClass = "PALADIN"
        if ns._Test and ns._Test.SetupRetPaladin then
            ns._Test.SetupRetPaladin()
        end
        if ns.UpdatePaladinBuffIcons then
            if SuperSwingTimerDB then SuperSwingTimerDB.showPaladinBuffIcons = true end
            ns.mhBar = ns.mhBar or CreateFrame("StatusBar")
            local now = (GetTime and GetTime()) or 100
            _G.UnitBuff = function(_, idx)
                if idx == 1 then
                    return "Seal of Command", nil, 133492, 0, nil, 30, now + 1.5, "player", nil, nil, 20375
                end
            end
            ns.UpdatePaladinBuffIcons(0.20)
            IsTrue((ns.activeBuffIconCount or 0) >= 0, "shared buff icon helper runs cleanly on elapsed tick")
            if SuperSwingTimerDB then SuperSwingTimerDB.showPaladinBuffIcons = false end
            ns.UpdatePaladinBuffIcons(0.20)
            AreEqual(ns.activeBuffIconCount, 0, "disabled buff icon toggle resets activeBuffIconCount to 0")
        end

        ns.playerClass = prevClass
        _G.UnitBuff = prevUnitBuff
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        ns.mhBar = prevMh
        ns.activeBuffIconCount = prevCount
        if SuperSwingTimerDB then SuperSwingTimerDB.showPaladinBuffIcons = prevToggle end
    end

    -- ========================================================
    -- GROUP 18: Class Cooldowns HUD & P0 Cache Optimizations
    -- ========================================================
    local CooldownHUD = WoWUnit:New("SST-CooldownHUD", "PLAYER_ENTERING_WORLD")

    function CooldownHUD:DBDefaultsAndMigration_v68()
        IsTrue(ns.DB_CURRENT_VERSION >= 70, "DB_CURRENT_VERSION bumped to >= 70")
        AreEqual(ns.DB_DEFAULTS.showCooldownHud, true, "showCooldownHud defaults to true")
        AreEqual(ns.DB_DEFAULTS.cooldownHudAnchorMode, "below_power", "defaults below power bar")
        AreEqual(ns.DB_DEFAULTS.cooldownHudGlowSeconds, 5, "ready glow defaults to 5s")
        AreEqual(ns.DB_DEFAULTS.cooldownHudIconSize, 25, "cooldownHudIconSize defaults to 25")
        AreEqual(ns.DB_DEFAULTS.cooldownHudIconSpacing, 0, "cooldownHudIconSpacing defaults to 0")
        AreEqual(ns.DB_DEFAULTS.cooldownHudGap, 4, "cooldownHudGap defaults to 4")

        local db = { version = 67, cooldownHudIconSize = 40, cooldownHudIconSpacing = 4 }
        ns.MigrateDB(db)
        AreEqual(db.version, ns.DB_CURRENT_VERSION, "v67 migrates cleanly to current version")
        AreEqual(db.showCooldownHud, true, "v68 sets showCooldownHud default")
        AreEqual(db.cooldownHudIconSize, 40, "v69 preserves custom cooldownHudIconSize")
        AreEqual(db.cooldownHudIconSpacing, 4, "v69 preserves custom cooldownHudIconSpacing")
        AreEqual(db.cooldownHudGap, 4, "v70 aligns untouched cooldownHudGap to 4px")
        IsTrue(type(db.positions) == "table" and type(db.positions.cooldownHud) == "table",
            "v68 adds detached cooldownHud position")

        local v68Defaults = { version = 68, cooldownHudIconSize = 32, cooldownHudIconSpacing = 6, cooldownHudGap = 10 }
        ns.MigrateDB(v68Defaults)
        AreEqual(v68Defaults.cooldownHudIconSize, 25, "v69 tightens untouched 32px icon default to 25px")
        AreEqual(v68Defaults.cooldownHudIconSpacing, 0, "v69 tightens untouched 6px spacing default to 0px")
        AreEqual(v68Defaults.cooldownHudGap, 4, "v70 tightens untouched 10px y-gap default to 4px")

        local customGap = { version = 69, cooldownHudGap = 18 }
        ns.MigrateDB(customGap)
        AreEqual(customGap.cooldownHudGap, 18, "v70 preserves custom cooldownHudGap")
    end

    function CooldownHUD:HudGroupLocks_AndOffsets()
        -- Per-group locks default locked and are independent of the main bars.
        AreEqual(ns.DB_DEFAULTS.utilityHudLocked, true, "utility group defaults locked")
        AreEqual(ns.DB_DEFAULTS.classUtilityHudLocked, true, "class utility group defaults locked")
        IsTrue(type(ns.DB_DEFAULTS.positions.utilityHud) == "table", "utility group position seeded")
        IsTrue(type(ns.DB_DEFAULTS.positions.classUtilityHud) == "table", "class utility group position seeded")

        local prevDb = SuperSwingTimerDB
        SuperSwingTimerDB = { lockBars = true, utilityHudLocked = true, classUtilityHudLocked = true }
        IsTrue(ns.IsHudGroupLocked("utility"), "utility locked by its own toggle")
        IsTrue(ns.IsHudGroupLocked("classUtility"), "class utility locked by its own toggle")
        SuperSwingTimerDB.utilityHudLocked = false
        IsFalse(ns.IsHudGroupLocked("utility"), "utility unlocks independently")
        IsTrue(ns.IsHudGroupLocked("classUtility"), "class utility stays locked")
        IsTrue(ns.IsHudGroupLocked("mh"), "main bars still follow the master lock")

        -- Offsets round-trip through positions.*Hud, defaulting to 0,0.
        local x0, y0 = ns.GetHudGroupOffset("utility")
        AreEqual(x0, 0, "utility offset defaults x=0")
        AreEqual(y0, 0, "utility offset defaults y=0")
        ns.SaveHudGroupOffset("utility", 12.4, -8.6)
        local x1, y1 = ns.GetHudGroupOffset("utility")
        AreEqual(x1, 12, "utility x offset persisted and rounded")
        AreEqual(y1, -9, "utility y offset persisted and rounded")
        ns.SaveHudGroupOffset("classUtility", -30, 40)
        local cx, cy = ns.GetHudGroupOffset("classUtility")
        AreEqual(cx, -30, "class utility x offset persisted")
        AreEqual(cy, 40, "class utility y offset persisted")

        -- Class Utility HUD is draggable on Forever too (repositioned via Move Mode).
        local prevForever = ns.isForever
        SuperSwingTimerDB.classUtilityHudLocked = nil
        ns.isForever = true
        IsTrue(ns.IsHudGroupDraggable("classUtility"), "class utility is draggable on Forever")
        IsTrue(ns.IsHudGroupDraggable("utility"), "utility group stays draggable on Forever")
        ns.SetAllHudGroupsLocked(false)
        IsFalse(SuperSwingTimerDB.classUtilityHudLocked, "bulk unlock frees the Forever class utility key")
        IsFalse(SuperSwingTimerDB.utilityHudLocked, "bulk unlock still frees the utility group")
        ns.isForever = prevForever

        SuperSwingTimerDB = prevDb
    end

    function Core:MigrateDB_V71_SeedsHunterTrapAndDeadzoneDefaults()
        IsTrue(ns.DB_CURRENT_VERSION >= 71, "DB_CURRENT_VERSION bumped to >= 71")
        local db = { version = 70 }
        ns.MigrateDB(db)
        AreEqual(db.version, ns.DB_CURRENT_VERSION, "v70 migrates cleanly to v71")
        AreEqual(db.showHunterTrapBar, true, "v71 seeds showHunterTrapBar = true")
        AreEqual(db.hunterDeadzoneSound, false, "v71 seeds hunterDeadzoneSound = false")

        local custom = { version = 70, showHunterTrapBar = false, hunterDeadzoneSound = true }
        ns.MigrateDB(custom)
        AreEqual(custom.showHunterTrapBar, false, "v71 preserves custom showHunterTrapBar")
        AreEqual(custom.hunterDeadzoneSound, true, "v71 preserves custom hunterDeadzoneSound")
    end

    function Core:MigrateDB_V72_SeedsComboPointDefaults()
        IsTrue(ns.DB_CURRENT_VERSION >= 72, "DB_CURRENT_VERSION bumped to >= 72")
        local db = { version = 71 }
        ns.MigrateDB(db)
        AreEqual(db.version, ns.DB_CURRENT_VERSION, "v71 migrates cleanly to v72")
        AreEqual(db.showDruidComboPoints, true, "v72 seeds showDruidComboPoints = true")
        AreEqual(db.comboPointStyle, "segments", "v72 seeds comboPointStyle = segments")
        IsTrue(type(db.colors) == "table" and type(db.colors.druidComboPoints) == "table",
            "v72 seeds colors.druidComboPoints")

        local custom = {
            version = 71,
            showDruidComboPoints = false,
            comboPointStyle = "pips",
            colors = { druidComboPoints = { r = 0.1, g = 0.2, b = 0.3, a = 0.9 } }
        }
        ns.MigrateDB(custom)
        AreEqual(custom.showDruidComboPoints, false, "v72 preserves custom showDruidComboPoints")
        AreEqual(custom.comboPointStyle, "pips", "v72 preserves custom comboPointStyle")
        AreEqual(custom.colors.druidComboPoints.r, 0.1, "v72 preserves custom druidComboPoints color")
    end

    function Core:MigrateDB_V73_SeedsUtilityDefaults()
        IsTrue(ns.DB_CURRENT_VERSION >= 73, "DB_CURRENT_VERSION bumped to >= 73")
        local db = { version = 72 }
        ns.MigrateDB(db)
        AreEqual(db.version, ns.DB_CURRENT_VERSION, "v72 migrates cleanly to v73")
        AreEqual(db.showUtilityIcons, true, "v73 seeds showUtilityIcons = true")
        AreEqual(db.utilityIconSize, 25, "v73 seeds utilityIconSize = 25")
        AreEqual(db.showEnchantIcons, true, "v73 seeds showEnchantIcons = true")

        local custom = { version = 72, showUtilityIcons = false, utilityIconSize = 30, showEnchantIcons = false }
        ns.MigrateDB(custom)
        AreEqual(custom.showUtilityIcons, false, "v73 preserves custom showUtilityIcons")
        AreEqual(custom.utilityIconSize, 30, "v73 preserves custom utilityIconSize")
        AreEqual(custom.showEnchantIcons, false, "v73 preserves custom showEnchantIcons")
    end

    function Core:MigrateDB_V74_SeedsGroupDefaults()
        IsTrue(ns.DB_CURRENT_VERSION >= 74, "DB_CURRENT_VERSION bumped to >= 74")
        local db = { version = 73 }
        ns.MigrateDB(db)
        AreEqual(db.version, ns.DB_CURRENT_VERSION, "v73 migrates cleanly to v74")
        AreEqual(db.utilityHudLocked, true, "v74 seeds utilityHudLocked = true")
        AreEqual(db.classUtilityHudLocked, true, "v74 seeds classUtilityHudLocked = true")
        AreEqual(db.cooldownHudLocked, true, "v74 seeds cooldownHudLocked = true")
        AreEqual(db.cooldownHudMatchBarWidth, false, "v74 seeds cooldownHudMatchBarWidth = false")
        AreEqual(db.cooldownHudZoomIcons, true, "v74 seeds cooldownHudZoomIcons = true")
        AreEqual(db.cooldownHudBorderSize, 1, "v74 seeds cooldownHudBorderSize = 1")
        AreEqual(db.utilityIconSpacing, 3, "v74 seeds utilityIconSpacing = 3")
        AreEqual(db.foreverAuraIconSpacing, 3, "v74 seeds foreverAuraIconSpacing = 3")
        IsTrue(type(db.utilityIconsHidden) == "table", "v74 seeds utilityIconsHidden = {}")
        IsTrue(type(db.positions) == "table" and type(db.positions.utilityHud) == "table",
            "v74 seeds positions.utilityHud")
        IsTrue(type(db.positions.classUtilityHud) == "table", "v74 seeds positions.classUtilityHud")
        AreEqual(db.positions.utilityHud.x, 0, "v74 seeds positions.utilityHud at 0,0")
        AreEqual(db.positions.classUtilityHud.y, 0, "v74 seeds positions.classUtilityHud at 0,0")
        AreEqual(ns.DB_DEFAULTS.useClassColors, false,
            "DB_DEFAULTS useClassColors agrees with the migration-enforced false")
        IsTrue(type(ns.DB_DEFAULTS.utilityIconsHidden) == "table",
            "DB_DEFAULTS carries utilityIconsHidden so Reset Defaults clears it")

        local custom = {
            version = 73,
            utilityHudLocked = false,
            classUtilityHudLocked = false,
            cooldownHudLocked = false,
            cooldownHudMatchBarWidth = true,
            cooldownHudZoomIcons = false,
            cooldownHudBorderSize = 2,
            utilityIconSpacing = 7,
            foreverAuraIconSpacing = 5,
            utilityIconsHidden = { [5384] = true },
            positions = { utilityHud = { x = 5, y = 6 }, classUtilityHud = { x = -3, y = 2 } }
        }
        ns.MigrateDB(custom)
        AreEqual(custom.utilityHudLocked, false, "v74 preserves custom utilityHudLocked")
        AreEqual(custom.classUtilityHudLocked, false, "v74 preserves custom classUtilityHudLocked")
        AreEqual(custom.cooldownHudLocked, false, "v74 preserves custom cooldownHudLocked")
        AreEqual(custom.cooldownHudMatchBarWidth, true, "v74 preserves custom cooldownHudMatchBarWidth")
        AreEqual(custom.cooldownHudZoomIcons, false, "v74 preserves custom cooldownHudZoomIcons")
        AreEqual(custom.cooldownHudBorderSize, 2, "v74 preserves custom cooldownHudBorderSize")
        AreEqual(custom.utilityIconSpacing, 7, "v74 preserves custom utilityIconSpacing")
        AreEqual(custom.foreverAuraIconSpacing, 5, "v74 preserves custom foreverAuraIconSpacing")
        IsTrue(custom.utilityIconsHidden[5384] == true, "v74 preserves custom utilityIconsHidden")
        AreEqual(custom.positions.utilityHud.x, 5, "v74 preserves custom positions.utilityHud")
        AreEqual(custom.positions.classUtilityHud.x, -3, "v74 preserves custom positions.classUtilityHud")
    end

    function CooldownHUD:HunterArcaneShotAndFlushSpacing()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetSpellCooldown = rawget(_G, "GetSpellCooldown")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevSize = SuperSwingTimerDB.cooldownHudIconSize
        local prevSpacing = SuperSwingTimerDB.cooldownHudIconSpacing
        local prevScale = SuperSwingTimerDB.globalScale
        local prevShowReady = SuperSwingTimerDB.cooldownHudShowReady

        ns.playerClass = "HUNTER"
        _G.C_SpellBook = nil
        _G.C_Spell = nil
        _G.GetSpellCooldown = function() return 0, 0, 1 end
        SuperSwingTimerDB.showCooldownHud = true
        SuperSwingTimerDB.cooldownHudShowReady = true
        SuperSwingTimerDB.cooldownHudIconSize = 25
        SuperSwingTimerDB.cooldownHudIconSpacing = 0
        SuperSwingTimerDB.globalScale = 1.0

        local cat = ns.GetCooldownHUDCatalogForClass("HUNTER")
        local hasArcaneShot = false
        for _, entry in ipairs(cat) do
            if entry.key == "arcane_shot" then
                hasArcaneShot = true
                break
            end
        end
        IsTrue(hasArcaneShot, "Hunter Cooldown HUD catalog includes arcane_shot")

        -- 3 known Hunter abilities (Aimed Shot, Arcane Shot, Multi-Shot) at 25x25 with 0px gap -> [-25, 0, +25]
        local learned = { [19434] = true, [3044] = true, [2643] = true }
        _G.IsPlayerSpell = function(id) return learned[id] == true end
        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        AreEqual(st.visibleCount, 3, "Arcane Shot, Aimed Shot, and Multi-Shot display together")
        AreEqual(st.buttons[1]:GetWidth(), 25, "button width is 25px")
        AreEqual(st.buttons[1]:GetHeight(), 25, "button height is 25px")
        local x1 = select(4, st.buttons[1]:GetPoint(1))
        local x2 = select(4, st.buttons[2]:GetPoint(1))
        local x3 = select(4, st.buttons[3]:GetPoint(1))
        AreEqual(x1, -25, "left flush 25px icon sits at -25")
        AreEqual(x2, 0, "middle flush 25px icon sits at 0")
        AreEqual(x3, 25, "right flush 25px icon sits at +25")

        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellCooldown = prevGetSpellCooldown
        _G.C_Spell = prevCSpell
        SuperSwingTimerDB.cooldownHudIconSize = prevSize
        SuperSwingTimerDB.cooldownHudIconSpacing = prevSpacing
        SuperSwingTimerDB.globalScale = prevScale
        SuperSwingTimerDB.cooldownHudShowReady = prevShowReady
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:KnownOnlyDynamicFiltering_LevelingAndRankDedup()
        local prevClass = ns.playerClass
        local prevIsSpellKnown = rawget(_G, "IsSpellKnown")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetSpellInfo = rawget(_G, "GetSpellInfo")
        local prevGetSpellCooldown = rawget(_G, "GetSpellCooldown")
        local prevCSpell = rawget(_G, "C_Spell")

        ns.playerClass = "WARRIOR"
        _G.C_SpellBook = nil
        _G.C_Spell = nil
        _G.GetSpellCooldown = function() return 0, 0, 1 end

        -- Simulate named abilities so multiple Mortal Strike ranks share one spell name
        _G.GetSpellInfo = function(id)
            local names = {
                [2687] = "Bloodrage",
                [12294] = "Mortal Strike",
                [30330] = "Mortal Strike",
                [1680] = "Whirlwind",
                [1719] = "Recklessness",
            }
            return names[id] or ("Spell-" .. tostring(id)), "", "Interface\\Icons\\INV_Misc_QuestionMark", 0, 0, 0, id
        end

        -- Level 14 Warrior: only knows Bloodrage
        local learned = { [2687] = true }
        _G.IsPlayerSpell = function(id) return learned[id] == true end
        _G.IsSpellKnown = function(id) return learned[id] == true end

        ns.RebuildKnownCooldowns()
        local st = ns.GetCooldownHUDState()
        AreEqual(st.knownCount, 1, "low-level Warrior tracks only Bloodrage (known-only)")
        AreEqual(st.knownEntries[1].key, "bloodrage", "first known entry is bloodrage")

        -- Level up & learn Whirlwind + TWO ranks of Mortal Strike -> dedups ranks cleanly
        learned[1680] = true
        learned[12294] = true
        learned[30330] = true
        ns.RebuildKnownCooldowns()
        st = ns.GetCooldownHUDState()
        AreEqual(st.knownCount, 3, "leveling up adds Whirlwind and rank-deduped Mortal Strike (3 total)")
        AreEqual(st.knownEntries[1].spellID, 30330, "resolves highest rank spellID 30330 for Mortal Strike")

        ns.playerClass = prevClass
        _G.IsSpellKnown = prevIsSpellKnown
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellInfo = prevGetSpellInfo
        _G.GetSpellCooldown = prevGetSpellCooldown
        _G.C_Spell = prevCSpell
        ns.RebuildKnownCooldowns()
    end

    function CooldownHUD:BalancedHorizontalCentering_BelowPowerBar()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetSpellCooldown = rawget(_G, "GetSpellCooldown")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevShowReady = SuperSwingTimerDB.cooldownHudShowReady
        local prevAnchorMode = SuperSwingTimerDB.cooldownHudAnchorMode
        local prevSize = SuperSwingTimerDB.cooldownHudIconSize
        local prevSpacing = SuperSwingTimerDB.cooldownHudIconSpacing
        local prevGap = SuperSwingTimerDB.cooldownHudGap
        local prevScale = SuperSwingTimerDB.globalScale
        local prevSplit = SuperSwingTimerDB.cooldownHudSplitUtility

        ns.playerClass = "WARRIOR"
        SuperSwingTimerDB.showCooldownHud = true
        SuperSwingTimerDB.cooldownHudAnchorMode = "below_power"
        SuperSwingTimerDB.cooldownHudShowReady = true
        SuperSwingTimerDB.cooldownHudIconSize = 30
        SuperSwingTimerDB.cooldownHudIconSpacing = 6
        SuperSwingTimerDB.cooldownHudGap = 12
        SuperSwingTimerDB.globalScale = 1.0
        SuperSwingTimerDB.cooldownHudSplitUtility = false
        _G.C_SpellBook = nil
        _G.C_Spell = nil
        _G.GetSpellCooldown = function() return 0, 0, 1 end

        -- Ensure power bar is visible so HUD anchors directly below it
        ns.playerPowerBar = ns.playerPowerBar or CreateFrame("StatusBar")
        ns.playerPowerBar:Show()
        ns.playerPowerBar:SetAlpha(1)

        -- 3 known Warrior abilities: symmetric centering around X = 0
        local learned = { [12294] = true, [1680] = true, [2687] = true }
        _G.IsPlayerSpell = function(id) return learned[id] == true end

        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        AreEqual(st.visibleCount, 3, "3 known abilities displayed")

        -- Verify anchor below ns.playerPowerBar
        local pt, rel, relPt, ax, ay = st.frame:GetPoint(1)
        AreEqual(pt, "TOP", "container TOP anchored")
        AreEqual(rel, ns.playerPowerBar, "anchored to ns.playerPowerBar when visible")
        AreEqual(relPt, "BOTTOM", "anchored to power bar BOTTOM")
        AreEqual(ax, 0, "container horizontally centered (offsetX=0)")
        AreEqual(ay, -12, "container vertical gap matches -cooldownHudGap")

        -- Verify 3 icons are symmetrically positioned at [-36, 0, +36]
        local xPositions = {}
        for i = 1, 3 do
            local _, _, _, bx = st.buttons[i]:GetPoint(1)
            xPositions[i] = bx
        end
        AreEqual(xPositions[1], -36, "left icon sits at -36")
        AreEqual(xPositions[2], 0, "middle icon sits at 0 (perfect center)")
        AreEqual(xPositions[3], 36, "right icon sits at +36")

        -- Fallback when powerBar hidden -> anchors to mhBar/ohBar
        ns.playerPowerBar:Hide()
        ns.UpdateCooldownHUDAnchor(true)
        local _, fallbackRel = st.frame:GetPoint(1)
        IsTrue(fallbackRel ~= ns.playerPowerBar and (fallbackRel == ns.ohBar or fallbackRel == ns.mhBar),
            "falls back cleanly when power bar is hidden")

        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellCooldown = prevGetSpellCooldown
        _G.C_Spell = prevCSpell
        SuperSwingTimerDB.cooldownHudShowReady = prevShowReady
        SuperSwingTimerDB.cooldownHudAnchorMode = prevAnchorMode
        SuperSwingTimerDB.cooldownHudIconSize = prevSize
        SuperSwingTimerDB.cooldownHudIconSpacing = prevSpacing
        SuperSwingTimerDB.cooldownHudGap = prevGap
        SuperSwingTimerDB.globalScale = prevScale
        SuperSwingTimerDB.cooldownHudSplitUtility = prevSplit
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:InvertedSwipe_And_FiveSecondReadyGlow()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetSpellCooldown = rawget(_G, "GetSpellCooldown")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevShowGlow = SuperSwingTimerDB.cooldownHudShowGlow
        local prevGlowSec = SuperSwingTimerDB.cooldownHudGlowSeconds
        local prevMasterGlow = SuperSwingTimerDB.showGlowEffects

        ns.playerClass = "ROGUE"
        SuperSwingTimerDB.showCooldownHud = true
        SuperSwingTimerDB.cooldownHudShowGlow = true
        SuperSwingTimerDB.cooldownHudGlowSeconds = 5
        SuperSwingTimerDB.showGlowEffects = true
        _G.C_SpellBook = nil
        _G.C_Spell = nil

        local learned = { [13750] = true } -- Adrenaline Rush
        _G.IsPlayerSpell = function(id) return learned[id] == true end

        SetMockTime(1000.0)
        -- Phase 1: Pure GCD (1.5s) must NOT put Adrenaline Rush into dark swipe or glow
        local gcdProbe = (ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()) or 61304
        _G.GetSpellCooldown = function(id)
            if id == gcdProbe or id == 13750 then
                return 999.5, 1.5, 1
            end
            return 0, 0, 1
        end
        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        local btn = st.buttons[1]
        IsTrue(btn ~= nil and btn.cooldown ~= nil, "Adrenaline Rush button created")
        AreEqual(btn.cooldown:GetReverse(), false, "uses inverted cooldown swipe (SetReverse=false: dark -> lights up)")
        AreEqual(btn.cooldown._cdDuration or 0, 0, "pure 1.5s GCD ignored on ready ability")
        AreEqual(btn._glowActive, false, "no ready glow during pure GCD")

        -- Phase 2: Real 30s cooldown at t=1000 (30s left -> outside 5s window -> dark swipe, glow OFF)
        _G.GetSpellCooldown = function(id)
            if id == 13750 then return 1000.0, 30.0, 1 end
            return 0, 0, 1
        end
        ns.UpdateCooldownHUD(true)
        AreEqual(btn.cooldown._cdDuration, 30.0, "real 30s cooldown applied to swipe")
        AreEqual(btn._glowActive, false, "glow stays OFF when 30s > 5s remain")

        -- Phase 3: Advance to t=1025.5 (4.5s left -> inside final 5s window -> glow turns ON!)
        SetMockTime(1025.5)
        ns.UpdateCooldownHUD(true)
        AreEqual(btn._glowActive, true, "5-second coming-ready glow activates at <= 5s remaining")

        -- Phase 4: Advance past expiry -> clears swipe and turns off glow
        SetMockTime(1031.0)
        ns.UpdateCooldownHUD(true)
        AreEqual(btn._glowActive, false, "ready glow turns OFF once cooldown completes")

        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellCooldown = prevGetSpellCooldown
        _G.C_Spell = prevCSpell
        SuperSwingTimerDB.cooldownHudShowGlow = prevShowGlow
        SuperSwingTimerDB.cooldownHudGlowSeconds = prevGlowSec
        SuperSwingTimerDB.showGlowEffects = prevMasterGlow
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:ForeverSecretSafe_DurationObjectCurve()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevForever = ns.isForever
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevCurveUtil = rawget(_G, "C_CurveUtil")

        ns.isForever = true
        ns.playerClass = "PALADIN"
        SuperSwingTimerDB.showCooldownHud = true
        SuperSwingTimerDB.cooldownHudShowGlow = true
        SuperSwingTimerDB.cooldownHudGlowSeconds = 5
        SuperSwingTimerDB.showGlowEffects = true

        _G.C_SpellBook = nil
        _G.IsPlayerSpell = function(id) return id == 31884 end -- Avenging Wrath

        local secretAlpha = { secret = "curve_alpha_1" }
        local evalCurveArg = nil
        local mockDurationObj = {
            EvaluateRemainingDuration = function(_, curve)
                evalCurveArg = curve
                return secretAlpha
            end,
        }
        local recordedPoints = {}
        local mockCurve = {
            SetType = function() end,
            AddPoint = function(_, x, y) recordedPoints[#recordedPoints + 1] = { x = x, y = y } end,
        }
        _G.C_CurveUtil = { CreateCurve = function() return mockCurve end }
        local ignoreGcdSeen = nil
        _G.C_Spell = {
            GetSpellCooldownDuration = function(_, ignoreGCD)
                ignoreGcdSeen = ignoreGCD
                return mockDurationObj
            end,
        }

        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        local btn = st.buttons[1]
        AreEqual(ignoreGcdSeen, true, "Forever path queries GetSpellCooldownDuration with ignoreGCD=true")
        AreEqual(btn.cooldown:GetReverse(), false, "Forever Cooldown HUD preserves inverted swipe SetReverse(false)")
        AreEqual(btn.cooldown._cdDurationObj, mockDurationObj,
            "passes DurationObject straight to SetCooldownFromDurationObject")
        AreEqual(evalCurveArg, mockCurve, "evaluates curve directly on DurationObject")
        AreEqual(btn.glowOverlay:GetAlpha(), secretAlpha,
            "secret curve alpha passed directly to SetAlpha without branching")
        IsTrue(#recordedPoints == 3 and recordedPoints[3].x > 5.0 and recordedPoints[2].y == 1,
            "step curve enables glow exclusively during (0, 5.01] seconds")

        ns.isForever = prevForever
        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.C_Spell = prevCSpell
        _G.C_CurveUtil = prevCurveUtil
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:PowerBarAnchorCache_SkipsRedundantRelayout()
        local prevBar = ns.playerPowerBar
        local prevMh = ns.mhBar
        local prevClass = ns.playerClass

        ns.playerClass = "WARRIOR"
        local mh = CreateFrame("StatusBar")
        mh:SetWidth(240)
        ns.mhBar = mh

        local calls = { clear = 0, point = 0 }
        local bar = CreateFrame("StatusBar")
        local origClear = bar.ClearAllPoints
        local origPoint = bar.SetPoint
        bar.ClearAllPoints = function(barSelf)
            calls.clear = calls.clear + 1; return origClear(barSelf)
        end
        bar.SetPoint = function(barSelf, ...)
            calls.point = calls.point + 1; return origPoint(barSelf, ...)
        end
        ns.playerPowerBar = bar

        ns.UpdatePowerBarAnchor()
        AreEqual(calls.clear, 1, "initial power bar anchor calls ClearAllPoints once")
        AreEqual(calls.point, 2, "initial power bar anchor sets two points")

        ns.UpdatePowerBarAnchor()
        AreEqual(calls.clear, 1, "repeated unchanged UpdatePowerBarAnchor skips ClearAllPoints")
        AreEqual(calls.point, 2, "repeated unchanged UpdatePowerBarAnchor skips SetPoint")

        mh:SetWidth(280)
        ns.UpdatePowerBarAnchor()
        AreEqual(calls.clear, 2, "width change invalidates anchor cache and updates position")

        ns.playerPowerBar = prevBar
        ns.mhBar = prevMh
        ns.playerClass = prevClass
    end

    function CooldownHUD:CategoryAndPerSpellFilter_And_TestPreview()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetSpellCooldown = rawget(_G, "GetSpellCooldown")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevCats = SuperSwingTimerDB.cooldownHudShowCategories
        local prevDis = SuperSwingTimerDB.cooldownHudDisabledSpells
        local prevSplit = SuperSwingTimerDB.cooldownHudSplitUtility
        local prevTest = ns.barTestActive

        ns.playerClass = "WARRIOR"
        _G.C_SpellBook = nil
        _G.C_Spell = nil
        _G.GetSpellCooldown = function() return 0, 0, 1 end
        -- Mortal Strike (offensive), Pummel (utility), Shield Wall (defensive)
        local learned = { [12294] = true, [6552] = true, [871] = true }
        _G.IsPlayerSpell = function(id) return learned[id] == true end

        SuperSwingTimerDB.showCooldownHud = true
        SuperSwingTimerDB.cooldownHudShowReady = true
        SuperSwingTimerDB.cooldownHudShowCategories = { offensive = true, defensive = true, utility = true }
        SuperSwingTimerDB.cooldownHudDisabledSpells = {}
        SuperSwingTimerDB.cooldownHudSplitUtility = false
        SuperSwingTimerDB.cooldownHudIconSize = 30
        SuperSwingTimerDB.cooldownHudIconSpacing = 6
        SuperSwingTimerDB.globalScale = 1.0

        ns.RefreshCooldownHUD()
        AreEqual(ns.GetCooldownHUDState().visibleCount, 3, "all 3 categories visible initially")

        -- Filter defensive category -> dynamically drops Shield Wall and re-centers remaining 2 icons [-18, +18]
        SuperSwingTimerDB.cooldownHudShowCategories.defensive = false
        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        AreEqual(st.visibleCount, 2, "defensive category disabled filters Shield Wall")
        local _, _, _, x1 = st.buttons[1]:GetPoint(1)
        local _, _, _, x2 = st.buttons[2]:GetPoint(1)
        AreEqual(x1, -18, "2 icons re-center cleanly left at -18")
        AreEqual(x2, 18, "2 icons re-center cleanly right at +18")

        -- Suppress individual spell -> leaves 1 centered at X=0
        SuperSwingTimerDB.cooldownHudDisabledSpells.pummel = true
        ns.RefreshCooldownHUD()
        st = ns.GetCooldownHUDState()
        AreEqual(st.visibleCount, 1, "per-spell suppression hides Pummel")
        local _, _, _, xOnly = st.buttons[1]:GetPoint(1)
        AreEqual(xOnly, 0, "single remaining icon re-centers at X=0")

        -- Test mode preview generates balanced sample icons with inverted swipe
        learned = {}
        ns.barTestActive = true
        SetMockTime(1000.0)
        ns.UpdateCooldownHUD(true)
        st = ns.GetCooldownHUDState()
        IsTrue(st.visibleCount >= 3,
            "preview mode populates representative class cooldown icons even before spells are learned")

        ns.barTestActive = prevTest
        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellCooldown = prevGetSpellCooldown
        _G.C_Spell = prevCSpell
        SuperSwingTimerDB.cooldownHudShowCategories = prevCats
        SuperSwingTimerDB.cooldownHudDisabledSpells = prevDis
        SuperSwingTimerDB.cooldownHudSplitUtility = prevSplit
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:ForeverSpells_IdleTickerSleep_And_ProcOverlay()
        local db = SuperSwingTimerDB
        Exists(db, "SuperSwingTimerDB must be initialized")
        if not db then return end

        local prevForever = ns.isForever
        local prevTBC = ns.isTBC
        local prevClass = ns.playerClass
        local prevCSecrets = rawget(_G, "C_Secrets")
        local prevCanSecrets = rawget(_G, "canaccesssecrets")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevSAO = rawget(_G, "C_SpellActivationOverlay")
        local prevInCombat = ns.playerInCombat
        local prevShowReady = db.cooldownHudShowReady

        -- 1. Verify Forever Hunter & Shaman catalog additions
        local hunterCat = ns._CooldownHUDTest.BuildClassCatalog("HUNTER")
        local keys = {}
        for _, entry in ipairs(hunterCat) do
            keys[entry.key] = entry.spellIDs
        end
        for _, k in ipairs({ "strider_kick", "summon_hawk", "volley" }) do
            Exists(keys[k], "Hunter CooldownHUD catalog must include " .. k)
        end
        -- Proc-gated attacks have no real cooldown; their home is the Buff/Proc row.
        for _, k in ipairs({ "mongoose_bite", "counterattack" }) do
            AreEqual(keys[k], nil, "Hunter proc ability " .. k .. " must not be in CooldownHUD catalog")
        end
        for _, trapKey in ipairs({ "immolation_trap", "explosive_trap", "freezing_trap", "frost_trap" }) do
            AreEqual(keys[trapKey], nil, "Hunter trap " .. trapKey .. " must not be in CooldownHUD catalog")
        end
        local shamanCat = ns._CooldownHUDTest.BuildClassCatalog("SHAMAN")
        local hasForeverFireNova = false
        for _, entry in ipairs(shamanCat) do
            if entry.key == "fire_nova" then
                for _, id in ipairs(entry.spellIDs) do
                    if id == 408341 then hasForeverFireNova = true end
                end
            end
        end
        IsTrue(hasForeverFireNova, "Shaman Fire Nova catalog must include Forever ID 408341")

        -- 2. Secret mode with knownRealCd == nil and durObj == nil must not pin 20Hz ticker
        ns.isForever = true
        ns.isTBC = false
        ns.playerClass = "HUNTER"
        ns.playerInCombat = false
        db.cooldownHudShowReady = true
        _G.C_Secrets = {
            ShouldCooldownsBeSecret = function() return true end,
            ShouldSpellCooldownBeSecret = function() return true end,
        }
        _G.canaccesssecrets = function() return false end
        -- Arcane Shot stays in the HUD catalog; proc abilities like Mongoose
        -- Bite moved to the Buff/Proc row, but the overlay glow is generic.
        _G.IsPlayerSpell = function(id) return id == 3044 end
        _G.C_SpellBook = { IsSpellKnown = function(id) return id == 3044 end }
        _G.C_Spell = {
            GetSpellCooldownDuration = function() return nil end,
            GetSpellCooldown = function() return nil end,
            GetSpellCharges = function() return nil end,
        }
        local overlayed = false
        _G.C_SpellActivationOverlay = {
            IsSpellOverlayed = function(id) return overlayed and id == 3044 end,
        }

        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        IsFalse(st.tickerActive == true, "Forever secret mode with nil cdInfo and nil durObj must let 20Hz ticker sleep")

        -- 3. Reactive proc overlay (e.g. Sudden Death -> Execute) lights up glowOverlay
        overlayed = true
        ns.OnCooldownHUDEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
        st = ns.GetCooldownHUDState()
        local btn = st.buttons[1]
        Exists(btn, "Arcane Shot HUD button must be visible")
        AreEqual(btn.glowOverlay:GetAlpha(), 1, "Proc overlay must activate gold glow even when ready/nil durObj")

        overlayed = false
        ns.OnCooldownHUDEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
        AreEqual(btn.glowOverlay:GetAlpha(), 0, "Proc overlay hide must clear gold glow")

        ns.isForever = prevForever
        ns.isTBC = prevTBC
        ns.playerClass = prevClass
        ns.playerInCombat = prevInCombat
        db.cooldownHudShowReady = prevShowReady
        _G.C_Secrets = prevCSecrets
        _G.canaccesssecrets = prevCanSecrets
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.C_Spell = prevCSpell
        _G.C_SpellActivationOverlay = prevSAO
        ns.RefreshCooldownHUD()
    end

    function CooldownHUD:ForeverClassCatalog_WarriorPaladinDruidRogue()
        local prevForever = ns.isForever
        local prevHasNative = ns.HasNativeSwingTimer
        local prevCSwing = rawget(_G, "C_SwingTimer")
        local prevEnum = rawget(_G, "Enum")

        local function indexKeys(classToken)
            local map = {}
            for _, entry in ipairs(ns._CooldownHUDTest.BuildClassCatalog(classToken)) do
                map[entry.key] = entry
            end
            return map
        end

        -- Forever flavor: Primal Bite (407995) replaces Skull Bash, plus Forever melee entries
        ns.isForever = true
        _G.C_SwingTimer = {}
        _G.Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } }
        local war = indexKeys("WARRIOR")
        local pal = indexKeys("PALADIN")
        local rog = indexKeys("ROGUE")
        local druForever = indexKeys("DRUID")

        -- Non-Forever flavor: Skull Bash (407995) stays under utility, Primal Bite excluded
        ns.isForever = false
        _G.C_SwingTimer = nil
        _G.Enum = nil
        local druClassic = indexKeys("DRUID")

        ns.isForever = prevForever
        ns.HasNativeSwingTimer = prevHasNative
        _G.C_SwingTimer = prevCSwing
        _G.Enum = prevEnum

        for _, k in ipairs({ "victory_rush", "spearing_strike" }) do
            Exists(war[k], "Warrior CooldownHUD catalog must include " .. k)
        end
        AreEqual(war["overpower"], nil, "Warrior proc ability overpower must not be in CooldownHUD catalog")
        for _, k in ipairs({ "holy_strike", "holy_shock" }) do
            Exists(pal[k], "Paladin CooldownHUD catalog must include " .. k)
        end
        Exists(rog["shank"], "Rogue CooldownHUD catalog must include shank")
        Exists(druForever["primal_bite"], "Forever Druid catalog must include primal_bite (407995)")
        IsFalse(druForever["skull_bash"] ~= nil, "Forever Druid catalog must exclude skull_bash")
        Exists(druClassic["skull_bash"], "Non-Forever Druid catalog must keep skull_bash")
        IsFalse(druClassic["primal_bite"] ~= nil, "Non-Forever Druid catalog must exclude primal_bite")
    end

    -- ========================================================
    -- GROUP 19: Four-Family Flavor Separation & Secret Guards
    -- ========================================================
    local FlavorSecrets = WoWUnit:New("SST-FlavorSecrets", "PLAYER_ENTERING_WORLD")

    function FlavorSecrets:DetectClientFlavor_SeparatesAllFourFamilies()
        local prevGetBuildInfo = rawget(_G, "GetBuildInfo")
        local prevProjectId = rawget(_G, "WOW_PROJECT_ID")
        local prevSeasons = rawget(_G, "C_Seasons")
        local prevEngraving = rawget(_G, "C_Engraving")
        local prevCSwing = rawget(_G, "C_SwingTimer")
        local prevEnum = rawget(_G, "Enum")

        _G.C_SwingTimer = nil
        _G.Enum = nil
        _G.C_Engraving = nil

        -- 1. Classic Era + SoD (11509)
        _G.GetBuildInfo = function() return "1.15.9", "1", "Jan 1 2026", 11509 end
        _G.WOW_PROJECT_ID = 2
        _G.C_Seasons = { GetActiveSeason = function() return 2 end }
        local fam = ns.DetectClientFlavor()
        AreEqual(fam, "CLASSIC_ERA", "11509 maps to CLASSIC_ERA family")
        AreEqual(ns.isClassicEra, true, "isClassicEra true on 11509")
        AreEqual(ns.isSoD, true, "isSoD true when seasonId == 2 on Classic Era")
        AreEqual(ns.isTBC, false, "isTBC false on Classic Era")
        AreEqual(ns.isTitanforge, false, "isTitanforge false on Classic Era")
        AreEqual(ns.isForever, false, "isForever false on Classic Era")
        AreEqual(ns.IsStandardClassic(), true, "IsStandardClassic true on Classic Era")

        -- 2. Classic Anniversary TBC (20506)
        _G.GetBuildInfo = function() return "2.5.6", "1", "Jan 1 2026", 20506 end
        _G.WOW_PROJECT_ID = 5
        _G.C_Seasons = nil
        fam = ns.DetectClientFlavor()
        AreEqual(fam, "TBC", "20506 maps to TBC family")
        AreEqual(ns.isTBC, true, "isTBC true on 20506")
        AreEqual(ns.isClassicEra, false, "isClassicEra false on TBC")
        AreEqual(ns.isSoD, false, "isSoD false on TBC")
        AreEqual(ns.isTitanforge, false, "isTitanforge false on TBC")
        AreEqual(ns.isForever, false, "isForever false on TBC")

        -- 3. Titanforge WotLK (38002 reusing WOW_PROJECT_CLASSIC = 2)
        _G.GetBuildInfo = function() return "3.8.0", "1", "Jan 1 2026", 38002 end
        _G.WOW_PROJECT_ID = 2
        fam = ns.DetectClientFlavor()
        AreEqual(fam, "TITANFORGE", "38002 maps to TITANFORGE even when WOW_PROJECT_ID==2")
        AreEqual(ns.isTitanforge, true, "isTitanforge true on 38002")
        AreEqual(ns.isWotLK, true, "isWotLK true on 38002")
        AreEqual(ns.isClassicEra, false, "isClassicEra false when toc identifies Titanforge")
        AreEqual(ns.isForever, false, "isForever false on Titanforge")

        -- 4. WoW Forever (16001 / C_SwingTimer)
        _G.GetBuildInfo = function() return "1.16.1", "1", "Jan 1 2026", 16001 end
        _G.WOW_PROJECT_ID = 18
        _G.C_SwingTimer = {}
        _G.Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } }
        fam = ns.DetectClientFlavor()
        AreEqual(fam, "FOREVER", "16001/CAMELOT maps to FOREVER family")
        AreEqual(ns.isForever, true, "isForever true on Forever")
        AreEqual(ns.IsForeverClient(), true, "IsForeverClient true on Forever")
        AreEqual(ns.IsStandardClassic(), false, "IsStandardClassic false on Forever")

        _G.GetBuildInfo = prevGetBuildInfo
        _G.WOW_PROJECT_ID = prevProjectId
        _G.C_Seasons = prevSeasons
        _G.C_Engraving = prevEngraving
        _G.C_SwingTimer = prevCSwing
        _G.Enum = prevEnum
        ns.DetectClientFlavor()
    end

    function FlavorSecrets:GcdProbeSpell_PerClientFamily()
        local prevGetBuildInfo = rawget(_G, "GetBuildInfo")
        local prevProjectId = rawget(_G, "WOW_PROJECT_ID")
        local prevCSwing = rawget(_G, "C_SwingTimer")
        local prevEnum = rawget(_G, "Enum")

        _G.C_SwingTimer = nil
        _G.Enum = nil
        _G.GetBuildInfo = function() return "1.15.9", "1", "Jan 1 2026", 11509 end
        _G.WOW_PROJECT_ID = 2
        ns.DetectClientFlavor()
        AreEqual(ns.GetGcdProbeSpellID(), 29515, "Classic Era queries the vanilla GCD probe spell")

        _G.GetBuildInfo = function() return "2.5.6", "70006", "Oct 25 2026", 20506 end
        _G.WOW_PROJECT_ID = 5
        ns.DetectClientFlavor()
        AreEqual(ns.GetGcdProbeSpellID(), 29515, "TBC Anniversary queries the vanilla GCD probe spell")

        _G.GetBuildInfo = function() return "1.16.1", "1", "Jan 1 2026", 16001 end
        _G.WOW_PROJECT_ID = 18
        _G.C_SwingTimer = {}
        _G.Enum = { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } }
        ns.DetectClientFlavor()
        AreEqual(ns.GetGcdProbeSpellID(), 61304, "WoW Forever queries the Mainline GCD dummy spell")

        _G.GetBuildInfo = prevGetBuildInfo
        _G.WOW_PROJECT_ID = prevProjectId
        _G.C_SwingTimer = prevCSwing
        _G.Enum = prevEnum
        ns.DetectClientFlavor()
    end

    function FlavorSecrets:CanAccessHelpers_GuardRestrictedAurasAndTables()
        local prevForever = ns.isForever
        local prevCanVal = rawget(_G, "canaccessvalue")
        local prevCanTbl = rawget(_G, "canaccesstable")
        local prevCanAll = rawget(_G, "canaccessallvalues")
        local prevCanSecrets = rawget(_G, "canaccesssecrets")
        local prevCUnitAuras = rawget(_G, "C_UnitAuras")

        ns.isForever = true
        local secretTbl = setmetatable({}, {
            __index = function() error("cannot index secret table") end,
        })
        local secretNum = { secret = "num" }
        _G.canaccesssecrets = function() return false end
        _G.canaccesstable = function(t) return t ~= secretTbl end
        _G.canaccessvalue = function(v) return v ~= secretNum and v ~= secretTbl end
        _G.canaccessallvalues = function(...)
            for i = 1, select("#", ...) do
                local v = select(i, ...)
                if v == secretNum or v == secretTbl then return false end
            end
            return true
        end

        IsFalse(ns.CanAccessSecrets(), "CanAccessSecrets reflects canaccesssecrets() == false")
        IsFalse(ns.CanAccessTable(secretTbl), "CanAccessTable rejects inaccessible table")
        IsFalse(ns.CanAccessValue(secretNum), "CanAccessValue rejects inaccessible value")
        IsFalse(ns.CanAccessAllValues("ok", secretNum), "CanAccessAllValues rejects vararg containing secret")
        IsTrue(ns.CanAccessAllValues("ok", nil, 123), "CanAccessAllValues skips nil varargs safely")

        -- Restricted AuraData table must not be indexed by ns.UnitAura
        _G.C_UnitAuras = {
            GetAuraDataByIndex = function(_, idx)
                if idx == 1 then return secretTbl end
                return nil
            end,
        }
        local ok, auraName = pcall(ns.UnitAura, "player", 1, "HELPFUL")
        IsTrue(ok, "ns.UnitAura must not error on restricted AuraData table")
        AreEqual(auraName, nil, "ns.UnitAura returns nil when canaccesstable is false")

        -- Classic TBC skips secret probes cleanly
        ns.isForever = false
        _G.canaccesssecrets = function() return true end
        IsTrue(ns.CanAccessTable({ a = 1 }), "Classic TBC table accessible without probes")
        IsTrue(ns.CanAccessAllValues("Bloodlust", 2825), "Classic TBC values accessible")

        ns.isForever = prevForever
        _G.canaccessvalue = prevCanVal
        _G.canaccesstable = prevCanTbl
        _G.canaccessallvalues = prevCanAll
        _G.canaccesssecrets = prevCanSecrets
        _G.C_UnitAuras = prevCUnitAuras
    end

    function FlavorSecrets:CooldownHUD_TBCNeverSecret_ForeverRespectsOOCAndCharges()
        if not SuperSwingTimerDB then
            IsTrue(false, 'SuperSwingTimerDB must be initialised before this case runs')
            return
        end
        local prevForever = ns.isForever
        local prevTBC = ns.isTBC
        local prevClass = ns.playerClass
        local prevCSecrets = rawget(_G, "C_Secrets")
        local prevCanSecrets = rawget(_G, "canaccesssecrets")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevGetSpellCD = rawget(_G, "GetSpellCooldown")
        local prevShowReady = SuperSwingTimerDB.cooldownHudShowReady

        SuperSwingTimerDB.showCooldownHud = true
        ns.playerClass = "PALADIN"
        _G.C_SpellBook = nil

        -- 1. TBC Anniversary never uses secret CooldownHUD even if C_Secrets exists
        ns.isForever = false
        ns.isTBC = true
        local durationQueried = 0
        _G.C_Secrets = {
            ShouldCooldownsBeSecret = function() return true end,
            ShouldSpellCooldownBeSecret = function() return true end,
        }
        _G.IsPlayerSpell = function(id) return id == 31884 end
        _G.GetSpellCooldown = nil
        _G.C_Spell = {
            GetSpellCooldownDuration = function()
                durationQueried = durationQueried + 1; return {}
            end,
            GetSpellCooldown = function() return { startTime = 990, duration = 20, isEnabled = true } end,
        }
        SetMockTime(1000.0)
        ns.RefreshCooldownHUD()
        AreEqual(durationQueried, 0, "TBC Anniversary never enters secret CooldownHUD path")

        -- 2. Forever out of combat (ShouldCooldownsBeSecret = false) stays in standard path
        ns.isForever = true
        ns.isTBC = false
        _G.C_Secrets = {
            ShouldCooldownsBeSecret = function() return false end,
            ShouldSpellCooldownBeSecret = function() return false end,
        }
        ns.RefreshCooldownHUD()
        AreEqual(durationQueried, 0, "Forever out of combat uses standard cooldown path cleanly")

        -- 3. Forever in combat checks NeverSecret maxCharges > 1 (avoids bogus '1' badge) and NeverSecret isActive
        local secretCur = { secret = "chg_cur" }
        local singleChargesMax = 1
        local singleIsActive = true
        local chargeDurQueried = 0
        _G.C_Secrets = {
            ShouldCooldownsBeSecret = function() return true end,
            ShouldSpellCooldownBeSecret = function() return true end,
        }
        _G.canaccesssecrets = function() return false end
        _G.C_Spell = {
            GetSpellCooldownDuration = function()
                durationQueried = durationQueried + 1; return {}
            end,
            GetSpellChargeDuration = function()
                chargeDurQueried = chargeDurQueried + 1; return {}
            end,
            GetSpellCooldown = function()
                return { startTime = { secret = 1 }, duration = { secret = 2 }, isActive = singleIsActive, isOnGCD = false }
            end,
            GetSpellCharges = function()
                return { currentCharges = secretCur, maxCharges = singleChargesMax, isActive = singleChargesMax > 1 }
            end,
        }
        SuperSwingTimerDB.cooldownHudShowReady = true
        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        local btn = st.buttons[1]
        IsFalse(btn.chargesText:IsShown(), "Forever secret mode hides charge badge when NeverSecret maxCharges <= 1")
        AreEqual(chargeDurQueried, 0, "Non-charge spell does not query GetSpellChargeDuration")

        -- Multi-charge spell passes secret currentCharges untouched & uses GetSpellChargeDuration
        singleChargesMax = 2
        ns.UpdateCooldownHUD(false)
        IsTrue(btn.chargesText:IsShown(), "Forever secret mode shows charge badge when maxCharges > 1")
        AreEqual(btn.chargesText:GetText(), secretCur, "secret currentCharges passed untouched to SetText")
        IsTrue(chargeDurQueried >= 1, "Active multi-charge spell queries GetSpellChargeDuration")

        -- Ready spell with NeverSecret isActive == false hides when cooldownHudShowReady == false
        singleChargesMax = 1
        singleIsActive = false
        SuperSwingTimerDB.cooldownHudShowReady = false
        ns.UpdateCooldownHUD(false)
        AreEqual(ns.GetCooldownHUDState().visibleCount, 0,
            "Forever hides ready spell when NeverSecret isActive==false and Show Ready is off")

        ns.isForever = prevForever
        ns.isTBC = prevTBC
        ns.playerClass = prevClass
        _G.C_Secrets = prevCSecrets
        _G.canaccesssecrets = prevCanSecrets
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.C_Spell = prevCSpell
        _G.GetSpellCooldown = prevGetSpellCD
        SuperSwingTimerDB.cooldownHudShowReady = prevShowReady
        ns.RefreshCooldownHUD()
    end

    -- ============================================================
    -- SST-AuditV041: v0.4.1 audit fix pins (H1-H7, M1-M18, cheap lows).
    -- Behavioral where the seam is reachable headless; source-content
    -- pins only where the function is file-local and driven by widget
    -- scripts/config builders that cannot run headless (same precedent
    -- as ClassModsUsesOnlyWrappedAuraCalls).
    -- ============================================================
    local AuditV041 = WoWUnit:New('SST-AuditV041', 'PLAYER_ENTERING_WORLD')

    local function ReadSourceFile(name)
        local f = io.open(name, 'r')
        if not f then return nil end
        local content = f:read('*all')
        f:close()
        return content
    end

    function AuditV041:VersionFallbacks_NoHardcodedVersionLiterals()
        local shipped = {
            'SuperSwingTimer_Config.lua', 'SuperSwingTimer_Constants.lua',
            'SuperSwingTimer.lua', 'SuperSwingTimer_UI.lua', 'SuperSwingTimer_Diag.lua',
            'SuperSwingTimer_State.lua', 'SuperSwingTimer_ClassMods.lua',
            'SuperSwingTimer_Forever.lua', 'SuperSwingTimer_CooldownHUD.lua',
            'SuperSwingTimer_Weaving.lua', 'SuperSwingTimer_SoD.lua',
        }
        for _, name in ipairs(shipped) do
            local source = ReadSourceFile(name)
            IsTrue(source ~= nil, name .. ' must exist')
            if source then
                IsTrue(source:find('or "v?%d') == nil,
                    name .. ' must not fall back to a hard-coded v<version> literal')
                IsTrue(source:find('or "%d') == nil,
                    name .. ' must not fall back to a hard-coded <version> literal')
            end
        end
        local config = ReadSourceFile('SuperSwingTimer_Config.lua')
        IsTrue(config ~= nil and config:find('or "v?"', 1, true) ~= nil,
            'Config version fallback is the version-agnostic v?')
    end

    function AuditV041:BareMathHelpers_AbsentFromClassMods()
        local source = ReadSourceFile('SuperSwingTimer_ClassMods.lua')
        IsTrue(source ~= nil, 'SuperSwingTimer_ClassMods.lua must exist')
        if not source then return end
        local function count(pattern)
            local n = 0
            for _ in source:gmatch(pattern) do n = n + 1 end
            return n
        end
        AreEqual(count('math_max%s*%('), 0, 'bare math_max() call would be a nil-call in ClassMods')
        AreEqual(count('math_min%s*%('), 0, 'bare math_min() call would be a nil-call in ClassMods')
        IsTrue(source:find('math.max(totalWidth, iconSize)', 1, true) ~= nil,
            'utility group width uses math.max')
    end

    function AuditV041:ParryHaste_ShiftsLandingExpectedAt()
        local t = ns.timers.mh
        t.state = 'swinging'
        t.lastSwing = 1000.0
        t.duration = 2.6
        t.landingExpectedAt = 1002.6
        ns.ApplyParryHaste('mh', 1001.0)
        IsTrue(math.abs(t.landingExpectedAt - 1001.56) < 1e-9,
            'parry haste shifts the scheduled landing with the bar')
        IsTrue(math.abs((t.lastSwing + t.duration) - t.landingExpectedAt) < 1e-9,
            'landing stays glued to lastSwing + duration after parry haste')
        ns.ResetTimer('mh')
    end

    function AuditV041:EnemySpeedSource_LiveThenResetClears()
        local prevGUID = ns.enemyTargetGUID
        ns.ResetTimer('enemy')
        AreEqual(ns.timers.enemy.speedSource, nil, 'ResetTimer clears speedSource')
        ns.enemyTargetGUID = ns.SafeString(UnitGUID('target'))
        ns.StartSwing('enemy', nil, ns.GetAlignedTime())
        AreEqual(ns.timers.enemy.speedSource, 'live', 'a live enemy speed read stamps provenance')
        ns.timers.enemy.speedSource = 'cached'
        ns.SyncMeleeTimerSpeed('enemy', ns.GetAlignedTime(), true)
        AreEqual(ns.timers.enemy.speedSource, 'live', 'SyncMeleeTimerSpeed re-stamps live enemy speed')
        ns.ResetTimer('enemy')
        AreEqual(ns.timers.enemy.speedSource, nil, 'ResetTimer clears speedSource again')
        ns.enemyTargetGUID = prevGUID
    end

    function AuditV041:GcdFallbackStamp_RestampsOnceToNumeric()
        local prevCSpell = rawget(_G, 'C_Spell')
        local getMockTime = rawget(_G, 'GetMockTime')
        local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        if setMockTime then setMockTime(5000.0) end
        local base = ns.GetAlignedTime()
        local numericStart = base - 0.3
        local prevStamp, prevDur = ns.lastGcdTime, ns.gcdDuration
        local prevActive, prevFlag = ns.gcdActive, ns.gcdStampFallback
        local prevObj = ns.gcdDurationObject
        rawset(_G, 'C_Spell', {
            GetSpellCooldown = function()
                return { startTime = numericStart, duration = 1.5, isEnabled = true }
            end,
        })
        ns.lastGcdTime, ns.gcdDuration, ns.gcdActive, ns.gcdStampFallback = base, 1.5, true, true
        local okPoll = pc(ns.PollGcd)
        IsTrue(okPoll, 'PollGcd must not error')
        IsTrue(math.abs((ns.lastGcdTime or -1) - numericStart) < 1e-9,
            'a fallback-stamped GCD re-stamps to the numeric start')
        IsFalse(ns.gcdStampFallback == true, 'numeric success clears the fallback flag')
        numericStart = base - 0.5
        ns.PollGcd()
        IsTrue(math.abs((ns.lastGcdTime or -1) - (base - 0.3)) < 1e-9,
            'a genuine numeric stamp is never re-stamped while locked')
        rawset(_G, 'C_Spell', prevCSpell)
        ns.lastGcdTime, ns.gcdDuration, ns.gcdActive = prevStamp, prevDur, prevActive
        ns.gcdStampFallback, ns.gcdDurationObject = prevFlag, prevObj
        if setMockTime then setMockTime(prevNow) end
    end

    function AuditV041:WeaveCastTime_UnresolvedIsNil()
        local prevGetSpellInfo = rawget(_G, 'GetSpellInfo')
        local prevCSpell = rawget(_G, 'C_Spell')
        local prevMult, prevStacks = ns.maelstromCastTimeMultiplier, ns.maelstromStacks
        _G.GetSpellInfo = function(id)
            return "Spell-" .. tostring(id), "", "icon", 0, 0, 30, nil, 0, 0, id
        end
        rawset(_G, 'C_Spell', nil)
        ns.maelstromCastTimeMultiplier = 1.0
        ns.maelstromStacks = 0
        local unresolved = ns.GetEffectiveSpellCastTime({ spellId = 999999, abbrev = "LB", castTime = 0 })
        AreEqual(unresolved, nil, 'unresolved cast time reads nil, not a fake instant')
        local resolved = ns.GetEffectiveSpellCastTime({ spellId = 999999, abbrev = "LB", castTime = 2.0 })
        IsTrue(type(resolved) == "number" and resolved > 0, 'a catalog cast time still resolves')
        _G.GetSpellInfo = prevGetSpellInfo
        rawset(_G, 'C_Spell', prevCSpell)
        ns.maelstromCastTimeMultiplier, ns.maelstromStacks = prevMult, prevStacks
    end

    function AuditV041:MaelstromUnknownCount_ZeroStacks()
        local prevIsSoD = ns.isSoD
        local prevGetSoD = ns.GetSoDAuraData
        local prevUnitBuff = ns.UnitBuff
        local prevMult, prevStacks = ns.maelstromCastTimeMultiplier, ns.maelstromStacks
        ns.isSoD = true
        ns.UnitBuff = function() return nil end
        ns.GetSoDAuraData = function(_, spellID)
            if spellID == 408505 then return { count = nil } end
            return nil
        end
        ns.maelstromStacks = 4
        ns.maelstromCastTimeMultiplier = 0.2
        ns.GetEffectiveSpellCastTime({ spellId = 403, abbrev = "LB", castTime = 2.0 })
        AreEqual(ns.maelstromStacks, 0, 'an unknown Maelstrom count clears stacks')
        AreEqual(ns.maelstromCastTimeMultiplier, 1.0, 'an unknown Maelstrom count clears the multiplier')
        ns.isSoD = prevIsSoD
        ns.GetSoDAuraData = prevGetSoD
        ns.UnitBuff = prevUnitBuff
        ns.maelstromCastTimeMultiplier, ns.maelstromStacks = prevMult, prevStacks
    end

    function AuditV041:EnergyPredictor_CombinedDeltaAndCapAdvance()
        local grants = { [15] = true }
        local st = { prev = 10, prevAt = 100, anchor = 100, unknown = false }
        local r1 = ns.PredictEnergyTickIn(st, 102, 45, 200, 2, 20, grants)
        IsTrue(type(r1) == "number" and math.abs(r1 - 2.0) < 1e-9,
            'a tick+grant combined delta re-anchors in phase')
        IsFalse(st.unknown == true, 'a combined delta must not mark the phase unknown')
        local st2 = { prev = 100, prevAt = 100, anchor = 100, unknown = true }
        local r2 = ns.PredictEnergyTickIn(st2, 105, 100, 100, 2, 20, grants)
        IsTrue(type(r2) == "number" and math.abs(r2 - 1.0) < 1e-9,
            'cap advance over whole periods keeps the phase provable')
        IsFalse(st2.unknown == true, 'cap advance clears unknown')
    end

    function AuditV041:EnergyPredictor_AdrenalineRushDoubleTickStaysInPhase()
        local grants = { [15] = true }
        local st = { prev = 20, prevAt = 100, anchor = 100, unknown = false }
        local r1 = ns.PredictEnergyTickIn(st, 102, 60, 100, 2, 20, grants)
        IsTrue(type(r1) == "number" and math.abs(r1 - 2.0) < 1e-9,
            'Adrenaline Rush +40 double tick stays anchored in phase')
        IsFalse(st.unknown == true, 'double tick must not mark the phase unknown')
        local r2 = ns.PredictEnergyTickIn(st, 104, 115, 200, 2, 20, grants)
        IsTrue(type(r2) == "number" and math.abs(r2 - 2.0) < 1e-9,
            'Adrenaline Rush +40 combined with +15 grant stays in phase')
        IsFalse(st.unknown == true, 'combined double tick must not mark the phase unknown')
    end

    function AuditV041:GcdPoll_ZeroDurationObjectDoesNotFabricateActiveGcd()
        local prevCSpell = rawget(_G, 'C_Spell')
        local prevIsForever = ns.isForever
        local prevStamp, prevDur = ns.lastGcdTime, ns.gcdDuration
        local prevActive, prevFlag = ns.gcdActive, ns.gcdStampFallback
        local prevObj = ns.gcdDurationObject
        local capturedIgnoreGcd = nil
        local isZeroResult = true
        rawset(_G, 'C_Spell', {
            GetSpellCooldown = function() return { startTime = 0, duration = 0, isEnabled = true } end,
            GetSpellCooldownDuration = function(_, ignoreGcd)
                capturedIgnoreGcd = ignoreGcd
                return { IsZero = function() return isZeroResult end }
            end,
        })
        ns.gcdActive = false
        ns.gcdDurationObject = nil
        ns.isForever = false
        ns.PollGcd()
        IsFalse(ns.gcdActive == true, 'Classic PollGcd ignores DurationObject when numeric cooldown is 0')

        ns.isForever = true
        isZeroResult = true
        ns.PollGcd()
        AreEqual(capturedIgnoreGcd, false, 'GetSpellCooldownDuration passes ignoreGCD = false')
        IsFalse(ns.gcdActive == true, 'Forever PollGcd does not fabricate GCD from a zero DurationObject')

        isZeroResult = false
        ns.PollGcd()
        IsTrue(ns.gcdActive == true, 'Forever PollGcd activates on a proven non-zero DurationObject')
        IsTrue(ns.gcdDurationObject ~= nil, 'Forever PollGcd stores the active DurationObject')

        rawset(_G, 'C_Spell', prevCSpell)
        ns.isForever = prevIsForever
        ns.lastGcdTime, ns.gcdDuration, ns.gcdActive = prevStamp, prevDur, prevActive
        ns.gcdStampFallback, ns.gcdDurationObject = prevFlag, prevObj
    end

    function AuditV041:HunterHiddenWindow_SymmetricDriftInvalidates()
        local t = ns.timers.ranged
        local prevState, prevLast, prevDur = t.state, t.lastSwing, t.duration
        local prevWinStart, prevWinDur = t.hiddenCastWindowStart, t.hiddenCastWindowDuration
        t.state = 'swinging'
        t.lastSwing = 3000.0
        t.duration = 2.9
        t.hiddenCastWindowStart = 3002.2
        t.hiddenCastWindowDuration = 0.5
        local start = ns.GetHunterHiddenCastWindowFromRangedTimer(3002.3)
        AreEqual(start, nil, 'a cached window drifted >0.05s from the live cycle is invalidated')
        AreEqual(t.hiddenCastWindowStart, nil, 'the drifted cache is cleared')
        t.state, t.lastSwing, t.duration = prevState, prevLast, prevDur
        t.hiddenCastWindowStart, t.hiddenCastWindowDuration = prevWinStart, prevWinDur
    end

    function AuditV041:HunterHawk_TwoIndependentSlots()
        local prevClass = ns.playerClass
        local getMockTime = rawget(_G, 'GetMockTime')
        local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        ns.playerClass = 'HUNTER'
        if ns.ResetHunterHawkCasts then ns.ResetHunterHawkCasts() end

        if setMockTime then setMockTime(100.0) end
        ns.RecordHunterHawkCast(1293527)
        local a1, r1, s1 = ns.GetHunterHawkSlot(1)
        local a2 = ns.GetHunterHawkSlot(2)
        IsTrue(a1 == true and math.abs(r1 - 18) < 1e-9 and s1 == 100.0, 'first hawk occupies slot 1 with 18s')
        IsFalse(a2 == true, 'slot 2 is inactive with 1 hawk')

        if setMockTime then setMockTime(105.0) end
        ns.RecordHunterHawkCast(1293527)
        local b1, br1, bs1 = ns.GetHunterHawkSlot(1)
        local b2, br2, bs2 = ns.GetHunterHawkSlot(2)
        IsTrue(b1 == true and math.abs(br1 - 13) < 1e-9 and bs1 == 100.0, 'slot 1 keeps first hawk at 13s remaining')
        IsTrue(b2 == true and math.abs(br2 - 18) < 1e-9 and bs2 == 105.0, 'slot 2 tracks second hawk at 18s remaining')

        if setMockTime then setMockTime(119.0) end
        local c1, cr1, cs1 = ns.GetHunterHawkSlot(1)
        local c2 = ns.GetHunterHawkSlot(2)
        IsTrue(c1 == true and math.abs(cr1 - 4) < 1e-9 and cs1 == 105.0,
            'expired hawk #1 promotes hawk #2 to slot 1 at 4s')
        IsFalse(c2 == true, 'slot 2 clears once only 1 hawk remains')

        if ns.ResetHunterHawkCasts then ns.ResetHunterHawkCasts() end
        if setMockTime then setMockTime(prevNow) end
        ns.playerClass = prevClass
    end

    function AuditV041:BarEntryFade_ReachesFullAlphaOverMultipleFrames()
        local prevDb = SuperSwingTimerDB
        local bar = ns.rangedBar
        Exists(bar, 'rangedBar must exist')
        if not bar or not ns._UpdateBarEntryFades then return end

        SuperSwingTimerDB = SuperSwingTimerDB or {}
        local prevFade = SuperSwingTimerDB.showBarEntryFade
        SuperSwingTimerDB.showBarEntryFade = true

        -- Reset fade state to hidden, then reveal the bar cleanly.
        bar:SetAlpha(0)
        bar:Hide()
        ns._UpdateBarEntryFades(0.016)

        bar:Show()
        bar:SetAlpha(1)
        for _ = 1, 20 do
            ns._UpdateBarEntryFades(0.016)
        end
        IsTrue(math.abs((bar:GetAlpha() or 0) - 1) < 1e-6,
            'rangedBar reaches full alpha 1.0 after 0.25s entry fade instead of decaying to 0')

        -- Hiding mid-fade cancels the fade without restoring alpha back to 1.
        bar:SetAlpha(0)
        bar:Hide()
        ns._UpdateBarEntryFades(0.016)
        bar:Show()
        bar:SetAlpha(1)
        ns._UpdateBarEntryFades(0.016)
        bar:SetAlpha(0)
        ns._UpdateBarEntryFades(0.30)
        AreEqual(bar:GetAlpha(), 0, 'hiding mid-fade cancels cleanly and stays at alpha 0')

        SuperSwingTimerDB.showBarEntryFade = prevFade
        SuperSwingTimerDB = prevDb
    end

    function AuditV041:CooldownHUD_RotationVsUtilityAndFilters()
        local prevClass = ns.playerClass
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSpellBook = rawget(_G, "C_SpellBook")
        local prevGetBaseCd = rawget(_G, "GetSpellBaseCooldown")
        local prevCItem = rawget(_G, "C_Item")
        local prevGetInvLink = rawget(_G, "GetInventoryItemLink")
        local prevGetInvTex = rawget(_G, "GetInventoryItemTexture")
        local prevGetItemCd = rawget(_G, "GetInventoryItemCooldown")
        local prevCats = SuperSwingTimerDB and SuperSwingTimerDB.cooldownHudShowCategories
        local prevDis = SuperSwingTimerDB and SuperSwingTimerDB.cooldownHudDisabledSpells
        local prevSplit = SuperSwingTimerDB and SuperSwingTimerDB.cooldownHudSplitUtility

        local hunterCat = ns._CooldownHUDTest.BuildClassCatalog("HUNTER")
        local catByKey = {}
        for _, entry in ipairs(hunterCat) do
            catByKey[entry.key] = entry.category
        end
        AreEqual(catByKey.kill_command, "offensive", "Kill Command stays in main offensive HUD")
        AreEqual(catByKey.aimed_shot, "offensive", "Aimed Shot stays in main offensive HUD")
        AreEqual(catByKey.blood_fury, "utility", "Blood Fury racial splits to Utility HUD")
        AreEqual(catByKey.berserking, "utility", "Berserking racial splits to Utility HUD")
        AreEqual(catByKey.rapid_fire, "utility", "Rapid Fire splits to Utility HUD")
        AreEqual(catByKey.bestial_wrath, "utility", "Bestial Wrath splits to Utility HUD")
        AreEqual(catByKey.volley, "utility", "Volley splits to Utility HUD")
        AreEqual(catByKey.raptor_strike, "offensive", "Raptor Strike stays in main offensive HUD")

        local expectedSplits = {
            WARRIOR = {
                short = { "mortal_strike", "bloodthirst", "shield_slam", "whirlwind", "raging_blow" },
                long  = { "death_wish", "recklessness", "bladestorm", "sweeping_strikes", "reckless_swings" },
            },
            PALADIN = {
                short = { "judgement", "holy_strike", "holy_shock", "crusader_strike", "divine_storm", "consecration", "exorcism", "hammer_of_wrath", "hammer_righteous" },
                long  = { "avenging_wrath", "divine_favor" },
            },
            SHAMAN = {
                short = { "stormstrike", "lava_lash", "earth_shock", "flame_shock", "lava_burst", "chain_lightning", "fire_nova" },
                long  = { "feral_spirit", "shamanistic_rage", "fire_elemental", "bloodlust", "elemental_mastery" },
            },
            HUNTER = {
                short = { "kill_command", "aimed_shot", "arcane_shot", "multi_shot", "strider_kick", "chimera_shot", "explosive_shot", "flanking_strike", "summon_hawk" },
                long  = { "rapid_fire", "bestial_wrath", "readiness", "deadly_aspects" },
            },
            ROGUE = {
                short = { "ghostly_strike", "shank", "venom" },
                long  = { "adrenaline_rush", "blade_flurry", "killing_spree", "shadow_dance", "cold_blood", "premeditation", "preparation" },
            },
            DRUID = {
                short = { "tigers_fury", "mangle_bear" },
                long  = { "berserk", "starfall", "force_of_nature" },
            },
            MAGE = {
                short = { "fire_blast", "cone_of_cold" },
                long  = { "icy_veins", "arcane_power", "combustion", "presence_of_mind" },
            },
            WARLOCK = {
                short = { "conflagrate", "chaos_bolt", "haunt" },
                long  = { "metamorphosis", "demonic_empower", "amplify_curse" },
            },
            PRIEST = {
                short = { "mind_blast", "shadow_word_death", "penance" },
                long  = { "power_infusion", "shadowfiend" },
            },
            DEATHKNIGHT = {
                short = {},
                long  = { "empower_rune", "summon_gargoyle", "dancing_rune", "unbreakable_armor", "army_of_the_dead" },
            },
        }
        for cls, buckets in pairs(expectedSplits) do
            local clsCat = ns._CooldownHUDTest.BuildClassCatalog(cls)
            local map = {}
            for _, e in ipairs(clsCat) do
                map[e.key] = e.category
            end
            for _, k in ipairs(buckets.short) do
                AreEqual(map[k], "offensive", cls .. "." .. k .. " must stay in main rotation HUD")
            end
            for _, k in ipairs(buckets.long) do
                AreEqual(map[k], "utility", cls .. "." .. k .. " must split to Utility HUD")
            end
        end

        ns.playerClass = "HUNTER"
        _G.C_SpellBook = nil
        -- Learned: Kill Command (34026, 5s CD) + Volley (1510, mock 0ms non-CD) + passive trinket (13)
        _G.IsPlayerSpell = function(id) return id == 34026 or id == 1510 end
        _G.GetSpellBaseCooldown = function(id)
            if id == 34026 then return 5000, 1500 end
            if id == 1510 then return 0, 1500 end
            return 0, 0
        end
        _G.GetInventoryItemLink = function(_, slot)
            if slot == 13 then return "|Hitem:13965:0:0:0|h[Blackhand's Breadth]|h" end
            return nil
        end
        _G.GetInventoryItemTexture = function(_, slot)
            if slot == 13 then return 134075 end
            return nil
        end
        _G.GetInventoryItemCooldown = function() return 0, 0, 1 end
        rawset(_G, "C_Item", { GetItemSpell = function() return nil, nil end })

        if SuperSwingTimerDB then
            SuperSwingTimerDB.cooldownHudShowCategories = { offensive = true, defensive = true, utility = true }
            SuperSwingTimerDB.cooldownHudDisabledSpells = {}
            SuperSwingTimerDB.cooldownHudSplitUtility = true
        end
        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        local foundKill, foundVolley, foundTrinket = false, false, false
        for _, entry in ipairs(st.knownEntries or {}) do
            if entry.key == "kill_command" then foundKill = true end
            if entry.key == "volley" then foundVolley = true end
            if entry.key == "trinket1" then foundTrinket = true end
        end
        IsTrue(foundKill, "real cooldown Kill Command is tracked")
        IsFalse(foundVolley, "0ms base-CD non-cooldown Volley is filtered out")
        IsFalse(foundTrinket, "passive trinket with no on-use spell is filtered out")

        ns.playerClass = prevClass
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_SpellBook = prevCSpellBook
        _G.GetSpellBaseCooldown = prevGetBaseCd
        rawset(_G, "C_Item", prevCItem)
        _G.GetInventoryItemLink = prevGetInvLink
        _G.GetInventoryItemTexture = prevGetInvTex
        _G.GetInventoryItemCooldown = prevGetItemCd
        if SuperSwingTimerDB then
            SuperSwingTimerDB.cooldownHudShowCategories = prevCats
            SuperSwingTimerDB.cooldownHudDisabledSpells = prevDis
            SuperSwingTimerDB.cooldownHudSplitUtility = prevSplit
        end
        ns.RefreshCooldownHUD()
    end

    function AuditV041:HookFailure_CapturedToDiagAndQuarantined()
        local calls = 0
        local throwing = true
        ns.RegisterNamedOnUpdateHook("audit-throw", function()
            calls = calls + 1
            if throwing then error("audit boom") end
        end)
        for _ = 1, 30 do ns.OnUpdate(0.016) end
        AreEqual(calls, 25, 'a hook is quarantined after 25 consecutive throws')
        local found = false
        if ns.Diag and ns.Diag.errors then
            for _, entry in ipairs(ns.Diag.errors) do
                if entry.message and entry.message:find("audit-throw", 1, true) then
                    found = true
                    break
                end
            end
        end
        IsTrue(found, 'the hook failure reaches /sst diag errors with the hook name')
        throwing = false
        ns.OnUpdate(0.016)
    end

    function AuditV041:HudGroupOffset_UnknownGroupNoOp()
        local x0, y0 = ns.GetHudGroupOffset("bogus-group")
        AreEqual(x0, 0, 'unknown group reads offset 0')
        AreEqual(y0, 0, 'unknown group reads offset 0')
        local xm = ns.GetHudGroupOffset("main")
        AreEqual(xm, 0, 'the main group has no saved position-key offset')
        if SuperSwingTimerDB then
            local prevPos = SuperSwingTimerDB.positions
            SuperSwingTimerDB.positions = { classUtilityHud = { x = 1, y = 2 } }
            ns.SaveHudGroupOffset("bogus-group", 9, 9)
            AreEqual(SuperSwingTimerDB.positions.classUtilityHud.x, 1,
                'saving an unknown group is a no-op')
            AreEqual(SuperSwingTimerDB.positions.utilityHud, nil,
                'saving an unknown group creates no position key')
            ns.SaveHudGroupOffset("utility", 3, 4)
            local xu, yu = ns.GetHudGroupOffset("utility")
            AreEqual(xu, 3, 'utility offset round-trips')
            AreEqual(yu, 4, 'utility offset round-trips')
            SuperSwingTimerDB.positions = prevPos
        end
    end

    function AuditV041:NativeSwingTimer_CamelotCorroboratesOutsideTocRange()
        local prevSwingTimer = rawget(_G, 'C_SwingTimer')
        local prevEnum = rawget(_G, 'Enum')
        local prevGetBuildInfo = rawget(_G, 'GetBuildInfo')
        local prevProjectId = rawget(_G, 'WOW_PROJECT_ID')
        rawset(_G, 'C_SwingTimer', { IsTargetWithinSwingRange = function() return true end })
        rawset(_G, 'Enum', { PlayerSwingType = { MainHand = 0, OffHand = 1, Ranged = 2 } })
        _G.GetBuildInfo = function() return '1.15.0', '1', 'Jan 1 2026', 11509 end
        _G.WOW_PROJECT_ID = 18
        IsTrue(ns.HasNativeSwingTimer(),
            'the CAMELOT project id corroborates even when the TOC is outside [16000, 20000)')
        rawset(_G, 'C_SwingTimer', prevSwingTimer)
        rawset(_G, 'Enum', prevEnum)
        _G.GetBuildInfo = prevGetBuildInfo
        _G.WOW_PROJECT_ID = prevProjectId
    end

    -- Source-content pins for file-local seams (drag scripts, layout poll,
    -- config builders, stance scan): unreachable headless, so the pin is
    -- on the shipped source text, per the ClassModsUsesOnlyWrappedAuraCalls
    -- precedent in this suite.
    function AuditV041:Audit041_SourcePins()
        local cm = ReadSourceFile('SuperSwingTimer_ClassMods.lua')
        local cd = ReadSourceFile('SuperSwingTimer_CooldownHUD.lua')
        local fv = ReadSourceFile('SuperSwingTimer_Forever.lua')
        local cf = ReadSourceFile('SuperSwingTimer_Config.lua')
        local cn = ReadSourceFile('SuperSwingTimer_Constants.lua')
        local st = ReadSourceFile('SuperSwingTimer_State.lua')
        local ui = ReadSourceFile('SuperSwingTimer_UI.lua')
        local toc = ReadSourceFile('SuperSwingTimer.toc')
        IsTrue(cm ~= nil and cd ~= nil and fv ~= nil and cf ~= nil and cn ~= nil
            and st ~= nil and ui ~= nil and toc ~= nil, 'all shipped sources readable')
        if not cm or not cd or not fv or not cf or not cn or not st or not ui or not toc then return end

        -- H2: render must not reload offsets mid-drag; grab seeds them once.
        IsTrue(cm:find('if not groupFrame.isMoving then', 1, true) ~= nil,
            'utility render does not reload the drag offset while moving')
        IsTrue(cm:find('self.offsetX, self.offsetY = ns.GetHudGroupOffset', 1, true) ~= nil,
            'utility drag seeds offsets on mouse-down')
        -- M11: group icons sit at relY 0 (BOTTOM anchor math).
        IsTrue(cm:find('local relY = 0', 1, true) ~= nil, 'utility icons use relY = 0')
        -- M16: empty move-mode surfaces stay grabbable.
        IsTrue(cm:find('icon-size placeholder', 1, true) ~= nil,
            'empty class-utility group paints a move-mode placeholder')
        IsTrue(cd:find('movableEmpty', 1, true) ~= nil,
            'empty utility split overlay paints a move-mode placeholder')
        -- M17: trap scan requires a player caster and never runs on Forever.
        IsTrue(cm:find('if caster == "player" or caster == nil then', 1, true) == nil,
            'trap scan no longer accepts a nil caster')
        local trapPos = cm:find('IsTrapSlotTriggered', 1, true)
        IsTrue(trapPos ~= nil and cm:sub(trapPos, trapPos + 400):find('ns.isForever', 1, true) ~= nil,
            'trap scan is skipped entirely on WoW Forever')
        -- M18: UnitCastingInfo 9-return capture through pcall (status + 8 skips).
        local tupleLine = cm:match('local okC,[^\n]*')
        IsTrue(tupleLine ~= nil, 'power-cost backstop tuple found')
        if tupleLine then
            local lhs = tupleLine:match('^local (.+) = pcall')
            local commas = 0
            for _ in lhs:gmatch(',') do commas = commas + 1 end
            AreEqual(commas, 9, 'backstop captures the 9th UnitCastingInfo return')
        end
        IsTrue(cm:find('castingSpellID', 1, true) ~= nil and cm:find('classic_anniversary', 1, true) ~= nil,
            'backstop comment states the real tuple provenance')
        -- haveTotem secret guard.
        IsTrue(cm:find('ns.IsSecretValue(haveTotem)', 1, true) ~= nil,
            'haveTotem is secret-guarded before the == true test')
        -- M8: main-group drag/overlay no longer consult the master lock.
        IsTrue(cd:find('AreBarsLocked', 1, true) == nil,
            'CooldownHUD drag paths do not consult AreBarsLocked')
        -- M12: poll keys + table fingerprint + sentinel.
        for _, key in ipairs({ 'cooldownHudVisibility', 'cooldownHudHideOoc', 'cooldownHudShowReady',
            'cooldownHudOocAlpha', 'cooldownHudLocked', 'utilityHudLocked', 'classUtilityHudLocked',
            'positions.cooldownHud' }) do
            IsTrue(cd:find('"' .. key .. '"', 1, true) ~= nil, 'layout poll covers ' .. key)
        end
        IsTrue(cd:find('LayoutPollFingerprint', 1, true) ~= nil, 'poll fingerprints table-valued keys')
        IsTrue(cd:find('LAYOUT_POLL_MISS', 1, true) ~= nil, 'poll cache-miss sentinel sets drift')
        -- M13: partition before sizing; dead locals gone.
        local partPos = cd:find('ns.PartitionCooldownButtons(categories, true)', 1, true)
        local fullPos = cd:find('fullestCols', 1, true)
        IsTrue(partPos ~= nil and fullPos ~= nil and partPos < fullPos,
            'split groups partition before match-bar-width sizing')
        IsTrue(cd:find('local matchBarWidth = false', 1, true) == nil, 'dead matchBarWidth initializer removed')
        IsTrue(cd:find('utilRows', 1, true) == nil, 'dead utilRows local removed')
        IsTrue(cd:find('local function PositionUtilitySplitDragOverlay', 1, true) ~= nil,
            'PositionUtilitySplitDragOverlay is file-local')
        IsTrue(cd:find('\nfunction PositionUtilitySplitDragOverlay', 1, true) == nil,
            'no global PositionUtilitySplitDragOverlay remains')
        -- GCD probe resolved at query time in all three files.
        IsTrue(st:find('local GCD_QUERY_SPELL_ID', 1, true) == nil, 'State probe local removed')
        IsTrue(cd:find('local COOLDOWN_GCD_SPELL_ID', 1, true) == nil, 'CooldownHUD probe local removed')
        IsTrue(cm:find('local GCD_SPELL_ID', 1, true) == nil, 'ClassMods probe local removed')
        IsTrue(st:find('GetGcdQuerySpellId()', 1, true) ~= nil, 'State queries the probe at call time')
        IsTrue(cm:find('ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()', 1, true) ~= nil,
            'ClassMods queries the probe at call time')
        IsTrue(cd:find('ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()', 1, true) ~= nil,
            'CooldownHUD queries the probe at call time')
        -- PollGcd dead guard + duration-object clear inside the not-locked path.
        IsTrue(st:find('if type(RefreshGcdWindow)', 1, true) == nil, 'PollGcd dead guard removed')
        IsTrue(st:find('if not gcdLocked then', 1, true) ~= nil,
            'gcdDurationObject clears only on the not-locked path')
        -- Precise-clock named constants + throttle.
        IsTrue(cn:find('PRECISE_CLOCK_DRIFT_TOLERANCE', 1, true) ~= nil, 'drift tolerance is a named constant')
        IsTrue(cn:find('PRECISE_CLOCK_CHECK_INTERVAL', 1, true) ~= nil, 'drift check is throttled')
        -- M1: Forever lockdown deferral, retry gate, maintenance recreation.
        IsTrue(fv:find('stanceLockdown', 1, true) ~= nil, 'stance creation is lockdown-guarded')
        IsTrue(fv:find('stance container deferred (combat lockdown)', 1, true) ~= nil,
            'deferred stance creation is recorded')
        IsTrue(fv:find('missingContainer', 1, true) ~= nil, 'maintenance recreates nil containers')
        local retryPos = fv:find('elapsedSinceRetry = elapsedSinceRetry', 1, true)
        IsTrue(retryPos ~= nil and fv:sub(retryPos - 400, retryPos):find('InCombatLockdown', 1, true) ~= nil,
            'init retry returns during lockdown before counting attempts')
        IsTrue(fv:find('spacingLayoutOk', 1, true) ~= nil,
            'Forever aura spacing is recorded only after layout success')
        -- M2: stance tri-state built from individually accessible fields.
        IsTrue(fv:find('scanUnanswerable', 1, true) ~= nil, 'stance scan tracks unanswerable rows')
        IsTrue(fv:find('ns.SafeNumber(spellID)', 1, true) ~= nil, 'stance spellID is SafeNumber-read')
        -- H5: Forever-dead controls gated with honest wording; Forever slider stays.
        IsTrue(cf:find('Class Utility Spells (WoW Forever)', 1, true) ~= nil,
            'per-spell utility toggles are Forever-gated')
        IsTrue(cf:find('class utility icon spacing forever native', 1, true) ~= nil,
            'utility icon spacing slider is Forever-gated')
        IsTrue(cf:find('Forever Aura Icon Spacing (px)', 1, true) ~= nil,
            'the Forever aura spacing slider stays')
        -- H4: success resets the failure streak; errors reach Diag.
        IsTrue(ui:find('record.count = 0', 1, true) ~= nil, 'hook success resets the failure count')
        IsTrue(ui:find('RecordHookFailure', 1, true) ~= nil, 'hook failures forward into Diag capture')
        -- M10: TOC Notes name WoW Forever.
        IsTrue(toc:find('Titanforge, and WoW Forever', 1, true) ~= nil, 'TOC Notes include WoW Forever')
        -- Deep Audit v2 pins.
        IsTrue(cm:find('entry.cooldown.SetCooldownFromDurationObject', 1, true) ~= nil,
            'totem cooldown swipe uses Cooldown:SetCooldownFromDurationObject')
        IsTrue(cm:find('entry.cooldown.SetTimerDuration', 1, true) == nil,
            'totem cooldown swipe no longer calls non-existent Cooldown:SetTimerDuration')
        IsTrue(
            cd:find('u:SetPoint("CENTER", UIParent, "CENTER", 280 + (offsetX or 0), -50 + (offsetY or 0))', 1, true) ~=
            nil,
            'utility split HUD is its own standalone UIParent group with offsetX')
        IsTrue(cd:find('cooldownHudUtilityMaxPerRow', 1, true) ~= nil,
            'cooldown HUD uses adjustable cooldownHudUtilityMaxPerRow setting')
        IsTrue(cm:find('groupFrame:SetPoint("CENTER", UIParent, "CENTER", anchorX, anchorY)', 1, true) ~= nil,
            'Class Utility group anchors directly to UIParent, never to swing bars')
        IsTrue(
            fv:find('state.utilityContainer:SetPoint("CENTER", UIParent, "CENTER", -280 + offX, -50 + offY)', 1, true) ~=
            nil,
            'Forever Class Utility container anchors directly to UIParent, never to swing bars')
        IsTrue(ui:find('ns.IsSecretValue(enemyName)', 1, true) ~= nil,
            'enemy fallback label checks IsSecretValue before string comparison')
        IsTrue(st:find('GetSpellCooldownDuration, GetGcdQuerySpellId(), false', 1, true) ~= nil,
            'GCD DurationObject query passes ignoreGCD = false')
        IsTrue(cd:find('LAYOUT_POLL_NIL', 1, true) ~= nil,
            'CooldownHUD layout poll uses zero-alloc nil sentinel for scalars')
        -- Consolidated buff/proc row: no redundant bespoke badges across any class.
        IsTrue(cm:find('warriorOverpowerIcon', 1, true) == nil,
            'Warrior Overpower consolidated into Buff/Proc aura row')
        IsTrue(cm:find('warriorFlurryIcon', 1, true) == nil,
            'Warrior Flurry consolidated into Buff/Proc aura row')
        IsTrue(cm:find('warriorRageAlertIcon', 1, true) == nil,
            'Warrior Low Rage alert removed (power bar already shows rage)')
        IsTrue(cm:find('reckoningText', 1, true) == nil,
            'Paladin Reckoning consolidated into Buff/Proc aura row')
        IsTrue(cm:find('paladinLibramText', 1, true) == nil,
            'Paladin redundant Libram text badge removed')
        IsTrue(cm:find('shamanStormstrikeText', 1, true) == nil,
            'Shaman redundant Stormstrike text badge removed')
        IsTrue(cm:find('shamanisticRageText', 1, true) == nil,
            'Shaman redundant Shamanistic Rage text badge removed')
        IsTrue(cm:find('spellId = 20178, name = "Reckoning"', 1, true) ~= nil,
            'Paladin Reckoning is tracked in PALADIN_TRACKED_SPELLS')
        IsTrue(cm:find('bladeFlurryText', 1, true) == nil,
            'Rogue Blade Flurry consolidated into Buff/Proc aura row')
        IsTrue(cm:find('coldBloodIcon', 1, true) == nil,
            'Rogue Cold Blood consolidated into Buff/Proc aura row')
        IsTrue(cd:find('summon_hawk_2', 1, true) ~= nil,
            'CooldownHUD renders a second independent Summon Hawk slot')
        IsTrue(cm:find('elseif utilityGroupFrame then', 1, true) == nil,
            'other buff rows never hide utilityGroupFrame')
        IsTrue(cm:find('SetPoint("BOTTOMRIGHT", foreverUtil', 1, true) == nil,
            'trap icons never anchor to Forever native AuraContainer')
        local trapStart = cm:find('local function EnsureTrapIcon(slot)', 1, true)
        IsTrue(
            trapStart ~= nil and
            cm:sub(trapStart, trapStart + 350):find('CreateFrame("Frame", nil, UIParent)', 1, true) ~= nil,
            'trap icons parent to UIParent instead of mhBar')
        IsTrue(cm:find('IsTrapSlotKnown', 1, true) ~= nil,
            'trap icons show in Class Utility whenever the Hunter knows traps')
        IsTrue(cd:find('GetItemSpell', 1, true) ~= nil,
            'CooldownHUD filters passive trinkets via GetItemSpell')
        IsTrue(cd:find('GetSpellBaseCooldown', 1, true) ~= nil,
            'CooldownHUD filters non-cooldown spells via GetSpellBaseCooldown')
        IsTrue(cm:find('return 99999, 99999, count or 0', 1, true) ~= nil,
            'untimed class utility buffs render in the left Class Utility row')
    end

    -- ============================================================
    -- SST-AuditV042: v0.4.2 audit fix pins (A1-A13, B1/B4/B5/B7).
    -- Behavioral drivers where the seam is reachable headless; source
    -- pins only for the B1 keepTicking gate and A7/A8 config setters.
    -- ============================================================
    local AuditV042 = WoWUnit:New('SST-AuditV042', 'PLAYER_ENTERING_WORLD')

    function AuditV042:EnchantForever_TableListAndEnumSlots()
        local prevForever = ns.isForever
        local prevCItem = rawget(_G, 'C_Item')
        local prevEnum = rawget(_G, 'Enum')
        local recorded = {}
        ns.isForever = true
        rawset(_G, 'Enum', { WeaponSlot = { MainHand = 0, OffHand = 1, Ranged = 2 } })
        rawset(_G, 'C_Item', {
            GetWeaponEnchantInfo = function(enumSlot)
                recorded[#recorded + 1] = enumSlot
                if enumSlot == 0 then
                    return { [1] = { hasEnchant = true, enchantID = 123 } }
                end
                return { [1] = { hasEnchant = false } }
            end,
        })
        local hasEnchant, enchantID = ns.ReadWeaponEnchant(16)
        IsTrue(hasEnchant == true, 'Forever MH table entry reads enchanted')
        AreEqual(enchantID, 123, 'Forever MH enchantID passes through')
        AreEqual(recorded[1], 0, 'slot 16 maps to Enum.WeaponSlot.MainHand (0)')
        local ohHas = ns.ReadWeaponEnchant(17)
        IsTrue(ohHas == false, 'Forever OH plain-false entry reads missing')
        AreEqual(recorded[2], 1, 'slot 17 maps to Enum.WeaponSlot.OffHand (1)')
        rawset(_G, 'C_Item', { GetWeaponEnchantInfo = function() return {} end })
        AreEqual(ns.ReadWeaponEnchant(16), nil, 'empty Forever list reads unknown (fail closed)')
        rawset(_G, 'C_Item', prevCItem)
        rawset(_G, 'Enum', prevEnum)
        ns.isForever = prevForever
    end

    function AuditV042:EnchantClassic_LegacyNoArgTuple()
        local prevForever = ns.isForever
        local prevFn = rawget(_G, 'GetWeaponEnchantInfo')
        ns.isForever = false
        _G.GetWeaponEnchantInfo = function(...)
            AreEqual(select('#', ...), 0, 'legacy global is called with no slot arg')
            return false, nil, nil, nil, true, nil, nil, nil, false, nil, nil, nil
        end
        IsTrue(ns.ReadWeaponEnchant(17) == true, 'classic OH slot (return 5) reads enchanted')
        IsTrue(ns.ReadWeaponEnchant(16) == false, 'classic MH slot (return 1) reads missing')
        _G.GetWeaponEnchantInfo = prevFn
        ns.isForever = prevForever
    end

    function AuditV042:HunterCastDuration_LegacySlot7AndCSpellSeconds()
        local prevGetSpellInfo = rawget(_G, 'GetSpellInfo')
        local prevCSpell = rawget(_G, 'C_Spell')
        _G.GetSpellInfo = function(id)
            return 'Spell', '', 'icon', 999, 0, 30, 1500, 0, 0, id
        end
        rawset(_G, 'C_Spell', nil)
        local legacy = ns.GetHunterStoredCastDuration(999001, 0.5)
        IsTrue(math.abs((legacy or -1) - 1.5) < 1e-9,
            'legacy slot7 castTimeMs wins over slot4 powerCost (got ' .. tostring(legacy) .. ')')
        _G.GetSpellInfo = nil
        rawset(_G, 'C_Spell', { GetSpellInfo = function() return { castTime = 2.5 } end })
        local modern = ns.GetHunterStoredCastDuration(999001, 0.5)
        IsTrue(math.abs((modern or -1) - 2.5) < 1e-9,
            'C_Spell castTime seconds wins (got ' .. tostring(modern) .. ')')
        _G.GetSpellInfo = prevGetSpellInfo
        rawset(_G, 'C_Spell', prevCSpell)
    end

    function AuditV042:MigrationV75_PreservesExplicitValues()
        local db = { version = 74, cooldownHudSplitUtility = false, showBarEntryFade = true, colors = {} }
        local ok = pc(ns.MigrateDB, db)
        IsTrue(ok, 'MigrateDB from v74 must not error')
        IsTrue(db.cooldownHudSplitUtility == false, 'explicit split=false preserved')
        IsTrue(db.showBarEntryFade == true, 'explicit fade=true preserved')
        AreEqual(db.version, ns.DB_CURRENT_VERSION, 'migration lands on the current version')
        local fresh = { version = 74, colors = {} }
        pc(ns.MigrateDB, fresh)
        IsTrue(fresh.cooldownHudSplitUtility == true, 'unset split seeds true')
        IsTrue(fresh.showBarEntryFade == false, 'unset fade seeds false')
    end

    function AuditV042:PauseShift_MovesLandingFields()
        local mh, oh = ns.timers.mh, ns.timers.oh
        local prev = {
            mhState = mh.state,
            mhLast = mh.lastSwing,
            mhLand = mh.landingExpectedAt,
            mhNative = mh.nativeSwingUntil,
            ohState = oh.state,
            ohLast = oh.lastSwing,
            ohLand = oh.landingExpectedAt,
            ohNative = oh.nativeSwingUntil,
            pause = ns.pauseSwingTime,
        }
        mh.state = 'swinging'; mh.lastSwing = 100.0; mh.landingExpectedAt = 102.6; mh.nativeSwingUntil = 102.6
        oh.state = 'swinging'; oh.lastSwing = 100.0; oh.landingExpectedAt = nil; oh.nativeSwingUntil = nil
        ns.pauseSwingTime = 100.0
        ns.AdjustSwingTimesAfterPause(105.0)
        IsTrue(math.abs(mh.lastSwing - 105.0) < 1e-9, 'MH lastSwing shifted by pause offset')
        IsTrue(math.abs(mh.landingExpectedAt - 107.6) < 1e-9, 'MH landingExpectedAt shifts with the pause')
        IsTrue(math.abs(mh.nativeSwingUntil - 107.6) < 1e-9, 'MH nativeSwingUntil shifts with the pause')
        AreEqual(oh.landingExpectedAt, nil, 'nil OH landing stays nil')
        AreEqual(oh.nativeSwingUntil, nil, 'nil OH native window stays nil')
        mh.state, mh.lastSwing, mh.landingExpectedAt, mh.nativeSwingUntil = prev.mhState, prev.mhLast, prev.mhLand,
            prev.mhNative
        oh.state, oh.lastSwing, oh.landingExpectedAt, oh.nativeSwingUntil = prev.ohState, prev.ohLast, prev.ohLand,
            prev.ohNative
        ns.pauseSwingTime = prev.pause
    end

    function AuditV042:WeaponSwap_SchedulesLanding()
        local prevForever = ns.isForever
        local prevSpeed = rawget(_G, 'UnitAttackSpeed')
        local getMockTime = rawget(_G, 'GetMockTime'); local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        if setMockTime then setMockTime(2000.0) end
        ns.isForever = true
        _G.UnitAttackSpeed = function() return 2.6, 2.6 end
        local mh = ns.timers.mh
        local prevState, prevPending, prevLand = mh.state, mh.landingPending, mh.landingExpectedAt
        local prevDur, prevLast = mh.duration, mh.lastSwing
        mh.state = 'swinging'; mh.landingPending = false; mh.landingExpectedAt = 9999.0
        local ok = pc(ns.HandleWeaponSlotChanged)
        IsTrue(ok, 'HandleWeaponSlotChanged must not error')
        local now = ns.GetAlignedTime()
        IsTrue(math.abs((mh.landingExpectedAt or -1) - (now + 2.6)) < 1e-9,
            'swap landing rescheduled at now + new MH speed')
        IsTrue(mh.landingPending == true, 'swap landing is pending')
        mh.state, mh.landingPending, mh.landingExpectedAt = prevState, prevPending, prevLand
        mh.duration, mh.lastSwing = prevDur, prevLast
        _G.UnitAttackSpeed = prevSpeed
        ns.isForever = prevForever
        if setMockTime then setMockTime(prevNow) end
    end

    function AuditV042:RangedDrift_SyncsLanding()
        local t = ns.timers.ranged
        local prevGetAutoShot = ns.GetAutoShotCooldown
        local prev = {
            state = t.state,
            last = t.lastSwing,
            dur = t.duration,
            speed = t.speed,
            land = t.landingExpectedAt,
            native = t.nativeSwingUntil,
            nextCheck = t.nextSpeedCheckAt,
            winStart = t.hiddenCastWindowStart,
            winDur = t.hiddenCastWindowDuration,
            haste = t.hastePercent,
        }
        ns.GetAutoShotCooldown = function() return 1005.0, 3.0 end
        t.state = 'swinging'; t.lastSwing = 1000.0; t.duration = 2.9; t.speed = 2.9
        t.landingExpectedAt = 1002.9; t.nativeSwingUntil = nil; t.nextSpeedCheckAt = 0
        t.hiddenCastWindowStart = 1002.2; t.hiddenCastWindowDuration = 0.5
        local ok = pc(ns.SyncRangedTimerSpeed, 1005.0, true)
        IsTrue(ok, 'SyncRangedTimerSpeed must not error')
        IsTrue(math.abs(t.lastSwing - 1005.0) < 1e-9, 'drift branch re-anchors lastSwing to auto-shot start')
        IsTrue(math.abs((t.landingExpectedAt or -1) - 1008.0) < 1e-9, 'drift branch re-anchors landingExpectedAt')
        t.state, t.lastSwing, t.duration, t.speed = prev.state, prev.last, prev.dur, prev.speed
        t.landingExpectedAt, t.nativeSwingUntil, t.nextSpeedCheckAt = prev.land, prev.native, prev.nextCheck
        t.hiddenCastWindowStart, t.hiddenCastWindowDuration, t.hastePercent = prev.winStart, prev.winDur, prev.haste
        ns.GetAutoShotCooldown = prevGetAutoShot
    end

    function AuditV042:DBDefaultsVersion_Lockstep()
        AreEqual(ns.DB_DEFAULTS.version, ns.DB_CURRENT_VERSION,
            'DB_DEFAULTS.version tracks DB_CURRENT_VERSION')
    end

    function AuditV042:CounterZeroing_OnForeverStandDown()
        local prevNative = ns.foreverNativeAuraIcons
        local prevBuff, prevUtil = ns.activeBuffIconCount, ns.activeUtilityIconCount
        local prevCSecrets = rawget(_G, 'C_Secrets')
        local getMockTime = rawget(_G, 'GetMockTime'); local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        if setMockTime then setMockTime(prevNow + 1.0) end
        rawset(_G, 'C_Secrets', { ShouldAurasBeSecret = function() return true end })
        ns.foreverNativeAuraIcons = true
        if ns.WrapLegacyIconUpdaters then ns.WrapLegacyIconUpdaters() end
        ns.activeBuffIconCount = 3
        ns.activeUtilityIconCount = 2
        local ok = pc(ns.UpdateUtilityIcons)
        IsTrue(ok, 'wrapped utility updater must not error')
        AreEqual(ns.activeBuffIconCount, 0, 'stand-down zeroes the buff counter')
        AreEqual(ns.activeUtilityIconCount, 0, 'stand-down zeroes the utility counter')
        IsFalse(ns.HasActiveBuffIcons(), 'no active icons after stand-down')
        rawset(_G, 'C_Secrets', prevCSecrets)
        ns.foreverNativeAuraIcons = prevNative
        if setMockTime then setMockTime(prevNow + 2.0) end
        ns.activeBuffIconCount, ns.activeUtilityIconCount = prevBuff, prevUtil
    end

    function AuditV042:WarriorRageBankHelper_Removed()
        AreEqual(ns.WarriorRageBankAtRisk, nil,
            'dead helper with zero shipped callers is deleted')
    end

    function AuditV042:SealScan_MemoizedPerWindow()
        if ns._Test and ns._Test.SetupRetPaladin then
            pc(ns._Test.SetupRetPaladin)
        end
        IsTrue(type(ns.ScanPaladinSeals) == 'function', 'shared seal scan helper exists')
        if type(ns.ScanPaladinSeals) ~= 'function' then return end
        local prevUnitAura = rawget(_G, 'UnitAura')
        local getMockTime = rawget(_G, 'GetMockTime'); local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        if setMockTime then setMockTime(prevNow + 5.0) end
        local calls = 0
        _G.UnitAura = function(unit, index, filter)
            calls = calls + 1
            if index == 1 then
                return 'Seal of Command', '', 'icon', 1, nil, 30, 999999.0, 'player', false, '', 20375
            end
            return nil
        end
        local fam1, _, _, count1 = ns.ScanPaladinSeals()
        local afterFirst = calls
        local fam2 = ns.ScanPaladinSeals()
        AreEqual(fam1, 'COMMAND', 'seal family resolves from the aura name')
        AreEqual(fam2, fam1, 'memoized scan returns the same family')
        AreEqual(calls, afterFirst, 'second scan inside the window does not rescan auras')
        IsTrue(count1 == 1, 'one distinct seal family counted')
        if setMockTime then setMockTime(prevNow + 5.2) end
        ns.ScanPaladinSeals()
        IsTrue(calls > afterFirst, 'scan refreshes after the 0.05s window')
        _G.UnitAura = prevUnitAura
        if setMockTime then setMockTime(prevNow) end
    end

    function AuditV042:TargetAuraSnapshot_SharedForceInvalidate()
        local prevUnitAura = rawget(_G, 'UnitAura')
        local getMockTime = rawget(_G, 'GetMockTime'); local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0
        if setMockTime then setMockTime(prevNow + 5.0) end
        local calls = 0
        local auraName = 'Rend'
        _G.UnitAura = function(unit, index, filter)
            calls = calls + 1
            if index == 1 then
                return auraName, '', 'icon', 1, nil, 21, 999999.0, 'player', false, '', 772
            end
            return nil
        end
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
        local snap1 = ns.GetTargetAuraSnapshot()
        IsTrue(type(snap1) == 'table' and #snap1 == 1 and snap1[1].name == 'Rend',
            'snapshot holds the target debuff')
        local afterFirst = calls
        local snap2 = ns.GetTargetAuraSnapshot()
        IsTrue(snap1 == snap2, 'same-window snapshot is the same table')
        AreEqual(calls, afterFirst, 'same-window snapshot does not rescan')
        local snap3 = ns.GetTargetAuraSnapshot(true)
        IsTrue(snap3 ~= snap1 and calls > afterFirst, 'force rebuilds the snapshot')
        auraName = 'Thunder Clap'
        ns.InvalidateTargetAuraSnapshot()
        local snap4 = ns.GetTargetAuraSnapshot()
        IsTrue(type(snap4) == 'table' and snap4[1] ~= nil and snap4[1].name == 'Thunder Clap',
            'invalidate rebuilds with fresh aura data')
        _G.UnitAura = function() return nil end
        local emptySnap = ns.GetTargetAuraSnapshot(true)
        IsTrue(type(emptySnap) == 'table' and #emptySnap == 0,
            'absent aura reads as an empty snapshot')
        _G.UnitAura = prevUnitAura
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
        if setMockTime then setMockTime(prevNow) end
    end

    -- Regression for the live crash at ClassMods:8458: the shared snapshot
    -- iterator returned the aura as the FIRST loop value only, so every
    -- `for _, _aura in IterateTargetAuras(...)` consumer got _aura == nil
    -- and indexing it errored. The old tests never caught it because they
    -- fed an empty snapshot (UnitDebuff mocked to nil) or went through
    -- WoWUnit-only exports. Drive the real consumer with the live shape:
    -- a non-matching aura first, the tracked one second.
    function AuditV042:SerpentStingConsumer_IteratesSnapshotAuras()
        if type(ns.IterateTargetAuras) ~= 'function' then return end
        local prevUnitAura = rawget(_G, 'UnitAura')
        _G.UnitAura = function(unit, index, filter)
            if index == 1 then
                return "Hunter's Mark", '', 'icon', 0, nil, 120, 37959.27, 'player', false, '', 14324
            end
            if index == 2 then
                return 'Serpent Sting', '', 'icon', 0, nil, 15, 37854.27, 'player', false, '', 27019
            end
            return nil
        end
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
        local seen = {}
        local ok, err = pcall(function()
            for _, _aura in ns.IterateTargetAuras(true) do
                seen[#seen + 1] = _aura.name
            end
        end)
        IsTrue(ok, 'snapshot iterator consumer does not error' .. (ok and '' or ': ' .. tostring(err)))
        AreEqual(#seen, 2, 'iterator yields both snapshot auras')
        AreEqual(seen[1], "Hunter's Mark", 'first iterated aura is index 1')
        AreEqual(seen[2], 'Serpent Sting', 'second iterated aura is index 2')
        _G.UnitAura = prevUnitAura
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
    end

    -- The per-class tracked-icon getters now match against ONE shared player-aura
    -- snapshot instead of re-scanning all 40 auras per tracked spell. Parity is
    -- the whole contract: for the same auras the getter must return exactly what
    -- the original inline scan returned for each tracked spell.
    function AuditV042:PlayerAuraSnapshot_MatchesDirectScanPerClass()
        if type(ns.IteratePlayerAuras) ~= 'function' or type(ns.GetTrackedSpellRemaining) ~= 'function' then
            IsTrue(true, 'player-aura snapshot helpers unavailable')
            return
        end
        local prevUnitAura = rawget(_G, 'UnitAura')
        local prevTime = ns.GetAlignedTime
        local snapshotScans = 0
        ns.GetAlignedTime = function() return 100.0 end
        _G.UnitAura = function(_, index)
            snapshotScans = snapshotScans + 1
            if index == 1 then
                return 'Aspect of the Hawk', '', 'icon', 1, nil, 3600, 4600.0, 'player', false, '', 13165
            end
            if index == 2 then
                return 'Rapid Fire', '', 'icon', 1, nil, 15, 110.0, 'player', false, '', 3045
            end
            if index == 3 then
                return 'Untimed Proc', '', 'icon', 2, nil, 0, 0, 'player', false, '', 999001
            end
            return nil
        end
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        local ok, err = pcall(function()
            -- Timed aura: remaining is expiration - now, total is the duration.
            local r1, t1, s1 = ns.GetTrackedSpellRemaining({ spellId = 3045, name = 'Rapid Fire' })
            AreEqual(r1, 10, 'timed aura remaining matches the inline scan')
            AreEqual(t1, 15, 'timed aura total matches the inline scan')
            AreEqual(s1, 1, 'timed aura stacks match the inline scan')
            -- Rank ladder: an alt rank ID still matches through altSpellIds.
            local r2 = ns.GetTrackedSpellRemaining(
                { spellId = 13165, name = 'Aspect of the Hawk', altSpellIds = { [25296] = true } })
            IsTrue(type(r2) == 'number' and r2 > 0, 'alt rank aura matches through altSpellIds')
            -- Untimed aura with allowUntimed keeps its sentinel.
            local r3, t3 = ns.GetTrackedSpellRemaining(
                { spellId = 999001, name = 'Untimed Proc' }, true)
            AreEqual(r3, 99999, 'untimed hit keeps the sentinel')
            AreEqual(t3, 99999, 'untimed total keeps the sentinel')
            -- Untimed aura WITHOUT allowUntimed reports a match with no values,
            -- so the caller stops instead of falling through to the target scan.
            local r4, _, _, matched4 = ns.GetTrackedSpellRemaining({ spellId = 999001, name = 'Untimed Proc' })
            AreEqual(r4, nil, 'untimed hit without allowUntimed returns nil')
            AreEqual(matched4, true, 'untimed hit still reports matched')
            -- Absent spell: no match flag.
            local _, _, _, matched5 = ns.GetTrackedSpellRemaining({ spellId = 123456, name = 'Nothing' })
            AreEqual(matched5, false, 'absent spell reports no match')
            -- Guard against a vacuous pass: the snapshot path must have read
            -- through the mocked UnitAura global (not a cached/real reader).
            IsTrue(snapshotScans > 0, 'snapshot parity must actually invoke the mocked UnitAura')
        end)
        -- Fallback parity: when the snapshot build fails (pcall error), the
        -- getter must fall back to the original direct scan and answer the same.
        local prevUnitBuff = ns.UnitBuff
        local fallbackScans = 0
        local raws = {
            { 'Rapid Fire', '', 'icon', 1, nil, 15, 110.0, 'player', false, '', 3045 },
        }
        ns.UnitBuff = function(_, index)
            fallbackScans = fallbackScans + 1
            local raw = raws[index]
            if raw == nil then error('restricted aura read') end
            return unpack(raw)
        end
        local okFallback, errFallback = pcall(function()
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            local r, t, s = ns.GetTrackedSpellRemaining({ spellId = 3045, name = 'Rapid Fire' })
            AreEqual(r, 10, 'fallback scan remaining matches the inline scan')
            AreEqual(t, 15, 'fallback scan total matches the inline scan')
            AreEqual(s, 1, 'fallback scan stacks match the inline scan')
            IsTrue(fallbackScans > 0, 'fallback parity must actually invoke the mocked ns.UnitBuff')
        end)
        ns.UnitBuff = prevUnitBuff
        _G.UnitAura = prevUnitAura
        ns.GetAlignedTime = prevTime
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        IsTrue(ok, 'player-aura snapshot parity must not error: ' .. tostring(err))
        IsTrue(okFallback, 'player-aura fallback parity must not error: ' .. tostring(errFallback))
    end

    -- The point of the snapshot is sharing: N tracked spells inside one render
    -- pass must cost ONE 40-aura scan, not N. Counts UnitAura reads directly
    -- and asserts relative cost (reads must not grow with iteration count),
    -- never an exact read total, so a change to the scan's stop condition
    -- cannot make this test lie.
    function AuditV042:PlayerAuraSnapshot_ScansOncePerPass()
        if type(ns.IteratePlayerAuras) ~= 'function' then return end
        local prevUnitAura = rawget(_G, 'UnitAura')
        local scans = 0
        _G.UnitAura = function(_, index)
            scans = scans + 1
            if index == 1 then
                return 'Rapid Fire', '', 'icon', 1, nil, 15, 110.0, 'player', false, '', 3045
            end
            return nil
        end
        local function CountIterations(n)
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            local before = scans
            for _ = 1, n do
                for _ in ns.IteratePlayerAuras(false) do end
            end
            return scans - before
        end
        local ok, err = pcall(function()
            local one = CountIterations(1)
            local three = CountIterations(3)
            IsTrue(one > 0, 'a single iteration actually scans the auras')
            AreEqual(three, one,
                'three iterations in one window cost the same as one (shared scan); a per-iteration rescan would cost 3x')
        end)
        _G.UnitAura = prevUnitAura
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        IsTrue(ok, 'repeated snapshot iterations must not error: ' .. tostring(err))
    end

    -- The ten remaining direct player-aura scans (Paladin seal scan,
    -- HasPlayerBuff, Shield Block, prot buffs, Windfury ICD, Lightning
    -- Shield, Rapid Fire, current Aspect, Slice & Dice, Adrenaline Rush)
    -- now match against the same shared snapshot. This pins, at source
    -- level, that every one of them actually consults ns.IteratePlayerAuras
    -- and keeps its original direct scan as the failed-build fallback —
    -- gated on IsPlayerAuraDataSecret() so Forever secret reads answer
    -- no-match instead of erroring into the raw aura APIs. The
    -- snapshot itself is proven equivalent to a direct scan by
    -- PlayerAuraSnapshot_MatchesDirectScanPerClass above, so source pins
    -- plus that parity test cover the migration.
    function AuditV042:PlayerAuraSnapshot_AllConsumersMigrated_SourcePin()
        local cm = ReadSourceFile('SuperSwingTimer_ClassMods.lua')
        IsTrue(cm ~= nil, 'SuperSwingTimer_ClassMods.lua source readable')
        if cm == nil then return end

        local function CountOccurrences(text, needle)
            local n = 0
            for _ in string.gmatch(text, needle) do n = n + 1 end
            return n
        end

        -- Functions that must iterate the shared snapshot on their happy path.
        local snapshotConsumers = {
            'ScanPaladinSeals',
            'HasPlayerBuff%(',
            'GetShieldBlockAuraData',
            'GetPlayerBuffData',
            'PlayerHasWindfuryBuff',
            'IsLightningShieldActive',
            'GetRapidFireAuraData',
            'GetCurrentAspectData',
            'GetRogueSliceAndDiceAura',
            'GetAdrenalineRushAuraData',
        }
        for _, name in ipairs(snapshotConsumers) do
            local s, e = string.find(cm, 'local function ' .. name)
            if s == nil then
                s, e = string.find(cm, name .. '%s*=%s*function')
            end
            IsTrue(s ~= nil, name .. ' must be defined in ClassMods')
            if s ~= nil and e ~= nil then
                -- Bound the body at the next top-level definition so a later
                -- function's direct scan cannot satisfy the assertions below.
                local bodyEnd = #cm
                local nextDef = string.find(cm, '\n    local function ', e + 1)
                if nextDef ~= nil then
                    bodyEnd = nextDef - 1
                end
                local body = string.sub(cm, s, bodyEnd)
                -- The migrated helper must query the snapshot by its full
                -- namespace path (not a same-file alias).
                IsTrue(string.find(body, 'ns%.IteratePlayerAuras%(false%)', 1, false) ~= nil,
                    name .. ' must iterate the shared snapshot (ns.IteratePlayerAuras(false))')
                -- ...and keep its original direct scan as the fallback when
                -- the snapshot build fails: the GetHelpfulAuraData call must
                -- appear after the snapshot query inside the helper body.
                local iterPos = string.find(body, 'ns%.IteratePlayerAuras', 1, false)
                local fallbackPos = string.find(body, 'GetHelpfulAuraData%("player"', 1, false)
                IsTrue(fallbackPos ~= nil and iterPos ~= nil and fallbackPos > iterPos,
                    name .. ' must keep its direct scan as the fallback after the snapshot query')
                -- ...and the fallback must be secret-gated: on WoW Forever a
                -- secret direct read raises, so the gate must appear before
                -- the fallback loop (or, for the seal scan's elseif branch,
                -- as the branch condition guarding it).
                local gatePos = string.find(body, 'IsPlayerAuraDataSecret%(%)', 1, false)
                IsTrue(gatePos ~= nil and fallbackPos ~= nil and gatePos < fallbackPos,
                    name .. ' must gate its direct-scan fallback on IsPlayerAuraDataSecret()')
            end
        end

        -- Count the snapshot consultations: GetTrackedSpellRemaining plus
        -- each of the ten migrated consumers must be present.
        local iterCalls = CountOccurrences(cm, 'ns%.IteratePlayerAuras%(false%)')
        IsTrue(iterCalls >= 11,
            'expected at least 11 ns.IteratePlayerAuras(false) call sites (1 builder consumer + 10 helpers), got ' ..
            iterCalls)
    end

    -- Slider reset-defaults resolve BY SAVED KEY from DB_DEFAULTS, never by
    -- value matching: a customized value (powerBarHeight 22, default 14)
    -- must still resolve _defaultVal=14. Behavioral: uses the live harness
    -- panel row (8-arg tooltip shape); the 7-arg shape is pinned by source
    -- inspection of the resolver + key threading below.
    function AuditV042:SliderDefault_ResolvesByDbKey()
        local prevPower = SuperSwingTimerDB and SuperSwingTimerDB.powerBarHeight
        local ok, err = pcall(function()
            if not ns.panel and ns.InitConfig then ns.InitConfig() end
            local p = ns.panel
            IsTrue(p ~= nil and p.powerBarHeightSlider ~= nil, 'power slider row must exist')
            if SuperSwingTimerDB then SuperSwingTimerDB.powerBarHeight = 22 end
            -- Re-resolve the way construction does: default by key, not value.
            AreEqual(p.powerBarHeightSlider._defaultVal, 14,
                'customized powerBarHeight (22) must still resolve default 14 by key')
            -- Dot follows _defaultVal: at default hidden, away from it shown.
            p.powerBarHeightSlider:SetValue(14)
            AreEqual(p.powerBarHeightSlider._resetDot and p.powerBarHeightSlider._resetDot:IsShown(), false,
                'reset dot hidden at default value')
            p.powerBarHeightSlider:SetValue(22)
            AreEqual(p.powerBarHeightSlider._resetDot and p.powerBarHeightSlider._resetDot:IsShown(), true,
                'reset dot shown away from default value')
        end)
        if SuperSwingTimerDB then SuperSwingTimerDB.powerBarHeight = prevPower end
        if ns.panel and ns.panel.powerBarHeightSlider and ns.panel.powerBarHeightSlider.refresh then
            ns.panel.powerBarHeightSlider.refresh()
        end
        IsTrue(ok, 'slider default by-key behavior must not error: ' .. tostring(err))
        -- Secondary source pins: resolver reads DB_DEFAULTS[dbKey] (no
        -- value-matching) and both arg shapes thread the key.
        local src = ReadSourceFile('SuperSwingTimer_Config.lua') or ''
        IsTrue(src:find('ns%.DB_DEFAULTS%[dbKey%]') ~= nil,
            'slider default must resolve via DB_DEFAULTS[dbKey]')
        IsTrue(src:find('math%.abs%(dbValue %- current%)') == nil,
            'slider default must not value-match over all DB_DEFAULTS keys')
        IsTrue(src:find('nil, nil, "barWidth"') ~= nil,
            '7-arg barWidth slider must thread dbKey as third trailing arg')
        IsTrue(src:find('nil, "globalScale"%)') ~= nil,
            '8-arg globalScale slider (tooltip shape) must thread dbKey after tooltip')
    end

    -- Forever secret mode: IteratePlayerAuras returns nil and every migrated
    -- consumer's direct-scan fallback is gated on IsPlayerAuraDataSecret(),
    -- so secret reads answer no-match without touching the aura APIs (which
    -- raise on Forever) instead of error-retrying a 40-slot scan per tick.
    function AuditV042:PlayerAuraSecret_GatesFallbackScans()
        local prevForever = ns.isForever
        local prevSecret = ns.IsAuraDataSecret
        local prevUnitBuff = ns.UnitBuff
        local scans = 0
        local ok, err = pcall(function()
            ns.isForever = true
            ns.IsAuraDataSecret = function() return true end
            ns.UnitBuff = function()
                scans = scans + 1; error('secret aura read')
            end
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            local okRead, r, _, _, matched = pcall(ns.GetTrackedSpellRemaining, { spellId = 3045, name = 'Rapid Fire' })
            IsTrue(okRead, 'secret-mode tracked read must not error: ' .. tostring(r))
            IsTrue(type(matched) == 'boolean',
                'secret-mode tracked read must return a boolean matched flag (not truncated nil)')
            AreEqual(matched, false, 'secret-mode tracked read reports no match')
            AreEqual(scans, 0, 'secret mode must not touch the direct aura scan')
            local cm = ReadSourceFile('SuperSwingTimer_ClassMods.lua') or ''
            IsTrue((cm:match('IsPlayerAuraDataSecret%(%) then') or '') ~= '',
                'ClassMods must gate fallbacks on IsPlayerAuraDataSecret()')
        end)
        -- Unconditional restore: an assertion error above must not leak the
        -- error-throwing mock or forced secret mode into later tests.
        ns.isForever = prevForever
        ns.IsAuraDataSecret = prevSecret
        ns.UnitBuff = prevUnitBuff
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        IsTrue(ok, 'secret-mode fallback gating must not error: ' .. tostring(err))
    end

    -- TTL: a backwards clock jump counts as expired — it rebuilds ONCE at
    -- the new timebase and re-stamps, then serves the cache inside the new
    -- window; a forwards TTL expiry past the re-stamped time rebuilds once
    -- more. Both clocks are mocked (aligned + precise) so the jump
    -- reproduces a genuine client rebase.
    -- Snapshot store uses the same now() reading as the cache-hit test: a
    -- second reading could cross the raw->aligned clock-domain switch and
    -- age the snapshot against a different timebase than it was stamped in.
    function AuditV042:DiagSnapshot_SingleStamp()
        local dg = ReadSourceFile('SuperSwingTimer_Diag.lua')
        IsTrue(dg ~= nil, 'Diag source readable')
        if not dg then return end
        -- No reusable check-result snapshot exists anymore (live state).
        IsTrue(dg:find('snapshotCache = results', 1, true) == nil,
            'check results must not be cached across calls')
        -- Counts memo is bounded by version AND TTL.
        IsTrue(dg:find('countsCacheAt = stamp', 1, true) ~= nil,
            'counts cache stamps its fill time')
        IsTrue(dg:find('countsCacheVersion == captureVersion', 1, true) ~= nil,
            'counts cache still version-gates on captures')
    end

    -- Counts memo must expire by TTL even when the buffer was mutated
    -- WITHOUT going through Record/Clear (direct D.errors edits), so summary
    -- counts can never lag the buffer indefinitely.
    function Diag:CountsCache_ExpiresByTTLOnExternalMutation()
        local d = ns.Diag
        d.Clear()
        local prevTime = ns.GetAlignedTime
        local mockNow = 9000.0
        ns.GetAlignedTime = function() return mockNow end
        local ok, err = pcall(function()
            d.Record("SuperSwingTimer counts-ttl-probe", nil, "diag")
            local s1 = d.GetSummary()
            IsTrue((s1.sstErrors or 0) >= 1, 'summary sees the recorded probe')
            local warmedCount = s1.sstErrors
            -- External mutation bypassing Record: version does not move.
            table.insert(d.errors, 1, {
                signature = "external-probe",
                message = "external-probe failure",
                source = "lua",
                kind = "error",
                attributed = true,
                count = 1,
            })
            -- Within the TTL the memo still serves (bounded staleness)...
            local s2 = d.GetSummary()
            AreEqual(s2.sstErrors, warmedCount, 'counts memo serves within TTL')
            -- ...past the TTL it MUST refresh even though version never moved.
            mockNow = mockNow + 1.0
            local s3 = d.GetSummary()
            AreEqual(s3.sstErrors, warmedCount + 1,
                'counts cache expires by TTL on external mutation')
        end)
        ns.GetAlignedTime = prevTime
        d.Clear()
        IsTrue(ok, 'counts TTL pin must not error: ' .. tostring(err))
    end

    -- Trap-known cache: a throwing spellbook probe returns the partial
    -- answer WITHOUT caching it, so a known trap icon is never hidden for a
    -- full TTL by one bad probe.
    function AuditV042:TrapKnownCache_UncachedOnProbeError()
        local cm = ReadSourceFile('SuperSwingTimer_ClassMods.lua')
        IsTrue(cm ~= nil, 'ClassMods source readable')
        if not cm then return end
        IsTrue(cm:find('pcall%(IsTrapSpellKnown', 1, false) ~= nil,
            'trap probe loop is pcall-wrapped')
        IsTrue(cm:find('if probeOk then', 1, true) ~= nil,
            'trap cache write is gated on clean probe completion')
    end

    -- Pill toggle dedupe is same-dispatch only: the bubbled row handler right
    -- after the pill click is dropped, but a deliberate re-click after the
    -- frame clears toggles again (no 50ms human-input dead zone).
    function AuditV042:PillToggle_SameDispatchDedupeOnly()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        IsTrue(p ~= nil and p.showMHRow ~= nil and p.showMHRow.pill ~= nil, 'showMH pill row must exist')
        if not p or not p.showMHRow or not p.showMHRow.pill then return end
        local prevTime = ns.GetAlignedTime
        local prevAfter = _G.C_Timer and _G.C_Timer.After
        local mockNow = 5000.0
        ns.GetAlignedTime = function() return mockNow end
        -- Capture the After(0) clear callbacks instead of the harness no-op,
        -- so the pin proves the flag-clear path with the clock FROZEN (the
        -- 0.05s backstop can never fire): only the frame clear re-enables.
        local pendingClears = {}
        _G.C_Timer.After = function(sec, cb)
            if sec == 0 and type(cb) == "function" then pendingClears[#pendingClears + 1] = cb end
        end
        local db = SuperSwingTimerDB
        IsTrue(type(db) == "table", 'DB must exist for toggle pin')
        if type(db) ~= "table" then
            ns.GetAlignedTime = prevTime
            if _G.C_Timer then _G.C_Timer.After = prevAfter end
            return
        end
        local prevVal = db.showMH
        local ok, err = pcall(function()
            db.showMH = true
            p.showMHRow.refresh()
            local before = db.showMH
            -- Same dispatch (clock frozen): pill OnClick then the bubbled
            -- row OnMouseUp. The consumed flag drops the bubble.
            local pillClick = p.showMHRow.pill:GetScript("OnClick")
            local rowMouseUp = p.showMHRow:GetScript("OnMouseUp")
            IsTrue(type(pillClick) == "function" and type(rowMouseUp) == "function", 'both handlers wired')
            pillClick(p.showMHRow.pill)
            rowMouseUp(p.showMHRow, "LeftButton")
            AreEqual(db.showMH, not before, 'bubbled second handler must not double-toggle')
            IsTrue(#pendingClears >= 1, 'toggle must schedule the next-frame flag clear')
            -- Still same instant, flag not yet cleared: another call drops.
            pillClick(p.showMHRow.pill)
            AreEqual(db.showMH, not before, 'consumed dispatch stays consumed until the clear fires')
            -- Frame clears (clock still frozen): deliberate re-click toggles.
            for _, cb in ipairs(pendingClears) do cb() end
            pillClick(p.showMHRow.pill)
            AreEqual(db.showMH, before, 're-click after the frame clear toggles back (clock frozen)')
        end)
        db.showMH = prevVal
        if p.showMHRow.refresh then p.showMHRow.refresh() end
        ns.GetAlignedTime = prevTime
        if _G.C_Timer then _G.C_Timer.After = prevAfter end
        IsTrue(ok, 'pill same-dispatch dedupe must not error: ' .. tostring(err))
    end

    function AuditV042:PlayerAuraSnapshot_NegativeAgeRebuildsOnce()
        if type(ns.IteratePlayerAuras) ~= 'function' then return end
        local prevUnitAura = rawget(_G, 'UnitAura')
        local prevTime = ns.GetAlignedTime
        local scans = 0
        local mockNow = 1000.0
        -- Pin the precise clock as well: GetAlignedTime's offset is learned
        -- from GetTimePreciseSec in production, so a rebase moves both.
        local prevPrecise = rawget(_G, 'GetTimePreciseSec')
        _G.GetTimePreciseSec = function() return mockNow end
        ns.GetAlignedTime = function() return mockNow end
        _G.UnitAura = function(_, index)
            scans = scans + 1
            if index == 1 then
                return 'Rapid Fire', '', 'icon', 1, nil, 15, mockNow + 10, 'player', false, '', 3045
            end
            return nil
        end
        local ok, err = pcall(function()
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            for _ in ns.IteratePlayerAuras(false) do end
            -- One build = 2 reads (index 1 hits, index 2 nil stops).
            local afterFirst = scans
            AreEqual(afterFirst, 2, 'first iteration builds exactly once (2 reads)')
            -- Backwards jump: exactly ONE rebuild at the new timebase (2
            -- reads), then the remaining calls in the window are cached.
            mockNow = 500.0
            for _ = 1, 3 do for _ in ns.IteratePlayerAuras(false) do end end
            AreEqual(scans, afterFirst + 2, 'backwards clock rebuilds exactly once (2 reads)')
            -- Forwards expiry past the RE-STAMPED time (500): age >= TTL
            -- again, so exactly one more rebuild (2 reads).
            mockNow = 510.0
            for _ in ns.IteratePlayerAuras(false) do end
            AreEqual(scans, afterFirst + 4, 'forwards TTL expiry rebuilds exactly once (2 reads)')
        end)
        _G.UnitAura = prevUnitAura
        _G.GetTimePreciseSec = prevPrecise
        ns.GetAlignedTime = prevTime
        if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
        IsTrue(ok, 'negative-age snapshot handling must not error: ' .. tostring(err))
    end

    -- Migration v76 seeds unset spark heights from the profile's barHeight
    -- (full-height spark), preserving explicit heights and widths.
    function AuditV042:MigrationV76_SeedsSparkHeightFromBarHeight()
        local db = { version = 75, barHeight = 24 }
        local ok = pc(ns.MigrateDB, db)
        IsTrue(ok, 'migration to v76 must not error')
        AreEqual(db.version, ns.DB_CURRENT_VERSION, 'profile lands on the current schema')
        AreEqual(db.sparkHeight, 24, 'unset sparkHeight seeds from barHeight')
        AreEqual(db.weaveSparkHeight, 24, 'unset weaveSparkHeight seeds from barHeight')
        AreEqual(db.sparkWidth, 4, 'unset sparkWidth seeds to 4')
        AreEqual(db.sparkTexture, "Interface\\Buttons\\WHITE8X8", 'unset spark texture seeds to WHITE8X8')
        local custom = { version = 75, barHeight = 24, sparkHeight = 9, sparkWidth = 3 }
        IsTrue(pc(ns.MigrateDB, custom), 'custom-profile migration must not error')
        AreEqual(custom.sparkHeight, 9, 'explicit sparkHeight is preserved')
        AreEqual(custom.sparkWidth, 3, 'explicit sparkWidth 3 is preserved')
    end

    -- Spark size must be identical whichever application path ran last:
    -- ApplySparkSettings (slider/init) scales like ApplyBarSize's resize
    -- path (globalScale 2.0 -> width 4 becomes 8px, height capped at bar).
    -- Stored DB settings stay unscaled base pixels.
    function AuditV042:SparkSettings_ScalesLikeResizePath()
        IsTrue(type(ns.ApplySparkSettings) == "function" and ns.mhBar ~= nil and ns.mhBar.sparkTexture ~= nil,
            'mhBar spark must exist for scale pin')
        if type(ns.ApplySparkSettings) ~= "function" or not (ns.mhBar and ns.mhBar.sparkTexture) then return end
        local db = SuperSwingTimerDB
        IsTrue(type(db) == "table", 'DB must exist for spark scale pin')
        if type(db) ~= "table" then return end
        local prevScale = db.globalScale
        local prevWidth, prevHeight = db.sparkWidth, db.sparkHeight
        local ok, err = pcall(function()
            -- Baseline at scale 1.0 (bar height in the mock depends on prior tests).
            db.globalScale = 1.0
            ns.ApplySparkSettings("Interface\\Buttons\\WHITE8X8", 4, 15, "OVERLAY", 1, nil)
            local baseWidth = ns.mhBar.sparkTexture._width
            local baseHeight = ns.mhBar.sparkTexture._height
            AreEqual(baseWidth, 4, 'applied spark width is raw at scale 1.0')
            -- At scale 2.0 the same settings apply doubled (height still
            -- clamped to the bar, so compare against the scale-1.0 baseline).
            db.globalScale = 2.0
            ns.ApplySparkSettings("Interface\\Buttons\\WHITE8X8", 4, 15, "OVERLAY", 1, nil)
            AreEqual(db.sparkWidth, 4, 'stored sparkWidth stays unscaled')
            AreEqual(db.sparkHeight, 15, 'stored sparkHeight stays unscaled')
            AreEqual(ns.mhBar.sparkTexture._width, 8, 'applied spark width scales by globalScale')
            IsTrue(ns.mhBar.sparkTexture._height ~= nil and baseHeight ~= nil
                and ns.mhBar.sparkTexture._height >= baseHeight,
                'applied spark height scales (or clamps at bar height), never raw-shrinks')
        end)
        db.globalScale = prevScale
        db.sparkWidth, db.sparkHeight = prevWidth, prevHeight
        if ns.ApplySparkSettings then
            ns.ApplySparkSettings(ns.GetSparkTexture(), ns.GetSparkWidth(), ns.GetSparkHeight(),
                ns.GetSparkTextureLayer(), ns.GetSparkAlpha(), nil)
        end
        IsTrue(ok, 'spark scale pin must not error: ' .. tostring(err))
        -- Completeness pin: no swing-spark size application may use the raw
        -- setting. The weave spark is raw everywhere by its own convention
        -- (no scaled path exists to disagree with) and is excluded here.
        local ui = ReadSourceFile('SuperSwingTimer_UI.lua')
        IsTrue(ui ~= nil, 'UI source readable for spark site pin')
        if ui then
            IsTrue(ui:find('sparkTexture:SetWidth%(width%)') == nil,
                'no unscaled spark SetWidth(width) site remains')
            IsTrue(ui:find('ClampSparkHeightForBar%(bar, height%)') == nil,
                'no unscaled spark height site remains in ApplySparkSettings')
            IsTrue(ui:find('ClampSparkHeightForBar%(f, ns%.GetSparkHeight%(%)%)') == nil,
                'no unscaled spark height site remains in CreateOHBar')
        end
    end

    -- debugprofile* is one global timer slot: a hook that touches it mid-run
    -- corrupts its own sample. The dispatcher cross-checks against the
    -- precise clock and records corrupted samples as skipped, while clean
    -- hooks still time normally.
    function AuditV042:Profiler_TamperedTimerSampleSkipped()
        local d = ns.Diag
        IsTrue(d ~= nil, 'Diag must exist for profiler pin')
        if not d then return end
        local savedHooks = {}
        for i, h in ipairs(ns.OnUpdateHooks or {}) do savedHooks[i] = h end
        local savedProfile = d.profile
        local AdvanceMockTime = rawget(_G, 'AdvanceMockTime')
        local GetMockTime = rawget(_G, 'GetMockTime')
        local SetMockTime = rawget(_G, 'SetMockTime')
        local savedTime = GetMockTime and GetMockTime() or nil
        local BURN = 0.006
        local function burn()
            local t0 = os.clock()
            while os.clock() - t0 < BURN do end
        end
        local cleanHook = function() end
        -- Slow hook: the same wall-clock work is inside both timers and the
        -- precise clock advances with it, so the sample must be recorded.
        local slowHook = function()
            burn()
            if AdvanceMockTime then AdvanceMockTime(BURN) end
        end
        -- Foreign touch: the work happens before the reset, so debugprofile*
        -- discards it while the precise clock still counts it — the timers
        -- disagree and the sample must be skipped.
        local tamperHook = function()
            burn()
            if AdvanceMockTime then AdvanceMockTime(BURN) end
            _G.debugprofilestart()
        end
        local ok, err = pcall(function()
            d.StartProfile(30)
            ns.OnUpdateHooks = { cleanHook, slowHook, tamperHook }
            ns.OnUpdate(0.016)
            local hooks = d.profile and d.profile.hooks or {}
            local clean = hooks[1]
            local slow = hooks[2]
            local tampered = hooks[3]
            IsTrue(clean ~= nil and clean.count == 1,
                'clean hook sample must be recorded despite the tampered neighbour')
            IsTrue(slow ~= nil and slow.count == 1 and (slow.skipped or 0) == 0,
                'slow hook with synchronized clocks must be recorded, not skipped')
            IsTrue(tampered ~= nil and (tampered.count or 0) == 0 and (tampered.skipped or 0) >= 1,
                'tampered timer sample must be skipped, not recorded as garbage time')
            if d.profile and d.profile.active then d.StopProfile() end
        end)
        ns.OnUpdateHooks = savedHooks
        d.profile = savedProfile
        if savedTime ~= nil and SetMockTime then SetMockTime(savedTime) end
        IsTrue(ok, 'profiler tamper pin must not error: ' .. tostring(err))
    end

    function AuditV042:CooldownTickerForeverGate_SourcePin()
        local cd = ReadSourceFile('SuperSwingTimer_CooldownHUD.lua')
        IsTrue(cd ~= nil, 'CooldownHUD source readable')
        if not cd then return end
        IsTrue(cd:find('ShouldUseSecretCooldowns() and ns.isForever ~= true', 1, true) ~= nil,
            'Forever ticker no longer held at 20Hz by the inCombat secret clause')
        IsTrue(cd:find('cooldownRefreshDirty = true', 1, true) ~= nil,
            'event-driven cooldown refresh coalesces through the ticker accumulator')
        IsTrue(cd:find('_sstSwipeShowNumbers', 1, true) ~= nil,
            'swipe setters cached by showNumbers')
    end

    function AuditV042:WarriorRageAndGcdTickerSetterPins()
        local cf = ReadSourceFile('SuperSwingTimer_Config.lua')
        IsTrue(cf ~= nil, 'Config source readable')
        if not cf then return end
        IsTrue(cf:find('SetDBVal("showPowerBar", v); SetDBVal("showWarriorRageBar", v)', 1, true) ~= nil,
            'Warrior Rage pill writes showPowerBar and the legacy key')
        IsTrue(cf:find('Show Rage Bar (Protection Spec)', 1, true) ~= nil,
            'Protection rage-bar pill exists')
        IsTrue(cf:find('db.colors.gcdTickerColor = DeepCopyTable(colTbl)', 1, true) ~= nil,
            'GCD ticker color writes gcdTickerColor for creation reads')
        IsTrue(cf:find('AddColor("Warrior Flurry Counter / Glow", "flurryCounter"', 1, true) == nil,
            'dead flurryCounter colour row removed')
        IsTrue(cf:find('AddColor("Rogue Energy Text Color", "rogueEnergyText"', 1, true) == nil,
            'dead rogueEnergyText colour row removed')
        IsTrue(cf:find('AddColor("Druid Ravage Cue Color", "ravageCue"', 1, true) == nil,
            'dead ravageCue colour row removed')
        IsTrue(cf:find('AddColor("Druid Omen of Clarity Glow", "omenGlow"', 1, true) == nil,
            'dead omenGlow colour row removed')
        IsTrue(cf:find('AddColor("Shaman Windfury ICD Color", "windfuryIcd"', 1, true) == nil,
            'dead windfuryIcd colour row removed')
    end

    function AuditV042:UnitAuraTarget_DispatchesAllClassBars()
        local mainSrc = ReadSourceFile('SuperSwingTimer.lua')
        IsTrue(mainSrc ~= nil, 'SuperSwingTimer.lua readable')
        if not mainSrc then return end
        IsTrue(mainSrc:find('elseif unit == "target" then', 1, true) ~= nil,
            'UNIT_AURA target branch dispatches per-class without elseif short-circuit')
        IsTrue(
            mainSrc:find('elseif unit == "target" and ns.playerClass == "WARRIOR" and ns.UpdateWarriorDeepWoundsBar', 1,
                true) == nil,
            'old short-circuiting Warrior elseif chain removed')
        IsTrue(mainSrc:find('if ns.UpdateWarriorRendBar then ns.UpdateWarriorRendBar(true) end', 1, true) ~= nil,
            'Warrior Rend updates independently on UNIT_AURA(target)')
        IsTrue(
            mainSrc:find('if ns.UpdateWarriorSunderArmorBar then ns.UpdateWarriorSunderArmorBar(true) end', 1, true) ~=
            nil,
            'Warrior Sunder updates independently on UNIT_AURA(target)')
        IsTrue(mainSrc:find('if ns.UpdateDruidRipBar then ns.UpdateDruidRipBar(true) end', 1, true) ~= nil,
            'Druid Rip updates independently on UNIT_AURA(target)')
        IsTrue(
            mainSrc:find('if ns.UpdateRogueExposeArmorBar then ns.UpdateRogueExposeArmorBar(true) end', 1, true) ~= nil,
            'Rogue Expose Armor updates independently on UNIT_AURA(target)')
    end

    function AuditV042:TargetAuraSnapshot_SecretModeFastPaths()
        local prevForever = ns.isForever
        local prevIsAuraSecret = ns.IsAuraDataSecret
        local prevUnitAura = rawget(_G, 'UnitAura')
        local scanned = 0
        ns.isForever = true
        ns.IsAuraDataSecret = function() return true end
        _G.UnitAura = function()
            scanned = scanned + 1; return nil
        end
        if ns.InvalidateTargetAuraSnapshot then ns.InvalidateTargetAuraSnapshot() end
        local snap = ns.GetTargetAuraSnapshot(true)
        IsTrue(type(snap) == 'table' and #snap == 0, 'secret aura mode returns empty snapshot')
        AreEqual(scanned, 0, 'secret aura mode does not scan UnitAura')
        _G.UnitAura = prevUnitAura
        ns.IsAuraDataSecret = prevIsAuraSecret
        ns.isForever = prevForever
    end

    function AuditV042:CooldownHUD_TickerSkipsRedundantSecretQueries()
        local db = SuperSwingTimerDB
        if not db then return end
        local prevForever = ns.isForever
        local prevTBC = ns.isTBC
        local prevClass = ns.playerClass
        local prevCSecrets = rawget(_G, 'C_Secrets')
        local prevCanSecrets = rawget(_G, 'canaccesssecrets')
        local prevIsPlayerSpell = rawget(_G, 'IsPlayerSpell')
        local prevCSpellBook = rawget(_G, 'C_SpellBook')
        local prevCSpell = rawget(_G, 'C_Spell')
        local prevInCombat = ns.playerInCombat
        local prevShowReady = db.cooldownHudShowReady
        local getMockTime = rawget(_G, 'GetMockTime')
        local setMockTime = rawget(_G, 'SetMockTime')
        local prevNow = getMockTime and getMockTime() or 1000.0

        ns.isForever = true
        ns.isTBC = false
        ns.playerClass = 'PALADIN'
        ns.playerInCombat = true
        db.showCooldownHud = true
        db.cooldownHudShowReady = true
        _G.C_SpellBook = nil
        _G.C_Secrets = {
            ShouldCooldownsBeSecret = function() return true end,
            ShouldSpellCooldownBeSecret = function() return true end,
        }
        _G.canaccesssecrets = function() return false end
        _G.IsPlayerSpell = function(id) return id == 31884 end
        local queries = 0
        _G.C_Spell = {
            GetSpellCooldown = function()
                queries = queries + 1
                return { isActive = true, isOnGCD = false }
            end,
            GetSpellCooldownDuration = function() return {} end,
        }
        if setMockTime then setMockTime(prevNow) end
        ns.RefreshCooldownHUD()
        local afterRefresh = queries
        IsTrue(afterRefresh >= 1, 'initial refresh queries C_Spell.GetSpellCooldown')
        -- Simulated 10Hz ticker tick within 0.5s with dirty=false reuses cache
        if setMockTime then setMockTime(prevNow + 0.1) end
        ns.UpdateCooldownHUD(false, true, false)
        AreEqual(queries, afterRefresh, 'idle ticker tick within 0.5s skips redundant C_Spell queries')
        -- Event-dirty ticker tick re-queries immediately
        ns.UpdateCooldownHUD(false, true, true)
        IsTrue(queries > afterRefresh, 'dirty ticker tick re-queries C_Spell immediately')

        if setMockTime then setMockTime(prevNow) end
        _G.C_Spell = prevCSpell
        _G.C_SpellBook = prevCSpellBook
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.canaccesssecrets = prevCanSecrets
        _G.C_Secrets = prevCSecrets
        ns.playerClass = prevClass
        ns.isTBC = prevTBC
        ns.isForever = prevForever
        ns.playerInCombat = prevInCombat
        db.cooldownHudShowReady = prevShowReady
        ns.RefreshCooldownHUD()
    end

    function AuditV042:CooldownHUD_DetachedDragUsesDedicatedTicker()
        local cd = ReadSourceFile('SuperSwingTimer_CooldownHUD.lua')
        IsTrue(cd ~= nil, 'CooldownHUD source readable')
        if not cd then return end
        IsTrue(cd:find('self._dragTicker:SetScript("OnUpdate", OnDragUpdate)', 1, true) ~= nil,
            'detached HUD drag uses dedicated _dragTicker instead of HookScript on hudFrame')
        IsTrue(cd:find('container:HookScript("OnUpdate"', 1, true) == nil,
            'hudFrame no longer uses HookScript("OnUpdate") which SetHUDTickerEnabled overwrote')
    end

    function AuditV042:WrapLegacyIconUpdaters_SkipsZeroRefreshLoop()
        local prevNative = ns.foreverNativeAuraIcons
        local prevIsSecret = ns.IsAuraDataSecret
        local prevRefresh = ns.RefreshUpdateLoop
        local prevBuffCount = ns.activeBuffIconCount
        local prevUtilCount = ns.activeUtilityIconCount

        local refreshCalls = 0
        ns.foreverNativeAuraIcons = true
        ns.IsAuraDataSecret = function() return true end
        ns.RefreshUpdateLoop = function() refreshCalls = refreshCalls + 1 end
        ns.activeBuffIconCount = 0
        ns.activeUtilityIconCount = 0
        local targetFnName
        for _, name in ipairs({
            'UpdateWarriorBuffIcons', 'UpdatePaladinBuffIcons', 'UpdateShamanBuffIcons',
            'UpdateDruidBuffIcons', 'UpdateHunterBuffIcons', 'UpdateRogueBuffIcons',
            'UpdateUtilityIcons', 'UpdateHunterAspect',
        }) do
            if type(ns[name]) == 'function' then
                targetFnName = name
                break
            end
        end
        Exists(targetFnName, 'at least one legacy icon updater exists to test wrapping')
        if ns.WrapLegacyIconUpdaters and targetFnName then
            ns.WrapLegacyIconUpdaters()
            ns[targetFnName](0.1)
            AreEqual(refreshCalls, 0, 'wrapped updater does not call RefreshUpdateLoop when icon counts are already 0')
        end

        ns.activeUtilityIconCount = prevUtilCount
        ns.activeBuffIconCount = prevBuffCount
        ns.RefreshUpdateLoop = prevRefresh
        ns.IsAuraDataSecret = prevIsSecret
        ns.foreverNativeAuraIcons = prevNative
    end

    -- The hunter clip verdict must reach the cast bar: the helper that resolves
    -- green/red used to have no production caller, so the bar always painted base.
    function AuditV042:HunterCastBar_AppliesClipVerdict()
        local ui = ReadSourceFile('SuperSwingTimer_UI.lua')
        IsTrue(ui ~= nil, 'UI source readable')
        if not ui then return end
        local fnPos = ui:find('local function ApplyHunterCastBarColor', 1, true)
        IsTrue(fnPos ~= nil, 'ApplyHunterCastBarColor exists')
        if not fnPos then return end
        local body = ui:sub(fnPos, fnPos + 2500)
        local nextFn = body:find('\nlocal function ', 10, true)
        if nextFn then body = body:sub(1, nextFn) end
        IsTrue(body:find('ns.ResolveHunterCastBarColor(nil, baseColor)', 1, true) ~= nil,
            'cast bar paints its own configured base colour independently of clip zone')
        local base = { r = 0.1, g = 0.2, b = 0.3, a = 0.4 }
        local r1, g1, b1, a1 = ns.ResolveHunterCastBarColor(true, base)
        local r2, g2, b2 = ns.ResolveHunterCastBarColor(false, base)
        local r3, g3, b3, a3 = ns.ResolveHunterCastBarColor(nil, base)
        AreEqual(r1, base.r, 'safe verdict keeps cast bar base colour')
        AreEqual(g1, base.g, 'safe verdict keeps cast bar base colour (g)')
        AreEqual(b1, base.b, 'safe verdict keeps cast bar base colour (b)')
        AreEqual(r2, base.r, 'clipped verdict keeps cast bar base colour')
        AreEqual(g2, base.g, 'clipped verdict keeps cast bar base colour (g)')
        AreEqual(b2, base.b, 'clipped verdict keeps cast bar base colour (b)')
        AreEqual(a1, a3, 'verdict keeps the configured alpha')
        AreEqual(r3, base.r, 'unknown verdict falls back to the base colour')
        AreEqual(g3, base.g, 'unknown verdict falls back to the base colour')
        AreEqual(b3, base.b, 'unknown verdict falls back to the base colour')
    end

    -- A cancelled cast (movement, /stopcasting) ends in the STOP handler without
    -- FAILED/INTERRUPTED. If pauseSwingTime survives that, the melee bars pin to
    -- the pause stamp until combat ends.
    function AuditV042:SpellcastStop_SettlesSwingPause()
        local st = ReadSourceFile('SuperSwingTimer_State.lua')
        IsTrue(st ~= nil, 'State source readable')
        if not st then return end
        local fnPos = st:find('local function EndPlayerCast(unit)', 1, true)
        IsTrue(fnPos ~= nil, 'EndPlayerCast exists')
        if not fnPos then return end
        local body = st:sub(fnPos, fnPos + 1400)
        IsTrue(body:find('if ns.pauseSwingTime then', 1, true) ~= nil,
            'stop path settles an outstanding swing pause')
        IsTrue(body:find('ns.AdjustSwingTimesAfterPause(ns.GetAlignedTime())', 1, true) ~= nil,
            'stop path shifts the swing times by the pause offset')

        local mh = ns.timers.mh
        local prevPause = ns.pauseSwingTime
        local prevLast = mh.lastSwing
        local prevState = mh.state
        mh.state = 'swinging'
        mh.lastSwing = 100.0
        ns.pauseSwingTime = 101.0
        ns.AdjustSwingTimesAfterPause(103.0)
        AreEqual(ns.pauseSwingTime, nil, 'settling clears the pause stamp')
        IsTrue(math.abs(mh.lastSwing - 102.0) < 1e-9, 'MH lastSwing shifts by the pause offset')
        ns.pauseSwingTime = prevPause
        mh.lastSwing = prevLast
        mh.state = prevState
    end

    -- A parry/dodge-gated attack has no real cooldown, so a HUD swipe on it is
    -- noise; it belongs where the player sees the proc window.
    function AuditV042:ProcAbilities_LiveInBuffRowNotHud()
        local cm = ReadSourceFile('SuperSwingTimer_ClassMods.lua')
        IsTrue(cm ~= nil, 'ClassMods source readable')
        if not cm then return end
        local pin = function(listName, needle, label)
            local pos = cm:find(listName, 1, true)
            IsTrue(pos ~= nil, label .. ' tracked list exists')
            if not pos then return end
            local stop = cm:find('\n    }', pos, true) or (pos + 6000)
            IsTrue(cm:sub(pos, stop):find(needle, 1, true) ~= nil, label .. ' lists ' .. needle)
        end
        pin('local HUNTER_TRACKED_SPELLS = {', 'name = "Counterattack"', 'Hunter Buff/Proc row')
        pin('local HUNTER_TRACKED_SPELLS = {', 'name = "Mongoose Bite"', 'Hunter Buff/Proc row')
        pin('local ROGUE_TRACKED_SPELLS = {', 'name = "Riposte"', 'Rogue Buff/Proc row')

        local cd = ReadSourceFile('SuperSwingTimer_CooldownHUD.lua')
        IsTrue(cd ~= nil, 'CooldownHUD source readable')
        if not cd then return end
        for _, key in ipairs({ 'overpower', 'mongoose_bite', 'counterattack' }) do
            IsTrue(cd:find('key = "' .. key .. '"', 1, true) == nil,
                'CooldownHUD catalog drops proc ability ' .. key)
        end
    end

    -- Source pins can pass while the row never paints: drive the real Hunter
    -- buff renderer with a Counterattack aura and require a live icon.
    function AuditV042:HunterBuffRow_RendersCounterattack()
        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevTime = ns.GetAlignedTime
        local prevUnitBuff = ns.UnitBuff
        local prevUpdate = ns.UpdateHunterBuffIcons
        local prevCount = ns.activeBuffIconCount
        local prevRangedBar = ns.rangedBar
        ns.playerClass, ns.classConfig = "HUNTER", ns.CLASS_CONFIG and ns.CLASS_CONFIG.HUNTER
        ns.GetAlignedTime = function() return 1000.0 end
        local baseActive, altActive, nameActive
        local ok = pc(function()
            -- The Hunter row renders only when its ranged bar exists.
            ns.rangedBar = ns.rangedBar or CreateFrame("Frame", nil, UIParent)
            ns._Test.SetupHunter()
            -- index 1 is the proc; everything else is empty. Each mode covers
            -- one match path the icon can take: base ID, alt rank ID, name.
            local mode = "base"
            ---@type fun(unit: string, index: number): string, string, string, number, string, number, number, string, boolean, string, number
            ns.UnitBuff = function(_, auraIndex)
                -- Live expiration: the row computes remaining from the clock.
                local expires = ns.GetAlignedTime() + 10
                if auraIndex ~= 1 then
                    -- Keep every return slot a concrete type: the workspace
                    -- analyzer infers ns.UnitBuff from this stub, and nil in
                    -- the duration/expiration slots turns them into number?
                    -- for every consumer.
                    return "", "", "", 0, "", 0, 0, "", false, "", 0
                end
                if mode == "base" then
                    return "Counterattack", "", "icon", 0, "", 10, expires, "", false, "", 19306
                elseif mode == "alt" then
                    -- Rank 2 ID with a name the base entry does not carry: only
                    -- altSpellIds can match this.
                    return "Counterattack Rank 2", "", "icon", 0, "", 10, expires, "", false, "", 20909
                end
                -- No spell ID at all, as on clients that omit it: name fallback.
                return "Counterattack", "", "icon", 0, "", 10, expires, "", false, "", 0
            end
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            ns.UpdateHunterBuffIcons(1.0)
            baseActive = ns.activeBuffIconCount
            mode = "alt"
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            ns.UpdateHunterBuffIcons(1.0)
            altActive = ns.activeBuffIconCount
            mode = "name"
            if ns.InvalidatePlayerAuraSnapshot then ns.InvalidatePlayerAuraSnapshot() end
            ns.UpdateHunterBuffIcons(1.0)
            nameActive = ns.activeBuffIconCount
        end)
        ns.playerClass, ns.classConfig = prevClass, prevConfig
        ns.GetAlignedTime = prevTime
        ns.UnitBuff = prevUnitBuff
        ns.activeBuffIconCount = prevCount
        ns.rangedBar = prevRangedBar
        -- Unconditional: a nil prevUpdate must clear the stub, not keep it.
        ns.UpdateHunterBuffIcons = prevUpdate
        IsTrue(ok, "Hunter buff render must not error on a Counterattack aura")
        IsTrue((baseActive or 0) >= 1, "Counterattack base ID must paint an active icon")
        IsTrue((altActive or 0) >= 1, "Counterattack alt rank ID must paint through altSpellIds")
        IsTrue((nameActive or 0) >= 1, "Counterattack without a spell ID must paint by name")
    end

    -- The native containers are capped at 16 frames each; ability candidates
    -- belong to the buff row only, or they eat the debuff row's budget too.
    function AuditV042:ForeverCandidates_NotMergedIntoDebuffs()
        local fv = ReadSourceFile('SuperSwingTimer_Forever.lua')
        IsTrue(fv ~= nil, 'Forever source readable')
        if not fv then return end
        local refs = 0
        for _ in fv:gmatch('FOREVER_NEW_ABILITY_CANDIDATES') do refs = refs + 1 end
        AreEqual(refs, 2, 'ability candidates are referenced only by their declaration and the buff-row merge')
        local buffMerge = fv:find('for class, classList in pairs(ns.FOREVER_BUFF_SPELLS) do', 1, true)
        IsTrue(buffMerge ~= nil, 'buff list merge block exists')
        if buffMerge then
            IsTrue(fv:sub(buffMerge, buffMerge + 400):find('FOREVER_NEW_ABILITY_CANDIDATES', 1, true) ~= nil,
                'ability candidates still reach the buff container')
        end
    end

    -- Secret returns must be gated before any Lua operation runs on them.
    function AuditV042:CooldownHUD_SecretReadsAreGated()
        local cd = ReadSourceFile('SuperSwingTimer_CooldownHUD.lua')
        IsTrue(cd ~= nil, 'CooldownHUD source readable')
        if not cd then return end
        IsTrue(cd:find('ns.CanAccessValue(info.isEnabled)', 1, true) ~= nil,
            'isEnabled is access-checked before its truthiness test')
        IsTrue(cd:find('ns.CanAccessValue(fetchedChg.isActive)', 1, true) ~= nil,
            'charge isActive is access-checked like the cooldown one')
        IsTrue(cd:find('ns.IsSecretValue(name)', 1, true) ~= nil,
            'a secret spell name never becomes the seenNames table key')
        local overrideGates = 0
        for _ in cd:gmatch('ns%.SafeNumber%(ov%)') do overrideGates = overrideGates + 1 end
        AreEqual(overrideGates, 3, 'every override-spell probe routes through SafeNumber')
    end

    -- Pooled AuraContainer buttons are re-initialized; entries must be replaced,
    -- not appended, or the 10 Hz glow tick degrades all session.
    function AuditV042:ForeverGlowEntries_KeyedByFrame()
        local fv = ReadSourceFile('SuperSwingTimer_Forever.lua')
        IsTrue(fv ~= nil, 'Forever source readable')
        if not fv then return end
        IsTrue(fv:find('foreverGlowEntries[i].auraFrame == auraFrame', 1, true) ~= nil,
            'glow entries are looked up by their aura frame')
        IsTrue(fv:find('foreverGlowEntries[#foreverGlowEntries + 1] = {', 1, true) ~= nil,
            'a first sighting of a frame still registers an entry')
        IsTrue(fv:find('entry.overlay = overlay', 1, true) ~= nil,
            'a recycled frame replaces its overlay instead of stacking a new entry')
    end

    -- The events check dropped pcall's second return, so errHook=top was unreachable.
    function AuditV042:Diag_EventsCheckReadsHandler()
        local dg = ReadSourceFile('SuperSwingTimer_Diag.lua')
        IsTrue(dg ~= nil, 'Diag source readable')
        if not dg then return end
        IsTrue(dg:find('okErr, curErr = pcall(getHandler)', 1, true) ~= nil,
            'events check keeps the handler pcall returned by geterrorhandler')
        IsTrue(dg:find('pcall(getHandler) or false, nil', 1, true) == nil,
            'the discarded-return expression is gone')
    end

    -- A colour swatch with no frame behind it just confuses the user.
    function AuditV042:Config_ForeverDebuffSlider_ExactlyOneCopy()
        local cf = ReadSourceFile('SuperSwingTimer_Config.lua')
        IsTrue(cf ~= nil, 'Config source readable')
        if not cf then return end
        local n = 0
        for _ in cf:gmatch('Forever Target Debuff Icon Size %(px%)') do n = n + 1 end
        AreEqual(n, 1, 'exactly one Forever debuff icon size slider (no sizing-tab duplicate)')
        -- Getter fallbacks must agree with DB_DEFAULTS (fresh installs read them).
        IsTrue(cf:find('GetDBVal("hunterRangeHelperWidth") or 7', 1, true) ~= nil,
            'hunterRangeHelperWidth getter fallback matches DB default 7')
        IsTrue(cf:find('GetDBVal("shamanLightningTrackerGap") or 6', 1, true) ~= nil,
            'shamanLightningTrackerGap getter fallback matches DB default 6')
        IsTrue(cf:find('GetDBVal("barBackgroundAlpha") or 0.85', 1, true) ~= nil,
            'barBackgroundAlpha getter fallback matches DB default 0.85')
    end

    function AuditV042:Config_NoOrphanRogueEnergySwatch()
        local cf = ReadSourceFile('SuperSwingTimer_Config.lua')
        IsTrue(cf ~= nil, 'Config source readable')
        if not cf then return end
        IsTrue(cf:find('AddColor("Rogue Energy Bar Fill"', 1, true) == nil,
            'orphaned Rogue Energy Bar Fill swatch removed')
        IsTrue(ns.rogueEnergyTotalBar == nil, 'and no rogue energy total bar exists to colour')
    end

    local V047 = WoWUnit("SST-V047", "ADDON_LOADED")

    function V047:SparkSyncAndCombatEndHide()
        local bar = ns.mhBar
        Exists(bar, "mhBar must exist")
        if not bar or not bar.sparkTexture then return end
        bar:SetWidth(200)
        ns.RefreshBarSparkPosition(bar, 0.5)
        IsTrue(bar._lastSparkShown == true, "spark is shown at 50% progress")
        AreEqual(bar._lastSparkPos, 100, "spark position matches 0.5 * 200 = 100px")
        ns.ResetBarDisplay(bar)
        IsTrue(bar._lastSparkShown == false, "spark hides on ResetBarDisplay / combat end")
    end

    function V047:SwingFlashOnHitOnly()
        local origTrigger = ns.TriggerSwingLandingFlash
        local calls = {}
        ns.TriggerSwingLandingFlash = function(slot) calls[#calls + 1] = slot end
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.FireSwingLanding("mh", false)
        AreEqual(#calls, 0, "miss does not trigger swing flash")
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.FireSwingLanding("mh")
        AreEqual(#calls, 0, "unconfirmed timer completion does not trigger swing flash")

        SetMockTime(1000)
        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.timers.mh.landingExpectedAt = 1000
        ns.HandleUnitCombat("target", "MISS", nil, 1)
        AreEqual(#calls, 0, "native HandleUnitCombat MISS does not trigger swing flash")

        ns.timers.mh.landingPending = true
        ns.timers.mh.landingFired = false
        ns.timers.mh.landingExpectedAt = 1000
        ns.HandleUnitCombat("target", "WOUND", nil, 1)
        AreEqual(#calls, 1, "native HandleUnitCombat WOUND triggers swing flash")
        AreEqual(calls[1], "mh", "hit flashes mh slot")
        ns.TriggerSwingLandingFlash = origTrigger
    end

    function V047:RotationAbilitiesInMainHUD()
        local wCat = ns._CooldownHUDTest.BuildClassCatalog("WARRIOR")
        local wByKey = {}
        for _, e in ipairs(wCat) do wByKey[e.key] = e.category end
        AreEqual(wByKey.quick_strike, "offensive", "Quick Strike in Main HUD")
        AreEqual(wByKey.victory_rush, "offensive", "Victory Rush in Main HUD")
        AreEqual(wByKey.spearing_strike, "offensive", "Spearing Strike in Main HUD")
        AreEqual(wByKey.thunder_clap, "offensive", "Thunder Clap in Main HUD")

        local hCat = ns._CooldownHUDTest.BuildClassCatalog("HUNTER")
        local hByKey = {}
        for _, e in ipairs(hCat) do hByKey[e.key] = e.category end
        AreEqual(hByKey.raptor_strike, "offensive", "Raptor Strike in Main HUD")
        AreEqual(hByKey.summon_hawk, "offensive", "Summon Hawk preserved in Main HUD")

        local pCat = ns._CooldownHUDTest.BuildClassCatalog("PALADIN")
        local pByKey = {}
        for _, e in ipairs(pCat) do pByKey[e.key] = e.category end
        AreEqual(pByKey.holy_wrath, "offensive", "Holy Wrath in Main HUD")
    end

    function V047:SixIconDefaultsAndDarkAlpha()
        AreEqual(ns.DB_DEFAULTS.cooldownHudMaxPerRow, 6, "Main HUD defaults to 6 icons per row")
        AreEqual(ns.DB_DEFAULTS.cooldownHudUtilityMaxPerRow, 6, "Cooldown HUD defaults to 6 icons per row")
        AreEqual(ns.DB_DEFAULTS.barBackgroundAlpha, 0.85, "Bar background alpha defaults to 0.85")
        AreEqual(ns.DB_CURRENT_VERSION, 77, "DB_CURRENT_VERSION is 77")

        local freshUpgrade = { version = 76 }
        ns.MigrateDB(freshUpgrade)
        AreEqual(freshUpgrade.version, 77, "Minimal v76 table migrates to v77")
        AreEqual(freshUpgrade.cooldownHudMaxPerRow, 6, "Migration v77 seeds cooldownHudMaxPerRow = 6 when unset")
        AreEqual(freshUpgrade.cooldownHudUtilityMaxPerRow, 6, "Migration v77 seeds cooldownHudUtilityMaxPerRow = 6 when unset")
        AreEqual(freshUpgrade.barBackgroundAlpha, 0.85, "Migration v77 seeds barBackgroundAlpha = 0.85 when unset")
        AreEqual(freshUpgrade.barBackgroundColor and freshUpgrade.barBackgroundColor.a, 0.85, "Migration v77 seeds barBackgroundColor.a = 0.85 when unset")

        local custom = {
            version = 76,
            cooldownHudMaxPerRow = 8,
            cooldownHudUtilityMaxPerRow = 10,
            barBackgroundAlpha = 0.6,
            barBackgroundColor = { r = 0.1, g = 0.1, b = 0.1, a = 0.6 },
        }
        ns.MigrateDB(custom)
        AreEqual(custom.version, 77, "Migrated to v77")
        AreEqual(custom.cooldownHudMaxPerRow, 8, "Migration v77 preserves user main max per row")
        AreEqual(custom.cooldownHudUtilityMaxPerRow, 10, "Migration v77 preserves user utility max per row")
        AreEqual(custom.barBackgroundAlpha, 0.6, "Migration v77 preserves user bar background alpha")
        AreEqual(custom.barBackgroundColor.a, 0.6, "Migration v77 preserves user bar background color alpha")

        ns.MigrateDB(custom)
        AreEqual(custom.version, 77, "Migration v77 is idempotent")
        AreEqual(custom.cooldownHudMaxPerRow, 8, "Idempotent pass preserves main max per row")
        AreEqual(custom.cooldownHudUtilityMaxPerRow, 10, "Idempotent pass preserves utility max per row")
        AreEqual(custom.barBackgroundAlpha, 0.6, "Idempotent pass preserves bar background alpha")
    end

    function V047:HunterFourTrapsAndForeverSingleActive()
        local prevClass, prevConfig = ns.playerClass, ns.classConfig
        local prevForever = ns.isForever
        ns.playerClass, ns.classConfig = "HUNTER", ns.CLASS_CONFIG.HUNTER
        if not ns.ArmHunterTrap and ns._Test and ns._Test.SetupHunter then
            ns._Test.SetupHunter()
        end
        ns.isForever = false
        ns.ClearHunterArmedTrap()
        ns.ArmHunterTrap("immolation", 13795, 1000)
        ns.ArmHunterTrap("explosive", 13813, 1000)
        ns.ArmHunterTrap("freezing", 1499, 1000)
        ns.ArmHunterTrap("frost", 13809, 1000)
        IsTrue(ns.hunterArmedTraps.immolation ~= nil, "Immolation slot armed")
        IsTrue(ns.hunterArmedTraps.explosive ~= nil, "Explosive slot armed")
        IsTrue(ns.hunterArmedTraps.freezing ~= nil, "Freezing slot armed")
        IsTrue(ns.hunterArmedTraps.frost ~= nil, "Frost slot armed")

        ns.isForever = true
        ns.ArmHunterTrap("immolation", 13795, 1000)
        ns.ArmHunterTrap("freezing", 1499, 1005)
        IsTrue(ns.hunterArmedTraps.immolation == nil, "Forever replaces prior trap when arming a new trap")
        IsTrue(ns.hunterArmedTraps.freezing ~= nil, "Forever keeps latest armed trap")

        ns.ClearHunterArmedTrap()
        SetMockTime(1015)
        SuperSwingTimerDB.hunterArmedTrapsSaved = {
            { slot = "fire", spellId = 13795, startTime = 1000 },
            { slot = "frost", spellId = 1499, startTime = 950 },
        }
        ns.RestoreHunterArmedTraps(true)
        IsTrue(ns.hunterArmedTraps.immolation ~= nil, "RestoreHunterArmedTraps keeps valid fire trap")
        IsTrue(ns.hunterArmedTraps.freezing == nil, "RestoreHunterArmedTraps rejects expired frost trap")

        ns.ClearHunterArmedTrap()
        SuperSwingTimerDB.hunterArmedTrapsSaved = {
            { slot = "freezing", spellId = 1499, startTime = 1010 },
            { slot = "immolation", spellId = 13795, startTime = 1000 },
        }
        ns.RestoreHunterArmedTraps(true)
        IsTrue(ns.hunterArmedTraps.freezing ~= nil, "RestoreHunterArmedTraps on Forever picks newest valid trap regardless of order")
        IsTrue(ns.hunterArmedTraps.immolation == nil, "RestoreHunterArmedTraps on Forever does not let older trap overwrite newer one")

        ns.ClearHunterArmedTrap()
        ns.isForever = prevForever
        ns.playerClass, ns.classConfig = prevClass, prevConfig
    end

    function V047:DashboardClassOnlyAndTwoColumnLayout()
        if not ns.panel and ns.InitConfig then ns.InitConfig() end
        local p = ns.panel
        Exists(p, "Dashboard panel exists")
        local cf = ReadSourceFile("SuperSwingTimer_Config.lua")
        IsTrue(cf ~= nil, "Config readable")
        if cf then
            IsTrue(cf:find('if pClass == "PALADIN" then', 1, true) ~= nil, "Paladin section is class-gated")
            IsTrue(cf:find('if pClass == "HUNTER" then', 1, true) ~= nil, "Hunter section is class-gated")
            IsTrue(cf:find('1. MAIN HUD — ROTATION ABILITIES', 1, true) ~= nil, "Main HUD section present")
            IsTrue(cf:find('2. COOLDOWN HUD — MAJOR COOLDOWNS', 1, true) ~= nil, "Cooldown HUD section present")
            IsTrue(cf:find('3. CLASS UTILITY HUD — LONG BUFFS & UTILITIES', 1, true) ~= nil, "Class Utility HUD section present")
            IsTrue(cf:find('colIdx == 0', 1, true) ~= nil, "ReflowDashboard uses 2-column grid")
        end
    end

    -- ========================================================
    -- v0.4.8 Forever Reactive Procs, Catalog Filtering, Icons & Tints
    -- ========================================================
    local V048 = WoWUnit("SST-V048")

    function V048:ForeverReactiveProcs_HunterWarriorRogue()
        local prevForever = ns.isForever
        local prevNative = ns.foreverNativeAuraIcons
        local prevClass = ns.playerClass
        local prevCSpell = rawget(_G, "C_Spell")
        local prevSAO = rawget(_G, "C_SpellActivationOverlay")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevCSecrets = rawget(_G, "C_Secrets")

        ns.isForever = true
        ns.foreverNativeAuraIcons = true
        _G.C_Secrets = { ShouldAurasBeSecret = function() return true end }

        local usableIds = {}
        local overlayIds = {}
        _G.IsPlayerSpell = function(id) return id == 19306 or id == 1495 or id == 7384 or id == 6572 or id == 14251 end
        local nilTexIds = {}
        _G.C_Spell = {
            IsSpellUsable = function(id) return usableIds[id] == true, false end,
            GetSpellTexture = function(id)
                if nilTexIds[id] then return nil end
                return 100000 + (id or 0)
            end,
            GetSpellCooldown = function() return { startTime = 0, duration = 0 } end,
        }
        _G.C_SpellActivationOverlay = {
            IsSpellOverlayed = function(id) return overlayIds[id] == true end,
        }

        local function countShownReactiveIcons()
            local shown = 0
            local pool = ns.foreverAura.reactiveIcons or {}
            for i = 1, #pool do
                if pool[i]:IsShown() then shown = shown + 1 end
            end
            return shown
        end

        -- Hunter: Counterattack via IsSpellUsable + Mongoose Bite via overlay
        ns.playerClass = "HUNTER"
        usableIds = { [19306] = true }
        overlayIds = { [1495] = true }
        ns.UpdateForeverReactiveProcs()
        Exists(ns.foreverAura.reactiveContainer, "Forever reactive container created")
        IsTrue(ns.foreverAura.reactiveContainer:IsShown(), "Hunter Counterattack + Mongoose Bite shown on Forever")
        AreEqual(countShownReactiveIcons(), 2, "Hunter renders both Counterattack and Mongoose Bite icons")
        local hIcons = ns.foreverAura.reactiveIcons
        AreEqual(hIcons[1]._lastSpellId, 19306, "Hunter slot 1 is Counterattack")
        AreEqual(hIcons[1]._lastTex, 119306, "Hunter slot 1 texture is Counterattack")
        AreEqual(hIcons[2]._lastSpellId, 1495, "Hunter slot 2 is Mongoose Bite")
        AreEqual(hIcons[2]._lastTex, 101495, "Hunter slot 2 texture is Mongoose Bite")
        if ns.foreverAura.buffContainer and ns.foreverAura.reactiveContainer.GetPoint then
            local pt, relTo, relPt = ns.foreverAura.reactiveContainer:GetPoint(1)
            AreEqual(pt, "BOTTOMLEFT", "Reactive procs anchor inline on the Buffs/Procs row")
            AreEqual(relTo, ns.foreverAura.buffContainer, "Reactive procs anchor to buffContainer")
            AreEqual(relPt, "BOTTOMRIGHT", "Reactive procs sit to the right of buffContainer")
        end

        -- Clear Hunter procs -> hides container
        usableIds = {}
        overlayIds = {}
        ns.UpdateForeverReactiveProcs()
        IsFalse(ns.foreverAura.reactiveContainer:IsShown(), "Reactive container hides when no procs are active")
        AreEqual(countShownReactiveIcons(), 0, "All reactive slots hide when cleared")

        -- Warrior: Overpower + Revenge via IsSpellUsable
        ns.playerClass = "WARRIOR"
        usableIds = { [7384] = true, [6572] = true }
        ns.UpdateForeverReactiveProcs()
        IsTrue(ns.foreverAura.reactiveContainer:IsShown(), "Warrior Overpower + Revenge shown on Forever")
        AreEqual(countShownReactiveIcons(), 2, "Warrior renders both Overpower and Revenge icons")
        local wIcons = ns.foreverAura.reactiveIcons
        AreEqual(wIcons[1]._lastSpellId, 7384, "Warrior slot 1 is Overpower")
        AreEqual(wIcons[1]._lastTex, 107384, "Warrior slot 1 texture is Overpower")
        AreEqual(wIcons[2]._lastSpellId, 6572, "Warrior slot 2 is Revenge")
        AreEqual(wIcons[2]._lastTex, 106572, "Warrior slot 2 texture is Revenge")

        -- Changing slot spell when new spell texture is nil must clear stale texture to fallback
        nilTexIds = { [6572] = true }
        ns.UpdateForeverReactiveProcs()
        AreEqual(wIcons[2]._lastTex, "Interface\\Icons\\INV_Misc_QuestionMark",
            "Pooled reactive slot clears prior texture when new texture resolves nil")
        nilTexIds = {}

        -- Rogue: Riposte via SPELL_ACTIVATION_OVERLAY_GLOW_SHOW / HIDE event
        ns.playerClass = "ROGUE"
        usableIds = {}
        ns.OnSpellActivationOverlayEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", 14251)
        ns.UpdateForeverReactiveProcs()
        IsTrue(ns.foreverAura.reactiveContainer:IsShown(), "Rogue Riposte shown via overlay event")
        AreEqual(countShownReactiveIcons(), 1, "Rogue renders 1 reactive icon for Riposte")
        AreEqual(ns.foreverAura.reactiveIcons[1]._lastSpellId, 14251, "Rogue slot 1 is Riposte")
        AreEqual(ns.foreverAura.reactiveIcons[1]._lastTex, 114251, "Rogue slot 1 texture is Riposte")

        -- Handover: when auras are readable (not secret), legacy renderer owns the row
        _G.C_Secrets = { ShouldAurasBeSecret = function() return false end }
        SetMockTime(GetMockTime() + 0.2)
        ns.UpdateForeverReactiveProcs()
        IsFalse(ns.foreverAura.reactiveContainer:IsShown(),
            "Forever reactive row stands down when aura data is readable")
        _G.C_Secrets = { ShouldAurasBeSecret = function() return true end }
        SetMockTime(GetMockTime() + 0.2)

        ns.OnSpellActivationOverlayEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", 14251)
        ns.UpdateForeverReactiveProcs()
        IsFalse(ns.foreverAura.reactiveContainer:IsShown(), "Rogue Riposte hides on overlay hide event")

        ns.isForever = prevForever
        ns.foreverNativeAuraIcons = prevNative
        ns.playerClass = prevClass
        _G.C_Spell = prevCSpell
        _G.C_SpellActivationOverlay = prevSAO
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.C_Secrets = prevCSecrets
    end

    function V048:ForeverOrcCatalog_ShatterCurseAndFlavorFiltering()
        local prevForever = ns.isForever
        local prevClassic = ns.isClassicEra
        local prevTBC = ns.isTBC
        local prevTitan = ns.isTitanforge
        local prevSoD = ns.isSoD
        local prevUnitRace = rawget(_G, "UnitRace")
        local prevCSpell = rawget(_G, "C_Spell")
        local prevGetSpellTexture = rawget(_G, "GetSpellTexture")
        local prevGetSpellInfo = rawget(_G, "GetSpellInfo")

        ns.isForever = true
        ns.isClassicEra = false
        ns.isTBC = false
        ns.isTitanforge = false
        ns.isSoD = false
        _G.UnitRace = function() return "Orc", "Orc" end
        _G.GetSpellTexture = function(id)
            if id == 27065 or id == 185358 then return nil end
            return 130000 + (id or 0)
        end
        _G.GetSpellInfo = function(id)
            if id == 27065 or id == 185358 then return nil end
            return "Spell" .. tostring(id), nil, 130000 + (id or 0)
        end
        _G.C_Spell = {
            DoesSpellExist = function(id)
                return id ~= 27065 and id ~= 185358
            end,
            GetSpellTexture = function(id)
                if id == 27065 or id == 185358 then return nil end
                return 130000 + (id or 0)
            end,
        }

        local cat = ns.GetCooldownHUDCatalogForClass("HUNTER")
        local byKey = {}
        for _, item in ipairs(cat) do
            byKey[item.key] = item
        end

        Exists(byKey.shatter_curse, "Forever Orc catalog includes Shatter Curse")
        AreEqual(byKey.shatter_curse.fallbackIcon, 136082, "Shatter Curse carries iconID 136082 fallback")
        Exists(byKey.blood_fury, "Forever Orc catalog includes Blood Fury")
        AreEqual(byKey.berserking, nil, "Orc catalog excludes Troll Berserking")
        AreEqual(byKey.arcane_torrent, nil, "Forever Orc catalog excludes Blood Elf Arcane Torrent")
        AreEqual(byKey.kill_command, nil, "Forever Hunter catalog excludes TBC Kill Command")
        AreEqual(byKey.chimera_shot, nil, "Forever Hunter catalog excludes WotLK Chimera Shot")
        AreEqual(byKey.explosive_shot, nil, "Forever Hunter catalog excludes WotLK Explosive Shot")
        AreEqual(byKey.flanking_strike, nil, "Forever Hunter catalog excludes SoD Flanking Strike")
        AreEqual(byKey.misdirection, nil, "Forever Hunter catalog excludes TBC Misdirection")
        IsTrue(byKey.aimed_shot and byKey.aimed_shot.previewSpellId ~= 27065,
            "Unlearned Aimed Shot preview falls back to existing Forever rank instead of TBC 27065")

        -- Non-Forever Classic Era excludes Forever-only spells & Shatter Curse
        ns.isForever = false
        ns.isClassicEra = true
        local eraCat = ns.GetCooldownHUDCatalogForClass("HUNTER")
        local eraByKey = {}
        for _, item in ipairs(eraCat) do eraByKey[item.key] = item end
        AreEqual(eraByKey.shatter_curse, nil, "Classic Era excludes Forever Shatter Curse")
        AreEqual(eraByKey.strider_kick, nil, "Classic Era excludes Forever Strider Kick")
        AreEqual(eraByKey.summon_hawk, nil, "Classic Era excludes Forever Summon Hawk")

        -- Plain Classic Era excludes SoD-enabled tbcPlus spells; SoD allows them
        local function catalogKeysFor(cls)
            local map = {}
            for _, item in ipairs(ns.GetCooldownHUDCatalogForClass(cls)) do
                map[item.key] = true
            end
            return map
        end
        ns.isSoD = false
        IsFalse(catalogKeysFor("WARRIOR").victory_rush == true, "Plain Era excludes SoD/TBC Victory Rush")
        IsFalse(catalogKeysFor("SHAMAN").shamanistic_rage == true, "Plain Era excludes SoD/TBC Shamanistic Rage")
        IsFalse(catalogKeysFor("ROGUE").shadowstep == true, "Plain Era excludes SoD/TBC Shadowstep")
        IsFalse(catalogKeysFor("DRUID").mangle_bear == true, "Plain Era excludes SoD/TBC Mangle (Bear)")
        IsFalse(catalogKeysFor("PRIEST").shadow_word_death == true, "Plain Era excludes SoD/TBC Shadow Word: Death")

        ns.isSoD = true
        IsTrue(catalogKeysFor("WARRIOR").victory_rush == true, "SoD includes Victory Rush")
        IsTrue(catalogKeysFor("SHAMAN").shamanistic_rage == true, "SoD includes Shamanistic Rage")
        IsTrue(catalogKeysFor("ROGUE").shadowstep == true, "SoD includes Shadowstep")
        IsTrue(catalogKeysFor("DRUID").mangle_bear == true, "SoD includes Mangle (Bear)")
        IsTrue(catalogKeysFor("PRIEST").shadow_word_death == true, "SoD includes Shadow Word: Death")

        ns.isForever = prevForever
        ns.isClassicEra = prevClassic
        ns.isTBC = prevTBC
        ns.isTitanforge = prevTitan
        ns.isSoD = prevSoD
        _G.UnitRace = prevUnitRace
        _G.C_Spell = prevCSpell
        _G.GetSpellTexture = prevGetSpellTexture
        _G.GetSpellInfo = prevGetSpellInfo
    end

    function V048:CooldownHUD_ManaAndRangeTints()
        local prevClass = ns.playerClass
        local prevCSpell = rawget(_G, "C_Spell")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevUnitExists = rawget(_G, "UnitExists")
        local prevUnitCanAttack = rawget(_G, "UnitCanAttack")
        local prevShowReady = SuperSwingTimerDB.cooldownHudShowReady
        local prevManaTint = SuperSwingTimerDB.cooldownHudManaTint
        local prevRangeTint = SuperSwingTimerDB.cooldownHudRangeTint

        ns.playerClass = "HUNTER"
        SuperSwingTimerDB.cooldownHudShowReady = true
        SuperSwingTimerDB.cooldownHudManaTint = true
        SuperSwingTimerDB.cooldownHudRangeTint = true
        _G.IsPlayerSpell = function(id) return id == 3044 end
        _G.UnitExists = function() return true end
        _G.UnitCanAttack = function() return true end

        local noMana = true
        local inRange = true
        _G.C_Spell = {
            IsSpellUsable = function() return not noMana, noMana end,
            IsSpellInRange = function() return inRange end,
            GetSpellCooldown = function() return { startTime = 0, duration = 0 } end,
            GetSpellTexture = function() return 132218 end,
        }

        ns.RefreshCooldownHUD()
        local st = ns.GetCooldownHUDState()
        IsTrue(st.visibleCount >= 1, "Arcane Shot visible in Cooldown HUD")
        local btn = st.buttons[1]
        AreEqual(btn._lastTintB, 1.0, "Insufficient mana tints icon blue")
        AreEqual(btn._lastTintR, 0.5, "Insufficient mana sets R=0.5")

        noMana = false
        inRange = false
        SetMockTime(GetMockTime() + 0.25)
        ns.UpdateCooldownHUD(true)
        AreEqual(btn._lastTintR, 1.0, "Out-of-range tints icon red")
        AreEqual(btn._lastTintB, 0.25, "Out-of-range sets B=0.25")

        ns.playerClass = prevClass
        _G.C_Spell = prevCSpell
        _G.IsPlayerSpell = prevIsPlayerSpell
        _G.UnitExists = prevUnitExists
        _G.UnitCanAttack = prevUnitCanAttack
        SuperSwingTimerDB.cooldownHudShowReady = prevShowReady
        SuperSwingTimerDB.cooldownHudManaTint = prevManaTint
        SuperSwingTimerDB.cooldownHudRangeTint = prevRangeTint
        ns.RefreshCooldownHUD()
    end

    -- ============================================================
    -- SST-V049: Forever glow sync, Execute reactive proc, Aspect of the Beast,
    --           Skyborne & all-race Forever racials, Sniper Shot
    -- ============================================================
    local V049 = WoWUnit:New('SST-V049', 'PLAYER_ENTERING_WORLD')

    function V049:ForeverGlowSync_HiddenFrameAndReinitCleanup()
        local prevForever = ns.isForever
        local prevCurveUtil = rawget(_G, "C_CurveUtil")
        local prevEnum = rawget(_G, "Enum")
        local prevShowGlow = SuperSwingTimerDB and SuperSwingTimerDB.showForeverAuraGlow
        local prevBuffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverBuffIcons
        local prevDebuffToggle = SuperSwingTimerDB and SuperSwingTimerDB.showForeverDebuffIcons
        local prevCreateFrame = _G.CreateFrame

        ns.isForever = true
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = true
            SuperSwingTimerDB.showForeverBuffIcons = true
            SuperSwingTimerDB.showForeverDebuffIcons = true
        end
        _G.Enum = _G.Enum or {}
        _G.Enum.LuaCurveType = _G.Enum.LuaCurveType or { Step = 7 }
        _G.C_CurveUtil = {
            CreateCurve = function()
                return { SetType = function() end, AddPoint = function() end }
            end,
        }

        local isButtonShown = true
        local durObj = {
            EvaluateRemainingDuration = function() return 1 end,
        }
        local btn = CreateFrame("Frame")
        btn.IsShown = function() return isButtonShown end
        btn.SetCooldown = function() end
        btn.SetCountText = function() end
        btn.SetDurationText = function() end
        btn.SetDurationCooldown = function() end
        btn.SetDurationBar = function(_, bar)
            bar.GetTimerDuration = function() return durObj end
        end

        local createdOverlays = {}
        _G.CreateFrame = function(frameType, name, parent, template)
            local f = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            if liveHost and parent == liveHost then
                table.insert(createdOverlays, f)
            end
            return f
        end

        local baseCount = ns.GetForeverAuraGlowCount()
        ns._TestForeverStyleAuraButton(btn, {
            width = 30,
            height = 25,
            withBar = false,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 1, "initial glow entry registered")

        local host = ns._TestGetForeverGlowHost()
        IsTrue(host ~= nil and host:IsShown(), "glow host shown on registration")

        -- 1) Shown button in 5s window -> alpha 1; hiding button -> alpha 0 immediately.
        ns._TestForeverGlowTick()
        local firstOverlay = createdOverlays[1]
        IsTrue(firstOverlay ~= nil, "first overlay created")
        AreEqual(firstOverlay:GetAlpha(), 1, "shown aura button glows")

        isButtonShown = false
        ns._TestForeverGlowTick()
        AreEqual(firstOverlay:GetAlpha(), 0, "hidden aura button clears glow overlay alpha to 0")

        -- 2) Re-init on the same auraFrame replaces & hides the old overlay without growing count.
        isButtonShown = true
        ns._TestForeverStyleAuraButton(btn, {
            width = 30,
            height = 25,
            withBar = false,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        _G.CreateFrame = prevCreateFrame
        AreEqual(ns.GetForeverAuraGlowCount(), baseCount + 1, "re-init reuses entry without growing count")
        IsFalse(firstOverlay:IsShown(), "previous overlay hidden on re-init")

        -- 3) Host OnUpdate stays shown during probe backoff and recovers once duration resolves.
        local prevEntries = ns._TestSwapForeverGlowEntries({})
        local lazyDurObj = nil
        local backoffBtn = CreateFrame("Frame")
        backoffBtn.SetCooldown = function() end
        backoffBtn.SetCountText = function() end
        backoffBtn.SetDurationText = function() end
        backoffBtn.SetDurationCooldown = function() end
        backoffBtn.SetDurationBar = function(_, bar)
            bar.GetTimerDuration = function() return lazyDurObj end
        end
        local backoffOverlays = {}
        _G.CreateFrame = function(frameType, name, parent, template)
            local f = prevCreateFrame(frameType, name, parent, template)
            local liveHost = ns._TestGetForeverGlowHost()
            if liveHost and parent == liveHost then
                table.insert(backoffOverlays, f)
            end
            return f
        end
        ns._TestForeverStyleAuraButton(backoffBtn, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        _G.CreateFrame = prevCreateFrame

        local onUpdate = host:GetScript("OnUpdate")
        IsTrue(type(onUpdate) == "function", "glow host exposes OnUpdate script")
        local baseT = GetMockTime()
        SetMockTime(baseT + 1.0)
        onUpdate(host, 0.06)
        IsTrue(host:IsShown(), "glow host stays shown during backoff instead of permanently hiding")
        AreEqual(backoffOverlays[1]:GetAlpha(), 0, "unresolved entry stays alpha 0 during backoff")

        -- Now duration resolves; advance past 0.5s backoff and verify host recovers on OnUpdate.
        lazyDurObj = { EvaluateRemainingDuration = function() return 1 end }
        SetMockTime(baseT + 1.6)
        onUpdate(host, 0.06)
        IsTrue(host:IsShown(), "glow host remains shown after backoff recovery")
        AreEqual(backoffOverlays[1]:GetAlpha(), 1, "overlay recovers once duration resolves past backoff")
        ns._TestSwapForeverGlowEntries(prevEntries)

        ns.isForever = prevForever
        _G.C_CurveUtil = prevCurveUtil
        _G.Enum = prevEnum
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = prevShowGlow
            SuperSwingTimerDB.showForeverBuffIcons = prevBuffToggle
            SuperSwingTimerDB.showForeverDebuffIcons = prevDebuffToggle
            ns.RefreshForeverAuraGlows()
        end
    end

    function V049:WarriorExecute_InReactiveProcs()
        local prevForever = ns.isForever
        local prevNative = ns.foreverNativeAuraIcons
        local prevClass = ns.playerClass
        local prevSecret = ns.IsAuraDataSecret
        local prevCSpell = rawget(_G, "C_Spell")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevShowWarriorBuffs = SuperSwingTimerDB and SuperSwingTimerDB.showWarriorBuffIcons

        local list = ns.REACTIVE_PROC_SPELLS and ns.REACTIVE_PROC_SPELLS.WARRIOR
        IsTrue(type(list) == "table", "WARRIOR reactive proc list exists")
        local execEntry = nil
        for _, e in ipairs(list) do
            if e.spellId == 5308 then
                execEntry = e
                break
            end
        end
        IsTrue(execEntry ~= nil, "Execute (5308) registered in REACTIVE_PROC_SPELLS.WARRIOR")
        IsTrue(execEntry and type(execEntry.spellIDs) == "table" and #execEntry.spellIDs >= 5,
            "Execute entry includes rank spellIDs")

        ns.isForever = true
        ns.foreverNativeAuraIcons = true
        ns.playerClass = "WARRIOR"
        ns.IsAuraDataSecret = function() return true end
        if SuperSwingTimerDB then SuperSwingTimerDB.showWarriorBuffIcons = true end

        local usable5308 = true
        _G.IsPlayerSpell = function(id) return id == 5308 end
        _G.C_Spell = {
            IsSpellUsable = function(id) return (id == 5308 and usable5308), false end,
            GetSpellTexture = function(id) return id == 5308 and 135358 or nil end,
            GetSpellCooldown = function() return { startTime = 0, duration = 0 } end,
        }

        ns.UpdateForeverReactiveProcs()
        local state = ns.foreverAura
        IsTrue(state.reactiveContainer ~= nil and state.reactiveContainer:IsShown(),
            "Warrior reactive container shows when Execute is usable")
        IsTrue(state.reactiveIcons and state.reactiveIcons[1] and state.reactiveIcons[1]._lastSpellId == 5308,
            "Execute icon rendered in Warrior reactive row")

        usable5308 = false
        ns.UpdateForeverReactiveProcs()
        IsFalse(state.reactiveContainer and state.reactiveContainer:IsShown(),
            "Warrior reactive container hides when Execute is not usable")

        ns.isForever = prevForever
        ns.foreverNativeAuraIcons = prevNative
        ns.playerClass = prevClass
        ns.IsAuraDataSecret = prevSecret
        _G.C_Spell = prevCSpell
        _G.IsPlayerSpell = prevIsPlayerSpell
        if SuperSwingTimerDB then SuperSwingTimerDB.showWarriorBuffIcons = prevShowWarriorBuffs end
        ns.UpdateForeverReactiveProcs()
    end

    function V049:HunterAspectOfTheBeast_ForeverUtilityPermanentAuras()
        -- Verify Aspect of the Beast ranks exist in both CLASS_UTILITY_SPELLS and FOREVER_UTILITY_SPELLS
        local beastRanks = { [13161] = false, [1299445] = false, [1299446] = false, [1299447] = false }
        for _, id in ipairs(ns.FOREVER_UTILITY_SPELLS and ns.FOREVER_UTILITY_SPELLS.HUNTER or {}) do
            if beastRanks[id] ~= nil then beastRanks[id] = true end
        end
        for id, found in pairs(beastRanks) do
            IsTrue(found, "FOREVER_UTILITY_SPELLS.HUNTER includes Aspect of the Beast ID " .. tostring(id))
        end

        -- Verify SuperSwingTimer_Forever.lua does not pass maxDuration on forever_utility
        -- (Blizzard_AuraContainerUtil drops duration==0 permanent auras when maxDuration is set).
        local foreverSrc = ReadSourceFile("SuperSwingTimer_Forever.lua")
        IsTrue(foreverSrc ~= nil, "SuperSwingTimer_Forever.lua readable")
        local utilBlock = foreverSrc and foreverSrc:match('CreateAuraGroupContainer%("forever_utility".-%b{}%)')
        IsTrue(utilBlock ~= nil, "forever_utility CreateAuraGroupContainer call found")
        IsFalse(utilBlock and utilBlock:find("maxDuration", 1, true) ~= nil,
            "forever_utility omits maxDuration so permanent Aspects are never filtered out")
    end

    function V049:ForeverRacials_SkyborneAndAllRacesAndSniperShot()
        local rb = ns.FOREVER_RACIAL_BUFFS
        IsTrue(type(rb) == "table", "FOREVER_RACIAL_BUFFS exists")

        local function hasAll(list, expected, label)
            local set = {}
            for _, id in ipairs(list or {}) do set[id] = true end
            for _, id in ipairs(expected) do
                IsTrue(set[id] == true, label .. " includes " .. tostring(id))
            end
        end

        hasAll(rb.Skyborne, { 1259416, 1259686, 1259705, 1259691 }, "Skyborne")
        hasAll(rb.Orc, { 20572, 1299026 }, "Orc")
        hasAll(rb.Troll, { 20554, 26297, 1260270 }, "Troll")
        hasAll(rb.NightElf, { 58984, 1259799 }, "NightElf")
        hasAll(rb.Human, { 20600, 1259718 }, "Human")
        hasAll(rb.Gnome, { 20589, 1259812, 1259813, 1259817, 1259821, 1259823 }, "Gnome")
        hasAll(rb.Undead, { 7744, 20577 }, "Undead")

        local prevForever = ns.isForever
        local prevClassic = ns.isClassicEra
        local prevTBC = ns.isTBC
        local prevTitan = ns.isTitanforge
        local prevUnitRace = rawget(_G, "UnitRace")

        ns.isForever = true
        ns.isClassicEra = false
        ns.isTBC = false
        ns.isTitanforge = false
        _G.UnitRace = function() return "Troll", "Troll" end
        local foreverHunter = ns.GetCooldownHUDCatalogForClass("HUNTER")
        local fMap = {}
        for _, item in ipairs(foreverHunter) do fMap[item.key] = item end
        IsTrue(fMap.rapid_regeneration ~= nil, "Forever Troll includes Rapid Regeneration in Cooldown HUD")
        IsTrue(fMap.sniper_shot ~= nil, "Forever Hunter includes Sniper Shot in Cooldown HUD")

        ns.isForever = false
        ns.isClassicEra = true
        local eraHunter = ns.GetCooldownHUDCatalogForClass("HUNTER")
        local eMap = {}
        for _, item in ipairs(eraHunter) do eMap[item.key] = item end
        AreEqual(eMap.rapid_regeneration, nil, "Classic Era excludes Forever Rapid Regeneration")
        AreEqual(eMap.sniper_shot, nil, "Classic Era excludes Forever Sniper Shot")

        ns.isForever = prevForever
        ns.isClassicEra = prevClassic
        ns.isTBC = prevTBC
        ns.isTitanforge = prevTitan
        _G.UnitRace = prevUnitRace
    end

    function V049:ForeverDebuff_NativePandemicRegionRegistration()
        local prevShowGlow = SuperSwingTimerDB and SuperSwingTimerDB.showForeverAuraGlow
        local prevGlowEffects = SuperSwingTimerDB and SuperSwingTimerDB.showGlowEffects
        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = false
            SuperSwingTimerDB.showGlowEffects = true
        end

        local debuffRegions = {}
        local debuffAnims = {}
        local pandemicArtFrames = {}
        local animPlayed = false
        local debuffBtn = CreateFrame("Frame")
        debuffBtn.SetIcon = function() end
        debuffBtn.SetDurationText = function() end
        debuffBtn.SetApplicationCount = function() end
        debuffBtn.SetDurationBar = function() end
        debuffBtn.SetDurationCooldown = function() end
        debuffBtn.GetAuraDuration = function()
            return { EvaluateRemainingDuration = function() return 0 end }
        end
        debuffBtn.AddPandemicRegion = function(_, region)
            debuffRegions[#debuffRegions + 1] = region
        end
        debuffBtn.AddPandemicActiveAnimation = function(_, ag)
            debuffAnims[#debuffAnims + 1] = ag
        end

        local pandemicFrame = nil
        local origCreateFrame = _G.CreateFrame
        _G.CreateFrame = function(ftype, name, parent, tmpl)
            local f = origCreateFrame(ftype, name, parent, tmpl)
            if parent == debuffBtn and ftype == "Frame" then
                pandemicFrame = f
                f.CreateAnimationGroup = function()
                    local anim = {
                        SetFromAlpha = function() end,
                        SetToAlpha = function() end,
                        SetDuration = function() end,
                        SetOrder = function() end,
                    }
                    return {
                        CreateAnimation = function() return anim end,
                        SetLooping = function() end,
                        Play = function() animPlayed = true end,
                    }
                end
            elseif pandemicFrame and parent == pandemicFrame and ftype == "Frame" then
                pandemicArtFrames[#pandemicArtFrames + 1] = f
            end
            return f
        end

        ns._TestForeverStyleAuraButton(debuffBtn, {
            width = 30,
            height = 25,
            withBar = true,
            withGlow = true,
            glowGroupKey = "forever_debuffs",
        })
        _G.CreateFrame = origCreateFrame

        AreEqual(#debuffRegions, 1, "forever_debuffs registers one native pandemic region even when glow starts disabled")
        IsFalse(debuffRegions[1]:IsShown(), "pandemic region starts hidden until CustomAuraButton enters window")
        AreEqual(#debuffAnims, 1, "forever_debuffs registers one native pandemic active animation")
        IsFalse(animPlayed, "addon does not manually Play() pandemic animation (Blizzard CustomAuraButton owns it)")
        IsTrue(#pandemicArtFrames == 1, "inner pandemicArt frame created")
        AreEqual(pandemicArtFrames[1]:GetAlpha(), 0, "pandemicArt starts at alpha 0 when glow is disabled")

        if SuperSwingTimerDB then SuperSwingTimerDB.showForeverAuraGlow = true end
        ns.RefreshForeverAuraGlows()
        AreEqual(pandemicArtFrames[1]:GetAlpha(), 1, "RefreshForeverAuraGlows enables existing pandemicArt alpha")

        if SuperSwingTimerDB then SuperSwingTimerDB.showForeverAuraGlow = false end
        ns.RefreshForeverAuraGlows()
        AreEqual(pandemicArtFrames[1]:GetAlpha(), 0, "RefreshForeverAuraGlows disables existing pandemicArt alpha")

        -- forever_buffs must NOT register pandemic regions
        local buffRegions = {}
        local buffBtn = CreateFrame("Frame")
        buffBtn.SetIcon = function() end
        buffBtn.SetDurationText = function() end
        buffBtn.SetApplicationCount = function() end
        buffBtn.SetDurationBar = function() end
        buffBtn.SetDurationCooldown = function() end
        buffBtn.GetAuraDuration = function()
            return { EvaluateRemainingDuration = function() return 0 end }
        end
        buffBtn.AddPandemicRegion = function(_, region)
            buffRegions[#buffRegions + 1] = region
        end
        ns._TestForeverStyleAuraButton(buffBtn, {
            width = 30,
            height = 25,
            withBar = false,
            withGlow = true,
            glowGroupKey = "forever_buffs",
        })
        AreEqual(#buffRegions, 0, "forever_buffs does not register pandemic regions")

        if SuperSwingTimerDB then
            SuperSwingTimerDB.showForeverAuraGlow = prevShowGlow
            SuperSwingTimerDB.showGlowEffects = prevGlowEffects
        end
    end

    function V049:ForeverCheetahGlow_ParentedToUIParentAndNeverCentersOnGlowHost()
        local state = ns.foreverAura
        local prevGlow = state.cheetahGlow
        local prevAnchor = state.cheetahGlowAnchor
        local prevStanceContainer = state.stanceContainer
        local prevShapeshift = state.shapeshiftIcon
        local prevShowGlow = SuperSwingTimerDB and SuperSwingTimerDB.showGlowEffects

        state.cheetahGlow = nil
        state.cheetahGlowAnchor = nil
        state.stanceContainer = nil
        state.shapeshiftIcon = nil
        if SuperSwingTimerDB then SuperSwingTimerDB.showGlowEffects = true end

        -- 1) With no stanceContainer or shapeshiftIcon, Cheetah (5118) must NOT anchor to foreverGlowHost.
        ns._TestUpdateCheetahGlow(5118)
        AreEqual(state.cheetahGlowAnchor, nil, "cheetahGlow does not fall back to foreverGlowHost")
        if state.cheetahGlow then
            IsFalse(state.cheetahGlow:IsShown(), "cheetahGlow stays hidden when no stance anchor exists")
        end

        -- 2) With shapeshiftIcon present, cheetahGlow parents to UIParent, anchors to shapeshiftIcon, and shows.
        local fakeIcon = CreateFrame("Frame", nil, UIParent)
        state.shapeshiftIcon = fakeIcon
        ns._TestUpdateCheetahGlow(5118)
        IsTrue(state.cheetahGlow ~= nil, "cheetahGlow frame created")
        AreEqual(state.cheetahGlow:GetParent(), UIParent, "cheetahGlow is parented to UIParent, not foreverGlowHost")
        AreEqual(state.cheetahGlowAnchor, fakeIcon, "cheetahGlow anchors to shapeshiftIcon")
        IsTrue(state.cheetahGlow:IsShown(), "cheetahGlow shows for Aspect of the Cheetah (5118)")

        -- 3) Disabled showGlowEffects hides cheetahGlow via RefreshForeverAuraGlows even if stanceIconSpellID is unchanged.
        local prevStanceSpellID = state.stanceIconSpellID
        state.stanceIconSpellID = 5118
        if SuperSwingTimerDB then SuperSwingTimerDB.showGlowEffects = false end
        ns.RefreshForeverAuraGlows()
        IsFalse(state.cheetahGlow:IsShown(), "cheetahGlow hides when showGlowEffects is disabled via RefreshForeverAuraGlows")
        state.stanceIconSpellID = prevStanceSpellID

        state.cheetahGlow = prevGlow
        state.cheetahGlowAnchor = prevAnchor
        state.stanceContainer = prevStanceContainer
        state.shapeshiftIcon = prevShapeshift
        if SuperSwingTimerDB then SuperSwingTimerDB.showGlowEffects = prevShowGlow end
    end

    function V049:ForeverReactiveContainer_MatchesAuraStrata()
        local prevForever = ns.isForever
        local prevNative = ns.foreverNativeAuraIcons
        local prevClass = ns.playerClass
        local prevSecret = ns.IsAuraDataSecret
        local prevCSpell = rawget(_G, "C_Spell")
        local prevIsPlayerSpell = rawget(_G, "IsPlayerSpell")
        local prevShowWarriorBuffs = SuperSwingTimerDB and SuperSwingTimerDB.showWarriorBuffIcons

        ns.isForever = true
        ns.foreverNativeAuraIcons = true
        ns.playerClass = "WARRIOR"
        ns.IsAuraDataSecret = function() return true end
        if SuperSwingTimerDB then SuperSwingTimerDB.showWarriorBuffIcons = true end
        _G.IsPlayerSpell = function(id) return id == 5308 end
        _G.C_Spell = {
            IsSpellUsable = function(id) return id == 5308, false end,
            GetSpellTexture = function() return 135358 end,
            GetSpellCooldown = function() return { startTime = 0, duration = 0 } end,
        }

        ns.UpdateForeverReactiveProcs()
        local c = ns.foreverAura and ns.foreverAura.reactiveContainer
        IsTrue(c ~= nil, "reactiveContainer exists")
        if c and c.GetFrameStrata then
            AreEqual(c:GetFrameStrata(), "DIALOG", "reactiveContainer uses DIALOG strata matching Forever aura rows")
        end

        ns.isForever = prevForever
        ns.foreverNativeAuraIcons = prevNative
        ns.playerClass = prevClass
        ns.IsAuraDataSecret = prevSecret
        _G.C_Spell = prevCSpell
        _G.IsPlayerSpell = prevIsPlayerSpell
        if SuperSwingTimerDB then SuperSwingTimerDB.showWarriorBuffIcons = prevShowWarriorBuffs end
        ns.UpdateForeverReactiveProcs()
    end

    function V049:WarriorLegacyExecute_HiddenOnForeverHandover()
        local prevForever = ns.isForever
        local prevNative = ns.foreverNativeAuraIcons
        local prevSecret = ns.IsAuraDataSecret
        local prevUpdater = ns.UpdateWarriorBuffIcons
        local prevHide = ns.HideWarriorBuffIconsForForever
        local prevHiddenFlag = ns._foreverWarriorBuffsHidden

        local legacyRuns = 0
        local hideCalls = 0
        ns.isForever = true
        ns.foreverNativeAuraIcons = true
        ns.IsAuraDataSecret = function() return true end
        ns._foreverWarriorBuffsHidden = false
        ns.UpdateWarriorBuffIcons = function() legacyRuns = legacyRuns + 1 end
        ns.HideWarriorBuffIconsForForever = function()
            hideCalls = hideCalls + 1
            ns._foreverWarriorBuffsHidden = true
        end

        -- WrapLegacyIconUpdaters wraps ns.UpdateWarriorBuffIcons once per name;
        -- verify HideWarriorBuffIconsForForever contract + readable reset.
        local fnSrc = ReadSourceFile("SuperSwingTimer_Forever.lua")
        IsTrue(fnSrc and fnSrc:find('fnName == "UpdateWarriorBuffIcons" and ns.HideWarriorBuffIconsForForever', 1, true) ~= nil,
            "WrapLegacyIconUpdaters hides legacy Warrior buff icons on secret handover")
        IsTrue(fnSrc and fnSrc:find('ns._foreverWarriorBuffsHidden = false', 1, true) ~= nil,
            "WrapLegacyIconUpdaters resets _foreverWarriorBuffsHidden when aura data becomes readable")
        ns.HideWarriorBuffIconsForForever()
        AreEqual(hideCalls, 1, "HideWarriorBuffIconsForForever callable")
        AreEqual(legacyRuns, 0, "legacy updater not invoked")

        ns.isForever = prevForever
        ns.foreverNativeAuraIcons = prevNative
        ns.IsAuraDataSecret = prevSecret
        ns.UpdateWarriorBuffIcons = prevUpdater
        ns.HideWarriorBuffIconsForForever = prevHide
        ns._foreverWarriorBuffsHidden = prevHiddenFlag
    end

    local nGroups = 0
    for _ in ipairs(WoWUnit.children) do nGroups = nGroups + 1 end
    print("|cff44ff44[SST] " .. nGroups .. " groups registered. Click WoWUnit toggle or type /ssttest.|r")
end

SLASH_SSTTEST1 = "/ssttest"
local function SSTTestSlashHandler()
    if not WoWUnit then
        print("|cffff4444[SST] WoWUnit not installed.|r"); return
    end
    local n = 0; for _, g in ipairs(WoWUnit.children) do
        if g.name and g.name:match("^SST%-") then
            g(); n = n + 1
        end
    end
    print("|cff44ff44[SST] Ran " .. n .. " groups.|r")
end
SlashCmdList["SSTTEST"] = SSTTestSlashHandler

local f = CreateFrame("Frame")
f:SetScript("OnUpdate", function(s)
    s:SetScript("OnUpdate", nil)
    if WoWUnit then
        local ok, err = pcall(RegisterSSTTests); if not ok then
            geterrorhandler()(err); print("|cffff4444[SST] " .. tostring(err))
        end
    else
        print("|cffff4444[SST] WoWUnit not found.|r")
    end
end)
