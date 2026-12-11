local _,NS=...
local preparation=NS.preferencePreparation
local function applyValidation(adapter,snapshot)
    return preparation and preparation.validate(adapter,snapshot) or adapter.validate(snapshot)
end
local U,P,A=NS.U,NS.preferences,NS.adapters
local B,N="boolean","number"
local function profile()
    local e=ElvUI and ElvUI[1]
    return e and (e.data and e.data.profile or e.db)
end
-- A separate optional generation preserves pre-0.4.13 templates. An empty new
-- generation is a complete projection, so transaction rollback can clear fields
-- which were absent before apply without removing native/private siblings.
local function extend(id,schema,roots,guard)
    local adapter=A[id]
    local prepared=preparation and preparation.enabled(id)
    local validate,capture,apply=adapter.validate,adapter.capture,adapter.apply
    adapter.validate=function(snapshot)
        local clean=validate(snapshot)
        if snapshot.preferencesV1~=nil then
            clean.preferencesV1=U.copy(P.select(snapshot.preferencesV1,schema,id.." preferences"))
        end
        return clean
    end
    adapter.capture=function()
        local value=capture()
        local live=value and roots(false)
        if live then value.preferencesV1=U.copy(P.select(live,schema,id.." preferences")) end
        return value
    end
    adapter.apply=function(snapshot)
        local desired=prepared and applyValidation(adapter,snapshot) or adapter.validate(snapshot)
        local live=roots(false)
        local before=live and P.select(live,schema,id.." preferences")
        local different=live and desired.preferencesV1 and not P.equal(before,desired.preferencesV1)
        if different and U.combat() then error("Leave combat before applying addon preferences.") end
        if different and guard then guard() end
        -- The existing adapter owns its operation guards and native lifecycle.
        local changed=apply(desired)
        if different then
            live=roots(true)
            for key,value in pairs(desired.preferencesV1) do
                if live[key] then P.patch(live[key],before[key] or {},value);changed=true end
            end
            -- Captured roots may be empty: still restore any owned fields that
            -- a failed transaction introduced into a previously empty root.
            for key,value in pairs(before) do
                if desired.preferencesV1[key]==nil and live[key] then
                    P.patch(live[key],value,{})
                    changed=true
                end
            end
        end
        return changed
    end
end
extend("playeralias",{settings={main=B,grm=B,score=B,spec=B,professions=B,freshness=B}},function()
    local e=ElvUI and ElvUI[1]
    if e and e.PlayerAliasService and type(ElvUIPlayerAliasDB)=="table" then return {settings=ElvUIPlayerAliasDB} end
end)
local function names(value)
    if type(value)~="table" then return false end
    local n,seen=0,{}
    for key,name in pairs(value) do
        if type(key)~="number" or key%1~=0 or key<1 or key>512 or type(name)~="string" or #name<1 or #name>160 or seen[name] then return false end
        seen[name]=true;n=n+1
    end
    return n==#value
end
extend("revisited",{settings={
    favoritesLanguage=P.enum("hu en"),dockLayout=P.enum("vertical horizontal grid"),dockColumns=P.range(1,6,true),
    dockIconSize=P.range(16,48,true),dockGap=P.range(0,20,true),dockTrayGap=P.range(0,32,true),
    dockMainSize=P.range(28,64,true),dockExpanded=B,dockOrder=names,
}},function()
    local m=MortoizeCarboniteRevisited;local p=profile()
    if m and not m.blocked and p and type(p.carboniteRevisited)=="table" then return {settings=p.carboniteRevisited} end
end)
extend("deathroll",{settings={settlementPoint=P.anchor,settlementRelativePoint=P.anchor,settlementX=N,settlementY=N}},function()
    local e=ElvUI and ElvUI[1]
    if e and e.DeathRollMate and e.DeathRollMate.initialized and type(DeathRollMateDB)=="table" then return {settings=DeathRollMateDB} end
end,function()
    if ElvUI[1].DeathRollMate:IsPlaying() then error("Finish the DeathRollMate game before applying its settings.") end
end)
extend("guilddkp",{settings={bidBarWidth=P.range(300,800),uiLanguage=P.enum("HU EN"),
    minimapEnabled=B,minimapAngle=N,showBidWatches=B}},function()
    local db=ElvUI_MortoizeGuildDKPDB
    local c=db and db.characters and db.characters[GetRealmName().."/"..UnitName("player")]
    if c and type(c.settings)=="table" then return {settings=c.settings} end
end)
extend("gearlenslanguage",{settings={details={enabled=B,showScores=B,showBadges=B,showLegend=B}}},function()
    local e=ElvUI and ElvUI[1];local p=profile()
    if e and e.GearLens and p and type(p.gearLens)=="table" then return {settings=p.gearLens} end
end)
local function hours(value)
    if type(value)~="table" then return false end
    local n=0
    for key,hour in pairs(value) do
        if type(key)~="number" or key%1~=0 or key<1 or key>8 or type(hour)~="number" or hour~=hour or hour<0 or hour>8760 then return false end
        n=n+1
    end
    return n==#value
end
local thresholds={}
for _,kind in ipairs({"Mail expiry","Cooldown","Lockout","Calendar","Item timer","Imported"}) do thresholds[kind]=hours end
extend("grm",{personal={
    opacity=P.range(.4,1),windowSize={w=P.range(1,10000),h=P.range(1,10000)},
    itemTooltips=B,tooltipAllRealms=B,tooltipItemInfo=B,tooltipCurrentAccount=B,tooltipCurrentFaction=B,
    tooltipGuildBanks=B,tooltipSources=B,nodeTooltips=B,xpDisplay=P.enum("percent levels raw"),
    calendarMonday=B,calendarServerTime=B,viewSort={{column=P.range(1,128,true),descending=B}},collapsed={B},
    warnings={enabled=B,thresholds=thresholds},
}},function(writing)
    if not GRM335 or not GRM335.Personal or type(GRM335PersonalDB)~="table" then return end
    if writing then GRM335PersonalDB.settings=GRM335PersonalDB.settings or {} end
    return {personal=GRM335PersonalDB.settings}
end)
-- The compact list replaced the old mana bars. Keep the old dimensions valid
-- for historical templates while accepting the current native list defaults.
extend("raidcooldowns",{settings={healerMana={
    listLayoutVersion=P.range(1,1,true),fontSize=P.range(9,24),columns=P.range(1,8,true),
    growth=P.enum("up down left right"),columnGap=P.range(0,40),rowGap=P.range(0,12),showTitle=B,
}}},function()
    local m=MortoizesRaidCooldowns
    if m and m.db and m.db.schema==1 then return {settings=m.db} end
end,function()
    local m=MortoizesRaidCooldowns
    if m.active or m.armed or m.observedEncounter or m.groupCombat or m.toolsMovePreview or m.premadeSession or m.raidOperation
        or m.bossDragging or m.commandDragging or m.personalDragging or m.buffDragging then
        error("Finish the encounter, panel move or active raid operation first.")
    end
    for _,frame in pairs(m.panelPositions or {}) do
        if frame.mover and frame.mover:IsShown() then error("Finish moving Raid Cooldowns panels first.") end
    end
end)
