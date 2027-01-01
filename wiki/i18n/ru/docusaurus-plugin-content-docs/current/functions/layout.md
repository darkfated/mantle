---
title: Вёрстка и анимация
description: Работа с вёрсткой и создание анимаций
sidebar_position: 3
---

# Вёрстка и анимация

## Адаптивные размеры

Размеры задаются относительно 1920x1080 и подгоняются под монитор.

```js
local width = Mantle.func.w(400)
local height = Mantle.func.h(300)
```

## Анимация появления панели

![](/img/docs/functions/layout-4.webp)

```js
local frame = vgui.Create('DFrame')
frame:SetTitle('Анимация')
frame:SetPos(200, 100)

Mantle.func.animate_appearance(frame, 400, 300, 5, 6, function()
    print('Анимация завершена')
end, 0.8)
```

| Аргумент               | Тип      | Описание                                                 |
| ---------------------- | -------- | -------------------------------------------------------- |
| `panel`                | `object` | Панель                                                   |
| `target_w`, `target_h` | `int`    | Целевой размер панели                                    |
| `duration`             | `int`    | Длительность роста в секундах. Например `5`              |
| `alpha_dur`            | `int`    | Длительность проявления прозрачности. Например `6`       |
| `callback`             | `func`   | Вызывается после завершения анимации. Опционально        |
| `scale_factor`         | `int`    | Стартовый размер в долях от целевого. По умолчанию `0.8` |

## Плавный переход цвета

`LerpColor(speed, from, to, dt)` каждый кадр экспоненциально приближает цвет к целевому. `speed` - скорость приближения: чем больше значение, тем быстрее (например `8`). Скорость не зависит от FPS.

`dt` опционален: по умолчанию используется `FrameTime()`. Функция возвращает новый `Color`, поэтому результат нужно присваивать.

![](/img/docs/functions/layout-1.webp)

```js
local col = Mantle.color.theme

hook.Add('HUDPaint', 'Test', function()
    col = Mantle.func.LerpColor(0.1, col, Color(182, 65, 65))

    local w, h = 300, 120
    local x, y = (ScrW() - w) / 2, (ScrH() - h) / 2

    RNDX.Rect(x, y, w, h)
        :Rad(16)
        :Color(col)
    :Draw()
end)
```

## Экспоненциальное приближение

`Mantle.func.approachExp(current, target, speed, dt, snap)` плавно приближает значение к цели. В `dt` передайте время в секундах с предыдущего кадра.

Если после шага до цели осталось не больше `snap`, функция возвращает точное целевое значение. В примере квадрат останавливается в конечной точке, когда до неё остаётся полпикселя или меньше. Для непрерывного сглаживания опустите `snap`.

![](/img/docs/functions/layout-2.webp)

```js
local offset = 0
local target = 200

hook.Add('HUDPaint', 'Test', function()
    offset = Mantle.func.approachExp(offset, target, 10, FrameTime(), 0.5)

    local w, h = 300, 120
    local x, y = (ScrW() - w) / 2, (ScrH() - h) / 2

    RNDX.Rect(x, y + offset, w, h)
        :Rad(16)
        :Color(Mantle.color.theme)
    :Draw()
end)
```

## Easing-функции

`t` это прогресс от 0 до 1. Квадрат ездит по экрану с ускорением/замедлением.

![](/img/docs/functions/layout-3.webp)

```js
local duration = 2

hook.Add('HUDPaint', 'Test', function()
    local elapsed = (CurTime() % duration) / duration

    -- Быстрый старт, плавное окончание
    local t = Mantle.func.easeOutCubic(elapsed)

    -- Плавные старт, быстрое окончание
    -- local t = Mantle.func.easeInOutCubic(elapsed)

    local size = 50
    local x = ScrW() * 0.1 + t * (ScrW() * 0.8 - size)

    RNDX.Rect(x, ScrH() * 0.5, size, size)
        :Color(Mantle.color.theme)
    :Draw()
end)
```

Доступны две функции: `easeOutCubic` (быстрый старт, плавное окончание) и `easeInOutCubic` (плавные старт и окончание). Раскомментируйте нужную строку.

## Ограничение позиции экраном

Оставляет не менее 5 пикселей до каждого края экрана, если хватает места. Если сама панель помещается, а отступы нет, функция центрирует её по соответствующей оси. Слишком широкую панель функция выравнивает по левому краю экрана, слишком высокую — по верхнему. Размер панели сохраняется.

```js
local menu = vgui.Create('DPanel')
menu:SetSize(200, 100)
menu:SetPos(ScrW() - 50, ScrH() - 50)

Mantle.func.ClampMenuPosition(menu)
```
