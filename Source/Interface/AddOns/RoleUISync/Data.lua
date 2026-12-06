local _, NS = ...
NS.splitElvGlobals = true
NS.localNameplateCVars = {nameplateShowAll=true,nameplateShowEnemies=true,nameplateShowFriends=true}
NS.cvarNames = {
    [91] = "UberTooltips",
    [92] = "nameplateAllowOverlap",

	[1] = "alwaysShowActionBars",

	[2] = "autoLootDefault",

	[3] = "buffDurations",

	[4] = "cameraDistanceMax",

	[5] = "cameraDistanceMaxFactor",

	[6] = "cameraPitchMoveSpeed",

	[7] = "cameraPivot",

	[8] = "cameraSmoothStyle",

	[9] = "cameraYawMoveSpeed",

	[10] = "chatBubbles",

	[11] = "chatBubblesParty",

	[12] = "chatClassColorOverride",

	[13] = "chatMouseScroll",

	[14] = "chatStickyWhisper",

	[15] = "chatStyle",

	[16] = "CombatDamage",

	[17] = "CombatHealing",

	[18] = "CombatLogPeriodicSpells",

	[19] = "consolidateBuffs",

	[20] = "enableCombatText",

	[21] = "fctAuras",

	[22] = "fctCombatState",

	[23] = "fctComboPoints",

	[24] = "fctDamage",

	[25] = "fctDamageReduction",

	[26] = "fctDamageTaken",

	[27] = "fctDodgeParryMiss",

	[28] = "fctEnergyGains",

	[29] = "fctFloatMode",

	[30] = "fctFriendlyHealers",

	[31] = "fctGetMoney",

	[32] = "fctHealing",

	[33] = "fctHealingTaken",

	[34] = "fctHonorGains",

	[35] = "fctLowManaHealth",

	[36] = "fctPeriodicEnergyGains",

	[37] = "fctReactives",

	[38] = "fctRepChanges",

	[39] = "fctSpellMechanics",

	[40] = "fctSpellMechanicsOther",

	[41] = "floatingCombatTextCombatDamage",

	[42] = "floatingCombatTextCombatHealing",

	[43] = "floatingCombatTextCombatLogPeriodicSpells",

	[44] = "floatingCombatTextPetMeleeDamage",

	[45] = "minimapInsideZoom",

	[46] = "minimapZoom",

	[47] = "nameplateShowAll",

	[48] = "nameplateShowEnemies",

	[49] = "nameplateShowEnemyGuardians",

	[50] = "nameplateShowEnemyPets",

	[51] = "nameplateShowEnemyTotems",

	[52] = "nameplateShowFriendlyGuardians",

	[53] = "nameplateShowFriendlyPets",

	[54] = "nameplateShowFriendlyTotems",

	[55] = "nameplateShowFriends",

	[56] = "PetMeleeDamage",

	[57] = "previewTalents",

	[58] = "rotateMinimap",

	[59] = "scriptErrors",

	[60] = "ShowAllSpellRanks",

	[61] = "showArenaEnemyCastbar",

	[62] = "showArenaEnemyFrames",

	[63] = "showArenaEnemyPets",

	[64] = "ShowClassColorInNameplate",

	[65] = "showItemLevel",

	[66] = "showKeyring",

	[67] = "showNewbieTips",

	[68] = "showPartyPets",

	[69] = "showTargetCastbar",

	[70] = "showTargetOfTarget",

	[71] = "showTokenFrame",

	[72] = "showTokenFrameHonor",

	[73] = "showTutorials",

	[74] = "ShowVKeyCastbar",

	[75] = "showVKeyCastbarOnlyOnTarget",

	[76] = "uiScale",

	[77] = "UnitNameEnemyGuardianName",

	[78] = "UnitNameEnemyPetName",

	[79] = "UnitNameEnemyPlayerName",

	[80] = "UnitNameEnemyTotemName",

	[81] = "UnitNameFriendlyGuardianName",

	[82] = "UnitNameFriendlyPetName",

	[83] = "UnitNameFriendlyPlayerName",

	[84] = "UnitNameFriendlyTotemName",

	[85] = "UnitNameNonCombatCreatureName",

	[86] = "UnitNameNPC",

	[87] = "UnitNameOwn",

	[88] = "UnitNamePlayerGuild",

	[89] = "UnitNamePlayerPVPTitle",

	[90] = "useUiScale",

}
NS.uiAddons = {"ElvUI", "ElvUI_Enhanced", "MerfinUI", "MerfinPlus", "MRT", "DBM-Core", "DBM-StatusBarTimers", "Skada", "Omen", "Cell", "WeakAuras", "ShadowedUnitFrames", "Carbonite", "ElvUI_CarboniteRevisited", "Mortoizes_RaidCooldowns", "Mortoizes_RaidHelper", "Mortoizes_Auctions", "Mortoizes_RaidFails", "DeathRollMate", "ElvUI_GRM", "ElvUI_GuildDKP", "ElvUI_InspectData", "ElvUI_PlayerAlias", "ElvUI_GearLens", "MTR_WotLK_Visual_Plan"}
NS.frameNames = {"AltoholicFrame", "BiSGuideFrame", "NxHUD", "NxMap1", "NxMapDock", "NxQuestList", "NxQuestWatch", "NxPunkHUD", "DBMWarning", "DBMSpecialWarning", "GuildDKPHomeFrame", "GuildDKPFrame", "SkilletFrame"}
NS.modules = {
 {id="private",label="ElvUI modules",default="ROLE",addon="ElvUI"},
 {id="elv",label="ElvUI layout",default="ROLE",addon="ElvUI"},
 {id="elvglobal",label="ElvUI global appearance",default="COMMON",addon="ElvUI"},
 {id="suf",label="ShadowedUnitFrames",default="ROLE",addon="ShadowedUnitFrames"},
 {id="merfin",label="MerfinPlus",default="ROLE",addon="MerfinPlus"},
 {id="dbm",label="DBM",default="COMMON",addon="DBM-Core"},
 {id="cell",label="Cell",default="ROLE",addon="Cell"},
 {id="skada",label="Skada",default="ROLE",addon="Skada"},
 {id="omen",label="Omen3",default="ROLE",addon="Omen"},
 {id="mrt",label="MRT appearance",default="COMMON",addon="MRT"},
 {id="carbonite",label="Carbonite positions",default="COMMON",addon="ElvUI_CarboniteRevisited",alternatives={"Carbonite"}},
 {id="revisited",label="Carbonite Revisited settings",default="COMMON",addon="ElvUI_CarboniteRevisited"},
 {id="raidcooldowns",label="Raid Cooldowns settings",default="COMMON",addon="Mortoizes_RaidCooldowns"},
 {id="raidhelper",label="Raid Helper display",default="COMMON",addon="Mortoizes_RaidHelper"},
 {id="auctions",label="Auctions settings",default="COMMON",addon="Mortoizes_Auctions"},
 {id="raidfails",label="Raid Fails settings",default="COMMON",addon="Mortoizes_RaidFails"},
 {id="deathroll",label="DeathRollMate settings",default="COMMON",addon="DeathRollMate"},
 {id="grm",label="Guild Roster Manager settings",default="COMMON",addon="ElvUI_GRM"},
 {id="guilddkp",label="GuildDKP display",default="COMMON",addon="ElvUI_GuildDKP"},
 {id="inspectdata",label="InspectData settings",default="COMMON",addon="ElvUI_InspectData"},
 {id="playeralias",label="PlayerAlias settings",default="COMMON",addon="ElvUI_PlayerAlias"},
 {id="gearlenslanguage",label="GearLens display",default="COMMON",addon="ElvUI_GearLens"},
 {id="visualplan",label="Visual Plan popup",default="COMMON",addon="MTR_WotLK_Visual_Plan",alternatives={"MRT"}},
 {id="wa",label="WeakAuras positions",default="ROLE",addon="WeakAuras"},
 {id="chat",label="Chat windows",default="COMMON"},
 {id="frames",label="Addon windows",default="ROLE"},
 {id="cvars",label="CVars / combat text",default="COMMON"},
 {id="bindings",label="Action bar keys",default="ROLE"},
 {id="generalbindings",label="General keybindings",default="COMMON"},
 {id="addons",label="Enable / disable addons",default="OFF"},
}
