"""Concrete witnesses that required freshness/default passes cannot be elided."""
import unittest,os
from unittest.mock import patch
from preference_chain_fixture import VM
from test_elv_preparation_work import runtime as elv_runtime


class PreferenceFreshnessWorkTests(unittest.TestCase):
    def test_availability_capture_rejects_in_place_invalid_data_before_language_guard(self):
        v=VM();v.run("""
          local selection=L.Selection;local reads=0;local guards=0;local sound=m.db.sound
          L.Selection=function(self)reads=reads+1;if reads==1 then m.db.healerMana.width=700 end;return selection(self)end
          L.canChange=function()guards=guards+1;return true end
          local ok,why=pcall(A.raidcooldowns.apply,Incoming)
          assert(not ok and tostring(why):find('healerMana.width',1,true)and guards==0)
          assert(m.db.healerMana.width==700 and m.db.sound==sound)
          m.db.healerMana.width=Initial.layout.settings.healerMana.width
          assert(A.raidcooldowns.apply(Incoming)and m.db.healerMana.width==500 and guards==2)
        """)

    def test_before_capture_observes_late_owned_native_field(self):
        v=VM();v.run("""
          Incoming=U.copy(Initial);local selection=L.Selection;local reads=0
          L.Selection=function(self)
            reads=reads+1;if reads==2 then m.db.commandPanel.hidden=m.db.commandPanel.hidden or {};m.db.commandPanel.hidden.late=true end
            return selection(self)
          end
          assert(A.raidcooldowns.apply(Incoming))
          assert(m.db.commandPanel.hidden.late==nil and P.equal(A.raidcooldowns.capture(),Initial))
        """)

    def test_elv_second_normalization_observes_in_place_child_defaults(self):
        for split in (True,False):
            with self.subTest(split=split):
                selected=os.environ.get('RUIS_CHAIN_TEST_SOURCE')
                with patch.dict(os.environ,{'RUIS_PREPARED_TEST_SOURCE':selected}if selected else{}):v=elv_runtime(split=split)
                v.run("""
                  local live=T.lives.elv;local get=live.GetCurrentProfile;local calls=0
                  local defaults=live.children.child.defaults.profile;Incoming.profile.nested.value=41
                  live.GetCurrentProfile=function(self)
                    calls=calls+1;if calls==3 then defaults.lateDefault=23 end;return get(self)
                  end
                  ArmCopyObserver();NS.adapters.elv.apply(Incoming)
                  assert(defaults==live.children.child.defaults.profile and SnapshotCopies==1)
                  assert(T.roots.elv.namespaces.child.profiles.Destination.lateDefault==23)
                  assert(Incoming.namespaces.child.lateDefault==nil)
                """)


if __name__=='__main__':unittest.main(verbosity=2)
