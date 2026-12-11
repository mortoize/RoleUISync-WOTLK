local _, NS = ...
local U = NS.U
local preparation=NS.preferencePreparation
local function applyValidation(adapter,snapshot)
    return preparation and preparation.validate(adapter,snapshot) or adapter.validate(snapshot)
end
local P = NS.preferences
local anchor = P.enum("TOPLEFT TOP TOPRIGHT LEFT CENTER RIGHT BOTTOMLEFT BOTTOM BOTTOMRIGHT")
P.anchor = anchor
local B, N, S = "boolean", "number", "string"
local positive = function(value) return type(value) == "number" and value > 0 end

local function register(id, schema, roots, guard, check)
    local adapter = {}
    local prepared=preparation and preparation.enabled(id)
    NS.adapters[id] = adapter
    adapter.canApply=function() if guard then guard() end end
    function adapter.validate(snapshot)
        local clean = P.select(snapshot, schema, id)
        if check then check(clean) end
        return clean
    end
    function adapter.capture()
        local live = roots()
        if live then return adapter.validate(live) end
    end
    function adapter.apply(snapshot)
        local live = roots()
        if not live then return false end
        local desired = prepared and applyValidation(adapter,snapshot) or adapter.validate(snapshot)
        local before = adapter.validate(live)
        local changed = false
        for group, value in pairs(desired) do
            if live[group] and not P.equal(before[group], value) then
                if not changed then
                    if U.combat() then error("Leave combat before applying addon preferences.") end
                    if guard then guard() end
                end
                P.patch(live[group], before[group], value)
                changed = true
            end
        end
        return changed
    end
end

local function elv() return ElvUI and ElvUI[1] end
local language = P.enum("auto enUS huHU deDE frFR esES esMX ruRU koKR zhCN zhTW hu en HU EN enGB")
local dkpAmount = P.range(0, 100, true)
local failRule = {enabled=B, severity=P.enum("MINOR MEDIUM MAJOR WIPE"), dkp=dkpAmount}
register("raidfails", {
    settings={enabled=B, maxPulls=P.range(5,50,true), maxRaids=P.range(1,3,true), autoReview=B},
    rules={failRule}, externalSources={B},
    afterEncounter={report=B, channel=P.enum("SELF RAID PARTY SAY"), timing=P.enum("AFTER_ENCOUNTER AFTER_REVIEW"),
        results=P.enum("BOTH KILL WIPE"), empty=B},
    dkp={enabled=B, mode=P.enum("REVIEW AUTO"), cap=dkpAmount},
    character={x=N, y=N, uiWidth=P.range(480,10000),uiHeight=P.range(420,10000),compactLayoutVersion=N,minimap={hide=B, minimapPos=N, radius=N}},
}, function()
    local m = MortoizesRaidFails
    if m and m.db and type(m.db.schema)=="number" and m.db.schema>=1 and m.db.schema<=3 and m.char then
        return {settings=m.db, character=m.char, rules=m.db.rules, externalSources=m.db.externalSources,
            afterEncounter=m.db.afterEncounter, dkp=m.db.dkp}
    end
end, function()
    local m = MortoizesRaidFails
    if m.db.current or m.reportQueue or m.pendingReview then error("Finish the Raid Fails encounter or pending report/review first.") end
end, function(value)
    if (value.settings and not value.settings.maxPulls and not value.settings.maxRaids) or (value.dkp and not value.dkp.cap) then
        error("Incomplete Raid Fails settings.")
    end
end)

-- Old templates predate RAID retention. Missing new fields must not reset it.
local applyRaidFails=NS.adapters.raidfails.apply
function NS.adapters.raidfails.apply(snapshot)
    if snapshot.settings and snapshot.settings.maxRaids==nil then
        snapshot=U.shallow(snapshot);snapshot.settings=U.shallow(snapshot.settings)
        local m=MortoizesRaidFails
        snapshot.settings.maxRaids=m and m.db and m.db.maxRaids
    end
    return applyRaidFails(snapshot)
end

register("deathroll", {settings={
    gameMode=P.enum("REVERSE CLASSIC ELIMINATION FREE"), oneMeans=P.enum("WIN LOSE"), betMode=P.enum("POT WINNER_TAKES LOSER_PAYS"),
    startRoll=P.range(2,1000000,true), minRoll=P.range(1,999999,true), betGold=P.range(0,100000,true),
    betSilver=P.range(0,99,true), betCopper=P.range(0,99,true), timeoutSeconds=P.range(0,300,true),
    autoJoin=B, validateRange=B, lockParticipants=B, requireJoinRequest=B, autoReportResult=B, timeoutEnabled=B,
    commEnabled=B, acceptRemoteSync=B, reportChannel=P.enum("AUTO SAY PARTY RAID SELF"), watchScope=P.enum("SAY PARTY RAID NEARBY"),
    inviteScope=P.enum("TARGET PARTY RAID"), language=P.enum("auto enUS huHU deDE frFR esES esMX ruRU koKR zhCN zhTW hu en HU EN enGB"), soundEnabled=B, showCountdown=B,
    lockFrame=B, minimapEnabled=B, minimapAngle=N, scale=P.range(0.7,1.5), point=anchor, relativePoint=anchor, x=N, y=N,
    countdownPoint=anchor, countdownRelativePoint=anchor, countdownX=N, countdownY=N,
}}, function()
    local m = elv() and elv().DeathRollMate
    if m and m.initialized and type(DeathRollMateDB) == "table" then return {settings=DeathRollMateDB} end
end, function()
    if elv().DeathRollMate:IsPlaying() then error("Finish the DeathRollMate game before applying its settings.") end
end)

register("inspectdata", {account={
    ElvUI_InspectDataLanguage=language, ElvUI_InspectDataSettings={group=B, target=B, mouseover=B},
}}, function()
    if elv() and elv().InspectData then return {account=_G} end
end)

-- Preserve the saved choice, including auto; resolving it on the source would
-- incorrectly force that client's language onto a different follower client.
local playerAliasLanguage=P.enum("auto enUS huHU deDE frFR esES esMX ruRU koKR zhCN zhTW hu en HU EN enGB")
register("playeralias", {settings={enabled=B, chat=B, scanOnLogin=B}, account={ElvUI_PlayerAliasLanguage=playerAliasLanguage}}, function()
    if elv() and elv().PlayerAliasService and type(ElvUIPlayerAliasDB) == "table" then
        return {settings=ElvUIPlayerAliasDB, account=_G}
    end
end)

register("gearlenslanguage", {account={ElvUI_GearLensLanguage=language}}, function()
    if elv() and elv().GearLens then return {account=_G} end
end)

register("grm", {
    settings={includeFormer=B, includeOfficerNotesInSearch=B, profileCaptureEnabled=B, profileCaptureMouseover=B,
        profileCaptureTarget=B, armoryUrlTemplate=S, minimap=B, debug=B, syncEnabled=B, autoSync=B, syncInterval=positive,
        maxAuditEntries=positive, maxJournalEntries=positive, maxConflicts=positive},
    character={window={point=anchor, relativePoint=anchor, x=N, y=N}, minimapAngle=N, rc11Minimap={angle=N, hidden=B},
        rosterFilters={membership=S, presence=S, activity=S}, rosterSort={key=S, ascending=B}},
    account={ElvUI_GRMLanguage=language},
}, function()
    if GRM335 and GRM335DB and GRM335DB.schema == 1 and type(GRM335CharDB) == "table" and type(GRM335DB.settings) == "table" then
        return {settings=GRM335DB.settings, character=GRM335CharDB, account=_G}
    end
end)

local window = {point=anchor, relative=anchor, x=N, y=N}
register("guilddkp", {
    settings={bidBarLocked=B, showAll=B, catalog=P.enum("Merfin Atlas"), helpLanguage=P.enum("HU EN"), lmHelpLanguage=P.enum("HU EN")},
    positions={player=window, rl=window, management=window, operations=window, history=window, catalog=window, form=window, lists=window,launcher=window},
}, function()
    local db = ElvUI_MortoizeGuildDKPDB
    local saved = db and db.characters and db.characters[(GetRealmName() or "") .. "/" .. (UnitName("player") or "")]
    if saved and type(saved.settings) == "table" and type(saved.positions) == "table" then
        return {settings=saved.settings, positions=saved.positions}
    end
end, nil, function(value)
    for _, position in pairs(value.positions or {}) do
        if not (position.point and position.relative and position.x and position.y) then error("Incomplete GuildDKP window position.") end
    end
end)

function NS.guardRaidHelper()
    local m=MortoizesRaidHelper
    if m.nativeActive or m.nativeSession or #(m.nativeQueue or {})>0 then error("Finish the Raid Helper Calendar operation first.") end
    for key,frame in pairs(m.windows or {}) do
        if frame.mover and frame.mover:IsShown() or
            (key=="Event" or key=="Signup" or key=="Publish" or key=="Conflict" or key=="Guest") and frame:IsShown() then
            error("Close the Raid Helper editor or panel mover first.")
        end
    end
end
local helperBinding=P.enum("none calendar settings signup new help sync")
register("raidhelper", {settings={language=P.enum("auto enUS huHU deDE frFR esES esMX ruRU koKR zhCN zhTW hu en HU EN enGB"),view=P.enum("list week month"),
    rowHeight=P.range(22,32,true),scale=P.range(.75,1.25),ownFilter=B,minimap=B,angle=N,
    bindings={left=helperBinding,right=helperBinding,middle=helperBinding,shift=helperBinding,alt=helperBinding}}},function()
    local m=MortoizesRaidHelper
    if m and m.db and not m.blocked and type(m.profile)=="table" then return {settings=m.profile} end
end,NS.guardRaidHelper)

local popup = {DisablePopup=B, PopupSizeRate=positive, PopupLeft=N, PopupTop=N, PopupWidth=positive, PopupHeight=positive}
register("visualplan", {standalone=popup, mrt=popup}, function()
    local standalone = VMTR_WotLK_Visual_Plan and VMTR_WotLK_Visual_Plan.VisNote
    local mrt = VMRT and VMRT.VisNote
    if standalone or mrt then return {standalone=standalone, mrt=mrt} end
end)
