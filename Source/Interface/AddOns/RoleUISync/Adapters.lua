local _, NS = ...
local U, A = NS.U, NS.adapters
local function engine() return ElvUI and ElvUI[1] end
local aceDefinitions = {
    elv = { root = "ElvDB", live = function() local e=engine(); return e and e.data end },
    private = { root = "ElvPrivateDB", live = function() local e=engine(); return e and e.charSettings end },
    omen = { root = "Omen3DB", live = function() return Omen and Omen.db end },
    skada = { root = "SkadaDB", live = function() return Skada and (Skada.data or Skada.db) end },
    suf = { root = "ShadowedUFDB", live = function() return ShadowUF and ShadowUF.db end },
    merfin = { root = "MerfinPlusSaved", live = function() local a=U.aceAddon("MerfinPlus"); return a and a.db end },
}
NS.aceDefinitions = aceDefinitions
local elvGlobalFields = {"general","unitframe","nameplates","dtbars","MUI"}
local function selectedGlobal(value)
 local out=U.select(value,elvGlobalFields)
 if value and value.datatexts then out.datatexts=U.select(value.datatexts,{"customPanels","settings","customCurrencies"})end
 return out
end
local function patchGlobal(target,value)
 U.patch(target,value,elvGlobalFields)
 if value.datatexts then
  target.datatexts=target.datatexts or{}
  U.patch(target.datatexts,value.datatexts,{"customPanels","settings","customCurrencies"})
 end
end
local elvPolicyFields = {"gearLens", "carboniteRevisited", "actionbar", "nameplates", "movers"}
local displayMoverRetention

-- Display supplies its private, incrementally built mover set once at load.
-- Keep the built-in function identity private; custom hooks use full copying.
function NS.installDisplayMoverRetention(owned)
    displayMoverRetention = function(snapshot,live,root)
        if NS.restoringElvRollback then return end
        local current=live and live.profile and live.profile.movers or {}
        snapshot.profile.movers=snapshot.profile.movers or {}
        for name in pairs(owned) do snapshot.profile.movers[name]=current[name] end
    end
    NS.retainDisplayMovers=displayMoverRetention
    NS.installDisplayMoverRetention=nil
end
local function retainLocalField(snapshot,live,root,field)
    local own
    local current=live and live.GetCurrentProfile and live:GetCurrentProfile()
    if current==NS.profile then own=live.profile and live.profile[field]
    else
        local target=root and root.profiles and root.profiles[NS.profile]
        own=target and target[field]
        if type(own)~="table"then
            local char=U.database().characters[U.key()]
            local state=char and char.states and char.states[U.spec()]
            own=state and state.elv and state.elv.profile and state.elv.profile[field]
        end
        if type(own)~="table"then own=live and live.profile and live.profile[field] end
        if type(own)~="table"then
            local name=root and root.profileKeys and root.profileKeys[U.key()]
            own=name and root.profiles and root.profiles[name]and root.profiles[name][field]
        end
    end
    snapshot.profile[field]=type(own)=="table"and U.copy(own)or nil
end

-- Pet actions are available to every class; the secure driver follows pet presence.
local function petPolicy(snapshot)
    if NS.restoringElvRollback then return end
    snapshot.profile.actionbar=snapshot.profile.actionbar or {}
    snapshot.profile.actionbar.barPet=snapshot.profile.actionbar.barPet or {}
    local pet=snapshot.profile.actionbar.barPet
    pet.enabled=true
    pet.visibility="[pet,novehicleui,nobonusbar:5] show;hide"
end

-- Main nameplate visibility belongs to the user's manual toggles, never a template.
local function manualNameplates(snapshot)
    if NS.restoringElvRollback then return end
    snapshot.profile.nameplates=snapshot.profile.nameplates or {}
    snapshot.profile.nameplates.showEnemyCombat="DISABLED"
    snapshot.profile.nameplates.showFriendlyCombat="DISABLED"
end

local function elvPolicies(snapshot,live,root)
    retainLocalField(snapshot,live,root,"gearLens")
    retainLocalField(snapshot,live,root,"carboniteRevisited")
    petPolicy(snapshot)
    manualNameplates(snapshot)
    if NS.retainDisplayMovers then NS.retainDisplayMovers(snapshot,live,root) end
    if NS.splitElvGlobals then snapshot.global=nil end
end

local rememberedDefaults = setmetatable({}, {__mode="k"})
local function aceDefaults(live)
    if not live then return nil end
    -- AceDB removes .defaults in its PLAYER_LOGOUT handler, which can run first.
    if live.defaults then rememberedDefaults[live] = live.defaults end
    return live.defaults or rememberedDefaults[live]
end

local function hydrate(live, section)
    if live and live.defaults and live.sv and getmetatable(live) then
        -- Re-enter AceDB's own section initializer. Unlike RegisterDefaults,
        -- this adds missing defaults without first deleting default subtables
        -- still referenced by addon modules. It also restores wildcard factories.
        rawset(live,section,nil)
        local initialized = live[section]
    end
end

local function styleDefaults(global)
    local e = engine()
    local filters = global and global.nameplates and global.nameplates.filters
    if e and e.StyleFilterDefaults and filters then
        for _,filter in pairs(filters) do U.fillDefaults(filter,e.StyleFilterDefaults) end
    end
end

local function effectiveGlobal(value,live,owned)
    local out=owned and value or U.copy(value)
    local defaults=aceDefaults(live)
    local globalDefaults=defaults and defaults.global
    for _,name in ipairs(elvGlobalFields) do
        local current,default=out[name],globalDefaults and globalDefaults[name]
        if current==nil then out[name]=U.copy(default) else U.fillDefaults(current,default) end
    end
    local d=globalDefaults and globalDefaults.datatexts
    if out.datatexts or d then out.datatexts=out.datatexts or{};U.fillDefaults(out.datatexts,d and U.select(d,{"customPanels","settings","customCurrencies"}))end
    styleDefaults(out)
    return out
end

local function effective(kind,snapshot,live,owned)
    local out = owned and snapshot or U.copy(snapshot)
    local defaults = aceDefaults(live)
    U.fillDefaults(out.profile,defaults and defaults.profile)
    for name,child in pairs(live and live.children or {}) do
        local childDefaults = aceDefaults(child)
        if childDefaults and childDefaults.profile then
            out.namespaces = out.namespaces or {}
            out.namespaces[name] = out.namespaces[name] or {}
        end
    end
    for name,profile in pairs(out.namespaces or {}) do
        local child = live and live.children and live.children[name]
        local childDefaults = aceDefaults(child)
        U.fillDefaults(profile,childDefaults and childDefaults.profile)
    end
    if kind == "elv" and out.global then
        out.global=effectiveGlobal(out.global,live,true)
    end
    return out
end

-- The first effective snapshot is already owned and normalized. Share only
-- untouched profile branches; both policy passes still run on isolated fields.
local function elvStampCopy(snapshot,live)
    local out=U.shallow(snapshot)
    out.profile=U.shallow(snapshot.profile)
    for _,field in ipairs(elvPolicyFields) do out.profile[field]=U.copy(snapshot.profile[field]) end
    out.namespaces=U.copy(snapshot.namespaces)
    out.global=U.copy(snapshot.global)
    return effective("elv",out,live,true)
end

-- Transaction-local defaults identity; shared helpers allocate no per-adapter cache.
local function preparationContext(live)
    local defaults=aceDefaults(live)
    local context={defaults=defaults,profile=defaults and defaults.profile,children=live.children,entries={}}
    for name,child in pairs(live.children or {}) do
        if type(name)~="string" and type(name)~="number" then return nil end
        local d=aceDefaults(child)
        context.entries[name]={child=child,defaults=d,profile=d and d.profile}
    end
    return context
end
local function samePreparation(context,live)
    local defaults=aceDefaults(live)
    if not context or context.defaults~=defaults or context.profile~=(defaults and defaults.profile)
        or context.children~=live.children then return false end
    for name,child in pairs(live.children or {}) do
        local entry=context.entries[name];local d=aceDefaults(child)
        if not entry or entry.child~=child or entry.defaults~=d or entry.profile~=(d and d.profile) then return false end
    end
    for name in pairs(context.entries) do if not (live.children or {})[name] then return false end end
    return true
end

for adapterName, definition in pairs(aceDefinitions) do
    local kind, def = adapterName, definition
    -- Non-Elv stamp must normalize again: native getters can change defaults
    -- in place, and callbacks observe staged namespaces before AceDB hydration.
    local preparedApply = kind=="elv"
    A[kind] = {}
    local function capture(includeProfile)
        local live = def.live()
        if not live or type(live.profile) ~= "table" then return nil end
        local root = _G[def.root]
        local name = live.GetCurrentProfile and live:GetCurrentProfile()
        local nameKind=type(name)
        local owned=nameKind=="nil" or nameKind=="string" or nameKind=="number" or nameKind=="boolean"
        local out = { profile = includeProfile and U.copy(live.profile) or nil, namespaces = {}, profileName=name }
        if includeProfile and kind == "skada" then out.profile.inCombat = nil end
        for key, namespace in pairs(root and root.namespaces or {}) do
            if type(key)~="string" and type(key)~="number" then owned=false end
            if namespace.profiles and namespace.profiles[name] then out.namespaces[key] = U.copy(namespace.profiles[name]) end
        end
        if kind == "elv" and not NS.splitElvGlobals and engine().global then
            out.global = selectedGlobal(engine().global)
        end
        if kind=="elv"or kind=="private"then out.uiFamily="elvui7"end
        return effective(kind,out,live,owned)
    end
    local function fullCapture() return capture(true) end
    A[kind].capture = fullCapture
    -- Private writer: only a reviewed adapter's owned, effective snapshot may enter
    -- directly. Public stamp still copies and expands defaults independently.
    local function stampPrepared(snapshot,root,live)
        root.profiles = root.profiles or {}
        root.profileKeys = root.profileKeys or {}
        local target = root.profiles[NS.profile]
        if type(target) ~= "table" then target = {}; root.profiles[NS.profile] = target end
        if not U.equal(target,snapshot.profile) then U.replace(target,snapshot.profile) end
        U.bindAll(root.profileKeys,NS.profile)
        if kind == "elv" and snapshot.global then
            root.global = root.global or {}
            patchGlobal(root.global,snapshot.global)
        end
        for key,namespace in pairs(root.namespaces or {}) do
            if namespace.profiles and namespace.profiles[NS.profile] and not (snapshot.namespaces or {})[key] then
                U.replace(namespace.profiles[NS.profile],{})
            end
        end
        for key, profile in pairs(snapshot.namespaces or {}) do
            root.namespaces = root.namespaces or {}
            root.namespaces[key] = root.namespaces[key] or {}
            local profiles = root.namespaces[key].profiles or {}
            root.namespaces[key].profiles = profiles
            profiles[NS.profile] = profiles[NS.profile] or {}
            U.replace(profiles[NS.profile],profile)
        end
        if live and live.GetCurrentProfile and live:GetCurrentProfile() == NS.profile then
            hydrate(live,"profile")
            for _,child in pairs(live.children or {}) do hydrate(child,"profile") end
        end
        if kind == "elv" then
            hydrate(live,"global")
            styleDefaults(root.global)
        end
    end
    local function fullStamp(snapshot)
        local root = _G[def.root]
        if not root or not snapshot then return end
        local live = def.live()
        snapshot = effective(kind,snapshot,live)
        if kind=="elv" then elvPolicies(snapshot,live,root) end
        stampPrepared(snapshot,root,live)
    end
    A[kind].stamp = fullStamp
    A[kind].apply = function(snapshot)
        local root, live = _G[def.root], def.live()
        if not root or not live or not snapshot then return false end
        if live.IsDualSpecEnabled and live.SetDualSpecEnabled and live:IsDualSpecEnabled() then
            local char=U.character();char.previousDualSpec=char.previousDualSpec or {};char.previousDualSpec[kind]=true
            live:SetDualSpecEnabled(false)
        end
        local preparation
        if preparedApply and A[kind].capture==fullCapture and A[kind].stamp==fullStamp
            and (kind~="elv" or not NS.retainDisplayMovers or NS.retainDisplayMovers==displayMoverRetention) then
            preparation=preparationContext(live)
            if preparation and kind=="elv" then preparation.moverHook=NS.retainDisplayMovers end
        end
        snapshot = effective(kind,snapshot,live)
        if kind=="elv" then elvPolicies(snapshot,live,root) end
        -- Only namespaces/global are consumed below. Keep full capture for
        -- rollback/public callers, and preserve externally replaced capture hooks.
        local current
        if A[kind].capture == fullCapture then current = capture(false)
        else current = A[kind].capture() end
        local changed = NS.forceRefresh or not U.equal(live.profile,snapshot.profile) or not U.equal(current and current.namespaces,snapshot.namespaces)
        local globalChanged = kind == "elv" and snapshot.global and (NS.forceRefresh or not U.equal(current and current.global,snapshot.global))
        local previousName = live.GetCurrentProfile and live:GetCurrentProfile()
        if preparation and A[kind].capture==fullCapture and A[kind].stamp==fullStamp
            and _G[def.root]==root and def.live()==live and samePreparation(preparation,live)
            and (kind~="elv" or NS.retainDisplayMovers==preparation.moverHook) then
            local stamped=elvStampCopy(snapshot,live)
            elvPolicies(stamped,live,root)
            stampPrepared(stamped,root,live)
        else
            A[kind].stamp(snapshot)
        end
        if previousName ~= NS.profile and live.SetProfile then
            live:SetProfile(NS.profile)
        elseif changed and live.profile then
            U.replace(live.profile,snapshot.profile)
            hydrate(live,"profile")
        end
        if snapshot.global and kind == "elv" then
            local e=engine()
            if e.global then patchGlobal(e.global,snapshot.global) end
            if globalChanged and e.UIScale then e:UIScale() end
        end
        if kind == "private" then
            engine().private = live.profile
            return changed -- Turning whole modules on/off can require a reload.
        elseif (changed or globalChanged) and (previousName == NS.profile or globalChanged) then
            if kind == "elv" and engine().UpdateAll then engine():UpdateAll(true)
            elseif kind == "suf" and ShadowUF.ProfilesChanged then ShadowUF:ProfilesChanged()
            elseif live.callbacks and live.callbacks.Fire then live.callbacks:Fire("OnProfileChanged",live,NS.profile) end
        end
        return false
    end
end

-- Failure recovery restores the previous pet settings exactly, not a new policy.
function A.elv.rollback(snapshot)
    NS.restoringElvRollback=true
    local ok,result=pcall(A.elv.apply,snapshot)
    NS.restoringElvRollback=nil
    if not ok then error(result) end
    return result
end

A.elvglobal={}
function A.elvglobal.capture()
    local e=engine()
    if not e or not e.data or not e.global then return nil end
    return {global=effectiveGlobal(selectedGlobal(e.global),e.data,true),uiFamily="elvui7"}
end
function A.elvglobal.stamp(snapshot)
    if not ElvDB then return end
    ElvDB.global=ElvDB.global or {}
    local e=engine()
    local value=effectiveGlobal(snapshot.global,e and e.data)
    patchGlobal(ElvDB.global,value)
    if e then hydrate(e.data,"global") end
    styleDefaults(ElvDB.global)
end
function A.elvglobal.apply(snapshot)
    local e=engine();if not e or not e.data then return end
    local current=A.elvglobal.capture()
    local changed=NS.forceRefresh or not U.equal(current,snapshot)
    A.elvglobal.stamp(snapshot)
    e.global=e.data.global
    if changed then if e.UIScale then e:UIScale() end;if e.UpdateAll then e:UpdateAll(true) end end
end

local function readCVar(name)
    local ok,value = pcall(GetCVar,name)
    if ok and value ~= nil then return tostring(value) end
end
local combatGlobals = {
    "SHOW_COMBAT_TEXT", "COMBAT_TEXT_SHOW_COMBAT_STATE", "COMBAT_TEXT_SHOW_DODGE_PARRY_MISS",
    "COMBAT_TEXT_SHOW_RESISTANCES", "COMBAT_TEXT_SHOW_FRIENDLY_NAMES", "COMBAT_TEXT_SHOW_COMBO_POINTS",
    "COMBAT_TEXT_SHOW_LOW_HEALTH_MANA", "COMBAT_TEXT_SHOW_HONOR_GAINED", "COMBAT_TEXT_SHOW_REPUTATION",
    "COMBAT_TEXT_SHOW_AURAS", "COMBAT_TEXT_SHOW_REACTIVES", "COMBAT_TEXT_SHOW_ENERGIZE",
    "COMBAT_TEXT_SHOW_PERIODIC_ENERGIZE", "COMBAT_TEXT_SHOW_HEALING", "COMBAT_TEXT_SHOW_DAMAGE",
    "COMBAT_TEXT_SHOW_SPELL_MECHANICS", "COMBAT_TEXT_SHOW_SPELL_MECHANICS_OTHER", "COMBAT_TEXT_FLOAT_MODE",
}
local function loadCombatText()
    if readCVar("enableCombatText") == "1" and LoadAddOn then pcall(LoadAddOn,"Blizzard_CombatText") end
end
A.cvars = {}
function A.cvars.capture()
    local out = { values = {}, globals = {} }
    for _,name in ipairs(NS.cvarNames) do if not NS.localNameplateCVars[name] then out.values[name] = readCVar(name) end end
    loadCombatText()
    for _,name in ipairs(combatGlobals) do out.globals[name] = U.copy(_G[name]) end
    return out
end
function A.cvars.apply(snapshot)
    local failures,changed = {},false
    for _,name in ipairs(NS.cvarNames) do
        local wanted,current = snapshot.values[name],readCVar(name)
        if not NS.localNameplateCVars[name] and wanted ~= nil and current ~= nil and current ~= wanted then
            changed=true
            local ok = pcall(SetCVar,name,wanted)
            if not ok or readCVar(name) ~= wanted then failures[#failures+1] = name end
        end
    end
    loadCombatText()
    for _,name in ipairs(combatGlobals) do
        if snapshot.globals[name] ~= nil and _G[name]~=snapshot.globals[name] then _G[name] = snapshot.globals[name];changed=true end
    end
    if (changed or NS.forceRefresh) and CombatText_UpdateDisplayedMessages then CombatText_UpdateDisplayedMessages() end
    if #failures > 0 then error("Nem allithato CVar: " .. table.concat(failures,", ")) end
end
function A.cvars.restore(snapshot)
    for _,name in ipairs(NS.cvarNames) do
        local wanted,current = snapshot.values[name],readCVar(name)
        if not NS.localNameplateCVars[name] and wanted ~= nil and current ~= nil and wanted ~= current then pcall(SetCVar,name,wanted) end
    end
end

A.dbm = {}
function A.dbm.capture()
    if not DBM or not DBM.Options then return nil end
    return { options = U.copy(DBM.Options), bars = U.copy(DBT_AllPersistentOptions and DBT_AllPersistentOptions[DBM_UsedProfile or "Default"]), dual = DBM_UseDualProfile,profileName=DBM_UsedProfile }
end
function A.dbm.stamp(snapshot)
    if not DBM_AllSavedOptions then return end
    DBM_AllSavedOptions[NS.profile] = DBM_AllSavedOptions[NS.profile] or {}
    U.replace(DBM_AllSavedOptions[NS.profile],snapshot.options)
    if snapshot.bars then
        DBT_AllPersistentOptions = DBT_AllPersistentOptions or {}
        DBT_AllPersistentOptions[NS.profile] = DBT_AllPersistentOptions[NS.profile] or {}
        U.replace(DBT_AllPersistentOptions[NS.profile],snapshot.bars)
    end
end
function A.dbm.apply(snapshot)
    if not DBM or not DBM.Options then return end
    local oldBars = DBT_AllPersistentOptions and DBT_AllPersistentOptions[DBM_UsedProfile or "Default"]
    local changed = NS.forceRefresh or not U.equal(DBM.Options,snapshot.options) or not U.equal(oldBars,snapshot.bars) or DBM_UsedProfile ~= NS.profile
    A.dbm.stamp(snapshot)
    DBM_UseDualProfile = false -- Role UI Sync owns both talent views.
    if changed and DBM.ApplyProfile then DBM:ApplyProfile(NS.profile) end
end

local cellFields = {"layouts", "appearance", "general", "tools", "minimap", "defensives", "externals", "bigDebuffs", "targetedSpellsGlow", "dispelRequest", "spellRequest"}
A.cell = {}
function A.cell.capture()
    if not CellDB then return nil end
    return { global = U.select(CellDB,cellFields), layouts = CellCharacterDB and CellCharacterDB.layoutAutoSwitch and U.copy(CellCharacterDB.layoutAutoSwitch[U.spec()]), singleSpec=true }
end
function A.cell.apply(snapshot)
    if not CellDB then return false end
    local needsReload=not U.equal(CellDB.general,snapshot.global.general)
    local changed = U.patch(CellDB,snapshot.global,cellFields) or NS.forceRefresh
    local layoutsChanged = false
    if snapshot.layouts and CellCharacterDB then
        CellCharacterDB.layoutAutoSwitch=CellCharacterDB.layoutAutoSwitch or {}
        local layout=snapshot.singleSpec and snapshot.layouts or snapshot.layouts[U.spec()]
        layoutsChanged = not U.equal(CellCharacterDB.layoutAutoSwitch[U.spec()],layout)
        CellCharacterDB.layoutAutoSwitch[U.spec()] = U.copy(layout)
    end
    if Cell and Cell.Fire and (changed or layoutsChanged) then
        Cell.Fire("GroupTypeChanged")
        if changed and Cell.vars and Cell.vars.currentLayout then Cell.Fire("UpdateLayout",Cell.vars.currentLayout) end
        if changed then Cell.Fire("UpdateAppearance","all") end
    end
    return needsReload
end
function A.cell.restore(snapshot)
    if CellDB then U.patch(CellDB,snapshot.global,cellFields) end
    if CellCharacterDB and snapshot.layouts then
        CellCharacterDB.layoutAutoSwitch=CellCharacterDB.layoutAutoSwitch or {}
        CellCharacterDB.layoutAutoSwitch[U.spec()]=U.copy(snapshot.singleSpec and snapshot.layouts or snapshot.layouts[U.spec()])
    end
end

local mrtFields = {
    Note = {"FontSize","Scale","HideOutsideRaid","ShowOnlyInRaid","OnlyPromoted","Fix","HideInCombat","OptionsFormatting","enabled","Strata","Left","FontName","ScaleBack","Height","Top","Width","Outline"},
    ExCD2 = {"Left","Top","colSet","enabled","lock","NoRaid","SplitOpt","CDE","CDECol","Priority"},
    Timers = {"Strata","Left","Top","Lock","DisableRW","Type","enabled"},
    BattleRes = {"Top","Strata","fix","Scale","Left","enabled"},
    MarksBar = {"enabled","Strata","Top","Fix","pulltimer","pulltimer_right","Left","Show"},
    Interrupts = {"enabled","Disabled","ShowGlow"},
    Reminder2 = {"FontSize","FontOutline","generalSound1","generalSound2","generalSound3","generalSound4","generalSound5","generalSound6"},
}
A.mrt = {}
local function mrtCooldownModule()
    local mrt=MRT or ExRT
    local module=mrt and mrt.A and mrt.A.ExCD2
    if module and module.frame and module.IsEnabled and module.Disable then return module end
end
function A.mrt.capture()
    if not VMRT then return nil end
    local out = { modules = {} }
    for name,fields in pairs(mrtFields) do out.modules[name] = U.select(VMRT[name],fields) end
    return out
end
function A.mrt.stamp(snapshot)
    -- Do not select the source's MRT profile: it also contains notes/assignments.
end
function A.mrt.apply(snapshot)
    if not VMRT then return false end
    if U.combat() then error("Leave combat before applying MRT settings.") end
    A.mrt.stamp(snapshot)
    local changed = NS.forceRefresh or false
    for name,fields in pairs(mrtFields) do
        if snapshot.modules[name] then
            VMRT[name] = VMRT[name] or {}
            local values=snapshot.modules[name]
            -- MRT's native off value is nil, including old false-valued snapshots.
            if name=="ExCD2" and values.enabled==false then values=U.shallow(values);values.enabled=nil end
            if U.patch(VMRT[name],values,fields) then changed = true end
        end
    end
    if snapshot.modules.ExCD2 and not VMRT.ExCD2.enabled then
        local module=mrtCooldownModule()
        if module and module:IsEnabled() then
            -- Changing VMRT alone leaves timers, event handlers and split frames live.
            module:Disable()
            if module.options and module.options.chkEnable then
                module.options.chkEnable:SetChecked(false)
                if module.options.chkEnable.ColorState then module.options.chkEnable:ColorState() end
            end
        end
    end
    return changed
end
function A.mrt.rollback(snapshot)
    local changed=A.mrt.apply(snapshot)
    if snapshot.modules.ExCD2 and VMRT and VMRT.ExCD2 and VMRT.ExCD2.enabled then
        local module=mrtCooldownModule()
        if module and module.Enable and not module:IsEnabled() then module:Enable() end
        if module and module.options and module.options.chkEnable then
            module.options.chkEnable:SetChecked(true)
            if module.options.chkEnable.ColorState then module.options.chkEnable:ColorState() end
        end
    end
    return changed
end
function A.mrt.restore(snapshot)
    if not VMRT then return end
    A.mrt.stamp(snapshot)
    local target = VMRT
    for name,fields in pairs(mrtFields) do
        if snapshot.modules[name] then target[name] = target[name] or {}; U.patch(target[name],snapshot.modules[name],fields) end
    end
end

-- Chat settings only: no chat contents, guild roster, or character's messages.
A.chat = {}
function A.chat.capture()
    if not GetChatWindowInfo then return nil end
    local out = {}
    for id=1,(NUM_CHAT_WINDOWS or 10) do
        local frame = _G["ChatFrame" .. id]
        if frame then
            local name,size,r,g,b,alpha,shown,locked,docked = GetChatWindowInfo(id)
            local window = {name=name,size=size,color={r,g,b},alpha=alpha,locked=locked,docked=docked}
            if GetChatWindowMessages then window.messages = {GetChatWindowMessages(id)} end
            window.channels = {}
            for _,channel in pairs(frame.channelList or {}) do
                if type(channel) == "string" then window.channels[#window.channels+1] = channel == UnitName("player").."EnsidiaFails" and "{character}EnsidiaFails" or channel end
            end
            table.sort(window.channels)
            out[id] = window
        end
    end
    return out
end
function A.chat.apply(snapshot)
    local changedDocking = false
    for id,window in pairs(snapshot) do
        local frame = _G["ChatFrame" .. id]
        if frame then
            if FCF_SetWindowName and window.name then FCF_SetWindowName(frame,window.name) end
            if FCF_SetChatWindowFontSize and window.size then FCF_SetChatWindowFontSize(nil,frame,window.size) end
            if SetChatWindowColor and #window.color == 3 then SetChatWindowColor(id,unpack(window.color)) end
            if SetChatWindowAlpha and window.alpha then SetChatWindowAlpha(id,window.alpha) end
            if FCF_SetLocked and window.locked ~= nil then FCF_SetLocked(frame,window.locked) end
            if window.messages and ChatFrame_RemoveAllMessageGroups and ChatFrame_AddMessageGroup then
                ChatFrame_RemoveAllMessageGroups(frame)
                for _,group in ipairs(window.messages) do ChatFrame_AddMessageGroup(frame,group) end
            end
            if ChatFrame_RemoveChannel and ChatFrame_AddChannel then
                local old = U.copy(frame.channelList or {})
                for _,channel in pairs(old) do ChatFrame_RemoveChannel(frame,channel) end
                for _,channel in ipairs(window.channels or {}) do ChatFrame_AddChannel(frame,(channel:gsub("{character}",UnitName("player")))) end
            end
            if GetChatWindowInfo and SetChatWindowDocked and window.docked ~= nil then
                local oldDocked = select(9,GetChatWindowInfo(id))
                if oldDocked ~= window.docked then SetChatWindowDocked(id,window.docked); changedDocking = true end
            end
        end
    end
    return changedDocking
end

A.addons = {}
A.addons.capture=NS.Addons.capture
A.addons.validate=NS.Addons.validate
A.addons.apply=NS.Addons.apply

A.frames = {}
function A.frames.capture()
    local out = {}
    for _,name in ipairs(NS.frameNames or {}) do
        local frame = _G[name]
        if frame and not(NS.isCarboniteFrame and NS.isCarboniteFrame(name,frame))and frame.GetPoint and (not frame.GetNumPoints or frame:GetNumPoints() == 1) then
            local point,relative,relativePoint,x,y = frame:GetPoint(1)
            local relativeName
            if type(relative) == "string" then relativeName = relative
            elseif relative and relative.GetName then relativeName = relative:GetName()
            elseif not relative then relativeName = "UIParent" end
            if point and relativeName then
                out[name] = {point=point,relative=relativeName,relativePoint=relativePoint,x=x,y=y,width=frame:GetWidth(),height=frame:GetHeight()}
            end
        end
    end
    return out
end
function A.frames.apply(snapshot)
    local current=A.frames.capture()
    for name,position in pairs(snapshot) do
        local frame,relative = _G[name],_G[position.relative]
        if frame and (NS.forceRefresh or not U.equal(current[name],position) or frame.IsUserPlaced and not frame:IsUserPlaced()) and not(NS.isCarboniteFrame and NS.isCarboniteFrame(name,frame))and relative and frame.ClearAllPoints and frame.SetPoint then
            frame:ClearAllPoints()
            frame:SetPoint(position.point,relative,position.relativePoint,position.x,position.y)
            frame:SetWidth(position.width); frame:SetHeight(position.height)
            if frame.SetUserPlaced then frame:SetUserPlaced(true) end
        end
    end
end
