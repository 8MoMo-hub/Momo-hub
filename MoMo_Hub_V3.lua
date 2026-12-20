--[[
	MOMO HUB V3 - HEAVYWEIGHT FISHING
	Dat trong: StarterPlayer > StarterPlayerScripts (LocalScript)
	Chay trong Roblox Studio cho game cua ban.
	Di kem HubServer.server.lua (ServerScriptService) de xac thuc admin va nhan lenh bat/tat.
]]

-- ================== CAU HINH ==================
local LOGO_ID = "rbxassetid://0" -- ID anh MoMo (logo vuong)
local BG_ID = "rbxassetid://0"   -- ID anh nen
local REQUIRE_ADMIN = true       -- true: chi admin (HubServer) moi thay hub
local TOGGLE_KEY = Enum.KeyCode.RightShift

local PINK = Color3.fromRGB(165, 0, 100)
local PINK_DARK = Color3.fromRGB(60, 0, 38)
local WHITE = Color3.new(1, 1, 1)
local OFF_COLOR = Color3.fromRGB(205, 140, 175)
-- ==============================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if REQUIRE_ADMIN then
	local t = 0
	while player:GetAttribute("IsAdmin") == nil and t < 5 do
		task.wait(0.25)
		t += 0.25
	end
	if player:GetAttribute("IsAdmin") ~= true then
		return
	end
end

local remote = ReplicatedStorage:FindFirstChild("HubToggle")

local old = playerGui:FindFirstChild("MoMoHub")
if old then
	old:Destroy()
end

-- ============== HAM TIEN ICH ==============
local function make(class, props, parent)
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

local function corner(obj, r)
	return make("UICorner", { CornerRadius = UDim.new(0, r) }, obj)
end

local function text(parent, props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextColor3 = props.TextColor3 or WHITE
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return make("TextLabel", props, parent)
end

local function tween(obj, props, t)
	TweenService:Create(obj, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad), props):Play()
end

-- ============== GUI GOC ==============
local gui = make("ScreenGui", {
	Name = "MoMoHub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

local win = make("Frame", {
	Name = "Window",
	Size = UDim2.fromOffset(540, 360),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundColor3 = PINK,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gui)
corner(win, 14)
make("UIStroke", { Color = WHITE, Transparency = 0.75, Thickness = 1 }, win)

local scale = make("UIScale", {}, win)
local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local v = cam.ViewportSize
	scale.Scale = math.clamp(math.min((v.X - 20) / 540, (v.Y - 20) / 360), 0.5, 1)
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Nen anh + lop phu toi
make("ImageLabel", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Image = BG_ID,
	ScaleType = Enum.ScaleType.Crop,
	ZIndex = 1,
}, win)
make("Frame", {
	Name = "Shade",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = PINK_DARK,
	BackgroundTransparency = 0.5,
	BorderSizePixel = 0,
	ZIndex = 2,
}, win)

-- ============== THANH TREN (HANG NGANG) ==============
local top = make("Frame", {
	Name = "TopBar",
	Size = UDim2.new(1, 0, 0, 48),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, win)
make("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.8,
	BorderSizePixel = 0,
	ZIndex = 3,
}, top)

local titleRow = make("Frame", {
	Size = UDim2.new(1, -90, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, top)
make("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	VerticalAlignment = Enum.VerticalAlignment.Center,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 8),
}, titleRow)

local hasLogo = LOGO_ID ~= "rbxassetid://0" and LOGO_ID ~= ""
local logo
if hasLogo then
	logo = make("ImageLabel", {
		Size = UDim2.fromOffset(30, 30),
		BackgroundColor3 = WHITE,
		Image = LOGO_ID,
		ScaleType = Enum.ScaleType.Crop,
		LayoutOrder = 1,
		ZIndex = 3,
	}, titleRow)
else
	logo = make("TextLabel", {
		Size = UDim2.fromOffset(46, 28),
		BackgroundColor3 = WHITE,
		Text = "MoMo",
		TextColor3 = PINK,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		LayoutOrder = 1,
		ZIndex = 3,
	}, titleRow)
end
corner(logo, 8)

text(titleRow, {
	Text = "MoMo Hub",
	TextSize = 16,
	Font = Enum.Font.GothamBold,
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	LayoutOrder = 2,
	ZIndex = 3,
})
text(titleRow, {
	Text = "Heavyweight Fishing",
	TextSize = 13,
	TextTransparency = 0.2,
	Size = UDim2.fromOffset(0, 30),
	AutomaticSize = Enum.AutomaticSize.X,
	LayoutOrder = 3,
	ZIndex = 3,
})

local function topButton(label, xOffset, bg)
	local b = make("TextButton", {
		Size = UDim2.fromOffset(30, 28),
		Position = UDim2.new(1, xOffset, 0.5, -14),
		BackgroundColor3 = bg,
		BackgroundTransparency = 0.3,
		Text = label,
		TextColor3 = WHITE,
		TextSize = 16,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = true,
		ZIndex = 4,
	}, top)
	corner(b, 8)
	return b
end
local minimize = topButton("-", -72, WHITE)
local close = topButton("X", -38, Color3.fromRGB(200, 40, 100))

-- ============== THANH BEN + NOI DUNG ==============
local side = make("Frame", {
	Name = "Sidebar",
	Position = UDim2.fromOffset(0, 48),
	Size = UDim2.new(0, 120, 1, -48),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, win)
make("Frame", {
	Size = UDim2.new(0, 1, 1, 0),
	Position = UDim2.new(1, -1, 0, 0),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.8,
	BorderSizePixel = 0,
	ZIndex = 3,
}, side)
make("UIPadding", {
	PaddingTop = UDim.new(0, 8),
	PaddingLeft = UDim.new(0, 6),
	PaddingRight = UDim.new(0, 8),
}, side)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, side)

local content = make("Frame", {
	Name = "Content",
	Position = UDim2.fromOffset(120, 48),
	Size = UDim2.new(1, -120, 1, -48),
	BackgroundTransparency = 1,
	ZIndex = 3,
}, win)

local pages, navButtons = {}, {}

local function switchPage(name)
	for n, page in pairs(pages) do
		page.Visible = (n == name)
	end
	for n, b in pairs(navButtons) do
		tween(b, { BackgroundTransparency = (n == name) and 0.75 or 1 })
	end
end

local function newPage(name, order)
	local b = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		Text = "  " .. name,
		TextColor3 = WHITE,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutoButtonColor = false,
		LayoutOrder = order,
		ZIndex = 4,
	}, side)
	corner(b, 8)
	navButtons[name] = b

	local page = make("ScrollingFrame", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = WHITE,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		ZIndex = 3,
	}, content)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 10),
		PaddingLeft = UDim.new(0, 10),
		PaddingRight = UDim.new(0, 14),
		PaddingBottom = UDim.new(0, 10),
	}, page)
	pages[name] = page

	b.Activated:Connect(function()
		switchPage(name)
	end)
	return page
end

-- ============== THANH PHAN GIAO DIEN ==============
local function section(page, label)
	return text(page, {
		Size = UDim2.new(1, 0, 0, 20),
		Text = label,
		TextSize = 11,
		TextTransparency = 0.3,
		ZIndex = 4,
	})
end

local function row(page, label, height)
	local r = make("Frame", {
		Size = UDim2.new(1, 0, 0, height or 40),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.84,
		BorderSizePixel = 0,
		ZIndex = 4,
	}, page)
	corner(r, 10)
	make("UIStroke", { Color = WHITE, Transparency = 0.8, Thickness = 1 }, r)
	text(r, {
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -70, 1, 0),
		Text = label,
		TextSize = 13,
		ZIndex = 5,
	})
	return r
end

local states = {}

local function toggle(page, label, key, default)
	local r = row(page, label)
	local state = default == true
	states[key] = state

	local sw = make("TextButton", {
		Size = UDim2.fromOffset(40, 22),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Text = "",
		AutoButtonColor = false,
		ZIndex = 5,
	}, r)
	corner(sw, 11)
	local knob = make("Frame", { Size = UDim2.fromOffset(16, 16), ZIndex = 6 }, sw)
	corner(knob, 8)

	local function render(animate)
		local bg = state and WHITE or OFF_COLOR
		local kc = state and PINK or WHITE
		local pos = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
		if animate then
			tween(sw, { BackgroundColor3 = bg })
			tween(knob, { BackgroundColor3 = kc, Position = pos })
		else
			sw.BackgroundColor3 = bg
			knob.BackgroundColor3 = kc
			knob.Position = pos
		end
	end
	render(false)

	sw.Activated:Connect(function()
		state = not state
		states[key] = state
		render(true)
		if remote and key then
			remote:FireServer(key, state)
		end
	end)
end

local function actionButton(page, label, callback)
	local b = make("TextButton", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.84,
		Text = label,
		TextColor3 = WHITE,
		TextSize = 13,
		Font = Enum.Font.GothamMedium,
		AutoButtonColor = true,
		ZIndex = 4,
	}, page)
	corner(b, 10)
	make("UIStroke", { Color = WHITE, Transparency = 0.8, Thickness = 1 }, b)
	b.Activated:Connect(callback)
	return b
end

-- ============== CAC TRANG ==============
local home = newPage("Trang chủ", 1)
local main = newPage("Chính", 2)
local tp = newPage("Dịch chuyển", 3)
local shop = newPage("Cửa hàng", 4)
local settings = newPage("Cài đặt", 5)

-- Trang chu
local welcome = make("Frame", {
	Size = UDim2.new(1, 0, 0, 90),
	BackgroundColor3 = WHITE,
	BackgroundTransparency = 0.84,
	BorderSizePixel = 0,
	ZIndex = 4,
}, home)
corner(welcome, 12)
text(welcome, {
	Position = UDim2.fromOffset(14, 12),
	Size = UDim2.new(1, -28, 0, 28),
	Text = "Xin chào, " .. player.DisplayName,
	TextSize = 17,
	Font = Enum.Font.GothamBold,
	ZIndex = 5,
})
text(welcome, {
	Position = UDim2.fromOffset(14, 44),
	Size = UDim2.new(1, -28, 0, 36),
	Text = "MoMo Hub cho Heavyweight Fishing. Nhấn RightShift để ẩn hoặc hiện.",
	TextSize = 12,
	TextTransparency = 0.2,
	TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top,
	ZIndex = 5,
})

-- Trang chinh
local SKILL_KEYS = { "Z", "X", "C", "V" }
local selectedSkills = { Z = true, X = true, C = true, V = true }

local function countSelected()
	local n = 0
	for _, v in pairs(selectedSkills) do
		if v then
			n += 1
		end
	end
	return n
end

local skillRow = row(main, "Chọn kỹ năng", 76)
local skillCount = text(skillRow, {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 10),
	Size = UDim2.fromOffset(80, 20),
	Text = countSelected() .. " đã chọn",
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextTransparency = 0.2,
	ZIndex = 5,
})
for i, k in ipairs(SKILL_KEYS) do
	local b = make("TextButton", {
		Size = UDim2.fromOffset(42, 28),
		Position = UDim2.fromOffset(12 + (i - 1) * 50, 40),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = selectedSkills[k] and 0.1 or 0.75,
		Text = k,
		TextColor3 = selectedSkills[k] and PINK or WHITE,
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		AutoButtonColor = false,
		ZIndex = 5,
	}, skillRow)
	corner(b, 7)
	b.Activated:Connect(function()
		selectedSkills[k] = not selectedSkills[k]
		b.BackgroundTransparency = selectedSkills[k] and 0.1 or 0.75
		b.TextColor3 = selectedSkills[k] and PINK or WHITE
		skillCount.Text = countSelected() .. " đã chọn"
	end)
end

section(main, "BOSS")
toggle(main, "Tự động câu cá", "AutoFish", false)
toggle(main, "Tự động Boss 1", "AutoBoss1", false)
toggle(main, "Tự động Boss 2", "AutoBoss2", false)
toggle(main, "Tự động nhận quà", "AutoClaim", true)

section(main, "VỊ TRÍ")
local savedCFrame
local saveBtn
saveBtn = actionButton(main, "Lưu vị trí", function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		savedCFrame = hrp.CFrame
		saveBtn.Text = "Đã lưu vị trí"
		task.delay(1.2, function()
			saveBtn.Text = "Lưu vị trí"
		end)
	end
end)

-- Trang dich chuyen (chi di chuyen nhan vat cua chinh ban)
section(tp, "VỊ TRÍ ĐÃ LƯU")
actionButton(tp, "Về vị trí đã lưu", function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp and savedCFrame then
		hrp.CFrame = savedCFrame
	end
end)

-- Trang cua hang
section(shop, "CỬA HÀNG")
text(shop, {
	Size = UDim2.new(1, 0, 0, 40),
	Text = "Đặt nút mở cửa hàng của game bạn ở đây.",
	TextSize = 12,
	TextTransparency = 0.2,
	TextWrapped = true,
	ZIndex = 4,
})

-- Trang cai dat
section(settings, "GIAO DIỆN")
actionButton(settings, "Đặt lại về Trang chủ", function()
	for _, p in pairs(pages) do
		p.CanvasPosition = Vector2.new(0, 0)
	end
	switchPage("Trang chủ")
end)

-- ============== NUT NOI (THU NHO) ==============
local floating = make("TextButton", {
	Name = "Floating",
	Size = UDim2.fromOffset(56, 56),
	Position = UDim2.new(0, 18, 0.5, 0),
	BackgroundColor3 = PINK,
	Text = "MoMo",
	TextColor3 = WHITE,
	TextSize = 13,
	Font = Enum.Font.GothamBold,
	Visible = false,
	AutoButtonColor = true,
}, gui)
corner(floating, 28)
make("UIStroke", { Color = WHITE, Thickness = 1.5, Transparency = 0.3 }, floating)

local function showWindow()
	win.Visible = true
	floating.Visible = false
end
local function hideWindow()
	win.Visible = false
	floating.Visible = true
end
minimize.Activated:Connect(hideWindow)
close.Activated:Connect(hideWindow)

-- ============== KEO THA (CHUOT + CAM UNG) ==============
local function makeDraggable(handle, target, onTap)
	local dragging, dragInput, startPos, startTarget, moved = false, nil, nil, nil, false

	handle.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragging = true
			moved = false
			dragInput = input
			startPos = input.Position
			startTarget = target.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if
			dragging
			and (
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			local d = input.Position - startPos
			if d.Magnitude > 6 then
				moved = true
			end
			if moved then
				target.Position = UDim2.new(
					startTarget.X.Scale,
					startTarget.X.Offset + d.X,
					startTarget.Y.Scale,
					startTarget.Y.Offset + d.Y
				)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if
			input == dragInput
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			if dragging and not moved and onTap then
				onTap()
			end
			dragging = false
			dragInput = nil
		end
	end)
end

makeDraggable(top, win)
makeDraggable(floating, floating, showWindow)

-- ============== PHIM TAT ==============
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == TOGGLE_KEY then
		if win.Visible then
			hideWindow()
		else
			showWindow()
		end
	end
end)

switchPage("Chính")
win.Visible = true
