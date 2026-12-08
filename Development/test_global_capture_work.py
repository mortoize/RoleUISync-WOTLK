"""Portable owned-global capture/default/ownership regression."""
import unittest
from capture_work_fixture import VM

class OwnedGlobalProjectionTests(unittest.TestCase):
    def test_split_and_unsplit_capture_avoid_copying_the_already_owned_global(self):
        for split in [False, True]:
            with self.subTest(split=split):
                vm = VM()
                vm.v.globals().Split = split
                vm.run('''NS.splitElvGlobals=Split
                  local copy=NS.U.copy;GlobalCopies=0
                  NS.U.copy=function(value,seen)
                    if type(value)=='table' and rawget(value,'general') and rawget(value,'nameplates')then
                      GlobalCopies=GlobalCopies+1
                    end
                    return copy(value,seen)
                  end
                  Output=Split and NS.adapters.elvglobal.capture() or NS.adapters.elv.capture()
                  assert(Output.global.general.scale==1 and Output.global.general.defaulted=='global')
                  assert(Output.global.nameplates.filters.custom.enable==false)
                  Output.global.general.scale=.7
                  assert(ElvUI[1].global.general.scale==1)
                ''')
                self.assertEqual(vm.v.globals().GlobalCopies, 0)

    def test_external_global_stamp_keeps_input_and_native_value_ownership(self):
        vm = VM()
        vm.run('''local input={global={general={scale=.8},nameplates={filters={custom={}}}}}
          local saved=NS.U.copy(input)
          NS.adapters.elvglobal.stamp(input)
          assert(NS.U.equal(input,saved))
          assert(ElvDB.global.general.scale==.8 and ElvDB.global.general.defaulted=='global')
          assert(ElvDB.global.unitframe.enabled==true)
          assert(ElvDB.global.nameplates.filters.custom.enable==false)
          input.global.general.scale=.3
          assert(ElvDB.global.general.scale==.8)
          ElvDB.global.general.defaulted='native'
          assert(input.global.general.defaulted==nil)
        ''')

    def test_global_defaults_cleanup_and_selected_value_sanitization_stay_fresh(self):
        vm = VM()
        vm.run('''local global=ElvUI[1].global
          global.general.unsupported=function()end
          global.general.nested={zero=0,flag=false};global.general.nested.self=global.general.nested
          local first=NS.adapters.elvglobal.capture()
          assert(first.global.general.unsupported==nil and first.global.general.nested.self==nil)
          assert(first.global.general.nested.zero==0 and first.global.general.nested.flag==false)
          T.lives.elv.defaults=nil
          local second=NS.adapters.elvglobal.capture()
          assert(second.global.general.defaulted=='global' and second.global.unitframe.enabled==true)
          assert(global.general.defaulted==nil and global.nameplates.filters.custom.enable==nil)
          first.global.general.nested.zero=9
          assert(second.global.general.nested.zero==0 and global.general.nested.zero==0)
        ''')

if __name__=="__main__":unittest.main()
