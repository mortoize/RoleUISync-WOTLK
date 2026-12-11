"""Full RUIS with existing pinned native cores and explicit UI/refresh boundaries."""
import tempfile,json,subprocess,zipfile
from io import BytesIO
from functools import lru_cache
from pathlib import Path
from unittest.mock import patch
import test_collection_preferences as collection
from preference_chain_fixture import VM as NativeVM
ELIGIBLE=('auctions','deathroll','playeralias','gearlenslanguage','grm','guilddkp','raidhelper','revisited')
UNCHANGED=('raidfails','inspectdata','visualplan')


@lru_cache(maxsize=3)
def pinned_core_payload(directory,commit):
    repo=collection.REPO.parent/directory
    data=subprocess.check_output(['git','--no-optional-locks','-C',str(repo),'archive','--format=zip',commit,'Source'])
    with zipfile.ZipFile(BytesIO(data))as z:
        return {name:z.read(name)for name in z.namelist()if name.endswith('.lua')}


class VM(NativeVM):
    def __init__(self,kind='auctions',pinned=False):
        reader=object.__new__(NativeVM)
        with tempfile.TemporaryDirectory()as tmp:
            path=Path(tmp)
            toc=reader.source('RoleUISync.toc');(path/'RoleUISync.toc').write_text(toc,'utf-8')
            for name in toc.splitlines():
                if name.endswith('.lua'):(path/name).write_text(reader.source(name),'utf-8')
            native_repo=collection.REPO
            if pinned:
                config=json.loads((Path(__file__).parent.parent/'release-manifest.json').read_text('utf-8'))
                required={'Mortoizes_RaidFails':['Engine.lua','Review.lua'],'Mortoizes_RaidCooldowns':['Core.lua','BossNavigation.lua','BuffWatch.lua'],'Mortoizes_Auctions':['Core.lua','RecipeDetails.lua','Storage.lua']}
                for item in config['ci_dependencies']:
                    directory=item['directory'];files=pinned_core_payload(directory,item['commit'])
                    for name in required[directory]:
                        target=path/directory/'Source'/directory/name;target.parent.mkdir(parents=True,exist_ok=True)
                        target.write_bytes(files['Source/'+directory+'/'+name])
                native_repo=path/'RoleUISync'
            native_runtime=collection.LuaRuntime
            def fixed_runtime(**kwargs):
                vm=native_runtime(**kwargs)
                vm.execute("local date=os.date;os.time=function()return 1700000000 end;os.date=function(pattern,at)return date(pattern,at or 1700000000)end")
                return vm
            with patch.object(collection,'ADDON',path),patch.object(collection,'REPO',native_repo),patch.object(collection,'LuaRuntime',fixed_runtime):self.v=collection.runtime()
        self.v.globals().K=kind
        self.run("""
          P=R.preferences;Events={};LocaleValues={};Materialize=false
          e.db={movers={Unrelated='keep'},gearLens={ui={attached=false,launcherEnabled=true},details={enabled=true,showScores=false,showBadges=true,showLegend=true,private=true},
              advice={profile='PRIVATE'},characterScore=true,gsCompatibility=true,talentEditor=true},
            carboniteRevisited={elvSkin=true,elvFonts=false,listPageSize=50,gathering={references=true,builtin=true,mode='professions'},
              dockLayout='grid',dockColumns=3,dockIconSize=36,dockGap=4,dockTrayGap=8,dockMainSize=52,dockExpanded=false,dockOrder={'First','Second'},
              favoritesLanguage='hu',favorites={private=true},spellbook={language='hu',compact=false,width=450,height=500,rememberSearch=true,scope='all',sort='native'}}}
          ElvUIPlayerAliasDB.main=false;ElvUIPlayerAliasDB.grm=false;ElvUIPlayerAliasDB.score=true
          DeathRollMateDB.settlementX=120;DeathRollMateDB.settlementY=-85
          sourceChar.settings.bidBarWidth=625;sourceChar.settings.uiLanguage='EN';sourceChar.settings.minimapEnabled=false;sourceChar.settings.minimapAngle=75;sourceChar.settings.showBidWatches=false
          GRM335.Personal={};GRM335PersonalDB={settings={opacity=.65,windowSize={w=1400,h=800},warnings={enabled=true,thresholds={Calendar={24,1}}},shareProfile=false,mailBody=true},characters={private=true}}
          Nx={Win={Win2={}},GeD=function()return {}end,OpV={SkinName='String'}}
          MCRLegacyData={NXGOpts={SkinName='Original',PrivateValue=123},NXHUDOpts={width=200}}
          MCRMapOpts={NXMaps={world={NXIconScale=1,private=true}}}
          MortoizeCarboniteRevisited={Spellbook={},Punks={}}
          MortoizesRaidHelper={db={},profile={language='enUS',view='list',rowHeight=26,scale=1,ownFilter=false,minimap=true,angle=70,bindings={left='none'}},windows={},nativeQueue={}}
          a.db.settings.launcherEnabled=false;a.db.settings.companionAuto=true
          a.db.characters[a:Character()]={disenchant={showBagLauncher=true,private=true}}
          local addons={auctions='Mortoizes_Auctions',revisited='ElvUI_CarboniteRevisited',raidfails='Mortoizes_RaidFails',deathroll='DeathRollMate',inspectdata='ElvUI_InspectData',playeralias='ElvUI_PlayerAlias',gearlenslanguage='ElvUI_GearLens',grm='ElvUI_GRM',guilddkp='ElvUI_GuildDKP',raidhelper='Mortoizes_RaidHelper'}
          Locales={}
          for id,addon in pairs(addons)do
            LocaleValues[id]='auto';local locale={}
            function locale:Selection()Events[#Events+1]={id,'read',LocaleValues[id]};return LocaleValues[id]end
            function locale:SetSelection(value)Events[#Events+1]={id,'write',value};LocaleValues[id]=value end
            locale.canChange=function()Events[#Events+1]={id,'guard'};return not LocaleBlocked end
            _G[addon..'_DocumentationLocale']=locale;Locales[id]=locale
          end
          local function event(name)Events[#Events+1]={K,name}end
          for _,name in ipairs({'InstallGSCompatibility','SyncLauncherPosition','WakeWorkspace'})do e.GearLens[name]=function()event(name)end end
          function e.GearLens:UpdateCharacterScores()event('UpdateCharacterScores');if Materialize then e.db.gearLens.characterScore=true;e.db.gearLens.talentEditor=true end end
          function e.GearLens:Settings()event('Settings');return e.db.gearLens end
          function e.GearLens:SetAuditAttached(value)Events[#Events+1]={K,'SetAuditAttached',value}end
          function MortoizeCarboniteRevisited.Spellbook:ProfileChanged()event('ProfileChanged');if Materialize then e.db.carboniteRevisited.spellbook.compact=true end end
          function MortoizeCarboniteRevisited:ApplyAppearance()event('ApplyAppearance')end
          function MortoizeCarboniteRevisited:RefreshConfig()event('RefreshConfig')end
          a.ActiveCraftQueue=function()return Craft end
          Initial=A[K].capture();assert(Initial,K);Incoming=U.copy(Initial)
          if K=='auctions'then Incoming.settings.tooltip=true;Incoming.workshop.bidDiscount=9;Incoming.layout.settings.launcherEnabled=true
          elseif K=='deathroll'then Incoming.settings.gameMode='CLASSIC';Incoming.preferencesV1.settings.settlementX=300
          elseif K=='playeralias'then Incoming.settings.chat=true;Incoming.preferencesV1.settings.main=true
          elseif K=='gearlenslanguage'then Incoming.account.ElvUI_GearLensLanguage='enUS';Incoming.layout.settings.ui.attached=true;Incoming.preferencesV1.settings.details.showScores=true;Incoming.preferencesV3.profile.gearLens.talentEditor=false
          elseif K=='grm'then Incoming.settings.minimap=true;Incoming.preferencesV1.personal.opacity=.8
          elseif K=='guilddkp'then Incoming.settings.bidBarLocked=false;Incoming.positions.rl.x=90;Incoming.preferencesV1.settings.bidBarWidth=700
          elseif K=='raidhelper'then Incoming.settings.scale=1.2;Incoming.settings.bindings.left='calendar';Incoming.layout.movers.MRH_CalendarMover='new calendar mover'
          elseif K=='revisited'then Incoming.settings.elvFonts=true;Incoming.layout.settings.listPageSize=100;Incoming.preferencesV1.settings.dockColumns=4;Incoming.preferencesV3.profile.carboniteRevisited.spellbook.width=550
          elseif K=='raidfails'then Incoming.settings.maxPulls=7
          elseif K=='inspectdata'then Incoming.account.ElvUI_InspectDataSettings.target=true
          elseif K=='visualplan'then Incoming.standalone.PopupLeft=20 end
          if Locales[K]then Incoming.interfaceLanguage='huHU'end
          BeforeInput=U.copy(Incoming)
          function InstallCounter()
            local validator=A[K].validate;local select=P.select;local copy=U.copy;local protected=pcall;Counts={validate=0,select=0,copyTables=0,pcalls=0}
            debug.sethook(function(kind)
              if kind~='call'then return end;local f=debug.getinfo(2,'f').func
              if f==validator then Counts.validate=Counts.validate+1 end
              if f==protected then Counts.pcalls=Counts.pcalls+1 end
              if f==select then Counts.select=Counts.select+1 end
              if f==copy then local _,value=debug.getlocal(2,1);if type(value)=='table'then Counts.copyTables=Counts.copyTables+1 end end
            end,'c')
          end
          function StopCounter()debug.sethook()end
          function State(result)
            return U.copy({profile=e.db,auctions=a.db,deathroll=DeathRollMateDB,alias=ElvUIPlayerAliasDB,aliasAccount=ElvUI_PlayerAliasLanguage,
              lensLanguage=ElvUI_GearLensLanguage,grm=GRM335DB,grmChar=GRM335CharDB,grmPersonal=GRM335PersonalDB,dkp=ElvUI_MortoizeGuildDKPDB,
              helper=MortoizesRaidHelper,carbonite=MCRLegacyData,maps=MCRMapOpts,raidfails=f.db,raidfailsChar=f.char,inspect=ElvUI_InspectDataSettings,
              visual=VMTR_WotLK_Visual_Plan,visualLegacy=VMRT,locales=LocaleValues,events=Events,input=Incoming,result=result})
          end
        """)
