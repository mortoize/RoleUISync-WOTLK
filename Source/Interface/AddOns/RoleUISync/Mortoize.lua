local _, NS = ...
local preparation=NS.preferencePreparation
local function applyValidation(adapter,snapshot)
    return preparation and preparation.validate(adapter,snapshot) or adapter.validate(snapshot)
end
local U, A = NS.U, NS.adapters

local P = NS.preferences
-- Keep fields introduced after 0.4.8 in optional sections. Earlier snapshots
-- have no opinion about those fields, even when an unrelated setting changes.
local B, N = "boolean", "number"
local raidDisplay = {
    callView=P.enum("self all"), buffWatch={consumablePartyAlerts=B}, paladins={enabled=B,automatic=B},
    bossPanel={enabled=B, locked=B, follow=B, visibility=P.enum("instance raid"), columns=P.range(1,4,true),
        width=P.range(140,400), height=P.range(20,72), iconSize=P.range(16,64), fontSize=P.range(9,20),
        showTitle=B, iconsOnly=B, hoverNames=B, gap=P.range(0,20), scale=P.range(0.5,2), alpha=P.range(0.2,1),
        point=P.anchor, relativePoint=P.anchor, x=N, y=N},
}
local auctionDisplay = {
    browsePriceBasis=P.enum("average history current"), bidDiscount=P.range(0,99,true), autoOpen=B,
    showVendorSupplies=B, vendorAutobuy=B, showBankSupplies=B, showAHSupplies=B, followReagents=B, queueComponents=B,
    workshopTooltips=B, showCraftCounts=B, showBankAltCounts=B, showRequiredLevel=B, showDifficultyText=B,
    showRecipeNotes=B, showRecipeCrafters=B, showRecipeStock=B, showRecipeTooltip=B, compactGuide=B,
    groupRecipes=B, searchRecipeDetails=B, recipeSort="string", recipeReverse=B, allQueueSupplies=B,
    workshopScale=P.range(60,140), workshopOpacity=P.range(40,100), workshopPosition={x=N,y=N},
    RecipesIconAngle=N, GuideIconAngle=N,
}

local raidFields = {"language","sound","enabled","automatic","assignmentView"}
local panelFields = {"enabled","visibility","officersOnly","locked","scale","rowHeight","nameWidth","columns","alpha","x","y","iconSide","handlePosition","abilityColumns","growth","horizontalGap","verticalGap","playerGap","solo","party","ownDefenses","showNames","relativePoint","edgeAnchored","point"}
local personalFields = {"enabled","size","gap","columns","x","y","locked","targetWidth","scale","alpha","horizontalGap","verticalGap","growth","handlePosition","visibility","solo","party","point","relativePoint","visibilityVersion"}
local buffFields = {"enabled","alerts","showSolo","showParty","showRaid","locked","size","gap","columns","scale","x","y","point","relativePoint","lead","repeatSeconds"}
local auctionFields = {"professionFarm","professionVendor","professionRefreshMinutes","language","scanMode","days","staleDays","ledgerDays","months","tooltip","market","budget","undercut","duration","stack","keep","minimum","normal","maximum","below","absent","percent","scale","sellStrategy"}

local function selectScalars(source, fields)
    if type(source)~="table" then error("Invalid addon preferences.") end
    local out=U.select(source,fields)
    for _,value in pairs(out) do
        local t=type(value)
        if t~="boolean" and t~="string" and t~="number" then error("Invalid addon preference value.") end
        if t=="number" and (value~=value or value==math.huge or value==-math.huge) then error("Invalid addon preference number.") end
    end
    return out
end
local function raid()
    local m=MortoizesRaidCooldowns
    return m and type(m.db)=="table" and m.db.schema==1 and m
end
local function auctions()
    local m=MortoizesAuctions
    return m and type(m.db)=="table" and m.db.schema==1 and type(m.db.settings)=="table" and m
end
local function idle(m, kind)
    if U.combat() then error("Leave combat before applying addon preferences.") end
    if kind=="raid" then
        if m.active or m.armed or m.observedEncounter or m.groupCombat or m.bossDragging or m.commandDragging or m.personalDragging or m.buffDragging then error("Finish the encounter or panel move before applying Raid Cooldowns preferences.") end
    elseif m.ah then
        error("Close the auction house before applying Auctions preferences.")
    elseif m.scan or m.trade or m.procurement or (m.jobs and m.jobs.commit) then
        -- Match the native preference guard. Bag/mail reads, profession views and
        -- routine maintenance are not an open auction house or active trade.
        error("Finish the active Auctions scan, trade or acquisition before applying preferences.")
    elseif m.recipePicker and m.recipePicker.draggingWorkshop then
        error("Finish moving the Auctions workshop before applying preferences.")
    elseif m.ActiveCraftQueue then
        local craft=m:ActiveCraftQueue()
        if craft and (craft.armed or craft.cast) then error("Finish the active craft before applying Auctions preferences.") end
    end
end

A.raidcooldowns={}
A.raidcooldowns.canApply=function()local m=raid();if m then idle(m,"raid")end end
function A.raidcooldowns.validate(snapshot)
    local out={settings=selectScalars(snapshot.settings,raidFields)}
    for key,fields in pairs({commandPanel=panelFields,personalActions=personalFields,buffWatch=buffFields}) do
        if snapshot[key]~=nil then out[key]=selectScalars(snapshot[key],fields) end
    end
    if snapshot.commandPanel and snapshot.commandPanel.hidden~=nil then
        if type(snapshot.commandPanel.hidden)~="table" then error("Invalid hidden ability preferences.") end
        out.commandPanel.hidden={}
        for key,value in pairs(snapshot.commandPanel.hidden) do
            if type(key)~="string" or type(value)~="boolean" then error("Invalid hidden ability preference.") end
            out.commandPanel.hidden[key]=value
        end
    end
    if snapshot.display~=nil then
        out.display=P.select(snapshot.display,raidDisplay,"Raid Cooldowns")
        out.display.buffWatch=out.display.buffWatch or {}
    end
    return out
end
function A.raidcooldowns.capture()
    local m=raid();if not m then return end
    return A.raidcooldowns.validate({settings=m.db,commandPanel=m.db.commandPanel or {},personalActions=m.db.personalActions or {},buffWatch=m.db.buffWatch or {},display=m.db})
end
function A.raidcooldowns.apply(snapshot)
    local m=raid();if not m then return false end
    local value=applyValidation(A.raidcooldowns,snapshot)
    local before=A.raidcooldowns.capture()
    -- Only compare sections the source actually captured.
    local same=true
    for key,part in pairs(value) do if not P.equal(before[key],part) then same=false end end
    if same then return false end
    idle(m,"raid")
    local changed=U.patch(m.db,value.settings,raidFields)
    for _,key in ipairs({"commandPanel","personalActions"}) do
        if value[key] and not U.equal(before[key],value[key]) then
            m.db[key]=m.db[key] or {}
            changed=U.patch(m.db[key],value[key],key=="commandPanel" and panelFields or personalFields) or changed
            if key=="commandPanel" then changed=U.patch(m.db[key],value[key],{"hidden"}) or changed end
            if not next(m.db[key]) then m.db[key]=nil end
        end
    end
    -- Missing buffWatch in a legacy template means "not captured", not reset.
    -- New captures include an empty table when absent, preserving transaction rollback.
    if value.buffWatch then
        m.db.buffWatch=m.db.buffWatch or {}
        changed=U.patch(m.db.buffWatch,value.buffWatch,buffFields) or changed
    end
    if value.display and not P.equal(before.display,value.display) then
        P.patch(m.db,before.display,value.display)
        changed=true
    end
    -- Native frame/language initialization is completed by the existing reload prompt.
    return changed
end

A.auctions={}
A.auctions.canApply=function()local m=auctions();if m then idle(m,"auctions")end end
function A.auctions.validate(snapshot)
    local out={settings=selectScalars(snapshot.settings,auctionFields)}
    if snapshot.workshop~=nil then out.workshop=P.select(snapshot.workshop,auctionDisplay,"Auctions") end
    return out
end
function A.auctions.capture()
    local m=auctions();if not m then return end
    return A.auctions.validate({settings=m.db.settings,workshop=m.db.settings})
end
function A.auctions.apply(snapshot)
    local m=auctions();if not m then return false end
    local value=applyValidation(A.auctions,snapshot)
    local before=A.auctions.capture()
    local workshopChanged=value.workshop and not P.equal(before.workshop,value.workshop)
    if not workshopChanged and U.equal(before.settings,value.settings) then return false end
    idle(m,"auctions")
    if workshopChanged then P.patch(m.db.settings,before.workshop,value.workshop) end
    U.patch(m.db.settings,value.settings,auctionFields)
    return true
end
