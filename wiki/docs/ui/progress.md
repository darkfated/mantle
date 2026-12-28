---
title: Progress bar
description: Animated progress indicator
sidebar_position: 15
---

# MantleProgress

Shows the progress of an action. Changes are animated smoothly.

## Example

```js
local frame = vgui.Create('MantleFrame')
frame:SetSize(400, 200)
frame:Center()
frame:MakePopup()

local progress = vgui.Create('MantleProgress', frame)
progress:Dock(TOP)
progress:SetText('Loading')
progress:SetProgress(0.6)
```

## Methods

| Method                      | Description                               |
| --------------------------- | ----------------------------------------- |
| `:SetProgress(number frac)` | Set the progress from 0 to 1              |
| `:GetProgress()`            | Get the target progress                   |
| `:SetText(string text)`     | Set the label on the left                 |
| `:GetText()`                | Get the label                             |
| `:SetFont(string font)`     | Set the font                              |
| `:SetColor(Color color)`    | Set the fill color (theme by default)     |
