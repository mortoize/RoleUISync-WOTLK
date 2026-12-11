"""Full RUIS and native MRC TOCs with exact source/ZIP selectors."""
import os,zipfile,json,tempfile
from io import BytesIO
from functools import lru_cache
from release_integration import fetch_input
from pathlib import Path
from lupa.lua51 import LuaRuntime,LuaError
HERE=Path(__file__).resolve().parent;REPO=HERE.parent


@lru_cache(maxsize=3)
def peer_payload(archive):
    if archive:data=Path(archive).read_bytes()
    else:
        item=json.loads((HERE/'preference-chain-peer.json').read_text('utf-8'))
        cache=Path(os.environ.get('WOTLK_INTEGRATION_CACHE',str(Path(tempfile.gettempdir())/'wotlk-release-integration')))
        data=fetch_input(item,cache)
    with zipfile.ZipFile(BytesIO(data))as z:
        assert z.testzip()is None
        return {name:z.read(name).decode('utf-8-sig')for name in z.namelist()if name.endswith(('.lua','.toc'))}


class VM:
    def __init__(self,peer_files=None):
        self.peer_files=peer_files
        self.v=LuaRuntime(unpack_returned_tuples=True)
        self.v.execute((HERE/'IntegrationFixtures/integration_mrc335.lua').read_text('utf-8-sig'))
        self.v.globals().ReadPeerSource=lambda n:self.peer(n)
        self.run("""
          date=os.date;function GetRealmName()return 'Realm'end;function GetActiveTalentGroup()return 1 end
          ElvUI[1].NewModule=function()return {}end
          function LoadAddOn(addon)
            if mockLoadedAddons[addon]then return true end
            local body=ReadPeerSource(addon..'/Encounters.lua');if not body then return nil,'MISSING'end
            assert(loadstring(body))();mockLoadedAddons[addon]=true;return true
          end
        """)
        for name in self.peer('Mortoizes_RaidCooldowns/Mortoizes_RaidCooldowns.toc').splitlines():
            if name.endswith('.lua'):self.v.execute(self.peer('Mortoizes_RaidCooldowns/'+name.replace('\\','/')))
        self.run("M=MortoizesRaidCooldowns;M.frame.scripts.OnEvent(M.frame,'ADDON_LOADED','Mortoizes_RaidCooldowns')")
        load=self.v.eval('function(s,n)return assert(loadstring(s,"@"..n))("RoleUISync",NS)end')
        self.run('NS={}')
        for name in self.source('RoleUISync.toc').splitlines():
            if name.endswith('.lua'):load(self.source(name),name)
        self.run("""
          R=RoleUISync;A=R.adapters;C=R.Core;U=R.U;P=R.preferences;m=MortoizesRaidCooldowns
          for id,a in pairs(A)do if id~='raidcooldowns'then a.capture=function()return nil end end end
          e=ElvUI[1];e.data={profile={movers={MRC_RaidOperationsMover='original',MRC_HealerManaMover='mana',ForeignMover='private'}}};e.db=e.data.profile
          m:HealerManaSettings();m:BossPanelSettings();m:BuffSettings();m:RaidToolsSettings();m:CompositionSettings();m:InitNotifications();m:InviteSettings()
          m.db.privateSentinel={keep=true};m.db.bossPlans={keep=true};m.db.raidManagement.premades={keep=true}
          Initial=A.raidcooldowns.capture();Incoming=U.copy(Initial)
          Incoming.settings.sound=not m.db.sound
          Incoming.layout.settings.healerMana.width=500
          Incoming.preferencesV1.settings.healerMana.columns=3
          Incoming.raidPreferencesV2.settings.healerMana.warnings=not m.db.healerMana.warnings
          Incoming.preferencesV3={settings={bossPanel={summaryButton=false}}}
          Incoming.preferencesV4={settings={buffWatch={hunterMana={enter=15,leave=40}}}}
          Incoming.interfaceLanguage='huHU';BeforeInput=U.copy(Incoming)
          L=Mortoizes_RaidCooldowns_DocumentationLocale;Events={}
          function InstallCounter()
            local validator=A.raidcooldowns.validate;local select=P.select;local copy=U.copy
            Counts={validate=0,select=0,copyTables=0}
            debug.sethook(function(kind)
              if kind~='call'then return end
              local f=debug.getinfo(2,'f').func
              if f==validator then Counts.validate=Counts.validate+1 end
              if f==select then Counts.select=Counts.select+1 end
              if f==copy then local _,value=debug.getlocal(2,1);if type(value)=='table'then Counts.copyTables=Counts.copyTables+1 end end
            end,'c')
          end
          function StopCounter()debug.sethook()end
        """)

    def source(self,name):
        override=os.environ.get('RUIS_CHAIN_TEST_SOURCE')
        if override and (Path(override)/name).is_file():return (Path(override)/name).read_text('utf-8-sig')
        archive=os.environ.get('RUIS_TEST_ARCHIVE')
        if archive:
            with zipfile.ZipFile(archive)as z:return z.read('RoleUISync/'+name).decode('utf-8-sig')
        return (REPO/'Source/Interface/AddOns/RoleUISync'/name).read_text('utf-8-sig')

    def peer(self,name):
        if self.peer_files is not None:return self.peer_files.get(name)
        return peer_payload(os.environ.get('MRC_PREFERENCE_PEER_ARCHIVE')).get(name)

    def run(self,body):
        try:return self.v.execute(body)
        except LuaError as e:
            if 'assertion failed!' in str(e):raise AssertionError(str(e))from e
            raise
