local addon, ns = ...
if EUI_CLIENT_BLOCKED then return end

local EUI, api = EllesmereUI, OneForAll_API
if not (EUI and EUI.RegisterPlugin and api and api.version and api.version >= 1) then return end

local description = "To style OneForAll, enable third-party skinning in Blizzard Skins+."
local function openIntegration()
    EUI.OpenPlugin(addon, "Window", "Integration")
end

-- Each host refreshes its own controls after a click. Keep the other
-- window in sync as well, including changes made through EllesmereUI Undo.
local function option(key, label, hint)
    local function get() return ns.Get(key) end
    return {
        eui = function()
            return { type="toggle", text=label, tooltip=hint, getValue=get, setValue=function(on)
                ns.Set(key, on)
                api.RefreshPanel(addon)
            end }
        end,
        ofa = { type="toggle", label=label, desc=hint, get=get, set=function(on)
            ns.Set(key, on)
            local module = EUI.GetPluginModuleKey(addon, "Window")
            if module and EUI:GetActiveModule() == module then EUI:RefreshPage() end
        end },
    }
end

local header = option("header", "Window header", "Style the top of the OneForAll window.")
local tabs = option("tabs", "Tab accents", "Highlight the active tab with your theme colour.")
local border = option("border", "Window border", "Frame OneForAll with an EllesmereUI border.")

local function link(text, tab)
    return { type="button", text=text, onClick=function()
        if tab then
            if not api.OpenTab(tab) then return end
        elseif not api.IsWindowShown() then
            api.ToggleWindow()
        end
        -- The options dialog would otherwise obscure OneForAll.
        if EUI.Hide then EUI:Hide() end
    end }
end

local function buildPage(_, parent, y)
    local W = EUI.Widgets
    local function section(title)
        local _, height = W:SectionHeader(parent, title, y)
        y = y - height
    end
    local function row(left, right)
        local _, height = W:DualRow(parent, y, left, right)
        y = y - height
    end
    section("Appearance")
    row(header.eui(), tabs.eui())
    row(border.eui(), link("Open OneForAll"))
    section("OneForAll shortcuts")
    row(link("Armory", "armory"), link("Dungeons & Raids", "dungeons"))
    row(link("Professions", "professions"), link("Talent Trees", "talents"))
    row(link("Library Books", "books"), link("Hunter Pets", "pets"))
    row(link("Quality of Life", "qol"), link("Settings", "settings"))
    return math.abs(y)
end

EUI.RegisterPlugin(addon, {
    label="Interface Extensions",
    modules={{ key="Window", title="OneForAll", description=description, pages={"Integration"}, buildPage=buildPage }},
})

api.RegisterPanel({
    addon=addon, key=addon, label="EllesmereUI Companion", desc=description,
    icon="Interface\\AddOns\\" .. addon .. "\\Icon.tga",
    settings={
        { type="heading", text="Window appearance" },
        header.ofa, tabs.ofa, border.ofa,
        { type="button", label="EllesmereUI integration", text="Open EllesmereUI", onClick=openIntegration },
    },
})

SLASH_ONEFORALLEUI1 = "/euiofa"
SlashCmdList.ONEFORALLEUI = openIntegration
