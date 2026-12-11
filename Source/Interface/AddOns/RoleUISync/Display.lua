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
local function mover(value) return type(value)=="string" and #value<=1024 end
local owned={}
-- Captured by the newer optional Raid Cooldowns block, not legacy layout.
owned.MRC_RaidOperationsMover=true
local function movers(names)
    local schema={}
    for name in names:gmatch("%S+") do schema[name]=mover;owned[name]=true end
    return schema
end
local function withMovers(settings,group,writing)
    local p=profile()
    if p and writing then p.movers=p.movers or {} end
    return {settings=settings,movers=p and p.movers,display=group}
end
-- Generic Elv profiles preserve actual local geometry before switching;
-- dedicated adapters apply their Own/Common/Role policy afterwards.
NS.installDisplayMoverRetention(owned)
local function extend(id,schema,roots,guard)
    local adapter=A[id]
    local prepared=preparation and preparation.enabled(id)
    local validate,capture,apply=adapter.validate,adapter.capture,adapter.apply
    adapter.validate=function(snapshot)
        local clean=validate and validate(snapshot) or U.copy(snapshot)
        if snapshot.layout~=nil then clean.layout=P.select(snapshot.layout,schema,id.." display") end
        return clean
    end
    adapter.capture=function()
        local value=capture()
        if value then value.layout=P.select(roots(false) or {},schema,id.." display") end
        return value
    end
    adapter.apply=function(snapshot)
        local desired=prepared and applyValidation(adapter,snapshot) or adapter.validate(snapshot)
        local live=roots(false)
        local before=live and P.select(live,schema,id.." display")
        local different=live and desired.layout and not P.equal(before,desired.layout)
        if different then
            if U.combat() then error("Leave combat before applying display preferences.") end
            if guard then guard() end
        end
        local changed=apply(desired)
        if different then
            live=roots(true)
            for key,value in pairs(desired.layout) do
                if live[key] then P.patch(live[key],before[key] or {},value);changed=true end
            end
        end
        return changed
    end
end
local bindings={}
for _,key in ipairs({"LeftButton","RightButton","MiddleButton","ShiftLeftButton","ShiftRightButton","ShiftMiddleButton","CtrlLeftButton","CtrlRightButton","CtrlMiddleButton","AltLeftButton","AltRightButton","AltMiddleButton"}) do
    bindings[key]=P.enum("menu paladins composition tools buffs visual command personal movers options premade invites operations mana clock")
end
extend("raidcooldowns",{
    settings={
        raidTools={rows=P.range(1,3,true),enabled=B,scale=P.range(.5,1.5),gap=P.range(0,20),
            pullLeft=P.range(0,120),pullRight=P.range(0,120),pullMiddle=P.range(0,120),breakMinutes=P.range(1,60),
            autoPull=B,autoReady=B,closeCombat=B,chat=B,countdown=P.range(0,5),finalSound=P.range(0,3)},
        composition={enabled=B,scale=N,x=N,y=N,showCooldowns=B,minimapIcon=B,minimapAngle=N,bindings=bindings,launcherBindingsVersion=N},
        healerMana={enabled=B,scale=P.range(.5,2),width=P.range(120,650),rowHeight=P.range(14,60),low=P.range(2,100,true),critical=P.range(1,99,true)},
        combatClock={enabled=B,scale=P.range(.5,2),fontSize=P.range(12,48),decimals=B,onlyCombat=B,keepLast=B},
    },
    movers=movers("MRC_PaladinMover MRC_RaidToolsMover MRC_CompositionMover MRC_VisualPlanMover MRC_HealerManaMover MRC_CombatTimeMover MRC_ManagementMover"),
},function(writing)
    local m=MortoizesRaidCooldowns
    if m and m.db then return withMovers(m.db,nil,writing) end
end,function()
    local m=MortoizesRaidCooldowns
    if m.active or m.armed or m.observedEncounter or m.groupCombat or m.toolsMovePreview or m.premadeSession or m.raidOperation then error("Finish the encounter, panel move or active raid operation first.") end
    for _,frame in pairs(m.panelPositions or {}) do if frame.mover and frame.mover:IsShown() then error("Finish moving Raid Cooldowns panels first.") end end
end)
extend("auctions",{
    settings={launcherEnabled=B,companionAuto=B,companionDetached={recipes=B,guide=B,disenchant=B}},
    character={disenchant={showBagLauncher=B}},
    movers=movers("MortoizesAuctions_auctionMover MortoizesAuctions_launcherMover MortoizesAuctions_recipesMover MortoizesAuctions_guideMover MortoizesAuctions_disenchantMover"),
},function(writing)
    local m=MortoizesAuctions
    if m and m.db then
        local roots=withMovers(m.db.settings,nil,writing)
        local char=m.Character and m.db.characters and m.db.characters[m:Character()]
        if writing and char and not char.disenchant and m.DEConfig then m:DEConfig() end
        roots.character=char
        return roots
    end
end,function()
    local m=MortoizesAuctions
    if m.ah or m.scan or m.trade or m.procurement or m.jobs and m.jobs.commit then error("Finish the active Auctions operation first.") end
    for _,record in pairs(m.uiPositions or {}) do if record.dragging then error("Finish moving Auctions panels first.") end end
end)
extend("raidhelper",{
    movers=movers("MRH_CalendarMover MRH_EventMover MRH_SignupMover MRH_PublishMover MRH_ConflictMover"),
},function(writing)
    local m=MortoizesRaidHelper
    if m and m.db and not m.blocked and m.profile then return withMovers(nil,nil,writing) end
end,NS.guardRaidHelper)
extend("guilddkp",{
    movers=movers("MortoizeGuildDKP_playerMover MortoizeGuildDKP_managementMover MortoizeGuildDKP_operationsMover MortoizeGuildDKP_historyMover MortoizeGuildDKP_catalogMover MortoizeGuildDKP_listsMover MortoizeGuildDKP_launcherMover"),
},function(writing)
    local db=ElvUI_MortoizeGuildDKPDB
    if db and db.characters and db.characters[GetRealmName().."/"..UnitName("player")] then return withMovers(nil,nil,writing) end
end)
extend("gearlenslanguage",{
    settings={ui={attached=B,launcherEnabled=B}},
    movers=movers("MortoizeGearLens_auditMover MortoizeGearLens_launcherMover"),
},function(writing)
    local p=profile();local e=ElvUI and ElvUI[1]
    if e and e.GearLens then return withMovers(p and p.gearLens,nil,writing) end
end)
extend("revisited",{
    settings={listPageSize=function(value) return value==10 or value==25 or value==50 or value==100 end},
    movers=movers("MCRCarboniteButtonsMover MCRSpellbookMover MCRSpellbookPetMover"),
},function(writing)
    local m=MortoizeCarboniteRevisited;local p=profile()
    if m and not m.blocked then return withMovers(p and p.carboniteRevisited,nil,writing) end
end)
