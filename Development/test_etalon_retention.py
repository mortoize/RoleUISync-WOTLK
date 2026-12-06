"""ETALON history preserves current/LOCAL data and bounds each role independently."""
from pathlib import Path
import os,unittest,zipfile
from lupa.lua51 import LuaRuntime
SRC=Path(__file__).resolve().parents[1]/'Source/Interface/AddOns/RoleUISync'
def env():
    l=LuaRuntime(unpack_returned_tuples=True)
    l.execute('''NS={};SlashCmdList={};function UnitName()return "Owner"end
      function GetRealmName()return "Realm"end;function GetActiveTalentGroup()return 1 end
      function UnitClass()return "Death Knight","DEATHKNIGHT"end
      function date()return "2026-12-06"end
      function CreateFrame()return{RegisterEvent=function()end,SetScript=function()end}end''')
    for name in ['Util.lua','Storage.lua','Retention.lua','Core.lua']:
        archive=os.environ.get('RUIS_TEST_ARCHIVE')
        if archive:
            with zipfile.ZipFile(archive)as z:s=z.read('RoleUISync/'+name).decode('utf-8-sig')
        else:s=(SRC/name).read_text('utf-8-sig')
        l.eval('function(s,n)return assert(loadstring(s))("RoleUISync",n)end')(s,l.globals().NS)
    l.execute('''NS.modules={};NS.WA={editorOpen=function()return false end,project=function(v)return v end,filter=function(v)return v end}
      NS.bindingsEditing=function()return false end
      RoleUISyncDB={settings={},characters={},templates={},masters={DPS={key=NS.U.key(),spec=1}}}
      R=NS.Retention;C=NS.Core;U=NS.U;db=U.database();R.initialize(db)
      U.character().specs[1].role="DPS"
      function capture(n)return C.captureTemplate("DPS",{example={value=n}},true)end''')
    return l
class EtalonRetentionTests(unittest.TestCase):
    def test_malformed_history_entries_do_not_break_current_templates_or_migration(self):
        l=env();l.execute('''assert(capture(1));local current=db.templates.DPS
          db.templateHistory='broken';R.trim(db);assert(#db.templateHistory.DPS==0)
          db.templateHistory.DPS={false,{data='broken'},{data={example={value=9}},revision=5}}
          R.trim(db);assert(#db.templateHistory.DPS==1 and db.templateHistory.DPS[1].revision==5)
          db.characters.bad=false;db.retentionVersion=nil;R.initialize(db)
          assert(db.templates.DPS==current and current.data.example.value==1)''')
    def test_only_changed_templates_add_a_previous_version(self):
        l=env();l.execute('''assert(capture(1));assert(#db.templateHistory.DPS==0)
          assert(capture(1));assert(db.templates.DPS.revision==1)
          assert(capture(2));assert(#db.templateHistory.DPS==1 and db.templateHistory.DPS[1].data.example.value==1)
          assert(db.templates.DPS.data.example.value==2 and U.character().states[1].example.value==2)''')
    def test_one_and_five_previous_versions_are_bounded_independently_per_role(self):
        l=env();l.execute('''R.setLimit(1);for i=1,7 do assert(capture(i))end
          assert(#db.templateHistory.DPS==1 and db.templateHistory.DPS[1].data.example.value==6)
          R.setLimit(5);for i=8,15 do assert(capture(i))end
          assert(#db.templateHistory.DPS==5 and db.templateHistory.DPS[5].data.example.value==10)
          local old={data={example={value=20}},revision=1}
          R.remember(db,"HEALER",old,{data={example={value=21}}})
          assert(#db.templateHistory.HEALER==1 and #db.templateHistory.DPS==5)''')
    def test_migration_removes_automatic_backups_without_deleting_local_or_manual_data(self):
        l=env();l.execute('''db.retentionVersion=nil
          local state={example={value=77}};local mapping=db.masters.DPS
          db.characters.alt={states={[1]=state},backups={{reason="Login",data=state},{reason="Manual apply",data=state},{reason="Talent change",data=state}}}
          db.waRecovery={value=123};R.initialize(db)
          assert(#db.characters.alt.backups==1 and db.characters.alt.backups[1].reason=="Manual apply")
          assert(db.characters.alt.states[1]==state and db.masters.DPS==mapping and db.waRecovery.value==123)
          R.initialize(db);assert(#db.characters.alt.backups==1)''')
    def test_apply_does_not_create_new_persistent_character_backups(self):
        l=env();l.execute('''local c=U.character();C.backup({example={value=1}},"Login")
          C.backup({example={value=2}},"Manual apply");assert(#c.backups==0)''')
    def test_restore_creates_a_new_revision_and_respects_locked_source(self):
        l=env();l.execute('''assert(capture(1));assert(capture(2));assert(R.restore("DPS",1))
          assert(db.templates.DPS.data.example.value==1 and db.templates.DPS.revision==3)
          assert(db.templateHistory.DPS[1].data.example.value==2)
          db.templates.DPS.locked=true;assert(not R.restore("DPS",1))
          assert(db.templates.DPS.revision==3)''')
    def test_invalid_limits_normalize_and_snapshot_sharing_survives_roundtrip(self):
        l=env();l.execute('''assert(R.setLimit(0)==1 and R.setLimit(99)==5 and R.setLimit(0/0)==3)
          assert(capture(1));local first=db.templates.DPS.data;assert(capture(2))
          assert(db.templateHistory.DPS[1].data==first)
          local restored=NS.Storage.decode(NS.Storage.encode(db))
          assert(restored.templateHistory.DPS[1].data.example.value==1 and restored.templates.DPS.data.example.value==2)''')
if __name__=='__main__':unittest.main()
