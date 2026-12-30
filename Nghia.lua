-- StarIce Hub | Heavyweight Fishing (một file duy nhất)
-- Dán file này vào tab Script của trang admin, người dùng chạy bằng loader
local base = getfenv()
setfenv(1, setmetatable({}, { __index = base }))

-- key được kiểm tra bởi loader của web (chỉ gửi script khi key đúng)

-- ===== CÔNG TẮC AUTO EXECUTE =====
-- Tắt: không tự load menu sau khi đổi server / vào lại game.
-- Script chạy trong 10 giây đầu của server được coi là tự load. Sau đó bấm Execute 1 lần là lên.
do
	local env = (getgenv and getgenv()) or _G
	local isAuto = env.StarIceAuto or time() < 10
	env.StarIceAuto = nil
	local saved
	pcall(function()
		saved = game:GetService("HttpService"):JSONDecode(readfile("StarCrowHub/Heavyweigh Fishing.json"))
	end)
	if isAuto and saved and saved.AutoExe == false then
		if env.StarIceSkippedJob ~= game.JobId then
			env.StarIceSkippedJob = game.JobId
			-- Auto Rejoin vẫn hoạt động dù không hiện menu
			if saved.AutoRejoin then
				pcall(function()
					local gui = game:GetService("GuiService")
					local rejoining = false
					gui.ErrorMessageChanged:Connect(function(message)
						if rejoining or not message or message == "" then return end
						local ok, code = pcall(function() return gui:GetErrorCode().Value end)
						if ok and (code == 264 or code == 273) then return end
						rejoining = true
						while true do
							task.wait(5)
							pcall(function()
								game:GetService("TeleportService"):Teleport(game.PlaceId, game:GetService("Players").LocalPlayer)
							end)
							task.wait(10)
						end
					end)
				end)
			end
		end
		return
	end
end

-- ===== TỰ CHẠY LẠI SAU KHI ĐỔI SERVER / SERVER REBOOT =====
-- Xếp hàng ngay khi script vừa chạy (không đợi OnTeleport). Đoạn được xếp hàng lại tự xếp tiếp
-- trước mọi lệnh chờ, nên bị chuyển server 2 lần liên tiếp vẫn chạy lại.
do
	local BOOT = [==[
local BOOT = ...
local env = (getgenv and getgenv()) or _G
if env.StarIceBooted == game.JobId then return end
env.StarIceBooted = game.JobId

local queueFn = (syn and syn.queue_on_teleport) or queue_on_teleport or queueonteleport
	or (fluxus and fluxus.queue_on_teleport)
if queueFn and env.StarIceQueued ~= game.JobId then
	if pcall(queueFn, "local s = " .. string.format("%q", BOOT) .. "\nloadstring(s)(s)") then
		env.StarIceQueued = game.JobId
	end
end

if not game:IsLoaded() then game.Loaded:Wait() end

-- tắt Auto Execute thì không tự chạy lại
local off = false
pcall(function()
	local saved = game:GetService("HttpService"):JSONDecode(readfile("StarCrowHub/Heavyweigh Fishing.json"))
	off = saved.AutoExe == false
end)
if off then return end

local Players = game:GetService("Players")
while not Players.LocalPlayer do task.wait(0.5) end
-- đợi nhân vật tối đa 30s, game còn ở màn hình menu thì vẫn chạy
local start = os.clock()
while not Players.LocalPlayer.Character and os.clock() - start < 30 do task.wait(0.5) end
task.wait(3)

-- server vừa reboot dễ lỗi mạng, nên thử tải nhiều lần
for i = 1, 10 do
	local ok, src = pcall(function()
		return game:HttpGet("https://starice-hub.nghia268211.workers.dev/script.lua")
	end)
	local fn = ok and loadstring(src)
	if fn then
		env.StarIceAuto = true
		fn()
		return
	end
	warn("[StarIce] Tự chạy lại lỗi lần " .. i .. ": " .. tostring(src):sub(1, 200))
	task.wait(5)
end
]==]

	function StarIceQueueReExecute()
		local env = (getgenv and getgenv()) or _G
		if env.StarIceQueued == game.JobId then return end
		local queueFn = (syn and syn.queue_on_teleport) or queue_on_teleport or queueonteleport
			or (fluxus and fluxus.queue_on_teleport)
		if not queueFn then
			warn("[StarIce] Executor không hỗ trợ queue_on_teleport, không tự chạy lại được")
			return
		end
		if pcall(queueFn, "local s = " .. string.format("%q", BOOT) .. "\nloadstring(s)(s)") then
			env.StarIceQueued = game.JobId
		end
	end

	-- lưu GameId để file autoexec biết đúng game này
	pcall(function()
		if not isfolder("StarCrowHub") then makefolder("StarCrowHub") end
		local off = false
		pcall(function()
			local saved = game:GetService("HttpService"):JSONDecode(readfile("StarCrowHub/Heavyweigh Fishing.json"))
			off = saved.AutoExe == false
		end)
		if not off then
			writefile("StarCrowHub/gameid.txt", tostring(game.GameId))
		elseif isfile("StarCrowHub/gameid.txt") then
			delfile("StarCrowHub/gameid.txt")
		end
	end)

	StarIceQueueReExecute()
end

-- ===== TỰ KẾT NỐI MCP (chỉ bật trên máy có file MoMoHub/mcp.txt) =====
-- Ghi vào file đó địa chỉ máy chạy MCP server, ví dụ: localhost:16384
task.spawn(function()
	local env = (getgenv and getgenv()) or _G
	if env.StarIceMCP then return end

	local addr
	pcall(function()
		if isfile("MoMoHub/mcp.txt") then
			addr = string.gsub(readfile("MoMoHub/mcp.txt"), "%s", "")
		end
	end)
	if not addr or addr == "" then return end

	env.StarIceMCP = true
	env.BridgeURL = addr
	for _ = 1, 10 do
		local ok, err = pcall(function()
			local src = game:HttpGet("http://" .. addr .. "/script.luau")
			local fn = assert(loadstring(src))
			task.spawn(fn)
		end)
		if ok then return end
		warn("[StarIce] Chưa kết nối được MCP: " .. tostring(err))
		task.wait(5)
	end
	env.StarIceMCP = nil
end)

-- chạy lại script thì đóng bản cũ trước, tránh hai bản cùng auto
-- ===== GIAO DIỆN MOMO (thay cho thư viện Fluent cũ) =====
do
	local sharedEnv = (getgenv and getgenv()) or _G
	if sharedEnv.OrchidHubClose then pcall(sharedEnv.OrchidHubClose) end
	local Players, UIS = game:GetService("Players"), game:GetService("UserInputService")
	local rgb = Color3.fromRGB
	local DARK, SIDE, CARD = rgb(28,82,120), rgb(36,96,138), rgb(70,130,170)
	local PINK, LINE, OFF = rgb(80,155,200), rgb(185,232,255), rgb(50,112,155)
	local WHITE, GOLD = rgb(255,255,255), rgb(100,210,255)
	local Lib = { Unloaded = false, Toggles = {}, Lang = "en", Texts = {} }

	-- ===== NGÔN NGỮ: thêm / sửa bản dịch ở bảng này =====
	Lib.VI = {
		["Boost FPS"] = "Giảm lag (tăng FPS)",
		["Disable Player VFX"] = "Ẩn người chơi khác (VFX)",
		["Disable 3D Rendering (AFK)"] = "Tắt hình 3D khi treo máy",
		["Server Hop"] = "Chuyển server",
		["LIST SERVER HOP"] = "TÌM MÁY CHỦ",
		["JOB ID"] = "MÃ MÁY CHỦ (JOB ID)",
		["Job ID"] = "Mã máy chủ",
		["Enter Job ID..."] = "Nhập mã máy chủ...",
		["Join Job ID"] = "Vào theo mã",
		["Copy Current Job ID"] = "Sao chép mã hiện tại",
		["Event Type"] = "Loại sự kiện",
		["Weather Target"] = "Thời tiết cần tìm",
		["Weather"] = "Thời tiết",
		["Blazing Sun"] = "Nắng gắt",
		["Foggy"] = "Sương mù",
		["Rainy"] = "Mưa",
		["Snowy"] = "Tuyết",
		["Thunderstorm"] = "Giông bão",
		["Windy"] = "Gió",
		["Auto Hop Confirmed Events"] = "Tự đổi tới khi có sự kiện",
		["Refresh Server List"] = "Tải lại danh sách",
		["Auto Lock Bar"] = "Tự khoá thanh",
		["Status"] = "Trạng thái",
		["idle"] = "đang chờ",
		["checking"] = "đang kiểm tra",
		["found"] = "đã tìm thấy",
		["hopping"] = "đang chuyển",
		["loading"] = "đang tải",
		["list offline"] = "không tải được",
		["Press Run to load the server list."] = "Bấm Chạy để tải danh sách máy chủ.",
		["Event confirmed in this server."] = "Máy chủ này đang có sự kiện.",
		["Server list loaded."] = "Đã tải danh sách máy chủ.",
		["Could not reach the server list."] = "Không lấy được danh sách máy chủ.",
		["waiting"] = "đang chờ server",
		["API Key"] = "Key API (nếu có)",
		["API URL"] = "Link API",
		["The API returned no servers."] = "API không trả về server nào.",
		["No matching server yet, retrying."] = "Chưa có server đúng sự kiện, sẽ hỏi lại.",
		["Hide Name and ID"] = "Ẩn tên và ID",
		["Auto Rejoin"] = "Tự vào lại khi bị văng",
		["Instant"] = "Ngay lập tức",
		["Delay"] = "Có độ trễ",
		["Normal"] = "Thường",
		["Hard"] = "Khó",
		["Nightmare"] = "Ác mộng",
		["Easy"] = "Dễ",
		["Cash"] = "Tiền",
		["Sell Full Inventory"] = "Bán khi đầy kho",
		["Sell Full Inventory X2"] = "Bán khi đầy kho X2",
		["Buy Rod"] = "Mua cần câu",
		["Secret Rod"] = "Cần câu bí mật",
		["Teleport NPC"] = "Dịch chuyển tới NPC",
		["Teleport Player"] = "Dịch chuyển tới người chơi",
		["Remote UI"] = "Bảng từ xa",
		["Opened Skill Upgrade"] = "Đã mở nâng cấp chiêu",
		["Closed Skill Upgrade"] = "Đã đóng nâng cấp chiêu",
		["Opened Learn Skill"] = "Đã mở học chiêu",
		["Closed Learn Skill"] = "Đã đóng học chiêu",
		["Opened Item Exchange"] = "Đã mở bảng trao đổi",
		["Closed Item Exchange"] = "Đã đóng bảng trao đổi",
		["Opened Trait"] = "Đã mở đặc tính",
		["Closed Trait"] = "Đã đóng đặc tính",
		["Opened Guild"] = "Đã mở bang hội",
		["Closed Guild"] = "Đã đóng bang hội",
		["Opened The Shadow"] = "Đã mở The Shadow",
		["00:00 UTC reached! Resuming Auto Claim Ticket..."] = "Đã qua 00:00 UTC! Tiếp tục tự nhận vé...",
		["Daily limit reached. Waiting for 00:00 UTC reset..."] = "Đã hết lượt hôm nay. Đợi làm mới lúc 00:00 UTC (7 giờ sáng)...",
		["God Spirit has not spawned on the map yet!"] = "God Spirit chưa xuất hiện trên bản đồ!",
		["Support Enzo, Long DiaoHai, Namless Octoparasite, Black Tortoise Bloodline, Wrathful Vajra, White Tiger"] = "Hỗ trợ Enzo, Long DiaoHai, Namless Octoparasite, Black Tortoise Bloodline, Wrathful Vajra, White Tiger",
		["Home"] = "Trang chủ",
		["Fishing"] = "Câu cá",
		["Boss"] = "Boss",
		["Quests"] = "Nhiệm vụ",
		["Limited Event"] = "Sự kiện",
		["Teleport"] = "Dịch chuyển",
		["Shop"] = "Cửa hàng",
		["Upgrade"] = "Nâng cấp",
		["Player"] = "Người chơi",
		["Misc"] = "Khác",
		["Settings"] = "Cài đặt",
		["SESSION"] = "PHIÊN CHƠI",
		["Level"] = "Cấp",
		["Balance"] = "Số dư",
		["Session"] = "Phiên này",
		["Rod"] = "Cần câu",
		["Crystal"] = "Pha lê",
		["Essence"] = "Tinh chất",
		["Bait"] = "Mồi câu",
		["Fish Caught"] = "Cá đã câu",
		["Ticket"] = "Vé",
		["Trait Reroll"] = "Đổi đặc tính",
		["Heaviest Fish"] = "Cá nặng nhất",
		["Base HP"] = "Máu gốc",
		["Auto Cast"] = "Tự thả câu",
		["Cast Method"] = "Kiểu thả câu",
		["Cast Delay Sec"] = "Trễ thả câu (giây)",
		["Auto Skill"] = "Tự dùng chiêu",
		["Select Skill"] = "Chọn chiêu",
		["Auto Equip Best Bait"] = "Tự lắp mồi tốt nhất",
		["Auto Equip Bait"] = "Tự lắp mồi",
		["Select Bait"] = "Chọn mồi",
		["Auto Give Fish"] = "Tự nộp cá",
		["Select Boss Fish"] = "Chọn cá boss",
		["Filter Boss"] = "Lọc boss",
		["Select Boss"] = "Chọn boss",
		["Auto Favorite Boss"] = "Tự yêu thích boss",
		["Auto Favorite Boss Fish"] = "Tự yêu thích cá boss",
		["Boss Fight"] = "Đánh boss",
		["Select Boss Mode"] = "Chọn chế độ boss",
		["Auto Enzo"] = "Tự đánh Enzo",
		["Auto Long DiaoHai"] = "Tự đánh Long DiaoHai",
		["Auto Join Trial White Tiger"] = "Tự vào thử thách Bạch Hổ",
		["Tiger Run Time (s)"] = "Thời gian chạy Bạch Hổ (giây)",
		["Auto Join Wrathful Vajra"] = "Tự vào Wrathful Vajra",
		["Auto Mini Game"] = "Tự chơi mini game",
		["Auto Claim Daily Quest"] = "Tự nhận nhiệm vụ ngày",
		["Ticket Quest"] = "Nhiệm vụ vé",
		["Auto Claim Quest Ticket"] = "Tự nhận vé nhiệm vụ",
		["Quest Mode"] = "Độ khó nhiệm vụ",
		["Movement"] = "Di chuyển",
		["Walk Speed"] = "Tốc độ chạy",
		["Speed"] = "Tốc độ",
		["Fly"] = "Bay",
		["Fly Speed"] = "Tốc độ bay",
		["Noclip"] = "Đi xuyên tường",
		["Infinite Jump"] = "Nhảy vô hạn",
		["Walk On Water"] = "Đi trên nước",
		["Players"] = "Người chơi",
		["ESP Players"] = "Hiện vị trí người chơi",
		["ESP Skills"] = "Hiện chiêu (ESP)",
		["Upgrade Character"] = "Nâng cấp nhân vật",
		["Upgrade Type"] = "Loại nâng cấp",
		["Auto Upgrade Character"] = "Tự nâng cấp nhân vật",
		["Island"] = "Đảo",
		["Select Island"] = "Chọn đảo",
		["Teleport To Island"] = "Tới đảo",
		["NPC"] = "NPC",
		["Select NPC"] = "Chọn NPC",
		["Teleport To NPC"] = "Tới NPC",
		["Select Player"] = "Chọn người chơi",
		["Teleport To Player"] = "Tới người chơi",
		["Spectate Player"] = "Theo dõi người chơi",
		["Selling"] = "Bán cá",
		["Auto Sell All"] = "Tự bán tất cả",
		["Sell Method"] = "Kiểu bán",
		["Sell Delay Min"] = "Trễ bán (phút)",
		["Buy Bait"] = "Mua mồi",
		["Buy Amount"] = "Số lượng mua",
		["Buy Delay Min"] = "Trễ mua (phút)",
		["Auto Buy Bait"] = "Tự mua mồi",
		["Craft Bait"] = "Chế mồi",
		["Craft Amount"] = "Số lượng chế",
		["Auto Craft Bait"] = "Tự chế mồi",
		["Visual"] = "Hiển thị",
		["Anti AFK"] = "Chống treo máy bị kick",
		["FullBright"] = "Sáng toàn bản đồ",
		["No Fog"] = "Xoá sương mù",
		["Codes"] = "Mã quà",
		["Redeem All Codes"] = "Nhập tất cả mã",
		["Remote Menus"] = "Mở bảng từ xa",
		["Open Skill Upgrade"] = "Mở nâng cấp chiêu",
		["Open Learn Skill"] = "Mở học chiêu",
		["Open Exchange UI"] = "Mở bảng trao đổi",
		["Open Trait"] = "Mở đặc tính",
		["Open Guild"] = "Mở bang hội",
		["Open The Shadow"] = "Mở The Shadow",
		["Index"] = "Sổ tay cá",
		["Unlock All Fish"] = "Mở khoá tất cả cá",
		["Minimize UI Keybind"] = "Phím ẩn/hiện menu",
		["Auto Execute"] = "Tự chạy lại script",
		["Position"] = "Vị trí",
		["Save Position"] = "Lưu vị trí",
		["Auto TP Position"] = "Tự tới vị trí đã lưu",
		["Delete Position"] = "Xoá vị trí",
		["Saved Position!"] = "Đã lưu vị trí!",
		["Deleted Position!"] = "Đã xoá vị trí!",
		["Run"] = "Chạy",
		["Boss Cooldown"] = "Boss đang hồi",
		["White Tiger Trial"] = "Thử thách Bạch Hổ",
		["You don't have the White Tiger Trial item!"] = "Bạn chưa có vật phẩm thử thách Bạch Hổ!",
		["Material Bait"] = "Mồi nguyên liệu",
		["Character not found!"] = "Không tìm thấy nhân vật!",
		["No bait found in inventory"] = "Không có mồi trong túi đồ",
	}
	Lib.ENPatterns = {
		{ "^Đang chuyển server %((.-)%)$", "Hopping server (%1)" },
		{ "^Chưa lấy được vị trí của (.-) %(ở quá xa%)$", "Cannot locate %1 (too far away)" },
	}
	Lib.EN = {
		["Không tìm thấy server khác, thử lại sau"] = "No other server found, try again later",
		["Chuyển server thất bại, thử lại sau"] = "Server hop failed, try again later",
		["Hãy nhập Job ID trước"] = "Enter a Job ID first",
		["Không tìm thấy server phù hợp"] = "No matching server found",
		["Đợi một chút..."] = "Wait a moment...",
		["Không vào được Job ID này"] = "Could not join this Job ID",
		["Đã sao chép Job ID"] = "Job ID copied",
		["Executor không hỗ trợ sao chép"] = "Your executor cannot copy",
		["Chọn..."] = "Select...", ["Tìm..."] = "Search...", ["Nhấn phím..."] = "Press a key..." }
	-- câu có tên vật phẩm / người chơi ghép ở giữa
	Lib.Patterns = {
		{ "^(%d+) servers$", "%1 máy chủ" },
		{ "^(.-) waiting for weather%.%.%.$", "%1 đang chờ thời tiết..." },
		{ "^(.-) is on cooldown %- (.-)$", "%1 đang hồi - còn %2" },
		{ "^Equipped (.-) %- Luck (.-)$", "Đã lắp %1 - May mắn %2" },
		{ "^No (.-) found in inventory$", "Không có %1 trong túi đồ" },
		{ "^Bought (.-)$", "Đã mua %1" },
		{ "^(.-) not found in server!$", "Không tìm thấy %1 trong máy chủ!" },
		{ "^Teleported to (.-)!$", "Đã dịch chuyển tới %1!" },
		{ "^(.-) has not spawned on the map yet!$", "%1 chưa xuất hiện trên bản đồ!" },
		{ "^Player (.-) not found!$", "Không tìm thấy người chơi %1!" },
		{ "^(.-) has no character spawned!$", "Nhân vật của %1 chưa xuất hiện!" },
		{ "^Unlocked all fish in Index %((.-) updated%)$", "Đã mở khoá toàn bộ sổ tay cá (cập nhật %1)" },
	}
	function Lib:T(text)
		if self.Lang ~= "vi" then
			if self.EN[text] then return self.EN[text] end
			for _, p in ipairs(self.ENPatterns) do
				local result, n = string.gsub(text, p[1], p[2])
				if n > 0 then return result end
			end
			return text
		end
		if self.VI[text] then return self.VI[text] end
		for _, p in ipairs(self.Patterns) do
			local result, n = string.gsub(text, p[1], p[2])
			if n > 0 then return result end
		end
		return text
	end
	-- nhớ lại hàm vẽ chữ để đổi ngôn ngữ ngay, không cần chạy lại script
	function Lib:Bind(draw)
		table.insert(self.Texts, draw)
		draw()
	end
	function Lib:SetLanguage(lang)
		self.Lang = lang
		for _, draw in ipairs(self.Texts) do draw() end
	end
	local function tr(o, key, prefix, prop)
		Lib:Bind(function() o[prop or "Text"] = (prefix or "") .. Lib:T(key) end)
	end

	local function make(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function round(o) make("UICorner", { CornerRadius = UDim.new(0, 12) }, o) return o end
	local function shown(o)
		while o and o:IsA("GuiObject") do
			if not o.Visible then return false end
			o = o.Parent
		end
		return o ~= nil
	end
	local function onScreen(o)
		if not shown(o) then return false end
		local view = o:FindFirstAncestorWhichIsA("ScrollingFrame")
		if not view then return true end
		local y, top = o.AbsolutePosition.Y, view.AbsolutePosition.Y
		return y + o.AbsoluteSize.Y > top and y < top + view.AbsoluteSize.Y
	end
	Lib.Shown = shown
	local function label(parent, str, size, pos, sz, bold)
		return make("TextLabel", { BackgroundTransparency = 1, Text = str, TextSize = size, Position = pos, Size = sz,
			TextColor3 = WHITE, TextWrapped = true, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left }, parent)
	end
	local function button(parent, str, pos, sz, bg)
		return round(make("TextButton", { Text = str, Position = pos, Size = sz, BackgroundColor3 = bg, TextColor3 = WHITE,
			Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 0.3 }, parent))
	end
	local function list(parent) make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, parent) end
	local function scroller(parent, pos, sz)
		local s = make("ScrollingFrame", { Position = pos, Size = sz, BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y }, parent)
		list(s)
		make("UIPadding", { PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
			PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, s)
		return s
	end
	local function call(fn, ...)
		if fn then
			local ok, err = pcall(fn, ...)
			if not ok then warn("[StarIce Hub] " .. tostring(err)) end
		end
	end
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local gui = make("ScreenGui", { Name = "MoMoHubUI", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 5000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
	Lib.GUI = gui

	-- tô chữ trắng thành dải trắng -> xanh nhạt -> tím (theo từng ký tự)
	local function gradientText(text)
		local total = 0
		for _ in utf8.graphemes(text) do total = total + 1 end
		local out, i = {}, 0
		local esc = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }
		for first, last in utf8.graphemes(text) do
			local t = total > 1 and i / (total - 1) or 0
			local c = t < 0.5 and rgb(255,255,255):Lerp(rgb(140,215,255), t * 2)
				or rgb(140,215,255):Lerp(rgb(180,162,255), (t - 0.5) * 2)
			local ch = string.sub(text, first, last)
			table.insert(out, '<font color="#' .. c:ToHex() .. '">' .. (esc[ch] or ch) .. '</font>')
			i = i + 1
		end
		return table.concat(out)
	end
	gui.DescendantAdded:Connect(function(o)
		if not (o:IsA("TextLabel") or o:IsA("TextButton")) or o.Name == "Paint" or o.RichText then return end
		if o.Parent:FindFirstChildOfClass("UIGradient") then return end -- chữ trên nút Run giữ màu trắng
		local paint = Instance.new("TextLabel")
		paint.Name, paint.BackgroundTransparency, paint.RichText = "Paint", 1, true
		paint.Size, paint.TextColor3 = UDim2.fromScale(1, 1), rgb(255,255,255)
		local hidden, base = false, o.TextTransparency
		local function sync()
			local white = o.TextColor3 == rgb(255,255,255) -- chữ màu khác giữ nguyên
			if white ~= hidden then
				if white then base = o.TextTransparency end
				hidden = white
				o.TextTransparency = white and 1 or base
			end
			paint.Visible = white
			for _, p in ipairs({ "Font", "TextSize", "TextWrapped", "TextTruncate", "TextXAlignment", "TextYAlignment" }) do
				paint[p] = o[p]
			end
			paint.TextTransparency = base
			paint.Text = gradientText(o.Text)
		end
		for _, p in ipairs({ "Text", "TextColor3", "TextSize", "TextXAlignment", "Font" }) do
			o:GetPropertyChangedSignal(p):Connect(sync)
		end
		sync()
		paint.Parent = o
	end)

	local toasts = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10),
		Size = UDim2.fromOffset(240, 400), BackgroundTransparency = 1 }, gui)
	make("UIListLayout", { Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
	function Lib:Notify(o)
		local body = Lib:T(tostring(o.Content or ""))
		if o.SubContent then body = body .. "\n" .. tostring(o.SubContent) end
		local f = round(make("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = SIDE, BackgroundTransparency = 0.25, ClipsDescendants = true }, toasts))
		label(f, Lib:T(tostring(o.Title or "StarIce Hub")), 12, UDim2.fromOffset(8, 4), UDim2.new(1, -16, 0, 16), true)
		label(f, body, 11, UDim2.fromOffset(8, 22), UDim2.new(1, -16, 1, -26))
		task.delay(tonumber(o.Duration) or 4, function() f:Destroy() end)
	end

	-- CHỈNH CỠ Ở ĐÂY (số càng nhỏ thì càng bé)
	local UI_SIZE = 0.8     -- cửa sổ menu (1 = cỡ cũ)
	local FLOAT_SIZE = 40 / 68 -- nút menu nổi 40x40 (1 = cỡ cũ 68x68)

	function Lib:CreateWindow(opts)
		local Window = { MinimizeKey = opts.MinimizeKey or Enum.KeyCode.LeftControl }
		local window = round(make("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 12),
			Size = UDim2.fromOffset(560, 360), BackgroundColor3 = DARK, BackgroundTransparency = 0.3, ClipsDescendants = true }, gui))
		local EDGE = WHITE
		window:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, 18) -- góc ngoài tròn hơn
		local border = make("UIStroke", { Color = WHITE, Thickness = 2.5, Transparency = 0 }, window) -- viền hub trắng đen
		local shine = make("UIGradient", { Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255,255,255)), ColorSequenceKeypoint.new(0.5, rgb(0,0,0)),
			ColorSequenceKeypoint.new(1, rgb(255,255,255)) }) }, border)
		local spin = game:GetService("TweenService"):Create(shine, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
			{ Rotation = 360 })
		spin:Play() -- 5 giây một vòng
		make("Frame", { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = EDGE, BorderSizePixel = 0 }, window)
		make("Frame", { Position = UDim2.fromOffset(135, 44), Size = UDim2.new(0, 2, 1, -44), BackgroundColor3 = EDGE, BorderSizePixel = 0 }, window)
		local scale = make("UIScale", {}, window)
		local camera = workspace.CurrentCamera
		local function fit()
			local v = camera.ViewportSize
			scale.Scale = UI_SIZE * math.min(1, (v.X - 20) / 560, (v.Y - 20) / 360)
		end
		fit()
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

		local header = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true }, window)
		label(header, "| " .. opts.Title, 15, UDim2.fromOffset(14, 0), UDim2.fromOffset(120, 44), true)
		local subtitle = label(header, "", 11, UDim2.fromOffset(140, 0), UDim2.new(1, -225, 0, 44))
		subtitle.TextXAlignment = Enum.TextXAlignment.Right
		tr(subtitle, opts.SubTitle or "")
		Window.TitleBar = { Frame = header }
		local mini = button(header, "-", UDim2.new(1, -76, 0, 7), UDim2.fromOffset(32, 30), PINK)
		local close = button(header, "X", UDim2.new(1, -38, 0, 7), UDim2.fromOffset(32, 30), PINK)

		-- hiệu ứng bật / tắt: cửa sổ phóng nảy, nút nổi nhún và toả vòng sáng
		local TS = game:GetService("TweenService")
		local opened = true
		local function tween(o, t, props, style, dir)
			local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
			tw:Play()
			return tw
		end
		local stroke = window:FindFirstChildOfClass("UIStroke")
		local function fitted()
			local v = camera.ViewportSize
			return UI_SIZE * math.min(1, (v.X - 20) / 560, (v.Y - 20) / 360)
		end
		-- chuyển động kiểu UZEX: thu/phóng quanh tâm + mờ dần, không nảy
		local function animate()
			local base, quint = fitted(), Enum.EasingStyle.Quint
			if opened then spin:Play() else spin:Pause() end -- ẩn menu thì dừng viền cho đỡ lag
			if Lib.Arrow then tween(Lib.Arrow, 0.25, { Rotation = opened and 180 or 0 }, quint) end
			if opened then
				window.Visible = true
				tween(scale, 0.25, { Scale = base }, quint)
				tween(window, 0.2, { GroupTransparency = 0 })
				tween(stroke, 0.2, { Transparency = 0 })
			else
				local quad, into = Enum.EasingStyle.Quad, Enum.EasingDirection.In
				tween(stroke, 0.18, { Transparency = 1 }, quad, into)
				tween(scale, 0.18, { Scale = base * 0.75 }, quad, into)
				tween(window, 0.18, { GroupTransparency = 1 }, quad, into).Completed:Connect(function()
					if not opened then window.Visible = false end
				end)
			end
		end
		function Lib.Toggle()
			opened = not opened
			animate()
		end
		-- lần mở đầu tiên cũng có hiệu ứng
		scale.Scale, window.GroupTransparency, stroke.Transparency = fitted() * 0.8, 1, 1
		animate()
		mini.Activated:Connect(Lib.Toggle)
		local function shutdown()
			if Lib.Unloaded then return end
			Lib.Closing = true -- SaveConfig bỏ qua để không ghi đè cài đặt
			for _, t in ipairs(Lib.Toggles) do
				if t.Value then pcall(t.SetValue, t, false) end
			end
			Lib.Unloaded = true
			gui:Destroy()
		end
		sharedEnv.OrchidHubClose = shutdown
		-- bấm X: dọn sạch phiên đang chạy (giữ cài đặt và key), chạy lại không cần thoát game
		close.Activated:Connect(function()
			shutdown()
			-- tắt cả những mục không có công tắc để các vòng chạy ngầm nghỉ hẳn
			for k, v in pairs(Config or {}) do
				if v == true then Config[k] = false end
			end
		end)
		UIS.InputBegan:Connect(function(input, processed)
			if not processed and not Lib.Unloaded and input.KeyCode == Window.MinimizeKey then Lib.Toggle() end
		end)

		local dragInput, dragStart, origin
		header.InputBegan:Connect(function(i)
			if isPress(i) then dragInput, dragStart, origin = i, i.Position, window.Position end
		end)
		UIS.InputChanged:Connect(function(i)
			if dragInput and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = i.Position - dragStart
				tween(window, 0.1, { Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y) })
			end
		end)
		UIS.InputEnded:Connect(function(i) if isPress(i) then dragInput = nil end end)

		do
			-- thanh HUD: logo, tên, fps · ping (cố định, chạm để mở/đóng)
			local pill = make("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(290, 40), BackgroundColor3 = DARK,
				BackgroundTransparency = 0.2, BorderSizePixel = 0 }, gui)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
			-- viền trắng đen xoay, giống viền hub
			do
				local edge = make("UIStroke", { Color = WHITE, Thickness = 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
				local glow = make("UIGradient", { Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, rgb(255,255,255)), ColorSequenceKeypoint.new(0.5, rgb(0,0,0)),
					ColorSequenceKeypoint.new(1, rgb(255,255,255)) }) }, edge)
				game:GetService("TweenService"):Create(glow, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
					{ Rotation = 360 }):Play()
			end
			local icon = make("ImageLabel", { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(36, 36),
				BackgroundTransparency = 1, ZIndex = 2 }, pill)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, icon)
			-- logo vẽ dự phòng 72x72 đủ màu (khi executor không nạp được ảnh)
			local picture = make("Frame", { Position = icon.Position, Size = UDim2.fromOffset(72, 72),
				BackgroundColor3 = Color3.fromHex("0c0f16"), BorderSizePixel = 0 }, pill)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, picture)
			make("UIScale", { Scale = 36 / 72 }, picture)
			-- mỗi dải: cột, hàng, độ rộng, 16 màu
			for _, r in ipairs({
				{17,5,12,"20253021253021252f20252b20252d20252d21252c20242b1f242a1f232b1f222c1e222b1d212a1d212c1e222d161822"},
				{29,5,13,"1618220c0f160c0f160e11191c212e1c212c11141c0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{24,8,12,"0c0f160c0f160c0f160c0f161c2327181d220c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{24,9,12,"0c0f160c0f160c0f160c0f162b323922282f0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{36,9,12,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f161d2d3818242e0c0f160c0f160c0f160c0f160c0f16"},
				{48,9,12,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160e11181d232812161c0c0f160c0f160c0f160c0f160c0f160c0f16"},
				{36,10,12,"0c0f160f151c17232b1527300f161e0c0f160a162510395b6bbee84470881d2b360c0f160c0f160c0f160c0f160c0f16"},
				{10,11,13,"7b8390494c580c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{23,11,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16101b2316252e"},
				{36,11,13,"16252e151f270c0f160c0f160c0f161e6da663d9ed58a9bc2641570c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{49,11,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160f2427385e73"},
				{9,12,13,"0c0f1612161e191d260c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{22,12,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16141c2419252d192831121c24"},
				{36,12,13,"121c241418212e4153579dc04ad3fd67f6ff5db5db2c4a6511181f141d240c0f160c0f160c0f160c0f160c0f160c0f16"},
				{49,12,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f17141b2d0d10180c0f160c0f164a8c918de8ea5c83a2181a38"},
				{22,13,14,"0c0f160c0f160c0f160c0f160c0f1610141a242b31272b350d10170c0f1619252e1c2e3a1c313e0d1c34090f202f4f5e"},
				{36,13,14,"2f4f5e6fc0cc7bf0ff4cc6fb48a3f34687cd0c0f160c0f160c0f160c0f160c0f160c0f160c0f16101a230f171f0c0f16"},
				{50,13,14,"0c0f160c0f160c0f160c0f16171b2b3c3f713c30740d10172d2437cad5dfc9fbfd98efff47469f1709390c0f160c0f16"},
				{7,14,14,"0c0f160c0f1613161f191d270c0f1610131a20232d0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{21,14,15,"0c0f160c0f160c0f160c0f160c0f160c0f16161d25161d251419201c262e1c2c34182e3f091e461b39605ab2c066fbff"},
				{36,14,14,"66fbff41cdeb3e8ec05188c03578d00e243f1d3f792e5b901d313e0e121a0c0f160c0f160a16291c3c54182b3a0c0f16"},
				{50,14,15,"0c0f160c0f16213e486097bc5e74c01f1a4b27323da0aab2ecffff84b2d630329e1e08520c0f160c0f160c0f160c0f16"},
				{6,15,15,"0c0f160c0f160c0f161418211418210c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{21,15,15,"0c0f161418202c303923282e0a182718374c21404f192d381d2e3c172e48061f4b062b62569dba9efdff5ac9f12088c2"},
				{36,15,15,"2088c255a7bc63aeec3368b6162a421d2f4a285092266fcf329bf62c8ac6144672142d52254c662650671a2e42182a3c"},
				{51,15,15,"182a3c2d5d822448682d34389eacacc6ffff76c8d62d5062251669301e8018172e0c0f160c0f160c0f160c0f160c0f16"},
				{6,16,15,"0c0f160c0f160c0f161418201418200c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16131821131821"},
				{21,16,15,"1318210c0f160c0f1616324a56a4bf7ad6eb46829c1e4764135a851d8abe61c0e8caecfbc2ffff57b4cb3c98ba68e2ee"},
				{36,16,15,"68e2ee52a4e42654be1b3764255e8036b2f446b5de4c96a8368cbe68cff397ffff70f4ff3c9ebe1a31490c0f160c0f16"},
				{51,16,15,"0c0f16141a2c567f9aa2e6f88acce258b1cf3273982a2c884831a62e22550c0f160c0f160c0f160c0f160c0f160c0f16"},
				{17,17,12,"0c0f160c0f160d111919222c2333451a24320c0f160e131c1a33475098b7498dad2243590c0f160c0f160c0f16374f62"},
				{29,17,13,"374f628bb8ccceffffbcf8f862babe337a9e50d4e079ffff5aa2d81d32a6233d930e161e47cce82ce2ff0cadff0095ff"},
				{42,17,12,"0095ff12b1ff42e8fe7cf4fa76d2dc4ea6c21e7ab70152bc0c59c12261ba225092335d8d74b3d7a8f7fa6cafd53e90b5"},
				{54,17,13,"3e90b548bbc76dd3e6453d9531138b6a41d52c21540c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{17,18,12,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f1614202955a8c4306e94142e461f232b555963a3959fc0e2e4baffff"},
				{29,18,13,"baffff86f5fb4acfdf5d8ca664aee147f2fa78ffff5283c42a27a9302d9a28384b35588a21308b4582c26adbef75ffff"},
				{42,18,12,"75ffff5cfbff29f2ff20fdff43ffff69fdff7cecef70bec3426c811c33671a2c773653a3588aca346a965ac6dd88f7ff"},
				{54,18,13,"88f7ff84afde471c92370a669864f938285a1313200c0f160c0f160c0f160c0f160c0f160c0f160c0f16292d3423262e"},
				{16,19,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160e12212d59773a89b324486bd9dadbfbfbfbe6ffff7dffff3cc1d2"},
				{29,19,13,"3cc1d26098b2a4c6d57eebff40faffaffeff6789cc3228ac3119843b4e6e3487ae2362e41614670e035f10177c3c70c5"},
				{42,19,13,"3c70c58ad4ffc3ffff9fffff43ffff0aa7ff0d97ff32abff41a0eb2c66b41b3c803f98d889f4fbb5ffff7870d6450e94"},
				{55,19,13,"450e945e28a19061e96739930f111b0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,20,13,"0c0f16121a251c2a3d1921300c10170c0f160c0f1614212e225f862f8ac55a7799f9ffff50ffff0e98bf587ba2c5bece"},
				{29,20,13,"c5becedaffff82f9ff47e9ffeafeff899bec4128b83e1f92394b702d68894663ec232e8a1e326f284ba51b43b009229e"},
				{42,20,13,"09229e0013980d31af4271cd8bddfb96faff59d3ff2292fa0b5bee0e58eb2b9cfe85ffffb1ffff573cc75800ae7d38c6"},
				{55,20,13,"7d38c6a16fed9459c90e11191b23370e121c0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,21,13,"0c0f16171e332a38622530510d10180c0f160c0f16233e4e265d824385afb7f6fddefafb6b7f9fbfb5c3f3eceeeeffff"},
				{29,21,13,"eeffffc3ffffafffffeef2fc5f7fe43e18bc8346d36b54a3544ca45a41c13934886eaee024396f162968264f933c78c6"},
				{42,21,13,"3c78c6467fe63f5aec2d23e01601ad2723a04d61b96397d95b97ea4792f253d7fd9ee7ee3b18aa8b08cea949d4d48ee7"},
				{55,21,14,"d48ee7a376b22021390c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{3,22,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f16171a21171a210c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,22,13,"0c0f160c0f160c0f160c0f160c0f16101827428faa2c6e902039575b7e8e96f2f744b1cb6298b663e6ed67f1ff98f4ff"},
				{29,22,13,"98f4ffdaffffdbdff85f6bdd2304b0cc67f2945c9e4b357736318d4f70c17ad0fc6eb4ea252f6527499c2459b2215dac"},
				{42,22,13,"215dac2b67a4467eb36e90eb8c58fe691ed349069f37007a3a1d887267c5c39ef35201bab610f8af49d3df8bead88ff0"},
				{55,22,14,"d88ff06a4a891d203335355b2120380c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,23,14,"0c0f160c0f160c0f16111a211c323c1a2e37101f2a35a7d9061a396ce1eb35e0ff35697b46bacb35bef92ebcfb98e7ff"},
				{29,23,13,"98e7ffc3ccf1495ac91e0da0d282fbcd85e54532531f2b624456b5505fad262e450c0f160c0f160c0f16223e653d70c6"},
				{42,23,14,"3d70c6446fea2e3fb01c276b2f2b71511a954e0c933670db9ddefecc35fff637ffca50e5cf7af5f08dff75467b0c0f16"},
				{56,23,14,"0c0f16373257584e872525390c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,24,14,"0c0f160c0f160c0f1611171f1d2a341b2a34061b351f6198a8f2f742a5fe11447f46a8ca549ed03e8fc298d0e49eaeda"},
				{29,24,13,"9eaeda373b9a1d0d868844e0fbc0fe314082263294322f7a211d3c0c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{42,24,14,"0c0f16151b2c2d2c603e2b872c1f6e0e204b2e93c78cf7fd9619c4ab02e2b13fd0e2b4f2fbf2ff7566b22d2a8d54519c"},
				{56,24,14,"54519c59457f251a380c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,25,14,"0c0f160c0f160c0f1611151c282f37454b5507133d4dc0d6c7fdfe40b6ff64a1cf404b780f55907ac6de90a3c9352e7e"},
				{29,25,13,"352e7e150772592dafb57bf0443a6b242c9c2c2f731c1e350c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{42,25,14,"0c0f160c0f160c0f16181e312f3e793558a790effdba5de76a0396743ab6e275f4fdb8ff856eb02c24888686ca6e7096"},
				{56,25,14,"6e70960d092f1813280c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,26,14,"0c0f160c0f160c0f16131a211d2a320d1e2a20799ba1ffffcfffff5a8beb15154f024a7d39d0df5f96b62d2756101046"},
				{29,26,14,"1010462e267445368b37336f0d13542b21550c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,26,14,"0c0f160c0f16202f514a76be6d98cb8d7bbc3f077b9042f1e065ff9039b320152f03042c715aa762569622233d0c0f16"},
				{15,27,14,"0c0f160c0f1612192017212a0b1926205b769bfdffb6e1fb2010960e0e22347a9365e5ec5bb0d61e34860f2d861654af"},
				{29,27,14,"1654af1c64c42253941c204e272d842130470c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,27,14,"0c0f160c0f163e5e6b7ab9d63a3d753c0a838d3bec913fcb211a430e101a192e554848934a3b84211c3a1e1d371c1b33"},
				{15,28,14,"0c0f1611171f141b230c0f162e474c9df3ff89a7f11205700c0f1945948f99f0efebffffffffff5e8bd30758c51670e0"},
				{29,28,14,"1670e01665d5215bad395d841a2260325ac1182e3d0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,28,14,"0c0f161424305385928ab7d84317895e32a0261d3a0c0f1704132a181c3a0e111c0c0f160c0f160c0f160c0f160c0f16"},
				{15,29,14,"0c0f160c0f160c0f1634575c8ae3fa5e71c70d151e1947672040920d234524b9df34e7ff95f9ff8dcfe93172c01851b8"},
				{29,29,14,"1851b82750b41e52bb2775cf274d72060f56255bb92e61ac254a640f151e0c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,29,14,"0c0f163752636a8dc04646830c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{57,29,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f161d2027242b2d13181d0c0f160c0f160c0f16"},
				{14,30,14,"0c0f160c0f160c0f162e495772b7e04557930c0f160c1017142a411e3e811f29722e628a1c82d5076ad63e9be648a2e4"},
				{28,30,15,"48a2e41c68c51662c41076d839c2f53a878a0b1028122c64224ea83578dd3e88c6264a600e16200c0f160c0f160c0f16"},
				{43,30,14,"0c0f161b1e3022253c0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{14,31,14,"0c0f160c0f16202f383d60722640590c0f160d1118151e2a0c10171d3d722e6bdb335c97357ab31f6ed21f51d0354fbc"},
				{28,31,15,"354fbc285ea428a7cd39f4ff36ffff46fcff3898a83489a83cb2d72b67952a64b241b2f45ad4f0377ca00d203b0c0f16"},
				{14,32,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16286cce54a1f633527f2b5eb32943b32e2f95"},
				{28,32,15,"2e2f9526276d180f4b2a509836b2e729ecff22e9ff28a7d02aabd03cdfff58c0d85284ab539ed27aeaff8bf0ff5292ac"},
				{43,32,14,"5292ac182c3d0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{14,33,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160e131b3e7da8192b3711335166c6d891c0d3384375243c933c57c8"},
				{28,33,15,"3c57c8405acb2935861000421c105c3c62ab66d1f273ffff58ecfa20cdfa0accff3fdeff70cae76aa1c65ca7de65cdff"},
				{43,33,14,"65cdff74d2ff5c96c822384f13171f313e4c57758d0c0f160c0f160c0f160c0f1629244a17172a0c0f160c0f160c0f16"},
				{14,34,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c10181833461930430e141d60a4c9d7f1ff82827d2022221e3058"},
				{28,34,15,"1e3058416dc54678c82a4a911718730f01580e0a624460b69cd6fabaffff92ffff4cf7ff41f3ff9afbffcbf2f294b3c4"},
				{43,34,14,"94b3c45369ae3552d23b5df33447b4141e4d4f7bbab4fcfd8aa5c8181e280c0f160c0f160c0f160c0f160c0f160c0f16"},
				{14,35,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160d2b47123853a4c4cb82acdf2a458008123e"},
				{28,35,15,"08123e0912441a2651182f501a599d2267ca133292060c721220946082ddc6e2fff8ffffe0ffff94f6ff8ef6ffd8ffff"},
				{43,35,14,"d8fffff2fcfbc8d0d57271932d348d2d2ead20097e202c8782c6fbe1f9fffcffffcdd5d541464b2230471b26380c0f16"},
				{14,36,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16326182122d4512284b1f368e374dd53d56dc"},
				{28,36,15,"3d56dc203a910e205c19226a1f347b346cac5a9cec608cff4a64ea1e3ac60c34ce557af1c8d7fffeffffd3f8ff7abeff"},
				{43,36,14,"7abeff518cff6e9effa9caffacc2d428334a1f205b1400510100374155a9b7b3f3f3f1ff55575c1e2650747cb85d6182"},
				{14,37,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f161a1f3a3c3495"},
				{28,37,15,"3c3495604fea4e50d32536842a33832b3294253682485e9d6e66c7713ed0521cba1c079f020eaf2f3ed88f98f4dae7ff"},
				{43,37,14,"dae7ffcadeff7b8bf84c49f26654f57a71ca629ba282b8e640307411121f2c2d41cfcfd5dfeafa555c695b3486523078"},
				{28,38,15,"0c0f161c18324e36944d32931a15301c2244363e9c3b45c5394cb74e4fa67032a5841baf68109e2a0474060064120e77"},
				{43,38,14,"120e775450a4adacddcec4ffae83ff914aec533a9877c5f787c0ff7894db1e24369e9db2efeff66e71821216250c0f16"},
				{28,39,15,"0c0f160c0f160c0f161413201413200c0f160c0f1624264c5e58c18a88ff868efa6a54c87224a38c21b6701aa6440d78"},
				{43,39,14,"440d782c056c200070321c78726cb2b092ffd47df45f5c9885a4fb8c8bffb185ff4031639775c2a97fff48387b18132c"},
				{57,39,15,"18132c281a481c16320c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{28,40,15,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f162f324e8a82c2b496ff7a50da491e8f561882781ab6"},
				{43,40,14,"781ab6701aaf5b1a985c12a831007332096c6533a46117ac8c98c5a3a4f9d263ffb96fc6583b8b8544ce8052bd322e50"},
				{57,40,15,"322e501212221212220c0f160c0f161e202c1e202c0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{28,41,15,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f161c2037493a826234b0491c9a321074"},
				{43,41,14,"3210742e0e5a1e10343617578f23e36c09b2350071070253312e7ec5ccf29e25ffe548ff935f9e5a2da16a26d244227d"},
				{57,41,15,"44227d0c0f160c0f160c0f165f5d837a71aa26233e0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,42,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f1617232d1e2e3a"},
				{29,42,14,"1e2e3a151f280c0f160c0f161c2e3d5493c1648ac90c0f160c0f160c0f160c0f160c0f160c0f160c0f162a1a4743227a"},
				{43,42,14,"43227a401e8227125d1413434334905f23be420f7f381b7e2812a8a0a1eff1befed342ffd850fc60328f3e0e91580eac"},
				{57,42,14,"580eac34125f10262c5b7a86d6b9e75f2d840c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,43,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c1b260c1a24"},
				{29,43,14,"0c1a240c0f162d414b66abc16ddfff79c8e92c376f0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,43,14,"0c0f161812293d1a744c1ca83622727d49c04e10927a3bbb5e2cb64837d5e0def9fff3ffffa8ffc465d55823871b005a"},
				{57,43,14,"1b005a3a59849fded7dab2ea670a920c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,44,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160d1a28183648111d280c0f160c0f164a545c"},
				{29,44,14,"4a545c9dc6ca92e9ff3d99d61e438e4458c51118330c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,44,14,"0c0f160c0f1619132b30165c2f106e371d5f7e3ac98a45ce7c36bb4a21d19999f8ebd1ffde71ff7919a31f024a558297"},
				{57,44,14,"558297cff8ffeb9cfb900eb10c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{1,45,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f163b414815181f0c0f160c0f160c0f160c0f160c0f16"},
				{15,45,14,"0c0f160c0f160c0f160c0f1612202c214f691325330c0f160c0f16102b424088ad11326541527ba1b3c7dceff5c2fcff"},
				{29,45,14,"c2fcff75cce159a1bc668ea8372e81394ea10c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{43,45,14,"0c0f160c0f160c0f161f18413c25841b20346172cb4641ba3536b44130a77632d1670cc63400823a5f8cb0d1d7ffe9ff"},
				{57,45,14,"ffe9fff77bff9a0baa0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{2,46,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16161b221d222a0c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,46,14,"0c0f160c0f160c0f160c0f160e1822133244111e2c0c101710244164d1ec124272747a98e0dfe6d7ffff80c5dc4092b2"},
				{29,46,13,"4092b268b6c5b9dffc7a6ee7311680303870171d300c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{42,46,14,"0c0f160c0f160c0f1625284f544dbe371f8461b0c13683fd2950d92c49c5ae92e87e26c3351a7561a4b8b3d5f8c2b0ff"},
				{56,46,14,"c2b0ffd28fffb34ec22504450c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,47,14,"0c0f160c0f160c0f160c0f160c0f160c0f160d111915293b55a0c11d6793041b4ec3c7d3bae7f47aa0ba84c2cfb7fbfc"},
				{29,47,13,"b7fbfcaed4f25b6ac022026420103f26327a1f3260131d2f0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{42,47,14,"0c0f160c0f162930515552bd5133c06b97a86ae1fd1e50ee3357eeebd9fda552de473988787fc87053bb4211a49066d4"},
				{56,47,14,"9066d4bf96e45638820c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{15,48,14,"0c0f160c0f1614161e1b1c250c0f160c0f161018223569891e577a0e1620aad4d8a6feff64a1b7a4ced9deffffc9daf0"},
				{29,48,13,"c9daf07173bf1014913257b22c566d1b2b4f1c2c81315fcc4182da3666921a252f0c0f160c0f160c0f160c0f16303c4d"},
				{42,48,14,"303c4d6a77b96c5fe63a1a9e525b808eebff2986fe517ff9f9fbffc45af2490ea0792cd37f11bf5911978a29ccbe76ff"},
				{56,48,14,"be76ff6d74c30b12591907250c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,49,13,"0c0f160c0f160c0f160c0f160c0f160c0f1614263b0a1739182a4f5a8da39ce9ec5a80936be3f444fbff9affff76baf5"},
				{29,49,13,"76baf51588f20ca0ff0981ff2496ff60e1ff5ab7c43f6f8d31579e4176df6594f86274ce231d5121253a7aa2b692aeff"},
				{42,49,13,"92aeff6859de3e24841c272da5f7f741baff37bdffaae5fff1beffaf4ae94300b95900d19a0df77c3aafa03fd9ca3eff"},
				{55,49,14,"ca3eff8b3ed128368d24295f0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,50,13,"0c0f160c0f160c0f160c0f160c0f160c0f160d1e340f284f3786a25ee1eb4e9ec17bb6d471f7fbaaffff4f5e9e1a287f"},
				{29,50,13,"1a287f347dbe50d7ff4bf9ff1bc8ff049bff2ec9ff53e5ff6bd6e769a2af3f55731f1f652c0f89a1bce47c9fd2606cbc"},
				{42,50,13,"606cbc625eae5c5f9684afbc80fcfd37e4ffbff5ffe0acffbb3efcc313faff49fffa7bfdb077d4be7ce4ea6cf89f40ab"},
				{55,50,14,"9f40ab281251361e725f3e8a0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,51,13,"181b201b1e230c0f160c0f160c0f160c0f1612385755b1c262def83aa2d2578ea086ffffb5ffff6a3ccc37008e16004e"},
				{29,51,13,"16004e0b003623125b505a9e8ad7fb99f9ff7bffff67e4ff4fafff4286ff5c8af85b72d1261f783b41769aadcdb6c8ff"},
				{42,51,13,"b6c8ff6b7cbc2a517373deff6cfeffe7ffffbf85fc7f23eba71bedff62fff6b1f8c89ad27f55bfdfd5f0efa7f1794280"},
				{55,51,13,"7942803529556a4aa92b1d4c0d10180c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{16,52,13,"0c0f160c0f160c0f160c0f160c0f160c0f1652778482d7de5eb7c3378a9e78f6ff83c2fc4a14ca5c00bd3b0f7a23246a"},
				{29,52,13,"23246a2b308833268b1900610100552b21918789e2d4deffdaf7ffa0c8ff646aff6436fe5b15e79193f9c5e6ff73878a"},
				{42,52,13,"73878a314b6b6abcff69e0fff9feffa251ed5a0ed8aa1febee5ff2bb7fcf6942ad7200dcac00fbc541fa5229692a1c53"},
				{55,52,13,"2a1c534427893220660c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{17,53,12,"0c0f160c0f160c0f160c0f16271d247791948ad6e12085a664f1f578b0fb6a47d351049e43137f49369b2e317b16245c"},
				{29,53,13,"16245c1928633c489b6165cc7652d05f1cc54605b72800993219926b58b9a2a2eeae9eff8730ffa785ff525a78384a6e"},
				{42,53,12,"384a6e647ec98fbfffcdf8ff9156d96606cc6f09d29f23d38447af7435c69620e8c51effcc32f278268c2916350c0f16"},
				{54,53,13,"0c0f16382b53714da72b22560d10180c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{17,54,12,"0c0f160c0f160c0f160c0f16558ea848aee82aa1e24fb2d56f72e86620aa5f239e6754c68175ff926dff5346a8353789"},
				{29,54,13,"353789333a97303da3233da03055ae6264c88e50e39629e36d0ab83500822701713e067d822cdc410f6f252649626ea4"},
				{42,54,12,"626ea4b1bcffc7dcf87624bc5c04ae620aae7c26b9a052d0ea78fafa4fffc936da6f258d160b2a0d0f180c0f16121c3d"},
				{54,54,13,"121c3d45709d76bbd11119350c0f170c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{6,55,15,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f162738424aa2b645a6cd"},
				{21,55,15,"45a6cd4054943a1f6e46349c7c7af46e62c028244c0c0f160c0f16141b3a3150a65aa6f773cfff629fda5355a8742cb4"},
				{36,55,15,"742cb48719ca7e10c8440e6f0c0f1660668ac2c4ff9b70d2480c863c0877a33cc3fcb3ffffedffac7fce32195a0f0d24"},
				{51,55,15,"0f0d242a16504734825170b3346e990f293c0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{6,56,15,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f162e748a3292be1c2c60"},
				{21,56,15,"1c2c60271867403cb04846ae24224f132624364d5d2f364f0b182114344330677e42829e5680b86874e85c50dd442ca6"},
				{36,56,15,"442ca6401e8438115c1a0c2858628abdb4ff9c6ec43e14724c0c92be3be2ff82ffc37ef86944dd4a32a4362067221048"},
				{51,56,15,"2210483c246644347d1f22430c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{7,57,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16267199309eea26458f2c1c78"},
				{21,57,15,"2c1c783836a42222560c0f163a53708fade460698a0c0f16121a25192c3e1421300c0f160c0f160c0f1620183c472485"},
				{36,57,14,"4724855d28b7421f873039509aa5e0caaae43a0d5f2f0178af1afaf750ff9349b51f11710f00600f09310c0f160c0f16"},
				{50,57,15,"0c0f160c0f160c0f160c0f160c0f160c0f1620445e1f50700c1c280c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{8,58,14,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f161744575ac6db576ac640298e2018420c0f16"},
				{22,58,14,"0c0f16111427272b58373e751c1e420c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{36,58,14,"0c0f160c0f1622293a8088a1d1c6dd3c0a785704b5aa27fc7a319a1712230c0f160c0f160c0f160c0f160c0f160c0f16"},
				{9,59,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c161f2d546a72b2eb452a851c0a330f0d1b0c0f160c0f16"},
				{36,59,13,"0c0f160c0f1645474cf1e9f7752fb55407b26516ac3716560c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{10,60,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f1638496e445188201b3f0c0f160c0f160c0f160c0f160c0f160c0f16"},
				{36,60,13,"0c0f165c626bd2c8f68638ce340270250d3f130f200c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{36,61,12,"524e72997bd68c49d61a162b0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{48,61,13,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f16181e22252c2e21252a0c0f160c0f160c0f160c0f160c0f160c0f16"},
				{24,62,12,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f1624202f4a3466"},
				{36,62,12,"4a34664b336e0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f16"},
				{48,62,12,"0c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f160c0f1622282f1c21280c0f160c0f160c0f160c0f160c0f16"}
			}) do
				local strip = make("Frame", { Position = UDim2.fromOffset(r[1], r[2]), Size = UDim2.fromOffset(r[3], 1),
					BackgroundColor3 = WHITE, BorderSizePixel = 0 }, picture)
				local keys = {}
				for i = 0, 15 do
					keys[i + 1] = ColorSequenceKeypoint.new(i / 15, Color3.fromHex(string.sub(r[4], i * 6 + 1, i * 6 + 6)))
				end
				make("UIGradient", { Color = ColorSequence.new(keys) }, strip)
			end
			task.delay(3, function()
				if icon.Image ~= "" and icon.IsLoaded then picture:Destroy() end
			end)
			label(pill, "StarIce Hub", 13, UDim2.fromOffset(46, 0), UDim2.fromOffset(100, 40), true)
			local stat = label(pill, "-- fps · -- ms", 11, UDim2.new(1, -148, 0, 0), UDim2.fromOffset(118, 40))
			stat.TextXAlignment = Enum.TextXAlignment.Right
			Lib.Arrow = label(pill, "v", 12, UDim2.new(1, -22, 0, 0), UDim2.fromOffset(14, 40), true)
			Lib.Arrow.TextXAlignment, Lib.Arrow.Rotation = Enum.TextXAlignment.Center, 180
			pcall(function()
				local getAsset = getcustomasset or getsynasset
				if not (getAsset and writefile) then return end
				local data = table.concat({
					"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"
				})
				local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				local bytes, buffer, bits = {}, 0, 0
				for ch in string.gmatch(data, "[A-Za-z0-9+/]") do
					buffer = buffer * 64 + string.find(chars, ch, 1, true) - 1
					bits = bits + 6
					if bits >= 8 then
						bits = bits - 8
						table.insert(bytes, string.char(math.floor(buffer / 2 ^ bits)))
						buffer = buffer % 2 ^ bits
					end
				end
				if makefolder and isfolder and not isfolder("MoMoHub") then makefolder("MoMoHub") end
				writefile("MoMoHub/starice_logo.png", table.concat(bytes))
				icon.Image = getAsset("MoMoHub/starice_logo.png")
			end)
			local frames, last, conn = 0, os.clock(), nil
			conn = game:GetService("RunService").Heartbeat:Connect(function()
				if Lib.Unloaded then conn:Disconnect() return end
				frames += 1
				local dt = os.clock() - last
				if dt < 1 then return end
				local ping = 0
				pcall(function() ping = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
				stat.Text = string.format("%d fps · %d ms", math.floor(frames / dt + 0.5), math.floor(ping + 0.5))
				frames, last = 0, os.clock()
			end)
			pill.Activated:Connect(Lib.Toggle) -- khoá cố định, chỉ chạm để mở/đóng
		end

		local side = scroller(window, UDim2.fromOffset(0, 44), UDim2.new(0, 136, 1, -44))
		local tabs = {}
		local function show(t)
			for _, x in ipairs(tabs) do
				x.page.Visible = x == t
				x.mark.Visible = x == t
				x.btn.BackgroundColor3 = x == t and WHITE or DARK
				x.btn.TextColor3 = x == t and DARK or WHITE
				x.btn.BackgroundTransparency = x == t and 0 or 0.35
			end
		end
		function Window:SelectTab(i) show(tabs[i]) end

		function Window:AddTab(o)
			local Tab, order = {}, 0
			local btn = button(side, "  " .. o.Title, UDim2.new(), UDim2.new(1, 0, 0, 36), DARK)
			btn.TextXAlignment = Enum.TextXAlignment.Left
			Lib:Bind(function()
				local name = Lib:T(o.Title)
				btn.Text = "  " .. name
				btn.TextSize = (utf8.len(name) or #name) > 10 and 10 or 12 -- tên dài thu nhỏ cho vừa khung
			end)
			btn.LayoutOrder = #tabs + 1
			local page = scroller(window, UDim2.fromOffset(136, 44), UDim2.new(1, -136, 1, -44))
			page.Visible = false
			btn.BackgroundTransparency = 0.35
			local heading = label(page, o.Title, 18, UDim2.new(), UDim2.new(1, 0, 0, 26), true)
			heading.LayoutOrder = 0
			tr(heading, o.Title)
			local mark = make("Frame", { Position = UDim2.fromOffset(3, 10), Size = UDim2.fromOffset(3, 16),
				BackgroundColor3 = DARK, BorderSizePixel = 0, Visible = false }, btn)
			local t = { btn = btn, page = page, mark = mark }
			table.insert(tabs, t)
			btn.Activated:Connect(function() show(t) end)

			local function row(title, desc)
				order = order + 1
				local h = desc and 56 or 40
				local f = round(make("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = DARK, BackgroundTransparency = 0.35, LayoutOrder = order }, page))
				make("UIStroke", { Color = LINE, Thickness = 1, Transparency = 0.45 }, f) -- viền từng dòng
				tr(label(f, "", 12, UDim2.fromOffset(10, 0), UDim2.new(1, -160, 0, desc and 26 or 40)), title or "")
				if desc then tr(label(f, "", 10, UDim2.fromOffset(10, 25), UDim2.new(1, -160, 0, 28)), desc) end
				return f
			end
			-- đối tượng điều khiển chung: SetValue / OnChanged giống Fluent
			local function control(o2, value)
				local c = { Value = value }
				function c:Fire()
					call(o2.Callback, self.Value)
					call(self.Changed, self.Value)
				end
				function c:OnChanged(fn) self.Changed = fn call(fn, self.Value) end
				return c
			end

			-- lưới 3 cột; trả về danh sách nhãn giá trị theo thứ tự
			function Tab:AddGrid(items, footer)
				order = order + 1
				local rows = math.ceil(#items / 3)
				local grid = make("Frame", { Size = UDim2.new(1, 0, 0, rows * 59 - 5), BackgroundTransparency = 1,
					LayoutOrder = order }, page)
				make("UIGridLayout", { CellSize = UDim2.new(1 / 3, -4, 0, 54), CellPadding = UDim2.fromOffset(5, 5),
					SortOrder = Enum.SortOrder.LayoutOrder }, grid)
				local values = {}
				for i, item in ipairs(items) do
					local f = round(make("Frame", { BackgroundColor3 = DARK, BackgroundTransparency = 0.35, LayoutOrder = i }, grid))
					tr(label(f, "", 10, UDim2.fromOffset(8, 7), UDim2.new(1, -12, 0, 14)), item[1])
					local v = label(f, "--", 15, UDim2.fromOffset(8, 23), UDim2.new(1, -12, 0, 20), true)
					v.TextColor3, v.TextScaled = item[2], true
					make("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 8 }, v)
					values[i] = v
				end
				if footer then
					order = order + 1
					local note = label(page, "", 10, UDim2.new(), UDim2.new(1, 0, 0, 16))
					note.LayoutOrder = order
					tr(note, footer)
				end
				return values
			end
			function Tab:AddSection(name)
				order = order + 1
				local section = label(page, "", 11, UDim2.new(), UDim2.new(1, 0, 0, 20), true)
				section.LayoutOrder = order
				tr(section, name, "• ")
			end
			-- danh sách dòng bấm được: chạm vào dòng nào thì gọi onPick của dòng đó
			function Tab:AddList()
				order = order + 1
				local holder = make("Frame", { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
					LayoutOrder = order, Visible = false }, page)
				make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
				return function(items, onPick)
					for _, x in ipairs(holder:GetChildren()) do
						if x:IsA("TextButton") then x:Destroy() end
					end
					for i, item in ipairs(items) do
						local b = button(holder, "", UDim2.new(), UDim2.new(1, 0, 0, 38), DARK)
						b.BackgroundTransparency = 0.35
						b.LayoutOrder = i
						item.label = label(b, item.text, 12, UDim2.fromOffset(10, 0), UDim2.new(1, -34, 1, 0), true)
						label(b, "›", 18, UDim2.new(1, -22, 0, 0), UDim2.fromOffset(14, 38), true)
						b.Activated:Connect(function() call(onPick, item) end)
					end
					holder.Size = UDim2.new(1, 0, 0, math.max(#items * 43 - 5, 0))
					holder.Visible = #items > 0
				end
			end
			function Tab:AddStatus(text)
				order = order + 1
				local f = round(make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = DARK, BackgroundTransparency = 0.35, LayoutOrder = order }, page))
				local l = label(f, text, 11, UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0))
				return l
			end
			function Tab:AddButton(o2)
				local b = button(row(o2.Title, o2.Description), "Run", UDim2.new(1, -66, 0, 7), UDim2.fromOffset(56, 26), WHITE)
				b.Text, b.BackgroundTransparency = "", 0
				make("UIGradient", { Color = ColorSequence.new(rgb(116,181,255), rgb(180,162,255)), Rotation = 15 }, b)
				-- chữ để riêng một nhãn để không bị dải màu đè lên
				local caption = label(b, "", 12, UDim2.new(), UDim2.fromScale(1, 1), true)
				caption.TextXAlignment = Enum.TextXAlignment.Center
				tr(caption, "Run")
				b.Activated:Connect(function() call(o2.Callback) end)
			end
			function Tab:AddToggle(_, o2)
				local c = control(o2, o2.Default and true or false)
				local f = row(o2.Title, o2.Description)
				-- vùng chạm lớn hơn công tắc cho dễ bấm
				local hit = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
					Position = UDim2.new(1, -68, 0, 3), Size = UDim2.fromOffset(62, 34) }, f)
				local track = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(58, 24), BorderSizePixel = 0 }, hit)
				make("UIStroke", { Color = rgb(150,150,160), Thickness = 1 }, track)
				local state = label(track, "", 10, UDim2.new(), UDim2.new(), true)
				state.Size, state.TextXAlignment = UDim2.new(1, -24, 1, 0), Enum.TextXAlignment.Center
				local function drawState()
					local vi = Lib.Lang == "vi"
					state.Text = c.Value and (vi and "BẬT" or "ON") or (vi and "TẮT" or "OFF")
					state.Position = UDim2.fromOffset(c.Value and 2 or 22, 0) -- chữ nằm phía đối diện nút tròn
				end
				Lib:Bind(drawState)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
				local knob = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(18, 18),
					BackgroundColor3 = WHITE, BorderSizePixel = 0 }, track)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
				local TweenService = game:GetService("TweenService")
				local drawn = false
				function c:SetValue(v)
					self.Value = v and true or false
					drawState()
					local pos = self.Value and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
					local color = self.Value and WHITE or rgb(0,0,0)
					knob.BackgroundColor3 = self.Value and rgb(0,119,230) or WHITE
					state.TextColor3 = self.Value and rgb(0,0,0) or WHITE
					if drawn then
						local info = TweenInfo.new(0.15)
						TweenService:Create(knob, info, { Position = pos }):Play()
						TweenService:Create(track, info, { BackgroundColor3 = color }):Play()
					else
						knob.Position, track.BackgroundColor3 = pos, color
						drawn = true
					end
					self:Fire()
				end
				hit.Activated:Connect(function() c:SetValue(not c.Value) end)
				table.insert(Lib.Toggles, c)
				c:SetValue(c.Value)
				return c
			end
			function Tab:AddSlider(_, o2)
				local c = control(o2, o2.Default)
				local f = row(o2.Title, o2.Description)
				-- vùng chạm cao hơn thanh để dễ kéo trên điện thoại
				local hit = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
					Position = UDim2.new(1, -150, 0, 3), Size = UDim2.fromOffset(96, 34) }, f)
				local track = round(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = OFF, BorderSizePixel = 0 }, hit))
				local fill = round(make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, track))
				local knob = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromOffset(16, 16), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, track)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
				-- ô số: bấm vào để tự gõ
				local num = round(make("TextBox", { Text = "", ClearTextOnFocus = true, TextSize = 12, TextColor3 = WHITE,
					Font = Enum.Font.GothamBold, BackgroundColor3 = OFF, BorderSizePixel = 0,
					Position = UDim2.new(1, -44, 0, 7), Size = UDim2.fromOffset(38, 26) }, f))

				local mult = 10 ^ (o2.Rounding or 0)
				local function fix(v)
					v = math.clamp(tonumber(v) or c.Value, o2.Min, o2.Max)
					return math.floor(v * mult + 0.5) / mult
				end
				local function draw()
					local p = math.clamp((c.Value - o2.Min) / (o2.Max - o2.Min), 0, 1)
					fill.Size = UDim2.fromScale(p, 1)
					knob.Position = UDim2.fromScale(p, 0.5)
					num.Text = tostring(c.Value)
				end
				function c:SetValue(v)
					self.Value = fix(v)
					draw()
					self:Fire()
				end

				-- gõ xong: giới hạn trong khoảng cho phép; để trống hoặc gõ chữ thì giữ số cũ
				num.FocusLost:Connect(function()
					local old = c.Value
					c.Value = fix((string.gsub(num.Text, ",", ".")))
					draw()
					if c.Value ~= old then c:Fire() end
				end)

				local drag, before
				local function move(i)
					local p = math.clamp((i.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					c.Value = fix(o2.Min + (o2.Max - o2.Min) * p)
					draw()
				end
				hit.InputBegan:Connect(function(i)
					if isPress(i) then
						drag, before = i, c.Value
						page.ScrollingEnabled = false -- không cho trang cuộn khi đang kéo
						move(i)
					end
				end)
				UIS.InputChanged:Connect(function(i)
					if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then move(i) end
				end)
				UIS.InputEnded:Connect(function(i)
					if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseButton1) then
						drag = nil
						page.ScrollingEnabled = true
						-- chỉ lưu cấu hình khi thả tay
						if c.Value ~= before then c:Fire() end
					end
				end)

				c:SetValue(c.Value)
				return c
			end
			local function textbox(f, value, hint)
				return round(make("TextBox", { Position = UDim2.new(1, -140, 0, 7), Size = UDim2.fromOffset(130, 26),
					BackgroundColor3 = OFF, TextColor3 = WHITE, Text = value, PlaceholderText = hint or "",
					Font = Enum.Font.Gotham, TextSize = 11, ClearTextOnFocus = false, ClipsDescendants = true }, f))
			end
			function Tab:AddInput(_, o2)
				local c = control(o2, tostring(o2.Default or ""))
				local box = textbox(row(o2.Title, o2.Description), c.Value, o2.Placeholder)
				local function apply(v)
					if c.Value == v then return end
					c.Value = v
					c:Fire()
				end
				function c:SetValue(v) box.Text = tostring(v) apply(box.Text) end
				if o2.Finished then
					box.FocusLost:Connect(function() apply(box.Text) end)
				else
					box:GetPropertyChangedSignal("Text"):Connect(function() apply(box.Text) end)
				end
				return c
			end
			function Tab:AddKeybind(_, o2)
				local c = control(o2, tostring(o2.Default or ""))
				local b = button(row(o2.Title, o2.Description), c.Value, UDim2.new(1, -140, 0, 7), UDim2.fromOffset(130, 26), OFF)
				local waiting = false
				function c:SetValue(key)
					self.Value = typeof(key) == "EnumItem" and key.Name or tostring(key)
					b.Text = self.Value
					call(o2.ChangedCallback, Enum.KeyCode[self.Value])
				end
				b.Activated:Connect(function() waiting = true b.Text = Lib:T("Nhấn phím...") end)
				UIS.InputBegan:Connect(function(i)
					if waiting and i.UserInputType == Enum.UserInputType.Keyboard then
						waiting = false
						-- đợi một nhịp để phím vừa gán không kích hoạt ngay
						task.defer(function() c:SetValue(i.KeyCode) end)
					end
				end)
				return c
			end
			function Tab:AddDropdown(_, o2)
				local c = control(o2, nil)
				c.Values = o2.Values or {}
				local function toSet(v)
					local s = {}
					if type(v) == "table" then
						for k, x in pairs(v) do
							if type(k) == "number" then s[x] = true elseif x then s[k] = true end
						end
					elseif v then
						s[v] = true
					end
					return s
				end
				if o2.Multi then
					c.Value = toSet(o2.Default)
				elseif type(o2.Default) == "number" then
					c.Value = c.Values[o2.Default]
				else
					c.Value = o2.Default
				end
				local holder = row(o2.Title, o2.Description)
				local b = button(holder, "", UDim2.new(1, -140, 0, 7), UDim2.fromOffset(130, 26), OFF)
				b.TextXAlignment = Enum.TextXAlignment.Left
				make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 18) }, b)
				local arrow = label(holder, "›", 18, UDim2.new(1, -28, 0, 5), UDim2.fromOffset(14, 26), true)
				arrow.ZIndex = 2

				-- khung nổi bên phải (kiểu UZEX); chạm ra ngoài để đóng
				local shade = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1), ZIndex = 50, Visible = false }, window)
				local panel = round(make("Frame", { BackgroundColor3 = SIDE, BackgroundTransparency = 0.2,
					Size = UDim2.fromOffset(190, 100), ZIndex = 51, Visible = false, Active = true }, window))
				make("UIStroke", { Color = LINE }, panel)
				local search = textbox(panel, "", "Tìm...")
				tr(search, "Tìm...", nil, "PlaceholderText")
				search.Position, search.Size = UDim2.fromOffset(8, 7), UDim2.new(1, -16, 0, 26)
				local items = scroller(panel, UDim2.new(), UDim2.fromScale(1, 1))
				function c:Display()
					local picked = {}
					if o2.Multi then
						for _, v in ipairs(self.Values) do
							if self.Value[v] then table.insert(picked, Lib:T(tostring(v))) end
						end
					elseif self.Value then
						picked[1] = Lib:T(tostring(self.Value))
					end
					b.Text = #picked > 0 and table.concat(picked, ", ") or Lib:T("Chọn...")
				end
				local function close()
					panel.Visible, shade.Visible = false, false
					arrow.Text = "›"
				end
				-- cao vừa đủ số mục, canh ngang với nút vừa bấm và không tràn khỏi cửa sổ
				local function place(count)
					local top = #c.Values > 8 and 33 or 0
					local height = math.clamp(count * 33 + 9, 42, 300 - top) + top
					local y = (b.AbsolutePosition.Y - window.AbsolutePosition.Y) / scale.Scale
					panel.Size = UDim2.fromOffset(190, height)
					panel.Position = UDim2.fromOffset(362, math.clamp(y + 13 - height / 2, 48, 354 - height))
					search.Visible = top > 0
					items.Position, items.Size = UDim2.fromOffset(0, top), UDim2.new(1, 0, 1, -top)
				end
				local function build()
					for _, x in ipairs(items:GetChildren()) do
						if x:IsA("TextButton") then x:Destroy() end
					end
					local q = string.lower(search.Text)
					for i, v in ipairs(c.Values) do
						if q == "" or string.find(string.lower(tostring(v)), q, 1, true)
							or string.find(string.lower(Lib:T(tostring(v))), q, 1, true) then
							local on = c.Value == v
							if o2.Multi then on = c.Value[v] end
							local it = button(items, "", UDim2.new(), UDim2.new(1, 0, 0, 28), on and PINK or OFF)
							it.BackgroundTransparency = on and 0 or 0.45
							it.LayoutOrder = i
							label(it, Lib:T(tostring(v)), 11, UDim2.fromOffset(12, 0), UDim2.new(1, -16, 1, 0), true)
							if on then
								round(make("Frame", { Position = UDim2.fromOffset(3, 7), Size = UDim2.fromOffset(3, 14),
									BackgroundColor3 = WHITE, BorderSizePixel = 0 }, it))
							end
							it.Activated:Connect(function()
								if o2.Multi then
									c.Value[v] = not c.Value[v] or nil
								else
									c.Value = v
									close()
								end
								c:Display()
								if o2.Multi then build() end
								c:Fire()
							end)
						end
					end
				end
				shade.Activated:Connect(close)
				page:GetPropertyChangedSignal("Visible"):Connect(close)
				function c:SetValue(v)
					if o2.Multi then self.Value = toSet(v) else self.Value = v end
					self:Display()
					if panel.Visible then build() end
					self:Fire()
				end
				function c:SetValues(v)
					self.Values = v or {}
					self:Display()
					if panel.Visible then build() end
				end
				b.Activated:Connect(function()
					search.Text = ""
					place(#c.Values)
					build()
					items.CanvasPosition = Vector2.new()
					panel.Visible, shade.Visible = true, true
					arrow.Text = "‹"
				end)
				search:GetPropertyChangedSignal("Text"):Connect(build)
				Lib:Bind(function() c:Display() end)
				return c
			end
			return Tab
		end
		return Window
	end
	Fluent = Lib
end

-- ===== LOGIC =====
pcall(function()
	if Fluent and Fluent.GUI then
		Fluent.GUI.DisplayOrder = 5000
	end
end)

Players = game:GetService("Players")
UserInputService = game:GetService("UserInputService")
TweenService = game:GetService("TweenService")
RunService = game:GetService("RunService")
ReplicatedStorage = game:GetService("ReplicatedStorage")
HttpService = game:GetService("HttpService")
TeleportService = game:GetService("TeleportService")
Lighting = game:GetService("Lighting")
VirtualInputManager = game:GetService("VirtualInputManager")
VirtualUser = game:GetService("VirtualUser")

LocalPlayer = Players.LocalPlayer
Events = ReplicatedStorage:WaitForChild("Events")
Info = ReplicatedStorage:WaitForChild("Info")
DataFolder = ReplicatedStorage:WaitForChild("Data")
PlayerData = DataFolder:WaitForChild(LocalPlayer.UserId)

ToggleHotbar = Events:WaitForChild("ToggleHotbar")
FishingEvent = Events:WaitForChild("Fishing")
UpdateFishProgression = Events:WaitForChild("UpdateFishProgression")
UseSkill = Events:WaitForChild("UseSkill")
SellFish = Events:WaitForChild("SellFish")
CraftBaitEvent = Events:WaitForChild("CraftBait")
CraftRodEvent = Events:WaitForChild("CraftRod")
RedeemCodeEvent = Events:WaitForChild("RedeemCode")
EquipBaitEvent = Events:WaitForChild("EquipBait", 9e9)
MoveItemsEvent = Events:WaitForChild("MoveItems", 9e9)
UpgradeCharacterEvent = Events:WaitForChild("UpgradeCharacter", 9e9)

Config = {
	TigerRunSeconds = 80,
	AutoCast = false,
	AutoCastMethod = "Instant",
	CastDelay = 1,
	AutoMiniGame = false,
	AutoLockBar = false,
	BossMode = "Normal",
	AutoBoss = false,
	AutoSecretBoss = false,
	AutoWhiteTigerTrial = false,
	AutoVajra = false,
	AutoCheckSacredBeast = false,
	AutoCheckSacredBeastDelay = 1,
	AutoSkill = false,
	SkillOrder = { "Z", "X", "C", "V" },
	AutoSell = false,
	AutoSellMethod = "Delay",
	SellDelay = 1,
	AutoSellFull = false,
	SellInventoryX2 = false,
	AutoSellX2 = false,
	SelectedBuyBait = "",
	BuyBaitAmount = 1,
	BuyBaitDelay = 1,
	AutoBuyBait = false,
	SelectedBait = "",
	BaitAmount = 1,
	AutoCraftBait = false,
	SelectedRod = "",
	AutoCraftRod = false,
	SelectedIsland = "",
	SelectedNPC = "",
	SelectedPlayer = "",
	ESPEnabled = false,
	DisableVFX = true,
	VFXDefaultApplied = false,
	ESPSkills = false,
	WalkOnWater = false,
	InstantInteract = false,
	HideNameAndID = true,
	HideNameDefaultV2 = true,
	AntiAFK = true,
	FullBright = false,
	NoFog = false,
	LoopSpeedEnabled = false,
	WalkSpeed = 30,
	NoclipEnabled = false,
	InfJumpEnabled = false,
	FlyEnabled = false,
	FlySpeed = 2,
	FlyKeybind = "F",
	FlyKeybindEnabled = true,
	NoclipKeybind = "J",
	NoclipKeybindEnabled = true,
	DisableAllKeybinds = false,
	SavedPos = false,
	AutoTPPos = false,
	AutoFarmIsland = false,
	SelectedFarmIsland = "Beginning Isle",
	AutoFarmMaterialBait = false,
	SelectedMaterialBait = "Rainbow Bait",
	MaterialBaitTarget = 10, -- số mồi muốn farm: 10 đến 200
	MaterialBaitMade = 0,
	MaterialLockFish = "", -- cá thời tiết đang câu dở, giữ qua lúc hop
	SelectedBuyRod = "",
	SelectedSecretRod = "",
	UltraFPSBoost = false,
	FakeStats = false,
	BlackScreen = false,
	HideGameUI = false,
	AutoTicketQuest = false,
	TicketQuestMode = "Hard",
	AutoZengTianguoQuest = false,
	AutoFilterZengQuest = false,
	AutoClaimDailyQuest = false,
	AutoEquipBestBait = false,
	AutoEquipBait = false,
	SelectedEquipBait = "",
	AutoGiveFish = false,
	AutoGiveEventFish = false,
	AutoGiveEventFishTarget = {},
	RerollKeep = { "White Tiger" },
	RerollSkill = "",
	AutoFavoriteBoss = false,
	AutoFavoriteBossTarget = {},
	FilterFishEnabled = false,
	FilterFishTarget = {},
	BossHitDelay = 15,
	AutoExe = true,
	AutoRejoin = true,
	AutoDefaultsApplied = false,
	HideNameIdOn = false,
	Language = "en",
	MinimizeKey = "LeftControl",
	AutoUpgradeCharacter = false,
	SelectedUpgradeOptions = { "Cash", "Level" },
	ESPMaoshan = false,
	ESPTaoist = false,
	HopEvent = "Taoist",
	HopWeather = "Windy",
	HopAuto = false,
	HopApi = "http://78.154.103.26:15445",
	HopApiKey = "",
	ESPGodSpirit = false,
	ESPSecretRod = false,
}

SAVE_FOLDER = "StarCrowHub"
SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing.json"

function SaveConfig()
	if Fluent and Fluent.Closing then return end
	pcall(function()
		if not isfolder(SAVE_FOLDER) then
			makefolder(SAVE_FOLDER)
		end
		writefile(SAVE_FILE, HttpService:JSONEncode(Config))
	end)
end

function LoadConfig()
	pcall(function()
		if isfile(SAVE_FILE) then
			local decoded = HttpService:JSONDecode(readfile(SAVE_FILE))
			for k, v in pairs(decoded) do
				if Config[k] ~= nil then
					Config[k] = v
				end
			end
		end
	end)
end

LoadConfig()

-- file cài đặt cũ có thể đang lưu 0 hoặc số ngoài khoảng 10-200
Config.MaterialBaitTarget = math.clamp(math.floor(tonumber(Config.MaterialBaitTarget) or 10), 10, 200)

-- file cài đặt cũ đang lưu "tắt": bật lại một lần, sau đó tôn trọng lựa chọn của người dùng
if not Config.VFXDefaultApplied then
	Config.DisableVFX, Config.VFXDefaultApplied = true, true
	SaveConfig()
end

if not Config.AutoDefaultsApplied then
	Config.AutoExe, Config.AutoRejoin, Config.AutoDefaultsApplied = true, true, true
	SaveConfig()
end

-- các mục đã bỏ khỏi menu: luôn tắt, kể cả khi file cài đặt cũ đang bật
for _, key in ipairs({ "AutoZengTianguoQuest", "AutoFilterZengQuest", "AutoCraftRod", "InstantInteract",
	"HideNameAndID", "FakeStats", "HideGameUI", "UltraFPSBoost", "BlackScreen",
	"ESPMaoshan", "ESPTaoist", "ESPGodSpirit", "ESPSecretRod", "DisableAllKeybinds",
	"AutoFarmIsland" }) do
	Config[key] = false
end
if type(Config.SkillOrder) ~= "table" then
	Config.SkillOrder = { "Z", "X", "C", "V" }
else
	local validKeys = { Z = true, X = true, C = true, V = true }
	local filtered = {}
	for _, k in ipairs(Config.SkillOrder) do
		if validKeys[k] and not table.find(filtered, k) then
			table.insert(filtered, k)
		end
	end
	Config.SkillOrder = filtered
end
if not table.find({ "Delay", "Sell Full", "Sell Full X2" }, Config.AutoSellMethod) then
	Config.AutoSellMethod = "Delay"
end
-- mỗi lần bật script đều về 80s, bỏ qua số đã lưu
Config.TigerRunSeconds = 80

if type(Config.FilterFishTarget) == "string" then
	if Config.FilterFishTarget ~= "" then
		Config.FilterFishTarget = { Config.FilterFishTarget }
	else
		Config.FilterFishTarget = {}
	end
elseif type(Config.FilterFishTarget) ~= "table" then
	Config.FilterFishTarget = {}
end
if type(Config.AutoFavoriteBossTarget) ~= "table" then
	Config.AutoFavoriteBossTarget = {}
end
if type(Config.AutoGiveEventFishTarget) == "string" then
	if Config.AutoGiveEventFishTarget ~= "" then
		Config.AutoGiveEventFishTarget = { Config.AutoGiveEventFishTarget }
	else
		Config.AutoGiveEventFishTarget = {}
	end
elseif type(Config.AutoGiveEventFishTarget) ~= "table" then
	Config.AutoGiveEventFishTarget = {}
end
do
	local validUpgradeOpts = { Cash = true, Level = true, Crystal = true, Ticket = true }
	local filtered = {}
	if type(Config.SelectedUpgradeOptions) == "table" then
		for _, k in ipairs(Config.SelectedUpgradeOptions) do
			if validUpgradeOpts[k] and not table.find(filtered, k) then
				table.insert(filtered, k)
				if #filtered == 2 then
					break
				end
			end
		end
	end
	if #filtered == 0 then
		filtered = { "Cash", "Level" }
	end
	Config.SelectedUpgradeOptions = filtered
end
Config.AutoCheckSacredBeastDelay = math.clamp(math.floor(tonumber(Config.AutoCheckSacredBeastDelay) or 1), 1, 5)
-- Auto Sell được nhớ theo cài đặt đã lưu
Config.AutoSellFull = false
Config.AutoSellX2 = false
-- đã bỏ chức năng này: luôn tắt kể cả khi cài đặt cũ đang bật
Config.AutoCheckSacredBeast = false

function GetSavedCFrame()
	if type(Config.SavedPos) == "table" and #Config.SavedPos >= 3 then
		local ok, cf = pcall(CFrame.new, unpack(Config.SavedPos))
		if ok and cf then
			return cf
		end
	end
	return nil
end

IslandFarmPositions = {
	["Beginning Isle"] = CFrame.new(-311.57, 8.08, 60.39, -0.11, 0.00, 0.99, 0.00, 1.00, 0.00, -0.99, 0.00, -0.11),
	["Bamboo Isle"] = CFrame.new(-1404.80, 8.08, -94.20, -1.00, -0.00, 0.07, -0.00, 1.00, 0.00, -0.07, -0.00, -1.00),
	["Fallout Isle"] = CFrame.new(76.47, 9.28, 1265.92, -1.00, 0.00, 0.01, 0.00, 1.00, -0.00, -0.01, -0.00, -1.00),
	["Sovereign Isle"] = CFrame.new(-1254.18, 9.28, 1301.79, -1.00, 0.00, -0.07, 0.00, 1.00, -0.00, 0.07, -0.00, -1.00),
	["Perch Isle"] = CFrame.new(-38.55, 9.28, -1343.82, 0.99, -0.00, -0.12, 0.00, 1.00, 0.00, 0.12, -0.00, 0.99),
	["Frost Isle"] = CFrame.new(-1348.71, 9.28, -1446.51, -1.00, -0.00, -0.03, -0.00, 1.00, 0.00, 0.03, 0.00, -1.00),
	["Coconut Isle"] = CFrame.new(1431.00, 9.28, -1430.22, -0.17, 0.00, 0.98, -0.00, 1.00, -0.00, -0.98, -0.00, -0.17),
	["Amber Isle"] = CFrame.new(1122.07, 9.28, 1414.54, 0.03, -0.00, 1.00, -0.00, 1.00, 0.00, -1.00, -0.00, 0.03),
	["Battlefield Isle"] = CFrame.new(1706.70, 6.56, 68.73, 0.86, -0.00, -0.52, 0.00, 1.00, -0.00, 0.52, 0.00, 0.86),
	["Mistpeak Isle"] = CFrame.new(2549.02, 9.28, -80.77, -0.03, 0.00, 1.00, 0.00, 1.00, -0.00, -1.00, 0.00, -0.03),
	["World Angler Isle"] = CFrame.new(
		-2345.67,
		9.28,
		-203.65,
		-0.09,
		-0.00,
		-1.00,
		0.00,
		1.00,
		-0.00,
		1.00,
		-0.00,
		-0.09
	),
	["Weather Isle"] = CFrame.new(-2886.12, 6.76, 1199.79, -0.04, -0.00, -1.00, -0.00, 1.00, -0.00, 1.00, 0.00, -0.04),
	["Mystic Reef Isle"] = CFrame.new(
		-2561.58,
		9.28,
		-1288.64,
		-0.07,
		-0.00,
		-1.00,
		0.00,
		1.00,
		-0.00,
		1.00,
		-0.00,
		-0.07
	),
}

function GetIslandFarmCFrame(islandKey)
	local key = islandKey or Config.SelectedFarmIsland or ""
	if IslandFarmPositions[key] then
		return IslandFarmPositions[key]
	end
	local cleanKey = tostring(key):gsub("%s*|%s*%d+", ""):gsub("^%s+", ""):gsub("%s+$", "")
	if IslandFarmPositions[cleanKey] then
		return IslandFarmPositions[cleanKey]
	end
	local lowerClean = string.lower(cleanKey)
	for name, cf in pairs(IslandFarmPositions) do
		local lName = string.lower(name)
		if
			lowerClean == lName
			or string.find(lowerClean, lName, 1, true)
			or string.find(lName, lowerClean, 1, true)
		then
			return cf
		end
	end
	return nil
end

IsCheckingSacredBeast = false
IsGivingEventFish = false
HasPendingEventFish = nil

function GetNearestIslandName(pos)
	if not pos then
		return "Unknown"
	end
	local bestName = "Unknown"
	local bestDist = math.huge
	for name, cf in pairs(IslandFarmPositions) do
		local d = (cf.Position - pos).Magnitude
		if d < bestDist then
			bestDist = d
			bestName = name
		end
	end
	return bestName
end

function GetChuPrompt()
	local npcFolder = workspace:FindFirstChild("NPC")
	local funcFolder = npcFolder and npcFolder:FindFirstChild("Function")
	local chu = funcFolder and funcFolder:FindFirstChild("Chu Tianjiao")
	if chu then
		local p = chu:FindFirstChildWhichIsA("ProximityPrompt", true)
		if p then
			return p
		end
	end
	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			local pName = string.lower(tostring(desc.ObjectText or (desc.Parent and desc.Parent.Name) or ""))
			local aName = string.lower(tostring(desc.ActionText or ""))
			if string.find(pName, "chu", 1, true) or string.find(aName, "talk", 1, true) then
				return desc
			end
		end
	end
	local direct = workspace:FindFirstChild("Chu Tianjiao", true)
	if direct then
		local p = direct:FindFirstChildWhichIsA("ProximityPrompt", true)
		if p then
			return p
		end
	end
	return nil
end

function TriggerChuPrompt(prompt)
	if not prompt then
		return false
	end
	local ok = false
	pcall(function()
		prompt.HoldDuration = 0
		if fireproximityprompt then
			fireproximityprompt(prompt)
			ok = true
		end
	end)
	return ok
end

function ReadChuDialogueFromGui()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local mg = pg and pg:FindFirstChild("MainGui")
	local menu = mg and mg:FindFirstChild("Menu")
	local dialogue = menu and menu:FindFirstChild("Dialogue")
	if dialogue and dialogue.Visible then
		for _, desc in ipairs(dialogue:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible then
				local txt = tostring(desc.Text or ""):gsub("^%s*(.-)%s*$", "%1")
				if
					#txt > 3
					and not string.find(txt, "Close")
					and not string.find(txt, "Main Quest")
					and txt ~= "???"
					and not string.find(txt, "Chu Tianjiao")
				then
					return txt
				end
			end
		end
	end
	return nil
end

function CheckChuTianjiaoDialogue(timeoutSec)
	local char = LocalPlayer.Character or cachedChar
	local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
	if hrp then
		hrp.CFrame = CFrame.new(-2569.92, 15.74, -1405.49, 0.28, -0.00, 0.96, 0.00, 1.00, 0.00, -0.96, 0.00, 0.28)
	end
	task.wait(0.2)
	local startWait = os.clock()
	local limit = timeoutSec or 3.5
	local resultText = ""
	local lastText = ""
	local stableCount = 0
	while (os.clock() - startWait) < limit do
		local guiText = ReadChuDialogueFromGui()
		if not guiText or guiText == "" then
			local prompt = GetChuPrompt()
			if prompt then
				TriggerChuPrompt(prompt)
			end
		else
			resultText = guiText
			local lower = string.lower(guiText)
			if
				string.find(lower, "isle!", 1, true)
				or string.find(lower, "approaching", 1, true)
				or string.find(lower, "don't have any quests", 1, true)
				or string.find(lower, "maybe you'll find", 1, true)
			then
				break
			end
			if guiText == lastText and #guiText > 10 then
				stableCount = stableCount + 1
				if stableCount >= 3 then
					break
				end
			else
				lastText = guiText
				stableCount = 0
			end
		end
		task.wait(0.1)
	end
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		local menu = mg and mg:FindFirstChild("Menu")
		local dialogue = menu and menu:FindFirstChild("Dialogue")
		if dialogue and dialogue.Visible then
			dialogue.Visible = false
		end
	end)
	return (resultText ~= ""), resultText
end

function GetSacredBeastIslandCFrame(dialogueText)
	if not dialogueText or dialogueText == "" then
		return nil, "Unknown"
	end
	local lower = string.lower(dialogueText)
	for name, cf in pairs(IslandFarmPositions) do
		local cleanName = tostring(name):gsub("%s*|%s*%d+", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if string.find(lower, string.lower(cleanName), 1, true) then
			return cf, cleanName
		end
	end
	local sp = workspace:FindFirstChild("Spawnpoint")
	if sp then
		for _, child in ipairs(sp:GetChildren()) do
			if string.find(lower, string.lower(child.Name), 1, true) then
				if IslandFarmPositions[child.Name] then
					return IslandFarmPositions[child.Name], child.Name
				end
				local p = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart", true)
				if p then
					return p.CFrame + Vector3.new(0, 5, 0), child.Name
				end
			end
		end
	end
	for name, cf in pairs(IslandFarmPositions) do
		local cleanName = tostring(name):gsub("%s*|%s*%d+", ""):gsub("^%s+", ""):gsub("%s+$", "")
		local prefix = cleanName:gsub("%s+[Ii]sle$", "")
		if #prefix >= 4 and string.find(lower, string.lower(prefix), 1, true) and string.find(lower, "isle", 1, true) then
			return cf, cleanName
		end
	end
	local matchedIsle = string.match(dialogueText, "([%u][%w%s]-%s+[Ii]sle)%s*!")
		or string.match(dialogueText, "([%w]+%s+[Ii]sle)")
	if matchedIsle then
		return nil, matchedIsle
	end
	return nil, "Unknown"
end

function IsSacredBeastAppeared(dialogueText)
	local lower = string.lower(dialogueText or "")
	if lower == "" then
		return false
	end
	if
		string.find(lower, "i can feel it", 1, true)
		or string.find(lower, "approaching", 1, true)
		or string.find(lower, "don't have any quests", 1, true)
		or string.find(lower, "maybe you'll find", 1, true)
	then
		return false
	end
	if not string.find(lower, "hurry", 1, true) then
		return false
	end
	local _, islandName = GetSacredBeastIslandCFrame(dialogueText)
	if islandName and islandName ~= "Unknown" then
		return true
	end
	return string.find(lower, "isle!", 1, true) ~= nil
end

ModuleCache = {}

function GetModuleData(mod)
	if not mod or not mod:IsA("ModuleScript") then
		return nil
	end
	local cached = ModuleCache[mod]
	if cached ~= nil then
		return cached ~= false and cached or nil
	end
	local ok, data = pcall(require, mod)
	if ok and type(data) == "table" then
		ModuleCache[mod] = data
		return data
	end
	ModuleCache[mod] = false
	return nil
end

BossList = {
	"Azure Carp",
	"Jiaolong Dragonfish",
	"Chainbound Shark",
	"Adult Jiaolong Dragonfish",
	"Elder Chainbound Shark",
	"Elder Jiaolong Dragonfish",
	"Trueform Jiaolongfish",
	"Trueform Perch",
	"Ascended Perch",
	"Primordial Kunfish",
	"Primordial Kunfish Overlord",
	"Warbringer Shark",
	"Dreadscale Grouper",
	"Mutated Koid Whale",
	"Radiant Goldfish",
	"Serpent Fish",
	"Dreadmare Eel",
	"Chromatic Koi",
	"Toxic Chromatic Koi",
	"Crimson Bream Sovereign",
	"Silver Bream Sovereign",
	"Golden Guardian Fish",
	"Colossal Tigerfish",
	"Mountain Fish",
	"Tiger Mirefish",
	"Octoparasitic Fish",
	"Dark kingfish",
	"Golden Shark",
	"Darkness Shark",
	"White Heaven Kunfish",
	"Crimson Bonefiend",
	"Dragonfish Devourer",
	"Yangfish Sovereign",
	"Yangfish Empress",
	"Yinfish Sovereign",
	"Demon Bladefish",
	"Apollo Swordfish",
	"Killer Sawshark",
	"Thunder Fish",
	"Wind Fish",
	"Intuitive Fish King",
	"Aquatic Fish",
	"Flame Fish",
	"Verdant Alligator Gar",
	"Verdant Grouper",
	"Verdant Bonefang",
	"Scarlet Fish",
	"Mountain Dragonwhale",
	"Flying Fish Emperor",
	"Crimson Bonefang",
	"Elder ScarletFish",
	"Colossal Bull Shark",
	"Flying Fish Empress",
	"Draconic Koi",
	"Tigerfang Whale",
	"Golden Dragonfish",
	"Crimson Electric Eel",
	"Reborn Puffer Beast",
	"Heavenpiercer Turtle",
	"Sanguine Fish",
	"Frost Kingfish",
	"Dark Lionfish",
	"Rainbow Dragonfish",
	"Mirage lanternfish",
	"Nameless Octoparasite",
	"Frost QueenFish",
	"Thunder Bull Shark",
	"Wrathful Vajra",
	"Black Tortoise Bloodline",
	"Vermilion Birdblood",
}

-- mỗi chuỗi tên chỉ tách một lần: túi cá bị quét lại liên tục
fishNameCache, fishNameCacheSize = {}, 0
function GetFishNameFromItem(itemName)
	if not itemName or itemName == "" then
		return ""
	end
	if fishNameCache[itemName] then
		return fishNameCache[itemName]
	end
	local cleanStr = string.split(tostring(itemName), "| Favorite")[1]
	cleanStr = string.split(cleanStr, "|")[1]
	cleanStr = string.gsub(cleanStr, "^%s*(.-)%s*$", "%1")
	local clientMod = ReplicatedStorage:FindFirstChild("ClientModule")
	local gs = clientMod and clientMod:FindFirstChild("GameService")
	if gs then
		local ok, res = pcall(function()
			local gMod = require(gs)
			return gMod and gMod.DestringFish and gMod.DestringFish(cleanStr)
		end)
		if ok and res and res.FishName then
			if fishNameCacheSize >= 3000 then
				fishNameCache, fishNameCacheSize = {}, 0
			end
			fishNameCache[itemName] = res.FishName
			fishNameCacheSize += 1
			return res.FishName
		end
	end
	local parts = string.split(cleanStr, ",")
	if #parts >= 1 and parts[1] ~= "" then
		return parts[1]
	end
	return cleanStr
end

function IsBossFish(fishName)
	local clean = GetFishNameFromItem(fishName)
	if clean == "" then
		return false
	end
	local inv = Info and Info:FindFirstChild("Inventory")
	if inv then
		local mod = inv:FindFirstChild(clean)
		if not mod then
			local lowerClean = string.lower(clean)
			for _, child in ipairs(inv:GetChildren()) do
				if string.lower(child.Name) == lowerClean then
					mod = child
					break
				end
			end
		end
		if mod then
			local data = GetModuleData(mod)
			if data and data.Boss == true then
				return true
			end
		end
	end
	if table.find(BossList, clean) then
		return true
	end
	local cleanLower = string.lower(clean)
	for _, b in ipairs(BossList) do
		if string.lower(b) == cleanLower then
			return true
		end
	end
	return false
end

lastAfkTick = os.clock()

-- tắt các kết nối Idled có sẵn TRƯỚC, rồi mới gắn của mình (làm ngược lại là tự tắt luôn anti AFK)
if getconnections then
	pcall(function()
		for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
			if conn.Disable then
				conn:Disable()
			elseif conn.Disconnect then
				conn:Disconnect()
			end
		end
	end)
end

function StarIceAntiAfk()
	lastAfkTick = os.clock()
	pcall(function()
		local camera = workspace.CurrentCamera
		VirtualUser:CaptureController()
		VirtualUser:Button2Down(Vector2.new(0, 0), camera.CFrame)
		task.wait(0.1)
		VirtualUser:Button2Up(Vector2.new(0, 0), camera.CFrame)
	end)
	-- dự phòng: bấm phím F13 (game không dùng) phòng khi executor chặn VirtualUser
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F13, false, game)
		task.wait(0.1)
		VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F13, false, game)
	end)
end

LocalPlayer.Idled:Connect(function()
	if Config.AntiAFK then
		StarIceAntiAfk()
	end
end)

task.spawn(function()
	while true do
		task.wait(1)
		if Config.AntiAFK then
			if os.clock() - lastAfkTick >= 600 then
				StarIceAntiAfk()
			end

			pcall(function()
				local afkVal = PlayerData and PlayerData:FindFirstChild("AFK")
				if afkVal and afkVal.Value == true then
					local afkEvent = Events:FindFirstChild("AFK")
					if afkEvent then
						afkEvent:FireServer()
					end
				end
			end)
		end
	end
end)

cachedChar = LocalPlayer.Character
cachedHum = cachedChar and cachedChar:FindFirstChildOfClass("Humanoid")
cachedHrp = cachedChar and cachedChar:FindFirstChild("HumanoidRootPart")
cachedSkillsFolder = cachedChar and cachedChar:FindFirstChild("Skills")
cachedStatsFolder = cachedChar and cachedChar:FindFirstChild("Stats")
FishesFolder = workspace:FindFirstChild("Fishes")

MainGui = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainGui")
FishingGui = MainGui:WaitForChild("Fishing")
BarFrame = FishingGui:WaitForChild("BarFrame")
FishingBar = BarFrame:WaitForChild("Bar")
SkillBtnFrame = FishingGui:WaitForChild("SkillButton"):WaitForChild("Frame")
RhythmGui = FishingGui:FindFirstChild("Rhythm")
BossFightBar = FishingGui:FindFirstChild("BossFightBar")
MobileGui = MainGui:FindFirstChild("Mobile")
MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
RhythmHitEvent = Events:FindFirstChild("RhythmHit")

function RefreshGuiCache()
	if not MainGui or not MainGui.Parent then
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		MainGui = pg and pg:FindFirstChild("MainGui")
		FishingGui = MainGui and MainGui:FindFirstChild("Fishing")
		BarFrame = FishingGui and FishingGui:FindFirstChild("BarFrame")
		FishingBar = BarFrame and BarFrame:FindFirstChild("Bar")
		local sb = FishingGui and FishingGui:FindFirstChild("SkillButton")
		SkillBtnFrame = sb and sb:FindFirstChild("Frame")
		RhythmGui = FishingGui and FishingGui:FindFirstChild("Rhythm")
		BossFightBar = FishingGui and FishingGui:FindFirstChild("BossFightBar")
		MobileGui = MainGui and MainGui:FindFirstChild("Mobile")
		MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
	else
		if not RhythmGui or not RhythmGui.Parent then
			RhythmGui = FishingGui and FishingGui:FindFirstChild("Rhythm")
		end
		if not BossFightBar or not BossFightBar.Parent then
			BossFightBar = FishingGui and FishingGui:FindFirstChild("BossFightBar")
		end
		if not MobileFishingBtn or not MobileFishingBtn.Parent then
			MobileGui = MainGui and MainGui:FindFirstChild("Mobile")
			MobileFishingBtn = MobileGui and MobileGui:FindFirstChild("Fishing")
		end
	end
	if not RhythmHitEvent then
		RhythmHitEvent = Events:FindFirstChild("RhythmHit")
	end
	if not FishesFolder or not FishesFolder.Parent then
		FishesFolder = workspace:FindFirstChild("Fishes")
	end
end

_noclipThrottle = 0
RunService.Stepped:Connect(function(_, dt)
	if not Config.NoclipEnabled and not Config.LoopSpeedEnabled then
		return
	end
	_noclipThrottle = _noclipThrottle + dt
	if _noclipThrottle < 0.08 then
		return
	end
	_noclipThrottle = 0

	local char = cachedChar
	if not char or not char.Parent then
		return
	end

	if Config.NoclipEnabled then
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") and part.CanCollide then
				part.CanCollide = false
			end
		end
	end

	if Config.LoopSpeedEnabled and cachedHum and cachedHum.WalkSpeed ~= Config.WalkSpeed
		and not (BossState and BossState.IsParkourRunning and BossState.IsParkourRunning()) then
		cachedHum.WalkSpeed = Config.WalkSpeed
	end
end)

lastInfJumpTick = 0

function IsInsideOceanWater(hrp)
	if not hrp then
		return false
	end
	local ocean = workspace:FindFirstChild("Ocean")
	if not ocean then
		return false
	end
	local pos = hrp.Position
	for _, child in ipairs(ocean:GetChildren()) do
		if child.Name == "Water" and child:IsA("BasePart") then
			local half = child.Size * 0.5
			local diff = child.Position - pos
			if math.abs(diff.X) <= half.X and math.abs(diff.Y) <= half.Y and math.abs(diff.Z) <= half.Z then
				return true
			end
		end
	end
	return false
end

UserInputService.JumpRequest:Connect(function()
	if not Config.InfJumpEnabled then
		return
	end
	local now = os.clock()
	if now - lastInfJumpTick < 0.18 then
		return
	end
	local char = cachedChar or LocalPlayer.Character
	local hum = cachedHum or (char and char:FindFirstChildOfClass("Humanoid"))
	local hrp = cachedHrp or (char and char:FindFirstChild("HumanoidRootPart"))
	if not char or not hum or not hrp or hum.Health <= 0 then
		return
	end
	if
		char:GetAttribute("Swimming") == true
		or hrp:FindFirstChildOfClass("BodyPosition")
		or IsInsideOceanWater(hrp)
	then
		return
	end
	lastInfJumpTick = now
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
end)

flyConnection = nil
jumpStateConnection = nil

function startFly()
	local char = LocalPlayer.Character
	if not char then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")

	if not hrp or not humanoid then
		return
	end

	humanoid.PlatformStand = true

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	bv.Velocity = Vector3.zero
	bv.Parent = hrp

	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	bg.P = 1e7
	bg.D = 12000
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp

	jumpStateConnection = humanoid.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Jumping or new == Enum.HumanoidStateType.Freefall then
			humanoid.PlatformStand = true
		end
	end)

	flyConnection = RunService.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		local move = Vector3.zero
		local md = humanoid.MoveDirection

		if md.Magnitude > 0 then
			local flatLook = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
			local flatRight = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)

			if flatLook.Magnitude > 0.01 and flatRight.Magnitude > 0.01 then
				local fwdAmt = md:Dot(flatLook.Unit)
				local rightAmt = md:Dot(flatRight.Unit)

				move += cam.CFrame.LookVector * fwdAmt
				move += cam.CFrame.RightVector * rightAmt
			end
		end

		if move.Magnitude > 0 then
			move = move.Unit
		end
		bv.Velocity = move * Config.FlySpeed * 50
		local look = cam.CFrame.LookVector
		bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + look, Vector3.new(0, 1, 0))
	end)
end

function stopFly()
	local char = LocalPlayer.Character
	if not char then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid.PlatformStand = false
	end
	if jumpStateConnection then
		jumpStateConnection:Disconnect()
		jumpStateConnection = nil
	end
	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end
	if hrp then
		for _, v in pairs(hrp:GetChildren()) do
			if v:IsA("BodyVelocity") or v:IsA("BodyGyro") then
				v:Destroy()
			end
		end
	end
end

IsBuyingSecretRod = false

BossState = {
	enzoCooldownUntil = 0,
	longDiaohaiCooldownUntil = 0,
	whiteTigerCooldownUntil = 0,
	invokingWhiteTiger = false,
	currentTarget = nil,
	lastActionTick = 0,
	lastNotifyUntil = {
		["Enzo"] = 0,
		["Long Diaohai"] = 0,
		["White Tiger"] = 0,
	},
	inFight = false,
	activeTarget = nil,
	pendingTarget = nil,
	pendingUntil = 0,
	lastEndTick = 0,
	lastRetractTick = 0,
	sawNotFishing = false,
	failCounts = {
		["Enzo"] = 0,
		["Long Diaohai"] = 0,
		["White Tiger"] = 0,
	},
	phase2SetupUntil = 0,
	lastIslandTeleportTick = 0,
	lastMissingTigerNotify = 0,
}

function BossState.HasWhiteTigerItem()
	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	if not pData then
		return true
	end
	local items = pData:FindFirstChild("Items")
	if items then
		local it = items:FindFirstChild("White Tiger Trial")
		if it then
			if it:IsA("ValueBase") then
				if (tonumber(it.Value) or 0) > 0 then
					return true
				end
			else
				return true
			end
		end
	end
	local hotbar = pData:FindFirstChild("Hotbar")
	if hotbar then
		for _, child in ipairs(hotbar:GetChildren()) do
			local matched = (child.Name == "White Tiger Trial")
				or (child:IsA("ValueBase") and tostring(child.Value) == "White Tiger Trial")
			if matched then
				local qty = child:FindFirstChild("Quantity")
				if not qty or (tonumber(qty.Value) or 0) > 0 then
					return true
				end
			end
		end
	end
	local inv = pData:FindFirstChild("Inventory")
	if inv then
		for _, child in ipairs(inv:GetChildren()) do
			if string.find(string.lower(child.Name), "white tiger trial", 1, true) then
				return true
			end
		end
	end
	if not items then
		return true
	end
	return false
end

function BossState.NotifyMissingWhiteTiger(force)
	if not Fluent or not Fluent.Notify then
		return
	end
	local now = os.clock()
	if not force and (now - (BossState.lastMissingTigerNotify or 0)) < 12 then
		return
	end
	BossState.lastMissingTigerNotify = now
	pcall(function()
		Fluent:Notify({
			Title = "White Tiger Trial",
			Content = "You don't have the White Tiger Trial item!",
			Duration = 3,
		})
	end)
end

function BossState.IsInTrial()
	if LocalPlayer:GetAttribute("InTrial") == true then
		return true
	end
	if workspace:FindFirstChild("TrialParkourLocal") or workspace:FindFirstChild("TrialLocal") then
		return true
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local tp = pg and pg:FindFirstChild("TrialParkour")
	local tpMain = tp and tp:FindFirstChild("Main")
	if tpMain and tpMain.Visible then
		return true
	end
	local mg = MainGui or (pg and pg:FindFirstChild("MainGui"))
	local umg = mg and mg:FindFirstChild("UltraMiniGame")
	if umg and umg.Visible then
		return true
	end
	return false
end

function BossState.IsBossFightVisual(char, isMinigame)
	local now = os.clock()
	if char and char:GetAttribute("Phase2") == true then
		BossState.phase2SetupUntil = 0
	end
	if BossState.IsInTrial() then
		return true
	end
	if isMinigame then
		return true
	end
	if BossFightBar and BossFightBar.Visible then
		return true
	end
	if RhythmGui and RhythmGui.Visible then
		return true
	end
	if char and char:GetAttribute("Phase2") == true then
		return true
	end
	if BossState.phase2SetupUntil > 0 and now < BossState.phase2SetupUntil then
		return true
	end
	return false
end

function BossState.SyncFightState(char, isMinigame)
	local now = os.clock()
	local enzoOn = Config.AutoBoss == true
	local longOn = Config.AutoSecretBoss == true
	local tigerOn = Config.AutoWhiteTigerTrial == true
	local c = char or cachedChar or LocalPlayer.Character
	local isFishingAttr = c and c:GetAttribute("Fishing") == true
	local visualActive = BossState.IsBossFightVisual(c, isMinigame)

	if not enzoOn and not longOn and not tigerOn then
		BossState.pendingTarget = nil
		BossState.pendingUntil = 0
		if not visualActive and not isFishingAttr then
			BossState.inFight = false
			BossState.activeTarget = nil
		end
		return
	end

	if BossState.pendingTarget then
		local pendingEnabled = (BossState.pendingTarget == "Enzo" and enzoOn)
			or (BossState.pendingTarget == "Long Diaohai" and longOn)
			or (BossState.pendingTarget == "White Tiger" and tigerOn)
		if not pendingEnabled then
			BossState.pendingTarget = nil
			BossState.pendingUntil = 0
		elseif now <= BossState.pendingUntil then
			if BossState.pendingTarget == "White Tiger" then
				if BossState.IsInTrial() then
					BossState.inFight = true
					BossState.activeTarget = "White Tiger"
					BossState.failCounts["White Tiger"] = 0
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
				end
			else
				if not isFishingAttr then
					BossState.sawNotFishing = true
				end
				if visualActive or (BossState.sawNotFishing and isFishingAttr) then
					BossState.inFight = true
					BossState.activeTarget = BossState.pendingTarget
					BossState.failCounts[BossState.pendingTarget] = 0
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
				end
			end
		elseif not (BossState.pendingTarget == "White Tiger" and BossState.invokingWhiteTiger) then
			local timedOutTarget = BossState.pendingTarget
			BossState.pendingTarget = nil
			BossState.pendingUntil = 0
			local fails = (BossState.failCounts[timedOutTarget] or 0) + 1
			BossState.failCounts[timedOutTarget] = fails
			if fails >= 3 then
				BossState.failCounts[timedOutTarget] = 0
				if timedOutTarget == "Enzo" and now >= BossState.enzoCooldownUntil then
					BossState.enzoCooldownUntil = now + 10
				elseif timedOutTarget == "Long Diaohai" and now >= BossState.longDiaohaiCooldownUntil then
					BossState.longDiaohaiCooldownUntil = now + 10
				elseif timedOutTarget == "White Tiger" and now >= BossState.whiteTigerCooldownUntil then
					BossState.whiteTigerCooldownUntil = now + 10
				end
			end
		end
	end

	if BossState.inFight and not visualActive and not isFishingAttr then
		local prevTarget = BossState.activeTarget
		BossState.inFight = false
		BossState.activeTarget = nil
		BossState.lastEndTick = (prevTarget == "White Tiger") and (now + 1.0) or now
	end
end

function BossState.IsPriorityActive(char, isMinigame)
	if BossState.IsInTrial() then
		return true
	end
	local enzoOn = Config.AutoBoss == true
	local longOn = Config.AutoSecretBoss == true
	local tigerOn = Config.AutoWhiteTigerTrial == true
	if not enzoOn and not longOn and not tigerOn then
		return false
	end
	local now = os.clock()
	if BossState.inFight then
		return true
	end
	if BossState.pendingTarget and now <= BossState.pendingUntil then
		return true
	end
	if BossState.lastEndTick > 0 and (now - BossState.lastEndTick) < 0.35 then
		return true
	end
	if enzoOn and now >= BossState.enzoCooldownUntil then
		return true
	end
	if longOn and now >= BossState.longDiaohaiCooldownUntil then
		return true
	end
	if tigerOn and BossState.HasWhiteTigerItem() and now >= BossState.whiteTigerCooldownUntil then
		return true
	end
	return false
end

function StepAutoTPPos(char)
	if not Config.AutoTPPos or IsCheckingSacredBeast or IsBuyingSecretRod then
		return
	end
	if BossState.IsPriorityActive(char) then
		return
	end
	local targetCF = GetSavedCFrame()
	if not targetCF then
		return
	end
	local c = char or cachedChar or LocalPlayer.Character
	local hrp = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
	if hrp and (hrp.Position - targetCF.Position).Magnitude > 5 then
		hrp.CFrame = targetCF
		BossState.lastIslandTeleportTick = os.clock()
	end
end

function StepAutoFarmIsland(char)
	if not Config.AutoFarmIsland or Config.AutoFarmMaterialBait or IsCheckingSacredBeast or IsBuyingSecretRod then
		return
	end
	if BossState.IsPriorityActive(char) then
		return
	end
	local targetCF = GetIslandFarmCFrame()
	if not targetCF then
		return
	end
	local c = char or cachedChar or LocalPlayer.Character
	local hrp = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
	if hrp and (hrp.Position - targetCF.Position).Magnitude > 5 then
		hrp.CFrame = targetCF
		BossState.lastIslandTeleportTick = os.clock()
	end
end

BAIT_RECIPES = {
	["Rainbow Bait"] = {
		{ name = "Colossal Tigerfish" },
		{ name = "Heavenpiercer Turtle" },
		{ name = "Golden Guardian Fish" },
		{ name = "Crimson Electric Eel" },
	},
	["Frost Bait"] = {
		{ name = "Frost Kingfish" },
		{ name = "Ascended Perch" },
		{ name = "Primordial Kunfish Overlord" },
		{ name = "Warbringer Shark" },
	},
	["Intuitive Bait"] = {
		{ name = "Aquatic Fish" },
		{ name = "Flame Fish" },
		{ name = "Thunder Fish" },
		{ name = "Wind Fish" },
	},
	["Nameless Bait"] = {
		{ name = "Mountain Fish" },
		{ name = "Tiger Mirefish" },
		{ name = "Mirage lanternfish" },
		{ name = "Octoparasitic Fish" },
	},
	["Thunder Bait"] = {
		{ name = "Apollo Swordfish" },
		{ name = "Killer Sawshark" },
		{ name = "Demon Bladefish" },
		{ name = "Colossal Bull Shark" },
	},
}

MAT_WEATHER_REQUIRED = {
	["Frost Kingfish"] = {
		weathers = { snowy = true, frost = true, snow = true },
		island = "Frost Isle",
		label = "Snowy",
	},
	["Heavenpiercer Turtle"] = {
		weathers = { foggy = true, fog = true },
		island = "Coconut Isle",
		label = "Foggy",
	},
	["Crimson Electric Eel"] = {
		weathers = { thunderstorm = true, thunder = true, storm = true },
		island = "Bamboo Isle",
		label = "Thunderstorm",
	},
	["Aquatic Fish"] = {
		weathers = { rainy = true, rain = true },
		island = "Weather Isle",
		label = "Rainy",
	},
	["Flame Fish"] = {
		weathers = { ["blazing sun"] = true, blazingsun = true, blazing = true, sun = true },
		island = "Weather Isle",
		label = "Blazing Sun",
	},
	["Thunder Fish"] = {
		weathers = { thunderstorm = true, thunder = true, storm = true },
		island = "Weather Isle",
		label = "Thunderstorm",
	},
	["Wind Fish"] = {
		weathers = { windy = true, wind = true },
		island = "Weather Isle",
		label = "Windy",
	},
	["Mirage lanternfish"] = {
		weathers = { foggy = true, fog = true },
		island = "Mistpeak Isle",
		label = "Foggy",
	},
	["Colossal Bull Shark"] = {
		weathers = { thunderstorm = true, thunder = true, storm = true },
		island = "Mystic Reef Isle",
		label = "Thunderstorm",
	},
}

function GetMaterialFishCount(fishName)
	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	if not pData then
		return 0
	end
	local inv = pData:FindFirstChild("Inventory")
	if not inv then
		return 0
	end
	local count = 0
	local gsMod = nil
	pcall(function()
		local cm = ReplicatedStorage:FindFirstChild("ClientModule")
		local gs = cm and cm:FindFirstChild("GameService")
		if gs then
			gsMod = require(gs)
		end
	end)
	local lowerFishName = string.lower(fishName)
	for _, entry in ipairs(inv:GetChildren()) do
		local rawName = entry.Name
		local noFav = string.split(rawName, "| Favorite")[1]
		noFav = string.gsub(noFav, "^%s*(.-)%s*$", "%1")
		local cleanName = string.gsub(string.split(noFav, "|")[1], "^%s*(.-)%s*$", "%1")
		local baseName = string.gsub(string.split(cleanName, ",")[1], "^%s*(.-)%s*$", "%1")
		local matchedName = (string.lower(rawName) == lowerFishName)
			or (string.lower(noFav) == lowerFishName)
			or (string.lower(cleanName) == lowerFishName)
			or (string.lower(baseName) == lowerFishName)
		if not matchedName and gsMod and gsMod.DestringFish then
			local ok, res = pcall(gsMod.DestringFish, noFav)
			if ok and res and res.FishName and string.lower(res.FishName) == lowerFishName then
				matchedName = true
			end
		end
		if matchedName then
			count = count + 1
		end
	end
	return count
end

MaterialFishIslands = {
	["Colossal Tigerfish"] = "Battlefield Isle",
	["Golden Guardian Fish"] = "Battlefield Isle",
	["Heavenpiercer Turtle"] = "Coconut Isle",
	["Crimson Electric Eel"] = "Bamboo Isle",
	["Frost Kingfish"] = "Frost Isle",
	["Ascended Perch"] = "Perch Isle",
	["Primordial Kunfish Overlord"] = "Frost Isle",
	["Primordial Kunfish"] = "Frost Isle",
	["Warbringer Shark"] = "Coconut Isle",
	["Aquatic Fish"] = "Weather Isle",
	["Flame Fish"] = "Weather Isle",
	["Thunder Fish"] = "Weather Isle",
	["Wind Fish"] = "Weather Isle",
	["Mountain Fish"] = "Mistpeak Isle",
	["Tiger Mirefish"] = "Mistpeak Isle",
	["Mirage lanternfish"] = "Mistpeak Isle",
	["Octoparasitic Fish"] = "Mistpeak Isle",
	["Apollo Swordfish"] = "Mystic Reef Isle",
	["Killer Sawshark"] = "Mystic Reef Isle",
	["Demon Bladefish"] = "Mystic Reef Isle",
	["Colossal Bull Shark"] = "Mystic Reef Isle",
}

currentMaterialTargets = {}

function GetIslandForMaterialFish(fishName)
	if MaterialFishIslands[fishName] then
		return MaterialFishIslands[fishName]
	end
	for k, v in pairs(MaterialFishIslands) do
		if string.find(string.lower(fishName), string.lower(k), 1, true) or string.find(string.lower(k), string.lower(fishName), 1, true) then
			return v
		end
	end
	return "Beginning Isle"
end

isMaterialFarmCastingAllowed = false

function IsWeatherMatching(curWeather, weatherTable)
	if not weatherTable then
		return true
	end
	local lowerW = string.lower(tostring(curWeather or ""))
	if lowerW == "" then
		return false
	end
	for k, _ in pairs(weatherTable) do
		local lowerK = string.lower(tostring(k))
		if lowerW == lowerK or string.find(lowerW, lowerK, 1, true) or string.find(lowerK, lowerW, 1, true) then
			return true
		end
	end
	return false
end

function GetMaterialTargetIsland(fishName)
	local reqWeather = MAT_WEATHER_REQUIRED[fishName]
	if reqWeather then
		return reqWeather.island
	end
	return GetIslandForMaterialFish(fishName)
end

lastMatNotifyTick = 0

-- Lái thuyền bằng phím W/A/S/D như macro (không dịch chuyển)
MAT_BATCH = 10 -- chế 1 lượt 10 mồi
MAT_UNLIMITED_GATHER = 50 -- ghi 0 (vô hạn): gom 50 con mỗi loại rồi mới chế
MatState = { extra = 0, craftTick = 0, pendingNeed = nil, target = nil, keys = {} }
MAT_STEER_LEAD = 0.8 -- giây đoán trước đà quay: còn lắc thì tăng, cua chậm quá thì giảm
MAT_LAUNCH_DIST = 70 -- studs đi thẳng lúc rời bến
MAT_SCAN_DIST = 20 -- studs dò trước để lượn sớm
MAT_HALF_WIDTH = 10 -- nửa bề ngang thuyền cộng khoảng hở, còn quẹt thì tăng
MAT_TURN_DIST = 140 -- studs cua mở dần sau khi rời bến
MAT_TURN_SCAN = 90 -- studs dò đá trong khúc cua rời bến
MAT_ARRIVE_RADIUS = 120 -- cách điểm farm (studs, tính ngang) là coi như tới nơi

function MatNotify(text)
	if os.clock() - lastMatNotifyTick >= 6 then
		lastMatNotifyTick = os.clock()
		pcall(function()
			Fluent:Notify({ Title = "Material Bait", Content = text, Duration = 4 })
		end)
	end
end

function MatKey(key, down)
	if (MatState.keys[key] or false) ~= down then
		MatState.keys[key] = down
		pcall(function()
			VirtualInputManager:SendKeyEvent(down, key, false, game)
		end)
	end
end

-- game hiện chữ tên đảo lên là coi như đã tới, không cần vào đảo
function MatIslandShown(islandName)
	local want = string.lower(islandName)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	for _, v in ipairs(playerGui and playerGui:GetDescendants() or {}) do
		if v:IsA("TextLabel") and v.TextTransparency < 0.9 then
			local text = string.lower((string.gsub(v.Text, "<[^>]->", "")))
			text = string.gsub(text, "^%s*(.-)%s*$", "%1")
			if text == want then
				local shown, node = true, v
				while node and node ~= playerGui do
					if (node:IsA("GuiObject") and not node.Visible) or (node:IsA("ScreenGui") and not node.Enabled) then
						shown = false
						break
					end
					node = node.Parent
				end
				-- bỏ qua chữ của la bàn (đứng cạnh số mét)
				for _, sib in ipairs(v.Parent:GetChildren()) do
					if sib:IsA("TextLabel") and string.match(sib.Text, "^%s*%d+%s*m%s*$") then
						shown = false
					end
				end
				if shown then
					return true
				end
			end
		end
	end
	return false
end

function MatAtIsland(islandName, pos, cf)
	if MatFlatDistance(pos, cf.Position) <= MAT_ARRIVE_RADIUS then
		return true
	end
	local a = MatState.arrived
	return a ~= nil and a.name == islandName and MatFlatDistance(pos, a.pos) <= 150
end

function MatReleaseKeys()
	for _, k in ipairs({ Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }) do
		MatKey(k, false)
	end
end

function MatFlatDistance(a, b)
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

-- Tìm đường trên mặt nước (A*) để đi vòng qua đảo/cầu cảng, không đâm thẳng
MAT_CELL = 32

-- margin: khoảng hở chừa quanh vật cản
function MatCellBlocked(x, z, y, params, margin)
	local parts = workspace:GetPartBoundsInBox(
		CFrame.new(x, y + 5, z), Vector3.new(MAT_CELL + margin, 14, MAT_CELL + margin), params)
	for _, part in ipairs(parts) do
		if part.CanCollide then
			return true
		end
	end
	return false
end

function MatFindPath(from, to)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, name in ipairs({ "Boat", "NPC" }) do
		local f = workspace:FindFirstChild(name)
		if f then
			table.insert(ignore, f)
		end
	end
	for _, plr in ipairs(game:GetService("Players"):GetPlayers()) do
		if plr.Character then
			table.insert(ignore, plr.Character)
		end
	end
	params.FilterDescendantsInstances = ignore

	local heap = {}
	local function push(node)
		table.insert(heap, node)
		local i = #heap
		while i > 1 and heap[math.floor(i / 2)].f > node.f do
			heap[i] = heap[math.floor(i / 2)]
			i = math.floor(i / 2)
		end
		heap[i] = node
	end
	local function pop()
		local top, last = heap[1], table.remove(heap)
		if #heap > 0 then
			local i = 1
			while i * 2 <= #heap do
				local c = i * 2
				if c < #heap and heap[c + 1].f < heap[c].f then
					c = c + 1
				end
				if heap[c].f >= last.f then
					break
				end
				heap[i] = heap[c]
				i = c
			end
			heap[i] = last
		end
		return top
	end

	local function h(gx, gz)
		return MatFlatDistance(Vector3.new(from.X + gx * MAT_CELL, 0, from.Z + gz * MAT_CELL), to)
	end
	local cost, blocked = { ["0,0"] = 0 }, {} -- blocked lưu hệ số giá của ô
	MatSeen = MatSeen or {} -- nhớ đảo đã thấy, kể cả khi game không còn tải nó
	local start = { x = 0, z = 0, g = 0, f = h(0, 0) }
	local best, bestH = start, h(0, 0)
	push(start)
	local count = 0
	while #heap > 0 and count < 6000 do
		local node = pop()
		count = count + 1
		if count % 150 == 0 then
			task.wait()
		end
		local hn = h(node.x, node.z)
		if hn < bestH then
			best, bestH = node, hn
		end
		if hn <= MAT_ARRIVE_RADIUS - 20 then
			best = node
			break
		end
		for dx = -1, 1 do
			for dz = -1, 1 do
				if dx ~= 0 or dz ~= 0 then
					local gx, gz = node.x + dx, node.z + dz
					local key = gx .. "," .. gz
					if blocked[key] == nil then
						local x, z = from.X + gx * MAT_CELL, from.Z + gz * MAT_CELL
						local mem = math.floor(x / MAT_CELL) .. "," .. math.floor(z / MAT_CELL)
						if MatSeen[mem] or MatCellBlocked(x, z, from.Y, params, 30) then
							MatSeen[mem] = true
							blocked[key] = 40 -- có vật cản: rất "đắt"
						elseif MatCellBlocked(x, z, from.Y, params, 60) then
							blocked[key] = 2 -- sát đảo/đá: hạn chế đi
						else
							blocked[key] = 1
						end
					end
					local step = MAT_CELL * ((dx ~= 0 and dz ~= 0) and 1.414 or 1)
					local g = node.g + step * blocked[key]
					if not cost[key] or g < cost[key] then
						cost[key] = g
						push({ x = gx, z = gz, g = g, f = g + h(gx, gz), parent = node })
					end
				end
			end
		end
	end
	local path = {}
	local node = best
	while node and node.parent do
		table.insert(path, 1, Vector3.new(from.X + node.x * MAT_CELL, from.Y, from.Z + node.z * MAT_CELL))
		node = node.parent
	end
	return path
end

-- Đường bạn tự lái được ghi lại rồi chạy theo (ưu tiên hơn tự dò)
MAT_ROUTE_FILE = "StarIce_BoatRoutes.json"
MatRoutes = {} -- đã bỏ ghi đường, không dùng đường cũ trong file nữa

function MatSaveRoutes()
	pcall(function()
		writefile(MAT_ROUTE_FILE, HttpService:JSONEncode(MatRoutes))
	end)
end

function MatRoutePath(from, to)
	local nodes, links = {}, {}
	for _, route in ipairs(MatRoutes) do
		for i, p in ipairs(route) do
			table.insert(nodes, Vector3.new(p[1], p[2], p[3]))
			links[#nodes] = {}
			if i > 1 then
				table.insert(links[#nodes], #nodes - 1)
				table.insert(links[#nodes - 1], #nodes)
			end
		end
	end
	local s, sd, g, gd = nil, 250, nil, 300
	for i, p in ipairs(nodes) do
		local a, b = MatFlatDistance(p, from), MatFlatDistance(p, to)
		if a < sd then
			s, sd = i, a
		end
		if b < gd then
			g, gd = i, b
		end
		-- nối các đoạn đường ghi khác nhau khi đi ngang qua nhau
		for j = 1, i - 1 do
			if MatFlatDistance(p, nodes[j]) <= 35 then
				table.insert(links[i], j)
				table.insert(links[j], i)
			end
		end
		if i % 100 == 0 then
			task.wait()
		end
	end
	if not (s and g) then
		return nil
	end
	local dist, prev, open, done = { [s] = 0 }, {}, { [s] = true }, {}
	local count = 0
	while next(open) do
		local cur = nil
		for i in pairs(open) do
			if not cur or dist[i] < dist[cur] then
				cur = i
			end
		end
		if cur == g then
			break
		end
		open[cur], done[cur] = nil, true
		for _, j in ipairs(links[cur]) do
			local d = dist[cur] + MatFlatDistance(nodes[cur], nodes[j])
			if not done[j] and (not dist[j] or d < dist[j]) then
				dist[j], prev[j], open[j] = d, cur, true
			end
		end
		count = count + 1
		if count % 100 == 0 then
			task.wait()
		end
	end
	if not dist[g] then
		return nil
	end
	local path, cur = {}, g
	while cur do
		table.insert(path, 1, nodes[cur])
		cur = prev[cur]
	end
	return path
end

-- ghi đường: bật lên rồi tự lái, cứ 20 studs lưu 1 điểm
task.spawn(function()
	local route, last = nil, nil
	while task.wait(0.1) do
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		if MatState.recording and seat and seat:IsA("VehicleSeat") then
			local p = seat.Position
			if not route then
				route, last = {}, nil
				table.insert(MatRoutes, route)
			end
			if not last or MatFlatDistance(p, last) >= 20 then
				last = p
				table.insert(route, { p.X, p.Y, p.Z })
			end
		elseif route then
			route = nil
			MatSaveRoutes()
		end
	end
end)

-- điểm cần lái tới tiếp theo; tính lại đường mỗi 8 giây hoặc khi kẹt
function MatAim(pos, target)
	if not MatState.planning and (MatState.pathGoal ~= target or os.clock() - (MatState.pathTick or 0) >= 8) then
		MatState.planning = true
		if MatState.pathGoal ~= target then
			MatState.path = nil
		end
		MatState.pathGoal = target
		task.spawn(function()
			local ok, res = pcall(function()
				local recorded = MatRoutePath(pos, target)
				MatState.usingRoute = recorded ~= nil
				return recorded or MatFindPath(pos, target)
			end)
			if ok then
				MatState.path = res
			else
				warn("[StarIce] tìm đường lỗi:", res)
				MatState.path = {}
			end
			MatState.pathTick = os.clock()
			MatState.planning = false
		end)
	end
	local path = MatState.path
	if not path then
		return nil
	end
	-- bỏ các điểm đã đi qua
	local nearest, nearestDist = 0, math.huge
	for i, point in ipairs(path) do
		local d = MatFlatDistance(point, pos)
		if d < nearestDist then
			nearest, nearestDist = i, d
		end
	end
	for i = math.max(nearest, 1), #path do
		if MatFlatDistance(path[i], pos) > (MatState.usingRoute and 60 or 130) then -- nhìn xa hơn cho đỡ lạng
			return path[i]
		end
	end
	return target
end

-- dò hành lang rộng bằng thân thuyền theo hướng muốn đi; bị chắn thì chọn hướng lượn ít nhất mà thoáng
-- trả về: hướng nên đi, và true nếu vật cản đã gần (cần giảm ga)
function MatDodge(seat, dir, range, half)
	half = half or MAT_HALF_WIDTH
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore = { workspace:FindFirstChild("NPC"), LocalPlayer.Character, seat:FindFirstAncestor("Boat_" .. LocalPlayer.UserId) }
	local list = {}
	for _, v in pairs(ignore) do
		table.insert(list, v)
	end
	params.FilterDescendantsInstances = list
	local function clear(d)
		local right = d:Cross(Vector3.new(0, 1, 0))
		local nearest = range
		for _, offset in ipairs({ -half, 0, half }) do
			for _, h in ipairs({ 0, 3 }) do
				local hit = workspace:Raycast(seat.Position + right * offset + Vector3.new(0, h, 0), d * range, params)
				if hit then
					nearest = math.min(nearest, hit.Distance)
				end
			end
		end
		return nearest
	end
	local straight = clear(dir)
	if straight >= range then
		return dir, false
	end
	-- ưu tiên bên đã né lần trước (trong 2 giây) để không đổi qua đổi lại
	local first = os.clock() < (MatState.dodgeUntil or 0) and MatState.dodgeSide or 1
	local best, bestDist, bestSide = dir, straight, first
	for _, angle in ipairs({ 15, 30, 45, 60 }) do
		for _, side in ipairs({ first, -first }) do
			local d = CFrame.Angles(0, math.rad(angle * side), 0):VectorToWorldSpace(dir)
			local dist = clear(d)
			if dist > bestDist then
				best, bestDist, bestSide = d, dist, side
			end
		end
		if bestDist >= range then
			break
		end
	end
	MatState.dodgeSide, MatState.dodgeUntil = bestSide, os.clock() + 2
	return best, straight < 45
end

task.spawn(function()
	local lastPos, lastCheck, reverseUntil = nil, 0, 0
	while task.wait(0.1) do
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		local target = MatState.target
		if MatState.driving and not (target and MatState.driving == seat) then
			MatState.driving.ThrottleFloat, MatState.driving.SteerFloat = 0, 0
			MatState.driving = nil
		end
		if target and seat and seat:IsA("VehicleSeat") then
			if MatState.driving ~= seat then -- mới bắt đầu lái: nhớ vị trí và hướng mũi
				MatState.launchPos, MatState.launchLook = seat.Position, seat.CFrame.LookVector
				MatState.launchTick = os.clock()
				MatState.launchBlocked = false
			end
			MatState.driving = seat
		end
		if not (target and Config.AutoFarmMaterialBait and seat and seat:IsA("VehicleSeat"))
			or BossState.IsPriorityActive(char) or IsCheckingSacredBeast or IsBuyingSecretRod then
			MatReleaseKeys()
			if MatState.driving then
				MatState.driving.ThrottleFloat, MatState.driving.SteerFloat = 0, 0
				MatState.driving = nil
			end
			lastPos = nil
		elseif MatFlatDistance(seat.Position, target) <= MAT_ARRIVE_RADIUS then
			MatReleaseKeys()
			seat.ThrottleFloat, seat.SteerFloat = 0, 0
			MatState.target = nil
			lastPos = nil
		elseif MatState.island and os.clock() - (MatState.seenTick or 0) >= 0.7
			and (function()
				MatState.seenTick = os.clock()
				return MatIslandShown(MatState.island)
			end)() then
			MatState.arrived = { name = MatState.island, pos = seat.Position }
			MatReleaseKeys()
			seat.ThrottleFloat, seat.SteerFloat = 0, 0
			MatState.target = nil
			lastPos = nil
		elseif MatState.usingRoute and MatState.pathGoal == target and MatState.path and #MatState.path > 0
			and MatFlatDistance(seat.Position, MatState.path[#MatState.path]) <= 40 then
			MatState.arrived = { name = MatState.island, pos = seat.Position }
			MatReleaseKeys()
			seat.ThrottleFloat, seat.SteerFloat = 0, 0
			MatState.target = nil
			lastPos = nil
		else
			local now = os.clock()
			local aim = MatAim(seat.Position, target)
			if not lastPos then
				lastPos, lastCheck = seat.Position, now
			elseif now - lastCheck >= 3 then
				if MatFlatDistance(seat.Position, lastPos) < 8 then
					reverseUntil = now + 2 -- kẹt: lùi, bẻ lái rồi tính lại đường
					MatState.pathTick = 0
				end
				lastPos, lastCheck = seat.Position, now
			end
			local age = now - MatState.launchTick
			if age < 4 then -- mới xuất phát thì chưa tính là kẹt
				lastPos, lastCheck = seat.Position, now
			end
			-- chưa tính xong đường thì cứ chạy thẳng rời bến, không đứng chờ
			if not aim and not MatState.launchBlocked
				and MatFlatDistance(seat.Position, MatState.launchPos) < MAT_LAUNCH_DIST then
				aim = seat.Position + MatState.launchLook * 100
			end
			if not aim then
				MatReleaseKeys() -- đang tính đường
				seat.ThrottleFloat, seat.SteerFloat = 0, 0
				lastPos = nil
			elseif now < reverseUntil then
				MatKey(Enum.KeyCode.W, false)
				MatKey(Enum.KeyCode.A, false)
				MatKey(Enum.KeyCode.S, true)
				MatKey(Enum.KeyCode.D, true)
				seat.ThrottleFloat = -1
				seat.SteerFloat = 1
			else
				local look = seat.CFrame.LookVector
				look = Vector3.new(look.X, 0, look.Z)
				local dir = Vector3.new(aim.X - seat.Position.X, 0, aim.Z - seat.Position.Z)
				-- chưa ra khỏi bến thì giữ thẳng hướng ban đầu, không bẻ về đích
				local remain = MAT_LAUNCH_DIST - MatFlatDistance(seat.Position, MatState.launchPos)
				local launching = remain > 0 and not MatState.launchBlocked
				if launching then
					local straight = Vector3.new(MatState.launchLook.X, 0, MatState.launchLook.Z).Unit
					-- phía trước có cầu hay thuyền khác thì bỏ đi thẳng, né luôn
					local free = MatState.usingRoute or MatDodge(seat, straight, remain, 6) == straight
					if free then
						dir = straight
					else
						MatState.launchBlocked, launching = true, false
					end
				end
				if look.Magnitude > 0.01 then
					look, dir = look.Unit, dir.Unit
					-- vừa rời bến xong: góc cua được mở dần theo quãng đường, không bẻ gắt về đích
					local easing = not (launching or MatState.launchBlocked or MatState.usingRoute) and -remain < MAT_TURN_DIST
					if easing then
						local base = Vector3.new(MatState.launchLook.X, 0, MatState.launchLook.Z).Unit
						local angle = math.atan2(base:Cross(dir).Y, base:Dot(dir))
						local limit = math.rad(10 + math.max(-remain, 0) * 0.5)
						dir = CFrame.Angles(0, math.clamp(angle, -limit, limit), 0):VectorToWorldSpace(base)
					end
					local blocked = false
					if not (launching or MatState.usingRoute) then
						-- khúc cua rời bến dò xa và rộng hơn để thấy đá sớm, ra biển thì dò như thường
						local range = math.min(easing and MAT_TURN_SCAN or MAT_SCAN_DIST, MatFlatDistance(seat.Position, target))
						dir, blocked = MatDodge(seat, dir, range, easing and MAT_HALF_WIDTH + 6 or nil)
					end
					local side = look:Cross(dir).Y -- dương: đích ở bên trái
					local ahead = look:Dot(dir)
					MatKey(Enum.KeyCode.S, false)
					-- góc lệch tới điểm đích (dương: bên trái), trừ trước phần thuyền còn trôi theo đà quay
					local err = math.atan2(side, ahead)
					local predicted = err - seat.AssemblyAngularVelocity.Y * MAT_STEER_LEAD
					-- lệch quá 14 độ mới bẻ lái, đã bẻ thì giữ tới khi còn 5 độ
					local left = predicted > math.rad(MatState.keys[Enum.KeyCode.A] and 5 or 14)
					local right = predicted < -math.rad(MatState.keys[Enum.KeyCode.D] and 5 or 14)
					MatKey(Enum.KeyCode.A, left)
					MatKey(Enum.KeyCode.D, right)
					-- đang lệch hướng nhiều hoặc sắp đụng thì giảm ga, thuyền nhanh mới ôm cua được
					local turning = ahead < 0.75 or blocked or easing
					local pulse = os.clock() % 0.6 < 0.25
					-- chạy ngay, ga tăng dần trong giây đầu
					local ramp = math.clamp(0.6 + age * 0.4, 0.6, 1)
					MatKey(Enum.KeyCode.W, not turning or pulse)
					seat.ThrottleFloat = (turning and 0.4 or 1) * ramp
					seat.SteerFloat = (MatState.keys[Enum.KeyCode.A] and -1) or (MatState.keys[Enum.KeyCode.D] and 1) or 0
				end
			end
		end
	end
end)

-- Tự gọi thuyền và ngồi vào ghế lái
function MatMySeat()
	local root = workspace:FindFirstChild("Boat")
	local boat = root and root:FindFirstChild("Boat_" .. LocalPlayer.UserId, true)
	return boat and boat:FindFirstChildWhichIsA("VehicleSeat", true)
end

-- tốc độ lấy từ module thông tin thuyền (Info.Boats); không có thì trả 0
function MatBoatStats(boatName)
	local folder = Info and Info:FindFirstChild("Boats")
	for _, mod in ipairs(folder and folder:GetChildren() or {}) do
		local ok, data = pcall(require, mod)
		if ok and type(data) == "table" and data.Name == boatName then
			local speed = 0
			local function scan(t, depth)
				for k, v in pairs(t) do
					if type(v) == "number" and string.find(string.lower(tostring(k)), "speed", 1, true)
						and not string.find(string.lower(tostring(k)), "turn", 1, true) then
						speed = math.max(speed, v)
					elseif type(v) == "table" and depth < 2 then
						scan(v, depth + 1)
					end
				end
			end
			scan(data, 0)
			return speed, tonumber(data.Price) or 0
		end
	end
	return 0, 0
end

-- chọn thuyền nhanh nhất đã mua (bằng tốc độ thì lấy thuyền đắt hơn)
function MatOwnedBoat()
	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	local boats = pData and pData:FindFirstChild("Boats")
	if not boats then
		return nil
	end
	local best, bestSpeed, bestPrice = nil, -1, -math.huge
	for _, b in ipairs(boats:GetChildren()) do
		if b.Value == true then
			local speed, price = MatBoatStats(b.Name)
			if speed > bestSpeed or (speed == bestSpeed and price > bestPrice) then
				best, bestSpeed, bestPrice = b.Name, speed, price
			end
		end
	end
	return best, bestSpeed
end

function MatNearestBoatNPC(pos)
	local folder = workspace:FindFirstChild("NPC")
	folder = folder and folder:FindFirstChild("SpawnBoat")
	local best, bestDist = nil, math.huge
	for _, npc in ipairs(folder and folder:GetChildren() or {}) do
		local d = MatFlatDistance(npc:GetPivot().Position, pos)
		if d < bestDist then
			best, bestDist = npc, d
		end
	end
	return best, bestDist
end

-- Đi bộ tới vị trí (tìm đường, không dịch chuyển)
function MatWalk(char, pos, radius, timeout)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp) then
		return false
	end
	local points = {}
	pcall(function()
		local path = game:GetService("PathfindingService"):CreatePath({ AgentCanJump = true })
		path:ComputeAsync(hrp.Position, pos)
		if path.Status == Enum.PathStatus.Success then
			points = path:GetWaypoints()
		end
	end)
	table.insert(points, { Position = pos })
	local start = os.clock()
	for _, wp in ipairs(points) do
		local wpStart = os.clock()
		while MatFlatDistance(hrp.Position, wp.Position) > 4 and os.clock() - wpStart < 6 do
			if not Config.AutoFarmMaterialBait or os.clock() - start > timeout then
				return false
			end
			if MatFlatDistance(hrp.Position, pos) <= radius then
				return true
			end
			if hum.SeatPart then
				return false
			end
			if wp.Action == Enum.PathWaypointAction.Jump then
				hum.Jump = true
			end
			hum:MoveTo(wp.Position)
			task.wait(0.15)
		end
	end
	return MatFlatDistance(hrp.Position, pos) <= radius
end

function MatBoardBoat(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local seat = MatMySeat()
	if not (hum and hrp and seat) or (seat.Position - hrp.Position).Magnitude > 250 then
		return false
	end
	-- đặt thẳng vào ghế lái, không đi bộ hay nhảy từ đuôi thuyền lên
	local start = os.clock()
	while os.clock() - start < 8 and Config.AutoFarmMaterialBait and hum.SeatPart ~= seat do
		if hum.SeatPart then -- đang dính ghế khác thì đứng dậy trước
			hum.Sit = false
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			task.wait(0.3)
		end
		hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0)
		hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		pcall(function()
			seat:Sit(hum)
		end)
		task.wait(0.5)
	end
	return hum.SeatPart == seat
end

-- tới đảo: nhảy khỏi ghế, ra mũi thuyền và quay mặt ra trước để câu
function MatGoToBow(char, seat)
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not (hum and hrp) then
		return
	end
	seat.ThrottleFloat, seat.SteerFloat = 0, 0
	MatReleaseKeys()
	local boat = seat:FindFirstAncestor("Boat_" .. LocalPlayer.UserId) or seat:FindFirstAncestorOfClass("Model")
	local look = seat.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z).Unit
	hum.Sit = false
	hum:ChangeState(Enum.HumanoidStateType.Jumping)
	task.wait(0.5) -- chờ rời ghế và thuyền dừng hẳn
	if not boat then
		return
	end
	local cf, size = boat:GetBoundingBox()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { boat }
	params.RespectCanCollide = true -- bỏ qua đồ trang trí không đứng được
	-- tìm sàn thuyền từ mũi lùi dần vào trong
	local dist = math.max(size.X, size.Z) / 2 - 2
	local spot = nil
	while dist > 0 and not spot do
		local from = Vector3.new(cf.Position.X, cf.Position.Y + size.Y / 2 + 2, cf.Position.Z) + look * dist
		local hit = workspace:Raycast(from, Vector3.new(0, -(size.Y + 4), 0), params)
		-- không chọn chỗ là ghế, kẻo đứng vào lại bị ngồi dính
		if hit and not (hit.Instance:IsA("Seat") or hit.Instance:IsA("VehicleSeat"))
			and hit.Position.Y <= seat.Position.Y + 12 then
			spot = hit.Position + Vector3.new(0, 3, 0)
		end
		dist = dist - 1.5
	end
	spot = spot or (seat.Position + look * 4 + Vector3.new(0, 4, 0))
	hrp.CFrame = CFrame.lookAt(spot, spot + look)
	task.wait(0.4)
	if hum.SeatPart then -- lỡ bị ghế hút lại thì đứng dậy và ra mũi lần nữa
		hum.Sit = false
		hum:ChangeState(Enum.HumanoidStateType.Jumping)
		task.wait(0.3)
		hrp.CFrame = CFrame.lookAt(spot, spot + look)
	end
end

-- teleport cả thuyền (đang ngồi ghế lái) tới đảo, chọn chỗ không đè lên đảo hay cầu
function MatTeleportBoat(seat, targetCF)
	local boat = seat:FindFirstAncestor("Boat_" .. LocalPlayer.UserId)
	if not (boat and boat:IsA("Model")) then
		boat = seat:FindFirstAncestorOfClass("Model")
	end
	if not boat then
		return false
	end
	pcall(function() -- tải bản đồ quanh đảo trước để dò được vật cản
		LocalPlayer:RequestStreamAroundAsync(targetCF.Position, 3)
	end)
	local boxCF, size = boat:GetBoundingBox()
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { boat, LocalPlayer.Character }
	params.RespectCanCollide = true
	local lift = boxCF.Position.Y - seat.Position.Y + 3
	local spot = nil
	for _, radius in ipairs({ 0, 30, 60, 90, 110 }) do
		for angle = 0, 315, 45 do
			local pos = targetCF.Position + CFrame.Angles(0, math.rad(angle), 0).LookVector * radius
			local center = Vector3.new(pos.X, seat.Position.Y + lift, pos.Z)
			local side = math.max(size.X, size.Z)
			if #workspace:GetPartBoundsInBox(CFrame.new(center), Vector3.new(side, size.Y, side), params) == 0 then
				spot = Vector3.new(pos.X, seat.Position.Y, pos.Z)
				break
			end
		end
		if spot then
			break
		end
	end
	if not spot then
		MatNotify("Quanh đảo không có chỗ trống để đặt thuyền")
		return false
	end
	local _, yaw = targetCF:ToOrientation()
	local wanted = CFrame.new(spot) * CFrame.Angles(0, yaw, 0)
	boat:PivotTo(wanted * seat.CFrame:ToObjectSpace(boat:GetPivot()))
	for _, part in ipairs(boat:GetDescendants()) do
		if part:IsA("BasePart") then
			part.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			part.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end
	end
	task.wait(1) -- chờ server nhận vị trí mới
	return true
end

function MatGetBoat(char)
	if MatState.busy or os.clock() - (MatState.boatTick or 0) < 8 then
		return
	end
	MatState.busy = true
	local ok, err = pcall(function()
		-- chỉ dùng lại thuyền đang có nếu chính script đã gọi đúng thuyền nhanh nhất
		if MatState.spawned and MatState.spawned == MatOwnedBoat() and MatBoardBoat(char) then
			return
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local boatName = MatOwnedBoat()
		local npc, dist = MatNearestBoatNPC(hrp.Position)
		if not (boatName and npc) then
			MatNotify("Không tìm thấy thuyền đã mua hoặc NPC gọi thuyền")
			return
		end
		-- mỗi đảo có 1 Chu Xin: tới NPC của đảo đang đứng rồi mới gọi
		if dist > 12 then
			local h = char:FindFirstChildOfClass("Humanoid")
			if h and h.SeatPart then -- đứng dậy trước khi tele, tránh kéo theo ghế
				h.Sit = false
				h:ChangeState(Enum.HumanoidStateType.Jumping)
				task.wait(0.3)
			end
			-- tele thẳng tới Chu Xin, đứng cách 5 studs trước mặt
			hrp.CFrame = npc:GetPivot() * CFrame.new(0, 2, -5)
			task.wait(0.6) -- chờ server nhận vị trí mới
			dist = MatFlatDistance(npc:GetPivot().Position, hrp.Position)
		end
		local location = nil
		local conn = Events.VisibleUI.OnClientEvent:Connect(function(ui, loc)
			if ui == "BoatShop" then
				location = loc
			end
		end)
		ChooseDialogueOption:FireServer("SpawnBoat", 1, "BoatShop", { npc })
		local start = os.clock()
		while not location and os.clock() - start < 3 do
			task.wait(0.1)
		end
		conn:Disconnect()
		if not location then
			MatNotify("NPC không mở shop (cách " .. math.floor(dist) .. " studs), hãy lại gần NPC gọi thuyền")
			return
		end
		ReplicatedStorage.Remotes.BoatShop.Spawn:FireServer(boatName, location)
		MatState.spawned = boatName
		MatNotify("Đã gọi thuyền nhanh nhất: " .. boatName)
		task.wait(0.3)
		pcall(function()
			local menu = LocalPlayer.PlayerGui.MainGui.Menu
			menu.BoatShop.Visible = false
			menu.Black.Visible = false
		end)
		task.wait(1.5)
		if not MatBoardBoat(char) then
			MatNotify("Đã gọi thuyền, hãy tự ngồi vào ghế lái")
		end
	end)
	if not ok then
		warn("[StarIce] gọi thuyền lỗi:", err)
	end
	MatState.boatTick = os.clock()
	MatState.busy = false
end

function StepAutoFarmMaterialBait(char)
	MatState.target = nil
	if not Config.AutoFarmMaterialBait or IsCheckingSacredBeast or IsBuyingSecretRod then
		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end
	if BossState.IsPriorityActive(char) then
		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end
	local c = char or cachedChar or LocalPlayer.Character
	local hrp = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
	if not hrp then
		isMaterialFarmCastingAllowed = false
		return
	end
	local selectedBait = Config.SelectedMaterialBait or "Rainbow Bait"
	local recipe = BAIT_RECIPES[selectedBait]
	if not recipe or #recipe == 0 then
		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end

	-- đủ nguyên liệu thì chế 1 lượt 10 mồi
	local counts, lowest = {}, math.huge
	for _, item in ipairs(recipe) do
		counts[item.name] = GetMaterialFishCount(item.name)
		lowest = math.min(lowest, counts[item.name])
	end
	if MatState.pendingNeed then
		if os.clock() - MatState.craftTick < 4 then
			return -- chờ server trừ nguyên liệu
		end
		if lowest >= MatState.pendingNeed then
			MatState.extra = MatState.extra + MAT_BATCH
			MatState.crafting = false
			MatNotify("Chế mồi chưa được (thiếu nguyên liệu/tiền?), farm thêm")
		else
			MatState.extra = 0
			if (tonumber(Config.MaterialBaitTarget) or 0) > 0 then
				Config.MaterialBaitMade = (tonumber(Config.MaterialBaitMade) or 0) + (MatState.batch or MAT_BATCH)
			end
			SaveConfig()
		end
		MatState.pendingNeed = nil
	end
	-- đủ số mồi đã ghi thì tự tắt
	local goal = tonumber(Config.MaterialBaitTarget) or 0
	local batch = MAT_BATCH
	local gather = MAT_UNLIMITED_GATHER -- số con mỗi loại cần gom trước khi chế
	if goal > 0 then
		local left = goal - (tonumber(Config.MaterialBaitMade) or 0)
		if left <= 0 then
			Config.MaterialBaitMade = 0 -- xong một đợt, lần bật sau đếm lại từ đầu
			isMaterialFarmCastingAllowed = false
			currentMaterialTargets = {}
			Config.AutoFarmMaterialBait = false
			pcall(function()
				MatState.toggle:SetValue(false)
			end)
			SaveConfig()
			lastMatNotifyTick = 0
			MatNotify("Đã farm đủ " .. goal .. " " .. selectedBait)
			return
		end
		batch = math.min(MAT_BATCH, left)
		gather = left
	end
	-- gom đủ hết một lần rồi mới chế dần, mỗi lượt 10 mồi
	local need = gather + MatState.extra
	if lowest >= need then
		MatState.crafting = true
	elseif lowest < batch then
		MatState.crafting = false
	end
	if MatState.crafting then
		isMaterialFarmCastingAllowed = false
		MatState.pendingNeed = lowest
		MatState.batch = batch
		MatState.craftTick = os.clock()
		pcall(function()
			CraftBaitEvent:FireServer(selectedBait, batch)
		end)
		return
	end

	local curWeather = string.lower(tostring(workspace:GetAttribute("Weather") or ""))
	local availableList = {}
	for _, item in ipairs(recipe) do
		local req = MAT_WEATHER_REQUIRED[item.name]
		if counts[item.name] < need and (not req or IsWeatherMatching(curWeather, req.weathers)) then
			table.insert(availableList, item)
		end
	end

	-- đang câu dở cá nào / đảo nào thì làm cho xong (trừ khi hết đúng thời tiết)
	local keep = nil
	for _, item in ipairs(availableList) do
		if item.name == MatState.lockName then
			keep = item
			break
		elseif not keep and GetMaterialTargetIsland(item.name) == MatState.lockIsland then
			keep = item
		end
	end

	-- cá thời tiết câu dở: hết thời tiết thì hop đúng thời tiết đó, quay lại đảo câu cho xong
	local pending = nil
	for _, item in ipairs(recipe) do
		if item.name == Config.MaterialLockFish and MAT_WEATHER_REQUIRED[item.name] and counts[item.name] < need then
			pending = item
			break
		end
	end
	local pendingWaiting = false
	if pending then
		if table.find(availableList, pending) then
			keep = pending
		else
			pendingWaiting = true
		end
	end

	-- nguyên liệu cần thời tiết khác đang thiếu thì tự hop sang server đúng thời tiết
	if curWeather ~= "" then
		local needItem, needCount = nil, math.huge
		for _, item in ipairs(recipe) do
			local req = MAT_WEATHER_REQUIRED[item.name]
			if req and not IsWeatherMatching(curWeather, req.weathers) then
				local cnt = counts[item.name]
				if cnt < need and cnt < needCount then
					needItem, needCount = item, cnt
				end
			end
		end
		lastMatHopTick = lastMatHopTick or os.clock() -- mới vào thì đợi 30 giây
		-- còn câu được cá cần thời tiết ở server này thì ở lại, hết thì hop dù còn thiếu cá thường
		local hasWeatherFish = false
		for _, item in ipairs(availableList) do
			if MAT_WEATHER_REQUIRED[item.name] then
				hasWeatherFish = true
				break
			end
		end
		if pendingWaiting then
			needItem = pending
		end
		if needItem and (pendingWaiting or (not keep and not hasWeatherFish))
			and StarIceHopWeather and os.clock() - lastMatHopTick >= 30 then
			lastMatHopTick = os.clock()
			task.spawn(StarIceHopWeather, MAT_WEATHER_REQUIRED[needItem.name].label)
		end
	end

	if #availableList == 0 then
		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		if c:GetAttribute("Fishing") then
			pcall(function()
				FishingEvent:FireServer(hrp.CFrame)
			end)
		end
		local now = os.clock()
		if now - lastMatNotifyTick >= 6 then
			lastMatNotifyTick = now
			pcall(function()
				Fluent:Notify({
					Title = "Material Bait",
					Content = selectedBait .. " waiting for weather...",
					Duration = 3,
				})
			end)
		end
		return
	end

	local targetFish = nil
	local minCount = math.huge
	local itemCounts = {}
	for i, item in ipairs(availableList) do
		local cnt = GetMaterialFishCount(item.name)
		itemCounts[i] = cnt
		if cnt < minCount then
			minCount = cnt
			targetFish = item
		end
	end
	if not targetFish then
		isMaterialFarmCastingAllowed = false
		currentMaterialTargets = {}
		return
	end

	-- ở lại đảo đang đứng cho đến khi đủ số, đỡ phải đi lại
	for _, item in ipairs(availableList) do
		local cf = IslandFarmPositions[GetMaterialTargetIsland(item.name)]
			or GetIslandFarmCFrame(GetMaterialTargetIsland(item.name))
		if cf and MatAtIsland(GetMaterialTargetIsland(item.name), hrp.Position, cf) then
			targetFish = item
			minCount = GetMaterialFishCount(item.name)
			break
		end
	end
	if keep then
		targetFish = keep
		minCount = GetMaterialFishCount(keep.name)
	end
	local islandName = GetMaterialTargetIsland(targetFish.name)
	MatState.lockName, MatState.lockIsland = targetFish.name, islandName
	if not pendingWaiting then
		local lockFish = MAT_WEATHER_REQUIRED[targetFish.name] and targetFish.name or ""
		if Config.MaterialLockFish ~= lockFish then
			Config.MaterialLockFish = lockFish
			SaveConfig()
		end
	end

	local matTargets = {}
	for i, item in ipairs(availableList) do
		if GetMaterialTargetIsland(item.name) == islandName then
			table.insert(matTargets, string.lower(item.name))
		end
	end
	if #matTargets == 0 and targetFish then
		table.insert(matTargets, string.lower(targetFish.name))
	end
	currentMaterialTargets = matTargets

	local targetCF = IslandFarmPositions[islandName] or GetIslandFarmCFrame(islandName)
	if targetCF then
		-- teleport thẳng nhân vật tới chỗ câu của đảo, không gọi hay lái thuyền
		if MatFlatDistance(hrp.Position, targetCF.Position) > 10 then
			isMaterialFarmCastingAllowed = false
			if c:GetAttribute("Fishing") then
				pcall(function()
					FishingEvent:FireServer(hrp.CFrame)
				end)
			end
			local hum = c:FindFirstChildOfClass("Humanoid")
			if hum and hum.SeatPart then -- đang ngồi thì đứng dậy trước
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				task.wait(0.3)
			end
			hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			hrp.CFrame = targetCF
			BossState.lastIslandTeleportTick = os.clock()
			MatNotify("Đã teleport tới " .. islandName)
		else
			isMaterialFarmCastingAllowed = true
		end
	else
		isMaterialFarmCastingAllowed = false
	end
end

if cachedChar then
	task.spawn(function()
		StepAutoTPPos(cachedChar)
	end)
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
	cachedChar = newChar
	cachedHum = newChar:WaitForChild("Humanoid", 5)
	cachedHrp = newChar:WaitForChild("HumanoidRootPart", 5)
	cachedSkillsFolder = newChar:WaitForChild("Skills", 5)
	cachedStatsFolder = newChar:WaitForChild("Stats", 5)
	BossState.inFight = false
	BossState.activeTarget = nil
	BossState.pendingTarget = nil
	BossState.pendingUntil = 0
	BossState.phase2SetupUntil = 0
	task.wait(0.3)
	StepAutoTPPos(newChar)
	if Config.FlyEnabled then
		startFly()
	end
end)

minigameOpenTick = 0
wasMinigameVisible = false

do
	local bp2 = Events:FindFirstChild("BossPhase2Setup")
	if bp2 and bp2:IsA("RemoteEvent") then
		bp2.OnClientEvent:Connect(function()
			BossState.phase2SetupUntil = os.clock() + 5
		end)
	end
end

function FindSkillNumberValue(char, key)
	local skillsFolder = cachedSkillsFolder or (char and char:FindFirstChild("Skills"))
	if not skillsFolder then
		return nil, nil
	end
	for _, s in ipairs(skillsFolder:GetChildren()) do
		if s:IsA("NumberValue") then
			local k = s:GetAttribute("Key") or s.Name
			if tostring(k) == key then
				return s, skillsFolder
			end
		end
	end
	return nil, skillsFolder
end

-- vòng chiêu gọi hàm này ~30 lần/giây, dò cả cây giao diện mỗi lần rất tốn: nhớ lại nút đã tìm
skillButtonHits, skillButtonMiss = {}, {}
function FindSkillButton(key)
	if not SkillBtnFrame then
		return nil
	end
	local direct = SkillBtnFrame:FindFirstChild(key)
	if direct then
		return direct
	end
	local hit = skillButtonHits[key]
	if hit and hit[1].Parent == SkillBtnFrame then
		local btn, lbl = hit[1], hit[2]
		if lbl then
			if lbl:IsDescendantOf(btn) and lbl.Text == key then
				return btn
			end
		elseif tostring(btn:GetAttribute("Key") or "") == key then
			return btn
		end
	end
	if os.clock() < (skillButtonMiss[key] or 0) then
		return nil
	end
	for _, child in ipairs(SkillBtnFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			if tostring(child:GetAttribute("Key") or "") == key then
				skillButtonHits[key] = { child }
				return child
			end
			for _, desc in ipairs(child:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Name ~= "CD" and desc.Text == key then
					skillButtonHits[key] = { child, desc }
					return child
				end
			end
		end
	end
	skillButtonMiss[key] = os.clock() + 0.1
	return nil
end

function IsGameAllowingSkill(char)
	if not FishingGui or not FishingGui.Visible then
		wasMinigameVisible = false
		return false
	end

	if not wasMinigameVisible then
		wasMinigameVisible = true
		minigameOpenTick = os.clock()
	end

	if (RhythmGui and RhythmGui.Visible) or (BossFightBar and BossFightBar.Visible) then
		return false
	end

	if char:GetAttribute("Phase2") == true then
		BossState.phase2SetupUntil = 0
		return false
	end

	if BossState.phase2SetupUntil > 0 and os.clock() < BossState.phase2SetupUntil then
		return false
	end

	if char:GetAttribute("SkillLocked") or char:GetAttribute("Confused") then
		return false
	end

	local stats = cachedStatsFolder or char:FindFirstChild("Stats")
	if stats and stats:FindFirstChild("Stun") and stats.Stun.Value == true then
		return false
	end

	local fishId = LocalPlayer:GetAttribute("FishID")
	local fishObj = (fishId and FishesFolder) and FishesFolder:FindFirstChild(tostring(fishId)) or nil
	if fishObj then
		local readyVal = fishObj:FindFirstChild("Ready")
		if readyVal then
			if readyVal.Value ~= true then
				return false
			end
		elseif os.clock() - minigameOpenTick < 3.1 then
			return false
		end
		if fishObj:GetAttribute("FinalPhase") == true or fishObj:GetAttribute("PreFinalPhase") == true then
			return false
		end
	elseif os.clock() - minigameOpenTick < 3.1 then
		return false
	end

	local skillsFolder = cachedSkillsFolder or char:FindFirstChild("Skills")
	if skillsFolder then
		for _, s in ipairs(skillsFolder:GetChildren()) do
			if s:IsA("NumberValue") and (s:GetAttribute("UsingSkill") or 0) > 0 then
				return false
			end
		end
	end

	return true
end

function IsSkillSlotAvailable(char, key)
	if PlayerData then
		local rodVal = PlayerData:FindFirstChild("FishingRod")
		local rodInv = PlayerData:FindFirstChild("FishingRodInventory")
		local rf = (rodVal and rodVal.Value ~= "" and rodInv) and rodInv:FindFirstChild(rodVal.Value) or nil
		local skFolder = rf and rf:FindFirstChild("Skill")
		local skVal = skFolder and skFolder:FindFirstChild(key)
		if skVal and skVal:IsA("StringValue") then
			return skVal.Value ~= ""
		end
	end
	local btn = FindSkillButton(key)
	if btn then
		return btn.Visible == true
	end
	local s = FindSkillNumberValue(char, key)
	return s ~= nil
end

function IsSkillOnCooldown(char, key)
	local btn = FindSkillButton(key)
	if btn then
		local cd = btn:FindFirstChild("CD")
		if cd and cd.Visible then
			local txt = cd.Text or ""
			local num = tonumber(string.match(txt, "%d+%.?%d*"))
			if num and num > 0 then
				return true
			end
		end
	end
	local s = FindSkillNumberValue(char, key)
	if s and (s.Value > 0 or (s:GetAttribute("UsingSkill") or 0) > 0) then
		return true
	end
	return false
end

function IsSkillConfirmedUsed(char, key)
	return IsSkillOnCooldown(char, key)
end

function IsSkillKeyReady(char, key)
	if not IsSkillSlotAvailable(char, key) then
		return false
	end

	if IsSkillOnCooldown(char, key) then
		return false
	end

	local btn = FindSkillButton(key)
	if btn then
		if not btn.Visible then
			return false
		end
		local lock = btn:FindFirstChild("Lock")
		if lock and lock.Visible then
			return false
		end
	end

	local s, skillsFolder = FindSkillNumberValue(char, key)
	if s then
		return true
	end

	if skillsFolder and #skillsFolder:GetChildren() > 0 then
		return false
	end

	return btn ~= nil and btn.Visible == true
end

function TriggerGuiButton(btn)
	if not btn then
		return false
	end
	if not btn:IsA("GuiButton") then
		btn = btn:FindFirstChildWhichIsA("GuiButton", true)
			or (btn.Parent and btn.Parent:IsA("GuiButton") and btn.Parent)
			or nil
		if not btn then
			return false
		end
	end
	local triggered = false
	local sigNames = { "MouseButton1Click", "Activated", "MouseButton1Down", "MouseButton1Up" }
	if getconnections then
		for _, sName in ipairs(sigNames) do
			local okSig, sig = pcall(function()
				return btn[sName]
			end)
			if okSig and sig then
				pcall(function()
					for _, conn in pairs(getconnections(sig)) do
						if conn.Function then
							task.spawn(conn.Function)
							triggered = true
						elseif conn.Fire then
							conn:Fire()
							triggered = true
						end
					end
				end)
			end
		end
	end
	if firesignal then
		for _, sName in ipairs(sigNames) do
			pcall(function()
				firesignal(btn[sName])
				triggered = true
			end)
		end
	end
	return triggered
end

do
UltraMiniGame = MainGui and MainGui:FindFirstChild("UltraMiniGame")
rhythmLanes = { "A", "S", "D" }
rhythmKeyMap = {
	A = Enum.KeyCode.A,
	S = Enum.KeyCode.S,
	D = Enum.KeyCode.D,
}
lastRhythmLaneHit = { A = 0, S = 0, D = 0 }
lastRhythmScan = 0
lastPhase2HitTick = 0
phase2BarHistory = {}
CENTER_BAR_POS = UDim2.new(0.5, 0, 0.5, 0)
isLockingBar = false
barPosConn = nil
boundBar = nil

function LockFishingBar()
	if isLockingBar then
		return
	end
	if not FishingGui or not FishingGui.Visible or not FishingBar then
		return
	end
	if
		not (
			Config.AutoLockBar
			or Config.AutoCast
			or Config.AutoMiniGame
			or Config.AutoBoss
			or Config.AutoSecretBoss
			or Config.AutoVajra
			or Config.AutoFarmIsland
		)
	then
		return
	end
	isLockingBar = true
	local char = cachedChar
	if char and (tonumber(char:GetAttribute("GuildPower")) or 0) < 99999999 then
		pcall(function()
			char:SetAttribute("GuildPower", 99999999)
			local stats = cachedStatsFolder or char:FindFirstChild("Stats")
			local rp = stats and stats:FindFirstChild("RodPower")
			if rp then
				local orig = rp.Value
				rp.Value = orig + 1
				rp.Value = orig
			end
		end)
	end
	if FishingBar.Position == CENTER_BAR_POS then -- đã ở giữa thì không đặt lại mỗi khung hình
		isLockingBar = false
		return
	end
	pcall(function()
		FishingBar:TweenPosition(CENTER_BAR_POS, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0, true)
		FishingBar.Position = CENTER_BAR_POS
	end)
	isLockingBar = false
end

function BindFishingBarLock()
	if FishingBar and FishingBar ~= boundBar then
		if barPosConn then
			pcall(function()
				barPosConn:Disconnect()
			end)
			barPosConn = nil
		end
		boundBar = FishingBar
		barPosConn = FishingBar:GetPropertyChangedSignal("Position"):Connect(function()
			if not isLockingBar and FishingBar.Position.X.Scale ~= 0.5 then
				LockFishingBar()
			end
		end)
	end
end

BindFishingBarLock()

getupval = (debug and debug.getupvalue) or getupvalue

-- đọc hàm bấm của thanh boss; trả về: đúng kiểu, đúng thanh đang hiện, đến lúc bấm
function ReadPhase2Click(fn, now, hbW, hbLeft, hitDelay)
	local u12 = getupval(fn, 1)
	local u14 = getupval(fn, 2)
	local u27 = getupval(fn, 3)
	local u26 = getupval(fn, 4)
	local u1 = getupval(fn, 5)
	local u25 = getupval(fn, 6)
	local u23 = getupval(fn, 7)
	local u2 = getupval(fn, 8)
	local u15 = getupval(fn, 9)
	if not (u12 == true
		and type(u14) == "number"
		and type(u27) == "number"
		and type(u26) == "number"
		and type(u1) == "number"
		and type(u25) == "number"
		and type(u23) == "number"
		and type(u2) == "number"
		and type(u15) == "number") then
		return false, false, false
	end
	if math.abs(u2 - hbW) >= 0.005 or math.abs(u15 - hbLeft) >= 0.005 then
		return true, false, false
	end
	local click = false
	if (now - u14 >= hitDelay or u14 == 0) and now - lastPhase2HitTick >= hitDelay then
		local v91 = (now - 0.025 - u27) % u26 * u1
		if u25 < v91 then
			v91 = u25 * 2 - v91
		end
		local v92 = u23 + v91
		local v93 = u2 * 0.3
		click = v92 >= (u15 - v93 * 0.8) and v92 <= (u15 + u2 + v93 * 0.8)
	end
	return true, true, click
end

function StepPhase2MiniGame()
	if not BossFightBar or not BossFightBar.Visible then
		phase2ClickFn = nil
		if #phase2BarHistory > 0 then
			table.clear(phase2BarHistory)
		end
		return
	end

	local bar = BossFightBar:FindFirstChild("Bar")
	local hitbox = BossFightBar:FindFirstChild("Hitbox")
	if not bar or not hitbox then
		return
	end

	local barW = bar.Size.X.Scale
	local barCenter = bar.Position.X.Scale + barW * (0.5 - bar.AnchorPoint.X)
	local hbW = hitbox.Size.X.Scale
	local hbLeft = hitbox.Position.X.Scale - hbW * hitbox.AnchorPoint.X

	local now = os.clock()
	table.insert(phase2BarHistory, { t = now, x = barCenter })
	while #phase2BarHistory > 1 and (now - phase2BarHistory[1].t) > 0.15 do
		table.remove(phase2BarHistory, 1)
	end

	local hitDelay = (tonumber(Config.BossHitDelay) or 15) / 1000
	if hitDelay < 0.005 then
		hitDelay = 0.005
	end

	local handledViaUpval = false
	local onClickFn = nil

	if getconnections and getupval and MobileFishingBtn then
		pcall(function()
			local function try(fn)
				onClickFn = fn
				local matched, handled, click = ReadPhase2Click(fn, now, hbW, hbLeft, hitDelay)
				if handled then
					handledViaUpval, phase2ClickFn = true, fn
					if click then
						lastPhase2HitTick = now
						fn(false)
					end
				end
				return matched
			end
			-- dùng lại hàm của khung hình trước; chỉ dò lại khi nó không còn khớp
			local cached = phase2ClickFn
			if cached then
				phase2ClickFn = nil
				try(cached)
				if handledViaUpval then
					return
				end
				onClickFn = nil
			end
			for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
				local fn = conn.Function and getupval(conn.Function, 1)
				if type(fn) == "function" and try(fn) then
					break
				end
			end
		end)
	end

	if handledViaUpval then
		return
	end

	if now - lastPhase2HitTick < hitDelay then
		return
	end

	local evalX = barCenter
	local pad = hbW * 0.2

	local badBox = BossFightBar:FindFirstChild("HitboxBad")
	if badBox and badBox.Visible then
		local badW = badBox.Size.X.Scale
		local badLeft = badBox.Position.X.Scale - badW * badBox.AnchorPoint.X
		if evalX >= (badLeft - 0.01) and evalX <= (badLeft + badW + 0.01) then
			return
		end
	end

	if evalX >= (hbLeft - pad) and evalX <= (hbLeft + hbW + pad) then
		lastPhase2HitTick = now
		local clicked = false
		if onClickFn then
			pcall(function()
				onClickFn(false)
				clicked = true
			end)
		end
		if not clicked and MobileFishingBtn then
			if getconnections then
				pcall(function()
					for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
						if conn.Function then
							task.spawn(conn.Function)
							clicked = true
						elseif conn.Fire then
							conn:Fire()
							clicked = true
						end
					end
				end)
			end
			if not clicked and firesignal then
				pcall(function()
					firesignal(MobileFishingBtn.MouseButton1Down)
					clicked = true
				end)
			end
		end
		if not clicked then
			pcall(function()
				VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
				task.delay(0.005, function()
					VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
				end)
			end)
		end
	end
end

function IsTrapNote(gui)
	if not gui or not gui:IsA("GuiObject") then
		return false
	end
	if gui:GetAttribute("Trap") == true or gui:GetAttribute("trap") == true or gui:GetAttribute("IsTrap") == true then
		return true
	end
	if string.find(string.lower(gui.Name), "trap", 1, true) then
		return true
	end
	local function isRed(c)
		return c and c.R > 0.65 and c.G < 0.45 and c.B < 0.45 and c.R > c.G * 1.8 and c.R > c.B * 1.8
	end
	if isRed(gui.BackgroundColor3) then
		return true
	end
	if (gui:IsA("ImageLabel") or gui:IsA("ImageButton")) and isRed(gui.ImageColor3) then
		return true
	end
	for _, desc in ipairs(gui:GetDescendants()) do
		if desc:IsA("GuiObject") then
			if isRed(desc.BackgroundColor3) then
				return true
			end
			if (desc:IsA("ImageLabel") or desc:IsA("ImageButton")) and isRed(desc.ImageColor3) then
				return true
			end
		end
	end
	return false
end

function StepRhythmMiniGame()
	if not RhythmGui or not RhythmGui.Visible then
		return
	end
	local now = os.clock()
	if now - lastRhythmScan < 0.025 then
		return
	end
	lastRhythmScan = now

	for _, lane in ipairs(rhythmLanes) do
		if now - (lastRhythmLaneHit[lane] or 0) >= 0.05 then
			local laneFrame = RhythmGui:FindFirstChild("Progression" .. lane)
			if laneFrame then
				local barFrame = laneFrame:FindFirstChild("BarFrame")
				local targetY = barFrame and barFrame.Position.Y.Scale or 0.85
				local closestNote = nil
				local closestDist = 999
				for _, child in ipairs(laneFrame:GetChildren()) do
					if child.Name == "Note_FX" and child:IsA("GuiObject") and child.Visible then
						local dist = math.abs(child.Position.Y.Scale - targetY)
						if dist < closestDist then
							closestDist = dist
							closestNote = child
						end
					end
				end
				if closestNote and not IsTrapNote(closestNote) and closestDist <= 0.18 then
					lastRhythmLaneHit[lane] = now
					local btn = laneFrame:FindFirstChild("Button")
					if btn then
						TriggerGuiButton(btn)
					end
					if closestNote.Parent ~= nil then
						local kc = rhythmKeyMap[lane]
						if kc then
							pcall(function()
								VirtualInputManager:SendKeyEvent(true, kc, false, game)
								task.delay(0.02, function()
									VirtualInputManager:SendKeyEvent(false, kc, false, game)
								end)
							end)
						end
					end
					if closestNote.Parent ~= nil and closestDist <= 0.1 and RhythmHitEvent then
						pcall(function()
							closestNote:Destroy()
							RhythmHitEvent:FireServer("hit")
						end)
					end
				end
			end
		end
	end
end

GuiService = game:GetService("GuiService")
getupvals = (debug and debug.getupvalues) or getupvalues
getgcFn = getgc or get_gc_objects
debugInfo = debug and debug.info
cachedTrialState = nil
cachedTrialInputFn = nil
fnTrialCameraStep = nil
fnTrialAlive = nil
fnTrialTimingClick = nil
fnTrialDoClick = nil
fnTrialCloseCircle = nil
fnTrialOnInput = nil
didScanTrialFuncs = false
lastTrialSessionScan = 0
lastGcTableScan = 0
funcScanFails, tableScanFails = 0, 0
ultraLastFrameT = 0
ultraFrameDt = 0.0167
exactTimingSpeed = 1.25
solvedT0 = nil
ultraTimingPrevT = 0
ultraTimingPrevX = -1
ultraTimingLastHit = 0
ultraTimingLastHb = -1
ultraBlockLastClick = 0
osuSeenAt = setmetatable({}, { __mode = "k" })
osuLastTry = setmetatable({}, { __mode = "k" })

task.spawn(function()
	local te = Events:FindFirstChild("TrialEvent") or Events:WaitForChild("TrialEvent")
	if te then
		te.OnClientEvent:Connect(function(kind, data)
			if kind == "Start" or kind == "Phase" then
				funcScanFails, tableScanFails = 0, 0
			end
			if kind == "Phase" and type(data) == "table" and data.Name == "Timing" then
				exactTimingSpeed = tonumber(data.BarSpeed) or 1.25
				solvedT0 = nil
				ultraTimingPrevT = 0
				ultraTimingPrevX = -1
			elseif kind == "Start" or kind == "End" or kind == "Over" then
				solvedT0 = nil
				ultraTimingPrevT = 0
				ultraTimingPrevX = -1
			end
		end)
	end
end)

function IsTrialStateTable(t)
	if type(t) ~= "table" then
		return false
	end
	local ok, valid = pcall(function()
		return not rawget(t, "Closed")
			and type(rawget(t, "Circles")) == "table"
			and type(rawget(t, "Hover")) == "table"
			and rawget(t, "BossName") ~= nil
	end)
	return ok and valid == true
end

function ExtractTrialStateFromFn(fn)
	if type(fn) ~= "function" then
		return nil
	end
	if getupvals then
		local ok, ups = pcall(getupvals, fn)
		if ok and type(ups) == "table" then
			for _, uv in pairs(ups) do
				if IsTrialStateTable(uv) then
					return uv
				end
			end
		end
	end
	if getupval then
		for i = 1, 10 do
			local ok, uv = pcall(getupval, fn, i)
			if ok and IsTrialStateTable(uv) then
				return uv
			end
		end
	end
	return nil
end

function ScanTrialBossFunctions()
	if not getgcFn or not debugInfo then
		return
	end
	local ok, list = pcall(getgcFn, false)
	if not ok or type(list) ~= "table" then
		return
	end
	for i = 1, #list do
		local v = list[i]
		if type(v) == "function" then
			local okInfo, src, name = pcall(debugInfo, v, "sn")
			if okInfo and type(src) == "string" and string.find(src, "TrialBoss", 1, true) then
				if name == "CameraStep" then
					fnTrialCameraStep = v
				elseif name == "Alive" then
					fnTrialAlive = v
				elseif name == "TimingClick" then
					fnTrialTimingClick = v
				elseif name == "DoClick" then
					fnTrialDoClick = v
				elseif name == "CloseCircle" then
					fnTrialCloseCircle = v
				elseif name == "OnInput" then
					fnTrialOnInput = v
				end
			end
		end
	end
	if fnTrialTimingClick or fnTrialCameraStep or fnTrialOnInput then
		didScanTrialFuncs = true
	end
end

function GetTrialBossSession(now)
	if IsTrialStateTable(cachedTrialState) then
		return cachedTrialState, cachedTrialInputFn
	end
	cachedTrialState = nil
	cachedTrialInputFn = nil
	if now - lastTrialSessionScan < 0.2 then
		return nil, nil
	end
	lastTrialSessionScan = now

	-- quét bộ nhớ (getgc) làm khựng hình: càng hụt càng giãn ra, sang lượt/pha mới thì quét nhanh lại
	if not didScanTrialFuncs and now - (lastTrialFuncScan or -10) >= math.clamp(1.5 * (funcScanFails - 1), 1.5, 12) then
		lastTrialFuncScan = now
		ScanTrialBossFunctions()
		funcScanFails += 1
	end

	if fnTrialCameraStep then
		cachedTrialState = ExtractTrialStateFromFn(fnTrialCameraStep)
	end
	if not cachedTrialState and fnTrialAlive then
		cachedTrialState = ExtractTrialStateFromFn(fnTrialAlive)
	end

	if not cachedTrialState and getconnections and (getupval or getupvals) then
		local okConns, inputConns = pcall(getconnections, UserInputService.InputBegan)
		if okConns and type(inputConns) == "table" then
			for _, conn in pairs(inputConns) do
				local okFn, fn = pcall(function()
					return conn.Function
				end)
				if okFn and type(fn) == "function" then
					local found = ExtractTrialStateFromFn(fn)
					if found then
						cachedTrialState = found
						cachedTrialInputFn = fn
						break
					end
				end
			end
		end
		if not cachedTrialState then
			local te = Events:FindFirstChild("TrialEvent")
			if te then
				local okTe, teConns = pcall(getconnections, te.OnClientEvent)
				if okTe and type(teConns) == "table" then
					for _, conn in pairs(teConns) do
						local okFn, fn = pcall(function()
							return conn.Function
						end)
						if okFn and type(fn) == "function" then
							local found = ExtractTrialStateFromFn(fn)
							if found then
								cachedTrialState = found
								break
							end
						end
					end
				end
			end
		end
	end

	if not cachedTrialState and getgcFn and (now - lastGcTableScan) >= math.clamp(3 * (tableScanFails - 1), 3, 15) then
		lastGcTableScan = now
		local okGc, gcList = pcall(getgcFn, true)
		if okGc and type(gcList) == "table" then
			for i = 1, #gcList do
				local v = gcList[i]
				if IsTrialStateTable(v) then
					cachedTrialState = v
					break
				end
				if type(v) == "function" and not didScanTrialFuncs and debugInfo then
					local okInfo, src, name = pcall(debugInfo, v, "sn")
					if okInfo and type(src) == "string" and string.find(src, "TrialBoss", 1, true) then
						if name == "TimingClick" then
							fnTrialTimingClick = v
						elseif name == "DoClick" then
							fnTrialDoClick = v
						elseif name == "CloseCircle" then
							fnTrialCloseCircle = v
						elseif name == "OnInput" then
							fnTrialOnInput = v
						elseif name == "CameraStep" then
							fnTrialCameraStep = v
						end
					end
				end
			end
			if fnTrialTimingClick or fnTrialOnInput then
				didScanTrialFuncs = true
			end
		end
		tableScanFails = cachedTrialState and 0 or tableScanFails + 1
	end

	return cachedTrialState, cachedTrialInputFn
end

function TriBarPosAt(t, t0, period, speed, travel, lo)
	local dist = ((t - t0) % period) * speed
	if travel < dist then
		dist = 2 * travel - dist
	end
	return lo + dist
end

function HasDirectTimingInvoke(trialState, inputFn)
	return (trialState ~= nil and (type(fnTrialTimingClick) == "function" or type(fnTrialOnInput) == "function"))
		or type(inputFn) == "function"
end

function FireTimingPress(trialState, inputFn)
	if trialState and type(fnTrialTimingClick) == "function" then
		local ok = pcall(fnTrialTimingClick, trialState, false)
		if ok then
			return true
		end
	end
	if trialState and type(fnTrialOnInput) == "function" then
		local ok = pcall(fnTrialOnInput, trialState, {
			UserInputType = Enum.UserInputType.MouseButton1,
			KeyCode = Enum.KeyCode.Unknown,
		}, false)
		if ok then
			return true
		end
	end
	if type(inputFn) == "function" then
		local ok = pcall(inputFn, {
			UserInputType = Enum.UserInputType.MouseButton1,
			KeyCode = Enum.KeyCode.Unknown,
		}, false)
		if ok then
			return true
		end
	end
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
		task.delay(0.01, function()
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
		end)
	end)
	return false
end

function FireBlockPress(trialState, inputFn)
	if trialState and type(fnTrialDoClick) == "function" then
		local ok = pcall(fnTrialDoClick, trialState)
		if ok then
			return true
		end
	end
	if trialState and type(fnTrialOnInput) == "function" then
		local ok = pcall(fnTrialOnInput, trialState, {
			UserInputType = Enum.UserInputType.MouseButton1,
			KeyCode = Enum.KeyCode.Unknown,
		}, false)
		if ok then
			return true
		end
	end
	if type(inputFn) == "function" then
		local ok = pcall(inputFn, {
			UserInputType = Enum.UserInputType.MouseButton1,
			KeyCode = Enum.KeyCode.Unknown,
		}, false)
		if ok then
			return true
		end
	end
	pcall(function()
		VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
		task.delay(0.01, function()
			VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
		end)
	end)
	return false
end

function ClickOsuButtonFallback(btn)
	if not btn then
		return
	end
	local ring = btn:FindFirstChild("Circle")
	TriggerGuiButton(btn)
	if ring and not ring.Visible then
		return
	end
	pcall(function()
		local insetY = (MainGui and MainGui.IgnoreGuiInset) and 0 or GuiService:GetGuiInset().Y
		local cx = math.floor(btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5)
		local cy = math.floor(btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5 + insetY)
		VirtualInputManager:SendMouseMoveEvent(cx, cy, game)
		VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
		task.delay(0.015, function()
			VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
		end)
	end)
end

function StepUltraMiniGame()
	if not Config.AutoMiniGame then
		return
	end
	if not UltraMiniGame or not UltraMiniGame.Parent then
		if not MainGui or not MainGui.Parent then
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			MainGui = pg and pg:FindFirstChild("MainGui")
		end
		UltraMiniGame = MainGui and MainGui:FindFirstChild("UltraMiniGame")
	end
	if not UltraMiniGame or not UltraMiniGame.Visible then
		ultraTimingPrevT = 0
		ultraTimingPrevX = -1
		solvedT0 = nil
		ultraLastFrameT = 0
		return
	end

	local now = os.clock()
	if ultraLastFrameT > 0 then
		local fdt = now - ultraLastFrameT
		if fdt >= 0.004 and fdt <= 0.1 then
			ultraFrameDt = ultraFrameDt * 0.75 + fdt * 0.25
		end
	end
	ultraLastFrameT = now

	local trialState, trialInputFn = GetTrialBossSession(now)

	local ultraBar = UltraMiniGame:FindFirstChild("BossFightBar")
	if ultraBar and ultraBar.Visible then
		local isDirect = HasDirectTimingInvoke(trialState, trialInputFn)
		if trialState and type(trialState.Timing) == "table" then
			local tm = trialState.Timing
			local hits = tonumber(tm.Hits) or 0
			local need = tonumber(tm.Need) or 10
			local lastClick = tonumber(tm.LastClick) or 0
			if hits < need and (now - lastClick) >= 0.04 and (now - ultraTimingLastHit) >= 0.07 then
				local period = tonumber(tm.Period) or 0
				local speed = tonumber(tm.Speed) or 0
				local travel = tonumber(tm.Travel) or 0
				local t0 = tonumber(tm.T0) or 0
				local lo = tonumber(tm.Lo) or 0
				local left = tonumber(tm.Left) or 0
				local hbw = tonumber(tm.HitboxW) or 0.11
				if period > 0 and speed > 0 then
					local evalClock = isDirect and (now - 0.025) or (now + ultraFrameDt - 0.025)
					local curX = TriBarPosAt(evalClock, t0, period, speed, travel, lo)
					local nextX = TriBarPosAt(evalClock + ultraFrameDt, t0, period, speed, travel, lo)
					local center = left + hbw * 0.5
					local distNow = math.abs(curX - center)
					local distNext = math.abs(nextX - center)
					if distNow <= (hbw * 0.46) and (distNow <= (hbw * 0.20) or distNow <= distNext) then
						ultraTimingLastHit = now
						FireTimingPress(trialState, trialInputFn)
					end
				end
			end
		else
			local doneHits = false
			local readyTime = UltraMiniGame:FindFirstChild("ReadyTime")
			local notifyLbl = readyTime and readyTime:FindFirstChild("Notify")
			if notifyLbl and readyTime.Visible then
				local a, b = string.match(tostring(notifyLbl.Text or ""), "^(%d+)%s*/%s*(%d+)$")
				if a and b and tonumber(a) >= tonumber(b) then
					doneHits = true
				end
			end
			if not doneHits then
				local bar = ultraBar:FindFirstChild("Bar")
				local hitbox = ultraBar:FindFirstChild("Hitbox")
				if bar and hitbox then
					local barW = bar.Size.X.Scale
					local barCenter = bar.Position.X.Scale + barW * (0.5 - bar.AnchorPoint.X)
					local hbW = hitbox.Size.X.Scale
					local hbLeft = hitbox.Position.X.Scale - hbW * hitbox.AnchorPoint.X
					local lo = barW * 0.5
					local hi = 1 - barW * 0.5
					local travel = math.max(hi - lo, 0.0001)
					local speed = exactTimingSpeed > 0 and exactTimingSpeed or 1.25
					local period = 2 * travel / speed
					local lead = 1 / 60

					if ultraTimingPrevT > 0 and math.abs(barCenter - ultraTimingPrevX) > 0.0003 and (now - ultraTimingPrevT) < 0.12 then
						local d = math.clamp(barCenter - lo, 0, travel)
						local t0A = (now + lead) - (d / speed)
						local t0B = (now + lead) - ((2 * travel - d) / speed)
						local predA = TriBarPosAt(ultraTimingPrevT + lead, t0A, period, speed, travel, lo)
						local predB = TriBarPosAt(ultraTimingPrevT + lead, t0B, period, speed, travel, lo)
						local errA = math.abs(predA - ultraTimingPrevX)
						local errB = math.abs(predB - ultraTimingPrevX)
						if math.min(errA, errB) < 0.025 then
							solvedT0 = (errA <= errB) and t0A or t0B
						end
					end
					if math.abs(barCenter - ultraTimingPrevX) > 0.0001 or ultraTimingPrevT == 0 then
						ultraTimingPrevT = now
						ultraTimingPrevX = barCenter
					end

					if solvedT0 then
						local evalClock = now + ultraFrameDt - 0.025
						local curX = TriBarPosAt(evalClock, solvedT0, period, speed, travel, lo)
						local nextX = TriBarPosAt(evalClock + ultraFrameDt, solvedT0, period, speed, travel, lo)
						local center = hbLeft + hbW * 0.5
						local distNow = math.abs(curX - center)
						local distNext = math.abs(nextX - center)
						local hbChanged = math.abs(hbLeft - ultraTimingLastHb) > 0.001
						local canClick = (hbChanged and (now - ultraTimingLastHit) >= 0.08)
							or ((now - ultraTimingLastHit) >= 0.25)
						if canClick and distNow <= (hbW * 0.44) and (distNow <= (hbW * 0.18) or distNow <= distNext) then
							ultraTimingLastHit = now
							ultraTimingLastHb = hbLeft
							FireTimingPress(nil, nil)
						end
					end
				end
			end
		end
	else
		ultraTimingPrevT = 0
		ultraTimingPrevX = -1
		solvedT0 = nil
	end

	local ultraClick = UltraMiniGame:FindFirstChild("UltraClick")
	local clickBtn = ultraClick and ultraClick:FindFirstChild("Button")
	if clickBtn and clickBtn.Visible then
		if trialState and type(trialState.Click) == "table" then
			local ck = trialState.Click
			local count = tonumber(ck.Count) or 0
			local need = tonumber(ck.Need) or 100
			local last = tonumber(ck.Last) or 0
			local cd = tonumber(ck.Cooldown) or 0.1
			local endAt = tonumber(ck.EndAt) or 0
			if count < need and now <= endAt then
				local remainTime = endAt - now
				local remainClicks = need - count
				local safeCd = (remainTime > remainClicks * (cd + 0.006) + 0.4) and (cd + 0.004) or cd
				if (now - last) >= safeCd and (now - ultraBlockLastClick) >= math.max(safeCd * 0.8, 0.02) then
					ultraBlockLastClick = now
					FireBlockPress(trialState, trialInputFn)
				end
			end
		else
			local chargeLbl = clickBtn:FindFirstChild("Charge")
			local chargeTxt = chargeLbl and tostring(chargeLbl.Text or "") or ""
			if chargeTxt ~= "100%" and (now - ultraBlockLastClick) >= 0.035 then
				ultraBlockLastClick = now
				FireBlockPress(nil, nil)
			end
		end
	end

	local osuFrame = UltraMiniGame:FindFirstChild("Osu")
	if trialState and type(trialState.Circles) == "table" then
		for _, c in pairs(trialState.Circles) do
			if type(c) == "table" and not c.Done and c.Button and c.Button.Parent then
				local born = tonumber(c.Born) or 0
				local life = tonumber(c.Life) or 0.8
				local waitNeeded = math.clamp(life * 0.28, 0.06, 0.18)
				if (now - born) >= waitNeeded and (now - (osuLastTry[c] or 0)) >= 0.06 then
					osuLastTry[c] = now
					if type(fnTrialCloseCircle) == "function" then
						pcall(fnTrialCloseCircle, trialState, c, true)
					end
					if not c.Done then
						TriggerGuiButton(c.Button)
					end
					if not c.Done and (fnTrialOnInput or trialInputFn) and not trialState.Timing and not trialState.Click then
						if type(trialState.Hover) == "table" then
							trialState.Hover[c] = true
						end
						local targetFn = fnTrialOnInput or trialInputFn
						pcall(targetFn, trialState, {
							UserInputType = Enum.UserInputType.Keyboard,
							KeyCode = Enum.KeyCode.E,
						}, false)
					end
					if not c.Done then
						ClickOsuButtonFallback(c.Button)
					end
				end
			end
		end
	elseif osuFrame then
		for _, child in ipairs(osuFrame:GetChildren()) do
			if child.Name == "TrialCircle" and child:IsA("GuiObject") and child.Visible then
				local ring = child:FindFirstChild("Circle")
				if not ring or ring.Visible then
					if not osuSeenAt[child] then
						osuSeenAt[child] = now
					end
					local ready = (ring and ring.Size.X.Scale <= 1.65) or ((now - osuSeenAt[child]) >= 0.12)
					if ready and (now - (osuLastTry[child] or 0)) >= 0.06 then
						osuLastTry[child] = now
						ClickOsuButtonFallback(child)
					end
				end
			end
		end
	end
end

	pcall(function()
		RunService:UnbindFromRenderStep("StarCrowUltraMiniGame")
	end)
	RunService:BindToRenderStep("StarCrowUltraMiniGame", Enum.RenderPriority.Camera.Value + 2, StepUltraMiniGame)

	local function StepFishingFrame(includeRhythm)
		if not FishingGui or not FishingGui.Visible then
			return
		end
		BindFishingBarLock()
		LockFishingBar()
		if Config.AutoMiniGame then
			StepPhase2MiniGame()
			if includeRhythm then
				StepRhythmMiniGame()
			end
		end
	end

	RunService.Heartbeat:Connect(function()
		StepFishingFrame(true)
	end)
end

function GetModelPart(obj)
	if not obj then
		return nil
	end
	if obj:IsA("BasePart") then
		return obj
	end
	if obj:IsA("Model") then
		return obj:FindFirstChild("HumanoidRootPart")
			or obj:FindFirstChild("Head")
			or obj.PrimaryPart
			or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return obj:FindFirstChildWhichIsA("BasePart", true)
end

function IsSecretBossEntity(obj)
	if not obj then
		return false
	end
	if obj:GetAttribute("Secret") == true or obj:GetAttribute("Rarity") == "Secret" then
		return true
	end
	local rawName = tostring(obj:GetAttribute("Name") or obj:GetAttribute("FishName") or obj.Name)
	local lowerName = string.lower(rawName)
	if
		string.find(lowerName, "secret")
		or string.find(lowerName, "long diaohai")
		or string.find(lowerName, "longdiaohai")
		or string.find(lowerName, "diaohai")
		or string.find(lowerName, "wuzhi")
	then
		return true
	end
	local inv = Info:FindFirstChild("Inventory")
	local mod = inv and inv:FindFirstChild(rawName)
	local data = GetModuleData(mod)
	if
		data
		and (
			data.Secret == true
			or data.Rarity == "Secret"
			or (data.Boss == true and (tonumber(data.Chance) or 100) <= 1)
		)
	then
		return true
	end
	return false
end

function FindBossTarget(wantSecret)
	local npcFolder = workspace:FindFirstChild("NPC")
	local bossFolder = npcFolder and npcFolder:FindFirstChild("Boss")

	if bossFolder then
		for _, boss in ipairs(bossFolder:GetChildren()) do
			local part = GetModelPart(boss)
			if part then
				local isSec = IsSecretBossEntity(boss)
				if wantSecret and isSec then
					return boss, part
				elseif not wantSecret and not isSec then
					return boss, part
				end
			end
		end
	end

	if not wantSecret then
		local wsBoss = workspace:FindFirstChild("Boss") or workspace:FindFirstChild("BossZone")
		if wsBoss then
			local part = GetModelPart(wsBoss)
			if part then
				return wsBoss, part
			end
		end
	end

	return nil, nil
end

BossFarmPositions = {
	Enzo = CFrame.new(-114.81, 9.28, 1356.67, 0.05, -0.00, -1.00, -0.00, 1.00, -0.00, 1.00, 0.00, 0.05),
	LongDiaoHai = CFrame.new(-2873.62, 32.17, 1337.38, -0.09, 0.00, -1.00, 0.00, 1.00, 0.00, 1.00, -0.00, -0.09),
}

function GetBossFarmCFrame(target)
	if target == true or target == "Long Diaohai" or target == "LongDiaoHai" then
		return BossFarmPositions.LongDiaoHai
	end
	return BossFarmPositions.Enzo
end

function FormatBossCooldown(sec)
	local total = math.max(1, math.ceil(tonumber(sec) or 0))
	if total >= 60 then
		return string.format("%dm %ds", math.floor(total / 60), total % 60)
	end
	return string.format("%ds", total)
end

function NotifyBossCooldown(bossName, remainingSec, targetUntil, force)
	if not Fluent or not Fluent.Notify then
		return
	end
	local lastUntil = BossState.lastNotifyUntil[bossName] or 0
	if not force and targetUntil <= lastUntil + 3 then
		return
	end
	BossState.lastNotifyUntil[bossName] = targetUntil
	pcall(function()
		Fluent:Notify({
			Title = "Boss Cooldown",
			Content = bossName .. " is on cooldown - " .. FormatBossCooldown(remainingSec),
			Duration = 2,
		})
	end)
end

function ParseBossCooldownSeconds(text)
	if not text or text == "" then
		return nil
	end
	local lower = string.lower(text)
	local m, s = string.match(lower, "(%d+)%s*:%s*(%d+)")
	if m and s then
		return (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
	end
	local hPart = string.match(lower, "(%d+)%s*h")
	local mPart = string.match(lower, "(%d+)%s*m")
	local sPart = string.match(lower, "(%d+%.?%d*)%s*s")
	if hPart or mPart or sPart then
		return (tonumber(hPart) or 0) * 3600 + (tonumber(mPart) or 0) * 60 + (tonumber(sPart) or 0)
	end
	local secOnly = string.match(lower, "(%d+%.?%d*)%s*sec")
	if secOnly then
		return tonumber(secOnly) or 0
	end
	return nil
end

function CheckBossCooldownText(text)
	if not text or text == "" then
		return
	end
	local lower = string.lower(text)
	local isEnzo = string.find(lower, "enzo", 1, true) ~= nil
	local isLong = (string.find(lower, "long diaohai", 1, true) ~= nil)
		or (string.find(lower, "longdiaohai", 1, true) ~= nil)
		or (string.find(lower, "diaohai", 1, true) ~= nil)
		or (string.find(lower, "diao hai", 1, true) ~= nil)
	local isWhiteTiger = (string.find(lower, "white tiger", 1, true) ~= nil)
		or (string.find(lower, "whitetiger", 1, true) ~= nil)

	if not isEnzo and not isLong and not isWhiteTiger then
		return
	end

	local now = os.clock()
	if string.find(lower, "cooldown", 1, true) then
		local sec = ParseBossCooldownSeconds(lower)
		if sec and sec > 0 and sec <= 3600 then
			if isEnzo then
				BossState.enzoCooldownUntil = now + sec
				BossState.failCounts["Enzo"] = 0
				if BossState.pendingTarget == "Enzo" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
					BossState.lastActionTick = 0
				end
				if BossState.inFight and BossState.activeTarget == "Enzo" and not BossState.IsBossFightVisual(cachedChar, FishingGui and FishingGui.Visible) then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
				if Config.AutoBoss == true then
					NotifyBossCooldown("Enzo", sec, BossState.enzoCooldownUntil, false)
				end
			elseif isLong then
				BossState.longDiaohaiCooldownUntil = now + sec
				BossState.failCounts["Long Diaohai"] = 0
				if BossState.pendingTarget == "Long Diaohai" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
					BossState.lastActionTick = 0
				end
				if BossState.inFight and BossState.activeTarget == "Long Diaohai" and not BossState.IsBossFightVisual(cachedChar, FishingGui and FishingGui.Visible) then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
				if Config.AutoSecretBoss == true then
					NotifyBossCooldown("Long Diaohai", sec, BossState.longDiaohaiCooldownUntil, false)
				end
			elseif isWhiteTiger then
				BossState.whiteTigerCooldownUntil = now + sec
				BossState.failCounts["White Tiger"] = 0
				if BossState.pendingTarget == "White Tiger" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
					BossState.lastActionTick = 0
				end
				if BossState.inFight and BossState.activeTarget == "White Tiger" and not BossState.IsInTrial() then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
				if Config.AutoWhiteTigerTrial == true then
					NotifyBossCooldown("White Tiger", sec, BossState.whiteTigerCooldownUntil, false)
				end
			end
		end
	elseif string.find(lower, "already being fought", 1, true) or string.find(lower, "already in", 1, true) then
		if isEnzo then
			if now >= BossState.enzoCooldownUntil then
				BossState.enzoCooldownUntil = now + 5
			end
			BossState.failCounts["Enzo"] = 0
			if BossState.pendingTarget == "Enzo" then
				BossState.pendingTarget = nil
				BossState.pendingUntil = 0
				BossState.lastActionTick = 0
			end
		elseif isLong then
			if now >= BossState.longDiaohaiCooldownUntil then
				BossState.longDiaohaiCooldownUntil = now + 5
			end
			BossState.failCounts["Long Diaohai"] = 0
			if BossState.pendingTarget == "Long Diaohai" then
				BossState.pendingTarget = nil
				BossState.pendingUntil = 0
				BossState.lastActionTick = 0
			end
		elseif isWhiteTiger then
			if now >= BossState.whiteTigerCooldownUntil then
				BossState.whiteTigerCooldownUntil = now + 5
			end
			BossState.failCounts["White Tiger"] = 0
			if BossState.pendingTarget == "White Tiger" then
				BossState.pendingTarget = nil
				BossState.pendingUntil = 0
				BossState.lastActionTick = 0
			end
		end
	elseif isWhiteTiger and (
		string.find(lower, "don't have", 1, true)
		or string.find(lower, "do not have", 1, true)
		or string.find(lower, "don't own", 1, true)
		or string.find(lower, "missing", 1, true)
		or string.find(lower, "need", 1, true)
		or string.find(lower, "require", 1, true)
	) then
		if now >= BossState.whiteTigerCooldownUntil then
			BossState.whiteTigerCooldownUntil = now + 15
		end
		BossState.failCounts["White Tiger"] = 0
		if BossState.pendingTarget == "White Tiger" then
			BossState.pendingTarget = nil
			BossState.pendingUntil = 0
			BossState.lastActionTick = 0
		end
		if Config.AutoWhiteTigerTrial == true then
			BossState.NotifyMissingWhiteTiger(false)
		end
	end
end

pcall(function()
	local hookedGuis = setmetatable({}, { __mode = "k" })
	local function bossFeatureOn()
		return Config.AutoBoss or Config.AutoSecretBoss or Config.AutoWhiteTigerTrial
	end
	local function HookGui(pg)
		if not pg or hookedGuis[pg] then
			return -- hồi sinh không gắn thêm lần nữa, tránh cộng dồn gây lag
		end
		hookedGuis[pg] = true
		for _, desc in ipairs(pg:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Text ~= "" and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				CheckBossCooldownText(desc.Text)
			end
		end
		pg.DescendantAdded:Connect(function(desc)
			if desc:IsA("TextLabel") and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				if bossFeatureOn() then
					CheckBossCooldownText(desc.Text)
				end
				desc:GetPropertyChangedSignal("Text"):Connect(function()
					if bossFeatureOn() then
						CheckBossCooldownText(desc.Text)
					end
				end)
			end
		end)
	end

	local initialPg = LocalPlayer and (LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 5))
	if initialPg then
		HookGui(initialPg)
	end

	if LocalPlayer then
		LocalPlayer.CharacterAdded:Connect(function()
			task.delay(1, function()
				local newPg = LocalPlayer:FindFirstChild("PlayerGui")
				if newPg then
					HookGui(newPg)
				end
			end)
		end)
	end
end)

pcall(function()
	for _, ev in ipairs(Events:GetChildren()) do
		if ev:IsA("RemoteEvent") then
			ev.OnClientEvent:Connect(function(...)
				local args = { ... }
				for _, a in ipairs(args) do
					if type(a) == "string" then
						CheckBossCooldownText(a)
					elseif type(a) == "table" then
						for _, sub in pairs(a) do
							if type(sub) == "string" then
								CheckBossCooldownText(sub)
							end
						end
					end
				end
			end)
		end
	end
	Events.ChildAdded:Connect(function(child)
		if child:IsA("RemoteEvent") then
			child.OnClientEvent:Connect(function(...)
				local args = { ... }
				for _, a in ipairs(args) do
					if type(a) == "string" then
						CheckBossCooldownText(a)
					elseif type(a) == "table" then
						for _, sub in pairs(a) do
							if type(sub) == "string" then
								CheckBossCooldownText(sub)
							end
						end
					end
				end
			end)
		end
	end)
end)

function CheckBossStatusOnToggle(wantSecret)
	local bossName
	local targetUntil
	if wantSecret == "White Tiger" then
		if not BossState.HasWhiteTigerItem() then
			BossState.NotifyMissingWhiteTiger(true)
			return
		end
		bossName = "White Tiger"
		targetUntil = BossState.whiteTigerCooldownUntil
	elseif wantSecret == true or wantSecret == "Long Diaohai" then
		bossName = "Long Diaohai"
		targetUntil = BossState.longDiaohaiCooldownUntil
	else
		bossName = "Enzo"
		targetUntil = BossState.enzoCooldownUntil
	end
	local now = os.clock()
	if now < targetUntil then
		NotifyBossCooldown(bossName, math.max(1, targetUntil - now), targetUntil, true)
	else
		BossState.lastActionTick = 0
	end
end

isCancellingFishing = false
function CancelCurrentFishing(sessionToken)
	if isCancellingFishing then
		return
	end
	isCancellingFishing = true
	pcall(function()
		if sessionToken then
			Events.FishingMinigame:FireServer(false, sessionToken)
		end
	end)
	if FishingGui then
		FishingGui.Visible = false
	end
	local now = os.clock()
	lastMinigameEndTick = now
	lastCastTry = now
	task.delay(0.15, function()
		isCancellingFishing = false
	end)
end

do
	local fmEv = Events:FindFirstChild("FishingMinigame")
	if fmEv and fmEv:IsA("RemoteEvent") then
		fmEv.OnClientEvent:Connect(function(fishData, rodData, sessionToken)
			local isBossSession = BossState.inFight or (BossState.pendingTarget ~= nil and os.clock() <= BossState.pendingUntil)
			local materialFilterActive = Config.AutoFarmMaterialBait and currentMaterialTargets and #currentMaterialTargets > 0
			if not isBossSession and (Config.FilterFishEnabled or materialFilterActive) and type(fishData) == "table" then
				local rawFishName = tostring(fishData.FishName or fishData.Name or fishData.Fish or "")
				if rawFishName == "" then
					local progBar = FishingGui and FishingGui:FindFirstChild("ProgressionBar")
					local fNameLbl = progBar and progBar:FindFirstChild("FishName")
					if fNameLbl and fNameLbl:IsA("TextLabel") and fNameLbl.Text ~= "" then
						rawFishName = fNameLbl.Text
					end
				end
				if rawFishName ~= "" then
					local targets = {}
					if materialFilterActive then
						for _, t in ipairs(currentMaterialTargets) do
							if not table.find(targets, t) then
								table.insert(targets, t)
							end
						end
					elseif Config.FilterFishEnabled then
						if type(Config.FilterFishTarget) == "table" then
							for k, v in pairs(Config.FilterFishTarget) do
								local name = nil
								if type(k) == "string" and v == true then
									name = k
								elseif type(v) == "string" and v ~= "" then
									name = v
								end
								if name then
									local clean = string.lower(string.gsub(name, "^%s*(.-)%s*$", "%1"))
									if clean ~= "" and not table.find(targets, clean) then
										table.insert(targets, clean)
									end
								end
							end
						elseif type(Config.FilterFishTarget) == "string" and Config.FilterFishTarget ~= "" then
							local clean = string.lower(string.gsub(Config.FilterFishTarget, "^%s*(.-)%s*$", "%1"))
							if clean ~= "" and not table.find(targets, clean) then
								table.insert(targets, clean)
							end
						end
					end
					if #targets > 0 then
						local hookedLower = string.lower(string.gsub(rawFishName, "^%s*(.-)%s*$", "%1"))
						local matched = false
						for _, t in ipairs(targets) do
							if hookedLower == t then
								matched = true
								break
							end
						end
						if not matched then
							task.spawn(function()
								task.wait(0.05)
								CancelCurrentFishing(sessionToken)
							end)
						end
					elseif Config.FilterFishEnabled then
						if not IsBossFish(rawFishName) then
							task.spawn(function()
								task.wait(0.05)
								CancelCurrentFishing(sessionToken)
							end)
						end
					end
				end
			end
		end)
	end
end

function StepAutoBoss(char, isMinigame)
	local now = os.clock()
	if isMinigame or BossState.inFight or BossState.invokingWhiteTiger or BossState.IsBossFightVisual(char, isMinigame) then
		return
	end

	local enzoOn = Config.AutoBoss == true
	local longOn = Config.AutoSecretBoss == true
	local tigerOn = Config.AutoWhiteTigerTrial == true
	if not enzoOn and not longOn and not tigerOn then
		return
	end

	if BossState.pendingTarget and now <= BossState.pendingUntil then
		return
	end

	if BossState.lastEndTick > 0 and (now - BossState.lastEndTick) < 0.35 then
		return
	end

	local c = char or cachedChar or LocalPlayer.Character
	local hrp = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
	local hum = (c and c:FindFirstChildOfClass("Humanoid")) or cachedHum
	if not c or not hrp or (hum and hum.Health <= 0) then
		return
	end

	local enzoReady = enzoOn and (now >= BossState.enzoCooldownUntil)
	local longReady = longOn and (now >= BossState.longDiaohaiCooldownUntil)
	local tigerReady = tigerOn and BossState.HasWhiteTigerItem() and (now >= BossState.whiteTigerCooldownUntil)

	if c:GetAttribute("Fishing") == true then
		if enzoReady or longReady or tigerReady then
			if c:GetAttribute("Type") ~= "Fishing Rod" then
				if not BossState.IsParkourRunning() then
					pcall(function()
						ToggleHotbar:InvokeServer("1")
					end)
				end
			elseif now - BossState.lastRetractTick >= 0.35 then
				BossState.lastRetractTick = now
				pcall(function()
					FishingEvent:FireServer(hrp.CFrame)
				end)
			end
		end
		return
	end

	if now - BossState.lastActionTick < 0.25 then
		return
	end

	local readyTargets = {}
	if tigerReady then
		table.insert(readyTargets, "White Tiger")
	end
	if enzoReady then
		table.insert(readyTargets, "Enzo")
	end
	if longReady then
		table.insert(readyTargets, "Long Diaohai")
	end

	local targetBoss = nil
	if #readyTargets == 1 then
		targetBoss = readyTargets[1]
	elseif #readyTargets > 1 then
		local curIdx = table.find(readyTargets, BossState.currentTarget)
		if curIdx then
			targetBoss = readyTargets[(curIdx % #readyTargets) + 1]
		else
			targetBoss = readyTargets[1]
		end
	end

	if not targetBoss then
		return
	end

	BossState.currentTarget = targetBoss
	BossState.lastActionTick = now

	if targetBoss == "White Tiger" then
		if Config.AutoWhiteTigerTrial ~= true or not BossState.HasWhiteTigerItem() or now < BossState.whiteTigerCooldownUntil or BossState.IsInTrial() then
			return
		end
		BossState.pendingTarget = "White Tiger"
		BossState.pendingUntil = now + 3.5
		BossState.invokingWhiteTiger = true
		task.spawn(function()
			local ok, r1, r2, r3 = pcall(function()
				local args = {
					[1] = "White Tiger Trial",
				}
				return Events:WaitForChild("JoinTrial", 9e9):InvokeServer(unpack(args))
			end)
			BossState.invokingWhiteTiger = false
			if ok then
				for _, rv in ipairs({ r1, r2, r3 }) do
					if type(rv) == "string" then
						CheckBossCooldownText(rv)
					elseif type(rv) == "table" then
						for _, sub in pairs(rv) do
							if type(sub) == "string" then
								CheckBossCooldownText(sub)
							end
						end
					end
				end
			end
		end)
		return
	end

	if c:GetAttribute("Type") ~= "Fishing Rod" then
		if not BossState.IsParkourRunning() then
			pcall(function()
				ToggleHotbar:InvokeServer("1")
			end)
		end
	end

	now = os.clock()
	if targetBoss == "Long Diaohai" then
		if Config.AutoSecretBoss ~= true or now < BossState.longDiaohaiCooldownUntil then
			return
		end
	else
		if Config.AutoBoss ~= true or now < BossState.enzoCooldownUntil then
			return
		end
	end
	if BossState.inFight or BossState.IsBossFightVisual(c, FishingGui and FishingGui.Visible) then
		return
	end

	BossState.pendingTarget = targetBoss
	BossState.pendingUntil = now + 2.0
	BossState.sawNotFishing = not (c:GetAttribute("Fishing") == true)
	pcall(function()
		local args = {
			[1] = targetBoss,
			[2] = Config.BossMode or "Normal",
		}
		Events:WaitForChild("StartBossFight", 9e9):FireServer(unpack(args))
	end)
end

-- đang ở đoạn chạy parkour Bạch Hổ? (hàm thật được gán khi nghe TrialEvent bên dưới)
BossState.IsParkourRunning = BossState.IsParkourRunning or function()
	return false
end

-- White Tiger: chạy parkour thì cất cần; xong đoạn chạy mà bị cất cần thì tự cầm lại
task.spawn(function()
	while task.wait(0.3) do
		local char = LocalPlayer.Character
		if (Config.AutoWhiteTigerTrial or Config.AutoVajra or Config.AutoMiniGame) and char and BossState.IsInTrial()
			and (char:GetAttribute("Type") == "Fishing Rod") == BossState.IsParkourRunning() then
			pcall(function()
				ToggleHotbar:InvokeServer("1")
			end)
			task.wait(1.2) -- cho server cap nhat, tranh bam 2 lan lai cat can
		end
	end
end)

-- Auto Join Wrathful Vajra: co ve T1, T2 hoac T3 la vao (uu tien tier thap)
function BossState.GetVajraTicket()
	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	local items = pData and pData:FindFirstChild("Items")
	if not items then
		return nil
	end
	for tier = 1, 3 do
		local name = "Wrathful Trial T" .. tier
		local it = items:FindFirstChild(name)
		if it then
			local qty = it
			if not it:IsA("ValueBase") then
				qty = it:FindFirstChild("Quantity")
			end
			if not qty or (tonumber(qty.Value) or 0) > 0 then
				return name
			end
		end
	end
	return nil
end

task.spawn(function()
	local lastStart = 0
	while task.wait(0.5) do
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if Config.AutoVajra and hrp and os.clock() - lastStart >= 8 and BossState.GetVajraTicket() then
			pcall(function()
				if BossState.inFight or BossState.pendingTarget or BossState.invokingWhiteTiger
					or BossState.IsInTrial() or BossState.IsBossFightVisual(char, FishingGui and FishingGui.Visible) then
					return
				end
				if char:GetAttribute("Fishing") == true then
					FishingEvent:FireServer(hrp.CFrame) -- thu can truoc khi vao tran
					task.wait(1)
				else
					lastStart = os.clock()
					local reply = Events:WaitForChild("JoinTrial", 9e9):InvokeServer(BossState.GetVajraTicket())
					if type(reply) == "string" and Fluent then
						Fluent:Notify({ Title = "Wrathful Vajra", Content = reply, Duration = 6 })
					end
				end
			end)
		end
	end
end)

lastMinigameEndTick = 0

-- vòng lặp riêng cho chiêu: chạy nhanh lúc đang kéo cá, lúc khác nghỉ để đỡ lag
task.spawn(function()
	local lastSkillTry = 0
	local skillSeqIndex = 1
	local pendingSkillKey = nil
	local pendingSkillSince = 0
	while true do
		local isMinigame = FishingGui and FishingGui.Visible or false
		local activeSkill = Config.AutoSkill
			or Config.AutoBoss
			or Config.AutoSecretBoss
			or Config.AutoVajra
			or Config.AutoFarmIsland
			or (Config.AutoFarmMaterialBait and isMaterialFarmCastingAllowed)
		if not (activeSkill and isMinigame) then
			skillSeqIndex = 1
			pendingSkillKey = nil
			task.wait(0.2)
			continue
		end
		task.wait(0.03)
		local now = os.clock()
		if activeSkill then
			local char = cachedChar
			local order = Config.SkillOrder
			local orderCount = type(order) == "table" and #order or 0
			if char and orderCount > 0 then
				if skillSeqIndex < 1 or skillSeqIndex > orderCount then
					skillSeqIndex = 1
				end

				local readyIdx = nil
				for step = 1, orderCount do
					local idx = ((skillSeqIndex - 1 + (step - 1)) % orderCount) + 1
					local k = order[idx]
					if IsSkillKeyReady(char, k) then
						readyIdx = idx
						break
					end
				end

				if readyIdx then
					skillSeqIndex = readyIdx
					local currentKey = order[skillSeqIndex]
					if IsGameAllowingSkill(char) and (now - lastSkillTry >= 0.05) then
						lastSkillTry = os.clock()
						-- giữ đúng thứ tự: gửi lại chiêu này đến khi game nhận (vào hồi chiêu)
						if pendingSkillKey ~= currentKey then
							pendingSkillKey = currentKey
							pendingSkillSince = now
						end
						pcall(function()
							UseSkill:FireServer(currentKey)
						end)
						-- quá 0.6 giây không nhận thì chuyển chiêu kế để không bị kẹt
						if now - pendingSkillSince >= 0.6 then
							skillSeqIndex = (skillSeqIndex % orderCount) + 1
							pendingSkillKey = nil
						end
					end
				else
					for step = 1, orderCount do
						local idx = ((skillSeqIndex - 1 + (step - 1)) % orderCount) + 1
						if IsSkillSlotAvailable(char, order[idx]) and not IsSkillOnCooldown(char, order[idx]) then
							skillSeqIndex = idx
							break
						end
					end
				end
			end
		end

	end
end)

-- Người khác đứng chắn trước mặt: ném xuyên qua họ
GhostParts = {} -- vật cản đang được cho đi xuyên
function RestoreGhosts()
	for part, v in pairs(GhostParts) do
		part.CanCollide, part.CanQuery = v[1], v[2]
	end
	table.clear(GhostParts)
end

function GetCastCFrame(hrp)
	RestoreGhosts() -- bật lại để dò được vật cản
	local cf = hrp.CFrame
	local look = cf.LookVector * Vector3.new(1, 0, 1)
	if look.Magnitude < 0.01 then
		return cf
	end
	look = look.Unit
	local push = 0
	local players = game:GetService("Players")
	for _, plr in ipairs(players:GetPlayers()) do
		local root = plr ~= players.LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local rel = root.Position - cf.Position
			local flat = rel * Vector3.new(1, 0, 1)
			local ahead = flat:Dot(look)
			local side = (flat - look * ahead).Magnitude
			-- 15 = tầm xét người chắn, 4 = nửa bề ngang, chỉnh nếu cần
			if ahead > -3 and ahead < 15 and side < 4 and math.abs(rel.Y) < 8 then
				push = math.max(push, math.max(ahead, 0) + 8)
			end
		end
	end
	-- Vật cản (tường, cột, thùng...): tìm mặt sau của nó rồi ném ra phía sau
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.IgnoreWater = true
	local ignore = { players.LocalPlayer.Character }
	local found = {}
	for _ = 1, 5 do
		params.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(cf.Position, look * 20, params)
		if not hit then
			break
		end
		table.insert(ignore, hit.Instance)
		if hit.Instance.CanCollide and hit.Instance ~= workspace.Terrain then
			local only = RaycastParams.new()
			only.FilterType = Enum.RaycastFilterType.Include
			only.FilterDescendantsInstances = { hit.Instance }
			local back = workspace:Raycast(cf.Position + look * 40, look * -40, only)
			local farSide = back and (40 - back.Distance) or hit.Distance
			push = math.max(push, farSide + 4)
			table.insert(found, hit.Instance)
		end
	end
	-- noclip mọi vật trong vùng ném (cao hơn chân), chỉ trên máy mình
	local down = RaycastParams.new()
	down.FilterType = Enum.RaycastFilterType.Exclude
	down.IgnoreWater = true
	down.FilterDescendantsInstances = { players.LocalPlayer.Character }
	local floor = workspace:Raycast(cf.Position, Vector3.new(0, -8, 0), down)
	local center = cf.Position + look * 21 + Vector3.new(0, 11, 0)
	local area = workspace:GetPartBoundsInBox(CFrame.lookAt(center, center + look), Vector3.new(10, 24, 40))
	for _, part in ipairs(area) do
		local model = part:FindFirstAncestorOfClass("Model")
		local isChar = model and model:FindFirstChildOfClass("Humanoid")
		if not isChar and part ~= workspace.Terrain and not (floor and floor.Instance == part) then
			GhostParts[part] = { part.CanCollide, part.CanQuery }
			part.CanCollide = false
			part.CanQuery = false
		end
	end
	return cf + look * math.min(push, 40) -- 40 = đẩy xa nhất
end

-- Tắt va chạm của người khác (chỉ trên máy mình) khi bật Auto Cast
do
	local saved = {}
	local players = game:GetService("Players")
	game:GetService("RunService").Stepped:Connect(function()
		if Config.AutoCast then
			for _, plr in ipairs(players:GetPlayers()) do
				local char = plr ~= players.LocalPlayer and plr.Character
				if char then
					for _, part in ipairs(char:GetChildren()) do
						if part:IsA("BasePart") then
							if not saved[part] then
								saved[part] = { part.CanCollide, part.CanQuery, part.CanTouch }
							end
							part.CanCollide = false
							part.CanQuery = false
							part.CanTouch = false
						end
					end
				end
			end
		elseif next(saved) or next(GhostParts) then
			RestoreGhosts()
			for part, v in pairs(saved) do
				part.CanCollide, part.CanQuery, part.CanTouch = v[1], v[2], v[3]
			end
			table.clear(saved)
		end
	end)
end

task.spawn(function()
	local lastCastTry = 0
	local wasMinigameActive = false
	local ghostMinigameCheckTick = 0
	while task.wait(0.08) do
		if not (Config.AutoCast or Config.AutoMiniGame or Config.AutoBoss or Config.AutoSecretBoss
			or Config.AutoWhiteTigerTrial or Config.AutoVajra or Config.AutoFarmIsland
			or Config.AutoFarmMaterialBait or Config.AutoTPPos) then
			task.wait(0.4)
			continue
		end
		local now = os.clock()
		RefreshGuiCache()
		local rawMinigame = FishingGui and FishingGui.Visible or false
		local realFishing = cachedChar and cachedChar:GetAttribute("Fishing")
		local isMinigame = rawMinigame
		if rawMinigame and not realFishing then
			if ghostMinigameCheckTick == 0 then
				ghostMinigameCheckTick = now
			elseif now - ghostMinigameCheckTick >= 2 then
				pcall(function()
					FishingGui.Visible = false
				end)
				isMinigame = false
				ghostMinigameCheckTick = 0
			end
		else
			ghostMinigameCheckTick = 0
		end
		if wasMinigameActive and not isMinigame then
			lastMinigameEndTick = now
		end
		wasMinigameActive = isMinigame
		local isMaterialFarmActive = Config.AutoFarmMaterialBait and isMaterialFarmCastingAllowed
		local activeReel = Config.AutoCast
			or Config.AutoMiniGame
			or Config.AutoBoss
			or Config.AutoSecretBoss
			or Config.AutoVajra
			or Config.AutoFarmIsland
			or isMaterialFarmActive
		local activeCast = Config.AutoCast
			or Config.AutoFarmIsland
			or isMaterialFarmActive
		if Config.AutoFarmMaterialBait and not isMaterialFarmCastingAllowed then
			activeCast = false
		end
		local needPauseForGive = IsGivingEventFish
			or (Config.AutoGiveEventFish and HasPendingEventFish and HasPendingEventFish())
		if (needPauseForGive or IsCheckingSacredBeast or IsBuyingSecretRod or BossState.IsInTrial()) and not isMinigame then
			activeCast = false
		end
		if activeReel and isMinigame then
			pcall(function()
				UpdateFishProgression:FireServer()
			end)
		end

		BossState.SyncFightState(cachedChar, isMinigame)
		local bossPriorityActive = BossState.IsPriorityActive(cachedChar, isMinigame)
		if bossPriorityActive then
			isMaterialFarmCastingAllowed = false
			currentMaterialTargets = {}
			StepAutoBoss(cachedChar, isMinigame)
		else
			if not isMinigame then
				if Config.AutoFarmMaterialBait then
					-- đếm nguyên liệu phải quét kho: 1 giây 1 lần cho đỡ giật
					if now - (lastMatStepTick or 0) >= 1 then
						lastMatStepTick = now
						StepAutoFarmMaterialBait(cachedChar)
					end
				else
					StepAutoTPPos(cachedChar)
				end
			end
			if activeCast and not isMinigame then
				local minCastInterval = (Config.AutoCastMethod == "Instant") and 0.05
					or math.clamp(tonumber(Config.CastDelay) or 1, 0, 10)
				if
					(now - lastMinigameEndTick >= minCastInterval)
					and (now - lastCastTry >= minCastInterval)
					and (now - BossState.lastIslandTeleportTick >= 0.15)
				then
					local char = cachedChar
					if char then
						if char:GetAttribute("Type") ~= "Fishing Rod" then
							lastCastTry = now
							if not BossState.IsParkourRunning() then
								pcall(function()
									ToggleHotbar:InvokeServer("1")
								end)
							end
						elseif not char:GetAttribute("Fishing") then
							local hrp = cachedHrp or char:FindFirstChild("HumanoidRootPart")
							if hrp then
								lastCastTry = now
								pcall(function()
									FishingEvent:FireServer(GetCastCFrame(hrp))
								end)
							end
						end
					end
				end
			end
		end
	end
end)

Events:WaitForChild("Slam").OnClientEvent:Connect(function(remote)
	if Config.AutoMiniGame and remote then
		task.wait(0.05)
		local handled = false
		pcall(function()
			local tc = FishingGui and FishingGui:FindFirstChild("TrashCan")
			local slamGui = tc and tc:FindFirstChild("Slam")
			local btn = slamGui and slamGui:FindFirstChild("Button")
			local line = btn and btn:FindFirstChild("Line")
			if line then
				line.Size = UDim2.new(1, 0, 1, 0)
			end
			if btn then
				TriggerGuiButton(btn)
				if not slamGui.Parent then
					handled = true
				end
			end
			if not handled then
				remote:FireServer("Perfect")
				if slamGui and slamGui.Parent then
					slamGui:Destroy()
				end
			end
		end)
	end
end)

Events:WaitForChild("Charge").OnClientEvent:Connect(function(remote)
	if Config.AutoMiniGame and remote then
		task.wait(1.05)
		pcall(function()
			local tc = FishingGui and FishingGui:FindFirstChild("TrashCan")
			local chargeGui = tc and tc:FindFirstChild("Charge")
			local btn = chargeGui and chargeGui:FindFirstChild("Button")
			if btn and chargeGui.Parent then
				TriggerGuiButton(btn)
			end
			if chargeGui and chargeGui.Parent then
				remote:FireServer()
				chargeGui:Destroy()
			end
		end)
	end
end)

task.spawn(function()
	local trialEvent = Events:FindFirstChild("TrialEvent") or Events:WaitForChild("TrialEvent")
	if not trialEvent then
		return
	end
	local parkourActive = false
	local parkourPhase = ""
	local parkourBoss = ""
	local parkourToken = 0
	BossState.IsParkourRunning = function()
		return parkourActive and (parkourPhase == "Start" or parkourPhase == "Run") and BossState.IsInTrial()
	end
	local function getParkourPath(bossName)
		local tb = workspace:FindFirstChild("TrialBoss")
		local folder = tb and tb:FindFirstChild(bossName)
		local pathFolder = folder and folder:FindFirstChild("Path")
		if not pathFolder then
			return nil
		end
		local list = {}
		for _, child in ipairs(pathFolder:GetChildren()) do
			local idx = tonumber(child.Name)
			if idx and child:IsA("BasePart") then
				table.insert(list, { Index = idx, Pos = child.Position, Part = child })
			end
		end
		table.sort(list, function(a, b)
			return a.Index < b.Index
		end)
		if #list < 2 then
			return nil
		end
		local floorRay = RaycastParams.new()
		floorRay.FilterType = Enum.RaycastFilterType.Exclude
		local ex = { pathFolder }
		if LocalPlayer.Character then
			table.insert(ex, LocalPlayer.Character)
		end
		local localFolder = workspace:FindFirstChild("TrialParkourLocal")
		if localFolder then
			table.insert(ex, localFolder)
		end
		floorRay.FilterDescendantsInstances = ex
		for _, wp in ipairs(list) do
			local hit = workspace:Raycast(wp.Pos + Vector3.new(0, 3, 0), Vector3.new(0, -18, 0), floorRay)
			if hit and hit.Instance.CanCollide and hit.Position.Y <= wp.Pos.Y + 0.5 then
				wp.FloorY = hit.Position.Y
			else
				wp.FloorY = wp.Pos.Y - 3
			end
		end
		return list
	end
	local function runParkour(bossName, tok)
		local path = getParkourPath(bossName)
		if not path then
			return
		end
		local tb = workspace:FindFirstChild("TrialBoss")
		local bossFolder = tb and tb:FindFirstChild(bossName)
		local pathFolder = bossFolder and bossFolder:FindFirstChild("Path")
		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local idx = 1
		local lastJump = 0
		local steerSign = 0
		local steerUntil = 0
		local airPad = nil
		local padConn = nil
		local startPos = nil
		local startFloorY = nil
		local function destroyAirPad()
			if padConn then
				pcall(function()
					padConn:Disconnect()
				end)
				padConn = nil
			end
			if airPad then
				pcall(function()
					airPad:Destroy()
				end)
				airPad = nil
			end
		end
		local function ensureAirPad()
			if airPad and airPad.Parent then
				return airPad
			end
			local p = Instance.new("Part")
			p.Name = "TrialStepPad"
			p.Size = Vector3.new(18, 0.5, 18)
			p.Transparency = 1
			p.CastShadow = false
			p.Anchored = true
			p.CanCollide = true
			p.CanTouch = false
			p.CanQuery = false
			p.Parent = workspace:FindFirstChild("TrialParkourLocal") or workspace
			airPad = p
			return p
		end
		local function updateAirPad()
			if not parkourActive or tok ~= parkourToken or parkourPhase ~= "Run" or not Config.AutoMiniGame then
				if airPad then
					airPad.CanCollide = false
				end
				return
			end
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (char and hrp and hum and hum.Health > 0) then
				return
			end
			local footOffset = (hum.RigType == Enum.HumanoidRigType.R6) and (hrp.Size.Y * 0.5 + 2) or (hum.HipHeight + hrp.Size.Y * 0.5)
			local footY = hrp.Position.Y - footOffset
			if not startPos then
				return
			end
			local curIdx = math.clamp(idx, 1, #path)
			local p0 = curIdx > 1 and path[curIdx - 1].Pos or startPos
			local f0 = curIdx > 1 and path[curIdx - 1].FloorY or startFloorY
			local p1 = path[curIdx].Pos
			local f1 = path[curIdx].FloorY
			local segVec = Vector3.new(p1.X - p0.X, 0, p1.Z - p0.Z)
			local segLenSq = segVec:Dot(segVec)
			local t = 0
			if segLenSq > 0.01 then
				t = math.clamp(Vector3.new(hrp.Position.X - p0.X, 0, hrp.Position.Z - p0.Z):Dot(segVec) / segLenSq, 0, 1)
			end
			local segFloorY = f0 + (f1 - f0) * t
			local downHit = workspace:Raycast(hrp.Position, Vector3.new(0, -(footOffset + 4), 0), rayParams)
			local hasRealGround = downHit and downHit.Instance.CanCollide and downHit.Position.Y >= math.min(f0, f1) - 1.5 and downHit.Position.Y <= hrp.Position.Y - 1
			local desiredTopY
			if hasRealGround then
				desiredTopY = downHit.Position.Y - 0.12
			else
				-- giữ cố định ở mức sàn của đoạn đang chạy: không tụt theo khi rơi, không nâng theo khi nhảy
				desiredTopY = segFloorY - 0.05
				if segFloorY > footY + 1.5 then
					desiredTopY = math.min(f0, f1) - 0.05 -- đoạn leo cao thì không đẩy tấm xuyên lên người
				end
			end
			local pad = ensureAirPad()
			pad.CanCollide = true
			pad.CFrame = CFrame.new(hrp.Position.X, desiredTopY - pad.Size.Y * 0.5, hrp.Position.Z)
			-- vừa rớt xuống dưới mặt tấm là đỡ lên ngay, không đợi rớt sâu
			local v = hrp.AssemblyLinearVelocity
			local sink = desiredTopY - footY
			if not hasRealGround and v.Y <= 0 and sink > 0.3 and sink < 8 then
				hrp.CFrame = hrp.CFrame + Vector3.new(0, sink + 0.1, 0)
				hrp.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z)
			end
		end
		padConn = RunService.Heartbeat:Connect(updateAirPad)


		-- animation đi bộ/nhảy, chỉ dùng trong lúc auto parkour Bạch Hổ
		local runTrack, jumpTrack, animChar
		local wasInAir = false
		local function stopAnim()
			pcall(function()
				if runTrack then runTrack:Stop(0.15) end
				if jumpTrack then jumpTrack:Stop(0.15) end
			end)
		end
		local function loadTrack(char, hum, folder, animName, r15, r6)
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then return nil end
			-- ưu tiên animation nhân vật đang dùng, không có thì lấy mặc định
			local script = char:FindFirstChild("Animate")
			local f = script and script:FindFirstChild(folder)
			local found = f and f:FindFirstChild(animName)
			local anim = Instance.new("Animation")
			anim.AnimationId = found and found.AnimationId
				or (hum.RigType == Enum.HumanoidRigType.R6 and r6 or r15)
			local ok, track = pcall(animator.LoadAnimation, animator, anim)
			if not ok then return nil end
			track.Priority = Enum.AnimationPriority.Action
			return track
		end
		local function updateAnim()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (hrp and hum and hum.Health > 0 and Config.AutoMiniGame) then
				stopAnim()
				return
			end
			if animChar ~= char then
				stopAnim()
				animChar = char
				runTrack = loadTrack(char, hum, "walk", "WalkAnim", "rbxassetid://507777826", "rbxassetid://180426354")
				jumpTrack = loadTrack(char, hum, "jump", "JumpAnim", "rbxassetid://507765000", "rbxassetid://125750702")
				if runTrack then runTrack.Looped = true end
			end
			local state = hum:GetState()
			local inAir = state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall
			local v = hrp.AssemblyLinearVelocity
			local speed = Vector3.new(v.X, 0, v.Z).Magnitude
			if inAir and jumpTrack then
				if runTrack and runTrack.IsPlaying then runTrack:Stop(0.1) end
				if not wasInAir then jumpTrack:Play(0.1) end
			elseif runTrack then
				if jumpTrack and jumpTrack.IsPlaying then jumpTrack:Stop(0.1) end
				if speed > 1 then
					if not runTrack.IsPlaying then runTrack:Play(0.15) end
					runTrack:AdjustSpeed(math.clamp(speed / 10, 0.8, 2))
				elseif runTrack.IsPlaying then
					runTrack:Stop(0.15)
				end
			end
			wasInAir = inAir
		end

		-- rớt vực / bị văng khỏi đường thì tele lên lại, không chạy bộ quay về
		local lastRescue = 0
		local fallIdx, fallCount = 0, 0
		local function rescueIfFallen(hrp, hum)
			if not startPos or os.clock() - lastRescue < 0.6 then
				return false
			end
			local prevPos = idx > 1 and path[idx - 1].Pos or startPos
			local prevFloor = idx > 1 and path[idx - 1].FloorY or startFloorY
			local nextPos = path[idx].Pos
			local seg = Vector3.new(nextPos.X - prevPos.X, 0, nextPos.Z - prevPos.Z)
			local rel = Vector3.new(hrp.Position.X - prevPos.X, 0, hrp.Position.Z - prevPos.Z)
			local t = 0
			if seg:Dot(seg) > 0.01 then
				t = math.clamp(rel:Dot(seg) / seg:Dot(seg), 0, 1)
			end
			local fallen = hrp.Position.Y < math.min(prevFloor, path[idx].FloorY) - 6
			local offPath = (rel - seg * t).Magnitude > 30
			if not (fallen or offPath) then
				return false
			end
			if fallIdx == idx then
				fallCount = fallCount + 1
			else
				fallIdx, fallCount = idx, 1
			end
			local pos, floorY = prevPos, prevFloor
			-- rớt 2 lần cùng một chỗ thì tele qua luôn điểm kế tiếp
			if fallCount >= 2 then
				pos, floorY = nextPos, path[idx].FloorY
			end
			local footOffset = (hum.RigType == Enum.HumanoidRigType.R6) and (hrp.Size.Y * 0.5 + 2) or (hum.HipHeight + hrp.Size.Y * 0.5)
			local from = Vector3.new(pos.X, floorY + footOffset + 0.5, pos.Z)
			local look = Vector3.new(nextPos.X, from.Y, nextPos.Z)
			hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
			hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
			if (look - from).Magnitude > 0.5 then
				hrp.CFrame = CFrame.lookAt(from, look)
			else
				hrp.CFrame = CFrame.new(from)
			end
			steerUntil = 0
			lastRescue = os.clock()
			return true
		end

		-- chỉnh tốc độ liên tục theo quãng còn lại và giờ còn lại để tới đích đúng thời gian đã đặt
		-- không bao giờ nhanh hơn tốc độ đi bộ bình thường
		local speedHum, baseSpeed
		local runStart = os.clock()
		local function applyRunTime(hrp, hum)
			if speedHum ~= hum then
				speedHum = hum
				baseSpeed = (hum.WalkSpeed > 0 and not Config.LoopSpeedEnabled) and hum.WalkSpeed or 16
			end
			local remain, last = 0, hrp.Position
			for i = idx, #path do
				local q = path[i].Pos
				remain = remain + Vector3.new(q.X - last.X, 0, q.Z - last.Z).Magnitude
				last = q
			end
			local seconds = math.max(tonumber(Config.TigerRunSeconds) or 80, 1)
			local left = math.max(seconds - (os.clock() - runStart), 1)
			hum.WalkSpeed = math.clamp(remain / left, 2, math.max(baseSpeed, 2))
		end
		while parkourActive and tok == parkourToken and parkourPhase == "Run" and idx <= #path do
			if Config.AutoMiniGame then
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if char and hrp and hum and hum.Health > 0 then
					local exclude = { char }
					if pathFolder then
						table.insert(exclude, pathFolder)
					end
					local localFolder = workspace:FindFirstChild("TrialParkourLocal")
					if localFolder then
						table.insert(exclude, localFolder)
					end
					if airPad then
						table.insert(exclude, airPad)
					end
					rayParams.FilterDescendantsInstances = exclude
					if not startPos then
						local offset = (hum.RigType == Enum.HumanoidRigType.R6) and (hrp.Size.Y * 0.5 + 2) or (hum.HipHeight + hrp.Size.Y * 0.5)
						startPos = hrp.Position
						startFloorY = hrp.Position.Y - offset
					end
					rescueIfFallen(hrp, hum)
					updateAirPad()
					while idx < #path do
						local p = path[idx].Pos
						local flat = Vector3.new(p.X - hrp.Position.X, 0, p.Z - hrp.Position.Z).Magnitude
						-- đã chạy lố qua điểm này thì tính là xong, không quay đầu lại
						local prev = idx > 1 and path[idx - 1].Pos or startPos
						local passed = prev ~= nil
							and flat <= 35 -- né ra bìa vẫn tính là qua điểm, không chạy ngược lại
							and Vector3.new(hrp.Position.X - p.X, 0, hrp.Position.Z - p.Z):Dot(Vector3.new(p.X - prev.X, 0, p.Z - prev.Z)) > 0
						if (flat <= 4.5 or passed) and math.abs(p.Y - hrp.Position.Y) <= 10 then
							idx = idx + 1
						else
							break
						end
					end
					applyRunTime(hrp, hum)
					local target = path[idx].Pos
					local moveTarget = target
					local dir = Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z)
					local flatDist = dir.Magnitude
					if flatDist > 0.4 then
						local unit = dir.Unit
						local rightVec = Vector3.new(-unit.Z, 0, unit.X)
						local now = os.clock()
						local function isBlockedAt(origin, castDir, dist)
							local h1 = workspace:Raycast(origin - Vector3.new(0, 1.5, 0), castDir * dist, rayParams)
							if h1 and h1.Instance.CanCollide then
								return true
							end
							local h2 = workspace:Raycast(origin, castDir * dist, rayParams)
							if h2 and h2.Instance.CanCollide then
								return true
							end
							return false
						end
						-- khoảng cách bắt đầu né: số càng nhỏ thì càng sát mới né
						local blocked = isBlockedAt(hrp.Position, unit, 5)
							or isBlockedAt(hrp.Position + rightVec * 0.9, unit, 4)
							or isBlockedAt(hrp.Position - rightVec * 0.9, unit, 4)
						local steered = false
						if blocked or now < steerUntil then
							local order = steerSign ~= 0 and { steerSign, -steerSign } or { -1, 1 }
							local bestSide = nil
							local chosenSign = 0
							-- dò từ chân ra hai bên để tìm mép của khối đảo đang đứng
							local down = workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), rayParams)
							local floorY = down and down.Position.Y or (hrp.Position.Y - 3)
							local function edgeWidth(sign)
								local edge = 0
								for w = 1, 16 do
									local from = hrp.Position + rightVec * (sign * w) + Vector3.new(0, 1, 0)
									local hit = workspace:Raycast(from, Vector3.new(0, -10, 0), rayParams)
									if not hit or hit.Position.Y < floorY - 1.5 then
										break
									end
									edge = w
								end
								return edge - 1 -- chừa mép 1 stud cho khỏi rớt
							end
							for _, sign in ipairs(order) do
								-- thử sát mép trước, không được thì lùi dần vào trong
								local width = edgeWidth(sign)
								while width >= 2 do
									local sidePos = hrp.Position + rightVec * (sign * width)
									if not isBlockedAt(hrp.Position, rightVec * sign, width) and not isBlockedAt(sidePos, unit, 5) then
										bestSide = sidePos + unit * 4
										chosenSign = sign
										break
									end
									width = width - 1.5
								end
								if bestSide then
									break
								end
							end
							if bestSide then
								moveTarget = bestSide
								steered = true
								if blocked then
									steerSign = chosenSign
									steerUntil = now + 0.6
								end
							else
								steerUntil = 0
							end
						end
						hum:MoveTo(moveTarget)
						local moveDir = Vector3.new(moveTarget.X - hrp.Position.X, 0, moveTarget.Z - hrp.Position.Z)
						local moveUnit = moveDir.Magnitude > 0.2 and moveDir.Unit or unit
						-- thấy mép hố thì chỉ nhảy từ đất thật; đứng trên tấm đỡ chỉ nhảy khi bị vật cản chặn
						local footOffset = (hum.RigType == Enum.HumanoidRigType.R6) and (hrp.Size.Y * 0.5 + 2) or (hum.HipHeight + hrp.Size.Y * 0.5)
						local realFloor = workspace:Raycast(hrp.Position, Vector3.new(0, -(footOffset + 1.2), 0), rayParams)
						local onFloor = hum.FloorMaterial ~= Enum.Material.Air -- kể cả đang đứng trên tấm đỡ
						local grounded = onFloor and realFloor ~= nil and realFloor.Instance.CanCollide
						if onFloor and now - lastJump >= 0.3 then
							local shouldJump = false
							local vel = hrp.AssemblyLinearVelocity
							local horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
							local edgeDist = math.clamp(horizSpeed * 0.08, 1.2, 2.5)
							-- đang né thì xét hố theo hướng đi tới, để khỏi nhảy văng ra ngoài mép bên
							local edgeUnit = steered and unit or moveUnit
							local edgeRay = workspace:Raycast(hrp.Position + edgeUnit * edgeDist + Vector3.new(0, 0.5, 0), Vector3.new(0, -8, 0), rayParams)
							if grounded and not edgeRay then
								shouldJump = true
							end
							if not shouldJump and blocked and not steered and isBlockedAt(hrp.Position, unit, 3.5) then
								shouldJump = true
							end
							if not shouldJump and grounded and target.Y - hrp.Position.Y > 2.2 and flatDist <= 10 then
								shouldJump = true
							end
							if shouldJump then
								lastJump = now
								hum.Jump = true
								hum:ChangeState(Enum.HumanoidStateType.Jumping)
							end
						end
					else
						hum:MoveTo(moveTarget)
					end
				end
			else
				if airPad then
					airPad.CanCollide = false
				end
			end
			pcall(updateAnim)
			task.wait(0.02)
		end
		stopAnim()
		destroyAirPad()
		if speedHum and speedHum.Parent then
			speedHum.WalkSpeed = baseSpeed
		end
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			hum:MoveTo(hrp.Position)
		end
	end
	trialEvent.OnClientEvent:Connect(function(kind, data)
		if kind == "Start" then
			if type(data) == "table" and data.Mode == "Parkour" then
				parkourActive = true
				parkourPhase = "Start"
				parkourBoss = tostring(data.Boss or "White Tiger")
				parkourToken = parkourToken + 1
			else
				parkourActive = false
				parkourToken = parkourToken + 1
			end
			return
		end
		if kind == "End" or kind == "Over" or kind == "Result" then
			if parkourActive then
				parkourActive = false
				parkourPhase = kind
				parkourToken = parkourToken + 1
			end
			return
		end
		if parkourActive and kind == "Phase" and type(data) == "table" then
			parkourPhase = tostring(data.Name or "")
			if parkourPhase == "Run" then
				parkourToken = parkourToken + 1
				local tok = parkourToken
				local bName = parkourBoss
				task.spawn(runParkour, bName, tok)
			end
		end
	end)
end)

function clearPlayerESP()
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char then
			local hl = char:FindFirstChild("StarCrowPlayerHL")
			if hl then
				hl:Destroy()
			end
			local head = char:FindFirstChild("Head")
			if head then
				local esp = head:FindFirstChild("StarCrowESP")
				if esp then
					esp:Destroy()
				end
			end
		end
	end
end

function updateESP()
	if not Config.ESPEnabled then
		return
	end
	local playerFill = Color3.fromRGB(255, 255, 255)
	local playerOutline = Color3.fromRGB(200, 200, 200)
	local playerText = Color3.fromRGB(255, 255, 255)
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			if char then
				local head = char:FindFirstChild("Head")
				local hum = char:FindFirstChildOfClass("Humanoid")
				if head and hum then
					local esp = head:FindFirstChild("StarCrowESP")
					local hl = char:FindFirstChild("StarCrowPlayerHL")
					if hl then
						hl:Destroy()
					end
					if hum.Health > 0 then
						if not esp then
							esp = Instance.new("BillboardGui")
							esp.Name = "StarCrowESP"
							esp.Adornee = head
							esp.Size = UDim2.new(0, 200, 0, 25)
							esp.StudsOffset = Vector3.new(0, 2.5, 0)
							esp.AlwaysOnTop = true
							esp.MaxDistance = math.huge
							local text = Instance.new("TextLabel")
							text.Name = "NameText"
							text.Parent = esp
							text.Size = UDim2.new(1, 0, 1, 0)
							text.BackgroundTransparency = 1
							text.TextScaled = false
							text.TextSize = 13
							text.Font = Enum.Font.GothamBold
							text.TextColor3 = playerText
							text.TextStrokeTransparency = 0
							text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
							text.TextXAlignment = Enum.TextXAlignment.Center
							esp.Parent = head
						end
						esp.NameText.TextColor3 = playerText
						esp.NameText.Text = player.DisplayName
					else
						if esp then
							esp:Destroy()
						end
					end
				end
			end
		end
	end
end

function getPlayerSkillText(player)
	local df = DataFolder or ReplicatedStorage:FindFirstChild("Data")
	local pData = df and df:FindFirstChild(tostring(player.UserId))
	local rodVal = pData and pData:FindFirstChild("FishingRod")
	local rodName = rodVal and tostring(rodVal.Value or "") or ""
	if rodName == "" then
		return ""
	end
	local rodInv = pData:FindFirstChild("FishingRodInventory")
	local rodEntry = rodInv and rodInv:FindFirstChild(rodName)
	local skillFolder = rodEntry and rodEntry:FindFirstChild("Skill")
	if not skillFolder then
		return ""
	end
	local skillMap = {}
	for _, item in ipairs(skillFolder:GetChildren()) do
		if item:IsA("StringValue") and item.Value ~= "" then
			skillMap[item.Name] = tostring(item.Value)
		end
	end
	local parts = {}
	local seen = {}
	for _, key in ipairs({ "Z", "X", "C", "V" }) do
		seen[key] = true
		if skillMap[key] then
			table.insert(parts, key .. ": " .. skillMap[key])
		end
	end
	for key, val in pairs(skillMap) do
		if not seen[key] then
			table.insert(parts, key .. ": " .. val)
		end
	end
	return table.concat(parts, "  |  ")
end

function clearSkillESP()
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char then
			for _, partName in ipairs({ "Head", "HumanoidRootPart" }) do
				local part = char:FindFirstChild(partName)
				local esp = part and part:FindFirstChild("StarCrowSkillESP")
				if esp then
					esp:Destroy()
				end
			end
		end
	end
end

function updateSkillESP()
	if not Config.ESPSkills then
		return
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if head and hum then
				local esp = head:FindFirstChild("StarCrowSkillESP")
				local summary = hum.Health > 0 and getPlayerSkillText(player) or ""
				if summary ~= "" then
					if not esp then
						esp = Instance.new("BillboardGui")
						esp.Name = "StarCrowSkillESP"
						esp.Adornee = head
						esp.Size = UDim2.new(0, 420, 0, 40)
						esp.StudsOffset = Vector3.new(0, 3.8, 0)
						esp.AlwaysOnTop = true
						esp.MaxDistance = math.huge
						esp.ResetOnSpawn = false
						local text = Instance.new("TextLabel")
						text.Name = "SkillText"
						text.Parent = esp
						text.Size = UDim2.new(1, 0, 1, 0)
						text.BackgroundTransparency = 1
						text.Font = Enum.Font.GothamBold
						text.TextSize = 13
						text.TextColor3 = Color3.fromRGB(225, 110, 255)
						text.TextStrokeTransparency = 0
						text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
						text.TextWrapped = true
						esp.Parent = head
					end
					esp.SkillText.Text = summary
				elseif esp then
					esp:Destroy()
				end
			end
		end
	end
end

function FindAllGodSpirits()
	local results = {}
	local seen = {}

	local function resolveEntityTarget(desc)
		local part = GetModelPart(desc)
		if part and part:IsDescendantOf(workspace) then
			return part.Position, part.CFrame, part, desc
		end
		if desc:IsA("PVInstance") then
			local ok, cf = pcall(function()
				return desc:GetPivot()
			end)
			if ok and cf and cf.Position.Magnitude > 1 then
				return cf.Position, cf, nil, desc
			end
		end
		return nil, nil, nil, nil
	end

	local function checkObj(desc)
		if not desc or desc:IsA("Folder") then
			return
		end
		if not (desc:IsA("Model") or desc:IsA("BasePart")) then
			return
		end
		local dName = tostring(desc.Name or "")
		local aName = tostring(desc:GetAttribute("Name") or "")
		if dName == "God" or dName == "Lamp" or aName == "God" or aName == "Lamp" then
			return
		end
		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))

		local col = nil
		if string.find(dLower, "yellow", 1, true) or string.find(aLower, "yellow", 1, true) then
			col = "yellow"
		elseif string.find(dLower, "green", 1, true) or string.find(aLower, "green", 1, true) then
			col = "green"
		elseif string.find(dLower, "blue", 1, true) or string.find(aLower, "blue", 1, true) then
			col = "blue"
		end

		local isInsideGod = false
		local p = desc.Parent
		while p and p ~= workspace do
			if p.Name == "God" then
				isInsideGod = true
				break
			end
			p = p.Parent
		end

		if not col and isInsideGod then
			col = dLower ~= "" and dLower or "yellow"
		end

		if col and not seen[col] then
			local pos, cf, part, obj = resolveEntityTarget(desc)
			if pos then
				seen[col] = true
				table.insert(results, {
					name = (dName ~= "" and dName ~= "God") and dName or col,
					part = part,
					obj = obj,
					pos = pos,
					cf = cf,
					lower = col,
				})
			end
		end
	end

	local npcGod = workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("God")
	if npcGod then
		for _, child in ipairs(npcGod:GetChildren()) do
			checkObj(child)
		end
		if #results > 0 then
			return results
		end
	end

	local godFolder = workspace:FindFirstChild("God")
	if godFolder then
		for _, child in ipairs(godFolder:GetChildren()) do
			checkObj(child)
		end
		if #results > 0 then
			return results
		end
	end

	local gsFolder = workspace:FindFirstChild("GodSpirit")
	if gsFolder then
		for _, child in ipairs(gsFolder:GetChildren()) do
			checkObj(child)
		end
		if #results > 0 then
			return results
		end
	end

	return results
end

function FindGodSpiritPart()
	local all = FindAllGodSpirits()
	if #all > 0 then
		return all[1].part, all[1].name, all[1].lower, all[1].cf
	end
	return nil
end

function FindSpecialEntities()
	local candidatesMaoshan = {}
	local candidatesTaoist = {}

	local function checkCandidate(desc, folderName)
		if not desc or desc:IsA("Folder") then
			return
		end
		if not (desc:IsA("Model") or desc:IsA("BasePart")) then
			return
		end
		local dName = tostring(desc.Name or "")
		local aName = tostring(desc:GetAttribute("Name") or "")
		if dName == "God" or dName == "Lamp" or (dName == "" and aName == "") then
			return
		end
		local part = GetModelPart(desc)
		local pos = nil
		local cf = nil
		if part and part:IsDescendantOf(workspace) then
			pos = part.Position
			cf = part.CFrame
		elseif desc:IsA("PVInstance") then
			local ok, pcf = pcall(function()
				return desc:GetPivot()
			end)
			if ok and pcf and pcf.Position.Magnitude > 1 then
				pos = pcf.Position
				cf = pcf
			end
		end
		if not pos then
			return
		end

		local dLower = string.lower(string.gsub(dName, "%s+", ""))
		local aLower = string.lower(string.gsub(aName, "%s+", ""))

		local isMao = string.find(dLower, "maoshan", 1, true)
			or string.find(dLower, "maosan", 1, true)
			or string.find(aLower, "maoshan", 1, true)
			or string.find(aLower, "maosan", 1, true)

		local isTao = string.find(dLower, "taoist", 1, true)
			or string.find(dLower, "taosi", 1, true)
			or string.find(aLower, "taoist", 1, true)
			or string.find(aLower, "taosi", 1, true)

		if not isMao and not isTao then
			for _, attrVal in pairs(desc:GetAttributes()) do
				local valLower = string.lower(string.gsub(tostring(attrVal), "%s+", ""))
				if string.find(valLower, "maoshan", 1, true) or string.find(valLower, "maosan", 1, true) then
					isMao = true
					break
				elseif string.find(valLower, "taoist", 1, true) or string.find(valLower, "taosi", 1, true) then
					isTao = true
					break
				end
			end
		end

		if isMao then
			table.insert(candidatesMaoshan, { part = part, pos = pos, cf = cf, folder = folderName, obj = desc })
		elseif isTao then
			table.insert(candidatesTaoist, { part = part, pos = pos, cf = cf, folder = folderName, obj = desc })
		end
	end

	local wsNPC = workspace:FindFirstChild("NPC")
	if wsNPC then
		for _, desc in ipairs(wsNPC:GetDescendants()) do
			checkCandidate(desc, "NPC")
		end
	end

	local finalMaoshan = candidatesMaoshan[1] or nil
	local finalTaoist = candidatesTaoist[1] or nil

	local godSpirits = FindAllGodSpirits()
	return finalMaoshan, finalTaoist, godSpirits
end

ActiveEntityESPs = {}

function destroyEntityESPEntry(entry)
	if not entry then
		return
	end
	if type(entry) == "userdata" then
		pcall(function()
			entry:Destroy()
		end)
		return
	end
	if entry.gui then
		pcall(function()
			entry.gui:Destroy()
		end)
		entry.gui = nil
	end
	if entry.hl then
		pcall(function()
			entry.hl:Destroy()
		end)
		entry.hl = nil
	end
	if entry.att then
		pcall(function()
			entry.att:Destroy()
		end)
		entry.att = nil
	end
end

function applyEntityESP(targetInfo, tag, title)
	if not targetInfo or not targetInfo.pos then
		return
	end
	local entityFill = Color3.fromRGB(170, 50, 255)
	local entityOutline = Color3.fromRGB(225, 165, 255)
	local entityText = Color3.fromRGB(195, 100, 255)
	if tag == "Taoist" then
		entityFill = Color3.fromRGB(255, 215, 0)
		entityOutline = Color3.fromRGB(255, 240, 150)
		entityText = Color3.fromRGB(255, 225, 50)
	elseif tag == "Maoshan" then
		entityFill = Color3.fromRGB(115, 118, 200)
		entityOutline = Color3.fromRGB(165, 170, 255)
		entityText = Color3.fromRGB(140, 145, 240)
	elseif string.find(tag, "blue") then
		entityFill = Color3.fromRGB(0, 150, 255)
		entityOutline = Color3.fromRGB(120, 210, 255)
		entityText = Color3.fromRGB(60, 180, 255)
	elseif string.find(tag, "yellow") then
		entityFill = Color3.fromRGB(255, 230, 0)
		entityOutline = Color3.fromRGB(255, 255, 150)
		entityText = Color3.fromRGB(255, 240, 50)
	elseif string.find(tag, "green") then
		entityFill = Color3.fromRGB(0, 230, 80)
		entityOutline = Color3.fromRGB(140, 255, 170)
		entityText = Color3.fromRGB(60, 255, 110)
	end
	local part = targetInfo.part
	local obj = targetInfo.obj or part
	local pos = targetInfo.pos

	local entry = ActiveEntityESPs[tag]
	if not entry or type(entry) ~= "table" then
		if entry then
			destroyEntityESPEntry(entry)
		end
		entry = {}
		ActiveEntityESPs[tag] = entry
	end

	local adornee = nil
	if part and part:IsDescendantOf(workspace) then
		adornee = part
		if entry.att then
			pcall(function()
				entry.att:Destroy()
			end)
			entry.att = nil
		end
	else
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			if not (entry.att and entry.att.Parent == terrain) then
				local att = Instance.new("Attachment")
				att.Name = "StarCrowEntityAtt_" .. tag
				att.Parent = terrain
				entry.att = att
			end
			entry.att.WorldPosition = pos
			adornee = entry.att
		end
	end

	if entry.hl then
		pcall(function()
			entry.hl:Destroy()
		end)
		entry.hl = nil
	end

	if adornee then
		if not (entry.gui and entry.gui.Parent) then
			local esp = Instance.new("BillboardGui")
			esp.Name = "StarCrowEntityESP"
			esp.Size = UDim2.new(0, 220, 0, 26)
			esp.StudsOffset = Vector3.new(0, 3.5, 0)
			esp.AlwaysOnTop = true
			esp.MaxDistance = math.huge
			local text = Instance.new("TextLabel")
			text.Name = "NameText"
			text.Parent = esp
			text.Size = UDim2.new(1, 0, 1, 0)
			text.BackgroundTransparency = 1
			text.TextScaled = false
			text.TextSize = 13
			text.Font = Enum.Font.GothamBold
			text.TextColor3 = entityText
			text.TextStrokeTransparency = 0
			text.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			text.TextXAlignment = Enum.TextXAlignment.Center
			entry.gui = esp
		end
		entry.gui.Adornee = adornee
		if entry.gui.Parent ~= adornee then
			entry.gui.Parent = adornee
		end
		local nameLabel = entry.gui:FindFirstChild("NameText")
		if nameLabel then
			nameLabel.TextColor3 = entityText
			nameLabel.Text = title
		end
	end
end

function clearEntityESP(tag)
	if tag then
		if tag == "GodSpirit" then
			for k, entry in pairs(ActiveEntityESPs) do
				if string.find(k, "GodSpirit_") then
					destroyEntityESPEntry(entry)
					ActiveEntityESPs[k] = nil
				end
			end
		else
			if ActiveEntityESPs[tag] then
				destroyEntityESPEntry(ActiveEntityESPs[tag])
				ActiveEntityESPs[tag] = nil
			end
		end
	else
		for k, entry in pairs(ActiveEntityESPs) do
			destroyEntityESPEntry(entry)
			ActiveEntityESPs[k] = nil
		end
	end
end

function updateEntityESP(finalMaoshan, finalTaoist, godSpirits)
	if Config.ESPMaoshan and finalMaoshan then
		applyEntityESP(finalMaoshan, "Maoshan", "Maoshan")
	else
		clearEntityESP("Maoshan")
	end

	if Config.ESPTaoist and finalTaoist then
		applyEntityESP(finalTaoist, "Taoist", "Taoist")
	else
		clearEntityESP("Taoist")
	end

	if Config.ESPGodSpirit and #godSpirits > 0 then
		local currentKeys = {}
		for _, g in ipairs(godSpirits) do
			local tag = "GodSpirit_" .. g.lower
			currentKeys[tag] = true
			local dispName = g.lower == "yellow" and "Yellow"
				or (g.lower == "green" and "Green" or (g.lower == "blue" and "Blue" or (string.upper(string.sub(g.lower, 1, 1)) .. string.sub(g.lower, 2))))
			applyEntityESP(g, tag, dispName)
		end
		for k, _ in pairs(ActiveEntityESPs) do
			if string.find(k, "GodSpirit_") and not currentKeys[k] then
				clearEntityESP(k)
			end
		end
	else
		for k, _ in pairs(ActiveEntityESPs) do
			if string.find(k, "GodSpirit_") then
				clearEntityESP(k)
			end
		end
	end
end

GetNormalBuyRodOptions, GetSecretBuyRodOptions, DoBuyRodByChoice, updateSecretRodESP, clearSecretRodESP, TeleportToSecretRod, GetSecretRodNames = nil

do
	local NormalRodDefs = {
		{ name = "Bamboo Rod", price = 100, seller = "Beginning Isle's Rod Seller", island = "Beginning Isle" },
		{ name = "Iron Hook Rod", price = 500, seller = "Beginning Isle's Rod Seller", island = "Beginning Isle" },
		{ name = "Steel Rod", price = 1000, seller = "Beginning Isle's Rod Seller", island = "Beginning Isle" },
		{ name = "Enchanted Steel Rod", price = 2000, seller = "Beginning Isle's Rod Seller", island = "Beginning Isle" },
		{ name = "Alloy Rod", price = 5000, seller = "Bamboo Isle's Rod Seller", island = "Bamboo Isle" },
		{ name = "Emerald Rod", price = 10000, seller = "Bamboo Isle's Rod Seller", island = "Bamboo Isle" },
		{ name = "Bloodfire Rod", price = 20000, seller = "Bamboo Isle's Rod Seller", island = "Bamboo Isle" },
		{ name = "Triple Steel Rod", price = 100000, seller = "Fallout Isle's Rod Seller", island = "Fallout Isle" },
		{ name = "Golden Rod", price = 200000, seller = "Fallout Isle's Rod Seller", island = "Fallout Isle" },
		{ name = "Grandmaster Steel Rod", price = 250000, seller = "Sovereign Isle's Rod Seller", island = "Sovereign Isle" },
		{ name = "Grandmaster Emerald Rod", price = 500000, seller = "Sovereign Isle's Rod Seller", island = "Sovereign Isle" },
		{ name = "Grandmaster Golden Rod", price = 1000000, seller = "Sovereign Isle's Rod Seller", island = "Sovereign Isle" },
		{ name = "Inferno Rod", price = 1500000, seller = "Sovereign Isle's Rod Seller", island = "Sovereign Isle" },
		{ name = "Steel Spine Rod", price = 1500000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Golden Spine Rod", price = 2000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Platinum Spine Rod", price = 3000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Diamond Spine Rod", price = 4000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Gravisteel Rod", price = 5000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Auric Gravity Rod", price = 6000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Inferno Gravity Rod", price = 7000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Cryo Gravity Rod", price = 8000000, seller = "Frost Isle's Rod Seller", island = "Frost Isle" },
		{ name = "Thunder Thorn Rod", price = 10000000, seller = "Coconut Isle's Rod Dealer", island = "Coconut Isle" },
		{ name = "Soul Thorn Rod", price = 20000000, seller = "Coconut Isle's Rod Dealer", island = "Coconut Isle" },
		{ name = "Starlight Rod", price = 60000000, seller = "Amber Isle's Rod Seller", island = "Amber Isle" },
	}

	local SecretRodDefs = {
		{ name = "Ascendant Bamboo Rod", price = 15 },
		{ name = "Blazeshark Rod", price = 35 },
		{ name = "Lifebloom Rod", price = 75 },
		{ name = "Anchorbound Rod", price = 200 },
		{ name = "Demonic Rod", price = 300 },
		{ name = "Kraken Rod", price = 500 },
		{ name = "Legacy Rod", price = nil },
	}

	local SecretRodFallbackCFrames = {
		["Anchorbound Rod"] = CFrame.new(-1208.55396, 56.3270988, 1646.20764),
		["Ascendant Bamboo Rod"] = CFrame.new(-1360.65027, 140.561218, 31.0494728),
		["Blazeshark Rod"] = CFrame.new(-8.43965149, 53.8742065, 6.65357065),
		["Demonic Rod"] = CFrame.new(1181.90454, 82.8990021, -1243.75549),
		["Kraken Rod"] = CFrame.new(1543.79529, 73.4329834, 1490.93457),
		["Lifebloom Rod"] = CFrame.new(-114.889297, 74.8509827, -1533.19177),
	}

	local RodChoiceLookup = {}
	local ActiveSecretRodESPs = {}

	local function SanitizeUIText(str)
		return tostring(str or ""):gsub("[%(%)]", "")
	end

	local function NormalizeAlphaNum(s)
		return string.lower(tostring(s or "")):gsub("[^%w]", "")
	end

	local function FindRodSellerNPC(sellerName)
		if not sellerName or sellerName == "" then
			return nil
		end
		local targetNorm = NormalizeAlphaNum(sellerName)
		local npcRoot = workspace:FindFirstChild("NPC")
		local buyRodFolder = npcRoot and npcRoot:FindFirstChild("BuyFishingRod")
		local searchRoots = {}
		if buyRodFolder then
			table.insert(searchRoots, buyRodFolder)
		end
		if npcRoot then
			table.insert(searchRoots, npcRoot)
		end
		table.insert(searchRoots, workspace)

		for _, root in ipairs(searchRoots) do
			local exact = root:FindFirstChild(sellerName, true)
			if exact and (exact:IsA("Model") or exact:IsA("BasePart")) then
				return exact
			end
			for _, desc in ipairs(root:GetDescendants()) do
				if desc:IsA("Model") or desc:IsA("BasePart") then
					local dNorm = NormalizeAlphaNum(desc.Name)
					if dNorm == targetNorm or (targetNorm ~= "" and string.find(dNorm, targetNorm, 1, true)) then
						return desc
					end
				end
			end
		end
		return nil
	end

	local function ResolveObjectWorldPos(obj)
		if not obj then
			return nil, nil
		end
		local part = GetModelPart(obj)
		if part then
			return part.Position, part
		end
		if obj:IsA("PVInstance") then
			local ok, pivotCF = pcall(function()
				return obj:GetPivot()
			end)
			if ok and pivotCF and pivotCF.Position.Magnitude > 1 then
				return pivotCF.Position, nil
			end
		end
		for _, desc in ipairs(obj:GetDescendants()) do
			if desc:IsA("Attachment") then
				return desc.WorldPosition, nil
			elseif desc:IsA("CFrameValue") and desc.Value.Position.Magnitude > 1 then
				return desc.Value.Position, nil
			elseif desc:IsA("Vector3Value") and desc.Value.Magnitude > 1 then
				return desc.Value, nil
			end
		end
		return nil, nil
	end

	local function ResolveSecretRodPosition(rodName, rodObj)
		local folder = workspace:FindFirstChild("SecretRod")
		local obj = rodObj or (folder and folder:FindFirstChild(rodName))
		local pos, part = ResolveObjectWorldPos(obj)
		if pos then
			return pos, part, obj
		end
		local fb = SecretRodFallbackCFrames[rodName]
		if fb then
			return fb.Position, nil, obj
		end
		return nil, nil, obj
	end

	GetNormalBuyRodOptions = function()
		local options = {}
		for _, def in ipairs(NormalRodDefs) do
			local meta = {
				kind = "normal",
				name = def.name,
				price = def.price,
				seller = def.seller,
				island = def.island,
				label = def.name,
			}
			RodChoiceLookup[def.name] = meta
			table.insert(options, def.name)
		end
		return options
	end

	GetSecretBuyRodOptions = function()
		local seen = {}
		local entries = {}
		for _, def in ipairs(SecretRodDefs) do
			seen[def.name] = true
			table.insert(entries, { name = def.name, price = def.price })
		end
		local folder = workspace:FindFirstChild("SecretRod")
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child.Name ~= "" and not seen[child.Name] then
					seen[child.Name] = true
					table.insert(entries, { name = child.Name, price = nil })
				end
			end
		end
		table.sort(entries, function(a, b)
			local pa = a.price or math.huge
			local pb = b.price or math.huge
			if pa ~= pb then
				return pa < pb
			end
			return a.name < b.name
		end)
		local options = {}
		for _, item in ipairs(entries) do
			local meta = {
				kind = "secret",
				name = item.name,
				price = item.price,
				label = item.name,
			}
			RodChoiceLookup[item.name] = meta
			table.insert(options, item.name)
		end
		return options
	end

	DoBuyRodByChoice = function(choiceStr, fallbackKind)
		local raw = tostring(choiceStr or "")
		if raw == "" then
			return
		end
		if next(RodChoiceLookup) == nil then
			GetNormalBuyRodOptions()
			GetSecretBuyRodOptions()
		end
		local strippedName = string.match(raw, "^(.-)%s+%-%s+") or raw
		local meta = RodChoiceLookup[raw] or RodChoiceLookup[strippedName]
		if not meta then
			meta = {
				kind = fallbackKind or "normal",
				name = strippedName,
			}
		end

		task.spawn(function()
			local boughtOk = false
			local failMsg = nil

			local ok, err = pcall(function()
				local buyEv = Events:FindFirstChild("BuyFishingRod") or Events:WaitForChild("BuyFishingRod", 3)
				if buyEv then
					if buyEv:IsA("RemoteEvent") then
						buyEv:FireServer(meta.name)
					elseif buyEv:IsA("RemoteFunction") then
						buyEv:InvokeServer(meta.name)
					end
					boughtOk = true
				else
					failMsg = "Remote BuyFishingRod not found"
				end
			end)

			if ok and boughtOk then
				Fluent:Notify({
					Title = "Buy Rod",
					Content = SanitizeUIText("Bought " .. meta.name),
					Duration = 2.5,
				})
			else
				Fluent:Notify({
					Title = "Buy Rod",
					Content = SanitizeUIText(failMsg or tostring(err)),
					Duration = 3,
				})
			end
		end)
	end

	local function destroyESPEntry(entry)
		if not entry then
			return
		end
		if entry.gui then
			pcall(function()
				entry.gui:Destroy()
			end)
		end
		if entry.hl then
			pcall(function()
				entry.hl:Destroy()
			end)
		end
		if entry.att then
			pcall(function()
				entry.att:Destroy()
			end)
		end
	end

	clearSecretRodESP = function()
		for k, entry in pairs(ActiveSecretRodESPs) do
			destroyESPEntry(entry)
			ActiveSecretRodESPs[k] = nil
		end
	end

	updateSecretRodESP = function()
		if not Config.ESPSecretRod then
			clearSecretRodESP()
			return
		end
		local folder = workspace:FindFirstChild("SecretRod")
		local targets = {}
		local seenNames = {}
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if child.Name ~= "" then
					seenNames[child.Name] = true
					table.insert(targets, { name = child.Name, obj = child })
				end
			end
		end
		for rodName, _ in pairs(SecretRodFallbackCFrames) do
			if not seenNames[rodName] then
				seenNames[rodName] = true
				table.insert(targets, { name = rodName, obj = nil })
			end
		end

		local rodFill = Color3.fromRGB(255, 30, 30)
		local rodOutline = Color3.fromRGB(255, 120, 120)
		local rodText = Color3.fromRGB(255, 50, 50)
		local activeKeys = {}

		for _, item in ipairs(targets) do
			local rodName = item.name
			local pos, part, obj = ResolveSecretRodPosition(rodName, item.obj)
			if pos then
				activeKeys[rodName] = true
				local entry = ActiveSecretRodESPs[rodName]
				if not entry then
					entry = {}
					ActiveSecretRodESPs[rodName] = entry
				end

				local adornee = nil
				if part and part:IsDescendantOf(workspace) then
					adornee = part
					if entry.att then
						pcall(function()
							entry.att:Destroy()
						end)
						entry.att = nil
					end
				else
					local terrain = workspace:FindFirstChildOfClass("Terrain")
					if terrain then
						if not (entry.att and entry.att.Parent == terrain) then
							local att = Instance.new("Attachment")
							att.Name = "StarCrowSecretRodAtt_" .. rodName
							att.Parent = terrain
							entry.att = att
						end
						entry.att.WorldPosition = pos
						adornee = entry.att
					end
				end

				if entry.hl then
					pcall(function()
						entry.hl:Destroy()
					end)
					entry.hl = nil
				end

				if adornee then
					if not (entry.gui and entry.gui.Parent) then
						local bb = Instance.new("BillboardGui")
						bb.Name = "StarCrowSecretRodESP"
						bb.Size = UDim2.new(0, 220, 0, 24)
						bb.StudsOffset = Vector3.new(0, 3.5, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = math.huge

						local nameLbl = Instance.new("TextLabel")
						nameLbl.Name = "NameText"
						nameLbl.Size = UDim2.new(1, 0, 1, 0)
						nameLbl.BackgroundTransparency = 1
						nameLbl.TextScaled = false
						nameLbl.TextSize = 13
						nameLbl.Font = Enum.Font.GothamBold
						nameLbl.TextColor3 = rodText
						nameLbl.TextStrokeTransparency = 0
						nameLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
						nameLbl.TextXAlignment = Enum.TextXAlignment.Center
						nameLbl.Parent = bb

						entry.gui = bb
					end

					entry.gui.Adornee = adornee
					if entry.gui.Parent ~= adornee then
						entry.gui.Parent = adornee
					end

					local nameLbl = entry.gui:FindFirstChild("NameText")
					if nameLbl then
						nameLbl.TextColor3 = rodText
						nameLbl.Text = SanitizeUIText(rodName)
					end
				end
			end
		end

		for k, entry in pairs(ActiveSecretRodESPs) do
			if not activeKeys[k] then
				destroyESPEntry(entry)
				ActiveSecretRodESPs[k] = nil
			end
		end
	end

	GetSecretRodNames = function()
		local list = {}
		local seen = {}
		for _, def in ipairs(SecretRodDefs) do
			if not seen[def.name] then
				seen[def.name] = true
				table.insert(list, def.name)
			end
		end
		local folder = workspace:FindFirstChild("SecretRod")
		if folder then
			for _, child in ipairs(folder:GetChildren()) do
				if not seen[child.Name] then
					seen[child.Name] = true
					table.insert(list, child.Name)
				end
			end
		end
		table.sort(list)
		return list
	end

	TeleportToSecretRod = function(rodName)
		local char = LocalPlayer.Character or cachedChar
		local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
		if not hrp then
			pcall(function()
				Fluent:Notify({
					Title = "Secret Rod",
					Content = "Character not found!",
					Duration = 3,
				})
			end)
			return false
		end

		local folder = workspace:FindFirstChild("SecretRod")
		local rodObj = folder and folder:FindFirstChild(rodName)
		if not rodObj then
			rodObj = workspace:FindFirstChild(rodName, true)
		end

		local targetCF = nil
		if rodObj then
			local part = GetModelPart(rodObj)
			if part then
				targetCF = part.CFrame + Vector3.new(0, 3, 0)
			elseif rodObj:IsA("PVInstance") then
				local ok, piv = pcall(function()
					return rodObj:GetPivot()
				end)
				if ok and piv then
					targetCF = piv + Vector3.new(0, 3, 0)
				end
			end
		end

		if not targetCF and SecretRodFallbackCFrames[rodName] then
			targetCF = SecretRodFallbackCFrames[rodName] + Vector3.new(0, 3, 0)
		end

		if not targetCF then
			pcall(function()
				Fluent:Notify({
					Title = "Secret Rod",
					Content = rodName .. " not found in server!",
					Duration = 3,
				})
			end)
			return false
		end

		pcall(function()
			hrp.AssemblyLinearVelocity = Vector3.zero
		end)
		hrp.CFrame = targetCF
		pcall(function()
			Fluent:Notify({
				Title = "Secret Rod",
				Content = "Teleported to " .. rodName .. "!",
				Duration = 3,
			})
		end)
		return true
	end
end

task.spawn(function()
	while task.wait(0.4) do
		if Config.ESPEnabled then
			updateESP()
		end
		if Config.ESPSkills then
			updateSkillESP()
		end
	end
end)

lastSellTime = 0
lastBuyBaitTime = 0

function IsFishInventoryFull()
	local inv = PlayerData and PlayerData:FindFirstChild("Inventory")
	-- sức chứa thật của túi, tự đổi khi có x2 Inventory Slots
	local limit = PlayerData and PlayerData:FindFirstChild("InventoryLimit")
	local maxFish = limit and tonumber(limit.Value)
	if not inv or not maxFish or maxFish <= 0 then
		return false, 0
	end
	-- đếm cá trong túi (bỏ mồi) và cá trên thanh hotbar; cá Favorite vẫn chiếm chỗ
	local baits = Info and Info:FindFirstChild("Bait")
	local count, sellable = 0, 0
	local function addFish(itemName)
		count = count + 1
		if not string.find(itemName, "| Favorite", 1, true) then
			sellable = sellable + 1
		end
	end
	for _, child in ipairs(inv:GetChildren()) do
		if not (baits and baits:FindFirstChild(GetFishNameFromItem(child.Name))) then
			addFish(child.Name)
		end
	end
	local hotbar = PlayerData:FindFirstChild("Hotbar")
	if hotbar then
		for _, slot in ipairs(hotbar:GetChildren()) do
			local value = slot:FindFirstChild("ValueName")
			-- cá có dạng "Tên | Cân nặng"
			if value and string.find(value.Value, " | ", 1, true) then
				addFish(value.Value)
			end
		end
	end
	return count >= maxFish and sellable > 0, sellable
end
RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes")

function FindRemote(name)
	return Events:FindFirstChild(name) or (RemotesFolder and RemotesFolder:FindFirstChild(name))
end

function FireOrInvokeEvent(ev, ...)
	if not ev then
		return false
	end
	local args = { ... }
	local ok = pcall(function()
		if ev:IsA("RemoteEvent") then
			ev:FireServer(unpack(args))
		elseif ev:IsA("RemoteFunction") then
			ev:InvokeServer(unpack(args))
		end
	end)
	return ok
end

function DoBuyBait(baitName, amount)
	if not baitName or baitName == "" then
		return
	end
	local amt = math.max(1, math.floor(tonumber(amount) or 1))
	local buyEvent = FindRemote("BuyBait")
		or FindRemote("Bait")
		or FindRemote("PurchaseBait")
		or FindRemote("BaitShop")
		or FindRemote("BuyItem")
	if buyEvent then
		FireOrInvokeEvent(buyEvent, baitName, amt)
	else
		pcall(function()
			CraftBaitEvent:FireServer(baitName, amt)
		end)
	end
end

-- đóng hộp thoại của Nana sau khi bán X2 (bấm *Leave*, không được thì ẩn)
function CloseSellDialogue()
	pcall(function()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		local menu = mg and mg:FindFirstChild("Menu")
		local dialogue = menu and menu:FindFirstChild("Dialogue")
		if not dialogue then
			return
		end
		-- chờ tối đa 3 giây cho hộp thoại hiện ra
		local start = os.clock()
		while not dialogue.Visible and os.clock() - start < 3 do
			task.wait(0.1)
		end
		if not dialogue.Visible then
			return
		end
		task.wait(0.3)
		for _, d in ipairs(mg:GetDescendants()) do
			if (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Visible and string.find(d.Text, "Leave", 1, true) then
				local btn = d:IsA("TextButton") and d or d:FindFirstAncestorWhichIsA("GuiButton")
				if btn then
					local clicked = false
					for _, sName in ipairs({ "MouseButton1Click", "Activated", "MouseButton1Down" }) do
						if not clicked and getconnections then
							for _, conn in pairs(getconnections(btn[sName])) do
								conn:Fire()
								clicked = true
							end
						end
					end
					if not clicked and firesignal then
						firesignal(btn.MouseButton1Click)
					end
					break
				end
			end
		end
		task.wait(0.5)
		if dialogue.Visible then
			dialogue.Visible = false
		end
	end)
end

task.spawn(function()
	while task.wait(0.8) do
		if Config.AutoSell then
			local shouldSell = false
			local now = os.clock()
			if Config.AutoSellMethod == "Spam" then
				if now - lastSellTime >= 1 then
					shouldSell = true
				end
			elseif Config.AutoSellMethod == "Delay" then
				local delaySec = math.clamp(tonumber(Config.SellDelay) or 1, 1, 10) * 60
				if now - lastSellTime >= delaySec then
					shouldSell = true
				end
			end
			if shouldSell then
				lastSellTime = now
				pcall(function()
					SellFish:FireServer("All")
				end)
			end
		end
		local method = Config.AutoSellMethod
		if Config.AutoSell and (method == "Sell Full" or method == "Sell Full X2") and os.clock() - lastSellTime >= 10 then
			-- đếm lại lần 2 sau 2 giây rồi mới bán
			if IsFishInventoryFull() then
				task.wait(2)
				if Config.AutoSell and Config.AutoSellMethod == method and IsFishInventoryFull() then
					if method == "Sell Full" then
						lastSellTime = os.clock()
						pcall(function()
							SellFish:FireServer("All")
						end)
					else
						-- X2 cần 100 Crystal, không đủ thì không bán
						local crystal = PlayerData:FindFirstChild("Crystal")
						if crystal and (tonumber(crystal.Value) or 0) >= 100 then
							lastSellTime = os.clock()
							local _, before = IsFishInventoryFull()
							pcall(function()
								local ev = Events:WaitForChild("ChooseDialogueOption", 9)
								ev:FireServer("SellFish", 2, "X2Money")
								task.wait(0.5)
								ev:FireServer("SellFish", 1, "SellAllX2")
							end)
							CloseSellDialogue()
							task.wait(5)
							-- bán xong mà vẫn đầy: tắt để không mất Crystal liên tục
							local _, after = IsFishInventoryFull()
							if before and before > 0 and after >= before then
								Config.AutoSell = false
								pcall(function()
									AutoSellToggleObject:SetValue(false)
								end)
								warn("Sell Full X2 da tat: ban xong ma so ca khong giam")
							end
						end
					end
				end
			end
		end
		if Config.AutoBuyBait and Config.SelectedBuyBait ~= "" then
			local delaySec = math.max(1, tonumber(Config.BuyBaitDelay) or 1) * 60
			local now = os.clock()
			if now - lastBuyBaitTime >= delaySec then
				lastBuyBaitTime = now
				DoBuyBait(Config.SelectedBuyBait, Config.BuyBaitAmount)
			end
		end
		if Config.AutoCraftBait and Config.SelectedBait ~= "" then
			pcall(function()
				CraftBaitEvent:FireServer(
					Config.SelectedBait,
					math.max(1, math.floor(tonumber(Config.BaitAmount) or 1))
				)
			end)
		end
	end
end)

lastTicketQuestTime = 0
ChooseDialogueOption = Events:WaitForChild("ChooseDialogueOption", 9e9)

function HideTicketDialogueUI()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local mg = pg and pg:FindFirstChild("MainGui")
	local menu = mg and mg:FindFirstChild("Menu")
	local dialogue = menu and menu:FindFirstChild("Dialogue")
	if dialogue and dialogue.Visible then
		local nameLabel = dialogue:FindFirstChild("Name", true)
			or dialogue:FindFirstChild("NPCName", true)
			or dialogue:FindFirstChild("Title", true)
		local dName = nameLabel and tostring(nameLabel.Text) or ""
		if dName == "" or string.find(dName, "Ticket", 1, true) or string.find(dName, "Giver", 1, true) then
			dialogue.Visible = false
		end
	end
end

function GetTicketQuestGiverPart()
	local npcFolder = workspace:FindFirstChild("NPC")
	local funcFolder = npcFolder and npcFolder:FindFirstChild("Function")
	local giver = funcFolder and funcFolder:FindFirstChild("Ticket Quest Giver")
	if giver then
		return giver
	end
	return workspace:WaitForChild("NPC", 9e9):WaitForChild("Function", 9e9):WaitForChild("Ticket Quest Giver", 9e9)
end

function GetActiveTicketQuest()
	local pData = PlayerData
	if not pData then
		return nil
	end
	local qFolder = pData:FindFirstChild("Quest")
	local mainFolder = qFolder and qFolder:FindFirstChild("Main")
	if mainFolder then
		local tq = mainFolder:FindFirstChild("Hard Ticket Quest")
			or mainFolder:FindFirstChild("Easy Ticket Quest")
			or mainFolder:FindFirstChild("Ticket Quest")
		if tq then
			return tq
		end
	end
	for _, child in ipairs(pData:GetChildren()) do
		if
			child:IsA("Folder")
			and (child.Name == "Hard Ticket Quest" or child.Name == "Easy Ticket Quest" or child.Name == "Ticket Quest")
		then
			return child
		end
	end
	return nil
end

function IsTicketQuestCompleted(tq)
	if not tq then
		return false
	end
	local infoMain = Info and Info:FindFirstChild("MainQuest")
	local questInfo = nil
	if infoMain and infoMain:FindFirstChild(tq.Name) then
		pcall(function()
			questInfo = require(infoMain[tq.Name])
		end)
	end

	local hasObjectives = false
	for _, child in ipairs(tq:GetChildren()) do
		if child:IsA("NumberValue") then
			hasObjectives = true
			local targetVal = nil
			if questInfo and questInfo[tonumber(child.Name)] then
				targetVal = tonumber(questInfo[tonumber(child.Name)][2])
			elseif tq:FindFirstChild("Objective") then
				local objVal = tq.Objective:FindFirstChild(child.Name)
				if objVal and objVal:IsA("StringValue") then
					local parts = string.split(objVal.Value, ",")
					targetVal = tonumber(parts[2])
				end
			end

			if targetVal and child.Value < targetVal then
				return false
			end
		end
	end
	return hasObjectives
end

function GetTicketQuestState()
	local tq = GetActiveTicketQuest()
	if not tq then
		return "none"
	end
	if IsTicketQuestCompleted(tq) then
		return "completed"
	else
		return "in_progress"
	end
end

StepSmartTicketQuest, AutoTicketQuestToggleObj, ResetTicketLimit = nil
;(function()
	local questCooldownUntil = 0
	local lastAcceptAttempt = 0
	local lastTurnInAttempt = 0
	local lastRecordedCooldownText = ""
	local dailyLimitReached = false
	local limitReachedDateStr = nil
	local lastLimitNotificationTick = 0

	function ResetTicketLimit()
		dailyLimitReached = false
		limitReachedDateStr = nil
		lastLimitNotificationTick = 0
		questCooldownUntil = 0
	end

	local function CheckUtcDayReset()
		if not dailyLimitReached then
			return
		end
		local curDateStr = os.date("!%Y-%m-%d", os.time())
		if limitReachedDateStr and curDateStr ~= limitReachedDateStr then
			dailyLimitReached = false
			limitReachedDateStr = nil
			questCooldownUntil = 0
			lastAcceptAttempt = 0
			lastTurnInAttempt = 0
			lastRecordedCooldownText = ""
			pcall(function()
				if Fluent and Fluent.Notify then
					Fluent:Notify({
						Title = "Ticket Quest",
						Content = "00:00 UTC reached! Resuming Auto Claim Ticket...",
						Duration = 4,
					})
				end
			end)
		end
	end

	local function IsDailyLimitText(text)
		if not text or text == "" then
			return false
		end
		local lower = string.lower(text)
		if
			string.find(lower, "you've hit the daily limit", 1, true)
			or string.find(lower, "you've hit the daily limid", 1, true)
		then
			return true
		end
		return false
	end

	local function DisableAutoTicketQuest()
		if dailyLimitReached then
			return
		end
		dailyLimitReached = true
		limitReachedDateStr = os.date("!%Y-%m-%d", os.time())
		local now = os.clock()
		if now - lastLimitNotificationTick >= 5 then
			lastLimitNotificationTick = now
			pcall(function()
				if Fluent and Fluent.Notify then
					Fluent:Notify({
						Title = "Ticket Quest",
						Content = "Daily limit reached. Waiting for 00:00 UTC reset...",
						Duration = 4,
					})
				end
			end)
		end
	end

	local function ParseCooldownSeconds(text)
		if not text or text == "" then
			return nil
		end
		local lower = string.lower(text)
		if string.find(lower, "another quest in") or string.find(lower, "take another quest in") then
			local m, s = string.match(lower, "(%d+)%s*:%s*(%d+)")
			if m and s then
				return (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
			end
			local mPart = string.match(lower, "(%d+)%s*m")
			local sPart = string.match(lower, "(%d+)%s*s")
			if mPart or sPart then
				return (tonumber(mPart) or 0) * 60 + (tonumber(sPart) or 0)
			end
		end
		return nil
	end

	local function CheckAndSetCooldown(text)
		if not text or text == "" or dailyLimitReached then
			return
		end
		if IsDailyLimitText(text) then
			DisableAutoTicketQuest()
			return
		end
		if text == lastRecordedCooldownText then
			return
		end
		local sec = ParseCooldownSeconds(text)
		if sec and sec > 0 and sec <= 3600 then
			lastRecordedCooldownText = text
			questCooldownUntil = os.clock() + sec
		end
	end

	local function TurnInTicketQuest(giver)
		local g = giver or GetTicketQuestGiverPart()
		if not g then
			return
		end
		local turnInArgs = {
			[1] = "Ticket Quest Giver",
			[2] = 1,
			[3] = "Quest",
			[4] = {
				[1] = g,
			},
		}
		pcall(function()
			ChooseDialogueOption:FireServer(unpack(turnInArgs))
		end)
		HideTicketDialogueUI()
		lastTurnInAttempt = os.clock()
	end

	local function AcceptTicketQuest(giver)
		local g = giver or GetTicketQuestGiverPart()
		if not g then
			return
		end
		local acceptOption = (Config.TicketQuestMode == "Easy") and "EasyAcceptQuest" or "HardAcceptQuest"
		local acceptIndex = (Config.TicketQuestMode == "Easy") and 1 or 2
		local acceptArgs = {
			[1] = "Ticket Quest Giver",
			[2] = acceptIndex,
			[3] = acceptOption,
			[4] = {
				[1] = g,
				[2] = "Ticket Quest",
			},
		}
		pcall(function()
			ChooseDialogueOption:FireServer(unpack(acceptArgs))
		end)
		HideTicketDialogueUI()
		lastAcceptAttempt = os.clock()
	end

	function StepSmartTicketQuest()
		CheckUtcDayReset()
		if dailyLimitReached then
			return
		end
		local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		local menu = mg and mg:FindFirstChild("Menu")
		local dialogue = menu and menu:FindFirstChild("Dialogue")
		if dialogue and dialogue.Visible then
			for _, d in ipairs(dialogue:GetDescendants()) do
				if d:IsA("TextLabel") and IsDailyLimitText(d.Text) then
					DisableAutoTicketQuest()
					HideTicketDialogueUI()
					return
				end
			end
		end
		local now = os.clock()
		if now < questCooldownUntil then
			return
		end

		local giver = GetTicketQuestGiverPart()
		if not giver then
			return
		end

		local state = GetTicketQuestState()
		if state == "completed" then
			if now - lastTurnInAttempt >= 1.5 then
				TurnInTicketQuest(giver)
				task.wait(0.5)
				AcceptTicketQuest(giver)
			end
		elseif state == "in_progress" then
			return
		else
			if now >= questCooldownUntil and (now - lastAcceptAttempt >= 2) then
				TurnInTicketQuest(giver)
				task.wait(0.4)
				AcceptTicketQuest(giver)
			end
		end
	end

	pcall(function()
		local pg = LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
		if pg then
			pg.DescendantAdded:Connect(function(desc)
				if not Config.AutoTicketQuest or dailyLimitReached then
					return
				end
				if desc:IsA("TextLabel") then
					CheckAndSetCooldown(desc.Text)
					desc:GetPropertyChangedSignal("Text"):Connect(function()
						if not Config.AutoTicketQuest or dailyLimitReached then
							return
						end
						CheckAndSetCooldown(desc.Text)
					end)
				end
			end)
		end
	end)

	pcall(function()
		for _, ev in ipairs(Events:GetChildren()) do
			if ev:IsA("RemoteEvent") then
				ev.OnClientEvent:Connect(function(...)
					if not Config.AutoTicketQuest or dailyLimitReached then
						return
					end
					local args = { ... }
					for _, a in ipairs(args) do
						if type(a) == "string" then
							CheckAndSetCooldown(a)
						elseif type(a) == "table" then
							for _, sub in pairs(a) do
								if type(sub) == "string" then
									CheckAndSetCooldown(sub)
								end
							end
						end
					end
				end)
			end
		end
	end)

	pcall(function()
		local startDialogueEvent = Events:FindFirstChild("StartDialogue")
		if startDialogueEvent and startDialogueEvent:IsA("RemoteEvent") then
			startDialogueEvent.OnClientEvent:Connect(function(dialogueName, npcModel, dialogueData)
				if not Config.AutoTicketQuest or dailyLimitReached then
					return
				end
				if
					tostring(dialogueName) == "Ticket Quest Giver"
					or (npcModel and npcModel.Name == "Ticket Quest Giver")
				then
					HideTicketDialogueUI()
					if type(dialogueData) == "table" and type(dialogueData[1]) == "string" then
						CheckAndSetCooldown(dialogueData[1])
					end
				end
			end)
		end
	end)
end)()

function GetZengTianguoPart()
	local npcFolder = workspace:FindFirstChild("NPC")
	local funcFolder = npcFolder and npcFolder:FindFirstChild("Function")
	local giver = funcFolder and funcFolder:FindFirstChild("Zeng Tianguo")
	if giver then
		return giver
	end
	return workspace:WaitForChild("NPC", 9e9):WaitForChild("Function", 9e9):WaitForChild("Zeng Tianguo", 9e9)
end

function GetActiveZengTianguoQuest()
	local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
	if not pData then
		return nil
	end
	local qFolder = pData:FindFirstChild("Quest")
	local mainFolder = qFolder and qFolder:FindFirstChild("Main")
	local containers = {
		mainFolder,
		qFolder,
		pData,
	}
	for _, c in ipairs(containers) do
		if c then
			for _, child in ipairs(c:GetChildren()) do
				if child:IsA("Folder") or child:IsA("Configuration") then
					local lower = string.lower(child.Name)
					if string.find(lower, "zeng", 1, true) and string.find(lower, "tianguo", 1, true) then
						return child
					end
				end
			end
		end
	end
	local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
	local mq = mg
		and mg:FindFirstChild("Menu")
		and mg.Menu:FindFirstChild("Quest")
		and mg.Menu.Quest:FindFirstChild("Menu")
		and mg.Menu.Quest.Menu:FindFirstChild("Main_Quest")
	if mq then
		for _, child in ipairs(mq:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible and child.Name ~= "Template" then
				local lower = string.lower(child.Name)
				if string.find(lower, "zeng", 1, true) and string.find(lower, "tianguo", 1, true) then
					if mainFolder then
						return mainFolder:FindFirstChild(child.Name) or child
					end
					return child
				end
			end
		end
	end
	return nil
end

function IsZengTianguoQuestCompleted(zq)
	if not zq then
		return false
	end
	local infoMain = Info and Info:FindFirstChild("MainQuest")
	local questInfo = nil
	if infoMain then
		local qMod = infoMain:FindFirstChild(zq.Name)
			or infoMain:FindFirstChild("Zeng Tianguo")
			or infoMain:FindFirstChild("Zeng Tianguo Quest")
		if qMod then
			pcall(function()
				questInfo = require(qMod)
			end)
		end
	end

	local hasObjectives = false
	for _, child in ipairs(zq:GetChildren()) do
		if child:IsA("NumberValue") then
			hasObjectives = true
			local targetVal = nil
			if questInfo and questInfo[tonumber(child.Name)] then
				targetVal = tonumber(questInfo[tonumber(child.Name)][2])
			elseif zq:FindFirstChild("Objective") then
				local objVal = zq.Objective:FindFirstChild(child.Name)
				if objVal and objVal:IsA("StringValue") then
					local parts = string.split(objVal.Value, ",")
					targetVal = tonumber(parts[2])
				end
			end

			if targetVal and child.Value < targetVal then
				return false
			end
		end
	end

	if not hasObjectives then
		local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
		local mq = mg
			and mg:FindFirstChild("Menu")
			and mg.Menu:FindFirstChild("Quest")
			and mg.Menu.Quest:FindFirstChild("Menu")
			and mg.Menu.Quest.Menu:FindFirstChild("Main_Quest")
		local frame = mq
			and (
				mq:FindFirstChild(zq.Name)
				or mq:FindFirstChild("Zeng Tianguo")
				or mq:FindFirstChild("Zeng Tianguo Quest")
			)
		if frame then
			local qFrame = frame:FindFirstChild("Quest")
			if qFrame then
				local allGreen = true
				local foundStats = false
				for _, stat in ipairs(qFrame:GetChildren()) do
					if stat:IsA("TextLabel") and stat.Name ~= "Title" and stat.Visible then
						foundStats = true
						if stat.TextColor3 ~= Color3.fromRGB(144, 255, 110) then
							allGreen = false
							break
						end
					end
				end
				if foundStats then
					return allGreen
				end
			end
		end
	end

	return hasObjectives
end

function HideZengTianguoDialogueUI()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local mg = pg and pg:FindFirstChild("MainGui")
	local menu = mg and mg:FindFirstChild("Menu")
	local dialogue = menu and menu:FindFirstChild("Dialogue")
	if dialogue and dialogue.Visible then
		local nameLabel = dialogue:FindFirstChild("Name", true)
			or dialogue:FindFirstChild("NPCName", true)
			or dialogue:FindFirstChild("Title", true)
		local dName = nameLabel and tostring(nameLabel.Text) or ""
		if dName == "" or string.find(dName, "Zeng", 1, true) or string.find(dName, "Tianguo", 1, true) then
			dialogue.Visible = false
		end
	end
end

function IsTargetZengTianguoQuest(zq)
	local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
	local menu = mg and mg:FindFirstChild("Menu")
	local qMenu = menu and menu:FindFirstChild("Quest")
	local innerMenu = qMenu and qMenu:FindFirstChild("Menu")
	local mainQuestFrame = innerMenu and innerMenu:FindFirstChild("Main_Quest")
	local zqName = zq and zq.Name or "Zeng Tianguo Quest"
	local frame = mainQuestFrame
		and (
			mainQuestFrame:FindFirstChild(zqName)
			or mainQuestFrame:FindFirstChild("Zeng Tianguo")
			or mainQuestFrame:FindFirstChild("Zeng Tianguo Quest")
		)
	if not frame and mainQuestFrame then
		for _, child in ipairs(mainQuestFrame:GetChildren()) do
			if child:IsA("GuiObject") and child.Visible and child.Name ~= "Template" then
				local lower = string.lower(child.Name)
				if string.find(lower, "zeng", 1, true) and string.find(lower, "tianguo", 1, true) then
					frame = child
					break
				end
			end
		end
	end
	if frame then
		for _, desc in ipairs(frame:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Visible then
				local txt = string.lower(desc.Text)
				if string.find(txt, "use any skill", 1, true) or string.find(txt, "skill for 100", 1, true) then
					return true
				end
			end
		end
		return false
	end

	if not zq then
		return false
	end
	local infoMain = Info and Info:FindFirstChild("MainQuest")
	local questInfo = nil
	if infoMain then
		local qMod = infoMain:FindFirstChild(zq.Name)
			or infoMain:FindFirstChild("Zeng Tianguo")
			or infoMain:FindFirstChild("Zeng Tianguo Quest")
		if qMod then
			pcall(function()
				questInfo = require(qMod)
			end)
		end
	end
	if questInfo and type(questInfo) == "table" then
		for _, entry in pairs(questInfo) do
			if type(entry) == "table" then
				local str = string.lower(table.concat(entry, " "))
				if string.find(str, "use any skill", 1, true) or string.find(str, "skill for 100", 1, true) then
					return true
				end
			elseif type(entry) == "string" then
				local str = string.lower(entry)
				if string.find(str, "use any skill", 1, true) or string.find(str, "skill for 100", 1, true) then
					return true
				end
			end
		end
	end
	local objFolder = zq:FindFirstChild("Objective")
	if objFolder then
		for _, obj in ipairs(objFolder:GetChildren()) do
			local str = string.lower(tostring(obj.Name) .. " " .. tostring(obj.Value))
			if string.find(str, "use any skill", 1, true) or string.find(str, "skill for 100", 1, true) then
				return true
			end
		end
	end
	for _, child in ipairs(zq:GetChildren()) do
		local str = string.lower(tostring(child.Name))
		if string.find(str, "use any skill", 1, true) or string.find(str, "skill for 100", 1, true) then
			return true
		end
		if child:IsA("StringValue") then
			local valStr = string.lower(tostring(child.Value))
			if string.find(valStr, "use any skill", 1, true) or string.find(valStr, "skill for 100", 1, true) then
				return true
			end
		end
	end
	return false
end

function CancelZengTianguoQuest(zq)
	pcall(function()
		local cancelEv = ReplicatedStorage:WaitForChild("Events", 9e9):WaitForChild("CancelQuest", 9e9)
		if cancelEv then
			cancelEv:FireServer("Zeng Tianguo Quest")
		end
	end)
	local mg = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
	local menu = mg and mg:FindFirstChild("Menu")
	local qMenu = menu and menu:FindFirstChild("Quest")
	local innerMenu = qMenu and qMenu:FindFirstChild("Menu")
	local mainQuestFrame = innerMenu and innerMenu:FindFirstChild("Main_Quest")
	local framesToCheck = {
		mainQuestFrame and mainQuestFrame:FindFirstChild("Zeng Tianguo Quest"),
		mainQuestFrame and mainQuestFrame:FindFirstChild("Zeng Tianguo"),
		innerMenu and innerMenu:FindFirstChild("Zeng Tianguo Quest"),
		innerMenu and innerMenu:FindFirstChild("Zeng Tianguo"),
		qMenu and qMenu:FindFirstChild("Zeng Tianguo Quest"),
		qMenu and qMenu:FindFirstChild("Zeng Tianguo"),
	}
	for _, f in ipairs(framesToCheck) do
		if f then
			for _, desc in ipairs(f:GetDescendants()) do
				if desc:IsA("TextButton") or desc:IsA("ImageButton") then
					local txt = desc:IsA("TextButton") and string.lower(desc.Text) or ""
					local nm = string.lower(desc.Name)
					if string.find(txt, "cancel", 1, true) or string.find(nm, "cancel", 1, true) then
						TriggerGuiButton(desc)
					end
				end
			end
		end
	end
end

StepSmartZengTianguoQuest = nil
;(function()
	local lastActionTick = 0

	local function InteractZengTianguo(giver)
		local g = giver or GetZengTianguoPart()
		if not g then
			return
		end
		local args1 = {
			[1] = "Zeng Tianguo",
			[2] = 1,
			[3] = "Quest",
			[4] = {
				[1] = g,
			},
		}
		local args2 = {
			[1] = "Zeng Tianguo",
			[2] = 1,
			[3] = "AcceptQuest",
			[4] = {
				[1] = g,
				[2] = "Zeng Tianguo Quest",
			},
		}
		pcall(function()
			ChooseDialogueOption:FireServer(unpack(args1))
		end)
		task.wait(0.3)
		pcall(function()
			ChooseDialogueOption:FireServer(unpack(args2))
		end)
		HideZengTianguoDialogueUI()
		lastActionTick = os.clock()
	end

	function StepSmartZengTianguoQuest()
		local now = os.clock()
		if now - lastActionTick < 1.5 then
			return
		end

		local zq = GetActiveZengTianguoQuest()
		if zq then
			if Config.AutoFilterZengQuest and not IsTargetZengTianguoQuest(zq) then
				CancelZengTianguoQuest(zq)
				lastActionTick = now
				task.wait(0.3)
				local giver = GetZengTianguoPart()
				if giver then
					InteractZengTianguo(giver)
				end
				return
			end
			if IsZengTianguoQuestCompleted(zq) then
				local giver = GetZengTianguoPart()
				if giver then
					InteractZengTianguo(giver)
				end
			end
			return
		end

		local giver = GetZengTianguoPart()
		if giver then
			InteractZengTianguo(giver)
		end
	end

end)()

StepAutoGiveFish = nil
;(function()
	local lastGiveTick = 0

	local dumbCache, dumbNextSearch = nil, 0
	local function GetDumbGuyObject()
		local npc = workspace:FindFirstChild("NPC")
		local fn = npc and npc:FindFirstChild("Function")
		local dg = fn and fn:FindFirstChild("Dumb guy")
		if dg then
			return dg
		end
		if dumbCache and dumbCache:IsDescendantOf(workspace) then
			return dumbCache
		end
		dumbCache = nil
		-- tìm khắp bản đồ rất nặng: 5 giây mới tìm lại
		if os.clock() >= dumbNextSearch then
			dumbNextSearch = os.clock() + 5
			dumbCache = workspace:FindFirstChild("Dumb guy", true)
		end
		return dumbCache
	end

	local function IsNonFavoriteFish(itemName)
		if not itemName or itemName == "" then
			return false
		end
		if string.find(itemName, "Favorite", 1, true) then
			return false
		end
		local clean = string.split(itemName, "|")[1] or itemName
		local cleanName = string.gsub(clean, "^%s*(.-)%s*$", "%1")
		if cleanName == "" or cleanName == "Fishing rod" or string.find(cleanName, "Bait", 1, true) then
			return false
		end
		local invFolder = Info and Info:FindFirstChild("Inventory")
		local mod = invFolder and invFolder:FindFirstChild(cleanName)
		local data = GetModuleData(mod)
		if data and data.Type == "Fish" then
			return true
		end
		local clientMod = ReplicatedStorage:FindFirstChild("ClientModule")
		local gs = clientMod and clientMod:FindFirstChild("GameService")
		if gs then
			local ok, res = pcall(function()
				local gMod = require(gs)
				return gMod and gMod.DestringFish and gMod.DestringFish(itemName)
			end)
			if ok and res and res.FishName then
				return true
			end
		end
		if string.find(itemName, "|", 1, true) then
			return true
		end
		return false
	end

	local function FindAvailableHotbarSlot()
		local hotbar = PlayerData and PlayerData:FindFirstChild("Hotbar")
		if not hotbar then
			return "4"
		end
		for i = 4, 10 do
			local slot = hotbar:FindFirstChild(tostring(i))
			if slot then
				local valName = slot:FindFirstChild("ValueName")
				local qty = slot:FindFirstChild("Quantity")
				if (not valName or valName.Value == "") or (qty and qty.Value <= 0) then
					return tostring(i)
				end
			end
		end
		return "4"
	end

	function StepAutoGiveFish()
		if not Config.AutoGiveFish then
			return
		end
		local now = os.clock()
		if now - lastGiveTick < 1.2 then
			return
		end

		local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
		if not pData then
			return
		end

		local dg = GetDumbGuyObject()
		if not dg then
			return
		end

		local targetSlot = nil
		local hotbar = pData:FindFirstChild("Hotbar")
		if hotbar then
			for i = 2, 10 do
				local slot = hotbar:FindFirstChild(tostring(i))
				local valName = slot and slot:FindFirstChild("ValueName")
				local qty = slot and slot:FindFirstChild("Quantity")
				if valName and valName.Value ~= "" and (not qty or qty.Value > 0) then
					if IsNonFavoriteFish(valName.Value) then
						targetSlot = tostring(i)
						break
					end
				end
			end
		end

		if not targetSlot then
			local inv = pData:FindFirstChild("Inventory")
			if inv then
				local foundItem = nil
				for _, child in ipairs(inv:GetChildren()) do
					if child.Name ~= "" and (not child:IsA("ValueBase") or child.Value > 0) then
						if IsNonFavoriteFish(child.Name) then
							foundItem = child
							break
						end
					end
				end
				if foundItem then
					local freeSlot = FindAvailableHotbarSlot()
					local moveEv = MoveItemsEvent or (Events and Events:FindFirstChild("MoveItems"))
					if moveEv then
						pcall(function()
							moveEv:FireServer("Inventory", foundItem.Name, freeSlot)
						end)
						task.wait(0.25)
					end
					targetSlot = freeSlot
				end
			end
		end

		if targetSlot then
			lastGiveTick = os.clock()
			pcall(function()
				ToggleHotbar:InvokeServer(targetSlot)
			end)
			task.wait(0.2)
			local args = {
				[1] = "Dumb guy",
				[2] = 1,
				[3] = "GiveFish",
				[4] = {
					[1] = dg,
				},
			}
			pcall(function()
				ChooseDialogueOption:FireServer(unpack(args))
			end)
		end
	end
end)()

StepAutoGiveEventFish = nil
;(function()
	local lastGiveTick = 0

	local noroCache, noroNextSearch = nil, 0
	local function GetNoroDerasuObject()
		local npc = workspace:FindFirstChild("NPC")
		local fn = npc and npc:FindFirstChild("Function")
		local noro = fn and fn:FindFirstChild("Noro Derasu")
		if noro then
			return noro
		end
		if noroCache and noroCache:IsDescendantOf(workspace) then
			return noroCache
		end
		noroCache = nil
		-- trước đây tìm khắp bản đồ rồi chờ thêm 2 giây ngay trong vòng auto, làm đứng cả auto
		if os.clock() >= noroNextSearch then
			noroNextSearch = os.clock() + 5
			noroCache = workspace:FindFirstChild("Noro Derasu", true)
		end
		return noroCache
	end

	-- cá Noro đang đòi, đọc từ câu "That is not a <tên>. Bring me the right one"
	local wantedFish, wantedAt = nil, 0
	local function ReadNoroWanted()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = pg and pg:FindFirstChild("MainGui")
		local menu = mg and mg:FindFirstChild("Menu")
		local dialogue = menu and menu:FindFirstChild("Dialogue")
		if not (dialogue and dialogue.Visible) then
			return nil
		end
		for _, d in ipairs(dialogue:GetDescendants()) do
			if d:IsA("TextLabel") and d.Visible then
				local text = string.gsub(d.Text, "<[^>]->", "")
				local name = string.match(text, "That is not an? (.-)%.%s*Bring me")
				if name then
					return string.lower(name)
				end
			end
		end
		return nil
	end

	local function GetSelectedEventSet()
		local set = {}
		local hasAny = false
		if type(Config.AutoGiveEventFishTarget) == "table" then
			for k, v in pairs(Config.AutoGiveEventFishTarget) do
				local name = nil
				if type(k) == "string" and v == true then
					name = k
				elseif type(v) == "string" and v ~= "" then
					name = v
				end
				if name then
					local clean = string.lower(string.gsub(name, "^%s*(.-)%s*$", "%1"))
					if clean ~= "" then
						set[clean] = true
						hasAny = true
					end
				end
			end
		elseif type(Config.AutoGiveEventFishTarget) == "string" and Config.AutoGiveEventFishTarget ~= "" then
			local clean = string.lower(string.gsub(Config.AutoGiveEventFishTarget, "^%s*(.-)%s*$", "%1"))
			if clean ~= "" then
				set[clean] = true
				hasAny = true
			end
		end
		return set, hasAny
	end

	-- đã biết Noro đòi con nào thì chỉ lấy đúng con đó (vẫn phải nằm trong danh sách đã chọn)
	local function GetEventGiveTargetSet()
		local set, hasAny = GetSelectedEventSet()
		if wantedFish and os.clock() - wantedAt < 120 then
			if set[wantedFish] then
				return { [wantedFish] = true }, true
			end
			return {}, false
		end
		return set, hasAny
	end

	-- nhớ kết quả so tên để không phải phân tích lại cả kho mỗi lần quét
	local matchCache, matchKey = {}, ""
	local heldSlot = nil

	local function RefreshMatchCache(targetSet)
		local names = {}
		for name in pairs(targetSet) do
			names[#names + 1] = name
		end
		table.sort(names)
		local key = table.concat(names, "|")
		if key ~= matchKey then
			matchKey, matchCache = key, {}
		end
	end

	local function MatchesEventFish(itemName, targetSet)
		if not itemName or itemName == "" then
			return false
		end
		if string.find(itemName, "Favorite", 1, true) or string.find(itemName, "Lock", 1, true) then
			return false
		end
		local lower = string.lower(itemName)
		if string.find(lower, "bait", 1, true) or string.find(lower, "rod", 1, true) then
			return false
		end
		local targets = targetSet
		local hasAny = targets ~= nil and next(targets) ~= nil
		if not targets then
			targets, hasAny = GetEventGiveTargetSet()
		end
		if not hasAny then
			return false
		end
		local cached = matchCache[itemName]
		if cached ~= nil then
			return cached
		end
		local cleanName = GetFishNameFromItem(itemName)
		local cleanLower = string.lower(string.gsub(tostring(cleanName or ""), "^%s*(.-)%s*$", "%1"))
		if cleanLower ~= "" and targets[cleanLower] then
			matchCache[itemName] = true
			return true
		end
		local strippedLower = string.gsub(cleanLower, "%s*[%(%[].-$", "")
		strippedLower = string.gsub(strippedLower, "^%s*(.-)%s*$", "%1")
		local result = strippedLower ~= "" and targets[strippedLower] == true
		matchCache[itemName] = result
		return result
	end

	local function FindAvailableHotbarSlot()
		local hotbar = PlayerData and PlayerData:FindFirstChild("Hotbar")
		if not hotbar then
			return "4"
		end
		for i = 4, 10 do
			local slot = hotbar:FindFirstChild(tostring(i))
			if slot then
				local valName = slot:FindFirstChild("ValueName")
				local qty = slot:FindFirstChild("Quantity")
				if (not valName or valName.Value == "") or (qty and qty.Value <= 0) then
					return tostring(i)
				end
			end
		end
		return "4"
	end

	local function IsSlotEventFish(hotbar, slotName, targetSet)
		local slot = hotbar and hotbar:FindFirstChild(tostring(slotName))
		local valName = slot and slot:FindFirstChild("ValueName")
		local qty = slot and slot:FindFirstChild("Quantity")
		if valName and valName.Value ~= "" and (not qty or qty.Value > 0) then
			return MatchesEventFish(valName.Value, targetSet)
		end
		return false
	end

	local function FindEventFishHotbarSlot(pData, targetSet)
		local hotbar = pData and pData:FindFirstChild("Hotbar")
		if not hotbar then
			return nil
		end
		for i = 2, 10 do
			if IsSlotEventFish(hotbar, tostring(i), targetSet) then
				return tostring(i)
			end
		end
		return nil
	end

	local function FindEventFishInventoryItem(pData, targetSet)
		local inv = pData and pData:FindFirstChild("Inventory")
		if not inv then
			return nil
		end
		for _, child in ipairs(inv:GetChildren()) do
			if child.Name ~= "" and (not child:IsA("ValueBase") or child.Value > 0) then
				if MatchesEventFish(child.Name, targetSet) then
					return child
				end
			end
		end
		return nil
	end

	local function IsHoldingFish(char)
		if not char then
			return false
		end
		local heldType = tostring(char:GetAttribute("Type") or "")
		if heldType ~= "" and heldType ~= "Fishing Rod" and heldType ~= "Bait" then
			return true
		end
		local tool = char:FindFirstChildWhichIsA("Tool")
		if tool and heldType ~= "Fishing Rod" and heldType ~= "Bait" and not string.find(string.lower(tool.Name), "rod", 1, true) then
			return true
		end
		return false
	end

	local function IsHoldingEventFish(char, targetSet)
		if not char then
			return false
		end
		local tool = char:FindFirstChildWhichIsA("Tool")
		if tool then
			local attrName = tool:GetAttribute("FishName")
			if attrName and MatchesEventFish(tostring(attrName), targetSet) then
				return true
			end
			if MatchesEventFish(tool.Name, targetSet) then
				return true
			end
		end
		return false
	end

	local function scanPendingEventFish()
		if not Config.AutoGiveEventFish then
			return false
		end
		local targetSet, hasTargets = GetEventGiveTargetSet()
		if not hasTargets then
			return false
		end
		RefreshMatchCache(targetSet)
		local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
		if not pData then
			return false
		end
		if not GetNoroDerasuObject() then
			return false
		end
		if FindEventFishHotbarSlot(pData, targetSet) then
			return true
		end
		if FindEventFishInventoryItem(pData, targetSet) then
			return true
		end
		return false
	end

	-- vòng chính hỏi 12 lần/giây: nhớ kết quả, 20 giây quét kho 1 lần
	local pendingValue, pendingAt = false, 0
	function HasPendingEventFish()
		local now = os.clock()
		if now - pendingAt >= 20 then
			pendingValue, pendingAt = scanPendingEventFish(), now
		end
		return pendingValue
	end

	-- chờ tới khi xong việc (hoặc hết giờ) thay vì chờ cứng
	local function waitUntil(check, timeout)
		local start = os.clock()
		while not check() and os.clock() - start < timeout do
			task.wait(0.05)
		end
	end

	function StepAutoGiveEventFish()
		if not Config.AutoGiveEventFish then
			return
		end
		local now = os.clock()
		local asked = ReadNoroWanted()
		if asked then
			if asked ~= wantedFish then
				pendingAt = -math.huge -- đổi cá cần nộp: quét lại kho ngay
			end
			wantedFish, wantedAt = asked, now
		end
		if now - lastGiveTick < 0.3 then
			return
		end
		-- không có cá thì thôi, dùng kết quả đã nhớ thay vì quét kho liên tục
		if not HasPendingEventFish() then
			return
		end

		local targetSet, hasTargets = GetEventGiveTargetSet()
		if not hasTargets then
			return
		end
		RefreshMatchCache(targetSet)

		local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
		if not pData then
			return
		end

		local noro = GetNoroDerasuObject()
		if not noro then
			return
		end

		local targetSlot = FindEventFishHotbarSlot(pData, targetSet)

		if not targetSlot then
			local foundItem = FindEventFishInventoryItem(pData, targetSet)
			if foundItem then
				local freeSlot = FindAvailableHotbarSlot()
				local moveEv = MoveItemsEvent or (Events and Events:FindFirstChild("MoveItems"))
				if moveEv then
					pcall(function()
						moveEv:FireServer("Inventory", foundItem.Name, freeSlot)
					end)
					waitUntil(function()
						return IsSlotEventFish(pData:FindFirstChild("Hotbar"), freeSlot, targetSet)
					end, 0.6)
				end
				targetSlot = freeSlot
			end
		end

		if not targetSlot then
			pendingValue = false -- hết cá: câu tiếp ngay
		end

		if targetSlot then
			lastGiveTick = os.clock()
			-- đang cầm cá rồi thì không bấm lại (bấm lại là cất đi, model load liên tục gây giật)
			local char = LocalPlayer.Character
			-- tạm dừng auto câu để nó không đổi sang cần câu lúc đang nộp
			IsGivingEventFish = true
			if not IsHoldingEventFish(char, targetSet) then
				pcall(function()
					ToggleHotbar:InvokeServer(targetSlot)
				end)
				task.wait(0.15)
				waitUntil(function()
					return IsHoldingFish(LocalPlayer.Character)
				end, 0.5)
				-- bấm ô đang cầm sẽ cất cá đi: chưa thấy cá trên tay thì bấm lại
				if not IsHoldingFish(LocalPlayer.Character) then
					pcall(function()
						ToggleHotbar:InvokeServer(targetSlot)
					end)
					task.wait(0.15)
					waitUntil(function()
						return IsHoldingFish(LocalPlayer.Character)
					end, 0.5)
				end
			end
			local args = {
				[1] = "Noro Derasu",
				[2] = 1,
				[3] = "GiveFish",
				[4] = {
					[1] = noro,
				},
			}
			pcall(function()
				local chooseEv = ChooseDialogueOption or (Events and Events:FindFirstChild("ChooseDialogueOption")) or game:GetService("ReplicatedStorage"):WaitForChild("Events", 9e9):WaitForChild("ChooseDialogueOption", 9e9)
				chooseEv:FireServer(unpack(args))
			end)
			-- NPC nhận xong (ô trống) là chuyển con kế ngay, tối đa chờ 0.8 giây
			waitUntil(function()
				return not IsSlotEventFish(pData:FindFirstChild("Hotbar"), targetSlot, targetSet)
			end, 0.8)
			IsGivingEventFish = false
		end
	end
end)()

StepAutoEquipBestBait, StepAutoEquipBait = nil
;(function()
	local function CleanBaitName(str)
		if not str or str == "" then
			return ""
		end
		local clean = string.split(str, "|")[1] or str
		return string.gsub(clean, "^%s*(.-)%s*$", "%1")
	end

	local function GetSafeItemCount(obj)
		if not obj then
			return 0
		end
		local count = 0
		pcall(function()
			if obj:IsA("ValueBase") then
				count = tonumber(obj.Value) or 0
			end
		end)
		if count and count > 0 then
			return count
		end
		pcall(function()
			local q = obj:FindFirstChild("Quantity")
				or obj:FindFirstChild("Count")
				or obj:FindFirstChild("Value")
				or obj:FindFirstChild("Amount")
			if q and q:IsA("ValueBase") then
				count = tonumber(q.Value) or 0
			end
		end)
		if count and count > 0 then
			return count
		end
		pcall(function()
			local attr = obj:GetAttribute("Quantity")
				or obj:GetAttribute("Count")
				or obj:GetAttribute("Amount")
				or obj:GetAttribute("Value")
			if attr then
				count = tonumber(attr) or 0
			end
		end)
		if count and count > 0 then
			return count
		end
		pcall(function()
			if obj:IsA("BoolValue") and obj.Value == true then
				count = 1
			end
		end)
		return count or 0
	end

	local function GetBaitLuck(cleanName)
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait or not cleanName or cleanName == "" then
			return 0
		end
		local mod = infoBait:FindFirstChild(cleanName)
		if not mod or not mod:IsA("ModuleScript") then
			return 0
		end
		local luck = 0
		local success, data = pcall(require, mod)
		if success and type(data) == "table" and data.Luck ~= nil then
			local num = tonumber(data.Luck)
			if not num then
				local str = tostring(data.Luck)
				local cleanStr = string.match(str, "%d+%.?%d*")
				num = tonumber(cleanStr)
			end
			luck = num or 0
		end
		return luck
	end

	local function GetBestOwnedBait()
		local pData = PlayerData
		if not pData then
			return nil
		end
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait then
			return nil
		end

		local bestName = nil
		local bestRawName = nil
		local bestLuck = -1
		local bestCount = 0
		local bestSource = nil
		local bestInst = nil

		local function consider(rawName, count, inst, src)
			local c = tonumber(count) or 0
			if c > 0 then
				local clean = CleanBaitName(rawName)
				if infoBait:FindFirstChild(clean) then
					local luck = GetBaitLuck(clean)
					if luck > bestLuck then
						bestLuck = luck
						bestName = clean
						bestRawName = rawName
						bestCount = c
						bestSource = src
						bestInst = inst
					elseif not bestName then
						bestName = clean
						bestRawName = rawName
						bestCount = c
						bestSource = src
						bestInst = inst
					end
				end
			end
		end

		local baitFolder = pData:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local cnt = GetSafeItemCount(child)
				if cnt > 0 then
					consider(child.Name, cnt, child, "Bait")
				end
			end
		end

		local invFolder = pData:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				local clean = CleanBaitName(child.Name)
				if infoBait:FindFirstChild(clean) then
					local cnt = GetSafeItemCount(child)
					if cnt <= 0 then
						cnt = 1
					end
					consider(child.Name, cnt, child, "Inventory")
				end
			end
		end

		return bestName, bestRawName, bestLuck, bestCount, bestSource, bestInst
	end

	local function GetOwnedBaitByName(targetName)
		local pData = PlayerData
		if not pData or not targetName or targetName == "" then
			return nil
		end
		local infoBait = Info and Info:FindFirstChild("Bait")
		local cleanTarget = string.lower(CleanBaitName(targetName))

		local baitFolder = pData:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local clean = CleanBaitName(child.Name)
				if string.lower(clean) == cleanTarget then
					local cnt = GetSafeItemCount(child)
					if cnt > 0 then
						return clean, child.Name, GetBaitLuck(clean), cnt, "Bait", child
					end
				end
			end
		end

		local invFolder = pData:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				local clean = CleanBaitName(child.Name)
				if string.lower(clean) == cleanTarget and (not infoBait or infoBait:FindFirstChild(clean)) then
					local cnt = GetSafeItemCount(child)
					if cnt <= 0 then
						cnt = 1
					end
					return clean, child.Name, GetBaitLuck(clean), cnt, "Inventory", child
				end
			end
		end

		return nil
	end

	local BaitImageMap = {}
	local function InitBaitImageMap()
		local infoBait = Info and Info:FindFirstChild("Bait")
		if not infoBait then
			return
		end
		for _, bMod in ipairs(infoBait:GetChildren()) do
			if bMod:IsA("ModuleScript") then
				local success, data = pcall(require, bMod)
				if success and type(data) == "table" and data.Image then
					local rawImg = tostring(data.Image)
					BaitImageMap[rawImg] = bMod.Name
					BaitImageMap[string.lower(rawImg)] = bMod.Name
					local numId = string.match(rawImg, "%d+")
					if numId then
						BaitImageMap[numId] = bMod.Name
					end
				end
			end
		end
	end
	InitBaitImageMap()

	local function GetSlot2Quantity()
		local qty = -1
		pcall(function()
			local mainGui = LocalPlayer
				and LocalPlayer:FindFirstChild("PlayerGui")
				and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
			local hotbarList = mainGui
				and mainGui:FindFirstChild("Main")
				and mainGui.Main:FindFirstChild("Hotbar")
				and mainGui.Main.Hotbar:FindFirstChild("List")
			local btn2 = hotbarList and hotbarList:FindFirstChild("2")
			if btn2 then
				local qLabel = btn2:FindFirstChild("Quantity")
					or (btn2:FindFirstChild("Quantity_BG") and btn2.Quantity_BG:FindFirstChild("Quantity"))
					or (btn2:FindFirstChild("Detail") and btn2.Detail:FindFirstChild("Quantity"))
					or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Quantity"))
				if qLabel and qLabel:IsA("TextLabel") then
					if not qLabel.Visible or qLabel.Text == "" then
						qty = 0
					else
						local n = string.match(qLabel.Text, "%d+")
						qty = tonumber(n) or 0
					end
				end
			end
		end)
		if qty == -1 and PlayerData then
			pcall(function()
				local hb = PlayerData:FindFirstChild("Hotbar")
				local slot2 = hb and hb:FindFirstChild("2")
				if slot2 then
					local q = slot2:FindFirstChild("Quantity")
					if q and q:IsA("ValueBase") then
						qty = tonumber(q.Value) or 0
					end
				end
			end)
		end
		return math.max(0, qty)
	end

	local function GetEquippedBaitName()
		if not next(BaitImageMap) then
			InitBaitImageMap()
		end
		local foundName = nil
		pcall(function()
			local mainGui = LocalPlayer
				and LocalPlayer:FindFirstChild("PlayerGui")
				and LocalPlayer.PlayerGui:FindFirstChild("MainGui")
			local hotbarList = mainGui
				and mainGui:FindFirstChild("Main")
				and mainGui.Main:FindFirstChild("Hotbar")
				and mainGui.Main.Hotbar:FindFirstChild("List")
			local btn2 = hotbarList and hotbarList:FindFirstChild("2")
			if btn2 then
				local img = btn2:FindFirstChild("Image")
					or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Image"))
				if not img then
					img = btn2:FindFirstChildWhichIsA("ImageLabel", true)
				end
				if img and img.Visible and img.Image ~= "" then
					local raw = tostring(img.Image)
					local num = string.match(raw, "%d+")
					if num and BaitImageMap[num] then
						foundName = BaitImageMap[num]
					elseif BaitImageMap[raw] then
						foundName = BaitImageMap[raw]
					elseif BaitImageMap[string.lower(raw)] then
						foundName = BaitImageMap[string.lower(raw)]
					end
				end

				if not foundName then
					for _, desc in ipairs(btn2:GetDescendants()) do
						if desc:IsA("TextLabel") and desc.Text ~= "" then
							local cl = CleanBaitName(desc.Text)
							if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
								foundName = cl
								break
							end
						end
						local attr = desc:GetAttribute("ItemName") or desc:GetAttribute("Bait")
						if attr and tostring(attr) ~= "" then
							local cl = CleanBaitName(tostring(attr))
							if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
								foundName = cl
								break
							end
						end
					end
				end

				local qLabel = btn2:FindFirstChild("Quantity")
					or (btn2:FindFirstChild("Quantity_BG") and btn2.Quantity_BG:FindFirstChild("Quantity"))
					or (btn2:FindFirstChild("Detail") and btn2.Detail:FindFirstChild("Quantity"))
					or (btn2:FindFirstChild("Inner") and btn2.Inner:FindFirstChild("Quantity"))
				if qLabel and qLabel:IsA("TextLabel") then
					if not qLabel.Visible or qLabel.Text == "" or qLabel.Text == "x0" or qLabel.Text == "0" then
						foundName = nil
					end
				end
			end
		end)

		if not foundName and PlayerData then
			pcall(function()
				local hb = PlayerData:FindFirstChild("Hotbar")
				local slot2 = hb and hb:FindFirstChild("2")
				if slot2 then
					local vn = slot2:FindFirstChild("ValueName")
					local q = slot2:FindFirstChild("Quantity")
					local cnt = q and tonumber(q.Value) or 0
					if vn and vn.Value ~= "" and cnt > 0 then
						local cl = CleanBaitName(vn.Value)
						if Info and Info:FindFirstChild("Bait") and Info.Bait:FindFirstChild(cl) then
							foundName = cl
						end
					end
				end
				if not foundName then
					local bVal = PlayerData:FindFirstChild("EquippedBait") or PlayerData:FindFirstChild("CurrentBait")
					if bVal and bVal:IsA("StringValue") and bVal.Value ~= "" then
						foundName = CleanBaitName(bVal.Value)
					end
				end
				if not foundName then
					local attr = PlayerData:GetAttribute("EquippedBait") or PlayerData:GetAttribute("Bait")
					if attr and tostring(attr) ~= "" then
						foundName = CleanBaitName(tostring(attr))
					end
				end
			end)
		end

		return foundName
	end

	local lastEquipTime = 0

	function StepAutoEquipBestBait(force)
		if not Config.AutoEquipBestBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastEquipTime < 2 then
			return
		end

		local bestBait, bestRaw, bestLuck, bestCount = GetBestOwnedBait()
		if not bestBait or bestCount <= 0 then
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No bait found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end

		local curEquipped = GetEquippedBaitName()
		local curQty = GetSlot2Quantity()

		if not force and curEquipped == bestBait and curQty > 0 then
			return
		end

		lastEquipTime = now
		local ev = EquipBaitEvent
			or (Events and Events:FindFirstChild("EquipBait"))
			or (Events and Events:WaitForChild("EquipBait", 9e9))
		if ev then
			pcall(function()
				if ev:IsA("RemoteFunction") then
					ev:InvokeServer(bestBait)
				elseif ev:IsA("RemoteEvent") then
					ev:FireServer(bestBait)
				else
					ev:InvokeServer(bestBait)
				end
			end)

			task.delay(0.3, function()
				local checkEq = GetEquippedBaitName()
				local checkQ = GetSlot2Quantity()
				if checkQ <= 0 and checkEq ~= bestBait then
					pcall(function()
						if ev:IsA("RemoteFunction") then
							ev:InvokeServer(bestBait)
						elseif ev:IsA("RemoteEvent") then
							ev:FireServer(bestBait)
						else
							ev:InvokeServer(bestBait)
						end
					end)
				end
			end)
		end

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. bestBait .. " - Luck " .. bestLuck .. "%",
				Duration = 3,
			})
		end)
	end

	local lastEquipSelectedTime = 0

	function StepAutoEquipBait(force)
		if not Config.AutoEquipBait and not force then
			return
		end
		local now = os.clock()
		if not force and now - lastEquipSelectedTime < 2 then
			return
		end

		local targetBait = Config.SelectedEquipBait
		if not targetBait or targetBait == "" then
			return
		end

		local curEquipped = GetEquippedBaitName()
		local curQty = GetSlot2Quantity()

		if not force and curEquipped and string.lower(curEquipped) == string.lower(targetBait) and curQty > 0 then
			return
		end

		local ownedBait, ownedRaw, ownedLuck, ownedCount = GetOwnedBaitByName(targetBait)
		if not ownedBait or ownedCount <= 0 then
			if force then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Equip Bait",
						Content = "No " .. tostring(targetBait) .. " found in inventory",
						Duration = 3,
					})
				end)
			end
			return
		end

		lastEquipSelectedTime = now
		local ev = EquipBaitEvent
			or (Events and Events:FindFirstChild("EquipBait"))
			or (Events and Events:WaitForChild("EquipBait", 9e9))
		if ev then
			pcall(function()
				if ev:IsA("RemoteFunction") then
					ev:InvokeServer(ownedBait)
				elseif ev:IsA("RemoteEvent") then
					ev:FireServer(ownedBait)
				else
					ev:InvokeServer(ownedBait)
				end
			end)

			task.delay(0.3, function()
				local checkEq = GetEquippedBaitName()
				local checkQ = GetSlot2Quantity()
				if checkQ <= 0 and (not checkEq or string.lower(checkEq) ~= string.lower(ownedBait)) then
					pcall(function()
						if ev:IsA("RemoteFunction") then
							ev:InvokeServer(ownedBait)
						elseif ev:IsA("RemoteEvent") then
							ev:FireServer(ownedBait)
						else
							ev:InvokeServer(ownedBait)
						end
					end)
				end
			end)
		end

		pcall(function()
			Fluent:Notify({
				Title = "Auto Equip Bait",
				Content = "Equipped " .. ownedBait .. " - Luck " .. ownedLuck .. "%",
				Duration = 3,
			})
		end)
	end

	LocalPlayer.CharacterAdded:Connect(function()
		lastEquipTime = 0
		lastEquipSelectedTime = 0
	end)
end)()

StepAutoClaimDailyQuest, StepAutoClaimDailyReward = nil
;(function()
	local lastQuestClaimTick = 0
	local lastRewardClaimTick = 0

	function StepAutoClaimDailyQuest()
		local now = os.clock()
		if now - lastQuestClaimTick < 2 then
			return
		end
		lastQuestClaimTick = now

		pcall(function()
			local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
			local questFolder = pData and pData:FindFirstChild("Quest")
			local dailyFolder = questFolder and questFolder:FindFirstChild("Daily")
			if not dailyFolder then
				return
			end

			local questModule = Info and Info:FindFirstChild("Quest")
			local questInfo = nil
			if questModule then
				pcall(function()
					questInfo = require(questModule)
				end)
			end

			local claimEvent = Events and Events:FindFirstChild("ClaimQuest")
			if not claimEvent then
				return
			end

			for _, child in ipairs(dailyFolder:GetChildren()) do
				local claimVal = child:FindFirstChild("Claim")
				local progVal = child:FindFirstChild("Progression")
				local typeVal = child:FindFirstChild("QuestType")
				if claimVal and progVal and typeVal and claimVal.Value == false and typeVal.Value ~= "" then
					local target = nil
					if questInfo and questInfo.Daily and tonumber(child.Name) then
						local def = questInfo.Daily[tonumber(child.Name)]
						if def and def[2] then
							target = def[2]
						end
					end
					if target then
						local current = progVal.Value
						if typeVal.Value == "PlayTime" then
							local req = math.clamp(math.floor(target / 60), 1, 999)
							local cur = math.clamp(math.floor(current / 60), 0, 999)
							if cur >= req then
								claimEvent:FireServer(child.Name)
							end
						else
							if current >= target then
								claimEvent:FireServer(child.Name)
							end
						end
					end
				end
			end
		end)
	end

	function StepAutoClaimDailyReward()
		local now = os.clock()
		if now - lastRewardClaimTick < 5 then
			return
		end
		lastRewardClaimTick = now

		pcall(function()
			local pData = PlayerData or (DataFolder and DataFolder:FindFirstChild(tostring(LocalPlayer.UserId)))
			local dailyRewardFolder = pData and pData:FindFirstChild("DailyReward")
			if not dailyRewardFolder then
				return
			end

			local dayCycle = dailyRewardFolder:FindFirstChild("DayCycle")
			local cycleVal = dayCycle and dayCycle.Value
			if not cycleVal or cycleVal == "" then
				return
			end

			local currentDay = math.floor(workspace:GetServerTimeNow() / 86400)
			local lastDay = tonumber(cycleVal)
			local isNewDay = (lastDay == nil) or (lastDay < currentDay)

			if not isNewDay then
				return
			end

			local rewardEvent = Events and Events:FindFirstChild("DailyReward")
			if not rewardEvent then
				return
			end

			for i = 1, 7 do
				local dayVal = dailyRewardFolder:FindFirstChild(tostring(i))
				if dayVal and dayVal.Value == false then
					local canClaim = false
					if i == 1 then
						canClaim = true
					else
						local prevVal = dailyRewardFolder:FindFirstChild(tostring(i - 1))
						canClaim = prevVal and prevVal.Value == true
					end
					if canClaim then
						rewardEvent:FireServer(i)
						break
					end
				end
			end
		end)
	end
end)()

UpgradeRequirements = {
	Cash = { needed = 5000000000, getPath = function(pData) return pData:FindFirstChild("Cash") end },
	Level = { needed = 500, getPath = function(pData) local lvl = pData:FindFirstChild("Level"); return lvl and lvl:FindFirstChild("Level") end },
	Crystal = { needed = 500, getPath = function(pData) return pData:FindFirstChild("Crystal") end },
	Ticket = { needed = 100, getPath = function(pData) return pData:FindFirstChild("Ticket") end },
}

function GetUpgradePlayerData()
	local df = DataFolder or ReplicatedStorage:FindFirstChild("Data")
	return PlayerData or (df and df:FindFirstChild(tostring(LocalPlayer.UserId)))
end

function GetUpgradeResourceValue(pData, key)
	local req = UpgradeRequirements[key]
	local valObj = req and req.getPath(pData)
	return valObj and tonumber(valObj.Value) or 0
end

function HasUpgradeResources(options)
	if type(options) ~= "table" or #options ~= 2 then
		return false
	end
	local pData = GetUpgradePlayerData()
	if not pData then
		return false
	end
	for _, opt in ipairs(options) do
		local req = UpgradeRequirements[opt]
		if not req then
			return false
		end
		if GetUpgradeResourceValue(pData, opt) < req.needed then
			return false
		end
	end
	return true
end

function DoUpgradeCharacter(options)
	local opts = type(options) == "table" and options or Config.SelectedUpgradeOptions
	if type(opts) ~= "table" or #opts ~= 2 then
		return
	end
	local ev = UpgradeCharacterEvent or (Events and Events:FindFirstChild("UpgradeCharacter"))
	if not ev then
		return
	end
	task.spawn(function()
		pcall(function()
			if ev:IsA("RemoteFunction") then
				ev:InvokeServer(opts)
			elseif ev:IsA("RemoteEvent") then
				ev:FireServer(opts)
			else
				ev:InvokeServer(opts)
			end
		end)
	end)
end

lastUpgradeAttempt = 0
function StepAutoUpgradeCharacter()
	if not Config.AutoUpgradeCharacter then
		return
	end
	if not HasUpgradeResources(Config.SelectedUpgradeOptions) then
		return
	end
	local now = os.clock()
	if lastUpgradeAttempt > 0 and (now - lastUpgradeAttempt) < 2 then
		return
	end
	lastUpgradeAttempt = now
	DoUpgradeCharacter(Config.SelectedUpgradeOptions)
end

task.spawn(function()
	while task.wait(1) do
		if Config.AutoTicketQuest then
			StepSmartTicketQuest()
		end
		if Config.AutoEquipBestBait then
			StepAutoEquipBestBait()
		elseif Config.AutoEquipBait then
			StepAutoEquipBait()
		end
		if Config.AutoGiveFish then
			StepAutoGiveFish()
		end
		if Config.AutoClaimDailyQuest then
			StepAutoClaimDailyQuest()
			StepAutoClaimDailyReward()
		end
		if Config.AutoUpgradeCharacter then
			StepAutoUpgradeCharacter()
		end
	end
end);
task.spawn(function()
	while task.wait(0.25) do
		if Config.AutoGiveEventFish then
			StepAutoGiveEventFish()
		end
	end
end);

-- ===== NỐI MENU VỚI CHỨC NĂNG =====
(function()
	local function GetAllBaits()
		local list = {}
		local seen = {}
		local baitFolder = Info:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				seen[child.Name] = true
				table.insert(list, child.Name)
			end
		end
		local itemFolder = Info:FindFirstChild("Item")
		if itemFolder then
			for _, child in ipairs(itemFolder:GetChildren()) do
				if not seen[child.Name] then
					local data = GetModuleData(child)
					if data and data.Type == "Bait" then
						seen[child.Name] = true
						table.insert(list, child.Name)
					end
				end
			end
		end
		table.sort(list)
		return list
	end

	local function GetBuyableBaits()
		local list = {}
		local seen = {}
		local baitFolder = Info:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local data = GetModuleData(child)
				if data and not data.Ingredient then
					seen[child.Name] = true
					table.insert(list, child.Name)
				end
			end
		end
		local itemFolder = Info:FindFirstChild("Item")
		if itemFolder then
			for _, child in ipairs(itemFolder:GetChildren()) do
				if not seen[child.Name] then
					local data = GetModuleData(child)
					if data and data.Type == "Bait" and not data.Ingredient then
						seen[child.Name] = true
						table.insert(list, child.Name)
					end
				end
			end
		end
		table.sort(list)
		return list
	end

	local function GetCraftableBaits()
		local list = {}
		local baitFolder = Info:FindFirstChild("Bait")
		if baitFolder then
			for _, child in ipairs(baitFolder:GetChildren()) do
				local data = GetModuleData(child)
				if data and data.Ingredient then
					table.insert(list, child.Name)
				end
			end
		end
		table.sort(list)
		return list
	end

	local function GetCraftableRods()
		local list = {}
		local invFolder = Info:FindFirstChild("Inventory")
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				local data = GetModuleData(child)
				if data and data.Ingredient and data.Type == "Fishing Rod" then
					table.insert(list, child.Name)
				end
			end
		end
		table.sort(list)
		return list
	end

	local function GetBossList()
		local list = {}
		local seen = {}
		local invFolder = Info and Info:FindFirstChild("Inventory")
		local rarityMod = Info and (Info:FindFirstChild("FishingAreaRarity") or Info:WaitForChild("FishingAreaRarity", 3))
		if rarityMod and rarityMod:IsA("ModuleScript") then
			local rarityData = GetModuleData(rarityMod)
			if type(rarityData) == "table" then
				for _, fishMap in pairs(rarityData) do
					if type(fishMap) == "table" then
						for fishName in pairs(fishMap) do
							if not seen[fishName] then
								local mod = invFolder and invFolder:FindFirstChild(fishName)
								local data = mod and GetModuleData(mod)
								if data and data.Boss == true then
									seen[fishName] = true
									table.insert(list, fishName)
								end
							end
						end
					end
				end
			end
		end
		if invFolder then
			for _, child in ipairs(invFolder:GetChildren()) do
				if not seen[child.Name] then
					local data = GetModuleData(child)
					if data and data.Boss == true then
						seen[child.Name] = true
						table.insert(list, child.Name)
					end
				end
			end
		end
		if #list == 0 then
			for _, name in ipairs(BossList) do
				if not seen[name] then
					seen[name] = true
					table.insert(list, name)
				end
			end
		end
		table.sort(list)
		return list
	end

	local IslandTargets = {}

	local CanonicalIslandOrder = {
		["Beginning Isle"] = 1,
		["Bamboo Isle"] = 2,
		["Fallout Isle"] = 3,
		["Sovereign Isle"] = 4,
		["Perch Isle"] = 5,
		["Frost Isle"] = 6,
		["Coconut Isle"] = 7,
		["Amber Isle"] = 8,
		["Battlefield Isle"] = 9,
		["Mistpeak Isle"] = 10,
		["World Angler Isle"] = 11,
		["Weather Isle"] = 12,
		["Mystic Reef Isle"] = 13,
	}

	local CanonicalIslandPower = {
		["Beginning Isle"] = 1,
		["Bamboo Isle"] = 19,
		["Fallout Isle"] = 32,
		["Sovereign Isle"] = 39,
		["Perch Isle"] = 48,
		["Frost Isle"] = 55,
		["Coconut Isle"] = 65,
		["Amber Isle"] = 75,
		["Battlefield Isle"] = 90,
		["Mistpeak Isle"] = 100,
		["World Angler Isle"] = 100,
		["Weather Isle"] = 100,
		["Mystic Reef Isle"] = 100,
	}

	local function GetCanonicalIslandRank(name)
		if CanonicalIslandOrder[name] then
			return CanonicalIslandOrder[name]
		end
		local lowerName = string.lower(name)
		for k, rank in pairs(CanonicalIslandOrder) do
			local lk = string.lower(k)
			if lowerName == lk or string.find(lowerName, lk, 1, true) or string.find(lk, lowerName, 1, true) then
				return rank
			end
		end
		return nil
	end

	local function GetCanonicalIslandPower(name)
		if CanonicalIslandPower[name] then
			return CanonicalIslandPower[name]
		end
		local lowerName = string.lower(name)
		for k, pwr in pairs(CanonicalIslandPower) do
			local lk = string.lower(k)
			if lowerName == lk or string.find(lowerName, lk, 1, true) or string.find(lk, lowerName, 1, true) then
				return pwr
			end
		end
		return nil
	end

	local function GetIslandList()
		local rawIslands = {}
		local seen = {}
		table.clear(IslandTargets)

		local sp = workspace:FindFirstChild("Spawnpoint")
		if not sp then
			return {}
		end

		local startPart = sp:FindFirstChild("Beginning Isle")
		local startPos = startPart and GetModelPart(startPart) and GetModelPart(startPart).Position or Vector3.zero

		local compassOrder = {}
		local compassPower = {}
		if MainGui then
			local menu = MainGui:FindFirstChild("Menu")
			local compass = menu and menu:FindFirstChild("Compass")
			local areaList = compass and compass:FindFirstChild("AreaList")
			if areaList then
				for _, item in ipairs(areaList:GetChildren()) do
					if item:IsA("GuiObject") and item:FindFirstChild("Track") then
						local powerVal = nil
						for _, desc in ipairs(item:GetDescendants()) do
							if desc:IsA("TextLabel") and desc.Text then
								local m = string.match(desc.Text, "Power:%s*(%d+)")
								if m then
									powerVal = tonumber(m)
									break
								end
							end
						end
						if powerVal then
							compassPower[item.Name] = powerVal
						end
						local orderScore = (powerVal or 999) * 1000 + (item.LayoutOrder or 0)
						compassOrder[item.Name] = orderScore
					end
				end
			end
		end

		for _, child in ipairs(sp:GetChildren()) do
			local part = GetModelPart(child)
			if part and not seen[child.Name] then
				seen[child.Name] = true
				local rank = GetCanonicalIslandRank(child.Name)
				local weight
				if rank then
					weight = rank
				elseif compassOrder[child.Name] then
					weight = 1000 + compassOrder[child.Name]
				else
					weight = 1e7 + (part.Position - startPos).Magnitude
				end
				local pwr = compassPower[child.Name] or GetCanonicalIslandPower(child.Name)
				table.insert(rawIslands, {
					name = child.Name,
					part = part,
					weight = weight,
					power = pwr,
				})
			end
		end

		table.sort(rawIslands, function(a, b)
			if a.weight ~= b.weight then
				return a.weight < b.weight
			end
			return a.name < b.name
		end)

		local list = {}
		for _, entry in ipairs(rawIslands) do
			local label = entry.power and (entry.name .. " | " .. tostring(entry.power)) or entry.name
			IslandTargets[label] = entry.part
			IslandTargets[entry.name] = entry.part
			table.insert(list, label)
		end

		return list
	end

	local function TeleportToIsland(islandName)
		if not islandName or islandName == "" then
			return
		end
		if not IslandTargets[islandName] then
			GetIslandList()
		end
		local targetPart = IslandTargets[islandName]
		local char = LocalPlayer.Character or cachedChar
		local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
		if targetPart and hrp then
			hrp.CFrame = targetPart.CFrame + Vector3.new(0, 5, 0)
		end
	end

	local function TeleportUnderIslandWater(islandName)
		if not islandName or islandName == "" then
			return
		end
		if not IslandTargets[islandName] then
			GetIslandList()
		end
		local targetPart = IslandTargets[islandName]
		if not targetPart then
			return
		end
		local waterY = -25
		local ocean = workspace:FindFirstChild("Ocean")
		if ocean then
			for _, child in ipairs(ocean:GetChildren()) do
				if child.Name == "Water" and child:IsA("BasePart") then
					local topY = child.Position.Y + (child.Size.Y * 0.5)
					waterY = topY - 12
					break
				end
			end
		end
		local targetPos =
			Vector3.new(targetPart.Position.X, math.min(waterY, targetPart.Position.Y - 15), targetPart.Position.Z)
		local char = LocalPlayer.Character or cachedChar
		local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
		if hrp then
			hrp.CFrame = CFrame.new(targetPos)
		end
	end

	local NPCTargets = {}

	local function ResolveNPCModelCFrame(obj)
		if not obj then
			return nil
		end
		local part = GetModelPart(obj)
		if part and part:IsDescendantOf(workspace) then
			return part.CFrame, true
		end
		if obj:IsA("PVInstance") then
			local ok, cf = pcall(function()
				return obj:GetPivot()
			end)
			if ok and cf and cf.Position.Magnitude > 1 then
				return cf, false
			end
		end
		return nil, false
	end

	local function GetNPCList()
		local list = {}
		local seen = {}
		table.clear(NPCTargets)

		local function normKey(s)
			return string.lower(string.gsub(tostring(s or ""), "%s+", ""))
		end

		local function addNPC(rawName, obj)
			local clean = tostring(rawName or ""):gsub("[%(%)]", ""):gsub("^%s*(.-)%s*$", "%1")
			if clean == "" then
				return
			end
			local norm = normKey(clean)
			if norm == "taosi" or norm == "taoist" then
				clean = "Taoist"
				norm = "taoist"
			elseif norm == "maosan" or norm == "maoshan" then
				clean = "Maoshan"
				norm = "maoshan"
			elseif norm == "longdiaohai" then
				clean = "Long DiaoHai"
				norm = "longdiaohai"
			elseif norm == "enzo" then
				clean = "Enzo"
				norm = "enzo"
			elseif norm == "green" or norm == "blue" or norm == "yellow" or norm == "godspirit" then
				clean = "God Spirit"
				norm = "godspirit"
			end
			if obj and obj:IsDescendantOf(workspace) then
				NPCTargets[clean] = obj
				NPCTargets[norm] = obj
			end
			if not seen[norm] then
				seen[norm] = true
				table.insert(list, clean)
			end
		end

		local wsNPC = workspace:FindFirstChild("NPC")
		local funcFolder = wsNPC and wsNPC:FindFirstChild("Function")
		if funcFolder then
			for _, child in ipairs(funcFolder:GetChildren()) do
				if not child:IsA("Folder") and child.Name ~= "" then
					addNPC(child.Name, child)
				end
			end
		end

		local rsNPC = ReplicatedStorage:FindFirstChild("NPC")
		local rsFunc = rsNPC and rsNPC:FindFirstChild("Function")
		if rsFunc then
			for _, child in ipairs(rsFunc:GetChildren()) do
				if not child:IsA("Folder") and child.Name ~= "" then
					addNPC(child.Name, nil)
				end
			end
		end

		addNPC("Taoist", nil)
		addNPC("Maoshan", nil)
		addNPC("God Spirit", nil)
		addNPC("Enzo", nil)
		addNPC("Long DiaoHai", nil)

		local priorityRank = {
			taoist = 1,
			maoshan = 2,
			godspirit = 3,
			enzo = 4,
			longdiaohai = 5,
		}

		table.sort(list, function(a, b)
			local rA = priorityRank[normKey(a)] or 999
			local rB = priorityRank[normKey(b)] or 999
			if rA ~= rB then
				return rA < rB
			end
			return tostring(a):lower() < tostring(b):lower()
		end)
		return list
	end

	local function TeleportToNPC(npcName)
		if not npcName or npcName == "" then
			return
		end
		local lowerNpc = string.lower(string.gsub(tostring(npcName), "%s+", ""))
		local targetCF = nil
		local targetObj = nil

		if lowerNpc == "blue" or lowerNpc == "green" or lowerNpc == "yellow" or lowerNpc == "godspirit" then
			local gList = FindAllGodSpirits()
			if #gList > 0 then
				targetObj = gList[1].obj or gList[1].part
				targetCF = gList[1].cf
			end
			if not targetCF then
				pcall(function()
					Fluent:Notify({
						Title = "Teleport NPC",
						Content = "God Spirit has not spawned on the map yet!",
						Duration = 4,
					})
				end)
				return
			end
		elseif lowerNpc == "taoist" or lowerNpc == "taosi" then
			local _, tInfo = FindSpecialEntities()
			if tInfo and tInfo.cf then
				targetObj = tInfo.obj or tInfo.part
				targetCF = tInfo.cf
			end
		elseif lowerNpc == "maoshan" or lowerNpc == "maosan" then
			local mInfo = FindSpecialEntities()
			if mInfo and mInfo.cf then
				targetObj = mInfo.obj or mInfo.part
				targetCF = mInfo.cf
			end
		elseif string.find(lowerNpc, "longdiaohai", 1, true) or lowerNpc == "enzo" then
			local wantSecret = string.find(lowerNpc, "longdiaohai", 1, true) ~= nil
			local bossObj, bossPart = FindBossTarget(wantSecret)
			if bossPart and bossPart:IsDescendantOf(workspace) then
				targetObj = bossObj or bossPart
				targetCF = bossPart.CFrame
			else
				local wsNPC = workspace:FindFirstChild("NPC")
				local bossFolder = wsNPC and wsNPC:FindFirstChild("Boss")
				if bossFolder then
					for _, boss in ipairs(bossFolder:GetChildren()) do
						if IsSecretBossEntity(boss) == wantSecret then
							local cf = ResolveNPCModelCFrame(boss)
							if cf then
								targetObj = boss
								targetCF = cf
								break
							end
						end
					end
				end
			end
		end

		if not targetCF then
			local wsNPC = workspace:FindFirstChild("NPC")
			local funcFolder = wsNPC and wsNPC:FindFirstChild("Function")
			if funcFolder then
				local direct = funcFolder:FindFirstChild(npcName)
				if direct and not direct:IsA("Folder") then
					local cf = ResolveNPCModelCFrame(direct)
					if cf then
						targetObj = direct
						targetCF = cf
					end
				end
				if not targetCF then
					for _, child in ipairs(funcFolder:GetChildren()) do
						if not child:IsA("Folder") then
							local cNorm = string.lower(string.gsub(tostring(child.Name), "%s+", ""))
							local aNorm = string.lower(string.gsub(tostring(child:GetAttribute("Name") or ""), "%s+", ""))
							if cNorm == lowerNpc or aNorm == lowerNpc then
								local cf = ResolveNPCModelCFrame(child)
								if cf then
									targetObj = child
									targetCF = cf
									break
								end
							end
						end
					end
				end
			end
		end

		if not targetCF then
			local cached = NPCTargets[npcName] or NPCTargets[lowerNpc]
			if cached and cached:IsDescendantOf(workspace) then
				local cf = ResolveNPCModelCFrame(cached)
				if cf then
					targetObj = cached
					targetCF = cf
				end
			end
		end

		if not targetCF then
			pcall(function()
				Fluent:Notify({
					Title = "Teleport NPC",
					Content = npcName .. " has not spawned on the map yet!",
					Duration = 4,
				})
			end)
			return
		end

		local char = LocalPlayer.Character or cachedChar
		local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
		if hrp then
			task.spawn(function()
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(targetCF.Position, 2)
				end)
				if targetObj and targetObj:IsDescendantOf(workspace) then
					local refreshedCF = ResolveNPCModelCFrame(targetObj)
					if refreshedCF then
						targetCF = refreshedCF
					end
				end
				local char = LocalPlayer.Character or cachedChar
				local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
				if hrp then
					hrp.CFrame = targetCF * CFrame.new(0, 3, -4)
				end
			end)
		end
	end

	local function GetPlayerList()
		local list = {}
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				table.insert(list, plr.Name)
			end
		end
		table.sort(list, function(a, b)
			return string.lower(a) < string.lower(b)
		end)
		return list
	end

	local function TeleportToPlayer(targetName)
		if not targetName or targetName == "" then
			return
		end
		local targetPlr = Players:FindFirstChild(targetName)
		if not targetPlr then
			for _, plr in ipairs(Players:GetPlayers()) do
				if
					plr ~= LocalPlayer
					and (
						string.lower(plr.Name) == string.lower(targetName)
						or string.lower(plr.DisplayName) == string.lower(targetName)
					)
				then
					targetPlr = plr
					break
				end
			end
		end
		if not targetPlr then
			pcall(function()
				Fluent:Notify({
					Title = "Teleport Player",
					Content = "Player " .. tostring(targetName) .. " not found!",
					Duration = 3,
				})
			end)
			return
		end

		local tChar = targetPlr.Character
		local tHrp = tChar
			and (
				tChar:FindFirstChild("HumanoidRootPart")
				or tChar:FindFirstChild("Torso")
				or tChar:FindFirstChild("UpperTorso")
			)
		if not tHrp then
			pcall(function()
				Fluent:Notify({
					Title = "Teleport Player",
					Content = targetPlr.Name .. " has no character spawned!",
					Duration = 3,
				})
			end)
			return
		end

		local char = LocalPlayer.Character or cachedChar
		local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
		if hrp then
			hrp.CFrame = tHrp.CFrame * CFrame.new(0, 2, 3)
		end
	end

	local KnownCodes = {}

	local function RedeemAllCodes()
		task.spawn(function()
			local codeSet = {}
			for _, c in ipairs(KnownCodes) do
				codeSet[c] = true
			end
			local function scanContainer(container)
				if not container then
					return
				end
				if container:IsA("ModuleScript") then
					local ok, data = pcall(require, container)
					if ok and type(data) == "table" then
						for k, v in pairs(data) do
							if type(k) == "string" then
								codeSet[k] = true
							end
							if type(v) == "string" then
								codeSet[v] = true
							end
						end
					end
				end
				for _, child in ipairs(container:GetChildren()) do
					codeSet[child.Name] = true
					if child:IsA("StringValue") and child.Value ~= "" then
						codeSet[child.Value] = true
					end
				end
			end
			scanContainer(Info:FindFirstChild("Code"))
			scanContainer(Info:FindFirstChild("Codes"))
			scanContainer(PlayerData:FindFirstChild("Code"))
			scanContainer(PlayerData:FindFirstChild("Codes"))

			for code in pairs(codeSet) do
				pcall(function()
					RedeemCodeEvent:FireServer(code)
				end)
				task.wait(0.15)
			end
		end)
	end

	local function OpenMenuFrameRemotely(frameName)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local mg = (pg and pg:FindFirstChild("MainGui")) or MainGui
		local menu = mg and mg:FindFirstChild("Menu")
		if not menu then
			return false
		end
		local target = menu:FindFirstChild(frameName)
		if not target and (string.lower(frameName) == "trait" or string.find(string.lower(frameName), "trait")) then
			for _, child in pairs(menu:GetChildren()) do
				local lName = string.lower(child.Name)
				if string.find(lName, "trait") or string.find(lName, "reroll") then
					target = child
					frameName = child.Name
					break
				end
			end
			if not target then
				for _, desc in pairs(mg:GetDescendants()) do
					if desc:IsA("Frame") then
						local lName = string.lower(desc.Name)
						if string.find(lName, "trait") or string.find(lName, "reroll") then
							target = desc
							break
						end
					end
				end
			end
		end
		if not target then
			return false
		end
		for _, child in pairs(menu:GetChildren()) do
			if child:IsA("Frame") and child.Name ~= "Info" and child.Name ~= "Black" and child.Name ~= "Dialogue" then
				if child == target or child.Name == frameName then
					child.Visible = not child.Visible
				else
					child.Visible = false
				end
			end
		end
		if target.Parent ~= menu then
			target.Visible = not target.Visible
		end
		return target.Visible
	end

	local OriginalLighting = {
		Brightness = Lighting.Brightness,
		ClockTime = Lighting.ClockTime,
		FogEnd = Lighting.FogEnd,
		FogStart = Lighting.FogStart,
		GlobalShadows = Lighting.GlobalShadows,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
	}

	local OriginalAtmosphere = {}
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Atmosphere") then
			OriginalAtmosphere[child] = {
				Density = child.Density,
				Haze = child.Haze,
				Glare = child.Glare,
			}
		end
	end

	local applyingLighting = false

	local function ApplyLightingSettings()
		if applyingLighting then
			return
		end
		applyingLighting = true
		pcall(function()
			if Config.FullBright then
				Lighting.Brightness = 2
				Lighting.ClockTime = 14
				Lighting.GlobalShadows = false
				Lighting.Ambient = Color3.fromRGB(255, 255, 255)
				Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
			end
			if Config.NoFog then
				Lighting.FogStart = 100000
				Lighting.FogEnd = 100000
				for _, child in ipairs(Lighting:GetChildren()) do
					if child:IsA("Atmosphere") then
						if not OriginalAtmosphere[child] then
							OriginalAtmosphere[child] = {
								Density = child.Density,
								Haze = child.Haze,
								Glare = child.Glare,
							}
						end
						child.Density = 0
						child.Haze = 0
						child.Glare = 0
					end
				end
			end
		end)
		applyingLighting = false
	end

	local function RestoreFullBright()
		applyingLighting = true
		pcall(function()
			Lighting.Brightness = OriginalLighting.Brightness
			Lighting.ClockTime = OriginalLighting.ClockTime
			Lighting.GlobalShadows = OriginalLighting.GlobalShadows
			Lighting.Ambient = OriginalLighting.Ambient
			Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
		end)
		applyingLighting = false
	end

	local function RestoreNoFog()
		applyingLighting = true
		pcall(function()
			Lighting.FogStart = OriginalLighting.FogStart
			Lighting.FogEnd = OriginalLighting.FogEnd
			for atm, orig in pairs(OriginalAtmosphere) do
				if atm and atm.Parent then
					atm.Density = orig.Density
					atm.Haze = orig.Haze
					atm.Glare = orig.Glare
				end
			end
		end)
		applyingLighting = false
	end

	Lighting.Changed:Connect(function()
		if Config.FullBright or Config.NoFog then
			ApplyLightingSettings()
		end
	end)

	ApplyLightingSettings()

	Config.Language = "en" -- mở menu lúc nào cũng là tiếng Anh
	Fluent.Lang = Config.Language
	local Window = Fluent:CreateWindow({
		Title = "StarIce Hub",
		SubTitle = "Heavyweight Fishing",
		TabWidth = 130,
		Size = UDim2.fromOffset(460, 400),
		Acrylic = false,
		Theme = "Amethyst",
		MinimizeKey = Enum.KeyCode[Config.MinimizeKey] or Enum.KeyCode.LeftControl,
	})
	pcall(function()
		if Fluent and Fluent.GUI then
			Fluent.GUI.DisplayOrder = 5000
		end
	end)

	local Tabs = {
		Home = Window:AddTab({ Title = "Home" }),
		Main = Window:AddTab({ Title = "Fishing" }),
		Boss = Window:AddTab({ Title = "Mini Game" }),
		Quest = Window:AddTab({ Title = "Quests" }),
		LimitedEvent = Window:AddTab({ Title = "Limited Event" }),
		Teleport = Window:AddTab({ Title = "Teleport" }),
		Shop = Window:AddTab({ Title = "Shop" }),
		ServerHop = Window:AddTab({ Title = "Server Hop" }),
		Upgrade = Window:AddTab({ Title = "Upgrade" }),
		Player = Window:AddTab({ Title = "Player" }),
		Misc = Window:AddTab({ Title = "Misc" }),
		Settings = Window:AddTab({ Title = "Settings" }),
	}

	Tabs.Home:AddSection("SESSION")
	;(function()
		local white, green = Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 243, 190)
		local gold, blue, violet = Color3.fromRGB(150, 225, 255), Color3.fromRGB(175, 210, 255), Color3.fromRGB(205, 225, 255)
		local v = Tabs.Home:AddGrid({
			{ "Level", white }, { "Balance", green }, { "Session", green },
			{ "Rod", gold }, { "Crystal", blue }, { "Essence", white },
			{ "Bait", green }, { "Fish Caught", gold }, { "Ticket", violet },
			{ "Trait Reroll", gold }, { "Heaviest Fish", gold }, { "Base HP", gold },
		}, "StarIce Hub · Heavyweight Fishing")

		-- tìm giá trị theo tên trong dữ liệu người chơi; không thấy thì hiện "--"
		local found, nextDeep = {}, {}
		local function find(...)
			local first = ...
			local hit = found[first]
			if hit and hit.Parent then
				return hit.Value
			end
			-- dò sâu toàn bộ dữ liệu rất tốn: tên không có thì 10 giây mới dò lại
			local deep = os.clock() >= (nextDeep[first] or 0)
			if deep then
				nextDeep[first] = os.clock() + 10
			end
			for _, name in ipairs({ ... }) do
				for _, root in ipairs({ PlayerData, LocalPlayer:FindFirstChild("leaderstats") }) do
					local o = root:FindFirstChild(name) or (deep and root:FindFirstChild(name, true))
					if o and o:IsA("ValueBase") then
						found[first] = o
						return o.Value
					end
				end
				local attr = PlayerData:GetAttribute(name) or LocalPlayer:GetAttribute(name)
				if attr ~= nil then
					return attr
				end
			end
		end
		local function comma(x)
			if type(x) ~= "number" then
				return x ~= nil and x ~= "" and tostring(x) or "--"
			end
			local text = tostring(math.floor(x))
			local n
			repeat
				text, n = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
			until n == 0
			return text
		end

		-- cá nặng nhất từng câu: dò trong dữ liệu người chơi theo nhiều kiểu tên
		local function isRecordName(name)
			name = string.gsub(string.lower(name), "[%s_%-]", "")
			for _, key in ipairs({ "heaviest", "biggestfish", "largestfish", "bestweight", "recordweight", "bestfish" }) do
				if string.find(name, key, 1, true) then
					return true
				end
			end
			return false
		end
		local recordValue
		local nextScan = 0
		local function heaviest()
			if recordValue and recordValue.Parent then
				return recordValue.Value
			end
			if os.clock() < nextScan then
				return nil
			end
			nextScan = os.clock() + 10
			for _, root in ipairs({ PlayerData, LocalPlayer:FindFirstChild("leaderstats") }) do
				for _, o in ipairs(root:GetDescendants()) do
					if o:IsA("ValueBase") and isRecordName(o.Name) then
						recordValue = o
						return o.Value
					end
				end
				for name, value in pairs(root:GetAttributes()) do
					if isRecordName(name) then
						return value
					end
				end
			end
			for name, value in pairs(LocalPlayer:GetAttributes()) do
				if isRecordName(name) then
					return value
				end
			end
		end

		-- không tìm thấy thì ghi danh sách dữ liệu ra file để tra tên đúng
		local dumped = false
		local function dumpData()
			if dumped or not writefile then
				return
			end
			dumped = true
			local lines = {}
			for _, o in ipairs(PlayerData:GetDescendants()) do
				local path = string.sub(o:GetFullName(), #PlayerData:GetFullName() + 2)
				table.insert(lines, path .. (o:IsA("ValueBase") and (" = " .. tostring(o.Value)) or ""))
				for name, value in pairs(o:GetAttributes()) do
					table.insert(lines, path .. " @" .. name .. " = " .. tostring(value))
				end
			end
			for name, value in pairs(PlayerData:GetAttributes()) do
				table.insert(lines, "@" .. name .. " = " .. tostring(value))
			end
			pcall(function()
				if makefolder and isfolder and not isfolder("MoMoHub") then
					makefolder("MoMoHub")
				end
				writefile("MoMoHub/du_lieu.txt", table.concat(lines, "\n"))
			end)
		end

		local started = os.clock()
		task.spawn(function()
			while not Fluent.Unloaded do
				pcall(function()
					if not Fluent.Shown(v[1]) then return end -- menu ẩn hoặc đang ở tab khác
					local t = math.floor(os.clock() - started)
					local level = PlayerData:FindFirstChild("Level")
					local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					local data = {
						comma(level and level:FindFirstChild("Level") and level.Level.Value),
						comma(find("Cash")),
						string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60),
						comma(find("FishingRod")),
						comma(find("Crystal")),
						comma(find("Essence", "EssenceOrb", "Orb", "Orbs")),
						comma(find("EquippedBait", "CurrentBait")),
						comma(find("FishCaught", "FishesCaught", "TotalFishCaught", "Caught")),
						comma(find("Ticket")),
						comma(find("TraitReroll", "TraitRerolls", "Trait Reroll")),
						tostring(heaviest() or "--"),
						comma(find("BaseHP", "Base HP") or (hum and hum.MaxHealth)),
					}
					for i = 1, #v do
						v[i].Text = data[i]
					end
					if data[11] == "--" and t >= 5 then
						dumpData()
					end
				end)
				task.wait(1)
			end
		end)
	end)()

	local FlyToggleObj, NoclipToggleObj

	local lastFlyToggleTime = 0
	local function toggleFly()
		local now = tick()
		if now - lastFlyToggleTime < 0.25 then
			return
		end
		lastFlyToggleTime = now
		if FlyToggleObj then
			FlyToggleObj:SetValue(not Config.FlyEnabled)
		else
			Config.FlyEnabled = not Config.FlyEnabled
			SaveConfig()
			if Config.FlyEnabled then
				startFly()
			else
				stopFly()
			end
		end
	end

	local lastNoclipToggleTime = 0
	local function toggleNoclip()
		local now = tick()
		if now - lastNoclipToggleTime < 0.25 then
			return
		end
		lastNoclipToggleTime = now
		if NoclipToggleObj then
			NoclipToggleObj:SetValue(not Config.NoclipEnabled)
		else
			Config.NoclipEnabled = not Config.NoclipEnabled
			SaveConfig()
		end
	end

	Tabs.Main:AddSection("Fishing")

	Tabs.Main:AddToggle("AutoCastToggle", {
		Title = "Auto Cast",
		Default = Config.AutoCast,
		Callback = function(Value)
			Config.AutoCast = Value
			SaveConfig()
		end,
	})

	Tabs.Main:AddToggle("AutoLockBarToggle", {
		Title = "Auto Lock Bar",
		Default = Config.AutoLockBar,
		Callback = function(Value)
			Config.AutoLockBar = Value
			SaveConfig()
			if Value then
				BindFishingBarLock()
				LockFishingBar()
			end
		end,
	})

	Tabs.Main:AddDropdown("AutoCastMethodDropdown", {
		Title = "Cast Method",
		Values = { "Instant", "Delay" },
		Default = Config.AutoCastMethod or "Instant",
		Multi = false,
		Callback = function(Value)
			Config.AutoCastMethod = Value or "Instant"
			SaveConfig()
		end,
	})

	Tabs.Main:AddSlider("CastDelaySlider", {
		Title = "Cast Delay Sec",
		Default = Config.CastDelay or 1,
		Min = 1,
		Max = 10,
		Rounding = 1,
		Callback = function(Value)
			Config.CastDelay = Value
			SaveConfig()
		end,
	})

	Tabs.Main:AddToggle("AutoSkillToggle", {
		Title = "Auto Skill",
		Default = Config.AutoSkill,
		Callback = function(Value)
			Config.AutoSkill = Value
			SaveConfig()
		end,
	})

	local allSkillKeys = { "Z", "X", "C", "V" }
	local defaultSkillSelection = {}
	for _, k in ipairs(Config.SkillOrder) do
		defaultSkillSelection[k] = true
	end

	local SkillDropdown = Tabs.Main:AddDropdown("SelectSkillDropdown", {
		Title = "Select Skill",
		Values = allSkillKeys,
		Default = defaultSkillSelection,
		Multi = true,
	})

	local origSkillDisplay = SkillDropdown.Display
	if origSkillDisplay then
		SkillDropdown.Display = function(self, ...)
			local savedValues = self.Values
			self.Values = Config.SkillOrder
			local res = origSkillDisplay(self, ...)
			self.Values = savedValues
			return res
		end
	end

	SkillDropdown:OnChanged(function(Value)
		if type(Value) ~= "table" then
			return
		end
		for i = #Config.SkillOrder, 1, -1 do
			local k = Config.SkillOrder[i]
			if not Value[k] then
				table.remove(Config.SkillOrder, i)
			end
		end
		for _, k in ipairs(allSkillKeys) do
			if Value[k] and not table.find(Config.SkillOrder, k) then
				table.insert(Config.SkillOrder, k)
			end
		end
		if SkillDropdown.Display then
			SkillDropdown:Display()
		end
		SaveConfig()
	end)

	if SkillDropdown.Display then
		SkillDropdown:Display()
	end

	Tabs.Main:AddSection("Bait")

	do
		local AutoEquipBestBaitToggleObj, AutoEquipBaitToggleObj
		local allBaitsList = GetAllBaits()
		if
			(Config.SelectedEquipBait == "" or not table.find(allBaitsList, Config.SelectedEquipBait))
			and #allBaitsList > 0
		then
			Config.SelectedEquipBait = allBaitsList[1]
		end

		AutoEquipBestBaitToggleObj = Tabs.Main:AddToggle("AutoEquipBestBaitToggle", {
			Title = "Auto Equip Best Bait",
			Default = Config.AutoEquipBestBait,
			Callback = function(Value)
				Config.AutoEquipBestBait = Value
				if Value then
					if Config.AutoEquipBait then
						Config.AutoEquipBait = false
						if AutoEquipBaitToggleObj then
							pcall(function()
								AutoEquipBaitToggleObj:SetValue(false)
							end)
						end
					end
					task.spawn(function()
						StepAutoEquipBestBait(true)
					end)
				end
				SaveConfig()
			end,
		})

		AutoEquipBaitToggleObj = Tabs.Main:AddToggle("AutoEquipBaitToggle", {
			Title = "Auto Equip Bait",
			Default = Config.AutoEquipBait,
			Callback = function(Value)
				Config.AutoEquipBait = Value
				if Value then
					if Config.AutoEquipBestBait then
						Config.AutoEquipBestBait = false
						if AutoEquipBestBaitToggleObj then
							pcall(function()
								AutoEquipBestBaitToggleObj:SetValue(false)
							end)
						end
					end
					task.spawn(function()
						StepAutoEquipBait(true)
					end)
				end
				SaveConfig()
			end,
		})

		Tabs.Main:AddDropdown("SelectEquipBaitDropdown", {
			Title = "Select Bait",
			Values = allBaitsList,
			Default = Config.SelectedEquipBait ~= "" and Config.SelectedEquipBait or allBaitsList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedEquipBait = Value or ""
				SaveConfig()
				if Config.AutoEquipBait then
					task.spawn(function()
						StepAutoEquipBait(true)
					end)
				end
			end,
		})
	end

	do
		local recipeList = {}
		for name in pairs(BAIT_RECIPES) do
			table.insert(recipeList, name)
		end
		table.sort(recipeList)
		MatState.toggle = Tabs.Main:AddToggle("AutoFarmMaterialBaitToggle", {
			Title = "Auto Farm Material Bait",
			Default = Config.AutoFarmMaterialBait,
			Callback = function(Value)
				Config.AutoFarmMaterialBait = Value
				if not Value then
					isMaterialFarmCastingAllowed = false
					currentMaterialTargets = {}
				end
				SaveConfig()
			end,
		})
		Tabs.Main:AddDropdown("MaterialBaitDropdown", {
			Title = "Select Material Bait",
			Values = recipeList,
			Default = table.find(recipeList, Config.SelectedMaterialBait) and Config.SelectedMaterialBait or recipeList[1],
			Multi = false,
			Callback = function(Value)
				if Value and Value ~= Config.SelectedMaterialBait then
					Config.MaterialBaitMade = 0 -- đổi loại mồi thì đếm lại
				end
				Config.SelectedMaterialBait = Value or Config.SelectedMaterialBait
				SaveConfig()
			end,
		})
		local baitTargetInput
		baitTargetInput = Tabs.Main:AddInput("MaterialBaitTargetInput", {
			Title = "Số mồi muốn farm (10 - 200)",
			Default = tostring(Config.MaterialBaitTarget or 0),
			Numeric = true,
			Finished = true,
			Callback = function(Value)
				-- gõ chữ hoặc để trống thì giữ số cũ, ngoài khoảng thì ép về 10 hoặc 200
				local n = math.clamp(math.floor(tonumber(Value) or Config.MaterialBaitTarget), 10, 200)
				if n ~= Config.MaterialBaitTarget then
					Config.MaterialBaitTarget = n
					SaveConfig()
				end
				if Value ~= tostring(n) then
					baitTargetInput:SetValue(n) -- hiện lại số hợp lệ trong ô
				end
			end,
		})
	end

	Tabs.Main:AddSection("Dumb Guy")

	Tabs.Main:AddToggle("AutoGiveFishToggle", {
		Title = "Auto Give Fish",
		Default = Config.AutoGiveFish,
		Callback = function(Value)
			Config.AutoGiveFish = Value
			SaveConfig()
		end,
	})


	local function ScanAndFavoriteBossFish()
		if not Config.AutoFavoriteBoss then
			return
		end
		local inv = PlayerData and PlayerData:FindFirstChild("Inventory")
		if not inv then
			return
		end
		local favRemote = Events and Events:FindFirstChild("FavoriteItem")
		if not favRemote then
			return
		end

		local targets = {}
		if type(Config.AutoFavoriteBossTarget) == "table" then
			for k, v in pairs(Config.AutoFavoriteBossTarget) do
				if type(k) == "string" and v == true then
					table.insert(targets, string.lower(k))
				elseif type(v) == "string" and v ~= "" then
					table.insert(targets, string.lower(v))
				end
			end
		end

		for _, child in ipairs(inv:GetChildren()) do
			local itemName = child.Name
			if not string.find(itemName, "| Favorite", 1, true) then
				local fName = GetFishNameFromItem(itemName)
				local shouldFav = false
				if #targets > 0 then
					local fNameLower = string.lower(fName)
					for _, t in ipairs(targets) do
						if fNameLower == t then
							shouldFav = true
							break
						end
					end
				else
					shouldFav = IsBossFish(fName)
				end
				if shouldFav then
					pcall(function()
						favRemote:FireServer(itemName)
					end)
					task.wait(0.15)
				end
			end
		end
	end

	pcall(function()
		local inv = PlayerData and PlayerData:WaitForChild("Inventory", 5)
		if inv then
			inv.ChildAdded:Connect(function(child)
				task.wait(0.2)
				if not child or not child.Parent then
					return
				end
				local itemName = child.Name
				if not string.find(itemName, "| Favorite", 1, true) then
					local fName = GetFishNameFromItem(itemName)
					local fNameLower = string.lower(fName)
					if Config.AutoFavoriteBoss then
						local targets = {}
						if type(Config.AutoFavoriteBossTarget) == "table" then
							for k, v in pairs(Config.AutoFavoriteBossTarget) do
								if type(k) == "string" and v == true then
									table.insert(targets, string.lower(k))
								elseif type(v) == "string" and v ~= "" then
									table.insert(targets, string.lower(v))
								end
							end
						end
						local shouldFav = false
						if #targets > 0 then
							for _, t in ipairs(targets) do
								if fNameLower == t then
									shouldFav = true
									break
								end
							end
						else
							shouldFav = IsBossFish(fName)
						end
						if shouldFav then
							local favRemote = Events and Events:FindFirstChild("FavoriteItem")
							if favRemote then
								pcall(function()
									favRemote:FireServer(itemName)
								end)
							end
						end
					end
				end
			end)
		end
	end)

	local bossListItems = GetBossList()

	local function ExtractSelectedBosses(raw)
		local selected = {}
		if type(raw) == "table" then
			for k, v in pairs(raw) do
				local name = nil
				if type(k) == "string" and v == true then
					name = k
				elseif type(v) == "string" and v ~= "" then
					name = v
				end
				if name and table.find(bossListItems, name) and not table.find(selected, name) then
					table.insert(selected, name)
				end
			end
		elseif type(raw) == "string" and table.find(bossListItems, raw) then
			table.insert(selected, raw)
		end
		return selected
	end

	local function AttachDropdownSearch(dropdownObj)
		task.spawn(function()
			task.wait(0.2)
			pcall(function()
				local libGui = Fluent.GUI
					or (LocalPlayer.PlayerGui and LocalPlayer.PlayerGui:FindFirstChild("ScreenGui"))
				if not libGui then
					return
				end
				for _, desc in ipairs(libGui:GetDescendants()) do
					if
						desc:IsA("ScrollingFrame")
						and desc.Parent
						and desc.Parent:IsA("Frame")
						and desc.Parent.Parent
						and desc.Parent.Parent:IsA("Frame")
					then
						local holder = desc.Parent
						local popup = holder.Parent
						local uiList = desc:FindFirstChildOfClass("UIListLayout")
						if uiList and not holder:FindFirstChild("DropdownSearchBox") then
							local hasMatch = false
							local optCount = 0
							for _, opt in ipairs(desc:GetChildren()) do
								if opt:IsA("TextButton") and opt:FindFirstChild("ButtonLabel") then
									optCount = optCount + 1
									local bText = opt.ButtonLabel.Text
									if table.find(bossListItems, bText) then
										hasMatch = true
									end
								end
							end
							if hasMatch and optCount > 5 then
								local searchBox = Instance.new("TextBox")
								searchBox.Name = "DropdownSearchBox"
								searchBox.Size = UDim2.new(1, -12, 0, 26)
								searchBox.Position = UDim2.new(0, 6, 0, 6)
								searchBox.BackgroundColor3 = Color3.fromRGB(30, 70, 102)
								searchBox.BackgroundTransparency = 0.7
								searchBox.Text = ""
								searchBox.TextColor3 = Color3.fromRGB(235, 248, 255)
								searchBox.PlaceholderColor3 = Color3.fromRGB(165, 200, 225)
								searchBox.PlaceholderText = Fluent.Lang == "vi" and "Tìm boss..." or "Search boss..."
								searchBox.Font = Enum.Font.Gotham
								searchBox.TextSize = 12
								searchBox.TextXAlignment = Enum.TextXAlignment.Left
								searchBox.ClearTextOnFocus = false
								searchBox.Parent = holder

								local boxCorner = Instance.new("UICorner")
								boxCorner.CornerRadius = UDim.new(0, 5)
								boxCorner.Parent = searchBox

								local boxStroke = Instance.new("UIStroke")
								boxStroke.Color = Color3.fromRGB(130, 210, 255)
								boxStroke.Transparency = 0.65
								boxStroke.Thickness = 1
								boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
								boxStroke.Parent = searchBox

								local boxPad = Instance.new("UIPadding")
								boxPad.PaddingLeft = UDim.new(0, 8)
								boxPad.PaddingRight = UDim.new(0, 8)
								boxPad.Parent = searchBox

								desc.Position = UDim2.new(0, 5, 0, 36)
								desc.Size = UDim2.new(1, -5, 1, -42)

								searchBox:GetPropertyChangedSignal("Text"):Connect(function()
									local q = string.lower(string.gsub(searchBox.Text, "^%s*(.-)%s*$", "%1"))
									local visibleCount = 0
									for _, opt in ipairs(desc:GetChildren()) do
										if opt:IsA("TextButton") and opt:FindFirstChild("ButtonLabel") then
											local optText = string.lower(opt.ButtonLabel.Text)
											if q == "" or string.find(optText, q, 1, true) then
												opt.Visible = true
												visibleCount = visibleCount + 1
											else
												opt.Visible = false
											end
										end
									end
									desc.CanvasSize = UDim2.new(0, 0, 0, uiList.AbsoluteContentSize.Y)
								end)
							end
						end
					end
				end
			end)
		end)
	end

	Tabs.LimitedEvent:AddSection("Auto Give Fish")

	Tabs.LimitedEvent:AddToggle("AutoGiveEventFishToggle", {
		Title = "Auto Give Fish",
		Default = Config.AutoGiveEventFish,
		Callback = function(Value)
			Config.AutoGiveEventFish = Value
			SaveConfig()
		end,
	})

	local defaultEventGiveTargets = ExtractSelectedBosses(Config.AutoGiveEventFishTarget)
	Config.AutoGiveEventFishTarget = defaultEventGiveTargets

	local EventGiveFishDropdownObj = Tabs.LimitedEvent:AddDropdown("AutoGiveEventFishDropdown", {
		Title = "Select Boss Fish",
		Values = bossListItems,
		Default = defaultEventGiveTargets,
		Multi = true,
		Callback = function(Value)
			Config.AutoGiveEventFishTarget = ExtractSelectedBosses(Value)
			SaveConfig()
		end,
	})

	AttachDropdownSearch(EventGiveFishDropdownObj)

	Tabs.Main:AddSection("Filter Boss")

	Tabs.Main:AddToggle("FilterBossToggle", {
		Title = "Filter Boss",
		Default = Config.FilterFishEnabled,
		Callback = function(Value)
			Config.FilterFishEnabled = Value
			SaveConfig()
		end,
	})

	local function ToMultiDefault(list)
		local map = {}
		if type(list) == "table" then
			for _, name in ipairs(list) do
				map[name] = true
			end
		end
		return map
	end

	local defaultBossTargets = ExtractSelectedBosses(Config.FilterFishTarget)
	Config.FilterFishTarget = defaultBossTargets

	local FilterBossDropdownObj = Tabs.Main:AddDropdown("FilterBossDropdown", {
		Title = "Select Boss",
		Values = bossListItems,
		Default = ToMultiDefault(defaultBossTargets),
		Multi = true,
		Callback = function(Value)
			Config.FilterFishTarget = ExtractSelectedBosses(Value)
			SaveConfig()
		end,
	})
	FilterBossDropdownObj:OnChanged(function(Value)
		Config.FilterFishTarget = ExtractSelectedBosses(Value)
		SaveConfig()
	end)

	AttachDropdownSearch(FilterBossDropdownObj)

	Tabs.Main:AddSection("Auto Favorite Boss")

	Tabs.Main:AddToggle("AutoFavoriteBossToggle", {
		Title = "Auto Favorite Boss Fish",
		Default = Config.AutoFavoriteBoss,
		Callback = function(Value)
			Config.AutoFavoriteBoss = Value
			SaveConfig()
			if Value then
				task.spawn(ScanAndFavoriteBossFish)
			end
		end,
	})

	local defaultFavTargets = ExtractSelectedBosses(Config.AutoFavoriteBossTarget)

	local FavBossDropdownObj = Tabs.Main:AddDropdown("AutoFavoriteBossDropdown", {
		Title = "Select Boss Fish",
		Values = bossListItems,
		Default = ToMultiDefault(defaultFavTargets),
		Multi = true,
		Callback = function(Value)
			Config.AutoFavoriteBossTarget = ExtractSelectedBosses(Value)
			SaveConfig()
			if Config.AutoFavoriteBoss then
				task.spawn(ScanAndFavoriteBossFish)
			end
		end,
	})
	FavBossDropdownObj:OnChanged(function(Value)
		Config.AutoFavoriteBossTarget = ExtractSelectedBosses(Value)
		SaveConfig()
		if Config.AutoFavoriteBoss then
			task.spawn(ScanAndFavoriteBossFish)
		end
	end)

	AttachDropdownSearch(FavBossDropdownObj)

	Tabs.Boss:AddSection("Boss Fight")

	do
		local bossModes = { "Normal", "Hard", "Nightmare" }
		if not table.find(bossModes, Config.BossMode) then
			Config.BossMode = "Normal"
		end

		Tabs.Boss:AddDropdown("SelectBossModeDropdown", {
			Title = "Select Boss Mode",
			Values = bossModes,
			Default = Config.BossMode,
			Multi = false,
			Callback = function(Value)
				Config.BossMode = Value or "Normal"
				SaveConfig()
			end,
		})
	end

	Tabs.Boss:AddToggle("AutoBossToggle", {
		Title = "Auto Enzo",
		Default = Config.AutoBoss,
		Callback = function(Value)
			Config.AutoBoss = Value
			SaveConfig()
			if Value then
				task.spawn(function()
					CheckBossStatusOnToggle(false)
				end)
			else
				BossState.failCounts["Enzo"] = 0
				if BossState.pendingTarget == "Enzo" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
				end
				if not Config.AutoSecretBoss and not BossState.IsBossFightVisual(cachedChar, FishingGui and FishingGui.Visible) then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
			end
		end,
	})

	Tabs.Boss:AddToggle("AutoSecretBossToggle", {
		Title = "Auto Long DiaoHai",
		Default = Config.AutoSecretBoss,
		Callback = function(Value)
			Config.AutoSecretBoss = Value
			SaveConfig()
			if Value then
				task.spawn(function()
					CheckBossStatusOnToggle(true)
				end)
			else
				BossState.failCounts["Long Diaohai"] = 0
				if BossState.pendingTarget == "Long Diaohai" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
				end
				if not Config.AutoBoss and not Config.AutoWhiteTigerTrial and not BossState.IsBossFightVisual(cachedChar, FishingGui and FishingGui.Visible) then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
			end
		end,
	})

	Tabs.Boss:AddSlider("TigerRunTimeSlider", {
		Title = "Tiger Run Time (s)",
		Default = Config.TigerRunSeconds or 80,
		Min = 5,
		Max = 180,
		Rounding = 0,
		Callback = function(Value)
			Config.TigerRunSeconds = Value
			SaveConfig()
		end,
	})

	Tabs.Boss:AddToggle("AutoWhiteTigerTrialToggle", {
		Title = "Auto Join Trial White Tiger",
		Default = Config.AutoWhiteTigerTrial,
		Callback = function(Value)
			Config.AutoWhiteTigerTrial = Value
			SaveConfig()
			if Value then
				task.spawn(function()
					CheckBossStatusOnToggle("White Tiger")
				end)
			else
				BossState.failCounts["White Tiger"] = 0
				if BossState.pendingTarget == "White Tiger" then
					BossState.pendingTarget = nil
					BossState.pendingUntil = 0
				end
				if not Config.AutoBoss and not Config.AutoSecretBoss and not BossState.IsBossFightVisual(cachedChar, FishingGui and FishingGui.Visible) then
					BossState.inFight = false
					BossState.activeTarget = nil
				end
			end
		end,
	})

	Tabs.Boss:AddToggle("AutoVajraToggle", {
		Title = "Auto Join Wrathful Vajra",
		Default = Config.AutoVajra,
		Callback = function(Value)
			Config.AutoVajra = Value
			SaveConfig()
		end,
	})

	Tabs.Boss:AddToggle("AutoMiniGameToggle", {
		Title = "Auto Mini Game",
		Default = Config.AutoMiniGame,
		Callback = function(Value)
			Config.AutoMiniGame = Value
			if Value then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Mini Game",
						Content = "Support Enzo, Long DiaoHai, Namless Octoparasite, Black Tortoise Bloodline, Wrathful Vajra, White Tiger",
						Duration = 3,
					})
				end)
			end
			SaveConfig()
		end,
	})

	Tabs.Quest:AddSection("Auto Claim Daily Quest")

	Tabs.Quest:AddToggle("AutoClaimDailyQuestToggle", {
		Title = "Auto Claim Daily Quest",
		Default = Config.AutoClaimDailyQuest,
		Callback = function(Value)
			Config.AutoClaimDailyQuest = Value
			SaveConfig()
		end,
	})

	Tabs.Quest:AddSection("Ticket Quest")

	AutoTicketQuestToggleObj = Tabs.Quest:AddToggle("AutoTicketQuestToggle", {
		Title = "Auto Claim Quest Ticket",
		Default = Config.AutoTicketQuest,
		Callback = function(Value)
			Config.AutoTicketQuest = Value
			if not Value then
				lastTicketQuestTime = 0
			else
				if ResetTicketLimit then
					ResetTicketLimit()
				end
			end
			SaveConfig()
		end,
	})

	Tabs.Quest:AddDropdown("TicketQuestModeDropdown", {
		Title = "Quest Mode",
		Values = { "Hard", "Easy" },
		Default = Config.TicketQuestMode or "Hard",
		Multi = false,
		Callback = function(Value)
			Config.TicketQuestMode = Value or "Hard"
			SaveConfig()
		end,
	})

	Tabs.Player:AddSection("Movement")

	Tabs.Player:AddToggle("LoopSpeedToggle", {
		Title = "Walk Speed",
		Default = Config.LoopSpeedEnabled,
		Callback = function(Value)
			Config.LoopSpeedEnabled = Value
			SaveConfig()
		end,
	})

	Tabs.Player:AddSlider("WalkSpeedSlider", {
		Title = "Speed",
		Default = Config.WalkSpeed,
		Min = 16,
		Max = 250,
		Rounding = 0,
		Callback = function(Value)
			Config.WalkSpeed = Value
			SaveConfig()
		end,
	})

	FlyToggleObj = Tabs.Player:AddToggle("FlyToggle", {
		Title = "Fly",
		Default = Config.FlyEnabled,
		Callback = function(Value)
			Config.FlyEnabled = Value
			SaveConfig()
			if Value then
				startFly()
			else
				stopFly()
			end
		end,
	})

	Tabs.Player:AddSlider("FlySpeedSlider", {
		Title = "Fly Speed",
		Default = Config.FlySpeed,
		Min = 1,
		Max = 20,
		Rounding = 1,
		Callback = function(Value)
			Config.FlySpeed = Value
			SaveConfig()
		end,
	})

	NoclipToggleObj = Tabs.Player:AddToggle("NoclipToggle", {
		Title = "Noclip",
		Default = Config.NoclipEnabled,
		Callback = function(Value)
			Config.NoclipEnabled = Value
			SaveConfig()
		end,
	})

	Tabs.Player:AddToggle("InfJumpToggle", {
		Title = "Infinite Jump",
		Default = Config.InfJumpEnabled,
		Callback = function(Value)
			Config.InfJumpEnabled = Value
			SaveConfig()
		end,
	})

	do
		local function SetOceanWaterCollidable(enabled)
			local ocean = workspace:FindFirstChild("Ocean")
			if ocean then
				for _, child in ipairs(ocean:GetChildren()) do
					if child.Name == "Water" and child:IsA("BasePart") then
						child.CanCollide = enabled
					end
				end
			end
		end

		pcall(function()
			local ocean = workspace:FindFirstChild("Ocean")
			if ocean then
				ocean.ChildAdded:Connect(function(child)
					if Config.WalkOnWater and child.Name == "Water" and child:IsA("BasePart") then
						child.CanCollide = true
					end
				end)
			end
		end)

		if Config.WalkOnWater then
			task.spawn(function()
				task.wait(1)
				SetOceanWaterCollidable(true)
			end)
		end

		Tabs.Player:AddToggle("WalkOnWaterToggle", {
			Title = "Walk On Water",
			Default = Config.WalkOnWater,
			Callback = function(Value)
				Config.WalkOnWater = Value
				SaveConfig()
				SetOceanWaterCollidable(Value)
			end,
		})
	end

	do
		local oldName = LocalPlayer.Name
		local oldDisplayName = LocalPlayer.DisplayName
		local oldUserId = tostring(LocalPlayer.UserId)
		local oldGuild = nil
		local oldTitle = nil
		local hideConnections = {}
		local originalTexts = setmetatable({}, { __mode = "k" })
		local hiddenCosmetics = setmetatable({}, { __mode = "k" })
		local isHiding = false
		local origDisplayDistanceType = nil
		local origNameDistance = nil
		local origHealthDistance = nil

		local function escapePattern(str)
			return (string.gsub(str, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1"))
		end

		local function syncGuildAndTitle()
			pcall(function()
				local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
				local gObj = leaderstats and leaderstats:FindFirstChild("Guild")
				if gObj and gObj:IsA("ValueBase") and tostring(gObj.Value) ~= "" then
					oldGuild = tostring(gObj.Value)
				end
			end)
			pcall(function()
				local c = LocalPlayer.Character
				local hrp = c and c:FindFirstChild("HumanoidRootPart")
				local eqTitle = hrp and hrp:FindFirstChild("EquippedTitle")
				if eqTitle then
					local lbl = eqTitle:FindFirstChildWhichIsA("TextLabel", true)
					if lbl and lbl.Text ~= "" then
						oldTitle = lbl.Text
					end
				end
			end)
		end

		local function replaceInText(text)
			if typeof(text) ~= "string" or text == "" then
				return text, false
			end
			local changed = false
			if oldUserId ~= "" and string.find(text, oldUserId, 1, true) then
				text = string.gsub(text, escapePattern(oldUserId), "")
				changed = true
			end
			if oldDisplayName ~= "" and string.find(text, oldDisplayName, 1, true) then
				text = string.gsub(text, escapePattern(oldDisplayName), "")
				changed = true
			end
			if oldName ~= "" and string.find(text, oldName, 1, true) then
				text = string.gsub(text, escapePattern(oldName), "")
				changed = true
			end
			if oldGuild and oldGuild ~= "" and string.find(text, oldGuild, 1, true) then
				text = string.gsub(text, escapePattern(oldGuild), "")
				changed = true
			end
			if oldTitle and oldTitle ~= "" and string.find(text, oldTitle, 1, true) then
				text = string.gsub(text, escapePattern(oldTitle), "")
				changed = true
			end
			return text, changed
		end

		local function handleTextObject(obj)
			if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
				return
			end
			if Fluent.GUI and obj:IsDescendantOf(Fluent.GUI) then
				return -- không đụng vào chữ trong menu của mình
			end
			if not originalTexts[obj] then
				originalTexts[obj] = obj.Text
			end
			local updating = false
			local function apply()
				if updating or not isHiding then
					return
				end
				local t = obj.Text
				local newT, changed = replaceInText(t)
				if changed and obj.Text ~= newT then
					updating = true
					obj.Text = newT
					updating = false
				end
			end
			apply()
			local conn = obj:GetPropertyChangedSignal("Text"):Connect(apply)
			table.insert(hideConnections, conn)
		end

		local function scanContainer(container)
			pcall(function()
				for _, v in ipairs(container:GetDescendants()) do
					if isHiding then
						handleTextObject(v)
					end
				end
				local conn = container.DescendantAdded:Connect(function(v)
					if isHiding then
						handleTextObject(v)
					end
				end)
				table.insert(hideConnections, conn)
			end)
		end

		local function hideCosmeticInst(inst)
			if not inst then
				return
			end
			if not hiddenCosmetics[inst] then
				hiddenCosmetics[inst] = {
					enabled = inst:IsA("BillboardGui") and inst.Enabled,
					visible = inst:IsA("GuiObject") and inst.Visible,
				}
			end
			if inst:IsA("BillboardGui") then
				inst.Enabled = false
			elseif inst:IsA("GuiObject") then
				inst.Visible = false
			end
		end

		local function hideCosmeticTree(inst)
			if not inst then
				return
			end
			hideCosmeticInst(inst)
			for _, desc in ipairs(inst:GetDescendants()) do
				if desc:IsA("BillboardGui") or desc:IsA("GuiObject") then
					hideCosmeticInst(desc)
				end
			end
		end

		local function hookCosmeticInst(inst)
			if inst:IsA("BillboardGui") then
				local c = inst:GetPropertyChangedSignal("Enabled"):Connect(function()
					if isHiding and inst.Enabled then
						inst.Enabled = false
					end
				end)
				table.insert(hideConnections, c)
			end
			if inst:IsA("GuiObject") then
				local c = inst:GetPropertyChangedSignal("Visible"):Connect(function()
					if isHiding and inst.Visible then
						inst.Visible = false
					end
				end)
				table.insert(hideConnections, c)
			end
		end

		local function applyCharacterCosmetics(char)
			if not char then
				return
			end
			for _, desc in ipairs(char:GetDescendants()) do
				if desc.Name == "EquippedTitle" or desc.Name == "GuildFrame" then
					hideCosmeticTree(desc)
					hookCosmeticInst(desc)
				end
			end
			local dConn = char.DescendantAdded:Connect(function(desc)
				if isHiding and (desc.Name == "EquippedTitle" or desc.Name == "GuildFrame") then
					hideCosmeticTree(desc)
					hookCosmeticInst(desc)
				end
			end)
			table.insert(hideConnections, dConn)
		end

		local function updateCharacterDisplay(char)
			if not char then
				return
			end
			syncGuildAndTitle()
			pcall(function()
				local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 3)
				if hum then
					if isHiding then
						if origDisplayDistanceType == nil then
							origDisplayDistanceType = hum.DisplayDistanceType
							origNameDistance = hum.NameDisplayDistance
							origHealthDistance = hum.HealthDisplayDistance
						end
						hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
						hum.NameDisplayDistance = 0
						hum.HealthDisplayDistance = 0
						hum.DisplayName = ""
					else
						if origDisplayDistanceType ~= nil then
							hum.DisplayDistanceType = origDisplayDistanceType
							hum.NameDisplayDistance = origNameDistance or 100
							hum.HealthDisplayDistance = origHealthDistance or 100
							origDisplayDistanceType = nil
						else
							hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
							hum.NameDisplayDistance = 100
							hum.HealthDisplayDistance = 100
						end
						hum.DisplayName = (oldDisplayName ~= "" and oldDisplayName) or oldName
					end
				end
			end)
			if isHiding then
				applyCharacterCosmetics(char)
				scanContainer(char)
			end
		end

		local function ApplyHideNameAndID(enabled)
			if enabled and isHiding and #hideConnections > 0 then
				return
			end
			isHiding = enabled
			if enabled then
				syncGuildAndTitle()
				scanContainer(LocalPlayer:WaitForChild("PlayerGui"))
				scanContainer(workspace)
				pcall(function()
					scanContainer(game:GetService("CoreGui"))
				end)
				if LocalPlayer.Character then
					updateCharacterDisplay(LocalPlayer.Character)
				end
				local charConn = LocalPlayer.CharacterAdded:Connect(function(char)
					task.wait(0.5)
					if isHiding then
						updateCharacterDisplay(char)
					end
				end)
				table.insert(hideConnections, charConn)

				pcall(function()
					local leaderstats = LocalPlayer:WaitForChild("leaderstats", 5)
					if leaderstats then
						local gObj = leaderstats:FindFirstChild("Guild")
						if gObj and gObj:IsA("ValueBase") then
							oldGuild = tostring(gObj.Value)
							local gConn = gObj.Changed:Connect(function(newVal)
								oldGuild = tostring(newVal)
								if isHiding then
									scanContainer(LocalPlayer:WaitForChild("PlayerGui"))
									scanContainer(workspace)
									pcall(function()
										scanContainer(game:GetService("CoreGui"))
									end)
								end
							end)
							table.insert(hideConnections, gConn)
						end
					end
				end)
			else
				for _, conn in ipairs(hideConnections) do
					pcall(function()
						conn:Disconnect()
					end)
				end
				table.clear(hideConnections)
				for obj, orig in pairs(originalTexts) do
					pcall(function()
						if obj and obj.Parent then
							obj.Text = orig
						end
					end)
				end
				table.clear(originalTexts)
				for inst, orig in pairs(hiddenCosmetics) do
					pcall(function()
						if inst and inst.Parent then
							if inst:IsA("BillboardGui") and orig.enabled ~= nil then
								inst.Enabled = orig.enabled
							elseif inst:IsA("GuiObject") and orig.visible ~= nil then
								inst.Visible = orig.visible
							end
						end
					end)
				end
				table.clear(hiddenCosmetics)
				if LocalPlayer.Character then
					updateCharacterDisplay(LocalPlayer.Character)
				end
			end
		end

		Fluent.ApplyHideName = ApplyHideNameAndID

		if Config.HideNameAndID then
			task.spawn(function()
				task.wait(1)
				ApplyHideNameAndID(true)
			end)
		end

	end
	Tabs.Upgrade:AddSection("Upgrade Character")

	local upgradeOptionKeys = { "Cash", "Level", "Crystal", "Ticket" }
	local defaultUpgradeSelection = {}
	for _, k in ipairs(Config.SelectedUpgradeOptions) do
		defaultUpgradeSelection[k] = true
	end

	local UpgradeOptionsDropdown = Tabs.Upgrade:AddDropdown("SelectUpgradeTypeDropdown", {
		Title = "Upgrade Type",
		Values = upgradeOptionKeys,
		Default = defaultUpgradeSelection,
		Multi = true,
	})

	local updatingUpgradeDropdown = false
	UpgradeOptionsDropdown:OnChanged(function(Value)
		if updatingUpgradeDropdown or type(Value) ~= "table" then
			return
		end
		local selected = {}
		for _, k in ipairs(Config.SelectedUpgradeOptions) do
			if Value[k] then
				table.insert(selected, k)
			end
		end
		for _, k in ipairs(upgradeOptionKeys) do
			if Value[k] and not table.find(selected, k) then
				table.insert(selected, k)
			end
		end
		if #selected > 2 then
			while #selected > 2 do
				table.remove(selected, 1)
			end
			Config.SelectedUpgradeOptions = selected
			local cappedMap = {}
			for _, k in ipairs(selected) do
				cappedMap[k] = true
			end
			updatingUpgradeDropdown = true
			UpgradeOptionsDropdown:SetValue(cappedMap)
			updatingUpgradeDropdown = false
		else
			Config.SelectedUpgradeOptions = selected
		end
		SaveConfig()
	end)

	Tabs.Upgrade:AddToggle("AutoUpgradeCharacterToggle", {
		Title = "Auto Upgrade Character",
		Default = Config.AutoUpgradeCharacter,
		Callback = function(Value)
			Config.AutoUpgradeCharacter = Value
			if not Value then
				lastUpgradeAttempt = 0
			end
			SaveConfig()
		end,
	})

	Tabs.Upgrade:AddButton({
		Title = "Upgrade Character",
		Callback = function()
			DoUpgradeCharacter(Config.SelectedUpgradeOptions)
		end,
	})

	Tabs.Teleport:AddSection("Island")

	do
		local islandList = GetIslandList()
		if (Config.SelectedIsland == "" or not table.find(islandList, Config.SelectedIsland)) and #islandList > 0 then
			Config.SelectedIsland = islandList[1]
		end

		Tabs.Teleport:AddDropdown("SelectIslandDropdown", {
			Title = "Select Island",
			Values = islandList,
			Default = Config.SelectedIsland ~= "" and Config.SelectedIsland or islandList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedIsland = Value or ""
				SaveConfig()
			end,
		})
	end

	Tabs.Teleport:AddButton({
		Title = "Teleport To Island",
		Callback = function()
			TeleportToIsland(Config.SelectedIsland)
		end,
	})

	Tabs.Teleport:AddSection("NPC")

	do
		local npcList = GetNPCList()
		if (Config.SelectedNPC == "" or not table.find(npcList, Config.SelectedNPC)) and #npcList > 0 then
			Config.SelectedNPC = npcList[1]
		end

		local NPCDropdown = Tabs.Teleport:AddDropdown("SelectNPCDropdown", {
			Title = "Select NPC",
			Values = npcList,
			Default = Config.SelectedNPC ~= "" and Config.SelectedNPC or npcList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedNPC = Value or ""
				SaveConfig()
			end,
		})

		local npcRefreshQueued = false
		local function refreshNPCDropdown()
			if npcRefreshQueued then
				return
			end
			npcRefreshQueued = true
			task.delay(0.25, function()
				npcRefreshQueued = false
				pcall(function()
					local updated = GetNPCList()
					NPCDropdown:SetValues(updated)
				end)
			end)
		end

		pcall(function()
			local wsNPC = workspace:FindFirstChild("NPC")
			local funcFolder = wsNPC and wsNPC:FindFirstChild("Function")
			if funcFolder then
				funcFolder.ChildAdded:Connect(refreshNPCDropdown)
				funcFolder.ChildRemoved:Connect(refreshNPCDropdown)
			elseif wsNPC then
				wsNPC.ChildAdded:Connect(function(child)
					if child.Name == "Function" then
						refreshNPCDropdown()
						child.ChildAdded:Connect(refreshNPCDropdown)
						child.ChildRemoved:Connect(refreshNPCDropdown)
					end
				end)
			end
		end)

		Tabs.Teleport:AddButton({
			Title = "Teleport To NPC",
			Callback = function()
				local chosen = (NPCDropdown and NPCDropdown.Value) or Config.SelectedNPC
				TeleportToNPC(chosen)
			end,
		})
	end

	Tabs.Teleport:AddSection("Player")

	do
		local playerList = GetPlayerList()
		if #playerList == 0 then
			playerList = { "None" }
		end
		if (Config.SelectedPlayer == "" or not table.find(playerList, Config.SelectedPlayer)) and #playerList > 0 then
			Config.SelectedPlayer = playerList[1]
		end

		local PlayerDropdown = Tabs.Teleport:AddDropdown("SelectPlayerDropdown", {
			Title = "Select Player",
			Values = playerList,
			Default = Config.SelectedPlayer ~= "" and Config.SelectedPlayer or playerList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedPlayer = Value or ""
				SaveConfig()
			end,
		})

		local function RefreshDropdownPlayers()
			local updated = GetPlayerList()
			if #updated == 0 then
				updated = { "None" }
			end
			if PlayerDropdown and PlayerDropdown.SetValues then
				PlayerDropdown:SetValues(updated)
				if not table.find(updated, Config.SelectedPlayer) then
					PlayerDropdown:SetValue(updated[1])
					Config.SelectedPlayer = updated[1]
					SaveConfig()
				end
			end
		end

		Players.PlayerAdded:Connect(function()
			task.wait(0.5)
			RefreshDropdownPlayers()
		end)

		Players.PlayerRemoving:Connect(function()
			task.wait(0.5)
			RefreshDropdownPlayers()
		end)

		Tabs.Teleport:AddButton({
			Title = "Teleport To Player",
			Callback = function()
				local chosen = (PlayerDropdown and PlayerDropdown.Value) or Config.SelectedPlayer
				if chosen and chosen ~= "None" then
					TeleportToPlayer(chosen)
				end
			end,
		})
		-- theo dõi từ xa: camera nhìn theo người chơi đã chọn, nhân vật mình đứng yên
		local spectating = false
		local spectateToggle
		local lastPos = {} -- vị trí thấy gần nhất của từng người chơi

		local function rootOf(plr)
			local char = plr.Character
			return char and char:FindFirstChild("HumanoidRootPart")
		end
		task.spawn(function()
			while task.wait(0.5) do
				for _, plr in ipairs(Players:GetPlayers()) do
					local hrp = rootOf(plr)
					if hrp then
						lastPos[plr.UserId] = hrp.Position
					end
				end
			end
		end)

		local function backToSelf()
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				workspace.CurrentCamera.CameraSubject = hum
			end
		end

		spectateToggle = Tabs.Teleport:AddToggle("SpectatePlayerToggle", {
			Title = "Spectate Player",
			Default = false,
			Callback = function(Value)
				if Value == spectating then
					return
				end
				spectating = Value
				if not Value then
					backToSelf()
					return
				end
				task.spawn(function()
					local anchor = Instance.new("Part")
					anchor.Name = "MoMoSpectateAnchor"
					anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
					anchor.Transparency, anchor.Size = 1, Vector3.new(1, 1, 1)
					local lastStream, warned = 0, nil
					while spectating do
						local target = Players:FindFirstChild(tostring(PlayerDropdown.Value or Config.SelectedPlayer))
						if not target then
							if spectateToggle then
								spectateToggle:SetValue(false)
							end
							break
						end
						local char = target.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						local hrp = rootOf(target)
						local pos = hrp and hrp.Position
						if not pos and char then
							local ok, pivot = pcall(function()
								return char:GetPivot().Position
							end)
							if ok and pivot.Magnitude > 1 then
								pos = pivot
							end
						end
						pos = pos or lastPos[target.UserId]
						-- yêu cầu game tải vùng quanh người đó
						if pos and os.clock() - lastStream > 1 then
							lastStream = os.clock()
							task.spawn(function()
								pcall(function()
									LocalPlayer:RequestStreamAroundAsync(pos)
								end)
							end)
						end
						if spectating then
							if hum and hrp then
								workspace.CurrentCamera.CameraSubject = hum
							elseif pos then
								anchor.Position, anchor.Parent = pos, workspace
								workspace.CurrentCamera.CameraSubject = anchor
							elseif warned ~= target then
								warned = target
								backToSelf()
								Fluent:Notify({
									Title = "Spectate Player",
									Content = "Chưa lấy được vị trí của " .. target.Name .. " (ở quá xa)",
									Duration = 4,
								})
							end
						end
						task.wait(0.2)
					end
					anchor:Destroy()
					if not spectating then
						backToSelf()
					end
				end)
			end,
		})
	end


	Tabs.Shop:AddSection("Selling")

	AutoSellToggleObject = Tabs.Shop:AddToggle("AutoSellToggle", {
		Title = "Auto Sell All",
		Default = Config.AutoSell,
		Callback = function(Value)
			Config.AutoSell = Value
			if not Value then
				lastSellTime = 0
			end
			SaveConfig()
		end,
	})

	do
		-- tên hiển thị -> chế độ bán; bán khi đầy tính theo InventoryLimit của game
		Config.SellInventoryX2 = false
		local modes = {
			{ "Delay", "Delay" },
			{ "Sell Full Inventory", "Sell Full" },
			{ "Sell Full Inventory X2", "Sell Full X2" },
		}
		local labels, current = {}, "Delay"
		for _, m in ipairs(modes) do
			table.insert(labels, m[1])
			if m[2] == Config.AutoSellMethod then
				current = m[1]
			end
		end

		Tabs.Shop:AddDropdown("AutoSellMethodDropdown", {
			Title = "Sell Method",
			Values = labels,
			Default = current,
			Multi = false,
			Callback = function(Value)
				for _, m in ipairs(modes) do
					if m[1] == Value then
						Config.AutoSellMethod = m[2]
						SaveConfig()
						break
					end
				end
			end,
		})
	end

	Tabs.Shop:AddSlider("AutoSellDelaySlider", {
		Title = "Sell Delay Min",
		Default = Config.SellDelay or 1,
		Min = 1,
		Max = 10,
		Rounding = 1,
		Callback = function(Value)
			Config.SellDelay = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddSection("Buy Bait")

	do
		local buyBaitList = GetBuyableBaits()
		if Config.SelectedBuyBait == "" and #buyBaitList > 0 then
			Config.SelectedBuyBait = buyBaitList[1]
		end

		Tabs.Shop:AddDropdown("SelectBuyBaitDropdown", {
			Title = "Select Bait",
			Values = buyBaitList,
			Default = Config.SelectedBuyBait ~= "" and Config.SelectedBuyBait or buyBaitList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedBuyBait = Value or ""
				SaveConfig()
			end,
		})
	end

	Tabs.Shop:AddInput("BuyBaitAmountInput", {
		Title = "Buy Amount",
		Default = tostring(Config.BuyBaitAmount or 1),
		Numeric = true,
		Finished = false,
		Placeholder = "1",
		Callback = function(Value)
			Config.BuyBaitAmount = math.max(1, math.floor(tonumber(Value) or 1))
			SaveConfig()
		end,
	})

	Tabs.Shop:AddInput("BuyBaitDelayInput", {
		Title = "Buy Delay Min",
		Default = tostring(Config.BuyBaitDelay or 1),
		Numeric = true,
		Finished = false,
		Placeholder = "1",
		Callback = function(Value)
			Config.BuyBaitDelay = math.max(1, math.floor(tonumber(Value) or 1))
			SaveConfig()
		end,
	})

	Tabs.Shop:AddToggle("AutoBuyBaitToggle", {
		Title = "Auto Buy Bait",
		Default = Config.AutoBuyBait,
		Callback = function(Value)
			Config.AutoBuyBait = Value
			if not Value then
				lastBuyBaitTime = 0
			end
			SaveConfig()
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Buy Bait",
		Callback = function()
			DoBuyBait(Config.SelectedBuyBait, Config.BuyBaitAmount)
		end,
	})

	-- ===== Skill Enchant: chọn skill trong hub rồi roll từ xa, ra dòng muốn giữ thì dừng =====
	do
		local LINES = { "White Tiger", "Azure Dragon", "Black Tortoise", "Vermilion Bird" }
		local keep = {}
		local running = 0
		local toggle

		local function setKeep(value)
			table.clear(keep)
			for k, v in pairs(type(value) == "table" and value or {}) do
				if v == true then keep[k] = true elseif type(v) == "string" then keep[v] = true end
			end
		end
		setKeep(Config.RerollKeep)

		local function notify(text)
			Fluent:Notify({ Title = "Skill Enchant", Content = text, Duration = 6 })
		end

		local function skillFolder(name)
			local skills = PlayerData and PlayerData:FindFirstChild("Skill")
			return skills and name ~= "" and skills:FindFirstChild(name)
		end

		-- dòng đang có = BoolValue đang bật (trừ Owned, Favorite)
		local function currentLine(skill)
			for _, v in ipairs(skill:GetChildren()) do
				if v:IsA("BoolValue") and v.Value and v.Name ~= "Owned" and v.Name ~= "Favorite" then
					return v.Name
				end
			end
		end

		local function number(name)
			local v = PlayerData and PlayerData:FindFirstChild(name)
			return v and tonumber(v.Value) or 0
		end

		local function roll(mine)
			local name = Config.RerollSkill
			local skill = skillFolder(name)
			if not skill then return "Hãy chọn skill trong ô \"Skill trong kho\"" end
			if not next(keep) then return "Chọn ít nhất một dòng Mythical muốn giữ" end
			local start = currentLine(skill)
			if start and table.find(LINES, start) then
				return name .. " đang có " .. start .. ", không roll để khỏi mất"
			end
			local event = Events:FindFirstChild("RerollTrait")
			if not event then return "Không tìm thấy lệnh RerollTrait" end

			while running == mine do
				local stones = number("Trait Reroll")
				if stones <= 0 then return "Hết đá reroll" end
				local before = currentLine(skill)
				local ok = pcall(function() event:InvokeServer(name, false) end)
				if not ok then return "Server báo lỗi khi roll" end

				local t = os.clock()
				while number("Trait Reroll") >= stones and os.clock() - t < 3 do
					task.wait()
				end
				if number("Trait Reroll") >= stones then return "Đá không giảm, đã dừng roll" end

				-- dòng mới về sau số đá một chút: thấy dòng đổi thì roll tiếp ngay, không đổi thì chờ tối đa 0.05 giây
				t = os.clock()
				repeat
					task.wait()
					local got = currentLine(skill)
					if got and keep[got] then
						return "Ra " .. got .. " cho " .. name .. "!"
					end
				until (got and got ~= before) or os.clock() - t >= 0.05
			end
		end

		-- hộp "Are you sure you want to reroll this trait?": tìm nút Nevermind đang hiện
		local function shown(gui)
			while gui do
				if gui:IsA("GuiObject") and not gui.Visible then return false end
				if gui:IsA("ScreenGui") then return gui.Enabled end
				gui = gui.Parent
			end
			return false
		end

		local function findNevermind()
			local playerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if not playerGui then return end
			local asking, button = false, nil
			for _, v in ipairs(playerGui:GetDescendants()) do
				if (v:IsA("TextLabel") or v:IsA("TextButton")) and shown(v) then
					local text = string.lower(v.Text)
					if string.find(text, "reroll this trait", 1, true) then
						asking = true
					elseif string.find(text, "nevermind", 1, true) then
						button = v:IsA("GuiButton") and v or v:FindFirstAncestorWhichIsA("GuiButton")
					end
				end
			end
			return asking and button or nil
		end

		local function press(button)
			for _, signal in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" }) do
				pcall(function()
					for _, c in ipairs(getconnections(button[signal])) do c:Fire() end
				end)
			end
		end

		Tabs.Shop:AddSection("Skill Enchant")

		local owned = {}
		local skills = PlayerData and PlayerData:FindFirstChild("Skill")
		if skills then
			for _, skill in ipairs(skills:GetChildren()) do
				local flag = skill:FindFirstChild("Owned")
				if flag and flag.Value then
					owned[#owned + 1] = skill.Name
				end
			end
			table.sort(owned)
		end

		local skillDropdown = Tabs.Shop:AddDropdown("RerollSkillDropdown", {
			Title = "Skill trong kho",
			Values = owned,
			Default = table.find(owned, Config.RerollSkill) and Config.RerollSkill or nil,
			Multi = false,
			Callback = function(Value)
				local picked = Value or ""
				if picked == Config.RerollSkill then return end
				if toggle and toggle.SetValue then toggle:SetValue(false) end
				running = running + 1 -- đổi skill thì dừng roll
				Config.RerollSkill = picked
				SaveConfig()
				local skill = skillFolder(picked)
				if skill then
					notify(picked .. ": đang có " .. (currentLine(skill) or "chưa có dòng"))
				end
			end,
		})
		if AttachDropdownSearch then AttachDropdownSearch(skillDropdown) end

		local default = {}
		for name in pairs(keep) do default[name] = true end
		Tabs.Shop:AddDropdown("RerollKeepDropdown", {
			Title = "Dòng Mythical muốn giữ",
			Values = LINES,
			Default = default,
			Multi = true,
			Callback = function(Value)
				setKeep(Value)
				local list = {}
				for _, name in ipairs(LINES) do
					if keep[name] then list[#list + 1] = name end
				end
				Config.RerollKeep = list
				SaveConfig()
			end,
		})

		toggle = Tabs.Shop:AddToggle("AutoRerollTigerToggle", {
			Title = "Roll Skill (từ xa)",
			Default = false,
			Callback = function(Value)
				running = running + 1
				if not Value then return end
				local mine = running
				task.spawn(function()
					while running == mine do
						local button = findNevermind()
						if button then
							press(button)
							notify("Game hỏi bỏ dòng: đã bấm Nevermind và dừng roll")
							if toggle and toggle.SetValue then toggle:SetValue(false) end
							running = running + 1
							return
						end
						task.wait(0.2)
					end
				end)
				task.spawn(function()
					local message = roll(mine)
					if message and running == mine then
						notify(message)
						if toggle and toggle.SetValue then toggle:SetValue(false) end
					end
				end)
			end,
		})
	end

	Tabs.Shop:AddSection("Craft Bait")

	do
		local baitList = GetCraftableBaits()
		if Config.SelectedBait == "" and #baitList > 0 then
			Config.SelectedBait = baitList[1]
		end

		Tabs.Shop:AddDropdown("SelectBaitDropdown", {
			Title = "Select Bait",
			Values = baitList,
			Default = Config.SelectedBait ~= "" and Config.SelectedBait or baitList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedBait = Value or ""
				SaveConfig()
			end,
		})
	end

	Tabs.Shop:AddInput("BaitAmountInput", {
		Title = "Craft Amount",
		Default = tostring(Config.BaitAmount or 1),
		Numeric = true,
		Finished = false,
		Placeholder = "1",
		Callback = function(Value)
			Config.BaitAmount = math.max(1, math.floor(tonumber(Value) or 1))
			SaveConfig()
		end,
	})

	Tabs.Shop:AddToggle("AutoCraftBaitToggle", {
		Title = "Auto Craft Bait",
		Default = Config.AutoCraftBait,
		Callback = function(Value)
			Config.AutoCraftBait = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Craft Bait",
		Callback = function()
			if Config.SelectedBait ~= "" then
				CraftBaitEvent:FireServer(
					Config.SelectedBait,
					math.max(1, math.floor(tonumber(Config.BaitAmount) or 1))
				)
			end
		end,
	})

	Tabs.Player:AddSection("Players")

	Tabs.Player:AddToggle("ESPPlayers", {
		Title = "ESP Players",
		Default = Config.ESPEnabled,
		Callback = function(Value)
			Config.ESPEnabled = Value
			SaveConfig()
			if not Value then
				clearPlayerESP()
			end
		end,
	})

	Tabs.Player:AddToggle("ESPSkills", {
		Title = "ESP Skills",
		Default = Config.ESPSkills,
		Callback = function(Value)
			Config.ESPSkills = Value
			SaveConfig()
			if Value then
				task.spawn(updateSkillESP)
			else
				clearSkillESP()
			end
		end,
	})


	Tabs.Misc:AddSection("Visual")

	Tabs.Misc:AddToggle("AntiAFKToggle", {
		Title = "Anti AFK",
		Default = Config.AntiAFK,
		Callback = function(Value)
			Config.AntiAFK = Value
			SaveConfig()
		end,
	})

	Tabs.Misc:AddToggle("FullBrightToggle", {
		Title = "FullBright",
		Default = Config.FullBright,
		Callback = function(Value)
			Config.FullBright = Value
			SaveConfig()
			if Value then
				ApplyLightingSettings()
			else
				RestoreFullBright()
				if Config.NoFog then
					ApplyLightingSettings()
				end
			end
		end,
	})

	Tabs.Misc:AddToggle("NoFogToggle", {
		Title = "No Fog",
		Default = Config.NoFog,
		Callback = function(Value)
			Config.NoFog = Value
			SaveConfig()
			if Value then
				ApplyLightingSettings()
			else
				RestoreNoFog()
				if Config.FullBright then
					ApplyLightingSettings()
				end
			end
		end,
	})

	-- ẩn toàn bộ người chơi khác và hiệu ứng (VFX) cho đỡ lag, giữ nguyên nhân vật của mình
	;(function()
		local saved, conn = {}, nil -- giá trị cũ của người chơi khác, để tắt công tắc thì hiện lại
		local function ownerOf(o)
			if o:IsA("Model") then return nil end
			local m = o:FindFirstAncestorOfClass("Model")
			while m do
				local player = Players:GetPlayerFromCharacter(m)
				if player then return player end
				m = m:FindFirstAncestorOfClass("Model")
			end
		end
		local function set(o, prop, value, keep)
			pcall(function()
				local old = o[prop]
				if old == value then return end
				if keep then table.insert(saved, { o, prop, old }) end
				o[prop] = value
			end)
		end
		local function isEffect(o)
			return o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke")
				or o:IsA("Fire") or o:IsA("Sparkles")
		end
		-- khối phát sáng của chiêu thức nằm ngoài nhân vật (không đụng cá, quái, vật cản)
		local function isSkillPart(o)
			if not o:IsA("BasePart") or o:IsA("Terrain") or o.CanCollide then return false end
			if o.Material ~= Enum.Material.Neon and o.Material ~= Enum.Material.ForceField then return false end
			local fishes = workspace:FindFirstChild("Fishes")
			if fishes and o:IsDescendantOf(fishes) then return false end
			local model = o:FindFirstAncestorOfClass("Model")
			return not (model and model:FindFirstChildOfClass("Humanoid"))
		end
		local function strip(o, keep)
			-- bỏ qua sớm những thứ không liên quan để đỡ tốn máy
			if not (isEffect(o) or o:IsA("BasePart") or o:IsA("Decal") or o:IsA("Light")
				or o:IsA("BillboardGui") or o:IsA("Humanoid") or o:IsA("Explosion")) then
				return
			end
			local owner = ownerOf(o)
			if owner == LocalPlayer then return end
			local other = owner ~= nil
			if not other and isSkillPart(o) then
				set(o, "LocalTransparencyModifier", 1, true)
			elseif isEffect(o) then
				other = other or keep == true
				set(o, "Enabled", false, other)
				if o:IsA("ParticleEmitter") then
					set(o, "Lifetime", NumberRange.new(0), other) -- chặn cả hiệu ứng bắn bằng Emit()
				end
			elseif o:IsA("Explosion") then
				set(o, "Visible", false, false)
			elseif other then
				if o:IsA("BasePart") then
					set(o, "LocalTransparencyModifier", 1, true) -- chỉ ẩn trên máy mình
				elseif o:IsA("Decal") then
					set(o, "Transparency", 1, true)
				elseif o:IsA("Light") or (o:IsA("BillboardGui") and o.Name ~= "StarCrowESP") then
					set(o, "Enabled", false, true)
				elseif o:IsA("Humanoid") then
					set(o, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None, true) -- ẩn tên
				end
			end
		end
		local function disableVFX(on)
			if conn then conn:Disconnect() conn = nil end
			if not on then
				for i = #saved, 1, -1 do
					local r = saved[i]
					pcall(function() r[1][r[2]] = r[3] end)
				end
				saved = {}
				return
			end
			local mine = workspace.DescendantAdded:Connect(function(o) strip(o) end) -- người mới vào, hồi sinh, chiêu mới tung
			conn = mine
			task.spawn(function()
				-- quét cả những hiệu ứng đã có sẵn, từng đợt 500 vật để không bị khựng
				for i, o in ipairs(workspace:GetDescendants()) do
					if conn ~= mine then return end
					strip(o, true)
					if i % 500 == 0 then task.wait() end
				end
				-- treo lâu: bỏ ghi nhớ những vật đã biến mất để không đầy RAM
				while conn == mine do
					task.wait(60)
					if conn ~= mine then return end
					local alive = {}
					for _, r in ipairs(saved) do
						if r[1]:IsDescendantOf(game) then table.insert(alive, r) end
					end
					saved = alive
				end
			end)
		end
		Tabs.Misc:AddToggle("DisableVFXToggle", {
			Title = "Disable Player VFX",
			Default = Config.DisableVFX,
			Callback = function(Value)
				Config.DisableVFX = Value
				SaveConfig()
				disableVFX(Value)
			end,
		})
		if Config.DisableVFX then disableVFX(true) end
	end)()

	local hideApplied = false
	Tabs.Misc:AddToggle("HideNameIDToggle", {
		Title = "Hide Name and ID",
		Default = Config.HideNameIdOn,
		Callback = function(Value)
			Config.HideNameIdOn = Value
			SaveConfig()
			if Value or hideApplied then
				hideApplied = Value
				task.spawn(function()
					Fluent.ApplyHideName(Value)
				end)
			end
		end,
	})

	Tabs.Misc:AddSection("Codes")

	Tabs.Misc:AddButton({
		Title = "Redeem All Codes",
		Callback = function()
			RedeemAllCodes()
		end,
	})

	Tabs.Misc:AddSection("Remote Menus")

	Tabs.Misc:AddButton({
		Title = "Open Skill Upgrade",
		Callback = function()
			local state = OpenMenuFrameRemotely("SkillUpgrade")
			Fluent:Notify({
				Title = "Remote UI",
				Content = state and "Opened Skill Upgrade" or "Closed Skill Upgrade",
				Duration = 2,
			})
		end,
	})

	Tabs.Misc:AddButton({
		Title = "Open Learn Skill",
		Callback = function()
			local state = OpenMenuFrameRemotely("LearnSkill")
			Fluent:Notify({
				Title = "Remote UI",
				Content = state and "Opened Learn Skill" or "Closed Learn Skill",
				Duration = 2,
			})
		end,
	})

	Tabs.Misc:AddButton({
		Title = "Open Exchange UI",
		Callback = function()
			local state = OpenMenuFrameRemotely("Exchange")
			Fluent:Notify({
				Title = "Remote UI",
				Content = state and "Opened Item Exchange" or "Closed Item Exchange",
				Duration = 2,
			})
		end,
	})

	Tabs.Misc:AddButton({
		Title = "Open Trait",
		Callback = function()
			local state = OpenMenuFrameRemotely("Trait")
			Fluent:Notify({
				Title = "Remote UI",
				Content = state and "Opened Trait" or "Closed Trait",
				Duration = 2,
			})
		end,
	})

	Tabs.Misc:AddButton({
		Title = "Open Guild",
		Callback = function()
			local state = false
			pcall(function()
				local events = ReplicatedStorage:FindFirstChild("Events")
				local guildFetch = events and events:FindFirstChild("GuildFetch")
				if guildFetch then
					guildFetch:InvokeServer()
				end
			end)
			pcall(function()
				local pg = LocalPlayer:FindFirstChild("PlayerGui")
				local mg = (pg and pg:FindFirstChild("MainGui")) or MainGui
				if not mg then
					return
				end
				local targetFrame = nil
				for _, desc in ipairs(mg:GetDescendants()) do
					if desc.Name == "MenuFrame" and desc:FindFirstChild("InfoFrame") then
						targetFrame = desc
						break
					end
				end
				if not targetFrame then
					for _, desc in ipairs(mg:GetDescendants()) do
						if desc.Name == "MenuFrame" then
							targetFrame = desc
							break
						end
					end
				end
				if targetFrame then
					local isActuallyOpen = targetFrame.Visible
						and targetFrame.Parent
						and targetFrame.Parent:IsA("GuiObject")
						and targetFrame.Parent.Visible
					if isActuallyOpen then
						targetFrame.Visible = false
						state = false
					else
						local p = targetFrame
						while p and p:IsA("GuiObject") do
							p.Visible = true
							p = p.Parent
						end
						targetFrame.Visible = true
						targetFrame.Position =
							UDim2.new(0.5, -targetFrame.AbsoluteSize.X / 2, 0.5, -targetFrame.AbsoluteSize.Y / 2)
						state = true
					end
				end
			end)
			pcall(function()
				Fluent:Notify({
					Title = "Remote UI",
					Content = state and "Opened Guild" or "Closed Guild",
					Duration = 2,
				})
			end)
		end,
	})

	Tabs.Misc:AddButton({
		Title = "Open The Shadow",
		Callback = function()
			pcall(function()
				local args = {
					[1] = "The Shadow",
					[2] = 1,
					[3] = "OpenUPGChar",
					[4] = {
						[1] = workspace:WaitForChild("NPC", 9e9):WaitForChild("Function", 9e9):WaitForChild("The Shadow", 9e9),
					},
				}
				game:GetService("ReplicatedStorage"):WaitForChild("Events", 9e9):WaitForChild("ChooseDialogueOption", 9e9):FireServer(unpack(args))
			end)
			pcall(function()
				Fluent:Notify({
					Title = "Remote UI",
					Content = "Opened The Shadow",
					Duration = 2,
				})
			end)
		end,
	})

	Tabs.Misc:AddSection("Index")

	Tabs.Misc:AddButton({
		Title = "Unlock All Fish",
		Callback = function()
			local count = 0
			pcall(function()
				local indexFolder = PlayerData:FindFirstChild("Index")
				if indexFolder then
					for _, val in ipairs(indexFolder:GetChildren()) do
						if val:IsA("BoolValue") and not val.Value then
							val.Value = true
							count = count + 1
						end
					end
				end
			end)
			pcall(function()
				local mainGui = LocalPlayer.PlayerGui:FindFirstChild("MainGui")
				local indexFrame = mainGui
					and mainGui:FindFirstChild("Menu")
					and mainGui.Menu:FindFirstChild("Index")
					and mainGui.Menu.Index:FindFirstChild("IndexFrame")
				local indexList = indexFrame and indexFrame:FindFirstChild("Indexlist")
				local info2 = indexFrame and indexFrame:FindFirstChild("Info")
				local reward = info2 and info2:FindFirstChild("Reward")
				if indexList then
					for _, item in ipairs(indexList:GetChildren()) do
						if item:IsA("GuiObject") and item.Name ~= "Template" then
							local btn = item:FindFirstChild("Button")
							if btn then
								local title = btn:FindFirstChild("Title")
								local img = btn:FindFirstChild("Image")
								if title then
									title.Text = item.Name
								end
								if img then
									img.ImageColor3 = Color3.fromRGB(255, 255, 255)
								end
							end
							local lock = item:FindFirstChild("Lock")
							if lock then
								lock.Visible = false
							end
							if btn and not item:GetAttribute("IndexHooked") then
								item:SetAttribute("IndexHooked", true)
								btn.MouseButton1Click:Connect(function()
									pcall(function()
										local inv = Info:FindFirstChild("Inventory")
										local fishMod = inv and inv:FindFirstChild(item.Name)
										if fishMod then
											local fishData = require(fishMod)
											if info2 then
												local oldView = info2:FindFirstChild("FishView")
												if oldView then
													oldView:Destroy()
												end
												local tpl = fishData.Boss == true and info2.Template.Boss
													or info2.Template.Normal
												if tpl then
													local fv = tpl:Clone()
													fv.Name = "FishView"
													fv.Visible = true
													fv.Parent = info2
													if
														fv:FindFirstChild("Button")
														and fv.Button:FindFirstChild("Image")
													then
														fv.Button.Image.Image = fishData.Image or ""
													end
												end
											end
											if reward then
												reward.Visible = true
												if reward:FindFirstChild("Title") then
													reward.Title.Text = item.Name
													reward.Title.Visible = true
												end
												if
													reward:FindFirstChild("Weight")
													and fishData.MinKg
													and fishData.MaxKg
												then
													reward.Weight.Text = tostring(fishData.MinKg)
														.. " KG - "
														.. tostring(fishData.MaxKg)
														.. " KG"
													reward.Weight.Visible = true
												end
											end
										end
									end)
								end)
							end
						end
					end
				end
			end)
			Fluent:Notify({
				Title = "Index",
				Content = "Unlocked all fish in Index (" .. tostring(count) .. " updated)",
				Duration = 3,
			})
		end,
	})

	Tabs.Settings:AddDropdown("LanguageDropdown", {
		Title = "Language / Ngôn ngữ",
		Values = { "Tiếng Việt", "English" },
		Default = Config.Language == "en" and "English" or "Tiếng Việt",
		Callback = function(Value)
			Config.Language = Value == "English" and "en" or "vi"
			Fluent:SetLanguage(Config.Language)
			SaveConfig()
		end,
	})

	Tabs.Settings:AddKeybind("ToggleUIKeybind", {
		Title = "Minimize UI Keybind",
		Mode = "Toggle",
		Default = Config.MinimizeKey,
		ChangedCallback = function(NewKey)
			local keyCode = typeof(NewKey) == "EnumItem" and NewKey
				or Enum.KeyCode[tostring(NewKey)]
				or Enum.KeyCode.LeftControl
			minimizeKey = keyCode
			Window.MinimizeKey = keyCode
			Config.MinimizeKey = keyCode.Name
			SaveConfig()
		end,
	})

	Tabs.Settings:AddToggle("AutoExeToggle", {
		Title = "Auto Execute",
		Default = Config.AutoExe or false,
		Callback = function(Value)
			Config.AutoExe = Value
			SaveConfig()
			pcall(function()
				if Fluent.Closing then return end
				if Value then
					writefile("StarCrowHub/gameid.txt", tostring(game.GameId))
				elseif isfile("StarCrowHub/gameid.txt") then
					delfile("StarCrowHub/gameid.txt")
				end
			end)
		end,
	})

	Tabs.Settings:AddToggle("AutoRejoinToggle", {
		Title = "Auto Rejoin",
		Default = Config.AutoRejoin or false,
		Callback = function(Value)
			Config.AutoRejoin = Value
			SaveConfig()
		end,
	})

	Tabs.Settings:AddSection("Position")

	Tabs.Settings:AddButton({
		Title = "Save Position",
		Callback = function()
			local char = LocalPlayer.Character
			local hrp = (char and char:FindFirstChild("HumanoidRootPart")) or cachedHrp
			if hrp then
				Config.SavedPos = { hrp.CFrame:GetComponents() }
				SaveConfig()
				pcall(function()
					Fluent:Notify({
						Title = "Position",
						Content = "Saved Position!",
						Duration = 3,
					})
				end)
			end
		end,
	})

	Tabs.Settings:AddToggle("AutoTPPosToggle", {
		Title = "Auto TP Position",
		Default = Config.AutoTPPos,
		Callback = function(Value)
			Config.AutoTPPos = Value
			SaveConfig()
			if Value then
				StepAutoTPPos(LocalPlayer.Character)
			end
		end,
	})

	Tabs.Settings:AddButton({
		Title = "Delete Position",
		Callback = function()
			Config.SavedPos = false
			SaveConfig()
			pcall(function()
				Fluent:Notify({
					Title = "Position",
					Content = "Deleted Position!",
					Duration = 3,
				})
			end)
		end,
	})

	local function getFlyKey()
		local k = Config.FlyKeybind or "F"
		if typeof(k) == "EnumItem" then
			return k
		end
		local name = tostring(k):gsub("Enum%.KeyCode%.", "")
		return Enum.KeyCode[name] or Enum.KeyCode.F
	end

	local function getNoclipKey()
		local k = Config.NoclipKeybind or "J"
		if typeof(k) == "EnumItem" then
			return k
		end
		local name = tostring(k):gsub("Enum%.KeyCode%.", "")
		return Enum.KeyCode[name] or Enum.KeyCode.J
	end

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if Fluent.Unloaded or Config.DisableAllKeybinds then
			return
		end
		if UserInputService:GetFocusedTextBox() then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if Config.FlyKeybindEnabled ~= false and input.KeyCode == getFlyKey() then
				toggleFly()
			elseif Config.NoclipKeybindEnabled ~= false and input.KeyCode == getNoclipKey() then
				toggleNoclip()
			end
		end
	end)

	do
		pcall(function()
			LocalPlayer.OnTeleport:Connect(function()
				StarIceQueueReExecute()
			end)
		end)

		-- bị văng / mất kết nối thì tự vào lại game
		pcall(function()
			local GuiService = game:GetService("GuiService")
			local TeleportService = game:GetService("TeleportService")
			local rejoining = false
			local conn
			conn = GuiService.ErrorMessageChanged:Connect(function(message)
				if Fluent.Unloaded then
					conn:Disconnect()
					return
				end
				if rejoining or not (Config.AutoExe or Config.AutoRejoin) or not message or message == "" then
					return
				end
				-- 264 / 273: tài khoản đăng nhập ở máy khác, không giành lại để khỏi đá qua đá lại
				local ok, code = pcall(function()
					return GuiService:GetErrorCode().Value
				end)
				if ok and (code == 264 or code == 273) then
					return
				end
				rejoining = true
				task.spawn(function()
					while (Config.AutoExe or Config.AutoRejoin) and not Fluent.Unloaded do
						task.wait(5) -- đợi mạng ổn định rồi thử, chưa được thì thử tiếp
						StarIceQueueReExecute()
						pcall(function()
							TeleportService:Teleport(game.PlaceId, LocalPlayer)
						end)
						task.wait(10)
					end
					rejoining = false
				end)
			end)
		end)

	end

	-- ẩn thêm dãy số ID ở góc phải màn hình
	task.spawn(function()
		local hidden = setmetatable({}, { __mode = "k" })
		local id = tostring(LocalPlayer.UserId)
		local function isIdText(label)
			local text = label.Text
			if string.find(text, id, 1, true) then
				return true
			end
			-- dãy chỉ gồm 8-13 chữ số nằm bên phải màn hình (tiền có dấu phẩy nên không dính)
			local digits = string.match(text, "^%s*(%d+)%s*$")
			if not digits or #digits < 8 or #digits > 13 then
				return false
			end
			local view = workspace.CurrentCamera.ViewportSize
			return label.AbsolutePosition.X + label.AbsoluteSize.X / 2 > view.X * 0.6
		end
		local function hideIfId(o)
			if (o:IsA("TextLabel") or o:IsA("TextButton")) and not o:IsDescendantOf(Fluent.GUI) and isIdText(o) then
				local stroke = o:FindFirstChildOfClass("UIStroke")
				if not hidden[o] then
					hidden[o] = { o.TextTransparency, o.TextStrokeTransparency, stroke, stroke and stroke.Enabled }
				end
				o.TextTransparency = 1
				o.TextStrokeTransparency = 1
				if stroke then
					stroke.Enabled = false
				end
			end
		end
		while not Fluent.Unloaded do
			if not Config.HideNameIdOn then
				for o, old in pairs(hidden) do
					pcall(function()
						o.TextTransparency, o.TextStrokeTransparency = old[1], old[2]
						if old[3] then
							old[3].Enabled = old[4]
						end
					end)
				end
				table.clear(hidden)
			end
			local roots = Config.HideNameIdOn and { LocalPlayer:FindFirstChild("PlayerGui") } or {}
			if Config.HideNameIdOn then
				pcall(function()
					table.insert(roots, game:GetService("CoreGui"))
				end)
			end
			for _, root in ipairs(roots) do
				pcall(function()
					for i, o in ipairs(root:GetDescendants()) do
						pcall(hideIfId, o)
						-- quét cả CoreGui một lượt gây khựng: mỗi khung hình 300 vật
						if i % 300 == 0 then
							task.wait()
							if not Config.HideNameIdOn then
								break
							end
						end
					end
				end)
			end
			task.wait(2)
		end
	end)


	-- ===== SERVER HOP =====
	do
		local busy = false
		local function notify(text)
			Fluent:Notify({ Title = "Server Hop", Content = text, Duration = 5 })
		end
		-- H gom mọi thứ của phần API để không tốn thêm biến local
		local H = { file = "MoMoHub/server_da_vao.json", visited = {} }

		-- nhớ server đã vào trong 30 phút để không nhảy lại
		pcall(function()
			if isfile and isfile(H.file) then
				for id, at in pairs(game:GetService("HttpService"):JSONDecode(readfile(H.file))) do
					if os.time() - at < 1800 then H.visited[id] = at end
				end
			end
		end)
		function H.mark(id)
			H.visited[id] = os.time()
			pcall(function()
				if makefolder and isfolder and not isfolder("MoMoHub") then makefolder("MoMoHub") end
				writefile(H.file, game:GetService("HttpService"):JSONEncode(H.visited))
			end)
		end

		Tabs.ServerHop:AddSection("LIST SERVER HOP")
		local status, message
		local state = "idle"
		local function setStatus(v)
			state = v or state
			status.Text = Fluent:T("Status") .. ": " .. Fluent:T(state) .. " | " .. Fluent:T(Config.HopEvent)
		end
		local messageKey = "Press Run to load the server list."
		local function say(key)
			messageKey = key or messageKey
			message.Text = Fluent:T(messageKey)
		end

		local events = { "Taoist", "Maoshan", "Spirit", "Weather", "Vermilion Birdblood", "Black Tortoise Bloodline" }
		local weathers = { "Blazing Sun", "Foggy", "Rainy", "Snowy", "Thunderstorm", "Windy" }
		if not table.find(events, Config.HopEvent) then Config.HopEvent = "Taoist" end
		if not table.find(weathers, Config.HopWeather) then Config.HopWeather = "Windy" end

		Tabs.ServerHop:AddDropdown("HopEventDropdown", {
			Title = "Event Type",
			Values = events,
			Default = Config.HopEvent,
			Callback = function(v)
				Config.HopEvent = v or "Taoist"
				SaveConfig()
				if status then setStatus() end
				if H.reload then H.reload(true) end
			end,
		})
		Tabs.ServerHop:AddDropdown("HopWeatherDropdown", {
			Title = "Weather Target",
			Values = weathers,
			Default = Config.HopWeather,
			Callback = function(v)
				Config.HopWeather = v or "Windy"
				SaveConfig()
				if H.reload then H.reload(true) end
			end,
		})
		status = Tabs.ServerHop:AddStatus("")
		setStatus()

		-- ===== HOP QUA API RELAY =====
		-- GET  <link>/v1/servers?place_id=...  -> { servers = { { job_id, playing, max_players, attributes } } }
		-- POST <link>/v1/servers/update        -> báo server đang đứng lên API
		function H.request(path, method, body)
			local base = tostring(Config.HopApi or ""):gsub("%s+", "")
			base = base:gsub("/v1/servers.*$", ""):gsub("/+$", "")
			if base == "" then return nil, "Chưa dán link API" end
			if not base:find("^https?://") then base = "http://" .. base end
			local fn = (syn and syn.request) or http_request or request
				or (http and http.request) or (fluxus and fluxus.request)
			if type(fn) ~= "function" then return nil, "Executor không hỗ trợ gọi API" end
			local ok, res = pcall(fn, {
				Url = base .. path,
				Method = method or "GET",
				Timeout = 12,
				Headers = { ["Content-Type"] = "application/json", ["X-API-Key"] = Config.HopApiKey },
				Body = body,
			})
			if not ok or not res then return nil, "Không kết nối được API" end
			local code = tonumber(res.StatusCode or res.Status)
			if code and (code < 200 or code >= 300) then return nil, "HTTP " .. code end
			local good, data = pcall(function()
				return game:GetService("HttpService"):JSONDecode(res.Body or res.body)
			end)
			if not good or type(data) ~= "table" then return nil, "API trả dữ liệu sai dạng" end
			return data
		end

		-- thời tiết của server đang đứng
		function H.weather()
			local result = "Clear"
			pcall(function()
				local value = workspace:GetAttribute("Weather")
				if type(value) ~= "string" or value == "" then
					local gui = game:GetService("Players").LocalPlayer.PlayerGui.MainGui
					local node = gui.Info.Info.Weather:FindFirstChild("Value")
					value = node:IsA("TextLabel") and node.Text or node.Value
				end
				result = tostring(value):gsub("Weather:%s*", ""):match("^%s*(.-)%s*$")
			end)
			return result
		end

		-- thời tiết, sự kiện, NPC đang có ở server này
		function H.tags()
			local found = {}
			local function note(text)
				local low = string.lower(tostring(text))
				for _, word in ipairs({ "taoist", "maoshan", "spirit", "vermilion", "birdblood", "tortoise" }) do
					if string.find(low, word, 1, true) then found[word] = true end
				end
				if low == "god" then found.spirit = true end
			end
			pcall(function()
				local roots = {}
				for _, n in ipairs({ "Ocean", "Fishes", "NPC", "Map" }) do
					local r = workspace:FindFirstChild(n)
					if r then table.insert(roots, r) end
				end
				if #roots == 0 then roots[1] = workspace end
				for _, root in ipairs(roots) do
					for _, inst in ipairs(root:GetDescendants()) do
						note(inst.Name)
						for _, attr in ipairs({ "Event", "Boss", "NPC", "FishName" }) do
							local v = inst:GetAttribute(attr)
							if type(v) == "string" then note(v) end
						end
					end
				end
			end)
			local event, npc = {}, {}
			local vermilion = found.vermilion or found.birdblood
			if vermilion then table.insert(event, "VermilionBirdblood") end
			if found.tortoise then table.insert(event, "BlackTortoise") end
			if found.taoist then table.insert(npc, "Taoist") end
			if found.maoshan then table.insert(npc, "Maoshan") end
			if found.spirit then table.insert(npc, "God") end
			return {
				weather = H.weather(),
				event = table.concat(event, ","),
				boss = found.tortoise and "Black Tortoise Bloodline" or vermilion and "Vermilion Birdblood" or "",
				npc = table.concat(npc, ","),
			}
		end

		function H.heartbeat()
			local players = game:GetService("Players")
			H.request("/v1/servers/update", "POST", game:GetService("HttpService"):JSONEncode({
				job_id = game.JobId,
				place_id = game.PlaceId,
				playing = #players:GetPlayers(),
				max_players = players.MaxPlayers,
				attributes = H.tags(),
				source = "starice_hub",
			}))
		end

		function H.servers()
			local data, err = H.request("/v1/servers?place_id=" .. game.PlaceId)
			if not data then return nil, err end
			if type(data.servers) ~= "table" then return nil, "API không trả về mục servers" end
			local list = {}
			for _, s in ipairs(data.servers) do
				local id = type(s) == "table" and tostring(s.job_id or s.jobId or s.id or "") or ""
				if id ~= "" and id ~= game.JobId then
					table.insert(list, {
						id = id,
						playing = tonumber(s.players or s.playing) or 0,
						max = tonumber(s.max_players or s.maxPlayers) or 0,
						confirms = tonumber(s.confirms),
						-- số giây kể từ lần server này được báo lên API
						age = tonumber(s.age) or (tonumber(s.updatedAt) and math.max(os.time() - tonumber(s.updatedAt), 0)),
						at = os.clock(),
						info = type(s.attributes) == "table" and s.attributes or s,
					})
				end
			end
			return list
		end

		-- loại của server, xét theo thứ tự ưu tiên
		function H.kind(info)
			local blob = string.lower(tostring(info.event or "") .. " " .. tostring(info.boss or "") .. " " .. tostring(info.npc or ""))
			local function has(word) return string.find(blob, word, 1, true) ~= nil end
			if has("vermilion") or has("birdblood") then return "Vermilion Birdblood" end
			if has("tortoise") then return "Black Tortoise Bloodline" end
			if has("taoist") then return "Taoist" end
			if has("maoshan") then return "Maoshan" end
			if has("spirit") or has("god") then return "Spirit" end
			local weather = string.lower(tostring(info.weather or ""))
			if weather ~= "" and weather ~= "clear" then return "Weather" end
			return "Other"
		end

		function H.matches(sv)
			if Config.HopEvent ~= "Weather" then return H.kind(sv.info) == Config.HopEvent end
			local weather = string.lower(tostring(sv.info.weather or "")):gsub("%-", " "):gsub("%s+", " ")
			local want = string.lower(Config.HopWeather)
			return weather ~= "" and (string.find(weather, want, 1, true) or string.find(want, weather, 1, true)) ~= nil
		end

		-- bấm vào một dòng là chuyển sang server đó luôn
		function H.join(item)
			if busy then return end
			busy = true
			H.mark(game.JobId)
			notify("Đang vào server " .. item.id:sub(1, 8))
			local ok = pcall(function()
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, item.id, game:GetService("Players").LocalPlayer)
			end)
			if not ok then notify("Không vào được server này, chọn server khác") end
			task.wait(3)
			busy = false
		end
		function H.pick(item)
			pcall(H.heartbeat) -- báo server đang đứng lên API trước khi chuyển
			H.join(item)
		end
		function H.rowText(sv)
			local kind = H.kind(sv.info)
			if kind == "Weather" then kind = tostring(sv.info.weather) end
			local text = kind .. " | " .. sv.playing .. "/" .. sv.max
			if sv.confirms then text = text .. " | ✓" .. sv.confirms end
			if sv.age then
				local sec = math.floor(sv.age + os.clock() - sv.at)
				local shown = sec < 60 and (sec .. "s") or (math.floor(sec / 60) .. "m" .. (sec % 60) .. "s")
				text = text .. " | " .. shown
			end
			return text .. " | " .. sv.id:sub(1, 8)
		end
		-- chỉ hiện các server đúng loại đang chọn
		function H.render()
			local items = {}
			for _, sv in ipairs(H.list or {}) do
				if #items >= 40 then break end
				if (sv.max <= 0 or sv.playing < sv.max) and H.matches(sv) then
					table.insert(items, { id = sv.id, sv = sv, text = H.rowText(sv) })
				end
			end
			H.items = items
			H.show(items, H.pick)
			return #items
		end
		-- cho thời gian trên từng dòng tự chạy: chỉ sửa chữ, không vẽ lại danh sách
		task.spawn(function()
			while task.wait(1) and not Fluent.Unloaded do
				for _, item in ipairs(H.items or {}) do
					if item.label and Fluent.Shown(item.label) then item.label.Text = H.rowText(item.sv) end
				end
			end
		end)
		function H.fill()
			local list, err = H.servers()
			H.list = list or {}
			return H.render(), err
		end

		function H.reload(quiet)
			setStatus("loading")
			local count, err = H.fill()
			if count > 0 then
				setStatus(count .. " servers")
				say("Server list loaded.")
				if not quiet then notify("Bấm vào một server để chuyển") end
			elseif not err and #H.list > 0 then
				setStatus("idle")
				notify("Không tìm thấy server phù hợp")
			else
				setStatus("list offline")
				if err then notify("API lỗi: " .. err) end
				say(err and "Could not reach the server list." or "The API returned no servers.")
			end
		end
		-- dùng cho Auto Farm Material Bait
		function StarIceHopWeather(want)
			local function norm(v)
				return (string.lower(tostring(v or "")):gsub("%-", " "):gsub("%s+", " "))
			end
			local list, err = H.servers()
			local best
			for _, sv in ipairs(list or {}) do
				if (sv.max <= 0 or sv.playing < sv.max) and (not sv.age or sv.age < 180)
					and string.find(norm(sv.info.weather), norm(want), 1, true)
					and (not best or (sv.age or 180) < (best.age or 180)) then
					best = sv
				end
			end
			if best then
				H.pick(best)
			else
				pcall(function()
					Fluent:Notify({
						Title = "Material Bait",
						Content = err or ("Chưa có server " .. want .. ", câu tiếp ở đây"),
						Duration = 4,
					})
				end)
			end
		end

		Tabs.ServerHop:AddButton({ Title = "Refresh Server List", Callback = function() H.reload() end })
		H.show = Tabs.ServerHop:AddList()
		message = Tabs.ServerHop:AddStatus("")
		Fluent:Bind(function() -- đổi ngôn ngữ thì vẽ lại hai dòng trạng thái
			setStatus()
			say()
		end)
		task.spawn(H.reload, true) -- mở lên là có danh sách

		Tabs.ServerHop:AddSection("JOB ID")
		local jobId = ""
		Tabs.ServerHop:AddInput("HopJobIdInput", {
			Title = "Job ID",
			Default = "",
			Placeholder = "Enter Job ID...",
			Callback = function(v) jobId = tostring(v):match("^%s*(.-)%s*$") end,
		})
		Tabs.ServerHop:AddButton({ Title = "Join Job ID", Callback = function()
			if jobId == "" then
				notify("Hãy nhập Job ID trước")
				return
			end
			local ok = pcall(function()
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, jobId, game:GetService("Players").LocalPlayer)
			end)
			if not ok then notify("Không vào được Job ID này") end
		end })
		Tabs.ServerHop:AddButton({ Title = "Copy Current Job ID", Callback = function()
			local copy = setclipboard or toclipboard
			if copy and pcall(copy, game.JobId) then
				notify("Đã sao chép Job ID")
			else
				notify("Executor không hỗ trợ sao chép")
			end
		end })
	end

	Window:SelectTab(1)
end)()