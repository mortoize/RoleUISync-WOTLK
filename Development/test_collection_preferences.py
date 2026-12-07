"""Exercise the current TOC, native stores and public RoleUISync save/restore paths."""
from pathlib import Path
import os
import unittest

from lupa.lua51 import LuaRuntime

REPO = Path(__file__).resolve().parents[1]
ADDON = Path(os.environ["RUIS_SOURCE"]) if os.environ.get("RUIS_SOURCE") else REPO / "Source/Interface/AddOns/RoleUISync"


def runtime():
    vm = LuaRuntime(unpack_returned_tuples=True)
    vm.execute("""
        date=os.date; time=os.time; SlashCmdList={}
        player="Source"; spec=1
        function UnitName() return player end
        function GetRealmName() return "Realm" end
        function UnitClass() return "Mage","MAGE" end
        function GetActiveTalentGroup() return spec end
        function CreateFrame() return {RegisterEvent=function() end, SetScript=function() end} end
        function InCombatLockdown() return inCombat end
        ElvUI={{NewModule=function() return {} end}}
    """)
    load = vm.eval('function(code, name, addon, ns) return assert(loadstring(code, "@"..name))(addon, ns) end')
    ns = vm.table()
    for name in (ADDON / "RoleUISync.toc").read_text(encoding="utf-8-sig").splitlines():
        if name.endswith(".lua"):
            load((ADDON / name).read_text(encoding="utf-8-sig"), name, "RoleUISync", ns)
    for addon, files in [
        ("Mortoizes_RaidFails", ["Engine.lua", "Review.lua"]),
        ("Mortoizes_RaidCooldowns", ["Core.lua", "BossNavigation.lua", "BuffWatch.lua"]),
        ("Mortoizes_Auctions", ["Core.lua", "RecipeDetails.lua", "Storage.lua"]),
    ]:
        for name in files:
            path = REPO.parent / addon / "Source" / addon / name
            load(path.read_text(encoding="utf-8-sig"), name, addon, vm.table())
    vm.execute("""
        R=RoleUISync; A=R.adapters; C=R.Core; U=R.U
        m=MortoizesRaidCooldowns; assert(m:Init({})); m:BossPanelSettings(); m:BuffSettings()
        m.db.commandPanel={hidden={}}; m.db.personalActions={}
        f=MortoizesRaidFails; assert(f:InitializeStore({}, {}, 0))
        a=MortoizesAuctions; a:InitStorage()
        f.db.rules.fire={enabled=false,severity="MAJOR",dkp=25}
        f.char.x=41
        e=ElvUI[1]; e.DeathRollMate={initialized=true,IsPlaying=function() return playing end}
        DeathRollMateDB={gameMode="FREE",point="CENTER",scale=1.1,ledger={secret=15}}
        e.InspectData={};e.PlayerAliasService={};e.GearLens={}
        ElvUI_InspectDataDB={private=true}; ElvUI_InspectDataSettings={target=false}
        ElvUIPlayerAliasDB={chat=false};ElvUIPlayerAliasOverridesDB={private=true}
        ElvUI_GearLensLanguage="en"; ElvUI_PlayerAliasLanguage="hu"
        GRM335={}; GRM335DB={schema=1,settings={minimap=false,guildWritesEnabled=true},guilds={private=true}}
        GRM335CharDB={window={x=50},rankAutomationEnabled=true}
        sourceChar={positions={rl={point="TOP",relative="BOTTOM",x=23,y=17}},settings={bidBarLocked=true,osProfile="FROST"}}
        followerChar={positions={},settings={osProfile="FIRE"}}
        ElvUI_MortoizeGuildDKPDB={characters={["Realm/Source"]=sourceChar,["Realm/Follower"]=followerChar}}
        VMTR_WotLK_Visual_Plan={VisNote={PopupTop=31,data={"private"}}}
        VMRT={VisNote={PopupWidth=80,data={"local"}}}
        m.db.bossPanel.point="BOTTOMRIGHT";m.db.bossPanel.x=87;m.db.callView="self"
        m.db.buffWatch.foodItem=123;m.db.bossPlans={secret=true}
        a.db.settings.workshopPosition={x=.14,y=-.22};a.db.settings.bidDiscount=8
        a.db.settings.vendorAutobuy=true;a.db.settings.showRecipeNotes=false
        a.db.markets.private=true
        assert(C.setMaster("DPS","Source - Realm",1))
    """)
    return vm


class CollectionPreferences(unittest.TestCase):
    def setUp(self):
        self.vm = runtime()

    def run_lua(self, code):
        self.vm.execute(code)

    def test_source_transfer_and_follower(self):
        self.run_lua("""
            assert(C.captureTemplate("DPS",nil,true))
            local clean=R.Transfer.preview(R.Transfer.export())
            local data=clean.templates.DPS.data
            for _,id in ipairs({"raidcooldowns","auctions","raidfails","deathroll","grm","guilddkp","inspectdata","playeralias","gearlenslanguage","visualplan"}) do
                assert(data[id] and clean.settings.modes[id]=="COMMON",id)
                assert(U.equal(data[id],U.character().states[1][id]),id.." own state")
            end
            assert(data.raidcooldowns.display.bossPanel.point=="BOTTOMRIGHT" and not data.raidcooldowns.display.bossPlans)
            assert(data.auctions.workshop.showRecipeNotes==false and data.auctions.workshop.vendorAutobuy==true)
            assert(data.raidfails.rules.fire.dkp==25 and data.raidfails.settings.history==nil)
            assert(not data.grm.settings.guildWritesEnabled and not data.grm.character.rankAutomationEnabled)
            assert(not data.deathroll.settings.ledger and not data.guilddkp.settings.osProfile)
            assert(not data.visualplan.standalone.data and not data.inspectdata.account.ElvUI_InspectDataDB)
            R.Transfer.import(clean)
            RoleUISyncDB=R.Storage.encode(U.database())
            player="Follower"; m.db.bossPanel.x=12;m.db.buffWatch.foodItem=456
            a.db.settings.showRecipeNotes=true;a.db.settings.vendorAutobuy=false
            f.char.x=5;f.db.rules.fire.dkp=10;f.db.history={{private=true}}
            local recovery=C.read()
            assert(C.transition("Login"))
            assert(#U.character().backups==0,"login must not create persistent backups")
            table.insert(U.character().backups,{data=recovery,spec=1,reason="Legacy manual recovery"})
            assert(m.db.bossPanel.x==87 and m.db.buffWatch.foodItem==456 and m.db.bossPlans.secret)
            assert(a.db.settings.showRecipeNotes==false and a.db.settings.vendorAutobuy==true and a.db.markets.private)
            assert(f.char.x==41 and f.db.rules.fire.dkp==25 and f.db.history[1].private)
            assert(followerChar.positions.rl.x==23 and followerChar.settings.osProfile=="FIRE")
            assert(C.restore(1))
            assert(m.db.bossPanel.x==12 and f.char.x==5 and not followerChar.positions.rl)
            assert(m.db.buffWatch.foodItem==456 and sourceChar.positions.rl.x==23 and not a.db.settings.vendorAutobuy)
        """)

    def test_old_templates_and_busy_guards(self):
        self.run_lua("""
            local raid=A.raidcooldowns.capture();raid.display=nil;raid.settings.sound=false
            local auction=A.auctions.capture();auction.workshop=nil;auction.settings.tooltip=false
            assert(A.raidcooldowns.apply(raid) and A.auctions.apply(auction))
            assert(m.db.bossPanel.x==87 and m.db.callView=="self" and a.db.settings.bidDiscount==8)
            m.bossDragging=true;a.ah=true
            assert(not A.raidcooldowns.apply(raid) and not A.auctions.apply(auction))
            raid.settings.sound=true;auction.settings.tooltip=true
            assert(not pcall(A.raidcooldowns.apply,raid) and not pcall(A.auctions.apply,auction))
            local snap=A.raidfails.capture();snap.character.x=900
            f.db.current={};assert(not pcall(A.raidfails.apply,snap));assert(f.char.x==41);f.db.current=nil
            local game=A.deathroll.capture();game.settings.scale=1
            playing=true;assert(not pcall(A.deathroll.apply,game));assert(DeathRollMateDB.scale==1.1)
            inCombat=true;assert(not pcall(A.raidfails.apply,snap));inCombat=false
            m.db.schema=2;f.db.schema=99;a.db.schema=2
            assert(not A.raidcooldowns.capture() and not A.raidfails.capture() and not A.auctions.capture())
        """)

    def test_later_failure_rolls_back_optional_nested_settings(self):
        self.run_lua("""
            local target=C.read()
            target.raidcooldowns.display.bossPanel.x=999
            target.auctions.workshop.workshopPosition.x=0
            target.raidfails.rules.fire.enabled=true
            target.raidfails.rules.other={dkp=0}
            target.guilddkp.positions.rl=nil
            target.inspectdata.account.ElvUI_InspectDataSettings.mouseover=false
            target.grm.character.window.x=800;target.visualplan.mrt.PopupWidth=100
            target.deathroll.settings.scale=.8;target.playeralias.settings.chat=true
            target.gearlenslanguage.account.ElvUI_GearLensLanguage="hu"
            f.db.rules.fire.extra="local";a.db.settings.workshopPosition.extra=true
            local root=f.db.rules;local pos=a.db.settings.workshopPosition
            local before=C.read()
            target.mrt={};A.mrt.apply=function() error("injected failure") end
            local ok,reason=C.transaction(target,"test")
            assert(not ok and reason:find("injected failure"))
            assert(U.equal(before,C.read()) and f.db.rules==root and a.db.settings.workshopPosition==pos)
            assert(root.fire.extra=="local" and root.other==nil and pos.extra)
        """)

    def test_validation_and_missing_optional_addons(self):
        self.run_lua("""
            local snap=A.raidfails.capture();snap.settings.history={"private"}
            snap.rules.fire.extra="ignored"
            assert(not A.raidfails.validate(snap).settings.history and not A.raidfails.validate(snap).rules.fire.extra)
            snap.rules.fire.dkp=101;assert(not pcall(A.raidfails.validate,snap))
            local raid=A.raidcooldowns.capture();raid.display.bossPanel.point="UNKNOWN"
            assert(not pcall(A.raidcooldowns.validate,raid))
            local auction=A.auctions.capture();auction.workshop.workshopPosition.x=0/0
            assert(not pcall(A.auctions.validate,auction))
            local saved=A.inspectdata.capture()
            ElvUI_InspectDataSettings=nil
            local empty=A.inspectdata.capture()
            assert(A.inspectdata.apply(saved));assert(A.inspectdata.apply(empty))
            assert(not ElvUI_InspectDataSettings and ElvUI_InspectDataDB.private)
            ElvUI_InspectDataSettings={unknown=true}
            assert(not A.inspectdata.apply(empty) and ElvUI_InspectDataSettings.unknown)
            f.db.afterEncounter=nil;f.db.externalSources=nil
            assert(A.raidfails.capture().rules.fire and not A.raidfails.capture().afterEncounter)
            ElvUI=nil; GRM335=nil; MortoizesRaidFails=nil; ElvUI_MortoizeGuildDKPDB=nil
            VMTR_WotLK_Visual_Plan=nil;VMRT=nil
            for _,id in ipairs({"raidfails","deathroll","grm","guilddkp","inspectdata","playeralias","gearlenslanguage","visualplan"}) do
                assert(not A[id].capture() and not A[id].apply({}),id)
            end
        """)

    def test_carbonite_display_projection(self):
        self.run_lua("""
            Nx={Win={},GeD=function() return {} end}
            MortoizeCarboniteRevisited={};MCRLegacyData={};MCRMapOpts={}
            local settings={helpLanguage="en",gathering={mode="custom",fishingMode="schools",showW=true,
                builtin=false,allCreatures=true,showS=false,private="keep"}}
            e.db={carboniteRevisited=settings}
            local snap=A.revisited.capture()
            assert(A.revisited.validate(snap).display.gathering.showW and not snap.display.gathering.private)
            settings.gathering.mode="professions";settings.gathering.showW=false;settings.helpLanguage="hu"
            local legacy=U.copy(snap);legacy.display=nil
            A.revisited.apply(legacy)
            assert(settings.gathering.mode=="professions" and settings.helpLanguage=="hu")
            assert(A.revisited.apply(snap) and not A.revisited.apply(snap))
            assert(settings.gathering.mode=="custom" and settings.gathering.showW and settings.gathering.private=="keep")
            snap.display.gathering.fishingMode="bad";assert(not pcall(A.revisited.validate,snap))
        """)

    def test_modes(self):
        self.run_lua("""
            assert(C.captureTemplate("DPS",nil,true))
            spec=2;assert(C.setMaster("HEALER","Source - Realm",2))
            f.char.x=128;assert(C.captureTemplate("HEALER",nil,true))
            player="Follower";spec=1;C.setRole(U.key(),1,"HEALER")
            local modes=U.database().settings.modes
            modes.raidfails="ROLE";f.char.x=3;assert(C.transition("Login") and f.char.x==128)
            modes.raidfails="COMMON";assert(C.transition("Manual apply") and f.char.x==41)
            modes.raidfails="OFF";f.char.x=3;assert(C.transition("Manual apply") and f.char.x==3)
            assert(C.saveCurrent());f.char.x=2;C.setRole(U.key(),1,"LOCAL")
            assert(C.transition("Manual apply") and f.char.x==3)
        """)


if __name__ == "__main__":
    unittest.main()

