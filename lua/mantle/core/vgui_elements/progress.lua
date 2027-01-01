local PANEL = {}

local math_abs = math.abs
local math_min = math.min

local BAR_H = 8
local TEXT_Y = 10
local TEXT_GAP = 8
local PROGRESS_SPEED = 10
local PROGRESS_SNAP = 0.001
local HIDDEN_TIME = 0.25

function PANEL:Init()
    self:DockMargin(8, 8, 8, 8)
    self:SetTall(36)

    self.progress = 0
    self.shown = 0
    self.font = 'Fated.16'
    self.text = ''
    self.color = nil
end

function PANEL:SetColor(color)
    self.color = color
end

function PANEL:SetProgress(frac)
    frac = tonumber(frac) or 0
    if frac != frac then frac = 0 end

    self.progress = math.Clamp(frac, 0, 1)
end

function PANEL:GetProgress()
    return self.progress
end

function PANEL:SetText(text)
    self.text = tostring(text or '')
end

function PANEL:GetText()
    return self.text
end

function PANEL:SetFont(font)
    self.font = font
end

function PANEL:Paint(w, h)
    local now = RealTime()

    if !self.lastPaint or now - self.lastPaint > HIDDEN_TIME then
        self.shown = self.progress
    elseif self.shown != self.progress then
        self.shown = Mantle.func.approachExp(self.shown, self.progress, PROGRESS_SPEED, FrameTime())
        if math_abs(self.shown - self.progress) < PROGRESS_SNAP then
            self.shown = self.progress
        end
    end

    self.lastPaint = now

    local color = self.color or Mantle.color.theme
    local barY = h - BAR_H

    local percent = math.Round(self.shown * 100) .. '%'
    if self.text != '' then
        if self._percent != percent or self._percentFont != self.font then
            surface.SetFont(self.font)
            self._percentWidth = surface.GetTextSize(percent)
            self._percent = percent
            self._percentFont = self.font
        end

        local available = w - self._percentWidth - TEXT_GAP
        if self._labelWidth != available or self._labelFont != self.font or self._labelText != self.text then
            self._label = Mantle.func._fitText(self.text, self.font, available)
            self._labelWidth = available
            self._labelFont = self.font
            self._labelText = self.text
        end

        if self._label != '' then
            draw.SimpleText(self._label, self.font, 0, TEXT_Y, Mantle.color.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    draw.SimpleText(percent, self.font, w, TEXT_Y, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    RNDX.Rect(0, barY, w, BAR_H)
        :Rad(BAR_H * 0.5)
        :Color(Mantle.color.focus_panel)
    :Draw()

    local fillWidth = w * self.shown
    if fillWidth > 0 then
        RNDX.Rect(0, barY, fillWidth, BAR_H)
            :Rad(math_min(BAR_H, fillWidth) * 0.5)
            :Color(color)
        :Draw()
    end
end

vgui.Register('MantleProgress', PANEL, 'Panel')
