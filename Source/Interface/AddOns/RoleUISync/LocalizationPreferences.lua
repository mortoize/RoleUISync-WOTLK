local _,NS=...
local P,U=NS.preferences,NS.U
local preparation=NS.preferencePreparation
local names={raidcooldowns="Mortoizes_RaidCooldowns",auctions="Mortoizes_Auctions",revisited="ElvUI_CarboniteRevisited",raidfails="Mortoizes_RaidFails",deathroll="DeathRollMate",inspectdata="ElvUI_InspectData",playeralias="ElvUI_PlayerAlias",gearlenslanguage="ElvUI_GearLens",grm="ElvUI_GRM",guilddkp="ElvUI_GuildDKP",raidhelper="Mortoizes_RaidHelper"}
local supported={auto=true,enUS=true,huHU=true,deDE=true,frFR=true,esES=true,esMX=true,ruRU=true,koKR=true,zhCN=true,zhTW=true}
for id,addon in pairs(names)do
 local adapter=NS.adapters[id]
 if adapter then
  local validate,capture,apply=adapter.validate,adapter.capture,adapter.apply
  local function locale()return _G[addon.."_DocumentationLocale"]or addon=="ElvUI_PlayerAlias"and ElvUI and ElvUI[1].PlayerAlias and ElvUI[1].PlayerAlias.Locale end
  adapter.validate=function(snapshot)
   local desired=validate(snapshot)
   if snapshot.interfaceLanguage~=nil then
    if not supported[snapshot.interfaceLanguage]then error("Unsupported interface language")end
    desired.interfaceLanguage=snapshot.interfaceLanguage
   end
   return desired
  end
  adapter.capture=function()
   local value=capture();local L=locale()
   if value and L then value.interfaceLanguage=L.Selection and L:Selection()or L.getSelection and L.getSelection()or"auto"end
   return value
  end
  local prepared=preparation and preparation.enabled(id)
  local innerApply=prepared and preparation.bind(adapter,apply) or apply
  adapter.apply=function(snapshot)
   local desired=adapter.validate(snapshot);local L=locale();local selection=desired.interfaceLanguage
   local current=L and(L.Selection and L:Selection()or L.getSelection and L.getSelection())
   local available=capture()
   local change=available and L and selection and selection~=current
   if change and U.combat()then error("Leave combat before applying addon preferences.")end
   if change and L.canChange and not L.canChange()then error("Finish the active addon operation before changing language.")end
   if change and adapter.canApply then adapter.canApply()end
   local changed=innerApply(snapshot)
   if change then
    if L.SetSelection then L:SetSelection(selection)
    elseif L.setSelection then L.setSelection(selection)end
    changed=true
   end
   return changed
  end
  if prepared then preparation.seal(adapter,id) end
 end
end
NS.preferencePreparation=nil
