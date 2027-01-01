local PANEL = {}

local mat_close = Material('mantle/close_btn_new.png')

local HEADER_TALL = 24
local RAD = 6
local ACRYLIC_TTL = 0.25
local NOTIFY_FONT = 'Fated.20'
local NOTIFY_MARGIN = 16

local function buildAcrylic(alphaBg)
    return {
        blur = { enabled = alphaBg, iterations = 4, radius = 4 },
        burn = { enabled = true, color = Mantle.color.theme, amount = 0.3 },
        tint = { enabled = true, color = Mantle.color.background_alpha, amount = 0.85 },
        noise = { enabled = true, intensity = 0.015, scale = 8 },
        fresnel = { enabled = true, color = Mantle.color.button, amount = 0.3, width = 1.4 }
    }
end

function PANEL:Init()
    self.alpha = true
    self.lite = false
    self.draggable = true
    self.title = Mantle.lang.get('mantle', 'frame_title')
    self.centerTitle = ''

    self._drag = nil
    self._acrylic = nil
    self._acrylicBlur = nil
    self._acrylicTime = 0

    self:DockPadding(8, HEADER_TALL + 8, 8, 8)

    self.header = vgui.Create('Panel', self)
    self.header:SetCursor('sizeall')
    self.header.Paint = nil
    self.header.frame = self

    function self.header:OnMousePressed(key)
        local frame = self.frame
        if key != MOUSE_LEFT or !frame.draggable then return end

        frame._drag = {
            x = gui.MouseX() - frame.x,
            y = gui.MouseY() - frame.y
        }
        self:MouseCapture(true)
        frame:SetAlpha(200)
    end

    function self.header:OnMouseReleased(key)
        if key != MOUSE_LEFT then return end

        local frame = self.frame
        frame._drag = nil
        self:MouseCapture(false)
        frame:SetAlpha(255)
    end

    function self.header:Think()
        local frame = self.frame
        if !frame._drag then return end

        frame:SetPos(gui.MouseX() - frame._drag.x, gui.MouseY() - frame._drag.y)
    end

    self.cls = vgui.Create('MantleBtn', self)
    self.cls:SetRadius(6)
    self.cls.Paint = function(btn, w, h)
        if btn:IsHovered() then
            RNDX.Rect(2, 2, w - 4, h - 4)
                :Rad(6)
                :Color(Mantle.color.hover_overlay)
            :Draw()
        end

        RNDX.Rect(4, 4, w - 8, h - 8)
            :Color(Mantle.color.header_text)
            :Material(mat_close)
        :Draw()
    end
    self.cls.DoClick = function()
        self:Close()
        Mantle.func.sound()
    end
    self.cls.DoRightClick = function()
        local DM = Mantle.ui.derma_menu()

        DM:AddOption(Mantle.lang.get('mantle', 'frame_alpha'), function()
            self.alpha = !self.alpha
        end, self.alpha and 'icon16/bullet_green.png' or 'icon16/bullet_red.png')

        local boolInput = self:IsKeyboardInputEnabled()
        DM:AddOption(Mantle.lang.get('mantle', 'frame_move_from_menu'), function()
            self:SetKeyboardInputEnabled(!boolInput)
        end, !boolInput and 'icon16/bullet_green.png' or 'icon16/bullet_red.png')

        DM:AddOption(Mantle.lang.get('mantle', 'frame_close_window'), function()
            self:Remove()
        end, 'icon16/cross.png')
    end
end

function PANEL:SetAlphaBackground(isAlpha)
    self.alpha = isAlpha
end

function PANEL:SetTitle(title)
    self.title = title
end

function PANEL:SetCenterTitle(centerTitle)
    self.centerTitle = centerTitle
end

function PANEL:ShowAnimation()
    Mantle.func.animate_appearance(self, self:GetWide(), self:GetTall(), 0.3, 0.2)
end

function PANEL:Close()
    if self._closing then return end
    self._closing = true

    self:AlphaTo(0, 0.1, 0, function()
        self:Remove()
    end)
end

function PANEL:DisableCloseBtn()
    self.cls:SetVisible(false)
end

function PANEL:SetDraggable(isDraggable)
    self.draggable = isDraggable
end

function PANEL:SetPopupPad(pad)
    self:DockPadding(pad, HEADER_TALL + pad, pad, pad)
end

function PANEL:LiteMode()
    if self.lite then return end

    self.lite = true
    self:DockPadding(24, 24, 24, 24)
    self.cls:SetZPos(2)
end

function PANEL:Notify(text, duration, col)
    if IsValid(self.messagePanel) then self.messagePanel:Remove() end
    duration = duration or 2

    text = tostring(text or '')

    local mp = vgui.Create('Panel', self)
    mp:SetMouseInputEnabled(false)
    mp:SetAlpha(0)

    local lines, lineH, frameW, frameH
    local progress = 0

    local function position()
        local height = mp:GetTall()
        local endY = math.max(0, frameH - height - NOTIFY_MARGIN)
        mp:SetPos((frameW - mp:GetWide()) * 0.5, Lerp(progress, frameH + height, endY))
    end

    mp.Think = function()
        local w, h = self:GetSize()
        if w == frameW and h == frameH then return end
        frameW, frameH = w, h

        surface.SetFont(NOTIFY_FONT)
        local _, fontH = surface.GetTextSize('Ay')
        lineH = math.max(1, fontH)
        local margin = math.min(NOTIFY_MARGIN, math.floor(w * 0.1))
        local maxWidth = math.max(0, w - margin * 2 - 16)
        local header = self.lite and 0 or HEADER_TALL
        local maxLines = math.max(1, math.floor((h - header - NOTIFY_MARGIN * 2 - 8) / lineH))
        local width = surface.GetTextSize(text)
        if width <= maxWidth and !text:find('[\r\n]') then
            lines = {text}
        else
            lines = Mantle.func._wrapText(text, maxWidth, maxLines, surface.GetTextSize)
            width = 0
            for _, line in ipairs(lines) do
                local lineW = surface.GetTextSize(line)
                width = math.max(width, lineW)
            end
        end

        mp:SetSize(math.min(w, width + 16), math.min(h, #lines * lineH + 8))
        position()
    end
    mp:Think()

    mp.Paint = function(_, w, h)
        RNDX.Rect(0, 0, w, h)
            :Rad(14)
            :Blur(2)
        :Draw()
        RNDX.Rect(0, 0, w, h)
            :Rad(14)
            :Color(Mantle.color.background_panelpopup)
        :Draw()
        RNDX.Rect(0, 0, w, h)
            :Rad(14)
            :Color(Mantle.color.notify_outline)
            :Outline(1)
        :Draw()
        local y = (h - (#lines - 1) * lineH) * 0.5 - 1
        for _, line in ipairs(lines) do
            draw.SimpleText(line, NOTIFY_FONT, w * 0.5, y, Mantle.color.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            y = y + lineH
        end
    end

    local move = mp:NewAnimation(0.3, 0, 0.7)
    move.Think = function(_, _, fraction)
        progress = fraction
        position()
    end
    mp:AlphaTo(255, 0.3, 0, function()
        timer.Simple(duration, function()
            if !IsValid(mp) then return end

            mp:AlphaTo(0, 0.25, 0, function()
                if IsValid(mp) then
                    mp:Remove()
                end
            end)
        end)
    end)

    self.messagePanel = mp
end

function PANEL:Paint(w, h)
    local shadow = Mantle.color.window_shadow
    local headerColor = Mantle.color.header
    local headerText = Mantle.color.header_text

    RNDX.Rect(0, 0, w, h)
        :Rad(RAD)
        :Color(shadow)
        :Shadow(20, 12)
    :Draw()
    RNDX.Rect(0, 0, w, h)
        :Rad(RAD)
        :Color(shadow)
        :Shadow(6, 3)
    :Draw()

    local lite = self.lite
    local alphaBg = self.alpha and Mantle.ui.convar.blur

    local now = RealTime()
    if !self._acrylic
        or self._acrylicBlur != alphaBg
        or (now - self._acrylicTime) > ACRYLIC_TTL
    then
        self._acrylic = buildAcrylic(alphaBg)
        self._acrylicBlur = alphaBg
        self._acrylicTime = now
    end

    RNDX.Rect(0, 0, w, h)
        :Rad(RAD)
        :Acrylic(self._acrylic)
    :Draw()

    if lite then return end

    RNDX.Rect(0, 0, w, HEADER_TALL)
        :Radii(RAD, RAD, 0, 0)
        :Color(headerColor)
    :Draw()

    Mantle.func.gradient(0, HEADER_TALL, w, 6, 2, shadow)

    if self.centerTitle != '' then
        draw.SimpleText(self.centerTitle, 'Fated.20b', w * 0.5, 12, headerText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if self.title != '' then
        draw.SimpleText(self.title, 'Fated.16', 6, 4, headerText)
    end
end

function PANEL:PerformLayout(w, h)
    self.header:SetSize(w - 24, HEADER_TALL)

    self.cls:SetSize(24, 24)
    self.cls:SetPos(w - 24, 0)
end

vgui.Register('MantleFrame', PANEL, 'EditablePanel')
