local PANEL = {}

local math_clamp = math.Clamp
local math_max = math.max
local math_min = math.min
local math_floor = math.floor

local ICON_GAP = 6
local TEXT_PADDING = 6
local HOVER_SNAP = 0.005
local RIPPLE_SNAP = 0.01

function PANEL:Init()
    self:DockMargin(8, 8, 8, 8)
    self:SetTall(36)

    self.hoverAmount = 0
    self.hoverEnabled = true
    self.font = 'Fated.18'
    self.radius = 12
    self.icon = ''
    self.iconSize = 16
    self.text = Mantle.lang.get('mantle', 'btn_default')
    self.gradientEnabled = true
    self.rippleEnabled = false
    self.rippleAlpha = 0
    self.rippleX = 0
    self.rippleY = 0
    self.rippleSpeed = 4

    self._iconValid = false

    self:SetText('')
end

function PANEL:SetHover(isHover)
    self.hoverEnabled = isHover
end

function PANEL:SetFont(font)
    if self.font == font then return end
    self.font = font
end

function PANEL:SetRadius(rad)
    self.radius = rad
end

function PANEL:SetIcon(icon, size)
    self.icon = type(icon) == 'IMaterial' and icon or Material(icon)
    self.iconSize = size or self.iconSize
    self._iconValid = self.icon != nil and self.icon != ''
end

function PANEL:SetTxt(text)
    if self.text == text then return end
    self.text = text
end

function PANEL:SetColor(color)
    self.color = color
end

function PANEL:SetColorHover(color)
    self.colorHover = color
end

function PANEL:SetGradient(enabled)
    self.gradientEnabled = enabled
end

function PANEL:SetRipple(enabled)
    self.rippleEnabled = enabled
end

function PANEL:OnMousePressed(mousecode)
    self.BaseClass.OnMousePressed(self, mousecode)

    if self.rippleEnabled and mousecode == MOUSE_LEFT then
        self.rippleAlpha = 1
        self.rippleX, self.rippleY = self:CursorPos()
    end
end

function PANEL:_getLabel(available)
    if self._labelText != self.text or self._labelFont != self.font or self._labelSpace != available then
        local label = tostring(self.text or ''):gsub('[\r\n\t]+', ' ')
        surface.SetFont(self.font)
        local width = surface.GetTextSize(label)

        if width > available then
            local limit = available - TEXT_PADDING * 2
            if limit < surface.GetTextSize('...') then limit = available end
            label = Mantle.func.fitText(label, self.font, limit)
            width = label != '' and surface.GetTextSize(label) or 0
        end

        self._labelText = self.text
        self._labelFont = self.font
        self._labelSpace = available
        self._label = label
        self._labelWidth = width
    end

    return self._label, self._labelWidth
end

function PANEL:_drawContent(w, h)
    if w <= 0 or h <= 0 then return end

    local iconSize = self._iconValid and math_clamp(self.iconSize, 0, math_min(w, h)) or 0
    local hasIcon = iconSize > 0
    local gap = hasIcon and ICON_GAP or 0
    local label, width = '', 0

    if self.text != '' then
        label, width = self:_getLabel(w - iconSize - gap)
    end

    local cy = h * 0.5
    local textX = w * 0.5
    if hasIcon then
        local contentWidth = iconSize + (label != '' and gap + width or 0)
        local iconX = (w - contentWidth) * 0.5
        RNDX.Rect(iconX, cy - iconSize * 0.5, iconSize, iconSize)
            :Material(self.icon)
            :Color(Mantle.color.icon)
        :Draw()
        textX = iconX + iconSize + gap + width * 0.5
    end

    if label != '' then
        draw.SimpleText(label, self.font, textX, cy, Mantle.color.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function PANEL:Paint(w, h)
    local hovered = self.hoverEnabled and self:IsHovered()
    local hoverTarget = hovered and 1 or 0

    if self.hoverAmount != hoverTarget then
        self.hoverAmount = Mantle.func.approachExp(self.hoverAmount, hoverTarget, 14, FrameTime(), HOVER_SNAP)
    end

    RNDX.Rect(0, 0, w, h)
        :Rad(self.radius)
        :Color(self.color or Mantle.color.button)
    :Draw()

    if self.gradientEnabled then
        Mantle.func.gradient(0, 0, w, h, 1, Mantle.color.button_shadow, self.radius)
    end

    if self.hoverAmount > 0.01 then
        local hoverColor = self.colorHover or Mantle.color.button_hovered
        RNDX.Rect(0, 0, w, h)
            :Rad(self.radius)
            :Color(hoverColor.r, hoverColor.g, hoverColor.b, math_floor(hoverColor.a * self.hoverAmount))
        :Draw()
    end

    local rippleAlpha = self.rippleAlpha
    if self.rippleEnabled and rippleAlpha > RIPPLE_SNAP then
        rippleAlpha = math_clamp(rippleAlpha - FrameTime() * self.rippleSpeed, 0, 1)
        self.rippleAlpha = rippleAlpha

        local rippleColor = self.rippleColor or Mantle.color.ripple
        local size = (1 - rippleAlpha) * math_max(w, h) * 2
        RNDX.Rect(self.rippleX - size * 0.5, self.rippleY - size * 0.5, size, size)
            :Rad(100)
            :Color(rippleColor.r, rippleColor.g, rippleColor.b, math_floor(rippleColor.a * rippleAlpha))
        :Draw()
    end

    self:_drawContent(w, h)
end

function PANEL:DoClick()
    Mantle.func.sound()
end

vgui.Register('MantleBtn', PANEL, 'Button')
