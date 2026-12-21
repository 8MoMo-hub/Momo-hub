--// MOMO HUB - New UI
--// Chỉ là giao diện (UI). Gắn chức năng của bạn vào callback của Toggle / Button / Slider / Dropdown.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local Theme = {
    Bg       = Color3.fromRGB(24, 14, 31),
    Top      = Color3.fromRGB(58, 22, 64),
    Side     = Color3.fromRGB(33, 19, 42),
    Content  = Color3.fromRGB(29, 17, 37),
    Item     = Color3.fromRGB(48, 29, 58),
    ItemHover= Color3.fromRGB(62, 38, 74),
    Accent   = Color3.fromRGB(255, 65, 180),
    Accent2  = Color3.fromRGB(150, 70, 255),
    Text     = Color3.fromRGB(255, 232, 250),
    SubText  = Color3.fromRGB(185, 150, 190),
    Off      = Color3.fromRGB(80, 55, 92),
}

-- ========== Helpers ==========
local function create(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end

local function corner(o, r)
    return create("UICorner", {CornerRadius = UDim.new(0, r or 8)}, o)
end

local function tween(o, props, t)
    TweenService:Create(o, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function getParent()
    local ok = pcall(function() return CoreGui.Name end)
    return ok and CoreGui or Players.LocalPlayer:WaitForChild("PlayerGui")
end

local GUI_NAME = "MOMO_HUB_NEW"
for _, p in ipairs({CoreGui, Players.LocalPlayer:FindFirstChild("PlayerGui")}) do
    if p then
        local old = p:FindFirstChild(GUI_NAME)
        if old then old:Destroy() end
    end
end

-- ========== Window ==========
local Momo = {}

function Momo.CreateWindow(title, subtitle)
    local gui = create("ScreenGui", {
        Name = GUI_NAME,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, getParent())

    local Main = create("Frame", {
        Size = UDim2.fromOffset(660, 420),
        Position = UDim2.new(0.5, -330, 0.5, -210),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(Main, 14)
    create("UIStroke", {Color = Theme.Accent, Thickness = 1.5, Transparency = 0.2}, Main)
    if UIS.TouchEnabled and not UIS.KeyboardEnabled then
        create("UIScale", {Scale = 0.8}, Main)
    end

    -- Top bar
    local Top = create("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundColor3 = Theme.Top,
        BorderSizePixel = 0,
    }, Main)
    create("UIGradient", {
        Color = ColorSequence.new(Theme.Top, Color3.fromRGB(95, 30, 100)),
        Rotation = 0,
    }, Top)

    create("TextLabel", {
        Size = UDim2.new(0, 300, 0, 24),
        Position = UDim2.fromOffset(16, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Top)
    create("TextLabel", {
        Size = UDim2.new(0, 300, 0, 14),
        Position = UDim2.fromOffset(16, 26),
        BackgroundTransparency = 1,
        Text = subtitle or "",
        TextColor3 = Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Top)

    local function topButton(text, xOffset, color)
        local b = create("TextButton", {
            Size = UDim2.fromOffset(32, 28),
            Position = UDim2.new(1, xOffset, 0, 9),
            BackgroundColor3 = color,
            Text = text,
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamBold,
            TextSize = 18,
            AutoButtonColor = false,
        }, Top)
        corner(b, 8)
        b.MouseEnter:Connect(function() tween(b, {BackgroundTransparency = 0.25}) end)
        b.MouseLeave:Connect(function() tween(b, {BackgroundTransparency = 0}) end)
        return b
    end
    local MinBtn = topButton("–", -78, Color3.fromRGB(110, 50, 130))
    local CloseBtn = topButton("×", -40, Color3.fromRGB(190, 45, 110))

    -- Body
    local Body = create("Frame", {
        Position = UDim2.fromOffset(0, 46),
        Size = UDim2.new(1, 0, 1, -46),
        BackgroundTransparency = 1,
    }, Main)

    local Sidebar = create("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.new(0, 150, 1, -20),
        BackgroundColor3 = Theme.Side,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, Body)
    corner(Sidebar, 10)
    create("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, Sidebar)
    create("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, Sidebar)

    local Content = create("Frame", {
        Position = UDim2.fromOffset(170, 10),
        Size = UDim2.new(1, -180, 1, -20),
        BackgroundColor3 = Theme.Content,
        BorderSizePixel = 0,
    }, Body)
    corner(Content, 10)

    -- Toast
    local function notify(text)
        local t = create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, 40),
            Size = UDim2.fromOffset(240, 32),
            BackgroundColor3 = Theme.Accent,
            Text = text,
            TextColor3 = Color3.new(1, 1, 1),
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            ZIndex = 10,
        }, Main)
        corner(t, 8)
        tween(t, {Position = UDim2.new(0.5, 0, 1, -12)}, 0.25)
        task.delay(2, function()
            tween(t, {Position = UDim2.new(0.5, 0, 1, 40)}, 0.25)
            task.wait(0.3)
            t:Destroy()
        end)
    end

    -- Drag
    do
        local dragging, dragStart, startPos
        Top.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, i.Position, Main.Position
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - dragStart
                Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    -- Minimize / Close / Hotkey
    local minimized = false
    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        tween(Main, {Size = minimized and UDim2.fromOffset(660, 46) or UDim2.fromOffset(660, 420)}, 0.25)
    end)
    CloseBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
    UIS.InputBegan:Connect(function(i, gpe)
        if not gpe and i.KeyCode == Enum.KeyCode.RightShift then
            Main.Visible = not Main.Visible
        end
    end)

    -- ========== Tabs ==========
    local Window = {Tabs = {}, Notify = notify}
    local order = 0

    local function selectTab(name)
        for n, t in pairs(Window.Tabs) do
            local on = n == name
            t.Page.Visible = on
            tween(t.Button, {BackgroundColor3 = on and Theme.Accent or Theme.Item}, 0.15)
            tween(t.Button, {TextTransparency = on and 0 or 0.25}, 0.15)
        end
    end

    function Window:AddTab(name)
        order += 1
        local btn = create("TextButton", {
            Size = UDim2.new(1, -14, 0, 34),
            BackgroundColor3 = Theme.Item,
            Text = name,
            TextColor3 = Theme.Text,
            TextTransparency = 0.25,
            Font = Enum.Font.GothamMedium,
            TextSize = 13,
            AutoButtonColor = false,
            LayoutOrder = order,
        }, Sidebar)
        corner(btn, 8)

        local page = create("ScrollingFrame", {
            Position = UDim2.fromOffset(10, 10),
            Size = UDim2.new(1, -20, 1, -20),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Visible = false,
        }, Content)
        create("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        create("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, page)

        local Tab = {Button = btn, Page = page}
        Window.Tabs[name] = Tab
        btn.MouseButton1Click:Connect(function() selectTab(name) end)

        local function row(height)
            local r = create("Frame", {
                Size = UDim2.new(1, 0, 0, height or 38),
                BackgroundColor3 = Theme.Item,
                BorderSizePixel = 0,
            }, page)
            corner(r, 8)
            return r
        end

        local function rowLabel(parent, text, width)
            return create("TextLabel", {
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(width or 1, -24, 0, 38),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Theme.Text,
                Font = Enum.Font.Gotham,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, parent)
        end

        function Tab:Section(text)
            create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = string.upper(text),
                TextColor3 = Theme.Accent,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, page)
        end

        function Tab:Label(text)
            local r = row(34)
            local l = rowLabel(r, text)
            l.Size = UDim2.new(1, -24, 1, 0)
            return {Set = function(_, t) l.Text = t end}
        end

        -- Thẻ thông tin (Level, Balance, ...): trả về :Set(value)
        function Tab:InfoGrid(names)
            local holder = create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, page)
            create("UIGridLayout", {
                CellSize = UDim2.new(0.5, -4, 0, 46),
                CellPadding = UDim2.fromOffset(8, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, holder)

            local cards = {}
            for i, n in ipairs(names) do
                local c = create("Frame", {
                    BackgroundColor3 = Theme.Item,
                    BorderSizePixel = 0,
                    LayoutOrder = i,
                }, holder)
                corner(c, 8)
                create("Frame", {
                    Size = UDim2.new(0, 3, 1, -16),
                    Position = UDim2.fromOffset(0, 8),
                    BackgroundColor3 = Theme.Accent,
                    BorderSizePixel = 0,
                }, c)
                create("TextLabel", {
                    Position = UDim2.fromOffset(12, 5),
                    Size = UDim2.new(1, -16, 0, 16),
                    BackgroundTransparency = 1,
                    Text = n,
                    TextColor3 = Theme.SubText,
                    Font = Enum.Font.Gotham,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, c)
                local v = create("TextLabel", {
                    Position = UDim2.fromOffset(12, 22),
                    Size = UDim2.new(1, -16, 0, 18),
                    BackgroundTransparency = 1,
                    Text = "-",
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.GothamBold,
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, c)
                cards[n] = v
            end
            return {Set = function(_, name, value) if cards[name] then cards[name].Text = tostring(value) end end}
        end

        function Tab:Button(text, cb)
            local r = row(38)
            local b = create("TextButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = text,
                TextColor3 = Theme.Text,
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
            }, r)
            b.MouseEnter:Connect(function() tween(r, {BackgroundColor3 = Theme.ItemHover}) end)
            b.MouseLeave:Connect(function() tween(r, {BackgroundColor3 = Theme.Item}) end)
            b.MouseButton1Click:Connect(function()
                tween(r, {BackgroundColor3 = Theme.Accent}, 0.08)
                task.delay(0.1, function() tween(r, {BackgroundColor3 = Theme.Item}) end)
                if cb then task.spawn(cb) end
            end)
        end

        function Tab:Toggle(text, default, cb)
            local r = row(38)
            rowLabel(r, text, 1)
            local state = default and true or false
            local track = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(40, 20),
                BackgroundColor3 = state and Theme.Accent or Theme.Off,
                BorderSizePixel = 0,
            }, r)
            corner(track, 10)
            local knob = create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
            }, track)
            corner(knob, 8)

            local function set(v, fire)
                state = v
                tween(track, {BackgroundColor3 = v and Theme.Accent or Theme.Off})
                tween(knob, {Position = v and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)})
                if fire and cb then task.spawn(cb, v) end
            end
            create("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, r)
                .MouseButton1Click:Connect(function() set(not state, true) end)

            return {Set = function(_, v) set(v, true) end, Get = function() return state end}
        end

        function Tab:Slider(text, min, max, default, cb)
            local r = row(54)
            rowLabel(r, text, 0.7).Size = UDim2.new(0.7, -12, 0, 30)
            local valLabel = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(60, 30),
                BackgroundTransparency = 1,
                Text = tostring(default),
                TextColor3 = Theme.Accent,
                Font = Enum.Font.GothamBold,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Right,
            }, r)
            local bar = create("Frame", {
                Position = UDim2.new(0, 12, 0, 36),
                Size = UDim2.new(1, -24, 0, 6),
                BackgroundColor3 = Theme.Off,
                BorderSizePixel = 0,
            }, r)
            corner(bar, 3)
            local fill = create("Frame", {
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
            }, bar)
            corner(fill, 3)
            create("UIGradient", {Color = ColorSequence.new(Theme.Accent, Theme.Accent2)}, fill)

            local dragging = false
            local function update(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                local v = math.floor(min + (max - min) * rel + 0.5)
                fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
                valLabel.Text = tostring(v)
                if cb then task.spawn(cb, v) end
            end
            r.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    update(i.Position.X)
                end
            end)
            UIS.InputChanged:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                    update(i.Position.X)
                end
            end)
            UIS.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end)
        end

        function Tab:Dropdown(text, options, default, cb)
            local r = row(38)
            r.ClipsDescendants = true
            local head = create("TextButton", {
                Size = UDim2.new(1, 0, 0, 38),
                BackgroundTransparency = 1,
                Text = "",
            }, r)
            local l = rowLabel(head, text .. ": " .. tostring(default or "..."), 1)
            local arrow = create("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(20, 38),
                BackgroundTransparency = 1,
                Text = "▾",
                TextColor3 = Theme.Accent,
                Font = Enum.Font.GothamBold,
                TextSize = 16,
            }, head)

            local list = create("Frame", {
                Position = UDim2.fromOffset(0, 38),
                Size = UDim2.new(1, 0, 0, #options * 30),
                BackgroundTransparency = 1,
            }, r)
            create("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, list)

            local open = false
            for i, opt in ipairs(options) do
                local ob = create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundColor3 = Theme.ItemHover,
                    BackgroundTransparency = 0.5,
                    Text = tostring(opt),
                    TextColor3 = Theme.Text,
                    Font = Enum.Font.Gotham,
                    TextSize = 12,
                    AutoButtonColor = false,
                    LayoutOrder = i,
                }, list)
                ob.MouseButton1Click:Connect(function()
                    l.Text = text .. ": " .. tostring(opt)
                    open = false
                    tween(r, {Size = UDim2.new(1, 0, 0, 38)})
                    arrow.Text = "▾"
                    if cb then task.spawn(cb, opt) end
                end)
            end
            head.MouseButton1Click:Connect(function()
                open = not open
                arrow.Text = open and "▴" or "▾"
                tween(r, {Size = UDim2.new(1, 0, 0, open and (38 + #options * 30) or 38)})
            end)
        end

        if next(Window.Tabs) and not Window._selected then
            Window._selected = true
            selectTab(name)
        end
        return Tab
    end

    function Window:Select(name) selectTab(name) end

    return Window
end

-- ========== Dựng giao diện Momo Hub ==========
local Window = Momo.CreateWindow("MOMO HUB", "Heavyweight Fishing")

local Home = Window:AddTab("Home")
local info = Home:InfoGrid({
    "Level", "Balance", "Session", "Rod", "Crystal", "Essence", "Bait",
    "Fish Caught", "Ticket", "Trait Reroll", "Heaviest Fish", "Base HP",
})

for _, name in ipairs({"Fishing", "Quests", "Limited Event", "Boss", "Teleport", "Shop", "Upgrade", "Misc", "Setting"}) do
    Window:AddTab(name):Label(name .. " - No functions")
end

Window:Select("Home")

-- ========== Số liệu Home (chỉ các giá trị đã xác nhận từ script gốc) ==========
-- Dữ liệu game: ReplicatedStorage.Data[UserId]
local RS = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local sessionStart = os.clock()

local function fmt(n)
    n = tonumber(n)
    if not n then return tostring(n) end
    for _, u in ipairs({{1e12, "T"}, {1e9, "B"}, {1e6, "M"}, {1e3, "K"}}) do
        if math.abs(n) >= u[1] then return string.format("%.2f%s", n / u[1], u[2]) end
    end
    return tostring(math.floor(n))
end

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local data = RS:FindFirstChild("Data")
            local d = data and data:FindFirstChild(tostring(LocalPlayer.UserId))
            if not d then return end

            local lvl = d:FindFirstChild("Level")
            lvl = lvl and lvl:FindFirstChild("Level")
            local cash, crystal, ticket, rod =
                d:FindFirstChild("Cash"), d:FindFirstChild("Crystal"),
                d:FindFirstChild("Ticket"), d:FindFirstChild("FishingRod")

            if lvl then info:Set("Level", fmt(lvl.Value)) end
            if cash then info:Set("Balance", fmt(cash.Value)) end
            if crystal then info:Set("Crystal", fmt(crystal.Value)) end
            if ticket then info:Set("Ticket", fmt(ticket.Value)) end
            if rod and rod.Value ~= "" then info:Set("Rod", rod.Value) end

            local s = math.floor(os.clock() - sessionStart)
            info:Set("Session", string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60))
        end)
    end
end)
