"""MRC desired preparation through full Locale/V4/V3/V2/V1/Display/base chain."""
import unittest,json,subprocess,zipfile
from io import BytesIO
from pathlib import Path
from preference_chain_fixture import VM


class PreferenceChainWorkTests(unittest.TestCase):
    def test_complete_mrc_apply_reuses_owned_target_and_keeps_all_native_fields(self):
        v=VM();v.run("""
          InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter()
          assert(Counts.validate==8 and Counts.select<1200)
          assert(m.db.healerMana.width==500 and m.db.healerMana.columns==3 and m.db.bossPanel.summaryButton==false)
          assert(m.db.buffWatch.hunterMana.enter==15 and m.db.buffWatch.hunterMana.leave==40)
          assert(L:Selection()=='huHU'and m.db.sound==Incoming.settings.sound)
          assert(m.db.privateSentinel.keep and m.db.bossPlans.keep and m.db.raidManagement.premades.keep)
          assert(U.equal(Incoming,BeforeInput)and not R.preferencePreparation)
        """)

    def test_public_validation_remains_fresh_owned_and_rejects_bad_generation_values(self):
        v=VM();v.run("""
          Incoming.raidPreferencesV2.settings.raidManagement.invites.ranks={[1]=true}
          local a=A.raidcooldowns.validate(Incoming);local b=A.raidcooldowns.validate(Incoming)
          assert(not rawequal(a,b)and not rawequal(a.raidPreferencesV2.settings.raidManagement.invites.ranks,Incoming.raidPreferencesV2.settings.raidManagement.invites.ranks))
          a.raidPreferencesV2.settings.raidManagement.invites.ranks[1]=false
          assert(Incoming.raidPreferencesV2.settings.raidManagement.invites.ranks[1]and b.raidPreferencesV2.settings.raidManagement.invites.ranks[1])
          Incoming.preferencesV4.settings.buffWatch.hunterMana={enter=40,leave=44};assert(not pcall(A.raidcooldowns.validate,Incoming))
          Incoming.preferencesV4.settings.buffWatch.hunterMana={enter=40,leave=45};assert(A.raidcooldowns.validate(Incoming))
          Incoming.raidPreferencesV2.settings.raidManagement.invites.minimumLevel=0;assert(not pcall(A.raidcooldowns.validate,Incoming))
        """)

    def test_legacy_absence_and_explicit_empty_generation_remain_distinct(self):
        v=VM();v.run("""
          m.db.bossPanel.summaryButton=true;m.db.buffWatch.hunterMana={enter=30,leave=60,private='keep'}
          assert(A.raidcooldowns.apply({settings={sound=not m.db.sound}}))
          assert(m.db.bossPanel.summaryButton and m.db.buffWatch.hunterMana.enter==30)
          A.raidcooldowns.apply({settings={},preferencesV3={},preferencesV4={}})
          assert(m.db.bossPanel.summaryButton==nil and m.db.buffWatch.hunterMana.enter==nil and m.db.buffWatch.hunterMana.leave==nil and m.db.buffWatch.hunterMana.private=='keep')
        """)

    def test_noop_apply_preserves_all_native_roots_and_uses_same_prepared_path(self):
        v=VM();v.run("""
          local db=m.db;local mana=m.db.healerMana;local profile=e.db;local movers=profile.movers
          local before=U.copy(m.db);InstallCounter();assert(not A.raidcooldowns.apply(Initial));StopCounter()
          assert(Counts.validate==8 and m.db==db and m.db.healerMana==mana and e.db==profile and profile.movers==movers and U.equal(m.db,before))
        """)

    def test_original_input_mutated_by_locale_availability_is_revalidated_inside_chain(self):
        v=VM();v.run("""
          local selection=L.Selection;local calls=0
          L.Selection=function(self)calls=calls+1;if calls==1 then Incoming.layout.settings.healerMana.width=550 end;return selection(self)end
          InstallCounter();A.raidcooldowns.apply(Incoming);StopCounter()
          assert(m.db.healerMana.width==550 and Incoming.layout.settings.healerMana.width==550 and Counts.validate==8)
        """)

    def test_fresh_live_capture_observes_native_root_replacement_during_apply(self):
        v=VM();v.run("""
          local original=m.db;local selection=L.Selection;local calls=0
          L.Selection=function(self)
            calls=calls+1;if calls==2 then m.db=U.copy(m.db);m.db.privateSentinel.changed=true;m.db.healerMana.width=600 end
            return selection(self)
          end
          InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter()
          assert(m.db~=original and m.db.healerMana.width==500 and m.db.privateSentinel.changed)
          assert(original.healerMana.width~=500 and e.db.movers.ForeignMover=='private'and Counts.validate==8)
        """)

    def test_public_validate_capture_canapply_and_apply_overrides_keep_public_path(self):
        for field in ['validate','capture','canApply','apply']:
            with self.subTest(field=field):
                v=VM();v.run("local original=A.raidcooldowns."+field+";HookCalls=0;A.raidcooldowns."+field+"=function(...)HookCalls=HookCalls+1;return original(...)end;InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter();assert(HookCalls>0 and Counts.validate==13 and m.db.healerMana.width==500)")

    def test_projection_copy_patch_equal_and_guard_overrides_force_fresh_validation(self):
        for owner,field in [('P','select'),('P','patch'),('P','equal'),('U','copy'),('U','select'),('U','equal'),('U','patch'),('U','combat'),('R','guardRaidCooldowns')]:
            with self.subTest(owner=owner,field=field):
                v=VM();v.run('local original='+owner+'.'+field+';'+owner+'.'+field+'=function(...)return original(...)end;InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter();assert(Counts.validate==13 and m.db.healerMana.width==500)')

    def test_validator_replaced_mid_apply_is_observed_by_later_native_writes(self):
        v=VM();v.run("""
          local original=A.raidcooldowns.validate;local selection=L.Selection;local calls=0;local changed=false
          L.Selection=function(self)
            calls=calls+1;if calls==2 then
              A.raidcooldowns.validate=function(value)local clean=original(value);clean.settings.sound=true;changed=true;return clean end
            end;return selection(self)
          end
          assert(Incoming.settings.sound==false);A.raidcooldowns.apply(Incoming)
          assert(changed and m.db.sound==true and Incoming.settings.sound==false)
          A.raidcooldowns.validate=original;L.Selection=selection
          InstallCounter();A.raidcooldowns.apply(Incoming);StopCounter();assert(Counts.validate==8 and m.db.sound==false)
        """)

    def test_business_guard_errors_leave_no_preparation_for_next_valid_apply(self):
        for field in ['active','armed','groupCombat','observedEncounter','premadeSession','raidOperation','toolsMovePreview','bossDragging','commandDragging','personalDragging','buffDragging','pendingPanelStop']:
            with self.subTest(field=field):
                v=VM();v.run('m.'+field+'={};local ok=pcall(A.raidcooldowns.apply,Incoming);assert(not ok);m.'+field+'=nil;InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter();assert(Counts.validate==8 and U.equal(Incoming,BeforeInput))')

    def test_invite_queue_and_native_panel_mover_guards_are_preserved(self):
        for state,clear in [("m.inviteQueue={'Waiting'}","m.inviteQueue={}"),("m.panelPositions={test={mrcDragging=true}}","m.panelPositions={}"),("inCombat=true","inCombat=false")]:
            with self.subTest(state=state):
                v=VM();v.run("Incoming.raidPreferencesV2.settings.raidManagement.invites.password='different';InCombatLockdown=function()return inCombat end;"+state+";assert(not pcall(A.raidcooldowns.apply,Incoming));"+clear+";InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter();assert(Counts.validate==8)")

    def test_native_write_error_preserves_error_identity_and_cleans_private_context(self):
        v=VM();v.run("""
          local token={native=true};m.db.healerMana.width=nil
          setmetatable(m.db.healerMana,{__newindex=function(t,k,value)if k=='width'then error(token)end;rawset(t,k,value)end})
          local ok,why=pcall(A.raidcooldowns.apply,Incoming);assert(not ok and why==token)
          setmetatable(m.db.healerMana,nil);InstallCounter();A.raidcooldowns.apply(Incoming);StopCounter()
          assert(m.db.healerMana.width==500 and Counts.validate==8 and not R.preferencePreparation)
        """)

    def test_reentrant_same_adapter_restores_outer_prepared_context(self):
        v=VM();v.run("""
          local nested=U.copy(Initial);nested.settings.sound=not m.db.sound;local calls=0;local entered=false
          InCombatLockdown=function()
            calls=calls+1;local inside=false;for level=2,12 do local info=debug.getinfo(level,'S');if info and info.source=='@CurrentPreferences.lua'then inside=true end end
            if inside and not entered then entered=true;assert(A.raidcooldowns.apply(nested))end;return false
          end
          InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter()
          assert(entered and Counts.validate==16 and m.db.healerMana.width==500 and U.equal(Incoming,BeforeInput))
        """)

    def test_failed_nested_apply_restores_outer_context_and_target(self):
        v=VM();v.run("""
          local nested=U.copy(Initial);nested.preferencesV4={settings={buffWatch={hunterMana={enter=20,leave=50}}}}
          local calls=0;local entered=false
          InCombatLockdown=function()
            calls=calls+1;local inside=false;for level=2,12 do local info=debug.getinfo(level,'S');if info and info.source=='@CurrentPreferences.lua'then inside=true end end
            if inside and not entered then
              entered=true;m.active={};local ok=pcall(A.raidcooldowns.apply,nested);m.active=nil;assert(not ok)
            end;return false
          end
          InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter()
          assert(entered and Counts.validate==12 and m.db.buffWatch.hunterMana.enter==15 and m.db.healerMana.width==500)
        """)

    def test_transient_validated_graphs_are_collectable_after_success_and_native_error(self):
        for fails in [False,True]:
            with self.subTest(fails=fails):
                v=VM();v.v.globals().Fail=fails;v.run("""
                  if Fail then m.db.healerMana.width=nil;setmetatable(m.db.healerMana,{__newindex=function()error('native-write')end})end
                  local validator=A.raidcooldowns.validate;local weak=setmetatable({},{__mode='k'});local observed=0
                  debug.sethook(function(kind)
                    if kind=='return'and debug.getinfo(2,'f').func==validator then
                      for i=1,20 do local name,value=debug.getlocal(2,i);if not name then break end
                        if name=='desired'and type(value)=='table'then weak[value]=true;observed=observed+1 end
                      end
                    end
                  end,'r')
                  local ok=pcall(A.raidcooldowns.apply,Incoming);debug.sethook();assert(ok~=Fail and observed>=2)
                  collectgarbage('collect');collectgarbage('collect');assert(next(weak)==nil)
                """)

    def test_transaction_rolls_back_mrc_then_retries_on_native_owner(self):
        v=VM();v.run("""
          A.raidhelper.apply=function()error('later-adapter-failure')end
          local ok,why=C.transaction({raidcooldowns=Incoming,raidhelper={}},'fixture',true)
          assert(not ok and tostring(why):find('later%-adapter%-failure')and not C.busy)
          assert(P.equal(A.raidcooldowns.capture(),Initial)and m.db.privateSentinel.keep and e.db.movers.ForeignMover=='private')
          assert(C.transaction({raidcooldowns=Incoming},'retry',true))
          assert(m.db.healerMana.width==500 and L:Selection()=='huHU'and U.equal(Incoming,BeforeInput))
        """)

    def test_reviewed_legacy_native_peer_without_locale_keeps_preference_contract(self):
        dev=Path(__file__).resolve().parent
        config=json.loads((dev.parent/'release-manifest.json').read_text('utf-8'))
        item=next(x for x in config['ci_dependencies']if x['directory']=='Mortoizes_RaidCooldowns')
        repo=dev.parent.parent/item['directory']
        data=subprocess.check_output(['git','--no-optional-locks','-C',str(repo),'archive','--format=zip',item['commit'],'Source'])
        with zipfile.ZipFile(BytesIO(data))as z:
            files={name.removeprefix('Source/'):z.read(name).decode('utf-8-sig')for name in z.namelist()if name.endswith(('.lua','.toc'))}
        v=VM(peer_files=files);v.run("""
          assert(L==nil and Mortoizes_RaidCooldowns_DocumentationLocale==nil)
          InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter()
          assert(Counts.validate==8 and m.db.healerMana.width==500 and m.db.healerMana.columns==3)
          assert(m.db.buffWatch.hunterMana.enter==15 and not Mortoizes_RaidCooldowns_DocumentationLocale)
          assert(U.equal(Incoming,BeforeInput)and m.db.privateSentinel.keep and m.db.bossPlans.keep)
        """)

    def test_missing_locale_partner_does_not_create_api_and_can_return(self):
        v=VM();v.run("""
          Mortoizes_RaidCooldowns_DocumentationLocale=nil
          assert(A.raidcooldowns.apply(Incoming));assert(not Mortoizes_RaidCooldowns_DocumentationLocale and m.db.healerMana.width==500)
          Mortoizes_RaidCooldowns_DocumentationLocale=L
          InstallCounter();A.raidcooldowns.apply(Incoming);StopCounter();assert(Counts.validate==8 and L:Selection()=='huHU')
        """)

    def test_missing_and_incompatible_owner_can_return_without_stale_preparation(self):
        for state,clear in [("MortoizesRaidCooldowns=nil","MortoizesRaidCooldowns=m"),("m.db.schema=2","m.db.schema=1")]:
            with self.subTest(state=state):
                v=VM();v.run(state+";assert(not A.raidcooldowns.apply(Incoming));"+clear+";InstallCounter();assert(A.raidcooldowns.apply(Incoming));StopCounter();assert(Counts.validate==8 and m.db.healerMana.width==500)")


if __name__=='__main__':unittest.main(verbosity=2)
