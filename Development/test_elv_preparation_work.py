"""Elv owned copy-on-write stamp with both native retention passes intact."""
import unittest
from capture_work_fixture import VM
from test_omen_preparation_work import full_runtime


def runtime(ready=True, split=True):
    vm=object.__new__(VM);vm.v=full_runtime(('elv',))
    vm.v.globals().Split=split
    vm.run('''
      NS.profile='Destination';NS.splitElvGlobals=Split;T={getters=0,logs={},roots={},lives={}}
      local p={nested={value=3},unitframe={custom={value=6}},items={potion={count=0}},
        gearLens={owner='live'},carboniteRevisited={owner='live'},
        actionbar={barPet={enabled=false,visibility='original',custom=true}},
        nameplates={showEnemyCombat='ENABLED',showFriendlyCombat='ENABLED'},
        movers={MRC_RaidOperationsMover='local',OtherMover='original'}}
      local live={profile=p,profileName='Original',defaults={profile={nested={defaulted=4},items={['*']={enabled=true}},enabled=true},
        global={general={defaulted='global'},unitframe={enabled=true}}},children={child={defaults={profile={childDefault=7}}}}}
      local root={profiles={Original=p},profileKeys={},namespaces={child={profiles={Original={childValue=8}}}},global={private=true}}
      function live:GetCurrentProfile()T.getters=T.getters+1;return self.profileName end
      function live:SetProfile(name)self.profileName=name;self.profile=root.profiles[name]end
      ElvUI[1].data=live;ElvDB=root
      ElvUI[1].global={general={scale=1},nameplates={filters={custom={}}},private=true}
      ElvUI[1].StyleFilterDefaults={enable=false};Refreshes=0;Scales=0
      ElvUI[1].UpdateAll=function()Refreshes=Refreshes+1 end
      ElvUI[1].UIScale=function()Scales=Scales+1 end
      T.lives.elv=live;T.roots.elv=root
      function ArmCopyObserver()
        SnapshotCopies=0;TableCopies=0;local copy=NS.U.copy
        NS.U.copy=function(value,seen)
          if type(value)=='table'then
            TableCopies=TableCopies+1
            if rawget(value,'profile')~=nil and rawget(value,'namespaces')~=nil then SnapshotCopies=SnapshotCopies+1 end
          end
          return copy(value,seen)
        end
      end
    ''')
    if ready:
        vm.run("local a=NS.adapters.elv;a.apply(a.capture());Incoming=a.capture();Old=NS.U.copy(Incoming);Refreshes=0;Scales=0;T.getters=0")
    return vm


class ElvPreparationWorkTests(unittest.TestCase):
    def test_elv_apply_avoids_second_full_snapshot_copy_in_both_global_modes(self):
        for split in (True,False):
            with self.subTest(globals='split' if split else 'unsplit'):
                vm=runtime(split=split)
                vm.run('''
                  Incoming.profile.nested.value=41;Incoming.profile.gearLens={foreign=true}
                  Incoming.profile.carboniteRevisited={foreign=true};Incoming.profile.movers.MRC_RaidOperationsMover='foreign'
                  Incoming.profile.movers.OtherMover='new';local saved=NS.U.copy(Incoming)
                  local live=T.lives.elv;local target=live.profile;local branch=target.unitframe
                  ArmCopyObserver();assert(NS.adapters.elv.apply(Incoming)==false and SnapshotCopies==1)
                  assert(live.profile.nested.value==41 and live.profile.gearLens.owner=='live')
                  assert(live.profile.carboniteRevisited.owner=='live' and live.profile.movers.MRC_RaidOperationsMover=='local')
                  assert(live.profile.movers.OtherMover=='new' and live.profile.items.potion.enabled)
                  assert(rawequal(target,live.profile) and rawequal(branch,live.profile.unitframe))
                  assert(NS.U.equal(saved,Incoming) and Refreshes==1 and Scales==0)
                  Incoming.profile.unitframe.custom.value=99;assert(live.profile.unitframe.custom.value==6)
                  assert(NS.installDisplayMoverRetention==nil)
                ''')

    def test_both_retention_passes_keep_first_apply_snapshot_independent(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local live=T.lives.elv;local get=live.GetCurrentProfile;local calls=0
          Incoming.profile.nested.value=41
          live.GetCurrentProfile=function(self)
            calls=calls+1
            if calls==3 then self.profile.gearLens.owner='late';self.profile.carboniteRevisited.owner='late';self.profile.movers.MRC_RaidOperationsMover='late'end
            return get(self)
          end
          Writes={};local replace=NS.U.replace
          NS.U.replace=function(target,source)
            if rawequal(target,live.profile)then Writes[#Writes+1]=NS.U.copy(source)end
            return replace(target,source)
          end
          ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==1 and #Writes==2)
          assert(Writes[1].gearLens.owner=='late' and Writes[2].gearLens.owner=='live')
          assert(Writes[1].carboniteRevisited.owner=='late' and Writes[2].carboniteRevisited.owner=='live')
          assert(Writes[1].movers.MRC_RaidOperationsMover=='late' and Writes[2].movers.MRC_RaidOperationsMover=='local')
          assert(live.profile.gearLens.owner=='live' and live.profile.movers.MRC_RaidOperationsMover=='local')
        ''')

    def test_local_field_priority_is_unchanged_when_switching_profiles(self):
        for case in ('current','destination','state','live','bound','missing'):
            with self.subTest(origin=case):
                vm=runtime(ready=False);vm.v.globals().Case=case
                vm.run('''
                  local a=NS.adapters.elv;local live=T.lives.elv;local root=T.roots.elv
                  if Case=='current' then NS.profile='Original'
                  elseif Case=='destination' then root.profiles.Destination={gearLens={owner=Case},carboniteRevisited={owner=Case}}
                  elseif Case=='state' then NS.U.character().states[1]={elv={profile={gearLens={owner=Case},carboniteRevisited={owner=Case}}}}
                  elseif Case=='bound' then
                    live.profile.gearLens=nil;live.profile.carboniteRevisited=nil
                    root.profileKeys[NS.U.key()]='Bound';root.profiles.Bound={gearLens={owner=Case},carboniteRevisited={owner=Case}}
                  elseif Case=='missing' then live.profile.gearLens=nil;live.profile.carboniteRevisited=nil end
                  local input=a.capture();input.profile.gearLens={foreign=true};input.profile.carboniteRevisited={foreign=true}
                  ArmCopyObserver();a.apply(input);assert(SnapshotCopies==1)
                  local p=root.profiles[NS.profile]
                  if Case=='missing' then assert(p.gearLens==nil and p.carboniteRevisited==nil)
                  else local expected=(Case=='current' or Case=='live')and'live'or Case
                    assert(p.gearLens.owner==expected and p.carboniteRevisited.owner==expected)end
                  assert(input.profile.gearLens.foreign and input.profile.carboniteRevisited.foreign)
                ''')

    def test_custom_mover_hook_keeps_two_full_copies_and_two_calls(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local calls=0
          NS.retainDisplayMovers=function(snapshot)calls=calls+1;snapshot.profile.unitframe.custom.value=calls end
          Incoming.profile.nested.value=41;local saved=NS.U.copy(Incoming)
          ArmCopyObserver();a.apply(Incoming)
          assert(SnapshotCopies==2 and calls==2 and T.lives.elv.profile.unitframe.custom.value==1)
          assert(NS.U.equal(saved,Incoming))
        ''')

    def test_mover_hook_replaced_during_capture_uses_public_copy_path(self):
        vm=runtime()
        vm.run('''
          local live=T.lives.elv;local get=live.GetCurrentProfile;local count=0;local hooks=0
          Incoming.profile.nested.value=41
          live.GetCurrentProfile=function(self)
            count=count+1
            if count==3 then NS.retainDisplayMovers=function(s)hooks=hooks+1;s.profile.unitframe.custom.value=99 end end
            return get(self)
          end
          ArmCopyObserver();NS.adapters.elv.apply(Incoming)
          assert(SnapshotCopies==2 and hooks==1 and live.profile.unitframe.custom.value==6)
        ''')

    def test_standalone_stamp_keeps_full_input_isolation_and_retention(self):
        vm=runtime()
        vm.run('''
          Incoming.profile.nested.value=71;Incoming.profile.enabled=nil
          Incoming.profile.gearLens={foreign=true};Incoming.profile.movers.MRC_RaidOperationsMover='foreign'
          local saved=NS.U.copy(Incoming);ArmCopyObserver()
          assert(NS.adapters.elv.stamp(Incoming)==nil and SnapshotCopies==1)
          local p=T.roots.elv.profiles.Destination
          assert(p.nested.value==71 and p.enabled and p.gearLens.owner=='live')
          assert(p.movers.MRC_RaidOperationsMover=='local' and NS.U.equal(saved,Incoming))
          assert(Refreshes==0 and Scales==0)
        ''')

    def test_changed_defaults_children_and_owners_keep_conservative_fallback(self):
        for case,change in {
            'defaults':'live.defaults={profile={newDefault=17}}',
            'profile_defaults':'live.defaults.profile={newDefault=17}',
            'child':'live.children.extra={defaults={profile={extra=7}}}',
            'root':'ElvDB=NS.U.copy(ElvDB)',
            'live':'ElvUI[1].data=NS.U.shallow(live)',
        }.items():
            with self.subTest(context=case):
                vm=runtime();vm.v.globals().Change=change
                vm.run('''
                  live=T.lives.elv;local get=live.GetCurrentProfile;local count=0
                  Incoming.profile.nested.value=41
                  live.GetCurrentProfile=function(self)
                    count=count+1;if count==3 then assert(loadstring(Change))()end;return get(self)
                  end
                  ArmCopyObserver();NS.adapters.elv.apply(Incoming);assert(SnapshotCopies==2)
                  assert(live.profile.nested.value==41 and Incoming.profile.nested.value==41)
                ''')

    def test_public_capture_and_stamp_hooks_remain_authoritative(self):
        for mode in ('capture','stamp','both'):
            with self.subTest(hooks=mode):
                vm=runtime();vm.v.globals().Mode=mode
                vm.run('''
                  local a=NS.adapters.elv;local capture,stamp=a.capture,a.stamp;local captures,stamps=0,0
                  if Mode~='stamp'then a.capture=function()captures=captures+1;return capture()end end
                  if Mode~='capture'then a.stamp=function(...)assert(select('#',...)==1);stamps=stamps+1;return stamp(...)end end
                  ArmCopyObserver();a.apply(Incoming)
                  assert(SnapshotCopies==2 and captures==(Mode=='stamp'and 0 or 1)and stamps==(Mode=='capture'and 0 or 1))
                  assert(NS.U.equal(Incoming,Old))
                ''')

    def test_unchanged_force_and_global_only_refresh_keep_exact_effects(self):
        for split in (True,False):
            with self.subTest(globals='split' if split else 'unsplit'):
                vm=runtime(split=split)
                vm.run('''
                  local a=NS.adapters.elv;assert(a.apply(Incoming)==false and Refreshes==0 and Scales==0)
                  NS.forceRefresh=true;a.apply(Incoming);NS.forceRefresh=nil
                  assert(Refreshes==1 and Scales==(Split and 0 or 1));Refreshes=0;Scales=0
                  if not Split then Incoming.global.general.scale=.8;a.apply(Incoming)
                    assert(Refreshes==1 and Scales==1 and ElvUI[1].global.general.scale==.8)
                    assert(ElvUI[1].global.private and T.roots.elv.global.private)end
                ''')

    def test_rollback_restores_pet_nameplates_and_movers_without_new_policy(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local p=T.lives.elv.profile
          p.actionbar.barPet.enabled=false;p.actionbar.barPet.visibility='undo'
          p.nameplates.showEnemyCombat='ENABLED';p.nameplates.showFriendlyCombat='ENABLED'
          p.movers.MRC_RaidOperationsMover='undo';local before=a.capture()
          local input=NS.U.copy(before);input.profile.nested.value=41;a.apply(input)
          assert(p.actionbar.barPet.enabled and p.nameplates.showEnemyCombat=='DISABLED')
          p.movers.MRC_RaidOperationsMover='changed';a.rollback(before)
          assert(p.actionbar.barPet.enabled==false and p.actionbar.barPet.visibility=='undo')
          assert(p.nameplates.showEnemyCombat=='ENABLED' and p.nameplates.showFriendlyCombat=='ENABLED')
          assert(p.movers.MRC_RaidOperationsMover=='undo' and NS.restoringElvRollback==nil)
          assert(p.nested.value==3 and before.profile.actionbar.barPet.enabled==false)
        ''')

    def test_namespace_replacement_and_logout_defaults_remain_independent(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local live=T.lives.elv;local root=T.roots.elv
          a.capture();live.defaults=nil;live.children.child.defaults=nil
          Incoming.profile.nested.defaulted=nil;Incoming.namespaces.child=nil
          root.namespaces.old={profiles={Destination={stale=9}}};local old=root.namespaces.old.profiles.Destination
          ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==1)
          assert(live.profile.nested.defaulted==4 and root.namespaces.child.profiles.Destination.childDefault==7)
          assert(root.namespaces.child.profiles.Destination.childValue==nil and next(old)==nil)
          assert(rawequal(old,root.namespaces.old.profiles.Destination))
          assert(Incoming.profile.nested.defaulted==nil and Incoming.namespaces.child==nil)
        ''')

    def test_native_error_identity_and_fresh_apply_are_preserved(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local before=a.capture();local token={}
          Incoming.profile.nested.value=88;ElvUI[1].UpdateAll=function()error(token)end
          local ok,err=pcall(a.apply,Incoming);assert(not ok and rawequal(err,token))
          assert(Incoming.profile.nested.value==88 and T.lives.elv.profile.nested.value==88)
          ok,err=pcall(a.rollback,before);assert(not ok and rawequal(err,token) and NS.restoringElvRollback==nil)
          ElvUI[1].UpdateAll=function()end;a.apply(Incoming)
          assert(T.lives.elv.profile.nested.value==88)
        ''')

    def test_late_registered_movers_preserve_local_values_and_local_absence(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local p=T.lives.elv.profile
          local names={'MRC_PaladinMover','MortoizesAuctions_guideMover','MRH_EventMover',
            'MortoizeGuildDKP_playerMover','MortoizeGearLens_auditMover','MCRSpellbookMover'}
          for _,name in ipairs(names)do p.movers[name]='own-'..name end
          Incoming=a.capture();for _,name in ipairs(names)do Incoming.profile.movers[name]='foreign'end
          Incoming.profile.movers.MRC_HealerManaMover='foreign';Incoming.profile.movers.OtherMover='new'
          ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==1)
          for _,name in ipairs(names)do assert(p.movers[name]=='own-'..name and Incoming.profile.movers[name]=='foreign')end
          assert(p.movers.MRC_HealerManaMover==nil and Incoming.profile.movers.MRC_HealerManaMover=='foreign')
          assert(p.movers.OtherMover=='new')
        ''')

    def test_global_second_pass_defaults_do_not_mutate_first_snapshot(self):
        vm=runtime(split=False)
        vm.run('''
          local live=T.lives.elv;local get=live.GetCurrentProfile;local count=0
          Incoming.profile.nested.value=41
          live.GetCurrentProfile=function(self)
            count=count+1;if count==3 then ElvUI[1].StyleFilterDefaults.late=true end;return get(self)
          end
          ArmCopyObserver();NS.adapters.elv.apply(Incoming)
          assert(SnapshotCopies==1 and T.roots.elv.global.nameplates.filters.custom.late==true)
          assert(ElvUI[1].global.nameplates.filters.custom.late==nil)
          assert(Incoming.global.nameplates.filters.custom.late==nil)
        ''')

    def test_second_default_fill_does_not_mutate_retained_first_fields(self):
        vm=runtime()
        vm.run('''
          local live=T.lives.elv
          live.defaults.profile.gearLens={late=17};live.defaults.profile.carboniteRevisited={late=19}
          assert(live.profile.gearLens.late==nil and live.profile.carboniteRevisited.late==nil)
          Incoming.profile.nested.value=41;ArmCopyObserver();NS.adapters.elv.apply(Incoming)
          assert(SnapshotCopies==1 and live.profile.gearLens.late==nil and live.profile.carboniteRevisited.late==nil)
          assert(live.profile.gearLens.owner=='live' and live.profile.carboniteRevisited.owner=='live')
          assert(Incoming.profile.gearLens.late==nil and Incoming.profile.carboniteRevisited.late==nil)
        ''')

    def test_malformed_nested_input_is_sanitized_once_without_live_aliases(self):
        vm=runtime()
        vm.run('''
          local data={value=4,flag=false,zero=0};data.self=data;data.bad=function()end;data[true]='discard'
          Incoming.profile.unitframe={custom=data};local saved=data
          ArmCopyObserver();NS.adapters.elv.apply(Incoming);assert(SnapshotCopies==1)
          local current=T.lives.elv.profile.unitframe.custom
          assert(current.value==4 and current.flag==false and current.zero==0)
          assert(current.self==nil and current.bad==nil and current[true]==nil)
          assert(Incoming.profile.unitframe.custom==saved and saved.self==saved and type(saved.bad)=='function')
          saved.value=99;assert(current.value==4)
        ''')

    def test_reentrant_custom_hook_and_restored_builtin_keep_independent_state(self):
        vm=runtime()
        vm.run('''
          local a=NS.adapters.elv;local builtin=NS.retainDisplayMovers;local entered=false
          Incoming.profile.nested.value=11;local inner=NS.U.copy(Incoming);inner.profile.nested.value=22
          NS.retainDisplayMovers=function(s,l,r)
            if not entered then entered=true;a.apply(inner)end
            builtin(s,l,r)
          end
          a.apply(Incoming);assert(T.lives.elv.profile.nested.value==11 and Refreshes==2)
          assert(Incoming.profile.nested.value==11 and inner.profile.nested.value==22)
          NS.retainDisplayMovers=builtin;ArmCopyObserver();a.apply(inner)
          assert(SnapshotCopies==1 and T.lives.elv.profile.nested.value==22)
        ''')


if __name__=='__main__':unittest.main(verbosity=2)
