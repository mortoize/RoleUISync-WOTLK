local _,NS=...
local preparation=NS.preferencePreparation
local function applyValidation(adapter,snapshot)
    return preparation and preparation.validate(adapter,snapshot) or adapter.validate(snapshot)
end
local U,P,A=NS.U,NS.preferences,NS.adapters
local function profile()
    local e=ElvUI and ElvUI[1]
    return e and (e.data and e.data.profile or e.db)
end
-- Missing generation means no opinion. An explicit empty projection can undo
-- newly introduced owned fields without replacing native/private tables.
local function extend(id,schema,roots,guard,refresh,generation)
    generation=generation or "preferencesV3"
    local adapter=A[id]
    local prepared=preparation and preparation.enabled(id)
    local validate,capture,apply=adapter.validate,adapter.capture,adapter.apply
    adapter.validate=function(snapshot)
        local clean=validate(snapshot)
        if snapshot[generation]~=nil then clean[generation]=U.copy(P.select(snapshot[generation],schema,id.." current preferences")) end
        return clean
    end
    adapter.capture=function()
        local value=capture();local live=value and roots()
        if live then value[generation]=U.copy(P.select(live,schema,id.." current preferences")) end
        return value
    end
    adapter.apply=function(snapshot)
        local desired=prepared and applyValidation(adapter,snapshot) or adapter.validate(snapshot);local live=roots()
        local before=live and P.select(live,schema,id.." current preferences")
        local different=live and desired[generation]~=nil and not P.equal(before,desired[generation])
        if different then
            if U.combat() then error("Leave combat before applying addon preferences.") end
            if guard then guard() end
        end
        local changed=apply(desired)
        if different then
            live=roots()
            for key,old in pairs(before) do
                if live[key] then P.patch(live[key],old,desired[generation][key] or {}) end
            end
            for key,value in pairs(desired[generation]) do
                if before[key]==nil and live[key] then P.patch(live[key],{},value) end
            end
            changed=true
        end
        if refresh and (changed or NS.forceRefresh) then refresh() end
        if different then
            -- Native refreshers may materialize default/empty owned containers.
            -- Keep the complete projection exact, especially during rollback.
            live=roots()
            local refreshed=live and P.select(live,schema,id.." current preferences")
            for key,value in pairs(refreshed or {}) do
                if live[key] then P.patch(live[key],value,desired[generation][key] or {}) end
            end
        end
        return changed
    end
end
extend("raidcooldowns",{settings={bossPanel={summaryButton="boolean"}}},function()
    local m=MortoizesRaidCooldowns
    if m and m.db and m.db.schema==1 then return {settings=m.db} end
end,function() NS.guardRaidCooldowns(false) end)
extend("raidcooldowns",{settings={buffWatch={hunterMana={enter=P.range(5,80,true),leave=P.range(20,100,true)}}}},function()
    local m=MortoizesRaidCooldowns
    if m and m.db and m.db.schema==1 then return {settings=m.db} end
end,function() NS.guardRaidCooldowns(false) end,nil,"preferencesV4")
-- Historical templates have no opinion about the newer personal thresholds.
-- Aspect assignments remain operational data, never UI sync.
local raidValidate=A.raidcooldowns.validate
function A.raidcooldowns.validate(snapshot)
    local clean=raidValidate(snapshot)
    local mana=clean.preferencesV4 and clean.preferencesV4.settings and clean.preferencesV4.settings.buffWatch
    mana=mana and mana.hunterMana
    if mana and mana.enter and mana.leave and mana.leave<mana.enter+5 then error("Viper mana thresholds need a gap of at least five percent.") end
    return clean
end
extend("gearlenslanguage",{profile={gearLens={characterScore="boolean",gsCompatibility="boolean",talentEditor="boolean"}}},function()
    local e=ElvUI and ElvUI[1];local p=profile()
    if e and e.GearLens and p then return {profile=p} end
end,nil,function()
    local lens=ElvUI[1].GearLens
    local p=profile();if not p or type(p.gearLens)~="table" then return end
    if lens.InstallGSCompatibility then lens:InstallGSCompatibility() end
    if lens.UpdateCharacterScores then lens:UpdateCharacterScores() end
    if lens.SyncLauncherPosition then lens:SyncLauncherPosition() end
    if lens.Settings and lens.SetAuditAttached then lens:SetAuditAttached(lens:Settings().ui.attached~=false) end
    if lens.WakeWorkspace then lens:WakeWorkspace() end
end)
extend("revisited",{profile={carboniteRevisited={spellbook={language=P.enum("hu en"),compact="boolean",
    width=P.range(1,10000),height=P.range(1,10000),rememberSearch="boolean",scope=P.enum("all category"),sort=P.enum("native name")}}}},function()
    local m=MortoizeCarboniteRevisited;local p=profile()
    if m and not m.blocked and m.Spellbook and p then return {profile=p} end
end,nil,function()
    local spellbook=MortoizeCarboniteRevisited.Spellbook
    if spellbook and spellbook.ProfileChanged then spellbook:ProfileChanged() end
end)
