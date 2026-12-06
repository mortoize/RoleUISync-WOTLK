local _,NS=...
local U,A=NS.U,NS.adapters
local layoutFields={"FI","FO","Lk"}
for _,prefix in ipairs({"","_","Min","Max","MaxB","MaxC"})do
    for _,suffix in ipairs({"A","X","Y","W","H","L","S"})do layoutFields[#layoutFields+1]=prefix..suffix end
end
local mapFields={"NXDotRaidScale","NXDotPalScale","NXDotPartyScale","NXDotZoneScale","NXShowUnexplored","NXUnexploredAlpha",
    "NXIconNavScale","NXIconScale","NXBackgndAlphaFade","NXBackgndAlphaFull","NXMMDockScale","NXMMDockScaleBG","NXMMAlpha",
    "NXDetailScale","NXDetailAlpha","NXPOIAtScale","NXAutoScaleOn","NXAutoScaleMax","NXAutoScaleMin","NXMMDockAlpha","NXMMDockOnAtScale","NXKillShow"}
local punkFields={"enabled","hudEnabled","sanctuary","attackerWarnings","warningCooldown","historyMax","max","ttl","hudWidth","hudRowHeight"}
local gatheringFields={"references","observedOnly","skillFilter","showH","showM","showF","showG","showT"}
local P = NS.preferences
local socialSize={W=P.range(1,10000),H=P.range(1,10000)}
NS.carboniteSocialSchema={{pals=socialSize,punks=socialSize,comm=socialSize,friends=socialSize,who=socialSize,guild=socialSize,chat=socialSize,raid=socialSize}}
local gatherDisplay = {helpLanguage=P.enum("hu en"), gathering={
    builtin="boolean", allCreatures="boolean", showW="boolean", showD="boolean", showS="boolean",
    mode=P.enum("professions all custom"), fishingMode=P.enum("nearest schools"),
}}
local function active()
    return type(Nx)=="table"and type(Nx.Win)=="table"and type(Nx.GeD)=="function"
end
local function currentWindows()
    if not active()then return nil end
    local ok,value=pcall(Nx.GeD,Nx,"Win")
    return ok and type(value)=="table"and value or nil
end
local function scalar(value)
    local kind=type(value)
    return kind=="boolean"or kind=="string"and #value<=1024 or kind=="number"and value==value and math.abs(value)<math.huge
end
local function options(source,predicate)
    local out={}
    for key,value in pairs(source or {})do if type(key)=="string"and key~="Version"and scalar(value)and(not predicate or predicate(key))then out[key]=value end end
    return out
end
local function windowObjects()
    local out={}
    for key,value in pairs(Nx and Nx.Win and Nx.Win.Win2 or {})do
        local win=type(key)=="table"and key or type(value)=="table"and value
        if win and type(win.Nam)=="string"then out[win.Nam]=win end
    end
    return out
end
function NS.isCarboniteFrame(name,frame)
    if not active()then return false end
    if frame.NxW then return true end
    for key,value in pairs(Nx.Win.Win2 or {})do
        local win=type(key)=="table"and key or type(value)=="table"and value
        if win and win.Nam==name then return true end
    end
    return false
end
A.carbonite={}
function A.carbonite.capture()
    local windows=currentWindows()
    if not windows then return nil end
    local out={windows={},socialSizes={}}
    for name,record in pairs(windows)do
        if type(name)=="string"and type(record)=="table"then
            out.windows[name]=U.select(record,layoutFields)
            if type(record.MCRSocialSizes)=="table" then out.socialSizes[name]=record.MCRSocialSizes end
        end
    end
    out.socialSizes=P.select(out.socialSizes,NS.carboniteSocialSchema,"Carbonite tab sizes")
    return out
end
function A.carbonite.apply(snapshot)
    local windows=currentWindows()
    if not windows then return false end
    local objects=windowObjects()
    for name,position in pairs(snapshot.windows or {})do
        local record=windows[name]
        if type(record)~="table"then record={};windows[name]=record end
        if U.patch(record,position,layoutFields)or NS.forceRefresh then
            local win=objects[name]
            if win then
                win.SaD=record
                -- Native SetLayoutMode first saves the OLD visible position via
                -- RLD. Suppress that one write so it cannot erase the new layout.
                local oldMode=win.LaM;win.LaM=nil
                local ok,problem=pcall(win.SetLayoutMode,win,1)
                if not ok then win.LaM=oldMode;error(problem)end
                if record.FI~=nil then win.BFI=record.FI end
                if record.FO~=nil then win.BFO=record.FO end
            end
        end
    end
    local changed=false
    if snapshot.socialSizes then
        local sizes=P.select(snapshot.socialSizes,NS.carboniteSocialSchema,"Carbonite tab sizes")
        for name,tabs in pairs(sizes) do
            local record=windows[name]
            if type(record)=="table" then
                record.MCRSocialSizes=record.MCRSocialSizes or {}
                for tab,size in pairs(tabs) do
                    if not P.equal(record.MCRSocialSizes[tab],size) then record.MCRSocialSizes[tab]=U.copy(size);changed=true end
                end
            end
        end
    end
    return changed
end

local function revisited()
    local m=MortoizeCarboniteRevisited
    return m and not m.blocked and active()and m or nil
end
local function legacy()
    return type(MCRLegacyData)=="table"and MCRLegacyData or nil
end
local function uiOption(key)
    -- Native option descriptors identify preferences, not quest/gathering data.
    return Nx.OpV and type(Nx.OpV[key])=="string"or key:match("^Font")or key:match("^Skin")
end
local function elvSettings()
    local e=ElvUI and ElvUI[1]
    return e and e.db and e.db.carboniteRevisited
end
local function selectedSettings(value)
    if type(value)~="table"then return {}end
    return {elvSkin=value.elvSkin,elvFonts=value.elvFonts,gathering=type(value.gathering)=="table"and U.select(value.gathering,gatheringFields)or nil,punks=type(value.punks)=="table" and U.select(value.punks,punkFields) or nil}
end
A.revisited={}
function A.revisited.capture()
    if not revisited()then return nil end
    local m=revisited()
    if m.Punks and m.Punks.Settings then m.Punks:Settings() end
    if m.GatherSettings then m:GatherSettings() end
    local settings=elvSettings()
    local root=legacy();local out={settings=selectedSettings(settings),display=P.select(settings or {},gatherDisplay,"Carbonite display"),global=options(root and root.NXGOpts,uiOption),
        hud=options(root and root.NXHUDOpts),character=options(Nx.CuC and Nx.CuC.Opts,uiOption),maps={}}
    for id,map in pairs(type(MCRMapOpts)=="table"and MCRMapOpts.NXMaps or {})do
        if type(map)=="table"then out.maps[id]=U.select(map,mapFields)end
    end
    return out
end
local function patchPresent(target,source)
    if type(target)~="table"or type(source)~="table"then return false end
    local changed=false
    for key,value in pairs(source)do
        if not U.equal(target[key],value)then target[key]=U.copy(value);changed=true end
    end
    return changed
end
function A.revisited.validate(snapshot)
    local settings=snapshot.settings
    if type(settings)~="table"then error("Invalid Revisited settings.")end
    for _,key in ipairs({"elvSkin","elvFonts"})do if settings[key]~=nil and type(settings[key])~="boolean"then error("Invalid Revisited appearance flag.")end end
    if settings.gathering~=nil then
        if type(settings.gathering)~="table"then error("Invalid Revisited gathering display settings.")end
        for _,key in ipairs(gatheringFields)do if settings.gathering[key]~=nil and type(settings.gathering[key])~="boolean"then error("Invalid Revisited gathering display flag.")end end
    end
    if settings.punks~=nil then
        if type(settings.punks)~='table' then error('Invalid Revisited punk settings.') end
        for _,key in ipairs(punkFields) do
            local value=settings.punks[key]
            if value~=nil then
                if key=='enabled' or key=='hudEnabled' or key=='sanctuary' or key=='attackerWarnings' then
                    if type(value)~='boolean' then error('Invalid punk flag.') end
                elseif type(value)~='number' or not scalar(value) then error('Invalid punk size/limit.') end
            end
        end
    end
    for _,group in ipairs({"global","hud","character"})do
        if snapshot[group]~=nil and type(snapshot[group])~="table"then error("Invalid Revisited option group.")end
        for key,value in pairs(snapshot[group]or {})do if type(key)~="string"or not scalar(value)then error("Invalid Revisited option.")end end
    end
    if snapshot.maps~=nil and type(snapshot.maps)~="table"then error("Invalid Revisited maps.")end
    local maps={}
    for id,map in pairs(snapshot.maps or {})do
        if(type(id)~="number"and type(id)~="string")or type(map)~="table"then error("Invalid Revisited map preferences.")end
        maps[id]=U.select(map,mapFields)
        for _,value in pairs(maps[id])do if not scalar(value)then error("Invalid Revisited map value.")end end
    end
    return {settings=selectedSettings(settings),display=snapshot.display~=nil and P.select(snapshot.display,gatherDisplay,"Carbonite display") or nil,global=options(snapshot.global),hud=options(snapshot.hud),character=options(snapshot.character),maps=maps}
end
function A.revisited.apply(snapshot)
    local m=revisited();local root=legacy()
    if not m or not root then return false end
    local e=ElvUI and ElvUI[1]
    if not e or not e.db then return true end
    e.db.carboniteRevisited=e.db.carboniteRevisited or {}
    local settings=selectedSettings(snapshot.settings)
    local changed=false
    if snapshot.display~=nil then
        local desired=P.select(snapshot.display,gatherDisplay,"Carbonite display")
        local before=P.select(e.db.carboniteRevisited,gatherDisplay,"Carbonite display")
        if not P.equal(before,desired) then
            P.patch(e.db.carboniteRevisited,before,desired)
            changed=true
        end
    end
    for key,value in pairs(settings) do
        if type(value)=='table' then
            e.db.carboniteRevisited[key]=e.db.carboniteRevisited[key] or {}
            changed=patchPresent(e.db.carboniteRevisited[key],value) or changed
        else changed=patchPresent(e.db.carboniteRevisited,{[key]=value}) or changed end
    end
    root.NXGOpts=root.NXGOpts or {};root.NXHUDOpts=root.NXHUDOpts or {}
    changed=patchPresent(root.NXGOpts,options(snapshot.global,uiOption))or changed
    changed=patchPresent(root.NXHUDOpts,options(snapshot.hud))or changed
    if Nx.CuC then Nx.CuC.Opts=Nx.CuC.Opts or {};changed=patchPresent(Nx.CuC.Opts,options(snapshot.character,uiOption))or changed end
    if type(MCRMapOpts)=="table"then
        MCRMapOpts.NXMaps=MCRMapOpts.NXMaps or {}
        for id,map in pairs(snapshot.maps or {})do
            MCRMapOpts.NXMaps[id]=MCRMapOpts.NXMaps[id]or {}
            changed=patchPresent(MCRMapOpts.NXMaps[id],U.select(map,mapFields))or changed
        end
    end
    if changed or NS.forceRefresh then
        if Nx.Fon and Nx.Fon.Upd then Nx.Fon:Upd()end
        if Nx.Ski and Nx.Ski.Upd then Nx.Ski:Upd()end
        if m.ApplyAppearance then m:ApplyAppearance()end
        if m.Gathering and m.Gathering.Refresh then m.Gathering:Refresh()end
        if m.Punks then
            if m.Punks.Settings then m.Punks:Settings() end
            m.Punks.hudDirty=true
            if m.Punks.Tick then m.Punks:Tick() end
        end
        if m.RefreshConfig then m:RefreshConfig()end
    end
    return changed -- Some native options take effect during engine initialization.
end
NS.carboniteLayoutFields=layoutFields
NS.carboniteMapFields=mapFields
