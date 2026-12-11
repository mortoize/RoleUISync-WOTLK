"""All remaining preference chains: eligible preparation and explicit no-benefit routes."""
import unittest
from multi_preference_fixture import VM,ELIGIBLE,UNCHANGED
BASELINE={'auctions':5,'deathroll':5,'playeralias':5,'gearlenslanguage':7,'grm':5,'guilddkp':6,'raidhelper':5,'revisited':4}

def expected(kind):return 2 if kind=='revisited'else 4


class MultiPreferenceWorkTests(unittest.TestCase):
    def test_all_eligible_full_chains_prepare_target_once_and_preserve_owned_result(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(expected(kind))+');assert(P.equal(A[K].capture(),A[K].validate(Incoming))and U.equal(Incoming,BeforeInput));assert(not R.preferencePreparation)')

    def test_reviewed_pinned_native_core_versions_preserve_all_eligible_contracts(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind,pinned=True);v.run('InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(expected(kind))+');assert(P.equal(A[K].capture(),A[K].validate(Incoming))and U.equal(Incoming,BeforeInput))')

    def test_single_inner_validation_and_visual_base_avoid_unnecessary_preparation(self):
        for kind,count in [('raidfails',4),('inspectdata',4),('visualplan',2)]:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(count)+' and Counts.pcalls==0 and U.equal(Incoming,BeforeInput))')

    def test_raidfails_legacy_retention_wrapper_stays_uncached(self):
        v=VM('raidfails');v.run("""
          local max=m and f.db.maxRaids
          InstallCounter();A.raidfails.apply({settings={maxPulls=7}});StopCounter()
          assert(f.db.maxPulls==7 and f.db.maxRaids==max and Counts.validate==4 and Counts.pcalls==0)
        """)

    def test_noop_preserves_all_native_stores_and_profile_references(self):
        for kind in ELIGIBLE+UNCHANGED:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  local profile=e.db;local char=sourceChar;local account=a.db
                  local before=State(false);before.events=nil;before.input=nil
                  assert(not A[K].apply(Initial));local after=State(false);after.events=nil;after.input=nil
                  assert(U.equal(before,after)and e.db==profile and sourceChar==char and a.db==account)
                """)

    def test_absent_optional_generations_remain_no_op_and_empty_v1_removes_only_owned_fields(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("local legacy=U.copy(Initial);legacy.layout=nil;legacy.preferencesV1=nil;legacy.preferencesV3=nil;assert(not A[K].apply(legacy))")
                if kind not in ('auctions','raidhelper'):
                    v.run("local empty=U.copy(Initial);empty.preferencesV1={};A[K].apply(empty);assert(P.equal(A[K].capture().preferencesV1,{}));assert(DeathRollMateDB.ledger.secret==15 and sourceChar.settings.osProfile=='FROST' and e.db.gearLens.advice.profile=='PRIVATE'and GRM335PersonalDB.settings.shareProfile==false)")

    def test_empty_layout_retains_existing_overlay_semantics(self):
        for kind in ('auctions','guilddkp','gearlenslanguage','revisited','raidhelper'):
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("local empty=U.copy(Initial);empty.layout={};local before=U.copy(e.db);assert(not A[K].apply(empty));assert(U.equal(before,e.db))")

    def test_public_validation_owns_function_validated_leaf_arrays(self):
        for kind in ('revisited','grm'):
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  local first=A[K].validate(Incoming);local second=A[K].validate(Incoming)
                  if K=='revisited'then
                    first.preferencesV1.settings.dockOrder[1]='Changed'
                    assert(Incoming.preferencesV1.settings.dockOrder[1]=='First'and second.preferencesV1.settings.dockOrder[1]=='First')
                  else
                    first.preferencesV1.personal.warnings.thresholds.Calendar[1]=100
                    assert(Incoming.preferencesV1.personal.warnings.thresholds.Calendar[1]==24 and second.preferencesV1.personal.warnings.thresholds.Calendar[1]==24)
                  end
                """)

    def test_same_input_revalidated_at_boundaries_without_partial_native_writes(self):
        cases={'auctions':('workshop.bidDiscount',[(-1,False),(0,True),(50,True),(99,True),(100,False)]),
          'deathroll':('settings.startRoll',[(1,False),(2,True),(500,True),(1000000,True),(1000001,False)]),
          'playeralias':('preferencesV1.settings.main',[(True,True),(False,True),('true',False)]),
          'gearlenslanguage':('preferencesV3.profile.gearLens.talentEditor',[(True,True),(False,True),(1,False)]),
          'grm':('preferencesV1.personal.opacity',[(.39,False),(.4,True),(.7,True),(1,True),(1.01,False)]),
          'guilddkp':('preferencesV1.settings.bidBarWidth',[(299,False),(300,True),(550,True),(700.5,True),(800,True),(801,False)]),
          'raidhelper':('settings.scale',[(.74,False),(.75,True),(1,True),(1.25,True),(1.26,False)]),
          'revisited':('preferencesV1.settings.dockColumns',[(0,False),(1,True),(3,True),(6,True),(7,False),(1.5,False)])}
        for kind,(path,values)in cases.items():
            v=VM(kind)
            for value,valid in values:
                with self.subTest(adapter=kind,value=value):
                    literal='true'if value is True else'false'if value is False else repr(value)
                    v.run('Incoming.'+path+'='+literal+';local before=State(false);before.input=nil;local ok=pcall(A[K].apply,Incoming);assert(ok=='+str(valid).lower()+');if not ok then local after=State(false);after.input=nil;assert(U.equal(before,after))end')

    def test_native_refresh_default_materialization_is_reprojected_without_touching_target(self):
        for kind in ('gearlenslanguage','revisited'):
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  Materialize=true
                  if K=='gearlenslanguage'then Incoming.preferencesV3.profile.gearLens.characterScore=nil
                  else Incoming.preferencesV3.profile.carboniteRevisited.spellbook.compact=nil end
                  local original=U.copy(Incoming);A[K].apply(Incoming)
                  local got=A[K].capture();assert(P.equal(got.preferencesV3,Incoming.preferencesV3)and U.equal(Incoming,original))
                  assert(#Events>0 and e.db.gearLens.advice.profile=='PRIVATE'and e.db.carboniteRevisited.favorites.private)
                """)

    def test_public_override_and_adapter_replacement_fall_back_per_chain(self):
        for kind in ELIGIBLE:
            for field in ('validate','capture','canApply','apply','adapter'):
                with self.subTest(adapter=kind,hook=field):
                    v=VM(kind)
                    if field=='adapter':v.run('A[K]=U.shallow(A[K])')
                    else:v.run('local native=A[K].'+field+';A[K].'+field+'=function(...)if native then return native(...)end end')
                    v.run('InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(BASELINE[kind])+')')

    def test_dynamic_replace_override_disables_shared_target_for_all_eligible_chains(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('local replace=U.replace;U.replace=function(...)return replace(...)end;InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(BASELINE[kind])+')')

    def test_business_operation_and_panel_guards_recover_without_stale_preparation(self):
        states=[('auctions','a.ah=true','a.ah=nil'),('auctions','a.scan={}','a.scan=nil'),('auctions','a.trade={}','a.trade=nil'),('auctions','a.procurement={}','a.procurement=nil'),('auctions','a.jobs={commit=true}','a.jobs={}'),('auctions','a.recipePicker={draggingWorkshop=true}','a.recipePicker=nil'),('auctions','Craft={armed=true}','Craft=nil'),('auctions','a.uiPositions={test={dragging=true}}','a.uiPositions={}'),('deathroll','playing=true','playing=false'),('raidhelper','MortoizesRaidHelper.nativeActive=true','MortoizesRaidHelper.nativeActive=nil'),('raidhelper','MortoizesRaidHelper.nativeSession={}','MortoizesRaidHelper.nativeSession=nil'),('raidhelper',"MortoizesRaidHelper.nativeQueue={'job'}",'MortoizesRaidHelper.nativeQueue={}'),('raidhelper',"MortoizesRaidHelper.windows.Event={IsShown=function()return true end}",'MortoizesRaidHelper.windows={}')] 
        for kind,setter,clear in states:
            with self.subTest(adapter=kind,state=setter):
                v=VM(kind);v.run(setter+';assert(not pcall(A[K].apply,Incoming));'+clear+';InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(expected(kind))+')')

    def test_combat_rejects_changes_but_allows_existing_noop(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('inCombat=true;assert(not pcall(A[K].apply,Incoming));assert(not A[K].apply(Initial));inCombat=false;assert(A[K].apply(Incoming))')

    def test_missing_native_owner_returns_without_implicit_takeover_and_recovers(self):
        absent={'auctions':('MortoizesAuctions','nil'),'deathroll':('e.DeathRollMate','nil'),'playeralias':('e.PlayerAliasService','nil'),'gearlenslanguage':('e.GearLens','nil'),'grm':('GRM335','nil'),'guilddkp':('ElvUI_MortoizeGuildDKPDB','nil'),'raidhelper':('MortoizesRaidHelper','nil'),'revisited':('MortoizeCarboniteRevisited','nil')}
        for kind,(field,value) in absent.items():
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('local original='+field+';'+field+'='+value+';assert(not A[K].apply(Incoming));assert('+field+'==nil);'+field+'=original;InstallCounter();assert(A[K].apply(Incoming));StopCounter();assert(Counts.validate=='+str(expected(kind))+')')

    def test_native_write_error_retains_token_and_releases_private_graph(self):
        destinations={'auctions':('a.db.settings','tooltip'),'deathroll':('DeathRollMateDB','gameMode'),'playeralias':('ElvUIPlayerAliasDB','chat'),'gearlenslanguage':('e.db.gearLens.ui','attached'),'grm':('GRM335PersonalDB.settings','opacity'),'guilddkp':('sourceChar.settings','bidBarLocked'),'raidhelper':('MortoizesRaidHelper.profile','scale'),'revisited':('e.db.carboniteRevisited','elvFonts')}
        for kind,(dest,key) in destinations.items():
            with self.subTest(adapter=kind):
                v=VM(kind);v.run('local dest='+dest+";dest['"+key+"']=nil;local token={};setmetatable(dest,{__newindex=function(t,k,value)if k=='"+key+"'then error(token)end;rawset(t,k,value)end});local ok,why=pcall(A[K].apply,Incoming);assert(not ok and why==token);setmetatable(dest,nil);InstallCounter();A[K].apply(Incoming);StopCounter();assert(Counts.validate=="+str(expected(kind))+')')

    def test_reentrant_same_adapter_restores_outer_target_context(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  local nested=U.copy(Incoming);nested.interfaceLanguage='auto';local entered=false
                  InCombatLockdown=function()
                    local inside=false
                    for level=2,12 do local info=debug.getinfo(level,'S');if info and (info.source=='@Display.lua'or info.source=='@PreferenceCoverage.lua'or info.source=='@CurrentPreferences.lua')then inside=true end end
                    if inside and not entered then entered=true;A[K].apply(nested)end
                    return false
                  end
                  InstallCounter();A[K].apply(Incoming);StopCounter();assert(entered and U.equal(Incoming,BeforeInput))
                """);v.run('assert(Counts.validate=='+str(2*expected(kind))+')')

    def test_transient_validated_graphs_collect_for_every_eligible_adapter(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  local validate=A[K].validate;local weak=setmetatable({},{__mode='k'});local n=0
                  debug.sethook(function(kind)
                    if kind=='return'and debug.getinfo(2,'f').func==validate then for i=1,20 do local name,value=debug.getlocal(2,i);if not name then break end;if name=='desired'and type(value)=='table'then weak[value]=true;n=n+1 end end end
                  end,'r')
                  A[K].apply(Incoming);debug.sethook();collectgarbage('collect');collectgarbage('collect');assert(n>=2 and not next(weak))
                """)

    def test_transaction_rolls_back_each_adapter_and_can_retry(self):
        for kind in ELIGIBLE:
            with self.subTest(adapter=kind):
                v=VM(kind);v.run("""
                  A.bindings.apply=function()error('later-failure')end;R.BindingSync.preflight=function()end
                  local ok,why=C.transaction({[K]=Incoming,bindings={}},'failure',true)
                  assert(not ok and tostring(why):find('later%-failure')and not C.busy)
                  assert(P.equal(A[K].capture(),Initial))
                  assert(C.transaction({[K]=Incoming},'retry',true))
                  assert(P.equal(A[K].capture(),A[K].validate(Incoming))and U.equal(Incoming,BeforeInput))
                """)


if __name__=='__main__':unittest.main(verbosity=2)
