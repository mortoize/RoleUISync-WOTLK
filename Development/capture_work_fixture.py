"""Actual archive/runtime bodies with explicit controlled Ace/native boundaries."""
from pathlib import Path
import os,zipfile
from lupa.lua51 import LuaRuntime,LuaError
HERE=Path(__file__).resolve().parent
def source(name):
    archive=os.environ.get('RUIS_TEST_ARCHIVE')
    if archive:
        with zipfile.ZipFile(archive)as z:return z.read('RoleUISync/'+name).decode('utf-8-sig')
    return (HERE.parent/'Source/Interface/AddOns/RoleUISync'/name).read_text(encoding='utf-8-sig')
UTIL=source('Util.lua');ADAPTERS=source('Adapters.lua')
KINDS=['elv','private','omen','skada','suf','merfin']
class VM:

    def __init__(self, source=ADAPTERS, util=UTIL):
        self.v = LuaRuntime(unpack_returned_tuples=True)
        self.v.execute("NS={Addons={capture=function()end,validate=function()end,apply=function()end}}\n          T={getters=0,logs={},roots={},lives={}};SlashCmdList={}\n          function UnitName()return 'Fixture'end;function GetRealmName()return 'Realm'end\n          function GetActiveTalentGroup()return 1 end\n          function UnitClass()return 'Warrior','WARRIOR'end\n          function date()return '2000-01-01 00:00:00'end\n        ")
        load = self.v.eval('function(s,n)return assert(loadstring(s,n))("RoleUISync",NS)end')
        load(util, '@Util.lua')
        self.v.execute("\n          NS.profile='Destination';NS.splitElvGlobals=true\n          function makeLive(kind)\n            local p={nested={value=3},items={potion={count=0}},flag=false,zero=0,inCombat=true}\n            local d={profile={nested={defaulted=4},items={['*']={enabled=true}},enabled=true},\n             global={general={defaulted='global'},unitframe={enabled=true}}}\n            local l={profile=p,defaults=d,profileName='Original',children={child={defaults={profile={childDefault=7}}}}}\n            function l:GetCurrentProfile()T.getters=T.getters+1;T.logs[#T.logs+1]='get-name';return self.profileName end\n            local childProfiles=setmetatable({},{__index=function(_,key)T.logs[#T.logs+1]='namespace:'..tostring(key);return {childValue=8}end})\n            local root={profiles={Original=p},profileKeys={},namespaces={child={profiles=childProfiles}}}\n            function l:SetProfile(name)self.profileName=name;self.profile=root.profiles[name]end\n            T.roots[kind]=root;T.lives[kind]=l;return l,root\n          end\n          local e,er=makeLive('elv');local private,pr=makeLive('private')\n          ElvUI={{data=e,charSettings=private,global={general={scale=1},nameplates={filters={custom={}}}},StyleFilterDefaults={enable=false}}}\n          ElvUI[1].UpdateAll=function()end\n          ElvDB=er;ElvPrivateDB=pr\n          local o,orr=makeLive('omen');Omen={db=o};Omen3DB=orr\n          local s,sr=makeLive('skada');Skada={db=s};SkadaDB=sr\n          local u,ur=makeLive('suf');ShadowUF={db=u,ProfilesChanged=function()end};ShadowedUFDB=ur\n          local m,mr=makeLive('merfin');MerfinPlusSaved=mr;Merfin={db=m}\n          function LibStub(name)assert(name=='AceAddon-3.0');return {GetAddon=function(_,n)assert(n=='MerfinPlus');return Merfin end}end\n          function ArmCopyObserver()\n           SnapshotCopies=0;TableCopies=0;local original=NS.U.copy\n           function NS.U.copy(value,seen)\n            if type(value)=='table'then\n             TableCopies=TableCopies+1\n             if rawget(value,'profile')~=nil and rawget(value,'namespaces')~=nil then SnapshotCopies=SnapshotCopies+1 end\n            end\n            return original(value,seen)\n           end\n          end\n        ")
        load(source, '@Adapters.lua')

    def run(self, s):
        try:
            return self.v.execute(s)
        except LuaError as e:
            if 'assertion failed!' in str(e):
                raise AssertionError(str(e)) from e
            raise
def run(setup,action=None):
    if action is None:
        action=setup
        setup="CopyCalls=0;EqualCalls=0;local c,e=NS.U.copy,NS.U.equal;function NS.U.copy(...)CopyCalls=CopyCalls+1;return c(...)end;function NS.U.equal(...)EqualCalls=EqualCalls+1;return e(...)end"
    vm=VM();vm.run(setup);vm.run(action);return vm
