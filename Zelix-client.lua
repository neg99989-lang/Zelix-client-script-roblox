
--// ZELIX CLIENT v1.3
--// Black & White UI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("Zelix")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(9,9,9),
    Sidebar = Color3.fromRGB(14,14,14),
    Card = Color3.fromRGB(23,23,23),
    Hover = Color3.fromRGB(39,39,39),
    White = Color3.fromRGB(245,245,245),
    Gray = Color3.fromRGB(135,135,135),
    Border = Color3.fromRGB(45,45,45)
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
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Round(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0,radius)
    },obj)
end

local function Tween(obj, props, duration)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(
            duration or 0.22,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),
        props
    )
    t:Play()
    return t
end

-- GUI

local GUI = New("ScreenGui", {
    Name = "Zelix",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
},PlayerGui)

-- MAIN WINDOW

local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(650,390),
    Position = UDim2.new(0.5,-325,0.5,-195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
},GUI)

Round(Main,17)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.35,
    Thickness = 1
},Main)

local UIScale = New("UIScale", {
    Scale = 1
},Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local size = camera.ViewportSize
    UIScale.Scale = math.min(1,size.X/680,size.Y/420)
end

UpdateScale()

-- MAIN DRAGGING

local function MakeDraggable(object, handle)
    local dragging = false
    local dragStart
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = object.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            object.Position = UDim2.new(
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
end

-- SIDEBAR

local Sidebar = New("Frame", {
    Size = UDim2.new(0,140,1,0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
},Main)

Round(Sidebar,17)

New("Frame", {
    Size = UDim2.new(0,17,1,0),
    Position = UDim2.new(1,-17,0,0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
},Sidebar)

-- LOGO

New("TextLabel", {
    Size = UDim2.new(1,-20,0,35),
    Position = UDim2.fromOffset(15,15),
    BackgroundTransparency = 1,
    Text = "ZELIX",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left
},Sidebar)

New("TextLabel", {
    Size = UDim2.new(1,-20,0,17),
    Position = UDim2.fromOffset(16,47),
    BackgroundTransparency = 1,
    Text = "CLIENT  •  V1.3",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
},Sidebar)

-- NAVIGATION

local Navigation = New("Frame", {
    Size = UDim2.new(1,-18,0,250),
    Position = UDim2.fromOffset(9,95),
    BackgroundTransparency = 1
},Sidebar)

New("UIListLayout", {
    Padding = UDim.new(0,8),
    SortOrder = Enum.SortOrder.LayoutOrder
},Navigation)

-- CONTENT

local Content = New("Frame", {
    Size = UDim2.new(1,-155,1,-15),
    Position = UDim2.fromOffset(150,8),
    BackgroundTransparency = 1
},Main)

-- SEARCH

local Search = New("TextBox", {
    Size = UDim2.fromOffset(215,34),
    Position = UDim2.fromOffset(5,5),
    BackgroundColor3 = Theme.Card,
    PlaceholderText = "Search...",
    PlaceholderColor3 = Theme.Gray,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
},Content)

Round(Search,11)

-- USER

New("TextLabel", {
    Size = UDim2.fromOffset(100,30),
    Position = UDim2.new(1,-145,0,7),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Right
},Content)

-- BUTTON CREATOR
-- Text is now a separate centered label.

local function CreateTopButton(name, symbol, position)
    local button = New("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(32,32),
        Position = position,
        BackgroundColor3 = Theme.Card,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = false
    },Content)

    Round(button,11)

    local label = New("TextLabel", {
        Name = "Symbol",
        Size = UDim2.fromScale(1,1),
        Position = UDim2.fromScale(0,0),
        BackgroundTransparency = 1,
        Text = symbol,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        TextScaled = false,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Active = false
    },button)

    button.MouseEnter:Connect(function()
        Tween(button,{
            BackgroundColor3 = Theme.Hover
        },0.15)
    end)

    button.MouseLeave:Connect(function()
        Tween(button,{
            BackgroundColor3 = Theme.Card
        },0.15)
    end)

    return button
end

-- MINIMIZE / CLOSE

local Minimize = CreateTopButton(
    "Minimize",
    "−",
    UDim2.new(1,-72,0,7)
)

local Close = CreateTopButton(
    "Close",
    "×",
    UDim2.new(1,-36,0,7)
)

-- PAGE TITLE

local PageTitle = New("TextLabel", {
    Size = UDim2.new(1,-10,0,30),
    Position = UDim2.fromOffset(5,65),
    BackgroundTransparency = 1,
    Text = "Combat",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
},Content)

local PageDescription = New("TextLabel", {
    Size = UDim2.new(1,-10,0,20),
    Position = UDim2.fromOffset(5,95),
    BackgroundTransparency = 1,
    Text = "Zelix Client / Combat",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left
},Content)

-- MODULE AREA

local ModuleArea = New("Frame", {
    Size = UDim2.new(1,-10,1,-135),
    Position = UDim2.fromOffset(5,125),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0
},Content)

Round(ModuleArea,13)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.8,
    Thickness = 1
},ModuleArea)

-- TABS

local Tabs = {
    {Name="Combat",Image=Icons.Combat},
    {Name="Visual",Image=Icons.Visual},
    {Name="Player",Image=Icons.Player},
    {Name="World",Image=Icons.World},
    {Name="Settings",Image=Icons.Settings}
}

local SelectedTab = ""
local TabButtons = {}

local function SelectTab(name)
    if SelectedTab == name then return end

    SelectedTab = name

    PageTitle.TextTransparency = 1
    PageDescription.TextTransparency = 1

    PageTitle.Text = name
    PageDescription.Text = "Zelix Client / "..name

    Tween(PageTitle,{
        TextTransparency = 0
    },0.25)

    Tween(PageDescription,{
        TextTransparency = 0
    },0.25)

    for tabName,button in pairs(TabButtons) do
        local selected = tabName == name

        Tween(button,{
            BackgroundColor3 = selected and Theme.Hover or Theme.Sidebar
        },0.2)

        local label = button:FindFirstChild("Label")
        local icon = button:FindFirstChild("Icon")

        if label then
            Tween(label,{
                TextColor3 = selected and Theme.White or Theme.Gray
            },0.2)
        end

        if icon then
            Tween(icon,{
                ImageTransparency = selected and 0 or 0.25
            },0.2)
        end
    end
end

for index,tab in ipairs(Tabs) do
    local Button = New("TextButton", {
        Name = tab.Name,
        Size = UDim2.new(1,0,0,43),
        BackgroundColor3 = Theme.Sidebar,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index
    },Navigation)

    Round(Button,12)

    local Icon = New("ImageLabel", {
        Name = "Icon",
        Size = UDim2.fromOffset(23,23),
        Position = UDim2.new(0,12,0.5,-11),
        BackgroundTransparency = 1,
        Image = tab.Image,
        ImageColor3 = Theme.White,
        ImageTransparency = 0.25,
        ScaleType = Enum.ScaleType.Fit
    },Button)

    local Label = New("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1,-52,1,0),
        Position = UDim2.fromOffset(45,0),
        BackgroundTransparency = 1,
        Text = tab.Name,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Left
    },Button)

    TabButtons[tab.Name] = Button

    Button.MouseButton1Click:Connect(function()
        SelectTab(tab.Name)
    end)

    Button.MouseEnter:Connect(function()
        if SelectedTab ~= tab.Name then
            Tween(Button,{
                BackgroundColor3 = Theme.Hover
            },0.15)
        end
    end)

    Button.MouseLeave:Connect(function()
        if SelectedTab ~= tab.Name then
            Tween(Button,{
                BackgroundColor3 = Theme.Sidebar
            },0.15)
        end
    end)
end

-- MINI WINDOW

local Mini = New("TextButton", {
    Name = "ZelixMini",
    Size = UDim2.fromOffset(55,55),
    Position = UDim2.new(0,20,0.5,-27),
    BackgroundColor3 = Theme.Background,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
    BorderSizePixel = 0
},GUI)

Round(Mini,18)

New("UIStroke", {
    Color = Theme.Border,
    Thickness = 1,
    Transparency = 0.2
},Mini)

New("TextLabel", {
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    Text = "Z",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 25,
    Active = false
},Mini)

-- MINI DRAGGING
-- Short tap opens GUI.
-- Drag moves the square.

local miniDragging = false
local miniMoved = false
local miniStart
local miniPosition
local activeInput
local DRAG_THRESHOLD = 8

Mini.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        miniDragging = true
        miniMoved = false
        activeInput = input
        miniStart = input.Position
        miniPosition = Mini.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not miniDragging then return end

    local validInput =
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input == activeInput

    if not validInput then return end

    local delta = input.Position - miniStart

    if delta.Magnitude > DRAG_THRESHOLD then
        miniMoved = true
    end

    if miniMoved then
        Mini.Position = UDim2.new(
            miniPosition.X.Scale,
            miniPosition.X.Offset + delta.X,
            miniPosition.Y.Scale,
            miniPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if not miniDragging then return end

    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input == activeInput then

        miniDragging = false
        activeInput = nil

        if not miniMoved then
            Mini.Visible = false
            Main.Visible = true
            Main.Size = UDim2.fromOffset(0,0)

            Tween(Main,{
                Size = UDim2.fromOffset(650,390)
            },0.25)
        end
    end
end)

-- MINIMIZE

Minimize.MouseButton1Click:Connect(function()
    Tween(Main,{
        Size = UDim2.fromOffset(0,0)
    },0.2)

    task.wait(0.2)

    Main.Visible = false
    Mini.Visible = true
    Mini.Size = UDim2.fromOffset(0,0)

    Tween(Mini,{
        Size = UDim2.fromOffset(55,55)
    },0.25)
end)

-- CLOSE

Close.MouseButton1Click:Connect(function()
    Tween(Main,{
        Size = UDim2.fromOffset(0,0)
    },0.2)

    task.wait(0.2)
    GUI:Destroy()
end)

-- SEARCH PLACEHOLDER

Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Modules will be connected here later.
end)

-- INITIALIZATION

SelectTab("Combat")

Main.Size = UDim2.fromOffset(0,0)

Tween(Main,{
    Size = UDim2.fromOffset(650,390)
},0.35)
