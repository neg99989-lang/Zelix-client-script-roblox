
--========================================================
-- ZELIX CLIENT v1.5
-- BLACK & WHITE EDITION
-- FULL GUI + ANIMATED NETWORK BACKGROUND
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CLEANUP

local Old = PlayerGui:FindFirstChild("Zelix")
if Old then Old:Destroy() end

-- THEME

local Theme = {
    Background = Color3.fromRGB(9,9,9),
    Sidebar = Color3.fromRGB(14,14,14),
    Card = Color3.fromRGB(23,23,23),
    Hover = Color3.fromRGB(39,39,39),
    White = Color3.fromRGB(245,245,245),
    Gray = Color3.fromRGB(135,135,135),
    Border = Color3.fromRGB(45,45,45)
}

-- ICONS

local Icons = {
    Combat = "rbxassetid://4391741881",
    Visual = "rbxassetid://13321848320",
    Player = "rbxassetid://7992557358",
    World = "rbxassetid://11395780588",
    Settings = "rbxassetid://9405931578"
}

-- HELPERS

local function New(class,props,parent)
    local obj = Instance.new(class)

    for k,v in pairs(props) do
        obj[k] = v
    end

    obj.Parent = parent
    return obj
end

local function Round(obj,radius)
    New("UICorner",{
        CornerRadius = UDim.new(0,radius)
    },obj)
end

local function Tween(obj,props,duration)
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

--========================================================
-- SCREEN GUI
--========================================================

local GUI = New("ScreenGui",{
    Name = "Zelix",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Global
},PlayerGui)

--========================================================
-- MAIN WINDOW
--========================================================

local Main = New("Frame",{
    Name = "Main",
    Size = UDim2.fromOffset(650,390),
    Position = UDim2.new(0.5,-325,0.5,-195),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 1
},GUI)

Round(Main,18)

New("UIStroke",{
    Color = Theme.Border,
    Transparency = 0.3,
    Thickness = 1
},Main)

local UIScale = New("UIScale",{
    Scale = 1
},Main)

local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local size = camera.ViewportSize

    UIScale.Scale = math.min(
        1,
        size.X/680,
        size.Y/420
    )
end

UpdateScale()

--========================================================
-- ANIMATED NETWORK BACKGROUND
--========================================================

local Network = {}

Network.Enabled = false
Network.PointCount = 38
Network.MaxDegree = 3
Network.MaxDistance = 165
Network.UpdateRate = 1/30
Network.SpeedMin = 12
Network.SpeedMax = 25
Network.PointSize = 4
Network.GlowSize = 13
Network.LineTransparency = 0.72

local Canvas = New("Frame",{
    Name = "NetworkBackground",
    Size = UDim2.fromScale(1,1),
    Position = UDim2.fromScale(0,0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
    ZIndex = 2
},Main)

local Particles = {}
local Lines = {}

local accumulator = 0
local initialized = false

local function RandomPosition()
    local size = Canvas.AbsoluteSize

    return Vector2.new(
        math.random(10,math.max(11,size.X-10)),
        math.random(10,math.max(11,size.Y-10))
    )
end

-- CREATE PARTICLE

local function CreateParticle(index)

    local container = New("Frame",{
        Name = "Particle_"..index,
        Size = UDim2.fromOffset(
            Network.GlowSize,
            Network.GlowSize
        ),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4
    },Canvas)

    local glow = New("Frame",{
        Name = "Glow",
        Size = UDim2.fromScale(1,1),
        BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.88,
        BorderSizePixel = 0,
        ZIndex = 4
    },container)

    Round(glow,100)

    local dot = New("Frame",{
        Name = "Dot",
        Size = UDim2.fromOffset(
            Network.PointSize,
            Network.PointSize
        ),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale(0.5,0.5),
        BackgroundColor3 = Theme.White,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ZIndex = 5
    },container)

    Round(dot,100)

    return {
        Object = container,
        Position = Vector2.zero,
        Target = Vector2.zero,
        Speed = math.random(
            Network.SpeedMin,
            Network.SpeedMax
        ),
        Degree = 0
    }
end

-- CREATE LINE

local function CreateLine(index)

    return New("Frame",{
        Name = "Connection_"..index,
        AnchorPoint = Vector2.new(0,0.5),
        Position = UDim2.fromOffset(0,0),
        Size = UDim2.fromOffset(0,1),
        BackgroundColor3 = Theme.White,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 3
    },Canvas)
end

-- INITIALIZE

local function InitializeNetwork()

    for _,particle in ipairs(Particles) do
        particle.Object:Destroy()
    end

    for _,line in ipairs(Lines) do
        line.Object:Destroy()
    end

    table.clear(Particles)
    table.clear(Lines)

    for i = 1,Network.PointCount do

        local particle = CreateParticle(i)

        particle.Position = RandomPosition()
        particle.Target = RandomPosition()

        particle.Object.Position = UDim2.fromOffset(
            particle.Position.X-Network.GlowSize/2,
            particle.Position.Y-Network.GlowSize/2
        )

        Particles[i] = particle
    end

    -- Preallocate lines.

    for i = 1,Network.PointCount*Network.MaxDegree do

        Lines[i] = {
            Object = CreateLine(i),
            A = nil,
            B = nil
        }

    end

    initialized = true
end

-- DISTANCE

local function GetDistance(a,b)
    return (a.Position-b.Position).Magnitude
end

-- BUILD CONNECTIONS

local function BuildConnections()

    for _,particle in ipairs(Particles) do
        particle.Degree = 0
    end

    local candidates = {}

    for i = 1,#Particles do

        for j = i+1,#Particles do

            local distance = GetDistance(
                Particles[i],
                Particles[j]
            )

            if distance <= Network.MaxDistance then

                candidates[#candidates+1] = {
                    A = i,
                    B = j,
                    Distance = distance
                }

            end
        end
    end

    table.sort(candidates,function(a,b)
        return a.Distance < b.Distance
    end)

    local selected = {}

    for _,candidate in ipairs(candidates) do

        local a = Particles[candidate.A]
        local b = Particles[candidate.B]

        if a.Degree < Network.MaxDegree
        and b.Degree < Network.MaxDegree then

            a.Degree += 1
            b.Degree += 1

            selected[#selected+1] = candidate

            if #selected >= Network.PointCount*1.3 then
                break
            end
        end
    end

    for i,edge in ipairs(Lines) do

        local candidate = selected[i]

        if candidate then

            edge.A = candidate.A
            edge.B = candidate.B

        else

            edge.A = nil
            edge.B = nil

            edge.Object.Visible = false

        end
    end
end

-- DRAW LINES

local function DrawConnections()

    for _,edge in ipairs(Lines) do

        if edge.A and edge.B then

            local a = Particles[edge.A].Position
            local b = Particles[edge.B].Position

            local delta = b-a
            local distance = delta.Magnitude

            if distance > 1 then

                local alpha = 1-math.clamp(
                    distance/Network.MaxDistance,
                    0,
                    1
                )

                local line = edge.Object

                line.Visible = true

                line.Position = UDim2.fromOffset(
                    a.X,
                    a.Y
                )

                line.Size = UDim2.fromOffset(
                    distance,
                    1
                )

                line.Rotation = math.deg(
                    math.atan2(delta.Y,delta.X)
                )

                line.BackgroundTransparency =
                    1-alpha*(1-Network.LineTransparency)

            else

                edge.Object.Visible = false

            end

        end
    end
end

-- MOVE PARTICLES

local function MoveParticles(dt)

    local size = Canvas.AbsoluteSize

    for _,particle in ipairs(Particles) do

        local delta = particle.Target-particle.Position
        local distance = delta.Magnitude

        if distance < 8 then

            particle.Target = RandomPosition()

            particle.Speed = math.random(
                Network.SpeedMin,
                Network.SpeedMax
            )

        else

            local movement = math.min(
                distance,
                particle.Speed*dt
            )

            particle.Position += delta.Unit*movement

        end

        particle.Position = Vector2.new(
            math.clamp(particle.Position.X,5,size.X-5),
            math.clamp(particle.Position.Y,5,size.Y-5)
        )

        particle.Object.Position = UDim2.fromOffset(
            particle.Position.X-Network.GlowSize/2,
            particle.Position.Y-Network.GlowSize/2
        )

    end
end

-- UPDATE

local function UpdateNetwork(dt)

    if not Network.Enabled then return end

    if not initialized then
        InitializeNetwork()
    end

    MoveParticles(dt)
    BuildConnections()
    DrawConnections()
end

-- RENDER LOOP

local NetworkConnection = RunService.RenderStepped:Connect(function(dt)

    if not Network.Enabled then return end

    accumulator += dt

    if accumulator >= Network.UpdateRate then

        local elapsed = accumulator
        accumulator = 0

        UpdateNetwork(elapsed)

    end

end)

-- NETWORK CONTROL

local function SetNetworkBackground(state)

    Network.Enabled = state

    if state then

        Canvas.Visible = true

        InitializeNetwork()

        for _,particle in ipairs(Particles) do

            particle.Object.Visible = true
            particle.Object.Size = UDim2.fromOffset(0,0)

            Tween(particle.Object,{
                Size = UDim2.fromOffset(
                    Network.GlowSize,
                    Network.GlowSize
                )
            },0.35)

        end

    else

        for _,line in ipairs(Lines) do
            line.Object.Visible = false
        end

        for _,particle in ipairs(Particles) do
            particle.Object.Visible = false
        end

        Canvas.Visible = false
        initialized = false

    end
end

--========================================================
-- SIDEBAR
--========================================================

local Sidebar = New("Frame",{
    Name = "Sidebar",
    Size = UDim2.new(0,140,1,0),
    BackgroundColor3 = Theme.Sidebar,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ZIndex = 10
},Main)

Round(Sidebar,18)

New("Frame",{
    Size = UDim2.new(0,18,1,0),
    Position = UDim2.new(1,-18,0,0),
    BackgroundColor3 = Theme.Sidebar,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
    ZIndex = 10
},Sidebar)

-- LOGO

New("TextLabel",{
    Size = UDim2.new(1,-20,0,35),
    Position = UDim2.fromOffset(15,15),
    BackgroundTransparency = 1,
    Text = "ZELIX",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 11
},Sidebar)

New("TextLabel",{
    Size = UDim2.new(1,-20,0,17),
    Position = UDim2.fromOffset(16,47),
    BackgroundTransparency = 1,
    Text = "CLIENT  •  V1.5",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 11
},Sidebar)

--========================================================
-- NAVIGATION
--========================================================

local Navigation = New("Frame",{
    Size = UDim2.new(1,-18,0,250),
    Position = UDim2.fromOffset(9,95),
    BackgroundTransparency = 1,
    ZIndex = 11
},Sidebar)

New("UIListLayout",{
    Padding = UDim.new(0,8),
    SortOrder = Enum.SortOrder.LayoutOrder
},Navigation)

--========================================================
-- CONTENT
--========================================================

local Content = New("Frame",{
    Name = "Content",
    Size = UDim2.new(1,-155,1,-15),
    Position = UDim2.fromOffset(150,8),
    BackgroundTransparency = 1,
    ZIndex = 10
},Main)

-- SEARCH

local Search = New("TextBox",{
    Size = UDim2.fromOffset(215,34),
    Position = UDim2.fromOffset(5,5),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.08,
    PlaceholderText = "Search...",
    PlaceholderColor3 = Theme.Gray,
    Text = "",
    TextColor3 = Theme.White,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false,
    BorderSizePixel = 0,
    ZIndex = 12
},Content)

Round(Search,11)

-- USER

New("TextLabel",{
    Size = UDim2.fromOffset(100,30),
    Position = UDim2.new(1,-145,0,7),
    BackgroundTransparency = 1,
    Text = Player.DisplayName,
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 12
},Content)

--========================================================
-- TOP BUTTONS
--========================================================

local function CreateTopButton(name,symbol,position)

    local button = New("TextButton",{
        Name = name,
        Size = UDim2.fromOffset(32,32),
        Position = position,
        BackgroundColor3 = Theme.Card,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 13
    },Content)

    Round(button,11)

    New("TextLabel",{
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        Text = symbol,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Active = false,
        ZIndex = 14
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

--========================================================
-- PAGE HEADER
--========================================================

local PageTitle = New("TextLabel",{
    Size = UDim2.new(1,-10,0,30),
    Position = UDim2.fromOffset(5,65),
    BackgroundTransparency = 1,
    Text = "Combat",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12
},Content)

local PageDescription = New("TextLabel",{
    Size = UDim2.new(1,-10,0,20),
    Position = UDim2.fromOffset(5,95),
    BackgroundTransparency = 1,
    Text = "Zelix Client / Combat",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 12
},Content)

--========================================================
-- MODULE AREA
--========================================================

local ModuleArea = New("Frame",{
    Name = "ModuleArea",
    Size = UDim2.new(1,-10,1,-135),
    Position = UDim2.fromOffset(5,125),
    BackgroundColor3 = Theme.Card,
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 11
},Content)

Round(ModuleArea,14)

New("UIStroke",{
    Color = Theme.Border,
    Transparency = 0.8,
    Thickness = 1
},ModuleArea)

--========================================================
-- SETTINGS
--========================================================

local SettingsCard = New("Frame",{
    Name = "BackgroundAnimation",
    Size = UDim2.new(1,-20,0,76),
    Position = UDim2.fromOffset(10,12),
    BackgroundColor3 = Theme.Card,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 13
},ModuleArea)

Round(SettingsCard,12)

New("UIStroke",{
    Color = Theme.Border,
    Transparency = 0.65,
    Thickness = 1
},SettingsCard)

New("TextLabel",{
    Size = UDim2.new(1,-100,0,24),
    Position = UDim2.fromOffset(13,9),
    BackgroundTransparency = 1,
    Text = "Background Animation",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14
},SettingsCard)

New("TextLabel",{
    Size = UDim2.new(1,-100,0,25),
    Position = UDim2.fromOffset(13,37),
    BackgroundTransparency = 1,
    Text = "Animated network particles and lines",
    TextColor3 = Theme.Gray,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14
},SettingsCard)

-- TOGGLE

local Toggle = New("TextButton",{
    Name = "BackgroundToggle",
    Size = UDim2.fromOffset(43,23),
    Position = UDim2.new(1,-56,0.5,-11),
    BackgroundColor3 = Theme.Hover,
    Text = "",
    AutoButtonColor = false,
    BorderSizePixel = 0,
    ZIndex = 14
},SettingsCard)

Round(Toggle,20)

local ToggleCircle = New("Frame",{
    Size = UDim2.fromOffset(17,17),
    Position = UDim2.fromOffset(3,3),
    BackgroundColor3 = Theme.White,
    BorderSizePixel = 0,
    ZIndex = 15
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

    SetNetworkBackground(animationEnabled)

end)

--========================================================
-- TABS
--========================================================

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
            BackgroundColor3 = selected
                and Theme.Hover
                or Theme.Sidebar
        },0.2)

        local label = button:FindFirstChild("Label")
        local icon = button:FindFirstChild("Icon")

        if label then
            Tween(label,{
                TextColor3 = selected
                    and Theme.White
                    or Theme.Gray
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

    local Button = New("TextButton",{
        Name = tab.Name,
        Size = UDim2.new(1,0,0,43),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = 0.1,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = index,
        ZIndex = 12
    },Navigation)

    Round(Button,12)

    local Icon = New("ImageLabel",{
        Name = "Icon",
        Size = UDim2.fromOffset(23,23),
        Position = UDim2.new(0,12,0.5,-11),
        BackgroundTransparency = 1,
        Image = tab.Image,
        ImageColor3 = Theme.White,
        ImageTransparency = 0.25,
        ScaleType = Enum.ScaleType.Fit,
        ZIndex = 13
    },Button)

    local Label = New("TextLabel",{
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
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13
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

        Tween(Button,{
            Size = UDim2.new(1,0,0,45)
        },0.15)

    end)

    Button.MouseLeave:Connect(function()

        if SelectedTab ~= tab.Name then
            Tween(Button,{
                BackgroundColor3 = Theme.Sidebar
            },0.15)
        end

        Tween(Button,{
            Size = UDim2.new(1,0,0,43)
        },0.15)

    end)

end

--========================================================
-- MINI WINDOW
--========================================================

local Mini = New("TextButton",{
    Name = "ZelixMini",
    Size = UDim2.fromOffset(55,55),
    Position = UDim2.new(0,20,0.5,-27),
    BackgroundColor3 = Theme.Background,
    Text = "",
    AutoButtonColor = false,
    Visible = false,
    BorderSizePixel = 0,
    ZIndex = 20
},GUI)

Round(Mini,18)

New("UIStroke",{
    Color = Theme.Border,
    Thickness = 1,
    Transparency = 0.2
},Mini)

New("TextLabel",{
    Size = UDim2.fromScale(1,1),
    BackgroundTransparency = 1,
    Text = "Z",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 25,
    Active = false,
    ZIndex = 21
},Mini)

--========================================================
-- MINI DRAGGING
--========================================================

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

--========================================================
-- MINIMIZE
--========================================================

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

--========================================================
-- CLOSE
--========================================================

Close.MouseButton1Click:Connect(function()

    Network.Enabled = false

    if NetworkConnection then
        NetworkConnection:Disconnect()
    end

    Tween(Main,{
        Size = UDim2.fromOffset(0,0)
    },0.2)

    task.wait(0.2)

    GUI:Destroy()

end)

--========================================================
-- SEARCH
--========================================================

Search:GetPropertyChangedSignal("Text"):Connect(function()
    -- Search functionality will be added later.
end)

--========================================================
-- INITIALIZATION
--========================================================

SelectTab("Combat")

Main.Size = UDim2.fromOffset(0,0)

Tween(Main,{
    Size = UDim2.fromOffset(650,390)
},0.35)

-- END ZELIX v1.5
