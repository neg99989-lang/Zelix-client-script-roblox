
--// ZELIX CLIENT v1.4
--// Animated Network Background
--// Black & White Edition

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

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

-- MAIN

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

-- MAIN DRAG

local dragging = false
local dragStart
local startPosition

local DragArea = New("Frame", {
    Size = UDim2.new(1,-150,0,55),
    Position = UDim2.fromOffset(145,0),
    BackgroundTransparency = 1
},Main)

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
    Text = "CLIENT  •  V1.4",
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

-- TOP BUTTONS

local function CreateTopButton(name,symbol,position)
    local button = New("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(32,32),
        Position = position,
        BackgroundColor3 = Theme.Card,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0
    },Content)

    Round(button,11)

    New("TextLabel", {
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        Text = symbol,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        Active = false
    },button)

    return button
end

local Minimize = CreateTopButton(
    "Minimize","−",UDim2.new(1,-72,0,7)
)

local Close = CreateTopButton(
    "Close","×",UDim2.new(1,-36,0,7)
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
    BorderSizePixel = 0,
    ClipsDescendants = true
},Content)

Round(ModuleArea,13)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.8,
    Thickness = 1
},ModuleArea)

-- NETWORK BACKGROUND

local BackgroundCanvas = New("Frame", {
    Name = "NetworkBackground",
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 1
},ModuleArea)

local POINT_COUNT = 16
local CONNECTION_DISTANCE = 145
local UPDATE_INTERVAL = 1/24

local points = {}
local connections = {}

local backgroundEnabled = false
local updateAccumulator = 0

local function RandomPosition()
    local size = BackgroundCanvas.AbsoluteSize

    return Vector2.new(
        math.random(10,math.max(11,size.X-10)),
        math.random(10,math.max(11,size.Y-10))
    )
end

-- CREATE POINTS

for i = 1,POINT_COUNT do
    local dot = New("Frame", {
        Name = "Point_"..i,
        Size = UDim2.fromOffset(4,4),
        Position = UDim2.fromOffset(0,0),
        BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 3
    },BackgroundCanvas)

    Round(dot,10)

    local glow = New("Frame", {
        Size = UDim2.fromScale(1,1),
        Position = UDim2.fromScale(0,0),
        BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.85,
        BorderSizePixel = 0,
        ZIndex = 2
    },dot)

    Round(glow,10)

    points[i] = {
        Object = dot,
        Position = Vector2.new(0,0),
        Target = Vector2.new(0,0),
        Speed = math.random(15,30)
    }
end

-- CREATE CONNECTION LINES

for i = 1,POINT_COUNT do
    for j = i+1,POINT_COUNT do

        local line = New("Frame", {
            Name = "Connection",
            AnchorPoint = Vector2.new(0,0.5),
            Position = UDim2.fromOffset(0,0),
            Size = UDim2.fromOffset(0,1),
            BackgroundColor3 = Theme.White,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 2
        },BackgroundCanvas)

        connections[#connections+1] = {
            Object = line,
            A = i,
            B = j
        }
    end
end

-- INITIALIZE POSITIONS

local function InitializeBackground()
    for _,point in ipairs(points) do
        point.Position = RandomPosition()
        point.Target = RandomPosition()

        point.Object.Position = UDim2.fromOffset(
            point.Position.X,
            point.Position.Y
        )
    end
end

-- UPDATE BACKGROUND

local function UpdateBackground(dt)
    if not backgroundEnabled then return end

    local canvasSize = BackgroundCanvas.AbsoluteSize

    if canvasSize.X < 20 or canvasSize.Y < 20 then
        return
    end

    for _,point in ipairs(points) do
        local difference = point.Target - point.Position
        local distance = difference.Magnitude

        if distance < 5 then
            point.Target = RandomPosition()
            point.Speed = math.random(15,30)
        else
            local direction = difference.Unit

            point.Position = point.Position
                + direction * math.min(distance,point.Speed*dt)
        end

        -- Keep points inside the canvas.

        point.Position = Vector2.new(
            math.clamp(point.Position.X,5,canvasSize.X-5),
            math.clamp(point.Position.Y,5,canvasSize.Y-5)
        )

        point.Object.Position = UDim2.fromOffset(
            point.Position.X-2,
            point.Position.Y-2
        )
    end

    -- CONNECT NEARBY POINTS

    for _,connection in ipairs(connections) do
        local a = points[connection.A].Position
        local b = points[connection.B].Position

        local difference = b-a
        local distance = difference.Magnitude

        local line = connection.Object

        if distance < CONNECTION_DISTANCE then
            local alpha = 1-(distance/CONNECTION_DISTANCE)

            line.Visible = true
            line.Position = UDim2.fromOffset(a.X,a.Y)
            line.Size = UDim2.fromOffset(distance,1)
            line.Rotation = math.deg(
                math.atan2(difference.Y,difference.X)
            )

            line.BackgroundTransparency = 0.9-alpha*0.55
        else
            line.Visible = false
        end
    end
end

RunService.RenderStepped:Connect(function(dt)
    if not backgroundEnabled then return end

    updateAccumulator = updateAccumulator + dt

    if updateAccumulator >= UPDATE_INTERVAL then
        local elapsed = updateAccumulator
        updateAccumulator = 0

        UpdateBackground(elapsed)
    end
end)

-- BACKGROUND TOGGLE

local function SetBackground(state)
    backgroundEnabled = state

    if state then
        BackgroundCanvas.Visible = true
        InitializeBackground()

        Tween(ModuleArea,{
            BackgroundTransparency = 1
        },0.3)

        for _,point in ipairs(points) do
            point.Object.BackgroundTransparency = 1
            Tween(point.Object,{
                BackgroundTransparency = 0.12
            },0.4)
        end

    else
        Tween(ModuleArea,{
            BackgroundTransparency = 0.45
        },0.3)

        for _,connection in ipairs(connections) do
            connection.Object.Visible = false
        end

        for _,point in ipairs(points) do
            Tween(point.Object,{
                BackgroundTransparency = 1
            },0.2)
        end

        task.delay(0.25,function()
            if not backgroundEnabled then
                BackgroundCanvas.Visible = false
            end
        end)
    end
end

-- SETTINGS CARD

local SettingsCard = New("Frame", {
    Name = "BackgroundAnimation",
    Size = UDim2.new(1,-20,0,76),
    Position = UDim2.fromOffset(10,12),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 4
},ModuleArea)

Round(SettingsCard,12)

New("UIStroke", {
    Color = Theme.Border,
    Transparency = 0.65,
    Thickness = 1
},SettingsCard)

New("TextLabel", {
    Size = UDim2.new(1,-100,0,24),
    Position = UDim2.fromOffset(13,9),
    BackgroundTransparency = 1,
    Text = "Background Animation",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 5
},SettingsCard)

New("TextLabel", {
    Size = UDim2.new(1,-100,0,25),
    Position = UDim2.fromOffset(13,37),
    BackgroundTransparency = 1,
    Text = "Animated network particles and lines",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 5
},SettingsCard)

local Toggle = New("TextButton", {
    Name = "BackgroundToggle",
    Size = UDim2.fromOffset(43,23),
    Position = UDim2.new(1,-56,0.5,-11),
    BackgroundColor3 = Theme.Hover,
    Text = "",
    AutoButtonColor = false,
    BorderSizePixel = 0,
    ZIndex = 5
},SettingsCard)

Round(Toggle,20)

local ToggleCircle = New("Frame", {
    Size = UDim2.fromOffset(17,17),
    Position = UDim2.fromOffset(3,3),
    BackgroundColor3 = Theme.White,
    BorderSizePixel = 0,
    ZIndex = 6
},Toggle)

Round(ToggleCircle,20)

local animationEnabled = false

Toggle.MouseButton1Click:Connect(function()
    animationEnabled = not animationEnabled

    if animationEnabled then
        Tween(Toggle,{
            BackgroundColor3 = Theme.White
        },0.2)

        Tween(ToggleCircle,{
            Position = UDim2.new(1,-20,0,3),
            BackgroundColor3 = Theme.Background
        },0.2)
    else
        Tween(Toggle,{
            BackgroundColor3 = Theme.Hover
        },0.2)

        Tween(ToggleCircle,{
            Position = UDim2.fromOffset(3,3),
            BackgroundColor3 = Theme.White
        },0.2)
    end

    SetBackground(animationEnabled)
end)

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

    SettingsCard.Visible = name == "Settings"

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

local miniDragging = false
local miniMoved = false
local miniStart
local miniPosition
local activeInput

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

    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input == activeInput then

        local delta = input.Position-miniStart

        if delta.Magnitude > 8 then
            miniMoved = true
        end

        if miniMoved then
            Mini.Position = UDim2.new(
                miniPosition.X.Scale,
                miniPosition.X.Offset+delta.X,
                miniPosition.Y.Scale,
                miniPosition.Y.Offset+delta.Y
            )
        end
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

-- SEARCH

Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Search functionality will be added with modules.
end)

-- INITIALIZE

SelectTab("Combat")

Main.Size = UDim2.fromOffset(0,0)

Tween(Main,{
    Size = UDim2.fromOffset(650,390)
},0.35)
