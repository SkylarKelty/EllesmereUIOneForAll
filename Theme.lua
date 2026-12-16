if EUI_CLIENT_BLOCKED then return end
local addon, ns = ...
local EUI, api = EllesmereUI, OneForAll_API
if not (api and api.version and api.version >= 1) then return end

local skin, host, header, edge, tabLine, active
local faces = {}
local function layer(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:EnableMouse(false)
    return f
end

function ns.Get(key)
    return not OneForAllEUIDB or OneForAllEUIDB[key] ~= false
end

local facePath = "Interface\\AddOns\\EllesmereUI\\media\\fonts\\FiraSans Medium.ttf"
local function setFont(fs, size)
    local family = EUI.GetFontFamily and EUI.GetFontFamily(facePath, size, "", false)
    if family then fs:SetFontObject(family)
    else EUI.ApplyModuleFontFamily(fs, facePath, size, nil, "") end
end

local function label(parent, size)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    setFont(fs, size)
    fs:SetTextColor(.91,.93,.96)
    fs:SetWordWrap(false)
    return fs
end

-- The tab strip may be reordered, translated, or missing hidden tabs.
-- OneForAll uses a 4 x 2 glyph atlas and a separate puzzle icon.
local glyphs = { [0]="armory", "dungeons", "professions", "qol", "talents", "books", "pets", "settings" }
local titles = {
    armory="Armory", dungeons="Dungeons & Raids", professions="Professions",
    qol="Quality of Life", talents="Talent Trees", books="Library Books",
    pets="Hunter Pets", settings=SETTINGS or "Settings", plugins="Plugins",
}
local function tabKey(button, icon, caption)
    local text = caption and caption:GetText()
    if button:GetPoint(1) == "TOPRIGHT" and (not text or text == "") then return "plugins" end
    local u, v, _, bottom, right = icon:GetTexCoord()
    if right and math.abs(right-u-.25) < .001 and math.abs(bottom-v-.5) < .001 then
        return glyphs[math.floor(u*4+.5) + 4*math.floor(v*2+.5)]
    end
    for key, title in pairs(titles) do if title == text then return key end end
end

-- These layers belong to the companion. Original buttons, click targets,
-- scripts, settings, search and panel contents stay with OneForAll.
local function buildFrame(frame)
    host, faces = frame, {}
    edge = layer(frame)
    edge:SetFrameLevel(frame:GetFrameLevel()+20)
    edge:SetAllPoints()
    EUI.PP.CreateBorder(edge, 1,1,1,.35)

    header = layer(frame)
    header:SetFrameLevel(frame:GetFrameLevel()+3)
    header:SetPoint("TOPLEFT", 1,-1)
    header:SetPoint("TOPRIGHT", -1,-1)
    header:SetHeight(80)
    local base = header:CreateTexture(nil, "BACKGROUND")
    base:SetAllPoints()
    base:SetColorTexture(.04,.05,.06,1)
    local shell = layer(header)
    shell:SetAllPoints()
    skin.Shell(shell, {noTopBar=true, noBorder=true})
    local title = layer(header)
    title:SetAllPoints()
    title:SetFrameLevel(shell:GetFrameLevel()+2)
    header.tint = title:CreateTexture(nil, "BACKGROUND")
    header.tint:SetAllPoints()
    header.logo = title:CreateTexture(nil, "ARTWORK")
    header.logo:SetSize(46,46)
    header.logo:SetPoint("LEFT", 20,0)
    header.logo:SetTexture("Interface\\AddOns\\OneForAll\\Assets\\minimap_icon")
    header.logo:SetDesaturated(true)
    header.name = label(title, 23)
    header.name:SetPoint("TOPLEFT", 80,-15)
    header.name:SetText("OneForAll")
    header.section = label(title, 13)
    header.section:SetJustifyH("LEFT")
    header.section:SetPoint("TOPLEFT", 81,-46)
    header.section:SetWidth(400)

    tabLine = layer(frame)
    -- Stay below the original buttons, including any newly revealed tabs
    -- that have not yet been seen by the companion.
    tabLine:SetFrameLevel(frame:GetFrameLevel())
    tabLine:SetPoint("TOPLEFT", 1,-81)
    tabLine:SetPoint("TOPRIGHT", -1,-81)
    tabLine:SetHeight(36)
    tabLine.fill = tabLine:CreateTexture(nil, "ARTWORK", nil, 5)
    tabLine.fill:SetAllPoints()
    tabLine.fill:SetColorTexture(.035,.04,.05,1)
end

-- The v1 API announces tab changes but has no skin setter. Recognise
-- the 6.x navigation row by geometry and use the displayed localised
-- caption and glyph. Unknown controls keep their native appearance.
local function inspect(button)
    if button:IsForbidden() or not button:IsObjectType("Button") or button:IsProtected() then return end
    local point, _, _, _, y = button:GetPoint(1)
    if not point or not y then return end
    local w, h = button:GetSize()
    local tab = (point == "TOPLEFT" or point == "TOPRIGHT") and math.abs(y+84)<1 and math.abs(h-31)<1
    local tool = math.abs(w-30)<1 and math.abs(h-26)<1 and button:GetFrameLevel()==host:GetFrameLevel()+25
    if not tab and not tool then return end
    local caption, icon
    for _, region in ipairs({button:GetRegions()}) do
        if region:IsObjectType("FontString") then caption = region
        elseif region:IsObjectType("Texture") and region:IsShown() then
            local size = tab and 16 or 14
            if math.abs(region:GetWidth()-size)<.5 and math.abs(region:GetHeight()-size)<.5
                and region:GetTexture() then icon=region end
        end
    end
    if not icon then return end
    return tab and "tabs" or "header", caption, icon
end

local function paintFace(f, hover)
    local r,g,b = skin.GetAccentColor()
    local baseR,baseG,baseB = skin.GetPanelColor()
    local selected = f.selected
    local weight = selected and .19 or hover and .075 or .035
    local function tint(base, accent) return base*(1-weight) + accent*weight end
    f.fill:SetColorTexture(tint(baseR,r),tint(baseG,g),tint(baseB,b),1)
    f.bar:SetColorTexture(r,g,b, selected and 1 or 0)
    if selected then
        f.icon:SetVertexColor(r,g,b)
        f.text:SetTextColor(.97,.98,1)
    elseif hover then
        f.icon:SetVertexColor(.9,.93,.97)
        f.text:SetTextColor(.9,.93,.97)
    else
        f.icon:SetVertexColor(.72,.75,.8)
        f.text:SetTextColor(.78,.81,.85)
    end
    f.hover = hover
end

local function makeFace(button, kind, caption, icon)
    local f = layer(button)
    f:SetAllPoints()
    if kind=="tabs" then f:SetFrameLevel(host:GetFrameLevel()+4) end
    f.kind, f.caption = kind, caption
    if kind == "tabs" then f.key = tabKey(button, icon, caption) end
    f.fill = f:CreateTexture(nil, "BACKGROUND")
    f.fill:SetAllPoints()
    f.bar = f:CreateTexture(nil, "ARTWORK")
    f.bar:SetPoint("BOTTOMLEFT")
    f.bar:SetPoint("BOTTOMRIGHT")
    f.bar:SetHeight(2)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetTexture(icon:GetTexture())
    f.icon:SetTexCoord(icon:GetTexCoord())
    f.icon:SetSize(icon:GetSize())
    f.icon:SetDesaturated(true)
    f.text = label(f, 13)
    faces[button] = f
    return f
end

-- PANEL_OPENED supplies the selected key. The native textures' colours
-- can stay unchanged when the page changes, so never infer selection from them.
local function selectTab()
    local section = titles[active]
    for _, f in pairs(faces) do
        f.selected = active ~= nil and f.key == active
        if f.selected and f.caption then
            local text = f.caption:GetText()
            if text and text ~= "" then section = text end
        end
        paintFace(f, f.hover)
    end
    header.section:SetText(section or "Forever Companion")
end

local function updateFaces()
    for _, button in ipairs({host:GetChildren()}) do
        local f = faces[button]
        if not f then
            local kind, caption, icon = inspect(button)
            if kind then f=makeFace(button, kind, caption, icon) end
        end
        if f then
            f:SetShown(ns.Get(f.kind))
            local text = f.caption and f.caption:GetText()
            f.text:SetText(text or "")
            f.icon:ClearAllPoints()
            f.text:ClearAllPoints()
            if text and text ~= "" then
                local space = math.max(1, button:GetWidth()-30)
                local _, size = f.caption:GetFont()
                setFont(f.text, size or 13)
                f.text:SetWidth(space)
                local width = math.min(space, f.text:GetUnboundedStringWidth() or 0)
                f.icon:SetPoint("CENTER", f, "CENTER", -(width+6)/2, 0)
                f.text:SetJustifyH("LEFT")
                f.text:SetPoint("LEFT", f.icon, "RIGHT", 6,0)
            else
                f.icon:SetPoint("CENTER")
            end
        end
    end
    selectTab()
end

-- One hover check for the small set of visible controls. No handlers on
-- the host buttons and no traversal of the content or scroll lists.
local since = 0
local function hover(_, dt)
    since = since+dt
    if since < .06 then return end
    since = 0
    for button, f in pairs(faces) do
        if f:IsVisible() then
            local over = button:IsMouseOver()
            if over ~= f.hover then paintFace(f,over) end
        end
    end
end

local function refresh()
    if not skin or not api.IsWindowShown() then return end
    local frame = _G.OneForAllFrame
    if not frame or frame:IsForbidden() or frame:IsProtected() then return end
    -- The public panel links remain usable if a future layout changes.
    if math.abs(frame:GetWidth()-1040)>1 then
        if frame==host then
            header:Hide()
            edge:Hide()
            tabLine:Hide()
            for _,face in pairs(faces) do face:Hide() end
        end
        return
    end
    if frame ~= host then buildFrame(frame) end
    local r,g,b = skin.GetAccentColor()
    header:SetShown(ns.Get("header"))
    edge:SetShown(ns.Get("border"))
    EUI.PP.SetBorderColor(edge,r,g,b,.65)
    EUI.Gradient.Solid(header.tint,"HORIZONTAL",r,g,b,.16, r,g,b,0)
    header.logo:SetVertexColor(r,g,b)
    header.section:SetTextColor(r,g,b)
    tabLine:SetShown(ns.Get("tabs"))
    updateFaces()
    header:SetScript("OnUpdate", ns.Get("header") and hover or nil)
    tabLine:SetScript("OnUpdate", not ns.Get("header") and hover or nil)
end

function ns.Set(key, value)
    OneForAllEUIDB = OneForAllEUIDB or {}
    OneForAllEUIDB[key] = value == true
    refresh()
end

api.On("PANEL_OPENED", function(tab)
    active = tab
    -- Update the existing overlays even if a new page has made the host
    -- protected. Only layout discovery requires an unprotected host.
    if header then selectTab() end
    refresh()
end)

EUI.RegisterSkin(addon, function(S)
    skin = S
    S.OnLooksChanged(refresh)
    refresh()
end)
