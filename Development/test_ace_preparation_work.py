"""Prepared apply for the four additional reviewed Ace profile adapters."""
import unittest
from test_omen_preparation_work import runtime

KINDS = ('private', 'skada', 'suf', 'merfin')
ROOTS = {'private':'ElvPrivateDB', 'skada':'SkadaDB', 'suf':'ShadowedUFDB', 'merfin':'MerfinPlusSaved'}
OWNERS = {'private':'ElvUI[1].charSettings', 'skada':'Skada.db', 'suf':'ShadowUF.db', 'merfin':'Merfin.db'}


class AcePreparationWorkTests(unittest.TestCase):
    def test_four_adapters_normalize_twice_with_exact_values_and_isolated_inputs(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local root=T.roots[K]
                  Incoming.profile.nested.value=41;Incoming.profile.items.potion.enabled=nil
                  Incoming.profile.enabled=nil;Incoming.namespaces.child.childDefault=nil
                  local saved=NS.U.copy(Incoming);local target=live.profile;local nested=target.nested
                  local child=root.namespaces.child.profiles.Destination
                  ArmCopyObserver();local result=a.apply(Incoming);assert(SnapshotCopies==2)
                  local expected=NS.U.copy(saved);expected.profile.enabled=true
                  expected.profile.items.potion.enabled=true;expected.namespaces.child.childDefault=7
                  assert(NS.U.equal(live.profile,expected.profile))
                  assert(NS.U.equal(root.namespaces.child.profiles.Destination,expected.namespaces.child))
                  assert(rawequal(target,live.profile) and rawequal(nested,target.nested))
                  assert(rawequal(child,root.namespaces.child.profiles.Destination))
                  assert(root.profileKeys[NS.U.key()]=='Destination')
                  assert(Refreshes==(K=='private' and 0 or 1) and result==(K=='private'))
                  if K=='private' then assert(rawequal(ElvUI[1].private,live.profile))end
                  assert(NS.U.equal(Incoming,saved));Incoming.profile.nested.value=999
                  Incoming.namespaces.child.childValue=999
                  assert(live.profile.nested.value==41 and child.childValue==8)
                ''')

    def test_standalone_stamp_sanitizes_and_preserves_input_ownership(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local root=T.roots[K]
                  Incoming.profile.nested.value=77;Incoming.profile.items.potion.enabled=nil
                  Incoming.profile.enabled=nil;Incoming.namespaces.child=nil
                  ArmCopyObserver();assert(a.stamp(Incoming)==nil and SnapshotCopies==1)
                  assert(Incoming.profile.enabled==nil and Incoming.profile.items.potion.enabled==nil)
                  assert(Incoming.namespaces.child==nil)
                  local cycle={value=4};cycle.self=cycle
                  Incoming.profile.cycle=cycle;Incoming.profile.unsupported=function()end
                  root.namespaces.old={profiles={Destination={stale=9}}}
                  local stale=root.namespaces.old.profiles.Destination;local target=live.profile
                  SnapshotCopies=0;assert(a.stamp(Incoming)==nil and SnapshotCopies==1)
                  assert(rawequal(target,root.profiles.Destination))
                  assert(target.nested.value==77 and target.nested.defaulted==4)
                  assert(target.items.potion.enabled==true and target.items['*']==nil and target.enabled==true)
                  assert(target.cycle.value==4 and target.cycle.self==nil and target.unsupported==nil)
                  assert(root.namespaces.child.profiles.Destination.childDefault==7)
                  assert(root.namespaces.child.profiles.Destination.childValue==nil)
                  assert(rawequal(stale,root.namespaces.old.profiles.Destination) and next(stale)==nil)
                  assert(Incoming.profile.enabled==nil and Incoming.profile.cycle.self==cycle)
                  assert(type(Incoming.profile.unsupported)=='function' and Incoming.namespaces.child==nil)
                  assert(Refreshes==0);Incoming.profile.nested.value=999;assert(target.nested.value==77)
                  assert(a.stamp(nil)==nil)
                ''')

    def test_switch_dualspec_reload_and_refresh_results_keep_native_order(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind, ready=False)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local root=T.roots[K]
                  local input=a.capture();input.profile.nested.value=55;local old=NS.U.copy(input)
                  local calls={};local switch=live.SetProfile
                  live.IsDualSpecEnabled=function()calls[#calls+1]='check';return true end
                  live.SetDualSpecEnabled=function(_,value)assert(value==false);calls[#calls+1]='disable' end
                  live.SetProfile=function(self,name)
                    assert(type(root.profiles[name].nested)=='table' and root.profiles[name].nested.value==55)
                    calls[#calls+1]='switch';switch(self,name)
                  end
                  ArmCopyObserver();local result=a.apply(input)
                  assert(SnapshotCopies==2 and table.concat(calls,',')=='check,disable,switch')
                  assert(NS.U.character().previousDualSpec[K] and NS.U.equal(input,old))
                  assert(root.profileKeys[NS.U.key()]=='Destination' and result==(K=='private'))
                  if K=='private' then assert(rawequal(ElvUI[1].private,live.profile))end
                  live.IsDualSpecEnabled=nil;local refreshes=0
                  ShadowUF.ProfilesChanged=function()refreshes=refreshes+1 end
                  live.callbacks={Fire=function(_,event,db,name)
                    assert(event=='OnProfileChanged' and rawequal(db,live) and name=='Destination')
                    refreshes=refreshes+1
                  end}
                  assert(a.apply(input)==false and refreshes==0)
                  NS.forceRefresh=true;result=a.apply(input)
                  assert(result==(K=='private') and refreshes==(K=='private' and 0 or 1))
                  NS.forceRefresh=nil;input.namespaces.child.childValue=66;refreshes=0
                  result=a.apply(input)
                  assert(result==(K=='private') and refreshes==(K=='private' and 0 or 1))
                  assert(root.namespaces.child.profiles.Destination.childValue==66)
                ''')

    def test_removed_namespaces_and_remembered_logout_defaults_keep_second_normalization(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local root=T.roots[K]
                  a.capture();live.defaults=nil;live.children.child.defaults=nil
                  Incoming.profile.nested.defaulted=nil;Incoming.profile.items.potion.enabled=nil
                  Incoming.namespaces.child=nil;root.namespaces.old={profiles={Destination={x=9}}}
                  local stale=root.namespaces.old.profiles.Destination
                  ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==2)
                  assert(live.profile.nested.defaulted==4 and live.profile.items.potion.enabled==true)
                  assert(root.namespaces.child.profiles.Destination.childDefault==7)
                  assert(root.namespaces.child.profiles.Destination.childValue==nil and next(stale)==nil)
                  assert(rawequal(stale,root.namespaces.old.profiles.Destination))
                  assert(Incoming.profile.nested.defaulted==nil and Incoming.namespaces.child==nil)
                ''')

    def test_public_capture_and_stamp_overrides_remain_authoritative(self):
        for kind in KINDS:
            for mode in ('capture', 'stamp', 'both'):
                with self.subTest(adapter=kind, hooks=mode):
                    vm = runtime(kind)
                    vm.v.globals().Mode = mode
                    vm.run('''
                  local a=NS.adapters[K];local capture,stamp=a.capture,a.stamp;local captures,stamps=0,0
                  if Mode~='stamp' then a.capture=function(...)
                    assert(select('#',...)==0);captures=captures+1
                    local out=capture();out.namespaces.child.childValue=999;return out
                  end end
                  if Mode~='capture' then a.stamp=function(...)
                    assert(select('#',...)==1);stamps=stamps+1
                    local value=...;assert(not rawequal(value,Incoming));return stamp(value)
                  end end
                  ArmCopyObserver();local result=a.apply(Incoming)
                  assert(captures==(Mode=='stamp' and 0 or 1) and stamps==(Mode=='capture' and 0 or 1))
                  assert(SnapshotCopies==2)
                  assert(result==(K=='private' and Mode~='stamp'))
                  assert(Refreshes==((K=='private' or Mode=='stamp') and 0 or 1))
                  assert(T.roots[K].namespaces.child.profiles.Destination.childValue==8)
                  assert(NS.U.equal(Incoming,Old))
                    ''')

    def test_hook_replacement_inside_capture_cannot_bypass_public_stamp(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local getter=live.GetCurrentProfile
                  local stamp=a.stamp;local once=false;local stamps=0
                  live.GetCurrentProfile=function(self)
                    if not once then
                      once=true;a.capture=function()error('capture must not run twice')end
                      a.stamp=function(value)stamps=stamps+1;return stamp(value)end
                    end
                    return getter(self)
                  end
                  ArmCopyObserver();assert(a.apply(Incoming)==false)
                  assert(SnapshotCopies==2 and stamps==1 and Refreshes==0 and NS.U.equal(Incoming,Old))
                ''')

    def test_owner_and_default_context_replacements_keep_conservative_fallback(self):
        changes = {
            'root':'_G[RootName]=NS.U.copy(T.roots[K])',
            'live':'assert(loadstring(OwnerName.."=NS.U.shallow(T.lives[K])"))()',
            'defaults':'live.defaults={profile={late=17}}',
            'profile_defaults':'live.defaults.profile={late=17}',
            'new_child':'live.children.new={defaults={profile={late=17}}}',
            'children':'live.children={new={defaults={profile={late=17}}}}',
            'child':'live.children.child={defaults={profile={late=17}}}',
            'child_defaults':'live.children.child.defaults={profile={late=17}}',
            'child_profile':'live.children.child.defaults.profile={late=17}',
            'removed_child':'live.children.child=nil',
        }
        for kind in KINDS:
            for case, change in changes.items():
                with self.subTest(adapter=kind, context=case):
                    vm = runtime(kind, ready=False)
                    for k,v in [('RootName',ROOTS[kind]),('OwnerName',OWNERS[kind]),('Change',change),('Case',case)]:
                        vm.v.globals()[k] = v
                    vm.run('''
                      local a=NS.adapters[K];live=T.lives[K];Incoming=a.capture();Old=NS.U.copy(Incoming)
                      local getter=live.GetCurrentProfile;local once=false
                      live.GetCurrentProfile=function(self)
                        if not once then once=true;assert(loadstring(Change))()end
                        return getter(self)
                      end
                      ArmCopyObserver();a.apply(Incoming);assert(SnapshotCopies==2 and NS.U.equal(Incoming,Old))
                      local root=_G[RootName];assert(root.profiles.Destination.nested.value==3)
                      if Case=='defaults' or Case=='profile_defaults' then assert(root.profiles.Destination.late==17)
                      elseif Case=='children' or Case=='new_child' then assert(root.namespaces.new.profiles.Destination.late==17)
                      elseif Case=='child' or Case=='child_defaults' or Case=='child_profile' then assert(root.namespaces.child.profiles.Destination.late==17)end
                    ''')

    def test_errors_full_rollback_and_retry_preserve_native_error_identity(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local before=a.capture()
                  Incoming.profile.nested.value=86;Incoming.namespaces.child.childValue=97
                  local token={};local stamp=a.stamp;a.stamp=function()error(token)end
                  local ok,err=pcall(a.apply,Incoming);assert(not ok and rawequal(err,token))
                  assert(live.profile.nested.value==3 and Incoming.profile.nested.value==86)
                  a.stamp=stamp
                  if K~='private' then
                    local fail=function()error(token)end
                    ShadowUF.ProfilesChanged=fail;live.callbacks.Fire=fail
                    ok,err=pcall(a.apply,Incoming);assert(not ok and rawequal(err,token))
                    assert(live.profile.nested.value==86)
                  else a.apply(Incoming);assert(live.profile.nested.value==86)end
                  ShadowUF.ProfilesChanged=function()end;live.callbacks.Fire=function()end
                  a.apply(before)
                  assert(live.profile.nested.value==3 and T.roots[K].namespaces.child.profiles.Destination.childValue==8)
                  before.profile.nested.value=999;assert(live.profile.nested.value==3)
                  a.apply(Incoming)
                  assert(live.profile.nested.value==86 and T.roots[K].namespaces.child.profiles.Destination.childValue==97)
                ''')

    def test_empty_profile_without_children_and_unavailable_owner_keep_contract(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.v.globals().RootName = ROOTS[kind]
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local root=T.roots[K]
                  live.defaults={};live.children=nil;root.namespaces={}
                  local input={profile={},namespaces={}};local saved=NS.U.copy(input)
                  ArmCopyObserver();local result=a.apply(input);assert(SnapshotCopies==2)
                  assert(next(live.profile)==nil and result==(K=='private') and NS.U.equal(input,saved))
                  assert(a.apply(input)==false and a.apply(nil)==false)
                  local profile=live.profile;_G[RootName]=nil
                  assert(a.apply(input)==false and a.stamp(input)==nil and rawequal(profile,live.profile))
                ''')

    def test_profile_switch_errors_keep_original_token_and_allow_fresh_retry(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind, ready=False)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K];local switch=live.SetProfile
                  local input=a.capture();input.profile.nested.value=81;local saved=NS.U.copy(input)
                  local token={};live.SetProfile=function()error(token)end
                  local ok,err=pcall(a.apply,input);assert(not ok and rawequal(err,token))
                  assert(live.profileName=='Original' and live.profile.nested.value==3)
                  assert(T.roots[K].profiles.Destination.nested.value==81 and NS.U.equal(input,saved))
                  live.SetProfile=switch;ArmCopyObserver();a.apply(input)
                  assert(SnapshotCopies==2 and live.profileName=='Destination' and live.profile.nested.value==81)
                  assert(NS.U.equal(input,saved))
                ''')

    def test_reentrant_stamp_hooks_keep_inner_and_outer_preparations_separate(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm = runtime(kind)
                vm.run('''
                  local a=NS.adapters[K];local stamp=a.stamp;local entered=false
                  Incoming.profile.nested.value=11;local inner=NS.U.copy(Incoming);inner.profile.nested.value=22
                  a.stamp=function(value)
                    if not entered then entered=true;a.apply(inner)end
                    stamp(value)
                  end
                  a.apply(Incoming)
                  assert(T.lives[K].profile.nested.value==11 and Refreshes==(K=='private' and 0 or 2))
                  assert(Incoming.profile.nested.value==11 and inner.profile.nested.value==22)
                  a.stamp=stamp;ArmCopyObserver();a.apply(inner)
                  assert(SnapshotCopies==2 and T.lives[K].profile.nested.value==22)
                ''')

    def test_skada_data_owner_precedes_db_without_changing_the_other_owner(self):
        vm = runtime('skada')
        vm.run('''
          local a=NS.adapters.skada;local original=Skada.db
          Skada.data=original;Skada.db={profile={private=true}}
          Incoming.profile.nested.value=91;local saved=NS.U.copy(Incoming)
          ArmCopyObserver();a.apply(Incoming)
          assert(SnapshotCopies==2 and Skada.data.profile.nested.value==91)
          assert(NS.U.equal(Skada.db.profile,{private=true}) and NS.U.equal(Incoming,saved))
          Skada.data=nil;Skada.db=original;Incoming.profile.nested.value=92
          SnapshotCopies=0;a.apply(Incoming)
          assert(SnapshotCopies==2 and Skada.db.profile.nested.value==92)
        ''')

    def test_skada_transient_combat_capture_and_apply_semantics_remain_exact(self):
        vm = runtime('skada', ready=False)
        vm.run('''
          local a=NS.adapters.skada;local live=T.lives.skada
          assert(live.profile.inCombat==true)
          local before=a.capture();assert(before.profile.inCombat==nil and live.profile.inCombat==true)
          ArmCopyObserver();a.apply(before);assert(SnapshotCopies==2 and live.profile.inCombat==nil)
          local input=a.capture();input.profile.inCombat=true
          SnapshotCopies=0;TableCopies=0;a.apply(input)
          assert(SnapshotCopies==2 and live.profile.inCombat==true and input.profile.inCombat==true)
          assert(a.capture().profile.inCombat==nil and live.profile.inCombat==true)
        ''')


if __name__ == '__main__':
    unittest.main(verbosity=2)
