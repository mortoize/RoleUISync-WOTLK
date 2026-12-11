"""Omen's private preparation path; actual Lua 5.1, explicit native boundaries."""
import os
import unittest
from pathlib import Path
from lupa.lua51 import LuaRuntime

from capture_work_fixture import ADAPTERS, KINDS, VM, source
from test_ace_apply_work import SETUP


def runtime(kind='omen', ready=True):
    override = os.environ.get('RUIS_PREPARED_TEST_SOURCE')
    adapters = (Path(override) / 'Adapters.lua').read_text('utf-8-sig') if override else ADAPTERS
    vm = VM(source=adapters)
    vm.v.globals().K = kind
    if ready:
        vm.run(SETUP)
    return vm


def full_runtime(active_kinds=('omen',)):
    vm = LuaRuntime(unpack_returned_tuples=True)
    vm.execute('''
      NS={};date=os.date;time=os.time;SlashCmdList={}
      function UnitName()return 'Fixture'end;function GetRealmName()return 'Realm'end
      function UnitClass()return 'Warrior','WARRIOR'end
      function GetActiveTalentGroup()return 1 end
      function CreateFrame()return {RegisterEvent=function()end,SetScript=function()end}end
      function InCombatLockdown()return false end
      ElvUI={{NewModule=function()return {}end}}
    ''')
    load = vm.eval('function(s,n)return assert(loadstring(s,"@"..n))("RoleUISync",NS)end')
    for name in source('RoleUISync.toc').splitlines():
        if name.endswith('.lua'):
            override = os.environ.get('RUIS_PREPARED_TEST_SOURCE')
            text = (Path(override) / name).read_text('utf-8-sig') if override and name in ('Adapters.lua','Display.lua') and (Path(override) / name).is_file() else source(name)
            load(text, name)
    vm.globals().ActiveKinds = vm.table_from({name:True for name in active_kinds})
    vm.execute('''
      NS.profile='Destination';A=NS.adapters;C=NS.Core;U=NS.U
      for name,adapter in pairs(A)do if not ActiveKinds[name] then adapter.capture=function()return nil end end end
      Omen3DB={profiles={Original={value=3,nested={value=8}}},profileKeys={},namespaces={}}
      local live={profile=Omen3DB.profiles.Original,profileName='Original',defaults={profile={enabled=true}},children={}}
      function live:GetCurrentProfile()return self.profileName end
      function live:SetProfile(name)self.profileName=name;self.profile=Omen3DB.profiles[name];Switches=Switches+1 end
      Switches=0;Refreshes=0;live.callbacks={Fire=function()Refreshes=Refreshes+1 end}
      Omen={db=live};Phases={};Finished={};MortoizeStabilityMonitor={running=true}
      function MortoizeStabilityMonitor:Begin(name)Phases[#Phases+1]=name;return #Phases end
      function MortoizeStabilityMonitor:Finish(id)assert(not Finished[id]);Finished[id]=true end
    ''')
    return vm


class OmenPreparationWorkTests(unittest.TestCase):
    def test_apply_normalizes_twice_preserving_complete_values_and_references(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local live=T.lives.omen;local root=T.roots.omen
          Incoming.profile.nested.value=41;Incoming.profile.items.potion.enabled=nil
          Incoming.profile.enabled=nil;Incoming.namespaces.child.childDefault=nil
          local saved=NS.U.copy(Incoming);local target=live.profile;local nested=target.nested
          local child=root.namespaces.child.profiles.Destination
          ArmCopyObserver();assert(a.apply(Incoming)==false)
          assert(SnapshotCopies==2)
          local expected=NS.U.copy(saved);expected.profile.enabled=true
          expected.profile.items.potion.enabled=true;expected.namespaces.child.childDefault=7
          assert(NS.U.equal(live.profile,expected.profile))
          assert(NS.U.equal(root.namespaces.child.profiles.Destination,expected.namespaces.child))
          assert(rawequal(target,live.profile) and rawequal(nested,target.nested))
          assert(rawequal(child,root.namespaces.child.profiles.Destination))
          assert(root.profileKeys[NS.U.key()]=='Destination' and Refreshes==1)
          assert(NS.U.equal(Incoming,saved))
          Incoming.profile.nested.value=999;Incoming.namespaces.child.childValue=999
          assert(live.profile.nested.value==41 and child.childValue==8)
        ''')

    def test_public_stamp_normalizes_independently_and_returns_nil(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local root=T.roots.omen;local live=T.lives.omen
          Incoming.profile.nested={value=77};Incoming.profile.items.potion.enabled=nil
          Incoming.profile.enabled=nil;Incoming.namespaces.child=nil
          root.namespaces.old={profiles={Destination={stale=9}}}
          local old=root.namespaces.old.profiles.Destination;local saved=NS.U.copy(Incoming)
          ArmCopyObserver();assert(a.stamp(Incoming)==nil and SnapshotCopies==1)
          assert(root.profiles.Destination.nested.value==77 and root.profiles.Destination.nested.defaulted==4)
          assert(root.profiles.Destination.items.potion.enabled==true)
          assert(root.profiles.Destination.items['*']==nil and root.profiles.Destination.enabled==true)
          assert(root.namespaces.child.profiles.Destination.childDefault==7)
          assert(root.namespaces.child.profiles.Destination.childValue==nil)
          assert(rawequal(old,root.namespaces.old.profiles.Destination) and next(old)==nil)
          assert(NS.U.equal(saved,Incoming) and Refreshes==0)
          local target=root.profiles.Destination;Incoming.profile.nested.value=999
          assert(target.nested.value==77)
          assert(a.stamp(nil)==nil);Omen3DB=nil;assert(a.stamp(Incoming)==nil)
        ''')

    def test_elv_custom_mover_hook_keeps_its_public_stamp_path(self):
        vm = runtime('elv')
        vm.run('NS.retainDisplayMovers=function()end;ArmCopyObserver();NS.adapters[K].apply(Incoming);assert(SnapshotCopies==2 and Refreshes==0)')

    def test_replaced_capture_runs_once_and_keeps_conservative_preparation(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local capture=a.capture;local calls=0
          a.capture=function(...)
            assert(select('#',...)==0);calls=calls+1
            local out=capture();out.namespaces.child.childValue=999;return out
          end
          ArmCopyObserver();a.apply(Incoming)
          assert(calls==1 and SnapshotCopies==2 and Refreshes==1)
          assert(NS.U.equal(Incoming,Old))
          assert(T.roots.omen.namespaces.child.profiles.Destination.childValue==8)
        ''')

    def test_replaced_stamp_receives_one_isolated_argument_and_errors_propagate(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local stamp=a.stamp;local calls=0
          a.stamp=function(...)
            assert(select('#',...)==1);calls=calls+1
            local value=...;assert(not rawequal(value,Incoming));return stamp(value)
          end
          ArmCopyObserver();a.apply(Incoming)
          assert(calls==1 and SnapshotCopies==2 and Refreshes==0)
          local token={};a.stamp=function()error(token)end
          local ok,err=pcall(a.apply,Incoming);assert(not ok and rawequal(err,token))
          assert(NS.U.equal(Incoming,Old) and Refreshes==0)
        ''')

    def test_hooks_replaced_during_capture_are_respected_before_stamp(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local stamp=a.stamp;local live=T.lives.omen
          local getter=live.GetCurrentProfile;local once=false;local calls=0
          live.GetCurrentProfile=function(self)
            if not once then
              once=true;a.capture=function()error('late capture must not run twice')end
              a.stamp=function(value)calls=calls+1;return stamp(value)end
            end
            return getter(self)
          end
          ArmCopyObserver();a.apply(Incoming)
          assert(calls==1 and SnapshotCopies==2 and Refreshes==0)
          assert(NS.U.equal(Incoming,Old))
        ''')

    def test_changed_root_or_live_owner_is_resolved_by_public_stamp(self):
        for case in ['root', 'live', 'both']:
            with self.subTest(owner=case):
                vm = runtime()
                vm.v.globals().Case = case
                vm.run('''
                  local a=NS.adapters.omen;local live=T.lives.omen;local root=T.roots.omen
                  Incoming.profile.nested.value=61
                  local newroot=NS.U.copy(root);local newlive=NS.U.shallow(live)
                  newlive.profile=NS.U.copy(live.profile)
                  local getter=live.GetCurrentProfile;local once=false
                  live.GetCurrentProfile=function(self)
                    if not once then
                      once=true
                      if Case~='live' then Omen3DB=newroot end
                      if Case~='root' then Omen.db=newlive end
                    end
                    return getter(self)
                  end
                  ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==2)
                  assert(live.profile.nested.value==61 and Refreshes==1)
                  assert((Case=='live' and root or newroot).profiles.Destination.nested.value==61)
                  if Case~='live' then assert(root.profiles.Destination.nested.value==61)end
                  assert(Incoming.profile.nested.value==61)
                ''')

    def test_changed_default_and_child_contexts_fall_back_before_writing(self):
        changes = {
            'defaults': "live.defaults={profile={late=17}}",
            'profile_defaults': "live.defaults.profile={late=17}",
            'children': "live.children={new={defaults={profile={late=17}}}}",
            'new_child': "live.children.new={defaults={profile={late=17}}}",
            'child': "live.children.child={defaults={profile={late=17}}}",
            'child_defaults': "live.children.child.defaults={profile={late=17}}",
            'child_profile': "live.children.child.defaults.profile={late=17}",
            'removed_child': "live.children.child=nil",
        }
        for case, change in changes.items():
            with self.subTest(context=case):
                vm = runtime(ready=False)
                vm.v.globals().Change = change
                vm.v.globals().Case = case
                vm.run('''
                  local a=NS.adapters.omen;local live=T.lives.omen
                  Incoming=a.capture();Old=NS.U.copy(Incoming)
                  local get=live.GetCurrentProfile;local once=false
                  live.GetCurrentProfile=function(self)
                    if not once then once=true;assert(loadstring(Change))()end
                    return get(self)
                  end
                  _G.live=live
                  ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==2)
                  assert(NS.U.equal(Incoming,Old) and live.profileName=='Destination')
                  local root=T.roots.omen
                  if Case=='defaults' or Case=='profile_defaults' then assert(root.profiles.Destination.late==17)
                  elseif Case=='children' or Case=='new_child' then assert(root.namespaces.new.profiles.Destination.late==17)
                  elseif Case~='removed_child' then assert(root.namespaces.child.profiles.Destination.late==17)end
                ''')

    def test_logout_remembered_defaults_and_namespace_cleanup_keep_second_normalization(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local live=T.lives.omen;local root=T.roots.omen
          a.capture();live.defaults=nil;live.children.child.defaults=nil
          Incoming.profile.nested.defaulted=nil;Incoming.profile.items.potion.enabled=nil
          Incoming.namespaces.child=nil;root.namespaces.old={profiles={Destination={x=9}}}
          local stale=root.namespaces.old.profiles.Destination
          ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==2)
          assert(live.profile.nested.defaulted==4 and live.profile.items.potion.enabled==true)
          assert(root.namespaces.child.profiles.Destination.childDefault==7)
          assert(root.namespaces.child.profiles.Destination.childValue==nil)
          assert(next(stale)==nil and rawequal(stale,root.namespaces.old.profiles.Destination))
          assert(Incoming.profile.nested.defaulted==nil and Incoming.namespaces.child==nil)
        ''')

    def test_profile_switch_dualspec_callback_and_force_refresh_keep_native_order(self):
        vm = runtime(ready=False)
        vm.run('''
          local a=NS.adapters.omen;local live=T.lives.omen;local root=T.roots.omen
          local input=a.capture();input.profile.nested.value=55;local old=NS.U.copy(input)
          local calls={};local switch=live.SetProfile
          live.IsDualSpecEnabled=function()calls[#calls+1]='check';return true end
          live.SetDualSpecEnabled=function(_,value)assert(value==false);calls[#calls+1]='disable' end
          live.SetProfile=function(self,name)
            assert(type(root.profiles[name].nested)=='table' and root.profiles[name].nested.value==55)
            calls[#calls+1]='switch';switch(self,name)
          end
          live.callbacks={Fire=function(_,event,db,name)
            assert(event=='OnProfileChanged' and rawequal(db,live) and name=='Destination')
            calls[#calls+1]='refresh'
          end}
          ArmCopyObserver();a.apply(input)
          assert(SnapshotCopies==2 and table.concat(calls,',')=='check,disable,switch')
          assert(root.profileKeys[NS.U.key()]=='Destination')
          assert(NS.U.character().previousDualSpec.omen and NS.U.equal(input,old))
          live.IsDualSpecEnabled=nil;calls={};a.apply(input);assert(#calls==0)
          NS.forceRefresh=true;a.apply(input);assert(table.concat(calls,',')=='refresh')
          NS.forceRefresh=nil;input.profile.nested.value=56;calls={};a.apply(input)
          assert(table.concat(calls,',')=='refresh' and live.profile.nested.value==56)
        ''')

    def test_full_capture_rollback_and_retry_preserve_independent_profiles(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local live=T.lives.omen;local before=a.capture()
          Incoming.profile.nested.value=86;Incoming.namespaces.child.childValue=97
          local token={};live.callbacks.Fire=function()error(token)end
          local ok,err=pcall(a.apply,Incoming);assert(not ok and rawequal(err,token))
          assert(Incoming.profile.nested.value==86 and live.profile.nested.value==86)
          live.callbacks.Fire=function()Refreshes=Refreshes+1 end
          a.apply(before)
          assert(live.profile.nested.value==3 and T.roots.omen.namespaces.child.profiles.Destination.childValue==8)
          before.profile.nested.value=999;assert(live.profile.nested.value==3)
          a.apply(Incoming);assert(live.profile.nested.value==86 and Refreshes==2)
          assert(Incoming.namespaces.child.childValue==97)
        ''')

    def test_reentrant_stamp_hook_keeps_outer_and_inner_snapshots_separate(self):
        vm = runtime()
        vm.run('''
          local a=NS.adapters.omen;local stamp=a.stamp;local entered=false
          Incoming.profile.nested.value=11;local inner=NS.U.copy(Incoming);inner.profile.nested.value=22
          a.stamp=function(value)
            if not entered then entered=true;a.apply(inner)end
            stamp(value)
          end
          a.apply(Incoming)
          assert(T.lives.omen.profile.nested.value==11 and Refreshes==2)
          assert(Incoming.profile.nested.value==11 and inner.profile.nested.value==22)
          a.stamp=stamp;ArmCopyObserver();a.apply(inner)
          assert(SnapshotCopies==2 and T.lives.omen.profile.nested.value==22)
        ''')

    def test_full_toc_transaction_retains_monitor_phases_and_unchanged_apply(self):
        vm = full_runtime()
        vm.execute('''
          local input=A.omen.capture();input.profile.value=31;local saved=U.copy(input)
          assert(C.transaction({omen=input},'fixture',true))
          assert(Omen.db.profile.value==31 and Omen.db.profile.nested.value==8 and Omen.db.profile.enabled)
          assert(Switches==1 and Refreshes==0 and not C.busy and U.equal(saved,input))
          assert(C.transaction({omen=input},'fixture',true))
          assert(Switches==1 and Refreshes==0)
          local apply=0
          for id,name in ipairs(Phases)do assert(Finished[id]);if name=='RUIS.apply.omen' then apply=apply+1 end end
          assert(apply==2)
        ''')

    def test_full_toc_transaction_failure_restores_omen_before_fresh_retry(self):
        vm = full_runtime()
        vm.execute('''
          local input=A.omen.capture();input.profile.value=31;local saved=U.copy(input)
          local restored=0;A.mrt.capture=function()return {prior=true}end
          A.mrt.apply=function(value)if value.fail then error('fixture-native-failure')end;assert(value.prior);restored=restored+1 end
          local ok,err=C.transaction({omen=input,mrt={fail=true}},'fixture',true)
          assert(not ok and err:find('fixture%-native%-failure') and restored==1 and not C.busy)
          assert(Omen.db.profileName=='Original' and Omen.db.profile.value==3 and Omen.db.profile.nested.value==8)
          assert(NS.profile=='Destination' and U.equal(saved,input) and Switches==2)
          assert(C.transaction({omen=input},'retry',true))
          assert(Omen.db.profileName=='Destination' and Omen.db.profile.value==31 and Switches==3)
          for id in ipairs(Phases)do assert(Finished[id])end
        ''')


if __name__ == '__main__':
    unittest.main(verbosity=2)
