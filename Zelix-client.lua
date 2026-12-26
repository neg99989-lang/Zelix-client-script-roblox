--// ZELIX UI - BLACK & WHITE
--// Version 1.1

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("Zelix")
if Old then Old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "Zelix"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Theme = {
    Background = Color3.fromRGB(10, 10, 10),
    Sidebar = Color3.fromRGB(15, 15, 15),
    Card = Color3.fromRGB(23, 23, 23),
    Hover = Color3.fromRGB(38, 38, 38),
    White = Color3.fromRGB(245, 245, 245),
    Gray = Color3.fromRGB(135, 135, 135),
    Dark = Color3.fromRGB(55, 55, 55)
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

local function Animate(obj, props, time)
    TweenService:Create(
        obj,
        TweenInfo.new(time or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    ):Play()
end

-- MAIN WINDOW

local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(650, 390),
    Position = UDim2.new(0.5, -325, 0.5, -195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, GUI)

Round(Main, 14)

New("UIStroke", {
    Color = Color3.fromRGB(45, 45, 45),
    Thickness = 1,
    Transparency = 0.4
}, Main)

-- RESPONSIVE SIZE

local Scale = New("UIScale", {
    Scale = 1
}, Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    Scale.Scale = math.min(
        1,
        viewport.X / 690,
        viewport.Y / 430
    )
end

UpdateScale()

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)

-- DRAGGING

local dragging = false
local dragStart
local startPosition

local DragArea = New("Frame", {
    Size = UDim2.new(1, -160, 0, 55),
    Position = UDim2.fromOffset(160, 0),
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

Round(Sidebar, 14)

New("Frame", {
    Size = UDim2.new(0, 14, 1, 0),
    Position = UDim2.new(1, -14, 0, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Sidebar)

-- LOGO

New("TextLabel", {
    Size = UDim2.new(1, -20, 0, 38),
    Position = UDim2.fromOffset(15, 12),
    BackgroundTransparency = 1,
    Text = "✦  ZELIX",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

New("TextLabel", {
    Size = UDim2.new(1, -20, 0, 15),
    Position = UDim2.fromOffset(16, 44),
    BackgroundTransparency = 1,
    Text = "CLIENT  •  V1.1",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

-- NAVIGATION

local Navigation = New("Frame", {
    Size = UDim2.new(1, -18, 0, 240),
    Position = UDim2.fromOffset(9, 90),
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
    PlaceholderText = "⌕  Search...",
    PlaceholderColor3 = Theme.Gray,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, Content)

Round(Search, 10)

-- USER

New("TextLabel", {
    Size = UDim2.fromOffset(115, 34),
    Position = UDim2.new(1, -145, 0, 5),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right
}, Content)

-- CLOSE BUTTON

local Close = New("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -36, 0, 7),
    BackgroundColor3 = Theme.Card,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    AutoButtonColor = false
}, Content)

Round(Close, 10)

-- MINIMIZE BUTTON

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

-- PAGE TITLE

local PageTitle = New("TextLabel", {
    Size = UDim2.new(1, -10, 0, 30),
    Position = UDim2.fromOffset(5, 65),
    BackgroundTransparency = 1,
    Text = "Combat",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageDescription = New("TextLabel", {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.fromOffset(5, 94),
    BackgroundTransparency = 1,
    Text = "Zelix Client / Combat",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

-- EMPTY MODULE AREA

local ModuleArea = New("Frame", {
    Size = UDim2.new(1, -10, 1, -135),
    Position = UDim2.fromOffset(5, 125),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0
}, Content)

Round(ModuleArea, 12)

-- TABS

local Tabs = {
    {Name = "Combat", Icon = "⚔"},
    {Name = "Visual", Icon = "◈"},
    {Name = "Player", Icon = "◎"},
    {Name = "World", Icon = "◇"},
    {Name = "Settings", Icon = "⚙"}
}

local SelectedTab = "Combat"
local TabButtons = {}

local function SelectTab(name)
    SelectedTab = name

    PageTitle.Text = name
    PageDescription.Text = "Zelix Client / " .. name

    Search.Text = ""

    for tabName, button in pairs(TabButtons) do
        local selected = tabName == name

        Animate(button, {
            BackgroundColor3 = selected and Theme.Hover or Theme.Sidebar
        })

        local label = button:FindFirstChild("Label")
        local icon = button:FindFirstChild("Icon")

        if label then
            Animate(label, {
                TextColor3 = selected and Theme.White or Theme.Gray
            })
        end

        if icon then
            Animate(icon, {
                TextColor3 = selected and Theme.White or Theme.Gray
            })
        end
    end
end

for index, tab in ipairs(Tabs) do

    local Button = New("TextButton", {
        Name = tab.Name,
        Size = UDim2.new(1, 0, 0, 37),
        BackgroundColor3 = Theme.Sidebar,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    }, Navigation)

    Round(Button, 10)

    New("TextLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(28, 37),
        Position = UDim2.fromOffset(9, 0),
        BackgroundTransparency = 1,
        Text = tab.Icon,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamBold,
        TextSize = 15
    }, Button)

    New("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -45, 1, 0),
        Position = UDim2.fromOffset(39, 0),
        BackgroundTransparency = 1,
        Text = tab.Name,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Button)

    TabButtons[tab.Name] = Button

    Button.MouseButton1Click:Connect(function()
        SelectTab(tab.Name)
    end)

    Button.MouseEnter:Connect(function()
        if SelectedTab ~= tab.Name then
            Animate(Button, {
                BackgroundColor3 = Theme.Hover
            })
        end
    end)

    Button.MouseLeave:Connect(function()
        if SelectedTab ~= tab.Name then
            Animate(Button, {
                BackgroundColor3 = Theme.Sidebar
            })
        end
    end)
end

-- SEARCH PLACEHOLDER

Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Module search will be connected when modules are added.
end)

-- MINIMIZED SQUARE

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

Round(Mini, 17)

New("UIStroke", {
    Color = Theme.White,
    Transparency = 0.75,
    Thickness = 1
}, Mini)

Minimize.MouseButton1Click:Connect(function()
    Animate(Main, {
        Size = UDim2.fromOffset(0, 0)
    }, 0.2)

    task.wait(0.2)
    Main.Visible = false
    Main.Size = UDim2.fromOffset(650, 390)
    Mini.Visible = true
end)

Mini.MouseButton1Click:Connect(function()
    Mini.Visible = false
    Main.Visible = true
    Main.Size = UDim2.fromOffset(0, 0)

    Animate(Main, {
        Size = UDim2.fromOffset(650, 390)
    }, 0.25)
end)

Close.MouseButton1Click:Connect(function()
    GUI:Destroy()
end)

-- INITIALIZATION

SelectTab("Combat")
