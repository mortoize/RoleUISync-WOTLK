local _, NS = ...
NS.version = "0.4.24-RC1"
_G.RoleUISync = NS
NS.adapters = {}
local U = {}
NS.U = U

function U.copy(value, seen)
    local kind = type(value)
    if kind == "string" or kind == "number" or kind == "boolean" then return value end
    if kind ~= "table" then return nil end
    seen = seen or {}
    if seen[value] then return nil end
    seen[value] = true
    local out = {}
    for key, item in pairs(value) do
        if type(key) == "string" or type(key) == "number" then
            local copied = U.copy(item, seen)
            if copied ~= nil then out[key] = copied end
        end
    end
    seen[value] = nil
    return out
end

-- SavedVariables deliberately omit defaults at logout. Expand concrete values
-- on a COPY before replacing a live profile; never copy the literal * / ** keys.
-- AceDB still owns lazy wildcard metatables on the live database itself.
function U.fillDefaults(target, defaults)
    if type(target) ~= "table" or type(defaults) ~= "table" then return target end
    for key, value in pairs(defaults) do
        if key ~= "*" and key ~= "**" then
            local current = rawget(target,key)
            if type(value) == "table" then
                if current == nil then current = {}; target[key] = current end
                if type(current) == "table" then
                    U.fillDefaults(current,value)
                    U.fillDefaults(current,rawget(defaults,"**"))
                end
            elseif current == nil then target[key] = value end
        end
    end
    local wildcard = rawget(defaults,"**") or rawget(defaults,"*")
    if type(wildcard) == "table" then
        for key,value in pairs(target) do
            if rawget(defaults,key) == nil and type(value) == "table" then U.fillDefaults(value,wildcard) end
        end
    end
    return target
end

function U.equal(a, b)
    if rawequal(a,b) then return true end
    if type(a) ~= type(b) then return false end
    if type(a) ~= "table" then return a == b end
    for key, value in pairs(a) do
        if not U.equal(value, rawget(b, key)) then return false end
    end
    for key in pairs(b) do if rawget(a, key) == nil then return false end end
    return true
end

-- Preserve live addon references and AceDB metatables while changing values.
function U.replace(target, source)
    for key in pairs(target) do if rawget(source, key) == nil then target[key] = nil end end
    for key, value in pairs(source) do
        if type(value) == "table" then
            local current = rawget(target, key)
            if type(current) ~= "table" then current = {}; target[key] = current end
            U.replace(current, value)
        else
            target[key] = value
        end
    end
    return target
end

function U.select(source, fields)
    if type(source) ~= "table" then return nil end
    local out = {}
    for _, key in ipairs(fields) do
        local value=source[key]
        local kind=type(value)
        if kind=="string" or kind=="number" or kind=="boolean" then out[key]=value
        elseif kind=="table" then out[key]=U.copy(value)
        else out[key]=nil end
    end
    return out
end

function U.patch(target, source, fields)
    local changed = false
    for _, key in ipairs(fields) do
        local currentValue,sourceValue=rawget(target,key),rawget(source,key)
        if not rawequal(currentValue,sourceValue) and not U.equal(currentValue,sourceValue) then
            changed = true
            if type(source[key]) == "table" and type(rawget(target, key)) == "table" then
                U.replace(target[key], source[key])
            else
                target[key] = U.copy(source[key])
            end
        end
    end
    return changed
end

function U.say(message)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff40c7ebRole UI Sync:|r " .. message) end
end
function U.activeSpec()
    local spec=GetActiveTalentGroup and GetActiveTalentGroup()
    if spec~=1 and spec~=2 then spec=RoleUISyncCharDB and RoleUISyncCharDB.lastSpec end
    return spec==2 and 2 or 1
end
function U.spec() return NS.contextSpec or U.activeSpec() end
function U.key() return UnitName("player") .. " - " .. GetRealmName() end
function U.profile(key,spec) return "RoleUISync: " .. (key or U.key()) .. " / " .. (spec or U.spec()) end
function U.master(role,key,spec)
    local db = U.database()
    key,spec = key or U.key(),spec or U.spec()
    local char = db.characters[key]
    if not char or char.excluded or not char.specs[spec] then return false end
    role = role or char.specs[spec].role
    local source = db.masters[role]
    return source and source.key == key and source.spec == spec and char.specs[spec].role == role or false
end
function U.combat() return InCombatLockdown and InCombatLockdown() end
function U.aceAddon(name)
    if not LibStub then return nil end
    local library = LibStub("AceAddon-3.0", true)
    if library and library.GetAddon then return library:GetAddon(name, true) end
end

function U.database()
    if type(RoleUISyncDB)=="table" and RoleUISyncDB.storage=="RoleUISyncGraph1" then RoleUISyncDB=NS.Storage.decode(RoleUISyncDB) end
    if type(RoleUISyncDB) ~= "table" then RoleUISyncDB = {} end
    local db = RoleUISyncDB
    db.schema = 1
    db.characters,db.masters,db.templates = db.characters or {},db.masters or {},db.templates or {}
    db.log = db.log or {}
    if type(db.settings) ~= "table" then db.settings = {} end
    if db.settings.enabled == nil then db.settings.enabled = true end
    db.settings.language = db.settings.language or "en"
    db.settings.commonSource = db.settings.commonSource or "DPS"
    db.settings.defaultRole = db.settings.defaultRole or "DPS"
    db.settings.modes = db.settings.modes or {}
    db.settings.wa = db.settings.wa or {all=true,roots={},merfin=false,sourcePanels={}}
    db.settings.wa.roots = db.settings.wa.roots or {}
    db.settings.wa.sourcePanels = db.settings.wa.sourcePanels or {}
    for _,definition in ipairs(NS.modules or {}) do
        if db.settings.modes[definition.id] == nil then db.settings.modes[definition.id] = definition.default end
    end
    return db
end

function U.shallow(value)
    local out={};for key,item in pairs(value or {})do out[key]=item end;return out
end

function U.bindAll(keys, profile)
    keys[U.key()] = profile
end

function U.character(key)
    key = U.normalizeKey(key or U.key())
    local db = U.database()
    if not db.characters[key] then
        db.characters[key] = {specs={[1]={role=db.settings.defaultRole},[2]={role=db.settings.defaultRole}},states={},backups={}}
    end
    return db.characters[key]
end
function U.normalizeKey(key)
    if key:lower()==U.key():lower() then return U.key() end
    for known in pairs(U.database().characters) do if known:lower()==key:lower() then return known end end
    return key
end
function U.role(key,spec)
    local char = U.character(key)
    if char.excluded then return "LOCAL" end
    return char.specs[spec or U.spec()].role or "LOCAL"
end
function U.when() return date("%Y-%m-%d %H:%M:%S") end
function U.log(message)
    local items = U.database().log
    table.insert(items,1,{time=U.when(),text=tostring(message)})
    while #items > 20 do table.remove(items) end
end
function U.sortedKeys(items)
    local out={};for key in pairs(items or {}) do out[#out+1]=key end
    table.sort(out,function(a,b)return tostring(a)<tostring(b)end);return out
end

local P = {}
NS.preferences = P

function P.enum(words)
    local choices = {}
    for word in words:gmatch("%S+") do choices[word] = true end
    return function(value) return choices[value] == true end
end

function P.range(low, high, integer)
    return function(value)
        return type(value) == "number" and value >= low and value <= high and (not integer or value % 1 == 0)
    end
end

-- Named fields describe a fixed record. A one-element array describes a map of
-- addon-defined IDs, used only for saved Raid Fails rules and source switches.
function P.select(source, schema, path)
    if type(schema) ~= "table" then
        local valid
        if type(schema) == "function" then valid = schema(source)
        else valid = type(source) == schema end
        if not valid or (type(source) == "number" and (source ~= source or math.abs(source) == math.huge))
            or (type(source) == "string" and #source > 1024) then
            error("Invalid addon setting " .. path)
        end
        return source
    end
    if type(source) ~= "table" then error("Invalid addon settings group " .. path) end
    local result = {}
    if schema[1] then
        for key, value in pairs(source) do
            if type(key) ~= "string" or #key > 160 or key == "" then error("Invalid addon setting ID in " .. path) end
            result[key] = P.select(value, schema[1], path .. "." .. key)
        end
    else
        for key, field in pairs(schema) do
            if source[key] ~= nil then result[key] = P.select(source[key], field, path .. "." .. key) end
        end
    end
    return result
end

-- Empty native containers can carry private siblings. Their mere presence does
-- not constitute a preference difference or justify another reload.
function P.equal(a, b)
    if a == b then return true end
    if type(a) ~= "table" and a ~= nil or type(b) ~= "table" and b ~= nil then return false end
    for key, value in pairs(a or {}) do
        if not P.equal(value, b and b[key]) then return false end
    end
    for key, value in pairs(b or {}) do
        if (not a or a[key] == nil) and not P.equal(nil, value) then return false end
    end
    return true
end

-- Both projections contain only fields we own. Keep native table references and
-- any unrecognised siblings, including when an optional native table disappears.
function P.patch(target, before, after)
    for key, old in pairs(before) do
        if after[key] == nil then
            if type(old) == "table" then
                P.patch(target[key], old, {})
                if not next(target[key]) then target[key] = nil end
            else target[key] = nil end
        end
    end
    for key, value in pairs(after) do
        if type(value) == "table" then
            target[key] = target[key] or {}
            P.patch(target[key], before[key] or {}, value)
        else target[key] = value end
    end
end

-- Construction-only installer. Apply helpers retain these private closures;
-- the installer is consumed after the final preference wrapper is installed.
do
    local active,sealed=nil,{}
    local enabled={raidcooldowns=true,auctions=true,revisited=true,deathroll=true,playeralias=true,gearlenslanguage=true,grm=true,guilddkp=true,raidhelper=true}
    local operations={U={copy=U.copy,select=U.select,patch=U.patch,replace=U.replace,equal=U.equal,combat=U.combat},
        P={select=P.select,patch=P.patch,equal=P.equal}}
    local function stable(adapter,expected)
        if NS.adapters[expected.id]~=adapter or adapter.validate~=expected.validate or adapter.capture~=expected.capture or adapter.apply~=expected.apply
            or adapter.canApply~=expected.canApply or expected.id=="raidcooldowns" and NS.guardRaidCooldowns~=expected.guard then return false end
        for key,value in pairs(operations.U) do if U[key]~=value then return false end end
        for key,value in pairs(operations.P) do if P[key]~=value then return false end end
        return true
    end
    local preparation={}
    function preparation.enabled(id)return enabled[id]==true end
    function preparation.validate(adapter,snapshot)
        local context=active
        if context and context.adapter==adapter and snapshot==context.desired and stable(adapter,context.expected) then
            return context.desired
        end
        return adapter.validate(snapshot)
    end
    function preparation.bind(adapter,apply)
        return function(snapshot)
            local expected=sealed[adapter]
            if not expected or not stable(adapter,expected) then return apply(snapshot) end
            -- Locale availability/callback reads have already happened. Validate
            -- its original input here, at the first inner apply boundary.
            local desired=adapter.validate(snapshot)
            if not stable(adapter,expected) then return apply(snapshot) end
            local previous=active
            active={adapter=adapter,desired=desired,expected=expected}
            local ok,result=pcall(apply,desired)
            active=previous
            if not ok then error(result,0) end
            return result
        end
    end
    function preparation.seal(adapter,id)
        sealed[adapter]={id=id or "raidcooldowns",validate=adapter.validate,capture=adapter.capture,apply=adapter.apply,
            canApply=adapter.canApply,guard=NS.guardRaidCooldowns}
    end
    NS.preferencePreparation=preparation
end
