local _,NS=...
local I={};NS.Addons=I
local protected={RoleUISync=true,ElvUI=true}
local components={MCR_Items=true,MCR_Nodes=true}
for _,suffix in ipairs({"EyeOfEternity","ICC","Naxxramas","ObsidianSanctum","Onyxia","RubySanctum","TrialOfTheCrusader","Ulduar","VaultOfArchavon"}) do
    components["Mortoizes_RaidFails_"..suffix]=true
end
function I.inventory()
    local out={}
    if not GetNumAddOns or not GetAddOnInfo then return out end
    for index=1,GetNumAddOns() do
        local name,title,notes,enabled=GetAddOnInfo(index)
        if type(name)=="string" then
            out[name]={name=name,title=title,enabled=enabled==true or enabled==1}
        end
    end
    return out
end
function I.managed(name)
    if name=="MortoizeUISync" or name=="BlessingCommander" then return false end
    if GetAddOnMetadata and GetAddOnMetadata(name,"X-MRC-Visual-Migration")=="1" then return false end
    for _,known in ipairs(NS.uiAddons) do if name==known then return true end end
    return components[name]==true or name:match("^Mortoizes_RaidCooldowns_")~=nil
end
function I.provider(def,inventory)
    if def.addon and inventory[def.addon] and I.managed(def.addon) then return inventory[def.addon] end
    for _,name in ipairs(def.alternatives or {}) do if inventory[name] and I.managed(name) then return inventory[name] end end
end
function I.visible(def,inventory)
    return not def.addon or I.provider(def,inventory)~=nil
end
function I.capture()
    local out={}
    for name,item in pairs(I.inventory()) do if I.managed(name) then out[name]=item.enabled end end
    return out
end
function I.validate(snapshot)
    local out={}
    for name,wanted in pairs(snapshot) do
        if type(name)~="string" or type(wanted)~="boolean" then error("Invalid addon activation state.") end
        if I.managed(name) and not protected[name] then out[name]=wanted end
    end
    return out
end
function I.apply(snapshot)
    if NS.U.database().settings.modes.addons=="OFF" then return false end
    local inventory=I.inventory();local desired=I.validate(snapshot);local required={}
    local function dependencies(name,seen)
        if not GetAddOnDependencies then return end
        seen=seen or {};if seen[name] then return end;seen[name]=true
        for _,dependency in ipairs({GetAddOnDependencies(name)}) do
            if inventory[dependency] then required[dependency]=true;dependencies(dependency,seen) end
        end
    end
    -- Preserve dependencies of every addon that will remain enabled, including unmanaged addons.
    for name,item in pairs(inventory) do
        if protected[name] or desired[name]==true or desired[name]==nil and item.enabled then dependencies(name) end
    end
    local function canEnable(name,seen)
        if not GetAddOnDependencies then return true end
        seen=seen or {};if seen[name] then return true end;seen[name]=true
        for _,dependency in ipairs({GetAddOnDependencies(name)}) do
            local item=inventory[dependency]
            if not item or not(item.enabled or desired[dependency]==true) or not canEnable(dependency,seen) then return false end
        end
        return true
    end
    local changed=false
    for name,wanted in pairs(desired) do
        local item=inventory[name]
        if item and wanted~=item.enabled then
            if wanted and EnableAddOn and canEnable(name) then EnableAddOn(name);changed=true
            elseif not wanted and DisableAddOn and not required[name] then DisableAddOn(name);changed=true end
        end
    end
    return changed
end
