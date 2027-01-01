local PANEL = {}

local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local math_abs = math.abs
local math_curtime = CurTime

local PADDING = 6
local HEIGHT = 32
local RADIUS = 12
local TITLE_H = 18
local TITLE_GAP = 6
local LERP_SNAP = 0.005
local OFFSET_SNAP = 0.5
local CARET_ALPHA_SNAP = 2

local function prefixWidth(self, pos)
    if pos <= 0 then return 0 end
    if pos >= self._textLength then return self._lastTextW end

    local width = self._widths[pos]
    if !width then
        local nextByte = utf8.offset(self._lastValue, pos + 1)
        width = surface.GetTextSize(self._lastValue:sub(1, nextByte - 1))
        self._widths[pos] = width
    end
    return width
end

function PANEL:Init()
    self:DockMargin(8, 8, 8, 8)
    self.title = nil
    self.placeholder = Mantle.lang.get('mantle', 'entry_default_placeholder')
    self:SetTall(HEIGHT)
    self.action = function() end

    self.font = 'Fated.18'
    self._focusLerp = 0
    self._textOffset = 0
    self._caretSize = 2
    self._caretAlpha = 0
    self._caretColor = Mantle.color.gray:Copy()

    self._lastValue = nil
    self._lastTextW = nil
    self._lastFont = self.font

    self.textEntry = vgui.Create('DTextEntry', self)
    self.textEntry:Dock(FILL)
    surface.SetFont(self.font)
    self.textEntry:SetFont(self.font)
    self.textEntry:SetText('')
    self.textEntry.OnLoseFocus = function(s)
        self.action(s:GetValue())
    end
    self.textEntry.Paint = function(s, w, h)
        self:_paintEntry(s, w, h)
    end
end

function PANEL:_paintEntry(s, w, h)
    local ft = FrameTime()
    local editing = s:IsEditing()

    local focusTarget = editing and 1 or 0
    if self._focusLerp != focusTarget then
        self._focusLerp = Mantle.func.approachExp(self._focusLerp, focusTarget, 10, ft, LERP_SNAP)
    end

    RNDX.Rect(0, 0, w, h)
        :Rad(RADIUS)
        :Color(Mantle.color.focus_panel)
    :Draw()

    if self._focusLerp > 0.01 then
        local theme = Mantle.color.theme
        RNDX.Rect(0, 0, w, h)
            :Rad(RADIUS)
            :Color(theme.r, theme.g, theme.b, math_floor(160 * self._focusLerp))
            :Outline(1)
        :Draw()
    end

    local value = s:GetText()
    surface.SetFont(self.font)

    if self.font != self._lastFont then
        s:SetFont(self.font)
        s:SetFontInternal(self.font)
        self._lastFont = self.font
        self._lastValue = nil
    end

    if value != self._lastValue then
        self._lastValue = value
        self._textLength = utf8.len(value) or 0
        self._lastTextW = surface.GetTextSize(value)
        self._widths = {}
    end

    local availableW = math_max(0, w - PADDING * 2 - self._caretSize)
    local caretX = editing and prefixWidth(self, s:GetCaretPos()) or self._lastTextW
    local maxOffset = math_max(0, self._lastTextW - availableW)
    local desiredOffset = maxOffset

    if editing then
        local start = s:GetScrollStartIndexes()
        local minOffset = math_max(0, caretX - availableW)
        maxOffset = math_min(maxOffset, caretX)
        desiredOffset = math.Clamp(prefixWidth(self, start), minOffset, maxOffset)
        self._textOffset = math.Clamp(self._textOffset, minOffset, maxOffset)
    else
        self._textOffset = math_min(self._textOffset, maxOffset)
    end

    if self._textOffset != desiredOffset then
        self._textOffset = Mantle.func.approachExp(self._textOffset, desiredOffset, 24, ft, OFFSET_SNAP)
    end

    local drawX = PADDING - self._textOffset
    if editing then
        local first, last = s:GetSelectedTextRange()
        if first != last then
            local left = math_max(PADDING, drawX + prefixWidth(self, math_min(first, last)))
            local right = math_min(w - PADDING, drawX + prefixWidth(self, math_max(first, last)))
            if right > left then
                local theme = Mantle.color.theme
                RNDX.Rect(left, 5, right - left, h - 10)
                    :Rad(3)
                    :Color(theme.r, theme.g, theme.b, 100)
                :Draw()
            end
        end
    end

    local text = self.placeholder
    local col = Mantle.color.gray
    if value != '' then
        text = value
        col = Mantle.color.text
    end

    draw.SimpleText(text, self.font, drawX, h * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if editing then
        local blinkTarget = math_floor(math_curtime() * 1.5) % 2 == 0 and 255 or 0

        if math_abs(self._caretAlpha - blinkTarget) > CARET_ALPHA_SNAP then
            self._caretAlpha = Mantle.func.approachExp(self._caretAlpha, blinkTarget, 16, ft, CARET_ALPHA_SNAP)
        end

        local gray = Mantle.color.gray
        self._caretColor.r, self._caretColor.g, self._caretColor.b = gray.r, gray.g, gray.b
        self._caretColor.a = self._caretAlpha

        RNDX.Rect(drawX + caretX, 5, self._caretSize, h - 10)
            :Color(self._caretColor)
        :Draw()
    else
        if self._caretAlpha != 0 then
            self._caretAlpha = 0
        end
    end
end

function PANEL:SetTitle(title)
    self.title = title
    self:SetTall(HEIGHT + TITLE_H + TITLE_GAP)

    if IsValid(self.titlePanel) then
        self.titlePanel:Remove()
    end

    self.titlePanel = vgui.Create('Panel', self)
    self.titlePanel:Dock(TOP)
    self.titlePanel:DockMargin(0, 0, 0, TITLE_GAP)
    self.titlePanel:SetTall(TITLE_H)
    self.titlePanel.Paint = function(_, w, h)
        draw.SimpleText(self.title, 'Fated.16', 0, 0, Mantle.color.text)
    end
end

function PANEL:SetPlaceholder(placeholder)
    self.placeholder = placeholder
end

function PANEL:GetValue()
    return self.textEntry:GetText()
end

function PANEL:SetValue(value)
    self.textEntry:SetValue(value)
end

vgui.Register('MantleEntry', PANEL, 'EditablePanel')
