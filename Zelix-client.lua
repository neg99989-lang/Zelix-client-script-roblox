--// ZELIX UI
--// Black & White Edition

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

local GUI = Instance.new("ScreenGui")
GUI.Name = "Zelix"
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local success = pcall(function()
    GUI.Parent = gethui()
end)

if not success then
    GUI.Parent = CoreGui
end

local Theme = {
    Background = Color3.fromRGB(10, 10, 10),
    Sidebar = Color3.fromRGB(15, 15, 15),
    Panel = Color3.fromRGB(20, 20, 20),
    Card = Color3.fromRGB(25, 25, 25),
    Hover = Color3.fromRGB(38, 38, 38),
    White = Color3.fromRGB(245, 245, 245),
    Gray = Color3.fromRGB(145, 145, 145),
    DarkGray = Color3.fromRGB(65, 65, 65),
    Black = Color3.fromRGB(0, 0, 0)
}

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, parent)
end

local function Stroke(parent, transparency)
    return Create("UIStroke", {
        Color = Theme.White,
        Thickness = 1,
        Transparency = transparency or 0.9
    }, parent)
end

local function Tween(object, properties, duration)
    TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    ):Play()
end

-- MAIN WINDOW

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(790, 455),
    Position = UDim2.new(0.5, -395, 0.5, -227),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, GUI)

Corner(Main, 12)
Stroke(Main, 0.75)

-- DRAGGING

local dragging = false
local dragStart
local startPosition

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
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
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- SIDEBAR

local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 155, 1, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Main)

Corner(Sidebar, 12)

Create("Frame", {
    Size = UDim2.new(0, 12, 1, 0),
    Position = UDim2.new(1, -12, 0, 0),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0
}, Sidebar)

local Logo = Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 45),
    Position = UDim2.fromOffset(15, 12),
    BackgroundTransparency = 1,
    Text = "✦  ZELIX",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 21,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local Version = Create("TextLabel", {
    Size = UDim2.new(1, -25, 0, 18),
    Position = UDim2.fromOffset(16, 48),
    BackgroundTransparency = 1,
    Text = "CLIENT  •  v1.0",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local Navigation = Create("Frame", {
    Size = UDim2.new(1, -20, 0, 220),
    Position = UDim2.fromOffset(10, 95),
    BackgroundTransparency = 1
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Navigation)

-- CONTENT

local Content = Create("Frame", {
    Size = UDim2.new(1, -170, 1, -20),
    Position = UDim2.fromOffset(160, 10),
    BackgroundTransparency = 1
}, Main)

-- TOP BAR

local Topbar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 47),
    BackgroundTransparency = 1
}, Content)

local Search = Create("TextBox", {
    Size = UDim2.fromOffset(205, 32),
    Position = UDim2.fromOffset(5, 7),
    BackgroundColor3 = Theme.Card,
    PlaceholderText = "⌕  Search...",
    PlaceholderColor3 = Theme.Gray,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0
}, Topbar)

Corner(Search, 7)
Stroke(Search, 0.9)

local UserLabel = Create("TextLabel", {
    Size = UDim2.fromOffset(145, 32),
    Position = UDim2.new(1, -150, 0, 7),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right
}, Topbar)

-- PAGE TITLE

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, -10, 0, 30),
    Position = UDim2.fromOffset(5, 52),
    BackgroundTransparency = 1,
    Text = "Modules / Visuals",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageDescription = Create("TextLabel", {
    Size = UDim2.new(1, -10, 0, 20),
    Position = UDim2.fromOffset(5, 78),
    BackgroundTransparency = 1,
    Text = "Customize your Zelix experience.",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

-- MODULE CONTAINER

local ModuleContainer = Create("ScrollingFrame", {
    Size = UDim2.new(1, -175, 1, -135),
    Position = UDim2.fromOffset(5, 110),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.Gray,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, Content)

local Grid = Create("UIGridLayout", {
    CellSize = UDim2.new(0.5, -7, 0, 72),
    CellPadding = UDim2.fromOffset(10, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, ModuleContainer)

Grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ModuleContainer.CanvasSize = UDim2.fromOffset(0, Grid.AbsoluteContentSize.Y + 10)
end)

-- PREVIEW PANEL

local Preview = Create("Frame", {
    Size = UDim2.new(0, 160, 1, -135),
    Position = UDim2.new(1, -165, 0, 110),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Content)

Corner(Preview, 9)
Stroke(Preview, 0.9)

Create("TextLabel", {
    Size = UDim2.new(1, -15, 0, 28),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "PREVIEW",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left
}, Preview)

local Avatar = Create("ViewportFrame", {
    Size = UDim2.new(1, -15, 1, -75),
    Position = UDim2.fromOffset(7, 38),
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Ambient = Color3.fromRGB(180, 180, 180),
    LightColor = Theme.White,
    LightDirection = Vector3.new(-1, -1, -1)
}, Preview)

Corner(Avatar, 7)

local AvatarText = Create("TextLabel", {
    Size = UDim2.new(1, -10, 0, 25),
    Position = UDim2.new(0, 5, 1, -30),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 10
}, Preview)

task.spawn(function()
    local character = Player.Character or Player.CharacterAdded:Wait()
    local clone = character:Clone()

    for _, item in ipairs(clone:GetDescendants()) do
        if item:IsA("Script") or item:IsA("LocalScript") then
            item:Destroy()
        end
    end

    clone.Parent = Avatar

    local camera = Instance.new("Camera")
    camera.Parent = Avatar
    Avatar.CurrentCamera = camera

    local root = clone:FindFirstChild("HumanoidRootPart")

    if root then
        clone:PivotTo(CFrame.new(0, 0, 0))
        camera.CFrame = CFrame.lookAt(
            Vector3.new(0, 2, -7),
            Vector3.new(0, 2, 0)
        )
    end
end)

-- MODULES

local Modules = {
    Visuals = {
        {"✧", "Constellation", "Decorative visual settings"},
        {"◈", "Fog", "Customize the interface preview"},
        {"◉", "Custom Sky", "Visual customization"},
        {"✦", "Shaders", "Visual effects settings"},
        {"◎", "Auras", "Personalization options"},
        {"▣", "Back", "Background customization"},
        {"◇", "Bottom", "Additional visual settings"}
    },

    Misc = {
        {"⌘", "Animations", "Interface animations"},
        {"◈", "Particles", "Decorative particles"},
        {"✧", "Interface", "Interface customization"},
        {"◎", "Effects", "Additional effects"}
    },

    Settings = {
        {"⚙", "UI Animations", "Enable interface animations"},
        {"◐", "Dark Theme", "Black and white appearance"},
        {"⌕", "Search", "Module search settings"},
        {"◇", "Notifications", "Interface notifications"}
    }
}

local CurrentTab = "Visuals"
local ActiveModules = {}

local function CreateModule(data, order)
    local icon, name, description = unpack(data)

    local Card = Create("Frame", {
        Name = name,
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0,
        LayoutOrder = order
    }, ModuleContainer)

    Corner(Card, 8)
    Stroke(Card, 0.94)

    local Icon = Create("TextLabel", {
        Size = UDim2.fromOffset(25, 25),
        Position = UDim2.fromOffset(10, 9),
        BackgroundTransparency = 1,
        Text = icon,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 16
    }, Card)

    local Title = Create("TextLabel", {
        Size = UDim2.new(1, -100, 0, 20),
        Position = UDim2.fromOffset(38, 8),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Card)

    local Description = Create("TextLabel", {
        Size = UDim2.new(1, -15, 0, 28),
        Position = UDim2.fromOffset(10, 36),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, Card)

    local Toggle = Create("TextButton", {
        Size = UDim2.fromOffset(32, 17),
        Position = UDim2.new(1, -43, 0, 12),
        BackgroundColor3 = Theme.DarkGray,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0
    }, Card)

    Corner(Toggle, 20)

    local Circle = Create("Frame", {
        Size = UDim2.fromOffset(11, 11),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0
    }, Toggle)

    Corner(Circle, 20)

    local More = Create("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.new(1, -68, 0, 9),
        BackgroundTransparency = 1,
        Text = "⋮",
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        AutoButtonColor = false
    }, Card)

    ActiveModules[name] = false

    local function UpdateToggle(state)
        ActiveModules[name] = state

        Tween(Toggle, {
            BackgroundColor3 = state and Theme.White or Theme.DarkGray
        })

        Tween(Circle, {
            Position = state
                and UDim2.new(1, -14, 0, 3)
                or UDim2.fromOffset(3, 3),
            BackgroundColor3 = state and Theme.Black or Theme.White
        })

        Tween(Card, {
            BackgroundColor3 = state and Theme.Hover or Theme.Card
        })
    end

    Toggle.MouseButton1Click:Connect(function()
        UpdateToggle(not ActiveModules[name])
    end)

    More.MouseButton1Click:Connect(function()
        Tween(Card, {BackgroundColor3 = Theme.Hover})
        task.wait(0.15)
        Tween(Card, {BackgroundColor3 = ActiveModules[name] and Theme.Hover or Theme.Card})
    end)

    Card.MouseEnter:Connect(function()
        Tween(Card, {BackgroundColor3 = Theme.Hover})
    end)

    Card.MouseLeave:Connect(function()
        Tween(Card, {
            BackgroundColor3 = ActiveModules[name] and Theme.Hover or Theme.Card
        })
    end)

    return Card
end

-- NAVIGATION

local function ClearModules()
    for _, child in ipairs(ModuleContainer:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
end

local function LoadTab(tab)
    CurrentTab = tab

    PageTitle.Text = "Modules / " .. tab
    PageDescription.Text = "Customize your Zelix experience."

    ClearModules()

    for index, moduleData in ipairs(Modules[tab]) do
        CreateModule(moduleData, index)
    end

    Search.Text = ""
end

local function CreateNavButton(name, icon, order)
    local Button = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = Theme.Sidebar,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = order
    }, Navigation)

    Corner(Button, 6)

    local Icon = Create("TextLabel", {
        Size = UDim2.fromOffset(25, 34),
        Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1,
        Text = icon,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamBold,
        TextSize = 14
    }, Button)

    local Label = Create("TextLabel", {
        Size = UDim2.new(1, -42, 1, 0),
        Position = UDim2.fromOffset(38, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Button)

    Button.MouseButton1Click:Connect(function()
        LoadTab(name)

        for _, child in ipairs(Navigation:GetChildren()) do
            if child:IsA("TextButton") then
                Tween(child, {BackgroundColor3 = Theme.Sidebar})
                for _, element in ipairs(child:GetChildren()) do
                    if element:IsA("TextLabel") then
                        Tween(element, {TextColor3 = Theme.Gray})
                    end
                end
            end
        end

        Tween(Button, {BackgroundColor3 = Theme.Hover})
        Tween(Icon, {TextColor3 = Theme.White})
        Tween(Label, {TextColor3 = Theme.White})
    end)

    return Button
end

CreateNavButton("Visuals", "✧", 1)
CreateNavButton("Misc", "◈", 2)
CreateNavButton("Settings", "⚙", 3)

-- SEARCH

Search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(Search.Text)

    for _, card in ipairs(ModuleContainer:GetChildren()) do
        if card:IsA("Frame") then
            card.Visible = string.find(
                string.lower(card.Name),
                query,
                1,
                true
            ) ~= nil
        end
    end
end)

-- BOTTOM SIDEBAR

Create("Frame", {
    Size = UDim2.new(1, -20, 0, 1),
    Position = UDim2.new(0, 10, 1, -55),
    BackgroundColor3 = Theme.DarkGray,
    BackgroundTransparency = 0.65,
    BorderSizePixel = 0
}, Sidebar)

Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 35),
    Position = UDim2.new(0, 10, 1, -45),
    BackgroundTransparency = 1,
    Text = "ZELIX CLIENT\nBlack & White Edition",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

-- CLOSE BUTTON

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(25, 25),
    Position = UDim2.new(1, -30, 0, 5),
    BackgroundColor3 = Theme.Card,
    Text = "×",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    AutoButtonColor = false
}, Topbar)

Corner(Close, 6)

Close.MouseButton1Click:Connect(function()
    Tween(Main, {
        Size = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 1
    }, 0.2)

    task.wait(0.25)
    GUI:Destroy()
end)

-- OPEN / CLOSE WITH RIGHT SHIFT

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

-- INITIALIZE

LoadTab("Visuals")

Main.Size = UDim2.fromOffset(0, 0)

Tween(Main, {
    Size = UDim2.fromOffset(790, 455)
}, 0.4)
