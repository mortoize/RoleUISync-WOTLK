local function __m(value) local L=_G["RoleUISync_DocumentationLocale"];return L and L:Source(value)or value end
local _,NS=...
local U,C,T=NS.U,NS.Core,NS.Theme
local UI={page=1,dirty=true};NS.UI=UI
local brand="|cff76b8e7Mortoize's|r |cffd7b56dRole UI Sync|r"
local create=CreateFrame
local pools,building={},nil
local function beginBuild(name)
    local previous=building
    local pool=pools[name]
    if not pool then pool={frames={},all={}};pools[name]=pool end
    for _,frame in ipairs(pool.all)do frame:Hide()end
    for _,list in pairs(pool.frames)do list.used=0 end
    building=pool
    return previous
end
local function endBuild(previous)building=previous end
local function makeFrame(kind,name,parent,template)
    if not building then return create(kind,name,parent,template)end
    local key=kind..":"..(template or "")
    local list=building.frames[key]
    if not list then list={used=0};building.frames[key]=list end
    list.used=list.used+1
    local frame=list[list.used]
    if not frame then
        frame=create(kind,name,parent,template);list[list.used]=frame;building.all[#building.all+1]=frame
    else
        if kind=="EditBox" and frame.ClearFocus then frame:ClearFocus() end
        for _,event in ipairs({"OnClick","OnTextChanged","OnEscapePressed","OnShow","OnHide","OnEnter","OnLeave","OnEnable","OnDisable"})do
            if frame:HasScript(event)then frame:SetScript(event,nil)end
        end
        frame:SetParent(parent);frame:ClearAllPoints()
        frame:SetFrameLevel(parent:GetFrameLevel()+1);frame:SetFrameStrata(parent:GetFrameStrata())
        if frame.Enable then frame:Enable()end
        if kind=="EditBox"then frame:SetText("")end
    end
    frame.ruiFontUsed=0;frame.ruiLineUsed=0
    if frame.ruiSection then frame.ruiSection:Hide() end
    for _,font in ipairs(frame.ruiFonts or {})do font:Hide();font:SetText("")end
    for _,line in ipairs(frame.ruiLines or {})do line:Hide()end
    frame:Show()
    return frame
end
local HU={
 ["Previous ETALON versions"]="Korábbi ETALON-verziók",
 ["Keep previous versions per ETALON"]="Megőrzött korábbi verziók ETALON-onként",
 ["No earlier ETALON version"]="Nincs korábbi ETALON-verzió",
 ["Restore ETALON"]="ETALON visszaállítása",
 ["Legacy own UI recovery"]="Korábbi saját UI-mentés",
 ["General keybindings"]="Általános keybindingek",
 ["Keybindings keep global/character scope. Publish changes with Capture now."]="A global/character mód megmarad. Az etalont az Etalon mentése frissíti.",
 ["Overview / sources"]="Áttekintés / masterek",["Characters / talents"]="Karakterek / talentek",["What to sync"]="Mit szinkronizáljon?",["Recovery / transfer"]="Mentések / átvitel",
 ["Refresh list"]="Lista frissítése",["Own characters"]="Saját karakterek",
 ["Raid Fails settings"]="Raid Fails beállítások",
 ["DeathRollMate settings"]="DeathRollMate beállítások",
 ["Guild Roster Manager settings"]="Guild Roster Manager beállítások",
 ["GuildDKP display"]="GuildDKP megjelenítés",
 ["InspectData settings"]="InspectData beállítások",
 ["PlayerAlias settings"]="PlayerAlias beállítások",
 ["GearLens help language"]="GearLens súgónyelv",["GearLens display"]="GearLens megjelenítés",
 ["Installed modules"]="Telepített modulok",["Automatic application"]="Automatikus alkalmazás",["Actions"]="Műveletek",
 ["Installed but disabled"]="Telepítve, kikapcsolva",["Installed, not loaded"]="Telepítve, nincs betöltve",
 ["Addon activation is opt-in. "]="Az addonaktiválás külön engedélyezendő. ",
 ["Visual Plan popup"]="Visual Plan felugró ablak",
 ["Raid Cooldowns settings"]="Raid Cooldowns beállítások",["Auctions settings"]="Auctions beállítások",
 ["Save WA positions"]="WA-pozíciók mentése",["Restore WA positions"]="WA-pozíciók visszaállítása",["Undo WA restore"]="Visszaállítás visszavonása",
 ["Carbonite positions"]="Carbonite ablakpozíciók",["Carbonite Revisited settings"]="Carbonite Revisited beállítások",["Saved positions"]="Mentett pozíciók",
 ["No protected WA positions yet"]="Még nincs külön WA-pozíciómentés",
 ["Only the master saves role positions. Imports cannot overwrite this save."]="A szerepkör pozícióit a master mentheti. Az import nem írja felül ezt a mentést.",
 ["GearLens item filters stay character-local."]="A GearLens itemszűrői karakterenként külön maradnak.",
 ["Character / Realm"]="Karakter / Realm",["Master character"]="Master karakter",["Navigation"]="Beállítások",["Appearance"]="Megjelenés",["Recovery points"]="Visszaállítási pontok",["Recent activity"]="Legutóbbi események",
 ["Apply at login and talent switch"]="Betöltés belépéskor és talentváltáskor",["Save own UI"]="Saját UI mentése",["Tank / DPS"]="Tank / DPS",["Healer"]="Healer",["Own UI"]="Saját UI",["Common"]="Közös",["By role"]="Szerepkör szerint",["Own / off"]="Saját / kikapcsolva",
 ["Talent 1"]="Első talent",["Talent 2"]="Második talent",["Select a character"]="Válassz karaktert",["Set source"]="Master beállítása",["Use current character + talent"]="Ez a karakter és az aktív talent",
 ["Capture now"]="Etalon mentése",["Lock template"]="Etalon zárolása",["No template yet"]="Még nincs etalon",["Waiting for source visit"]="Várakozás a master belépésére",
 ["Common settings source"]="A közös beállítások mastere",["Apply now"]="Alkalmazás most",["Reload UI"]="UI újratöltése",["Add character"]="Karakter hozzáadása",
 ["Name - Realm"]="Karakter - Realm",["Save"]="Mentés",["Close"]="Bezárás",["Cancel"]="Mégse",["Excluded characters keep their own saved layout."]="A kizárt karakter a saját mentett elrendezését használja.",
 ["One source per role, including its talent slot."]="Szerepkörönként külön master, a talenthelyével együtt.",["Current talent"]="Aktív talent",["Source"]="Master",["Status"]="Állapot",
 ["No sources configured. Prepare a UI, then select its character and active talent."]="Még nincs master. Állítsd be a UI-t, majd jelöld ki ezt a karaktert és talentet.",
 ["Pending talent change / combat / editor"]="Várakozás talentváltásra, harc végére vagy a szerkesztő bezárására",["Reload needed for module changes"]="A modulváltáshoz UI-újratöltés szükséges",
 ["Enable / disable addons"]="Addonok ki- és bekapcsolása",["ElvUI modules"]="ElvUI modulok",["ElvUI layout"]="ElvUI elrendezés",["ElvUI global appearance"]="ElvUI általános megjelenés",["MRT appearance"]="MRT megjelenés",["WeakAuras positions"]="WeakAuras pozíciók",["Chat windows"]="Chatablakok",["Addon windows"]="Addonablakok",["Action bar keys"]="Action bar billentyűk",
 ["WeakAuras groups / Merfin"]="WeakAuras-csoportok / Merfin",["All aura groups"]="Minden auracsoport",["Optional Merfin panel alignment"]="Merfin-panelek igazítása (opcionális)",
 ["Auto-detect source panel"]="Forráspanel automatikus felismerése",["Source panel"]="Forráspanel",["Selected roots include all child auras. Only geometry is copied."]="A kiválasztott csoportok alaurái is bekerülnek. Csak az elrendezést másolja.",
 ["Restore"]="Visszaállítás",["No recovery points yet."]="Még nincs visszaállítási pont.",["Restoring switches this talent to Own UI and pauses its source capture."]="Visszaállítás után ez a talent Saját UI-ra vált, és nem frissíti az etalont.",
 ["Export templates"]="Etalonok exportálása",["Import templates"]="Etalonok importálása",["Undo last import"]="Utolsó import visszavonása",["Check import"]="Import ellenőrzése",["Apply import"]="Import alkalmazása",
 ["Copy the code with Ctrl+C."]="A kódot Ctrl+C-vel másolhatod.",["Paste code, check it, then apply."]="Illeszd be a kódot, ellenőrizd, majd alkalmazd.",
 ["Sources, characters and local backups are not transferred. Imported templates start locked."]="A masterek, a karakterlista és a saját mentések nem kerülnek át. Az importált etalonok zárolva indulnak.",
 ["Own UI"]="Saját UI",["Paused"]="Szüneteltetve",["available"]="elérhető",["not loaded"]="nincs betöltve",["talents changed"]="változott a talent",["No talents"]="Nincs talent",
 ["Supported adapters: WotLK 3.3.5a. Other forks may need an update."]="WotLK 3.3.5a-hoz készült. Eltérő addonváltozatoknál javításra lehet szükség.",
 ["Global addon data is shared. Own UI isolates the managed appearance, not aura logic or raid notes."]="Az addonok közös adatai megmaradnak. A Saját UI a kezelt megjelenést választja külön, az auralogikát és raid-note-okat nem.",
}
local function tr(text) local L=_G.RoleUISync_DocumentationLocale;return L and L:Source(text)or text end
NS.tr=tr
local function moduleStatus(def,inventory)
    local item=NS.Addons.provider(def,inventory)
    if item and not item.enabled then return tr("Installed but disabled") end
    local status=C.modules[def.id]
    if not def.addon then return tr(status or "available") end
    return tr((not status or status=="not loaded") and "Installed, not loaded" or status)
end
local function backdrop(f)
    T.panel(f)
end
local function foreground(f,anchor)
    anchor=anchor or UI.window
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel(math.max(UI.window:GetFrameLevel(),anchor:GetFrameLevel())+20)
    f:EnableMouse(true)
end
local function text(parent,value,x,y,width,size)
    local f
    if building then
        parent.ruiFonts=parent.ruiFonts or {};parent.ruiFontUsed=(parent.ruiFontUsed or 0)+1
        f=parent.ruiFonts[parent.ruiFontUsed]
        if not f then f=parent:CreateFontString(nil,"OVERLAY","GameFontNormal");parent.ruiFonts[parent.ruiFontUsed]=f end
        f:ClearAllPoints();f:Show()
    else f=parent:CreateFontString(nil,"OVERLAY","GameFontNormal")end
    f:SetPoint("TOPLEFT",x,y);f:SetWidth(width or 700);f:SetJustifyH("LEFT")
    T.fontString(f,size)
    f:SetText(value);return f
end
local function button(parent,label,x,y,width,action,primary)
    local b=makeFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT",x,y);b:SetWidth(width or 150);b:SetHeight(28);b:SetText(tr(label));T.button(b,primary)
    local L=_G["RoleUISync_DocumentationLocale"];if L then L:FitButton(b)end
    b:SetScript("OnClick",action);return b
end
local function check(parent,label,x,y,value,action)
    local b=makeFrame("CheckButton",nil,parent,"UICheckButtonTemplate")
    b:SetPoint("TOPLEFT",x,y);T.checkbox(b);b:SetChecked(value)
    text(b,tr(label),28,-3,600)
    b:SetScript("OnClick",function(self)action(self:GetChecked() and true or false)end);return b
end
local scrollSerial=0
local function createScrollFrame(parent)
    -- WotLK's template resolves scrollbar children through the frame's global name.
    local name
    repeat
        scrollSerial=scrollSerial+1
        name="RoleUISyncScrollFrame"..scrollSerial
    until not _G[name]
    local frame=makeFrame("ScrollFrame",name,parent,"UIPanelScrollFrameTemplate")
    frame:SetVerticalScroll(0)
    T.scrollbar(frame)
    return frame
end
local function panel(parent,x,y,width,height,tone)
    local f=makeFrame("Frame",nil,parent);f:SetPoint("TOPLEFT",x,y);f:SetSize(width,height);T.panel(f,tone or "card")
    return f
end
local function dialogHeader(f,title)
    T.section(f)
    T.line(f,1,-1,f:GetWidth()-2)
    T.fontString(text(f,tr(title),18,-18,f:GetWidth()-60,16),16,"gold")
    T.line(f,18,-43,f:GetWidth()-36)
end
local function scroll(parent,x,y,width,height)
    local s=createScrollFrame(parent)
    s:SetPoint("TOPLEFT",x,y);s:SetWidth(width);s:SetHeight(height)
    local child=makeFrame("Frame",nil,s);child:SetWidth(width-6);child:SetHeight(height);s:SetScrollChild(child)
    return child,s
end
local function changed()
    UI.dirty=true;C.refresh()
end
local function report(ok,problem)
    if not ok and problem then U.say(problem) end
    changed()
end
local function waAction(action)
    local ok,message=action();if message then U.say(message)end
    if UI.waDialog and UI.waDialog:IsShown()then UI.WAOptions()end
    changed()
end
function UI.Choose(anchor,options,value,action)
    if UI.menu then UI.menu:Hide() end
    local previous=beginBuild("menu")
    local menu=makeFrame("Frame",nil,UI.window);UI.menu=menu
    local width=math.max(340,math.min(620,anchor:GetWidth()+30))
    local height=math.max(30,math.min(#options*30,270))
    foreground(menu,anchor);menu:SetWidth(width);menu:SetHeight(height+54);backdrop(menu);menu:SetClampedToScreen(true)
    menu:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",0,-4)
    local child=scroll(menu,10,-10,width-44,height)
    for i,item in ipairs(options) do
        local option=item
        local item=button(child,(option.value==value and "> " or "")..option.label,0,-(i-1)*30,width-50,function()menu:Hide();action(option.value)end)
        T.selected(item,option.value==value)
    end
    child:SetHeight(math.max(1,#options*30))
    button(menu,__m("Close"),width-110,-height-18,100,function()menu:Hide()end)
    endBuild(previous)
end
local function chooseButton(parent,label,x,y,width,options,value,action)
    local b
    b=button(parent,label,x,y,width,function()UI.Choose(b,options,value,action)end)
    local font=b:GetFontString();font:ClearAllPoints();font:SetPoint("LEFT",10,0);font:SetWidth(width-34);font:SetJustifyH("LEFT")
    local arrow=text(b,__m("v"),width-18,-8,12,10);arrow:SetTextColor(unpack(T.accent))
    return b
end
local function roles()
    return {{value="DPS",label=tr("Tank / DPS")},{value="HEALER",label=tr("Healer")},{value="LOCAL",label=tr("Own UI")}}
end
local function roleLabel(role)return tr(role=="DPS" and "Tank / DPS" or role=="HEALER" and "Healer" or "Own UI")end
local function templateDetail(role)
    local db=U.database();local template,source=db.templates[role],db.masters[role]
    local detail=not template and tr("No template yet") or template.pending and tr("Waiting for source visit") or ("#"..(template.revision or 0).."  |  "..(template.time or "").."  |  WA: "..(template.data.wa and template.data.wa.count or 0))
    return (source and (tr("Source")..": "..source.key.." / "..source.spec.."\n") or "")..detail
end
local function characterOptions()
    local options={}
    for _,key in ipairs(NS.Characters.keys()) do options[#options+1]={value=key,label=key} end
    return options
end
function UI.AddCharacter()
    if UI.addDialog then UI.addDialog:Hide() end
    local previous=beginBuild("add")
    local f=makeFrame("Frame",nil,UI.window);UI.addDialog=f
    foreground(f);f:SetSize(480,160);f:SetPoint("CENTER");backdrop(f);dialogHeader(f,"Name - Realm")
    local edit=makeFrame("EditBox",nil,f,"InputBoxTemplate");edit:SetSize(435,30);edit:SetPoint("TOPLEFT",22,-60);edit:SetAutoFocus(true);T.editBox(edit)
    button(f,__m("Save"),20,-112,150,function()
        local name,realm=edit:GetText():match("^%s*(.-)%s+%-%s+(.-)%s*$")
        if not name or name=="" or realm=="" then U.say(tr("Name - Realm"));return end
        if not NS.Characters.add(name.." - "..realm) then U.say(tr("Name - Realm"));return end
        f:Hide();changed()
    end)
    button(f,__m("Cancel"),300,-112,150,function()f:Hide()end)
    edit:SetScript("OnEscapePressed",function()f:Hide()end);edit:SetFocus()
    endBuild(previous)
end
function UI.overview(parent)
    local db=U.database()
    UI.templateLabels={}
    local automatic=panel(parent,12,0,838,64,"inset");T.section(automatic,tr("Automatic application"))
    check(automatic,"Apply at login and talent switch",12,-29,db.settings.enabled,function(value)
        db.settings.enabled=value;changed()
    end)
    button(automatic,tr("Language"),694,-25,130,function()
        local L=_G.RoleUISync_DocumentationLocale;if L then L:OpenHelp("localization")end
    end)
    UI.drafts=UI.drafts or {}
    UI.roleCards={}
    for i,role in ipairs({"DPS","HEALER"}) do
        local selectedRole=role
        local card=panel(parent,12+(i-1)*426,-78,412,298)
        T.section(card)
        UI.roleCards[role]=card
        T.line(card,1,-1,410)
        local source=db.masters[role];local template=db.templates[role]
        UI.drafts[role]=UI.drafts[role] or {key=source and source.key or U.key(),spec=source and source.spec or U.activeSpec()}
        local draft=UI.drafts[role]
        local title=text(card,roleLabel(role),14,-17,380,17);T.fontString(title,17,"gold")
        local label=text(card,tr("Master character"),14,-48,380,11);T.fontString(label,11,true)
        chooseButton(card,draft.key or tr("Select a character"),14,-67,384,characterOptions(),draft.key,function(value)draft.key=value;changed()end)
        chooseButton(card,tr(draft.spec==2 and "Talent 2" or "Talent 1"),14,-108,144,{{value=1,label=tr("Talent 1")},{value=2,label=tr("Talent 2")}},draft.spec,function(value)draft.spec=value;changed()end)
        button(card,__m("Set source"),168,-108,230,function()report(C.setMaster(selectedRole,draft.key,draft.spec))end,true)
        button(card,__m("Capture now"),14,-190,180,function()
            local ok,problem=C.captureTemplate(selectedRole,nil,true);report(ok,problem)
        end)
        button(card,__m("Use current character + talent"),14,-149,384,function()
            draft.key,draft.spec=U.key(),U.activeSpec();report(C.setMaster(selectedRole,draft.key,draft.spec))
        end)
        check(card,"Lock template",214,-194,template and template.locked,function(value)
            if db.templates[selectedRole] then db.templates[selectedRole].locked=value end;changed()
        end)
        T.line(card,14,-236,384)
        UI.templateLabels[role]=text(card,templateDetail(role),14,-251,384,11)
    end
    local common=panel(parent,12,-392,838,53,"inset")
    T.section(common)
    text(common,tr("Common settings source"),14,-18,370)
    chooseButton(common,roleLabel(db.settings.commonSource),400,-12,424,{{value="DPS",label=tr("Tank / DPS")},{value="HEALER",label=tr("Healer")}},db.settings.commonSource,function(value)report(C.setCommonSource(value))end)
    local actions=panel(parent,12,-454,838,60,"inset");T.section(actions,tr("Actions"))
    button(actions,__m("Apply now"),12,-27,190,function()C.schedule("Manual apply",0)end,true)
    button(actions,__m("Save own UI"),212,-27,190,function()report(C.saveCurrent())end)
    button(actions,__m("Reload UI"),412,-27,190,function()if ReloadUI then ReloadUI()end end)
    if not db.masters.DPS and not db.masters.HEALER then text(actions,tr("No sources configured. Prepare a UI, then select its character and active talent."),614,-20,210,11) end
end
function UI.characters(parent)
    local box=panel(parent,4,-44,848,430,"inset");T.section(box)
    text(parent,tr("Excluded characters keep their own saved layout."),12,-8,440)
    button(parent,__m("Refresh list"),460,-1,190,function()NS.Characters.discover();changed()end)
    button(parent,__m("Add character"),660,-1,185,UI.AddCharacter)
    local keys=NS.Characters.keys()
    text(parent,tr("Own characters")..": "..#keys,12,-30,440)
    local heading=panel(parent,8,-48,838,24,"inset")
    text(heading,tr("Character / Realm"),5,-5,345,11)
    text(heading,tr("Talent 1"),357,-5,190,11);text(heading,tr("Talent 2"),567,-5,190,11);text(heading,tr("Own UI"),767,-5,90,11)
    local child=scroll(parent,8,-78,820,383)
    for i,value in ipairs(keys) do
        local key=value;local char=U.character(key)
        local row=panel(child,0,-(i-1)*60,813,56,i%2==0 and "row" or "inset")
        text(row,key..(key==U.key() and " *" or ""),8,-8,336)
        local meta=text(row,(char.class or "")..(char.level and "  "..char.level or ""),8,-30,330,11);T.fontString(meta,11,true)
        for spec=1,2 do
            local slot=spec;local info=char.specs[slot];local x=350+(slot-1)*210
            chooseButton(row,roleLabel(char.excluded and "LOCAL" or info.role),x,-4,200,roles(),info.role,function(role)
                info.respecced=nil;report(C.setRole(key,slot,role))
            end)
            local talent=text(row,(info.tree or tr("No talents"))..(info.respecced and " ! "..tr("talents changed") or ""),x,-36,200,10);T.fontString(talent,10,true)
        end
        check(row,"",780,-12,char.excluded,function(value)C.exclude(key,value);changed()end)
    end
    child:SetHeight(math.max(1,#keys*60))
    text(parent,tr("Global addon data is shared. Own UI isolates the managed appearance, not aura logic or raid notes."),12,-481,825)
end
function UI.WAOptions()
    if UI.waDialog then UI.waDialog:Hide() end
    local previous=beginBuild("wa")
    local f=makeFrame("Frame",nil,UI.window);UI.waDialog=f
    foreground(f);f:SetSize(850,640);f:SetPoint("CENTER");backdrop(f);dialogHeader(f,"WeakAuras groups / Merfin")
    local cfg=U.database().settings.wa
    check(f,"All aura groups",18,-60,cfg.all,function(value)cfg.all=value;end)
    check(f,"Optional Merfin panel alignment",320,-60,cfg.merfin,function(value)cfg.merfin=value;end)
    local sourceBox=panel(f,18,-99,812,94,"inset")
    T.section(sourceBox)
    local options={{value="",label=tr("Auto-detect source panel")}}
    for _,panel in ipairs(NS.WA.panels()) do options[#options+1]={value=panel.id,label=panel.id} end
    for i,role in ipairs({"DPS","HEALER"}) do
        local currentRole=role
        text(sourceBox,roleLabel(role).." "..tr("Source panel"),12,-19-(i-1)*39,252)
        chooseButton(sourceBox,cfg.sourcePanels[role] or tr("Auto-detect source panel"),268,-12-(i-1)*39,530,options,cfg.sourcePanels[role] or "",function(value)
            cfg.sourcePanels[currentRole]=value~="" and value or nil;f:Hide();UI.WAOptions()
        end)
    end
    text(f,tr("Selected roots include all child auras. Only geometry is copied."),18,-210,800,11)
    local child=scroll(f,18,-240,780,286)
    local groups=NS.WA.groups()
    for i,item in ipairs(groups) do
        local entry=item
        local row=panel(child,0,-(i-1)*30,774,28,i%2==0 and "row" or "inset")
        check(row,entry.id,6,-4,cfg.roots[entry.key],function(value)cfg.roots[entry.key]=value or nil;cfg.all=false end)
    end
    child:SetHeight(math.max(1,#groups*30))
    local saved,role=NS.WAPositions.current()
    text(f,saved and(tr("Saved positions")..": "..(saved.time or "").."  |  "..roleLabel(role))or tr("No protected WA positions yet"),18,-542,812,11)
    text(f,tr("Only the master saves role positions. Imports cannot overwrite this save."),18,-565,812,11)
    button(f,__m("Save WA positions"),18,-596,220,function()waAction(C.saveWAPositions)end)
    button(f,__m("Restore WA positions"),248,-596,240,function()waAction(C.restoreWAPositions)end,true)
    button(f,__m("Undo WA restore"),498,-596,190,function()waAction(C.undoWAPositions)end)
    button(f,__m("Close"),718,-596,110,function()f:Hide();changed()end)
    endBuild(previous)
end
function UI.modules(parent)
    UI.moduleLabels={}
    button(parent,__m("WeakAuras groups / Merfin"),12,-3,300,UI.WAOptions)
    button(parent,__m("Restore WA positions"),324,-3,240,function()waAction(C.restoreWAPositions)end,true)
    local box=panel(parent,4,-38,848,447,"inset");T.section(box,tr("Installed modules"))
    local child=scroll(box,8,-31,812,404)
    local inventory=NS.Addons.inventory();local visible={}
    for _,def in ipairs(NS.modules) do if NS.Addons.visible(def,inventory) then visible[#visible+1]=def end end
    UI.visibleModules=visible
    for i,entry in ipairs(visible) do
        local def=entry;local y=-(i-1)*30;local mode=U.database().settings.modes[def.id]
        local row=panel(child,0,y,813,29,i%2==0 and "row" or "inset")
        text(row,tr(def.label),8,-8,312,11)
        local label=mode=="ROLE" and "By role" or mode=="COMMON" and "Common" or "Own / off"
        local control=chooseButton(row,tr(label),322,-1,220,{{value="ROLE",label=tr("By role")},{value="COMMON",label=tr("Common")},{value="OFF",label=tr("Own / off")}},mode,function(value)
            U.database().settings.modes[def.id]=value;changed()
        end)
        local provider=NS.Addons.provider(def,inventory)
        local version=provider and GetAddOnMetadata and GetAddOnMetadata(provider.name,"Version") or ""
        control:SetHeight(26)
        UI.moduleLabels[def.id]=text(row,moduleStatus(def,inventory)..(version and version~="" and "  "..version or ""),567,-8,238,11)
    end
    child:SetHeight(math.max(1,#visible*30))
    text(parent,tr("Addon activation is opt-in. ")..tr("GearLens item filters stay character-local."),12,-496,820,11)
    text(parent,tr("Keybindings keep global/character scope. Publish changes with Capture now."),12,-516,820,11)
end
function UI.Transfer(importing)
    if UI.transferDialog then UI.transferDialog:Hide() end
    local previous=beginBuild("transfer")
    local f=makeFrame("Frame",nil,UI.window);UI.transferDialog=f
    foreground(f);f:SetSize(850,560);f:SetPoint("CENTER");backdrop(f);dialogHeader(f,importing and "Import templates" or "Export templates")
    text(f,tr(importing and "Paste code, check it, then apply." or "Copy the code with Ctrl+C."),18,-57,790)
    local status=text(f,tr("Sources, characters and local backups are not transferred. Imported templates start locked."),18,-79,800)
    local s=createScrollFrame(f);s:SetPoint("TOPLEFT",20,-130);s:SetSize(780,330)
    T.panel(s,"inset")
    local edit=makeFrame("EditBox",nil,s);edit:SetWidth(770);edit:SetHeight(330);edit:SetMultiLine(true);edit:SetAutoFocus(false);edit:SetMaxLetters(0);edit:SetFontObject("ChatFontNormal");s:SetScrollChild(edit)
    T.fontString(edit,11);edit:SetTextInsets(8,8,8,8)
    T.focus(edit,s)
    local preview
    local apply=button(f,__m("Apply import"),470,-492,165,function()
        if preview then NS.Transfer.import(preview);f:Hide();changed() end
    end)
    apply:Disable();if not importing then apply:Hide() end
    edit:SetScript("OnTextChanged",function()preview=nil;apply:Disable()end)
    edit:SetScript("OnEscapePressed",function()edit:ClearFocus()end)
    if importing then
        button(f,__m("Check import"),280,-492,175,function()
            local ok,result=pcall(NS.Transfer.preview,edit:GetText())
            if ok then preview=result;status:SetText(table.concat(result.summary,"\n"));apply:Enable()
            else status:SetText(tostring(result));preview=nil;apply:Disable() end
        end)
    else
        local ok,result=pcall(NS.Transfer.export)
        if ok then edit:SetText(result);edit:SetFocus();edit:HighlightText() else status:SetText(tostring(result)) end
    end
    button(f,__m("Close"),650,-492,150,function()f:Hide()end)
    UI.transferEdit,UI.transferStatus=edit,status
    f:SetScript("OnHide",function()preview=nil;edit:SetText("");apply:Disable()end)
    endBuild(previous)
end
function UI.recovery(parent)
    text(parent,tr(NS.Retention and "Previous ETALON versions" or "Restoring switches this talent to Own UI and pauses its source capture."),12,-8,825)
    local backups=U.character().backups
    local recovery=panel(parent,12,-38,828,190,"inset");T.section(recovery,tr("Recovery points"))
    if NS.Retention then
        local db=U.database();NS.Retention.trim(db)
        text(recovery,tr("Keep previous versions per ETALON"),12,-29,620,11)
        local options={};for i=1,5 do options[#options+1]={value=i,label=tostring(i)} end
        chooseButton(recovery,tostring(db.settings.etalonHistoryLimit),710,-22,104,options,db.settings.etalonHistoryLimit,function(value)NS.Retention.setLimit(value);changed()end)
        UI.historySelection=UI.historySelection or {}
        for n,role in ipairs({"DPS","HEALER"}) do
            local key=role;local history=db.templateHistory[role];local choices={}
            for i,entry in ipairs(history) do choices[#choices+1]={value=i,label=roleLabel(role).."  #"..tostring(entry.revision or "?").."  "..tostring(entry.time or "")} end
            local selected=math.min(UI.historySelection[role] or 1,#history)
            local label=choices[selected] and choices[selected].label or roleLabel(role)..": "..tr("No earlier ETALON version")
            local choice=chooseButton(recovery,label,12,-58-(n-1)*35,610,choices,selected,function(value)UI.historySelection[key]=value;changed()end)
            local restore=button(recovery,__m("Restore ETALON"),632,-58-(n-1)*35,182,function()report(NS.Retention.restore(key,selected));changed()end)
            if #history==0 then choice:Disable() end
            if #history==0 or not U.master(role) or db.templates[role] and db.templates[role].locked then restore:Disable() end
        end
        local choices={};for i,entry in ipairs(backups)do choices[#choices+1]={value=i,label=tostring(entry.time or "").." | "..tostring(entry.reason or "")}end
        local selected=math.min(UI.legacyBackupSelection or 1,#backups)
        local choice=chooseButton(recovery,tr("Legacy own UI recovery").." ("..#backups..")",12,-137,610,choices,selected,function(value)UI.legacyBackupSelection=value;changed()end)
        local restore=button(recovery,__m("Restore"),632,-137,182,function()report(C.restore(selected))end)
        if #backups==0 then choice:Disable();restore:Disable() end
    elseif #backups==0 then
        text(recovery,tr("No recovery points yet."),18,-72,790)
    end
    if not NS.Retention then for i,entry in ipairs(backups) do
        local index=i;local y=-28-(i-1)*48
        local row=panel(recovery,12,y,804,44,i%2==0 and "row" or "inset")
        text(row,entry.time.." | "..tr(entry.spec==1 and "Talent 1" or "Talent 2").."\n"..(entry.reason or ""),12,-7,594,11)
        button(row,__m("Restore"),630,-8,162,function()report(C.restore(index))end)
    end end
    local transfer=panel(parent,12,-239,828,62,"inset");T.section(transfer,tr("Recovery / transfer"))
    button(transfer,__m("Export templates"),12,-28,250,function()UI.Transfer(false)end)
    button(transfer,__m("Import templates"),274,-28,250,function()UI.Transfer(true)end)
    button(transfer,__m("Undo last import"),536,-28,280,function()if not NS.Transfer.undo() then U.say("No import to undo.")end;changed()end)
    local lines={}
    for i,item in ipairs(U.database().log) do if i<=7 then lines[#lines+1]=(item.time or "").."  "..item.text end end
    local log=panel(parent,12,-312,828,177,"inset");T.section(log)
    local title=text(log,tr("Recent activity"),12,-12,800,11);T.fontString(title,11,"gold")
    text(log,table.concat(lines,"\n"),12,-39,800,11)
end
function UI.Refresh()
    if not UI.window or not UI.window:IsShown() then return end
    local role=U.role(nil,U.activeSpec())
    local status=tr(U.database().settings.enabled and C.status or "Paused")
    if C.pending then status=tr("Pending talent change / combat / editor") end
    if C.needsReload then status=status.." | /reload" end
    if #status>145 then status=status:sub(1,142).."..." end
    UI.status:SetText(U.key().." | "..tr("Current talent")..": "..U.activeSpec().." | "..roleLabel(role).."\n"..status)
    for sourceRole,label in pairs(UI.templateLabels or {}) do label:SetText(templateDetail(sourceRole)) end
    local inventory=NS.Addons.inventory()
    for _,def in ipairs(UI.visibleModules or {}) do
        if UI.moduleLabels and UI.moduleLabels[def.id] then
            local provider=NS.Addons.provider(def,inventory)
            local version=provider and GetAddOnMetadata and GetAddOnMetadata(provider.name,"Version") or ""
            UI.moduleLabels[def.id]:SetText(moduleStatus(def,inventory)..(version and version~="" and "  "..version or ""))
        end
    end
    if not UI.dirty then return end
    NS.Characters.discover()
    UI.dirty=false
    if UI.content then UI.content:Hide() end
    local previous=beginBuild("page"..UI.page)
    UI.content=makeFrame("Frame",nil,UI.window);UI.content:SetPoint("TOPLEFT",232,-145);UI.content:SetSize(880,510)
    local titles={"Overview / sources","Characters / talents","What to sync","Recovery / transfer"}
    UI.pageTitle:SetText(tr(titles[UI.page]));UI.navigationTitle:SetText(tr("Navigation"))
    for i,b in ipairs(UI.tabs) do
        b:SetText(tr(titles[i]));T.selected(b,i==UI.page)
        if i==UI.page then b:Disable()else b:Enable()end
    end
    local render=({UI.overview,UI.characters,UI.modules,UI.recovery})[UI.page]
    render(UI.content)
    endBuild(previous)
end
function UI.Toggle()
    T.refresh()
    if not UI.window then
        local f=CreateFrame("Frame","RoleUISyncWindow",UIParent);UI.window=f
        f:SetSize(1140,674);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");backdrop(f);f:EnableMouse(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:SetClampedToScreen(true)
        local saved=type(RoleUISyncCharDB)=="table" and type(RoleUISyncCharDB.ui)=="table" and RoleUISyncCharDB.ui.window
        if type(saved)=="table" and NS.preferences.anchor(saved.point) and NS.preferences.anchor(saved.relativePoint)
            and type(saved.x)=="number" and type(saved.y)=="number" and math.abs(saved.x)<100000 and math.abs(saved.y)<100000 then
            f:ClearAllPoints();f:SetPoint(saved.point,UIParent,saved.relativePoint,saved.x,saved.y)
        end
        if UIParent.GetWidth and UIParent.GetHeight then f:SetScale(math.min(1,(UIParent:GetWidth()-24)/1140,(UIParent:GetHeight()-24)/674)) end
        f:SetScript("OnDragStart",function(self)self:StartMoving()end);f:SetScript("OnDragStop",function(self)
            self:StopMovingOrSizing()
            if not self.GetPoint then return end
            local point,_,relativePoint,x,y=self:GetPoint()
            if point and relativePoint and type(x)=="number" and type(y)=="number" then
                if type(RoleUISyncCharDB)~="table" then RoleUISyncCharDB={} end
                if type(RoleUISyncCharDB.ui)~="table" then RoleUISyncCharDB.ui={} end
                RoleUISyncCharDB.ui.window={point=point,relativePoint=relativePoint,x=x,y=y}
            end
        end)
        UI.topAccent=T.line(f,1,-1,1138)
        UI.brand=text(f,brand,24,-20,440,21)
        UI.closeButton=create("Button",nil,f,"UIPanelCloseButton")
        UI.closeButton:SetPoint("TOPLEFT",1092,-18);UI.closeButton:SetSize(28,28)
        UI.closeButton:SetScript("OnClick",function()f:Hide()end);T.close(UI.closeButton)
        UI.status=text(f,"",500,-18,570,11)
        UI.sidebar=panel(f,12,-74,196,586,"inset")
        UI.mainPanel=panel(f,220,-74,908,586,"inset")
        UI.versionLabel=text(UI.mainPanel,__m("v")..NS.version,740,-22,150,11);UI.versionLabel:SetJustifyH("RIGHT")
        UI.navigationTitle=text(UI.sidebar,tr("Navigation"),14,-18,170,11)
        T.line(UI.sidebar,12,-42,172)
        UI.sidebarFooter=text(UI.sidebar,__m("WotLK 3.3.5a"),14,-546,168,11)
        UI.pageTitle=text(UI.mainPanel,"",16,-17,860,18)
        UI.caption=text(UI.mainPanel,__m("Tank / DPS  |  Healer  |  Dual Talent"),16,-45,860,11);T.fontString(UI.caption,11,true)
        UI.tabs={}
        for i=1,4 do
            local page=i
            UI.tabs[i]=button(UI.sidebar,"",12,-58-(i-1)*52,172,function()
                if UI.menu then UI.menu:Hide() end
                UI.page=page;changed()
            end)
            UI.tabs[i]:SetHeight(40)
        end
        UISpecialFrames=UISpecialFrames or {};table.insert(UISpecialFrames,"RoleUISyncWindow")
        f:SetScript("OnShow",function()UI.dirty=true;UI.Refresh()end)
        f:SetScript("OnHide",function()
            for _,dialog in pairs({UI.menu,UI.waDialog,UI.addDialog,UI.transferDialog})do dialog:Hide()end
            if UI.transferEdit then UI.transferEdit:SetText("")end
        end)
        f:Hide()
    end
    T.panel(UI.window);T.panel(UI.sidebar,"inset");T.panel(UI.mainPanel,"inset")
    T.section(UI.mainPanel);T.section(UI.sidebar)
    T.fontString(UI.brand,21)
    UI.topAccent:SetVertexColor(unpack(T.border))
    T.fontString(UI.status,11,"blue")
    T.fontString(UI.versionLabel,11,true);T.fontString(UI.sidebarFooter,11,true)
    T.fontString(UI.navigationTitle,11,"gold")
    T.fontString(UI.pageTitle,18,"gold");T.fontString(UI.caption,11,true);T.close(UI.closeButton)
    if UIParent.GetWidth and UIParent.GetHeight then UI.window:SetScale(math.min(1,(UIParent:GetWidth()-24)/1140,(UIParent:GetHeight()-24)/674)) end
    for _,tab in ipairs(UI.tabs) do T.button(tab) end
    if UI.window:IsShown() then UI.window:Hide() else UI.window:Show();UI.dirty=true;UI.Refresh() end
end
