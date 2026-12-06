local _,NS=...
local U=NS.U
local Characters={}
NS.Characters=Characters

local function trim(value)
    return type(value)=="string" and value:match("^%s*(.-)%s*$") or nil
end
local function keyFor(name,realm)
    name,realm=trim(name),trim(realm)
    if not name or name=="" or not realm or realm=="" then return nil end
    if name:find("[%s%.|]") or realm:find("[\r\n|]") then return nil end
    return U.normalizeKey(name.." - "..realm)
end
local function call(object,method,...)
    if type(object)~="table" or type(object[method])~="function" then return nil end
    local ok,a,b=pcall(object[method],object,...)
    if ok then return a,b end
end
local function dataStoreKey(key)
    if type(key)~="string" then return nil end
    local account,realm,name=key:match("^([^%.]+)%.([^%.]+)%.([^%.]+)$")
    if account then return name,realm end
end

local kinds={login=true,manual=true,["personal-snapshot"]=true}
local function confirmed(char)
    local proof=type(char)=="table" and rawget(char,"ownership")
    return type(proof)=="table" and kinds[rawget(proof,"kind")] or false
end
function Characters.add(key,kind)
    key=key or U.key()
    if type(key)~="string" or not kinds[kind or "manual"] then return nil end
    local name,realm=key:match("^(.-) %- (.-)$")
    key=keyFor(name,realm)
    if not key then return nil end
    local char=U.character(key)
    if not confirmed(char) then char.ownership={kind=kind or "manual",at=U.when()} end
    return char
end
local function own(key,char)
    if type(key)~="string" or type(char)~="table" then return false end
    if key:lower()==U.key():lower() or confirmed(char) then return true end
    -- Older RUIS releases recorded these only while using this local character.
    -- Keep its roles, recovery points and captured layouts without requiring login again.
    if type(char.states)=="table" and next(char.states) or type(char.backups)=="table" and next(char.backups) then return true end
    if type(char.lastSeen)=="string" and char.lastSeen~="" then
        for _,info in pairs(char.specs or {}) do
            if type(info)=="table" and type(info.signature)=="string" and info.signature~="" then return true end
        end
    end
    for _,source in pairs(U.database().masters) do if source.key==key then return true end end
    return false
end
function Characters.keys()
    local keys={}
    -- Unverified legacy records stay in storage, but are not selectable as own characters.
    for key,char in pairs(U.database().characters) do if own(key,char) then keys[#keys+1]=key end end
    table.sort(keys)
    return keys
end
local function personalSnapshot(record)
    if type(record)~="table" then return false end
    local updated,money,xp=rawget(record,"lastUpdate"),rawget(record,"money"),rawget(record,"XP")
    return type(updated)=="number" and updated>0 and type(money)=="number" and money>=0
        and type(xp)=="number" and xp>=0 and rawget(record,"faction")~=""
end
function Characters.discover()
    local db=U.database()
    local added,seen=0,{}
    local function scan(records)
        if type(records)~="table" or seen[records] then return end
        seen[records]=true
        for reference,record in pairs(records) do
            if personalSnapshot(record) then
                local name,realm=dataStoreKey(reference)
                local key=keyFor(name,realm)
                if key then
                    if not own(key,db.characters[key]) then added=added+1 end
                    local char=Characters.add(key,"personal-snapshot")
                    if not char.class then char.class=rawget(record,"englishClass") or rawget(record,"class") end
                    local level=tonumber(rawget(record,"level"))
                    if level and level>0 then char.level=level end
                end
            end
        end
    end
    -- DataStore core keys and profileKeys may describe inspected/guild/imported names.
    -- Only the personal Characters module supplies ownership evidence (as in GRM).
    local modules=call(DataStore,"GetModules")
    local module=type(modules)=="table" and rawget(modules,"DataStore_Characters")
    scan(type(module)=="table" and rawget(module,"Characters"))
    local saved=_G.DataStore_CharactersDB
    local global=type(saved)=="table" and rawget(saved,"global")
    scan(type(global)=="table" and rawget(global,"Characters"))
    return added,#Characters.keys()
end
