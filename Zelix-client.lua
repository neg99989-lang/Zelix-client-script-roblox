local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local PALETTE = {
	Bg = Color3.fromRGB(8, 8, 8),
	Sidebar = Color3.fromRGB(16, 16, 16),
	Card = Color3.fromRGB(24, 24, 24),
	CardHover = Color3.fromRGB(34, 34, 34),
	Active = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(242, 242, 242),
	Muted = Color3.fromRGB(133, 133, 133),
	Border = Color3.fromRGB(255, 255, 255),
	Off = Color3.fromRGB(45, 45, 45),
	Dark = Color3.fromRGB(8, 8, 8),
}

local CATEGORIES = {
	{ Name = "Combat", Icon = "⚔", Modules = {
		{ Name = "Module 01", Desc = "Slot 01", Enabled = false },
		{ Name = "Module 02", Desc = "Slot 02", Enabled = false },
		{ Name = "Module 03", Desc = "Slot 03", Enabled = false },
		{ Name = "Module 04", Desc = "Slot 04", Enabled = false },
	}},
	{ Name = "Visuals", Icon = "◈", Modules = {
		{ Name = "Module 01", Desc = "Slot 01", Enabled = false },
		{ Name = "Module 02", Desc = "Slot 02", Enabled = false },
		{ Name = "Module 03", Desc = "Slot 03", Enabled = false },
	}},
	{ Name = "Movement", Icon = "⟫", Modules = {
		{ Name = "Module 01", Desc = "Slot 01", Enabled = false },
		{ Name = "Module 02", Desc = "Slot 02", Enabled = false },
	}},
	{ Name = "Player", Icon = "◉", Modules = {
		{ Name = "Module 01", Desc = "Slot 01", Enabled = false },
		{ Name = "Module 02", Desc = "Slot 02", Enabled = false },
	}},
	{ Name = "Misc", Icon = "❖", Modules = {
		{ Name = "Module 01", Desc = "Slot 01", Enabled = false },
	}},
	{ Name = "Settings", Icon = "⚙", Modules = {
		{ Name = "Animations", Desc = "Smooth UI transitions", Enabled = true },
		{ Name = "Compact Mode", Desc = "Mobile spacing", Enabled = false },
	}},
}

local function getRoot()
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then
		local test = pcall(function()
			local p = Instance.new("Frame")
			p.Parent = core
			p:Destroy()
		end)
		if test then return core end
	end
	return PlayerGui
end

local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function stroke(parent, transp)
	local s = Instance.new("UIStroke")
	s.Color = PALETTE.Border
	s.Transparency = transp or 0.86
	s.Thickness = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function tw(obj, t, props)
	local anim = TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	anim:Play()
	return anim
end

local root = getRoot()
local old = root:FindFirstChild("ZELIX_UI")
if old then old:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "ZELIX_UI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = root

-- Кнопка открытия (сдвинута ниже топбара Roblox)
local Pill = Instance.new("TextButton")
Pill.Size = UDim2.fromOffset(92, 34)
Pill.Position = UDim2.fromOffset(14, 56)
Pill.BackgroundColor3 = PALETTE.Sidebar
Pill.Text = "ZELIX"
Pill.TextColor3 = PALETTE.Active
Pill.Font = Enum.Font.GothamBold
Pill.TextSize = 13
Pill.ZIndex = 20
Pill.Parent = Gui
corner(Pill, 9)
stroke(Pill, 0.82)

-- Главное окно
local Main = Instance.new("Frame")
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.54)
Main.Size = UDim2.fromOffset(760, 420)
Main.BackgroundColor3 = PALETTE.Bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.ZIndex = 10
Main.Parent = Gui
corner(Main, 14)
stroke(Main, 0.85)

local MainScale = Instance.new("UIScale")
MainScale.Scale = 1
MainScale.Parent = Main

local function fitViewport()
	local cam = workspace.CurrentCamera
	local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local w = math.clamp(vp.X * 0.86, 360, 860)
	local h = math.clamp(vp.Y * 0.76, 250, 480)
	Main.Size = UDim2.fromOffset(w, h)
	MainScale.Scale = vp.X < 680 and 0.9 or 1
end
fitViewport()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitViewport)
end

-- Верхняя панель (drag)
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 40)
Top.BackgroundColor3 = PALETTE.Sidebar
Top.BorderSizePixel = 0
Top.ZIndex = 12
Top.Parent = Main

local TopTitle = Instance.new("TextLabel")
TopTitle.Position = UDim2.fromOffset(14, 0)
TopTitle.Size = UDim2.new(0.5, 0, 1, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = "ZELIX  ·  v1.0"
TopTitle.TextColor3 = PALETTE.Active
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 13
TopTitle.ZIndex = 13
TopTitle.Parent = Top

local Close = Instance.new("TextButton")
Close.AnchorPoint = Vector2.new(1, 0.5)
Close.Position = UDim2.new(1, -10, 0.5, 0)
Close.Size = UDim2.fromOffset(26, 26)
Close.BackgroundColor3 = PALETTE.Card
Close.Text = "×"
Close.TextColor3 = PALETTE.Active
Close.Font = Enum.Font.GothamBold
Close.TextSize = 16
Close.ZIndex = 14
Close.Parent = Top
corner(Close, 6)
stroke(Close, 0.82)

-- Drag (Touch + Mouse)
do
	local dragging, dragInput, startPos, startInput = false, nil, nil, nil
	Top.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragInput = inp
			startPos = Main.Position
			startInput = inp.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	Top.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			dragInput = inp
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and inp == dragInput then
			local d = inp.Position - startInput
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- Тело: 3 колонки через явные координаты (без сбоев UIListLayout)
local Body = Instance.new("Frame")
Body.Position = UDim2.fromOffset(0, 40)
Body.Size = UDim2.new(1, 0, 1, -40)
Body.BackgroundTransparency = 1
Body.ZIndex = 11
Body.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromScale(0, 0)
Sidebar.Size = UDim2.new(0.24, 0, 1, 0)
Sidebar.BackgroundColor3 = PALETTE.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 12
Sidebar.Parent = Body

local Center = Instance.new("Frame")
Center.Position = UDim2.new(0.24, 0, 0, 0)
Center.Size = UDim2.new(0.50, 0, 1, 0)
Center.BackgroundColor3 = PALETTE.Bg
Center.BorderSizePixel = 0
Center.ZIndex = 12
Center.Parent = Body

local Right = Instance.new("Frame")
Right.Position = UDim2.new(0.74, 0, 0, 0)
Right.Size = UDim2.new(0.26, 0, 1, 0)
Right.BackgroundColor3 = PALETTE.Sidebar
Right.BorderSizePixel = 0
Right.ZIndex = 12
Right.Parent = Body

-- Левая панель
local SideSearch = Instance.new("TextBox")
SideSearch.Position = UDim2.fromOffset(10, 10)
SideSearch.Size = UDim2.new(1, -20, 0, 30)
SideSearch.BackgroundColor3 = PALETTE.Card
SideSearch.PlaceholderText = "Search..."
SideSearch.PlaceholderColor3 = PALETTE.Muted
SideSearch.Text = ""
SideSearch.TextColor3 = PALETTE.Text
SideSearch.Font = Enum.Font.Gotham
SideSearch.TextSize = 12
SideSearch.ClearTextOnFocus = false
SideSearch.ZIndex = 13
SideSearch.Parent = Sidebar
corner(SideSearch, 7)
stroke(SideSearch, 0.88)

local CatScroll = Instance.new("ScrollingFrame")
CatScroll.Position = UDim2.fromOffset(10, 48)
CatScroll.Size = UDim2.new(1, -20, 1, -58)
CatScroll.BackgroundTransparency = 1
CatScroll.ScrollBarThickness = 2
CatScroll.CanvasSize = UDim2.fromOffset(0, 0)
CatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CatScroll.ZIndex = 13
CatScroll.Parent = Sidebar

local CatLayout = Instance.new("UIListLayout")
CatLayout.Padding = UDim.fromOffset(5)
CatLayout.Parent = CatScroll

-- Центр
local CenterTitle = Instance.new("TextLabel")
CenterTitle.Position = UDim2.fromOffset(12, 10)
CenterTitle.Size = UDim2.new(0.45, 0, 0, 30)
CenterTitle.BackgroundTransparency = 1
CenterTitle.Text = "Combat"
CenterTitle.TextColor3 = PALETTE.Active
CenterTitle.TextXAlignment = Enum.TextXAlignment.Left
CenterTitle.Font = Enum.Font.GothamBold
CenterTitle.TextSize = 15
CenterTitle.ZIndex = 13
CenterTitle.Parent = Center

local CenterSearch = Instance.new("TextBox")
CenterSearch.AnchorPoint = Vector2.new(1, 0)
CenterSearch.Position = UDim2.new(1, -12, 0, 10)
CenterSearch.Size = UDim2.new(0.5, -12, 0, 30)
CenterSearch.BackgroundColor3 = PALETTE.Card
CenterSearch.PlaceholderText = "Filter..."
CenterSearch.PlaceholderColor3 = PALETTE.Muted
CenterSearch.Text = ""
CenterSearch.TextColor3 = PALETTE.Text
CenterSearch.Font = Enum.Font.Gotham
CenterSearch.TextSize = 12
CenterSearch.ClearTextOnFocus = false
CenterSearch.ZIndex = 13
CenterSearch.Parent = Center
corner(CenterSearch, 7)
stroke(CenterSearch, 0.88)

local CardsScroll = Instance.new("ScrollingFrame")
CardsScroll.Position = UDim2.fromOffset(12, 48)
CardsScroll.Size = UDim2.new(1, -24, 1, -58)
CardsScroll.BackgroundTransparency = 1
CardsScroll.ScrollBarThickness = 3
CardsScroll.CanvasSize = UDim2.fromOffset(0, 0)
CardsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CardsScroll.ZIndex = 13
CardsScroll.Parent = Center

local Grid = Instance.new("UIGridLayout")
Grid.CellPadding = UDim2.fromOffset(8, 8)
Grid.Parent = CardsScroll

local function updateGrid()
	local w = math.max(CardsScroll.AbsoluteSize.X, 160)
	local cols = w >= 280 and 2 or 1
	local cw = math.floor((w - (cols - 1) * 8) / cols)
	Grid.CellSize = UDim2.fromOffset(cw, 96)
end
CardsScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGrid)
task.defer(updateGrid)

-- Правая панель
local PreviewBox = Instance.new("Frame")
PreviewBox.Position = UDim2.fromOffset(10, 10)
PreviewBox.Size = UDim2.new(1, -20, 1, -20)
PreviewBox.BackgroundColor3 = PALETTE.Card
PreviewBox.ZIndex = 13
PreviewBox.Parent = Right
corner(PreviewBox, 10)
stroke(PreviewBox, 0.88)

local PTitle = Instance.new("TextLabel")
PTitle.Position = UDim2.fromOffset(12, 12)
PTitle.Size = UDim2.new(1, -24, 0, 22)
PTitle.BackgroundTransparency = 1
PTitle.Text = "ZELIX Preview"
PTitle.TextColor3 = PALETTE.Active
PTitle.TextXAlignment = Enum.TextXAlignment.Left
PTitle.Font = Enum.Font.GothamBold
PTitle.TextSize = 14
PTitle.ZIndex = 14
PTitle.Parent = PreviewBox

local PDesc = Instance.new("TextLabel")
PDesc.Position = UDim2.fromOffset(12, 38)
PDesc.Size = UDim2.new(1, -24, 1, -50)
PDesc.BackgroundTransparency = 1
PDesc.Text = "Select any module card."
PDesc.TextColor3 = PALETTE.Muted
PDesc.TextWrapped = true
PDesc.TextXAlignment = Enum.TextXAlignment.Left
PDesc.TextYAlignment = Enum.TextYAlignment.Top
PDesc.Font = Enum.Font.Gotham
PDesc.TextSize = 12
PDesc.ZIndex = 14
PDesc.Parent = PreviewBox

local currentCat = 1
local catBtns = {}

local function renderModules(idx, filter)
	for _, ch in ipairs(CardsScroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	local cat = CATEGORIES[idx]
	CenterTitle.Text = cat.Name
	local q = string.lower(filter or "")

	for _, m in ipairs(cat.Modules) do
		if q == "" or string.find(string.lower(m.Name), q, 1, true) then
			local Card = Instance.new("Frame")
			Card.BackgroundColor3 = PALETTE.Card
			Card.ZIndex = 14
			Card.Parent = CardsScroll
			corner(Card, 10)
			local st = stroke(Card, 0.88)

			local sc = Instance.new("UIScale")
			sc.Parent = Card

			local NameLbl = Instance.new("TextLabel")
			NameLbl.Position = UDim2.fromOffset(10, 8)
			NameLbl.Size = UDim2.new(1, -40, 0, 20)
			NameLbl.BackgroundTransparency = 1
			NameLbl.Text = cat.Icon .. " " .. m.Name
			NameLbl.TextColor3 = PALETTE.Text
			NameLbl.TextXAlignment = Enum.TextXAlignment.Left
			NameLbl.Font = Enum.Font.GothamSemiBold
			NameLbl.TextSize = 12
			NameLbl.ZIndex = 15
			NameLbl.Parent = Card

			local More = Instance.new("TextButton")
			More.AnchorPoint = Vector2.new(1, 0)
			More.Position = UDim2.new(1, -8, 0, 8)
			More.Size = UDim2.fromOffset(24, 20)
			More.BackgroundTransparency = 1
			More.Text = "•••"
			More.TextColor3 = PALETTE.Muted
			More.Font = Enum.Font.GothamBold
			More.TextSize = 11
			More.ZIndex = 16
			More.Parent = Card

			local DescLbl = Instance.new("TextLabel")
			DescLbl.Position = UDim2.fromOffset(10, 30)
			DescLbl.Size = UDim2.new(1, -20, 0, 26)
			DescLbl.BackgroundTransparency = 1
			DescLbl.Text = m.Desc
			DescLbl.TextColor3 = PALETTE.Muted
			DescLbl.TextXAlignment = Enum.TextXAlignment.Left
			DescLbl.Font = Enum.Font.Gotham
			DescLbl.TextSize = 11
			DescLbl.ZIndex = 15
			DescLbl.Parent = Card

			local Track = Instance.new("TextButton")
			Track.AnchorPoint = Vector2.new(1, 1)
			Track.Position = UDim2.new(1, -10, 1, -10)
			Track.Size = UDim2.fromOffset(40, 22)
			Track.BackgroundColor3 = m.Enabled and PALETTE.Active or PALETTE.Off
			Track.Text = ""
			Track.ZIndex = 16
			Track.Parent = Card
			corner(Track, 11)

			local Knob = Instance.new("Frame")
			Knob.Size = UDim2.fromOffset(18, 18)
			Knob.Position = m.Enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
			Knob.BackgroundColor3 = m.Enabled and PALETTE.Dark or PALETTE.Muted
			Knob.ZIndex = 17
			Knob.Parent = Track
			corner(Knob, 9)

			local function syncPreview()
				PTitle.Text = m.Name
				PDesc.Text = string.format("Category: %s\nState: %s\n%s", cat.Name, m.Enabled and "ON" or "OFF", m.Desc)
			end

			Track.MouseButton1Click:Connect(function()
				m.Enabled = not m.Enabled
				tw(Track, 0.16, { BackgroundColor3 = m.Enabled and PALETTE.Active or PALETTE.Off })
				tw(Knob, 0.16, {
					Position = m.Enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
					BackgroundColor3 = m.Enabled and PALETTE.Dark or PALETTE.Muted,
				})
				syncPreview()
			end)

			More.MouseButton1Click:Connect(function()
				syncPreview()
				PDesc.Text = PDesc.Text .. "\nOptions: Placeholder"
			end)

			Card.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					tw(sc, 0.15, { Scale = 1.02 })
					tw(Card, 0.15, { BackgroundColor3 = PALETTE.CardHover })
					st.Transparency = 0.65
					syncPreview()
				end
			end)
			Card.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					tw(sc, 0.15, { Scale = 1 })
					tw(Card, 0.15, { BackgroundColor3 = PALETTE.Card })
					st.Transparency = 0.88
				end
			end)
		end
	end
end

local function selectCat(i)
	currentCat = i
	for idx, b in ipairs(catBtns) do
		local active = (idx == i)
		b.BackgroundColor3 = active and PALETTE.Active or PALETTE.Sidebar
		b.TextColor3 = active and PALETTE.Dark or PALETTE.Muted
	end
	renderModules(i, CenterSearch.Text)
end

for i, cat in ipairs(CATEGORIES) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 34)
	b.BackgroundColor3 = PALETTE.Sidebar
	b.Text = "  " .. cat.Icon .. "  " .. cat.Name
	b.TextColor3 = PALETTE.Muted
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Font = Enum.Font.GothamSemiBold
	b.TextSize = 12
	b.ZIndex = 14
	b.Parent = CatScroll
	corner(b, 8)
	b.MouseButton1Click:Connect(function() selectCat(i) end)
	catBtns[i] = b
end

SideSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SideSearch.Text)
	for i, cat in ipairs(CATEGORIES) do
		catBtns[i].Visible = (q == "" or string.find(string.lower(cat.Name), q, 1, true) ~= nil)
	end
end)

CenterSearch:GetPropertyChangedSignal("Text"):Connect(function()
	renderModules(currentCat, CenterSearch.Text)
end)

local open = true
local function setOpen(state)
	open = state
	if open then
		Main.Visible = true
		MainScale.Scale = 0.92
		tw(MainScale, 0.22, { Scale = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X < 680) and 0.9 or 1 })
	else
		local t = tw(MainScale, 0.18, { Scale = 0.92 })
		t.Completed:Connect(function()
			if not open then Main.Visible = false end
		end)
	end
end

Close.MouseButton1Click:Connect(function() setOpen(false) end)
Pill.MouseButton1Click:Connect(function() setOpen(not open) end)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not open)
	end
end)

selectCat(1)
