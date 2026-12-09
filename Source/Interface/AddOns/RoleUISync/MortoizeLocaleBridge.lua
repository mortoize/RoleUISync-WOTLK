-- Original 3.3.5a locale and EC adapter. No collector locale mutation.
local ADDON,NS=...
local L=_G["RoleUISync_DocumentationLocale"]
local A=RoleUISync
if not A then return end
L.legacySelection=function()return RoleUISyncDB and RoleUISyncDB.settings and RoleUISyncDB.settings.language end
L.rootKey="roleUISync";L.helpKey="help"
L.standalone=true
L.title="|cff76b8e7Mortoize's|r |cffd7b56dRole UI Sync|r"
A.DocumentationLocale=L
local function text(en,hu,language)return L:Text(en,hu,language)end
local function branch()return L:Language()=="huHU"and"hu"or"en"end
local function open(first,second)return L:OpenHelp(first==A and second or first)end
A.OpenHelp=open
local function wrap(object,name)
 local old=object and object[name]
 if type(old)~="function"then return end
 object[name]=function(...)
  local function pack(...)return{n=select("#",...),...}end
  local result=pack(old(...));L:InstallOptions();return unpack(result,1,result.n)
 end
end
for _,name in ipairs({"InstallOptions","BuildOptions","InsertOptions","RebuildOptions","RegisterOptions"})do wrap(A,name)end
L:Start()
