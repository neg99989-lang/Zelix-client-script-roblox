-- ZELIX CLIENT (UI Framework / Luau)
-- Monochromatic 3-pane GUI with mobile/PC drag support, search, animations, and placeholder module cards.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local PALETTE = {
	Background = Color3.fromRGB(8, 8, 8),
	Sidebar = Color3.fromRGB(16, 16, 16),
	Card = Color3.fromRGB(24, 24, 24),
	CardHover = Color3.fromRGB(32, 32, 32),
	Active = Color3.fromRGB(255, 255, 255),
	TextPrimary = Color3.fromRGB(242, 242, 242),
	TextSecondary = Color3.fromRGB(133, 133, 133),
	Border = Color3.fromRGB(255, 255, 255),
	SwitchOff = Color3.fromRGB(42, 42, 42),
	SwitchKnobOff = Color3.fromRGB(150, 150, 150),
	SwitchKnobOn = Color3.fromRGB(8, 8, 8),
}

local CATEGORIES = {
	{
		Name = "Combat",
		Icon = "⚔",
		Modules = {
			{ Name = "Module 01", Desc = "Placeholder combat module slot.", Enabled = false },
			{ Name = "Module 02", Desc = "Placeholder combat module slot.", Enabled = false },
			{ Name = "Module 03", Desc = "Placeholder combat module slot.", Enabled = false },
			{ Name = "Module 04", Desc = "Placeholder combat module slot.", Enabled = false },
		},
	},
	{
		Name = "Visuals",
		Icon = "◈",
		Modules = {
			{ Name = "Module 01", Desc = "Placeholder visual overlay slot.", Enabled = false },
			{ Name = "Module 02", Desc = "Placeholder visual overlay slot.", Enabled = false },
			{ Name = "Module 03", Desc = "Placeholder visual overlay slot.", Enabled = false },
			{ Name = "Module 04", Desc = "Placeholder visual overlay slot.", Enabled = false },
		},
	},
	{
		Name = "Movement",
		Icon = "⟫",
		Modules = {
			{ Name = "Module 01", Desc = "Placeholder movement controller slot.", Enabled = false },
			{ Name = "Module 02", Desc = "Placeholder movement controller slot.", Enabled = false },
			{ Name = "Module 03", Desc = "Placeholder movement controller slot.", Enabled = false },
		},
	},
	{
		Name = "Player",
		Icon = "◉",
		Modules = {
			{ Name = "Module 01", Desc = "Placeholder player state slot.", Enabled = false },
			{ Name = "Module 02", Desc = "Placeholder player state slot.", Enabled = false },
		},
	},
	{
		Name = "Misc",
		Icon = "❖",
		Modules = {
			{ Name = "Module 01", Desc = "Placeholder utility slot.", Enabled = false },
			{ Name = "Module 02", Desc = "Placeholder utility slot.", Enabled = false },
		},
	},
	{
		Name = "Settings",
		Icon = "⚙",
		Modules = {
			{ Name = "UI Scale", Desc = "Adjust interface density and spacing.", Enabled = true },
			{ Name = "Animations", Desc = "Toggle smooth transition curves.", Enabled = true },
		},
	},
}

local function getParentGui()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		local testOk = pcall(function()
			local f = Instance.new("Folder")
			f.Name = "__ZELIX_PROBE"
			f.Parent = coreGui
			f:Destroy()
		end)
		if testOk then
			return coreGui
		end
	end
	return PlayerGui
end

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function addStroke(parent, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color = PALETTE.Border
	s.Transparency = transparency or 0.88
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

local parentGui = getParentGui()
local existing = parentGui:FindFirstChild("ZELIX_CLIENT_GUI")
if existing then
	existing:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZELIX_CLIENT_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = parentGui

-- Mobile / quick toggle pill (top-left, touch-friendly)
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "TogglePill"
TogglePill.Size = UDim2.fromOffset(104, 38)
TogglePill.Position = UDim2.fromOffset(18, 18)
TogglePill.BackgroundColor3 = PALETTE.Sidebar
TogglePill.Text = "ZELIX"
TogglePill.TextColor3 = PALETTE.Active
TogglePill.Font = Enum.Font.GothamBold
TogglePill.TextSize = 13
TogglePill.AutoButtonColor = false
TogglePill.Parent = ScreenGui
addCorner(TogglePill, 10)
addStroke(TogglePill, 0.82, 1)

-- Main Window
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Position = UDim2.fromScale(0.5, 0.5)
MainWindow.Size = UDim2.fromOffset(860, 520)
MainWindow.BackgroundColor3 = PALETTE.Background
MainWindow.BorderSizePixel = 0
MainWindow.ClipsDescendants = true
MainWindow.Parent = ScreenGui
addCorner(MainWindow, 16)
addStroke(MainWindow, 0.85, 1)

local WindowScale = Instance.new("UIScale")
WindowScale.Scale = 1
WindowScale.Parent = MainWindow

local SizeConstraint = Instance.new("UISizeConstraint")
SizeConstraint.MinSize = Vector2.new(340, 260)
SizeConstraint.MaxSize = Vector2.new(1120, 720)
SizeConstraint.Parent = MainWindow

-- Responsive scaling for mobile & narrow screens
local function updateResponsiveLayout()
	local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	local targetW = math.clamp(viewport.X * 0.88, 340, 920)
	local targetH = math.clamp(viewport.Y * 0.82, 280, 560)
	MainWindow.Size = UDim2.fromOffset(targetW, targetH)
	WindowScale.Scale = viewport.X < 640 and 0.92 or 1
end
updateResponsiveLayout()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveLayout)
end

-- Top Drag Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundColor3 = PALETTE.Sidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = MainWindow

local TopBarLine = Instance.new("Frame")
TopBarLine.Size = UDim2.new(1, 0, 0, 1)
TopBarLine.Position = UDim2.new(0, 0, 1, -1)
TopBarLine.BackgroundColor3 = PALETTE.Active
TopBarLine.BackgroundTransparency = 0.92
TopBarLine.BorderSizePixel = 0
TopBarLine.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseBtn"
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -12, 0.5, 0)
CloseBtn.Size = UDim2.fromOffset(28, 28)
CloseBtn.BackgroundColor3 = PALETTE.Card
CloseBtn.Text = "×"
CloseBtn.TextColor3 = PALETTE.TextPrimary
CloseBtn.Font = Enum.Font.GothamMedium
CloseBtn.TextSize = 18
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TopBar
addCorner(CloseBtn, 7)
addStroke(CloseBtn, 0.85, 1)

-- Dragging support (Mouse + Touch)
do
	local dragging = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = MainWindow.Position

	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainWindow.Position
			dragInput = input

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			MainWindow.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- Body Container (3 Panes)
local Body = Instance.new("Frame")
Body.Name = "Body"
Body.Position = UDim2.fromOffset(0, 42)
Body.Size = UDim2.new(1, 0, 1, -42)
Body.BackgroundTransparency = 1
Body.Parent = MainWindow

local BodyLayout = Instance.new("UIListLayout")
BodyLayout.FillDirection = Enum.FillDirection.Horizontal
BodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
BodyLayout.Parent = Body

-- 1. LEFT SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.LayoutOrder = 1
Sidebar.Size = UDim2.new(0.24, 0, 1, 0)
Sidebar.BackgroundColor3 = PALETTE.Sidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Body

local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.fromOffset(14)
SidebarPad.PaddingBottom = UDim.fromOffset(14)
SidebarPad.PaddingLeft = UDim.fromOffset(12)
SidebarPad.PaddingRight = UDim.fromOffset(12)
SidebarPad.Parent = Sidebar

local BrandRow = Instance.new("Frame")
BrandRow.Size = UDim2.new(1, 0, 0, 32)
BrandRow.BackgroundTransparency = 1
BrandRow.Parent = Sidebar

local BrandLabel = Instance.new("TextLabel")
BrandLabel.Size = UDim2.new(0.7, 0, 1, 0)
BrandLabel.BackgroundTransparency = 1
BrandLabel.Text = "ZELIX"
BrandLabel.TextColor3 = PALETTE.Active
BrandLabel.TextXAlignment = Enum.TextXAlignment.Left
BrandLabel.Font = Enum.Font.GothamBold
BrandLabel.TextSize = 18
BrandLabel.Parent = BrandRow

local VersionBadge = Instance.new("TextLabel")
VersionBadge.AnchorPoint = Vector2.new(1, 0.5)
VersionBadge.Position = UDim2.new(1, 0, 0.5, 0)
VersionBadge.Size = UDim2.fromOffset(46, 20)
VersionBadge.BackgroundColor3 = PALETTE.Card
VersionBadge.Text = "v1.0"
VersionBadge.TextColor3 = PALETTE.TextSecondary
VersionBadge.Font = Enum.Font.GothamMedium
VersionBadge.TextSize = 11
VersionBadge.Parent = BrandRow
addCorner(VersionBadge, 6)
addStroke(VersionBadge, 0.88, 1)

local SideSearchBox = Instance.new("TextBox")
SideSearchBox.Name = "SideSearchBox"
SideSearchBox.Position = UDim2.fromOffset(0, 42)
SideSearchBox.Size = UDim2.new(1, 0, 0, 34)
SideSearchBox.BackgroundColor3 = PALETTE.Card
SideSearchBox.PlaceholderText = "Search..."
SideSearchBox.PlaceholderColor3 = PALETTE.TextSecondary
SideSearchBox.Text = ""
SideSearchBox.TextColor3 = PALETTE.TextPrimary
SideSearchBox.Font = Enum.Font.Gotham
SideSearchBox.TextSize = 12
SideSearchBox.ClearTextOnFocus = false
SideSearchBox.Parent = Sidebar
addCorner(SideSearchBox, 8)
addStroke(SideSearchBox, 0.88, 1)

local CategoryList = Instance.new("ScrollingFrame")
CategoryList.Name = "CategoryList"
CategoryList.Position = UDim2.fromOffset(0, 88)
CategoryList.Size = UDim2.new(1, 0, 1, -88)
CategoryList.BackgroundTransparency = 1
CategoryList.ScrollBarThickness = 2
CategoryList.ScrollBarImageColor3 = PALETTE.Active
CategoryList.CanvasSize = UDim2.fromOffset(0, 0)
CategoryList.AutomaticCanvasSize = Enum.AutomaticSize.Y
CategoryList.Parent = Sidebar

local CatLayout = Instance.new("UIListLayout")
CatLayout.Padding = UDim.fromOffset(6)
CatLayout.SortOrder = Enum.SortOrder.LayoutOrder
CatLayout.Parent = CategoryList

-- 2. CENTER PANEL
local CenterPanel = Instance.new("Frame")
CenterPanel.Name = "CenterPanel"
CenterPanel.LayoutOrder = 2
CenterPanel.Size = UDim2.new(0.50, 0, 1, 0)
CenterPanel.BackgroundColor3 = PALETTE.Background
CenterPanel.BorderSizePixel = 0
CenterPanel.Parent = Body

local CenterPad = Instance.new("UIPadding")
CenterPad.PaddingTop = UDim.fromOffset(14)
CenterPad.PaddingBottom = UDim.fromOffset(14)
CenterPad.PaddingLeft = UDim.fromOffset(14)
CenterPad.PaddingRight = UDim.fromOffset(14)
CenterPad.Parent = CenterPanel

local CenterHeader = Instance.new("Frame")
CenterHeader.Size = UDim2.new(1, 0, 0, 36)
CenterHeader.BackgroundTransparency = 1
CenterHeader.Parent = CenterPanel

local CategoryTitle = Instance.new("TextLabel")
CategoryTitle.Size = UDim2.new(0.45, 0, 1, 0)
CategoryTitle.BackgroundTransparency = 1
CategoryTitle.Text = "Combat"
CategoryTitle.TextColor3 = PALETTE.Active
CategoryTitle.TextXAlignment = Enum.TextXAlignment.Left
CategoryTitle.Font = Enum.Font.GothamBold
CategoryTitle.TextSize = 17
CategoryTitle.Parent = CenterHeader

local CenterSearch = Instance.new("TextBox")
CenterSearch.Name = "CenterSearch"
CenterSearch.AnchorPoint = Vector2.new(1, 0.5)
CenterSearch.Position = UDim2.new(1, 0, 0.5, 0)
CenterSearch.Size = UDim2.new(0.52, 0, 0, 32)
CenterSearch.BackgroundColor3 = PALETTE.Card
CenterSearch.PlaceholderText = "Filter modules..."
CenterSearch.PlaceholderColor3 = PALETTE.TextSecondary
CenterSearch.Text = ""
CenterSearch.TextColor3 = PALETTE.TextPrimary
CenterSearch.Font = Enum.Font.Gotham
CenterSearch.TextSize = 12
CenterSearch.ClearTextOnFocus = false
CenterSearch.Parent = CenterHeader
addCorner(CenterSearch, 8)
addStroke(CenterSearch, 0.88, 1)

local CardsScroll = Instance.new("ScrollingFrame")
CardsScroll.Name = "CardsScroll"
CardsScroll.Position = UDim2.fromOffset(0, 48)
CardsScroll.Size = UDim2.new(1, 0, 1, -48)
CardsScroll.BackgroundTransparency = 1
CardsScroll.ScrollBarThickness = 3
CardsScroll.ScrollBarImageColor3 = PALETTE.Active
CardsScroll.CanvasSize = UDim2.fromOffset(0, 0)
CardsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CardsScroll.Parent = CenterPanel

local CardsGrid = Instance.new("UIGridLayout")
CardsGrid.CellPadding = UDim2.fromOffset(10, 10)
CardsGrid.SortOrder = Enum.SortOrder.LayoutOrder
CardsGrid.Parent = CardsScroll

local function updateGridColumns()
	local w = math.max(CardsScroll.AbsoluteSize.X - 4, 180)
	local cols = w >= 320 and 2 or 1
	local cellW = math.floor((w - (cols - 1) * 10) / cols)
	CardsGrid.CellSize = UDim2.fromOffset(cellW, 108)
end
CardsScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGridColumns)
task.defer(updateGridColumns)

-- 3. RIGHT PREVIEW PANEL
local RightPanel = Instance.new("Frame")
RightPanel.Name = "RightPanel"
RightPanel.LayoutOrder = 3
RightPanel.Size = UDim2.new(0.26, 0, 1, 0)
RightPanel.BackgroundColor3 = PALETTE.Sidebar
RightPanel.BorderSizePixel = 0
RightPanel.Parent = Body

local RightPad = Instance.new("UIPadding")
RightPad.PaddingTop = UDim.fromOffset(14)
RightPad.PaddingBottom = UDim.fromOffset(14)
RightPad.PaddingLeft = UDim.fromOffset(14)
RightPad.PaddingRight = UDim.fromOffset(14)
RightPad.Parent = RightPanel

local PreviewCard = Instance.new("Frame")
PreviewCard.Size = UDim2.new(1, 0, 1, 0)
PreviewCard.BackgroundColor3 = PALETTE.Card
PreviewCard.Parent = RightPanel
addCorner(PreviewCard, 12)
addStroke(PreviewCard, 0.88, 1)

local PreviewInnerPad = Instance.new("UIPadding")
PreviewInnerPad.PaddingTop = UDim.fromOffset(16)
PreviewInnerPad.PaddingBottom = UDim.fromOffset(16)
PreviewInnerPad.PaddingLeft = UDim.fromOffset(14)
PreviewInnerPad.PaddingRight = UDim.fromOffset(14)
PreviewInnerPad.Parent = PreviewCard

local PreviewTag = Instance.new("TextLabel")
PreviewTag.Size = UDim2.new(1, 0, 0, 18)
PreviewTag.BackgroundTransparency = 1
PreviewTag.Text = "PREVIEW"
PreviewTag.TextColor3 = PALETTE.TextSecondary
PreviewTag.TextXAlignment = Enum.TextXAlignment.Left
PreviewTag.Font = Enum.Font.GothamBold
PreviewTag.TextSize = 10
PreviewTag.Parent = PreviewCard

local PreviewTitle = Instance.new("TextLabel")
PreviewTitle.Position = UDim2.fromOffset(0, 22)
PreviewTitle.Size = UDim2.new(1, 0, 0, 26)
PreviewTitle.BackgroundTransparency = 1
PreviewTitle.Text = "Select a module"
PreviewTitle.TextColor3 = PALETTE.Active
PreviewTitle.TextXAlignment = Enum.TextXAlignment.Left
PreviewTitle.Font = Enum.Font.GothamBold
PreviewTitle.TextSize = 16
PreviewTitle.Parent = PreviewCard

local PreviewDesc = Instance.new("TextLabel")
PreviewDesc.Position = UDim2.fromOffset(0, 52)
PreviewDesc.Size = UDim2.new(1, 0, 0, 62)
PreviewDesc.BackgroundTransparency = 1
PreviewDesc.Text = "Choose any card in the center pane to inspect its placeholder details."
PreviewDesc.TextColor3 = PALETTE.TextSecondary
PreviewDesc.TextWrapped = true
PreviewDesc.TextXAlignment = Enum.TextXAlignment.Left
PreviewDesc.TextYAlignment = Enum.TextYAlignment.Top
PreviewDesc.Font = Enum.Font.Gotham
PreviewDesc.TextSize = 12
PreviewDesc.Parent = PreviewCard

local PreviewDivider = Instance.new("Frame")
PreviewDivider.Position = UDim2.fromOffset(0, 124)
PreviewDivider.Size = UDim2.new(1, 0, 0, 1)
PreviewDivider.BackgroundColor3 = PALETTE.Active
PreviewDivider.BackgroundTransparency = 0.9
PreviewDivider.BorderSizePixel = 0
PreviewDivider.Parent = PreviewCard

local PreviewMeta = Instance.new("TextLabel")
PreviewMeta.Position = UDim2.fromOffset(0, 136)
PreviewMeta.Size = UDim2.new(1, 0, 1, -136)
PreviewMeta.BackgroundTransparency = 1
PreviewMeta.Text = "Status: Standby\nOptions: None configured"
PreviewMeta.TextColor3 = PALETTE.TextPrimary
PreviewMeta.TextWrapped = true
PreviewMeta.TextXAlignment = Enum.TextXAlignment.Left
PreviewMeta.TextYAlignment = Enum.TextYAlignment.Top
PreviewMeta.Font = Enum.Font.Gotham
PreviewMeta.TextSize = 12
PreviewMeta.Parent = PreviewCard

-- State & Rendering
local activeCategoryIndex = 1
local categoryButtons = {}
local isOpen = true
local animFast = TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local animWin = TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function updatePreview(catName, modData)
	PreviewTitle.Text = modData.Name
	PreviewDesc.Text = modData.Desc
	PreviewMeta.Text = string.format(
		"Category: %s\nState: %s\nSettings: Placeholder menu",
		catName,
		modData.Enabled and "ON" or "OFF"
	)
end

local function clearCards()
	for _, child in ipairs(CardsScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function renderModules(catIndex, filterText)
	clearCards()
	local cat = CATEGORIES[catIndex]
	CategoryTitle.Text = cat.Name
	local query = string.lower(filterText or "")

	local order = 0
	for _, modData in ipairs(cat.Modules) do
		local matches = query == ""
			or string.find(string.lower(modData.Name), query, 1, true)
			or string.find(string.lower(modData.Desc), query, 1, true)

		if matches then
			order += 1
			local Card = Instance.new("Frame")
			Card.Name = modData.Name
			Card.LayoutOrder = order
			Card.BackgroundColor3 = PALETTE.Card
			Card.ClipsDescendants = true
			Card.Parent = CardsScroll
			addCorner(Card, 12)
			local cardStroke = addStroke(Card, 0.88, 1)

			local cardScale = Instance.new("UIScale")
			cardScale.Scale = 1
			cardScale.Parent = Card

			local pad = Instance.new("UIPadding")
			pad.PaddingTop = UDim.fromOffset(10)
			pad.PaddingBottom = UDim.fromOffset(10)
			pad.PaddingLeft = UDim.fromOffset(12)
			pad.PaddingRight = UDim.fromOffset(12)
			pad.Parent = Card

			local Icon = Instance.new("TextLabel")
			Icon.Size = UDim2.fromOffset(22, 22)
			Icon.BackgroundTransparency = 1
			Icon.Text = cat.Icon
			Icon.TextColor3 = PALETTE.Active
			Icon.Font = Enum.Font.GothamBold
			Icon.TextSize = 14
			Icon.Parent = Card

			local Title = Instance.new("TextLabel")
			Title.Position = UDim2.fromOffset(26, 0)
			Title.Size = UDim2.new(1, -60, 0, 22)
			Title.BackgroundTransparency = 1
			Title.Text = modData.Name
			Title.TextColor3 = PALETTE.TextPrimary
			Title.TextXAlignment = Enum.TextXAlignment.Left
			Title.Font = Enum.Font.GothamSemiBold
			Title.TextSize = 13
			Title.Parent = Card

			local MoreBtn = Instance.new("TextButton")
			MoreBtn.AnchorPoint = Vector2.new(1, 0)
			MoreBtn.Position = UDim2.new(1, 0, 0, 0)
			MoreBtn.Size = UDim2.fromOffset(26, 22)
			MoreBtn.BackgroundTransparency = 1
			MoreBtn.Text = "•••"
			MoreBtn.TextColor3 = PALETTE.TextSecondary
			MoreBtn.Font = Enum.Font.GothamBold
			MoreBtn.TextSize = 11
			MoreBtn.Parent = Card

			local Desc = Instance.new("TextLabel")
			Desc.Position = UDim2.fromOffset(0, 26)
			Desc.Size = UDim2.new(1, 0, 0, 34)
			Desc.BackgroundTransparency = 1
			Desc.Text = modData.Desc
			Desc.TextColor3 = PALETTE.TextSecondary
			Desc.TextWrapped = true
			Desc.TextXAlignment = Enum.TextXAlignment.Left
			Desc.TextYAlignment = Enum.TextYAlignment.Top
			Desc.Font = Enum.Font.Gotham
			Desc.TextSize = 11
			Desc.Parent = Card

			-- Toggle Switch
			local SwitchTrack = Instance.new("TextButton")
			SwitchTrack.AnchorPoint = Vector2.new(1, 1)
			SwitchTrack.Position = UDim2.new(1, 0, 1, 0)
			SwitchTrack.Size = UDim2.fromOffset(42, 22)
			SwitchTrack.BackgroundColor3 = modData.Enabled and PALETTE.Active or PALETTE.SwitchOff
			SwitchTrack.Text = ""
			SwitchTrack.AutoButtonColor = false
			SwitchTrack.Parent = Card
			addCorner(SwitchTrack, 11)

			local Knob = Instance.new("Frame")
			Knob.Size = UDim2.fromOffset(18, 18)
			Knob.Position = modData.Enabled and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
			Knob.BackgroundColor3 = modData.Enabled and PALETTE.SwitchKnobOn or PALETTE.SwitchKnobOff
			Knob.Parent = SwitchTrack
			addCorner(Knob, 9)

			local function refreshSwitch()
				tween(SwitchTrack, animFast, {
					BackgroundColor3 = modData.Enabled and PALETTE.Active or PALETTE.SwitchOff,
				})
				tween(Knob, animFast, {
					Position = modData.Enabled and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2),
					BackgroundColor3 = modData.Enabled and PALETTE.SwitchKnobOn or PALETTE.SwitchKnobOff,
				})
			end

			SwitchTrack.MouseButton1Click:Connect(function()
				modData.Enabled = not modData.Enabled
				refreshSwitch()
				updatePreview(cat.Name, modData)
			end)

			MoreBtn.MouseButton1Click:Connect(function()
				updatePreview(cat.Name, modData)
				PreviewMeta.Text = PreviewMeta.Text .. "\n[Settings opened]"
			end)

			local HitArea = Instance.new("TextButton")
			HitArea.Size = UDim2.new(1, -50, 1, -28)
			HitArea.BackgroundTransparency = 1
			HitArea.Text = ""
			HitArea.ZIndex = 0
			HitArea.Parent = Card

			HitArea.MouseButton1Click:Connect(function()
				updatePreview(cat.Name, modData)
			end)

			Card.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					tween(cardScale, animFast, { Scale = 1.02 })
					tween(Card, animFast, { BackgroundColor3 = PALETTE.CardHover })
					tween(cardStroke, animFast, { Transparency = 0.65 })
				end
			end)

			Card.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					tween(cardScale, animFast, { Scale = 1.0 })
					tween(Card, animFast, { BackgroundColor3 = PALETTE.Card })
					tween(cardStroke, animFast, { Transparency = 0.88 })
				end
			end)
		end
	end
end

local function selectCategory(index)
	activeCategoryIndex = index
	for i, btn in ipairs(categoryButtons) do
		local selected = (i == index)
		tween(btn, animFast, {
			BackgroundColor3 = selected and PALETTE.Active or PALETTE.Sidebar,
			TextColor3 = selected and PALETTE.SwitchKnobOn or PALETTE.TextSecondary,
		})
	end
	renderModules(index, CenterSearch.Text)
end

for i, cat in ipairs(CATEGORIES) do
	local Btn = Instance.new("TextButton")
	Btn.Name = cat.Name
	Btn.LayoutOrder = i
	Btn.Size = UDim2.new(1, 0, 0, 38)
	Btn.BackgroundColor3 = PALETTE.Sidebar
	Btn.Text = "  " .. cat.Icon .. "   " .. cat.Name
	Btn.TextColor3 = PALETTE.TextSecondary
	Btn.TextXAlignment = Enum.TextXAlignment.Left
	Btn.Font = Enum.Font.GothamSemiBold
	Btn.TextSize = 13
	Btn.AutoButtonColor = false
	Btn.Parent = CategoryList
	addCorner(Btn, 9)

	Btn.MouseButton1Click:Connect(function()
		selectCategory(i)
	end)

	table.insert(categoryButtons, Btn)
end

SideSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SideSearchBox.Text)
	for i, cat in ipairs(CATEGORIES) do
		local btn = categoryButtons[i]
		btn.Visible = (q == "" or string.find(string.lower(cat.Name), q, 1, true) ~= nil)
	end
end)

CenterSearch:GetPropertyChangedSignal("Text"):Connect(function()
	renderModules(activeCategoryIndex, CenterSearch.Text)
end)

local function setWindowVisible(state)
	isOpen = state
	if isOpen then
		MainWindow.Visible = true
		WindowScale.Scale = 0.94
		tween(WindowScale, animWin, { Scale = viewportScale or 1 })
		tween(MainWindow, animWin, { GroupTransparency = 0 })
	else
		local t = tween(WindowScale, animWin, { Scale = 0.94 })
		t.Completed:Connect(function()
			if not isOpen then
				MainWindow.Visible = false
			end
		end)
	end
end

CloseBtn.MouseButton1Click:Connect(function()
	setWindowVisible(false)
end)

TogglePill.MouseButton1Click:Connect(function()
	setWindowVisible(not isOpen)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		setWindowVisible(not isOpen)
	end
end)

selectCategory(1)
