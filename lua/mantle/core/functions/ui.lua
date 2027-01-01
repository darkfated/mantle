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
