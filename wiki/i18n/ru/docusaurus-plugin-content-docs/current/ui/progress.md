---
title: Полоса прогресса
description: Анимированный индикатор прогресса
sidebar_position: 15
---

# MantleProgress

Показывает прогресс выполнения действия. Изменения плавно анимируются.

## Пример

```js
local frame = vgui.Create('MantleFrame')
frame:SetSize(400, 200)
frame:Center()
frame:MakePopup()

local progress = vgui.Create('MantleProgress', frame)
progress:Dock(TOP)
progress:SetText('Загрузка')
progress:SetProgress(0.6)
```

## Методы

| Метод                       | Описание                                         |
| --------------------------- | ------------------------------------------------ |
| `:SetProgress(number frac)` | Установить прогресс от 0 до 1                    |
| `:GetProgress()`            | Получить целевой прогресс                        |
| `:SetText(string text)`     | Установить подпись слева                         |
| `:GetText()`                | Получить подпись                                 |
| `:SetFont(string font)`     | Установить шрифт                                 |
| `:SetColor(Color color)`    | Установить цвет заполнения (по умолчанию — тема) |
