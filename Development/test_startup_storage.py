"""Portable Lua 5.1 storage/bootstrap regressions; no client or private fixtures."""
from pathlib import Path
import os, unittest, zipfile
from lupa.lua51 import LuaRuntime

D = Path(__file__).resolve().parent
SRC = D.parent / 'Source/Interface/AddOns/RoleUISync'
def env():
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute('''
      NS={}; T={events={},clock=0}; SlashCmdList={}
      function UnitName()return "Portable"end
      function GetRealmName()return "Realm"end
      function debugprofilestop()T.clock=T.clock+0.125;return T.clock end
      function CreateFrame()return {RegisterEvent=function()end,
        SetScript=function(self,event,fn)T.events[event]=fn end}end
    ''')
    archive = os.environ.get('RUIS_TEST_ARCHIVE')
    for name in ['Util.lua', 'Storage.lua', 'Core.lua']:
        if archive:
            with zipfile.ZipFile(archive) as z: text=z.read('RoleUISync/'+name).decode('utf-8-sig')
        else: text=(SRC/name).read_text(encoding='utf-8-sig')
        lua.eval('function(s)return assert(loadstring(s))end')(text)('RoleUISync',lua.globals().NS)
    lua.execute('''
      NS.Characters={add=function()NS.U.character()end,discover=function()end}
      NS.WAPositions={bootstrap=function()T.recoveryReady=true end}
      function makeDatabase(count)
        local shared={bindings={keymap={W="MOVEFORWARD"}},wa={entries={
          aura={values={xOffset=23,yOffset=-17},identity={uid="portable"}}}}}
        local db={characters={},templates={DPS={data=shared}},waRecovery={undo={data=shared}},
          transferBackup={templates={DPS={data=shared}}},settings={enabled=false},masters={}}
        for i=1,count do db.characters["Alt"..i]={states={[1]=shared,[2]=shared},backups={{data=shared}},specs={}}end
        return db
      end
    ''')
    return lua

class StartupStorageTests(unittest.TestCase):
    def test_graph_bootstrap_does_not_intern_account_snapshots(self):
        l=env();l.execute('''
          RoleUISyncDB=NS.Storage.encode(makeDatabase(1000))
          NS.Storage.intern=function()error("account-wide intern during login")end
          NS.Core.bootstrap()
        ''')
        self.assertTrue(l.eval('T.recoveryReady and RoleUISyncDB.characters.Alt1.states[1]==RoleUISyncDB.characters.Alt1000.states[2]'))
        self.assertTrue(l.eval('RoleUISyncDB.waRecovery.undo.data==RoleUISyncDB.templates.DPS.data and NS.Core.bootstrapMS>=0'))
    def test_legacy_bootstrap_preserves_independent_values_without_prepare(self):
        l=env();l.execute('''
          RoleUISyncDB=makeDatabase(2)
          RoleUISyncDB.characters.Alt2.states[1]=NS.U.copy(RoleUISyncDB.characters.Alt1.states[1])
          before=NS.U.copy(RoleUISyncDB)
          NS.Storage.intern=function()error("optional compaction became mandatory")end
          NS.Core.bootstrap()
        ''')
        self.assertTrue(l.eval('NS.U.equal(before.characters.Alt2,RoleUISyncDB.characters.Alt2) and RoleUISyncDB.characters.Alt1.states[1]~=RoleUISyncDB.characters.Alt2.states[1]'))
    def test_capture_intern_and_roundtrip_without_preparing_loaded_graph(self):
        l=env();l.execute('''
          db=NS.Storage.decode(NS.Storage.encode(makeDatabase(2)))
          snapshot=NS.U.copy(db.templates.DPS.data)
          unchanged=NS.Storage.intern(snapshot,db.templates.DPS.data)
          snapshot.wa.entries.aura.values.xOffset=99
          changed=NS.Storage.intern(snapshot,db.templates.DPS.data)
          assert(unchanged==db.templates.DPS.data and changed~=unchanged)
          db.characters.Alt1.states[2]=changed
          wire=NS.Storage.encode(db)
        ''')
        other=env()
        # A fresh Lua VM receives only serialized data, never Python/Lua pointers.
        # Graph wire is shallow records; serialize each scalar/ref explicitly.
        def clone(value):
            if hasattr(value,'items'):return other.table_from({k:clone(v) for k,v in value.items()})
            return value
        other.globals().wire=clone(l.globals().wire)
        other.execute('db=NS.Storage.decode(wire)')
        self.assertTrue(other.eval('db.templates.DPS.data==db.waRecovery.undo.data and db.templates.DPS.data==db.transferBackup.templates.DPS.data'))
        self.assertEqual(99,other.eval('db.characters.Alt1.states[2].wa.entries.aura.values.xOffset'))
        self.assertEqual(23,other.eval('db.characters.Alt1.states[1].wa.entries.aura.values.xOffset'))
    def test_invalid_graph_and_cyclic_snapshot_are_rejected(self):
        l=env()
        for wire in ['{storage="Unknown",nodes={}}','{storage="RoleUISyncGraph1",root=1,nodes={{refs={bad=99}}}}','{storage="RoleUISyncGraph1",root=1,nodes={{values={bad={}}}}}']:
            with self.subTest(wire=wire):self.assertFalse(l.eval('pcall(NS.Storage.decode,'+wire+')')[0])
        l.execute('cycle={};cycle.self=cycle')
        self.assertFalse(l.eval('pcall(NS.Storage.intern,cycle)')[0])
    def test_explicit_legacy_prepare_remains_available(self):
        l=env();l.execute('''
          db=makeDatabase(2);db.characters.Alt2.states[1]=NS.U.copy(db.characters.Alt1.states[1])
          NS.Storage.prepare(db);NS.Storage.prepare(db)
        ''')
        self.assertTrue(l.eval('db.characters.Alt1.states[1]==db.characters.Alt2.states[1] and db.waRecovery.undo.data==db.templates.DPS.data'))

if __name__=='__main__':unittest.main(verbosity=2)
