local _,NS=...
local U,C=NS.U,NS.Core
local function service()
 local e=ElvUI and ElvUI[1]
 return e,e and e.Mortoize and e.Mortoize.ProfileMigration
end
local function family(value,m)
 if not value then return end
 if value.uiFamily=='elvui6'or value.uiFamily=='elvui7'then return value.uiFamily end
 if value.uiFamily~=nil then error('Unknown ElvUI source family; original template retained.')end
 return value.profile and m:Family(value.profile)
end
-- Derive an apply view. Original templates, states, etalons and recovery
-- records stay in their captured family and are never rewritten by conversion.
function NS.stageElvUI7(target)
 local e,m=service()
 if not(target.elv or target.private or target.elvglobal or target.bindings)then return target end
 if not(target.elv or target.private or target.elvglobal)then
  local binding=target.bindings;local scoped=binding.uiFamily~=nil and binding.uiFamily~='elvui7'
  for command in pairs(binding.commands or{})do
   if command:match('^ELVUIBAR6BUTTON')or command:match('^EXTRABAR')or command:match('^CLICK ElvUI_Bar')then scoped=true;break end
  end
  if not scoped then return target end
 end
 if not m then
  if e then error('This package requires the Mortoize ElvUI7 migration service.')end
  return target
 end
 local f=family(target.elv,m)
 if target.elv and not f then error('ElvUI template family is unknown; select a recorded source template.')end
 local b=target.bindings
 if b then
  local bf=b.uiFamily
  if not bf then
   for cmd in pairs(b.commands or{})do if cmd:match('^ELVUIBAR6BUTTON')or cmd:match('^EXTRABAR')then bf='elvui6';break end end
  end
  if not bf then bf=f end
  if not bf then error('Action binding source family is unknown; original snapshot retained.')end
  if f and f~=bf then error('Profile and binding families differ.')end
  f=f or bf
 end
 f=f or family(target.private,m)or(target.elvglobal and target.elvglobal.uiFamily)
 if f~='elvui6'and f~='elvui7'then error('Private/global source family is unknown; original snapshot retained.')end
 local global=target.elvglobal and target.elvglobal.global or target.elv and target.elv.global
 local out=U.shallow(target)
 local staged=m:Stage({schema=1,family=f,scopeFamilies={private=family(target.private,m),global=target.elvglobal and target.elvglobal.uiFamily},
  profile=target.elv and target.elv.profile,private=target.private and target.private.profile,global=global,bindings=b,
  selected={profile=target.elv~=nil,private=target.private~=nil,global=global~=nil,bindings=b~=nil}})
 if target.elv then out.elv=U.shallow(target.elv);out.elv.profile=staged.profile;out.elv.uiFamily='elvui7';if target.elv.global then out.elv.global=staged.global end end
 if target.private then out.private=U.shallow(target.private);out.private.profile=staged.private;out.private.uiFamily='elvui7'end
 if target.elvglobal then out.elvglobal={global=staged.global,uiFamily='elvui7'}end
 if b then out.bindings=staged.bindings;out.bindings.uiFamily='elvui7'end
 return out
end
local function ownerJournal(e)
 if not e then return end
 local journal={}
 for _,entry in ipairs({{'ElvDB',e.data},{'ElvPrivateDB',e.charSettings}})do
  local name,live=entry[1],entry[2]
  if type(_G[name])=='table'and live then
   local dual=live.IsDualSpecEnabled and live:IsDualSpecEnabled()
   journal[#journal+1]={name=name,root=_G[name],before=U.copy(_G[name]),live=live,
    profile=live.GetCurrentProfile and live:GetCurrentProfile(),dual=dual}
  end
 end
 return journal
end
local function restoreOwners(journal,e,m)
 for i=#journal,1,-1 do
  local item=journal[i];_G[item.name]=item.root;m:Replace(item.root,item.before)
  local live=item.live
  if item.profile and live.SetProfile then live:SetProfile(item.profile)end
  -- SetProfile callbacks can write saved scopes after the first restore.
  -- Reapply the journal before reconnecting AceDB's lazy live views.
  m:Replace(item.root,item.before)
  -- AceDB initializes these lazily. Re-enter it after replacing saved scopes,
  -- retaining its callbacks/default factories and namespace ownership.
  if getmetatable(live)then
   rawset(live,'profile',nil);local profile=live.profile
   rawset(live,'global',nil)
   if item.before.global~=nil or live.defaults and live.defaults.global then local global=live.global end
  end
  if item.dual~=nil and live.SetDualSpecEnabled then live:SetDualSpecEnabled(item.dual)end
  for _,child in pairs(live.children or{})do if getmetatable(child)then rawset(child,'profile',nil);local profile=child.profile end end
 end
 e.db=e.data and e.data.profile or e.db;e.global=e.data and e.data.global or e.global
 e.private=e.charSettings and e.charSettings.profile or e.private
 if e.UpdateAll then e:UpdateAll(true)end
end
local transaction=C.transaction
function C.transaction(target,reason,noBackup)
 local ok,view=pcall(NS.stageElvUI7,target)
 if not ok then return false,tostring(view)end
 -- Complete binding preflight happens in the original transaction before
 -- any adapter writes. Journal native roots as well as adapter snapshots:
 -- SetProfile/DBConvert callbacks may touch otherwise unselected scopes.
 local e,m=service();local journal=(target.elv or target.private or target.elvglobal)and ownerJournal(e)
 local worked,result,problem=pcall(transaction,view,reason,noBackup)
 if worked and result then return result,problem end
 if journal and m then
  local restored,why=pcall(restoreOwners,journal,e,m)
  if not restored then C.needsReload=true;C.recoveryUncertain=true;return false,tostring(worked and problem or result)..'; owner restore incomplete: '..tostring(why)end
 end
 C.busy=false
 return false,worked and problem or tostring(result)
end
