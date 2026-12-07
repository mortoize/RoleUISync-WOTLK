local _,NS=...
local U,C,S,WA=NS.U,NS.Core,NS.Storage,NS.WA
local P={}
NS.WAPositions=P
local HU={
 ["Close the WA/keybinding editor and leave combat first."]="Zárd be a WA-/billentyűszerkesztőt, és lépj ki a harcból.",
 ["Save WA positions on this role's master character and talent."]="A szerepkör WA-pozícióit a hozzá tartozó master karakterrel és talenttel mentheted.",
 ["WeakAuras is not loaded."]="A WeakAuras nincs betöltve.",["No selected WA positions to save."]="Nincs menthető pozíció a kiválasztott WA-csoportokban.",
 ["WA positions saved. Imports and automatic capture will not overwrite this recovery point."]="WA-pozíciók mentve. Ezt az import és az automatikus etalonfrissítés nem írja felül.",
 ["No matching aura names/UIDs and region types were found."]="Nem találtam egyező nevű/UID-jú és típusú aurát.",
 ["No protected WA position save yet. Save positions on the master first."]="Még nincs külön WA-pozíciómentés. Először mentsd el a pozíciókat a masterrel.",
 ["No WA position undo for this character and talent."]="Ennél a karakternél és talentnél nincs visszavonható WA-visszaállítás.",
 ["WA positions restored: %d matched, %d matched by name, %d skipped."]="WA-pozíciók visszaállítva: %d egyezés, ebből %d név szerint, %d kihagyva.",
}
local function message(text)
    local L=_G.RoleUISync_DocumentationLocale
    return L and L:Text(text,HU[text])or(U.database().settings.language=="hu"and(HU[text]or text)or text)
end
local function store()
    local db=U.database()
    db.waRecovery=db.waRecovery or {roles={},characters={}}
    db.waRecovery.roles=db.waRecovery.roles or {};db.waRecovery.characters=db.waRecovery.characters or {}
    return db.waRecovery
end
local function context()
    local role=U.role(nil,U.activeSpec())
    local mode=U.database().settings.modes.wa
    if role=="LOCAL"or mode=="OFF"then return "LOCAL"end
    return mode=="COMMON"and U.database().settings.commonSource or role
end
local function slot()
    local saved,role=store(),context()
    if role~="LOCAL"then return saved.roles,role,role end
    local key=U.key();saved.characters[key]=saved.characters[key]or {}
    return saved.characters[key],U.activeSpec(),role
end
function P.current()
    local entries,key,role=slot();return entries[key],role
end
function P.ensureRole(role,snapshot,source)
    if not snapshot or not next(snapshot.entries or {})then return end
    local saved=store()
    if not saved.roles[role]then saved.roles[role]={data=S.intern(snapshot),time=U.when(),source=U.copy(source)}end
end
function P.sourceChanged(role)
    store().roles[role]=nil
end
function P.cloneRecovery()
    local saved=store();local copy={roles={},characters={}}
    for role,entry in pairs(saved.roles)do copy.roles[role]=U.shallow(entry)end
    for character,entries in pairs(saved.characters)do
        copy.characters[character]={};for spec,entry in pairs(entries)do copy.characters[character][spec]=U.shallow(entry)end
    end
    if saved.undo then copy.undo=U.shallow(saved.undo)end
    return copy
end
function P.ensureCurrent(snapshot)
    if not snapshot or not next(snapshot.entries or {})then return end
    local entries,key,role=slot()
    if role=="LOCAL"and not entries[key]then entries[key]={data=S.intern(snapshot),time=U.when(),source={key=U.key(),spec=U.activeSpec()}}end
end
function P.bootstrap()
    for role,template in pairs(U.database().templates)do
        if not template.pending then P.ensureRole(role,template.data and template.data.wa,template.source)end
    end
    local state=U.character().states[U.activeSpec()]
    if state then P.ensureCurrent(state.wa)end
end
local function safe()
    return not U.combat()and not WA.editorOpen()and not NS.bindingsEditing()
        and not(WeakAuras and WeakAuras.IsLoginFinished and not WeakAuras.IsLoginFinished())
end
local function updateState(snapshot)
    local char=U.character();local spec=U.activeSpec()
    local state=U.shallow(char.states[spec] or {});state.wa=snapshot;char.states[spec]=S.intern(state)
end
local function publish(role,snapshot)
    local template=U.database().templates[role]
    if role~="LOCAL"and U.master(role,nil,U.activeSpec())and template and not template.pending and not template.locked then
        local replacement=U.shallow(template);replacement.data=U.shallow(template.data);replacement.data.wa=snapshot
        replacement.data=S.intern(replacement.data);replacement.revision=(template.revision or 0)+1;replacement.time=U.when()
        if NS.Retention then NS.Retention.remember(U.database(),role,template,replacement) end
        U.database().templates[role]=replacement
    end
end
function C.saveWAPositions()
    if not safe()then return false,message("Close the WA/keybinding editor and leave combat first.")end
    local entries,key,role=slot()
    if role~="LOCAL"and not U.master(role,nil,U.activeSpec())then return false,message("Save WA positions on this role's master character and talent.")end
    local template=U.database().templates[role]
    if role~="LOCAL" and template and template.locked then
        return false,U.database().settings.language=="hu" and "Előbb oldd fel a szerepkör etalonját; különben az új WA-pozíció nem publikálható." or "Unlock this role template first; otherwise the new WA positions cannot be published."
    end
    local snapshot=WA.capture()
    if not snapshot then return false,message("WeakAuras is not loaded.")end
    snapshot=WA.filter(WA.project(snapshot,role))
    if not next(snapshot.entries)then return false,message("No selected WA positions to save.")end
    snapshot=S.intern(snapshot)
    entries[key]={data=snapshot,time=U.when(),source={key=U.key(),spec=U.activeSpec()}}
    updateState(WA.capture());publish(role,snapshot)
    U.log("Protected WA positions saved: "..role)
    return true,message("WA positions saved. Imports and automatic capture will not overwrite this recovery point.")
end
-- Explicit scope change: never performed by automatic capture or import.
function C.saveAllWAPositions()
    if not safe() then return false,message("Close the WA/keybinding editor and leave combat first.") end
    local _,_,role=slot()
    if role=="LOCAL" or not U.master(role,nil,U.activeSpec()) then return false,message("Save WA positions on this role's master character and talent.") end
    local template=U.database().templates[role]
    if role~="LOCAL" and template and template.locked then
        return false,U.database().settings.language=="hu" and "Előbb oldd fel a szerepkör etalonját a RUIS áttekintésében, hogy minden WA pozíciója publikálható legyen." or "Unlock this role template in the RUIS overview first so all WA positions can be published."
    end
    local cfg=U.database().settings.wa;local previous=cfg.all
    cfg.all=true
    local ok,text=C.saveWAPositions()
    if not ok then cfg.all=previous;return false,text end
    return true,U.database().settings.language=="hu" and "Az összes WA pozíciója mentve és a szerepkör etalonjába publikálva. A korábbi csoportkijelölések megmaradtak; a triggerek/scriptek nem változtak."
        or "All WA positions saved and published to the role template. Previous root selections are retained; triggers/scripts are unchanged."
end
local function apply(snapshot,reason)
    local before=WA.capture()
    if not before then return false,message("WeakAuras is not loaded.")end
    local ok,count,stats=pcall(WA.apply,snapshot,false,{allowName=true,force=true})
    if not ok then
        local rolled=pcall(WA.apply,before,false,{force=true})
        if not rolled then C.needsReload=true end
        return false,"WA restore failed; previous data restored"..(rolled and ": "or "; /reload required: ")..tostring(count)
    end
    if stats.matched==0 then return false,message("No matching aura names/UIDs and region types were found.")end
    local restored=WA.capture();updateState(restored);publish(context(),WA.filter(restored))
    U.log(reason..": "..stats.matched.." auras")
    return true,string.format(message("WA positions restored: %d matched, %d matched by name, %d skipped."),stats.matched,stats.byName,stats.skipped),before
end
function C.restoreWAPositions()
    if not safe()then return false,message("Close the WA/keybinding editor and leave combat first.")end
    P.bootstrap()
    local saved=P.current()
    if not saved then return false,message("No protected WA position save yet. Save positions on the master first.")end
    local ok,message,before=apply(saved.data,"WA positions restored")
    if ok then store().undo={data=S.intern(before),key=U.key(),spec=U.activeSpec(),time=U.when()}end
    return ok,message
end
function C.undoWAPositions()
    if not safe()then return false,message("Close the WA/keybinding editor and leave combat first.")end
    local undo=store().undo
    if not undo or undo.key~=U.key()or undo.spec~=U.activeSpec()then return false,message("No WA position undo for this character and talent.")end
    local ok,message=apply(undo.data,"WA position restore undone")
    if ok then store().undo=nil end
    return ok,message
end
