--[[
    MOMO HUB V4 - HEAVYWEIGHT FISHING
    Client-side UI shell for personal testing.
    This file creates the interface only. Fishing, boss, rewards and skill
    actions are intentionally not automated or sent to game remotes.
]]

local __ok, __err = xpcall(function()
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then
    warn("[MoMo Hub] LocalPlayer is unavailable. Run this from a client context.")
    return
end

local playerGui = player:WaitForChild("PlayerGui", 15)
if not playerGui then
    warn("[MoMo Hub] PlayerGui was not found.")
    return
end

local old = playerGui:FindFirstChild("MoMoHubV4")
if old then old:Destroy() end

local PINK = Color3.fromRGB(190, 20, 112)
local DARK = Color3.fromRGB(45, 12, 34)
local PANEL = Color3.fromRGB(78, 20, 55)
local WHITE = Color3.fromRGB(255, 255, 255)
local MUTED = Color3.fromRGB(220, 180, 204)
local ON = Color3.fromRGB(255, 220, 240)
local OFF = Color3.fromRGB(105, 65, 88)

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 10)}, object)
end

local function addStroke(object, color, transparency)
    create("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or 0.82,
        Thickness = 1
    }, object)
end

local gui = create("ScreenGui", {
    Name = "MoMoHubV4",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 9999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local scale
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera or not scale then return end
    local size = camera.ViewportSize
    scale.Scale = math.clamp(math.min((size.X - 18) / 520, (size.Y - 28) / 350), 0.62, 1)
end

local window = create("Frame", {
    Name = "Window",
    Size = UDim2.fromOffset(520, 350),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, gui)
addCorner(window, 16)
addStroke(window, WHITE, 0.68)

-- UIScale belongs under a GuiObject, not directly under ScreenGui.
scale = create("UIScale", {Scale = 1}, window)
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = PINK,
    BorderSizePixel = 0
}, window)
addCorner(header, 16)
create("Frame", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 0, 1, -16),
    BackgroundColor3 = PINK,
    BorderSizePixel = 0
}, header)

local logo = create("TextLabel", {
    BackgroundColor3 = WHITE,
    Position = UDim2.fromOffset(10, 8),
    Size = UDim2.fromOffset(34, 32),
    Text = "M",
    TextColor3 = PINK,
    Font = Enum.Font.GothamBlack,
    TextSize = 20
}, header)
addCorner(logo, 9)

create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(54, 5),
    Size = UDim2.new(1, -150, 0, 22),
    Text = "MoMo Hub V4",
    TextColor3 = WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)
create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(54, 25),
    Size = UDim2.new(1, -150, 0, 16),
    Text = "HEAVYWEIGHT FISHING  •  UI TEST",
    TextColor3 = MUTED,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, header)

local function headerButton(label, x, color)
    local button = create("TextButton", {
        Size = UDim2.fromOffset(30, 28),
        Position = UDim2.new(1, x, 0, 10),
        BackgroundColor3 = color,
        BackgroundTransparency = 0.12,
        Text = label,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        AutoButtonColor = true
    }, header)
    addCorner(button, 8)
    return button
end

local minimize = headerButton("-", -72, DARK)
local close = headerButton("X", -36, Color3.fromRGB(130, 20, 65))

local sidebar = create("Frame", {
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(0, 128, 1, -48),
    BackgroundColor3 = Color3.fromRGB(57, 15, 42),
    BorderSizePixel = 0
}, window)

local navLayout = create("UIListLayout", {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)
create("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8)
}, sidebar)

local content = create("Frame", {
    Position = UDim2.fromOffset(128, 48),
    Size = UDim2.new(1, -128, 1, -48),
    BackgroundTransparency = 1
}, window)

local pages, navButtons = {}, {}
local function switchPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for pageName, button in pairs(navButtons) do
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundTransparency = pageName == name and 0.12 or 1
        }):Play()
    end
end

local function makePage(name, order)
    local nav = create("TextButton", {
        Name = "Nav_" .. name,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = PINK,
        BackgroundTransparency = 1,
        Text = "  " .. name,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = order
    }, sidebar)
    addCorner(nav, 8)

    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = MUTED,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, content)
    create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)
    create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 10)
    }, page)

    pages[name] = page
    navButtons[name] = nav
    nav.Activated:Connect(function() switchPage(name) end)
    return page
end

local function section(page, title)
    return create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = MUTED,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    }, page)
end

local function infoCard(page, title, description, height)
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, height or 76),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0
    }, page)
    addCorner(card, 10)
    addStroke(card, WHITE, 0.9)
    create("TextLabel", {
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -24, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    create("TextLabel", {
        Position = UDim2.fromOffset(12, 31),
        Size = UDim2.new(1, -24, 1, -36),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    return card
end

local states = {}
local function makeToggle(page, label, key, initial)
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = PANEL,
        BorderSizePixel = 0
    }, page)
    addCorner(row, 9)
    create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -72, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local button = create("TextButton", {
        Size = UDim2.fromOffset(42, 23),
        Position = UDim2.new(1, -52, 0.5, -11),
        BackgroundColor3 = initial and PINK or OFF,
        Text = "",
        AutoButtonColor = false
    }, row)
    addCorner(button, 12)
    local knob = create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = initial and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0
    }, button)
    addCorner(knob, 9)
    states[key] = initial == true

    local function render()
        local enabled = states[key]
        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled and PINK or OFF
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.12), {
            Position = enabled and UDim2.fromOffset(22, 3) or UDim2.fromOffset(3, 3)
        }):Play()
    end
    button.Activated:Connect(function()
        states[key] = not states[key]
        render()
        print("[MoMo Hub] UI toggle:", key, states[key])
    end)
end

local function actionButton(page, label, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = PANEL,
        Text = label,
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutoButtonColor = true
    }, page)
    addCorner(button, 9)
    addStroke(button, WHITE, 0.9)
    button.Activated:Connect(callback)
    return button
end

local home = makePage("Trang chủ", 1)
local main = makePage("Chính", 2)
local teleport = makePage("Dịch chuyển", 3)
local shop = makePage("Cửa hàng", 4)
local settings = makePage("Cài đặt", 5)
local about = makePage("Thông tin", 6)

infoCard(home, "Xin chào, " .. player.DisplayName,
    "MoMo Hub V4 đã khởi tạo. Dùng thanh bên để chuyển trang; nút MoMo nổi sẽ mở lại cửa sổ khi thu nhỏ.", 82)
section(home, "TRẠNG THÁI")
infoCard(home, "Chế độ giao diện",
    "Đây là bản giao diện client. Các công tắc chỉ lưu trạng thái hiển thị và không tự điều khiển game.", 68)

section(main, "CHỌN KỸ NĂNG")
local skillCard = create("Frame", {
    Size = UDim2.new(1, 0, 0, 76),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, main)
addCorner(skillCard, 10)
local skillState = {Z = true, X = true, C = true, V = true}
local skillCount = create("TextLabel", {
    Position = UDim2.new(1, -112, 0, 7),
    Size = UDim2.fromOffset(100, 18),
    BackgroundTransparency = 1,
    Text = "4 đã chọn",
    TextColor3 = MUTED,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Right
}, skillCard)
local function updateSkillCount()
    local n = 0
    for _, enabled in pairs(skillState) do
        if enabled then n += 1 end
    end
    skillCount.Text = tostring(n) .. " đã chọn"
end
for index, key in ipairs({"Z", "X", "C", "V"}) do
    local skill = create("TextButton", {
        Size = UDim2.fromOffset(42, 30),
        Position = UDim2.fromOffset(12 + (index - 1) * 50, 36),
        BackgroundColor3 = skillState[key] and ON or OFF,
        Text = key,
        TextColor3 = skillState[key] and PINK or WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = false
    }, skillCard)
    addCorner(skill, 7)
    skill.Activated:Connect(function()
        skillState[key] = not skillState[key]
        skill.BackgroundColor3 = skillState[key] and ON or OFF
        skill.TextColor3 = skillState[key] and PINK or WHITE
        updateSkillCount()
        print("[MoMo Hub] Skill selection:", key, skillState[key])
    end)
end

section(main, "CÔNG TẮC GIAO DIỆN (CHƯA KẾT NỐI GAME)")
makeToggle(main, "Tự động câu cá (UI)", "AutoFish", false)
makeToggle(main, "Tự động Boss 1 (UI)", "AutoBoss1", false)
makeToggle(main, "Tự động Boss 2 (UI)", "AutoBoss2", false)
makeToggle(main, "Tự động nhận quà (UI)", "AutoClaim", false)
infoCard(main, "Ghi chú", "Các nút trên chỉ bật/tắt trạng thái giao diện. Không có lệnh executor, RemoteEvent hoặc cơ chế tự động chơi.", 62)

local savedCFrame
section(teleport, "VỊ TRÍ NHÂN VẬT CỦA BẠN")
actionButton(teleport, "Lưu vị trí hiện tại", function()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root then
        savedCFrame = root.CFrame
        print("[MoMo Hub] Position saved.")
    end
end)
actionButton(teleport, "Trở về vị trí đã lưu", function()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and savedCFrame then
        root.CFrame = savedCFrame
    end
end)
infoCard(teleport, "Lưu ý", "Dịch chuyển chỉ tác động lên nhân vật của chính bạn trong môi trường thử nghiệm; game có thể áp dụng kiểm tra server.", 62)

section(shop, "CỬA HÀNG")
infoCard(shop, "Khu vực cửa hàng", "Chưa có API cửa hàng được cung cấp. Hãy kết nối nút này với hệ thống cửa hàng do bạn sở hữu trong Roblox Studio.", 76)

section(settings, "TÙY CHỈNH")
actionButton(settings, "Về Trang chủ", function()
    for _, page in pairs(pages) do page.CanvasPosition = Vector2.zero end
    switchPage("Trang chủ")
end)
actionButton(settings, "Đặt lại lựa chọn kỹ năng", function()
    for key, button in pairs(skillState) do
        skillState[key] = true
    end
    for _, child in ipairs(skillCard:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 = ON
            child.TextColor3 = PINK
        end
    end
    updateSkillCount()
end)
actionButton(settings, "Đóng giao diện", function()
    window.Visible = false
end)

section(about, "THÔNG TIN")
infoCard(about, "MoMo Hub V4", "Bản giao diện client độc lập. Không yêu cầu HubServer hoặc thuộc tính IsAdmin để hiển thị.", 70)
infoCard(about, "Khắc phục sự cố", "Nếu không thấy giao diện, kiểm tra executor có chạy LocalScript ở client và xem log/warn của executor.", 70)

-- Floating reopen button
local floating = create("TextButton", {
    Name = "FloatingMoMo",
    Size = UDim2.fromOffset(58, 58),
    Position = UDim2.new(0, 16, 0.55, 0),
    BackgroundColor3 = PINK,
    Text = "MoMo",
    TextColor3 = WHITE,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = true,
    Visible = false,
    ZIndex = 20
}, gui)
addCorner(floating, 29)
addStroke(floating, WHITE, 0.25)

local function showWindow()
    window.Visible = true
    floating.Visible = false
end
local function hideWindow()
    window.Visible = false
    floating.Visible = true
end
minimize.Activated:Connect(hideWindow)
close.Activated:Connect(hideWindow)
floating.Activated:Connect(showWindow)

-- Drag support for header and floating button (mouse + touch)
local function makeDraggable(handle, target, tapCallback)
    local dragging = false
    local moved = false
    local startInputPosition
    local startTargetPosition
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            activeInput = input
            startInputPosition = input.Position
            startTargetPosition = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - startInputPosition
        if delta.Magnitude > 5 then moved = true end
        if moved then
            target.Position = UDim2.new(
                startTargetPosition.X.Scale,
                startTargetPosition.X.Offset + delta.X,
                startTargetPosition.Y.Scale,
                startTargetPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == activeInput
            or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            if not moved and tapCallback then tapCallback() end
            dragging = false
            activeInput = nil
        end
    end)
end

makeDraggable(header, window, nil)
-- Floating button uses Activated only; no competing drag handler.

switchPage("Trang chủ")
window.Visible = true
floating.Visible = false
gui.Enabled = true
window.Visible = true
floating.Visible = false
gui.Enabled = true
gui.DisplayOrder = 999999
print("[MoMo Hub V4] GUI READY")
end, function(message)
    return tostring(message)
end)

if not __ok then
    warn("[MoMo Hub V4 ERROR] " .. tostring(__err))
    local okPlayers, PlayersService = pcall(function()
        return game:GetService("Players")
    end)
    local localPlayer = okPlayers and PlayersService.LocalPlayer
    local parentGui
    if localPlayer then
        pcall(function() parentGui = localPlayer:WaitForChild("PlayerGui", 5) end)
    end
    if parentGui then
        pcall(function()
            local errorGui = Instance.new("ScreenGui")
            errorGui.Name = "MoMoHubError"
            errorGui.ResetOnSpawn = false
            errorGui.DisplayOrder = 1000000
            errorGui.Parent = parentGui
            local panel = Instance.new("TextLabel")
            panel.Size = UDim2.new(1, -24, 0, 110)
            panel.Position = UDim2.new(0, 12, 0, 45)
            panel.BackgroundColor3 = Color3.fromRGB(75, 10, 25)
            panel.TextColor3 = Color3.new(1, 1, 1)
            panel.TextWrapped = true
            panel.TextSize = 14
            panel.Font = Enum.Font.GothamBold
            panel.Text = "MoMo Hub bị lỗi khi tạo giao diện:\n" .. tostring(__err)
            panel.Parent = errorGui
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 10)
            corner.Parent = panel
        end)
    end
end
