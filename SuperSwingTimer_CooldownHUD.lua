-- ============================================================
-- SuperSwingTimer_CooldownHUD.lua
-- Enterprise-grade centered dynamic Class Cooldowns HUD:
--   • Positioned & horizontally centered below the player power bar
--     (with smart swing-bar fallback & optional detached Move Mode)
--   • Dynamic known-only filtering (works cleanly while leveling
--     across Classic Era/SoD, TBC Anniversary, Titanforge WotLK,
--     and WoW Forever with rank & override deduplication)
--   • Inverted cooldown swipe (SetReverse(false) + dark swipe so
--     icons start dark on cooldown and light up as cooldown lowers)
--   • 5-second coming-ready gold glow (secret-safe DurationObject
--     step curve on WoW Forever; edge-triggered Glow on Classic+)
-- ============================================================
local _, ns = ...

---@type fun(list: number[], i?: integer, j?: integer): ...number
local unpack = rawget(_G, "unpack") or rawget(table, "unpack")
local math_ceil = math.ceil
local math_floor = math.floor
local math_max = math.max
local math_min = math.min
---@alias SSTCornerPoint "TOPLEFT"|"TOPRIGHT"|"BOTTOMLEFT"|"BOTTOMRIGHT"

local COOLDOWN_EXPIRING_GLOW_SECONDS = 5
local COOLDOWN_UPDATE_INTERVAL = 0.05 -- 20 Hz active refresh; sleeps when idle
local COOLDOWN_GLOW_GOLD = { 1.0, 0.82, 0.15, 1.0 }
local COOLDOWN_SWIPE_COLOR = { 0.0, 0.0, 0.0, 0.82 }
local COOLDOWN_HUD_FRAME_STRATA = "MEDIUM"
local COOLDOWN_HUD_BASE_LEVEL = 25
local DEFAULT_FALLBACK_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

-- ============================================================
-- Cross-Client Class Cooldown Catalog
-- Ordered by combat/rotational importance. Only spells actually
-- known by the player (rank & override deduplicated) are shown.
-- ============================================================
-- Ported from SwedgeTimer utility_hud RACIAL_SLOTS (DB2-verified Forever
-- ids; CLASSIC buckets byte-identical). Race gating is by spell-known
-- resolution (unlearned racials never paint), matching Swedge's outcome
-- without an explicit race-token merge. Forever-only actives carry
-- foreverOnly so they can never resolve on Classic clients; the Eureka!
-- variants are class-locked exactly as Swedge ships them (Warrior/Rogue
-- Forever primaries; no Classic Eureka exists).
local SHARED_RACIAL_CATALOG = {
    { key = "blood_fury",       name = "Blood Fury",          category = "utility",   races = { Orc = true }, spellIDs = { 20572, 33697, 33702, 23234 } },
    { key = "shatter_curse",    name = "Shatter Curse",       category = "defensive", foreverOnly = true, races = { Orc = true }, spellIDs = { 1299026 }, fallbackIcon = 136082 },
    { key = "berserking",       name = "Berserking",          category = "utility",   races = { Troll = true }, spellIDs = { 20554, 26297, 26635, 20555, 20557, 20558 } },
    { key = "rapid_regeneration", name = "Rapid Regeneration", category = "defensive", foreverOnly = true, races = { Troll = true }, spellIDs = { 1260270 } },
    { key = "arcane_torrent",   name = "Arcane Torrent",      category = "utility",   tbcPlus = true, excludeForever = true, races = { BloodElf = true }, spellIDs = { 28730, 25046, 50613 } },
    { key = "war_stomp",        name = "War Stomp",           category = "utility",   races = { Tauren = true }, spellIDs = { 20549 } },
    { key = "stoneform",        name = "Stoneform",           category = "defensive", races = { Dwarf = true }, spellIDs = { 20594 } },
    { key = "will_of_forsaken", name = "Will of the Forsaken", category = "defensive", races = { Scourge = true, Undead = true }, spellIDs = { 7744 } },
    { key = "cannibalize",      name = "Cannibalize",         category = "defensive", races = { Scourge = true, Undead = true }, spellIDs = { 20577 } },
    { key = "escape_artist",    name = "Escape Artist",       category = "utility",   races = { Gnome = true }, spellIDs = { 20589 } },
    { key = "gift_of_naaru",    name = "Gift of the Naaru",   category = "defensive", tbcPlus = true, excludeForever = true, races = { Draenei = true }, spellIDs = { 28880 } },
    { key = "perception",       name = "Perception",          category = "utility",   races = { Human = true }, spellIDs = { 20600 } },
    { key = "shadowmeld",       name = "Shadowmeld",          category = "defensive", races = { NightElf = true }, spellIDs = { 20580, 58984 } },
    { key = "eureka_warrior",   name = "Eureka!",             category = "utility",   foreverOnly = true, classes = { WARRIOR = true }, races = { Gnome = true }, spellIDs = { 1259813 } },
    { key = "eureka_rogue",     name = "Eureka!",             category = "utility",   foreverOnly = true, classes = { ROGUE = true }, races = { Gnome = true }, spellIDs = { 1259812 } },
    { key = "eureka_mage",      name = "Eureka!",             category = "utility",   foreverOnly = true, classes = { MAGE = true }, races = { Gnome = true }, spellIDs = { 1259817 } },
    { key = "eureka_warlock",   name = "Eureka!",             category = "utility",   foreverOnly = true, classes = { WARLOCK = true }, races = { Gnome = true }, spellIDs = { 1259821 } },
    { key = "eureka_priest",    name = "Eureka!",             category = "utility",   foreverOnly = true, classes = { PRIEST = true }, races = { Gnome = true }, spellIDs = { 1259823 } },
    { key = "elunes_light",     name = "Elune's Light",       category = "defensive", foreverOnly = true, races = { NightElf = true }, spellIDs = { 1259799 } },
    { key = "will_to_survive",  name = "Will to Survive",     category = "defensive", foreverOnly = true, races = { Human = true }, spellIDs = { 1259718 } },
    { key = "read_leyline",     name = "Read Leyline",        category = "utility",   foreverOnly = true, requireKnown = true, spellIDs = { 1259705 } },
    { key = "skysight",         name = "Skysight",            category = "utility",   foreverOnly = true, requireKnown = true, spellIDs = { 1259686 } },
    { key = "walk_on_air",      name = "Walk on Air",         category = "utility",   foreverOnly = true, requireKnown = true, spellIDs = { 1259416 } },
}

-- Item slots (trinkets + consumables), ported from SwedgeTimer's shipped
-- tables (utility_hud CONSUMABLE_SLOTS, DB2/audit-verified per family).
-- CLASSIC buckets are deliberately EMPTY skeletons: no classic-family item
-- ID is cited in either addon's research, and a wrong ID must hide the
-- slot (fail-closed), never show a wrong item. Probe GetItemInfo in-client
-- on Era before filling CLASSIC. Resolution is live: trinkets show only
-- when equipped, consumables only when carried (weakest-first ladder).
local SHARED_ITEM_CATALOG = {
    { key = "trinket1", name = "Trinket 1", category = "utility", kind = "item", invSlot = 13 },
    { key = "trinket2", name = "Trinket 2", category = "utility", kind = "item", invSlot = 14 },
    { key = "consumable_healing_potion", name = "Healing Potion", category = "defensive", kind = "item",
        items = { FOREVER = { 118, 858, 929, 1710, 3928, 13446 }, TBC = { 22797 }, CLASSIC = {} } },
    { key = "consumable_dps_potion", name = "DPS Potion", category = "utility", kind = "item",
        itemsByClass = {
            WARRIOR = { FOREVER = { 5631, 5633, 13442 }, TBC = { 22838, 22849 }, CLASSIC = {} },
            ROGUE   = { FOREVER = { 250938, 250939, 250940, 250941, 250942, 250943 }, TBC = { 22838 }, CLASSIC = {} },
            HUNTER  = { FOREVER = { 250938, 250939, 250940, 250941, 250942, 250943 }, TBC = { 22838 }, CLASSIC = {} },
            PALADIN = { FOREVER = { 250937 }, TBC = { 22838, 22849 }, CLASSIC = {} },
            SHAMAN  = { FOREVER = { 250937 }, TBC = { 22838, 22839 }, CLASSIC = {} },
            DRUID   = { FOREVER = { 5631, 5633, 13442, 250937 }, TBC = { 22838, 22849 }, CLASSIC = {} },
        } },
    { key = "consumable_healthstone", name = "Healthstone", category = "defensive", kind = "item",
        items = { FOREVER = { 9421 }, TBC = { 22105, 22788 }, CLASSIC = {} } },
    { key = "consumable_thistle_tea", name = "Thistle Tea", category = "utility", kind = "item",
        classes = { ROGUE = true },
        itemsByClass = {
            ROGUE = { FOREVER = { 7676 }, TBC = {}, CLASSIC = {} },
        } },
}

local CLASS_COOLDOWN_CATALOG = {
    WARRIOR = {
        { key = "mortal_strike",      name = "Mortal Strike",        category = "offensive", spellIDs = { 12294, 21551, 21552, 21553, 25248, 30330 } },
        { key = "bloodthirst",        name = "Bloodthirst",          category = "offensive", spellIDs = { 23881, 23892, 23893, 23894, 30335 } },
        { key = "shield_slam",        name = "Shield Slam",          category = "offensive", spellIDs = { 23922, 23923, 23924, 23925, 25258, 30356 } },
        { key = "whirlwind",          name = "Whirlwind",            category = "offensive", spellIDs = { 1680 } },
        { key = "bladestorm",         name = "Bladestorm",           category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 46924 } },
        { key = "raging_blow",        name = "Raging Blow",          category = "offensive", sodOnly = true, excludeForever = true, spellIDs = { 402911 } },
        { key = "quick_strike",       name = "Quick Strike",         category = "offensive", sodOnly = true, excludeForever = true, spellIDs = { 429765 } },
        { key = "victory_rush",       name = "Victory Rush",         category = "offensive", tbcPlus = true, allowSoD = true, spellIDs = { 402927, 34428 } },
        { key = "spearing_strike",    name = "Spearing Strike",      category = "offensive", foreverOnly = true, spellIDs = { 1310222 } },
        { key = "death_wish",         name = "Death Wish",           category = "utility",   spellIDs = { 12292 } },
        { key = "recklessness",       name = "Recklessness",         category = "utility",   spellIDs = { 1719 } },
        { key = "sweeping_strikes",   name = "Sweeping Strikes",     category = "utility",   spellIDs = { 12328 } },
        { key = "reckless_swings",    name = "Reckless Swings",      category = "utility",   foreverOnly = true, spellIDs = { 1329555 } },
        { key = "bloodrage",          name = "Bloodrage",            category = "utility",   spellIDs = { 2687 } },
        { key = "thunder_clap",       name = "Thunder Clap",         category = "offensive", spellIDs = { 6343, 8198, 8204, 8205, 11580, 11581, 25264 } },
        { key = "pummel",             name = "Pummel",               category = "utility",   spellIDs = { 6552, 6554 } },
        { key = "taunt",              name = "Taunt",                category = "utility",   spellIDs = { 355 } },
        { key = "challenging_shout",  name = "Challenging Shout",    category = "utility",   spellIDs = { 1161 } },
        { key = "intercept",          name = "Intercept",            category = "utility",   spellIDs = { 20252, 20616, 20617, 25272, 25275 } },
        { key = "berserker_rage",     name = "Berserker Rage",       category = "utility",   spellIDs = { 18499 } },
        { key = "shield_block",       name = "Shield Block",         category = "defensive", spellIDs = { 2565 } },
        { key = "spell_reflection",   name = "Spell Reflection",     category = "defensive", tbcPlus = true, excludeForever = true, spellIDs = { 23920 } },
        { key = "retaliation",        name = "Retaliation",          category = "defensive", spellIDs = { 20230 } },
        { key = "last_stand",         name = "Last Stand",           category = "defensive", spellIDs = { 12975 } },
        { key = "enraged_regen",      name = "Enraged Regeneration", category = "defensive", wotlkOrSoD = true, spellIDs = { 402913, 55694 } },
        { key = "shield_wall",        name = "Shield Wall",          category = "defensive", spellIDs = { 871 } },
    },
    PALADIN = {
        { key = "judgement",          name = "Judgement",            category = "offensive", spellIDs = { 20271, 20272, 34413, 54158 } },
        { key = "holy_strike",        name = "Holy Strike",          category = "offensive", foreverOnly = true, spellIDs = { 679 } },
        { key = "holy_shock",         name = "Holy Shock",           category = "offensive", spellIDs = { 1311606, 20473, 20929, 20930, 27174, 33072 } },
        { key = "crusader_strike",    name = "Crusader Strike",      category = "offensive", tbcPlus = true, sodOnly = true, excludeForever = true, spellIDs = { 35395, 409553 } },
        { key = "divine_storm",       name = "Divine Storm",         category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 53385, 407778 } },
        { key = "consecration",       name = "Consecration",         category = "offensive", spellIDs = { 26573, 20116, 20922, 20923, 20924, 27173 } },
        { key = "exorcism",           name = "Exorcism",             category = "offensive", spellIDs = { 879, 5614, 5615, 10312, 10313, 10314, 27138 } },
        { key = "hammer_of_wrath",    name = "Hammer of Wrath",      category = "offensive", spellIDs = { 24275, 24274, 24239, 27180 } },
        { key = "holy_wrath",         name = "Holy Wrath",           category = "offensive", spellIDs = { 2812, 10318, 27139 } },
        { key = "hammer_righteous",   name = "Hammer of Righteous",  category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 53595, 409456 } },
        { key = "avenging_wrath",     name = "Avenging Wrath",       category = "utility",   tbcPlus = true, spellIDs = { 31884 } },
        { key = "holy_shield",        name = "Holy Shield",          category = "defensive", spellIDs = { 20925, 20927, 20928, 27179, 1239570 } },
        { key = "hammer_of_justice",  name = "Hammer of Justice",    category = "utility",   spellIDs = { 853, 5588, 5589, 10308 } },
        { key = "rebuke",             name = "Rebuke",               category = "utility",   sodOnly = true, excludeForever = true, spellIDs = { 409540, 96231 } },
        { key = "blessing_freedom",   name = "Hand of Freedom",      category = "utility",   spellIDs = { 1044 } },
        { key = "blessing_prot",      name = "Hand of Protection",   category = "defensive", spellIDs = { 1022, 5599, 10278 } },
        { key = "divine_protection",  name = "Divine Protection",    category = "defensive", spellIDs = { 498, 5573 } },
        { key = "divine_shield",      name = "Divine Shield",        category = "defensive", spellIDs = { 642, 1020 } },
        { key = "lay_on_hands",       name = "Lay on Hands",         category = "defensive", spellIDs = { 633, 2800, 10310, 27154 } },
        { key = "blessing_sacrifice", name = "Blessing of Sacrifice", category = "defensive", spellIDs = { 6940, 20729 } },
        { key = "divine_favor",       name = "Divine Favor",          category = "utility",   spellIDs = { 20216 } },
        { key = "repentance",         name = "Repentance",            category = "utility",   spellIDs = { 20066 } },
    },
    SHAMAN = {
        { key = "stormstrike",        name = "Stormstrike",          category = "offensive", spellIDs = { 17364 } },
        { key = "lava_lash",          name = "Lava Lash",            category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 60103, 408507 } },
        { key = "earth_shock",        name = "Earth Shock",          category = "offensive", spellIDs = { 8042, 8044, 8045, 8046, 10412, 10413, 10414, 25454 } },
        { key = "flame_shock",        name = "Flame Shock",          category = "offensive", spellIDs = { 8050, 8052, 8053, 10447, 10448, 29228, 25457 } },
        { key = "lava_burst",         name = "Lava Burst",           category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 51505, 408490 } },
        { key = "chain_lightning",    name = "Chain Lightning",      category = "offensive", spellIDs = { 421, 930, 2860, 10605, 25439, 25442 } },
        { key = "fire_nova",          name = "Fire Nova",            category = "offensive", spellIDs = { 1535, 8498, 8499, 11314, 11315, 25547, 408331, 408341 } },
        { key = "feral_spirit",       name = "Feral Spirit",         category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 51533 } },
        { key = "shamanistic_rage",   name = "Shamanistic Rage",     category = "utility",   tbcPlus = true, allowSoD = true, spellIDs = { 30823, 425336 } },
        { key = "fire_elemental",     name = "Fire Elemental Totem", category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 2894 } },
        { key = "bloodlust",          name = "Bloodlust / Heroism",  category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 2825, 32182 } },
        { key = "elemental_mastery",  name = "Elemental Mastery",    category = "utility",   spellIDs = { 16166 } },
        { key = "wind_shear",         name = "Wind Shear",           category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 57994 } },
        { key = "grounding_totem",    name = "Grounding Totem",      category = "utility",   spellIDs = { 8177 } },
        { key = "natures_swiftness",  name = "Nature's Swiftness",   category = "defensive", spellIDs = { 16188 } },
        { key = "earth_elemental",    name = "Earth Elemental Totem", category = "defensive", tbcPlus = true, excludeForever = true, spellIDs = { 2062 } },
        { key = "tremor_totem",       name = "Tremor Totem",          category = "utility",   spellIDs = { 8143 } },
        { key = "mana_tide",          name = "Mana Tide Totem",       category = "utility",   spellIDs = { 16190, 17354, 17359 } },
        { key = "totemic_recall",     name = "Totemic Recall",        category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 36936 } },
        { key = "earthbind_totem",    name = "Earthbind Totem",       category = "utility",   spellIDs = { 2484 } },
    },
    HUNTER = {
        { key = "kill_command",       name = "Kill Command",         category = "offensive", tbcPlus = true, excludeForever = true, spellIDs = { 34026 } },
        { key = "aimed_shot",         name = "Aimed Shot",           category = "offensive", spellIDs = { 19434, 20900, 20901, 20902, 20903, 20904, 27065 } },
        { key = "arcane_shot",        name = "Arcane Shot",          category = "offensive", spellIDs = { 3044, 14281, 14282, 14283, 14284, 14285, 14286, 14287, 27019, 49044, 49045, 185358 } },
        { key = "multi_shot",         name = "Multi-Shot",           category = "offensive", spellIDs = { 2643, 14288, 14289, 14290, 25294, 27021 } },
        { key = "sniper_shot",        name = "Sniper Shot",          category = "offensive", foreverOnly = true, spellIDs = { 1310687, 1310785, 1310786 } },
        { key = "strider_kick",       name = "Strider Kick",         category = "offensive", foreverOnly = true, spellIDs = { 1317257 } },
        { key = "chimera_shot",       name = "Chimera Shot",         category = "offensive", wotlkPlus = true, excludeForever = true, spellIDs = { 53209 } },
        { key = "explosive_shot",     name = "Explosive Shot",       category = "offensive", wotlkPlus = true, excludeForever = true, spellIDs = { 53301 } },
        { key = "flanking_strike",    name = "Flanking Strike",      category = "offensive", sodOnly = true, excludeForever = true, spellIDs = { 415320 } },
        { key = "raptor_strike",      name = "Raptor Strike",        category = "offensive", spellIDs = { 2973, 14260, 14261, 14262, 14263, 14264, 14265, 14266, 27014 } },
        { key = "summon_hawk",        name = "Summon Hawk",          category = "offensive", foreverOnly = true, spellIDs = { 1293241, 1293525, 1293526, 1293527 } },
        { key = "volley",             name = "Volley",               category = "utility",   spellIDs = { 1510, 14294, 14295, 27022 } },
        { key = "rapid_fire",         name = "Rapid Fire",           category = "utility",   spellIDs = { 3045 } },
        { key = "bestial_wrath",      name = "Bestial Wrath",        category = "utility",   spellIDs = { 19574 } },
        { key = "readiness",          name = "Readiness",            category = "utility",   tbcPlus = true, spellIDs = { 23989 } },
        { key = "intimidation",       name = "Intimidation",         category = "utility",   spellIDs = { 19577 } },
        { key = "misdirection",       name = "Misdirection",         category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 34477 } },
        { key = "scatter_shot",       name = "Scatter Shot",         category = "utility",   spellIDs = { 19503 } },
        { key = "disengage",          name = "Disengage",            category = "defensive", spellIDs = { 781, 14272, 14273, 27015 } },
        { key = "feign_death",        name = "Feign Death",          category = "defensive", spellIDs = { 5384 } },
        { key = "deterrence",         name = "Deterrence",           category = "defensive", spellIDs = { 19263 } },
        { key = "deadly_aspects",     name = "Deadly Aspects",       category = "utility",   foreverOnly = true, spellIDs = { 19552 } },
        { key = "tranquilizing_shot", name = "Tranquilizing Shot",   category = "utility",   spellIDs = { 19801 } },
        { key = "flare",              name = "Flare",                category = "utility",   spellIDs = { 1543 } },
    },
    ROGUE = {
        { key = "adrenaline_rush",    name = "Adrenaline Rush",      category = "utility",   spellIDs = { 13750 } },
        { key = "blade_flurry",       name = "Blade Flurry",         category = "utility",   spellIDs = { 13877 } },
        { key = "killing_spree",      name = "Killing Spree",        category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 51690 } },
        { key = "shadow_dance",       name = "Shadow Dance",         category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 51713 } },
        { key = "cold_blood",         name = "Cold Blood",           category = "utility",   spellIDs = { 14177 } },
        { key = "ghostly_strike",     name = "Ghostly Strike",       category = "offensive", spellIDs = { 14278 } },
        { key = "shank",              name = "Shank",                category = "offensive", foreverOnly = true, spellIDs = { 1329283 } },
        { key = "venom",              name = "Venom",                category = "offensive", foreverOnly = true, spellIDs = { 1329328 } },
        { key = "premeditation",      name = "Premeditation",        category = "utility",   spellIDs = { 14179, 14183 } },
        { key = "preparation",        name = "Preparation",          category = "utility",   spellIDs = { 14185 } },
        { key = "kick",               name = "Kick",                 category = "utility",   spellIDs = { 1766, 1767, 1768, 1769, 38768 } },
        { key = "kidney_shot",        name = "Kidney Shot",          category = "utility",   spellIDs = { 408, 8643 } },
        { key = "shadowstep",         name = "Shadowstep",           category = "utility",   tbcPlus = true, allowSoD = true, spellIDs = { 36554, 400016 } },
        { key = "blind",              name = "Blind",                category = "utility",   spellIDs = { 2094 } },
        { key = "gouge",              name = "Gouge",                category = "utility",   spellIDs = { 1776 } },
        { key = "sprint",             name = "Sprint",               category = "defensive", spellIDs = { 2983, 8696, 11305 } },
        { key = "evasion",            name = "Evasion",              category = "defensive", spellIDs = { 5277, 26669 } },
        { key = "vanish",             name = "Vanish",               category = "defensive", spellIDs = { 1856, 1857, 26889 } },
        { key = "cloak_of_shadows",   name = "Cloak of Shadows",     category = "defensive", tbcPlus = true, excludeForever = true, spellIDs = { 31224, 31209 } },
    },
    DRUID = {
        { key = "tigers_fury",        name = "Tiger's Fury",         category = "offensive", spellIDs = { 5217, 6793, 9845, 9846 } },
        { key = "berserk",            name = "Berserk",              category = "utility",   wotlkOrSoD = true, spellIDs = { 50334, 417141, 106951 } },
        { key = "primal_bite",        name = "Primal Bite",          category = "offensive", spellIDs = { 407995 }, foreverOnly = true },
        { key = "mangle_bear",        name = "Mangle (Bear)",        category = "offensive", tbcPlus = true, allowSoD = true, excludeForever = true, spellIDs = { 33878, 33986, 33987, 409805 } },
        { key = "enrage_druid",       name = "Enrage",               category = "utility",   spellIDs = { 5229 } },
        { key = "starfall",           name = "Starfall",             category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 48505, 53201 } },
        { key = "force_of_nature",    name = "Force of Nature",      category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 33831 } },
        { key = "innervate",          name = "Innervate",            category = "utility",   spellIDs = { 29166 } },
        { key = "feral_charge",       name = "Feral Charge",         category = "utility",   spellIDs = { 16979 } },
        { key = "skull_bash",         name = "Skull Bash",           category = "utility",   sodOnly = true, spellIDs = { 407995 }, excludeForever = true },
        { key = "bash",               name = "Bash",                 category = "utility",   spellIDs = { 5211, 6798, 8983 } },
        { key = "dash",               name = "Dash",                 category = "defensive", spellIDs = { 1850, 9821 } },
        { key = "barkskin",           name = "Barkskin",             category = "defensive", spellIDs = { 22812 } },
        { key = "frenzied_regen",     name = "Frenzied Regen",       category = "defensive", spellIDs = { 22842, 22895, 22896 } },
        { key = "survival_instincts", name = "Survival Instincts",   category = "defensive", wotlkOrSoD = true, spellIDs = { 61336, 408005 } },
        { key = "rebirth",            name = "Rebirth",               category = "defensive", spellIDs = { 20484, 20707, 20708, 20709, 20710, 20711, 25298, 20739, 20742, 20747, 20748 } },
        { key = "challenging_roar",   name = "Challenging Roar",      category = "utility",   spellIDs = { 5209 } },
        { key = "growl",              name = "Growl",                 category = "utility",   spellIDs = { 6795 } },
        { key = "natures_swiftness",  name = "Nature's Swiftness",    category = "defensive", spellIDs = { 17116 } },
    },
    MAGE = {
        { key = "fire_blast",         name = "Fire Blast",           category = "offensive", spellIDs = { 2136, 2137, 2138, 8412, 8413, 10197, 10199, 27078, 27079 } },
        { key = "cone_of_cold",       name = "Cone of Cold",         category = "offensive", spellIDs = { 120, 8492, 10159, 10160, 10161, 27087 } },
        { key = "icy_veins",          name = "Icy Veins",            category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 12472 } },
        { key = "arcane_power",       name = "Arcane Power",         category = "utility",   spellIDs = { 12042 } },
        { key = "combustion",         name = "Combustion",           category = "utility",   spellIDs = { 11129 } },
        { key = "presence_of_mind",   name = "Presence of Mind",     category = "utility",   spellIDs = { 12043 } },
        { key = "evocation",          name = "Evocation",            category = "utility",   spellIDs = { 12051 } },
        { key = "counterspell",       name = "Counterspell",         category = "utility",   spellIDs = { 2139 } },
        { key = "blink",              name = "Blink",                category = "utility",   spellIDs = { 1953 } },
        { key = "cold_snap",          name = "Cold Snap",            category = "defensive", spellIDs = { 11958 } },
        { key = "ice_block",          name = "Ice Block",            category = "defensive", spellIDs = { 45438 } },
    },
    WARLOCK = {
        { key = "conflagrate",        name = "Conflagrate",          category = "offensive", spellIDs = { 17962, 18930, 18931, 18932, 27266, 30912 } },
        { key = "chaos_bolt",         name = "Chaos Bolt",           category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 50796, 403629 } },
        { key = "haunt",              name = "Haunt",                category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 48181, 403501 } },
        { key = "metamorphosis",      name = "Metamorphosis",        category = "utility",   wotlkOrSoD = true, excludeForever = true, spellIDs = { 47241, 403789 } },
        { key = "demonic_empower",    name = "Demonic Empowerment",  category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 47193 } },
        { key = "amplify_curse",      name = "Amplify Curse",        category = "utility",   spellIDs = { 18288 } },
        { key = "fel_domination",     name = "Fel Domination",       category = "utility",   spellIDs = { 18708 } },
        { key = "shadowfury",         name = "Shadowfury",           category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 30283 } },
        { key = "death_coil",         name = "Death Coil",           category = "defensive", spellIDs = { 6789, 17925, 17926, 27223 } },
        { key = "soulshatter",        name = "Soulshatter",          category = "defensive", tbcPlus = true, excludeForever = true, spellIDs = { 29858 } },
    },
    PRIEST = {
        { key = "mind_blast",         name = "Mind Blast",           category = "offensive", spellIDs = { 8092, 8102, 8103, 8104, 8105, 8106, 10945, 10946, 10947, 25372, 25375 } },
        { key = "shadow_word_death",  name = "Shadow Word: Death",   category = "offensive", tbcPlus = true, allowSoD = true, excludeForever = true, spellIDs = { 32379, 32996, 401977 } },
        { key = "penance",            name = "Penance",              category = "offensive", wotlkOrSoD = true, excludeForever = true, spellIDs = { 47540, 402174 } },
        { key = "power_infusion",     name = "Power Infusion",       category = "utility",   spellIDs = { 10060 } },
        { key = "shadowfiend",        name = "Shadowfiend",          category = "utility",   tbcPlus = true, excludeForever = true, spellIDs = { 34433 } },
        { key = "psychic_scream",     name = "Psychic Scream",       category = "utility",   spellIDs = { 8122, 8124, 10888, 10890 } },
        { key = "fear_ward",          name = "Fear Ward",            category = "utility",   spellIDs = { 6346 } },
        { key = "fade",               name = "Fade",                 category = "defensive", spellIDs = { 586 } },
        { key = "pain_suppression",   name = "Pain Suppression",     category = "defensive", tbcPlus = true, excludeForever = true, spellIDs = { 33206 } },
        { key = "dispersion",         name = "Dispersion",           category = "defensive", wotlkPlus = true, excludeForever = true, spellIDs = { 47585 } },
    },
    DEATHKNIGHT = {
        { key = "empower_rune",       name = "Empower Rune Weapon",  category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 47568 } },
        { key = "summon_gargoyle",    name = "Summon Gargoyle",      category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 49206 } },
        { key = "dancing_rune",       name = "Dancing Rune Weapon",  category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 49028 } },
        { key = "unbreakable_armor",  name = "Unbreakable Armor",    category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 51271 } },
        { key = "army_of_the_dead",   name = "Army of the Dead",     category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 42650 } },
        { key = "death_grip",         name = "Death Grip",           category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 49576 } },
        { key = "mind_freeze",        name = "Mind Freeze",          category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 47528 } },
        { key = "strangulate",        name = "Strangulate",          category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 47476 } },
        { key = "horn_of_winter",     name = "Horn of Winter",       category = "utility",   wotlkPlus = true, excludeForever = true, spellIDs = { 57330 } },
        { key = "icebound_fort",      name = "Icebound Fortitude",   category = "defensive", wotlkPlus = true, excludeForever = true, spellIDs = { 48792 } },
        { key = "anti_magic_shell",   name = "Anti-Magic Shell",     category = "defensive", wotlkPlus = true, excludeForever = true, spellIDs = { 48707 } },
        { key = "vampiric_blood",     name = "Vampiric Blood",       category = "defensive", wotlkPlus = true, excludeForever = true, spellIDs = { 55233 } },
    },
}

-- ============================================================
-- Module State
-- ============================================================
---@class SSTCooldownResolvedItem
---@field state string
---@field itemID number?
---@field texture string|number
---@field count number?
---@field startTime number?
---@field duration number?
---@field restricted boolean

---@class SSTCooldownConsumableRead
---@field count number?
---@field readable boolean?
---@field startTime number?
---@field duration number?

---@class SSTCooldownDragFrame : Frame
---@field isMoving boolean?
---@field dragData { cursorX: number, cursorY: number, offX: number, offY: number }?
---@field _dragTicker Frame?
---@field _sstMouseWant boolean?
---@field text FontString?

---@class SSTCooldownCatalogEntry
---@field key string
---@field name string
---@field category string?
---@field spellIDs number[]?
---@field foreverOnly boolean?
---@field excludeForever boolean?
---@field sodOnly boolean?
---@field allowSoD boolean?
---@field tbcPlus boolean?
---@field wotlkPlus boolean?
---@field wotlkOrSoD boolean?
---@field requireKnown boolean?
---@field races table<string, boolean>?
---@field fallbackIcon (string|number)?
---@field classes table<string, boolean>?
---@field kind string?
---@field invSlot integer?
---@field items table?
---@field itemsByClass table?
---@field spellID integer?
---@field texture string|number?
---@field hawkSlot integer?

---Inverted cooldown swipe owned by a HUD button.
---@class SSTCooldownHUDSwipe : Cooldown
---@field _cdDuration number? Last plain duration handed to the swipe.
---@field _cdDurationObj table? Last DurationObject handed to the swipe on Forever.
---@field _sstSwipeShowNumbers boolean?

---One icon in the class cooldowns HUD.
---@class SSTCooldownHUDButton : Frame
---@field _entryCategory string
---@field border table<string, Texture> 1px hairline rim textures.
---@field icon Texture Spell icon art with the Blizzard bevel cropped off.
---@field cooldown SSTCooldownHUDSwipe Inverted cooldown swipe (dark -> light).
---@field glowOverlay Frame Gold ready-rim overlay driven by the expiring curve.
---@field textLayer Frame Text container layered above the swipe.
---@field countText FontString Cooldown countdown text.
---@field chargesText FontString Charge badge.
---@field _glowActive boolean? Gold ready rim currently on.
---@field _desatActive boolean? Icon desaturation currently on.
---@field _entryKey string? Spell key the slot is currently bound to.
---@field _spellID number? Spell id the slot is currently bound to.
---@field _lastTex string|number? Last texture path applied, to skip redundant SetTexture.
---@field _lastTintR number?
---@field _lastTintG number?
---@field _lastTintB number?
---@field _secretSpellID integer?
---@field _secretDurObj table?
---@field _secretLastQueryAt number?
---@field _secretKnownRealCd boolean?
---@field _secretProcActive boolean?
---@field _realCdActive boolean?

---@type Frame?
local hudFrame
---@type Frame?
local utilityHudFrame = nil
---@type SSTCooldownHUDButton[]
local buttonPool = {}
---@type SSTCooldownCatalogEntry[]
local knownEntries = {}
---@type SSTCooldownHUDButton[]
local visibleButtons = {}
local activeTickerAttached = false
local refreshAccum = 0
local cooldownRefreshDirty = false
local nextTintPollAt = 0
local TINT_POLL_INTERVAL = 0.15
local lastLayoutSig = nil
local lastAnchorSig = nil
---@type table?
local cachedGlowCurve = nil
---@type number?
local cachedGlowCurveSeconds = nil
local cooldownEventWindowUntil = 0

-- Layout-affecting DB keys polled for self-healing (see UpdateCooldownHUD).
-- A value change here means the HUD must re-anchor or reflow even when no
-- dashboard setter pushed the refresh.
local LAYOUT_POLL_KEYS = {
    "cooldownHudIconSize", "cooldownHudMatchBarWidth", "cooldownHudIconSpacing",
    "cooldownHudMaxPerRow", "cooldownHudUtilityMaxPerRow", "cooldownHudSplitUtility", "cooldownHudFontScale",
    "cooldownHudAnchorMode", "cooldownHudGap", "cooldownHudShowCategories",
    "cooldownHudDisabledSpells", "showCooldownHud", "cooldownHudZoomIcons",
    "cooldownHudBorderSize", "cooldownHudVisibility", "cooldownHudHideOoc",
    "cooldownHudShowReady", "cooldownHudOocAlpha", "cooldownHudLocked",
    "utilityHudLocked", "classUtilityHudLocked", "positions.cooldownHud",
}
---@type table<string, SSTLuaValue>?
local layoutPollCache = nil
local nextLayoutPollAt = 0
local LAYOUT_POLL_INTERVAL = 0.5
-- Cache-miss sentinel: a key never polled yet reads as drift on first
-- sight, so the first update after load always runs one full refresh.
local LAYOUT_POLL_MISS = {}
local LAYOUT_POLL_NIL = {}
local LAYOUT_POLL_PATHS = {
    ["positions.cooldownHud"] = { "positions", "cooldownHud" },
}

---@param db SSTSavedDB?
---@param key string
---@return SSTLuaValue?
local function LayoutPollValue(db, key)
    local path = LAYOUT_POLL_PATHS[key]
    if path then
        ---@type SSTLuaValue?
        local node = db
        for i = 1, #path do
            if type(node) ~= "table" then
                return nil
            end
            ---@cast node table<string, SSTLuaValue>
            node = node[path[i]]
        end
        return node
    end
    if type(db) ~= "table" then return nil end
    return db[key]
end

-- Replaces legacy LayoutPollFingerprint string/sort allocation with a
-- zero-allocation shallow table compare in steady-state ticks.
---@param tblA table<SSTLuaValue, SSTLuaValue>
---@param tblB table<SSTLuaValue, SSTLuaValue>
---@return boolean
local function ShallowTablesEqual(tblA, tblB)
    for k, v in pairs(tblA) do
        if tblB[k] ~= v then
            return false
        end
    end
    for k in pairs(tblB) do
        if tblA[k] == nil then
            return false
        end
    end
    return true
end

---@param src table<SSTLuaValue, SSTLuaValue>
---@param dst table<SSTLuaValue, SSTLuaValue>?
---@return table<SSTLuaValue, SSTLuaValue>
local function CopyShallowTable(src, dst)
    if type(dst) ~= "table" then
        dst = {}
    else
        for k in pairs(dst) do
            if src[k] == nil then
                dst[k] = nil
            end
        end
    end
    for k, v in pairs(src) do
        dst[k] = v
    end
    return dst
end

---@return SSTSavedDB
local function GetDB()
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    return db or ns.DB_DEFAULTS
end

---@return number
local function GetCurrentTime()
    return (ns.GetAlignedTime and ns.GetAlignedTime()) or GetTime() or 0
end

---@param px number
---@return number
local function Scale(px)
    if ns.Scale then
        return ns.Scale(px)
    end
    return px
end

---@return boolean
local function ShouldUseSecretCooldowns()
    local isForever = (ns.IsForeverClient and ns.IsForeverClient()) or (ns.isForever == true)
    if not isForever then
        return false
    end
    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    if type(cSecrets) == "table" and type(cSecrets.ShouldCooldownsBeSecret) == "function" then
        local ok, secret = pcall(cSecrets.ShouldCooldownsBeSecret)
        if ok then
            return secret == true
        end
        return true
    end
    ---@type (fun():boolean)?
    local canSecrets = rawget(_G, "canaccesssecrets")
    if type(canSecrets) == "function" then
        local ok, allowed = pcall(canSecrets)
        if ok then
            return allowed ~= true
        end
        return true
    end
    -- Forever fallback when C_Secrets / canaccesssecrets APIs are not exposed.
    return true
end

---@param spellID integer?
---@return boolean
local function IsSpellSecret(spellID)
    local isForever = (ns.IsForeverClient and ns.IsForeverClient()) or (ns.isForever == true)
    if not isForever then
        return false
    end
    ---@type table?
    local cSecrets = rawget(_G, "C_Secrets")
    if type(cSecrets) == "table" and type(cSecrets.ShouldSpellCooldownBeSecret) == "function" and spellID then
        local ok, secret = pcall(cSecrets.ShouldSpellCooldownBeSecret, spellID)
        if ok then
            return secret == true
        end
        return true
    end
    return ShouldUseSecretCooldowns()
end

---@param spellID integer?
---@return string?
local function ResolveSpellName(spellID)
    if not spellID then return nil end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellName) == "function" then
        ---@type boolean, string?
        local ok, name = pcall(cSpell.GetSpellName, spellID)
        -- A secret name is still a string; it must never become a table key.
        if ok and type(name) == "string" and name ~= "" and not ns.IsSecretValue(name) then
            return name
        end
    end
    if ns.GetSpellInfo then
        local name = ns.GetSpellInfo(spellID)
        if type(name) == "string" and name ~= "" then
            return name
        end
    end
    ---@type (fun(spell: number|string):string, string, number, number, number, number, number, number)?
    local gsi = rawget(_G, "GetSpellInfo")
    if type(gsi) == "function" then
        local name = gsi(spellID)
        if type(name) == "string" and name ~= "" then
            return name
        end
    end
    return nil
end

---@param spellID integer?
---@return (string|number)?
local function TryResolveExistingTexture(spellID)
    if not spellID then return nil end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellTexture) == "function" then
        ---@type boolean, (number|string)?
        local ok, tex = pcall(cSpell.GetSpellTexture, spellID)
        if ok and tex and not ns.IsSecretValue(tex) then
            return tex
        end
    end
    ---@type (fun(spell: number|string):number, number?)?
    local getTex = rawget(_G, "GetSpellTexture")
    if type(getTex) == "function" then
        ---@type boolean, (number|string)?
        local ok, tex = pcall(getTex, spellID)
        if ok and tex and not ns.IsSecretValue(tex) then
            return tex
        end
    end
    if ns.GetSpellInfo then
        local _, _, tex = ns.GetSpellInfo(spellID)
        if tex and not ns.IsSecretValue(tex) then
            return tex
        end
    end
    return nil
end

---@param spellID integer?
---@param fallbackIcon (string|number)?
---@return string|number
local function ResolveSpellTexture(spellID, fallbackIcon)
    return TryResolveExistingTexture(spellID) or fallbackIcon or DEFAULT_FALLBACK_ICON
end

---@param spellID integer?
---@return integer?
local function ResolveOverrideSpellID(spellID)
    if not spellID then return spellID end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetOverrideSpell) == "function" then
        local ok, ov = pcall(cSpell.GetOverrideSpell, spellID)
        local ovNum = ok and ns.SafeNumber(ov) or nil
        if ovNum and ovNum > 0 then
            return ovNum
        end
    end
    ---@type table?
    local cSpellBook = rawget(_G, "C_SpellBook")
    if type(cSpellBook) == "table" and type(cSpellBook.FindSpellOverrideByID) == "function" then
        local ok, ov = pcall(cSpellBook.FindSpellOverrideByID, spellID)
        local ovNum = ok and ns.SafeNumber(ov) or nil
        if ovNum and ovNum > 0 then
            return ovNum
        end
    end
    ---@type (fun(spell: number):integer?)?
    local findOv = rawget(_G, "FindSpellOverrideByID")
    if type(findOv) == "function" then
        local ok, ov = pcall(findOv, spellID)
        local ovNum = ok and ns.SafeNumber(ov) or nil
        if ovNum and ovNum > 0 then
            return ovNum
        end
    end
    return spellID
end

--- Probe whether a single spell ID is known by the player across all supported clients.
-- Checks C_SpellBook APIs (Classic Era/TBC/Titanforge/Forever) then legacy globals.
-- @param spellID (number) Spell ID to query
-- @return (boolean) True when the spell is known or in the player's spellbook
---@param spellID number
---@return boolean
local function IsSpellIDKnown(spellID)
    if type(spellID) ~= "number" or spellID <= 0 then
        return false
    end

    ---@type table?
    local cSpellBook = rawget(_G, "C_SpellBook")
    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    ---@type number
    local playerBank = enumTbl and enumTbl.SpellBookSpellBank and enumTbl.SpellBookSpellBank.Player or 0

    if type(cSpellBook) == "table" then
        if type(cSpellBook.IsSpellKnownOrInSpellBook) == "function" then
            local ok, known = pcall(cSpellBook.IsSpellKnownOrInSpellBook, spellID, playerBank, true)
            if ok and known == true then
                return true
            end
        end
        if type(cSpellBook.IsSpellKnown) == "function" then
            local ok, known = pcall(cSpellBook.IsSpellKnown, spellID, playerBank)
            if ok and known == true then
                return true
            end
        end
    end

    ---@type (fun(spellID: number):boolean)?
    local isPlayerSpell = rawget(_G, "IsPlayerSpell")
    if type(isPlayerSpell) == "function" then
        local ok, known = pcall(isPlayerSpell, spellID)
        if ok and known == true then
            return true
        end
    end

    ---@type (fun(spellID: number, isPet?: boolean):boolean)?
    local isSpellKnown = rawget(_G, "IsSpellKnown")
    if type(isSpellKnown) == "function" then
        local ok, known = pcall(isSpellKnown, spellID)
        if ok and known == true then
            return true
        end
        ok, known = pcall(isSpellKnown, spellID, false)
        if ok and known == true then
            return true
        end
    end

    return false
end

--- Resolve the highest-priority known spell ID for a catalog entry.
-- Iterates backwards (highest rank IDs first) and honors talent/rune overrides.
-- @param entry (table) Catalog entry with .spellIDs array
-- @return (number|nil) Effective spell ID if known, nil otherwise
---@param entry SSTCooldownCatalogEntry?
---@return integer?
local function ResolveKnownEntrySpellID(entry)
    local ids = entry and entry.spellIDs
    if type(ids) ~= "table" then
        return nil
    end
    for i = #ids, 1, -1 do
        local candidate = ids[i]
        local overrideId = ResolveOverrideSpellID(candidate)
        ---@cast overrideId integer
        if IsSpellIDKnown(overrideId) then
            return overrideId
        end
        if IsSpellIDKnown(candidate) then
            return overrideId ~= candidate and overrideId or candidate
        end
    end
    return nil
end

---@param spellIDs number[]?
---@return boolean
local function DoesAnySpellExistOnForever(spellIDs)
    if not spellIDs or type(spellIDs) ~= "table" or #spellIDs == 0 then
        return true
    end
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if not cSpell or type(cSpell) ~= "table" or type(cSpell.DoesSpellExist) ~= "function" then
        return true
    end
    for i = 1, #spellIDs do
        local ok, exists = pcall(cSpell.DoesSpellExist, spellIDs[i])
        if ok and exists == true then
            return true
        end
    end
    return false
end

---@return string?
local function GetPlayerRaceToken()
    ---@type (fun(unit: string):string?, string?)?
    local unitRace = rawget(_G, "UnitRace")
    if type(unitRace) ~= "function" then
        return nil
    end
    local ok, localized, fileToken = pcall(unitRace, "player")
    if not ok then return nil end
    if type(fileToken) == "string" and fileToken ~= "" and not ns.IsSecretValue(fileToken) then
        return fileToken
    end
    if type(localized) == "string" and localized ~= "" and not ns.IsSecretValue(localized) then
        return localized
    end
    return nil
end

---@param entry SSTCooldownCatalogEntry
---@param isForever boolean
---@return boolean
local function IsEntryAllowedForClient(entry, isForever)
    if entry.foreverOnly and not isForever then
        return false
    end
    if entry.excludeForever and isForever then
        return false
    end
    local isTBC = ns.isTBC == true
    local isTitan = ns.isTitanforge == true
    local isSoD = ns.isSoD == true
    local isClassicEra = ns.isClassicEra == true
    local knownFlavor = isForever or isTBC or isTitan or isSoD or isClassicEra
    if knownFlavor then
        if entry.sodOnly and not isSoD and not (entry.tbcPlus and (isTBC or isTitan)) then
            return false
        end
        if entry.tbcPlus and not (isTBC or isTitan or isForever or ((entry.sodOnly or entry.allowSoD) and isSoD)) then
            return false
        end
        if entry.wotlkPlus and not isTitan then
            return false
        end
        if entry.wotlkOrSoD and not (isTitan or isSoD or isForever) then
            return false
        end
    end
    if type(entry.races) == "table" then
        local raceToken = GetPlayerRaceToken()
        if raceToken and entry.races[raceToken] ~= true then
            return false
        end
    end
    if entry.requireKnown and not ResolveKnownEntrySpellID(entry) then
        return false
    end
    if isForever and entry.kind ~= "item" and type(entry.spellIDs) == "table" then
        if not ResolveKnownEntrySpellID(entry) and not DoesAnySpellExistOnForever(entry.spellIDs) then
            return false
        end
    end
    return true
end

--- Build the deduplicated ordered catalog for a given class token.
-- Appends shared racials after class cooldowns and removes duplicate keys.
-- @param classToken (string|nil) Uppercase class file token
-- @param includeAllFlavors (boolean|nil) Test-only bypass for flavor/race filtering
-- @return (table) Array of catalog entries
---@param classToken string?
---@param includeAllFlavors boolean?
---@return SSTCooldownCatalogEntry[]
local function BuildClassCatalog(classToken, includeAllFlavors)
    local token = classToken or ns.playerClass
    local isForever = (ns.IsForeverClient and ns.IsForeverClient()) or (ns.isForever == true)
    local out = {}
    local seenKeys = {}
    ---@param list SSTCooldownCatalogEntry[]?
    local function appendList(list)
        if type(list) ~= "table" then return end
        for _, entry in ipairs(list) do
            local classAllowed = type(entry.classes) ~= "table"
            if not classAllowed and type(token) == "string" and entry.classes then
                classAllowed = entry.classes[token] == true
            end
            local allowed
            if includeAllFlavors == true then
                allowed = not (entry.foreverOnly and not isForever and entry.key == "primal_bite")
                    and not (entry.excludeForever and isForever)
                    and classAllowed
            else
                allowed = classAllowed and IsEntryAllowedForClient(entry, isForever)
            end
            if allowed and entry.key and not seenKeys[entry.key] then
                seenKeys[entry.key] = true
                out[#out + 1] = entry
            end
        end
    end
    appendList(token and CLASS_COOLDOWN_CATALOG[token])
    appendList(SHARED_RACIAL_CATALOG)
    appendList(SHARED_ITEM_CATALOG)
    return out
end

---@param classToken string?
---@return table[]
function ns.GetCooldownHUDCatalogForClass(classToken)
    local catalog = BuildClassCatalog(classToken)
    local list = {}
    for _, entry in ipairs(catalog) do
        local knownId = ResolveKnownEntrySpellID(entry)
        local previewId = knownId
        local ids = entry.spellIDs
        if previewId == nil and type(ids) == "table" and #ids > 0 then
            for i = #ids, 1, -1 do
                local ov = ResolveOverrideSpellID(ids[i])
                if ov and TryResolveExistingTexture(ov) ~= nil then
                    previewId = ov
                    break
                end
            end
            if previewId == nil then
                previewId = ResolveOverrideSpellID(ids[1])
            end
        end
        list[#list + 1] = {
            key = entry.key,
            name = (knownId and ResolveSpellName(knownId)) or entry.name,
            category = entry.category or "offensive",
            kind = entry.kind,
            knownSpellId = knownId,
            previewSpellId = previewId,
            spellIDs = entry.spellIDs,
            fallbackIcon = entry.fallbackIcon,
            isKnown = knownId ~= nil,
            invSlot = entry.invSlot,
            items = entry.items,
            itemsByClass = entry.itemsByClass,
        }
    end
    return list
end

-- ============================================================
-- Step Curve for Secret-Safe 5s Coming-Ready Glow (WoW Forever)
-- ============================================================
---@param glowSeconds number?
---@return table?
local function GetCooldownGlowCurve(glowSeconds)
    local sec = tonumber(glowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    if sec < 0.5 then sec = 0.5 end
    if cachedGlowCurve and cachedGlowCurveSeconds == sec then
        return cachedGlowCurve
    end
    ---@type table?
    local curveUtil = rawget(_G, "C_CurveUtil")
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
    ---@type table?
    local enumTbl = rawget(_G, "Enum")
    ---@type number?
    local stepType = enumTbl and enumTbl.LuaCurveType and enumTbl.LuaCurveType.Step
    if stepType ~= nil and type(curve.SetType) == "function" then
        pcall(curve.SetType, curve, stepType)
    end
    local addOk = pcall(function()
        curve:AddPoint(0, 0)
        curve:AddPoint(0.01, 1)
        curve:AddPoint(sec + 0.01, 0)
    end)
    if not addOk then
        return nil
    end
    cachedGlowCurve = curve
    cachedGlowCurveSeconds = sec
    return curve
end

-- ============================================================
-- Container, Anchoring, Drag Support & Button Factory
-- ============================================================
---@param parent Frame
---@param padOuter number
---@param thickness number
---@param r number
---@param g number
---@param b number
---@param a number
---@return Texture[]
local function AddGoldRimEdges(parent, padOuter, thickness, r, g, b, a)
    ---@type Texture[]
    local edges = {}
    local spec = {
        { "TOPLEFT", parent, "TOPLEFT", -padOuter, padOuter, "TOPRIGHT", parent, "TOPRIGHT", padOuter, padOuter, nil, thickness },
        { "BOTTOMLEFT", parent, "BOTTOMLEFT", -padOuter, -padOuter, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", padOuter, -padOuter, nil, thickness },
        { "TOPLEFT", parent, "TOPLEFT", -padOuter, padOuter - thickness, "BOTTOMLEFT", parent, "BOTTOMLEFT", -padOuter, -padOuter + thickness, thickness, nil },
        { "TOPRIGHT", parent, "TOPRIGHT", padOuter, padOuter - thickness, "BOTTOMRIGHT", parent, "BOTTOMRIGHT", padOuter, -padOuter + thickness, thickness, nil },
    }
    for i = 1, #spec do
        local s = spec[i]
        local tex = parent:CreateTexture(nil, "OVERLAY", nil, 6)
        tex:SetColorTexture(r, g, b, a)
        if tex.SetBlendMode then
            pcall(tex.SetBlendMode, tex, "ADD")
        end
        local p1 = s[1] --[[@as SSTCornerPoint]]
        local f1 = s[2] --[[@as Frame]]
        local p2 = s[3] --[[@as SSTCornerPoint]]
        local x1 = s[4] --[[@as number]]
        local y1 = s[5] --[[@as number]]
        local p3 = s[6] --[[@as SSTCornerPoint]]
        local f2 = s[7] --[[@as Frame]]
        local p4 = s[8] --[[@as SSTCornerPoint]]
        local x2 = s[9] --[[@as number]]
        local y2 = s[10] --[[@as number]]
        local w = s[11] --[[@as number?]]
        local h = s[12] --[[@as number?]]
        tex:SetPoint(p1, f1, p2, x1, y1)
        tex:SetPoint(p3, f2, p4, x2, y2)
        if w then tex:SetWidth(w) end
        if h then tex:SetHeight(h) end
        edges[#edges + 1] = tex
    end
    return edges
end

--- Resolve the lowest active swing/power bar to anchor below.
-- Prefers ns.playerPowerBar when shown, falling back to hunterCastBar /
-- rangedBar / ohBar / mhBar so casting classes and hidden-power configs stay anchored.
-- @return (Frame|nil) Anchor frame below which the Cooldown HUD centers
---@return Frame?
local function ResolveAnchorTarget()
    ---@type Frame?
    local pBar = ns.playerPowerBar
    if pBar and pBar.IsShown and pBar:IsShown() and (not pBar.GetAlpha or (ns.SafeNumber(pBar:GetAlpha()) or 0) > 0) then
        return (pBar --[[@as Frame]])
    end
    if ns.playerClass == "HUNTER" then
        if ns.hunterCastBar and ns.hunterCastBar.IsShown and ns.hunterCastBar:IsShown()
            and (not ns.hunterCastBar.GetAlpha or (ns.SafeNumber(ns.hunterCastBar:GetAlpha()) or 0) > 0) then
            return (ns.hunterCastBar --[[@as Frame]])
        end
        if ns.rangedBar and ns.rangedBar.IsShown and ns.rangedBar:IsShown()
            and (not ns.rangedBar.GetAlpha or (ns.SafeNumber(ns.rangedBar:GetAlpha()) or 0) > 0) then
            return (ns.rangedBar --[[@as Frame]])
        end
    elseif ns.ohBar and ns.ohBar.IsShown and ns.ohBar:IsShown()
        and (not ns.ohBar.GetAlpha or (ns.SafeNumber(ns.ohBar:GetAlpha()) or 0) > 0) then
        return (ns.ohBar --[[@as Frame]])
    end
    return (ns.mhBar --[[@as Frame?]])
end

---@param frame Frame?
local function SaveDetachedPosition(frame)
    if not frame or not frame.GetPoint then return end
    ---@type SSTSavedDB?
    local db = rawget(_G, "SuperSwingTimerDB")
    if type(db) ~= "table" then return end
    db.positions = db.positions or {}
    ---@type string?, SSTLuaValue, string?, number?, number?
    local point, _, relativePoint, x, y = frame:GetPoint()
    db.positions = db.positions or {}
    db.positions.cooldownHud = {
        point = point or "CENTER",
        relativePoint = relativePoint or "CENTER",
        x = math_floor((x or 0) + 0.5),
        y = math_floor((y or -165) + 0.5),
    }
end

---@param container SSTCooldownDragFrame
local function AttachDetachedDrag(container)
    ---@param self table
    local function StopDrag(self)
        if not self.isMoving then return end
        self.isMoving = false
        self.dragData = nil
        if self._dragTicker and self._dragTicker.SetScript then
            self._dragTicker:SetScript("OnUpdate", nil)
        end
        SaveDetachedPosition(self)
    end

    local function OnDragUpdate()
        local self = container
        if not self.isMoving or not self.dragData then
            StopDrag(self)
            return
        end
        if type(GetCursorPosition) ~= "function" then return end
        ---@type (fun(button: string):boolean)?
        local isDown = rawget(_G, "IsMouseButtonDown")
        if isDown and not isDown("LeftButton") then
            StopDrag(self)
            return
        end
        local cx, cy = GetCursorPosition()
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        local scale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        cx = cx / scale
        cy = cy / scale
        local dx = cx - self.dragData.cursorX
        local dy = cy - self.dragData.cursorY
        local point, _, relPoint, x, y = self:GetPoint()
        self:ClearAllPoints()
        self:SetPoint(point or "CENTER", UIParent, relPoint or "CENTER", (x or 0) + dx, (y or 0) + dy)
        self.dragData.cursorX = cx
        self.dragData.cursorY = cy
    end

    ---@param self table
    ---@param button string
    local function onMouseDown(self, button)
        if button ~= "LeftButton" then return end
        -- The main group's own lock is the only gate here (plus detached
        -- mode below): the master Lock Bars toggle must not veto a group
        -- the user unlocked on its own toggle.
        if ns.IsHudGroupLocked("main") == true then return end
        ---@type SSTSavedDB
        local db = GetDB()
        if (db.cooldownHudAnchorMode or "below_power") ~= "detached" then return end
        if type(GetCursorPosition) ~= "function" or not UIParent or not UIParent.GetEffectiveScale then return end
        local cx, cy = GetCursorPosition()
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        local scale = UIParent:GetEffectiveScale() or 1
        self.isMoving = true
        self.dragData = { cursorX = cx / scale, cursorY = cy / scale }
        if not self._dragTicker then
            self._dragTicker = CreateFrame("Frame", nil, self)
        end
        self._dragTicker:SetScript("OnUpdate", OnDragUpdate)
    end
    container:SetScript("OnMouseDown", onMouseDown)

    ---@param self table
    ---@param button string
    local function onMouseUp(self, button)
        if button == "LeftButton" then
            StopDrag(self)
        end
    end
    container:SetScript("OnMouseUp", onMouseUp)
end

---@return Frame
local function EnsureHUDContainer()
    if hudFrame then
        return hudFrame
    end
    local f = CreateFrame("Frame", "SuperSwingTimerCooldownHUD", UIParent)
    f:SetSize(Scale(120), Scale(32))
    f:SetFrameStrata(COOLDOWN_HUD_FRAME_STRATA)
    f:SetFrameLevel(COOLDOWN_HUD_BASE_LEVEL)
    f:EnableMouse(false)
    f:SetClampedToScreen(true)

    local dragOverlay = CreateFrame("Frame", nil, f)
    dragOverlay:SetAllPoints(f)
    dragOverlay:SetFrameLevel(COOLDOWN_HUD_BASE_LEVEL + 12)
    dragOverlay:EnableMouse(false)
    dragOverlay:Hide()

    local bg = dragOverlay:CreateTexture(nil, "OVERLAY", nil, 5)
    bg:SetAllPoints(dragOverlay)
    bg:SetColorTexture(0.03, 0.55, 0.72, 0.25)
    AddGoldRimEdges(dragOverlay, 1, 1.5, 0.03, 0.85, 1.0, 0.90)

    local dragText = dragOverlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dragText:SetPoint("CENTER")
    local fontPath = (ns.GetDefaultFont and ns.GetDefaultFont()) or "Fonts\\FRIZQT__.TTF"
    if dragText.SetFont then
        dragText:SetFont(fontPath, 9, "OUTLINE")
    end
    dragText:SetTextColor(1, 1, 1, 0.95)
    dragText:SetText("COOLDOWN HUD")
    dragOverlay.text = dragText

    f._dragOverlay = dragOverlay
    AttachDetachedDrag((f --[[@as SSTCooldownDragFrame]]))

    ns.cooldownHudFrame = f
    hudFrame = f
    return f
end

--- Apply inverted swipe configuration (SetReverse(false) = starts dark, lights up as CD lowers).
-- Buff/debuff auras elsewhere in the addon use SetReverse(true).
---@param cd SSTCooldownHUDSwipe?
---@param showNumbers boolean
local function ConfigureCooldownSwipe(cd, showNumbers)
    if not cd then return end
    if cd._sstSwipeShowNumbers == showNumbers then return end
    cd._sstSwipeShowNumbers = showNumbers
    if cd.SetReverse then cd:SetReverse(false) end
    if cd.SetDrawSwipe then cd:SetDrawSwipe(true) end
    if cd.SetDrawEdge then cd:SetDrawEdge(true) end
    if cd.SetDrawBling then cd:SetDrawBling(true) end
    if cd.SetSwipeColor then
        cd:SetSwipeColor(unpack(COOLDOWN_SWIPE_COLOR))
    end
    if cd.SetHideCountdownNumbers then
        cd:SetHideCountdownNumbers(not showNumbers)
    end
    if cd.SetCountdownMillisecondsThreshold then
        pcall(cd.SetCountdownMillisecondsThreshold, cd, 5)
    end
end

---Build the pooled button for one HUD slot.
---@param parent Frame Container frame the icon is anchored to.
---@param index integer Pool slot index.
---@return SSTCooldownHUDButton btn
local function CreateCooldownButton(parent, index)
    ---@type SSTCooldownHUDButton
    local btn = CreateFrame("Frame", "SuperSwingTimerCooldownIcon" .. tostring(index), parent)
    btn:SetSize(25, 25)
    btn:EnableMouse(false)

    -- Crisp dark 1px inner border hairlines so 0px-spaced buttons sit flush with no overlap
    local borderTop = btn:CreateTexture(nil, "OVERLAY", nil, -1)
    borderTop:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    borderTop:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    borderTop:SetHeight(1)
    borderTop:SetColorTexture(0.04, 0.04, 0.06, 0.92)

    local borderBottom = btn:CreateTexture(nil, "OVERLAY", nil, -1)
    borderBottom:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    borderBottom:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)
    borderBottom:SetHeight(1)
    borderBottom:SetColorTexture(0.04, 0.04, 0.06, 0.92)

    local borderLeft = btn:CreateTexture(nil, "OVERLAY", nil, -1)
    borderLeft:SetPoint("TOPLEFT", btn, "TOPLEFT", 0, 0)
    borderLeft:SetPoint("BOTTOMLEFT", btn, "BOTTOMLEFT", 0, 0)
    borderLeft:SetWidth(1)
    borderLeft:SetColorTexture(0.04, 0.04, 0.06, 0.92)

    local borderRight = btn:CreateTexture(nil, "OVERLAY", nil, -1)
    borderRight:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
    borderRight:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)
    borderRight:SetWidth(1)
    borderRight:SetColorTexture(0.04, 0.04, 0.06, 0.92)

    btn.border = { top = borderTop, bottom = borderBottom, left = borderLeft, right = borderRight }

    -- Spell icon art with zoomed texcoord (strip Blizzard icon bevel)
    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints(btn)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture(DEFAULT_FALLBACK_ICON)
    btn.icon = icon

    -- Inverted cooldown swipe: starts dark and uncovers clockwise as cooldown lowers
    ---@type SSTCooldownHUDSwipe
    local cd = CreateFrame("Cooldown", nil, btn, "CooldownFrameTemplate")
    cd:SetAllPoints(btn)
    cd:SetFrameLevel((ns.SafeNumber(btn:GetFrameLevel()) or 0) + 2)
    ConfigureCooldownSwipe(cd, true)
    btn.cooldown = cd

    -- 5s coming-ready gold rim overlay (alpha-driven by step curve on Forever or LCG fallback)
    local glowOverlay = CreateFrame("Frame", nil, btn)
    glowOverlay:SetAllPoints(btn)
    glowOverlay:SetFrameLevel((ns.SafeNumber(btn:GetFrameLevel()) or 0) + 6)
    glowOverlay:EnableMouse(false)
    AddGoldRimEdges(glowOverlay, 3, 2.5, 1.0, 0.78, 0.12, 0.45)
    AddGoldRimEdges(glowOverlay, 1, 2.0, 1.0, 0.92, 0.30, 0.95)
    glowOverlay:SetAlpha(0)
    btn.glowOverlay = glowOverlay

    -- Text layer above cooldown swipe
    local textLayer = CreateFrame("Frame", nil, btn)
    textLayer:SetAllPoints(btn)
    textLayer:SetFrameLevel((ns.SafeNumber(btn:GetFrameLevel()) or 0) + 8)
    textLayer:EnableMouse(false)
    btn.textLayer = textLayer

    local fontPath = (ns.GetDefaultFont and ns.GetDefaultFont()) or "Fonts\\FRIZQT__.TTF"
    local countText = textLayer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countText:SetPoint("CENTER", textLayer, "CENTER", 0, 0)
    if countText.SetFont then
        countText:SetFont(fontPath, 11, "OUTLINE")
    end
    countText:SetText("")
    countText:Hide()
    btn.countText = countText

    local chargesText = textLayer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    chargesText:SetPoint("BOTTOMRIGHT", textLayer, "BOTTOMRIGHT", -1, 1)
    if chargesText.SetFont then
        chargesText:SetFont(fontPath, 9, "OUTLINE")
    end
    chargesText:SetTextColor(1, 0.92, 0.45, 1)
    chargesText:SetText("")
    chargesText:Hide()
    btn.chargesText = chargesText

    btn._glowActive = false
    btn._desatActive = false
    return btn
end

---@param index integer
---@return SSTCooldownHUDButton
local function EnsureButtonSlot(index)
    local f = EnsureHUDContainer()
    local btn = buttonPool[index]
    if not btn then
        btn = CreateCooldownButton(f, index)
        buttonPool[index] = btn
    end
    return btn
end

-- ============================================================
-- Anchor & Balanced Symmetric Centering Layout
-- ============================================================
---@param force boolean?
function ns.UpdateCooldownHUDAnchor(force)
    local f = hudFrame
    if not f then return end
    local db = GetDB()
    local mode = db.cooldownHudAnchorMode or "below_power"

    if mode == "detached" then
        local pos = db.positions and db.positions.cooldownHud
        local pt = (pos and pos.point) or "CENTER"
        local relPt = (pos and pos.relativePoint) or "CENTER"
        local x = (pos and pos.x) or 0
        local y = (pos and pos.y) or -165
        local sig = string.format("detached:%s:%s:%s:%s", pt, relPt, tostring(x), tostring(y))
        if not force and lastAnchorSig == sig then
            return
        end
        lastAnchorSig = sig
        f:ClearAllPoints()
        f:SetPoint(pt, UIParent, relPt, x, y)
        return
    end

    local anchor = ResolveAnchorTarget()
    local gap = Scale(tonumber(db.cooldownHudGap) or 4)
    local sig = string.format("below:%s:%.2f", tostring(anchor), gap)
    if not force and lastAnchorSig == sig then
        return
    end
    lastAnchorSig = sig
    f:ClearAllPoints()
    if anchor then
        f:SetPoint("TOP", anchor, "BOTTOM", 0, -gap)
    else
        f:SetPoint("CENTER", UIParent, "CENTER", 0, -165)
    end
end

---@type SSTCooldownDragFrame?
local utilitySplitOverlay = nil

---@return Frame
local function EnsureUtilityHUDContainer()
    if utilityHudFrame then
        return utilityHudFrame
    end
    local u = CreateFrame("Frame", "SuperSwingTimerUtilityCooldownHUD", UIParent)
    u:SetSize(Scale(60), Scale(32))
    u:SetFrameStrata(COOLDOWN_HUD_FRAME_STRATA)
    u:SetFrameLevel(COOLDOWN_HUD_BASE_LEVEL)
    u:EnableMouse(false)
    u:SetClampedToScreen(true)
    u:Hide()
    ns.utilityCooldownHudFrame = u
    utilityHudFrame = u
    return u
end

-- Standalone Utility Cooldown HUD container anchored directly to UIParent
-- (never anchored to hudFrame or any swing bar). Saved offset lives in
-- positions.utilityHud and shifts the frame independently in Move Mode.
---@return SSTCooldownDragFrame
local function EnsureUtilitySplitDragOverlay()
    local u = EnsureUtilityHUDContainer()
    if utilitySplitOverlay then return (utilitySplitOverlay --[[@as SSTCooldownDragFrame]]) end
    ---@type SSTCooldownDragFrame
    local overlay = CreateFrame("Frame", nil, u)
    overlay:SetFrameLevel(COOLDOWN_HUD_BASE_LEVEL + 14)
    overlay:EnableMouse(false)

    local bg = overlay:CreateTexture(nil, "OVERLAY", nil, 5)
    bg:SetAllPoints(overlay)
    bg:SetColorTexture(0.03, 0.55, 0.72, 0.25)
    AddGoldRimEdges(overlay, 1, 1.5, 0.03, 0.85, 1.0, 0.90)

    local text = overlay:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER", overlay, "CENTER", 0, 0)
    local fontPath = (ns.GetDefaultFont and ns.GetDefaultFont()) or "Fonts\\FRIZQT__.TTF"
    if text.SetFont then text:SetFont(fontPath, 9, "OUTLINE") end
    text:SetTextColor(1, 1, 1, 0.95)
    text:SetText("COOLDOWN HUD")
    overlay.text = text
    overlay:Hide()

    ---@param self SSTCooldownDragFrame
    local function StopDrag(self)
        if not self.isMoving then return end
        ---@type { cursorX: number, cursorY: number, offX: number, offY: number }?
        local dragData = self.dragData
        self.isMoving = false
        self.dragData = nil
        self:SetScript("OnUpdate", nil)
        if ns.SaveHudGroupOffset then
            local offX, offY
            if dragData then
                offX, offY = dragData.offX, dragData.offY
            else
                offX, offY = ns.GetHudGroupOffset("utility")
            end
            ns.SaveHudGroupOffset("utility", offX, offY)
        end
    end

    ---@param self SSTCooldownDragFrame
    local function OnUtilityDragUpdate(self)
        if not self.isMoving or not self.dragData then
            StopDrag(self)
            return
        end
        if type(GetCursorPosition) ~= "function" then return end
        ---@type (fun(button: string):boolean)?
        local isDown = rawget(_G, "IsMouseButtonDown")
        if isDown and not isDown("LeftButton") then
            StopDrag(self)
            return
        end
        local cx, cy = GetCursorPosition()
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        local scale = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        cx, cy = cx / scale, cy / scale
        local dx = cx - self.dragData.cursorX
        local dy = cy - self.dragData.cursorY
        self.dragData.offX = self.dragData.offX + dx
        self.dragData.offY = self.dragData.offY + dy
        ---@type SSTSavedDB?
        local liveDb = rawget(_G, "SuperSwingTimerDB")
        if liveDb then
            liveDb.positions = liveDb.positions or {}
            ---@type SSTPosition?
            local pos = liveDb.positions.utilityHud
            if type(pos) ~= "table" then
                pos = {}
                liveDb.positions.utilityHud = pos
            end
            ---@cast pos SSTPosition
            pos.x = self.dragData.offX
            pos.y = self.dragData.offY
        end
        self.dragData.cursorX = cx
        self.dragData.cursorY = cy
        ns.UpdateCooldownHUD(false)
    end

    ---@param self SSTCooldownDragFrame
    ---@param button string
    local function onMouseDown(self, button)
        if button ~= "LeftButton" then return end
        if ns.IsHudGroupLocked("utility") == true then return end
        if type(GetCursorPosition) ~= "function" or not UIParent then return end
        local cx, cy = GetCursorPosition()
        cx, cy = ns.SafeNumber(cx), ns.SafeNumber(cy)
        if cx == nil or cy == nil then return end
        local scale = (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
        local startOffX, startOffY = 0, 0
        if ns.GetHudGroupOffset then
            startOffX, startOffY = ns.GetHudGroupOffset("utility")
        end
        self.isMoving = true
        self.dragData = {
            cursorX = cx / scale,
            cursorY = cy / scale,
            offX = startOffX,
            offY = startOffY,
        }
        self:SetScript("OnUpdate", OnUtilityDragUpdate)
    end
    overlay:SetScript("OnMouseDown", onMouseDown)
    ---@param self SSTCooldownDragFrame
    ---@param button string
    local function onMouseUp(self, button)
        if button == "LeftButton" then StopDrag(self) end
    end
    overlay:SetScript("OnMouseUp", onMouseUp)

    utilitySplitOverlay = overlay
    return overlay
end

local function HideUtilitySplitDragOverlay()
    if utilitySplitOverlay and utilitySplitOverlay.Hide then
        utilitySplitOverlay:Hide()
    end
end

--- Place the utility split container and its drag overlay independently on UIParent.
--  @param groupW (number) group width
--  @param groupH (number) group height
--  @param offsetX (number) current dragged x offset
--  @param offsetY (number) current dragged y offset
---@param groupW number
---@param groupH number
---@param offsetX number?
---@param offsetY number?
local function PositionUtilitySplitDragOverlay(groupW, groupH, offsetX, offsetY)
    local u = EnsureUtilityHUDContainer()
    local movable = ns.isMoveModeActive == true and (ns.IsHudGroupLocked("utility") ~= true)
    if groupW <= 0 or groupH <= 0 then
        local movableEmpty = movable
        if not movableEmpty then
            if utilityHudFrame and utilityHudFrame.Hide then
                utilityHudFrame:Hide()
            end
            HideUtilitySplitDragOverlay()
            return
        end
        local iconPx = Scale(math_max(16, math_min(64, tonumber(GetDB().cooldownHudIconSize) or 25)))
        groupW, groupH = iconPx, iconPx
    end
    u:SetSize(groupW, groupH)
    u:ClearAllPoints()
    u:SetPoint("CENTER", UIParent, "CENTER", 280 + (offsetX or 0), -50 + (offsetY or 0))
    u:Show()

    local overlay = EnsureUtilitySplitDragOverlay()
    local pad = Scale(2)
    overlay:SetSize(groupW + pad * 2, groupH + pad * 2)
    overlay:ClearAllPoints()
    overlay:SetPoint("CENTER", u, "CENTER", 0, 0)
    if overlay._sstMouseWant ~= movable then
        overlay._sstMouseWant = movable
        overlay:EnableMouse(movable)
    end
    if movable then
        overlay:Show()
    else
        overlay:Hide()
    end
end

--- Show the empty utility placeholder handle while in move mode.
--  The two UpdateCooldownHUD early-outs (HUD disabled, no buttons visible)
--  never reach LayoutVisibleButtons, the only other caller of
--  PositionUtilitySplitDragOverlay, so without this the unlocked utility
--  group has no handle to grab in exactly those states.
local function ShowEmptyUtilityHandleInMoveMode()
    if ns.isMoveModeActive ~= true or GetDB().cooldownHudSplitUtility ~= true then
        if utilityHudFrame and utilityHudFrame.Hide then
            utilityHudFrame:Hide()
        end
        HideUtilitySplitDragOverlay()
        return
    end
    local offX, offY = 0, 0
    if ns.GetHudGroupOffset then
        offX, offY = ns.GetHudGroupOffset("utility")
    end
    PositionUtilitySplitDragOverlay(0, 0, offX, offY)
end

--- Lay out visible buttons symmetrically centered per row below the container TOP.
-- E.g. 3 icons -> [-step, 0, +step]; 5 icons with maxPerRow=4 -> row 1 centered (4), row 2 centered (1).
---@param buttons SSTCooldownHUDButton[]
---@param iconSize number?
---@param spacing number?
---@param maxPerRow number?
---@param force boolean?
---@param splitUtility boolean?
local function LayoutVisibleButtons(buttons, iconSize, spacing, maxPerRow, force, splitUtility)
    local f = EnsureHUDContainer()
    local count = #buttons
    local sizePx = Scale(math_max(16, math_min(64, tonumber(iconSize) or 25)))
    local rawGap = tonumber(spacing)
    if rawGap == nil then
        rawGap = 0
    end
    local clampedGap = math_max(0, math_min(24, rawGap))
    local gapPx = (clampedGap == 0) and 0 or Scale(clampedGap)
    local perRow = math_max(1, math_floor(tonumber(maxPerRow) or 6))

    -- Split mode partition runs BEFORE sizing: match-bar-width (below)
    -- must measure the fullest group's columns, not the combined count.
    -- Defensive/utility buttons form their own group to the right of the
    -- offensive row (SwedgeTimer utility-HUD separation). Buttons stay
    -- children of hudFrame (frames do not clip), positioned with a center
    -- offset; the container grows to include the group.
    local mainButtons = buttons
    local utilityButtons = nil
    if splitUtility then
        local categories = {}
        for i = 1, count do
            categories[i] = buttons[i]._entryCategory
        end
        local mainIdx, utilIdx = ns.PartitionCooldownButtons(categories, true)
        mainButtons = {}
        for _, idx in ipairs(mainIdx) do
            mainButtons[#mainButtons + 1] = buttons[idx]
        end
        if #utilIdx > 0 then
            utilityButtons = {}
            for _, idx in ipairs(utilIdx) do
                utilityButtons[#utilityButtons + 1] = buttons[idx]
            end
        end
    end

    local utilPerRow = math_max(1, math_floor(tonumber(GetDB().cooldownHudUtilityMaxPerRow) or 6))

    -- Match-bar-width (SwedgeTimer hud_match_bar_width parity): size the icons
    -- so the fullest row exactly spans the anchor bar as drawn. Fractional
    -- sizes are kept here (not integer-snapped) so the row ends flush with the
    -- bar instead of leaving up to `count` px of slack. Off by default.
    do
        local layoutDb = GetDB()
        local mainCols = math_min(#mainButtons, perRow)
        local utilCols = utilityButtons and math_min(#utilityButtons, utilPerRow) or 0
        local fullestCols = math_max(mainCols, utilCols)
        if layoutDb and layoutDb.cooldownHudMatchBarWidth == true and fullestCols > 0 then
            local anchor = ResolveAnchorTarget()
            local barW = anchor and anchor.GetWidth and ns.SafeNumber(anchor:GetWidth()) or nil
            if barW and barW > 0 then
                local matched = (barW - (fullestCols - 1) * gapPx) / fullestCols
                if matched and matched >= 8 then
                    sizePx = matched
                end
            end
        end
    end

    if count == 0 then
        local sig = string.format("empty:%.2f:%.2f", sizePx, gapPx)
        if force or lastLayoutSig ~= sig then
            lastLayoutSig = sig
            f:SetSize(sizePx, sizePx)
        end
        return
    end

    ---@param list SSTCooldownHUDButton[]
    ---@param cols number?
    local function groupMetrics(list, cols)
        local gCols = cols or perRow
        local n = #list
        local rows = math_ceil(n / gCols)
        local maxCols = math_min(n, gCols)
        local w = maxCols * sizePx + (maxCols - 1) * gapPx
        local h = rows * sizePx + (rows - 1) * gapPx
        return rows, w, h
    end
    local _, mainW, mainH = groupMetrics(mainButtons, perRow)
    local utilW, utilH = 0, 0
    if utilityButtons then
        _, utilW, utilH = groupMetrics(utilityButtons, utilPerRow)
    end
    -- Main container sizes strictly to mainButtons (never mixed with utilityButtons).
    local containerW = math_max(mainW, sizePx)
    local containerH = math_max(mainH, sizePx)

    -- Include ordered spellIDs in layout signature so visible list changes reflow smoothly
    -- (the utility group's drag offset is part of it too: a drag reflows at once).
    local utilSigX, utilSigY = 0, 0
    if splitUtility and ns.GetHudGroupOffset then
        utilSigX, utilSigY = ns.GetHudGroupOffset("utility")
    end
    ---@type (string|number)[]
    local parts = { count, perRow, utilPerRow, math_floor(sizePx * 10), math_floor(gapPx * 10), splitUtility and 1 or 0,
        math_floor(utilSigX + 0.5), math_floor(utilSigY + 0.5),
        (GetDB().cooldownHudZoomIcons == false) and 0 or 1,
        math_floor((ns.SafeNumber(GetDB().cooldownHudBorderSize) or 1) * 10) }
    for i = 1, count do
        parts[#parts + 1] = buttons[i]._entryKey or buttons[i]._spellID or i
    end
    local sig = table.concat(parts, ":")
    if not force and lastLayoutSig == sig then
        return
    end
    lastLayoutSig = sig

    f:SetSize(containerW, containerH)
    local fontPath = (ns.GetDefaultFont and ns.GetDefaultFont()) or "Fonts\\FRIZQT__.TTF"
    local fontScale = 1
    do
        local layoutDb = GetDB()
        local scaled = layoutDb and ns.SafeNumber(layoutDb.cooldownHudFontScale) or nil
        if scaled ~= nil and scaled > 0 then fontScale = scaled end
    end
    local numFontSize = math_max(8, math_floor(sizePx * 0.36 * fontScale + 0.5))
    local chgFontSize = math_max(8, math_floor(sizePx * 0.28 * fontScale + 0.5))

    ---@param list SSTCooldownHUDButton[]
    ---@param parentFrame Frame
    ---@param cols number?
    local function layoutGroup(list, parentFrame, cols)
        local gCols = cols or perRow
        local n = #list
        local rows = math_ceil(n / gCols)
        for rowIdx = 0, rows - 1 do
            local startIdx = rowIdx * gCols + 1
            local endIdx = math_min(n, startIdx + gCols - 1)
            local rowCount = endIdx - startIdx + 1
            local rowWidth = rowCount * sizePx + (rowCount - 1) * gapPx
            local startX = -(rowWidth / 2) + (sizePx / 2)
            local yOffset = -(sizePx / 2) - rowIdx * (sizePx + gapPx)

            for colIdx = 0, rowCount - 1 do
                local btn = list[startIdx + colIdx]
                local xOffset = startX + colIdx * (sizePx + gapPx)
                if btn.SetParent and btn:GetParent() ~= parentFrame then
                    btn:SetParent(parentFrame)
                end
                btn:SetSize(sizePx, sizePx)
                btn:ClearAllPoints()
                btn:SetPoint("CENTER", parentFrame, "TOP", xOffset, yOffset)
                -- Border thickness (0 hides the hairlines entirely).
                if btn.border and btn.border.top then
                    local borderPx = ns.SafeNumber(GetDB().cooldownHudBorderSize)
                    if borderPx == nil then borderPx = 1 end
                    if borderPx < 0 then borderPx = 0 end
                    if borderPx > 4 then borderPx = 4 end
                    btn.border.top:SetHeight(math_max(borderPx, 0))
                    btn.border.bottom:SetHeight(math_max(borderPx, 0))
                    btn.border.left:SetWidth(math_max(borderPx, 0))
                    btn.border.right:SetWidth(math_max(borderPx, 0))
                end
                -- Icon zoom: strip the Blizzard bevel by default; off shows the
                -- full texture (SwedgeTimer hud_zoom parity).
                if btn.icon and btn.icon.SetTexCoord then
                    if GetDB().cooldownHudZoomIcons == false then
                        btn.icon:SetTexCoord(0, 1, 0, 1)
                    else
                        btn.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                    end
                end
                if btn.countText and btn.countText.SetFont then
                    btn.countText:SetFont(fontPath, numFontSize, "OUTLINE")
                end
                if btn.chargesText and btn.chargesText.SetFont then
                    btn.chargesText:SetFont(fontPath, chgFontSize, "OUTLINE")
                end
            end
        end
    end

    if utilityButtons then
        local utilOffX, utilOffY = 0, 0
        if ns.GetHudGroupOffset then
            utilOffX, utilOffY = ns.GetHudGroupOffset("utility")
        end
        local u = EnsureUtilityHUDContainer()
        PositionUtilitySplitDragOverlay(utilW, utilH, utilOffX, utilOffY)
        layoutGroup(mainButtons, f, perRow)
        layoutGroup(utilityButtons, u, utilPerRow)
    else
        if splitUtility then
            local emptyOffX, emptyOffY = 0, 0
            if ns.GetHudGroupOffset then
                emptyOffX, emptyOffY = ns.GetHudGroupOffset("utility")
            end
            PositionUtilitySplitDragOverlay(0, 0, emptyOffX, emptyOffY)
        else
            if utilityHudFrame and utilityHudFrame.Hide then
                utilityHudFrame:Hide()
            end
            HideUtilitySplitDragOverlay()
        end
        layoutGroup(mainButtons, f, perRow)
    end
end

-- ============================================================
-- Item Entry Resolution (trinkets + consumables)
-- ============================================================
-- All era-critical globals below are MCP-verified callable on every SST
-- client (GetInventoryItemCooldown / GetInventoryItemTexture exist on
-- Era, Anniversary, Titanforge-lineage and WoW Forever). Every read is
-- pcall'd and SafeNumber-gated: a secret or missing read fails closed
-- (slot hidden or ready face), never a guessed cooldown.

--- Pure consumable slot state classification (SwedgeTimer
--- compute_item_known / paint_item_slot semantics): first carried wins,
--- else first live cooldown, else unknown when any read was unreadable,
--- else hidden. Reads are pre-probed { count, startTime, duration,
--- readable } entries in ladder order.
--- @return (string|nil) "carried" | "cooldown" | "unknown" | nil
--- @return (number|nil) index of the winning read
---@param reads SSTCooldownConsumableRead[]?
---@return ("carried"|"unknown"|"cooldown"|nil?), integer?
function ns.ClassifyConsumableStates(reads)
    if type(reads) ~= "table" then return nil, nil end
    local firstCooldownIdx = nil
    local anyUnknown = false
    ---@cast reads SSTCooldownConsumableRead[]
    for i = 1, #reads do
        local read = reads[i]
        if type(read) == "table" then
            if read.count == nil or read.readable ~= true then
                anyUnknown = true
            end
            if type(read.count) == "number" and read.count > 0 then
                return "carried", i
            end
            if firstCooldownIdx == nil and read.readable == true
                and type(read.startTime) == "number" and read.startTime > 0
                and type(read.duration) == "number" and read.duration > 1.51 then
                firstCooldownIdx = i
            end
        end
    end
    if firstCooldownIdx ~= nil then
        return "cooldown", firstCooldownIdx
    end
    if anyUnknown then
        return "unknown", 1
    end
    return nil, nil
end

--- Pure split-mode partition: indices of buttons whose category belongs
--- to the utility group (defensive/utility) when split is on.
---@param categories string[]?
---@param splitOn boolean?
---@return integer[] mainIdx, integer[] utilIdx
function ns.PartitionCooldownButtons(categories, splitOn)
    local mainIdx, utilIdx = {}, {}
    if type(categories) ~= "table" then return mainIdx, utilIdx end
    for i = 1, #categories do
        local cat = categories[i]
        if splitOn and (cat == "defensive" or cat == "utility") then
            utilIdx[#utilIdx + 1] = i
        else
            mainIdx[#mainIdx + 1] = i
        end
    end
    return mainIdx, utilIdx
end

local function GetItemFamilyBucket()
    if ns.isForever == true then return "FOREVER" end
    if ns.IsForeverClient and ns.IsForeverClient() then return "FOREVER" end
    if ns.isTBC == true then return "TBC" end
    return "CLASSIC"
end

---@param itemID number?
---@return (number|string)?
local function ResolveItemTexture(itemID)
    if type(itemID) ~= "number" then return nil end
    ---@type table?
    local cItem = rawget(_G, "C_Item")
    if type(cItem) == "table" and type(cItem.GetItemInfo) == "function" then
        ---@type boolean, { iconFileID: (number|string)? }?
        local ok, info = pcall(cItem.GetItemInfo, itemID)
        if ok and type(info) == "table" and info.iconFileID ~= nil then
            return info.iconFileID
        end
    end
    ---@type (fun(itemInfo: number):string, string, number, number, number, string, string, number, string, number, number, number, number, number, number, number?, boolean)?
    local getInfo = rawget(_G, "GetItemInfo")
    if type(getInfo) == "function" then
        local ok, _, _, _, _, _, _, _, _, icon = pcall(getInfo, itemID)
        if ok and icon ~= nil then return icon end
    end
    return nil
end

---@param itemID number
---@return number?
local function GetItemCarriedCount(itemID)
    ---@type table?
    local cItem = rawget(_G, "C_Item")
    if type(cItem) == "table" and type(cItem.GetItemCount) == "function" then
        local ok, value = pcall(cItem.GetItemCount, itemID)
        if ok then
            local count = ns.SafeNumber(value)
            if count ~= nil then return count end
        end
    end
    ---@type table?
    local container = rawget(_G, "C_Container")
    if type(container) == "table" and type(container.GetItemCount) == "function" then
        local ok, value = pcall(container.GetItemCount, itemID)
        if ok then
            local count = ns.SafeNumber(value)
            if count ~= nil then return count end
        end
    end
    ---@type (fun(itemID: number):number)?
    local legacy = rawget(_G, "GetItemCount")
    if type(legacy) == "function" then
        local ok, value = pcall(legacy, itemID)
        if ok then return ns.SafeNumber(value) end
    end
    return nil
end

---@param invSlot integer
---@return number, number, boolean
local function GetItemSlotCooldown(invSlot)
    -- Returns (startTime, duration, readable); unreadable (secret) reads
    -- readable=false so trinkets paint the grey unknown face, not ready.
    ---@type (fun(unit: string, invSlotId: number):number, number, number)?
    local fn = rawget(_G, "GetInventoryItemCooldown")
    if type(fn) ~= "function" then return 0, 0, false end
    local ok, startTime, duration = pcall(fn, "player", invSlot)
    if not ok then return 0, 0, false end
    local startNum = ns.SafeNumber(startTime)
    local durNum = ns.SafeNumber(duration)
    if startNum == nil or durNum == nil then return 0, 0, false end
    return startNum, durNum, true
end

---@param itemID integer
---@return number, number, boolean
local function GetBagItemCooldown(itemID)
    -- Returns (startTime, duration, readable). Unreadable numbers (secret
    -- on Forever, API absent) read readable=false so the paint path can
    -- show the grey unknown face instead of fabricating "ready".
    ---@type (fun(itemID: number):number, number, boolean)?
    local legacy = rawget(_G, "GetItemCooldown")
    if type(legacy) ~= "function" then return 0, 0, false end
    local ok, startTime, duration = pcall(legacy, itemID)
    if not ok then return 0, 0, false end
    local startNum = ns.SafeNumber(startTime)
    local durNum = ns.SafeNumber(duration)
    if startNum == nil or durNum == nil then return 0, 0, false end
    return startNum, durNum, true
end

---@param entry SSTCooldownCatalogEntry?
---@return SSTCooldownResolvedItem?
local function ResolveLiveItem(entry)
    if type(entry) ~= "table" then return nil end
    if type(entry.invSlot) == "number" then
        local invSlot = entry.invSlot
        ---@type (fun(unit: string, invSlotId: number):string?)?
        local linkFn = rawget(_G, "GetInventoryItemLink")
        ---@type string?
        local link = nil
        if type(linkFn) == "function" then
            local ok, value = pcall(linkFn, "player", invSlot)
            if ok then link = value end
        end
        if type(link) ~= "string" then return nil end
        ---@type (number|string)?
        local texture = nil
        ---@type (fun(unit: UnitToken, invSlotId: number):number)?
        local texFn = rawget(_G, "GetInventoryItemTexture")
        if type(texFn) == "function" then
            local ok, value = pcall(texFn, "player", invSlot)
            if ok then texture = value end
        end
        local itemID = tonumber(string.match(link, "item:(%d+)"))
        if invSlot == 13 or invSlot == 14 then
            ---@type table?
            local cItem = rawget(_G, "C_Item")
            ---@type (fun(itemInfo: number|string):string?, number?)?
            local getSpell = (type(cItem) == "table" and type(cItem.GetItemSpell) == "function" and cItem.GetItemSpell)
                or rawget(_G, "GetItemSpell")
            if type(getSpell) == "function" then
                local okSp, spellName, spellID = pcall(getSpell, itemID or link)
                if okSp and spellName == nil and spellID == nil then
                    return nil
                end
            end
        end
        if texture == nil and itemID ~= nil then
            texture = ResolveItemTexture(itemID)
        end
        if texture == nil then return nil end
        local startTime, duration, readable = GetItemSlotCooldown(invSlot --[[@as integer]])
        return {
            state = "carried", itemID = itemID, texture = texture, count = 0,
            startTime = startTime, duration = duration, restricted = not readable,
        }
    end
    ---@type number[]?
    local ids = nil
    local bucket = GetItemFamilyBucket()
    if type(entry.itemsByClass) == "table" then
        ---@type table?
        local classEntry = type(ns.playerClass) == "string" and entry.itemsByClass[ns.playerClass] or nil
        if type(classEntry) == "table" then
            ---@cast classEntry table<string, number[]>
            ids = classEntry[bucket]
        end
    elseif type(entry.items) == "table" then
        local items = entry.items
        ---@cast items table<string, number[]>
        ids = items[bucket]
    end
    if type(ids) ~= "table" then return nil end
    ---@cast ids number[]
    -- Probe every ladder entry, then classify with the pure state machine
    -- (carried > live cooldown > unknown > hidden; weakest-first order).
    ---@type SSTCooldownConsumableRead[]
    local reads = {}
    for i = 1, #ids do
        local startTime, duration, readable = GetBagItemCooldown(ids[i])
        reads[i] = {
            count = GetItemCarriedCount(ids[i]),
            startTime = startTime,
            duration = duration,
            readable = readable,
        }
    end
    local state, winIdx = ns.ClassifyConsumableStates(reads)
    if state == nil or type(winIdx) ~= "number" then return nil end
    local winRead = reads[winIdx]
    local winId = ids[winIdx]
    local texture = ResolveItemTexture(state == "unknown" and ids[1] or winId)
    if texture == nil then return nil end
    if state == "carried" then
        return {
            state = "carried", itemID = winId, texture = texture,
            count = winRead.count, startTime = winRead.startTime, duration = winRead.duration,
            restricted = winRead.readable ~= true,
        }
    elseif state == "cooldown" then
        return {
            state = "cooldown", itemID = winId, texture = texture,
            count = 0, startTime = winRead.startTime, duration = winRead.duration,
            restricted = false,
        }
    end
    return { state = "unknown", itemID = ids[1], texture = texture, count = 0, startTime = 0, duration = 0, restricted = true }
end

-- Forward declaration: UpdateItemButton/UpdateHawkButton (above its
-- definition) call the classic-path glow painter; without this they would
-- resolve to a nil global at runtime.
---@type fun(btn: SSTCooldownHUDButton, shouldGlow: boolean?)
local SetClassicGlowState

---@param btn SSTCooldownHUDButton
---@param entry SSTCooldownCatalogEntry
---@param db SSTSavedDB
---@param now number
---@return boolean, boolean
local function UpdateItemButton(btn, entry, db, now)
    local glowEnabled = (db.cooldownHudShowGlow ~= false) and (db.showGlowEffects ~= false)
    local glowSec = tonumber(db.cooldownHudGlowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    local showNumbers = (db.cooldownHudShowNumbers ~= false)
    local resolved = ResolveLiveItem(entry)
    if resolved == nil then
        return false, false
    end
    if btn.icon and btn._lastTex ~= resolved.texture then
        btn._lastTex = resolved.texture
        btn.icon:SetTexture(resolved.texture or DEFAULT_FALLBACK_ICON)
    end
    ConfigureCooldownSwipe(btn.cooldown, showNumbers)
    -- Unknown face (Swedge paint_item_slot): restricted/unreadable reads
    -- paint desaturated with no cooldown, never a fabricated ready state.
    if resolved.state == "unknown" or resolved.restricted == true then
        if btn.icon and btn.icon.SetDesaturated then
            btn.icon:SetDesaturated(true)
            btn._desatActive = true
        end
        if btn.cooldown and btn.cooldown.Clear then btn.cooldown:Clear() end
        if btn.countText then btn.countText:Hide() end
        SetClassicGlowState(btn, false)
        return true, false
    end
    if btn._desatActive and btn.icon and btn.icon.SetDesaturated then
        btn.icon:SetDesaturated(false)
        btn._desatActive = false
    end
    local remaining = 0
    if resolved.duration ~= nil and resolved.duration > 0 then
        remaining = math_max((resolved.startTime or 0) + resolved.duration - now, 0)
        if btn.cooldown and btn.cooldown.SetCooldown then
            btn.cooldown:SetCooldown(resolved.startTime or 0, resolved.duration, 1)
        end
    elseif btn.cooldown and btn.cooldown.Clear then
        btn.cooldown:Clear()
    end
    if btn.countText then
        if resolved.count ~= nil and resolved.count > 1 then
            btn.countText:SetText(tostring(resolved.count))
            btn.countText:Show()
        else
            btn.countText:Hide()
        end
    end
    SetClassicGlowState(btn, glowEnabled and remaining > 0 and remaining <= glowSec)
    return true, remaining > 0
end

-- Summon Hawk paint (one dedicated icon per active hawk cast):
-- each slot tracks its own 18s duration sweep and expiring glow independently.
---@param btn SSTCooldownHUDButton
---@param db SSTSavedDB
---@param now number
---@param slotIndex integer?
---@return boolean, boolean
local function UpdateHawkButton(btn, db, now, slotIndex)
    local slot = slotIndex or 1
    ---@type boolean, number, number?, number
    local active, remaining, startT, dur = false, 0, nil, 18
    if ns.GetHunterHawkSlot then
        ---@type boolean, number, number?, number
        local hawkActive, hawkRemaining, hawkStart, hawkDur = ns.GetHunterHawkSlot(slot)
        active, remaining, startT, dur = hawkActive, hawkRemaining, hawkStart, hawkDur
    elseif slot == 1 and ns.GetHunterHawkCount then
        ---@type number, number, number?, number
        local count, hawkRemaining, hawkStart, hawkDur = ns.GetHunterHawkCount()
        count, remaining, startT, dur = count, hawkRemaining, hawkStart, hawkDur
        active = (count or 0) > 0
    end
    if not active then return false, false end
    local glowEnabled = (db.cooldownHudShowGlow ~= false) and (db.showGlowEffects ~= false)
    local glowSec = tonumber(db.cooldownHudGlowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    local showNumbers = (db.cooldownHudShowNumbers ~= false)
    ConfigureCooldownSwipe(btn.cooldown, showNumbers)
    if remaining ~= nil and remaining > 0 and startT ~= nil and dur ~= nil and dur > 0 then
        if btn.cooldown and btn.cooldown.SetCooldown then
            btn.cooldown:SetCooldown(startT, dur, 1)
        end
    elseif btn.cooldown and btn.cooldown.Clear then
        btn.cooldown:Clear()
    end
    if btn.countText then
        btn.countText:Hide()
    end
    SetClassicGlowState(btn, glowEnabled and remaining ~= nil and remaining > 0 and remaining <= glowSec)
    return true, remaining ~= nil and remaining > 0
end

-- ============================================================
-- Known Spell Rebuild (Leveling / Talents / Runes / Spec)
-- ============================================================
function ns.RebuildKnownCooldowns()
    ---@type SSTSavedDB
    local db = GetDB()
    local classToken = ns.playerClass
    if not classToken and type(UnitClass) == "function" then
        classToken = ns.SafeString(select(2, UnitClass("player")))
    end
    local catalog = BuildClassCatalog(classToken)
    local cats = db.cooldownHudShowCategories or {}
    local disabled = db.cooldownHudDisabledSpells or {}

    knownEntries = {}
    local seenNames = {}

    for _, entry in ipairs(catalog) do
        local catEnabled = (cats[entry.category or "offensive"] ~= false)
        local spellEnabled = (disabled[entry.key] ~= true)
        if catEnabled and spellEnabled then
            if entry.kind == "item" then
                local resolved = ResolveLiveItem(entry)
                if resolved and not seenNames[entry.key] then
                    seenNames[entry.key] = true
                    knownEntries[#knownEntries + 1] = {
                        key = entry.key,
                        name = entry.name,
                        category = entry.category or "offensive",
                        kind = "item",
                        invSlot = entry.invSlot,
                        items = entry.items,
                        itemsByClass = entry.itemsByClass,
                        texture = resolved.texture,
                    }
                end
            end
            local knownId = ResolveKnownEntrySpellID(entry)
            if knownId and entry.kind ~= "item" and entry.key ~= "summon_hawk" then
                local hasCharges = false
                ---@type table?
                local cSpell = rawget(_G, "C_Spell")
                if type(cSpell) == "table" and type(cSpell.GetSpellCharges) == "function" then
                    local okChg, chgInfo = pcall(cSpell.GetSpellCharges, knownId)
                    local maxChg = okChg and type(chgInfo) == "table" and ns.SafeNumber(chgInfo.maxCharges) or nil
                    if maxChg ~= nil and maxChg > 0 then
                        hasCharges = true
                    end
                end
                if not hasCharges then
                    ---@type (fun(spellid: number):number, number)?
                    local getBaseCd = rawget(_G, "GetSpellBaseCooldown")
                    if type(getBaseCd) == "function" then
                        local okCd, baseCdMs = pcall(getBaseCd, knownId)
                        local baseMs = okCd and ns.SafeNumber(baseCdMs) or nil
                        if baseMs ~= nil and baseMs <= 1500 then
                            knownId = nil
                        end
                    end
                end
            end
            if knownId and entry.kind ~= "item" then
                local resolvedName = ResolveSpellName(knownId) or entry.name
                if not seenNames[resolvedName] then
                    seenNames[resolvedName] = true
                    local resolvedTex = ResolveSpellTexture(knownId, entry.fallbackIcon)
                    knownEntries[#knownEntries + 1] = {
                        key = entry.key,
                        name = resolvedName,
                        spellID = knownId,
                        category = entry.category or "offensive",
                        texture = resolvedTex,
                    }
                    if entry.key == "summon_hawk" then
                        knownEntries[#knownEntries + 1] = {
                            key = "summon_hawk_2",
                            name = resolvedName .. " #2",
                            spellID = knownId,
                            category = entry.category or "offensive",
                            texture = resolvedTex,
                            hawkSlot = 2,
                        }
                    end
                end
            end
        end
    end

    lastLayoutSig = nil
end

-- ============================================================
-- Per-Button State Evaluation (Forever Secret & Classic Modes)
-- ============================================================
---@param spellID number?
---@return boolean
local function IsSpellProcOverlayed(spellID)
    if type(spellID) ~= "number" then
        return false
    end
    ---@type table?
    local sao = rawget(_G, "C_SpellActivationOverlay")
    if type(sao) == "table" and type(sao.IsSpellOverlayed) == "function" then
        local ok, active = pcall(sao.IsSpellOverlayed, spellID)
        if ok and (not ns.CanAccessValue or ns.CanAccessValue(active)) then
            return active == true
        end
    end
    ---@type (fun(spellID: number):boolean)?
    local legacy = rawget(_G, "IsSpellOverlayed")
    if type(legacy) == "function" then
        local ok, active = pcall(legacy, spellID)
        if ok and (not ns.CanAccessValue or ns.CanAccessValue(active)) then
            return active == true
        end
    end
    return false
end

---@param btn SSTCooldownHUDButton
---@param shouldGlow boolean?
local function SetClassicGlowStateImpl(btn, shouldGlow)
    local target = (shouldGlow == true)
    if btn._glowActive ~= target then
        btn._glowActive = target
        if ns.Glow and ns.Glow.SetIcon then
            ns.Glow.SetIcon(btn, target, COOLDOWN_GLOW_GOLD)
        end
    end
    -- When LibCustomGlow isn't active or is disabled, keep rim clean in fallback state
    local lcgActive = target and ns.Glow and ns.Glow.IsEnabled and ns.Glow.IsEnabled()
    if btn.glowOverlay then
        btn.glowOverlay:SetAlpha((target and not lcgActive) and 1 or 0)
    end
end
SetClassicGlowState = SetClassicGlowStateImpl

---@param btn SSTCooldownHUDButton
local function ClearButtonVisuals(btn)
    if btn.cooldown then
        btn.cooldown._sstSwipeShowNumbers = nil
    end
    if btn.cooldown and btn.cooldown.Clear then
        btn.cooldown:Clear()
    elseif btn.cooldown and btn.cooldown.SetCooldown then
        btn.cooldown:SetCooldown(0, 0)
    end
    SetClassicGlowState(btn, false)
    btn._lastTintR = nil
    btn._lastTintG = nil
    btn._lastTintB = nil
    btn._secretSpellID = nil
    btn._secretDurObj = nil
    btn._secretLastQueryAt = nil
    btn._secretKnownRealCd = nil
    btn._secretProcActive = nil
    if btn.icon and btn.icon.SetVertexColor then
        btn.icon:SetVertexColor(1, 1, 1, 1)
    end
    if btn._desatActive and btn.icon and btn.icon.SetDesaturated then
        btn.icon:SetDesaturated(false)
        btn._desatActive = false
    end
    if btn.countText then
        btn.countText:SetText("")
        btn.countText:Hide()
    end
    if btn.chargesText then
        btn.chargesText:Hide()
    end
end

---@param remaining number
---@return string
local function FormatCooldownText(remaining)
    if remaining <= 0 then
        return ""
    elseif remaining < COOLDOWN_EXPIRING_GLOW_SECONDS then
        return string.format("%.1f", remaining)
    elseif remaining < 60 then
        return tostring(math_ceil(remaining))
    elseif remaining < 3600 then
        return tostring(math_floor(remaining / 60)) .. "m"
    else
        return tostring(math_floor(remaining / 3600)) .. "h"
    end
end

---@return boolean
local function ShouldUseCustomCountdownText()
    if ShouldUseSecretCooldowns() then
        return false
    end
    ---@type (fun(name: CVar):string?)?
    local getCVar = rawget(_G, "GetCVar")
    if type(getCVar) == "function" then
        local ok, val = pcall(getCVar, "countdownForCooldowns")
        if ok and val == "1" then
            return false
        end
    end
    return true
end

---@param spellID integer
---@return number, number, number, number, boolean
local function QueryStandardCooldown(spellID)
    local startTime, duration, enabled, modRate = 0, 0, 1, 1
    local checkSecrets = ns.IsForeverClient and ns.IsForeverClient() or (ns.isForever == true)
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellCooldown) == "function" then
        local ok, info = pcall(cSpell.GetSpellCooldown, spellID)
        if ok and type(info) == "table" then
            if checkSecrets and (not ns.CanAccessTable(info) or not ns.CanAccessAllValues(info.startTime, info.duration)) then
                return 0, 0, 1, 1, true
            end
            startTime = tonumber(info.startTime) or 0
            duration = tonumber(info.duration) or 0
            if checkSecrets and not ns.CanAccessValue(info.isEnabled) then
                enabled = 1
            else
                enabled = info.isEnabled and 1 or 0
            end
            modRate = (not checkSecrets or ns.CanAccessValue(info.modRate)) and (tonumber(info.modRate) or 1) or 1
            return startTime, duration, enabled, modRate, false
        end
    end
    ---@type (fun(spell: number|string):number, number, number, number)?
    local getCD = rawget(_G, "GetSpellCooldown")
    if type(getCD) == "function" then
        local ok, s, d, en, mr = pcall(getCD, spellID)
        if ok then
            if checkSecrets and not ns.CanAccessAllValues(s, d) then
                return 0, 0, 1, 1, true
            end
            startTime = tonumber(s) or 0
            duration = tonumber(d) or 0
            enabled = (en == 0 or en == false) and 0 or 1
            modRate = (not checkSecrets or ns.CanAccessValue(mr)) and (tonumber(mr) or 1) or 1
        end
    end
    return startTime, duration, enabled, modRate, false
end

---@param spellID integer
---@return number?, number?, number, number, boolean
local function QueryStandardCharges(spellID)
    local checkSecrets = ns.IsForeverClient and ns.IsForeverClient() or (ns.isForever == true)
    ---@type table?
    local cSpell = rawget(_G, "C_Spell")
    if type(cSpell) == "table" and type(cSpell.GetSpellCharges) == "function" then
        ---@type boolean, { currentCharges: number?, maxCharges: number?, cooldownStartTime: number?, cooldownDuration: number? }?
        local ok, info = pcall(cSpell.GetSpellCharges, spellID)
        if ok and type(info) == "table" then
            if checkSecrets and (not ns.CanAccessTable(info) or not ns.CanAccessAllValues(info.currentCharges, info.cooldownStartTime, info.cooldownDuration)) then
                return nil, nil, 0, 0, true
            end
            return info.currentCharges, info.maxCharges,
                tonumber(info.cooldownStartTime) or 0,
                tonumber(info.cooldownDuration) or 0,
                false
        end
    end
    ---@type (fun(spell: number):number, number, number, number, number)?
    local getChg = rawget(_G, "GetSpellCharges")
    if type(getChg) == "function" then
        local ok, cur, maxC, s, d = pcall(getChg, spellID)
        if ok and cur ~= nil then
            if checkSecrets and not ns.CanAccessAllValues(cur, s, d) then
                return nil, nil, 0, 0, true
            end
            return cur, maxC, tonumber(s) or 0, tonumber(d) or 0, false
        end
    end
    return nil, nil, 0, 0, false
end

---@param btn SSTCooldownHUDButton
---@param spellID integer
---@param db SSTSavedDB
---@param now number
---@param forceQuery boolean?
---@return boolean, boolean
local function UpdateButtonSecret(btn, spellID, db, now, forceQuery)
    local glowEnabled = (db.cooldownHudShowGlow ~= false) and (db.showGlowEffects ~= false)
    local glowSec = tonumber(db.cooldownHudGlowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    local showNumbers = (db.cooldownHudShowNumbers ~= false)
    local showCharges = (db.cooldownHudShowCharges ~= false)
    local showReady = (db.cooldownHudShowReady ~= false)

    ConfigureCooldownSwipe(btn.cooldown, showNumbers)
    if btn._glowActive then
        btn._glowActive = false
        if ns.Glow and ns.Glow.SetIcon then
            ns.Glow.SetIcon(btn, false, COOLDOWN_GLOW_GOLD)
        end
    end

    if btn.countText then
        btn.countText:Hide()
    end

    local needQuery = (forceQuery == true)
        or btn._secretSpellID ~= spellID
        or btn._secretLastQueryAt == nil
        or (now - btn._secretLastQueryAt) >= 0.5

    ---@type boolean?
    local knownRealCd = btn._secretKnownRealCd
    ---@type table?
    local durObj = btn._secretDurObj
    ---@type boolean?
    local procActive

    if needQuery then
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        -- Inspect NeverSecret booleans when table contents are accessible.
        knownRealCd = nil
        if type(cSpell) == "table" and type(cSpell.GetSpellCooldown) == "function" then
            local ok, cdInfo = pcall(cSpell.GetSpellCooldown, spellID)
            if ok and ns.CanAccessTable(cdInfo) and type(cdInfo.isActive) == "boolean" then
                knownRealCd = (cdInfo.isActive == true) and (cdInfo.isOnGCD ~= true)
            end
        end

        -- Inspect NeverSecret maxCharges / isActive and pass secret currentCharges unchanged.
        local hasChargeCooldown = false
        local chgTableOk = false
        ---@type table?
        local chgInfo = nil
        if type(cSpell) == "table" and type(cSpell.GetSpellCharges) == "function" then
            ---@type boolean, table?
            local ok, fetchedChg = pcall(cSpell.GetSpellCharges, spellID)
            if ok and ns.CanAccessTable(fetchedChg) then
                ---@cast fetchedChg table
                chgTableOk = true
                chgInfo = fetchedChg
                ---@type SSTLuaValue?
                local maxChg = fetchedChg.maxCharges
                if ns.CanAccessValue(maxChg) and type(maxChg) == "number" and maxChg > 1 then
                    if ns.CanAccessValue(fetchedChg.isActive) and type(fetchedChg.isActive) == "boolean"
                        and fetchedChg.isActive == true then
                        hasChargeCooldown = true
                        knownRealCd = true
                    end
                end
            end
        end

        if btn.chargesText then
            if showCharges and chgTableOk and chgInfo ~= nil then
                ---@type SSTLuaValue?
                local maxChg = chgInfo.maxCharges
                ---@type SSTLuaValue?
                local curChg = chgInfo.currentCharges
                if ns.CanAccessValue(maxChg) and type(maxChg) == "number" and maxChg > 1
                    and (ns.IsSecretValue(curChg) or curChg ~= nil) then
                    -- SetText accepts a secret argument; only the nil test above
                    -- must never run on one.
                    pcall(btn.chargesText.SetText, btn.chargesText, (curChg --[[@as string]]))
                    btn.chargesText:Show()
                else
                    btn.chargesText:Hide()
                end
            else
                btn.chargesText:Hide()
            end
        end

        -- Query secret-safe DurationObject: prefer charge duration during recharge, else ignoreGCD=true.
        durObj = nil
        if hasChargeCooldown and type(cSpell) == "table" and type(cSpell.GetSpellChargeDuration) == "function" then
            ---@type boolean, table?
            local ok, fetched = pcall(cSpell.GetSpellChargeDuration, spellID)
            if ok and fetched then
                durObj = fetched
            end
        end
        if not durObj and type(cSpell) == "table" and type(cSpell.GetSpellCooldownDuration) == "function" then
            ---@type boolean, table?
            local ok, fetched = pcall(cSpell.GetSpellCooldownDuration, spellID, true)
            if ok and fetched then
                durObj = fetched
            end
        end

        if btn.cooldown and btn.cooldown.SetCooldownFromDurationObject then
            if durObj then
                pcall(btn.cooldown.SetCooldownFromDurationObject, btn.cooldown, durObj, true)
                if knownRealCd ~= false then
                    cooldownEventWindowUntil = math_max(cooldownEventWindowUntil, now + 5)
                end
            elseif btn.cooldown.Clear then
                btn.cooldown:Clear()
            end
        end

        procActive = glowEnabled and IsSpellProcOverlayed(spellID)
        btn._secretSpellID = spellID
        btn._secretKnownRealCd = knownRealCd
        btn._secretDurObj = durObj
        btn._secretProcActive = procActive
        btn._secretLastQueryAt = now
    else
        procActive = glowEnabled and (btn._secretProcActive == true)
        if not showCharges and btn.chargesText then
            btn.chargesText:Hide()
        end
    end

    -- Step curve evaluates remaining duration to 1 inside (0, glowSec] without branching in Lua.
    -- Reactive spell activation overlays (e.g. Expose Prey -> Mongoose Bite, Overpower)
    -- are plain booleans on Forever and light up immediately regardless of cooldown state.
    local curve = glowEnabled and GetCooldownGlowCurve(glowSec) or nil
    if btn.glowOverlay then
        if procActive then
            btn.glowOverlay:SetAlpha(1)
        elseif curve and durObj and type(durObj.EvaluateRemainingDuration) == "function" then
            local evalOk, alpha = pcall(durObj.EvaluateRemainingDuration, durObj, curve)
            if evalOk and alpha ~= nil then
                pcall(btn.glowOverlay.SetAlpha, btn.glowOverlay, alpha)
            else
                btn.glowOverlay:SetAlpha(0)
            end
        else
            btn.glowOverlay:SetAlpha(0)
        end
    end

    if knownRealCd == false and not showReady and not procActive then
        return false, false
    end

    local onCd = (knownRealCd == true) or (knownRealCd == nil and durObj ~= nil)
    return true, onCd
end

---@param btn SSTCooldownHUDButton
---@param spellID integer
---@param db SSTSavedDB
---@param now number
---@param gcdStart number
---@param gcdDur number
---@return boolean, boolean
local function UpdateButtonStandard(btn, spellID, db, now, gcdStart, gcdDur)
    local glowEnabled = (db.cooldownHudShowGlow ~= false) and (db.showGlowEffects ~= false)
    local glowSec = tonumber(db.cooldownHudGlowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    local showNumbers = (db.cooldownHudShowNumbers ~= false)
    local showCharges = (db.cooldownHudShowCharges ~= false)
    local desatOnCd = (db.cooldownHudDesaturateOnCd == true)
    local customTextMode = showNumbers and ShouldUseCustomCountdownText()
    local procActive = glowEnabled and IsSpellProcOverlayed(spellID)

    ConfigureCooldownSwipe(btn.cooldown, showNumbers and not customTextMode)

    local startTime, duration, enabled, modRate, cdSecret = QueryStandardCooldown(spellID)
    local curChg, maxChg, chgStart, chgDur, chgSecret = QueryStandardCharges(spellID)
    if cdSecret or chgSecret then
        return UpdateButtonSecret(btn, spellID, db, now)
    end

    -- Charge-based abilities recharge cleanly when charges < maxCharges
    local curNum = tonumber(curChg)
    local maxNum = tonumber(maxChg)
    if maxNum and maxNum > 1 and curNum and curNum < maxNum and chgDur and chgDur > 0 then
        startTime = chgStart
        duration = chgDur
    end

    -- Exclude global cooldown (1.5s pulse) so ready abilities don't flicker dark/glow on every filler cast
    local isPureGcd = false
    if duration > 0 and duration <= 1.65 then
        local matchesGcd = (gcdDur > 0 and startTime == gcdStart and math.abs(duration - gcdDur) < 0.05)
        if matchesGcd or not btn._realCdActive then
            isPureGcd = true
        end
    end

    local remaining = 0
    if not isPureGcd and startTime > 0 and duration > 0 and enabled ~= 0 then
        remaining = (startTime + duration) - now
        if remaining > 0 then
            if duration > 1.65 then
                btn._realCdActive = true
            end
        else
            remaining = 0
            btn._realCdActive = false
        end
    else
        btn._realCdActive = false
    end

    if remaining > 0 then
        if btn.cooldown and btn.cooldown.SetCooldown then
            btn.cooldown:SetCooldown(startTime, duration, modRate)
        end
        if desatOnCd ~= btn._desatActive and btn.icon and btn.icon.SetDesaturated then
            btn.icon:SetDesaturated(desatOnCd)
            btn._desatActive = desatOnCd
        end

        local inGlowWindow = procActive or (glowEnabled and remaining <= glowSec)
        SetClassicGlowState(btn, inGlowWindow)

        if customTextMode and btn.countText then
            btn.countText:SetText(FormatCooldownText(remaining))
            if remaining <= glowSec then
                btn.countText:SetTextColor(1.0, 0.85, 0.20, 1.0)
            else
                btn.countText:SetTextColor(1.0, 1.0, 1.0, 0.95)
            end
            btn.countText:Show()
        elseif btn.countText then
            btn.countText:Hide()
        end
    else
        ClearButtonVisuals(btn)
        if procActive then
            SetClassicGlowState(btn, true)
        end
    end

    if btn.chargesText then
        if showCharges and maxNum and maxNum > 1 and curNum ~= nil then
            btn.chargesText:SetText(tostring(curNum))
            btn.chargesText:Show()
        else
            btn.chargesText:Hide()
        end
    end

    local onCooldown = remaining > 0
    local shouldDisplay = (db.cooldownHudShowReady ~= false) or onCooldown or procActive
    return shouldDisplay, onCooldown
end

-- ============================================================
-- Preview Mode Driver (Out-of-Combat Testing)
-- ============================================================
---@param db SSTSavedDB
---@return SSTCooldownCatalogEntry[]
local function BuildPreviewEntries(db)
    local out = {}
    local seenKeys = {}
    local limit = math_min(#knownEntries, 4)
    for i = 1, limit do
        local e = knownEntries[i]
        out[#out + 1] = e
        if e.key then seenKeys[e.key] = true end
    end
    if #out >= 4 then
        return out
    end
    local catalog = BuildClassCatalog(ns.playerClass)
    local cats = db.cooldownHudShowCategories or {}
    local disabled = db.cooldownHudDisabledSpells or {}
    for _, entry in ipairs(catalog) do
        if entry.kind ~= "item" and not seenKeys[entry.key] and cats[entry.category or "offensive"] ~= false and disabled[entry.key] ~= true then
            local sid = entry.spellIDs and entry.spellIDs[1]
            out[#out + 1] = {
                key = entry.key,
                name = entry.name,
                spellID = sid,
                category = entry.category or "offensive",
                texture = ResolveSpellTexture(sid, entry.fallbackIcon),
            }
            seenKeys[entry.key] = true
            if #out >= 4 then break end
        end
    end
    return out
end

---@param btn SSTCooldownHUDButton
---@param idx integer
---@param db SSTSavedDB
---@param now number
---@return boolean, boolean
local function UpdateButtonPreview(btn, idx, db, now)
    local totalCycle = 20
    local demoDurations = { 0, 12, 8, 16 }
    local demoOffsets = { 0, 3, 7, 11 }
    local glowEnabled = (db.cooldownHudShowGlow ~= false) and (db.showGlowEffects ~= false)
    local glowSec = tonumber(db.cooldownHudGlowSeconds) or COOLDOWN_EXPIRING_GLOW_SECONDS
    local showNumbers = (db.cooldownHudShowNumbers ~= false)
    local customTextMode = showNumbers and ShouldUseCustomCountdownText()
    ConfigureCooldownSwipe(btn.cooldown, showNumbers and not customTextMode)

    local dur = demoDurations[idx] or 10
    if dur <= 0 then
        ClearButtonVisuals(btn)
        return true, false
    end

    local startOffset = ((now + (demoOffsets[idx] or 0)) % totalCycle)
    local remaining = math_max(0, dur - (startOffset % (dur + 2)))
    if remaining > 0 then
        local startTime = now - (dur - remaining)
        if btn.cooldown and btn.cooldown.SetCooldown then
            btn.cooldown:SetCooldown(startTime, dur, 1)
        end
        local inGlowWindow = glowEnabled and remaining <= glowSec
        SetClassicGlowState(btn, inGlowWindow)
        if btn.glowOverlay then
            btn.glowOverlay:SetAlpha(inGlowWindow and 1 or 0)
        end
        if customTextMode and btn.countText then
            btn.countText:SetText(FormatCooldownText(remaining))
            btn.countText:SetTextColor(1.0, inGlowWindow and 0.85 or 1.0, inGlowWindow and 0.20 or 1.0, 1.0)
            btn.countText:Show()
        elseif btn.countText then
            btn.countText:Hide()
        end
        return true, true
    end

    ClearButtonVisuals(btn)
    if btn.glowOverlay then btn.glowOverlay:SetAlpha(0) end
    return true, false
end

-- ============================================================
-- Main HUD Update & Active Ticker Management
-- ============================================================
---@param _ Frame
---@param elapsed number?
local function onHUDTickerUpdate(_, elapsed)
    local interval = (ShouldUseSecretCooldowns() and ns.barTestActive ~= true)
        and 0.10 or COOLDOWN_UPDATE_INTERVAL
    refreshAccum = refreshAccum + (elapsed or 0)
    if refreshAccum < interval then
        return
    end
    -- Subtract the interval instead of zeroing: resetting discarded the
    -- overshoot and quantised the refresh to the frame rate.
    refreshAccum = refreshAccum - interval
    if refreshAccum < 0 then
        refreshAccum = 0
    end
    local wasDirty = cooldownRefreshDirty
    cooldownRefreshDirty = false
    ns.UpdateCooldownHUD(false, true, wasDirty)
end

---@param enabled boolean
local function SetHUDTickerEnabled(enabled)
    local f = hudFrame
    if not f then return end
    local want = (enabled == true)
    if want == activeTickerAttached then
        return
    end
    activeTickerAttached = want
    if want then
        refreshAccum = 0
        f:SetScript("OnUpdate", onHUDTickerUpdate)
    else
        f:SetScript("OnUpdate", nil)
    end
end

---@param show boolean?
function ns.SetCooldownHUDMoveOverlay(show)
    local f = EnsureHUDContainer()
    ---@type SSTSavedDB
    local db = GetDB()
    -- The main group's own lock alone gates the overlay and the detached
    -- drag; the swing bars' master Lock Bars toggle does not veto it.
    local mainUnlocked = ns.IsHudGroupLocked("main") ~= true
    local unlocked = show and mainUnlocked
    local detached = mainUnlocked and (db.cooldownHudAnchorMode or "below_power") == "detached"
    -- The handle must not depend on db.showCooldownHud: move mode unlocks the
    -- group precisely so the user can drag it, even while the HUD is hidden.
    if unlocked then
        if f._dragOverlay then
            if f._dragOverlay.text then
                f._dragOverlay.text:SetText(detached and "COOLDOWN HUD (DRAG)" or "COOLDOWN HUD (BELOW POWER)")
            end
            f._dragOverlay:Show()
        end
        f:EnableMouse(detached)
        if detached and type(f.SetPassThroughButtons) == "function" then
            pcall(f.SetPassThroughButtons, f, "RightButton")
        end
    else
        if f._dragOverlay then
            f._dragOverlay:Hide()
        end
        f:EnableMouse(false)
    end
end


-- Resource/range icon tints (SwedgeTimer hud paint parity): blue when the
-- spell cannot be afforded, red when the target is out of range (resource
-- wins, matching Swedge's mana-first priority). Every read is pcall'd and
-- type-checked: a secret or missing answer leaves the icon untinted,
-- never wrongly tinted.
---@param btn SSTCooldownHUDButton
---@param entry SSTCooldownCatalogEntry
---@param db SSTSavedDB
---@param hasAttackableTarget boolean
local function ApplyButtonResourceTints(btn, entry, db, hasAttackableTarget)
    if not btn or not btn.icon or type(entry) ~= "table" or entry.spellID == nil then
        return
    end
    local tintR, tintG, tintB = 1, 1, 1
    local tinted = false
    if db.cooldownHudManaTint ~= false and ns.IsSpellUsableSafe then
        local _, notEnough = ns.IsSpellUsableSafe(entry.spellID)
        if notEnough == true then
            tintR, tintG, tintB = 0.5, 0.5, 1.0
            tinted = true
        end
    end
    if not tinted and db.cooldownHudRangeTint ~= false and hasAttackableTarget then
        local outOfRange = false
        ---@type table?
        local cSpell = rawget(_G, "C_Spell")
        if type(cSpell) == "table" and type(cSpell.IsSpellInRange) == "function" then
            local ok, inRange = pcall(cSpell.IsSpellInRange, entry.spellID, "target")
            if ok and not (ns.IsSecretValue and ns.IsSecretValue(inRange)) and inRange == false then
                outOfRange = true
            end
        else
            ---@type (fun(spell: number|string, unit: string):(number|boolean)?)?
            local rangeFn = rawget(_G, "IsSpellInRange")
            if type(rangeFn) == "function" then
                local spellName = ResolveSpellName(entry.spellID)
                if spellName then
                    local ok, inRange = pcall(rangeFn, spellName, "target")
                    if ok and not (ns.IsSecretValue and ns.IsSecretValue(inRange))
                        and (inRange == 0 or inRange == false) then
                        outOfRange = true
                    end
                end
            end
        end
        if outOfRange then
            tintR, tintG, tintB = 1.0, 0.25, 0.25
        end
    end
    if btn._lastTintR ~= tintR or btn._lastTintG ~= tintG or btn._lastTintB ~= tintB then
        btn._lastTintR = tintR
        btn._lastTintG = tintG
        btn._lastTintB = tintB
        if btn.icon.SetVertexColor then
            btn.icon:SetVertexColor(tintR, tintG, tintB, 1)
        end
    end
end

---@param force boolean?
---@param fromTicker boolean?
---@param tickerDirty boolean?
function ns.UpdateCooldownHUD(force, fromTicker, tickerDirty)
    local isDirty = (force == true) or (fromTicker ~= true) or (tickerDirty == true) or cooldownRefreshDirty
    cooldownRefreshDirty = false
    local db = GetDB()
    local f = EnsureHUDContainer()

    -- Move mode shows the group handles before the visibility early-outs
    -- below: the HUD may be hidden (showCooldownHud off, no buttons visible)
    -- yet unlocked for dragging, and a handle is the only way to grab it.
    if ns.isMoveModeActive then
        ns.SetCooldownHUDMoveOverlay(true)
    end

    -- Self-healing layout poll: the dashboard setters push refreshes, but a DB
    -- write that bypasses them (profile switch, external edit, a new option
    -- added without wiring) would otherwise leave the HUD stale until an
    -- event forces a full update. Compare the layout-affecting keys cheaply
    -- and force one full refresh when any of them moved.
    local pollCache = layoutPollCache
    local pollNow = (ns.GetAlignedTime and ns.GetAlignedTime()) or 0
    if force == true or pollCache == nil or pollNow >= nextLayoutPollAt then
        nextLayoutPollAt = pollNow + LAYOUT_POLL_INTERVAL
        local layoutPollKeys = LAYOUT_POLL_KEYS
        if pollCache == nil then
            pollCache = {}
            layoutPollCache = pollCache
        end
        local drifted = false
        for i = 1, #layoutPollKeys do
            local key = layoutPollKeys[i]
            local val = LayoutPollValue(db, key)
            local cached = pollCache[key]
            if type(val) == "table" then
                ---@cast val table<SSTLuaValue, SSTLuaValue>
                if type(cached) ~= "table" or not ShallowTablesEqual(val, cached --[[@as table<SSTLuaValue, SSTLuaValue>]]) then
                    drifted = true
                    pollCache[key] = CopyShallowTable(val, type(cached) == "table" and (cached --[[@as table<SSTLuaValue, SSTLuaValue>]]) or nil)
                end
            else
                local token = (val == nil) and LAYOUT_POLL_NIL or val
                if cached == nil then
                    cached = LAYOUT_POLL_MISS
                end
                if cached ~= token then
                    drifted = true
                    pollCache[key] = token
                end
            end
        end
        if drifted then
            force = true
            lastLayoutSig = nil
            lastAnchorSig = nil
        end
    end

    if db.showCooldownHud == false or (ns.IsMinimalMode and ns.IsMinimalMode()) then
        for i = 1, #buttonPool do
            ClearButtonVisuals(buttonPool[i])
            buttonPool[i]:Hide()
        end
        for i = #visibleButtons, 1, -1 do
            visibleButtons[i] = nil
        end
        if ns.isMoveModeActive then
            -- The container stays up as the parent of the unlocked group's
            -- handle; the buttons above are already hidden. Apply the saved
            -- position for the selected Anchor Mode before dragging.
            ns.UpdateCooldownHUDAnchor(force)
            f:Show()
        else
            f:Hide()
        end
        ShowEmptyUtilityHandleInMoveMode()
        SetHUDTickerEnabled(false)
        return
    end

    local previewActive = (ns.barTestActive == true)
    local inCombat = (ns.playerInCombat == true) or (type(InCombatLockdown) == "function" and InCombatLockdown() == true)
    local moveActive = (ns.isMoveModeActive == true)

    ns.UpdateCooldownHUDAnchor(force)

    local entries = previewActive and BuildPreviewEntries(db) or knownEntries
    local now = GetCurrentTime()
    local visMode = db.cooldownHudVisibility or "always"
    local needTargetCheck = (not previewActive) and (
        (visMode == "combat_target" and not inCombat)
        or (db.cooldownHudRangeTint ~= false)
    )
    local hasAttackableTarget = false
    if needTargetCheck then
        ---@type (fun(unit?: UnitToken):boolean)?
        local existsFn = rawget(_G, "UnitExists")
        ---@type (fun(unit: UnitToken, target: UnitToken):boolean)?
        local canAttackFn = rawget(_G, "UnitCanAttack")
        if type(existsFn) == "function" and type(canAttackFn) == "function" then
            local okEx, exists = pcall(existsFn, "target")
            local okCa, canAttack = false, false
            if okEx and exists == true then
                okCa, canAttack = pcall(canAttackFn, "player", "target")
            end
            hasAttackableTarget = okEx and exists == true and okCa and canAttack == true
        end
    end
    local tintDue = isDirty or (now >= nextTintPollAt)
    if tintDue then
        nextTintPollAt = now + TINT_POLL_INTERVAL
    end

    -- Query GCD once per update tick (non-secret mode only)
    local gcdStart, gcdDur = 0, 0
    if not previewActive and not ShouldUseSecretCooldowns() then
        gcdStart, gcdDur = QueryStandardCooldown((ns.GetGcdProbeSpellID and ns.GetGcdProbeSpellID()) or 61304)
    end

    for i = #visibleButtons, 1, -1 do
        visibleButtons[i] = nil
    end

    local anyCooldownActive = false
    for idx, entry in ipairs(entries) do
        local btn = EnsureButtonSlot(idx)
        btn._entryKey = entry.key
        btn._entryCategory = entry.category or "utility"
        btn._spellID = entry.spellID
        if btn.icon and btn._lastTex ~= entry.texture then
            btn._lastTex = entry.texture
            btn.icon:SetTexture(entry.texture or DEFAULT_FALLBACK_ICON)
        end

        local shouldShow, onCd
        if previewActive then
            if entry.key == "summon_hawk_2" then
                shouldShow, onCd = false, false
            else
                shouldShow, onCd = UpdateButtonPreview(btn, idx, db, now)
            end
        elseif entry.kind == "item" then
            shouldShow, onCd = UpdateItemButton(btn, entry, db, now)
        elseif entry.key == "summon_hawk_2" then
            shouldShow, onCd = UpdateHawkButton(btn, db, now, 2)
        elseif entry.key == "summon_hawk" and ns.GetHunterHawkSlot and ns.GetHunterHawkSlot(1) then
            shouldShow, onCd = UpdateHawkButton(btn, db, now, 1)
        elseif IsSpellSecret(entry.spellID) then
            shouldShow, onCd = UpdateButtonSecret(btn, (entry.spellID --[[@as integer]]), db, now, isDirty)
        else
            shouldShow, onCd = UpdateButtonStandard(btn, (entry.spellID --[[@as integer]]), db, now, gcdStart, gcdDur)
        end

        if onCd then
            anyCooldownActive = true
        end

        if shouldShow then
            if entry.kind ~= "item" and entry.key ~= "summon_hawk" and entry.key ~= "summon_hawk_2" then
                if tintDue or btn._lastTintR == nil then
                    ApplyButtonResourceTints(btn, entry, db, hasAttackableTarget)
                end
            end
            visibleButtons[#visibleButtons + 1] = btn
            btn:Show()
        else
            ClearButtonVisuals(btn)
            btn:Hide()
        end
    end

    for i = #entries + 1, #buttonPool do
        ClearButtonVisuals(buttonPool[i])
        buttonPool[i]:Hide()
    end

    -- Visibility cycle: always / combat / combat-or-target. Legacy
    -- cooldownHudHideOoc=true still maps to combat-only when the cycle
    -- key is at its default (v73 seeds the cycle from it as well).
    local visHide = false
    if visMode == "combat" or (visMode == "always" and db.cooldownHudHideOoc == true) then
        visHide = not inCombat
    elseif visMode == "combat_target" and not inCombat then
        visHide = not hasAttackableTarget
    end
    local hideOoc = visHide and not previewActive and not moveActive and not anyCooldownActive
    if #visibleButtons == 0 or hideOoc then
        if moveActive then
            -- Keep the container up as the parent of the unlocked group's
            -- handle so the group can still be grabbed while nothing shows.
            f:Show()
        else
            f:Hide()
        end
        ShowEmptyUtilityHandleInMoveMode()
        SetHUDTickerEnabled(previewActive or (inCombat and ShouldUseSecretCooldowns() and ns.isForever ~= true))
        return
    end

    local hudIconSize = (db.cooldownHudIconSize ~= nil) and db.cooldownHudIconSize or 25
    local hudIconSpacing = (db.cooldownHudIconSpacing ~= nil) and db.cooldownHudIconSpacing or 0
    LayoutVisibleButtons(
        visibleButtons,
        hudIconSize,
        hudIconSpacing,
        db.cooldownHudMaxPerRow or 6,
        force,
        db.cooldownHudSplitUtility == true
    )

    local oocAlpha = tonumber(db.cooldownHudOocAlpha)
    if oocAlpha == nil then oocAlpha = 0.75 end
    local targetAlpha = (inCombat or previewActive or moveActive or anyCooldownActive) and 1.0 or oocAlpha
    local clampedAlpha = math_max(0.15, math_min(1.0, targetAlpha))
    f:SetAlpha(clampedAlpha)
    f:Show()
    if utilityHudFrame and utilityHudFrame.IsShown and utilityHudFrame:IsShown() then
        utilityHudFrame:SetAlpha(clampedAlpha)
    end

    if ns.isMoveModeActive then
        ns.SetCooldownHUDMoveOverlay(true)
    end

    local keepTicking = previewActive
        or (anyCooldownActive and (not ShouldUseSecretCooldowns() or inCombat or now < cooldownEventWindowUntil))
        or (inCombat and ShouldUseSecretCooldowns() and ns.isForever ~= true)
    SetHUDTickerEnabled(keepTicking == true)
end

---@param event string?
function ns.OnCooldownHUDEvent(event)
    local now = GetCurrentTime()
    if event == "SPELLS_CHANGED" or event == "LEARNED_SPELL_IN_TAB" or event == "PLAYER_TALENT_UPDATE"
        or event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_LEVEL_UP" or event == "RUNE_UPDATED"
        or event == "BAG_UPDATE_DELAYED" or event == "PLAYER_EQUIPMENT_CHANGED"
        or event == "PLAYER_ENTERING_WORLD" then
        ns.RebuildKnownCooldowns()
        if event == "PLAYER_ENTERING_WORLD" then
            cooldownEventWindowUntil = now + 5
        end
        ns.UpdateCooldownHUD(true)
    elseif event == "SPELL_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_CHARGES"
        or event == "ACTIONBAR_UPDATE_COOLDOWN"
        or event == "UNIT_SPELLCAST_SUCCEEDED" or event == "PLAYER_REGEN_DISABLED"
        or event == "PLAYER_REGEN_ENABLED" or event == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW"
        or event == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then
        cooldownEventWindowUntil = now + 10
        if activeTickerAttached then
            -- Coalesce event bursts into the ticker 0.05s accumulator.
            cooldownRefreshDirty = true
        else
            ns.UpdateCooldownHUD(false)
        end
    end
end

function ns.RefreshCooldownHUD()
    cachedGlowCurve = nil
    cachedGlowCurveSeconds = nil
    lastLayoutSig = nil
    lastAnchorSig = nil
    -- Re-seed the self-healing poll so this deliberate refresh is not
    -- immediately repeated as a "drift" on the next tick.
    layoutPollCache = nil
    nextLayoutPollAt = 0
    nextTintPollAt = 0
    cooldownRefreshDirty = true
    ns.RebuildKnownCooldowns()
    ns.UpdateCooldownHUD(true)
end

function ns.InitCooldownHUD()
    EnsureHUDContainer()
    ns.RebuildKnownCooldowns()
    ns.UpdateCooldownHUD(true)
end

---@return table
function ns.GetCooldownHUDState()
    return {
        initialized = hudFrame ~= nil,
        knownCount = #knownEntries,
        visibleCount = #visibleButtons,
        tickerActive = activeTickerAttached,
        secretMode = ShouldUseSecretCooldowns(),
        lastAnchorSig = lastAnchorSig,
        lastLayoutSig = lastLayoutSig,
        frame = hudFrame,
        utilityFrame = utilityHudFrame,
        utilityOverlay = utilitySplitOverlay,
        buttons = visibleButtons,
        knownEntries = knownEntries,
    }
end

ns._CooldownHUDTest = {
    ResolveAnchorTarget = ResolveAnchorTarget,
    ---@param classToken string?
    ---@param includeAllFlavors boolean?
    ---@return SSTCooldownCatalogEntry[]
    BuildClassCatalog = function(classToken, includeAllFlavors)
        if includeAllFlavors == nil then
            return BuildClassCatalog(classToken, true)
        end
        return BuildClassCatalog(classToken, includeAllFlavors)
    end,
    ConfigureCooldownSwipe = ConfigureCooldownSwipe,
    FormatCooldownText = FormatCooldownText,
    GetCooldownGlowCurve = GetCooldownGlowCurve,
    LayoutVisibleButtons = LayoutVisibleButtons,
    COOLDOWN_EXPIRING_GLOW_SECONDS = COOLDOWN_EXPIRING_GLOW_SECONDS,
}
