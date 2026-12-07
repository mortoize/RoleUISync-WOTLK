local function __m(value) local L=_G["RoleUISync_DocumentationLocale"];return L and L:Source(value)or value end
local _,NS=...
local Theme={gold={215/255,181/255,109/255},blue={118/255,184/255,231/255}}
NS.Theme=Theme
local blank="Interface\\Buttons\\WHITE8X8"
local fonts=setmetatable({},{__mode="k"})
local function engine() return ElvUI and ElvUI[1] end
local function skins()
    local e=engine()
    return e and e.GetModule and e:GetModule("Skins",true)
end
local function rgb(color,fallback)
    color=color or fallback or {1,1,1}
    return {color.r or color[1],color.g or color[2],color.b or color[3]}
end

function Theme.refresh()
    local e=engine()
    local media=e and e.media or {}
    Theme.accent=rgb(media.rgbvaluecolor,Theme.blue)
    Theme.background=rgb(media.backdropcolor,{0.09,0.09,0.10})
    Theme.border=rgb(media.bordercolor,{0.02,0.02,0.02})
    Theme.body=rgb(media.textcolor,HIGHLIGHT_FONT_COLOR)
    Theme.muted=rgb(GRAY_FONT_COLOR,{0.65,0.65,0.65})
    Theme.font=media.normFont or "Fonts\\FRIZQT__.TTF"
    Theme.texture=media.blankTex or blank
    Theme.pixel=e and e.mult or 1
    for font,config in pairs(fonts) do Theme.fontString(font,config.size,config.role) end
end
Theme.refresh()

function Theme.panel(frame,tone)
    if engine() and frame.SetTemplate then frame:SetTemplate("Default")
    else
        frame:SetBackdrop({bgFile=Theme.texture,edgeFile=Theme.texture,tile=false,edgeSize=Theme.pixel,
            insets={left=0,right=0,top=0,bottom=0}})
    end
    local factor=tone=="row" and 1.22 or 1
    local c=Theme.background
    frame:SetBackdropColor(math.min(1,c[1]*factor),math.min(1,c[2]*factor),math.min(1,c[3]*factor),1)
    frame:SetBackdropBorderColor(Theme.border[1],Theme.border[2],Theme.border[3],1)
end
function Theme.fontString(fs,size,role)
    fonts[fs]={size=size,role=role}
    local e=engine()
    local general=e and e.db and e.db.general or {}
    local configured=general.fontSize or 11
    local scaled=math.max(8,configured+(size or 11)-11)
    if e and fs.FontTemplate then fs:FontTemplate(nil,scaled)
    else
        fs:SetFont(Theme.font,scaled,general.fontStyle or "OUTLINE")
        fs:SetShadowOffset(0,0)
    end
    fs:SetTextColor(unpack(role==true and Theme.muted or Theme[role] or Theme.body))
end
local function paint(button)
    local c=button.ruiSelected and Theme.blue or Theme.accent
    local enabled=button:IsEnabled()
    local disabled=enabled==false or enabled==0
    local active=button.ruiSelected
    local glow=button.ruiHover and not disabled
    local bg=Theme.background
    button:SetBackdropColor(bg[1],bg[2],bg[3],1)
    if button.ruiSelection then
        if active then button.ruiSelection:Show();button.ruiSelectionLine:Show()
        else button.ruiSelection:Hide();button.ruiSelectionLine:Hide() end
    end
    if active or glow then button:SetBackdropBorderColor(c[1],c[2],c[3],1)
    else button:SetBackdropBorderColor(Theme.border[1],Theme.border[2],Theme.border[3],1) end
    local font=button:GetFontString()
    if font then
        Theme.fontString(font,12,active and "blue" or disabled and "muted" or button.ruiPrimary and "gold" or nil)
        if glow then font:SetTextColor(c[1],c[2],c[3]) end
    end
end
function Theme.button(button,primary)
    local s=skins()
    if s and s.HandleButton then s:HandleButton(button,true)
    else
        for _,method in ipairs({"SetNormalTexture","SetPushedTexture","SetHighlightTexture","SetDisabledTexture"}) do button[method](button,"") end
    end
    Theme.panel(button)
    button.ruiPrimary=primary
    button.ruiHover=false
    local font=button:GetFontString()
    if font then Theme.fontString(font,12);font:SetWordWrap(false) end
    if not button.ruiPaintHook then
        button.ruiPaintHook=true
        button:HookScript("OnEnter",function(self)self.ruiHover=true;paint(self)end)
        button:HookScript("OnLeave",function(self)self.ruiHover=false;paint(self)end)
        button:HookScript("OnEnable",paint);button:HookScript("OnDisable",paint)
    end
    paint(button)
end
function Theme.selected(button,selected)
    if not button.ruiSelection then
        local fill=button:CreateTexture(nil,"BACKGROUND")
        fill:SetPoint("TOPLEFT",1,-1);fill:SetPoint("BOTTOMRIGHT",-1,1)
        fill:SetTexture(Theme.texture);fill:SetVertexColor(unpack(Theme.blue));fill:SetAlpha(.16)
        button.ruiSelection=fill
        local line=button:CreateTexture(nil,"OVERLAY")
        line:SetPoint("BOTTOMLEFT",1,1);line:SetPoint("BOTTOMRIGHT",-1,1);line:SetHeight(1)
        line:SetTexture(Theme.texture);line:SetVertexColor(unpack(Theme.blue));button.ruiSelectionLine=line
    end
    button.ruiSelected=selected;paint(button)
end
function Theme.checkbox(button)
    button:SetSize(20,20)
    local s=skins()
    if s and s.HandleCheckBox then s:HandleCheckBox(button);return end
    button:SetNormalTexture("");button:SetPushedTexture("");button:SetHighlightTexture("")
    Theme.panel(button,"inset")
    button:SetCheckedTexture(Theme.texture)
    local checked=button:GetCheckedTexture()
    checked:ClearAllPoints();checked:SetPoint("TOPLEFT",4,-4);checked:SetPoint("BOTTOMRIGHT",-4,4)
    checked:SetVertexColor(Theme.accent[1],Theme.accent[2],Theme.accent[3],1)
    button:SetScript("OnEnter",function(self)self:SetBackdropBorderColor(unpack(Theme.accent))end)
    button:SetScript("OnLeave",function(self)self:SetBackdropBorderColor(unpack(Theme.border))end)
end
function Theme.editBox(edit)
    local s=skins()
    for _,region in ipairs({edit:GetRegions()}) do
        if region:GetObjectType()=="Texture" then region:SetTexture(nil) end
    end
    if s and s.HandleEditBox then
        if edit.StripTextures then edit:StripTextures() end
        s:HandleEditBox(edit)
    else Theme.panel(edit,"inset") end
    Theme.fontString(edit,12)
    edit:SetTextInsets(8,8,4,4)
    Theme.focus(edit)
end
function Theme.section(parent,title)
    local frame=parent.ruiSection
    if not frame then
        frame=CreateFrame("Frame",nil,parent);parent.ruiSection=frame
        frame:SetAllPoints(parent);frame:EnableMouse(false)
        frame.label=frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
        frame.label:SetPoint("TOPLEFT",12,-8);frame.label:SetJustifyH("LEFT")
    end
    -- Equal-level frame backdrops have no reliable drawing order in 3.3.5a.
    -- Keep the non-interactive gold edge above its panel, also after pooled
    -- reparenting or a parent's level change.
    frame:SetFrameLevel(parent:GetFrameLevel()+1)
    frame:SetBackdrop({edgeFile=Theme.texture,edgeSize=Theme.pixel})
    frame:SetBackdropBorderColor(unpack(Theme.gold))
    Theme.fontString(frame.label,11,"gold");frame.label:SetText(title or "");frame:Show()
    return frame
end
local function focusColor(edit)
    if edit.ruiPaintingFocus then return end
    local target=edit.ruiFocusTarget;if not target then return end
    edit.ruiPaintingFocus=true
    local focused=edit.HasFocus and edit:HasFocus() and edit:IsShown() and not edit.ruiFocusHidden
    if focused then
        if not edit.ruiRestingColor then
            edit.ruiRestingColor=target.GetBackdropBorderColor and {target:GetBackdropBorderColor()} or {Theme.border[1],Theme.border[2],Theme.border[3],1}
            if edit.GetBlinkSpeed then edit.ruiRestingBlink=edit:GetBlinkSpeed() end
        end
        target:SetBackdropBorderColor(Theme.blue[1],Theme.blue[2],Theme.blue[3],1)
        if edit.SetBlinkSpeed then edit:SetBlinkSpeed(.5) end
    elseif edit.ruiRestingColor then
        target:SetBackdropBorderColor(unpack(edit.ruiRestingColor));edit.ruiRestingColor=nil
        if edit.ruiRestingBlink and edit.SetBlinkSpeed then edit:SetBlinkSpeed(edit.ruiRestingBlink) end
        edit.ruiRestingBlink=nil
    end
    edit.ruiPaintingFocus=nil
end
function Theme.focus(edit,target)
    if edit.ruiRestingColor then edit.ruiFocusHidden=true;focusColor(edit) end
    edit.ruiFocusTarget=target or edit.backdrop or edit
    edit.ruiFocusHidden=nil
    if not edit.ruiFocusHook then
        edit.ruiFocusHook=true
        for _,event in ipairs({"OnEditFocusGained","OnEditFocusLost"}) do edit:HookScript(event,function(self)focusColor(self)end) end
        edit:HookScript("OnHide",function(self)self.ruiFocusHidden=true;focusColor(self)end)
        edit:HookScript("OnShow",function(self)self.ruiFocusHidden=nil;focusColor(self)end)
        if edit.HasScript and edit:HasScript("OnDisable") then edit:HookScript("OnDisable",function(self)self.ruiFocusHidden=true;focusColor(self)end) end
        if edit.HasScript and edit:HasScript("OnEnable") then edit:HookScript("OnEnable",function(self)self.ruiFocusHidden=nil;focusColor(self)end) end
    end
    local surface=edit.ruiFocusTarget
    surface.ruiFocusEditors=surface.ruiFocusEditors or setmetatable({},{__mode="k"})
    if not surface.ruiFocusEditors[edit] and hooksecurefunc then
        surface.ruiFocusEditors[edit]=true
        hooksecurefunc(surface,"SetBackdropBorderColor",function(_,r,g,b,a)
            if edit.ruiFocusTarget==surface and edit.ruiRestingColor and not edit.ruiPaintingFocus then
                edit.ruiRestingColor={r,g,b,a or 1};focusColor(edit)
            end
        end)
    end
    focusColor(edit)
end
function Theme.scrollbar(scroll)
    local name=scroll:GetName().."ScrollBar"
    local bar=_G[name]
    if not bar then return end
    local s=skins()
    if s and s.HandleScrollBar then s:HandleScrollBar(bar);return end
    Theme.panel(bar,"inset")
    local thumb=bar:GetThumbTexture()
    if thumb then thumb:SetTexture(Theme.texture);thumb:SetVertexColor(unpack(Theme.accent)) end
    for _,item in ipairs({{"ScrollUpButton","^"},{"ScrollDownButton","v"}}) do
        local arrow=_G[name..item[1]]
        if arrow then
            if not arrow:GetFontString() then
                local label=arrow:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
                label:SetPoint("CENTER");arrow:SetFontString(label)
            end
            arrow:SetText(item[2]);arrow:SetNormalFontObject("GameFontNormalSmall")
            Theme.button(arrow)
        end
    end
end
function Theme.close(button)
    local s=skins()
    if s and s.HandleCloseButton then
        if not button.ruiCloseSkinned then s:HandleCloseButton(button);button.ruiCloseSkinned=true end
    else
        button:SetNormalFontObject("GameFontNormalSmall");button:SetText(__m("x"));Theme.button(button)
    end
end
function Theme.line(parent,x,y,width,height,accent)
    parent.ruiLines=parent.ruiLines or {};parent.ruiLineUsed=(parent.ruiLineUsed or 0)+1
    local texture=parent.ruiLines[parent.ruiLineUsed]
    if not texture then texture=parent:CreateTexture(nil,"ARTWORK");parent.ruiLines[parent.ruiLineUsed]=texture end
    texture:ClearAllPoints();texture:Show()
    texture:SetTexture(Theme.texture);texture:SetPoint("TOPLEFT",x,y);texture:SetSize(width,height or 1)
    texture:SetVertexColor(unpack(accent and Theme.blue or Theme.border))
    return texture
end
local e=engine()
if e and e.UpdateFontTemplates and hooksecurefunc then hooksecurefunc(e,"UpdateFontTemplates",Theme.refresh) end
