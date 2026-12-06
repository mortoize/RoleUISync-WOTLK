local _,NS=...
local U=NS.U
local R={};NS.Retention=R
local function limit(db)
    local n=tonumber(db.settings.etalonHistoryLimit)
    if not n or n~=n or n==math.huge or n==-math.huge then n=3 end
    n=math.max(1,math.min(5,math.floor(n)))
    db.settings.etalonHistoryLimit=n
    return n
end
function R.trim(db)
    db=db or U.database();if type(db.templateHistory)~="table" then db.templateHistory={} end
    local keep=limit(db)
    for _,role in ipairs({"DPS","HEALER"}) do
        local history=db.templateHistory[role]
        if type(history)~="table" then history={};db.templateHistory[role]=history end
        for i=#history,1,-1 do
            if type(history[i])~="table" or type(history[i].data)~="table" then table.remove(history,i) end
        end
        while #history>keep do table.remove(history) end
    end
end
function R.initialize(db)
    R.trim(db)
    if db.retentionVersion==1 then return end
    -- Old manual recovery points are kept separately. No current LOCAL state,
    -- source mapping or protected WA-position data is disposable history.
    for _,char in pairs(db.characters or {}) do
        local backups=type(char)=="table" and char.backups
        if type(backups)=="table" then
            for i=#backups,1,-1 do
                if type(backups[i])=="table" and (backups[i].reason=="Login" or backups[i].reason=="Talent change") then table.remove(backups,i) end
            end
        end
    end
    db.retentionVersion=1
end
function R.remember(db,role,old,replacement)
    R.trim(db)
    if role~="DPS" and role~="HEALER" then return false end
    if not old or old.pending or type(old.data)~="table" or U.equal(old.data,replacement.data) then return false end
    local history=db.templateHistory[role]
    if not history[1] or not U.equal(history[1].data,old.data) then
        -- Snapshot data is immutable; retain its existing graph rather than
        -- duplicating every table just to add one history entry.
        local record=U.shallow(old)
        record.source=old.source and U.shallow(old.source) or nil
        table.insert(history,1,record)
    end
    R.trim(db)
    return true
end
function R.setLimit(value)
    local db=U.database();db.settings.etalonHistoryLimit=value;R.trim(db)
    return db.settings.etalonHistoryLimit
end
function R.restore(role,index)
    local db=U.database();local list=db.templateHistory and db.templateHistory[role]
    local entry=list and list[index]
    if not entry then return false,"No previous ETALON at this position." end
    return NS.Core.captureTemplate(role,U.copy(entry.data),true)
end
