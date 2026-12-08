local _, NS = ...
local U = NS.U
local fields = {
    "xOffset", "yOffset", "anchorPoint", "selfPoint", "anchorFrameType",
    "anchorFrameFrame", "anchorFrameParent", "scale", "width", "height",
    "frameStrata", "grow", "align", "space", "stagger", "rowSpace",
    "columnSpace", "gridType", "gridWidth", "centerType", "radius",
    "rotation", "fullCircle", "arcLength", "limit", "useLimit",
}
local positionFields = {"xOffset", "yOffset", "anchorPoint", "selfPoint", "anchorFrameType", "anchorFrameFrame", "anchorFrameParent", "scale"}
local roles = { ["Main Panel"] = true, ["Top Panel"] = true, ["Resource Bars"] = true,
                ["Minor Cooldowns"] = true, ["Defensives"] = true, ["Cast Bar"] = true }
local WA = {}
NS.WA = WA
WA.fields=fields

local function displays()
    return WeakAurasSaved and WeakAurasSaved.displays
end

local function index(data)
    local byUID = {}
    for _, item in pairs(data or {}) do
        if item.uid then
            if byUID[item.uid]~=nil then byUID[item.uid]=false else byUID[item.uid]=item end
        end
    end
    return byUID
end

local function find(data, byUID, item, allowName)
    if item.uid and byUID[item.uid]==false then return nil end
    if item.uid and byUID[item.uid] then return byUID[item.uid] end
    if item.uid and not allowName then return nil end
    local candidate=data[item.id]
    if allowName and item.parent~=nil and candidate then
        if item.parent==false and candidate.parent or type(item.parent)=="string" and candidate.parent~=item.parent then return nil end
    end
    return candidate
end

function WA.validateAnchorIdentity(value)
    if type(value)~="table" or type(value.id)~="string" or value.id=="" or #value.id>1024
        or type(value.regionType)~="string" or #value.regionType>64
        or value.uid~=nil and (type(value.uid)~="string" or value.uid=="" or #value.uid>128)
        or value.parent~=nil and value.parent~=false and (type(value.parent)~="string" or #value.parent>1024) then
        error("Invalid aura anchor identity.")
    end
    return {id=value.id,uid=value.uid,regionType=value.regionType,parent=value.parent}
end
local function auraAnchor(values)
    -- Native WA reads this field only for SELECTFRAME. Other modes retain
    -- dormant references to old/deleted auras; these are not dependencies.
    -- Legacy snapshots without a mode keep their previous reference behavior.
    if values.anchorFrameType~=nil and values.anchorFrameType~="SELECTFRAME" then return nil end
    return type(values.anchorFrameFrame)=="string" and values.anchorFrameFrame:match("^WeakAuras:(.+)$")
end
local function anchorIdentity(data,values)
    local id=auraAnchor(values)
    local item=id and data[id]
    if item then return WA.validateAnchorIdentity({id=id,uid=item.uid,regionType=item.regionType,parent=item.parent or false}) end
end

function WA.capture()
    local data = displays()
    if not data then return nil end
    local out = { entries = {}, count = 0 }
    for id, item in pairs(data) do
        out.entries[id] = { id = id, uid = item.uid, parent=item.parent or false,regionType = item.regionType, values = U.select(item, fields) }
        out.entries[id].anchorIdentityV1=anchorIdentity(data,out.entries[id].values)
        out.count = out.count + 1
    end
    return out
end

-- Export only selected roots and their descendants; local recovery states keep
-- all geometry. Matching uses UID, including after a group rename.
function WA.filter(snapshot)
    local cfg=U.database().settings.wa
    if cfg.all then return snapshot end
    local data=displays();local out={entries={},count=0}
    for id,entry in pairs(snapshot.entries or {}) do
        local item,seen=data and data[id],{}
        while item and not seen[item.id] do
            seen[item.id]=true
            if cfg.roots[item.uid or item.id] then
                out.entries[id]=entry;out.count=out.count+1;break
            end
            item=item.parent and data[item.parent]
        end
    end
    return out
end

function WA.groups()
    local out={}
    for id,item in pairs(displays() or {}) do
        if not item.parent then out[#out+1]={id=id,uid=item.uid,key=item.uid or id} end
    end
    table.sort(out,function(a,b)return a.id<b.id end);return out
end

-- Optional Merfin adapter. No embedded character names or aura UIDs.
local classNames={DEATHKNIGHT="Death Knight",WARRIOR="Warrior",ROGUE="Rogue",MAGE="Mage",WARLOCK="Warlock",HUNTER="Hunter",PALADIN="Paladin",PRIEST="Priest",DRUID="Druid",SHAMAN="Shaman"}
function WA.panels()
    local out={}
    for id,item in pairs(displays() or {}) do
        if id:match("^%b[] Main Panel$") then out[#out+1]={id=id,uid=item.uid} end
    end
    table.sort(out,function(a,b)return a.id<b.id end);return out
end
function WA.project(snapshot,role)
    local data,cfg=displays(),U.database().settings.wa
    if not data or not cfg.merfin or not snapshot then return snapshot end
    local roots={}
    for id,item in pairs(data) do
        if id:find("[Merfin]",1,true)==1 then
            for class,name in pairs(classNames) do
                if id:find(name,1,true) then roots[id]=class end
            end
        end
    end
    local function rootOf(item)
        local seen={}
        while item and not seen[item.id] do
            if roots[item.id] then return item end
            seen[item.id]=true;item=item.parent and data[item.parent]
        end
    end
    local sourcePanel=data[cfg.sourcePanels[role] or ""]
    if not sourcePanel then
        local _,class=UnitClass("player")
        for _,entry in ipairs(WA.panels()) do
            local root=rootOf(data[entry.id])
            if root and roots[root.id]==class then sourcePanel=data[entry.id];break end
        end
    end
    if not sourcePanel then return snapshot end
    local prefix=sourcePanel.id:match("^(%b[])")
    local masterRoot=rootOf(sourcePanel)
    if not prefix or not masterRoot then return snapshot end
    local sourceRoles={}
    for id,item in pairs(data) do
        local p,r=id:match("^(%b[]) (.+)$")
        if p==prefix and roles[r] and rootOf(item)==masterRoot then sourceRoles[r]=item end
    end
    local result=U.shallow(snapshot);result.entries=U.shallow(snapshot.entries)
    for id,entry in pairs(result.entries or {}) do
        local target,source=data[id]
        if target and roots[id] and id~=masterRoot.id then source=data[masterRoot.id]
        elseif target and rootOf(target) then
            local p,r=id:match("^(%b[]) (.+)$")
            if p~=prefix and sourceRoles[r] and target.regionType==sourceRoles[r].regionType then source=sourceRoles[r] end
        end
        if source then
            local values=U.select(source,positionFields)
            local ref=values.anchorFrameFrame
            local targetRoot=target and rootOf(target)
            if ref=="WeakAuras:"..masterRoot.id and targetRoot then
                values.anchorFrameFrame="WeakAuras:"..targetRoot.id
            elseif ref and ref:find(prefix,1,true) then
                local targetPrefix=id:match("^(%b[])")
                if targetPrefix then
                    local at=ref:find(prefix,1,true)
                    ref=ref:sub(1,at-1)..targetPrefix..ref:sub(at+#prefix)
                end
                local targetID=ref:match("^WeakAuras:(.+)$")
                if targetID and data[targetID] then values.anchorFrameFrame=ref else values=nil end
            end
            if values then
                entry=U.shallow(entry);entry.values=U.shallow(entry.values);result.entries[id]=entry
                for _,key in ipairs(positionFields) do entry.values[key]=values[key] end
                entry.anchorIdentityV1=anchorIdentity(data,entry.values)
            end
        end
    end
    return result
end

function WA.apply(snapshot, noRefresh, options)
    local data = displays()
    if not data or not snapshot then return 0 end
    local byUID, changed = index(data), {}
    local stats={matched=0,byName=0,skipped=0,anchorSkipped=0}
    local plan,planned={},{}
    options=options or {}
    for _, entry in pairs(snapshot.entries or {}) do
        local item = find(data, byUID, entry,options.allowName)
        local values=entry.values
        local anchor=auraAnchor(values)
        if item and anchor then
            local savedAnchor=entry.anchorIdentityV1 or snapshot.entries[anchor]
            local resolved=savedAnchor and find(data,byUID,savedAnchor,options.allowName)
            if resolved and resolved.regionType==savedAnchor.regionType then
                values=U.shallow(values);values.anchorFrameFrame="WeakAuras:"..resolved.id
            else item=nil;stats.anchorSkipped=stats.anchorSkipped+1 end
        end
        if item and item.regionType == entry.regionType then
            local row={item=item,entry=entry,values=values};plan[#plan+1]=row;planned[item]=row
        else stats.skipped=stats.skipped+1 end
    end
    -- Resolve all references before changing geometry. Cycles (including a
    -- proposed anchor back into a child) cannot become partial application.
    local cycleState,cycleSeen={},#plan>0 and {} or nil
    local function cyclic(item,seen,level)
        if not item then return false end
        if cycleState[item]~=nil then return cycleState[item] end
        if seen[item] or level>128 then return true end
        seen[item]=true
        local values=planned[item] and planned[item].values or item
        local anchor=auraAnchor(values)
        -- Native SELECTFRAME self-reference falls back to the parent frame.
        if anchor==item.id then anchor=nil end
        local bad=cyclic(item.parent and data[item.parent],seen,level+1) or cyclic(anchor and data[anchor],seen,level+1)
        seen[item]=nil;cycleState[item]=bad;return bad
    end
    for _,row in ipairs(plan) do
        local item,entry=row.item,row.entry
        if cyclic(item,cycleSeen,0) then stats.skipped=stats.skipped+1;stats.anchorSkipped=stats.anchorSkipped+1
        else
            stats.matched=stats.matched+1
            if entry.uid and item.uid~=entry.uid then stats.byName=stats.byName+1 end
            local modified=U.patch(item,row.values,fields)
            local forced=NS.forceRefresh==true or (type(NS.forceRefresh)=="table" and NS.forceRefresh[item.uid or item.id])
            if modified or forced or options.force then changed[#changed+1]=item end
        end
    end
    NS.lastWAApplyStats=stats
    if stats.anchorSkipped>0 and U.log then U.log("WA positions skipped: unresolved or cyclic anchor identity ("..stats.anchorSkipped..").") end
    if not noRefresh and WeakAuras and WeakAuras.Add then
        local depths = {}
        local function depth(item, seen)
            if depths[item.id] then return depths[item.id] end
            seen = seen or {}
            if seen[item.id] then return 0 end
            seen[item.id] = true
            local value = 0
            if item.parent and data[item.parent] then value = depth(data[item.parent],seen)+1 end
            local anchor = auraAnchor(item)
            if anchor==item.id then anchor=nil end
            if anchor and data[anchor] then value = math.max(value,depth(data[anchor],seen)+1) end
            seen[item.id] = nil
            depths[item.id] = value
            return value
        end
        -- Refresh referenced anchors before the panels that depend on them.
        table.sort(changed, function(a,b)
            local ad,bd = depth(a),depth(b)
            if ad ~= bd then return ad < bd end
            return a.id < b.id
        end)
        for _, item in ipairs(changed) do WeakAuras.Add(item, true) end
    end
    return #changed,stats
end

function WA.editorOpen()
    return WeakAuras and WeakAuras.IsOptionsOpen and WeakAuras.IsOptionsOpen()
end

NS.adapters.wa = { capture = WA.capture, apply = WA.apply }
