local _, NS = ...
local U, A = NS.U, NS.adapters
local commands, allowed = {}, {}
local function add(command)
    commands[#commands+1], allowed[command] = command, true
end
-- Normal action slots, including ElvUI 6.09's extra sixth bar. The pet,
-- stance, movement and direct spell/macro bindings are independent of these.
for _,prefix in ipairs({"ACTIONBUTTON", "MULTIACTIONBAR1BUTTON", "MULTIACTIONBAR2BUTTON", "MULTIACTIONBAR3BUTTON", "MULTIACTIONBAR4BUTTON", "ELVUIBAR2BUTTON","ELVUIBAR7BUTTON","ELVUIBAR8BUTTON","ELVUIBAR9BUTTON","ELVUIBAR10BUTTON"}) do
    for button=1,12 do add(prefix .. button) end
end
for bar=1,10 do
    for button=1,12 do add("CLICK ElvUI_Bar" .. bar .. "Button" .. button .. ":LeftButton") end
end
for i=1,12 do allowed["ELVUIBAR6BUTTON"..i]=true;for b=7,10 do allowed["EXTRABAR"..b.."BUTTON"..i]=true end end
NS.bindingAllowed=allowed
local B={};NS.BindingSync=B

local function generalCommand(command)
    if type(command)~="string" or #command<1 or #command>128 or command:find("[%c]")
        or command:match("^%s") or command:match("%s$") then return false end
    local upper=command:upper()
    return not (allowed[command] or upper:match("^HEADER") or upper:match("^SPELL ")
        or upper:match("^MACRO ") or upper:match("^CLICK ") or upper:match("^ACTIONBUTTON%d+$")
        or upper:match("^MULTIACTIONBAR%d+BUTTON%d+$") or upper:match("^ELVUIBAR%d+BUTTON%d+$")
        or upper:match("^BONUSACTION") or upper:match("^SHAPESHIFT") or upper:match("^MULTICAST"))
end

local function registeredGeneral()
    if not GetNumBindings or not GetBinding then return nil end
    local out={}
    for index=1,GetNumBindings() do
        local command=GetBinding(index)
        if generalCommand(command) then out[command]=true end
    end
    return out
end

-- Pure structural validation also works when an imported addon's provider is absent.
-- Availability is checked separately against the target's native binding registry.
function B.validate(snapshot,general)
    if type(snapshot)~="table" or type(snapshot.commands)~="table" or (general and snapshot.version~=1) then
        error("Invalid keybinding snapshot.")
    end
    local out={commands={},count=0};if general then out.version=1 else out.uiFamily=snapshot.uiFamily end
    local used,entries={},0
    for command,keys in pairs(snapshot.commands) do
        entries=entries+1
        if entries>2048 or not (general and generalCommand(command) or not general and allowed[command]) then
            error("Unsupported keybinding command: "..tostring(command))
        end
        if type(keys)~="table" then error("Invalid binding keys.") end
        local size=0
        for index,key in pairs(keys) do
            size=size+1
            if size>128 or type(index)~="number" or index%1~=0 or index<1 or index>128
                or type(key)~="string" or #key<1 or #key>80 or key:find("[%c]") or used[key] then
                error("Invalid or duplicate binding key: "..tostring(key))
            end
            used[key]=true
        end
        local list={}
        for index=1,size do
            if keys[index]==nil then error("Invalid binding key list.") end
            list[index]=keys[index];out.count=out.count+1
        end
        out.commands[command]=list
    end
    return out
end

function B.preflight(action,general)
    local wanted,managed,skipped={}, {},0
    local actionClean=action and B.validate(action,false)
    local generalClean=general and B.validate(general,true)
    local registry=generalClean and registeredGeneral()
    if generalClean and not registry then error("The general keybinding API is not ready.") end
    for _,snapshot in ipairs({actionClean or false,generalClean or false}) do
        if snapshot then
            for command,keys in pairs(snapshot.commands) do
                if snapshot==actionClean or registry[command] then
                    managed[command]=true
                    for _,key in ipairs(keys) do
                        if wanted[key] and wanted[key]~=command then
                            error("Keybinding conflict: "..key.." ("..wanted[key].." / "..command..")")
                        end
                        wanted[key]=command
                    end
                else skipped=skipped+1 end
            end
        end
    end
    return wanted,managed,skipped
end

function NS.bindingsEditing()
    if ElvUI_KeyBinder and ElvUI_KeyBinder.active then return true end
    if KeyBindingFrame and KeyBindingFrame.IsShown and KeyBindingFrame:IsShown() then return true end
    if LibStub then
        local keybound = LibStub("LibKeyBound-1.0",true)
        if keybound and keybound.IsShown and keybound:IsShown() then return true end
    end
    return false
end

local function apiReady()
    return GetBindingKey and GetBindingAction and SetBinding and SaveBindings and GetCurrentBindingSet
end

local function keysFor(command)
    local keys = {GetBindingKey(command)}
    local out = {}
    for _,key in ipairs(keys) do
        if type(key) == "string" and key ~= "" then out[#out+1] = key end
    end
    table.sort(out)
    return out
end

A.bindings = {}
function A.bindings.capture()
    if not apiReady() then return nil end
    local out = {commands={},count=0,keymap={},bindingSet=GetCurrentBindingSet(),uiFamily="elvui7"}
    -- Kept only in local/recovery snapshots, never in shared templates/exports.
    -- This lets an action key displaced by another role recover its previous
    -- non-action command without changing unrelated movement/menu bindings.
    if GetNumBindings and GetBinding then
        for index=1,GetNumBindings() do
            local command=GetBinding(index)
            if type(command)=="string" then
                for _,key in ipairs(keysFor(command)) do out.keymap[key]=GetBindingAction(key) or "" end
            end
        end
    end
    for _,command in ipairs(commands) do
        local keys = keysFor(command)
        out.commands[command] = keys -- An empty list means intentionally unbound.
        out.count = out.count + #keys
        for _,key in ipairs(keys) do out.keymap[key]=GetBindingAction(key) or "" end
    end
    for _,template in pairs(U.database().templates or {}) do
        for _,name in ipairs({"bindings","generalbindings"}) do
            for _,keys in pairs(template.data and template.data[name] and template.data[name].commands or {}) do
                for _,key in ipairs(keys) do out.keymap[key]=GetBindingAction(key) or "" end
            end
        end
    end
    return out
end

A.generalbindings={}
function A.generalbindings.capture()
    if not apiReady() then return nil end
    local registry=registeredGeneral();if not registry then return nil end
    local out={version=1,commands={},count=0,bindingSet=GetCurrentBindingSet()}
    for command in pairs(registry) do
        local keys=keysFor(command);out.commands[command]=keys;out.count=out.count+#keys
    end
    return out
end

function A.bindings.rollback(snapshot,general)
    local restoreSet=snapshot.bindingSet
    if restoreSet~=1 and restoreSet~=2 then restoreSet=nil end
    A.bindings.apply(snapshot,restoreSet,general)
end

function A.generalbindings.apply(snapshot) return A.bindings.apply(nil,nil,snapshot) end
function A.generalbindings.rollback(snapshot) return A.bindings.apply(nil,snapshot.bindingSet,snapshot) end

function A.bindings.apply(snapshot,restoreSet,general)
    B.last=nil
    if not apiReady() then error("A billentyukotesi API nem erheto el.") end
    local originalSet=GetCurrentBindingSet()
    local targetSet=restoreSet or originalSet
    if targetSet~=1 and targetSet~=2 then error("A billentyukotesek meg nem tolthetok be.") end
    -- Sync the active native set, preserving its global/character selection.
    -- Only explicit transaction rollback may restore a captured scope.
    if U.combat() or NS.bindingsEditing() then error("Billentyuszinkron elhalasztva: harc vagy nyitott billentyuszerkeszto.") end
    local wanted,managed,skipped=B.preflight(snapshot,general)
    local desired,previous,changedKeys={},{},{}
    for command in pairs(managed) do
        for _,key in ipairs(keysFor(command)) do desired[key]="" end
    end
    if snapshot and snapshot.keymap then
        local function recoveryCommand(key)
            local command=snapshot.keymap[key] or ""
            -- The target's explicit action-slot lists own these bindings,
            -- including empty lists. A stale local action key must not undo
            -- a template removal/rebind; only displaced unrelated commands
            -- (or commands omitted by a legacy snapshot) need recovery here.
            if managed[command] then return "" end
            return command
        end
        for _,template in pairs(U.database().templates or {}) do
            for _,name in ipairs({"bindings","generalbindings"}) do
                for command,keys in pairs(template.data and template.data[name] and template.data[name].commands or {}) do
                    if name=="bindings" or general and managed[command] then
                        for _,key in ipairs(keys) do if not wanted[key] then desired[key]=recoveryCommand(key) end end
                    end
                end
            end
        end
        for key in pairs(desired) do if not wanted[key] and snapshot.keymap[key]~=nil then desired[key]=recoveryCommand(key) end end
    end
    for key,command in pairs(wanted) do desired[key] = command end
    for key,command in pairs(desired) do
        local old = GetBindingAction(key) or ""
        if old ~= command then
            previous[key] = old
            changedKeys[#changedKeys+1] = key
        end
    end
    table.sort(changedKeys)
    local function record()
        B.last={scope=targetSet,action=snapshot~=nil,general=general~=nil,skipped=skipped,changed=#changedKeys}
    end
    if #changedKeys == 0 and originalSet == targetSet then record();return end

    local function setKey(key,command)
        local success=SetBinding(key,command ~= "" and command or nil)
        if success==false then error("Nem allithato billentyu: "..key) end
        if (GetBindingAction(key) or "") ~= command then error("Nem allithato billentyu: " .. key) end
    end
    local function saveSet(set)
        if SaveBindings(set)==false or GetCurrentBindingSet()~=set then error("A billentyukotesek nem menthetok.") end
    end
    local wroteSave = false
    local ok,problem = pcall(function()
        -- Clear all changed keys first so key swaps and two-key slots work.
        for _,key in ipairs(changedKeys) do setKey(key,"") end
        for _,key in ipairs(changedKeys) do
            if desired[key] ~= "" then setKey(key,desired[key]) end
        end
        -- Normal sync stays in the already selected native set. Rollback
        -- restores its original scope directly, without writing another set.
        wroteSave = true
        saveSet(targetSet)
    end)
    if not ok then
        local rollbackErrors = {}
        for _,key in ipairs(changedKeys) do pcall(SetBinding,key) end
        for _,key in ipairs(changedKeys) do
            local restored,err = pcall(setKey,key,previous[key])
            if not restored then rollbackErrors[#rollbackErrors+1] = tostring(err) end
        end
        if wroteSave and (originalSet == 1 or originalSet == 2) then
            local restored,err = pcall(saveSet,originalSet)
            if not restored then rollbackErrors[#rollbackErrors+1] = tostring(err) end
        end
        if #rollbackErrors > 0 then problem = tostring(problem) .. "; visszaallitas: " .. table.concat(rollbackErrors,", ") end
        error(problem)
    end
    record()

    local db,key = U.database(),U.key()
    db.bindingBackups = db.bindingBackups or {}
    local backup = db.bindingBackups[key]
    if not backup then backup={bindingSet=originalSet,keys={}}; db.bindingBackups[key]=backup end
    for _,binding in ipairs(changedKeys) do
        if backup.keys[binding] == nil then backup.keys[binding] = previous[binding] end
    end
end

function B.status(language)
    local last=B.last;if not last then return nil end
    local hu=language=="hu"
    local scope=last.scope==1 and "Global" or "Character"
    local modules={}
    if last.action then modules[#modules+1]="action bar" end
    if last.general then modules[#modules+1]=hu and "általános" or "general" end
    local text=scope..(hu and " keybindingok szinkronizálva: " or " keybindings synced: ")..table.concat(modules,", ")
    if last.skipped>0 then text=text..(hu and "; nem elérhető parancs: " or "; unavailable commands: ")..last.skipped end
    return text
end
