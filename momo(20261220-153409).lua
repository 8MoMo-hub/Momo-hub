--[[
    MOMO HUB - DISPLAY REPAIR
    Client-side UI only. Automation/game remotes are not included.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local function reportError(message)
    warn("[MoMo Hub] " .. tostring(message))
    pcall(function()
        local player = Players.LocalPlayer
        if not player then return end
        local pg = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5)
        if not pg then return end
        local oldError = pg:FindFirstChild("MoMoHubError")
        if oldError then oldError:Destroy() end
        local sg = Instance.new("ScreenGui")
        sg.Name = "MoMoHubError"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 1000000
        sg.Parent = pg
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 120)
        label.Position = UDim2.new(0, 10, 0, 35)
        label.BackgroundColor3 = Color3.fromRGB(90, 15, 35)
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextWrapped = true
        label.TextSize = 14
        label.Font = Enum.Font.GothamBold
        label.Text = "MoMo Hub không khởi tạo được:\n" .. tostring(message)
        label.Parent = sg
        Instance.new("UICorner", label).CornerRadius = UDim.new(0, 10)
    end)
end

local ok, err = xpcall(function()
    local player = Players.LocalPlayer
    if not player then error("Không tìm thấy LocalPlayer. Hãy chạy script ở client trong game.") end

    local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 15)
    if not playerGui then error("Không tìm thấy PlayerGui.") end

    local old = playerGui:FindFirstChild("MoMoHub")
    if old then old:Destroy() end
    local oldError = playerGui:FindFirstChild("MoMoHubError")
    if oldError then oldError:Destroy() end

    local PINK = Color3.fromRGB(205, 25, 125)
    local DARK = Color3.fromRGB(39, 12, 31)
    local SIDE = Color3.fromRGB(54, 17, 43)
    local PANEL = Color3.fromRGB(76, 24, 59)
    local WHITE = Color3.fromRGB(255, 255, 255)
    local MUTED = Color3.fromRGB(225, 184, 211)
    local OFF = Color3.fromRGB(105, 67, 91)

    local function make(className, props, parent)
        local obj = Instance.new(className)
        for k, v in pairs(props or {}) do
            obj[k] = v
        end
        obj.Parent = parent
        return obj
    end

    local function corner(obj, radius)
        make("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, obj)
    end

    -- Drag support for touch and mouse. Ignore interactive child buttons so
    -- tapping Minimize/Close never starts a window drag.
    local function makeDraggable(handle, target, onClick)
        local activeInput, dragStart, startPosition, startAbsolutePosition
        local dragged = false
        local moveConnection, endConnection
        local dragThreshold = 8

        local function cleanup()
            if moveConnection then moveConnection:Disconnect(); moveConnection = nil end
            if endConnection then endConnection:Disconnect(); endConnection = nil end
            activeInput, dragStart, startPosition, startAbsolutePosition = nil, nil, nil, nil
        end

        local function beganOnButton(position)
            local objects = playerGui:GetGuiObjectsAtPosition(position.X, position.Y)
            for _, object in ipairs(objects) do
                if object:IsA("GuiButton") and object:IsDescendantOf(handle) then
                    return true
                end
            end
            return false
        end

        handle.InputBegan:Connect(function(input)
            local inputType = input.UserInputType
            if inputType ~= Enum.UserInputType.Touch
                and inputType ~= Enum.UserInputType.MouseButton1 then return end
            if beganOnButton(input.Position) then return end

            cleanup()
            activeInput = input
            dragStart = input.Position
            startPosition = target.Position
            startAbsolutePosition = target.AbsolutePosition
            dragged = false

            moveConnection = UserInputService.InputChanged:Connect(function(changed)
                if not activeInput then return end
                local isMove = changed.UserInputType == Enum.UserInputType.MouseMovement
                    or changed.UserInputType == Enum.UserInputType.Touch
                if not isMove then return end
                if activeInput.UserInputType == Enum.UserInputType.MouseButton1
                    and changed.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                if activeInput.UserInputType == Enum.UserInputType.Touch
                    and changed ~= activeInput then return end

                local delta = changed.Position - dragStart
                if not dragged and delta.Magnitude < dragThreshold then return end
                dragged = true

                local camera = workspace.CurrentCamera
                local viewport = camera and camera.ViewportSize or Vector2.new(1000, 700)
                local uiScale = target:FindFirstChildOfClass("UIScale")
                local scaleFactor = uiScale and math.max(uiScale.Scale, 0.01) or 1
                local absSize = target.AbsoluteSize
                local left = math.clamp(startAbsolutePosition.X + delta.X, 0, math.max(0, viewport.X - absSize.X))
                local top = math.clamp(startAbsolutePosition.Y + delta.Y, 0, math.max(0, viewport.Y - absSize.Y))
                local moveX = (left - startAbsolutePosition.X) / scaleFactor
                local moveY = (top - startAbsolutePosition.Y) / scaleFactor

                target.Position = UDim2.new(
                    startPosition.X.Scale, startPosition.X.Offset + moveX,
                    startPosition.Y.Scale, startPosition.Y.Offset + moveY
                )
            end)

            endConnection = UserInputService.InputEnded:Connect(function(ended)
                local isEnd = ended == activeInput
                    or (activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1
                        and ended.UserInputType == Enum.UserInputType.MouseButton1)
                if not isEnd then return end
                local wasDragged = dragged
                cleanup()
                if not wasDragged and onClick then onClick() end
            end)
        end)
    end

    -- Use Activated once per completed tap on both touch and desktop.
    local function bindTap(button, callback)
        -- Activated fires once per completed tap/click (not continuously
        -- while the finger is held). Do not add a time debounce here:
        -- it can eat quick legitimate tab selections on touch devices.
        button.Active = true
        button.Selectable = true
        button.AutoButtonColor = false
        button.Activated:Connect(function()
            callback()
        end)
    end

    local gui = make("ScreenGui", {
        Name = "MoMoHub",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 1000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Enabled = true
    }, playerGui)

    local window = make("Frame", {
        Name = "MainWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(620, 500),
        BackgroundColor3 = DARK,
        BorderSizePixel = 0,
        Visible = true,
        ClipsDescendants = true
    }, gui)
    corner(window, 14)

    local scale = make("UIScale", {Scale = 1}, window)
    local function resize()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        local width = math.max(280, math.min(620, viewport.X - 20))
        local height = math.max(260, math.min(500, viewport.Y - 30))
        window.Size = UDim2.fromOffset(width, height)
        scale.Scale = 1
    end
    resize()
    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
    end
    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(resize)

    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = PINK,
        BorderSizePixel = 0,
        Active = true
    }, window)
    corner(header, 14)
    make("Frame", {
        Position = UDim2.new(0, 0, 1, -14),
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundColor3 = PINK,
        BorderSizePixel = 0
    }, header)

    local logo = make("TextLabel", {
        Position = UDim2.fromOffset(10, 8),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = WHITE,
        Text = "M",
        TextColor3 = PINK,
        Font = Enum.Font.GothamBlack,
        TextSize = 20
    }, header)
    corner(logo, 8)

    make("TextLabel", {
        Position = UDim2.fromOffset(52, 5),
        Size = UDim2.new(1, -145, 0, 23),
        BackgroundTransparency = 1,
        Text = "MoMo Hub",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)
    make("TextLabel", {
        Position = UDim2.fromOffset(52, 26),
        Size = UDim2.new(1, -145, 0, 14),
        BackgroundTransparency = 1,
        Text = "HEAVYWEIGHT FISHING  |  UI",
        TextColor3 = MUTED,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, header)

    local function headerButton(text, offset, color)
        local b = make("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, offset, 0, 9),
            Size = UDim2.fromOffset(30, 29),
            BackgroundColor3 = color,
            Text = text,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamBold,
            TextSize = 16,
            AutoButtonColor = true
        }, header)
        corner(b, 7)
        return b
    end
    local minimize = headerButton("-", -72, DARK)
    local close = headerButton("X", -36, Color3.fromRGB(130, 20, 70))

    -- Short, independently scrollable navigation rail. Keeping the tabs inside
    -- a ScrollingFrame prevents the lower tabs from being pushed off-screen
    -- on phones and avoids dragging the whole hub when the user scrolls tabs.
    local sidebar = make("ScrollingFrame", {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(0, 154, 1, -48),
        BackgroundColor3 = SIDE,
        BorderSizePixel = 0,
        Active = true,
        ScrollingEnabled = true,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = MUTED,
        ScrollBarImageTransparency = 0.15,
        AutomaticCanvasSize = Enum.AutomaticSize.None,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 25,
        ClipsDescendants = true
    }, window)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8)
    }, sidebar)
    local sidebarLayout = make("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, sidebar)

    -- Let Roblox handle touch/mouse scrolling natively. A second manual
    -- touch recognizer here competed with TextButton.Activated and could make
    -- taps/swipes intermittently fail on Android.
    sidebar.AutomaticCanvasSize = Enum.AutomaticSize.None
    sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
    sidebar.ScrollingEnabled = true
    sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
    sidebar.Active = true

    local function updateScrollCanvas(scroller, layout, extraY)
        local updating = false
        local function update()
            if updating or not scroller.Parent then return end
            updating = true

            -- Recalculate the canvas without resetting the user's scroll offset.
            local previousPosition = scroller.CanvasPosition
            local contentHeight = math.ceil(layout.AbsoluteContentSize.Y + (extraY or 0))
            local nextCanvasSize = UDim2.new(0, 0, 0, contentHeight)
            if scroller.CanvasSize ~= nextCanvasSize then
                scroller.CanvasSize = nextCanvasSize
            end

            task.defer(function()
                if scroller.Parent then
                    local maxY = math.max(0, contentHeight - scroller.AbsoluteWindowSize.Y)
                    scroller.CanvasPosition = Vector2.new(
                        math.max(0, previousPosition.X),
                        math.clamp(previousPosition.Y, 0, maxY)
                    )
                end
                updating = false
            end)
        end

        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
        scroller:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(update)
        task.defer(update)
    end
    updateScrollCanvas(sidebar, sidebarLayout, 18)

    local content = make("Frame", {
        Position = UDim2.fromOffset(154, 48),
        Size = UDim2.new(1, -154, 1, -48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1
    }, window)

    local pages, navButtons = {}, {}
    local pageScrollPositions = {}
    local currentPageName

    local function switchPage(name)
        local nextPage = pages[name]
        if not nextPage or currentPageName == name then return end

        -- Store the outgoing tab's own scroll position before disabling it.
        if currentPageName and pages[currentPageName] then
            local oldPage = pages[currentPageName]
            pageScrollPositions[currentPageName] = oldPage.CanvasPosition
            oldPage.ScrollingEnabled = false
            oldPage.Active = false
            oldPage.Visible = false
        end

        currentPageName = name

        -- Exactly one page is visible and touch-scrollable at a time.
        for pageName, pageFrame in pairs(pages) do
            local selected = (pageName == name)
            pageFrame.Visible = selected
            pageFrame.ScrollingEnabled = selected
            pageFrame.Active = selected
        end

        for buttonName, button in pairs(navButtons) do
            local selected = (buttonName == name)
            button.BackgroundTransparency = selected and 0.08 or 0.72
            button.Active = true
            button.Selectable = true
            button.AutoButtonColor = false
        end

        -- Restore only the selected tab's saved offset after its canvas/layout
        -- has had a frame to settle. Other tabs keep their own offsets untouched.
        local savedPosition = pageScrollPositions[name] or Vector2.new(0, 0)
        task.defer(function()
            if currentPageName ~= name or not nextPage.Parent then return end
            local maxY = math.max(0, nextPage.CanvasSize.Y.Offset - nextPage.AbsoluteWindowSize.Y)
            nextPage.CanvasPosition = Vector2.new(
                math.max(0, savedPosition.X),
                math.clamp(savedPosition.Y, 0, maxY)
            )
        end)
    end

    local lastTabSwitch = -math.huge
    -- One shared touch recognizer for the whole sidebar. A touch becomes a
    -- tab tap only when it starts and ends on the same button with almost no
    -- movement. Any swipe is left entirely to the ScrollingFrame.
    local navTouchStates = {}
    UserInputService.TouchMoved:Connect(function(input)
        local state = navTouchStates[input.TouchId]
        if not state then return end
        if (input.Position - state.startPosition).Magnitude > 14 then
            state.moved = true
        end
    end)
    UserInputService.TouchEnded:Connect(function(input)
        local state = navTouchStates[input.TouchId]
        if not state then return end
        navTouchStates[input.TouchId] = nil
        if state.moved then return end
        local nav = state.button
        if not nav or not nav.Parent then return end
        local pos = input.Position
        local topLeft, size = nav.AbsolutePosition, nav.AbsoluteSize
        local releasedInside = pos.X >= topLeft.X and pos.X <= topLeft.X + size.X
            and pos.Y >= topLeft.Y and pos.Y <= topLeft.Y + size.Y
        if releasedInside then state.activate() end
    end)

    local function page(name, order)
        local nav = make("TextButton", {
            Name = "Nav_" .. name,
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = PINK,
            BackgroundTransparency = 0.72,
            Text = "  " .. name,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            Active = true,
            Selectable = true,
            Interactable = true,
            ZIndex = 60,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = order,
            AutoButtonColor = false
        }, sidebar)
        corner(nav, 7)

        local body = make("ScrollingFrame", {
            Name = "Page_" .. name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = MUTED,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            ScrollingEnabled = true,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
            Active = false,
            Visible = false
        }, content)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingBottom = UDim.new(0, 10)
        }, body)
        local pageLayout = make("UIListLayout", {
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder
        }, body)
        updateScrollCanvas(body, pageLayout, 20)
        pages[name], navButtons[name] = body, nav
        pageScrollPositions[name] = Vector2.new(0, 0)
        body.ScrollingEnabled = false
        body.Active = false
        -- Only a stationary touch released inside this exact tab is a tap.
        -- Touch movement is never handled here: Roblox's ScrollingFrame owns
        -- the gesture, preventing accidental tab changes and competing motion.
        local function activateNav()
            if currentPageName == name then return end
            local now = os.clock()
            if now - lastTabSwitch < 0.5 then return end
            switchPage(name)
            lastTabSwitch = now
        end
        nav.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Touch then return end
            navTouchStates[input.TouchId] = {
                button = nav,
                startPosition = input.Position,
                moved = false,
                activate = activateNav
            }
        end)
        -- Desktop mouse input only. Do not use Activated for touch because
        -- touch scrolling can otherwise be interpreted as a button activation.
        nav.MouseButton1Click:Connect(activateNav)
        return body
    end

    local function heading(parent, text)
        return make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = MUTED,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left
        }, parent)
    end

    local function card(parent, title, description, height)
        local box = make("Frame", {
            Size = UDim2.new(1, 0, 0, height or 72),
            BackgroundColor3 = PANEL,
            BorderSizePixel = 0
        }, parent)
        corner(box, 9)
        make("TextLabel", {
            Position = UDim2.fromOffset(11, 7),
            Size = UDim2.new(1, -22, 0, 22),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left
        }, box)
        make("TextLabel", {
            Position = UDim2.fromOffset(11, 30),
            Size = UDim2.new(1, -22, 1, -35),
            BackgroundTransparency = 1,
            Text = description,
            TextColor3 = MUTED,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextXAlignment = Enum.TextXAlignment.Left
        }, box)
        return box
    end

    local states = {}
    local function toggle(parent, title, key)
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = PANEL,
            BorderSizePixel = 0
        }, parent)
        corner(row, 8)
        make("TextLabel", {
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -70, 1, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left
        }, row)
        local button = make("TextButton", {
            Position = UDim2.new(1, -49, 0.5, -11),
            Size = UDim2.fromOffset(39, 22),
            BackgroundColor3 = OFF,
            Text = "",
            AutoButtonColor = false
        }, row)
        corner(button, 11)
        local knob = make("Frame", {
            Position = UDim2.fromOffset(3, 3),
            Size = UDim2.fromOffset(16, 16),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0
        }, button)
        corner(knob, 8)
        states[key] = false
        bindTap(button, function()
            states[key] = not states[key]
            button.BackgroundColor3 = states[key] and PINK or OFF
            knob.Position = states[key] and UDim2.fromOffset(20, 3) or UDim2.fromOffset(3, 3)
        end)
    end

    local function action(parent, text, callback)
        local b = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = PANEL,
            Text = text,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            AutoButtonColor = true
        }, parent)
        corner(b, 8)
        bindTap(b, callback)
        return b
    end

    local home = page("Home", 1)
    local main = page("Fishing", 2)
    local quests = page("Quests", 3)
    local events = page("Limited Event", 4)
    local teleport = page("Teleport", 5)
    local serverHop = page("Server Hop", 6)
    local shop = page("Shop", 7)
    local upgrade = page("Upgrade", 8)
    local misc = page("Misc", 9)
    local settings = page("Setting", 10)

    card(home, "Xin chào, " .. player.DisplayName,
        "Tổng quan nhân vật và những vật phẩm đang có trong tài khoản.", 62)

    local dashboardValues = {}
    local function readPlayerValue(names)
        local containers = {}
        for _, name in ipairs({"leaderstats", "Data", "Stats"}) do
            local found = player:FindFirstChild(name)
            if found then table.insert(containers, found) end
        end
        table.insert(containers, player)
        for _, container in ipairs(containers) do
            if container then
                for _, child in ipairs(container:GetChildren()) do
                    local normalized = string.lower(child.Name:gsub("[%s_%-]", ""))
                    for _, name in ipairs(names) do
                        if normalized == string.lower(name:gsub("[%s_%-]", "")) then
                            if child:IsA("ValueBase") then return tostring(child.Value) end
                            return child.Name
                        end
                    end
                end
            end
        end
        for _, name in ipairs(names) do
            local value = player:GetAttribute(name)
            if value ~= nil then return tostring(value) end
        end
        return "Chưa có dữ liệu"
    end

    local function dashboardCard(label, names)
        local box = make("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = PANEL, BorderSizePixel = 0}, home)
        corner(box, 8)
        make("TextLabel", {
            Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -20, 0, 16),
            BackgroundTransparency = 1, Text = label, TextColor3 = MUTED,
            Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left
        }, box)
        local value = make("TextLabel", {
            Position = UDim2.fromOffset(10, 19), Size = UDim2.new(1, -20, 0, 22),
            BackgroundTransparency = 1, Text = "Đang tải...", TextColor3 = WHITE,
            Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left
        }, box)
        table.insert(dashboardValues, {label = value, names = names})
    end

    heading(home, "SESSION / THÔNG TIN NHÂN VẬT")
    dashboardCard("Level", {"Level", "Lvl"})
    dashboardCard("Balance", {"Balance", "Coins", "Cash", "Money"})
    dashboardCard("Rod", {"Rod", "FishingRod", "EquippedRod"})
    dashboardCard("Bait", {"Bait", "EquippedBait"})
    dashboardCard("Fish Caught", {"FishCaught", "CaughtFish", "TotalFish"})
    dashboardCard("Essence", {"Essence"})
    dashboardCard("Ticket", {"Ticket", "Tickets"})
    dashboardCard("Best HP", {"BestHP", "BaitHP"})

    heading(home, "ĐỒ ĐANG CÓ")
    local inventoryLabel = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 100), BackgroundColor3 = PANEL,
        Text = "Đang quét Backpack...", TextColor3 = WHITE, Font = Enum.Font.Gotham,
        TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, home)
    corner(inventoryLabel, 8)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)
    }, inventoryLabel)

    local function refreshDashboard()
        for _, item in ipairs(dashboardValues) do item.label.Text = readPlayerValue(item.names) end
        local names, seen = {}, {}
        local backpack = player:FindFirstChildOfClass("Backpack")
        local character = player.Character
        local containers = {}
        if backpack then table.insert(containers, backpack) end
        if character then table.insert(containers, character) end
        for _, container in ipairs(containers) do
                for _, child in ipairs(container:GetChildren()) do
                    if child:IsA("Tool") and not seen[child.Name] then
                        seen[child.Name] = true
                        table.insert(names, child.Name)
                    end
                end
            end
        table.sort(names)
        inventoryLabel.Text = #names > 0 and table.concat(names, "\\n") or "Chưa tìm thấy Tool trong Backpack/nhân vật."
    end
    refreshDashboard()
    task.spawn(function()
        while gui.Parent do task.wait(2); refreshDashboard() end
    end)

    -- Ưu tiên các chức năng câu cá và bán cá ở đầu tab Chính.
    heading(main, "CÂU CÁ")
    toggle(main, "Thả câu", "AutoFish")
    toggle(main, "Khóa cá - giữ thanh cá ở giữa", "LockBar")

    heading(main, "BÁN CÁ")
    local sellDrop = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = PANEL,
        Text = "  Bán cá                                      ▼",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, main)
    corner(sellDrop, 9)

    local sellMenu = make("Frame", {
        Name = "SellDropdown",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = SIDE,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true
    }, main)
    corner(sellMenu, 9)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 6),
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6)
    }, sellMenu)
    make("UIListLayout", {
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, sellMenu)

    local sellOpen = false
    bindTap(sellDrop, function()
        sellOpen = not sellOpen
        sellMenu.Visible = sellOpen
        sellMenu.Size = UDim2.new(1, 0, 0, sellOpen and 132 or 0)
        sellDrop.Text = "  Bán cá" .. (sellOpen and "                                      ▲" or "                                      ▼")
    end)

    local function sellOption(label, order)
        local button = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = PANEL,
            Text = "  " .. label,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = order,
            AutoButtonColor = true
        }, sellMenu)
        corner(button, 7)
        return button
    end

    local sellAllButton = sellOption("Sell All", 1)
    local sellSpamButton = sellOption("Sell Spam (UI)", 2)
    local sellFullButton = sellOption("Sell Full Inventory", 3)
    local sellSpamEnabled = false
    bindTap(sellAllButton, function()
        warn("[MoMo Hub] Sell All chưa được kết nối với chức năng bán cá của game.")
    end)
    bindTap(sellSpamButton, function()
        sellSpamEnabled = not sellSpamEnabled
        sellSpamButton.BackgroundColor3 = sellSpamEnabled and PINK or PANEL
        sellSpamButton.Text = sellSpamEnabled and "  ✓ Sell Spam (UI)" or "  Sell Spam (UI)"
        warn("[MoMo Hub] Sell Spam hiện chỉ là công tắc giao diện, chưa tự bán cá.")
    end)
    bindTap(sellFullButton, function()
        warn("[MoMo Hub] Sell Full Inventory chưa được kết nối với chức năng bán cá của game.")
    end)

    heading(main, "CHỌN KỸ NĂNG")
    local selected = {Z = true, X = true, C = true, V = true}
    local skillDrop = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = PANEL,
        Text = "  Chọn kỹ năng (4/4)                         ▼",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, main)
    corner(skillDrop, 9)

    local skillMenu = make("Frame", {
        Name = "SkillDropdown",
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = SIDE,
        BorderSizePixel = 0,
        Visible = false
    }, main)
    corner(skillMenu, 9)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 5),
        PaddingLeft = UDim.new(0, 6),
        PaddingRight = UDim.new(0, 6)
    }, skillMenu)
    make("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, skillMenu)

    local skillOpen = false
    local skillButtons = {}
    local function refreshSkillMenu()
        local count = 0
        for _, key in ipairs({"Z", "X", "C", "V"}) do
            if selected[key] then count = count + 1 end
            local button = skillButtons[key]
            if button then
                button.BackgroundColor3 = selected[key] and PINK or PANEL
                button.Text = (selected[key] and "✓  " or "＋  ") .. "Kỹ năng " .. key
            end
        end
        skillDrop.Text = "  Chọn kỹ năng (" .. count .. "/4)" .. (skillOpen and "                         ▲" or "                         ▼")
    end

    bindTap(skillDrop, function()
        skillOpen = not skillOpen
        skillMenu.Visible = skillOpen
        skillMenu.Size = UDim2.new(1, 0, 0, skillOpen and 156 or 0)
        refreshSkillMenu()
    end)

    for i, key in ipairs({"Z", "X", "C", "V"}) do
        local button = make("TextButton", {
            Name = "Skill_" .. key,
            Size = UDim2.new(1, 0, 0, 33),
            BackgroundColor3 = PINK,
            Text = "✓  Kỹ năng " .. key,
            TextColor3 = WHITE,
            Font = Enum.Font.GothamMedium,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = i,
            AutoButtonColor = true
        }, skillMenu)
        corner(button, 7)
        skillButtons[key] = button
        bindTap(button, function()
            selected[key] = not selected[key]
            refreshSkillMenu()
        end)
    end
    refreshSkillMenu()


    -- Các mục Fishing được bố trí theo mẫu UZEX Hub trong video.
    heading(main, "SELL FISH")
    toggle(main, "Auto Sell Fish", "AutoSellFish")

    local sellMethodDrop = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = PANEL,
        Text = "  Sell Method: When full     ▼",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, main)
    corner(sellMethodDrop, 8)
    local sellMethodMenu = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = SIDE,
        Visible = false,
        ClipsDescendants = true
    }, main)
    corner(sellMethodMenu, 8)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, sellMethodMenu)
    local sellMethodOpen = false
    for i, method in ipairs({"When full", "Sell all", "Manual"}) do
        local option = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = PANEL,
            Text = "  " .. method,
            TextColor3 = WHITE,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = i
        }, sellMethodMenu)
        bindTap(option, function()
            sellMethodDrop.Text = "  Sell Method: " .. method .. "     ▼"
            sellMethodOpen = false
            sellMethodMenu.Visible = false
            sellMethodMenu.Size = UDim2.new(1, 0, 0, 0)
        end)
        corner(option, 6)
    end
    bindTap(sellMethodDrop, function()
        sellMethodOpen = not sellMethodOpen
        sellMethodMenu.Visible = sellMethodOpen
        sellMethodMenu.Size = UDim2.new(1, 0, 0, sellMethodOpen and 108 or 0)
        sellMethodDrop.Text = "  Sell Method: " .. (sellMethodOpen and "When full     ▲" or "When full     ▼")
    end)

    heading(main, "FAVOURITE FISH")
    local fishNames = {}
    local function refreshFishChoices()
        table.clear(fishNames)
        local seen = {}
        local containers = {player:FindFirstChildOfClass("Backpack"), player.Character}
        for _, container in ipairs(containers) do
            if container then
                for _, item in ipairs(container:GetChildren()) do
                    if item:IsA("Tool") and not seen[item.Name] then
                        seen[item.Name] = true
                        table.insert(fishNames, item.Name)
                    end
                end
            end
        end
        table.sort(fishNames)
    end
    refreshFishChoices()

    local fishSelect = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = PANEL,
        Text = "  Select Fish: No Selection     ▼",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, main)
    corner(fishSelect, 8)
    local fishMenu = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = SIDE,
        Visible = false,
        ClipsDescendants = true
    }, main)
    corner(fishMenu, 8)
    make("UIListLayout", {Padding = UDim.new(0, 4)}, fishMenu)
    local fishMenuOpen = false
    local function rebuildFishMenu()
        for _, child in ipairs(fishMenu:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        refreshFishChoices()
        local options = #fishNames > 0 and fishNames or {"No fish Tool detected"}
        for i, fishName in ipairs(options) do
            local option = make("TextButton", {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = PANEL,
                Text = "  " .. fishName,
                TextColor3 = WHITE,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = i
            }, fishMenu)
            corner(option, 6)
            bindTap(option, function()
                if fishName ~= "No fish Tool detected" then
                    fishSelect.Text = "  Select Fish: " .. fishName .. "     ▼"
                end
                fishMenuOpen = false
                fishMenu.Visible = false
                fishMenu.Size = UDim2.new(1, 0, 0, 0)
            end)
        end
        return math.min(#options, 8) * 36
    end
    bindTap(fishSelect, function()
        fishMenuOpen = not fishMenuOpen
        if fishMenuOpen then
            local menuHeight = rebuildFishMenu()
            fishMenu.Size = UDim2.new(1, 0, 0, menuHeight)
            fishMenu.Visible = true
        else
            fishMenu.Visible = false
            fishMenu.Size = UDim2.new(1, 0, 0, 0)
        end
    end)
    toggle(main, "Auto Favourite Selected Fish", "AutoFavouriteFish")

    heading(main, "AUTO SKIP FISH")
    local skipFishLabel = make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = PANEL,
        Text = "  Fish to Skip: Chọn...",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, main)
    corner(skipFishLabel, 8)
    toggle(main, "Auto Skip Selected Fish", "AutoSkipFish")
    card(main, "Ghi chú", "Các nút Auto Sell / Favourite / Skip hiện là điều khiển giao diện. Cần tích hợp sự kiện của game để tự động thao tác thật.", 54)

    heading(main, "BOSS")
    local bossDrop = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = PANEL,
        Text = "  Chọn chế độ Boss                              ﹀",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true
    }, main)
    corner(bossDrop, 10)
    local bossChoice = 0
    bindTap(bossDrop, function()
        bossChoice = (bossChoice % 2) + 1
        bossDrop.Text = bossChoice == 1 and "  Boss 1 đã chọn" or "  Boss 2 đã chọn"
    end)
    heading(main, "BOSS VÀ TỰ ĐỘNG")
    toggle(main, "Tự động Boss 1 (UI)", "AutoBoss1")
    toggle(main, "Tự động Boss 2 (UI)", "AutoBoss2")
    toggle(main, "Tự động nhận quà (UI)", "AutoClaim")

    -- Lock Bar: tìm vạch xanh dọc (marker) nằm trên thanh câu cá dài,
    -- sau đó giữ tâm vạch ở giữa thanh. Chỉ tác động GUI phía client.
    local lockBarConnection
    local scanClock = 0
    local function findFishingMarker()
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if obj:IsA("GuiObject")
                and not obj:IsDescendantOf(gui)
                and obj.Visible
                and obj.AbsoluteSize.X > 0
                and obj.AbsoluteSize.Y > 0 then

                local color = obj.BackgroundColor3
                local isBlue = color.B > 0.35
                    and color.B > color.R * 1.35
                    and color.B > color.G * 1.05

                if isBlue and obj.AbsoluteSize.Y >= obj.AbsoluteSize.X * 1.4 then
                    local ancestor = obj.Parent
                    for _ = 1, 4 do
                        if not ancestor or not ancestor:IsA("GuiObject") then break end
                        local barSize = ancestor.AbsoluteSize
                        local markerSize = obj.AbsoluteSize
                        if barSize.X >= markerSize.X * 8
                            and barSize.X >= barSize.Y * 4
                            and markerSize.Y >= barSize.Y * 0.60 then
                            return obj, ancestor
                        end
                        ancestor = ancestor.Parent
                    end
                end
            end
        end
        return nil, nil
    end

    local function updateLockBar()
        if states.LockBar then
            if not lockBarConnection then
                lockBarConnection = RunService.RenderStepped:Connect(function(dt)
                    scanClock = scanClock + dt
                    if scanClock < 0.16 then return end
                    scanClock = 0

                    if not states.LockBar or not gui.Parent then
                        if lockBarConnection then
                            lockBarConnection:Disconnect()
                            lockBarConnection = nil
                        end
                        return
                    end

                    local marker, bar = findFishingMarker()
                    if marker and bar then
                        local p = marker.Position
                        marker.Position = UDim2.new(
                            0.5, -marker.AnchorPoint.X * marker.AbsoluteSize.X,
                            p.Y.Scale, p.Y.Offset
                        )
                    end
                end)
            end
        elseif lockBarConnection then
            lockBarConnection:Disconnect()
            lockBarConnection = nil
        end
    end

    -- Observe the LockBar switch without changing the shared toggle UI helper.
    local lockBarStateWatcher
    lockBarStateWatcher = RunService.Heartbeat:Connect(function()
        if not gui.Parent then
            if lockBarStateWatcher then lockBarStateWatcher:Disconnect() end
            if lockBarConnection then lockBarConnection:Disconnect() end
            return
        end
        updateLockBar()
    end)

    heading(quests, "QUESTS")
    card(quests, "Nhiệm vụ", "Tab đã tạo. Tiến độ nhiệm vụ cần dữ liệu/API nhiệm vụ của game để hiển thị chính xác.", 76)

    heading(events, "LIMITED EVENT")
    card(events, "Sự kiện giới hạn", "Danh sách sự kiện và phần thưởng cần dữ liệu do game cung cấp.", 76)

    heading(serverHop, "SERVER HOP")
    card(serverHop, "Chuyển máy chủ", "Chưa kết nối danh sách máy chủ hoặc API chuyển server của game; hiện chỉ là giao diện.", 76)

    local savedPosition
    heading(teleport, "VỊ TRÍ NHÂN VẬT")
    action(teleport, "Lưu vị trí hiện tại", function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then savedPosition = root.CFrame end
    end)
    action(teleport, "Trở về vị trí đã lưu", function()
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root and savedPosition then root.CFrame = savedPosition end
    end)
    card(teleport, "Lưu ý", "Tính năng vị trí chỉ tác động phía client và có thể bị máy chủ trò chơi ghi đè.", 58)

    local floating
    heading(shop, "SHOP")
    card(shop, "Cửa hàng", "Tab Shop đã tạo. Mua vật phẩm cần kết nối dữ liệu cửa hàng và giao dịch của game.", 76)

    heading(upgrade, "UPGRADE")
    card(upgrade, "Nâng cấp", "Khu vực nâng cấp đã được thêm. Các thao tác nâng cấp cần dữ liệu và cơ chế nâng cấp của game.", 76)

    heading(misc, "MISC")
    card(misc, "Tiện ích khác", "Các tiện ích bổ sung sẽ được đặt trong tab này.", 62)
    action(misc, "Làm mới thông tin Home", function()
        refreshDashboard()
    end)

    heading(settings, "SETTING")
    card(settings, "Cài đặt giao diện", "Điều khiển hiển thị MoMo Hub.", 58)
    action(settings, "Ẩn giao diện", function()
        window.Visible = false
        floating.Visible = true
    end)
    action(settings, "Mở lại Home", function()
        switchPage("Home")
    end)


    -- Floating button styled like the supplied icon: vivid magenta rounded
    -- square, with two large stacked white "mo" lines.
    floating = make("TextButton", {
        Name = "FloatingMoMo",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.55, 0),
        Size = UDim2.fromOffset(40, 40),
        BackgroundColor3 = Color3.fromRGB(176, 0, 99),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = true,
        Active = true,
        Selectable = true,
        Visible = true,
        ZIndex = 100
    }, gui)
    corner(floating, 12)

    make("TextLabel", {
        Name = "MoMoTop",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0.04, 0),
        Size = UDim2.new(1, 0, 0.44, 0),
        Text = "mo",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        Active = false,
        ZIndex = 101
    }, floating)
    make("TextLabel", {
        Name = "MoMoBottom",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0.50, 0),
        Size = UDim2.new(1, 0, 0.44, 0),
        Text = "mo",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack,
        TextScaled = true,
        Active = false,
        ZIndex = 101
    }, floating)

    local function showWindow()
        window.Visible = true
        floating.Visible = true
    end
    local function hideWindow()
        window.Visible = false
        floating.Visible = true
    end
    -- Minimize: collapse the window and leave the small floating icon.
    bindTap(minimize, hideWindow)

    -- X: fully shut down and remove the hub, including the floating icon.
    bindTap(close, function()
        gui:Destroy()
    end)

    -- Floating icon: reopen the window; it remains visible at all times
    -- while the hub is running.
    makeDraggable(header, window, nil, true)
    makeDraggable(floating, floating, function()
        window.Visible = not window.Visible
        floating.Visible = true
    end)

    -- Both the main window (by its header) and the floating icon are draggable.

    switchPage("Home")
    gui.Enabled = true
    window.Visible = true
    floating.Visible = true
    print("[MoMo Hub] MENU DISPLAYED - FLOATING TOGGLE ALWAYS VISIBLE")
end, function(message)
    return debug.traceback(tostring(message), 2)
end)

if not ok then
    reportError(err)
end
