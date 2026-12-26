--!strict
-- ZELIX CLIENT (Luau) — 3-pane monochromatic GUI (Combat, Visuals, Movement, Player, Misc, Settings)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local THEME = {
	Bg = Color3.fromRGB(8, 8, 8),
	Sidebar = Color3.fromRGB(16, 16, 16),
	Card = Color3.fromRGB(24, 24, 24),
	CardHover = Color3.fromRGB(32, 32, 32),
	White = Color3.fromRGB(255, 255, 255),
	Text = Color3.fromRGB(244, 244, 244),
	Muted = Color3.fromRGB(133, 133, 133),
	Off = Color3.fromRGB(44, 44, 44),
	Ink = Color3.fromRGB(8, 8, 8),
}

local CATEGORIES = {
	{ Name = "Combat", Icon = "⚔", Slots = 4 },
	{ Name = "Visuals", Icon = "◈", Slots = 4 },
	{ Name = "Movement", Icon = "⟫", Slots = 3 },
	{ Name = "Player", Icon = "◉", Slots = 2 },
	{ Name = "Misc", Icon = "❖", Slots = 2 },
	{ Name = "Settings", Icon = "⚙", Slots = 2 },
}

local function resolveParent(): Instance
	local fn = (getgenv and getgenv().gethui) or rawget(_G, "gethui")
	if type(fn) == "function" then
		local ok, hui = pcall(fn)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end
	local okCore, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and core then
		local okTest = pcall(function()
			local probe = Instance.new("Folder")
			probe.Parent = core
			probe:Destroy()
		end)
		if okTest then
			return core
		end
	end
	return PlayerGui
end

local function round(inst: GuiObject, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
end

local function stroke(inst: GuiObject, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = THEME.White
	s.Transparency = transparency or 0.88
	s.Thickness = 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function tween(inst: Instance, duration: number, goal: { [string]: any })
	local t = TweenService:Create(
		inst,
		TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		goal
	)
	t:Play()
	return t
end

local parent = resolveParent()
local existing = parent:FindFirstChild("ZELIX_CLIENT")
if existing then
	existing:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "ZELIX_CLIENT"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 2147483647
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = parent

-- Floating toggle button (clear of Roblox topbar)
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.fromOffset(104, 38)
ToggleBtn.Position = UDim2.new(0, 16, 1, -56)
ToggleBtn.BackgroundColor3 = THEME.Sidebar
ToggleBtn.Text = "ZELIX"
ToggleBtn.TextColor3 = THEME.White
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 13
ToggleBtn.AutoButtonColor = false
ToggleBtn.ZIndex = 50
ToggleBtn.Parent = Gui
round(ToggleBtn, 10)
stroke(ToggleBtn, 0.82)

-- Main Window
local Win = Instance.new("Frame")
Win.Name = "MainWindow"
Win.AnchorPoint = Vector2.new(0.5, 0.5)
Win.Position = UDim2.fromScale(0.5, 0.52)
Win.Size = UDim2.fromScale(0.86, 0.74)
Win.BackgroundColor3 = THEME.Bg
Win.BorderSizePixel = 0
Win.ClipsDescendants = true
Win.ZIndex = 10
Win.Parent = Gui
round(Win, 16)
local winStroke = stroke(Win, 0.84)

local SizeLimit = Instance.new("UISizeConstraint")
SizeLimit.MinSize = Vector2.new(460, 260)
SizeLimit.MaxSize = Vector2.new(1040, 600)
SizeLimit.Parent = Win

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundColor3 = THEME.Sidebar
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 12
TopBar.Parent = Win

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = THEME.White
TopDivider.BackgroundTransparency = 0.92
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 13
TopDivider.Parent = TopBar

local TopTitle = Instance.new("TextLabel")
TopTitle.Position = UDim2.fromOffset(16, 0)
TopTitle.Size = UDim2.new(0.6, 0, 1, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = "ZELIX   /   v1.0"
TopTitle.TextColor3 = THEME.White
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 14
TopTitle.ZIndex = 13
TopTitle.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -12, 0.5, 0)
CloseBtn.Size = UDim2.fromOffset(30, 30)
CloseBtn.BackgroundColor3 = THEME.Card
CloseBtn.Text = "×"
CloseBtn.TextColor3 = THEME.White
CloseBtn.Font = Enum.Font.GothamMedium
CloseBtn.TextSize = 18
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 14
CloseBtn.Parent = TopBar
round(CloseBtn, 8)
stroke(CloseBtn, 0.84)

-- Drag (Touch + Mouse)
do
	local dragging = false
	local activeInput: InputObject? = nil
	local dragStart = Vector2.zero
	local startPos = Win.Position

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeInput = input
			dragStart = input.Position
			startPos = Win.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput then
			local delta = input.Position - dragStart
			Win.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Body (3 Columns)
local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, 0, 1, -44)
Body.Position = UDim2.fromOffset(0, 44)
Body.BackgroundTransparency = 1
Body.ZIndex = 11
Body.Parent = Win

local LeftPane = Instance.new("Frame")
LeftPane.Size = UDim2.new(0.24, 0, 1, 0)
LeftPane.BackgroundColor3 = THEME.Sidebar
LeftPane.BorderSizePixel = 0
LeftPane.ZIndex = 12
LeftPane.Parent = Body

local CenterPane = Instance.new("Frame")
CenterPane.Position = UDim2.fromScale(0.24, 0)
CenterPane.Size = UDim2.new(0.50, 0, 1, 0)
CenterPane.BackgroundColor3 = THEME.Bg
CenterPane.BorderSizePixel = 0
CenterPane.ZIndex = 12
CenterPane.Parent = Body

local RightPane = Instance.new("Frame")
RightPane.Position = UDim2.fromScale(0.74, 0)
RightPane.Size = UDim2.new(0.26, 0, 1, 0)
RightPane.BackgroundColor3 = THEME.Sidebar
RightPane.BorderSizePixel = 0
RightPane.ZIndex = 12
RightPane.Parent = Body

-- Hairline column separators
local Sep1 = Instance.new("Frame")
Sep1.Size = UDim2.new(0, 1, 1, 0)
Sep1.Position = UDim2.fromScale(0.24, 0)
Sep1.BackgroundColor3 = THEME.White
Sep1.BackgroundTransparency = 0.93
Sep1.BorderSizePixel = 0
Sep1.ZIndex = 15
Sep1.Parent = Body

local Sep2 = Instance.new("Frame")
Sep2.Size = UDim2.new(0, 1, 1, 0)
Sep2.Position = UDim2.fromScale(0.74, 0)
Sep2.BackgroundColor3 = THEME.White
Sep2.BackgroundTransparency = 0.93
Sep2.BorderSizePixel = 0
Sep2.ZIndex = 15
Sep2.Parent = Body

-- Left Sidebar Controls
local SideSearch = Instance.new("TextBox")
SideSearch.Position = UDim2.fromOffset(12, 12)
SideSearch.Size = UDim2.new(1, -24, 0, 34)
SideSearch.BackgroundColor3 = THEME.Card
SideSearch.PlaceholderText = "Search tabs..."
SideSearch.PlaceholderColor3 = THEME.Muted
SideSearch.Text = ""
SideSearch.TextColor3 = THEME.Text
SideSearch.Font = Enum.Font.Gotham
SideSearch.TextSize = 12
SideSearch.ClearTextOnFocus = false
SideSearch.ZIndex = 13
SideSearch.Parent = LeftPane
round(SideSearch, 9)
stroke(SideSearch, 0.88)

local NavScroll = Instance.new("ScrollingFrame")
NavScroll.Position = UDim2.fromOffset(12, 56)
NavScroll.Size = UDim2.new(1, -24, 1, -68)
NavScroll.BackgroundTransparency = 1
NavScroll.ScrollBarThickness = 2
NavScroll.ScrollBarImageColor3 = THEME.White
NavScroll.CanvasSize = UDim2.fromOffset(0, #CATEGORIES * 44)
NavScroll.ZIndex = 13
NavScroll.Parent = LeftPane

-- Center Controls
local CenterTitle = Instance.new("TextLabel")
CenterTitle.Position = UDim2.fromOffset(14, 12)
CenterTitle.Size = UDim2.new(0.45, 0, 0, 34)
CenterTitle.BackgroundTransparency = 1
CenterTitle.Text = "Combat"
CenterTitle.TextColor3 = THEME.White
CenterTitle.TextXAlignment = Enum.TextXAlignment.Left
CenterTitle.Font = Enum.Font.GothamBold
CenterTitle.TextSize = 16
CenterTitle.ZIndex = 13
CenterTitle.Parent = CenterPane

local CenterFilter = Instance.new("TextBox")
CenterFilter.AnchorPoint = Vector2.new(1, 0)
CenterFilter.Position = UDim2.new(1, -14, 0, 12)
CenterFilter.Size = UDim2.new(0.5, -14, 0, 34)
CenterFilter.BackgroundColor3 = THEME.Card
CenterFilter.PlaceholderText = "Filter slots..."
CenterFilter.PlaceholderColor3 = THEME.Muted
CenterFilter.Text = ""
CenterFilter.TextColor3 = THEME.Text
CenterFilter.Font = Enum.Font.Gotham
CenterFilter.TextSize = 12
CenterFilter.ClearTextOnFocus = false
CenterFilter.ZIndex = 13
CenterFilter.Parent = CenterPane
round(CenterFilter, 9)
stroke(CenterFilter, 0.88)

local CardsScroll = Instance.new("ScrollingFrame")
CardsScroll.Position = UDim2.fromOffset(14, 56)
CardsScroll.Size = UDim2.new(1, -28, 1, -68)
CardsScroll.BackgroundTransparency = 1
CardsScroll.ScrollBarThickness = 3
CardsScroll.ScrollBarImageColor3 = THEME.White
CardsScroll.CanvasSize = UDim2.fromOffset(0, 300)
CardsScroll.ZIndex = 13
CardsScroll.Parent = CenterPane

-- Right Preview Panel
local PreviewCard = Instance.new("Frame")
PreviewCard.Position = UDim2.fromOffset(12, 12)
PreviewCard.Size = UDim2.new(1, -24, 1, -24)
PreviewCard.BackgroundColor3 = THEME.Card
PreviewCard.BorderSizePixel = 0
PreviewCard.ZIndex = 13
PreviewCard.Parent = RightPane
round(PreviewCard, 12)
stroke(PreviewCard, 0.88)

local PreviewTag = Instance.new("TextLabel")
PreviewTag.Position = UDim2.fromOffset(14, 14)
PreviewTag.Size = UDim2.new(1, -28, 0, 18)
PreviewTag.BackgroundTransparency = 1
PreviewTag.Text = "PREVIEW"
PreviewTag.TextColor3 = THEME.Muted
PreviewTag.TextXAlignment = Enum.TextXAlignment.Left
PreviewTag.Font = Enum.Font.GothamBold
PreviewTag.TextSize = 10
PreviewTag.ZIndex = 14
PreviewTag.Parent = PreviewCard

local PreviewTitle = Instance.new("TextLabel")
PreviewTitle.Position = UDim2.fromOffset(14, 34)
PreviewTitle.Size = UDim2.new(1, -28, 0, 26)
PreviewTitle.BackgroundTransparency = 1
PreviewTitle.Text = "ZELIX Slot"
PreviewTitle.TextColor3 = THEME.White
PreviewTitle.TextXAlignment = Enum.TextXAlignment.Left
PreviewTitle.Font = Enum.Font.GothamBold
PreviewTitle.TextSize = 16
PreviewTitle.ZIndex = 14
PreviewTitle.Parent = PreviewCard

local PreviewLine = Instance.new("Frame")
PreviewLine.Position = UDim2.fromOffset(14, 68)
PreviewLine.Size = UDim2.new(1, -28, 0, 1)
PreviewLine.BackgroundColor3 = THEME.White
PreviewLine.BackgroundTransparency = 0.92
PreviewLine.BorderSizePixel = 0
PreviewLine.ZIndex = 14
PreviewLine.Parent = PreviewCard

local PreviewInfo = Instance.new("TextLabel")
PreviewInfo.Position = UDim2.fromOffset(14, 80)
PreviewInfo.Size = UDim2.new(1, -28, 1, -94)
PreviewInfo.BackgroundTransparency = 1
PreviewInfo.Text = "Select any card to inspect its layout."
PreviewInfo.TextColor3 = THEME.Muted
PreviewInfo.TextWrapped = true
PreviewInfo.TextXAlignment = Enum.TextXAlignment.Left
PreviewInfo.TextYAlignment = Enum.TextYAlignment.Top
PreviewInfo.Font = Enum.Font.Gotham
PreviewInfo.TextSize = 12
PreviewInfo.ZIndex = 14
PreviewInfo.Parent = PreviewCard

-- State
local toggles: { { boolean } } = {}
for ci, cat in ipairs(CATEGORIES) do
	toggles[ci] = {}
	for si = 1, cat.Slots do
		toggles[ci][si] = false
	end
end

local activeTab = 1
local navButtons: { TextButton } = {}

local function setPreview(catName: string, slotName: string, enabled: boolean, extra: string?)
	PreviewTitle.Text = slotName
	local tail = extra and ("\n" .. extra) or ""
	PreviewInfo.Text = string.format(
		"Category: %s\nState: %s\nMode: UI Placeholder%s",
		catName,
		enabled and "ON" or "OFF",
		tail
	)
end

local function renderCards(tabIdx: number, filter: string)
	for _, child in ipairs(CardsScroll:GetChildren()) do
		child:Destroy()
	end

	local cat = CATEGORIES[tabIdx]
	CenterTitle.Text = cat.Name
	local query = string.lower(filter)

	local width = math.max(CardsScroll.AbsoluteSize.X, 220)
	local cols = width >= 270 and 2 or 1
	local gap = 10
	local cardW = math.floor((width - (cols - 1) * gap) / cols)
	local cardH = 102

	local shown = 0
	for si = 1, cat.Slots do
		local slotName = string.format("Slot %02d", si)
		if query == "" or string.find(string.lower(slotName), query, 1, true) then
			shown += 1
			local idx = shown - 1
			local row = math.floor(idx / cols)
			local col = idx % cols

			local Card = Instance.new("Frame")
			Card.Position = UDim2.fromOffset(col * (cardW + gap), row * (cardH + gap))
			Card.Size = UDim2.fromOffset(cardW, cardH)
			Card.BackgroundColor3 = THEME.Card
			Card.BorderSizePixel = 0
			Card.ZIndex = 14
			Card.Parent = CardsScroll
			round(Card, 12)
			local cardStroke = stroke(Card, 0.88)

			local IconLbl = Instance.new("TextLabel")
			IconLbl.Position = UDim2.fromOffset(12, 10)
			IconLbl.Size = UDim2.fromOffset(22, 22)
			IconLbl.BackgroundTransparency = 1
			IconLbl.Text = cat.Icon
			IconLbl.TextColor3 = THEME.White
			IconLbl.Font = Enum.Font.GothamBold
			IconLbl.TextSize = 14
			IconLbl.ZIndex = 15
			IconLbl.Parent = Card

			local NameLbl = Instance.new("TextLabel")
			NameLbl.Position = UDim2.fromOffset(36, 10)
			NameLbl.Size = UDim2.new(1, -72, 0, 22)
			NameLbl.BackgroundTransparency = 1
			NameLbl.Text = slotName
			NameLbl.TextColor3 = THEME.Text
			NameLbl.TextXAlignment = Enum.TextXAlignment.Left
			NameLbl.Font = Enum.Font.GothamSemiBold
			NameLbl.TextSize = 13
			NameLbl.ZIndex = 15
			NameLbl.Parent = Card

			local DotsBtn = Instance.new("TextButton")
			DotsBtn.AnchorPoint = Vector2.new(1, 0)
			DotsBtn.Position = UDim2.new(1, -10, 0, 10)
			DotsBtn.Size = UDim2.fromOffset(26, 22)
			DotsBtn.BackgroundTransparency = 1
			DotsBtn.Text = "•••"
			DotsBtn.TextColor3 = THEME.Muted
			DotsBtn.Font = Enum.Font.GothamBold
			DotsBtn.TextSize = 11
			DotsBtn.AutoButtonColor = false
			DotsBtn.ZIndex = 16
			DotsBtn.Parent = Card

			local DescLbl = Instance.new("TextLabel")
			DescLbl.Position = UDim2.fromOffset(12, 36)
			DescLbl.Size = UDim2.new(1, -24, 0, 24)
			DescLbl.BackgroundTransparency = 1
			DescLbl.Text = "Empty module container"
			DescLbl.TextColor3 = THEME.Muted
			DescLbl.TextXAlignment = Enum.TextXAlignment.Left
			DescLbl.Font = Enum.Font.Gotham
			DescLbl.TextSize = 11
			DescLbl.ZIndex = 15
			DescLbl.Parent = Card

			local Track = Instance.new("TextButton")
			Track.AnchorPoint = Vector2.new(1, 1)
			Track.Position = UDim2.new(1, -12, 1, -12)
			Track.Size = UDim2.fromOffset(44, 24)
			Track.BackgroundColor3 = toggles[tabIdx][si] and THEME.White or THEME.Off
			Track.Text = ""
			Track.AutoButtonColor = false
			Track.ZIndex = 16
			Track.Parent = Card
			round(Track, 12)

			local Knob = Instance.new("Frame")
			Knob.Size = UDim2.fromOffset(20, 20)
			Knob.Position = toggles[tabIdx][si] and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
			Knob.BackgroundColor3 = toggles[tabIdx][si] and THEME.Ink or THEME.Muted
			Knob.ZIndex = 17
			Knob.Parent = Track
			round(Knob, 10)

			local SelectHit = Instance.new("TextButton")
			SelectHit.Size = UDim2.new(1, -64, 1, -34)
			SelectHit.Position = UDim2.fromOffset(0, 34)
			SelectHit.BackgroundTransparency = 1
			SelectHit.Text = ""
			SelectHit.AutoButtonColor = false
			SelectHit.ZIndex = 15
			SelectHit.Parent = Card

			local function syncSwitch()
				local state = toggles[tabIdx][si]
				tween(Track, 0.16, { BackgroundColor3 = state and THEME.White or THEME.Off })
				tween(Knob, 0.16, {
					Position = state and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
					BackgroundColor3 = state and THEME.Ink or THEME.Muted,
				})
			end

			Track.MouseButton1Click:Connect(function()
				toggles[tabIdx][si] = not toggles[tabIdx][si]
				syncSwitch()
				setPreview(cat.Name, slotName, toggles[tabIdx][si])
			end)

			SelectHit.MouseButton1Click:Connect(function()
				setPreview(cat.Name, slotName, toggles[tabIdx][si])
			end)

			DotsBtn.MouseButton1Click:Connect(function()
				setPreview(cat.Name, slotName, toggles[tabIdx][si], "Options: Empty")
			end)

			Card.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					tween(Card, 0.14, { BackgroundColor3 = THEME.CardHover })
					tween(cardStroke, 0.14, { Transparency = 0.65 })
				end
			end)

			Card.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					tween(Card, 0.14, { BackgroundColor3 = THEME.Card })
					tween(cardStroke, 0.14, { Transparency = 0.88 })
				end
			end)
		end
	end

	local rows = math.max(math.ceil(shown / cols), 1)
	CardsScroll.CanvasSize = UDim2.fromOffset(0, rows * (cardH + gap) + 10)
end

local function selectTab(idx: number)
	activeTab = idx
	for i, btn in ipairs(navButtons) do
		local selected = (i == idx)
		tween(btn, 0.16, {
			BackgroundColor3 = selected and THEME.White or THEME.Sidebar,
			TextColor3 = selected and THEME.Ink or THEME.Muted,
		})
	end
	renderCards(idx, CenterFilter.Text)
end

for i, cat in ipairs(CATEGORIES) do
	local Btn = Instance.new("TextButton")
	Btn.Position = UDim2.fromOffset(0, (i - 1) * 42)
	Btn.Size = UDim2.new(1, 0, 0, 36)
	Btn.BackgroundColor3 = THEME.Sidebar
	Btn.Text = "   " .. cat.Icon .. "   " .. cat.Name
	Btn.TextColor3 = THEME.Muted
	Btn.TextXAlignment = Enum.TextXAlignment.Left
	Btn.Font = Enum.Font.GothamSemiBold
	Btn.TextSize = 13
	Btn.AutoButtonColor = false
	Btn.ZIndex = 14
	Btn.Parent = NavScroll
	round(Btn, 9)

	Btn.MouseButton1Click:Connect(function()
		selectTab(i)
	end)
	navButtons[i] = Btn
end

SideSearch:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SideSearch.Text)
	local visible = 0
	for i, cat in ipairs(CATEGORIES) do
		local match = (q == "" or string.find(string.lower(cat.Name), q, 1, true) ~= nil)
		navButtons[i].Visible = match
		if match then
			navButtons[i].Position = UDim2.fromOffset(0, visible * 42)
			visible += 1
		end
	end
	NavScroll.CanvasSize = UDim2.fromOffset(0, math.max(visible * 42, 1))
end)

CenterFilter:GetPropertyChangedSignal("Text"):Connect(function()
	renderCards(activeTab, CenterFilter.Text)
end)

CardsScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	renderCards(activeTab, CenterFilter.Text)
end)

local isOpen = true
local function setOpen(state: boolean)
	isOpen = state
	if isOpen then
		Win.Visible = true
		Win.Position = UDim2.fromScale(0.5, 0.56)
		tween(Win, 0.24, { Position = UDim2.fromScale(0.5, 0.52) })
		tween(winStroke, 0.24, { Transparency = 0.84 })
	else
		local t = tween(Win, 0.18, { Position = UDim2.fromScale(0.5, 0.56) })
		t.Completed:Connect(function()
			if not isOpen then
				Win.Visible = false
			end
		end)
	end
end

CloseBtn.MouseButton1Click:Connect(function()
	setOpen(false)
end)

ToggleBtn.MouseButton1Click:Connect(function()
	setOpen(not isOpen)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not isOpen)
	end
end)

selectTab(1)
