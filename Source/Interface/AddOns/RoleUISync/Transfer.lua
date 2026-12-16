local _,NS=...
local U=NS.U
local T={};NS.Transfer=T
local MAX_BYTES,MAX_NODES=8*1024*1024,1000000
local function checksum(s)
    local a,b=1,0
    for i=1,#s do a=(a+s:byte(i))%65521;b=(b+a)%65521 end
    return string.format("%08x",b*65536+a)
end
-- Optional built-in LuaJIT buffer; original data format and Lua 5.1 path.
local newTextBuffer
do
    if type(jit)=="table" and type(require)=="function" then
        local ok,module=pcall(require,"string.buffer")
        if ok and type(module)=="table" and type(module.new)=="function" then newTextBuffer=module.new end
    end
end
function T.encode(value)
    local parts,nodes={},0
    local buffer=newTextBuffer and newTextBuffer()
    local append
    if buffer then append=function(text)buffer:put(text)end
    else append=function(text)parts[#parts+1]=text end end
    local function write(v,depth)
        nodes=nodes+1;if nodes>MAX_NODES or depth>64 then error("Export is too large or too deep.") end
        local kind=type(v)
        if kind=="string" then append("S"..#v..":"..v)
        elseif kind=="number" then
            if v~=v or v==math.huge or v==-math.huge then error("Invalid number.") end
            local s=string.format("%.17g",v);append("N"..#s..":"..s)
        elseif kind=="boolean" then append(v and "T" or "F")
        elseif kind=="table" then
            local keys=U.sortedKeys(v);append("M"..#keys..":")
            for _,key in ipairs(keys) do
                if type(key)~="string" and type(key)~="number" then error("Unsupported key.") end
                write(key,depth+1);write(v[key],depth+1)
            end
        else error("Unsupported export value.") end
    end
    write(value,0)
    local payload=buffer and buffer:get()or table.concat(parts)
    if #payload>MAX_BYTES then error("Export exceeds 8 MiB.") end
    return "RUI1:"..checksum(payload)..":"..payload
end
function T.decode(text)
    if type(text)~="string" or #text>MAX_BYTES+64 then error("Invalid import size.") end
    text=text:match("^%s*(.*)$")
    local sum,payload=text:match("^RUI1:(%x%x%x%x%x%x%x%x):(.*)$")
    local valid=payload and checksum(payload)==sum:lower()
    if payload and not valid then
        text=text:match("^(.-)%s*$");sum,payload=text:match("^RUI1:(%x%x%x%x%x%x%x%x):(.*)$")
        valid=payload and checksum(payload)==sum:lower()
    end
    if not valid then error("Invalid Role UI Sync code or checksum.") end
    local pos,nodes=1,0
    local function length()
        local stop=payload:find(":",pos,true)
        if not stop or stop-pos>9 then error("Invalid length.") end
        local raw=payload:sub(pos,stop-1)
        if not raw:match("^%d+$") then error("Invalid length.") end
        pos=stop+1;return tonumber(raw)
    end
    local function read(depth)
        nodes=nodes+1;if nodes>MAX_NODES or depth>64 then error("Import is too large or too deep.") end
        local tag=payload:sub(pos,pos);pos=pos+1
        if tag=="T" then return true elseif tag=="F" then return false end
        local n=length()
        if tag=="M" then
            if n>MAX_NODES then error("Too many table entries.") end
            local out={}
            for _=1,n do
                local key=read(depth+1)
                if type(key)~="string" and type(key)~="number" then error("Invalid import key.") end
                if rawget(out,key)~=nil then error("Duplicate import key.") end
                out[key]=read(depth+1)
            end
            return out
        elseif tag=="S" or tag=="N" then
            if n>MAX_BYTES or pos+n-1>#payload then error("Truncated import.") end
            local value=payload:sub(pos,pos+n-1);pos=pos+n
            if tag=="N" then
                value=tonumber(value)
                if not value or value~=value or value==math.huge or value==-math.huge then error("Invalid import number.") end
            end
            return value
        end
        error("Unknown import token.")
    end
    local result=read(0)
    if pos~=#payload+1 then error("Trailing import data.") end
    return result
end
local function tableRequired(value,name)
    if type(value)~="table" then error("Invalid "..name.." data.") end
end
local function validateData(data)
    tableRequired(data,"template")
    local out={}
    for _,def in ipairs(NS.modules) do
        local value=data[def.id]
        if value~=nil then
            tableRequired(value,def.id)
            if NS.aceDefinitions[def.id] then
                tableRequired(value.profile,def.id.." profile")
                if value.namespaces~=nil then tableRequired(value.namespaces,"namespaces") end
            elseif def.id=="wa" then
                tableRequired(value.entries,"aura entries")
                local filtered={entries={},count=0}
                for id,entry in pairs(value.entries) do
                    tableRequired(entry,"aura entry")
                    if type(id)~="string" or type(entry.id)~="string" or type(entry.regionType)~="string" or (entry.uid~=nil and type(entry.uid)~="string") then error("Invalid aura identity.") end
                    tableRequired(entry.values,"aura position")
                    for _,field in ipairs(NS.WA.fields) do
                        local kind=type(entry.values[field])
                        if kind~="nil" and kind~="number" and kind~="string" and kind~="boolean" then error("Invalid aura geometry value.") end
                    end
                    if entry.parent~=nil and entry.parent~=false and type(entry.parent)~="string"then error("Invalid aura parent.")end
                    filtered.entries[id]={id=entry.id,uid=entry.uid,parent=entry.parent,regionType=entry.regionType,values=U.select(entry.values,NS.WA.fields)}
                    if entry.anchorIdentityV1~=nil then filtered.entries[id].anchorIdentityV1=NS.WA.validateAnchorIdentity(entry.anchorIdentityV1) end
                    filtered.count=filtered.count+1
                end
                value=filtered
            elseif def.id=="cvars" then tableRequired(value.values,"CVars");tableRequired(value.globals,"combat text")
            elseif def.id=="cell" then tableRequired(value.global,"Cell")
            elseif def.id=="elvglobal" then tableRequired(value.global,"ElvUI globals")
            elseif def.id=="dbm" then tableRequired(value.options,"DBM")
            elseif def.id=="mrt" then tableRequired(value.modules,"MRT")
            elseif def.id=="carbonite"then
                tableRequired(value.windows,"Carbonite windows")
                local windows={}
                for name,record in pairs(value.windows)do
                    if type(name)~="string"then error("Invalid Carbonite window name.")end
                    tableRequired(record,"Carbonite layout");windows[name]=U.select(record,NS.carboniteLayoutFields)
                    for _,field in pairs(windows[name])do if type(field)~="string"and type(field)~="number"and type(field)~="boolean"then error("Invalid Carbonite layout value.")end end
                end
                local clean={windows=windows}
                if value.socialSizes~=nil then clean.socialSizes=NS.preferences.select(value.socialSizes,NS.carboniteSocialSchema,"Carbonite tab sizes") end
                value=clean
            elseif def.id=="bindings" or def.id=="generalbindings" then
                value=NS.BindingSync.validate(value,def.id=="generalbindings")
            elseif NS.adapters[def.id].validate then
                value=NS.adapters[def.id].validate(value)
            end
            out[def.id]=U.copy(value)
            out[def.id].profileName=nil
            if def.id=="elv"and out[def.id].profile then out[def.id].profile.gearLens=nil;out[def.id].profile.carboniteRevisited=nil end
        end
    end
    return out
end
function T.export()
    local db=U.database();local out={format="RoleUISync",schema=1,version=NS.version,templates={},settings={}}
    out.settings.commonSource=db.settings.commonSource;out.settings.modes=U.copy(db.settings.modes);out.settings.wa=U.copy(db.settings.wa)
    for _,role in ipairs({"DPS","HEALER"}) do
        local template=db.templates[role]
        if template and not template.pending then out.templates[role]={data=validateData(template.data),revision=template.revision,time=template.time} end
    end
    return T.encode(out)
end
function T.preview(text)
    local package=T.decode(text)
    if type(package)~="table" or package.format~="RoleUISync" or package.schema~=1 then error("Unsupported export format.") end
    tableRequired(package.templates,"templates");tableRequired(package.settings,"settings")
    local clean={templates={},settings={modes={}},summary={}}
    for _,role in ipairs({"DPS","HEALER"}) do
        if package.templates[role] then
            local item=package.templates[role];tableRequired(item,"role template")
            local data=validateData(item.data)
            clean.templates[role]={data=data,revision=tonumber(item.revision) or 1,time=type(item.time)=="string" and item.time or U.when(),imported=true,locked=true}
            clean.summary[#clean.summary+1]=role..": "..(data.wa and data.wa.count or 0).." auras, "..(data.bindings and data.bindings.count or 0).." action keys, "..(data.generalbindings and data.generalbindings.count or 0).." general keys"
        end
    end
    if #clean.summary==0 then error("No usable templates in this code.") end
    local modes=package.settings.modes or {};tableRequired(modes,"module rules")
    for _,def in ipairs(NS.modules) do
        local mode=modes[def.id] or def.default
        if mode~="ROLE" and mode~="COMMON" and mode~="OFF" then error("Unknown synchronization rule.") end
        clean.settings.modes[def.id]=mode
    end
    local common=package.settings.commonSource or "DPS"
    if common~="DPS" and common~="HEALER" then error("Unknown common source.") end
    clean.settings.commonSource=common
    local wa=package.settings.wa or {};tableRequired(wa,"WA settings")
    local roots,panels=wa.roots or {},wa.sourcePanels or {};tableRequired(roots,"WA groups");tableRequired(panels,"Merfin panels")
    local cleanedRoots,cleanedPanels={},{}
    for key,value in pairs(roots) do if type(key)~="string" or #key>512 or type(value)~="boolean" then error("Invalid WA group.") end;cleanedRoots[key]=value end
    for _,role in ipairs({"DPS","HEALER"}) do
        if panels[role]~=nil then if type(panels[role])~="string" or #panels[role]>512 then error("Invalid Merfin panel.") end;cleanedPanels[role]=panels[role] end
    end
    clean.settings.wa={all=wa.all~=false,merfin=wa.merfin==true,roots=cleanedRoots,sourcePanels=cleanedPanels}
    return clean
end
function T.import(clean)
    tableRequired(clean,"preview")
    local db=U.database()
    db.transferBackup={settings=U.copy(db.settings),templates=U.copy(db.templates),waRecovery=NS.WAPositions and NS.WAPositions.cloneRecovery()or nil}
    for _,template in pairs(db.transferBackup.templates)do template.data=NS.Storage.intern(template.data)end
    for role,template in pairs(clean.templates) do
        local copy=U.shallow(template);copy.data=NS.Storage.intern(U.copy(template.data))
        if NS.Retention then NS.Retention.remember(db,role,db.templates[role],copy) end
        db.templates[role]=copy
        if NS.WAPositions then NS.WAPositions.sourceChanged(role);NS.WAPositions.ensureRole(role,copy.data.wa)end
    end
    db.settings.modes=U.copy(clean.settings.modes);db.settings.commonSource=clean.settings.commonSource;db.settings.wa=U.copy(clean.settings.wa)
    U.log("Templates imported; character choices and source assignments kept")
    NS.Core.refresh()
end
function T.undo()
    local db=U.database();if not db.transferBackup then return false end
    if NS.Retention then
        for _,role in ipairs({"DPS","HEALER"}) do
            local restored=db.transferBackup.templates[role]
            if restored then NS.Retention.remember(db,role,db.templates[role],restored) end
        end
    end
    db.settings=db.transferBackup.settings;db.templates=db.transferBackup.templates;db.waRecovery=db.transferBackup.waRecovery;db.transferBackup=nil
    NS.Core.refresh();return true
end
