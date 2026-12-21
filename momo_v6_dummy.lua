--[[
    MoMo Hub - UI test (chi co giao dien, callback la stub)
    Dung de test Executor: chay file nay, UI se hien thi.
    Gan logic game vao cac ham callback "onChange" / "onClick" ben duoi.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

----------------------------------------------------------------
-- Parent + don dep ban cu
----------------------------------------------------------------
local function getParent()
    local ok, res = pcall(function()
        return (gethui and gethui()) or CoreGui
    end)
    if ok and res then return res end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getParent()
local old = parent:FindFirstChild("MoMoHubUI")
if old then old:Destroy() end

----------------------------------------------------------------
-- Theme
----------------------------------------------------------------
local C = {
    header  = Color3.fromRGB(122, 0, 70),
    side    = Color3.fromRGB(122, 0, 70),
    content = Color3.fromRGB(184, 18, 116),
    card    = Color3.fromRGB(196, 26, 126),
    stroke  = Color3.fromRGB(232, 120, 190),
    white   = Color3.fromRGB(255, 255, 255),
    accent  = Color3.fromRGB(160, 0, 100),
    green   = Color3.fromRGB(140, 255, 175),
    yellow  = Color3.fromRGB(255, 214, 90),
    cyan    = Color3.fromRGB(80, 190, 255),
    purple  = Color3.fromRGB(190, 150, 255),
    off     = Color3.fromRGB(228, 128, 190),
}

local function new(class, props, par)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    if par then o.Parent = par end
    return o
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function stroke(o, col, t, tr)
    return new("UIStroke", {Color = col or C.stroke, Thickness = t or 1, Transparency = tr or 0.3}, o)
end
local function label(par, text, size, col, bold, pos, sz, align)
    return new("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextSize = size or 16,
        TextColor3 = col or C.white,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        Position = pos or UDim2.new(0, 0, 0, 0),
        Size = sz or UDim2.new(1, 0, 1, 0),
    }, par)
end

local function makeDraggable(handle, target)
    local dragging, startPos, startInput
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startInput, startPos = true, i.Position, target.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

----------------------------------------------------------------
-- State (doc/ghi tu script khac qua getgenv().MoMoHub)
----------------------------------------------------------------
local Hub = {
    Settings = {DummyData = true},
    Dummy = {},   -- stat nao dang dung du lieu gia: Hub.Dummy["Level"] = true
    Stats = {
        Level = "0", Balance = "0", Rod = "-", Crystal = "0", Essence = "0",
        Bait = "-", ["Fish Caught"] = "-", Ticket = "0", ["Trait Reroll"] = "0",
        ["Heaviest Fish"] = "-", ["Base HP"] = "0",
    },
}
pcall(function() getgenv().MoMoHub = Hub end)

----------------------------------------------------------------
-- ScreenGui + khung chinh
----------------------------------------------------------------
local gui = new("ScreenGui", {
    Name = "MoMoHubUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
}, parent)

local main = new("Frame", {
    Name = "Main", Size = UDim2.fromOffset(600, 390),
    Position = UDim2.new(0.5, -300, 0.5, -195),
    BackgroundColor3 = C.content, ClipsDescendants = true,
}, gui)
corner(main, 14)
stroke(main, Color3.fromRGB(110, 140, 170), 1.5, 0.2)

-- Header
local header = new("Frame", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.header, BorderSizePixel = 0}, main)
new("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.stroke, BackgroundTransparency = 0.3, BorderSizePixel = 0}, header)
new("Frame", {Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(15, 14),
    BackgroundColor3 = C.white, BorderSizePixel = 0}, header)
label(header, "MoMo Hub", 18, C.white, true, UDim2.fromOffset(27, 0), UDim2.new(0, 200, 1, 0))
label(header, "Heavyweight Fishing", 15, C.white, false, UDim2.new(1, -330, 0, 0),
    UDim2.new(0, 220, 1, 0), Enum.TextXAlignment.Right)

local function headerBtn(text, xOff)
    local b = new("TextButton", {
        Text = text, TextSize = 18, Font = Enum.Font.GothamBold, TextColor3 = C.white,
        BackgroundColor3 = C.card, AutoButtonColor = true,
        Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xOff, 0, 9),
    }, header)
    corner(b, 7)
    return b
end
local btnMin = headerBtn("–", -66)
local btnClose = headerBtn("×", -34)

makeDraggable(header, main)

-- Sidebar
local side = new("Frame", {Size = UDim2.new(0, 140, 1, -44), Position = UDim2.fromOffset(0, 44),
    BackgroundColor3 = C.side, BorderSizePixel = 0}, main)
local sideList = new("ScrollingFrame", {Size = UDim2.new(1, -16, 1, -60), Position = UDim2.fromOffset(8, 8),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, side)
new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sideList)

new("Frame", {Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 1, -52),
    BackgroundColor3 = C.stroke, BackgroundTransparency = 0.3, BorderSizePixel = 0}, side)
local avatar = new("Frame", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 12, 1, -42),
    BackgroundColor3 = C.accent}, side)
corner(avatar, 16)
local head = new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.fromOffset(10, 5),
    BackgroundColor3 = Color3.fromRGB(205, 160, 110)}, avatar)
corner(head, 6)
local body = new("Frame", {Size = UDim2.fromOffset(20, 12), Position = UDim2.fromOffset(6, 19),
    BackgroundColor3 = Color3.fromRGB(125, 85, 55)}, avatar)
corner(body, 8)

-- Content area
local contentArea = new("Frame", {Size = UDim2.new(1, -140, 1, -44), Position = UDim2.fromOffset(140, 44),
    BackgroundColor3 = C.content, BorderSizePixel = 0}, main)
new("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new(Color3.fromRGB(194, 22, 124), Color3.fromRGB(150, 6, 92)),
}, contentArea)

----------------------------------------------------------------
-- Tab system
----------------------------------------------------------------
local pages, tabButtons = {}, {}
local currentTab

local function selectTab(name)
    currentTab = name
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, b in pairs(tabButtons) do
        local on = (n == name)
        b.BackgroundColor3 = on and C.white or C.card
        b.TextColor3 = on and C.accent or C.white
        b.Font = on and Enum.Font.GothamBold or Enum.Font.Gotham
    end
end

local function createTab(name, order)
    local b = new("TextButton", {
        Text = "  " .. name, TextSize = 16, Font = Enum.Font.Gotham, TextColor3 = C.white,
        TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
        BackgroundColor3 = C.card, Size = UDim2.new(1, 0, 0, 34), LayoutOrder = order,
    }, sideList)
    corner(b, 10)
    tabButtons[name] = b

    local page = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = C.stroke,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
    }, contentArea)
    new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 14),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 14)}, page)
    new("UIListLayout", {Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    pages[name] = page

    local title = new("TextLabel", {
        Text = name, TextSize = 26, Font = Enum.Font.GothamBold, TextColor3 = C.white,
        BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 34), LayoutOrder = 0,
    }, page)

    b.MouseButton1Click:Connect(function() selectTab(name) end)
    return page
end

----------------------------------------------------------------
-- Components
----------------------------------------------------------------
local orderCounter = 0
local function nextOrder() orderCounter += 1 return orderCounter end

local function Section(page, text)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
    local dot = new("Frame", {Size = UDim2.fromOffset(7, 7), Position = UDim2.fromOffset(4, 8),
        BackgroundColor3 = C.white}, f)
    corner(dot, 4)
    label(f, string.upper(text), 15, C.white, true, UDim2.fromOffset(22, 0), UDim2.new(1, -22, 1, 0))
end

local function Card(page, height)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, height or 40), BackgroundColor3 = C.card,
        LayoutOrder = nextOrder()}, page)
    corner(f, 12)
    stroke(f)
    return f
end

local function Toggle(page, text, default, key, onChange)
    local row = Card(page, 40)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(1, -90, 1, 0))
    local track = new("TextButton", {Text = "", AutoButtonColor = false,
        Size = UDim2.fromOffset(52, 28), Position = UDim2.new(1, -64, 0.5, -14),
        BackgroundColor3 = C.off}, row)
    corner(track, 14)
    local knob = new("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = C.white}, track)
    corner(knob, 11)
    local dot = new("Frame", {Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = C.accent, Visible = false}, knob)
    corner(dot, 5)

    local state = default and true or false
    local function render(animate)
        local goal = {Position = state and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3)}
        if animate then TweenService:Create(knob, TweenInfo.new(0.15), goal):Play() else knob.Position = goal.Position end
        track.BackgroundColor3 = state and C.accent or C.off
        dot.Visible = state
    end
    render(false)
    Hub.Settings[key or text] = state
    local function set(v, silent)
        state = v and true or false
        Hub.Settings[key or text] = state
        render(true)
        if onChange and not silent then task.spawn(onChange, state) end
    end
    track.MouseButton1Click:Connect(function() set(not state) end)
    return {Set = set}
end

local function Dropdown(page, text, options, default, key, onChange)
    local container = new("Frame", {Size = UDim2.new(1, 0, 0, 40), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, container)

    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, LayoutOrder = 1}, container)
    corner(row, 12); stroke(row)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(0.5, 0, 1, 0))

    local sel = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(205, 55, 150),
        Size = UDim2.new(0, 150, 0, 28), Position = UDim2.new(1, -162, 0.5, -14),
    }, row)
    corner(sel, 8); stroke(sel, C.white, 1, 0.6)
    local selText = label(sel, default or "Select...", 14, C.white, false, UDim2.fromOffset(10, 0), UDim2.new(1, -30, 1, 0))
    label(sel, "⌄", 16, C.white, false, UDim2.new(1, -24, 0, -2), UDim2.fromOffset(20, 28), Enum.TextXAlignment.Center)

    local list = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.card, Visible = false, LayoutOrder = 2}, container)
    corner(list, 12); stroke(list)
    new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, list)
    new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, list)

    Hub.Settings[key or text] = default

    local function setOptions(opts, selected)
        for _, ch in ipairs(list:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        for i, opt in ipairs(opts) do
            local ob = new("TextButton", {Text = "  " .. opt, TextSize = 14, Font = Enum.Font.Gotham,
                TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i}, list)
            ob.MouseButton1Click:Connect(function()
                selText.Text = opt
                Hub.Settings[key or text] = opt
                list.Visible = false
                if onChange then task.spawn(onChange, opt) end
            end)
        end
        if selected ~= nil then
            selText.Text = selected
            Hub.Settings[key or text] = selected
        end
    end
    setOptions(options)

    sel.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
    return {SetOptions = setOptions}
end

local function Slider(page, text, min, max, default, decimals, key, onChange)
    local row = Card(page, 40)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(0.5, 0, 1, 0))
    local fmt = "%." .. (decimals or 2) .. "f"
    local val = label(row, string.format(fmt, default), 14, C.white, false,
        UDim2.new(1, -250, 0, 0), UDim2.fromOffset(50, 40), Enum.TextXAlignment.Right)
    local track = new("Frame", {Size = UDim2.fromOffset(190, 10), Position = UDim2.new(1, -198, 0.5, -5),
        BackgroundColor3 = C.off}, row)
    corner(track, 5)
    local fill = new("Frame", {Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BackgroundColor3 = C.white}, track)
    corner(fill, 5)

    Hub.Settings[key or text] = default
    local dragging = false
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = min + (max - min) * rel
        local m = 10 ^ (decimals or 2)
        v = math.floor(v * m + 0.5) / m
        fill.Size = UDim2.new(rel, 0, 1, 0)
        val.Text = string.format(fmt, v)
        Hub.Settings[key or text] = v
        if onChange then task.spawn(onChange, v) end
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; setFromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function ButtonRow(page, text, btnText, onClick)
    local row = Card(page, 40)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(1, -110, 1, 0))
    local b = new("TextButton", {Text = btnText or "Run", TextSize = 15, Font = Enum.Font.GothamBold,
        TextColor3 = C.accent, BackgroundColor3 = C.white, AutoButtonColor = true,
        Size = UDim2.fromOffset(74, 28), Position = UDim2.new(1, -86, 0.5, -14)}, row)
    corner(b, 8)
    b.MouseButton1Click:Connect(function() if onClick then task.spawn(onClick) end end)
end

----------------------------------------------------------------
-- HOME
----------------------------------------------------------------
local home = createTab("Home", 1)
Section(home, "Session")

local grid = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = nextOrder()}, home)
new("UIGridLayout", {CellSize = UDim2.new(0.333, -6, 0, 46), CellPadding = UDim2.fromOffset(8, 8),
    SortOrder = Enum.SortOrder.LayoutOrder}, grid)

local statColors = {
    Level = C.white, Balance = C.green, Rod = C.yellow, Crystal = C.cyan, Essence = C.white,
    Bait = C.green, ["Fish Caught"] = C.yellow, Ticket = C.purple, ["Trait Reroll"] = C.yellow,
    ["Heaviest Fish"] = C.yellow, ["Base HP"] = C.yellow,
}
local statOrder = {"Level", "Balance", "Session", "Rod", "Crystal", "Essence", "Bait",
    "Fish Caught", "Ticket", "Trait Reroll", "Heaviest Fish", "Base HP"}
local statLabels = {}

for i, name in ipairs(statOrder) do
    local c = new("Frame", {BackgroundColor3 = C.card, LayoutOrder = i}, grid)
    corner(c, 12); stroke(c)
    label(c, name, 14, C.white, false, UDim2.fromOffset(10, 3), UDim2.new(1, -10, 0, 18))
    statLabels[name] = label(c, "", 19, statColors[name] or C.green, true,
        UDim2.fromOffset(10, 21), UDim2.new(1, -10, 0, 22))
end

local function refreshStats()
    for name, lbl in pairs(statLabels) do
        if name ~= "Session" then
            lbl.Text = tostring(Hub.Stats[name] or "0")
            lbl.TextTransparency = Hub.Dummy[name] and 0.35 or 0   -- mo nhe = du lieu gia
        end
    end
end
refreshStats()
function Hub.SetStat(name, value) Hub.Stats[name] = value; refreshStats() end

----------------------------------------------------------------
-- Home: doc chi so cua chinh nguoi choi (leaderstats / Attributes) de hien thi
----------------------------------------------------------------
local function fmtNum(v)
    if type(v) ~= "number" then return tostring(v) end
    local units = {"", "K", "M", "B", "T", "Qa"}
    local i = 1
    while math.abs(v) >= 1000 and i < #units do v = v / 1000; i = i + 1 end
    if i == 1 then return tostring(math.floor(v)) end
    return string.format("%.2f%s", v, units[i])
end

-- Ten co the chua dung 100% voi game: sua alias o day neu o nao van trong
local statAliases = {
    Level = {"level", "lv", "lvl"},
    Balance = {"balance", "cash", "money", "coins", "gold"},
    Rod = {"rod", "equippedrod", "currentrod"},
    Crystal = {"crystal", "crystals", "gems", "gem"},
    Essence = {"essence", "essences"},
    Bait = {"bait", "equippedbait", "currentbait"},
    ["Fish Caught"] = {"fishcaught", "caught", "fish", "totalcaught"},
    Ticket = {"ticket", "tickets"},
    ["Trait Reroll"] = {"traitreroll", "reroll", "rerolls", "traitrerolls"},
    ["Heaviest Fish"] = {"heaviestfish", "heaviest", "biggestfish", "maxweight"},
    ["Base HP"] = {"basehp", "hp", "health", "maxhealth"},
}

local readOwnStats

local STAT_DEFAULTS = {
    Level = "0", Balance = "0", Rod = "-", Crystal = "0", Essence = "0", Bait = "-",
    ["Fish Caught"] = "-", Ticket = "0", ["Trait Reroll"] = "0", ["Heaviest Fish"] = "-", ["Base HP"] = "0",
}

-- Bat/tat du lieu gia: chi lap vao cac chi so game that chua doc duoc
Toggle(home, "Dummy Data (gia lap)", true, "DummyData", function(on)
    if not on then
        for stat in pairs(Hub.Dummy) do Hub.Stats[stat] = STAT_DEFAULTS[stat] end
        Hub.Dummy = {}
    end
    pcall(readOwnStats)
end)

----------------------------------------------------------------
-- Duong dan that cua game Heavyweight Fishing (lay tu dump cua ban)
----------------------------------------------------------------
local function byPath(root, path)
    local cur = root
    for part in tostring(path):gmatch("[^%.]+") do
        cur = cur and cur:FindFirstChild(part)
        if not cur then return nil end
    end
    return cur
end

local function textAt(root, path)
    local o = byPath(root, path)
    if o and (o:IsA("TextLabel") or o:IsA("TextButton")) then return o.Text end
    return nil
end

local KNOWN_TEXT = {
    Balance = "MainGui.Main.Stats.Cash.Value",
    Crystal = "MainGui.Main.Stats.Crystal.Value",
    Ticket = "MainGui.Main.Stats.Ticket.Value",
    Essence = "MainGui.Main.Stats.EssenceOrb.Value",
    ["Trait Reroll"] = "MainGui.Menu.Trait.Enchant.SkillUpgrade.Ingredient.Number",
}

local kgMul = {[""] = 1, K = 1e3, M = 1e6, B = 1e9, T = 1e12}

local function readKnown(pg, found)
    for stat, path in pairs(KNOWN_TEXT) do
        local t = textAt(pg, path)
        if t and t ~= "" then found[stat] = t end
    end
    -- Level: "Level: 2500 [Maxed]"
    local lv = textAt(pg, "MainGui.Level.Value")
    if lv then
        local n = lv:match("(%d[%d,]*)")
        if n then found.Level = (n:gsub(",", "")) end
    end
    -- Rod dang cam: muc co Tip = "Equipped"
    local rods = byPath(pg, "Fisher_GUI.Fisher.Fisher_Inventory.Menu.Rod")
    if rods then
        for _, c in ipairs(rods:GetChildren()) do
            if c.Name ~= "Template" then
                local tip = textAt(c, "Frame.Tip")
                if tip == "Equipped" then
                    local title = textAt(c, "Frame.Title")
                    if title then found.Rod = title end
                    break
                end
            end
        end
    end
    -- Bait dang trang bi: anh trong o Slot trung voi anh cua moi nao trong tui do
    local baitMenu = byPath(pg, "Fisher_GUI.Fisher.Fisher_Inventory.Menu.Bait")
    local slot = byPath(pg, "Fisher_GUI.Fisher.Slot")
    if baitMenu and slot then
        local byImage = {}
        for _, item in ipairs(baitMenu:GetChildren()) do
            if item.Name ~= "Template" then
                local title = textAt(item, "Button.Title")
                if title then
                    for _, d in ipairs(item:GetDescendants()) do
                        if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" then
                            byImage[d.Image] = byImage[d.Image] or title
                        end
                    end
                end
            end
        end
        for _, d in ipairs(slot:GetDescendants()) do
            if (d:IsA("ImageLabel") or d:IsA("ImageButton")) and d.Image ~= "" and byImage[d.Image] then
                found.Bait = byImage[d.Image]
                break
            end
        end
    end
    -- Heaviest Fish: ca nang nhat dang co tren hotbar, vd "Vermilion Birdblood (78.11M KG)"
    local list = byPath(pg, "MainGui.Main.Hotbar.List")
    if list then
        local best, bestText = -1, nil
        for _, c in ipairs(list:GetChildren()) do
            local t = textAt(c, "Title")
            if t then
                local num, unit = t:match("%(([%d%.]+)%s*([KMBT]?)%s*KG%)")
                if num then
                    local w = tonumber(num) * (kgMul[unit] or 1)
                    if w > best then best = w; bestText = num .. unit .. " KG" end
                end
            end
        end
        if bestText then found["Heaviest Fish"] = bestText end
    end
end


----------------------------------------------------------------
-- Calibrate: nhap so ban dang thay trong game -> script tu tim nguon du lieu do
----------------------------------------------------------------
local HttpService = game:GetService("HttpService")
Hub.Map = {}   -- stat -> {kind = "inst"|"attr", path = "...", attr = "...", ref = Instance}

local function resolvePath(path)
    local cur = game
    for part in tostring(path):gmatch("[^%.]+") do
        cur = cur and cur:FindFirstChild(part)
        if not cur then return nil end
    end
    return cur
end

local function getMapped(e)
    local inst = e.ref
    if not inst or not inst.Parent then
        inst = resolvePath(e.path)
        e.ref = inst
    end
    if not inst then return nil end
    if e.kind == "attr" then return inst:GetAttribute(e.attr) end
    if e.kind == "prop" then
        local ok, v = pcall(function() return inst[e.prop] end)
        return ok and v or nil
    end
    if inst:IsA("ValueBase") then return inst.Value end
    if inst:IsA("TextLabel") or inst:IsA("TextButton") then
        if e.numIdx then
            local i = 0
            for tok in inst.Text:gmatch("%d[%d,%.]*") do
                i = i + 1
                if i == e.numIdx then return (tok:gsub("[,%.]+$", "")) end
            end
            return nil
        end
        return inst.Text
    end
    return nil
end

local function saveMap()
    pcall(function()
        if not writefile then return end
        local t = {}
        for stat, e in pairs(Hub.Map) do
            if not e.volatile then
                t[stat] = {kind = e.kind, path = e.path, attr = e.attr, prop = e.prop, numIdx = e.numIdx}
            end
        end
        writefile("MoMoHub_map.json", HttpService:JSONEncode(t))
    end)
end

local function loadMap()
    pcall(function()
        if not (isfile and readfile and isfile("MoMoHub_map.json")) then return end
        for stat, e in pairs(HttpService:JSONDecode(readfile("MoMoHub_map.json"))) do
            Hub.Map[stat] = {kind = e.kind, path = e.path, attr = e.attr, prop = e.prop, numIdx = e.numIdx}
        end
    end)
end
loadMap()

local function digitsOnly(v)
    local d = tostring(v):gsub("[^%d]", "")
    return d
end
local function sameValue(a, b)
    local sa, sb = tostring(a):lower():gsub("^%s+", ""):gsub("%s+$", ""), tostring(b):lower()
    if sa == sb then return true end
    local da, db = digitsOnly(a), digitsOnly(b)
    return da ~= "" and da == db and tostring(a):match("^[%d,%.%s]+$") ~= nil
end

local function skipGui(g)
    return g:IsDescendantOf(gui) or (Hub.SkipRoot ~= nil and g:IsDescendantOf(Hub.SkipRoot))
end

-- Chon nguon hop ly nhat: ten khop alias + uu tien ValueBase/Attribute hon la chu tren HUD
local function pickSource(stat, list)
    local keys = {}
    for _, a in ipairs(statAliases[stat] or {}) do table.insert(keys, a) end
    local full = stat:lower():gsub("%s", "")
    table.insert(keys, full)
    local best, bestScore
    for _, sr in ipairs(list) do
        local nm = tostring(sr.attr or (sr.ref and sr.ref.Name) or ""):lower():gsub("[%s_%-]", "")
        local score = 0
        for _, k in ipairs(keys) do
            if nm == k then score = math.max(score, 4)
            elseif nm:find(k, 1, true) then score = math.max(score, 3) end
        end
        local isText = sr.kind == "inst" and sr.ref and (sr.ref:IsA("TextLabel") or sr.ref:IsA("TextButton"))
        if not isText then score = score + 1 end
        if not bestScore or score > bestScore then best, bestScore = sr, score end
    end
    return best
end

-- Tim moi nguon co gia tri == target. Tra ve danh sach {kind, ref, attr}
local function findSources(target)
    local lp = Players.LocalPlayer
    local res = {}
    for _, v in ipairs(lp:GetDescendants()) do
        if v:IsA("ValueBase") and sameValue(target, v.Value) then
            table.insert(res, {kind = "inst", ref = v, path = v:GetFullName()})
        end
    end
    for k, v in pairs(lp:GetAttributes()) do
        if sameValue(target, v) then
            table.insert(res, {kind = "attr", ref = lp, attr = k, path = lp:GetFullName()})
        end
    end
    local ch = lp.Character
    if ch then
        for k, v in pairs(ch:GetAttributes()) do
            if sameValue(target, v) then
                table.insert(res, {kind = "attr", ref = ch, attr = k, path = ch:GetFullName()})
            end
        end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if hum then
            for _, prop in ipairs({"MaxHealth", "Health"}) do
                if sameValue(target, hum[prop]) then
                    table.insert(res, {kind = "prop", ref = hum, prop = prop, path = hum:GetFullName()})
                end
            end
            for k, v in pairs(hum:GetAttributes()) do
                if sameValue(target, v) then
                    table.insert(res, {kind = "attr", ref = hum, attr = k, path = hum:GetFullName()})
                end
            end
        end
    end
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetDescendants()) do
            if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" and #g.Text < 40
                and not skipGui(g) and sameValue(target, g.Text) then
                table.insert(res, {kind = "inst", ref = g, path = g:GetFullName()})
            end
        end
    end
    -- Neu khong co nguon khop nguyen van: tim label co chua so do trong cau
    if #res == 0 and tostring(target):match("^[%d,%.%s]+$") and pg then
        local dt = digitsOnly(target)
        for _, g in ipairs(pg:GetDescendants()) do
            if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" and #g.Text < 80
                and not skipGui(g) then
                local i = 0
                for tok in g.Text:gmatch("%d[%d,%.]*") do
                    i = i + 1
                    if digitsOnly(tok) == dt then
                        table.insert(res, {kind = "inst", ref = g, path = g:GetFullName(), numIdx = i})
                        break
                    end
                end
            end
        end
    end
    return res
end

function Hub.Calibrate(input)
    local report = {}
    for line in tostring(input):gmatch("[^\r\n]+") do
        local low = line:lower()
        local stat, value
        for _, n in ipairs(statOrder) do
            local nl = n:lower()
            if n ~= "Session" and low:sub(1, #nl) == nl then
                stat = n
                value = line:sub(#nl + 1):gsub("^[%s=:]+", "")
                break
            end
        end
        if stat and value ~= "" then
            local src = findSources(value)
            if #src > 0 then
                local pick = pickSource(stat, src)
                Hub.Map[stat] = pick
                local short = pick.path:gsub("^Players%.[^.]+%.", "")
                table.insert(report, ("OK  %s -> %s (%d ket qua)"):format(stat, short, #src))
            else
                table.insert(report, ("KHONG THAY  %s = %s"):format(stat, value))
            end
        else
            table.insert(report, "Bo qua dong: " .. line)
        end
    end
    saveMap()
    pcall(readOwnStats)
    return table.concat(report, "\n")
end

----------------------------------------------------------------
-- UZEX SYNC: doc so tren UZEX Hub -> tim nguon du lieu that cua game -> tu doc truc tiep
----------------------------------------------------------------
local function findUzexRoot()
    local roots = {}
    pcall(function() if gethui then table.insert(roots, gethui()) end end)
    table.insert(roots, CoreGui)
    local lp = Players.LocalPlayer
    if lp and lp:FindFirstChild("PlayerGui") then table.insert(roots, lp.PlayerGui) end
    for _, r in ipairs(roots) do
        local okK, kids = pcall(function() return r:GetChildren() end)
        if okK then
            for _, g in ipairs(kids) do
                if g ~= gui and g:IsA("ScreenGui") then
                    if g.Name:lower():find("uzex", 1, true) then return g end
                    local okD, hit = pcall(function()
                        for _, d in ipairs(g:GetDescendants()) do
                            if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:lower():find("uzex", 1, true) then
                                return true
                            end
                        end
                        return false
                    end)
                    if okD and hit then return g end
                end
            end
        end
    end
    return nil
end

-- Tra ve {stat = text}, {stat = label}
local function readUzex(root)
    local vals, labs = {}, {}
    local want = {}
    for _, n in ipairs(statOrder) do if n ~= "Session" then want[n:lower()] = n end end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local txt = (d.Text or ""):gsub("^%s+", "")
            txt = txt:gsub("%s+$", "")
            local low = txt:lower()
            local stat = want[low]
            if stat and not vals[stat] and d.Parent then
                -- the ten + the gia tri nam chung 1 card
                for _, sib in ipairs(d.Parent:GetChildren()) do
                    if sib ~= d and (sib:IsA("TextLabel") or sib:IsA("TextButton"))
                        and sib.Text ~= "" and sib.Text:lower() ~= low then
                        vals[stat], labs[stat] = sib.Text, sib
                        break
                    end
                end
            elseif not stat then
                -- dang "Fish Caught: 104,962"
                for lname, sname in pairs(want) do
                    if not vals[sname] and low:sub(1, #lname) == lname then
                        local rest = txt:sub(#lname + 1):gsub("^[%s:=]+", "")
                        if rest ~= "" and rest:match("%d") then vals[sname], labs[sname] = rest, d end
                    end
                end
            end
        end
    end
    return vals, labs
end

local PRIORITY_STATS = {["Fish Caught"] = true, ["Base HP"] = true, ["Heaviest Fish"] = true}

function Hub.AutoUzex(force)
    if Hub.UzexBusy then return "Dang chay..." end
    Hub.UzexBusy = true
    local ok, res = pcall(function()
        local root = findUzexRoot()
        if not root then return "Khong thay UZEX Hub dang chay (mo UZEX Hub roi bam lai)." end
        Hub.SkipRoot = root
        local vals, labs = readUzex(root)
        local report = {}
        for _, stat in ipairs(statOrder) do
            local text = vals[stat]
            if text and text:match("%d") then
                local e = Hub.Map[stat]
                local real = Hub.RealStats and Hub.RealStats[stat]
                local needs = (not real) or (e and e.volatile)
                if PRIORITY_STATS[stat] and not (e and not e.volatile) then needs = true end
                if needs or force and PRIORITY_STATS[stat] then
                    local src = findSources(text)
                    if #src > 0 then
                        local pick = pickSource(stat, src)
                        Hub.Map[stat] = pick
                        table.insert(report, ("OK  %s = %s -> %s"):format(stat, text,
                            (pick.path:gsub("^Players%.[^.]+%.", ""))))
                    elseif labs[stat] then
                        local lab = labs[stat]
                        Hub.Map[stat] = {kind = "inst", ref = lab, path = lab:GetFullName(), volatile = true}
                        table.insert(report, ("TAM %s = %s (chua thay nguon game, doc tam tu UZEX)"):format(stat, text))
                    end
                end
            end
        end
        saveMap()
        if #report == 0 then return "UZEX: khong co chi so nao can sua." end
        return table.concat(report, "\n")
    end)
    Hub.SkipRoot = nil
    Hub.UzexBusy = false
    if not ok then return "LOI UZEX: " .. tostring(res) end
    pcall(readOwnStats)
    return res
end

----------------------------------------------------------------
-- DUMMY DATA: so lieu gia tang dan moi tick, lap vao chi so nao game that chua doc duoc
----------------------------------------------------------------
local Dummy = {
    Level = 2500, Balance = 89815344057, Crystal = 1240, Essence = 356, Ticket = 87,
    Caught = 104962, Reroll = 12, Weight = 78110000,
}

local function dummyStep()
    local d = Dummy
    d.Balance = d.Balance + math.random(50000, 900000)
    d.Caught = d.Caught + math.random(0, 2)
    if math.random() < 0.30 then d.Crystal = d.Crystal + math.random(1, 3) end
    if math.random() < 0.20 then d.Essence = d.Essence + 1 end
    if math.random() < 0.15 then d.Ticket = d.Ticket + 1 end
    if math.random() < 0.05 then d.Level = d.Level + 1 end
    if math.random() < 0.05 then d.Reroll = d.Reroll + 1 end
    if math.random() < 0.10 then d.Weight = d.Weight * (1 + math.random() * 0.01) end
end

-- Tra ve so chi so da lap bang dummy. Chi so doc duoc that luon duoc uu tien.
local function fillDummy(found)
    local marks = {}
    Hub.Dummy = marks
    if not Hub.Settings.DummyData then return 0 end
    dummyStep()
    local values = {
        Level = Dummy.Level, Balance = Dummy.Balance, Rod = "Dummy Rod", Crystal = Dummy.Crystal,
        Essence = Dummy.Essence, Bait = "Dummy Bait", ["Fish Caught"] = Dummy.Caught,
        Ticket = Dummy.Ticket, ["Trait Reroll"] = Dummy.Reroll,
        ["Heaviest Fish"] = fmtNum(Dummy.Weight) .. " KG", ["Base HP"] = 3120,
    }
    local n = 0
    for stat, v in pairs(values) do
        if found[stat] == nil then
            found[stat] = v
            marks[stat] = true
            n = n + 1
        end
    end
    return n
end

function readOwnStats()
    local lp = Players.LocalPlayer
    if not lp then return end
    local found = {}
    local scanned = 0
    local function breathe()   -- nhuong frame moi 300 object, tranh dung hinh khi quet PlayerGui lon
        scanned = scanned + 1
        if scanned % 300 == 0 then task.wait() end
    end
    local function consider(key, value)
        local tv = type(value)
        if tv ~= "number" and tv ~= "string" then return end   -- bo Instance/Color3/... gay sai data
        if tv == "number" and value ~= value then return end   -- bo NaN
        if tv == "string" and value == "" then return end
        local k = tostring(key):lower():gsub("[%s_%-]", "")
        for stat, list in pairs(statAliases) do
            if not found[stat] then
                for _, a in ipairs(list) do
                    if k == a then found[stat] = value break end
                end
            end
        end
    end
    for _, v in ipairs(lp:GetDescendants()) do
        if v:IsA("ValueBase") then consider(v.Name, v.Value) end
    end
    for k, v in pairs(lp:GetAttributes()) do consider(k, v) end
    -- HUD cua game: tim TextLabel co so, doan theo ten label + 3 cap cha
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetDescendants()) do
            breathe()
            if g:IsA("TextLabel") and g.Text ~= "" and g.Text:match("^[%d,%.%sKMBTQa]+$")
                and not g:IsDescendantOf(gui) then
                local node = g
                for _ = 1, 4 do
                    if not node or node == pg then break end
                    consider(node.Name, g.Text)
                    node = node.Parent
                end
            end
        end
    end
    if pg then
        for _, g in ipairs(pg:GetDescendants()) do
            breathe()
            if g:IsA("TextLabel") and g.Text ~= "" and #g.Text < 80 and g.Visible
                and not g:IsDescendantOf(gui) then
                -- vd: "Cap do: 2500 [Da dat toi da]"
                local lv = g.Text:match("^[^%d:]+:%s*(%d[%d,]*)%s*%[")
                if lv then found.Level = lv:gsub(",", "") end
            end
        end
    end
    local ch = lp.Character
    if ch then for k, v in pairs(ch:GetAttributes()) do consider(k, v) end end
    if pg then readKnown(pg, found) end
    for stat, e in pairs(Hub.Map) do
        local v = getMapped(e)
        if v ~= nil then found[stat] = v end
    end
    -- dem so chi so doc duoc THAT truoc, roi moi lap dummy vao cac o con thieu
    local real = 0
    for _ in pairs(found) do real = real + 1 end
    Hub.FoundCount = real
    Hub.RealStats = {}
    for k in pairs(found) do Hub.RealStats[k] = true end
    Hub.DummyCount = fillDummy(found)
    for stat, v in pairs(found) do
        if type(v) == "number" then
            if stat == "Balance" or stat == "Level" or stat == "Fish Caught" or stat == "Base HP" then
                -- Balance/Level: dung dinh dang nhu HUD cua game (89,815,344,057)
                local str = string.format("%.0f", v)
                local k
                repeat str, k = str:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
                Hub.Stats[stat] = str
            elseif stat == "Heaviest Fish" then
                Hub.Stats[stat] = fmtNum(v) .. " KG"
            else
                Hub.Stats[stat] = fmtNum(v)
            end
        else
            local str = tostring(v)   -- chu tu HUD: giu nguyen
            if stat == "Level" and str:match("^%d+$") then
                local k
                repeat str, k = str:gsub("^(-?%d+)(%d%d%d)", "%1,%2") until k == 0
            end
            Hub.Stats[stat] = str
        end
    end
    refreshStats()
end

-- Dump: liet ke gia tri cua chinh nguoi choi + chu dang hien tren HUD cua game
function Hub.DumpAll()
    local lp = Players.LocalPlayer
    local out = {}
    local function add(s) table.insert(out, s) end
    add("== VALUES (Player) ==")
    for _, v in ipairs(lp:GetDescendants()) do
        if v:IsA("ValueBase") then add(v:GetFullName() .. " = " .. tostring(v.Value)) end
    end
    add("== ATTRIBUTES (Player) ==")
    for k, v in pairs(lp:GetAttributes()) do add(tostring(k) .. " = " .. tostring(v)) end
    add("== HUD TEXT (PlayerGui) ==")
    local pg = lp:FindFirstChild("PlayerGui")
    if pg then
        for _, g in ipairs(pg:GetDescendants()) do
            if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" and #g.Text < 60
                and not g:IsDescendantOf(gui) then
                add(g:GetFullName():gsub("^Players%.[^.]+%.PlayerGui%.", "") .. " = " .. g.Text)
            end
        end
    end
    local text = table.concat(out, "\n")
    pcall(function() if setclipboard then setclipboard(text) end end)
    pcall(function() if writefile then writefile("MoMoHub_dump.txt", text) end end)
    return text
end

-- Ban gon: chi cac TextLabel dang hien so tren HUD (kem vi tri man hinh)
function Hub.DumpHud()
    local lp = Players.LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    local out = {}
    if pg then
        for _, g in ipairs(pg:GetDescendants()) do
            if g:IsA("TextLabel") and g.Visible and g.Text ~= "" and #g.Text < 30
                and g.Text:match("%d") and not g:IsDescendantOf(gui) then
                local names, node = {}, g
                for _ = 1, 3 do
                    if not node or node == pg then break end
                    table.insert(names, 1, node.Name)
                    node = node.Parent
                end
                table.insert(out, ("%s = %s  @(%d,%d)"):format(table.concat(names, "/"), g.Text,
                    math.floor(g.AbsolutePosition.X), math.floor(g.AbsolutePosition.Y)))
            end
        end
    end
    local vals = 0
    for _, v in ipairs(lp:GetDescendants()) do if v:IsA("ValueBase") then vals = vals + 1 end end
    table.insert(out, 1, ("[ValueBase duoi Player: %d | Attributes: %d]"):format(vals, (function()
        local c = 0 for _ in pairs(lp:GetAttributes()) do c = c + 1 end return c end)()))
    return table.concat(out, "\n")
end

function Hub.DumpStats() print(Hub.DumpAll()) end

-- Tu dong cap nhat: doi game load xong, doc ngay khi mo hub, sau do cap nhat moi 1 giay
local tickCount = 0
local function tickStats()
    local ok, err = pcall(readOwnStats)
    tickCount = tickCount + 1
    if tickCount == 3 or tickCount % 15 == 0 then
        task.spawn(function() pcall(Hub.AutoUzex, false) end)
    end
    if Hub.Status then
        if ok then
            Hub.Status.Text = ("Trang thai: OK | that: %d/11 | dummy: %d | calibrate: %d | cap nhat #%d"):format(
                Hub.FoundCount or 0, Hub.DummyCount or 0,
                (function() local c = 0 for _ in pairs(Hub.Map) do c = c + 1 end return c end)(), tickCount)
            Hub.Status.TextColor3 = (Hub.FoundCount or 0) > 0 and C.green or C.yellow
        else
            Hub.Status.Text = "LOI: " .. tostring(err)
            Hub.Status.TextColor3 = Color3.fromRGB(255, 120, 120)
        end
    end
end

task.spawn(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local lp = Players.LocalPlayer
    while not lp do task.wait(0.2); lp = Players.LocalPlayer end
    lp:WaitForChild("PlayerGui", 15)
    local function safeTick()
        local okTick, e = pcall(tickStats)
        if not okTick then warn("[MoMoHub] tick loi: " .. tostring(e)) end
    end
    safeTick()                           -- doc ngay lan dau
    for _ = 1, 10 do task.wait(0.5); safeTick() end
    while gui.Parent do                  -- chay lien tuc, loi 1 tick khong lam chet vong lap
        safeTick()
        task.wait(1)
    end
end)

local startTime = os.time()
statLabels.Session.TextColor3 = C.green
task.spawn(function()
    while gui.Parent do
        local t = math.max(0, os.time() - startTime)
        statLabels.Session.Text = string.format("%02d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60)
        task.wait(1)
    end
end)

ButtonRow(home, "Dump du lieu (copy + file)", "Dump", function()
    Hub.DumpAll()   -- copy day du vao clipboard / file
    Hub.DumpBox.Text = Hub.DumpHud():sub(1, 4000)
end)
Hub.DumpBox = new("TextBox", {Size = UDim2.new(1, 0, 0, 160), BackgroundColor3 = C.card,
    TextColor3 = C.white, TextSize = 12, Font = Enum.Font.Code, TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    ClearTextOnFocus = false, MultiLine = true, TextEditable = false,
    Text = "Bam Dump de liet ke gia tri/HUD cua ban.", LayoutOrder = nextOrder()}, home)
corner(Hub.DumpBox, 10); stroke(Hub.DumpBox)

Hub.Status = label(new("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1,
    LayoutOrder = nextOrder()}, home), "Trang thai: dang khoi dong...", 13, C.yellow, false)
Hub.Status.TextWrapped = true
Section(home, "Calibrate (nhap so dang thay trong game)")
local calBox = new("TextBox", {Size = UDim2.new(1, 0, 0, 120), BackgroundColor3 = C.card,
    TextColor3 = C.white, PlaceholderColor3 = C.off, TextSize = 14, Font = Enum.Font.Code,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    ClearTextOnFocus = false, MultiLine = true, Text = "",
    PlaceholderText = "Moi dong 1 chi so, vd:\nBase HP 3120\nFish Caught 104962\nHeaviest Fish <so ban thay>",
    LayoutOrder = nextOrder()}, home)
corner(calBox, 10); stroke(calBox)
ButtonRow(home, "Tim nguon du lieu", "Calibrate", function()
    Hub.DumpBox.Text = Hub.Calibrate(calBox.Text)
end)
ButtonRow(home, "Lay data tu UZEX Hub", "Sync", function()
    Hub.DumpBox.Text = Hub.AutoUzex(true)
end)
ButtonRow(home, "Xoa calibrate", "Reset", function()
    Hub.Map = {}
    saveMap()
    Hub.DumpBox.Text = "Da xoa calibrate."
end)

label(new("Frame", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, LayoutOrder = nextOrder()}, home),
    "MoMo Hub  •  Heavyweight Fishing", 14, C.white, false)

----------------------------------------------------------------
-- FISHING
----------------------------------------------------------------
local fishing = createTab("Fishing", 2)

Section(fishing, "Fishing")
Toggle(fishing, "Lock Catch Bar", false, "LockCatchBar", function(v) --[[ TODO ]] end)
Toggle(fishing, "Auto Cast", true, "AutoCast", function(v) --[[ TODO ]] end)
Toggle(fishing, "Auto Farm Boss", false, "AutoFarmBoss", function(v) end)
Toggle(fishing, "Auto Farm Secret Boss", false, "AutoFarmSecretBoss", function(v) end)
Dropdown(fishing, "Secret Boss Activation", {"Always Active", "Only When Spawned", "Manual"}, "Always Active", "SecretBossActivation")
Dropdown(fishing, "Cast Method", {"Instant", "Legit", "Randomized"}, "Instant", "CastMethod")
Slider(fishing, "Cast Delay", 0, 5, 0.3, 1, "CastDelay")

Section(fishing, "Sell Fish")
Toggle(fishing, "Auto Sell Fish", true, "AutoSellFish")
Dropdown(fishing, "Sell Method #1", {"When full", "Every 30s", "Every 60s"}, "When full", "SellMethod1")

Section(fishing, "Favourite Fish")
Dropdown(fishing, "Select Fish", {"No Selection", "Common", "Rare", "Epic", "Legendary", "Mythic"}, "No Selection", "FavFish")
Toggle(fishing, "Auto Favourite Selected Fish", false, "AutoFavourite")

Section(fishing, "Auto Skip Fish")
Dropdown(fishing, "Fishes to Skip", {"Select...", "Common", "Rare", "Epic"}, "Select...", "SkipFish")
Toggle(fishing, "Auto Skip Selected Fish", false, "AutoSkip")

Section(fishing, "Skills")
Toggle(fishing, "Auto Use Skills", false, "AutoSkills")
Slider(fishing, "Skill Interval", 0.5, 10, 2, 1, "SkillInterval")

Section(fishing, "Boss")
Dropdown(fishing, "Select Boss Mode", {"Normal", "Hard", "Nightmare"}, "Normal", "BossMode")
Toggle(fishing, "Auto Enzo", false, "AutoEnzo")
Toggle(fishing, "Auto Long DiaoHai", false, "AutoLongDiaoHai")
Toggle(fishing, "Auto Play Minigame", false, "AutoMinigame")
Slider(fishing, "Black Tortoise Bloodline - Safe Band", 0, 0.25, 0.12, 2, "SafeBand")

Section(fishing, "Position")
local savedCFrame
ButtonRow(fishing, "Save Position", "Run", function()
    local ch = Players.LocalPlayer.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp then savedCFrame = hrp.CFrame end
end)
Toggle(fishing, "Auto Teleport to Position", false, "AutoTeleportPos")
ButtonRow(fishing, "Teleport to Saved Position", "Run", function()
    local ch = Players.LocalPlayer.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hrp and savedCFrame then hrp.CFrame = savedCFrame end
end)

----------------------------------------------------------------
-- Cac tab con lai (placeholder)
----------------------------------------------------------------
local quests = createTab("Quests", 3)
local function Note(page, title, desc)
    local card = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.card, LayoutOrder = nextOrder()}, page)
    corner(card, 12); stroke(card)
    new("UIPadding", {PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14),
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10)}, card)
    new("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, card)
    new("TextLabel", {Text = title, TextSize = 16, Font = Enum.Font.GothamBold, TextColor3 = C.white,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1}, card)
    new("TextLabel", {Text = desc, TextSize = 13, Font = Enum.Font.Gotham,
        TextColor3 = Color3.fromRGB(255, 220, 240), TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2}, card)
end

Section(quests, "Auto Ticket Quest")
Toggle(quests, "Auto Claim Quest Tickets", false, "AutoClaimQuestTickets", function(v)
    -- TODO: logic auto claim quest ticket
end)
Dropdown(quests, "Quest Mode", {"Easy", "Normal", "Hard"}, "Hard", "QuestMode", function(v)
    -- TODO: doi che do quest
end)

Section(quests, "Dump Guy")
Note(quests, "Give fish at least 2,000,000 kg",
    "Uses an eligible fish already in the selected slot, or moves a fish of at least 2M kg from the inventory. Default slot: 4.")
Slider(quests, "Hotbar slot for fish", 1, 9, 4, 0, "DumpGuyHotbarSlot", function(v)
    -- TODO: slot hotbar chua ca
end)
ButtonRow(quests, "Give 1 Fish >= 2M kg", "Run", function()
    -- TODO: dua 1 con ca >= 2,000,000 kg cho Dump Guy
    print("[MoMoHub] Give 1 fish >= 2M kg, slot:", Hub.Settings.DumpGuyHotbarSlot)
end)
ButtonRow(quests, "Teleport to Dump Guy", "Run", function()
    -- TODO: teleport toi Dump Guy
    print("[MoMoHub] Teleport to Dump Guy")
end)
Toggle(quests, "Auto Give Fish >= 2M kg", false, "AutoGiveFish2M", function(v)
    -- TODO: tu dong dua ca >= 2M kg
end)

local event = createTab("Limited Event", 4)
Section(event, "Auto Give Fish")
Toggle(event, "Auto Give Fish", false, "EventAutoGiveFish", function(v)
    -- TODO: tu dong dua ca cho NPC event
end)
Toggle(event, "Auto Teleport to NPC", true, "EventAutoTeleportNPC", function(v)
    -- TODO: tu dong teleport toi NPC event
end)
Dropdown(event, "Select Boss Fish", {"Select...", "Boss Fish 1", "Boss Fish 2", "Boss Fish 3"}, "Select...", "EventBossFish", function(v)
    -- TODO: chon ca boss de dua cho NPC (thay danh sach bang ten ca that)
end)

local tp = createTab("Teleport", 5)
-- 13 dao (nguon: game.guide, data game v3060). Power = Power rod can de cau ca o dao.
local Islands = {
    {name = "Beginning Isle",    power = 0},
    {name = "Bamboo Isle",       power = 17},
    {name = "Fallout Isle",      power = 28},
    {name = "Sovereign Isle",    power = 35},
    {name = "Perch Isle",        power = 45},
    {name = "Frost Isle",        power = 55},
    {name = "Coconut Isle",      power = 62},
    {name = "Amber Isle",        power = 72},
    {name = "Battlefield Isle",  power = 90},
    {name = "Mistpeak Isle",     power = 100},
    {name = "World Angler Isle", power = 100},
    {name = "Weather Isle",      power = 100},
    {name = "Mystic Reef Isle",  power = 100}, -- slot 13 giu so 13, ten lay tu dao 11
}
Hub.Islands = Islands

local islandOptions = {}
for i, isl in ipairs(Islands) do
    islandOptions[i] = isl.name .. " | " .. i
end

Section(tp, "Islands")
Dropdown(tp, "Select Island", islandOptions, islandOptions[1], "TeleportIsland")
ButtonRow(tp, "Teleport to Island", "Run", function()
    -- TODO: teleport toi dao. Lay so thu tu dao tu chuoi "Ten | N"
    local idx = tonumber(tostring(Hub.Settings.TeleportIsland):match("|%s*(%d+)$"))
    local isl = idx and Islands[idx]
    if isl then
        print("[MoMoHub] Teleport to island:", isl.name, "(Power " .. isl.power .. ")")
        -- TODO: tele toi vi tri/CFrame cua isl.name
    end
end)

Section(tp, "NPCs")
-- Danh sach NPC (xem NPCs_Data.lua de biet vai tro / dao cua tung NPC)
local NPCNames = {
    "The Shadow", "Nana", "Biao Ge", "Chu Xin", "Biao Di", "Ba Chang",
    "Sage Yijiu", "Nanjiang", "Quest Giver", "Old Jiang", "Giang Lao",
    "Ha Dieu De", "Lao Ngo", "Blind Grand Angler", "Bac Minh",
    "Maoshan", "Taoist Merchant", "Enzo",
}
Hub.NPCNames = NPCNames

Dropdown(tp, "Select NPC", NPCNames, "The Shadow", "TeleportNPC")
ButtonRow(tp, "Teleport to NPC", "Run", function()
    local name = Hub.Settings.TeleportNPC
    local hrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not (name and hrp) then return end

    -- Tim model NPC theo ten trong Workspace (ten model co the khac trong game, chinh lai neu can)
    local target
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and d.Name == name then
            target = d:FindFirstChild("HumanoidRootPart") or d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
            if target then break end
        end
    end

    if target then
        hrp.CFrame = target.CFrame * CFrame.new(0, 0, 4)
    else
        print("[MoMoHub] Khong tim thay NPC trong Workspace:", name)
    end
end)

Section(tp, "Players")
-- Lay danh sach nguoi choi hien co trong server (tru ban)
local function getPlayerNames(excluded)
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Players.LocalPlayer and p ~= excluded then table.insert(names, p.Name) end
    end
    table.sort(names, function(a, b) return a:lower() < b:lower() end)
    if #names == 0 then names = {"No players"} end
    return names
end

-- Theo doi tu xa (spectate): camera nhin theo nguoi choi duoc chon
local spectateToggle
local function localHumanoid()
    local ch = Players.LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end
local function stopSpectate()
    local hum = localHumanoid()
    local cam = workspace.CurrentCamera
    if hum and cam then cam.CameraSubject = hum end
end
local function applySpectate()
    local target = Players:FindFirstChild(Hub.Settings.TeleportPlayer or "")
    local hum = target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera
    if hum and cam then
        if cam.CameraSubject ~= hum then cam.CameraSubject = hum end
        return true
    end
    return false
end

local initialNames = getPlayerNames()
local playerDropdown = Dropdown(tp, "Select Player", initialNames, initialNames[1], "TeleportPlayer", function()
    -- Doi nguoi choi khi dang theo doi -> chuyen camera sang nguoi moi
    if Hub.Settings.SpectatePlayer and not applySpectate() then
        spectateToggle.Set(false, true)
        stopSpectate()
    end
end)

-- Tu dong cap nhat khi co nguoi vao / thoat server
local function refreshPlayers(excluded)
    local names = getPlayerNames(excluded)
    local current = Hub.Settings.TeleportPlayer
    local keep = false
    for _, n in ipairs(names) do if n == current then keep = true break end end
    playerDropdown.SetOptions(names, keep and current or names[1])

    -- Dang theo doi ma nguoi do thoat -> chuyen sang nguoi dau danh sach (hoac dung neu het nguoi)
    if Hub.Settings.SpectatePlayer and not keep then
        if not applySpectate() then
            spectateToggle.Set(false, true)
            stopSpectate()
        end
    end
end
Players.PlayerAdded:Connect(function() task.defer(refreshPlayers) end)
Players.PlayerRemoving:Connect(function(p) refreshPlayers(p) end)

ButtonRow(tp, "Teleport to Player", "Run", function()
    local target = Players:FindFirstChild(Hub.Settings.TeleportPlayer or "")
    local myHrp = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local tHrp = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
    if myHrp and tHrp then myHrp.CFrame = tHrp.CFrame * CFrame.new(0, 0, 3) end
end)

spectateToggle = Toggle(tp, "Spectate Player", false, "SpectatePlayer", function(on)
    if on then
        if not applySpectate() then
            spectateToggle.Set(false, true) -- khong co nguoi de theo doi
        end
    else
        stopSpectate()
    end
end)

ButtonRow(tp, "Spectate Next Player", "Next", function()
    -- Chuyen sang nguoi choi ke tiep trong danh sach (bat theo doi neu chua bat)
    local names = getPlayerNames()
    if names[1] == "No players" then return end
    local idx = 0
    for i, n in ipairs(names) do if n == Hub.Settings.TeleportPlayer then idx = i break end end
    local nextName = names[(idx % #names) + 1]
    playerDropdown.SetOptions(names, nextName)
    if applySpectate() then
        spectateToggle.Set(true, true)
    end
end)

ButtonRow(tp, "Reset Camera", "Reset", function()
    -- Dat lai camera ve nhan vat cua ban va tat theo doi
    spectateToggle.Set(false, true)
    stopSpectate()
end)

-- Neu nguoi dang theo doi hoi sinh, camera se nhin theo nhan vat moi
task.spawn(function()
    while gui.Parent do
        task.wait(1)
        if Hub.Settings.SpectatePlayer then
            if Players:FindFirstChild(Hub.Settings.TeleportPlayer or "") then
                applySpectate() -- dang hoi sinh thi bo qua, vong sau thu lai
            else
                spectateToggle.Set(false, true)
                stopSpectate()
            end
        end
    end
    if Hub.Settings.SpectatePlayer then stopSpectate() end
end)

local sh = createTab("Server Hop", 6)
Section(sh, "Server")
ButtonRow(sh, "Hop to New Server", "Hop", function() print("[MoMoHub] Server hop") end)
ButtonRow(sh, "Rejoin Server", "Rejoin", function() print("[MoMoHub] Rejoin") end)
Toggle(sh, "Auto Hop When Boss Dead", false, "AutoHop")

-- O nhap so (Purchase Amount, Purchase Delay...)
local function NumberBox(page, text, default, key, onChange)
    local row = Card(page, 40)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(1, -140, 1, 0))
    local box = new("TextBox", {
        Text = tostring(default), PlaceholderText = "0", TextSize = 14, Font = Enum.Font.Gotham,
        TextColor3 = C.white, PlaceholderColor3 = C.off, ClearTextOnFocus = false,
        BackgroundColor3 = Color3.fromRGB(205, 55, 150),
        Size = UDim2.fromOffset(110, 28), Position = UDim2.new(1, -122, 0.5, -14),
    }, row)
    corner(box, 8); stroke(box, C.white, 1, 0.6)
    Hub.Settings[key or text] = default
    box.FocusLost:Connect(function()
        local n = tonumber(box.Text)
        if not n or n < 0 then n = default end
        box.Text = tostring(n)
        Hub.Settings[key or text] = n
        if onChange then task.spawn(onChange, n) end
    end)
end

----------------------------------------------------------------
-- SHOP
----------------------------------------------------------------
-- Moi mua duoc o shop (nguon: game.guide, data game v3060). Luck = chi so luck cua moi.
local Baits = {
    {name = "Basic Bait",            price = 100,    luck = 3},
    {name = "Crude Mash Bait",       price = 10000,  luck = 8},
    {name = "Corrupted Essence Bait",price = 15000,  luck = 18},
    {name = "Elite Bait",            price = 50000,  luck = 30},
    {name = "Ancestral Bait",        price = 100000, luck = 50},
}
-- Moi huyen thoai: khong mua duoc, phai che tao tu ca boss va dung de trieu hoi boss
local MythicalBaits = {
    {name = "Rainbow Bait",  summons = "Rainbow Dragonfish",
        crafted = {"Colossal Tigerfish", "Heavenpiercer Turtle", "Golden Guardian Fish", "Crimson Electric Eel"}},
    {name = "Frost Bait",    summons = "Frost Queenfish",
        crafted = {"Frost Kingfish", "Ascended Perch", "Primordial Kunfish Overlord", "Warbringer Shark"}},
    {name = "Nameless Bait", summons = "Nameless Octoparasite",
        crafted = {"Mountain Fish", "Tiger Mirefish", "Mirage Lanternfish", "Octoparasitic Fish"}},
    {name = "Intuitive Bait",summons = "Intuitive Fish King",
        crafted = {"Aquatic Fish", "Flame Fish", "Thunder Fish", "Wind Fish"}},
    {name = "Thunder Bait",  summons = "Thunder Bull Shark",
        crafted = {"Apollo Swordfish", "Killer Sawshark", "Demon Bladefish", "Colossal Bull Shark"}},
}
Hub.Baits, Hub.MythicalBaits = Baits, MythicalBaits

local baitNames = {}
for i, b in ipairs(Baits) do baitNames[i] = b.name end

local shop = createTab("Shop", 7)

Section(shop, "Index")
ButtonRow(shop, "Unlock all fish (Risk)", "Run", function()
    -- TODO: logic mo khoa toan bo ca trong Index
    print("[MoMoHub] Unlock all fish")
end)

Section(shop, "Buy Bait")
Dropdown(shop, "Select Bait", baitNames, "Ancestral Bait", "ShopBait")
NumberBox(shop, "Purchase Amount", 1, "PurchaseAmount")
NumberBox(shop, "Purchase Delay (minutes)", 1, "PurchaseDelay")

-- Mua moi: dien remote/ham mua cua game vao day
local function buyBait(name, amount)
    -- TODO: goi remote mua moi cua game, vd: ReplicatedStorage.<Remote>:FireServer(name, amount)
    print(("[MoMoHub] Buy bait: %s x%d"):format(name, amount))
end

local autoBuyRunning = false
Toggle(shop, "Auto Buy Bait", false, "AutoBuyBait", function(on)
    autoBuyRunning = on
    if not on then return end
    task.spawn(function()
        while autoBuyRunning and gui.Parent do
            buyBait(Hub.Settings.ShopBait, math.max(1, math.floor(Hub.Settings.PurchaseAmount or 1)))
            local waitSec = math.max(1, (Hub.Settings.PurchaseDelay or 1) * 60)
            local t = 0
            while autoBuyRunning and gui.Parent and t < waitSec do
                task.wait(1); t += 1
            end
        end
    end)
end)

ButtonRow(shop, "Buy Bait", "Run", function()
    buyBait(Hub.Settings.ShopBait, math.max(1, math.floor(Hub.Settings.PurchaseAmount or 1)))
end)

----------------------------------------------------------------
-- UPGRADE
----------------------------------------------------------------
-- Chon nhieu muc nhung gioi han toi da `maxSel` (chon them thi bo muc chon som nhat)
local function MultiSelect(page, text, options, defaults, maxSel, key, onChange)
    local container = new("Frame", {Size = UDim2.new(1, 0, 0, 40), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, container)

    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.card, LayoutOrder = 1}, container)
    corner(row, 12); stroke(row)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(0.5, 0, 1, 0))

    local sel = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(205, 55, 150),
        Size = UDim2.new(0, 150, 0, 28), Position = UDim2.new(1, -162, 0.5, -14),
    }, row)
    corner(sel, 8); stroke(sel, C.white, 1, 0.6)
    local selText = label(sel, "", 14, C.white, false, UDim2.fromOffset(10, 0), UDim2.new(1, -30, 1, 0))
    label(sel, "⌄", 16, C.white, false, UDim2.new(1, -24, 0, -2), UDim2.fromOffset(20, 28), Enum.TextXAlignment.Center)

    local list = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.card, Visible = false, LayoutOrder = 2}, container)
    corner(list, 12); stroke(list)
    new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, list)
    new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, list)

    local selected = {}
    for _, v in ipairs(defaults or {}) do table.insert(selected, v) end
    local buttons = {}

    local function indexOf(v) for i, s in ipairs(selected) do if s == v then return i end end end
    local function refresh()
        selText.Text = (#selected > 0) and table.concat(selected, ", ") or "Select..."
        for opt, b in pairs(buttons) do
            b.Text = (indexOf(opt) and "  ✓ " or "     ") .. opt
        end
        Hub.Settings[key or text] = {table.unpack(selected)}
    end

    for i, opt in ipairs(options) do
        local b = new("TextButton", {Text = "", TextSize = 14, Font = Enum.Font.Gotham,
            TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i}, list)
        buttons[opt] = b
        b.MouseButton1Click:Connect(function()
            local idx = indexOf(opt)
            if idx then
                table.remove(selected, idx)
            else
                table.insert(selected, opt)
                if #selected > maxSel then table.remove(selected, 1) end
            end
            refresh()
            if onChange then task.spawn(onChange, {table.unpack(selected)}) end
        end)
    end
    refresh()
    sel.MouseButton1Click:Connect(function() list.Visible = not list.Visible end)
end

local upgrade = createTab("Upgrade", 8)

-- Character Upgrade (The Shadow, hang dong bi mat): hien 2 muc de hy sinh moi lan nang cap.
-- Cac muc theo wiki: -500 Level, -50 Cash, -10 Crystals, -200 Tickets.
local UpgradeCosts = {Level = 500, Cash = 50, Crystals = 10, Tickets = 200}
Hub.UpgradeCosts = UpgradeCosts

Section(upgrade, "Character Upgrade")
MultiSelect(upgrade, "Select 2 Upgrade Stats", {"Level", "Cash", "Crystals", "Tickets"},
    {"Cash", "Level"}, 2, "UpgradeStats", function(v)
    -- TODO: luu lua chon (Hub.Settings.UpgradeStats)
end)
Dropdown(upgrade, "Upgrade Method", {"Instant", "Legit"}, "Instant", "UpgradeMethod", function(v)
    -- TODO: cach nang cap
end)
Toggle(upgrade, "Auto Rebirth", false, "AutoRebirth", function(on)
    -- TODO: tu dong rebirth
end)
ButtonRow(upgrade, "Check Resources", "Run", function()
    -- Hien thi tai nguyen hien co trong Home (Level, Balance, Crystal, Ticket)
    local s = Hub.Stats
    print(("[MoMoHub] Level: %s | Balance: %s | Crystal: %s | Ticket: %s"):format(
        tostring(s.Level), tostring(s.Balance), tostring(s.Crystal), tostring(s.Ticket)))
end)

----------------------------------------------------------------
-- MISC
----------------------------------------------------------------
-- O nhap chu (Fake ID Number, Fake Name Text...)
local function TextRow(page, text, default, key, onChange)
    local row = Card(page, 40)
    label(row, text, 16, C.white, false, UDim2.fromOffset(16, 0), UDim2.new(1, -190, 1, 0))
    local box = new("TextBox", {
        Text = tostring(default), PlaceholderText = "...", TextSize = 14, Font = Enum.Font.Gotham,
        TextColor3 = C.white, PlaceholderColor3 = C.off, ClearTextOnFocus = false,
        BackgroundColor3 = Color3.fromRGB(205, 55, 150), TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromOffset(160, 28), Position = UDim2.new(1, -172, 0.5, -14),
    }, row)
    corner(box, 8); stroke(box, C.white, 1, 0.6)
    Hub.Settings[key or text] = default
    box.FocusLost:Connect(function()
        Hub.Settings[key or text] = box.Text
        if onChange then task.spawn(onChange, box.Text) end
    end)
end

local misc = createTab("Misc", 10)

local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local origLighting = {
    Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
}

-- Chong AFK: gia lap thao tac khi game phat hien dung yen
Players.LocalPlayer.Idled:Connect(function()
    if Hub.Settings.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

Section(misc, "Visuals")
Toggle(misc, "Anti-AFK", true, "AntiAFK")
Toggle(misc, "Anti-Admin", false, "AntiAdmin", function(on)
    -- TODO: phat hien admin vao server roi roi server / canh bao
end)
Toggle(misc, "Full Bright", false, "FullBright", function(on)
    if on then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    else
        for k, v in pairs(origLighting) do pcall(function() Lighting[k] = v end) end
    end
end)
Toggle(misc, "Disable Fog", false, "DisableFog", function(on)
    Lighting.FogStart = on and 9e9 or origLighting.FogStart
    Lighting.FogEnd = on and 9e9 or origLighting.FogEnd
end)
Toggle(misc, "Performance Mode", false, "PerformanceMode", function(on)
    pcall(function()
        settings().Rendering.QualityLevel = on and Enum.QualityLevel.Level01 or Enum.QualityLevel.Automatic
    end)
    Lighting.GlobalShadows = not on
end)
Toggle(misc, "Enable Notifications", false, "EnableNotifications", function(on)
    -- TODO: bat/tat thong bao cua hub
end)

Section(misc, "Gift Codes")
ButtonRow(misc, "Redeem All Codes", "Run", function()
    -- TODO: nhap danh sach code + remote redeem cua game
    print("[MoMoHub] Redeem all codes")
end)

Section(misc, "Utility Menu")
ButtonRow(misc, "Open Skill Upgrade", "Run", function()
    -- TODO: mo giao dien Skill Upgrade cua game (PlayerGui.<ten UI>.Enabled = true)
    print("[MoMoHub] Open Skill Upgrade")
end)
ButtonRow(misc, "Open Skill Learning", "Run", function()
    -- TODO: mo giao dien Skill Learning
    print("[MoMoHub] Open Skill Learning")
end)
ButtonRow(misc, "Open Trade UI", "Run", function()
    -- TODO: mo giao dien Trade
    print("[MoMoHub] Open Trade UI")
end)
ButtonRow(misc, "Open Traits", "Run", function()
    -- TODO: mo giao dien Traits
    print("[MoMoHub] Open Traits")
end)

Section(misc, "Privacy")
Toggle(misc, "Hide ID", false, "HideID", function(on)
    -- TODO: an ID hien thi (chi phia client)
end)
Toggle(misc, "Fake ID", false, "FakeID", function(on)
    -- TODO: doi ID hien thi sang Fake ID Number (chi phia client)
end)
TextRow(misc, "Fake ID Number", "1816783933", "FakeIDNumber")
Toggle(misc, "Hide Name", false, "HideName", function(on)
    -- TODO: an ten hien thi (chi phia client)
end)
Toggle(misc, "Fake Name", false, "FakeName", function(on)
    -- TODO: doi ten hien thi sang Fake Name Text (chi phia client)
end)
TextRow(misc, "Fake Name Text", "Player", "FakeNameText")

selectTab("Home")

----------------------------------------------------------------
-- Nut logo thu nho + minimize / close
----------------------------------------------------------------
local logo = new("TextButton", {
    Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 20, 0.5, -26), BackgroundColor3 = C.card,
}, gui)
corner(logo, 12)
stroke(logo, Color3.fromRGB(190, 210, 230), 2, 0.1)
label(logo, "mo\nmo", 18, C.white, true, UDim2.new(), UDim2.new(1, 0, 1, 0), Enum.TextXAlignment.Center)
makeDraggable(logo, logo)

local function toggleMain() main.Visible = not main.Visible end
logo.MouseButton1Click:Connect(toggleMain)
btnMin.MouseButton1Click:Connect(function() main.Visible = false end)
btnClose.MouseButton1Click:Connect(function() gui:Destroy() end)

UIS.InputBegan:Connect(function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMain() end
end)

print("[MoMoHub] UI loaded. RightShift de an/hien.")
