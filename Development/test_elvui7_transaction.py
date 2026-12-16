"""Actual core AceDB, migration service, own adapters and transaction journal."""
from pathlib import Path
import os,sys,unittest
ROOT=Path(__file__).resolve().parents[1]
PEER=Path(os.environ['ELVUI7_CORE_PATH'])if os.environ.get('ELVUI7_CORE_PATH')else next(p for p in [ROOT.parent/'ElvUI',ROOT.parent/'_ElvUI7']if(p/'Development/test_migration_transaction.py').exists())
sys.path.insert(0,str(PEER/'Development'))
from test_migration_transaction import game,Lua51,LuaJIT
SOURCE=ROOT/'Source/Interface/AddOns/RoleUISync'

def ready(rt):
 v=game(rt);v.execute('''M:EnsureCurrent();SlashCmdList={};NS={Addons={capture=function()end,apply=function()end},Storage={intern=function(x)return x end},BindingSync={preflight=function()end},Retention={}}
   E.Mortoize.ProfileMigration=M
   function GetActiveTalentGroup()return 1 end
   function E:CopyTable(dest,src)dest=dest or{};for k,x in pairs(src)do dest[k]=M.copy(x)end;return dest end
 ''')
 for name in ['Util.lua','Adapters.lua','Core.lua','ElvUI7.lua']:
  v.execute((SOURCE/name).read_text('utf-8-sig'),'RoleUISync',v.globals().NS)
 v.execute('''
  NS.profile='Destination';NS.splitElvGlobals=true
  NS.U.log=function()end;NS.U.say=function()end
  local a=NS.adapters
  for _,id in ipairs({'addons','cvars','revisited','carbonite','raidcooldowns','raidhelper','auctions','raidfails','deathroll','grm','guilddkp','inspectdata','playeralias','gearlenslanguage','visualplan','suf','merfin','dbm','cell','skada','omen','mrt','wa','chat','frames','generalbindings','bindings'})do
   a[id]={capture=function()return nil end,apply=function()end}
  end
  function E:UpdateAll()end
  E.data:RegisterCallback('OnProfileChanged',function()
   E.db=E.data.profile;E.global=E.data.global
   E.global.unselectedEffect='native callback'
   E.db.callbackEffect=true
  end)
  Original=NS.U.copy({profiles=ElvDB.profiles,keys=ElvDB.profileKeys,global=ElvDB.global,private=ElvPrivateDB})
  ChildBefore=Child.keys.profile
 ''')
 return v

class ElvUI7Transaction(unittest.TestCase):
 def test_legacy_template_is_detached_and_family7_applies(self):
  for rt in [Lua51,LuaJIT]:
   v=ready(rt);v.execute('''
    local old=Input();old.profile.dbConverted=6.09;old.profile.actionbar.bar2.buttons=9
    local target={elv={profile=old.profile,namespaces={},uiFamily='elvui6'}}
    local original=NS.U.copy(target);local view=NS.stageElvUI7(target)
    assert(view.elv.profile.actionbar.bar5.buttons==9 and view.elv.uiFamily=='elvui7')
    assert(NS.U.equal(target,original))
    assert(NS.Core.transaction(target,'test',true))
    assert(E.data:GetCurrentProfile()=='Destination'and E.db.actionbar.bar5.buttons==9)
    assert(NS.U.equal(target,original))
   ''')
 def test_late_failure_restores_native_roots_profile_names_and_namespace(self):
  for rt in [Lua51,LuaJIT]:
   v=ready(rt);v.execute('''
    local incoming=NS.adapters.elv.capture();incoming.profile.general.fontSize=19
    NS.adapters.cvars.capture=function()return{original=true}end
    NS.adapters.chat.capture=function()return{original=true}end
    NS.adapters.chat.apply=function()error('late apply failure')end
    NS.adapters.chat.rollback=function()end
    local ok,why=NS.Core.transaction({elv=incoming,chat={changed=true}},'test',true)
    assert(not ok and why:find('late apply failure'))
    assert(E.data:GetCurrentProfile()=='Legacy'and Child.keys.profile==ChildBefore)
    assert(E.db==E.data.profile and E.private==E.charSettings.profile and E.global==E.data.global)
    assert(NS.U.equal(ElvDB.profiles,Original.profiles)and NS.U.equal(ElvDB.profileKeys,Original.keys))
    local function diff(a,b,path)
     if type(a)~=type(b)then return path..' types '..type(a)..'/'..type(b)end
     if type(a)~='table'then if a~=b then return path..' values '..tostring(a)..'/'..tostring(b)end;return end
     for k,x in pairs(a)do local d=diff(x,b[k],path..'.'..tostring(k));if d then return d end end
     for k,x in pairs(b)do if a[k]==nil then return path..'.'..tostring(k)..' missing'end end
    end
    assert(NS.U.equal(ElvDB.global,Original.global),diff(ElvDB.global,Original.global,'global'))
    assert(NS.U.equal(ElvPrivateDB,Original.private),diff(ElvPrivateDB,Original.private,'private'))
    assert(not NS.Core.busy and not NS.Core.recoveryUncertain,tostring(why))
   ''')
 def test_future_or_ambiguous_template_is_rejected_without_owner_writes(self):
  for rt in [Lua51,LuaJIT]:
   for family in ['elvui8',None]:
    v=ready(rt);v.globals().Family=family;v.execute('''
     local before=NS.U.copy(ElvDB)
     local ok,why=NS.Core.transaction({elv={uiFamily=Family,profile={},namespaces={}}},'test',true)
     assert(not ok and why and NS.U.equal(ElvDB,before)and E.data:GetCurrentProfile()=='Legacy')
    ''')

if __name__=='__main__':unittest.main()
