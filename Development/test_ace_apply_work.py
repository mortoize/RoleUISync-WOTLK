"""Portable regressions for the internal Ace comparison projection only."""
import unittest
from capture_work_fixture import VM, KINDS


SETUP = '''
local a=NS.adapters[K];local live=T.lives[K]
a.apply(a.capture());Incoming=a.capture();Old=NS.U.copy(Incoming)
Refreshes=0
ElvUI[1].UpdateAll=function()Refreshes=Refreshes+1 end
ShadowUF.ProfilesChanged=function()Refreshes=Refreshes+1 end
live.callbacks={Fire=function(_,event,db,name)
 assert(event=='OnProfileChanged' and rawequal(db,live) and name=='Destination')
 Refreshes=Refreshes+1
end}
'''


def ready(kind):
    vm = VM()
    vm.v.globals().K = kind
    vm.run(SETUP)
    return vm


class AceApplyWorkTests(unittest.TestCase):
    def test_six_ace_applies_do_not_clone_the_discarded_live_profile(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = ready(kind)
                vm.run('''
                  local profile=T.lives[K].profile;local copy=NS.U.copy
                  DiscardedCopies=0
                  NS.U.copy=function(value,seen)
                    if rawequal(value,profile) then DiscardedCopies=DiscardedCopies+1 end
                    return copy(value,seen)
                  end
                  NS.adapters[K].apply(Incoming)
                  assert(NS.U.equal(Incoming,Old))
                  assert(T.lives[K].profile.nested.value==3)
                  assert(T.lives[K].profile.items.potion.enabled==true)
                ''')
                self.assertEqual(vm.v.globals().DiscardedCopies, 0)

    def test_unchanged_changed_namespace_and_forced_refresh_keep_exact_effects(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = ready(kind)
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K]
                  local result=a.apply(Incoming)
                  assert(Refreshes==0 and result==false)
                  Incoming.profile.nested.value=99
                  result=a.apply(Incoming)
                  assert(live.profile.nested.value==99)
                  assert(Refreshes==(K=='private' and 0 or 1))
                  assert(result==(K=='private'))
                  Refreshes=0;Incoming=a.capture();Incoming.namespaces.child.childValue=77
                  result=a.apply(Incoming)
                  assert(T.roots[K].namespaces.child.profiles.Destination.childValue==77)
                  assert(Refreshes==(K=='private' and 0 or 1))
                  assert(result==(K=='private'))
                  Refreshes=0;Incoming=a.capture();NS.forceRefresh=true
                  result=a.apply(Incoming)
                  assert(Refreshes==(K=='private' and 0 or 1))
                  assert(result==(K=='private'))
                ''')

    def test_switch_and_dualspec_disable_keep_native_order_and_input_ownership(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = VM()
                vm.v.globals().K = kind
                vm.run('''
                  local a=NS.adapters[K];local live=T.lives[K]
                  local input=a.capture();input.profile.nested.value=55
                  local saved=NS.U.copy(input);local calls={}
                  local set=live.SetProfile
                  live.IsDualSpecEnabled=function()calls[#calls+1]='check';return true end
                  live.SetDualSpecEnabled=function(_,enabled)
                    assert(enabled==false);calls[#calls+1]='disable'
                  end
                  live.SetProfile=function(self,name)
                    assert(name=='Destination');calls[#calls+1]='switch'
                    assert(T.roots[K].profiles[name].nested.value==55)
                    return set(self,name)
                  end
                  a.apply(input)
                  assert(table.concat(calls,',')=='check,disable,switch')
                  assert(NS.U.character().previousDualSpec[K]==true)
                  assert(live.profileName=='Destination' and live.profile.nested.value==55)
                  assert(NS.U.equal(input,saved))
                ''')

    def test_defaults_namespace_removal_and_unsplit_globals_are_preserved(self):
        vm = ready('elv')
        vm.run('''
          local a=NS.adapters.elv;local live=T.lives.elv
          T.roots.elv.namespaces.child.profiles.Destination.childDefault=nil
          a.apply(Incoming)
          assert(Refreshes==0)
          assert(T.roots.elv.namespaces.child.profiles.Destination.childDefault==7)
          NS.splitElvGlobals=false
          Incoming=a.capture();Incoming.global.general.scale=.8
          Incoming.global.nameplates.filters.custom.enable=true
          Incoming.namespaces.child=nil
          -- Deleted child keeps its namespace, but its old explicit values clear;
          -- still-registered child defaults are reintroduced by effective().
          T.roots.elv.namespaces.old={profiles={Destination={stale=9}}}
          a.apply(Incoming)
          assert(ElvUI[1].global.general.scale==.8)
          assert(ElvUI[1].global.general.defaulted=='global')
          assert(ElvUI[1].global.nameplates.filters.custom.enable==true)
          assert(T.roots.elv.namespaces.child.profiles.Destination.childDefault==7)
          assert(T.roots.elv.namespaces.child.profiles.Destination.childValue==nil)
          assert(next(T.roots.elv.namespaces.old.profiles.Destination)==nil)
          Refreshes=0;Incoming=a.capture();a.apply(Incoming)
          assert(Refreshes==0)
          a.capture();live.defaults=nil;live.children.child.defaults=nil
          Incoming=a.capture();Incoming.profile.nested.defaulted=nil
          Incoming.namespaces.child.childDefault=nil
          a.apply(Incoming)
          assert(live.profile.nested.defaulted==4)
          assert(T.roots.elv.namespaces.child.profiles.Destination.childDefault==7)
        ''')

    def test_replaced_public_capture_is_still_invoked_once(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = ready(kind)
                vm.run('''
                  local a=NS.adapters[K];local original=a.capture;local calls=0
                  a.capture=function(...)
                    assert(select('#',...)==0);calls=calls+1
                    local out=original();out.namespaces.child.childValue=987
                    return out
                  end
                  a.apply(Incoming)
                  assert(calls==1)
                  assert(Refreshes==(K=='private' and 0 or 1))
                  assert(NS.U.equal(Incoming,Old))
                ''')

    def test_full_capture_and_apply_rollback_still_isolate_complete_profiles(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = ready(kind)
                vm.run('''
                  local a=NS.adapters[K];local before=a.capture()
                  assert(before.profile.nested.value==3 and before.profile.items.potion.enabled==true)
                  local target=NS.U.copy(before);target.profile.nested.value=99
                  target.namespaces.child.childValue=77
                  local saved=NS.U.copy(target);a.apply(target)
                  assert(NS.U.equal(target,saved))
                  assert(T.lives[K].profile.nested.value==99)
                  if a.rollback then a.rollback(before)else a.apply(before)end
                  assert(T.lives[K].profile.nested.value==3)
                  assert(T.roots[K].namespaces.child.profiles.Destination.childValue==8)
                  before.profile.nested.value=123
                  assert(T.lives[K].profile.nested.value==3)
                ''')

    def test_unavailable_inputs_and_native_error_identity_are_preserved(self):
        for kind in KINDS:
            with self.subTest(kind=kind):
                vm = ready(kind)
                vm.run('''
                  local a=NS.adapters[K]
                  assert(a.apply(nil)==false)
                  assert(NS.U.equal(Incoming,Old) and Refreshes==0)
                  if K~='private' then
                    local token={};local fail=function()error(token)end
                    ElvUI[1].UpdateAll=fail;ShadowUF.ProfilesChanged=fail
                    T.lives[K].callbacks.Fire=fail
                    Incoming.profile.nested.value=88
                    local ok,err=pcall(a.apply,Incoming)
                    assert(not ok and rawequal(err,token))
                    assert(Incoming.profile.nested.value==88)
                  end
                ''')
        for kind, change in [('elv','ElvDB=nil'),('private','ElvPrivateDB=nil'),
                             ('omen','Omen=nil'),('skada','Skada=nil'),
                             ('suf','ShadowUF=nil'),('merfin','Merfin=nil')]:
            with self.subTest(unavailable=kind):
                vm = ready(kind)
                vm.run(change + ';assert(NS.adapters[K].apply(Incoming)==false and Refreshes==0)')


if __name__ == '__main__':
    unittest.main()
