--[[
    ====================================================================
    g00dkidd v2.1 — Современный сине-чёрный интерфейс для Roblox
    ====================================================================
    КАК УСТАНОВИТЬ (для новичка):
    1. Открой Roblox Studio и панель Explorer (вкладка View -> Explorer).
    2. Найди папку: StarterPlayer -> StarterPlayerScripts.
    3. Нажми "+" рядом со StarterPlayerScripts и выбери LocalScript.
    4. Удали стандартный текст print("Hello world!") и вставь весь этот код.
    5. Нажми Play (клавиша F5) — меню появится автоматически!

    Управление и HotKey:
    - Клавиша RightShift открывает и скрывает окно.
    - У каждой функции справа есть кнопка [Key] — нажми на неё и задай
      свою горячую клавишу! (Backspace или Esc — очистить клавишу).
    ====================================================================
]]

-- =====================================================================
-- 1. ПОДКЛЮЧАЕМ СЕРВИСЫ ROBLOX
-- =====================================================================
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService") -- Плавные анимации
local UserInputService = game:GetService("UserInputService") -- Клавиатура и мышь
local Lighting = game:GetService("Lighting") -- Освещение и туман
local RunService = game:GetService("RunService") -- Покадровые циклы
local StarterGui = game:GetService("StarterGui") -- Скрытие чата и списка игроков

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local OLD_GUI = PlayerGui:FindFirstChild("BlueVoidUniversalUI")
if OLD_GUI then
    OLD_GUI:Destroy()
end

local Connections = {}
local function Track(connection)
    table.insert(Connections, connection)
    return connection
end

-- =====================================================================
-- 2. НАСТРОЙКИ ЦВЕТОВ И ПАРАМЕТРОВ
-- =====================================================================
local CONFIG = {
    Title = "g00dkidd v2.1",
    Subtitle = "let's play a hell. You Satana!",
    ToggleKey = Enum.KeyCode.RightShift,
    InitialTransparency = 0.10, -- Прозрачность окна 10% изначально
    Draggable = true,
    ShowCornerButton = true,

    Colors = {
        Background      = Color3.fromRGB(10, 14, 24),
        Card            = Color3.fromRGB(17, 24, 40),
        CardHover       = Color3.fromRGB(24, 35, 58),
        Border          = Color3.fromRGB(38, 54, 88),
        Accent          = Color3.fromRGB(29, 78, 216),
        AccentBright    = Color3.fromRGB(59, 130, 246),
        TextPrimary     = Color3.fromRGB(241, 245, 249),
        TextSecondary   = Color3.fromRGB(148, 163, 184),
        ToggleOff       = Color3.fromRGB(36, 46, 70),
        KeyChip         = Color3.fromRGB(12, 18, 32),
        Danger          = Color3.fromRGB(220, 38, 38),
    },
}

-- =====================================================================
-- 3. ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ДЛЯ АНИМАЦИЙ И ДИЗАЙНА
-- =====================================================================
local function PlayTween(instance, duration, properties, style, direction)
    if not instance or not instance.Parent then return nil end
    local tweenInfo = TweenInfo.new(
        duration or 0.22,
        style or Enum.EasingStyle.Exponential,
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(instance, tweenInfo, properties)
    tween:Play()
    return tween
end

local function AddCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 10)
    corner.Parent = parent
    return corner
end

local function AddStroke(parent, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or CONFIG.Colors.Border
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0.25
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = parent
    return stroke
end

-- Красивый короткий отклик масштаба при нажатии на кнопку
local function PulseScale(uiScale, peakScale)
    if not uiScale or not uiScale.Parent then return end
    PlayTween(uiScale, 0.08, { Scale = peakScale or 0.97 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.delay(0.08, function()
        if uiScale and uiScale.Parent then
            PlayTween(uiScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        end
    end)
end

-- =====================================================================
-- 4. СОЗДАЕМ ГЛАВНЫЙ SCREEN GUI И ОКНО ЧЕРЕЗ КОД
-- =====================================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BlueVoidUniversalUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

local currentWindowTransparency = CONFIG.InitialTransparency
local restPosition = UDim2.new(0.5, -310, 0.5, -210)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 620, 0, 420)
MainFrame.Position = UDim2.new(0.5, -310, 0.5, -190)
MainFrame.BackgroundColor3 = CONFIG.Colors.Background
MainFrame.BackgroundTransparency = currentWindowTransparency -- 10% прозрачности с самого старта
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
AddCorner(MainFrame, 14)
local MainStroke = AddStroke(MainFrame, CONFIG.Colors.Accent, 1.3, 0.3)

local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 185, 230)),
})
BgGradient.Rotation = 135
BgGradient.Parent = MainFrame

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.9
MainScale.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 56)
TopBar.BackgroundTransparency = 1
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopDivider = Instance.new("Frame")
TopDivider.Name = "TopDivider"
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 0, 56)
TopDivider.BackgroundColor3 = CONFIG.Colors.Border
TopDivider.BackgroundTransparency = 0.25
TopDivider.BorderSizePixel = 0
TopDivider.Parent = MainFrame

local BrandAccent = Instance.new("Frame")
BrandAccent.Size = UDim2.new(0, 4, 0, 28)
BrandAccent.Position = UDim2.new(0, 16, 0.5, -14)
BrandAccent.BackgroundColor3 = CONFIG.Colors.AccentBright
BrandAccent.BorderSizePixel = 0
BrandAccent.Parent = TopBar
AddCorner(BrandAccent, 2)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -90, 0, 20)
TitleLabel.Position = UDim2.new(0, 28, 0, 9)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = CONFIG.Title
TitleLabel.TextColor3 = CONFIG.Colors.TextPrimary
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
TitleLabel.Parent = TopBar

local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.Size = UDim2.new(1, -90, 0, 16)
SubtitleLabel.Position = UDim2.new(0, 28, 0, 30)
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.Font = Enum.Font.Gotham
SubtitleLabel.Text = CONFIG.Subtitle
SubtitleLabel.TextColor3 = CONFIG.Colors.AccentBright
SubtitleLabel.TextSize = 11
SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubtitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
SubtitleLabel.Parent = TopBar

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 32, 0, 32)
CloseButton.Position = UDim2.new(1, -46, 0.5, -16)
CloseButton.BackgroundColor3 = CONFIG.Colors.Card
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Text = "×"
CloseButton.TextColor3 = CONFIG.Colors.TextSecondary
CloseButton.TextSize = 18
CloseButton.AutoButtonColor = false
CloseButton.Parent = TopBar
AddCorner(CloseButton, 8)
local closeStroke = AddStroke(CloseButton, CONFIG.Colors.Border, 1, 0.35)
local closeScale = Instance.new("UIScale")
closeScale.Parent = CloseButton

CloseButton.MouseEnter:Connect(function()
    PlayTween(CloseButton, 0.16, { BackgroundColor3 = CONFIG.Colors.Danger, TextColor3 = Color3.new(1, 1, 1) })
    PlayTween(closeStroke, 0.16, { Color = CONFIG.Colors.Danger, Transparency = 0.1 })
    PlayTween(closeScale, 0.16, { Scale = 1.06 }, Enum.EasingStyle.Back)
end)
CloseButton.MouseLeave:Connect(function()
    PlayTween(CloseButton, 0.16, { BackgroundColor3 = CONFIG.Colors.Card, TextColor3 = CONFIG.Colors.TextSecondary })
    PlayTween(closeStroke, 0.16, { Color = CONFIG.Colors.Border, Transparency = 0.35 })
    PlayTween(closeScale, 0.16, { Scale = 1 })
end)

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 156, 1, -57)
Sidebar.Position = UDim2.new(0, 0, 0, 57)
Sidebar.BackgroundTransparency = 1
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = CONFIG.Colors.Accent
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Name = "SidebarDivider"
SidebarDivider.Size = UDim2.new(0, 1, 1, -57)
SidebarDivider.Position = UDim2.new(0, 156, 0, 57)
SidebarDivider.BackgroundColor3 = CONFIG.Colors.Border
SidebarDivider.BackgroundTransparency = 0.25
SidebarDivider.BorderSizePixel = 0
SidebarDivider.Parent = MainFrame

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 12)
SidebarPadding.PaddingBottom = UDim.new(0, 12)
SidebarPadding.PaddingLeft = UDim.new(0, 10)
SidebarPadding.PaddingRight = UDim.new(0, 10)
SidebarPadding.Parent = Sidebar

local ContentContainer = Instance.new("Frame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -157, 1, -57)
ContentContainer.Position = UDim2.new(0, 157, 0, 57)
ContentContainer.BackgroundTransparency = 1
ContentContainer.ClipsDescendants = true
ContentContainer.Parent = MainFrame

-- =====================================================================
-- 5. СИСТЕМА УВЕДОМЛЕНИЙ С ПЛАВНЫМ ВЫЕЗДОМ И ТАЙМЕРОМ
-- =====================================================================
local NotifyHolder = Instance.new("Frame")
NotifyHolder.Name = "NotifyHolder"
NotifyHolder.Size = UDim2.new(0, 295, 1, -24)
NotifyHolder.Position = UDim2.new(1, -311, 0, 12)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.Parent = ScreenGui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.Padding = UDim.new(0, 8)
NotifyLayout.Parent = NotifyHolder

local function Notify(title, message, duration)
    if not ScreenGui or not ScreenGui.Parent then return end
    local lifeTime = duration or 2.8

    local wrapper = Instance.new("Frame")
    wrapper.Size = UDim2.new(1, 0, 0, 62)
    wrapper.BackgroundTransparency = 1
    wrapper.ClipsDescendants = true
    wrapper.Parent = NotifyHolder

    local toast = Instance.new("Frame")
    toast.Size = UDim2.new(1, 0, 1, 0)
    toast.Position = UDim2.new(1, 20, 0, 0)
    toast.BackgroundColor3 = CONFIG.Colors.Background
    toast.BackgroundTransparency = 0.08
    toast.ClipsDescendants = true
    toast.Parent = wrapper
    AddCorner(toast, 10)
    local toastStroke = AddStroke(toast, CONFIG.Colors.Accent, 1, 0.25)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 1, -18)
    bar.Position = UDim2.new(0, 8, 0, 8)
    bar.BackgroundColor3 = CONFIG.Colors.AccentBright
    bar.BorderSizePixel = 0
    bar.Parent = toast
    AddCorner(bar, 4)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -28, 0, 18)
    titleLbl.Position = UDim2.new(0, 20, 0, 10)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = title
    titleLbl.TextColor3 = CONFIG.Colors.TextPrimary
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Parent = toast

    local msgLbl = Instance.new("TextLabel")
    msgLbl.Size = UDim2.new(1, -28, 0, 16)
    msgLbl.Position = UDim2.new(0, 20, 0, 29)
    msgLbl.BackgroundTransparency = 1
    msgLbl.Font = Enum.Font.Gotham
    msgLbl.Text = message
    msgLbl.TextColor3 = CONFIG.Colors.TextSecondary
    msgLbl.TextSize = 11
    msgLbl.TextXAlignment = Enum.TextXAlignment.Left
    msgLbl.TextTruncate = Enum.TextTruncate.AtEnd
    msgLbl.Parent = toast

    -- Полоска-таймер внизу уведомления
    local progressBg = Instance.new("Frame")
    progressBg.Size = UDim2.new(1, 0, 0, 2)
    progressBg.Position = UDim2.new(0, 0, 1, -2)
    progressBg.BackgroundColor3 = CONFIG.Colors.Accent
    progressBg.BorderSizePixel = 0
    progressBg.Parent = toast

    PlayTween(toast, 0.3, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    PlayTween(progressBg, lifeTime, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear, Enum.EasingDirection.In)

    task.delay(lifeTime, function()
        if toast and toast.Parent then
            PlayTween(toast, 0.24, { Position = UDim2.new(1, 24, 0, 0), BackgroundTransparency = 1 })
            PlayTween(toastStroke, 0.24, { Transparency = 1 })
            task.wait(0.25)
            if wrapper and wrapper.Parent then
                wrapper:Destroy()
            end
        end
    end)
end

-- =====================================================================
-- 6. СИСТЕМА ГОРЯЧИХ КЛАВИШ (HOTKEY) ДЛЯ КАЖДОЙ ФУНКЦИИ
-- =====================================================================
local BoundHotkeys = {} -- Список всех привязанных горячих клавиш
local waitingForHotkey = nil -- Какая кнопка сейчас ждёт нажатия клавиши

local function FormatKeyName(keyCode)
    if not keyCode then return "—" end
    local name = keyCode.Name
    local shortMap = {
        LeftShift = "LShift",
        RightShift = "RShift",
        LeftControl = "LCtrl",
        RightControl = "RCtrl",
        LeftAlt = "LAlt",
        RightAlt = "RAlt",
        BackSpace = "Back",
    }
    return shortMap[name] or name
end

-- =====================================================================
-- 7. ПЕРЕТАСКИВАНИЕ ОКНА И ПЛАВНЫЕ АНИМАЦИИ ОТКРЫТИЯ / ЗАКРЫТИЯ
-- =====================================================================
local isMenuOpen = true

local function SetMenuOpen(state)
    isMenuOpen = state
    if isMenuOpen then
        MainFrame.Visible = true
        MainFrame.Position = UDim2.new(restPosition.X.Scale, restPosition.X.Offset, restPosition.Y.Scale, restPosition.Y.Offset + 14)
        MainFrame.BackgroundTransparency = 1
        PlayTween(MainScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        PlayTween(MainFrame, 0.28, { Position = restPosition, BackgroundTransparency = currentWindowTransparency }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        PlayTween(MainStroke, 0.25, { Transparency = 0.3 })
    else
        restPosition = MainFrame.Position
        PlayTween(MainStroke, 0.18, { Transparency = 1 })
        PlayTween(MainFrame, 0.2, {
            Position = UDim2.new(restPosition.X.Scale, restPosition.X.Offset, restPosition.Y.Scale, restPosition.Y.Offset + 14),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)
        local tween = PlayTween(MainScale, 0.2, { Scale = 0.9 }, Enum.EasingStyle.Exponential, Enum.EasingDirection.In)
        if tween then
            tween.Completed:Once(function()
                if not isMenuOpen and MainFrame and MainFrame.Parent then
                    MainFrame.Visible = false
                end
            end)
        end
    end
end

CloseButton.MouseButton1Click:Connect(function()
    SetMenuOpen(false)
end)

-- Плавный выезд и раскрытие окна при первом запуске
PlayTween(MainScale, 0.36, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
PlayTween(MainFrame, 0.32, { Position = restPosition }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

-- Единый обработчик клавиатуры: открытие меню + назначение и запуск HotKey
Track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Enum.KeyCode.Unknown then return end

    -- Если пользователь нажал на кнопку [Key] и выбирает новую клавишу:
    if waitingForHotkey then
        local resolver = waitingForHotkey
        waitingForHotkey = nil
        resolver(input.KeyCode)
        return
    end

    if gameProcessed then return end -- Не срабатываем, если игрок печатает в чат

    if input.KeyCode == CONFIG.ToggleKey then
        SetMenuOpen(not isMenuOpen)
        return
    end

    for _, binding in ipairs(BoundHotkeys) do
        if binding.Key and binding.Key == input.KeyCode then
            binding.Trigger()
        end
    end
end))

local ToggleChip = Instance.new("TextButton")
ToggleChip.Name = "CornerToggleButton"
ToggleChip.Size = UDim2.new(0, 128, 0, 34)
ToggleChip.Position = UDim2.new(0, 18, 1, -52)
ToggleChip.BackgroundColor3 = CONFIG.Colors.Background
ToggleChip.BackgroundTransparency = 0.1
ToggleChip.Font = Enum.Font.GothamSemibold
ToggleChip.Text = "Меню (" .. CONFIG.ToggleKey.Name .. ")"
ToggleChip.TextColor3 = CONFIG.Colors.TextPrimary
ToggleChip.TextSize = 12
ToggleChip.AutoButtonColor = false
ToggleChip.Parent = ScreenGui
AddCorner(ToggleChip, 10)
AddStroke(ToggleChip, CONFIG.Colors.Accent, 1, 0.3)
local chipScale = Instance.new("UIScale")
chipScale.Parent = ToggleChip

ToggleChip.MouseEnter:Connect(function()
    PlayTween(ToggleChip, 0.16, { BackgroundColor3 = CONFIG.Colors.Accent })
    PlayTween(chipScale, 0.16, { Scale = 1.04 }, Enum.EasingStyle.Back)
end)
ToggleChip.MouseLeave:Connect(function()
    PlayTween(ToggleChip, 0.16, { BackgroundColor3 = CONFIG.Colors.Background })
    PlayTween(chipScale, 0.16, { Scale = 1 })
end)
ToggleChip.MouseButton1Click:Connect(function()
    PulseScale(chipScale, 0.94)
    SetMenuOpen(not isMenuOpen)
end)

if CONFIG.Draggable then
    local dragging = false
    local dragStart = nil
    local startPos = nil

    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)

    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            local newPos = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
            MainFrame.Position = newPos
            restPosition = newPos
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- =====================================================================
-- 8. КОНСТРУКТОР ВКЛАДОК И ЭЛЕМЕНТОВ С HOTKEY И АНИМАЦИЯМИ
-- =====================================================================
local Tabs = {}

-- Создаёт компактную кнопку выбора клавиши [ — ] справа внутри карточки
local function AttachHotkeyButton(parentCard, rightOffset, title, triggerFn)
    local binding = { Key = nil, Trigger = triggerFn, Label = title }
    table.insert(BoundHotkeys, binding)

    local keyBtn = Instance.new("TextButton")
    keyBtn.Size = UDim2.new(0, 56, 0, 24)
    keyBtn.Position = UDim2.new(1, rightOffset, 0.5, -12)
    keyBtn.ZIndex = 4
    keyBtn.BackgroundColor3 = CONFIG.Colors.KeyChip
    keyBtn.Font = Enum.Font.GothamSemibold
    keyBtn.Text = "—"
    keyBtn.TextColor3 = CONFIG.Colors.TextSecondary
    keyBtn.TextSize = 11
    keyBtn.AutoButtonColor = false
    keyBtn.Parent = parentCard
    AddCorner(keyBtn, 6)
    local keyStroke = AddStroke(keyBtn, CONFIG.Colors.Border, 1, 0.3)

    binding.ResetUI = function()
        binding.Key = nil
        keyBtn.Text = "—"
        PlayTween(keyBtn, 0.15, { BackgroundColor3 = CONFIG.Colors.KeyChip, TextColor3 = CONFIG.Colors.TextSecondary })
        PlayTween(keyStroke, 0.15, { Color = CONFIG.Colors.Border })
    end

    keyBtn.MouseEnter:Connect(function()
        if not waitingForHotkey then
            PlayTween(keyStroke, 0.15, { Color = CONFIG.Colors.AccentBright })
        end
    end)
    keyBtn.MouseLeave:Connect(function()
        if not waitingForHotkey then
            PlayTween(keyStroke, 0.15, { Color = binding.Key and CONFIG.Colors.Accent or CONFIG.Colors.Border })
        end
    end)

    keyBtn.MouseButton1Click:Connect(function()
        -- Если уже ждали клавишу для другой кнопки — сбрасываем прежнее ожидание
        if waitingForHotkey then
            waitingForHotkey(nil)
        end
        keyBtn.Text = "..."
        PlayTween(keyBtn, 0.15, { BackgroundColor3 = CONFIG.Colors.Accent, TextColor3 = Color3.new(1, 1, 1) })
        PlayTween(keyStroke, 0.15, { Color = CONFIG.Colors.AccentBright })

        waitingForHotkey = function(chosenKey)
            if not chosenKey or chosenKey == Enum.KeyCode.Backspace or chosenKey == Enum.KeyCode.Delete or chosenKey == Enum.KeyCode.Escape then
                binding.ResetUI()
                if chosenKey then
                    Notify("HotKey очищен", title .. " больше не привязана к клавише", 2)
                end
                return
            end

            if chosenKey == CONFIG.ToggleKey then
                binding.ResetUI()
                Notify("Занято", "Клавиша " .. chosenKey.Name .. " уже открывает само меню", 2.4)
                return
            end

            binding.Key = chosenKey
            keyBtn.Text = FormatKeyName(chosenKey)
            PlayTween(keyBtn, 0.18, { BackgroundColor3 = CONFIG.Colors.KeyChip, TextColor3 = CONFIG.Colors.AccentBright })
            PlayTween(keyStroke, 0.18, { Color = CONFIG.Colors.Accent })
            Notify("HotKey назначен", title .. " → клавиша " .. FormatKeyName(chosenKey), 2.2)
        end
    end)

    return binding
end

local function CreateTab(name)
    local tabButton = Instance.new("TextButton")
    tabButton.Size = UDim2.new(1, 0, 0, 36)
    tabButton.BackgroundColor3 = CONFIG.Colors.Accent
    tabButton.BackgroundTransparency = 1
    tabButton.Font = Enum.Font.GothamSemibold
    tabButton.Text = name
    tabButton.TextColor3 = CONFIG.Colors.TextSecondary
    tabButton.TextSize = 13
    tabButton.TextXAlignment = Enum.TextXAlignment.Left
    tabButton.AutoButtonColor = false
    tabButton.Parent = Sidebar
    AddCorner(tabButton, 8)

    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingLeft = UDim.new(0, 10)
    tabPadding.Parent = tabButton

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.Position = UDim2.new(0, 16, 0, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = CONFIG.Colors.Accent
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = ContentContainer

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pageLayout.Parent = page

    local pagePadding = Instance.new("UIPadding")
    pagePadding.PaddingTop = UDim.new(0, 12)
    pagePadding.PaddingBottom = UDim.new(0, 14)
    pagePadding.PaddingLeft = UDim.new(0, 14)
    pagePadding.PaddingRight = UDim.new(0, 14)
    pagePadding.Parent = page

    local tabData = { Button = tabButton, Padding = tabPadding, Page = page }
    table.insert(Tabs, tabData)

    local function SelectTab()
        for _, item in ipairs(Tabs) do
            item.Page.Visible = false
            PlayTween(item.Button, 0.18, {
                BackgroundTransparency = 1,
                TextColor3 = CONFIG.Colors.TextSecondary,
            })
            PlayTween(item.Padding, 0.18, { PaddingLeft = UDim.new(0, 10) })
        end
        page.Position = UDim2.new(0, 16, 0, 0)
        page.Visible = true
        PlayTween(page, 0.24, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        PlayTween(tabButton, 0.2, {
            BackgroundTransparency = 0,
            BackgroundColor3 = CONFIG.Colors.Accent,
            TextColor3 = Color3.new(1, 1, 1),
        })
        PlayTween(tabPadding, 0.2, { PaddingLeft = UDim.new(0, 14) }, Enum.EasingStyle.Back)
    end

    tabButton.MouseButton1Click:Connect(SelectTab)

    if #Tabs == 1 then
        SelectTab()
    end

    return page
end

local function AddSection(page, text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 22)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = CONFIG.Colors.AccentBright
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = page
end

local function AddToggle(page, title, description, defaultState, callback)
    local state = defaultState or false

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 54)
    card.BackgroundColor3 = CONFIG.Colors.Card
    card.Parent = page
    AddCorner(card, 10)
    local cardStroke = AddStroke(card, CONFIG.Colors.Border, 1, 0.35)
    local cardScale = Instance.new("UIScale")
    cardScale.Parent = card

    -- Невидимая кнопка на всю карточку (ZIndex = 1), чтобы кнопка HotKey (ZIndex = 4) не мешала
    local clickZone = Instance.new("TextButton")
    clickZone.Size = UDim2.new(1, 0, 1, 0)
    clickZone.BackgroundTransparency = 1
    clickZone.Text = ""
    clickZone.ZIndex = 1
    clickZone.Parent = card

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -138, 0, 18)
    titleLbl.Position = UDim2.new(0, 14, 0, 9)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.Text = title
    titleLbl.TextColor3 = CONFIG.Colors.TextPrimary
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -138, 0, 16)
    descLbl.Position = UDim2.new(0, 14, 0, 28)
    descLbl.BackgroundTransparency = 1
    descLbl.Font = Enum.Font.Gotham
    descLbl.Text = description
    descLbl.TextColor3 = CONFIG.Colors.TextSecondary
    descLbl.TextSize = 11
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.TextTruncate = Enum.TextTruncate.AtEnd
    descLbl.Parent = card

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 42, 0, 22)
    track.Position = UDim2.new(1, -56, 0.5, -11)
    track.BackgroundColor3 = state and CONFIG.Colors.Accent or CONFIG.Colors.ToggleOff
    track.BorderSizePixel = 0
    track.Parent = card
    AddCorner(track, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    AddCorner(knob, 8)

    local function UpdateVisual()
        PlayTween(track, 0.22, {
            BackgroundColor3 = state and CONFIG.Colors.Accent or CONFIG.Colors.ToggleOff,
        })
        PlayTween(knob, 0.24, {
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        PlayTween(cardStroke, 0.2, {
            Color = state and CONFIG.Colors.Accent or CONFIG.Colors.Border,
            Transparency = state and 0.15 or 0.35,
        })
    end

    local function TriggerToggle()
        state = not state
        PulseScale(cardScale, 0.985)
        UpdateVisual()
        if callback then
            callback(state)
        end
    end

    -- Привязка HotKey прямо к этому переключателю
    AttachHotkeyButton(card, -120, title, TriggerToggle)

    clickZone.MouseEnter:Connect(function()
        PlayTween(card, 0.16, { BackgroundColor3 = CONFIG.Colors.CardHover })
        PlayTween(cardStroke, 0.16, { Color = CONFIG.Colors.AccentBright, Transparency = 0.2 })
    end)
    clickZone.MouseLeave:Connect(function()
        PlayTween(card, 0.16, { BackgroundColor3 = CONFIG.Colors.Card })
        PlayTween(cardStroke, 0.16, { Color = state and CONFIG.Colors.Accent or CONFIG.Colors.Border, Transparency = state and 0.15 or 0.35 })
    end)
    clickZone.MouseButton1Click:Connect(TriggerToggle)
end

local function AddSlider(page, title, minVal, maxVal, defaultVal, callback)
    local currentVal = math.clamp(defaultVal, minVal, maxVal)
    local ratio = (currentVal - minVal) / math.max(maxVal - minVal, 1)

    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 60)
    card.BackgroundColor3 = CONFIG.Colors.Card
    card.Parent = page
    AddCorner(card, 10)
    local cardStroke = AddStroke(card, CONFIG.Colors.Border, 1, 0.35)

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -76, 0, 18)
    titleLbl.Position = UDim2.new(0, 14, 0, 9)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.Text = title
    titleLbl.TextColor3 = CONFIG.Colors.TextPrimary
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 56, 0, 18)
    valLbl.Position = UDim2.new(1, -70, 0, 9)
    valLbl.BackgroundTransparency = 1
    valLbl.Font = Enum.Font.GothamBold
    valLbl.Text = tostring(currentVal)
    valLbl.TextColor3 = CONFIG.Colors.AccentBright
    valLbl.TextSize = 13
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = card

    local barBg = Instance.new("Frame")
    barBg.Size = UDim2.new(1, -28, 0, 6)
    barBg.Position = UDim2.new(0, 14, 0, 39)
    barBg.BackgroundColor3 = CONFIG.Colors.ToggleOff
    barBg.BorderSizePixel = 0
    barBg.Parent = card
    AddCorner(barBg, 3)

    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(ratio, 0, 1, 0)
    barFill.BackgroundColor3 = CONFIG.Colors.Accent
    barFill.BorderSizePixel = 0
    barFill.Parent = barBg
    AddCorner(barFill, 3)

    local sliderKnob = Instance.new("Frame")
    sliderKnob.Size = UDim2.new(0, 14, 0, 14)
    sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    sliderKnob.Position = UDim2.new(ratio, 0, 0.5, 0)
    sliderKnob.BackgroundColor3 = Color3.new(1, 1, 1)
    sliderKnob.BorderSizePixel = 0
    sliderKnob.Parent = barBg
    AddCorner(sliderKnob, 7)
    AddStroke(sliderKnob, CONFIG.Colors.AccentBright, 1.5, 0)
    local knobScale = Instance.new("UIScale")
    knobScale.Parent = sliderKnob

    local hitbox = Instance.new("TextButton")
    hitbox.Size = UDim2.new(1, -20, 0, 24)
    hitbox.Position = UDim2.new(0, 10, 0, 30)
    hitbox.BackgroundTransparency = 1
    hitbox.Text = ""
    hitbox.AutoButtonColor = false
    hitbox.Parent = card

    local draggingSlider = false

    local function UpdateFromInput(inputPos)
        local width = barBg.AbsoluteSize.X
        if width <= 0 then return end
        local percent = math.clamp((inputPos.X - barBg.AbsolutePosition.X) / width, 0, 1)
        currentVal = math.floor(minVal + (maxVal - minVal) * percent + 0.5)
        valLbl.Text = tostring(currentVal)
        PlayTween(barFill, 0.08, { Size = UDim2.new(percent, 0, 1, 0) })
        PlayTween(sliderKnob, 0.08, { Position = UDim2.new(percent, 0, 0.5, 0) })
        if callback then
            callback(currentVal)
        end
    end

    hitbox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            PlayTween(knobScale, 0.15, { Scale = 1.25 }, Enum.EasingStyle.Back)
            PlayTween(cardStroke, 0.15, { Color = CONFIG.Colors.AccentBright, Transparency = 0.1 })
            UpdateFromInput(input.Position)
        end
    end)

    Track(UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateFromInput(input.Position)
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            draggingSlider = false
            PlayTween(knobScale, 0.16, { Scale = 1 })
            PlayTween(cardStroke, 0.16, { Color = CONFIG.Colors.Border, Transparency = 0.35 })
        end
    end))
end

local function AddButton(page, title, description, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 50)
    card.BackgroundColor3 = CONFIG.Colors.Card
    card.Parent = page
    AddCorner(card, 10)
    local cardStroke = AddStroke(card, CONFIG.Colors.Border, 1, 0.35)
    local cardScale = Instance.new("UIScale")
    cardScale.Parent = card

    local clickZone = Instance.new("TextButton")
    clickZone.Size = UDim2.new(1, 0, 1, 0)
    clickZone.BackgroundTransparency = 1
    clickZone.Text = ""
    clickZone.ZIndex = 1
    clickZone.Parent = card

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -118, 0, 18)
    titleLbl.Position = UDim2.new(0, 14, 0, 7)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.Text = title
    titleLbl.TextColor3 = CONFIG.Colors.TextPrimary
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    titleLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Size = UDim2.new(1, -118, 0, 16)
    descLbl.Position = UDim2.new(0, 14, 0, 26)
    descLbl.BackgroundTransparency = 1
    descLbl.Font = Enum.Font.Gotham
    descLbl.Text = description
    descLbl.TextColor3 = CONFIG.Colors.TextSecondary
    descLbl.TextSize = 11
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.TextTruncate = Enum.TextTruncate.AtEnd
    descLbl.Parent = card

    local arrow = Instance.new("TextLabel")
    arrow.Size = UDim2.new(0, 24, 1, 0)
    arrow.Position = UDim2.new(1, -32, 0, 0)
    arrow.BackgroundTransparency = 1
    arrow.Font = Enum.Font.GothamBold
    arrow.Text = "→"
    arrow.TextColor3 = CONFIG.Colors.AccentBright
    arrow.TextSize = 16
    arrow.Parent = card

    local function TriggerButton()
        PulseScale(cardScale, 0.98)
        PlayTween(card, 0.08, { BackgroundColor3 = CONFIG.Colors.Accent })
        PlayTween(arrow, 0.12, { Position = UDim2.new(1, -28, 0, 0) })
        task.delay(0.12, function()
            if card and card.Parent then
                PlayTween(card, 0.18, { BackgroundColor3 = CONFIG.Colors.Card })
                PlayTween(arrow, 0.18, { Position = UDim2.new(1, -32, 0, 0) })
            end
        end)
        if callback then
            callback()
        end
    end

    -- Привязка HotKey прямо к этой кнопке действия
    AttachHotkeyButton(card, -98, title, TriggerButton)

    clickZone.MouseEnter:Connect(function()
        PlayTween(card, 0.16, { BackgroundColor3 = CONFIG.Colors.CardHover })
        PlayTween(cardStroke, 0.16, { Color = CONFIG.Colors.AccentBright, Transparency = 0.2 })
        PlayTween(arrow, 0.16, { Position = UDim2.new(1, -29, 0, 0) })
    end)
    clickZone.MouseLeave:Connect(function()
        PlayTween(card, 0.16, { BackgroundColor3 = CONFIG.Colors.Card })
        PlayTween(cardStroke, 0.16, { Color = CONFIG.Colors.Border, Transparency = 0.35 })
        PlayTween(arrow, 0.16, { Position = UDim2.new(1, -32, 0, 0) })
    end)
    clickZone.MouseButton1Click:Connect(TriggerButton)
end

-- =====================================================================
-- 9. СОСТОЯНИЯ МИРА И ФУНКЦИИ МЕНЮ
-- =====================================================================
local defaultGravity = workspace.Gravity
local defaultClockTime = Lighting.ClockTime
local defaultBrightness = Lighting.Brightness
local defaultFogEnd = Lighting.FogEnd
local defaultAmbient = Lighting.Ambient
local defaultGlobalShadows = Lighting.GlobalShadows

local flyEnabled = false
local noclipEnabled = false
local espEnabled = false
local touchFlingEnabled = false
local savedCFrame = nil

local function StopFly() end
local function DisableNoclip() end
local function ClearESP() end
local function StopTouchFling() end

local currentWalkSpeed = 16
local currentJumpPower = 50
local sprintEnabled = false
local infJumpEnabled = false
local antiAfkEnabled = false
local flySpeed = 60
local flingPower = 180
local flingSession = 0
local isFlingingTarget = false
local flyBodyVel = nil
local flyBodyGyro = nil
local originalCollide = {}

local function GetHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRootPart()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function ApplyCharacterStats()
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid.WalkSpeed = sprintEnabled and math.max(currentWalkSpeed, 34) or currentWalkSpeed
        humanoid.UseJumpPower = true
        humanoid.JumpPower = currentJumpPower
    end
end

StopFly = function()
    flyEnabled = false
    if flyBodyVel then flyBodyVel:Destroy() flyBodyVel = nil end
    if flyBodyGyro then flyBodyGyro:Destroy() flyBodyGyro = nil end
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid.PlatformStand = false
    end
end

local function StartFly()
    local root = GetRootPart()
    local humanoid = GetHumanoid()
    if not root or not humanoid then return end

    StopFly()
    flyEnabled = true
    humanoid.PlatformStand = true

    flyBodyGyro = Instance.new("BodyGyro")
    flyBodyGyro.P = 90000
    flyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    flyBodyGyro.CFrame = root.CFrame
    flyBodyGyro.Parent = root

    flyBodyVel = Instance.new("BodyVelocity")
    flyBodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    flyBodyVel.Velocity = Vector3.zero
    flyBodyVel.Parent = root
end

DisableNoclip = function()
    noclipEnabled = false
    for part, wasCollidable in pairs(originalCollide) do
        if part and part.Parent and part:IsA("BasePart") then
            part.CanCollide = wasCollidable
        end
    end
    table.clear(originalCollide)
end

StopTouchFling = function()
    touchFlingEnabled = false
    flingSession += 1
    local humanoid = GetHumanoid()
    if humanoid then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
    end
end

local function StartTouchFling()
    if noclipEnabled then
        DisableNoclip()
        Notify("Fling", "Noclip отключён, чтобы работали столкновения")
    end

    flingSession += 1
    local mySession = flingSession
    touchFlingEnabled = true

    local humanoid = GetHumanoid()
    if humanoid then
        humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
    end

    -- Классический метод Walk/Touch Fling без улёта самого игрока:
    -- даём импульс на шаге физики и возвращаем нормальную скорость перед рендером
    task.spawn(function()
        local movel = 0.1
        while touchFlingEnabled and flingSession == mySession and ScreenGui and ScreenGui.Parent do
            RunService.Heartbeat:Wait()
            if not touchFlingEnabled or flingSession ~= mySession then break end
            local root = GetRootPart()
            local hum = GetHumanoid()
            if root and hum and hum.Health > 0 then
                local vel = root.AssemblyLinearVelocity
                local boost = flingPower * 80
                root.AssemblyLinearVelocity = vel * boost + Vector3.new(0, boost, 0)
                RunService.RenderStepped:Wait()
                if root and root.Parent and touchFlingEnabled and flingSession == mySession then
                    root.AssemblyLinearVelocity = vel
                end
                RunService.Stepped:Wait()
                if root and root.Parent and touchFlingEnabled and flingSession == mySession then
                    root.AssemblyLinearVelocity = vel + Vector3.new(0, movel, 0)
                    movel = -movel
                end
            end
        end
    end)
end

local function FindNearestFlingTarget()
    local myRoot = GetRootPart()
    if not myRoot then return nil, nil end
    local bestRoot = nil
    local bestName = nil
    local bestDist = math.huge

    -- Сначала ищем среди живых игроков на сервере
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 then
                local d = (tRoot.Position - myRoot.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestRoot = tRoot
                    bestName = plr.DisplayName or plr.Name
                end
            end
        end
    end

    -- Если других игроков нет (например, соло-тест в Studio), ищем ближайшего NPC/Dummy
    if not bestRoot then
        for _, model in ipairs(workspace:GetDescendants()) do
            if model:IsA("Model") and model ~= LocalPlayer.Character then
                local tHum = model:FindFirstChildOfClass("Humanoid")
                local tRoot = model:FindFirstChild("HumanoidRootPart")
                if tHum and tRoot and tHum.Health > 0 then
                    local d = (tRoot.Position - myRoot.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestRoot = tRoot
                        bestName = model.Name
                    end
                end
            end
        end
    end

    return bestRoot, bestName
end

local function FlingNearestTarget()
    if isFlingingTarget then
        Notify("Fling", "Подождите окончания текущего рывка")
        return
    end

    local myRoot = GetRootPart()
    local myHum = GetHumanoid()
    if not myRoot or not myHum or myHum.Health <= 0 then return end

    local targetRoot, targetName = FindNearestFlingTarget()
    if not targetRoot then
        Notify("Fling", "Рядом не найдено игроков или NPC")
        return
    end

    isFlingingTarget = true
    local originCFrame = myRoot.CFrame
    local prevAutoRotate = myHum.AutoRotate
    myHum.AutoRotate = false
    Notify("Fling", "Отбрасываем: " .. tostring(targetName), 1.8)

    task.spawn(function()
        local startTime = os.clock()
        local spinForce = flingPower * 65
        while os.clock() - startTime < 0.65 and myRoot and myRoot.Parent and targetRoot and targetRoot.Parent and ScreenGui.Parent do
            local angle = (os.clock() - startTime) * 45
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(math.sin(angle) * 0.45, 0, math.cos(angle) * 0.45)
            myRoot.AssemblyAngularVelocity = Vector3.new(spinForce, spinForce, spinForce)
            myRoot.AssemblyLinearVelocity = Vector3.new(0, spinForce * 0.35, 0)
            RunService.Heartbeat:Wait()
        end

        if myRoot and myRoot.Parent then
            myRoot.AssemblyLinearVelocity = Vector3.zero
            myRoot.AssemblyAngularVelocity = Vector3.zero
            myRoot.CFrame = originCFrame
        end
        if myHum and myHum.Parent then
            myHum.AutoRotate = prevAutoRotate
            myHum.PlatformStand = false
            myHum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
        isFlingingTarget = false
    end)
end

Track(RunService.RenderStepped:Connect(function()
    if not flyEnabled then return end
    local root = GetRootPart()
    local cam = workspace.CurrentCamera
    if not root or not cam or not flyBodyVel or not flyBodyGyro then
        StopFly()
        return
    end

    local moveDir = Vector3.zero
    if not UserInputService:GetFocusedTextBox() then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir -= Vector3.yAxis end
    end

    if moveDir.Magnitude > 0 then
        moveDir = moveDir.Unit * flySpeed
    end

    flyBodyVel.Velocity = moveDir
    flyBodyGyro.CFrame = cam.CFrame
end))

Track(RunService.Stepped:Connect(function()
    if not noclipEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            if originalCollide[obj] == nil then
                originalCollide[obj] = obj.CanCollide
            end
            obj.CanCollide = false
        end
    end
end))

Track(LocalPlayer.CharacterAdded:Connect(function()
    StopFly()
    table.clear(originalCollide)
    task.wait(0.25)
    ApplyCharacterStats()
end))

Track(UserInputService.JumpRequest:Connect(function()
    if infJumpEnabled then
        local humanoid = GetHumanoid()
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end))

Track(LocalPlayer.Idled:Connect(function()
    if antiAfkEnabled then
        pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
end))

local PlayerTab = CreateTab("Игрок")
AddSection(PlayerTab, "Передвижение и способности")

AddToggle(PlayerTab, "Быстрый бег (Спринт)", "Увеличивает скорость до 34+ ед.", false, function(enabled)
    sprintEnabled = enabled
    ApplyCharacterStats()
    Notify("Спринт", enabled and "Быстрый бег включён" or "Обычная скорость")
end)

AddToggle(PlayerTab, "Бесконечный прыжок", "Позволяет прыгать снова в воздухе", false, function(enabled)
    infJumpEnabled = enabled
    Notify("Прыжки", enabled and "Прыжки в воздухе активны" or "Режим отключён")
end)

AddToggle(PlayerTab, "Полёт (Fly)", "WASD, Space (вверх), LeftCtrl (вниз)", false, function(enabled)
    if enabled then
        StartFly()
        Notify("Полёт", "Полёт включён")
    else
        StopFly()
        Notify("Полёт", "Полёт отключён")
    end
end)

AddToggle(PlayerTab, "Проход сквозь стены (Noclip)", "Отключает столкновения со стенами", false, function(enabled)
    if enabled then
        noclipEnabled = true
        Notify("Noclip", "Прохождение сквозь стены включено")
    else
        DisableNoclip()
        Notify("Noclip", "Столкновения восстановлены")
    end
end)

AddToggle(PlayerTab, "Анти-AFK защита", "Не даёт игре отключить вас за простой", false, function(enabled)
    antiAfkEnabled = enabled
    Notify("Анти-AFK", enabled and "Защита от кика активна" or "Защита отключена")
end)

AddSection(PlayerTab, "Параметры физики")

AddSlider(PlayerTab, "Скорость ходьбы (WalkSpeed)", 16, 120, 16, function(value)
    currentWalkSpeed = value
    ApplyCharacterStats()
end)

AddSlider(PlayerTab, "Скорость полёта (FlySpeed)", 20, 160, 60, function(value)
    flySpeed = value
end)

AddSlider(PlayerTab, "Сила прыжка (JumpPower)", 50, 250, 50, function(value)
    currentJumpPower = value
    ApplyCharacterStats()
end)

AddSlider(PlayerTab, "Гравитация мира (Gravity)", 20, 196, math.floor(defaultGravity), function(value)
    workspace.Gravity = value
end)

AddSection(PlayerTab, "Fling (Отбрасывание)")

AddToggle(PlayerTab, "Touch Fling (Флинг касанием)", "Отбрасывает цели при касании, без улёта игрока", false, function(enabled)
    if enabled then
        StartTouchFling()
        Notify("Touch Fling", "Активен! Подойдите к цели для отброса")
    else
        StopTouchFling()
        Notify("Touch Fling", "Отключён")
    end
end)

AddSlider(PlayerTab, "Сила Fling (Power)", 50, 500, 180, function(value)
    flingPower = value
end)

AddButton(PlayerTab, "Fling ближайшего игрока / NPC", "Рывок к ближайшей цели и возврат на место", function()
    FlingNearestTarget()
end)

local function AddHighlightToChar(player, character)
    if not espEnabled or player == LocalPlayer or not character then return end
    if character:FindFirstChild("BlueVoidESP") then return end
    local hl = Instance.new("Highlight")
    hl.Name = "BlueVoidESP"
    hl.FillColor = CONFIG.Colors.Accent
    hl.OutlineColor = CONFIG.Colors.AccentBright
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = character
end

ClearESP = function()
    espEnabled = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character then
            local old = plr.Character:FindFirstChild("BlueVoidESP")
            if old then old:Destroy() end
        end
    end
end

Track(Players.PlayerAdded:Connect(function(plr)
    Track(plr.CharacterAdded:Connect(function(char)
        task.wait(0.2)
        AddHighlightToChar(plr, char)
    end))
end))

for _, plr in ipairs(Players:GetPlayers()) do
    if plr ~= LocalPlayer then
        Track(plr.CharacterAdded:Connect(function(char)
            task.wait(0.2)
            AddHighlightToChar(plr, char)
        end))
    end
end

local VisualTab = CreateTab("Визуал")
AddSection(VisualTab, "Камера и подсветка")

AddSlider(VisualTab, "Угол обзора камеры (FOV)", 50, 120, 70, function(value)
    local camera = workspace.CurrentCamera
    if camera then
        PlayTween(camera, 0.2, { FieldOfView = value })
    end
end)

AddToggle(VisualTab, "Подсветка игроков (ESP)", "Обводит всех игроков синим контуром", false, function(enabled)
    espEnabled = enabled
    if enabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            AddHighlightToChar(plr, plr.Character)
        end
        Notify("ESP", "Подсветка игроков включена")
    else
        ClearESP()
        Notify("ESP", "Подсветка отключена")
    end
end)

AddToggle(VisualTab, "Полная яркость (FullBright)", "Убирает темноту и туман на карте", false, function(enabled)
    if enabled then
        Lighting.ClockTime = 14
        Lighting.Brightness = 2
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(185, 195, 210)
        Notify("Яркость", "FullBright включён")
    else
        Lighting.ClockTime = defaultClockTime
        Lighting.Brightness = defaultBrightness
        Lighting.FogEnd = defaultFogEnd
        Lighting.GlobalShadows = defaultGlobalShadows
        Lighting.Ambient = defaultAmbient
        Notify("Яркость", "Стандартный свет восстановлен")
    end
end)

AddToggle(VisualTab, "Ночной режим мира", "Переключает время суток на глубокую ночь", false, function(enabled)
    if enabled then
        Lighting.ClockTime = 0
        Lighting.Brightness = 0.6
        Notify("Освещение", "Включена ночная атмосфера")
    else
        Lighting.ClockTime = defaultClockTime
        Lighting.Brightness = defaultBrightness
        Notify("Освещение", "Восстановлен обычный свет")
    end
end)

AddToggle(VisualTab, "Скрыть чат и список игроков", "Делает экран чистым для скриншотов", false, function(enabled)
    pcall(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, not enabled)
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, not enabled)
    end)
end)

local ActionsTab = CreateTab("Действия")
AddSection(ActionsTab, "Точки и телепортация")

AddButton(ActionsTab, "Запомнить позицию", "Сохраняет координаты для возврата", function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root then
        savedCFrame = root.CFrame
        Notify("Позиция", "Точка успешно сохранена")
    end
end)

AddButton(ActionsTab, "К сохранённой точке", "Мгновенно переносит на сохранённое место", function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if root and savedCFrame then
        root.CFrame = savedCFrame
        Notify("Телепорт", "Вы вернулись на сохранённую точку")
    else
        Notify("Подсказка", "Сначала нажмите «Запомнить позицию»")
    end
end)

AddButton(ActionsTab, "Вернуться на спавн", "Перемещает персонажа на SpawnLocation", function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
    if root and spawn then
        root.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        Notify("Телепорт", "Вы перемещены на стартовую точку")
    else
        Notify("Ошибка", "SpawnLocation не найден на карте")
    end
end)

AddSection(ActionsTab, "Персонаж")

AddButton(ActionsTab, "Сесть / Встать", "Переключает сидячую позу персонажа", function()
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Sit = not humanoid.Sit
    end
end)

AddButton(ActionsTab, "Перезагрузить героя", "Мгновенно возрождает персонажа", function()
    local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Health = 0
        Notify("Персонаж", "Возрождение выполнено")
    end
end)

local SettingsTab = CreateTab("Настройки")
AddSection(SettingsTab, "Оформление и горячие клавиши")

AddSlider(SettingsTab, "Прозрачность окна (%)", 0, 45, 10, function(value)
    currentWindowTransparency = value / 100
    PlayTween(MainFrame, 0.15, { BackgroundTransparency = currentWindowTransparency })
end)

AddButton(SettingsTab, "Сбросить все HotKey", "Очищает назначенные клавиши у всех функций", function()
    for _, binding in ipairs(BoundHotkeys) do
        if binding.ResetUI then
            binding.ResetUI()
        end
    end
    Notify("HotKey", "Все горячие клавиши очищены")
end)

AddButton(SettingsTab, "Проверить уведомление", "Показывает всплывающее окно справа", function()
    Notify("Тест уведомления", "Нажмите на [ — ] рядом с любой функцией, чтобы задать HotKey")
end)

AddButton(SettingsTab, "Скрыть меню", "Также можно нажать клавишу " .. CONFIG.ToggleKey.Name, function()
    SetMenuOpen(false)
end)

AddButton(SettingsTab, "Удалить интерфейс", "Отключает все функции и убирает меню", function()
    StopFly()
    DisableNoclip()
    ClearESP()
    StopTouchFling()
    workspace.Gravity = defaultGravity
    for _, conn in ipairs(Connections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(Connections)
    table.clear(BoundHotkeys)
    ScreenGui:Destroy()
end)

task.delay(0.45, function()
    Notify(CONFIG.Title, "Готово! Нажимай [ — ] справа от функций для привязки HotKey", 3.6)
end)
