"""Second Ace normalization freshness; actual adapter with explicit native host."""
import unittest
from test_omen_preparation_work import runtime

KINDS = ('omen', 'private', 'skada', 'suf', 'merfin')
ARM = r"""
  local getter=live.GetCurrentProfile;Mutated=false
  live.GetCurrentProfile=function(self)
    if not Mutated and debug.getinfo(2,'f').func==a.apply then
      Mutated=true;assert(loadstring(Change))()
    end
    return getter(self)
  end
"""

class AceDefaultsFreshnessWorkTests(unittest.TestCase):
    def test_second_stamp_sees_in_place_parent_namespace_and_wildcard_defaults_before_switch(self):
        cases = {
            'parent': ('live.defaults.profile.late=17', 'target.late==17'),
            'nested': ('live.defaults.profile.nested.late=19', 'target.nested.late==19'),
            'namespace': ('live.children.child.defaults.profile.late=23', 'child.late==23'),
            'wildcard': ("live.defaults.profile.items['*'].late=false", 'target.items.potion.late==false'),
            'double_wildcard': ("live.defaults.profile.items['**']={late=0}", 'target.items.potion.late==0'),
        }
        for kind in KINDS:
            for case, (change, expected) in cases.items():
                with self.subTest(adapter=kind, defaults=case):
                    vm=runtime(kind,ready=False)
                    vm.v.globals().Change=change
                    vm.v.globals().Expected=expected
                    vm.run(r"""
                      local a=NS.adapters[K];live=T.lives[K];local root=T.roots[K]
                      local input=a.capture();input.profile.nested.value=41;local saved=NS.U.copy(input)
                      local parentDefaults=live.defaults.profile;local childDefaults=live.children.child.defaults.profile
                      local switch=live.SetProfile;local observed=0
                      live.SetProfile=function(self,name)
                        local target=root.profiles[name];local child=root.namespaces.child.profiles[name]
                        assert(assert(loadstring('local target,child=...;return '..Expected))(target,child))
                        assert(target.nested.value==41 and child.childValue==8)
                        observed=observed+1;return switch(self,name)
                      end
                    """+ARM+r"""
                      local result=a.apply(input)
                      assert(Mutated and observed==1 and result==(K=='private'))
                      assert(rawequal(parentDefaults,live.defaults.profile))
                      assert(rawequal(childDefaults,live.children.child.defaults.profile))
                      assert(NS.U.equal(input,saved))
                      assert(root.profileKeys[NS.U.key()]=='Destination')
                    """)

    def test_second_copy_sanitizes_removed_nonpersistable_default_fields(self):
        for kind in KINDS:
            for case in ('function','invalid_key'):
                with self.subTest(adapter=kind, value=case):
                    vm=runtime(kind,ready=False);vm.v.globals().Case=case
                    vm.v.globals().Change="live.defaults.profile.transient=nil;live.defaults.profile[KeyObject]=nil"
                    vm.run(r"""
                      local a=NS.adapters[K];live=T.lives[K];local root=T.roots[K]
                      local input=a.capture();input.profile.nested.value=41;local saved=NS.U.copy(input)
                      KeyObject={}
                      if Case=='function'then live.defaults.profile.transient=function()end
                      else live.defaults.profile[KeyObject]=7 end
                      local switch=live.SetProfile;local observed=0
                      live.SetProfile=function(self,name)
                        local target=root.profiles[name]
                        assert(target.transient==nil and target[KeyObject]==nil)
                        for key in pairs(target)do assert(type(key)=='string'or type(key)=='number')end
                        observed=observed+1;return switch(self,name)
                      end
                    """+ARM+r"""
                      a.apply(input);assert(Mutated and observed==1 and NS.U.equal(input,saved))
                    """)

    def test_second_normalization_does_not_mutate_first_apply_snapshot(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm=runtime(kind);vm.v.globals().Change='live.defaults.profile.late=17;live.children.child.defaults.profile.late=23'
                vm.run(r"""
                  local a=NS.adapters[K];live=T.lives[K];local root=T.roots[K]
                  Incoming.profile.nested.value=41;local saved=NS.U.copy(Incoming)
                  local replace=NS.U.replace;local writes={}
                  NS.U.replace=function(target,source)
                    if rawequal(target,live.profile)then writes[#writes+1]={late=source.late,value=source.nested.value}end
                    return replace(target,source)
                  end
                """+ARM+r"""
                  a.apply(Incoming)
                  assert(Mutated and #writes==2 and writes[1].late==17 and writes[2].late==nil)
                  assert(writes[1].value==41 and writes[2].value==41)
                  assert(live.profile.late==nil and root.namespaces.child.profiles.Destination.late==23)
                  assert(NS.U.equal(Incoming,saved))
                """)

    def test_noop_and_force_keep_late_namespace_defaults_and_refresh_contract(self):
        for kind in KINDS:
            for forced in (False,True):
                with self.subTest(adapter=kind, forced=forced):
                    vm=runtime(kind);vm.v.globals().Forced=forced
                    vm.v.globals().Change='live.children.child.defaults.profile.late=23'
                    vm.run(r"""
                      local a=NS.adapters[K];live=T.lives[K];local root=T.roots[K]
                      local input=a.capture();local saved=NS.U.copy(input);local refreshes=0
                      live.callbacks.Fire=function()refreshes=refreshes+1 end
                      ShadowUF.ProfilesChanged=function()refreshes=refreshes+1 end
                      NS.forceRefresh=Forced
                    """+ARM+r"""
                      local result=a.apply(input)
                      assert(Mutated and root.namespaces.child.profiles.Destination.late==23)
                      assert(refreshes==((Forced and K~='private')and 1 or 0))
                      assert(result==(Forced and K=='private')and NS.U.equal(input,saved))
                    """)

    def test_second_normalization_error_keeps_token_input_and_allows_retry(self):
        for kind in KINDS:
            with self.subTest(adapter=kind):
                vm=runtime(kind,ready=False)
                vm.v.globals().Change='live.children.child.defaults.profile.late=23;Armed=true'
                vm.run(r"""
                  local a=NS.adapters[K];live=T.lives[K];local root=T.roots[K]
                  local input=a.capture();input.profile.nested.value=41;local saved=NS.U.copy(input)
                  local fill=NS.U.fillDefaults;local token={};Armed=false
                  NS.U.fillDefaults=function(target,defaults)
                    if Armed then error(token)end;return fill(target,defaults)
                  end
                """+ARM+r"""
                  local ok,err=pcall(a.apply,input)
                  assert(Mutated and not ok and rawequal(err,token))
                  assert(root.profiles.Destination==nil and live.profileName=='Original')
                  assert(NS.U.equal(input,saved))
                  NS.U.fillDefaults=fill;Armed=false
                  a.apply(input)
                  assert(live.profileName=='Destination'and live.profile.nested.value==41)
                  assert(root.namespaces.child.profiles.Destination.late==23 and NS.U.equal(input,saved))
                """)

if __name__=='__main__':
    unittest.main(verbosity=2)
