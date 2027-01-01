function Mantle.func.sound(path)
    surface.PlaySound(path or 'mantle/btn_click.ogg')
end

local MENU_MARGIN = 5

local function clampAxis(pos, space)
    if space <= 0 then return 0 end
    if space < MENU_MARGIN * 2 then return math.floor(space * 0.5) end
    return math.Clamp(pos, MENU_MARGIN, space - MENU_MARGIN)
end

function Mantle.func.ClampMenuPosition(panel)
    if not IsValid(panel) then return end

    local x, y = panel:GetPos()
    local w, h = panel:GetSize()
    local sw, sh = Mantle.func.sw, Mantle.func.sh

    panel:SetPos(clampAxis(x, sw - w), clampAxis(y, sh - h))
end

local SYNC_ID = 'Mantle.ConVarSync'
local bindings = {}

local function unbind(name, panel)
    local group = bindings[name]
    if !group then return end

    group.panels[panel] = nil
    if next(group.panels) then return end

    bindings[name] = nil
    cvars.RemoveChangeCallback(name, SYNC_ID)
    if !next(bindings) then timer.Remove(SYNC_ID) end
end

local function syncGroup(name, group)
    local cvar = GetConVar(name)
    for panel in pairs(group.panels) do
        if !IsValid(panel) then
            unbind(name, panel)
        elseif cvar then
            panel:_syncConVar(cvar)
        end
    end
end

local function syncAll()
    for name, group in pairs(bindings) do
        syncGroup(name, group)
    end
end

function Mantle.func._bindConVar(panel, name)
    unbind(panel.convar, panel)
    panel.convar = name
    if !name or name == '' then return end

    local group = bindings[name]
    if !group then
        if !next(bindings) then timer.Create(SYNC_ID, 1, 0, syncAll) end

        group = {panels = {}}
        bindings[name] = group
        cvars.AddChangeCallback(name, function()
            if group.pending then return end
            group.pending = true

            timer.Simple(0, function()
                group.pending = false
                if bindings[name] == group then syncGroup(name, group) end
            end)
        end, SYNC_ID)
    end

    group.panels[panel] = true
    local cvar = GetConVar(name)
    if cvar then panel:_syncConVar(cvar, true) end
end
