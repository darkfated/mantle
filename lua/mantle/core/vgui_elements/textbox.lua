function Mantle.ui.text_box(title, desc, callback)
    if IsValid(Mantle.ui.menu_text_box) then
        Mantle.ui.menu_text_box:Remove()
    end

    local window = vgui.Create('MantleFrame')
    Mantle.ui.menu_text_box = window
    window:SetSize(340, 164)
    window:Center()
    window:MakePopup()
    window:SetTitle(title)
    window:ShowAnimation()
    window:SetPopupPad(12)

    local entry = vgui.Create('MantleEntry', window)
    entry:Dock(TOP)
    entry:DockMargin(0, 0, 0, 8)
    entry:SetTitle(desc)

    local function canSubmit()
        return IsValid(window) and !window._closing and IsValid(entry) and Mantle.ui.menu_text_box == window
    end

    local function submit()
        if !canSubmit() then return false end

        local value = entry:GetValue()
        window:Close()
        callback(value)
        return true
    end

    entry.textEntry.OnEnter = function()
        submit()
    end

    timer.Simple(0.1, function()
        if canSubmit() and IsValid(entry.textEntry) then
            entry.textEntry:RequestFocus()
        end
    end)

    local btnAccept = vgui.Create('MantleBtn', window)
    btnAccept:Dock(BOTTOM)
    btnAccept:SetTall(32)
    btnAccept:SetTxt(Mantle.lang.get('mantle', 'apply'))
    btnAccept.DoClick = function()
        if submit() then Mantle.func.sound() end
    end
end
