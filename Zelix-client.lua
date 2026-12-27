
--// ZELIX CLIENT v1.2
--// Black & White UI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("Zelix")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(9, 9, 9),
    Sidebar = Color3.fromRGB(14, 14, 14),
    Card = Color3.fromRGB(23, 23, 23),
    Hover = Color3.fromRGB(39, 39, 39),
    White = Color3.fromRGB(245, 245, 245),
    Gray = Color3.fromRGB(135, 135, 135),
    Border = Color3.fromRGB(45, 45, 45)
}

local Icons = {
    Combat = "rbxassetid://4391741881",
    Visual = "rbxassetid://13321848320",
    Player = "rbxassetid://7992557358",
    World = "rbxassetid://11395780588",
    Settings = "rbxassetid://9405931578"
}

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function Tween(obj, props, duration)
    local animation = TweenService:Create(
        obj,
        TweenInfo.new(
            duration or 0.22,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        props
    )
    animation:Play()
    return animation
end

-- GUI

local GUI = New("ScreenGui", {
    Name = "Zelix",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

-- MAIN

local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(650, 390),
    Position = UDim2.new(0.5, -325, 0.5, -195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, GUI)

Round(Main, 17)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.35,
    Thickness = 1
}, Main)

local UIScale = New("UIScale", {
    Scale = 1
}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local size = camera.ViewportSize

    UIScale.Scale = math.min(
        1,
        size.X / 680,
        size.Y / 420
    )
end

UpdateScale()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    UpdateScale()
end)

-- DRAG

local dragging = false
local dragStart
local startPosition

local DragArea = New("Frame", {
    Size = UDim2.new(1, -150, 0, 55),
    Position = UDim2.fromOffset(145, 0),
    BackgroundTransparency = 1
}, Main)

DragArea.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- SIDEBAR

local Sidebar = New("Frame", {
    Size = UDim2.new(0, 140, 1, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Main)

Round(Sidebar, 17)

New("Frame", {
    Size = UDim2.new(0, 17, 1, 0),
    Position = UDim2.new(1, -17, 0, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Sidebar)

-- LOGO

New("TextLabel", {
    Size = UDim2.new(1, -20, 0, 35),
    Position = UDim2.fromOffset(15, 15),
    BackgroundTransparency = 1,
    Text = "ZELIX",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

New("TextLabel", {
    Size = UDim2.new(1, -20, 0, 17),
    Position = UDim2.fromOffset(16, 47),
    BackgroundTransparency = 1,
    Text = "CLIENT  •  V1.2",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

-- NAVIGATION

local Navigation = New("Frame", {
    Size = UDim2.new(1, -18, 0, 250),
    Position = UDim2.fromOffset(9, 95),
    BackgroundTransparency = 1
}, Sidebar)

New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Navigation)

-- CONTENT

local Content = New("Frame", {
    Size = UDim2.new(1, -155, 1, -15),
    Position = UDim2.fromOffset(150, 8),
    BackgroundTransparency = 1
}, Main)

-- SEARCH

local Search = New("TextBox", {
    Size = UDim2.fromOffset(215, 34),
    Position = UDim2.fromOffset(5, 5),
    BackgroundColor3 = Theme.Card,
    PlaceholderText = "Search...",
    PlaceholderColor3 = Theme.Gray,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, Content)

Round(Search, 11)

-- USER NAME

local Username = New("TextLabel", {
    Size = UDim2.fromOffset(105, 30),
    Position = UDim2.new(1, -145, 0, 7),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Right
}, Content)

-- MINIMIZE

local Minimize = New("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -72, 0, 7),
    BackgroundColor3 = Theme.Card,
    Text = "−",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = false
}, Content)

Round(Minimize, 10)

-- CLOSE

local Close = New("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -36, 0, 7),
    BackgroundColor3 = Theme.Card,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    AutoButtonColor = false
}, Content)

Round(Close, 10)

-- PAGE TITLE

local PageTitle = New("TextLabel", {
    Size = UDim2.new(1, -10, 0, 30),
    Position = UDim2.fromOffset(5, 65),
    BackgroundTransparency = 1,
    Text = "Combat",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageDescription = New("TextLabel", {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.fromOffset(5, 95),
    BackgroundTransparency = 1,
    Text = "Zelix Client / Combat",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

-- MODULE AREA

local ModuleArea = New("Frame", {
    Size = UDim2.new(1, -10, 1, -135),
    Position = UDim2.fromOffset(5, 125),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0
}, Content)

Round(ModuleArea, 13)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.8,
    Thickness = 1
}, ModuleArea)

-- EMPTY STATE

local EmptyText = New("TextLabel", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.new(0, 10, 0.5, -15),
    BackgroundTransparency = 1,
    Text = "",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextWrapped = true
}, ModuleArea)

-- TABS

local Tabs = {
    {Name = "Combat", Image = Icons.Combat},
    {Name = "Visual", Image = Icons.Visual},
    {Name = "Player", Image = Icons.Player},
    {Name = "World", Image = Icons.World},
    {Name = "Settings", Image = Icons.Settings}
}

local SelectedTab = "Combat"
local TabButtons = {}

local function SelectTab(name)
    if SelectedTab == name then return end

    SelectedTab = name

    -- PAGE ANIMATION

    PageTitle.TextTransparency = 1
    PageDescription.TextTransparency = 1
    ModuleArea.BackgroundTransparency = 1

    PageTitle.Text = name
    PageDescription.Text = "Zelix Client / " .. name
    EmptyText.Text = ""

    Tween(PageTitle, {TextTransparency = 0}, 0.25)
    Tween(PageDescription, {TextTransparency = 0}, 0.25)
    Tween(ModuleArea, {BackgroundTransparency = 0.45}, 0.3)

    -- BUTTON ANIMATIONS

    for tabName, button in pairs(TabButtons) do
        local selected = tabName == name

        Tween(button, {
            BackgroundColor3 = selected and Theme.Hover or Theme.Sidebar
        }, 0.2)

        local label = button:FindFirstChild("Label")
        local icon = button:FindFirstChild("Icon")

        if label then
            Tween(label, {
                TextColor3 = selected and Theme.White or Theme.Gray
            }, 0.2)
        end

        if icon then
            Tween(icon, {
                ImageTransparency = selected and 0 or 0.25
            }, 0.2)
        end
    end
end

for index, tab in ipairs(Tabs) do
    local Button = New("TextButton", {
        Name = tab.Name,
        Size = UDim2.new(1, 0, 0, 43),
        BackgroundColor3 = Theme.Sidebar,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    }, Navigation)

    Round(Button, 12)

    local Icon = New("ImageLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(23, 23),
        Position = UDim2.new(0, 12, 0.5, -11),
        BackgroundTransparency = 1,
        Image = tab.Image,
        ImageColor3 = Theme.White,
        ImageTransparency = 0.25,
        ScaleType = Enum.ScaleType.Fit
    }, Button)

    local Label = New("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -52, 1, 0),
        Position = UDim2.fromOffset(45, 0),
        BackgroundTransparency = 1,
        Text = tab.Name,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Button)

    TabButtons[tab.Name] = Button

    Button.MouseButton1Click:Connect(function()
        SelectTab(tab.Name)
    end)

    Button.MouseEnter:Connect(function()
        if SelectedTab ~= tab.Name then
            Tween(Button, {
                BackgroundColor3 = Theme.Hover
            }, 0.15)
        end
    end)

    Button.MouseLeave:Connect(function()
        if SelectedTab ~= tab.Name then
            Tween(Button, {
                BackgroundColor3 = Theme.Sidebar
            }, 0.15)
        end
    end)
end

-- SEARCH

Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Search modules will be connected later.
end)

-- MINI BUTTON

local Mini = New("TextButton", {
    Name = "ZelixMini",
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, -27),
    BackgroundColor3 = Theme.Background,
    Text = "Z",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 25,
    AutoButtonColor = false,
    Visible = false
}, GUI)

Round(Mini, 18)

New("UIStroke", {
    Color = Theme.Border,
    Thickness = 1,
    Transparency = 0.2
}, Mini)

Minimize.MouseButton1Click:Connect(function()
    Tween(Main, {
        Size = UDim2.fromOffset(0, 0)
    }, 0.2)

    task.wait(0.2)

    Main.Visible = false
    Mini.Visible = true
    Mini.Size = UDim2.fromOffset(0, 0)

    Tween(Mini, {
        Size = UDim2.fromOffset(55, 55)
    }, 0.25)
end)

Mini.MouseButton1Click:Connect(function()
    Mini.Visible = false
    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)

    Tween(Main, {
        Size = UDim2.fromOffset(650, 390)
    }, 0.25)
end)

-- BUTTON ANIMATIONS

for _, button in ipairs({Minimize, Close, Mini}) do
    button.MouseButton1Down:Connect(function()
        Tween(button, {
            BackgroundColor3 = Theme.Hover
        }, 0.1)
    end)

    button.MouseButton1Up:Connect(function()
        Tween(button, {
            BackgroundColor3 = Theme.Card
        }, 0.15)
    end)
end

Close.MouseButton1Click:Connect(function()
    Tween(Main, {
        Size = UDim2.fromOffset(0, 0)
    }, 0.2)

    task.wait(0.2)
    GUI:Destroy()
end)

-- INITIAL ANIMATION

Main.Size = UDim2.fromOffset(0, 0)

Tween(Main, {
    Size = UDim2.fromOffset(650, 390)
}, 0.35)

-- INITIAL TAB

SelectedTab = ""
SelectTab("Combat")
