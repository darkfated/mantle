--[[
    * Mantle *
    GitHub: https://github.com/darkfated/mantle
    Author's telegram: @darkfated
]]--

local function runScripts()
    Mantle.run_sh('config/theme.lua')

    Mantle.run_cl('core/functions/init.lua')
    Mantle.run_cl('core/functions/screen.lua')
    Mantle.run_cl('core/functions/fonts.lua')
    Mantle.run_cl('core/functions/anim.lua')
    Mantle.run_cl('core/functions/draw.lua')
    Mantle.run_cl('core/functions/ui.lua')
    Mantle.run_sh('core/lang.lua')
    Mantle.run_cl('core/utils.lua')
    Mantle.run_cl('core/vgui.lua')
    Mantle.run_cl('config/colors.lua')
    Mantle.run_cl('core/legacy_vgui.lua')

    Mantle.run_cl('core/vgui_elements/panel.lua')
    Mantle.run_cl('core/vgui_elements/button.lua')
    Mantle.run_cl('core/vgui_elements/checkbox.lua')
    Mantle.run_cl('core/vgui_elements/color_picker.lua')
    Mantle.run_cl('core/vgui_elements/derma_menu.lua')
    Mantle.run_cl('core/vgui_elements/entry.lua')
    Mantle.run_cl('core/vgui_elements/frame.lua')
    Mantle.run_cl('core/vgui_elements/player_selector.lua')
    Mantle.run_cl('core/vgui_elements/model_selector.lua')
    Mantle.run_cl('core/vgui_elements/radialpanel.lua')
    Mantle.run_cl('core/vgui_elements/scroll.lua')
    Mantle.run_cl('core/vgui_elements/scrollpanel.lua')
    Mantle.run_cl('core/vgui_elements/slidebox.lua')
    Mantle.run_cl('core/vgui_elements/tabs.lua')
    Mantle.run_cl('core/vgui_elements/textbox.lua')
    Mantle.run_cl('core/vgui_elements/category.lua')
    Mantle.run_cl('core/vgui_elements/combobox.lua')
    Mantle.run_cl('core/vgui_elements/table.lua')
    Mantle.run_cl('core/vgui_elements/text.lua')
    Mantle.run_cl('core/vgui_elements/hscroll.lua')
    Mantle.run_cl('core/vgui_elements/progress.lua')

    Mantle.run_cl('modules/shadows.lua')
    Mantle.run_cl('modules/material_url.lua')
    Mantle.run_sh('modules/notify.lua')
    Mantle.run_sh('modules/utf8.lua')
end

local function loadLangs()
    local _, addonNames = file.Find('mantle_addons/*', 'LUA')

    for _, addon in ipairs(addonNames) do
        if file.Exists('mantle_addons/' .. addon .. '/lang.lua', 'LUA') then
            Mantle.lang.list[addon] = Mantle.run_sh('mantle_addons/' .. addon .. '/lang.lua')
        end
    end
end

local function runAddons()
    local _, addonNames = file.Find('mantle_addons/*', 'LUA')

    for _, addon in ipairs(addonNames) do
        if file.Exists('mantle_addons/' .. addon .. '/init.lua', 'LUA') then
            Mantle.run_sh('mantle_addons/' .. addon .. '/init.lua')
        end
    end
end

MsgC(color_white, '------------------\n')
MsgC(Color(0, 255, 0), '| Mantle LIBRARY |\n')
MsgC(color_white, '------------------\n')

Mantle = Mantle or {
    lang = { list = {}, default = 'en' },
    config = {},
    ui = {}
}

Mantle.run_cl = SERVER and AddCSLuaFile or include
Mantle.run_sv = SERVER and include or function() end
Mantle.run_sh = function(filePath)
    local clientResult = Mantle.run_cl(filePath)
    local serverResult = Mantle.run_sv(filePath)
    return SERVER and serverResult or clientResult
end

loadLangs()
runScripts()
runAddons()
