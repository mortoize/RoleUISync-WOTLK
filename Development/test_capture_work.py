"""Portable work/ownership regressions against actual installer runtime."""
import unittest
from capture_work_fixture import VM,run,UTIL,ADAPTERS,KINDS

class OwnedCaptureTests(unittest.TestCase):

    def test_six_ace_captures_expand_defaults_without_a_second_owned_snapshot_copy(self):
        for kind in KINDS:
            b = run('ArmCopyObserver()', f"Result=NS.adapters.{kind}.capture()\n              assert(Result.profile.nested.value==3 and Result.profile.nested.defaulted==4)\n              assert(Result.profile.items.potion.enabled==true and Result.profile.items.potion.count==0)\n              assert(Result.profile.flag==false and Result.profile.zero==0 and Result.profile.enabled==true)\n              assert(Result.namespaces.child.childValue==8 and Result.namespaces.child.childDefault==7 and Result.profileName=='Original')\n              assert(T.getters==1)\n            ")
            self.assertEqual(b.v.globals().SnapshotCopies, 0)
            b.run('assert(Result.profile.inCombat==' + ('nil' if kind == 'skada' else 'true') + ')')

    def test_capture_isolates_live_profiles_defaults_and_namespace_results(self):
        source = ADAPTERS
        vm = VM(source)
        vm.run('local a=NS.adapters.elv;local live=T.lives.elv\n              local profile=live.profile;local defaults=live.defaults\n              local result=a.capture();result.profile.nested.value=99;result.profile.items.potion.enabled=false\n              result.namespaces.child.childValue=50;result.namespaces.child.childDefault=100\n              assert(profile.nested.value==3 and profile.nested.defaulted==nil and profile.items.potion.enabled==nil)\n              assert(defaults.profile.nested.defaulted==4 and live.children.child.defaults.profile.childDefault==7)\n              local again=a.capture();assert(again.profile.nested.value==3 and again.namespaces.child.childValue==8)\n            ')

    def test_unavailable_and_invalid_live_profiles_do_no_copy_work(self):
        for kind in KINDS:
            for value in ['nil', 'false', '7', 'function()end']:
                source = ADAPTERS
                vm = VM(source)
                vm.run(f'T.lives.{kind}.profile={value};ArmCopyObserver()\n                      assert(NS.adapters.{kind}.capture()==nil and TableCopies==0 and SnapshotCopies==0 and T.getters==0)')
        for kind, change in [('elv', 'ElvUI=nil'), ('private', 'ElvUI[1].charSettings=nil'), ('omen', 'Omen=nil'), ('skada', 'Skada=nil'), ('suf', 'ShadowUF=nil'), ('merfin', 'Merfin=nil')]:
            source = ADAPTERS
            vm = VM(source)
            vm.run(change + f';ArmCopyObserver()\n                  assert(NS.adapters.{kind}.capture()==nil and TableCopies==0 and T.getters==0)')

    def test_unusual_profile_names_and_namespace_keys_retain_original_sanitization(self):
        for change in ['T.lives.elv.profileName=function()end', 'T.lives.elv.profileName={nested={value=1}}', 'local n={};n.self=n;T.lives.elv.profileName=n', 'T.roots.elv.namespaces[function()end]={profiles={Original={unexpected=2}}}']:
            b = run(change + ';ArmCopyObserver()', 'Result=NS.adapters.elv.capture()')
            self.assertEqual(b.v.globals().SnapshotCopies, 1)
            b.run("""local name=T.lives.elv.profileName
              if type(name)=='function'then assert(Result.profileName==nil)
              elseif type(name)=='table'then
                assert(not rawequal(Result.profileName,name)and Result.profileName.self==nil)
                if name.nested then assert(Result.profileName.nested.value==1)end
              end
              for key in pairs(Result.namespaces)do assert(type(key)=='string'or type(key)=='number')end
            """)
        for name in [None, False, 0, '', 'Árvíztűrő']:
            results = []
            source = ADAPTERS
            vm = VM(source)
            vm.v.globals().T.lives.elv.profileName = name
            vm.run('ArmCopyObserver();Result=NS.adapters.elv.capture();assert(Result.profileName==T.lives.elv.profileName)')
            results.append(vm)
            self.assertEqual(results[0].v.globals().SnapshotCopies, 0)

    def test_late_default_cleanup_and_getter_order_stay_compatible(self):
        b = run('', "First=NS.adapters.elv.capture();T.lives.elv.defaults=nil\n          Result=NS.adapters.elv.capture()\n          assert(Result.profile.nested.defaulted==4 and Result.namespaces.child.childDefault==7)\n          assert(T.getters==2 and #T.logs==6 and T.logs[1]=='get-name'and T.logs[2]=='namespace:Original'and T.logs[3]=='namespace:Original')\n        ")

    def test_global_projection_and_style_defaults_remain_independent(self):
        b = run('NS.splitElvGlobals=false', "Result=NS.adapters.elv.capture()\n          assert(Result.global.general.scale==1 and Result.global.general.defaulted=='global')\n          assert(Result.global.unitframe.enabled==true and Result.global.nameplates.filters.custom.enable==false)\n          Result.global.general.scale=3;assert(ElvUI[1].global.general.scale==1)\n        ")

    def test_apply_stamp_and_elv_rollback_do_not_mutate_caller_snapshots(self):
        for kind in KINDS:
            b = run('', f'local a=NS.adapters.{kind};local u=NS.U\n              local before=a.capture();local incoming=u.copy(before);incoming.profile.nested.value=99\n              local saved=u.copy(incoming);a.apply(incoming)\n              assert(u.equal(incoming,saved)and T.lives.{kind}.profile.nested.value==99)\n              a.stamp(incoming);assert(u.equal(incoming,saved))\n              if a.rollback then a.rollback(before)else a.apply(before)end\n              assert(T.lives.{kind}.profile.nested.value==3)\n              Result=a.capture();Input=incoming\n            ')

if __name__=="__main__":unittest.main()
