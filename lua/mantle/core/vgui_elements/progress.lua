local PANEL = {}

local math_abs = math.abs
local math_max = math.max

local BAR_H = 8
local TEXT_Y = 10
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

    if self.text != '' then
        draw.SimpleText(self.text, self.font, 0, TEXT_Y, Mantle.color.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText(math.Round(self.shown * 100) .. '%', self.font, w, TEXT_Y, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

    RNDX.Rect(0, barY, w, BAR_H)
        :Rad(BAR_H * 0.5)
        :Color(Mantle.color.focus_panel)
    :Draw()

    if self.shown > 0 then
     
        RNDX.Rect(0, barY, math_max(BAR_H, w * self.shown), BAR_H)
            :Rad(BAR_H * 0.5)
            :Color(color)
        :Draw()
    end
end

vgui.Register('MantleProgress', PANEL, 'Panel')