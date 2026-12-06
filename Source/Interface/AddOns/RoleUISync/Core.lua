local addonName,NS=...
local U,A,S=NS.U,NS.adapters,NS.Storage
local C={status="Ready",modules={},initialized=false,busy=false}
NS.Core=C
local frame=CreateFrame("Frame")
local order={"addons","cvars","private","elv","elvglobal","revisited","carbonite","raidcooldowns","raidhelper","auctions","raidfails","deathroll","grm","guilddkp","inspectdata","playeralias","gearlenslanguage","visualplan","suf","merfin","dbm","cell","skada","omen","mrt","wa","chat","frames","generalbindings","bindings"}
local function safe()
    return not U.combat() and not NS.WA.editorOpen() and not NS.bindingsEditing()
        and not (WeakAuras and WeakAuras.IsLoginFinished and not WeakAuras.IsLoginFinished())
end
function C.refresh() if NS.UI and NS.UI.Refresh then NS.UI.Refresh() end end
local function runScheduled(_, elapsed)
    C.wait = C.wait - elapsed
    if C.wait > 0 then return end
    if not safe() then C.wait = 0.25; return end
    local reason = C.pending
    C.pending = nil
    frame:SetScript("OnUpdate", nil)
    C.transition(reason)
end
function C.schedule(reason, delay)
    C.pending = reason
    C.wait = delay or 0
    frame:SetScript("OnUpdate", runScheduled)
end
function C.read()
    local out,errors={},{}
    for _,name in ipairs(order) do
        local adapter=A[name]
        local monitor=_G.MortoizeStabilityMonitor
        local phase=monitor and monitor.running and monitor:Begin("RUIS.capture."..name)
        local ok,value=pcall(adapter.capture)
        if phase then monitor:Finish(phase) end
        C.modules[name]=ok and (value and "available" or "not loaded") or tostring(value)
        if not ok then errors[#errors+1]=name..": "..tostring(value) else out[name]=value end
    end
    return out,errors
end
local function cleanState(value)
    local out=U.shallow(value)
    if out.dbm then out.dbm=U.shallow(out.dbm);out.dbm.dual=false end
    return out
end
function C.backup(snapshot,reason)
    -- Transaction rollback already owns the live pre-apply snapshot. New full
    -- character backups are redundant; ETALON revisions have their own history.
    if NS.Retention then return end
    local char=U.character()
    local last=char.backups[1]
    if last and last.spec==U.spec() and U.equal(last.data,snapshot) then return end
    table.insert(char.backups,1,{time=U.when(),reason=reason,spec=U.spec(),data=S.intern(snapshot)})
    while #char.backups>3 do table.remove(char.backups) end
end
function C.captureTemplate(role,data,manual)
    local db=U.database()
    if not safe() then return false,"Close the editor and leave combat first." end
    if not U.master(role) then return false,"This character and talent are not this template's source." end
    local old=db.templates[role]
    if old and old.locked then return false,"The source template is locked." end
    if not data then
        local errors;data,errors=C.read()
        if #errors>0 then return false,table.concat(errors,"; ") end
    end
    -- Masters restore their character/talent state, not their published template.
    -- A manual capture must update both or the next login restores the old source UI.
    local ownState=manual and cleanState(data)
    data=cleanState(data)
    if data.elv and data.elv.profile then
        data.elv=U.shallow(data.elv);data.elv.profile=U.shallow(data.elv.profile);data.elv.profile.gearLens=nil;data.elv.profile.carboniteRevisited=nil
    end
    for _,name in ipairs({"bindings","generalbindings"}) do
        if data[name] then data[name]=U.shallow(data[name]);data[name].keymap=nil;data[name].bindingSet=nil end
    end
    -- Keep unavailable modules for followers that still use them.
    if old then for name,value in pairs(old.data or {}) do if data[name]==nil then data[name]=value end end end
    if old and not old.pending and not manual and role~=db.settings.commonSource then
        for _,def in ipairs(NS.modules) do
            if db.settings.modes[def.id]=="COMMON" and old.data[def.id] then data[def.id]=old.data[def.id] end
        end
    end
    if data.wa then data.wa=NS.WA.filter(NS.WA.project(data.wa,role)) end
    if NS.WAPositions then NS.WAPositions.ensureRole(role,old and not old.pending and old.data.wa or data.wa,old and old.source or {key=U.key(),spec=U.spec()})end
    if not old or old.pending or not U.equal(old.data,data) then
        local _,class=UnitClass("player")
        local replacement={data=S.intern(data),revision=(old and old.revision or 0)+1,time=U.when(),
            source={key=U.key(),spec=U.spec(),class=class},locked=false}
        if NS.Retention then NS.Retention.remember(db,role,old,replacement) end
        db.templates[role]=replacement
        U.log(role.." template #"..db.templates[role].revision.." captured")
    end
    if manual then
        local char=U.character();local spec=U.spec()
        char.states[spec]=S.intern(ownState,char.states[spec])
        U.say("Template saved: "..role.." #"..db.templates[role].revision..". /reload or logout writes it to disk.")
    end
    return true
end
function C.saveCurrent()
    if C.busy or not safe() then return false, "Close the editor and leave combat first." end
    local spec = U.activeSpec()
    NS.contextSpec = spec
    local data, errors = C.read()
    NS.contextSpec = nil
    if #errors > 0 then return false, table.concat(errors, "; ") end
    local char = U.character()
    char.states[spec] = S.intern(cleanState(data), char.states[spec])
    if NS.WAPositions then NS.WAPositions.ensureCurrent(data.wa) end
    return true, "Current UI saved. /reload or logout writes it to disk."
end
local function mergeWA(base,source)
    local out=U.shallow(base or {entries={},count=0});out.entries=U.shallow(out.entries)
    local ids={};for id,entry in pairs(out.entries) do if entry.uid then ids[entry.uid]=id end end
    -- Replace by UID so a renamed aura never leaves two contradictory entries.
    for id,entry in pairs(source.entries or {}) do
        if entry.uid and ids[entry.uid] then out.entries[ids[entry.uid]]=nil end
        out.entries[id]=entry
        if entry.uid then ids[entry.uid]=id end
    end
    out.count=0;for _ in pairs(out.entries) do out.count=out.count+1 end;return out
end
function C.overlay(name,current,source)
    if name=="wa" then return mergeWA(current,source) end
    local out=source
    if name=="bindings" then out=U.shallow(source);out.keymap=current and current.keymap end
    return out
end
function C.resolve(base,role)
    local db=U.database();local out=U.shallow(base)
    -- Activation is opt-in even when restoring an old character's own UI automatically.
    if db.settings.modes.addons=="OFF" then out.addons=nil end
    if role=="LOCAL" then return out end
    for _,def in ipairs(NS.modules) do
        local mode=db.settings.modes[def.id]
        local sourceRole=mode=="COMMON" and db.settings.commonSource or role
        local template=db.templates[sourceRole]
        local own=U.master(sourceRole) and not (template and template.imported and template.locked)
        if mode=="COMMON" and C.restoreCommonFromRole==sourceRole then own=false end
        if mode~="OFF" and not own and template and not template.pending and template.data[def.id] then
            out[def.id]=C.overlay(def.id,out[def.id],template.data[def.id])
        end
    end
    return out
end
function C.missingTemplateModules(role)
    local db=U.database();local missing={}
    if role=='LOCAL' then return missing end
    for _,def in ipairs(NS.modules) do
        local mode=db.settings.modes[def.id]
        local sourceRole=mode=='COMMON' and db.settings.commonSource or role
        local template=db.templates[sourceRole]
        if mode~='OFF' and not U.master(sourceRole) and C.modules[def.id]=='available' and
            template and not template.pending and not template.data[def.id] then missing[#missing+1]=def.label end
    end
    return missing
end
function C.transaction(target,reason,noBackup)
    NS.BindingSync.last=nil
    if target.bindings or target.generalbindings then
        local valid,problem=pcall(NS.BindingSync.preflight,target.bindings,target.generalbindings)
        if not valid then return false,tostring(problem) end
    end
    local before,errors=C.read()
    if #errors>0 then return false,table.concat(errors,"; ") end
    if not noBackup then C.backup(before,reason) end
    local touched,reload={},false
    C.busy=true
    for _,name in ipairs(order) do
        -- Both modules own the same native key space. Apply/save them once,
        -- after the other adapters, with conflicts checked before any writes.
        if name~="generalbindings" and (target[name] or name=="bindings" and target.generalbindings) then
            touched[#touched+1]=name
            NS.forceRefresh=C.stagedModules and C.stagedModules[name]
            local ok,result
            local monitor=_G.MortoizeStabilityMonitor
            local phase=monitor and monitor.running and monitor:Begin("RUIS.apply."..name)
            if name=="bindings" then ok,result=pcall(A.bindings.apply,target.bindings,nil,target.generalbindings)
            else ok,result=pcall(A[name].apply,target[name]) end
            if phase then monitor:Finish(phase) end
            NS.forceRefresh=nil
            if not ok then
                local rollbackErrors={}
                for i=#touched,1,-1 do
                    local rollbackName=touched[i]
                    if before[rollbackName] then
                        local savedProfile=NS.profile
                        NS.profile=before[rollbackName].profileName or savedProfile
                        local restored,problem
                        if rollbackName=="bindings" then
                            restored,problem=pcall(A.bindings.rollback or A.bindings.apply,before.bindings,before.generalbindings)
                        else restored,problem=pcall(A[rollbackName].rollback or A[rollbackName].apply,before[rollbackName]) end
                        NS.profile=savedProfile
                        if not restored then rollbackErrors[#rollbackErrors+1]=rollbackName..": "..tostring(problem) end
                    end
                end
                C.busy=false
                local problem=name..": "..tostring(result)
                if #rollbackErrors>0 then problem=problem.."; restore: "..table.concat(rollbackErrors,"; ");C.needsReload=true end
                U.log("Apply failed / previous settings restored: "..problem)
                return false,problem
            end
            if result==true then reload=true end
        end
    end
    C.busy=false
    C.needsReload=C.needsReload or reload
    C.stagedModules=nil
    return true
end
local function recordTalents()
    local char=U.character();local _,class=UnitClass("player");char.class=class;char.lastSeen=U.when()
    for spec=1,2 do
        local parts,best,name={},-1,nil
        if GetTalentTabInfo then
            for tab=1,3 do
                local ok,tree,icon,points=pcall(GetTalentTabInfo,tab,false,false,spec)
                if ok then
                    points=tonumber(points) or 0;parts[#parts+1]=points
                    if points>best then best,name=points,tree end
                end
            end
        end
        local signature=table.concat(parts,"/")
        local info=char.specs[spec]
        if info.signature and info.signature~=signature then info.respecced=true end
        info.signature,info.tree=signature,name
    end
end
function C.transition(reason)
    if C.busy or not safe() then return false end
    local db = U.database()
    if (reason == "Login" or reason == "Talent change") and not db.settings.enabled then return false end
    local spec = U.activeSpec()
    NS.contextSpec = spec
    NS.profile = U.profile(nil, spec)
    recordTalents()
    local char = U.character()
    local role = U.role(nil, spec)
    local target = C.resolve(char.states[spec] or {}, role)
    local ok, problem = true, nil
    if next(target) then ok, problem = C.transaction(target, reason or "Apply") end
    if ok then
        C.spec,C.role,C.bound=spec,role,true
        C.status=role=="LOCAL" and "Own UI" or (db.templates[role] and not db.templates[role].pending and role.." template active" or "No "..role.." template yet; current UI kept")
        local bindingStatus=NS.BindingSync.status(db.settings.language)
        if bindingStatus then C.status=C.status.." · "..bindingStatus end
        local missing=C.missingTemplateModules(role)
        if #missing>0 then
            C.status=C.status..(db.settings.language=='hu' and ' · Hiányzó etalonmodul; ments a masteren: ' or ' · Missing template module; capture on source: ')..table.concat(missing,', ')
        end
        RoleUISyncCharDB=RoleUISyncCharDB or {};RoleUISyncCharDB.lastSpec=spec
        C.pending=nil
        C.restoreCommonFromRole=nil
    else C.pending=nil;C.status="Apply failed: "..tostring(problem);U.say(C.status) end
    NS.contextSpec=nil
    C.refresh()
    return ok,problem
end
function C.setMaster(role,key,spec)
    if role~="DPS" and role~="HEALER" then return false,"Unknown role." end
    spec=tonumber(spec);if spec~=1 and spec~=2 then return false,"Choose talent 1 or 2." end
    local db=U.database()
    key=U.normalizeKey(key)
    for other,source in pairs(db.masters) do
        if other~=role and source.key==key and source.spec==spec then return false,"One talent can be the source of only one role." end
    end
    local char=U.character(key)
    if char.excluded then return false,"Enable this character before selecting it as a source." end
    if not NS.Characters.add(key) then return false,"Name - Realm" end
    local previous=db.masters[role]
    if NS.WAPositions and(not previous or previous.key~=key or previous.spec~=spec)then NS.WAPositions.sourceChanged(role)end
    db.masters[role]={key=key,spec=spec};char.specs[spec].role=role
    local old=db.templates[role]
    if old then old.pending=true;old.locked=false end
    C.refresh();return true
end
function C.setRole(key,spec,role)
    if role~="DPS" and role~="HEALER" and role~="LOCAL" then return false,"Unknown role." end
    key=U.normalizeKey(key)
    local char=NS.Characters.add(key)
    if not char then return false,"Name - Realm" end
    char.specs[spec].role=role
    C.refresh();return true
end
function C.exclude(key,value)
    key=U.normalizeKey(key)
    U.character(key).excluded=not not value
    C.refresh()
end
function C.setCommonSource(role)
    if role~="DPS" and role~="HEALER" then return false,"Unknown role." end
    U.database().settings.commonSource = role
    C.restoreCommonFromRole = role
    C.refresh()
    return true
end
function C.restore(index)
    if not safe() then return false,"Close the editor and leave combat first." end
    local char=U.character();local backup=char.backups[index or 1]
    if not backup then return false,"No recovery point." end
    if backup.spec~=U.activeSpec() then return false,"Switch to talent "..backup.spec.." first." end
    local data=U.copy(backup.data)
    char.specs[backup.spec].role="LOCAL"
    local db=U.database()
    for role,source in pairs(db.masters) do
        if source.key==U.key() and source.spec==backup.spec and db.templates[role] then db.templates[role].locked=true end
    end
    NS.contextSpec=backup.spec;NS.profile=U.profile(nil,backup.spec)
    local ok,problem=C.transaction(data,"Before restore")
    if ok then char.states[backup.spec]=S.intern(cleanState(data));C.role="LOCAL";C.bound=true;C.spec=backup.spec;C.status="Recovery point restored; this talent now uses Own UI" end
    NS.contextSpec=nil;C.refresh();return ok,problem
end
local function migrate()
    local db=U.database()
    if db.legacyChecked then return end
    db.legacyChecked=true
    local legacy=_G.MortoizeUISyncDB
    if type(legacy)~="table" or not legacy.snapshot or not legacy.capturedBy then return end
    if db.templates.DPS or db.masters.DPS then return end
    local key=legacy.capturedBy
    local spec=key==U.key() and U.activeSpec() or 1
    local data=cleanState(U.copy(legacy.snapshot))
    if data.elv and data.elv.global then data.elvglobal={global=data.elv.global};data.elv.global=nil end
    if data.cell and not data.cell.singleSpec then
        data.cell.layouts=data.cell.layouts and data.cell.layouts[spec];data.cell.singleSpec=true
    end
    db.templates.DPS={data=data,revision=legacy.revision or 1,time=legacy.capturedAt,source={key=key,spec=spec}}
    db.masters.DPS={key=key,spec=spec};U.character(key).specs[spec].role="DPS"
    db.settings.language="hu"
    db.settings.wa.merfin=legacy.settings and legacy.settings.classPanels or false
    db.migrated={time=U.when(),version="MortoizeUISync",source=key,spec=spec}
    U.log("Existing UI template migrated. Check source talent selection.")
end
function C.bootstrap()
    local started=debugprofilestop and debugprofilestop()
    local db=U.database()
    local current=U.key()
    for key,char in pairs(db.characters) do
        if key~=current and key:lower()==current:lower() then
            db.characters[current]=db.characters[current] or char;db.characters[key]=nil
            for _,source in pairs(db.masters) do if source.key==key then source.key=current end end
        end
    end
    -- Graph1 already restores shared references. Whole-account interning is
    -- optional compaction, not a prerequisite for capture, restore or saving.
    NS.Characters.add(nil,"login");migrate();NS.Characters.discover()
    if NS.Retention then NS.Retention.initialize(db) end
    if NS.WAPositions then NS.WAPositions.bootstrap()end
    if type(MortoizeUISyncDB)=="table" then
        MortoizeUISyncDB.settings=MortoizeUISyncDB.settings or {};MortoizeUISyncDB.settings.enabled=false
        local legacy=NS.Addons.inventory().MortoizeUISync
        if legacy and legacy.enabled and DisableAddOn then DisableAddOn("MortoizeUISync") end
    end
    C.bootstrapMS=started and math.max(0,debugprofilestop()-started) or nil
end
for _, event in ipairs({"ADDON_LOADED", "PLAYER_ENTERING_WORLD", "PLAYER_LOGOUT", "ACTIVE_TALENT_GROUP_CHANGED", "PLAYER_TALENT_UPDATE"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event, loaded)
    if event == "ADDON_LOADED" and loaded == addonName then
        C.bootstrap()
    elseif event == "PLAYER_ENTERING_WORLD" and not C.initialized then
        C.initialized = true
        C.observedSpec = U.activeSpec()
        if U.database().settings.enabled and not C.pending then C.schedule("Login", 4) end
    elseif event == "PLAYER_LOGOUT" then
        RoleUISyncDB = S.encode(U.database())
    elseif C.initialized and (event == "ACTIVE_TALENT_GROUP_CHANGED" or event == "PLAYER_TALENT_UPDATE") then
        local spec = U.activeSpec()
        if spec == C.observedSpec then return end
        C.observedSpec = spec
        if U.database().settings.enabled and not C.pending then
            C.schedule("Talent change", 2)
        end
        C.refresh()
    end
end)
SLASH_ROLEUISYNC1="/ruisync";SLASH_ROLEUISYNC2="/ruis"
SlashCmdList.ROLEUISYNC=function(message)
    local command=(message or ""):lower():match("^%s*(.-)%s*$")
    if command=="apply" then C.schedule("Manual apply",0)
    elseif command=="wa save all" then
        local ok,text=C.saveAllWAPositions();U.say(text);C.refresh()
    elseif command=="wa save"or command=="wa restore"or command=="wa undo"then
        local action=command=="wa save"and C.saveWAPositions or command=="wa undo"and C.undoWAPositions or C.restoreWAPositions
        local ok,message=action();U.say(message);C.refresh()
    elseif command=="save" then
        local ok,message=C.saveCurrent();U.say(message);C.refresh()
    elseif command=="capture" then
        if not safe() then U.say("Close the editor and leave combat first.");return end
        local ok,problem=C.captureTemplate(U.role(),nil,true);if not ok then U.say(problem) end
    elseif command=="off" then U.database().settings.enabled=false;C.status="Paused";C.refresh()
    elseif command=="on" then U.database().settings.enabled=true;C.refresh()
    elseif command=="memory" then
        if UpdateAddOnMemoryUsage then UpdateAddOnMemoryUsage() end
        local kb=GetAddOnMemoryUsage and GetAddOnMemoryUsage(addonName)
        local label=U.database().settings.language=="hu"and "Memóriahasználat"or "Memory"
        U.say(kb and string.format("%s: %.2f MB",label,kb/1024) or "Memory counter is unavailable.")
    else if NS.UI then NS.UI.Toggle() end end
end
