local _,NS=...
local U=NS.U
local Storage={}
NS.Storage=Storage
local buckets={}
local prepared=setmetatable({},{__mode="k"})
local modulus=2147483647
local calls=0

-- Only captured UI snapshots enter this pool. Settings/character records remain
-- independent and mutable. A hash match always receives an equality check.
function Storage.intern(value,previous)
    if previous and U.equal(value,previous)then return previous end
    local hashes,visiting={},{}
    local function hash(item)
        local kind=type(item)
        if hashes[item] then return hashes[item] end
        if kind~="table" then
            local text=kind..":"..tostring(item)
            local result=17
            for i=1,#text do result=(result*131+text:byte(i))%modulus end
            hashes[item]=result;return result
        end
        if visiting[item] then error("Cyclic UI snapshot") end
        visiting[item]=true
        local result,count=23,0
        for key,child in pairs(item) do
            local kh,vh=hash(key),hash(child)
            result=(result+(kh*131+vh*257+(kh%65521)*(vh%65521)*17)%modulus)%modulus;count=count+1
        end
        visiting[item]=nil;result=(result+count*8191)%modulus;hashes[item]=result
        return result
    end
    local function intern(item)
        if type(item)~="table" then return item end
        local signature=hash(item)
        local bucket=buckets[signature]
        if bucket then
            for _,candidate in pairs(bucket) do if U.equal(item,candidate) then return candidate end end
        else bucket=setmetatable({},{__mode="v"});buckets[signature]=bucket end
        for key,child in pairs(item) do if type(child)=="table" then item[key]=intern(child) end end
        local slot=1;while bucket[slot] do slot=slot+1 end;bucket[slot]=item
        return item
    end
    local result=intern(value)
    calls=calls+1
    if calls%128==0 then
        for signature,bucket in pairs(buckets) do if not next(bucket) then buckets[signature]=nil end end
    end
    return result
end

-- Explicit legacy compaction only; never required during bootstrap. Graph1
-- decode preserves sharing without rebuilding this optional weak-value pool.
-- New captures still use intern(value, previous); an empty pool is correct.
function Storage.prepare(db)
    if prepared[db] then return end
    local function templates(items)
        for _,template in pairs(items or {}) do if type(template.data)=="table" then template.data=Storage.intern(template.data) end end
    end
    templates(db.templates)
    for _,char in pairs(db.characters or {}) do
        for spec,state in pairs(char.states or {}) do char.states[spec]=Storage.intern(state) end
        for _,backup in ipairs(char.backups or {}) do if type(backup.data)=="table" then backup.data=Storage.intern(backup.data) end end
    end
    local function recovery(value)
        if not value then return end
        templates(value.roles)
        for _,items in pairs(value.characters or {})do templates(items)end
        if value.undo then value.undo.data=Storage.intern(value.undo.data)end
    end
    if db.transferBackup then templates(db.transferBackup.templates);recovery(db.transferBackup.waRecovery)end
    recovery(db.waRecovery)
    prepared[db]=true
end

-- SavedVariables normally write a shared table once for every reference. Store
-- an explicit data-only graph at logout so sharing also survives disk/reloads.
function Storage.encode(db)
    local nodes,ids={},{}
    local function add(value)
        if ids[value] then return ids[value] end
        local id=#nodes+1;ids[value]=id
        local node={};nodes[id]=node
        for key,child in pairs(value) do
            local keyType,kind=type(key),type(child)
            if keyType=="string" or keyType=="number" then
                if kind=="table" then
                    node.refs=node.refs or {};node.refs[key]=add(child)
                elseif kind=="string" or kind=="number" or kind=="boolean" then
                    node.values=node.values or {};node.values[key]=child
                end
            end
        end
        return id
    end
    return {storage="RoleUISyncGraph1",schema=2,root=add(db),nodes=nodes}
end
function Storage.decode(wire)
    if type(wire)~="table" or wire.storage~="RoleUISyncGraph1" or type(wire.nodes)~="table" then error("Invalid UI storage") end
    local tables={}
    for id,node in pairs(wire.nodes) do
        if type(id)~="number" or id<1 or id%1~=0 or type(node)~="table" then error("Invalid UI storage node") end
        tables[id]={}
    end
    if not tables[wire.root] then error("Missing UI storage root") end
    for id,node in pairs(wire.nodes) do
        if node.values~=nil and type(node.values)~="table" then error("Invalid UI storage values") end
        if node.refs~=nil and type(node.refs)~="table" then error("Invalid UI storage references") end
        for key,value in pairs(node.values or {}) do
            local kind=type(value)
            if (type(key)~="string" and type(key)~="number") or (kind~="string" and kind~="number" and kind~="boolean") then error("Invalid UI storage value") end
            tables[id][key]=value
        end
        for key,reference in pairs(node.refs or {}) do
            if (type(key)~="string" and type(key)~="number") or not tables[reference] or tables[id][key]~=nil then error("Invalid UI storage link") end
            tables[id][key]=tables[reference]
        end
    end
    return tables[wire.root]
end
