-- Generated help index. Body strings are in the optional documentation addon.
local L=_G["RoleUISync_DocumentationLocale"]
L.guide={order={"installation","overview","reference-1","reference-2","reference-3","localization"},locales={}}
L.guideDataAddon="RoleUISync_Documentation"
L.guideState="not-ready"
function L:EnsureGuide()
 if self.guideDataReady then self.guideState="ready";return true end
 if self.guideState=="loading"or self.guideState=="error"then return false end
 if InCombatLockdown and InCombatLockdown()then return false end
 self.guideState="loading"
 local ok,reason
 if LoadAddOn then
  local success,value,err=pcall(LoadAddOn,self.guideDataAddon)
  ok=success and value;reason=success and err or value
 end
 if ok and self.guideDataReady then self.guideState="ready";self.guideError=nil;return true end
 self.guideState="error";self.guideError=tostring(reason or"MISSING");return false
end
local function page(code,id,title)
 return setmetatable({title=title},{__index=function(t,key)
  if key~="text"then return end
  if not L:EnsureGuide()then
   return (L.TextID and L:TextID("HELP")or"Help")..": "..L.guideDataAddon.." ("..tostring(L.guideError or"combat")..")"
  end
  local selected=L.guideBodies[code]or{}
  local value=selected[id]or(L.guideBodies.enUS or{})[id]or""
  rawset(t,"text",value);return value
 end})
end
L.guide.locales["enUS"]={
 ["installation"]=page("enUS","installation","Installation and updates"),
 ["overview"]=page("enUS","overview","Overview"),
 ["reference-1"]=page("enUS","reference-1","Install and update"),
 ["reference-2"]=page("enUS","reference-2","Source and validation"),
 ["reference-3"]=page("enUS","reference-3","License and credits"),
 ["localization"]=page("enUS","localization","Languages and the EC guide"),
}
L.guide.locales["huHU"]={
 ["installation"]=page("huHU","installation","Telepítés és frissítés"),
 ["overview"]=page("huHU","overview","Áttekintés"),
 ["reference-1"]=page("huHU","reference-1","Telepítés és frissítés"),
 ["reference-2"]=page("huHU","reference-2","Forrás és érvényesítés"),
 ["reference-3"]=page("huHU","reference-3","Jogosítványt és jóváírást"),
 ["localization"]=page("huHU","localization","Nyelvek és az EC súgó"),
}
L.guide.locales["deDE"]={
 ["installation"]=page("deDE","installation","Installation und Aktualisierungen"),
 ["overview"]=page("deDE","overview","Übersicht"),
 ["reference-1"]=page("deDE","reference-1","Installieren und Update"),
 ["reference-2"]=page("deDE","reference-2","Quelle und Validierung"),
 ["reference-3"]=page("deDE","reference-3","Lizenz und Credits"),
 ["localization"]=page("deDE","localization","Sprachen und der EG-Leitfaden"),
}
L.guide.locales["frFR"]={
 ["installation"]=page("frFR","installation","Installation et mises à jour"),
 ["overview"]=page("frFR","overview","Aperçu général"),
 ["reference-1"]=page("frFR","reference-1","Installer et mettre à jour"),
 ["reference-2"]=page("frFR","reference-2","Source et validation"),
 ["reference-3"]=page("frFR","reference-3","Licence et crédits"),
 ["localization"]=page("frFR","localization","Les langues et le guide de la CE"),
}
L.guide.locales["esES"]={
 ["installation"]=page("esES","installation","Instalación y actualizaciones"),
 ["overview"]=page("esES","overview","Sinopsis"),
 ["reference-1"]=page("esES","reference-1","Instalar y actualizar"),
 ["reference-2"]=page("esES","reference-2","Fuente y validación"),
 ["reference-3"]=page("esES","reference-3","Licencia y créditos"),
 ["localization"]=page("esES","localization","Idiomas y guía de la CE"),
}
L.guide.locales["esMX"]={
 ["installation"]=page("esMX","installation","Instalación y actualizaciones"),
 ["overview"]=page("esMX","overview","Sinopsis"),
 ["reference-1"]=page("esMX","reference-1","Instalar y actualizar"),
 ["reference-2"]=page("esMX","reference-2","Fuente y validación"),
 ["reference-3"]=page("esMX","reference-3","Licencia y créditos"),
 ["localization"]=page("esMX","localization","Idiomas y guía de la CE"),
}
L.guide.locales["ruRU"]={
 ["installation"]=page("ruRU","installation","Установка и обновления"),
 ["overview"]=page("ruRU","overview","Обзор"),
 ["reference-1"]=page("ruRU","reference-1","Установка и обновление"),
 ["reference-2"]=page("ruRU","reference-2","Источник и подтверждение"),
 ["reference-3"]=page("ruRU","reference-3","Лицензия и кредиты"),
 ["localization"]=page("ruRU","localization","Языки и руководство ЕС"),
}
L.guide.locales["koKR"]={
 ["installation"]=page("koKR","installation","설치 및 업데이트"),
 ["overview"]=page("koKR","overview","- 연혁"),
 ["reference-1"]=page("koKR","reference-1","설치 및 업데이트"),
 ["reference-2"]=page("koKR","reference-2","소스 및 검증"),
 ["reference-3"]=page("koKR","reference-3","라이센스 및 크레딧"),
 ["localization"]=page("koKR","localization","언어 및 EC 가이드"),
}
L.guide.locales["zhCN"]={
 ["installation"]=page("zhCN","installation","安装和更新"),
 ["overview"]=page("zhCN","overview","概览"),
 ["reference-1"]=page("zhCN","reference-1","安装和更新"),
 ["reference-2"]=page("zhCN","reference-2","来源和验证"),
 ["reference-3"]=page("zhCN","reference-3","许可证和信贷"),
 ["localization"]=page("zhCN","localization","语文和欧共体指南"),
}
L.guide.locales["zhTW"]={
 ["installation"]=page("zhTW","installation","安裝和更新"),
 ["overview"]=page("zhTW","overview","概覽"),
 ["reference-1"]=page("zhTW","reference-1","安裝和更新"),
 ["reference-2"]=page("zhTW","reference-2","來源和驗證"),
 ["reference-3"]=page("zhTW","reference-3","許可證和信貸"),
 ["localization"]=page("zhTW","localization","語文和歐共體指南"),
}
