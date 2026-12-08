"""WA traversal stack work must preserve geometry identity and cycle defenses."""
import unittest
from capture_work_fixture import VM,source


def game():
    vm=VM()
    vm.v.eval('function(s)return assert(loadstring(s,"@WeakAuras.lua"))("RoleUISync",NS)end')(source('WeakAuras.lua'))
    vm.run('''WeakAurasSaved={displays={}};Added={}
      WeakAuras={Add=function(item,force)assert(force==true);Added[#Added+1]=item.id end}
      function aura(id,parent)
        local item={id=id,uid='uid-'..id,regionType='icon',xOffset=0,parent=parent,triggers={identity=id}}
        WeakAurasSaved.displays[id]=item;return item
      end
      function observe()
        SeenTables={};TopReturns=0;Visits=0
        debug.sethook(function(event)
          local info=debug.getinfo(2,'S')
          if info.source~='@WeakAuras.lua'then return end
          local name,seen=debug.getlocal(2,2);local name3,level=debug.getlocal(2,3)
          if name~='seen' or name3~='level'then return end
          if event=='call'then assert(type(seen)=='table');SeenTables[seen]=true;Visits=Visits+1
          elseif event=='return'and level==0 then assert(next(seen)==nil);TopReturns=TopReturns+1 end
        end,'cr')
      end
      function stopObserve()
        debug.sethook();UniqueSeen=0;for _ in pairs(SeenTables)do UniqueSeen=UniqueSeen+1 end
      end
    ''')
    return vm


class WACycleWorkTests(unittest.TestCase):
    def test_many_auras_share_one_clean_stack_keep_triggers_and_refresh_parents_first(self):
        vm=game();vm.run('''
          local triggers={};for i=1,512 do local a=aura('A'..i,i>1 and 'A1' or nil);triggers[a.id]=a.triggers end
          local s=NS.WA.capture();for _,e in pairs(s.entries)do e.values.xOffset=7 end
          observe();Changed,Stats=NS.WA.apply(s);stopObserve()
          assert(Changed==512 and Stats.matched==512 and Stats.skipped==0 and #Added==512 and Added[1]=='A1')
          for id,a in pairs(WeakAurasSaved.displays)do assert(a.xOffset==7 and rawequal(a.triggers,triggers[id]))end
          assert(TopReturns==512 and Visits>=512)
        ''')
        self.assertEqual(1,vm.v.globals().UniqueSeen)

    def test_cycles_and_invalid_anchor_identity_cannot_poison_independent_geometry(self):
        vm=game();vm.run('''
          aura('A','B');aura('B','A');aura('Safe');local self=aura('Self')
          self.anchorFrameType='SELECTFRAME';self.anchorFrameFrame='WeakAuras:Self'
          aura('X');aura('Y','X');aura('Missing');local d1=aura('Duplicate1');local d2=aura('Duplicate2');d2.uid=d1.uid
          local s=NS.WA.capture();for _,e in pairs(s.entries)do e.values.xOffset=9 end
          s.entries.X.values.anchorFrameType='SELECTFRAME';s.entries.X.values.anchorFrameFrame='WeakAuras:Y';s.entries.X.anchorIdentityV1={id='Y',uid='uid-Y',regionType='icon',parent='X'}
          s.entries.Missing.values.anchorFrameType='SELECTFRAME';s.entries.Missing.values.anchorFrameFrame='WeakAuras:Deleted';s.entries.Missing.anchorIdentityV1={id='Deleted',uid='deleted',regionType='icon',parent=false}
          Changed,Stats=NS.WA.apply(s,true)
          assert(Changed==2 and Stats.matched==2 and Stats.skipped==7 and Stats.anchorSkipped==5 and #Added==0)
          assert(WeakAurasSaved.displays.Safe.xOffset==9 and WeakAurasSaved.displays.Self.xOffset==9)
          for _,id in ipairs({'A','B','X','Y','Missing','Duplicate1','Duplicate2'})do assert(WeakAurasSaved.displays[id].xOffset==0)end
        ''')

    def test_128_and_129_parent_edges_keep_exact_depth_boundary_and_empty_plan(self):
        for edges,changed,skipped in [(128,1,0),(129,0,1)]:
            with self.subTest(edges=edges):
                vm=game();vm.v.globals().Edges=edges
                vm.run('''
                  for i=0,Edges do aura('N'..i,i<Edges and 'N'..(i+1)or nil)end
                  local all=NS.WA.capture();local s={entries={N0=all.entries.N0}};s.entries.N0.values.xOffset=4
                  Changed,Stats=NS.WA.apply(s,true)
                ''')
                self.assertEqual(changed,vm.v.globals().Changed)
                self.assertEqual(skipped,vm.v.globals().Stats.anchorSkipped)
        vm=game();vm.run("observe();local changed,stats=NS.WA.apply({entries={}},true);stopObserve();assert(changed==0 and stats.matched==0 and UniqueSeen==0 and Visits==0)")

    def test_error_identity_fresh_apply_reentry_and_forced_refresh_keep_isolated_state(self):
        vm=game();vm.run('''
          local a=aura('Outer');local inner=aura('Inner');local s=NS.WA.capture();s.entries.Outer.values.xOffset=8;s.entries.Inner=nil
          local marker={};setmetatable(a,{__index=function(_,k)if k=='parent'then error(marker,0)end end})
          local ok,e=pcall(NS.WA.apply,s,true);assert(not ok and e==marker and a.xOffset==0)
          local reentered=false;local active=false
          setmetatable(a,{__index=function(_,k)if k=='parent'and not active and not reentered then
            active=true;reentered=true;local n,stats=NS.WA.apply({entries={Inner={id='Inner',uid=inner.uid,regionType='icon',values={xOffset=3}}}},true)
            assert(n==1 and stats.matched==1);active=false
          end end})
          local n,stats=NS.WA.apply(s,true);assert(n==1 and stats.matched==1 and reentered and a.xOffset==8 and inner.xOffset==3)
          setmetatable(a,nil);local unchanged=NS.WA.capture();local forced=NS.WA.apply(unchanged,false,{force=true})
          assert(forced==2 and #Added==2)
        ''')


if __name__=='__main__':unittest.main(verbosity=2)
