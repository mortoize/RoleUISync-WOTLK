local _,NS=...
local preparation=NS.preferencePreparation
local function applyValidation(adapter,snapshot)
    return preparation and preparation.validate(adapter,snapshot) or adapter.validate(snapshot)
end
local U,P=NS.U,NS.preferences
local adapter=NS.adapters.raidcooldowns
local validate,capture,apply=adapter.validate,adapter.capture,adapter.apply
local B,N="boolean","number"
local function password(value)
    return type(value)=="string"and #value>0 and #value<=64
        and value==value:match("^%s*(.-)%s*$")and not value:find("[\r\n|]")
end
local function ranks(value)
    if type(value)~="table" then return false end
    for key,enabled in pairs(value) do
        if type(key)~="number" or key%1~=0 or key<1 or key>32 or type(enabled)~="boolean" then return false end
    end
    return true
end
local notification={enabled=B,warning=B,sound=P.range(0,3,true),
    voice=P.enum("none defensive carefly tauntboss dispelnow targetyou"),bar=B,countdown=P.range(0,5,true),prewarn=B}
local schema={settings={
    helpLanguage=P.enum("huHU enUS"),
    raidTools={watchOpenVersion=P.range(1,1,true)},
    healerMana={warnings=B,onlyCombat=B,lowWarning=B,criticalWarning=B,
        lowSound=P.range(0,3,true),criticalSound=P.range(0,3,true)},
    notifications={own={notification},others={notification}},
    bossSummary={point=P.anchor,relativePoint=P.anchor,x=N,y=N,
        scale=function(v)return type(v)=="number"and v>0 end},
    buffWatch={hidden={B}},
    raidManagement={invites={guildChat=B,whisper=B,guild=B,friends=B,anyone=B,rankFilter=B,
        minimumLevel=P.range(1,80,true),maximum=P.range(2,40,true),password=password,
        passwordVersion=P.range(1,1,true),ranks=ranks,
        -- Old word/code are native migration input. Preserve them for old
        -- sources and rollback; a captured passwordVersion=1 keeps one password.
        word="string",code="string"}},
},movers={MRC_RaidOperationsMover=function(v)return type(v)=="string"and #v<=1024 end}}

local function roots(writing)
    local m=MortoizesRaidCooldowns
    if not m or type(m.db)~="table"or m.db.schema~=1 then return end
    local e=ElvUI and ElvUI[1];local profile=e and(e.data and e.data.profile or e.db)
    if profile and writing then profile.movers=profile.movers or {} end
    return {settings=m.db,movers=profile and profile.movers}
end
local function project(live)
    return U.copy(P.select(live,schema,"Raid Cooldowns current preferences"))
end
function adapter.validate(snapshot)
    local clean=validate(snapshot)
    if snapshot.raidPreferencesV2~=nil then clean.raidPreferencesV2=project(snapshot.raidPreferencesV2) end
    local mana=clean.layout and clean.layout.settings and clean.layout.settings.healerMana
    if mana and mana.low and mana.critical and mana.critical>=mana.low then
        error("Raid Cooldowns critical mana must be below low mana.")
    end
    return clean
end
function adapter.capture()
    local value=capture();local live=value and roots(false)
    if live then value.raidPreferencesV2=project(live) end
    return value and adapter.validate(value)
end
local function invites(value)
    return value and value.settings and value.settings.raidManagement and value.settings.raidManagement.invites
end
local function guard(inviteChange)
    local m=MortoizesRaidCooldowns
    if U.combat() then error("Leave combat before applying Raid Cooldowns preferences.") end
    if m.active or m.armed or m.observedEncounter or m.groupCombat or m.premadeSession or m.raidOperation
        or m.toolsMovePreview or m.bossDragging or m.commandDragging or m.personalDragging or m.buffDragging or m.pendingPanelStop then
        error("Finish the encounter, panel move or raid operation first.")
    end
    for _,frame in pairs(m.panelPositions or {}) do
        if frame.mrcDragging or frame.mover and frame.mover:IsShown() then error("Finish moving Raid Cooldowns panels first.") end
    end
    if inviteChange and(m.autoInviteEnabled or #(m.inviteQueue or {})>0 or next(m.invitePending or {}) or #(m.inviteAuthWait or {})>0)then
        error("Stop AutoInvite and finish pending invitations before changing its preferences.")
    end
end
NS.guardRaidCooldowns=guard
function adapter.apply(snapshot)
    local live=roots(false);if not live then return false end
    local desired=applyValidation(adapter,snapshot);local before=adapter.capture()
    local different=false
    for key,value in pairs(desired) do if not P.equal(before[key],value) then different=true end end
    if different then
        guard(desired.raidPreferencesV2 and not P.equal(invites(before.raidPreferencesV2),invites(desired.raidPreferencesV2)))
    end
    local changed=apply(desired)
    if desired.raidPreferencesV2 and not P.equal(before.raidPreferencesV2,desired.raidPreferencesV2) then
        live=roots(true)
        for key,old in pairs(before.raidPreferencesV2) do
            if desired.raidPreferencesV2[key]==nil and live[key] then P.patch(live[key],old,{});changed=true end
        end
        for key,value in pairs(desired.raidPreferencesV2) do
            if live[key] then P.patch(live[key],before.raidPreferencesV2[key]or {},value);changed=true end
        end
    end
    return changed
end
