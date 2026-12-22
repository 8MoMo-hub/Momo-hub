-- Orchid Hub | Heavyweight Fishing (một file duy nhất)
-- Lưu tại workspace/MoMoHub/Nghia.lua để Auto Execute hoạt động
local base = getfenv()
setfenv(1, setmetatable({}, { __index = base }))

-- ===== GIAO DIỆN MOMO (thay cho thư viện Fluent cũ) =====
do
	local Players, UIS = game:GetService("Players"), game:GetService("UserInputService")
	local rgb = Color3.fromRGB
	local DARK, SIDE, CARD = rgb(140,18,68), rgb(130,16,68), rgb(183,29,102)
	local PINK, LINE, OFF = rgb(194,34,108), rgb(224,82,154), rgb(122,14,60)
	local WHITE, GOLD = rgb(255,255,255), rgb(255,217,90)
	local Lib = { Unloaded = false }

	local function make(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function round(o) make("UICorner", { CornerRadius = UDim.new(0, 7) }, o) return o end
	local borders, spinning = {}, false
	local function shown(o)
		while o and o:IsA("GuiObject") do
			if not o.Visible then return false end
			o = o.Parent
		end
		return o ~= nil
	end
	local function rainbowBorder(o, thickness)
		local stroke = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = thickness,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
		local colors = { rgb(255, 0, 0), rgb(255, 140, 0), rgb(255, 235, 0), rgb(0, 220, 70),
			rgb(0, 200, 255), rgb(40, 70, 255), rgb(170, 0, 255), rgb(255, 0, 0) }
		local keys = {}
		for i, color in ipairs(colors) do
			keys[i] = ColorSequenceKeypoint.new((i - 1) / (#colors - 1), color)
		end
		local gradient = make("UIGradient", { Color = ColorSequence.new(keys) }, stroke)
		borders[gradient] = o
		if spinning then return end
		spinning = true
		local last, conn = 0, nil
		conn = game:GetService("RunService").RenderStepped:Connect(function()
			if Lib.Unloaded then
				conn:Disconnect()
				return
			end
			local now = os.clock()
			if now - last < 1 / 30 then return end
			last = now
			local angle = (now * 120) % 360 -- 3 giây một vòng
			for gradient, owner in pairs(borders) do
				if not owner.Parent then
					borders[gradient] = nil
				elseif shown(owner) then
					gradient.Rotation = angle
				end
			end
		end)
	end
	local function label(parent, str, size, pos, sz, bold)
		return make("TextLabel", { BackgroundTransparency = 1, Text = str, TextSize = size, Position = pos, Size = sz,
			TextColor3 = WHITE, TextWrapped = true, Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left }, parent)
	end
	local function button(parent, str, pos, sz, bg)
		return round(make("TextButton", { Text = str, Position = pos, Size = sz, BackgroundColor3 = bg, TextColor3 = WHITE,
			Font = Enum.Font.GothamBold, TextSize = 12, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd,
			BackgroundTransparency = 0.25 }, parent))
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
			if not ok then warn("[Orchid Hub] " .. tostring(err)) end
		end
	end
	local function isPress(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
	end

	local gui = make("ScreenGui", { Name = "MoMoHubUI", ResetOnSpawn = false, DisplayOrder = 5000,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
	Lib.GUI = gui

	local toasts = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -10, 1, -10),
		Size = UDim2.fromOffset(240, 400), BackgroundTransparency = 1 }, gui)
	make("UIListLayout", { Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
	function Lib:Notify(o)
		local body = tostring(o.Content or "")
		if o.SubContent then body = body .. "\n" .. tostring(o.SubContent) end
		local f = round(make("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = SIDE, ClipsDescendants = true }, toasts))
		label(f, tostring(o.Title or "Orchid Hub"), 12, UDim2.fromOffset(8, 4), UDim2.new(1, -16, 0, 16), true)
		label(f, body, 11, UDim2.fromOffset(8, 22), UDim2.new(1, -16, 1, -26))
		task.delay(tonumber(o.Duration) or 4, function() f:Destroy() end)
	end

	function Lib:CreateWindow(opts)
		local Window = { MinimizeKey = opts.MinimizeKey or Enum.KeyCode.LeftControl }
		local window = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(560, 360), BackgroundColor3 = DARK, BackgroundTransparency = 0.3, ClipsDescendants = true }, gui))
		rainbowBorder(window, 3)
		local scale = make("UIScale", {}, window)
		local camera = workspace.CurrentCamera
		local function fit()
			local v = camera.ViewportSize
			scale.Scale = math.min(1, (v.X - 20) / 560, (v.Y - 20) / 360)
		end
		fit()
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

		local header = make("Frame", { Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1, Active = true }, window)
		label(header, "| " .. opts.Title, 15, UDim2.fromOffset(14, 0), UDim2.fromOffset(120, 44), true)
		label(header, opts.SubTitle or "", 11, UDim2.fromOffset(140, 0), UDim2.new(1, -225, 0, 44)).TextXAlignment = Enum.TextXAlignment.Right
		Window.TitleBar = { Frame = header }
		local mini = button(header, "-", UDim2.new(1, -76, 0, 7), UDim2.fromOffset(32, 30), PINK)
		local close = button(header, "X", UDim2.new(1, -38, 0, 7), UDim2.fromOffset(32, 30), PINK)

		-- hiệu ứng bật / tắt: tiếng "ting", cửa sổ phóng nảy, nút nổi nhún và toả vòng sáng
		local TS = game:GetService("TweenService")
		local opened = true
		local function tween(o, t, props, style, dir)
			local tw = TS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
			tw:Play()
			return tw
		end
		-- tiếng chuông nhúng sẵn; máy không hỗ trợ thì dùng tiếng "ting" mặc định
		local function loadSound(name, data)
			local ok, asset = pcall(function()
				local getAsset = getcustomasset or getsynasset
				assert(getAsset and writefile)
				local abc = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
				local out, acc, bits = {}, 0, 0
				for ch in string.gmatch(data, "[^=]") do
					acc = acc * 64 + string.find(abc, ch, 1, true) - 1
					bits = bits + 6
					if bits >= 8 then
						bits = bits - 8
						out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
						acc = acc % 2 ^ bits
					end
				end
				if makefolder and isfolder and not isfolder("MoMoHub") then makefolder("MoMoHub") end
				writefile("MoMoHub/" .. name, table.concat(out))
				return getAsset("MoMoHub/" .. name)
			end)
			return ok and asset or nil
		end
		local function newSound(asset, speed)
			-- đặt trong SoundService: nhiều máy không phát được tiếng nằm trong giao diện ẩn
			local snd = make("Sound", { Name = "MoMoHubSound", SoundId = asset or "rbxasset://sounds/electronicpingshort.wav",
				Volume = 2, PlaybackSpeed = asset and 1 or speed }, game:GetService("SoundService"))
			return snd
		end
		local backupSound = newSound(nil, 1.4)
		local openSound = newSound(loadSound("mo_menu.mp3", table.concat({
"SUQzBAAAAAABIlRYWFgAAAASAAADbWFqb3JfYnJhbmQAbXA0MgBUWFhYAAAAEQAAA21pbm9yX3ZlcnNpb24AMABUWFhYAAAAHAAAA2NvbXBhdGlibGVfYnJhbmRzAGlzb21tcDQyAFRYWFgAAAAYAAADY29tLmFuZHJvaWQudmVyc2lvbgAxMwBUU1NFAAAADwAAA0xh",
"dmY2MC4xNi4xMDAAAAAAAAAAAAAAAP/7WMAAAAAAAAAAAAAAAAAAAAAAAEluZm8AAAAPAAAAKgAAMGAACwsRERcXFx0dIyMpKSkvLzU1NTs7QUFHR0dNTVNTWVlZX19lZWVra3Fxd3d3fX2CgoiIiI6OlJSUmpqgoKampqyssrKyuLi+vsTExMrK0NDW1tbc3OLi4ujo",
"7u709PT6+v//AAAAAExhdmM2MC4zMQAAAAAAAAAAAAAAACQDAAAAAAAAADBgUqzHoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
"AAAAAAAAAAAAAP/7WMQAA8AAAaQAAAAgAAA0gAAABExBTUUzLjEwMFVVVVVVVVVVVVVVVVVVQAQAAA1IgYYRLgYdkVabga3DOAcSCseBnrIWBmOKRs4GbAq4Gsk3fQNEwMYw4gMIIPgDh2/4GJELYGJUGYGDQLwGEIBn/4AQpAMEoEQMAAAgJAaCQNQMLoLf//AxIgVB",
"QMAGE0F4BQwwMDQFQMMINwMQIQQAAYf//4GCgAQNjIBoCgMFgEAMKQCgFAPgYEgEANAVBQBwGBIAX///+BgWAsA0AkAYDYBQAw3QDABAMBgEgHAjAwggbAwsgXBQAgGBUBIDAY//////AwKAIDEYcgDeoAwHwMDoAQEAECzAMAEHrAHAIAGBAHJi3iZjyJ3////////7",
"WMR6A8AAAaQAAAAgAAA0goAABPEfn0yHkSFwDpGEJ0E4HBmBcAcWFp4FgJhygsscZQNLZIbRapTcblcZTIQ0A2VrrMvHRkCHlItVbuioSYgDKruuvBWAxx0PoIo8hLCxQugYiDcsNUCgjd0Ax4LOBiAqDMD7NDIihUFyAXILMBbUlxP5ECbPOgXEDQjwHEICiFRSRDCW",
"LA0R2GyBXUgmYE46gDvDly+FswvQJCFlBAUVnzJanah9DJkzMCKDPEIdK5FDajRQoJL9PQ33JzdZ83QLjlx6ddSjz3W6f//0606G++pC1NTGnUp1u7f//////zyjRBTGy3N1JspA0Tsy4gAAAAbDISCQYEYBwDXlpT9/6w6G65df6e5dqCUef//7WMT/gCJyHLi5awAD",
"McKo9zcgA8CzxWg5IuXC4cCLQMYBAUV0LneB+YCagbOgNDDUikLKH34AywCBBdMGzIXGDpBSI2SLE0Rpa/HYGRyBCxkuK0FBDZMkyKrLrUv8cZmTBNjtKx4cAy5YXUkkkZGRsv/yHENHeVyKE2RUmioWi2MwPykjFFBLMlTJX/8cklxviChKjEIuo3OE4xfIARYqk+kt",
"FAyU//X//8cYswlRmR6HATg55DCDEVHGRMihAx0kSIgaE+XDFkqKlLRzFFDjQ5CgAYAYghBCAiKjWGhEQ2oSkOElR0LTF7qRUiBhMAWaAjs4gR+mKoFoMIAt4Ik6A0C/o8G+cYc1ixF0kQDmcCRIWhRzg0RI248DqdksZP/7WMSVABt140tZiYALa7PnvzDwANHQyUFp",
"0ZJ4nOu1y30VLPHVCnc5IlDQUCVlbnrOytSyc6zti8Sy6yyPIjHPpWROqXN2/yrlPthiwbyQYLlBzutHkTX97+n7+BZteUtT0g+lt1xWJi01f83jePfV1fDm1v/OPv2tJqZhVef631nGIFdQ9biz2/xqtI//9ZoFUw+D517oTJhYDgkGzjzRugBOuAFYvkQCMbRrNIBH",
"5zyogagRaJjilJcZKpBwEJA5ROyTgsDSEmExLgSUYQw0eHITkxRtFefhOz+MhSBxmEgEaXcCIZ6nORaUapT5TkPURuFsVDtDkEaqucE8hD1xXLw7IbdSKwxDQQhjZWVTsyceVbup2NWaiR3dM68XLf/7WMQ/ABjNQzI9l4ASvLmrJPSjDqww3G2oESZq0y4mpeXxokeF",
"TUWeDberaj6wzYxK917Tf/eNbjfeN7lIjyR0iFz4rcpI8uZnA60KGmpvRufiMUebodAx0ULeaewBVqiIO+VJYDrPwI4STwHrFAJYrVST8sZUIWeCuUhbR5KkeY03Fqgahs5/mmxpRHMj14bj8fh8ksMk829+1KKMV575zlGDIreUEiYGzcGwowxA8gUIIBYSfCIunwk2",
"tTKRxf1zdmnwLi7i4uLn+ewor2wcAsEBHEAxPgI7kXZDQbtM/wkf/8adp3PzTh+JTkqXMeCEtOlPhIk9BSxoztKISHv+/qax4nqct5T6/J66o5qltVD2dmMDROeZA4UCP81CC//7WMQJgBCNKVQMJFiCKERs6PSVc5Uj26TLXXaQxZuTt2mZwXSWKuebsTWb5Rqw+9hw",
"kiIObVOh3ZZykpmFYZL7b1Wl2ERc+jmRHdV4B2AbwsgmvrSFmNFKWNxnDEv/+RJiAagboc2yIASKBRAQQEABBFOQGOx8PBV3/2C1Xl0lED0mIWFiiHYAgIFFuuDLGhhLwsjKSy+mAlbmyocHV3YKg3OK7ndnqXu+N5Utik1R2ffccIe+hJ1L9KoYY/OxBFyOfMVi92QX",
"T/2IIqLiJgHVWp+bmiKrdEmKx2MYSRV0bX9O7zVY1hYgoYrfkPRnVTIRR8eSPUskikV0ZQ8MD7kVyXGm//+jVlOdnIyZ6KHBFSEJFAIAEBApJecnrl4lyf/7WMQHgBBZzWPsMEuCHTnsPZYJqELJjxa+2BT8pggEwMfhXQOOOxQn7aTPUbajZYylUI58nuvnSu9MkYzH",
"fhyLVGRREiFEmGIjVKgNxyHodlVZiL/+oVzKCV1M1310cxjhGpOKRUM/o6////3RSv0/3k0sZr0UiMm34qccws2UNfwfc1EX8CBhzCgdBAAAACLNRxSJfh4SWkoiQAImcbBBVJEa64w21XAGhXYV8QaFtdRKpjdZQ2E6etjhemM0BTEsvbUdieyMSHOepArq4RXoqcM3",
"OsjIlWE//fcZlIQqAju/JY+x5CmZTrJQQdzNIdLWqX/+juv/0e57UZlVTvq1Hdv3jyizG0t/hyXgSmmTpFCDAAABFKWnUdOIrSctiP/7WMQIAJCBMV2MvKuCDjSr8ZeVOMS96nNnvx7sOicaXC2nVJpQwmB8yruK5RrITFkSVSRqdTl9cySMUVxsYvxNbUcY1ZTCwSCS",
"ihhjioxhFszlyCZHUYH2Sqmf/6WV9XqiterURhjumgwTZCGOLsPmwMSZ/zlXqBwLHSQkEAuloibfYfKPub/qqGwCAAVER0A2oWXlI02XphUjXkBT4M0sa8bkow1e+ssIdCvMyPoEudrTe1x2dB3fO18fqOh5eQ9GZTeqGoqMgcGCZRcLGjWFKIzlllMZUQif/9Mquc13",
"VZLJIp31JmR2IWedas7KiVN/9f6W1/3WU0TMkjCJnGjSo5oXP2CAouCH//7FrPedRQTSabkFO9OypYBVyOqTeP/7WMQJgA4Ry3WsIFDR2zruPYWJ5CW4MHB25plEuf1kkwyyXxnUbsND2mt31be1pQxE1izbCFWpNGQz2TySJdnLR3kVpSL5E/X1dmZilLMyt6fqylIj",
"/3////t1b/9bqayXICe6kVUuQrv1luwIGi4WfoowprWCIwWimTSiEMXY8i5Llg6SZVAk1IMLjJ56AIeFhjvpU+3Niq5cdW5nKJ7oQMM9b0AOqdXRmCO5HAzMeV2ylod8jmRRZ7H/+jZDFyOGVmHZCFZe1zLRq/////RuT/+7clqF1QrLR2r87QbnaLVGDdn5Ar07FaUH",
"KUQAAFlON0WAhDO4BDiILGscvQ12OA1n9VXuZ8NM2BSREV0Y0wWZAIlHFjCFMGvgga3hf//7WMQbAA5JmWvnjFGBwDQtfYYVYbcoawUgA5kmR99y+eyIR12k/f9DJuWUiE0QworoGYey83////brpT/8/2mYUAhwQFx7C1seIwfnF//9myRDEtTAAAQUidQHJE8oSE8C",
"sgZvWSYQSsniL4bMsRg4fXY0+dp92IOlo0igORmQFqyCz5HSo1+r7lMsLiy3ezmepkYtRtcjuv9fijtQ7LMc/dFMOVjIXT/////36ev/P5LKYTK6DoiUEg0/fhwsW0LVuPfpCABKbaz1cIk8gGhBF5cmsesYSLeKceHtYfEjcWAZx74urMSxn2gIWZB5DPGOhYmlZ1+l",
"rCLgwjJGGoMGurEOSS71VM3+vZZYmqsQOpkPZFnVk/////9epd/f///7WMQvAA7R2WmnpK0BzblsMYSKGP3V6kGXvd5mf2caKiwwpyjhZBpMn/W7aajFOYAAIKkvyIve1gx2cx54zKGJRtzKOOr91UoEbf7dePCuCK3UkjL4lMPCEk2Qeb7eE8lIKgCiyEMbu1K0EkWH",
"MdKpua046nUybDf5E5jbsqzldwgfQEXFJ/////76o/b/+UvlqRJCM9FR99qdWZw7SxHUVgpIVTMwGikREe4qAgYJPR6DrSQqDVh3LvEdvV0JliPld5fOEiF4YiV5tMNpul1Mav9Tk1Oq1qf98ffzhVUZRWRHWqK7udCw6sXI7f/SyGGZ6KdmOdoRisdAVv////6eNFmr",
"VajG9wUPjmMil5cRgu8+gnCAxQIAAAEFxGFcXP/7WMQ/gA5tX23nmFMhzblsvYMKGXf1kQEVFndi0rZq2BwqsRt7uW21vY+BjaOEgST26i+ovDCaANsd7ztRVMYe3u/KgpUVg7MgOlFRDMSYd3Oz//WlUdjZhBwIYUcxSyIGHOrU////+/fqvZv/dvLakj2o+ZfKqvhR",
"CEQyZQk5QxAQmTI1B+QjHQkDmsnmQw+STl2Tj47EHrK+NuSHZ7Sw4w3oQhFnYYXFkRxfTQRp7x3OQzdrO/b+i1qlODIxzu7IjWVGZDS7//5rh1cpmHEKtxEkj//6p4JQdnOpbnDx6QWDAsIBcGhR7hqQSNFoUHCSIBAEbRCRUI38UrMQl51qPvg3zOnk+AO9uWVeYZ3I",
"GEAuyPhTJlkwU8oaaaDIa//7WMRRgA4w+WfnmFFBsp9seZMOGMjYz4Ys3WdSl+fLoYtqjsFEqR8Et1qOte5n////kZKjUqQCwwIpeCf//1RElBetvxbc4JlAEmdfNTQJ1QRnkQAANBUpW4BXSacORpTMMVtk2L4SC1z0i5TvaYUEAxZFNvliAVsICFGKkAXOnHqwMpXC",
"C6KVyp8d3+MklHRFMEbXpyGbgkQiiwxmac6orV//1c/spSIjdX//////+jru5f9/LOvdiEQE9rYP3xnTHR6yiEFCCAA6kW5t27HxHWlnmmRJRBSx/qV23NksQACbTURwRJNnmXt7BKLQi8XPfWrF/GsTOU7Kp1b6HODIUpxYsio6rOsyECGcrkd7/d79sGJOlFqR5odm",
"K7/////7WMRngI51n11spFFJ0TisfYSJqP//63rT2b2rkYqbKpksczoRXmu7syaiRt5mCDtQAAAIDiMTPoIunsYFWl4uI6ZEFHoSRH0eYJyzuL0lmukMVjLId7dNOvSpC2zN0pRUZqxlaLD7OU6Xuxw8JjDwP1eNMZSCqqajtl//9FILRZRMQOZqpo3//////0p9bf1X",
"U37lGz5VVarZtLi7MOPeuGCCVAEABH5iMpgy9E9QMvJmIPIo24u18w8n492YVwOoSU7WGWttolPwZfLnRKa/Jcso4fXzD5SSkzff9cktOOBNaXktx72c1Sy33X2//zVX1xVtbnHjomBUVP7f/t29SxR9Qx1lhdoZPveLCwCdHk1EEhQGEThQ2AAADIQiMv/7WMR5AA5x",
"yWPsJLCB1Z8sOZYhoKVprkeJ9jtK2VoduA7TrwrPcEol1pZgGNaDyGIoQFsjqjAZcq3MpRZMhnC6PZjUYzg0euH/8IlnLQVJ4N+Uk57vYhlvQlUEMh4f/26OSRzEBMenT/////N/ppWyo3/Y5XZebB/xwx8rXgchpIgcZdacb1IpkIlRPe3WUrjml4RdssX5TygAYi3G",
"PBx5GbUHQxgfFnELKoaIDkXCVE0NlJip4+JHDEz7SNZlJ9rTZxinrbf/+1kR0iDlQNEpbf///0/pZv5ae/f9TINsszFUpHZHREVtW5WUyIIi7f/qZylGYQAQmldYx5c8xB6TRGFoSHxboqLTdKZrkY/mT24czv9DmzvKW1bcxhYR7f/7WMSKAY6ZnV2MJFGJxTmsfYQV",
"+M4yn26cy0+V85yOftcWTmWyNuS9aoiCHDT+39fNhuJKFBI7+jf////r+i9VotLvf08dUiB94ZRzspDTP9OQ2ihBEQAAAABQBNnYkw1nwJml1CutOx1Os+qOE+WfGxgbGsQrMKJEoFLp9huKBUEBKJE4tSk2K3XGMa09UlnW+t9f+MWRc2Jq20yY0V+v6DECc1L///P7",
"DM4tNTJmFhoIyAr///q9vzhoJVpEYqyftTKFgXI/3/oVcHWZAABBlkz2QHJ2ikLa7VHvbEtxeAoxIa+15CLr63WzmKP+s9bceUsX456Plnz+UMpLOsWdvorhDHGVp8wN3RiQTACIdP//1bRDMEMd0d5n///////7WMScgA2Vj2nsGFFJ2p9rvZSN8F/uiq9WSV6GftMh",
"QRGbpeVmKwm1jsIzq7jKO7/zPpNplHgJJzAwAAAWt4S7F12IAgoy0wRpUqUQIgFRgNn6ukAck6ckuW2kZre+V/NUNL3XOrzdm5/N5VIrqU7MZy8aaUhy53uxKLSko+1v5GI32neJxAo4QmMNmVP////9P6nanpfm/c7mO6PoJqZTmOlWVULahHcwTkfiiqtJQ8NEQ8uq",
"KGDQAAAAUAMNx6KtJNvOnhDfysmBhxor+KBSLCXryS4f+H4wPyJANSuFakRDc7J6ciCMEo3EI0LRinKy0tQr6swR1xd+rbwO509aWTGBcpLhfQnHj7v+YqQPPMsmRDSKm9zPzrP6VgWWQf/7WMSwAA7By2WsMEnB/LlsfYYVOCoU7HcrK3/////v2VURqqiJ/pqiKh9N",
"UgkA0oGWsuYzMpAAK/+rGoOKUGB+NyICWHgc+aiygsWZ+x3OAadMn8IxHx4uc9TwbjT1I+79zOOZy+rRYZzjAZbISYHkpCmpLem624RatrssT277B0slRZ8UZZDtsvyXXJXHAVigfv7fiHW3VnZGEuIBEG2T////T+vy6WR7Hqn/1rN9JDsc7GhwWl6M5Rxw5L/3BAgH",
"BQ6VSECAAAAMAmo777LtOmfbMymAiULAMtZ69zSIpLbCCNNvcQmI657i3GXKwOe+MM3XngqRJUq2P/E5dbeSBBMFBRRChHNZgikZUYMadae/OiJyoAyYAphlsHyHfP/7WMS6gZJhyVessFGCHDkrcYSK2FHHvImxYsFgRLChzELnr0MZ9H0c02NhxhwKK6Ke3///9f0m",
"Ou+URVezNMIKfMeqKyTDyrFybucVUXmUWPl/MSlrIUd+/x5Bq1kiBJgS2xTo+ZbZWGKJ2jwe4wyHnCoq1x+SY9KORtmEjoXRlzovU+1aho9RJ+2ktTblPxGOzLx+wu7G7FuEuww3oscSSmgoua+ZaQUJM5+mRec1tpfFlYGYHkfjaM7ndyP0/q86qyEEijnZp3t////+",
"5m7Z0b6ICZN/u7muxd4VgbnRBlPR2UsplQ8WIf/oQpCSJkkQAFBAAAAx+gfeIHDSKwNZtxkoLdeKH2Y42ogvgvJHpbGWBQY8ViuzCAJ6k1P+///7WMSzAZR1yVONJPbCUbmqraYLEEM3L7lNMd9dlLAMonYXKq0bzR4yqZeZoFiDbSnLInVgwNLwUP2dYciqfkv6mE0Y",
"miu+H/tT/lICOdQ4YI2n///9P9P7s7sqUKZ7eurWGKiKsiikMKRFKpkCG5Xwigxr/9Sg8uW64AwFCHk0Pu8xk1nVAe2jjpkJFVX2+GHuqvhdAQmigGVLBQFCsZcwecicpgaD5S+VVpTOGrP0/2bht45Mae+fq3o5fiMY1B0qxuxm8/E/YiFu5P0KTdiGYzSZ1O0dLarW",
"KSV15ZUkcZjVLNzsxct9SX7/1MMId0EnEnO4dztR/////0/LnOkyLNFV8d08WkoJVdzspQcuDl5hLImZYcTIwaLkmKT/8P/7WMScgZJpzVVtJFiCrjlqcaEj0HlF1nGupsAwmAAAFhKxRadZkDKDxNJgKChoJB0BRhW5q8/2GS80MU+M1KpfJ6y8b2EpxdQXcCxUSAKD",
"Y+Awo0BzYidmIrzUmiR84nowStR1AQWQMtm4NS9XH+vmTPLFKVk3L1f//QxT1FilDFIQ60J/////v07/ba3bqhXMTtJEGJzF7K3SokYw4j//qkjQBz4jNvacKJEq1eDpWke/T73o9J6s5SJLvzD01YuIsWCsRHsdLiQasOg6VDYf2CM8iJ1FChpcXqs0xtuA6SG+S7MT",
"6ouCWsV/enfjHWp3tMspD8kQytd2xv//KRCqECnMUWcgs4p/////+37dfp/52bM9ZdnpnV8mtHZhkv/7WMSCgNDZyVmNJLUCEjirIZYKMOd/65+k2qpwCQU0IRAAL9cBRnetR8Uu09Dg0f3QkzpzONbGvIGiuJV/SZEi0ArSXaa0qlEmkt7h9eMq39/U8eGtkKInOhub",
"pQxXKw06DxEp43//+p4x3D4CMNIzmYy/////d50VEvrNW9u/f1dHY+k/6t9UVEQ7mCjO//cnWkMAYAAZdhuMc0WVG41qME2w5ikpr8emVRKANoewuWtKQpeHZFqhNBzJANW0RLCJALK44K6ivHphMMVYOiWumaMpNnL6tDhoW5O46zXJpNKX77n55STp1Wb2v///R32M",
"7xSEJ6f/////9PTRP/T3klRqOc6VsnpSsI4ccOKNgFYLAAAfU11/KvJOLnpBUf/7WMSCAA7VyWXsGLEB9TmrLZYKMFNMJ4XqfG3hOTVbTPHUVGFgKQ4yaX2MCCJikgFKj5UQlxlS5wZNqVtwdqqRG2YK4F0GgaE2VX/u9iMh3OoiDGrf//1stTsOD7oLhqO7uT////9v",
"6L5G3RT9l0muUiOxSCYbBcd/m/MKKokokFETiAC43KSvys0UFOLnhZ1u4kneeN/WnwTF6nMqrFYL0VBgUSl0JPKCSxAY3SNZhHO2d32hP5PJoK8kIpN6oIQ4Bbrj9/vZ0ZlnGBC3Vv//3SVzGUKEFoJYSGGQG6oxGfT////ns9iUOZKrfoTqiMilfoHcjV+dVad3BMKe",
"dVUJAXAAAgARONCCMXHh4JFUKWrvaqNqwwBl11kEUr3NQ//7WMSNgI9VmV+MpLFJ+7ksfYSKKbFKYn/+ZRffZQgpP2aclwuX/r3ctTndlAFVCoIEFFDqN6rmO8zwhFo/50ap86u9Co1SWajuquR51eSjdvn//+v3YnMVyUJOaiEmB72OocYIp79msCBIyVGFczCaoAAA",
"Aaji5YNs1aALkT4q7pmwsEahk//07FFTXJzQnvu0Hk0t0wLjvds0JSKhlg8gVQXa9EHwg5lGIPxe4gKjBEgUHibr1RVuxzuqD7F9SW/7qovSQkpX/dDzFLCiomqRihMWFDntMp638tupKtI6IY2/YrSrUljS17mQzXqRTnRhF6EwCLoAAABluq+ynVdTJBEXrChkZC2Q",
"84Y7Cex5xnNsw3mnDXCAfXx9dBBZ2P/7WMSWAA9ZxWXsME8KFDlstYYV4eSGUJ0iRCy93jRm+KrKrLxKlMeijn/ZiFQiuzUOr6pPZVb6MqlsVb26L+tzGP6d6uBigd73hBkZG+i59f/Mqc1G6G3Mreff8wCsIpCFkEkJ+Au005BCthRDmcsyeEMJOynlWdRzv36OYrsG",
"1Hjx5lT/dzx7BRi2ENoybhXBc5717EFHZz4aHm/BaxvR8yj5RT7yYqO0KGLrv2vk/RdCQb1/vTvpOXIuzwRlIKzqzsDVJafT93zxBX0PT6yyuy6fT6pMQYFStX//6DKRKtEpogpJPJquI6r/WyAQsHKnkMeZAiLYzwr0DDLOV2DwCjGIEoqEiw3ITQWlPItcTQYEMlki",
"h3yuvPdGQtefT//7WMSbgI7Rx2OnmFMJ/bjsNYYKYBcCEZaqqx1xXzKt/f9DPKrWoLbo3ydiMlyWyEYUT6///m6w5EejPVkCl7EOfIg2aifxg4QSZv///rOdyOMIEYN34GCHDYeCnrUvlWMp9RRJBx4xd03AIIgnLqfUch1ebwKKSqVlRczGqigdWqLQl/fk1L4tjLvs",
"ca2nryZ5quggyrdyYGLGQ5CKv///7oqyX2V0Izor5qsQmfroCoRv/v//zrdVVnervfSbO6PSymRm/UyCn///+nkNGa6tnyy1SCayiRABRS1a9fyqtsxyX35epQLHAhEhmlPAMAh6BHCgt14XZxq5gAmN6D/01/wpe6W1BD5ERNClYBGGSVu5grGMyo7v//9vVLMTK//7",
"WMSmAFCSF2+sIFGZ68GucYSKK/7LX1SXUm2Z6mFLE52cDsIvmstRQNU40eoPRNeCrv9bx3ULAyVS1QMuNAdAwNQYMQqJCAAARS48Vw85iAyhBd1RmMCMZvA15s047a/3tjGUqk0a/hAlPtnd/EM3uGb4nPfrROIlAiaIbkPt2HIJB0JLZdd77VoTWr///t56dKKx/u1U",
"ZDqauzqCQNB1o/bt7u14WGl3HgTUtbLvyDKmjn/96rUDMlFESoBNu8ADGKgoBwkkQBI0B4OJ8RkIEwqSOYlOCS/ayykvNbrShXmm1pa8lv8l7MSvDfkevZhQ6qx/67wuw00SJZ/8RZ40SJiqQmFCobJFiqjxok8X//0opHS4cOkCeJ+hQDDmgP/7WMSrgA81N22sDFMR",
"zyYsfYMKKNftAJpuA/2WA+YU1246l0jorKPdXOWm1POVYkGj7wWHBgnZwevihTaggpQ+//KAoBHs19jWKX+XYx6lBQMCUmNfLtW7H0qX/FJv/IqpRjq5Q9VjFzUpAJUP7Jp/9E1s3/qUSIjKViITCXOt4oDYs/YS/XUAAgEAltSFzxIP4MAtEmXldC9NFnD7AQEJUriE",
"QgePFUIAppDbaEy02NLrLaISjy5iSXArtzSM5SOYBLGqUvpb/ZbAxKtZEiFisVTaaUFJUlS4JQ6fJi1gy188S3e7bnVXCoDcDRUisJSRK0rHPaAVmQlQ9FV+mIrGQSGWGrxfjD0EKoZqIxkfZRLIcBEKZkUAWa1EBnGzD//7WMS6AAz0pWvsMMFBzzEs6PGKejWkTzhy",
"D0boO7n6kwSMXKbtFJKrKFWsS1G1Bi5JMmM1XZqJRio8NgFiSoBeFCASDCTFYROijjbCAGakSCdRUkyoQuvs8jtf2TGk77h+1KosFo1ppNOObBpvyesTXqoQHRg/IqCEfxOPlDUSUVq9xvSaNp+WIvzHyfkVqOmoIkTTfsf/65SJ/q0b+anDulyy4ItHBlCgI/GNGkQZ",
"JoC7hp1oiuQ+4wJTYGUOtMV9/UGAEojeuwUEyWBQ85Y0ch6vuAAIEAglS8Mk4RZK1DDqcH7CVJhzoeJwTc8mE5sAgckrAQmgeRs1jDLi3dtkpVWklp6+1k0U1Jt0f9pzb1lM3bppjUDHh8YTSkoFiP/7WMTRgk5wqU0nmE+BypWogZeliDmkTQj3ueEE0WIrpbILNIIK",
"WfebOIWnShNZlPkx15oP9580C4bcGVABL4ALiC++bgAAsRAI8hBrpStsQsKnOo6oqGCTyRq5hPtzq05SSF1U1R9EpKHorA2Sjc4NjccUxs+3aWm0a+5ySDlsgK2/96Nc0fV5ZR9ZGhGxgnTzG849VMFQRMtytkrxfr35mqyYZp+OaOIOpcwMJODym0YVdEs2/gSoU9Vq",
"7nUvYhR+ncT13XIRTDTnLbvSgIyIwsAmqNrjEWuw9cVYhLlchJQhLgrUAnAHsRkZph7H1a/+m58kuq+LL1sndMjnkB3Vp73pXt2rvbtQQZ3MIohg+6oGLBdQkQq/nmcOz75rt//7WMTjgA4Yq1mnsMGh7BPpaYeYMJS/2EgOsu0KkyojQLYMuLera6R0mmGgSeLvPWgr",
"IMS26rR13exb6gAAY6By/5Emz4v+3yHF2nqnC0Dxu0OXgaBw2oNs7L8uQ7au5x1G60BXCVMUxJEMjGB8flZYPZGwODcrE/EIxLruImX0LykoOFy1SnzloCbP5phl7TAUYWg5LF3+dN1ikkttj4V2gzvLneO7lRMNDf9iltn9TJQssiaaTbSGGjg0BRA0IGzgmKTR1s8P",
"frQnZG47eZFrCDVJx+/yxmDLuGgWwrsV0zuH0JjTE13ji6OovQ/0NM8brJpl4asYZJnZ098w19+YgTKoihcleNmRtK1SZUsm2kyWn8ShBU2eaJ5H5xnjJ//7WMTzApEc3T5MsNFB4Z6oXYYNsBqOwWydKnqflQ2d3vQwmlgLybRoUp9L+fQmpw5szDBmEi6m3pU5fmWv",
"etznp5JY+2dlJb6u7xsAAkpwma09+YAbm5UEx5aTA1yT8KLyC+SYUgWDJK8Tlrh8y44VVx0eq1cMDbbsR63H358ET+APRZ7PsAuT5pg6uUO1iyHEiT3Hpwj6SkRzMxjGEnREFQ0Ss0A+60XQeeICCjQNkBYVEAbMDWjXPD4rUKC6xdmmRayK5zueisHkLJC1NyVgIGAq",
"vTw1FYen6GOX1/JpwxgQCLxugyCbAOJhRE2AIOpQSc8PSfwQTJRWNGJjVBYe+jbKD1h0RoJUyR2C9JILPBlSu3oMGoDk1mzIuyXJtf/7WMT3g9NtGThMsNLB/h9ngZSOoMTCtEYqQGC73EBrA+UtDx21GEM4AyZ0WKLSPJMeuquH49FXqegU/tUQAAAAAAABOCRbpRd0",
"H9uQLArrueMAQVDqjxSW32MlE4AqeFMEooc4niQqs1wujzoFrhLdLNL1ECNCBwK64oKcXhUgqS5GtBpExqhoORLBRmSDmA+S7tleTRsrWcI/X7BA3FKt2k7WLKMQoYjkICv55ltZAxuV/6ac3/7e78z2P92luXw5/0fpMAAQALqbU7ixN1rUrfJGdlyCdTqBCEkPKXw/",
"626K3yUM1s1ZmG1SwBSpAqZohfkkJ64pRgwOLQI/ANLRcuV+HJKmtIaQMqccovFP/lkDCpOwvl7hf8Pslr52Af/7WMTvgNCM1UBsMG1B3JioYYMN2FSXPRElgVBYoWsQFQUOGjaaRADZBgWD0WDpwk80rQQGww9TWVNnq0gqq5kopz1L6a21KgQCAAAB0I1pI5vxGcnd",
"XqSDTVLoTcJHbsaftuUUoa8EQQ0Br0P0UPBVLbcSGcFRLD0Zg61zjl16w8ZgcYhpA0xBDf5BNdMIDNcIAMQ9bc3+1Al5Xh0NQT/nCZGWo8/Kn+bzZSPO/OHeMMHxhXcEi8UcCTigwEB4kGhQtOisUKuuiC1OVGiGlk6LCKwbFfroAQCnEm4BicLg+WOxBzstmYPZeZD0",
"XANhPVmUYclk7dgHvArUMGq3icJDUBxgERGJwjaoYfS7v9mUdx3RhYWGsVEieQc2AQogc//7WMT3AJEUw0GspG8KMhtnpZSaUAfEkSEUQqHSU8pTnhcQGC8vAZ9kZSEVkizFoJtiN7VJIIvFyyopZC680szZue68fTK0VSABQQBTalHi0kE0j+YxyDn2dV/P3DA0EIpo",
"CQmYhbKZlAgLnHqNgwu8N6DbE6HFnBoHLK9sHuRaw7DO3fkQQCNAha7uPsT/TdkIj8FCW5m/D8y4Z/MmpUWZdrEk9NMxa1VreRBYWx8UVnfY9GqvWM06+r9ZAACjYyxIlQSo/2M5jEBCOh9rb4KJtQltItEWQDQGDB5EJRkUihCCqHikkCokA0KxKCqxpqU88oyXJhzm",
"bSlT59j13xwFlNdwnQE2ambMoqi/6+sL0NhT1xIKqmbrmIMrqRJwaf/7WMTxgJHhKT0sMHLB7JZoHYYNmIKPaLMMH3CxIUMABso0uTbpUihrc4JGKFbAxrL6kBEXvFkAV2loUzEAa0oZdhtCFRWMAnXH9W0PhqMscfeOSiK0coCAYbdWjPSqdBidgevCewFVUlOYhapw",
"dz83s9AtbSnbCq0rnVjZezJo5GmeZgKTdrQXQQkD0GYhOoNyghRNMedfhCx67BMOLXR0DgQwz5U88jlcsn6UTe0IN7mGNjI3aAyxiRLFcY7aD1Wf97v1eTXe6k+TvPr5evnn6v3DT1jy4z6QC4x53YBbg9MdgKWwUr8YLC66qZOaI4BceCyTRWcmSzlqgsm5YQq04rSu",
"q8jyGxpbTCJ5ZNnOs/eqFasceZb8vvNXgs9xEv/7WMTxgg51EUdMJG0CGJyn5PSN6AkZzO8+zoVnVWarqzHe9jQdV4xM3s79zaKlVElQYW21k6qZvWl/MhkOKu9neyOqv7WdH3BlgwTfVLLcDabBg4sweRXRVFEBAAg2TYnSXSJsM5/Rwl48gVQxkMBlkYOgGEMB14lN",
"giS0dHyyEMaK1OCISDXaFa25Kw8Fatyql4sijjvbqmd/rFhVQwOCdjz0F1pQJSTgXOA0HZEqWuEp2ddQlkaIizyQikXimvzyXkhdCqv1T2SPffM0NAFpL+QehilbYdJoRgycVK/LwvyCInh63LbMmuuS/iJydT9W31XbE12wlgSm0rJcERLFZsKma8opAGA0+NIpompa",
"hOAkTNLIpfCJFsZXhE2Sof/7WMT6A5RRVTYssHMKMTWnzYYJuO1IMKWCqFEzJqUoUBEkwMSGQUFE6qWzMezcUoefGDGql0KJUmomBVxLlniVNs84tIiXEvh0l9n3z0O6lQABaQJJKUUBRq8AJFQ8wsO5Fd0iW8RYzI+p8qdnn1uhrEIaI6gazsRCWwNFj2CuJXQ6MBof",
"e1YSPCYCuh1sShpR6Wf/4iBq8fEUqdg0BodErus7yx1wzKTBqg6Shg3cuUZipm4BT8VxNJAMfQsYO1xw26KPsbaw57iuk+7eqDJGqosMcd7IGluqaI0MsnozEonAjLmAtlfiBoZlEiEUJgdHMYE5LE0+TQmGonlk6fMTpOwhNuLmXFzLHW922+tOkJ9a1GtgHAQqHrHJ",
"tln/sv/7WMToAg54mzzHpMzCMiWkhYSOmMdBQSD4SNAyKmmAIJPhISAVAVFU4FIu9nFmICojULVCxEZxUzFhUy7FiRoGRYPGgqz/VepMQU1FMy4xMDCqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7WMTtAgqg",
"FQ9BhMBytZ7VBZYPEKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqTEFNRTMuMTAwqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7WMR6A8AAAaQAAAAgAAA0gAAA",
"BKqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqTEFNRTMuMTAwqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqv/7WMR6A8AAAaQAAAAgAAA0gAAABKqqqqqqqqqqqqqq",
"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqq",
"qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqg==",
})), 1.5)
		local closeSound = openSound -- bật và tắt cùng tiếng "hi"
		local function pop()
			local float = Lib.Float
			if not float then return end
			local s = float:FindFirstChild("Bounce") or make("UIScale", { Name = "Bounce" }, float)
			s.Scale = 0.75
			tween(s, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			local ring = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, float)
			make("UICorner", { CornerRadius = UDim.new(0, 20) }, ring)
			local stroke = make("UIStroke", { Color = opened and GOLD or LINE, Thickness = 4 }, ring)
			tween(ring, 0.45, { Size = UDim2.fromScale(1.9, 1.9) })
			tween(stroke, 0.45, { Transparency = 1 })
			task.delay(0.5, function() ring:Destroy() end)
		end
		function Lib.Toggle()
			opened = not opened
			local v = camera.ViewportSize
			local base = math.min(1, (v.X - 20) / 560, (v.Y - 20) / 360)
			task.spawn(function()
				pcall(function()
					local SoundService = game:GetService("SoundService")
					-- thử phát "hi", chờ tối đa 1 giây cho file nạp xong
					openSound.TimePosition = 0
					openSound:Play()
					local t = os.clock()
					while not openSound.IsLoaded and os.clock() - t < 1 do task.wait(0.05) end
					if openSound.IsLoaded then return end
					openSound:Stop()
					SoundService:PlayLocalSound(backupSound)
					if not Lib.SoundWarned then
						Lib.SoundWarned = true
						local reason = not (getcustomasset or getsynasset) and "máy không có getcustomasset"
							or not writefile and "máy không có writefile"
							or openSound.SoundId:find("electronicping") and "không tạo được file tiếng"
							or "file tạo được nhưng Roblox không nạp"
						Lib:Notify({ Title = "Tiếng hi bị lỗi", Content = reason, Duration = 10 })
					end
				end)
			end)
			pop()
			if opened then
				window.Visible = true
				scale.Scale = base * 0.6
				tween(scale, 0.3, { Scale = base }, Enum.EasingStyle.Back)
			else
				local tw = tween(scale, 0.22, { Scale = base * 0.5 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
				tw.Completed:Connect(function()
					if not opened then window.Visible = false end
				end)
			end
		end
		mini.Activated:Connect(Lib.Toggle)
		close.Activated:Connect(function() Lib.Unloaded = true gui:Destroy() end)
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
				window.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
			end
		end)
		UIS.InputEnded:Connect(function(i) if isPress(i) then dragInput = nil end end)

		do
			local float = button(gui, "", UDim2.new(0, 12, 0.5, -36), UDim2.fromOffset(72, 72), rgb(24,24,34))
			float.BackgroundTransparency = 0
			float.UICorner.CornerRadius = UDim.new(0, 14)
			rainbowBorder(float, 4)
			Lib.Float = float
			-- ảnh nút nổi vẽ thẳng bằng UIGradient: không cần file hay getcustomasset
			local pixels = {
				"bfb7aac4c0b3dcdbced1cfc2c6c4b6dad8cddddad1dad7ced8d7cdd7d7cdd8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8ced8d8cedad8d0dbd8d1dbd8d1dbd8d1dddad3dddad3dddad3dcd9d2dddad3dddad3dedbd4dedbd4dedbd4dedbd4dfdcd5dad7d0c6c3bcdddad3e2dfd8e1ded7dfdcd5dddcd4dfe0d8d8d9d0bcbbb4eeede6e3e3dbe4e5dce5e4dee5e4dfe6e5e0e6e5e0e6e5e0e6e5e0e7e6e1e8e7e2e8e7e2e9e8e3eae9e4e9e8e3e6e5e0e6e5e0",
				"c1baacc5c1b4dcdccfd1cfc2c6c4b6dad8cddddad1dad7ced8d7cdd8d8ced8d8ced9d9cfd8d8ced8d8ced8d8ced8d8cdd8d8cdd8d8ced8d8cfd8d8ced8d8cfd8d8d0d9d8d1d9d8d1d9d8d1dad8d1dcdad3dddad3dddad3dcd9d2dcdad2dcdad3dddbd3dedbd4dedcd4dedbd4dfdcd5d9d6cec4c1bbe1ded7e2dfd8e1ded7dfdcd5dddcd4e1e0d8d7d6cebfbeb7efeee5e3e3dbe4e3dde5e4dee5e4dee6e5dfe6e5dfe6e5e0e6e5e0e7e7e1e8e7e2e8e7e2e9e8e3eae9e4e8e7e2e5e4dee4e4de",
				"c0b9abc6c2b5dbdcced1cfc3c6c5b7dad8cddcd9d0d9d6cdd8d7cdd7d7cdd7d7cdd7d7cdd7d7cdd7d7cdd7d7cdd6d6cbd6d6cad7d7cdd7d7ced7d7d0d8d7d2d9d8d3d7d9d3d6d9d2d6d8d2d7d8d2dad8d3dbd8d3dbd8d3dad9d2d9d9d1d9dad2dadad2dbdbd3dcdcd4dbdbd3dddcd2d9d7cdc3c0b7e3e0d7e2dfd8e0ddd6dfdcd7dedbd4e6e3dad4d1c9c2bfb8f0ede9e5e1dde6e2dfe4e3dde4e4dce5e5dde5e5dde6e6dee7e7dfe7e8dfe8e7e2e8e7e3e9e8e4e9e8e3e8e7e2e5e5dde3e4db",
				"c1b9acc6c2b5dddccfd0cec1c9c7bbdad8cddcd9d0d9d6cdd8d7cdd7d7cdd7d7cdd7d7cdd7d7cdd7d7cdd7d7cdd7d7ccd6d6cbd5d5cbd4d4cad5d5ced7d7d1d9d7d3d8d8d2d6d8d1d7d8d1d8d8d1dad9d2dbd8d2dbd8d2d9d8d1d9d9d1d9d9d1dadad2dbdbd3dbdbd3dbdbd3dddbd1d8d4cac4c1b8e3e0d7e2dfd8e0ddd6dfdcd7dedbd4e8e4dacdcec6c6c3bcefeee8e5e1dde6e2dfe4e2dee4e4dde5e4dee5e4dee5e5dee6e6dfe6e6dfe7e6e1e8e7e4e8e7e3e9e8e3e7e6e1e4e3dee2e3db",
				"c1baacc6c2b5ddded1ceccbfcdcbbfdad8cddcd9d0d9d6cdd8d7cdd7d7cdd7d7cdd7d7cdd7d7cdd6d6ccd4d4cad4d4caddddd3e4e4daedede4eaeae2e2e2dbd9d8d2d6d6ced7d7cfd8d8d0d8d8d0dbd9d1dbd8d1dbd8d1d8d7d0d7d8d0d8d8d0d9d9d1dadad2dbdbd3dadad2dcdad0d5d2c8c6c3bae4e1d8e1ded7e0ddd7dfdcd7dedbd3e9e6dcc7c4becbc8c1f0ede7e5e1dde6e2dfe4e2dee4e3dee5e4dfe5e4dfe5e4dfe5e4dfe6e5e0e6e5e2e7e6e4e7e6e4e8e7e3e6e5e0e3e2dde2e1dc",
				"c1b9acc6c2b5dedccfcdcbbec8c6b8dad8cddcd9d0d9d5ccd7d6ccd6d6ccd6d6ccd8d8ced4d4cae2e2d8f8f8ecfbfbf2e2e2dadeded5bfbfb7c1c1bae1e1d7f3f3e8f5f5eae5e3dad8d5cddad8cfdbd7cfd9d6cedbd8cfd9d8d0d8d8d0d8d8d0d8d8d0d9d9d1d9d9d1d9d9d1dbd9cfd4d1c7c8c5bce3e0d7e1ded7e0ddd7dedbd6dbd8d2e9e6dcc1beb7d2cfc9efece7e4e0dce5e1dee4e2dfe4e3dfe4e3dfe4e3dfe4e3dfe5e4e0e6e5e0e6e5e2e6e4e5e7e6e5e8e7e5e5e4e0e4e3dee1e0db",
				"c1b9acc5c1b4dbdbcecdcbbec8c6badad8cddcd9d0d9d5ccd7d6ccd6d6ccd7d7cdd5d5cbf4f4eaecece29595887c7c742f2d2915150c0f0f0727271d4a4a406e6f659a978ddedad1fef9f0e1dcd3d8d5ccd9d6ced9d7ced8d8d0d8d8d0d8d8d0d8d8d0d8d8d0d8d8d0d8d8d0dbd9cfd2cfc5c9c6bde2dfd7e1ded7dfdcd5dddad5dbd8d1e8e5dbbfbcb3d5d2cbeceae5e4e0dce5e1dee4e1dee3e2dee4e3dfe5e4e0e5e4e0e5e4e0e4e3dfe5e3e2e6e4e5e7e5e6e8e7e5e5e4e2e4e3dfdeddd9",
				"c0b9acc6c1b5dbdacccccabdcdcbbedad8cddcd9d0d9d5ccd8d7cdd7d7cdd5d5cbf8f8f0ccccc40909000000000d0d092f2e2c2d2c281b1a121311081313072224172c281e3d362e99928afaf7eeebe6dbd9d7cdd5d5cad7d7ced8d8d0d8d8d0d8d8d0d8d8d0d8d8d0d8d8d0deddcfcfcdc3c9c6bddedfd3e1ded7ddd9d3dcd9d4dcd9d2e7e5dabab7b0d8d6cfebe7e3e4e1dce5e1dee3e2dee3e2dee4e4e0e5e5e1e5e4e1e5e4e0e4e3dfe4e3e2e5e3e5e6e4e5e7e5e6e5e4e2e4e3e1dad9d5",
				"c0b9aac7c3b6dcdbcec7c8bcccc9bedbd8cddcd9d0d7d5cbd8d7cdd6d5cbebeadeecece00c0c00090b0038372a26251e4948457575702e2c2518191025261b4345365c554953483e221a125c584ef0ece0e7e6dcd4d4c9d8d8d0d8d8d0d8d8d0d8d8d0d8d8d0d8d8d1d8d8d0dedcd3cecbbecac7bfe1ded3e0ddd7dbd8d2dbd8d4dcd9d2e7e3dab8b5aedbd8d2e6e3dee4e1dce5e1dee5e2e0e5e3e1e4e3e0e4e2e0e5e3e1e5e4e2e5e4e2e4e3e3e4e3e3e6e4e5e7e5e6e4e3e2e5e4e1d8d7d3",
				"bfb9a9c7c2b6e0dcd2c6c4b8cdcabededdd1dadaced5d5c9d8d6ccdbd8cafffff64e4b3f0704002d2e1b2b291819170825261b6c6e68393e38070d080a0c051312043c362b6f6a5d514c41211c144c4a42fdf9f5e1dedad7d6d1d7d6d1d7d6d1d7d6d1d8d7d2d9d8d3d7d7d2dddbd0cec7bdcbc8c1e2dfd9dfddd8d9d8d3dad9d5dad7d2e6e1d9b8b3aededcd9e7e1dfe5e0dde6e1dfe6e0dfe7e2dfe6e2dfe5e1dee7e3e0e5e4e0e5e4e0e4e3e1e4e3e1e4e3e3e7e5e8e4e2e4e4e6e0d6d5cc",
				"c1bbaac8c3b6dedad0c4c3b7cdcbbfdeddd1dadaced5d5c9d6d3c7faf5eabcb5aa0000001a150a2520122925152723162c2b2132332b2b2c2a090d07181810221f14090200140901393127443d3319130a827c73fffffbd6d4cdd7d6d1d7d6d1d7d6d1d8d7d2d9d8d3d8d7d2dddbd3c9c4bbd0cdc5e3e0d9dedcd7d8d7d3d9d8d4dad6d2e5e0d9b5b0ade4dfdbe6e1dee5e0dde6e1dfe6e0dfe7e2dfe6e2dfe5e1dee6e2dfe4e3dfe4e3dfe4e3e0e4e3e1e4e3e3e6e4e7e4e2e4e7e6e3d0d0c9",
				"c1bbacc8c4b7dfdad0c2c1b5ceccc0dbdacedadaced5d5c9d7d2c7fffdf54e433b020000261e141f180c231c10342d2234322636332b1b1c140f0c0817140d2b271f4a42364335280c0000382e244a4036130b00cdc4b9f2eee7d4d4cfd7d6d1d7d6d1d8d7d2d9d8d3d8d7d2dedbd4c5c0b7d1cec7e3e0d9dedbd6d8d7d2d8d7d3d9d6d1e5e0d9b4afaae8e3dee5e0dde5e0dde6e1dfe6e0dfe7e2dfe6e2dfe5e1dee5e1dee3e2dee3e2dee4e3e0e4e3e1e4e3e3e6e4e7e3e1e3e9e8e5ccccc5",
				"c0baaccac5b9dedacfc2c1b4cfcdc1dbdaced9d9cdd3d4c7f0eae0dbd0c7020000190f071f160c170e08241b12231d13252216322e24272218130d04211c152b2623352c2462534a3f322a130a00594e44282015473c30fffff8d5d8d3d7d6d1d7d6d1d7d6d1d8d7d2d7d6d1dddad2c2bcb2d2cfc8e2dfd9dddad5d8d7d3d8d8d4dad6d1e3ddd7b2ada9eae5e2e4dfdce4e0dce6e0dfe6e1dfe6e1dee5e1dee5e1dee5e1dee3e2dee3e2dee4e3e0e4e3e1e5e3e4e5e3e6e4e2e4e8e7e3cac9c1",
				"c0baaccac5b9dcd8cfc2c1b4d0cec2dbdacedbdbcfd2d2c6fffef3665d530000001a130a171008140c0419110a1a150a201c0f251e11251c0e362e245049434e4b4a544b4c594d49514640342a23231a124740370d0500b0ada4fbfaf7d4d3ced8d7d2d7d6d1d7d6d1d7d6d1dbd9d1c1bab1d3d1c9dfdcd5dddad5d8d7d3d8d8d4dad7d2ddd7ceb2ada9ece7e5e3dedbe4e0dce6e0dfe6e1dfe6e1dee5e1dee5e1dee5e1dee3e2dee3e2dee4e3e0e4e3e1e5e3e3e5e3e6e4e2e4e6e6e3cac9c1",
				"c0baaecac6baddd8cfc1bfb3d0cfc3dfded2d8d8cce3e4d7e4e3d6070500070400141007100b030f0b04100b06140f06201a0c201809362b1d5346396f625a76716d847978685a5b584e4b5a534d15110b312c2518150b484740efeeebdedbd8d6d5d0d8d7d2d7d6d1d7d7d1dad4cdc1bbb1d5d2cbdfdcd5dcdad5d7d6d2d7d6d2dad7d2d6d1cbb3aeaaf0e9e5e3dedbe4dfdce6e0dfe6e1dfe6e1dee5e1dee5e1dee5e1dee3e2dee3e2dee3e2dfe3e2e0e4e2e2e5e2e6e4e2e4e5e3e1cac9c0",
				"c0baadcbc6bbdcd8cec1beb2d2d0c3e0ded2d5d4c9f7f7ea9996890000001612070f0b030b07000b08020d0a040a0a011610001e150646392c3b332c27221e2824232d28293b3738363335302d2d484442302d27252219171710b3b4adedebe7d4d4ced6d6d1d7d6d1d8d6d0d5d3cbbebab1d5d3cbdedbd5dcdad5d7d6d2d7d7d3dbd8d3d3cec8b4b0abf0ebe8e3dedbe4dfdce6e0dfe6e1dfe5e1dee5e1dee5e1dee5e2dee3e2dee3e2dee3e2dfe3e1e1e3e1e3e5e3e6e4e2e3e3e2dcc9c8c2",
				"c1bba9cdc8bbdcd8ccc0bcb0d3cfc4ddd9cfd9d5ccfffff7574d44000000150d050d06000c06000c07010b06000d0a05150e0621180738352c20292a1b272f272830111718343f4123292f02071027282a2e2c28302b1b17160595988be9ece3d3d5d0d5d7d2d7d7d2d9d4cfd5d2cabbbcb1d4d4cbe2ded7dbdad5d8d7d2d8d7d3e0ded9d1cec7b7b4b0f1eee9e2dedbe4e0dde6e2e0e4e2dfe3e2dee3e2dee3e2dee3e2dee3e2dee3e2dee3e1e1e3e1e4e4e2e5e6e4e5e4e2e2dedddbc8c7c5",
				"c4bdaccfcabedcd8ccc0bcb0d3cfc4ddd9cfe3e0d7f4f0e7171005040000110a030c05000b06000a05000906010d0905130c00261d11403c3221292a2228312b29351c2123000102171f25192028262c322326243a3427241e11525046f2f4ebd3d5d0d5d7d2d8d7d2dbd6d1d5d2cababbb1d6d6cddfe2d7dad9d4d7d6d1d8d7d3e2e0dad0ccc5bcb9b4f1efe9e3dfdce4e0dde5e1dfe4e2dfe3e2dee3e2dee3e2dee2e1dde2e1dde2e1dde4e2e2e4e2e5e5e3e6e4e2e4e5e3e3dcdbd9cecdcc",
				"c5bfb1d0ccbfdcd8ccc0bcb0d4d0c5dedad0f6f2eabfbcb20000001206000c05000b06010a05000704000906010c08040902003226184b473e1c23292127322728322022261c22241a2127050f1721262b272727241f1b3d372d201b11d7d8cfe3e4e0d4d5d0d8d8d3dbd9d2d3d2c9babbb0d8d8cfdfdfd7dddcd7d9d8d3dad9d5e3e1ddcdcac0c0bdb7f1eeeae4e0dde5e1dee4e0dee3e1dfe3e2dee3e2dee3e2dee3e2dee4e3dfe6e5e0e6e4e4e6e4e7e5e3e6e4e2e3e5e3e4dad9d7d1d0cd",
				"c5bfaed2cdc0dcd8cdc2beb2d6d2c7ddd9cffffff7817d74000000110b050b05000b06010804000705000706010b0806110600241a0d2b272122262b212632272833201e1f19181b1a2428081017181d2147444311090430261b2b241bbbbab3eeeeead5d6d1d9dad5dcdad4d5d4cbbbbcb0dadad5e2e1dadddcd7dbdad6dbdad6e6e4e0c5c1bac5c2bdf2efeae4e0dde5e1dee4e0dee3e1dfe3e2dee3e2dee3e2dee4e3dfe4e3dfe5e5e0e6e4e4e6e4e7e8e6e9e4e2e4e4e3e3d7d6d4d3d2d0",
				"c7bdafd4cfc3dbd7cbc5c1b4d8d4c9e2ded4fffffa5753490000000e09040b06000906010704000605010605010a07050e0602261c1047423b1f262c2227341316244f46498b837f0a0c10212a2d191e208f8b8844343015080021180fa5a09af7f5f2d6d7d3dbdbd6dedbd5d5d4cbbdbdb3dfdfd6e2e1dadeddd8dddcd7dbdad6e8e6e1c1bdb6cbc8c3f1eee8e4e0dde5e1dee5e1dfe4e2dfe3e2dee3e2dee3e2dee4e3dfe4e3dfe5e4e0e6e4e4e6e4e7e8e6e9e4e2e4e8e7e7d3d2d0d6d5d3",
				"c9c0b1d6d2c5ddd9cdc5c0b5dad6cbe9e5d9fffbf2322e240000000b0602090601080600050400060502060604090605160a0735271f28221b1f262b222738181829382828d5c3b8827e7d0002030e1312b6ada99d8b800a00000300009b938dfffcf9dad9d5dcddd8dedcd6d3d2c9c3c3b8e1e1d9e1e1dadfded9dddcd8dcdbd7ece8e3bdb9b1d3d0cbeeebe6e5e1dee6e1dfe6e1dfe4e2dfe3e2dee3e2dee3e2dee3e2dee3e2dee4e3dfe5e3e3e5e3e6e7e5e8e4e2e3e9e7e7cececbd8d7d5",
				"cac1b4d7d4c7dddacec6c2b7dbd7cceeeae0f2efe61c180c000000090502080601080500060400060502060604070706160f095246404a44411d212821273126293c12040556433ae7ded9706b64000000baafa7d9c7be35231c000000817a75fffffedddcd8deddd8dfdedbd3d2c9c5c5bae4e5dbe2e2dbdfded9deddd7dcdbd6eceae4b8b6afd6d4cfeceae5e6e2dfe6e2dfe6e3e0e5e2dfe4e2dee3e2dee3e2dee3e2dee2e1dee4e3e0e4e2e3e4e2e5e6e4e7e3e1e2e7e6e7cbcac7d9d8d6",
				"cac3b9d8d9cfd9d7cbc8c6badad8ccf4f0e5dfd9cf0c05000000000804020905020905020905020805020906020d0300150b055950496d6764201c1b2025291f2b350e1620020004817570f6e3d33c27158d7d73e0d6d252474400000055514cffffffdddcdadeddd9e4e2dbd3d2c8c6c7bce5e5dee3e2dde0dfdadeded6ddddd2edede2b3b3acd8d7d2ebeae4e4e3dfe4e3dfe4e3e0e5e2dfe6e1dee5e1dee5e1e0e5e1e0e3e1e2e4e2e3e4e2e4e4e2e5e6e4e6e2e0e1e7e5e8c8c7c3dcdbd9",
				"cdc6bcd9dbd1d7d7cac7c5b9dbd8ccf9f5eaccc7bc0500000100000804010804010804010905020905020905020d040320130b554b41605a5117130e25272522282f182028070a12201b159687799a867688756ed5c7c442362e0d040049453fffffffdddcdadeddd9e4e2dcd2d1c3c9cabfe5e5dde3e2dde0dfdadeded6ddddd2ecebe0afb1a9dbdbd5e6e5e0e4e3dfe3e3dee3e2dfe4e1dfe6e1dee5e1dee5e1e0e4e0dfe3e1e2e3e1e2e3e1e4e3e1e4e5e3e6e2e0e1e7e4e4c5c4c2e1e0de",
				"cecac0d8d7d0d7d6c9c6c3b8dad8ccfaf7ecc5c0b40600000000000703010703010804010905020804020905020605010803005b5446837c70211c10010000090b0522272a262b330f0c08665b50b6a796d3c3b5998681180b022c241a534e47fffffddeddd9deddd8e4e2dbcdccc1cdcdc1e5e5dde2e1dce0dfd9deded6ddddd2ebeadfaeaca6e5e3dee6e4dfe5e2dfe4e1dee2e0dde4e0dee5e0dde4e0dde4e0dfe3dfdee2e0e1e2e0e1e2e0e3e2e0e3e4e2e5e1dfe0e4e2e4c1c0bee2e1df",
				"cdcabcd8dbd2d6d5c9c6c4b8d9d7cbfbf8edaca79b000000050000070301070300080401080401070301090502080602000000423d31b2aa9dc0b8aaa0978b4b483b050508000005030100382e22897c6ce2d0c22d1a0e12040022190f635e56fffffcdcdbd6deddd7e3e1d9cccabfd1d2c7e4e4dce1e0dbdfded8deded5dcddd1e8e6ddaca8a2e9e6e1e5e2dee5e1dee5e1dee4e0dee5e0dee5e0dde4e0dde4e0dfe4e0dfe2e0e1e2e0e1e2e0e2e3e1e4e4e2e5e1dfe1e3e1e1c0bfbde3e2e0",
				"cdc6bcdcdbd2d6d4c8c6c4b8d9d7cbfffcf18b847a0000000c0701070301060200080401080401070300090502060502000000120d055f5647493d30afa594d4c9baada5a05f58530000005248367b6b5acab9ab685244050000120900736d64fdfef7dad9d4ddddd4e2e0d7cac8bcd2d2c7e4e4dce1e0dbddddd7ddddd5dcdcd1e4e3d9aba8a1ebe8e3e4e1dde5e1dee4e0dde4e0dee5e0dee5e0dde4e0dde4e0dfe4e0dfe2e0e1e2e0e1e2e0e2e3e1e4e3e1e4e1dfe1dddbdcc0c0bde4e3e1",
				"cdc9bfd7dad1d4d3c7c7c4b8dcdacefdf9ee7a746a0000000c070308040106020007020008040107030008050208080800000049433fcfc1b746372b1100003a2b1e89786cdbcabcdbcab7d1c3aea2927f9c8a7bffeedf746259000000908c84fafbf4d8d9d1dadad1dfded3c8c7b8d2d2c7e4e4dbdfded9dcdbd6dcdcd4dcdcd1e1dfd6aea8a3f0eae7e4e0dce5e0dde4dfdce4dedde4dfdde4dfdce3dfdce3dfdee3dfdee1dfe0e1dfe0e1dfe2e3e1e4e2e0e3e0dedfd9d7d8c1c1bee6e4e3",
				"cdc9bedbd9ced3d2c5c5c3b7e0dfd3f6f2e7726d620000000c08030704010402000503000704010604000805010606060000040000005b5247c1b0a59d8a824131292b18074f38278d7a68c3b19bd4c2aea69382b59e8efff2e430271c524c41e4e3dcd9dad4d9d8d0deddd1c5c3b7d2d2c8e5e4dde0ded9dbdad4dcdbd3dcdcd2dedad3b0a9a4f1ece8e4dfdbe5e0dde4dfdce3dedce3dddce3dedbe2dedbe2dedde2dedde1dedfe1dedfe1dfe1e3e1e4e1dfe2dfddded7d5d5c2c1bfe7e4e4",
				"ccc6b7dedcced2d0c3c6c3b7e5e0d4f2ecdf716a5f020000070701050601040500030400040500050601040400040403060606000000000000201b12736d649892859586766a56465a47366855459d87779f8a77a38773c1ae99efe2d0a4978ccbc2b9d8d2c9e1ddd4e2dfd2c6c2b9d6d1cbe7e3dce2ded6dedcd4dcd8d1dedcd4d8d4cdb0aba5f2ede8e2ddd9e4dfdce3dedbe3dddce3dedbe3dedae3dedae3dedbe3dedbe3dddde4dedee3dfdfe1dfe0dfdddedfddded5d3d4c5c3c4e4e2e3",
				"cecbbcdcdaccd2d0c3c8c3b8e3e0d4f0eadd5b5449060000040100050702040600030500030400040500040501080704040000000000756f652d251a0000001f16075d51428f7a6a8472606c5948695645876e5b9882709c8972c1b19affeee0ecdfd2dcd2c7d7d1c4d0ccbdcbc3b5c5b9aed5ccbfe5dacfdfd9d0dedad3dedcd5d4d0cab3afa7f1ede8e1ddd9e3dedbe2dedbe1dddbe2dddae2ded9e2dedae2dedae3dedce3dddde4dedee1dee0e0dedfdedcdddfddded3d1d2c6c4c5e6e4e5",
				"cfccbddeddcfd1cfc2c4c0b4e6e2d6dbd5c84a45360700000608000606010000000000000000000000000000000000000d04000e04007f75679386775144334c3e2a5747355e4d3d6d5c4a79625574614f74604d8971619d8974a38f77c4b19de7d3c2f8e8d7ded1c1bcb8a3b0a590b6a191d0c2b2e3d9cce4dcd1e1ddd4dfdcd5d0cdc6b4b1aaf0ede8e0ddd8e2dedbe1dddae0dcdae1dddbe1dedae1dddae1dddbe2dedde2dedee3dfe0e1dedfdfdddedddbdce2e0e1cccacbcac8c9e7e5e6",
				"ceccbde0ded0d0cec1c6c1b6e2dfd3cec8bc4f483b0e05000000000000000000000000000000000000000a0601261c114e423460544461513e786a597e6e5a86755f7c6c5b66564658473461503e71604d7866517d69598d7b659c886db19b85c8b39ee6d4bfded1bfb8b19eb6aa93c8b39ec0af9dd0c4b5e3ddd0e9e6dfe3e2decdcbc4bab5aef0ede7e0ddd8e2dedbe1dddae0dcdae0dcdae0dcd9e0dcdbe0dcdbe1dddee1dddee2dee0e1dde0dfdededcdadbe1dfe0c8c6c7cccacbe6e4e5",
				"cecbb9deddd0cfcdc0c5c1b5e2dfd1c0baae4a43370000002118127970647a70656f665a564d425c5449675c536d60536b5e4b6d60507467576f624e6758437b6f55a99a88c9b9aa90816e5b4a386654427a685484725e87776088765d9c816ab09b84c2b19bd4c9b4ece8d5f9f2ded7cbb6b2ab97e3dfcefaf7e9f3efe6fafdf0bbbbb3b7b6afedebe6dfddd9e0dedadfddd9dedddadedddbdedddbdedddbdedcdddfdddedfdddfe0dee1e0dde0e0dededbd9dae0dedfc4c2c3d1cfd0e4e2e3",
				"ceccbddfddcfccc9bcc5c1b5e5e0d49c968a3730241d160cc1b7a6c4b4a2a69a8aa294859b8d7c8a7b698b7d6d7f7163746556766856796e5d8b8370a39985b2aa96ac9f8daa9d8cd4c5b1bbad9a7a675561503c72604c82745f897a638f7861927b629c8a74948a76f1efdff6f8e7f4f7e3f8fcecf7fdebeaefdfeaefe1f2fae9dedfd6c7c9bee3e2d9dddcd7dddcd8ddddd8dedddadedddbdedddbdedddbdedcdddedcdddedcdfdfdde0dedcdededcdcdbd9dae1dfe0bebcbfd3d1d2e1dfe0",
				"cfcdbededccfc8c7bac5c1b5ddd9cc7f796c231b0f6f665abaac9da89382b2a28eae9d8bb0a08ea2907c8f7a6a8f82728e8373a39988a196859a8d7b958a77786e5b847967b5a89ac8bca8e2d3bfe3d2bfb7a692887764685b4771624e8978638b7a5f675742beb7a4f8fae9e5eedfe4ebded9e2d2dfe8d8eaf1e1ebf1e2e9efe0f6fbf0efeee7dcdcd7dcdcd7dddcd7dddbd8dfdddadedddbdedddcdedcdededcdddddbdededcdfdedcdfdddbdedddbdddad8d9e2e0dfbdbbbcd4d2d4e1dfe1",
				"cecbbfdadccdbfc3b6c9c8bbb9b8a77b74661b1305958d7d9d8f7c9e8e7da19181a29283a29484a093839f9185afa697b7b3a090877481746280705a94806ca69480b1a38fbbaf9bc0b3a0c8baa8cfc1b1dbccbcd9c8bac6b2a07a6857695a47605742aaa593ebe8d5d2d0bdcfd1bfe2e5d4f0f2e1e5e8d7e6e9d8ebeeddeff2e1ebeee3eceef0e5e6e1d0d4d0dddbd8e0dbdbdfdbdadddadcdcdadddcdadddcdadbdedcdddedcdddedcdddddbdddddbdfd9d7d9dddcdabdbcbbd5d3d7e0dde5",
				"ccc9bcd8d9ccbbbfb1c6c4b7a4a3917d76680d0500afa6959b8e7e9686768a7a6a9b8b7bac9d8da29484a19080918676a09685a89e8cb4a696bfb19dc4b19fc6b19abeac9bbead9cc5b4a3c4b3a3c1b1a1beae9eb9a998d3c2acd9c8b4756552b4ac97cdc6b39a9683e6e4cff2f3e1c4c8b7e4e7d5f2f6e4eaeddcebefddebefddecefe1eef0ebf3f5ede4e4dfdfdedadedad9dfdcdbdbd8dadbd9dcdbd9dadbd9dbdddbdcdddbdcdddbdcdcdadcdddbded9d7d8dbdad5b9b9b7d6d4d8e2dfea",
				"c8c5b9dadbccbabeb0c2c0b3b2afa1595144150d00a9a091968778a39383c5b5a5c9baaa968575786757847362a69787a79a8ab2a695bbb09eb9ac9bc2b2a0cdbaabcdb6a7ccb7a9cab7a9cbb8a9c5b3a2b8a897b1a290b9ad949d927faa9e8ac0b8a3a29b889c9883afac99eff1dfeef2e3d7d9c9e2e4d4dfe1d1e9ebdeeaecdbe6e8d8e6e8d9f4f8eaf9faefefede8dbd5d8ddd9dadcdadadcdadadcdadadbdad9dddbdcdddbdcdddbdcdcdadcdcdaddd8d6d7dad9d4b8b7b5d8d6dae0dde5",
				"c9c6b9d7d7c9bbbcaebdbbaeada99a453f311f1707b9afa2c3b8a9c4b3a4ad9d8d83726280705d867360a4937ea594839d8b7aa59889fcf4e2d3cab9b2a695b3a696c5b0a1d7c0b3d6c2b5d7c4b4c8baa5b09f8da1917cb2a68faba08c9f9681a39c87d1cab6cbc7b3b3af9cd2d1bfe7e9d9edeedbe1e2d1d6d7c6d4d5c4ebecdadbdbc8d1d1bce2e2d1ebe9ddf6f3eaebe7e6dbd5d9d5d3d0dad9d5d9d8d5dbdad7dbdadadbd9dadbd9dadad8dadbd9dcd9d7d8d5d4d2b7b6b4dcd6dee0dde5",
				"c8c5b9d7d8c9bbbcaeb5b3a7999487544e3f413928bcb3a69f938397897b9181718c7b697c69568e7965a48e76a18e7d988879d1c9b8faf7e5f3f5dfe3e0ced4cdbdc3b7a9b2a094c5b3a7d7c9b6d1c2afa5937f8d7b66958a72b6b09aaaa38e9c9680cec9b5d4d0bdbbb8a5cdcbbad6d6c4d9d8c6e9e7d5ededdcdddccae2e0cfcccab6cdcbb6d9d7c5dbd7c7e8e6dbf5f1e9f2eeeae7e6dfddddd6dad8d3dbdad7dbdad8dbd9dadbd9dad9d7dadad8dbd9d7d8d3d2d0b9b8b4dcdadee0dde5",
				"c9c6b9d3d4c7b9bbadaead9f8e8a7c5d5748807767a2998a887c6ba49686a291828b7a686b564487715ca78e758f7d6ab7ac9bdfdcc8d2dac4e8f3dde8eedbdedccde1dccfdad5c5b5af9db3ab98dbccbab4a48e79644e9c8f78c5c2aaada892a5a08cc6c1adcdc9b5c8c4b1c4c2afd8d4c0d1d1bdcccbb5e3e2cde6e5d1d0cfbbbdbaa6e0dbc8ede7d6f3f0def2f2e3f0f1e1eff2e3edefe2f3f3e9dcdcd4d8d7d3dad9d8dad8dadad8dbdad8dbd9d7dad9d7d8d0cfcdbab9b7dddbdfdedbe3",
				"c8c5b8d8d7caacada0b1afa17f7a6b7f7a6bc2b8a9ddd6c6b9ac9e9284769a8c7c8b7b6965513a75614aa1866a93826dd9cebecfcdb8cad4bbe2efd9e7efdfe8e9dde1e3d1e8ead7e0decbd6cfbbc5baa5d4c5ad917f699f917bc3c0a9b5b09abbb6a0cac5b1d4cfbcd9d1bed0cdb9cecdb9e0dec9c5c4afc2c0aee2e0ccbcbaa6a0998aa99f91afa998b8b2a1c0bbaac8c7b4d6d5bfdfdfd1e8e8dfdcdbd4d8d7d3d9d8d8dad8d9dad7dadad8dbd8d6dad9d7d8cdcccabbbbb8dedce2dddae2",
				"c7c6bbd9d6cab0aa9bb7b3a4706d5eb7b4a5dcdacbb9b5a6dfded0cdc8bd979282766e5a54472d45341a8a795aa69982d3c9b5c7bea9d4cbbad9d2c0eae7d8f7f6e4e5e8d2e4e5cee0dfc9e1ddc7f1ead5d3cab6b1a593aba28bc3bba5bab49ec1bba5d3cebae8e3d0ddd9c6dad6c3cdc8b5cdc8b5cec9b6d7d1becfc9b69d9785b1ab98a9a18faaa18fb2a693b2a996c5bdabcfc7b2d7d3c5dfe2d9dddcd7d9d8d6d9d7d8dad8d9dad8d7d8d7d7d6d6d9d6d6d7cacac8babab8dbdbdedbdae1",
				"c6c6bbd1cec2b3b09da19e8f827f70d1cebfd0cebfbcbaab969184e3ddd0f2eddcd2c9b7aea59351463241381fa49c85e3dbc8d2cdb9dad8c3cdccb8d1d2bee9ebd8f3f8e3ebedd7f2f1dde1e1cce1decaefe9d6dcd5c4cdc6b1c4bda6bdb7a1c0bba5c7c3afd5cfbbccc8b6c8c4b1c0bba8cbc6b3dcd6c3ded9c6a39e8b9a9582aba594b1aa98aea795b2ab9abbb4a3c4bdacccc5b4ccc9bbd3d3cad7d7d2d6d5d3d9d7d8dad8d9d9d7d7d8d7d7d6d6d8d9d9dac7c7c5bcbcbbdbdadfdad9e0",
				"cecfc4dbd8ccaeab9ba09d8ec6c3b5d9d6c7c8c5b6d3d0c1ada89a938b7cd6d0c1e6e3d6ece7d8e8e6d6b3b19fc1bda9e8e6d0dbdbc5dedfc9e2e7d2e0e2cde4e8d3f3f7e2eff4e0f1f6e2f3f6e1e7e6d5dbd9c6d2cebcc8c3adc7c1abbeb8a2bcb7a1bebaa5b7b6a1babaa7c0bca9c7c2afcfcab7ddd8c5c3beabaaa592a7a28fa39c8bb0a999bbb3a4b3ac9cb6af9fbab4a4bfb4a5bcbaabccccc3d7d6d1d7d6d4d8d6d7d9d7d8d8d6d6d7d7d7d4d4d7d9d9d9c1c1bebfc1bedad9ddd9d8df",
				"bdbdb3dad8cbb7b4a3b5b2a2c1beb1cfccbac2bfaed0cdbdc1bbab9e9484a39f8ec7c5b6dddbd0dbdccfcdd3c7d6d8c6e7e6d0e7ebd6eef1ddeef0dae7ebd5e1e8cedde1cddbdfccdbddcad8d9c7cccebed2d2c0cfcdbccbc7b1c0bba4bcb7a1bbb8a1c0bda8bbb9a5bbb9a6c1bdaac7c2afcec9b6c8c3b0b0ab98b8b3a0b7b29fb6b09fa29d8eaca697b7b0a2b5aea0b3ac9ebdb6a7b8b7a8cecec5d7d6d1d8d7d5d9d7d8d7d5d7d8d7d6d7d7d7d4d4d7d6d6d6bdbdb9c6c6c1dadaddd9d8df",
				"57564c969486bcb8a5b9b6a5b2af9fcac7b5afac9bcecebdbdb7a7a49d8d7f7b6ca29f90b9b6a8d9d9cae5e6dad0cfbfc1c0adc3c4aecdccb8d5d4bfd4d3bed3d3bdd3d3bed2d2bfceccbad3d3bfd4d4c0d4d3c0cccbb8c6c2acb9b09ab9b49eb7b59eb8b7a2bdbca8bbbaa6c1bdaac7c2afd2cdbab2ad9ab7b29cb9b4a2bbb6a3c4bfafc8c2b6bab4a6bbb5a7b9b0a5b0aa9cb7b0a2cbc9bbd0d0c7d5d4cfd6d5d3d6d4d5d9d7d9d8d6d5d7d7d7d2d2d5d5d5d5b8b8b5c7c7c5d7daddd9d8df",
				"35372c7c7a6bc3c0abb6b4a1cbc8b5b8b5a3979482c7c5b0c1bdaeaca595928c7c8a8474a8a291a5a18fc3c0aee6e3d1e5e3d3cecab8c6c4afd0ceb9ccc5b3c8c2abd3cfbad7d3bfdcd4c0dbd9c4d7d5bfd0d1bcceccb8c9c5adb1b19ab5b39cb1af99b3b29dbdbda8bcbfaac1beabccc4b1c1bca9bab5a2bcb7a4beb8a5c1bba8c3bfafc4c1b2c8c4b5ceccbdcac7b8c9c6b7d6d4c2d6d4c3cdcdc4e2e1dfecebe9e1dfe1d7d5d7d8d6d5d2d2d3d4d4d9d2d2d7b8b8b4c8c9c7d6d5d9d7d6dd",
				"888780aca99ab8b5a1bbb7a4cdc9b6b7b4a19b9784bebaa4c9c4b4b3ae9da39d8c87806e9b9481a69f8c978f7bada794c6c0b0d9d3c2ddd8c5dcd6c3d8d0bacdc8b2d7d1bbe2d9c5d3cbb5c5c1abc3bfa9c0bba6bab29cb0ad94afad95b0ae97b3b19ab5b39ebdbca8c0c2adc3c0acc6c1aebab6a3bfbaa7c0bba8c1bdabc4c0aec6c3b2c4c2b3c8c5b6c9c6b7d0cdbfdad7c7d4d1c3cfcdc1e0dfd5d9d8d4b1b0addcdbdbf2f0f3dbdad7dddddbdfdee1e9e9e6babab8cccccad6d5d9d4d3da",
				"bcb7abb5b2a2bbb8a5c0bba8ccc8b4b8b19f958e7bb5ad9cc9c3b1b7b4a1aaa592989380827b69a39988a197878f8675a39a89a8a18dafa995b7b29dbcbaa3bdbca4bebda6bebca8b2b09bb1b39eb0ae99b5b49fb3b19cb5b099b0aa94afaa94b5b09ab7b5a0bcbaa5c2c0adc4c1acc6c0acc5c2aec5c3afc6c5b1c5c4b2c3c3b0c5c5b3c6c4b5c6c4b6c9c7b9cfcdc0d5d3c6d1cfc2dadcd1c6cabd52534b5c5d565d5d57c9cac6e8e8e69b9b997f817ac6c7bfc7c9c2cacac9d9d5dcd3d2d9",
				"bab6aabab7a6bbb8a5c0bba8c3c1abbdb2a0989380aa9f8ec8c3b0b7b5a1b3ae9ba19c898983717c7563ada493968c7b99907fa29b88a49c89a6a18ba7a58ea9a78ea7a78db1ae99b1ae99b3b09ab3b09ab3b09baeab96aba58eaba58eaea993b5b09bbbb9a4bebca8bfbeaac1bda9c2bca8c1bdaac2bfadcccbb8cdccbacbcbbacccbbccbc9bacac8b9cbc9bcd0cec1d3d1c5d0cec2e4e4db84877d27281f6f706a5555506a6969e8e8e759595850504d464741b7b8b0d3d3d2d5d5d8d3d2d9",
				"bbb7abbbb8a8c2c2acbbb6a3bfbaa7bfb4a6a49d8b999280c1bca9bab7a4b7b29faba6939d988578715e837e6cb4ad9ba39c8d9f9885a099869e99839d98829e99819f9a83a49f89a49b85a8a38daba690aca791a9a48da8a38baea892aea993bab6a0c0bea9bfbca8bdbca8c5c1adc7c2aec6c2afc7c4b2d0cfbdd3d2c2d0d0c1cfcebfd0cdbfd0cfc1d3d1c4d0cec1d0cec3d0cec3dadad293948d5e5f5740413c454742babab7d5d5d57878786565657f7f7cafb0acd3d3d2d6d5d9d2d1d8",
				"c5c2b5cecbbabfbca9b5b09dc5c0adc0b9a7aba49298907ebab4a1bab6a3b4b19eb4b19e9f9c898d89766e6b5896907da49d8b9b9481a19a87a098839f98839b947d9690799e9983a29d879f9a849e9983a8a38da7a18ba5a089a49e86b5b09ac6c0acc0bea8b9b7a3bbbaa6c2bfabc6c1aec7c3b1c7c5b3cdccbbd2d0c2d2d2c4d1d0c2ceccbfcdcbbfd0cec2d2d0c4d1cdc4d0cdc4e1e1d8cbccc38d908a848580a7a7a5e4e4e4cacaccb0afb2c6c6c8cdcdcca6a6a2cececed9d5d8d2d1d7",
				"c9c6b9cecbbab3b19cbab5a2c5bfacbab3a1a9a290958c7aafa896b9b4a1b6b29fb2b09da9a79492917d7b7c6776705da49b8a9a9380948f7c9b927e9c917e9d937e9f9780a7a287b2ab95b4ae96b2ac95a9a38ca19b84a39d86aaa48dbfb6a4c0bca6b9b7a2bab9a4bdbda9c3c0aeccc7b6cdcbb9c9c7b7d1cfc0e6e3d5e2e1d7dddccfd6d4c8d1cfc3d0cec2cfccc2cdcac2d3d0c8dadbd4d5d5d1dbddd6d8d9d3d9d9d7d5d5d6c4c4c6bababec1c0c6bababca3a3a2d0d0cfd5d5d8d2d1d7",
				"c8c4bbbfbcabb7b4a0bab6a3bcb6a4b9b2a0a8a18f8e8775a49d8bbcb9a6b5b19eb0ae9aadac989d9d898e907b7a746188806fa29c8999907d9b907c988c79978776938a72959075a39d84a9a38aaca58daca68ea09a82a19b83a49e8bc0bba5bcb7a1bbb9a3bcbaa5bcbca7c4c0aecfc8b9d8d4c6cfccbec7c6bcd4d2c5d4d4c7d2d2c5d2cfc4ceccc0ccc9c0cbc8bfccc9c2d6d3ccd4d4ced0d1cbd1d1cdcecfcccececfcfcfd1cacacdbfbec4bbbac1b9b8bca7a7a8d3d3d1d3d3d7d1d0d6",
				"c3c0b6b7b4a0b8b5a2bdb9a6b9b3a0bfb8a6a8a18f928978999381bdbaa6b3b09db4b19eabaa96a3a5909497828e8d7989806ea09a879c94819c927e9e927f9c8f7b9c937c9f9780a39b859f9780a69e87aba38ca1997fa29b84a49e87c1bca6bdb9a3bab8a3bab9a4bbbaa6c4c2afcfcab8d5d1c1d2cfbfd1cec1d6d3c6d2d1c5d1d0c3d0cfc2cccabecac7bdcdcac1d1cec7d6d3ccd3d2cdd0d1ccd0d0cbcfcfcdcecdcececdcfcfcdd1c5c4cac2c1c7c0c0c4b2b2b5d5d5d3d3d3d5d1d0d5",
				"bfbcabb6b3a0b7b4a1b9b4a1b8b3a0b6af9daca5939b93818c8876b2b09cb2af9cb1af9bacab97a5a691999b869597848d917f9998849b98849a95819b94809d947f9c947fa09883aca18fa39c87aaa38dada590a69f8aa29c85a09b86cac5afc3c0aab9b8a3bab9a5bcbba8c7c6b1d1d3bad4d1bed0cdbbd5d2c1d5d2c4cfc7bfcecbbccccdbccacbbcc8c8bccacac0cfcfc8d4d3cfd2d0ccd3d0ccd2cecbd2cecdd1cdcdcfccccd0cccdccc9cdd2d0d3c2c1c0b2b0acd9d8d3d5d3d3d1cfd3",
				"b8b5a4b4b19fbebba8b3ae9bb5b09db4ad9baaa3919e9684857f6caca895b1ad9ab0ad9aafae9aa7a7939c9d889697849b9b89a9a995a29f8ca19b889c9581998e79948d769d9781ada791aaa48eaaa48eaca690a7a28ba29b849d9880aea993c2bca6bfc0a9bcbaa5bcbba7c3c3aececcb7dbd7c5d4d2c1d6d3c4d9d3c5d6cfc7d3d2c5cacbbcc5c5b7c5c5b9c8c8bdcecec7d3d2cdd0cecad3cfccd2cecbd1cdccd1cdcdd1cdced0cccdccc9cccbc9d0bdbcbbb3b2acd7d7d2d3d1d1d0ced2",
				"b3b09fb8b5a3c4c1aeb3ae9bafaa97afa896a8a18f9c9482847d6ba09b88b6b19eadaa97aeab98a7a5919f9e899c9c89a6a693b5b2a0a9a693a7a18ea19b87a19a85a39c869f99839e9882a19b85a49e88a9a38da8a18c9b957ba29d86a49f899d9882aba893b2b09bb7b4a2bbb9a4c6c3afdddac7d9dac8ceccbdc9c8bbc6c6bac2c2b5bfbfb2b9b9adbebeb3b5b5aebdbeb7d0cfcad0cecad2cdcad1cdcad1cdcbd0cccbd2cecfd1cccdcbc8cbcdcbd0b7b5b5b4b4aed4d3ced1d0d0cfcdd1",
				"b2af9ebebba9c7c5b0b3ae9baba593aba492aaa7919d9584898070908877b7b29faca895aaa794a6a3909c9a86a8a694b0ae9db3b09db4b49daaa591a19c87a5a089afa993afa8939f9a8496907a9f9a84a5a08aaca791a59e87a79f89a7a18ca39d88a7a28eada995b6b3a0b9b7a3b6b29dc0bfacbdbbabbdbcb2b8b8acb2b5a9b8b8adbdbdb2c0c0b5c1c1b8bec1b9cacac3d2d1d0d1cecbd2cecbd1cdcacfcbc9cfcbcbd1cdced0cbcccbc8cbceccd0b5b3b3b6b5afd5d5cfd1cfcfcfcdd1",
				"aba897c6c3b1c9c6b3b4b09daaa592a79f8da9a290a69e8d958d7c837b6ab2ac98a9a491a8a390a09e8b999683b0ad98bab7a7b6b3a0b5b29fb0ab97a6a18da49f889e99839c9781a19c86a09b859d98829e9983a39e88a39c869f9782a39b86a49e89aba591b2ad99b8b4a1bdbaa6bbb8a6bcbaa9c1c0b1c4c5b8c5c7bbc4c7bccbccc3c3c3bbbebeb5c3c3bbcfd2c7d5d5cad0d1c9d1cecad2cecbd1cdcacfcbc9cfcbcacfcbcccecacbcac7cacdcbd1b2afb0bdbcb5d5d4cfd0cfcececcd1",
				"a9a695d1cebac5c2afb5b09da9a3909b9382a59e8c9f9786958c7b7d7464a29b88aba492a8a390958e7b97927fa9a594b1ab9cb9b4a2b9b5a1bebba6b5b29ea09e8795967f93947d9a98818f8d7899967f9e9b85a19e88a098829f9681a79f8aa09883b0a895b4ad9ab8b3a0bbb6a4c5c2b1b9b7a8bcbdafc4c6bac5c9bdc2c7bcc2c4bcbfbeb9c4c3bdd4d2ced1d0cacfcfc7cfcfc7d1cec9d2cecbd1cdcacecac9cecac9cecacccecacac8c5c9ceccd1afadabbebdb9d3d2ced0cecececcd0",
			}
			local picture = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1 }, float)
			for y, line in ipairs(pixels) do
				for part = 0, 3 do
					local keys = {}
					for i = 0, 15 do
						local at = (part * 16 + i) * 6 + 1
						keys[i + 1] = ColorSequenceKeypoint.new(i / 15, Color3.fromHex(string.sub(line, at, at + 5)))
					end
					local strip = make("Frame", { Position = UDim2.fromOffset(part * 16, y - 1),
						Size = UDim2.fromOffset(16, y < 64 and 2 or 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, picture)
					make("UIGradient", { Color = ColorSequence.new(keys) }, strip)
				end
			end
			local press, from, start, moved
			float.InputBegan:Connect(function(i)
				if isPress(i) then press, from, start, moved = i, i.Position, float.Position, false end
			end)
			UIS.InputChanged:Connect(function(i)
				if press and (i == press or i.UserInputType == Enum.UserInputType.MouseMovement) then
					local d = i.Position - from
					if d.Magnitude > 8 then moved = true end
					if moved then
						float.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
					end
				end
			end)
			UIS.InputEnded:Connect(function(i)
				if press and isPress(i) then
					press = nil
					if not moved then Lib.Toggle() end
				end
			end)
		end

		local side = scroller(window, UDim2.fromOffset(0, 44), UDim2.new(0, 136, 1, -44))
		local tabs = {}
		local function show(t)
			for _, x in ipairs(tabs) do
				x.page.Visible = x == t
				x.btn.BackgroundColor3 = x == t and WHITE or PINK
				x.btn.TextColor3 = x == t and DARK or WHITE
				x.btn.BackgroundTransparency = x == t and 0 or 0.55
			end
		end
		function Window:SelectTab(i) show(tabs[i]) end

		function Window:AddTab(o)
			local Tab, order = {}, 0
			local btn = button(side, "  " .. o.Title, UDim2.new(), UDim2.new(1, 0, 0, 36), PINK)
			btn.TextXAlignment = Enum.TextXAlignment.Left
			btn.LayoutOrder = #tabs + 1
			rainbowBorder(btn, 1.5)
			local page = scroller(window, UDim2.fromOffset(136, 44), UDim2.new(1, -136, 1, -44))
			page.Visible = false
			btn.BackgroundTransparency = 0.55
			label(page, o.Title, 18, UDim2.new(), UDim2.new(1, 0, 0, 26), true).LayoutOrder = 0
			local t = { btn = btn, page = page }
			table.insert(tabs, t)
			btn.Activated:Connect(function() show(t) end)

			local function row(title, desc)
				order = order + 1
				local h = desc and 56 or 40
				local f = round(make("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = CARD, BackgroundTransparency = 0.55, LayoutOrder = order }, page))
				rainbowBorder(f, 1.5)
				label(f, title or "", 12, UDim2.fromOffset(10, 0), UDim2.new(1, -160, 0, desc and 26 or 40))
				if desc then label(f, desc, 10, UDim2.fromOffset(10, 25), UDim2.new(1, -160, 0, 28)) end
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
					local f = round(make("Frame", { BackgroundColor3 = CARD, BackgroundTransparency = 0.55, LayoutOrder = i }, grid))
					rainbowBorder(f, 1.5)
					label(f, item[1], 10, UDim2.fromOffset(8, 7), UDim2.new(1, -12, 0, 14))
					local v = label(f, "--", 15, UDim2.fromOffset(8, 23), UDim2.new(1, -12, 0, 20), true)
					v.TextColor3, v.TextScaled = item[2], true
					make("UITextSizeConstraint", { MaxTextSize = 15, MinTextSize = 8 }, v)
					values[i] = v
				end
				if footer then
					order = order + 1
					label(page, footer, 10, UDim2.new(), UDim2.new(1, 0, 0, 16)).LayoutOrder = order
				end
				return values
			end
			function Tab:AddSection(name)
				order = order + 1
				label(page, "• " .. name, 11, UDim2.new(), UDim2.new(1, 0, 0, 20), true).LayoutOrder = order
			end
			function Tab:AddButton(o2)
				local b = button(row(o2.Title, o2.Description), "Run", UDim2.new(1, -66, 0, 7), UDim2.fromOffset(56, 26), WHITE)
				b.TextColor3 = DARK
				b.Activated:Connect(function() call(o2.Callback) end)
			end
			function Tab:AddToggle(_, o2)
				local c = control(o2, o2.Default and true or false)
				local f = row(o2.Title, o2.Description)
				-- vùng chạm lớn hơn công tắc cho dễ bấm
				local hit = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
					Position = UDim2.new(1, -58, 0, 3), Size = UDim2.fromOffset(52, 34) }, f)
				local track = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(40, 22), BorderSizePixel = 0 }, hit)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, track)
				local knob = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(16, 16),
					BackgroundColor3 = WHITE, BorderSizePixel = 0 }, track)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
				local TweenService = game:GetService("TweenService")
				local drawn = false
				function c:SetValue(v)
					self.Value = v and true or false
					local pos = self.Value and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
					local color = self.Value and GOLD or rgb(45, 45, 52)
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
				local num = label(f, "", 12, UDim2.new(1, -44, 0, 7), UDim2.fromOffset(38, 26), true)
				num.TextXAlignment = Enum.TextXAlignment.Center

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
				b.Activated:Connect(function() waiting = true b.Text = "Nhấn phím..." end)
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
				local panel = round(make("Frame", { BackgroundColor3 = SIDE, BackgroundTransparency = 0.05,
					Size = UDim2.fromOffset(190, 100), ZIndex = 51, Visible = false, Active = true }, window))
				make("UIStroke", { Color = LINE }, panel)
				local search = textbox(panel, "", "Tìm...")
				search.Position, search.Size = UDim2.fromOffset(8, 7), UDim2.new(1, -16, 0, 26)
				local items = scroller(panel, UDim2.new(), UDim2.fromScale(1, 1))
				function c:Display()
					local picked = {}
					if o2.Multi then
						for _, v in ipairs(self.Values) do
							if self.Value[v] then table.insert(picked, tostring(v)) end
						end
					elseif self.Value then
						picked[1] = tostring(self.Value)
					end
					b.Text = #picked > 0 and table.concat(picked, ", ") or "Chọn..."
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
						if q == "" or string.find(string.lower(tostring(v)), q, 1, true) then
							local on = c.Value == v
							if o2.Multi then on = c.Value[v] end
							local it = button(items, "", UDim2.new(), UDim2.new(1, 0, 0, 28), on and PINK or OFF)
							it.BackgroundTransparency = on and 0 or 0.45
							it.LayoutOrder = i
							label(it, tostring(v), 11, UDim2.fromOffset(12, 0), UDim2.new(1, -16, 1, 0), true)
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
				c:Display()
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
	AutoCast = false,
	AutoCastMethod = "Instant",
	CastDelay = 1,
	AutoReel = false,
	AutoMiniGame = false,
	BossMode = "Normal",
	AutoBoss = false,
	AutoSecretBoss = false,
	AutoWhiteTigerTrial = false,
	AutoCheckSacredBeast = false,
	AutoCheckSacredBeastDelay = 1,
	AutoSkill = false,
	SkillOrder = { "Z", "X", "C", "V" },
	AutoSell = false,
	AutoSellMethod = "Delay",
	SellDelay = 1,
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
	AutoFavoriteBoss = false,
	AutoFavoriteBossTarget = {},
	AutoHopWeather = false,
	SelectedWeather = "Thunderstorm",
	AutoHopSacredBeast = false,
	FilterFishEnabled = false,
	FilterFishTarget = {},
	BossHitDelay = 15,
	AutoExe = false,
	HopBossDelay = 5,
	HopWeatherDelay = 5,
	AutoHopMerchant = false,
	SelectedHopMerchants = { "Maoshan", "Taoist" },
	HopMerchantDelay = 5,
	AutoHopGodSpirit = false,
	SelectedHopGodSpirits = { "Yellow", "Blue", "Green" },
	HopGodSpiritDelay = 5,
	AutoUpgradeCharacter = false,
	SelectedUpgradeOptions = { "Cash", "Level" },
	WebhookUrl = "",
	WebhookSacredBeast = false,
	WebhookWeather = false,
	WebhookMaoshan = false,
	WebhookTaoist = false,
	WebhookGodSpirit = false,
	ESPMaoshan = false,
	ESPTaoist = false,
	ESPGodSpirit = false,
	ESPSecretRod = false,
	BossWebhookUrl = "",
	WeatherWebhookUrl = "",
}

SAVE_FOLDER = "StarCrowHub"
SAVE_FILE = SAVE_FOLDER .. "/Heavyweigh Fishing.json"

function SaveConfig()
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
			if not decoded.HideNameDefaultV2 then
				Config.HideNameAndID = true
				Config.HideNameDefaultV2 = true
			end
			if type(decoded.WebhookUrl) == "string" and decoded.WebhookUrl ~= "" then
				Config.WebhookUrl = decoded.WebhookUrl
			elseif type(decoded.BossWebhookUrl) == "string" and decoded.BossWebhookUrl ~= "" then
				Config.WebhookUrl = decoded.BossWebhookUrl
			elseif type(decoded.WeatherWebhookUrl) == "string" and decoded.WeatherWebhookUrl ~= "" then
				Config.WebhookUrl = decoded.WeatherWebhookUrl
			end
			Config.BossWebhookUrl = Config.WebhookUrl
			Config.WeatherWebhookUrl = Config.WebhookUrl
		end
	end)
end

LoadConfig()

-- đã bỏ tab Server (hop) và Webhook: tắt hẳn các tuỳ chọn cũ còn lưu trong file cấu hình
for _, key in ipairs({ "AutoHopSacredBeast", "AutoHopWeather", "AutoHopMerchant", "AutoHopGodSpirit",
	"WebhookSacredBeast", "WebhookWeather", "WebhookMaoshan", "WebhookTaoist", "WebhookGodSpirit" }) do
	Config[key] = false
end
Config.WebhookUrl, Config.BossWebhookUrl, Config.WeatherWebhookUrl = "", "", ""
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
if Config.AutoSellMethod ~= "Spam" and Config.AutoSellMethod ~= "Delay" then
	Config.AutoSellMethod = "Delay"
end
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
if not Config.SelectedWeather or Config.SelectedWeather == "" then
	Config.SelectedWeather = "Thunderstorm"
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
function NormalizeHopSelection(raw, validList, fallbackList)
	local out = {}
	if type(raw) == "table" then
		for _, v in ipairs(validList) do
			if raw[v] == true or table.find(raw, v) then
				table.insert(out, v)
			end
		end
	elseif type(raw) == "string" and table.find(validList, raw) then
		table.insert(out, raw)
	end
	if #out == 0 and fallbackList then
		for _, v in ipairs(fallbackList) do
			table.insert(out, v)
		end
	end
	return out
end
Config.SelectedHopMerchants = NormalizeHopSelection(
	Config.SelectedHopMerchants,
	{ "Maoshan", "Taoist" },
	{ "Maoshan", "Taoist" }
)
Config.SelectedHopGodSpirits = NormalizeHopSelection(
	Config.SelectedHopGodSpirits,
	{ "Yellow", "Blue", "Green" },
	{ "Yellow", "Blue", "Green" }
)
Config.AutoCheckSacredBeastDelay = math.clamp(math.floor(tonumber(Config.AutoCheckSacredBeastDelay) or 1), 1, 5)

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

function GetWeatherIcon(weatherName)
	local lower = string.lower(tostring(weatherName or ""))
	if string.find(lower, "thunder") or string.find(lower, "storm") or string.find(lower, "lightning") then
		return "⛈️"
	elseif string.find(lower, "rain") then
		return "🌧️"
	elseif string.find(lower, "snow") or string.find(lower, "frost") or string.find(lower, "blizzard") then
		return "❄️"
	elseif string.find(lower, "fog") or string.find(lower, "mist") then
		return "🌫️"
	elseif string.find(lower, "wind") or string.find(lower, "tornado") or string.find(lower, "sand") then
		return "🌪️"
	elseif string.find(lower, "sun") or string.find(lower, "clear") then
		return "☀️"
	end
	return "🌤️"
end

IsCheckingSacredBeast = false
IsGivingEventFish = false
HasPendingEventFish = nil

function SendDiscordWebhook(rawUrl, title, description, customColor, extraFields)
	local url = tostring(rawUrl or ""):gsub("%s+", "")
	if url == "" then
		return false
	end
	if not (string.find(url, "discord.com/api/webhooks") or string.find(url, "discordapp.com/api/webhooks") or string.find(url, "webhook")) then
		return false
	end
	local req = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
	if not req then
		return false
	end
	local fields = {}
	if type(extraFields) == "table" then
		for _, f in ipairs(extraFields) do
			table.insert(fields, f)
		end
	end
	table.insert(fields, {
		name = "Server JobId",
		value = tostring(game.JobId),
		inline = false,
	})
	local payload = {
		embeds = {
			{
				title = title,
				description = description,
				color = customColor or 65280,
				fields = fields,
				footer = {
					text = "StarCrow Hub",
				},
				timestamp = DateTime.now():ToIsoDate(),
			},
		},
	}
	local ok, res = pcall(function()
		return req({
			Url = url,
			Method = "POST",
			Headers = {
				["Content-Type"] = "application/json",
			},
			Body = HttpService:JSONEncode(payload),
		})
	end)
	if ok and res then
		local sc = res.StatusCode or res.status_code or res.Status
		if sc and tonumber(sc) and tonumber(sc) >= 200 and tonumber(sc) < 300 then
			return true
		end
		if not sc then
			return true
		end
	end
	return false
end

function SendBossWebhook(title, description, customColor, islandName)
	local targetUrl = Config.WebhookUrl ~= "" and Config.WebhookUrl or Config.BossWebhookUrl
	return SendDiscordWebhook(
		targetUrl,
		title,
		description,
		customColor or 16744192,
		{
			{
				name = "Island",
				value = tostring((islandName and islandName ~= "") and islandName or "Unknown"),
				inline = true,
			},
		}
	)
end

lastNotifiedWeather = ""
function SendWeatherWebhook(weatherName, description)
	if not Config.WebhookWeather then
		return false
	end
	local w = tostring(weatherName or "")
	if w == "" then
		return false
	end
	lastNotifiedWeather = string.lower(w)
	local targetUrl = Config.WebhookUrl ~= "" and Config.WebhookUrl or Config.WeatherWebhookUrl
	return SendDiscordWebhook(
		targetUrl,
		GetWeatherIcon(w) .. " Weather Detected: " .. w,
		description or ("Target weather active: **" .. w .. "**"),
		41727,
		{
			{
				name = "Weather",
				value = w,
				inline = true,
			},
		}
	)
end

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

function NotifySacredBeastWebhook(dialogueText, islandName)
	if not Config.WebhookSacredBeast then
		return false
	end
	local lower = string.lower(dialogueText or "")
	local detectedBoss = nil
	if string.find(lower, "black tortoise", 1, true) or string.find(lower, "tortoise", 1, true) then
		detectedBoss = "Black Tortoise Bloodline"
	elseif string.find(lower, "vermilion", 1, true) or string.find(lower, "birdblood", 1, true) or string.find(lower, "vermi", 1, true) then
		detectedBoss = "Vermilion Birdblood"
	end
	local finalIsland = (islandName and islandName ~= "") and islandName or "Unknown"
	if detectedBoss == "Black Tortoise Bloodline" then
		SendBossWebhook(
			"🐢 Black Tortoise Bloodline",
			"Boss: **Black Tortoise Bloodline**\nIsland: **" .. finalIsland .. "**\nDialogue: " .. tostring(dialogueText),
			3407793,
			finalIsland
		)
	elseif detectedBoss == "Vermilion Birdblood" then
		SendBossWebhook(
			"🔥 Vermilion Birdblood",
			"Boss: **Vermilion Birdblood**\nIsland: **" .. finalIsland .. "**\nDialogue: " .. tostring(dialogueText),
			16721408,
			finalIsland
		)
	else
		SendBossWebhook(
			"⚔️ Sacred Beast Detected",
			"Sacred Beast appeared at **" .. finalIsland .. "**!\nDialogue: " .. tostring(dialogueText),
			16744192,
			finalIsland
		)
	end
end

function IsSpecialWeather(wName)
	local lower = string.lower(tostring(wName or ""))
	if lower == "" or lower == "clear" or lower == "sun" or lower == "sunny" or lower == "normal" then
		return false
	end
	if string.find(lower, "rain", 1, true)
		or string.find(lower, "thunder", 1, true)
		or string.find(lower, "storm", 1, true)
		or string.find(lower, "snow", 1, true)
		or string.find(lower, "frost", 1, true)
		or string.find(lower, "fog", 1, true)
		or string.find(lower, "mist", 1, true)
		or string.find(lower, "wind", 1, true)
		or string.find(lower, "eclipse", 1, true)
	then
		return true
	end
	return false
end

lastNotifiedWeatherKey = ""
function CheckAndNotifyWeather(wName)
	if not Config.WebhookWeather then
		return
	end
	local w = tostring(wName or "")
	if not IsSpecialWeather(w) then
		lastNotifiedWeatherKey = ""
		return
	end
	local key = string.lower(w) .. "_" .. tostring(game.JobId)
	if lastNotifiedWeatherKey == key then
		return
	end
	lastNotifiedWeatherKey = key
	task.spawn(function()
		SendWeatherWebhook(w, "Special weather active in server: **" .. w .. "**")
	end)
end

workspace:GetAttributeChangedSignal("Weather"):Connect(function()
	local curW = tostring(workspace:GetAttribute("Weather") or "")
	CheckAndNotifyWeather(curW)
end)

task.spawn(function()
	task.wait(2)
	local curW = tostring(workspace:GetAttribute("Weather") or "")
	CheckAndNotifyWeather(curW)
end)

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

function GetFishNameFromItem(itemName)
	if not itemName or itemName == "" then
		return ""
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

LocalPlayer.Idled:Connect(function()
	if not Config.AntiAFK then
		return
	end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new(0, 0))
	end)
end)

task.spawn(function()
	while true do
		task.wait(1)
		if Config.AntiAFK then
			local now = os.clock()
			if now - lastAfkTick >= 600 then
				lastAfkTick = now
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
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
		else
			lastAfkTick = os.clock()
		end
	end
end)

if getconnections then
	for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
		if conn.Disable then
			conn:Disable()
		elseif conn.Disconnect then
			conn:Disconnect()
		end
	end
end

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

	if Config.LoopSpeedEnabled and cachedHum and cachedHum.WalkSpeed ~= Config.WalkSpeed then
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
function StepAutoFarmMaterialBait(char)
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

	local curWeather = string.lower(tostring(workspace:GetAttribute("Weather") or ""))
	local availableList = {}
	for _, item in ipairs(recipe) do
		local req = MAT_WEATHER_REQUIRED[item.name]
		if not req or IsWeatherMatching(curWeather, req.weathers) then
			table.insert(availableList, item)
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

	local islandName = GetMaterialTargetIsland(targetFish.name)

	local matTargets = {}
	for i, item in ipairs(availableList) do
		if itemCounts[i] == minCount and GetMaterialTargetIsland(item.name) == islandName then
			table.insert(matTargets, string.lower(item.name))
		end
	end
	if #matTargets == 0 and targetFish then
		table.insert(matTargets, string.lower(targetFish.name))
	end
	currentMaterialTargets = matTargets

	local targetCF = IslandFarmPositions[islandName] or GetIslandFarmCFrame(islandName)
	if targetCF then
		if (hrp.Position - targetCF.Position).Magnitude > 5 then
			isMaterialFarmCastingAllowed = false
			if c:GetAttribute("Fishing") then
				pcall(function()
					FishingEvent:FireServer(hrp.CFrame)
				end)
				task.wait(0.1)
			end
			hrp.CFrame = targetCF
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
		StepAutoFarmIsland(cachedChar)
		StepAutoFarmMaterialBait(cachedChar)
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
	StepAutoFarmIsland(newChar)
	StepAutoFarmMaterialBait(newChar)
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

function FindSkillButton(key)
	if not SkillBtnFrame then
		return nil
	end
	local direct = SkillBtnFrame:FindFirstChild(key)
	if direct then
		return direct
	end
	for _, child in ipairs(SkillBtnFrame:GetChildren()) do
		if child:IsA("GuiObject") then
			if tostring(child:GetAttribute("Key") or "") == key then
				return child
			end
			for _, desc in ipairs(child:GetDescendants()) do
				if desc:IsA("TextLabel") and desc.Name ~= "CD" and desc.Text == key then
					return child
				end
			end
		end
	end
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
			Config.AutoReel
			or Config.AutoMiniGame
			or Config.AutoBoss
			or Config.AutoSecretBoss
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

function StepPhase2MiniGame()
	if not BossFightBar or not BossFightBar.Visible then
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
			for _, conn in pairs(getconnections(MobileFishingBtn.MouseButton1Down)) do
				local fn = conn.Function and getupval(conn.Function, 1)
				if type(fn) == "function" then
					onClickFn = fn
					local u12 = getupval(fn, 1)
					local u14 = getupval(fn, 2)
					local u27 = getupval(fn, 3)
					local u26 = getupval(fn, 4)
					local u1 = getupval(fn, 5)
					local u25 = getupval(fn, 6)
					local u23 = getupval(fn, 7)
					local u2 = getupval(fn, 8)
					local u15 = getupval(fn, 9)
					if
						u12 == true
						and type(u14) == "number"
						and type(u27) == "number"
						and type(u26) == "number"
						and type(u1) == "number"
						and type(u25) == "number"
						and type(u23) == "number"
						and type(u2) == "number"
						and type(u15) == "number"
					then
						if math.abs(u2 - hbW) < 0.005 and math.abs(u15 - hbLeft) < 0.005 then
							handledViaUpval = true
							if (now - u14 >= hitDelay or u14 == 0) and now - lastPhase2HitTick >= hitDelay then
								local v91 = (now - 0.025 - u27) % u26 * u1
								if u25 < v91 then
									v91 = u25 * 2 - v91
								end
								local v92 = u23 + v91
								local v93 = u2 * 0.3
								if v92 >= (u15 - v93 * 0.8) and v92 <= (u15 + u2 + v93 * 0.8) then
									lastPhase2HitTick = now
									fn(false)
								end
							end
						end
						break
					end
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

	if not didScanTrialFuncs then
		ScanTrialBossFunctions()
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

	if not cachedTrialState and getgcFn and (now - lastGcTableScan) >= 1.5 then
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

	RunService.RenderStepped:Connect(function()
		StepFishingFrame(false)
	end)

	RunService.Stepped:Connect(function()
		StepFishingFrame(false)
	end)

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
	local function HookGui(pg)
		if not pg then
			return
		end
		for _, desc in ipairs(pg:GetDescendants()) do
			if desc:IsA("TextLabel") and desc.Text ~= "" and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				CheckBossCooldownText(desc.Text)
			end
		end
		pg.DescendantAdded:Connect(function(desc)
			if desc:IsA("TextLabel") and not (Fluent and Fluent.GUI and desc:IsDescendantOf(Fluent.GUI)) then
				CheckBossCooldownText(desc.Text)
				desc:GetPropertyChangedSignal("Text"):Connect(function()
					CheckBossCooldownText(desc.Text)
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
				pcall(function()
					ToggleHotbar:InvokeServer("1")
				end)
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
		pcall(function()
			ToggleHotbar:InvokeServer("1")
		end)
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

lastMinigameEndTick = 0

task.spawn(function()
	local lastCastTry = 0
	local lastSkillTry = 0
	local skillSeqIndex = 1
	local pendingSkillKey = nil
	local wasMinigameActive = false
	local ghostMinigameCheckTick = 0
	while task.wait(0.08) do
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
		local activeReel = Config.AutoReel
			or Config.AutoMiniGame
			or Config.AutoBoss
			or Config.AutoSecretBoss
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
		local activeSkill = Config.AutoSkill
			or Config.AutoBoss
			or Config.AutoSecretBoss
			or Config.AutoFarmIsland
			or isMaterialFarmActive

		if not isMinigame then
			skillSeqIndex = 1
			pendingSkillKey = nil
		end

		if activeReel and isMinigame then
			pcall(function()
				UpdateFishProgression:FireServer()
			end)
		end

		if activeSkill and isMinigame then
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
					if IsGameAllowingSkill(char) and (now - lastSkillTry >= 0.25) then
						lastSkillTry = os.clock()
						pendingSkillKey = currentKey
						pcall(function()
							UseSkill:FireServer(currentKey)
						end)
						skillSeqIndex = (skillSeqIndex % orderCount) + 1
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

		BossState.SyncFightState(cachedChar, isMinigame)
		local bossPriorityActive = BossState.IsPriorityActive(cachedChar, isMinigame)
		if bossPriorityActive then
			isMaterialFarmCastingAllowed = false
			currentMaterialTargets = {}
			StepAutoBoss(cachedChar, isMinigame)
		else
			if not isMinigame then
				StepAutoTPPos(cachedChar)
				StepAutoFarmIsland(cachedChar)
				StepAutoFarmMaterialBait(cachedChar)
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
							pcall(function()
								ToggleHotbar:InvokeServer("1")
							end)
						elseif not char:GetAttribute("Fishing") then
							local hrp = cachedHrp or char:FindFirstChild("HumanoidRootPart")
							if hrp then
								lastCastTry = now
								pcall(function()
									FishingEvent:FireServer(hrp.CFrame)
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
		local airRatchetY = nil
		local lastRatchetIdx = 1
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
				startPos = hrp.Position
				startFloorY = footY
			end
			local curIdx = math.clamp(idx, 1, #path)
			if curIdx ~= lastRatchetIdx then
				lastRatchetIdx = curIdx
				airRatchetY = nil
			end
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
				airRatchetY = nil
				desiredTopY = downHit.Position.Y - 0.12
			else
				if f1 > f0 then
					airRatchetY = math.max(airRatchetY or f0, math.min(footY, f1))
					desiredTopY = math.max(segFloorY, airRatchetY) - 0.05
					if desiredTopY > footY + 0.35 then
						desiredTopY = footY + 0.35
					end
				else
					desiredTopY = segFloorY - 0.05
				end
			end
			local pad = ensureAirPad()
			pad.CanCollide = true
			pad.CFrame = CFrame.new(hrp.Position.X, desiredTopY - pad.Size.Y * 0.5, hrp.Position.Z)
		end
		padConn = RunService.Heartbeat:Connect(updateAirPad)

		-- animation đi bộ/nhảy, chỉ dùng trong lúc auto parkour Bạch Hổ
		local runTrack, jumpTrack, animChar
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
				if not jumpTrack.IsPlaying then jumpTrack:Play(0.1) end
			elseif runTrack then
				if jumpTrack and jumpTrack.IsPlaying then jumpTrack:Stop(0.1) end
				if speed > 1 then
					if not runTrack.IsPlaying then runTrack:Play(0.15) end
					runTrack:AdjustSpeed(math.clamp(speed / 10, 0.8, 2))
				elseif runTrack.IsPlaying then
					runTrack:Stop(0.15)
				end
			end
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
					updateAirPad()
					while idx < #path do
						local p = path[idx].Pos
						local flat = Vector3.new(p.X - hrp.Position.X, 0, p.Z - hrp.Position.Z).Magnitude
						if flat <= 4.5 and math.abs(p.Y - hrp.Position.Y) <= 10 then
							idx = idx + 1
						else
							break
						end
					end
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
						local blocked = isBlockedAt(hrp.Position, unit, 8)
							or isBlockedAt(hrp.Position + rightVec * 1.2, unit, 6.5)
							or isBlockedAt(hrp.Position - rightVec * 1.2, unit, 6.5)
						local steered = false
						if blocked or now < steerUntil then
							local order = steerSign ~= 0 and { steerSign, -steerSign } or { -1, 1 }
							local bestSide = nil
							local chosenSign = 0
							for _, requireRealGround in ipairs({ true, false }) do
								for _, sign in ipairs(order) do
									for _, width in ipairs({ 4.5, 7 }) do
										local sideOffset = rightVec * (sign * width)
										local sidePos = hrp.Position + sideOffset
										local sideGround = not requireRealGround or workspace:Raycast(sidePos + Vector3.new(0, 1, 0), Vector3.new(0, -8, 0), rayParams) ~= nil
										local sideBlocked = isBlockedAt(hrp.Position, rightVec * sign, width)
										local fwdBlocked = isBlockedAt(sidePos, unit, 6)
										if sideGround and not sideBlocked and not fwdBlocked then
											bestSide = sidePos + unit * 6
											chosenSign = sign
											break
										end
									end
									if bestSide then
										break
									end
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
									steerUntil = now + 0.35
								end
							else
								steerUntil = 0
							end
						end
						hum:MoveTo(moveTarget)
						local moveDir = Vector3.new(moveTarget.X - hrp.Position.X, 0, moveTarget.Z - hrp.Position.Z)
						local moveUnit = moveDir.Magnitude > 0.2 and moveDir.Unit or unit
						local grounded = hum.FloorMaterial ~= Enum.Material.Air
						if grounded and now - lastJump >= 0.3 then
							local shouldJump = false
							local vel = hrp.AssemblyLinearVelocity
							local horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
							local edgeDist = math.clamp(horizSpeed * 0.14, 1.8, 3.2)
							local edgeRay = workspace:Raycast(hrp.Position + moveUnit * edgeDist + Vector3.new(0, 0.5, 0), Vector3.new(0, -8, 0), rayParams)
							if not edgeRay then
								shouldJump = true
							end
							if not shouldJump and blocked and not steered and isBlockedAt(hrp.Position, unit, 3.5) then
								shouldJump = true
							end
							if not shouldJump and target.Y - hrp.Position.Y > 2.2 and flatDist <= 10 then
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

NotifiedWebhookEntities = {}

function checkWebhookNotifications(finalMaoshan, finalTaoist, godSpirits)
	local url = Config.WebhookUrl or ""
	if url == "" then
		return
	end

	if Config.WebhookMaoshan then
		if finalMaoshan and finalMaoshan.pos then
			local key = "Maoshan_" .. tostring(game.JobId)
			if not NotifiedWebhookEntities[key] then
				NotifiedWebhookEntities[key] = true
				local isl = GetNearestIslandName(finalMaoshan.pos)
				SendDiscordWebhook(
					url,
					"Maoshan Detected",
					"Maoshan has spawned!",
					11822335,
					{
						{
							name = "Island",
							value = isl,
							inline = true,
						},
					}
				)
			end
		else
			NotifiedWebhookEntities["Maoshan_" .. tostring(game.JobId)] = nil
		end
	end

	if Config.WebhookTaoist then
		if finalTaoist and finalTaoist.pos then
			local key = "Taoist_" .. tostring(game.JobId)
			if not NotifiedWebhookEntities[key] then
				NotifiedWebhookEntities[key] = true
				local isl = GetNearestIslandName(finalTaoist.pos)
				SendDiscordWebhook(
					url,
					"Taoist Detected",
					"Taoist has spawned!",
					16776960,
					{
						{
							name = "Island",
							value = isl,
							inline = true,
						},
					}
				)
			end
		else
			NotifiedWebhookEntities["Taoist_" .. tostring(game.JobId)] = nil
		end
	end

	if Config.WebhookGodSpirit then
		if #godSpirits > 0 then
			local activeSpirits = {}
			for _, g in ipairs(godSpirits) do
				activeSpirits[g.lower] = true
				local key = "GodSpirit_" .. g.lower .. "_" .. tostring(game.JobId)
				if not NotifiedWebhookEntities[key] and g.pos then
					NotifiedWebhookEntities[key] = true
					local isl = GetNearestIslandName(g.pos)
					local dispName = g.lower == "yellow" and "Yellow"
						or (g.lower == "green" and "Green" or (g.lower == "blue" and "Blue" or (string.upper(string.sub(g.lower, 1, 1)) .. string.sub(g.lower, 2))))
					local embedColor = 65280
					if g.lower == "yellow" then
						embedColor = 16776960
					elseif g.lower == "blue" then
						embedColor = 3447003
					elseif g.lower == "green" then
						embedColor = 65280
					end
					SendDiscordWebhook(
						url,
						"👻 God Spirit Detected",
						dispName .. " has spawned!",
						embedColor,
						{
							{
								name = "Island",
								value = isl,
								inline = true,
							},
						}
					)
				end
			end
			for _, col in ipairs({ "green", "blue", "yellow", "godspirit" }) do
				if not activeSpirits[col] then
					NotifiedWebhookEntities["GodSpirit_" .. col .. "_" .. tostring(game.JobId)] = nil
				end
			end
		else
			for _, col in ipairs({ "green", "blue", "yellow", "godspirit" }) do
				NotifiedWebhookEntities["GodSpirit_" .. col .. "_" .. tostring(game.JobId)] = nil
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
	local entityCheckThrottle = 0
	while task.wait(0.4) do
		if Config.ESPEnabled then
			updateESP()
		end
		if Config.ESPSkills then
			updateSkillESP()
		end
		entityCheckThrottle = entityCheckThrottle + 0.4
		if entityCheckThrottle >= 1.2 then
			entityCheckThrottle = 0
			if Config.ESPMaoshan or Config.ESPTaoist or Config.ESPGodSpirit or Config.WebhookMaoshan or Config.WebhookTaoist or Config.WebhookGodSpirit then
				local mPart, tPart, gList = FindSpecialEntities()
				updateEntityESP(mPart, tPart, gList)
				checkWebhookNotifications(mPart, tPart, gList)
			else
				clearEntityESP()
			end
			if Config.ESPSecretRod then
				updateSecretRodESP()
			else
				clearSecretRodESP()
			end
		end
	end
end)

lastSellTime = 0
lastBuyBaitTime = 0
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
		if Config.AutoCraftRod and Config.SelectedRod ~= "" then
			pcall(function()
				CraftRodEvent:FireServer(Config.SelectedRod)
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

	pcall(function()
		local startDialogueEvent = Events:FindFirstChild("StartDialogue")
		if startDialogueEvent and startDialogueEvent:IsA("RemoteEvent") then
			startDialogueEvent.OnClientEvent:Connect(function(dialogueName, npcModel)
				if not Config.AutoZengTianguoQuest then
					return
				end
				if tostring(dialogueName) == "Zeng Tianguo" or (npcModel and npcModel.Name == "Zeng Tianguo") then
					HideZengTianguoDialogueUI()
				end
			end)
		end
	end)
end)()

StepAutoGiveFish = nil
;(function()
	local lastGiveTick = 0

	local function GetDumbGuyObject()
		local npc = workspace:FindFirstChild("NPC")
		local fn = npc and npc:FindFirstChild("Function")
		local dg = fn and fn:FindFirstChild("Dumb guy")
		if dg then
			return dg
		end
		local ok, res = pcall(function()
			return workspace.NPC.Function["Dumb guy"]
		end)
		if ok and res then
			return res
		end
		return workspace:FindFirstChild("Dumb guy", true)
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

	local function GetNoroDerasuObject()
		local npc = workspace:FindFirstChild("NPC")
		local fn = npc and npc:FindFirstChild("Function")
		local noro = fn and fn:FindFirstChild("Noro Derasu")
		if noro then
			return noro
		end
		local ok, res = pcall(function()
			return workspace.NPC.Function["Noro Derasu"]
		end)
		if ok and res and res.Parent then
			return res
		end
		local direct = workspace:FindFirstChild("Noro Derasu", true)
		if direct then
			return direct
		end
		local okWait, waitRes = pcall(function()
			return workspace:WaitForChild("NPC", 2):WaitForChild("Function", 2):WaitForChild("Noro Derasu", 2)
		end)
		if okWait and waitRes then
			return waitRes
		end
		return nil
	end

	local function GetEventGiveTargetSet()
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
		local cleanName = GetFishNameFromItem(itemName)
		local cleanLower = string.lower(string.gsub(tostring(cleanName or ""), "^%s*(.-)%s*$", "%1"))
		if cleanLower ~= "" and targets[cleanLower] then
			return true
		end
		local strippedLower = string.gsub(cleanLower, "%s*[%(%[].-$", "")
		strippedLower = string.gsub(strippedLower, "^%s*(.-)%s*$", "%1")
		return strippedLower ~= "" and targets[strippedLower] == true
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

	function HasPendingEventFish()
		if not Config.AutoGiveEventFish then
			return false
		end
		local targetSet, hasTargets = GetEventGiveTargetSet()
		if not hasTargets then
			return false
		end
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

	function StepAutoGiveEventFish()
		if not Config.AutoGiveEventFish then
			return
		end
		local now = os.clock()
		if now - lastGiveTick < 1.2 then
			return
		end

		local targetSet, hasTargets = GetEventGiveTargetSet()
		if not hasTargets then
			return
		end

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
					task.wait(0.25)
				end
				targetSlot = freeSlot
			end
		end

		if targetSlot then
			lastGiveTick = os.clock()
			pcall(function()
				ToggleHotbar:InvokeServer(targetSlot)
			end)
			task.wait(0.2)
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
		if Config.AutoZengTianguoQuest or Config.AutoFilterZengQuest then
			StepSmartZengTianguoQuest()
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

	local Window = Fluent:CreateWindow({
		Title = "Orchid Hub",
		SubTitle = "Heavyweight Fishing",
		TabWidth = 130,
		Size = UDim2.fromOffset(460, 400),
		Acrylic = false,
		Theme = "Amethyst",
		MinimizeKey = Enum.KeyCode.LeftControl,
	})
	pcall(function()
		if Fluent and Fluent.GUI then
			Fluent.GUI.DisplayOrder = 5000
		end
	end)

	local DoServerHop

	local Tabs = {
		Home = Window:AddTab({ Title = "Home" }),
		Main = Window:AddTab({ Title = "Fishing" }),
		Boss = Window:AddTab({ Title = "Boss" }),
		Quest = Window:AddTab({ Title = "Quests" }),
		LimitedEvent = Window:AddTab({ Title = "Limited Event" }),
		Teleport = Window:AddTab({ Title = "Teleport" }),
		Shop = Window:AddTab({ Title = "Shop" }),
		Upgrade = Window:AddTab({ Title = "Upgrade" }),
		Player = Window:AddTab({ Title = "Player" }),
		ESP = Window:AddTab({ Title = "ESP" }),
		Misc = Window:AddTab({ Title = "Misc" }),
		Settings = Window:AddTab({ Title = "Settings" }),
	}

	Tabs.Home:AddSection("SESSION")
	;(function()
		local white, green = Color3.fromRGB(255, 255, 255), Color3.fromRGB(165, 243, 190)
		local gold, blue, violet = Color3.fromRGB(255, 217, 90), Color3.fromRGB(165, 205, 255), Color3.fromRGB(226, 185, 255)
		local v = Tabs.Home:AddGrid({
			{ "Level", white }, { "Balance", green }, { "Session", green },
			{ "Rod", gold }, { "Crystal", blue }, { "Essence", white },
			{ "Bait", green }, { "Fish Caught", gold }, { "Ticket", violet },
			{ "Trait Reroll", gold }, { "Heaviest Fish", gold }, { "Base HP", gold },
		}, "Orchid Hub · Heavyweight Fishing")

		-- tìm giá trị theo tên trong dữ liệu người chơi; không thấy thì hiện "--"
		local function find(...)
			for _, name in ipairs({ ... }) do
				for _, root in ipairs({ PlayerData, LocalPlayer:FindFirstChild("leaderstats") }) do
					local o = root:FindFirstChild(name) or root:FindFirstChild(name, true)
					if o and o:IsA("ValueBase") then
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
		local function heaviest()
			for _, root in ipairs({ PlayerData, LocalPlayer:FindFirstChild("leaderstats") }) do
				for _, o in ipairs(root:GetDescendants()) do
					if o:IsA("ValueBase") and isRecordName(o.Name) then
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

	-- tab giả: không hiển thị, chỉ để phần code cũ không bị lỗi
	do
		local function hidden()
			return { Value = nil, SetValue = function() end, SetValues = function() end, OnChanged = function() end }
		end
		local stub = setmetatable({}, { __index = function() return hidden end })
		Tabs.Server, Tabs.Webhook = stub, stub
	end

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

	Tabs.Main:AddSection("Auto Farm Fish")

	do
		local farmIslandList = GetIslandList()
		if
			(Config.SelectedFarmIsland == "" or not table.find(farmIslandList, Config.SelectedFarmIsland))
			and #farmIslandList > 0
		then
			Config.SelectedFarmIsland = farmIslandList[1]
		end

		Tabs.Main:AddDropdown("SelectIslandFarmDropdown", {
			Title = "Select Island",
			Values = farmIslandList,
			Default = Config.SelectedFarmIsland ~= "" and Config.SelectedFarmIsland or farmIslandList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedFarmIsland = Value or ""
				SaveConfig()
				if Config.AutoFarmIsland then
					StepAutoFarmIsland(LocalPlayer.Character)
				end
			end,
		})
	end

	local AutoFarmIslandToggleObj, AutoFarmMaterialBaitToggleObj
	AutoFarmIslandToggleObj = Tabs.Main:AddToggle("AutoFarmIslandToggle", {
		Title = "Auto Farm",
		Default = Config.AutoFarmIsland,
		Callback = function(Value)
			Config.AutoFarmIsland = Value
			if Value and Config.AutoFarmMaterialBait then
				Config.AutoFarmMaterialBait = false
				if AutoFarmMaterialBaitToggleObj then
					pcall(function()
						AutoFarmMaterialBaitToggleObj:SetValue(false)
					end)
				end
			end
			SaveConfig()
			if Value then
				StepAutoFarmIsland(LocalPlayer.Character)
			end
		end,
	})

	Tabs.Main:AddSection("Fishing")

	Tabs.Main:AddToggle("AutoCastToggle", {
		Title = "Auto Cast",
		Default = Config.AutoCast,
		Callback = function(Value)
			Config.AutoCast = Value
			SaveConfig()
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

	Tabs.Main:AddToggle("AutoReelToggle", {
		Title = "Auto Reel",
		Default = Config.AutoReel,
		Callback = function(Value)
			Config.AutoReel = Value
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

	Tabs.Main:AddSection("Material Bait Farming")

	Tabs.Main:AddDropdown("SelectMaterialBaitDropdown", {
		Title = "Select Bait",
		Values = { "Rainbow Bait", "Frost Bait", "Intuitive Bait", "Nameless Bait", "Thunder Bait" },
		Default = Config.SelectedMaterialBait or "Rainbow Bait",
		Multi = false,
		Callback = function(Value)
			Config.SelectedMaterialBait = Value or "Rainbow Bait"
			SaveConfig()
			if Config.AutoFarmMaterialBait then
				StepAutoFarmMaterialBait(LocalPlayer.Character)
			end
		end,
	})

	AutoFarmMaterialBaitToggleObj = Tabs.Main:AddToggle("AutoFarmMaterialBaitToggle", {
		Title = "Auto Farm Materials",
		Default = Config.AutoFarmMaterialBait,
		Callback = function(Value)
			Config.AutoFarmMaterialBait = Value
			if Value and Config.AutoFarmIsland then
				Config.AutoFarmIsland = false
				if AutoFarmIslandToggleObj then
					pcall(function()
						AutoFarmIslandToggleObj:SetValue(false)
					end)
				end
			end
			SaveConfig()
			if Value then
				StepAutoFarmMaterialBait(LocalPlayer.Character)
			end
		end,
	})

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
								searchBox.BackgroundColor3 = Color3.fromRGB(60, 40, 95)
								searchBox.BackgroundTransparency = 0.7
								searchBox.Text = ""
								searchBox.TextColor3 = Color3.fromRGB(240, 235, 255)
								searchBox.PlaceholderColor3 = Color3.fromRGB(180, 165, 210)
								searchBox.PlaceholderText = "Search boss..."
								searchBox.Font = Enum.Font.Gotham
								searchBox.TextSize = 12
								searchBox.TextXAlignment = Enum.TextXAlignment.Left
								searchBox.ClearTextOnFocus = false
								searchBox.Parent = holder

								local boxCorner = Instance.new("UICorner")
								boxCorner.CornerRadius = UDim.new(0, 5)
								boxCorner.Parent = searchBox

								local boxStroke = Instance.new("UIStroke")
								boxStroke.Color = Color3.fromRGB(160, 110, 230)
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

	Tabs.Boss:AddSection("Filter Boss")

	Tabs.Boss:AddToggle("FilterBossToggle", {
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

	local FilterBossDropdownObj = Tabs.Boss:AddDropdown("FilterBossDropdown", {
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

	Tabs.Boss:AddSection("Auto Favorite Boss")

	Tabs.Boss:AddToggle("AutoFavoriteBossToggle", {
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

	local FavBossDropdownObj = Tabs.Boss:AddDropdown("AutoFavoriteBossDropdown", {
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

	Tabs.Boss:AddSection("Sacred Beast")

	local lastAutoCheckSacredBeast = 0
	local lastNotifiedSacredBeastKey = ""

	local function RunSacredBeastCheck()
		if IsCheckingSacredBeast then
			return
		end
		IsCheckingSacredBeast = true
		local cBefore = cachedChar or LocalPlayer.Character
		local hBefore = (cBefore and cBefore:FindFirstChild("HumanoidRootPart")) or cachedHrp
		local prevCF = hBefore and hBefore.CFrame or nil
		if cBefore and cBefore:GetAttribute("Fishing") == true and hBefore and not (FishingGui and FishingGui.Visible) then
			pcall(function()
				FishingEvent:FireServer(hBefore.CFrame)
			end)
			task.wait(0.15)
		end
		local ok, chuText = CheckChuTianjiaoDialogue(3.5)
		local appeared = IsSacredBeastAppeared(chuText)
		if appeared then
			local targetCF, islandName = GetSacredBeastIslandCFrame(chuText)
			local c = cachedChar or LocalPlayer.Character
			local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
			if targetCF and h then
				h.CFrame = targetCF
				BossState.lastIslandTeleportTick = os.clock()
			end
			pcall(function()
				Fluent:Notify({
					Title = "Sacred Beast",
					Content = (
						targetCF and ("Found Sacred Beast at " .. tostring(islandName) .. "! Teleporting...")
						or ("Sacred Beast appeared: " .. tostring(chuText))
					),
					Duration = 5,
				})
			end)
			local sbKey = string.lower(tostring(chuText or "")) .. "_" .. tostring(game.JobId)
			if lastNotifiedSacredBeastKey ~= sbKey then
				lastNotifiedSacredBeastKey = sbKey
				task.spawn(function()
					NotifySacredBeastWebhook(chuText, islandName)
				end)
			end
		else
			lastNotifiedSacredBeastKey = ""
			if prevCF and not Config.AutoFarmIsland and not Config.AutoTPPos and not Config.AutoFarmMaterialBait then
				local c = cachedChar or LocalPlayer.Character
				local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
				if h then
					h.CFrame = prevCF
				end
			end
			pcall(function()
				Fluent:Notify({
					Title = "Sacred Beast",
					Content = (chuText and chuText ~= "") and chuText or "No Sacred Beast spawned.",
					Duration = 4,
				})
			end)
		end
		IsCheckingSacredBeast = false
	end

	Tabs.Boss:AddToggle("AutoCheckSacredBeastToggle", {
		Title = "Auto Check Sacred Beast",
		Default = Config.AutoCheckSacredBeast,
		Callback = function(Value)
			Config.AutoCheckSacredBeast = Value
			SaveConfig()
			if Value then
				lastAutoCheckSacredBeast = os.clock()
				task.spawn(RunSacredBeastCheck)
			else
				lastAutoCheckSacredBeast = 0
			end
		end,
	})

	Tabs.Boss:AddSlider("AutoCheckSacredBeastDelaySlider", {
		Title = "Check Delay Min",
		Default = Config.AutoCheckSacredBeastDelay or 1,
		Min = 1,
		Max = 5,
		Rounding = 0,
		Callback = function(Value)
			Config.AutoCheckSacredBeastDelay = math.clamp(math.floor(tonumber(Value) or 1), 1, 5)
			SaveConfig()
		end,
	})

	Tabs.Boss:AddButton({
		Title = "Check Sacred Beast",
		Callback = function()
			task.spawn(RunSacredBeastCheck)
		end,
	})

	task.spawn(function()
		task.wait(3)
		while not Fluent.Unloaded do
			task.wait(1)
			if Config.AutoCheckSacredBeast and not IsCheckingSacredBeast then
				local isMinigameNow = FishingGui and FishingGui.Visible
				local charNow = cachedChar or LocalPlayer.Character
				local hrpNow = charNow and charNow:FindFirstChild("HumanoidRootPart")
				if not isMinigameNow and hrpNow then
					local delaySec = math.clamp(math.floor(tonumber(Config.AutoCheckSacredBeastDelay) or 1), 1, 5) * 60
					local now = os.clock()
					if lastAutoCheckSacredBeast == 0 or (now - lastAutoCheckSacredBeast) >= delaySec then
						lastAutoCheckSacredBeast = now
						RunSacredBeastCheck()
					end
				end
			end
		end
	end)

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

	Tabs.Quest:AddSection("Zeng Tianguo Quest")

	Tabs.Quest:AddToggle("AutoZengTianguoQuestToggle", {
		Title = "Auto Claim Zeng Tianguo Quest",
		Default = Config.AutoZengTianguoQuest,
		Callback = function(Value)
			Config.AutoZengTianguoQuest = Value
			SaveConfig()
		end,
	})

	Tabs.Quest:AddToggle("AutoFilterZengQuestToggle", {
		Title = "Auto Filter Quest",
		Default = Config.AutoFilterZengQuest,
		Callback = function(Value)
			Config.AutoFilterZengQuest = Value
			if Value then
				pcall(function()
					Fluent:Notify({
						Title = "Auto Filter Quest",
						Content = "Filtering for: Use any skill for 100 times",
						Duration = 4,
					})
				end)
			end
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
		local function ApplyInstantInteract(enabled)
			if not enabled then
				return
			end
			pcall(function()
				for _, desc in ipairs(workspace:GetDescendants()) do
					if desc:IsA("ProximityPrompt") then
						desc.HoldDuration = 0
					end
				end
			end)
		end

		pcall(function()
			workspace.DescendantAdded:Connect(function(desc)
				if Config.InstantInteract and desc:IsA("ProximityPrompt") then
					task.wait()
					desc.HoldDuration = 0
				end
			end)
		end)

		pcall(function()
			local pps = game:GetService("ProximityPromptService")
			pps.PromptButtonHoldBegan:Connect(function(prompt)
				if Config.InstantInteract then
					prompt.HoldDuration = 0
					if fireproximityprompt then
						fireproximityprompt(prompt)
					end
				end
			end)
		end)

		if Config.InstantInteract then
			task.spawn(function()
				task.wait(1)
				ApplyInstantInteract(true)
			end)
		end

		Tabs.Player:AddSection("Utility")

		Tabs.Player:AddToggle("InstantInteractToggle", {
			Title = "Instant Interact",
			Default = Config.InstantInteract,
			Callback = function(Value)
				Config.InstantInteract = Value
				SaveConfig()
				if Value then
					ApplyInstantInteract(true)
				end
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

		if Config.HideNameAndID then
			task.spawn(function()
				task.wait(1)
				ApplyHideNameAndID(true)
			end)
		end

		Tabs.Player:AddToggle("HideNameAndIDToggle", {
			Title = "Hide Name & ID",
			Default = Config.HideNameAndID,
			Callback = function(Value)
				Config.HideNameAndID = Value
				SaveConfig()
				ApplyHideNameAndID(Value)
			end,
		})
	end
	(function()
		local savedUltraProps = setmetatable({}, { __mode = "k" })
		local ultraConns = {}
		local ultraGeneration = 0
		local NIL_MARKER = {}

		local function RecordAndSet(inst, prop, newVal)
			if not inst then
				return
			end
			local bucket = savedUltraProps[inst]
			if not bucket then
				bucket = {}
				savedUltraProps[inst] = bucket
			end
			if bucket[prop] == nil then
				local ok, cur = pcall(function()
					return inst[prop]
				end)
				if ok then
					bucket[prop] = cur == nil and NIL_MARKER or cur
				end
			end
			pcall(function()
				inst[prop] = newVal
			end)
		end

		local function DisconnectUltraConns()
			for _, c in ipairs(ultraConns) do
				pcall(function()
					c:Disconnect()
				end)
			end
			table.clear(ultraConns)
		end

		local function IsStarCrowManaged(inst)
			local n = tostring(inst and inst.Name or "")
			return string.sub(n, 1, 8) == "StarCrow"
		end

		local function ApplyUltraToInstance(inst)
			if not inst or IsStarCrowManaged(inst) then
				return
			end
			if inst:IsA("BasePart") then
				RecordAndSet(inst, "Material", Enum.Material.SmoothPlastic)
				RecordAndSet(inst, "Reflectance", 0)
				RecordAndSet(inst, "CastShadow", false)
				RecordAndSet(inst, "MaterialVariant", "")
				if inst:IsA("MeshPart") then
					RecordAndSet(inst, "TextureID", "")
				end
			elseif inst:IsA("SpecialMesh") then
				RecordAndSet(inst, "TextureId", "")
				RecordAndSet(inst, "VertexColor", Vector3.new(1, 1, 1))
			elseif inst:IsA("Decal") or inst:IsA("Texture") then
				RecordAndSet(inst, "Transparency", 1)
				RecordAndSet(inst, "Texture", "")
			elseif inst:IsA("SurfaceAppearance") then
				RecordAndSet(inst, "Parent", nil)
			elseif inst:IsA("Sky") then
				RecordAndSet(inst, "SkyboxBk", "")
				RecordAndSet(inst, "SkyboxDn", "")
				RecordAndSet(inst, "SkyboxFt", "")
				RecordAndSet(inst, "SkyboxLf", "")
				RecordAndSet(inst, "SkyboxRt", "")
				RecordAndSet(inst, "SkyboxUp", "")
				RecordAndSet(inst, "CelestialBodiesShown", false)
			elseif
				inst:IsA("ParticleEmitter")
				or inst:IsA("Trail")
				or inst:IsA("Beam")
				or inst:IsA("Smoke")
				or inst:IsA("Fire")
				or inst:IsA("Sparkles")
				or inst:IsA("Highlight")
				or inst:IsA("Light")
				or inst:IsA("PostEffect")
			then
				RecordAndSet(inst, "Enabled", false)
			elseif inst:IsA("Atmosphere") or inst:IsA("Clouds") then
				RecordAndSet(inst, "Parent", nil)
			elseif inst:IsA("Explosion") then
				RecordAndSet(inst, "Visible", false)
			end
		end

		local function RestoreUltraFPSBoost()
			ultraGeneration = ultraGeneration + 1
			local myGen = ultraGeneration
			DisconnectUltraConns()
			task.spawn(function()
				local count = 0
				for inst, props in pairs(savedUltraProps) do
					if myGen ~= ultraGeneration then
						return
					end
					if inst then
						if props.Parent ~= nil then
							local pVal = props.Parent ~= NIL_MARKER and props.Parent or nil
							pcall(function()
								inst.Parent = pVal
							end)
						end
						for prop, orig in pairs(props) do
							if prop ~= "Parent" then
								local rVal = orig ~= NIL_MARKER and orig or nil
								pcall(function()
									inst[prop] = rVal
								end)
							end
						end
					end
					savedUltraProps[inst] = nil
					count = count + 1
					if count % 350 == 0 then
						task.wait()
					end
				end
				pcall(function()
					local s = settings()
					s.Rendering.QualityLevel = Enum.QualityLevel.Automatic
				end)
				if Config.FullBright or Config.NoFog then
					pcall(ApplyLightingSettings)
				end
			end)
		end

		local function EnableUltraFPSBoost()
			ultraGeneration = ultraGeneration + 1
			local myGen = ultraGeneration
			DisconnectUltraConns()
			task.spawn(function()
				pcall(function()
					if setfpscap then
						setfpscap(999)
					end
				end)
				pcall(function()
					local s = settings()
					s.Rendering.QualityLevel = Enum.QualityLevel.Level01
					s.Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
				end)
				RecordAndSet(Lighting, "GlobalShadows", false)
				RecordAndSet(Lighting, "FogEnd", 9e9)
				RecordAndSet(Lighting, "FogStart", 9e9)
				RecordAndSet(Lighting, "ShadowSoftness", 0)
				RecordAndSet(Lighting, "EnvironmentDiffuseScale", 0)
				RecordAndSet(Lighting, "EnvironmentSpecularScale", 0)

				local terrain = workspace:FindFirstChildOfClass("Terrain")
				if terrain then
					RecordAndSet(terrain, "Decoration", false)
					RecordAndSet(terrain, "WaterWaveSize", 0)
					RecordAndSet(terrain, "WaterWaveSpeed", 0)
					RecordAndSet(terrain, "WaterReflectance", 0)
					RecordAndSet(terrain, "WaterTransparency", 1)
					RecordAndSet(terrain, "WaterColor", Color3.fromRGB(245, 245, 245))
				end

				local function WatchContainer(container)
					table.insert(
						ultraConns,
						container.DescendantAdded:Connect(function(child)
							if Config.UltraFPSBoost and myGen == ultraGeneration then
								task.defer(function()
									if Config.UltraFPSBoost then
										pcall(ApplyUltraToInstance, child)
									end
								end)
							end
						end)
					)
				end

				WatchContainer(workspace)
				WatchContainer(Lighting)

				local count = 0
				for _, container in ipairs({ Lighting, workspace }) do
					for _, desc in ipairs(container:GetDescendants()) do
						if myGen ~= ultraGeneration or not Config.UltraFPSBoost then
							return
						end
						pcall(ApplyUltraToInstance, desc)
						count = count + 1
						if count % 300 == 0 then
							task.wait()
						end
					end
				end

				pcall(function()
					collectgarbage("collect")
				end)
			end)
		end

		Tabs.Player:AddToggle("UltraFPSBoostToggle", {
			Title = "Ultra FPS Boost",
			Default = Config.UltraFPSBoost,
			Callback = function(Value)
				Config.UltraFPSBoost = Value
				SaveConfig()
				if Value then
					EnableUltraFPSBoost()
				else
					RestoreUltraFPSBoost()
				end
			end,
		})

		if Config.UltraFPSBoost then
			EnableUltraFPSBoost()
		end
	end)()

	do
		local fakeConns = {}
		local hookedLabels = setmetatable({}, { __mode = "k" })
		local origLabelTexts = setmetatable({}, { __mode = "k" })
		local lastFakeTexts = setmetatable({}, { __mode = "k" })
		local updatingLabels = setmetatable({}, { __mode = "k" })
		local hookedBars = setmetatable({}, { __mode = "k" })
		local origBarSizes = setmetatable({}, { __mode = "k" })
		local updatingBars = setmetatable({}, { __mode = "k" })

		local FAKE_RAW = "99999999"
		local FAKE_FORMATTED = "99,999,999"

		local function ComputeFakeTextForKind(kind, baseRealText)
			if kind == "Cash" or kind == "Gems" or kind == "Tickets" or kind == "Orbs" then
				return FAKE_FORMATTED
			elseif kind == "LevelBar" then
				local src = tostring(baseRealText or "")
				local replaced, count = string.gsub(src, "^(%s*[Ll]evel%s*:%s*)[%d,]+", "%1" .. FAKE_RAW, 1)
				replaced = string.gsub(replaced, "%[[%d,%s]+/[%d,%s]+%]", "[" .. FAKE_RAW .. "/" .. FAKE_RAW .. "]")
				replaced = string.gsub(replaced, "([%d,]+)%s*/%s*([%d,]+)", FAKE_RAW .. "/" .. FAKE_RAW)
				if count > 0 then
					return replaced
				end
				return "Level: " .. FAKE_RAW .. " [" .. FAKE_RAW .. "/" .. FAKE_RAW .. "]"
			elseif kind == "ExpOnly" then
				local src = tostring(baseRealText or "")
				local replaced, count = string.gsub(src, "[%d,]+%s*/%s*[%d,]+", FAKE_RAW .. "/" .. FAKE_RAW, 1)
				if count > 0 then
					return replaced
				end
				return FAKE_RAW .. "/" .. FAKE_RAW
			elseif kind == "LevelRaw" then
				return FAKE_RAW
			end
			return nil
		end

		local function IsInsidePopupMenu(inst, mainGui)
			local cur = inst.Parent
			while cur and cur ~= mainGui do
				local n = cur.Name
				if n == "Menu" or n == "Fishing" or n == "Dialogue" or n == "Shop" or n == "Quest" or n == "Index" then
					return true
				end
				cur = cur.Parent
			end
			return false
		end

		local function ClassifyStatLabel(lbl, mainGui)
			if not lbl or not lbl:IsA("TextLabel") then
				return nil
			end
			if IsInsidePopupMenu(lbl, mainGui) then
				return nil
			end

			local mainFrame = mainGui:FindFirstChild("Main")
			local statsFrame = (mainFrame and mainFrame:FindFirstChild("Stats")) or mainGui:FindFirstChild("Stats")
			if statsFrame and lbl:IsDescendantOf(statsFrame) then
				local cur = lbl
				while cur and cur.Parent ~= statsFrame do
					cur = cur.Parent
				end
				if cur then
					local entryLower = string.lower(cur.Name)
					if string.find(entryLower, "cash", 1, true) or string.find(entryLower, "money", 1, true) or string.find(entryLower, "coin", 1, true) then
						return "Cash"
					elseif string.find(entryLower, "crystal", 1, true) or string.find(entryLower, "gem", 1, true) or string.find(entryLower, "diamond", 1, true) then
						return "Gems"
					elseif string.find(entryLower, "ticket", 1, true) then
						return "Tickets"
					elseif string.find(entryLower, "orb", 1, true) or string.find(entryLower, "essence", 1, true) then
						return "Orbs"
					end
				end
			end

			local rawText = tostring(origLabelTexts[lbl] or lbl.Text or "")
			local lowerText = string.lower(rawText)
			if
				string.find(lowerText, "unlock", 1, true)
				or string.find(lowerText, "friend", 1, true)
				or string.find(lowerText, "boost", 1, true)
				or string.find(lowerText, "luck", 1, true)
			then
				return nil
			end

			if string.match(lowerText, "^%s*level%s*:%s*[%d,]+") then
				return "LevelBar"
			end

			local fullLower = string.lower(lbl:GetFullName())
			local isBottomLeftHud = lbl.AbsolutePosition.X <= 420
			local hasDigit = string.find(rawText, "%d") ~= nil

			if
				(string.find(fullLower, "level", 1, true) or string.find(fullLower, "exp", 1, true) or string.find(fullLower, "xp", 1, true))
				and string.match(lowerText, "^[%s%[]*[%d,]+%s*/%s*[%d,]+[%s%]]*$")
			then
				return "ExpOnly"
			end

			if ((mainFrame and lbl:IsDescendantOf(mainFrame)) or isBottomLeftHud) and hasDigit then
				if string.find(fullLower, "cash", 1, true) or string.find(fullLower, "money", 1, true) or string.find(fullLower, "coin", 1, true) then
					return "Cash"
				elseif string.find(fullLower, "crystal", 1, true) or string.find(fullLower, "gem", 1, true) or string.find(fullLower, "diamond", 1, true) then
					return "Gems"
				elseif string.find(fullLower, "ticket", 1, true) then
					return "Tickets"
				elseif string.find(fullLower, "essenceorb", 1, true) or string.find(fullLower, "essence", 1, true) or string.find(fullLower, ".orb", 1, true) then
					return "Orbs"
				elseif string.find(fullLower, ".level", 1, true) and not isBottomLeftHud then
					return "LevelRaw"
				end
			end

			return nil
		end

		local function HookExpFillBarNearLabel(lbl)
			local container = lbl and lbl.Parent
			if not container or not container:IsA("GuiObject") then
				return
			end
			for _, child in ipairs(container:GetChildren()) do
				if child:IsA("Frame") then
					local cLower = string.lower(child.Name)
					local sz = child.Size
					local isNameMatch = string.find(cLower, "bar", 1, true)
						or string.find(cLower, "fill", 1, true)
						or string.find(cLower, "exp", 1, true)
						or string.find(cLower, "xp", 1, true)
						or string.find(cLower, "progress", 1, true)
					local isShapeMatch = child.BackgroundTransparency < 0.85
						and sz.X.Offset == 0
						and sz.X.Scale >= 0
						and sz.X.Scale <= 1
						and sz.Y.Scale >= 0.6
					if isNameMatch or isShapeMatch then
						if origBarSizes[child] == nil then
							origBarSizes[child] = sz
						end
						local baseSz = origBarSizes[child]
						local fullSz = UDim2.new(1, 0, baseSz.Y.Scale, baseSz.Y.Offset)
						if child.Size ~= fullSz then
							updatingBars[child] = true
							child.Size = fullSz
							updatingBars[child] = false
						end
						if not hookedBars[child] then
							hookedBars[child] = true
							local bConn = child:GetPropertyChangedSignal("Size"):Connect(function()
								if updatingBars[child] or not Config.FakeStats then
									return
								end
								local curSz = child.Size
								local targetSz = UDim2.new(1, 0, curSz.Y.Scale, curSz.Y.Offset)
								if curSz ~= targetSz then
									origBarSizes[child] = curSz
									updatingBars[child] = true
									child.Size = targetSz
									updatingBars[child] = false
								end
							end)
							table.insert(fakeConns, bConn)
						end
					end
				end
			end
		end

		local function ApplyFakeToSingleLabel(lbl, kind)
			if not lbl or not lbl.Parent or not kind then
				return
			end
			if kind == "LevelBar" or kind == "ExpOnly" then
				HookExpFillBarNearLabel(lbl)
			end
			if origLabelTexts[lbl] == nil then
				origLabelTexts[lbl] = lbl.Text
			end
			local newText = ComputeFakeTextForKind(kind, origLabelTexts[lbl])
			if newText and lbl.Text ~= newText then
				updatingLabels[lbl] = true
				lastFakeTexts[lbl] = newText
				lbl.Text = newText
				updatingLabels[lbl] = false
			elseif newText then
				lastFakeTexts[lbl] = newText
			end

			if not hookedLabels[lbl] then
				hookedLabels[lbl] = kind
				local conn = lbl:GetPropertyChangedSignal("Text"):Connect(function()
					if updatingLabels[lbl] or not Config.FakeStats then
						return
					end
					local curText = lbl.Text
					if curText ~= lastFakeTexts[lbl] then
						origLabelTexts[lbl] = curText
						local refreshed = ComputeFakeTextForKind(hookedLabels[lbl], origLabelTexts[lbl])
						if refreshed and lbl.Text ~= refreshed then
							updatingLabels[lbl] = true
							lastFakeTexts[lbl] = refreshed
							lbl.Text = refreshed
							updatingLabels[lbl] = false
						end
					end
				end)
				table.insert(fakeConns, conn)
			else
				hookedLabels[lbl] = kind
			end
		end

		local function RefreshAllFakeStats()
			if not Config.FakeStats then
				return
			end
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			local mg = (pg and pg:FindFirstChild("MainGui")) or MainGui
			if not mg then
				return
			end
			for _, desc in ipairs(mg:GetDescendants()) do
				if desc:IsA("TextLabel") then
					local kind = hookedLabels[desc] or ClassifyStatLabel(desc, mg)
					if kind then
						ApplyFakeToSingleLabel(desc, kind)
					end
				end
			end
		end

		local function EnableFakeStats()
			for _, c in ipairs(fakeConns) do
				pcall(function()
					c:Disconnect()
				end)
			end
			table.clear(fakeConns)
			table.clear(hookedLabels)
			table.clear(hookedBars)

			RefreshAllFakeStats()

			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			if pg then
				local mg = pg:FindFirstChild("MainGui")
				if mg then
					local dConn = mg.DescendantAdded:Connect(function(desc)
						if not Config.FakeStats then
							return
						end
						if desc:IsA("TextLabel") then
							task.defer(function()
								if Config.FakeStats and desc and desc.Parent then
									local kind = ClassifyStatLabel(desc, mg)
									if kind then
										ApplyFakeToSingleLabel(desc, kind)
									end
								end
							end)
						end
					end)
					table.insert(fakeConns, dConn)
				end

				local pgConn = pg.ChildAdded:Connect(function(child)
					if Config.FakeStats and child.Name == "MainGui" then
						task.delay(0.3, function()
							if Config.FakeStats then
								EnableFakeStats()
							end
						end)
					end
				end)
				table.insert(fakeConns, pgConn)
			end
		end

		local function DisableFakeStats()
			for _, c in ipairs(fakeConns) do
				pcall(function()
					c:Disconnect()
				end)
			end
			table.clear(fakeConns)
			table.clear(hookedLabels)
			table.clear(hookedBars)

			for lbl, orig in pairs(origLabelTexts) do
				pcall(function()
					if lbl and lbl.Parent then
						updatingLabels[lbl] = true
						lbl.Text = orig
						updatingLabels[lbl] = false
					end
				end)
			end
			for bar, origSz in pairs(origBarSizes) do
				pcall(function()
					if bar and bar.Parent then
						updatingBars[bar] = true
						bar.Size = origSz
						updatingBars[bar] = false
					end
				end)
			end
			table.clear(origLabelTexts)
			table.clear(lastFakeTexts)
			table.clear(origBarSizes)
		end

		Tabs.Player:AddToggle("FakeStatsToggle", {
			Title = "Fake Stats",
			Default = Config.FakeStats,
			Callback = function(Value)
				Config.FakeStats = Value
				SaveConfig()
				if Value then
					EnableFakeStats()
				else
					DisableFakeStats()
				end
			end,
		})

		if Config.FakeStats then
			task.spawn(function()
				task.wait(0.8)
				if Config.FakeStats then
					EnableFakeStats()
				end
			end)
		end
	end

	do
		local CoreGui = game:GetService("CoreGui")
		local screenOverlay = CoreGui:FindFirstChild("StarCrow_ScreenOverlay")
		if screenOverlay then
			pcall(function()
				screenOverlay:Destroy()
			end)
		end
		screenOverlay = Instance.new("ScreenGui")
		screenOverlay.Name = "StarCrow_ScreenOverlay"
		screenOverlay.IgnoreGuiInset = true
		screenOverlay.ResetOnSpawn = false
		screenOverlay.DisplayOrder = -100
		screenOverlay.Enabled = false
		pcall(function()
			screenOverlay.Parent = CoreGui
		end)
		if not screenOverlay.Parent then
			screenOverlay.Parent = LocalPlayer:WaitForChild("PlayerGui")
		end

		local screenFrame = Instance.new("Frame")
		screenFrame.Size = UDim2.fromScale(1, 1)
		screenFrame.BackgroundColor3 = Color3.new(0, 0, 0)
		screenFrame.BackgroundTransparency = 0
		screenFrame.BorderSizePixel = 0
		screenFrame.Active = false
		screenFrame.ZIndex = -1
		screenFrame.Parent = screenOverlay

		local function ensureFluentOnTop()
			pcall(function()
				if Fluent and Fluent.GUI then
					Fluent.GUI.DisplayOrder = 5000
				end
			end)
			pcall(function()
				local parentList = { game:GetService("CoreGui") }
				if gethui then
					table.insert(parentList, gethui())
				end
				for _, root in ipairs(parentList) do
					for _, g in ipairs(root:GetChildren()) do
						if g:IsA("ScreenGui") and g ~= screenOverlay and g.Name ~= "StarCrow_ScreenOverlay" and g.Name ~= "StarCrow_LogoGui" then
							g.DisplayOrder = 5000
						end
					end
				end
			end)
		end

		local function updateScreenOverlay()
			screenOverlay.Enabled = Config.BlackScreen == true
			if Config.BlackScreen then
				ensureFluentOnTop()
			end
		end

		Tabs.Player:AddToggle("BlackScreenToggle", {
			Title = "Black Screen",
			Default = Config.BlackScreen,
			Callback = function(Value)
				Config.BlackScreen = Value
				SaveConfig()
				updateScreenOverlay()
			end,
		})

		if Config.BlackScreen then
			updateScreenOverlay()
		end

		local gameUiHideState = { items = {} }
		local function rememberGameUiState(inst)
			if not inst or gameUiHideState.items[inst] then
				return
			end
			gameUiHideState.items[inst] = {
				visible = inst:IsA("GuiObject") and inst.Visible or nil,
				enabled = inst:IsA("LayerCollector") and inst.Enabled or nil,
			}
		end

		local function RequestHideUI()
			local pGui = LocalPlayer:FindFirstChild("PlayerGui")
			local mGui = pGui and pGui:FindFirstChild("MainGui")
			if not mGui then
				return
			end
			for _, item in ipairs(mGui:GetChildren()) do
				if item.Name ~= "Fishing" then
					rememberGameUiState(item)
					if item:IsA("GuiObject") then
						item.Visible = false
					elseif item:IsA("LayerCollector") then
						item.Enabled = false
					end
				end
			end
		end

		local function RequestShowUI()
			for key, entry in pairs(gameUiHideState.items) do
				if key and key.Parent then
					if key:IsA("GuiObject") and entry.visible ~= nil then
						key.Visible = entry.visible
					end
					if key:IsA("LayerCollector") and entry.enabled ~= nil then
						key.Enabled = entry.enabled
					end
				end
			end
		end

		local mainGuiConn = nil
		local function SetupHideUIWatcher()
			local pGui = LocalPlayer:FindFirstChild("PlayerGui")
			local mGui = pGui and pGui:FindFirstChild("MainGui")
			if mGui and not mainGuiConn then
				mainGuiConn = mGui.ChildAdded:Connect(function(item)
					if Config.HideGameUI and item.Name ~= "Fishing" then
						task.wait()
						rememberGameUiState(item)
						if item:IsA("GuiObject") then
							item.Visible = false
						elseif item:IsA("LayerCollector") then
							item.Enabled = false
						end
					end
				end)
			end
		end

		Tabs.Player:AddToggle("HideGameUIToggle", {
			Title = "Hide Game UI",
			Default = Config.HideGameUI,
			Callback = function(Value)
				Config.HideGameUI = Value
				SaveConfig()
				if Value then
					RequestHideUI()
					SetupHideUIWatcher()
				else
					RequestShowUI()
				end
			end,
		})

		if Config.HideGameUI then
			task.spawn(function()
				task.wait(1)
				if Config.HideGameUI then
					RequestHideUI()
					SetupHideUIWatcher()
				end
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

	do
		Tabs.Teleport:AddSection("Secret Rod")

		local secretRodOptions = GetSecretRodNames and GetSecretRodNames() or { "Anchorbound Rod", "Ascendant Bamboo Rod", "Blazeshark Rod", "Demonic Rod", "Kraken Rod", "Legacy Rod", "Lifebloom Rod" }
		local selectedSecretRodToTP = secretRodOptions[1] or "Anchorbound Rod"

		local SecretRodTPDropdown = Tabs.Teleport:AddDropdown("SelectSecretRodToTPDropdown", {
			Title = "Select Secret Rod",
			Values = secretRodOptions,
			Default = selectedSecretRodToTP,
			Multi = false,
			Callback = function(Value)
				selectedSecretRodToTP = Value or selectedSecretRodToTP
			end,
		})

		Tabs.Teleport:AddButton({
			Title = "Teleport To Secret Rod",
			Callback = function()
				if TeleportToSecretRod then
					TeleportToSecretRod(selectedSecretRodToTP)
				end
			end,
		})

		pcall(function()
			local folder = workspace:FindFirstChild("SecretRod")
			if folder then
				folder.ChildAdded:Connect(function()
					task.wait(0.5)
					pcall(function()
						if GetSecretRodNames and SecretRodTPDropdown then
							SecretRodTPDropdown:SetValues(GetSecretRodNames())
						end
					end)
				end)
			end
		end)
	end

	Tabs.Shop:AddSection("Selling")

	Tabs.Shop:AddToggle("AutoSellToggle", {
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

	Tabs.Shop:AddDropdown("AutoSellMethodDropdown", {
		Title = "Sell Method",
		Values = { "Spam", "Delay" },
		Default = (Config.AutoSellMethod == "Spam" or Config.AutoSellMethod == "Delay") and Config.AutoSellMethod or "Delay",
		Multi = false,
		Callback = function(Value)
			Config.AutoSellMethod = Value or "Delay"
			SaveConfig()
		end,
	})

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

	Tabs.Shop:AddButton({
		Title = "Sell All Fish",
		Callback = function()
			SellFish:FireServer("All")
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Sell One Fish",
		Callback = function()
			SellFish:FireServer("One")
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

	Tabs.Shop:AddSection("Craft Rod")

	do
		local rodList = GetCraftableRods()
		if Config.SelectedRod == "" and #rodList > 0 then
			Config.SelectedRod = rodList[1]
		end

		Tabs.Shop:AddDropdown("SelectRodDropdown", {
			Title = "Select Rod",
			Values = rodList,
			Default = Config.SelectedRod ~= "" and Config.SelectedRod or rodList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedRod = Value or ""
				SaveConfig()
			end,
		})
	end

	Tabs.Shop:AddToggle("AutoCraftRodToggle", {
		Title = "Auto Craft Rod",
		Default = Config.AutoCraftRod,
		Callback = function(Value)
			Config.AutoCraftRod = Value
			SaveConfig()
		end,
	})

	Tabs.Shop:AddButton({
		Title = "Craft Rod",
		Callback = function()
			if Config.SelectedRod ~= "" then
				CraftRodEvent:FireServer(Config.SelectedRod)
			end
		end,
	})

	Tabs.Shop:AddSection("Buy Rod")

	do
		local normalRodList = GetNormalBuyRodOptions()
		if Config.SelectedBuyRod ~= "" then
			Config.SelectedBuyRod = string.match(Config.SelectedBuyRod, "^(.-)%s+%-%s+") or Config.SelectedBuyRod
		end
		if
			(Config.SelectedBuyRod == "" or not table.find(normalRodList, Config.SelectedBuyRod))
			and #normalRodList > 0
		then
			Config.SelectedBuyRod = normalRodList[1]
		end

		Tabs.Shop:AddDropdown("SelectNormalBuyRodDropdown", {
			Title = "Select Rod",
			Values = normalRodList,
			Default = Config.SelectedBuyRod ~= "" and Config.SelectedBuyRod or normalRodList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedBuyRod = Value or ""
				SaveConfig()
			end,
		})
	end

	Tabs.Shop:AddButton({
		Title = "Buy Rod",
		Callback = function()
			if Config.SelectedBuyRod ~= "" then
				DoBuyRodByChoice(Config.SelectedBuyRod, "normal")
			end
		end,
	})

	Tabs.Shop:AddSection("Buy Secret Rod")

	do
		local secretRodList = GetSecretBuyRodOptions()
		if Config.SelectedSecretRod ~= "" then
			Config.SelectedSecretRod = string.match(Config.SelectedSecretRod, "^(.-)%s+%-%s+")
				or Config.SelectedSecretRod
		end
		if
			(Config.SelectedSecretRod == "" or not table.find(secretRodList, Config.SelectedSecretRod))
			and #secretRodList > 0
		then
			Config.SelectedSecretRod = secretRodList[1]
		end

		local secretRodDropdown = Tabs.Shop:AddDropdown("SelectSecretRodDropdown", {
			Title = "Select Secret Rod",
			Values = secretRodList,
			Default = Config.SelectedSecretRod ~= "" and Config.SelectedSecretRod or secretRodList[1],
			Multi = false,
			Callback = function(Value)
				Config.SelectedSecretRod = Value or ""
				SaveConfig()
			end,
		})

		local secretFolder = workspace:FindFirstChild("SecretRod")
		if secretFolder then
			secretFolder.ChildAdded:Connect(function()
				pcall(function()
					secretRodDropdown:SetValues(GetSecretBuyRodOptions())
				end)
			end)
		end
	end

	Tabs.Shop:AddButton({
		Title = "Buy Secret Rod",
		Callback = function()
			if Config.SelectedSecretRod ~= "" then
				DoBuyRodByChoice(Config.SelectedSecretRod, "secret")
			end
		end,
	})

	Tabs.ESP:AddSection("Players")

	Tabs.ESP:AddToggle("ESPPlayers", {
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

	Tabs.ESP:AddToggle("ESPSkills", {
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

	Tabs.ESP:AddSection("Entities")

	Tabs.ESP:AddToggle("ESPMaoshanToggle", {
		Title = "ESP Maoshan",
		Default = Config.ESPMaoshan,
		Callback = function(Value)
			Config.ESPMaoshan = Value
			SaveConfig()
			if not Value then
				clearEntityESP("Maoshan")
			end
		end,
	})

	Tabs.ESP:AddToggle("ESPTaoistToggle", {
		Title = "ESP Taoist",
		Default = Config.ESPTaoist,
		Callback = function(Value)
			Config.ESPTaoist = Value
			SaveConfig()
			if not Value then
				clearEntityESP("Taoist")
			end
		end,
	})

	Tabs.ESP:AddToggle("ESPGodSpiritToggle", {
		Title = "ESP God Spirit",
		Default = Config.ESPGodSpirit,
		Callback = function(Value)
			Config.ESPGodSpirit = Value
			SaveConfig()
			if not Value then
				clearEntityESP("GodSpirit")
			end
		end,
	})

	Tabs.ESP:AddToggle("ESPSecretRodToggle", {
		Title = "ESP Secret Rod",
		Default = Config.ESPSecretRod,
		Callback = function(Value)
			Config.ESPSecretRod = Value
			SaveConfig()
			if Value then
				task.spawn(updateSecretRodESP)
			else
				clearSecretRodESP()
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

	Tabs.Misc:AddSection("Dumb Guy")

	Tabs.Misc:AddToggle("AutoGiveFishToggle", {
		Title = "Auto Give Fish",
		Default = Config.AutoGiveFish,
		Callback = function(Value)
			Config.AutoGiveFish = Value
			SaveConfig()
		end,
	})

	Tabs.Settings:AddKeybind("ToggleUIKeybind", {
		Title = "Minimize UI Keybind",
		Mode = "Toggle",
		Default = "LeftControl",
		ChangedCallback = function(NewKey)
			local keyCode = typeof(NewKey) == "EnumItem" and NewKey
				or Enum.KeyCode[tostring(NewKey)]
				or Enum.KeyCode.LeftControl
			minimizeKey = keyCode
			Window.MinimizeKey = keyCode
		end,
	})

	Tabs.Settings:AddToggle("AutoExeToggle", {
		Title = "Auto Execute",
		Default = Config.AutoExe or false,
		Callback = function(Value)
			Config.AutoExe = Value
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

	Tabs.Settings:AddSection("Keybinds")

	Tabs.Settings:AddToggle("DisableAllKeybindsToggle", {
		Title = "Disable Keybinds",
		Default = Config.DisableAllKeybinds or false,
		Callback = function(Value)
			Config.DisableAllKeybinds = Value
			SaveConfig()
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

	Tabs.Settings:AddKeybind("FlyKeybind", {
		Title = "Fly Keybind",
		Mode = "Toggle",
		Default = Config.FlyKeybind or "F",
		Callback = function()
			if not Config.DisableAllKeybinds and Config.FlyKeybindEnabled ~= false then
				toggleFly()
			end
		end,
		ChangedCallback = function(NewKey)
			local keyCode = typeof(NewKey) == "EnumItem" and NewKey
				or Enum.KeyCode[tostring(NewKey):gsub("Enum%.KeyCode%.", "")]
			if keyCode then
				Config.FlyKeybind = keyCode.Name
				SaveConfig()
			end
		end,
	})

	local function getNoclipKey()
		local k = Config.NoclipKeybind or "J"
		if typeof(k) == "EnumItem" then
			return k
		end
		local name = tostring(k):gsub("Enum%.KeyCode%.", "")
		return Enum.KeyCode[name] or Enum.KeyCode.J
	end

	Tabs.Settings:AddKeybind("NoclipKeybind", {
		Title = "Noclip Keybind",
		Mode = "Toggle",
		Default = Config.NoclipKeybind or "J",
		Callback = function()
			if not Config.DisableAllKeybinds and Config.NoclipKeybindEnabled ~= false then
				toggleNoclip()
			end
		end,
		ChangedCallback = function(NewKey)
			local keyCode = typeof(NewKey) == "EnumItem" and NewKey
				or Enum.KeyCode[tostring(NewKey):gsub("Enum%.KeyCode%.", "")]
			if keyCode then
				Config.NoclipKeybind = keyCode.Name
				SaveConfig()
			end
		end,
	})

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if Config.DisableAllKeybinds then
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
		local hasQueuedTeleport = false
		local function QueueReExecute()
			if hasQueuedTeleport then
				return
			end
			if not (Config.AutoExe or Config.AutoHopSacredBeast or Config.AutoHopWeather) then
				return
			end
			local queueFn = (syn and syn.queue_on_teleport)
				or queue_on_teleport
				or (fluxus and fluxus.queue_on_teleport)
			if queueFn then
				hasQueuedTeleport = true
				pcall(function()
					queueFn([[
if not getgenv().StarCrowQueuedRan then
    getgenv().StarCrowQueuedRan = true
    repeat task.wait(0.5) until game:IsLoaded()
    repeat task.wait(0.5) until workspace:FindFirstChild("Terrain") and (#workspace:GetChildren() > 10)
    repeat task.wait(0.5) until game:GetService("Players").LocalPlayer and (game:GetService("Players").LocalPlayer.Character or game:GetService("Players").LocalPlayer.CharacterAdded:Wait())
    task.wait(2)
    loadstring(readfile("MoMoHub/Nghia.lua"))()
end
]])
				end)
			end
		end

		pcall(function()
			LocalPlayer.OnTeleport:Connect(function()
				QueueReExecute()
			end)
		end)

		local function GetWeatherList()
			local list = {}
			local clientMod = ReplicatedStorage:FindFirstChild("ClientModule")
			local wScript = clientMod and clientMod:FindFirstChild("Weather")
			local wFolder = wScript and wScript:FindFirstChild("Weather")
			if wFolder then
				for _, child in ipairs(wFolder:GetChildren()) do
					if child:IsA("ModuleScript") or child:IsA("Folder") then
						local lName = string.lower(child.Name)
						if lName ~= "clear" and not string.find(lName, "blood", 1, true) then
							table.insert(list, child.Name)
						end
					end
				end
			end
			if #list == 0 then
				list = { "Rain", "Thunderstorm", "Snow", "Fog", "Windy", "Cloudy", "Solar Eclipse" }
			else
				table.sort(list)
			end
			return list
		end

		local VISITED_FILE = SAVE_FOLDER .. "/VisitedServers.json"
		local VISITED_EXPIRE_SEC = 300

		local function LoadVisitedServers()
			local visited = {}
			local now = os.time()
			pcall(function()
				if isfile(VISITED_FILE) then
					local decoded = HttpService:JSONDecode(readfile(VISITED_FILE))
					if type(decoded) == "table" then
						for jobId, ts in pairs(decoded) do
							if type(jobId) == "string" and tonumber(ts) and (now - tonumber(ts)) < VISITED_EXPIRE_SEC then
								visited[jobId] = tonumber(ts)
							end
						end
					end
				end
			end)
			if game.JobId and game.JobId ~= "" then
				visited[tostring(game.JobId)] = now
			end
			return visited
		end

		local function SaveVisitedServers(visited)
			pcall(function()
				if not isfolder(SAVE_FOLDER) then
					makefolder(SAVE_FOLDER)
				end
				writefile(VISITED_FILE, HttpService:JSONEncode(visited))
			end)
		end

		do
			local initVisited = LoadVisitedServers()
			SaveVisitedServers(initVisited)
		end

		local isHoppingServer = false

		function DoServerHop(mode)
			if isHoppingServer then
				return
			end
			isHoppingServer = true
			task.spawn(function()
				local placeId = game.PlaceId
				local curJobId = tostring(game.JobId or "")
				local requestFn = (syn and syn.request)
					or (http and http.request)
					or http_request
					or (fluxus and fluxus.request)
					or request
				local targetServer = nil

				local isLow
				if mode == "random" then
					isLow = (math.random(1, 2) == 1)
				else
					isLow = (mode == "low")
				end
				local visited = LoadVisitedServers()
				SaveVisitedServers(visited)
				local friendJobIds = {}
				pcall(function()
					local friends = LocalPlayer:GetFriendsOnline(200)
					if type(friends) == "table" then
						for _, f in ipairs(friends) do
							if type(f) == "table" and f.GameId and tostring(f.GameId) ~= "" then
								friendJobIds[tostring(f.GameId)] = true
							end
						end
					end
				end)

				pcall(function()
					local desc = "Searching for a server..."
					if mode == "low" or (mode == "random" and isLow) then
						desc = "Searching for low player server..."
					elseif mode == "normal" or (mode == "random" and not isLow) then
						desc = "Searching for crowded server..."
					end
					Fluent:Notify({
						Title = "Server Hop",
						Content = desc,
						Duration = 4,
					})
				end)

				local cursor = ""
				local attempts = 0
				local maxAttempts = isLow and 10 or 5
				local sortOrder = isLow and "Asc" or "Desc"
				local allValidServers = {}

				while attempts < maxAttempts and not targetServer do
					attempts = attempts + 1
					local url = "https://games.roblox.com/v1/games/"
						.. tostring(placeId)
						.. "/servers/Public?sortOrder="
						.. sortOrder
						.. "&limit=100"
					if cursor ~= "" then
						url = url .. "&cursor=" .. cursor
					end

					local raw = nil
					if requestFn then
						local ok, res = pcall(requestFn, { Url = url, Method = "GET" })
						if ok and res and res.Body then
							raw = res.Body
						end
					else
						local ok, res = pcall(game.HttpGet, game, url)
						if ok then
							raw = res
						end
					end

					if raw then
						local data = nil
						pcall(function()
							data = HttpService:JSONDecode(raw)
						end)
						if data and type(data.data) == "table" then
							local unvisitedServers = {}
							for _, s in ipairs(data.data) do
								local sid = type(s) == "table" and s.id and tostring(s.id) or ""
								if sid ~= "" and sid ~= curJobId and not friendJobIds[sid] then
									local playing = tonumber(s.playing) or 0
									local maxP = tonumber(s.maxPlayers) or 1
									if playing < maxP and playing > 0 then
										table.insert(allValidServers, s)
										if not visited[sid] then
											table.insert(unvisitedServers, s)
										end
									end
								end
							end
							if isLow then
								if #unvisitedServers > 0 then
									table.sort(unvisitedServers, function(a, b)
										return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
									end)
									targetServer = unvisitedServers[1]
									break
								end
							else
								if #unvisitedServers > 0 then
									table.sort(unvisitedServers, function(a, b)
										return (tonumber(a.playing) or 0) > (tonumber(b.playing) or 0)
									end)
									local topCount = math.min(#unvisitedServers, 5)
									targetServer = unvisitedServers[math.random(1, topCount)]
									break
								end
							end
							if data.nextPageCursor and data.nextPageCursor ~= "" then
								cursor = data.nextPageCursor
							else
								break
							end
						else
							break
						end
					else
						break
					end
					task.wait(0.25)
				end

				if not targetServer and #allValidServers > 0 then
					visited = {}
					if curJobId ~= "" then
						visited[curJobId] = os.time()
					end
					SaveVisitedServers(visited)
					if isLow then
						table.sort(allValidServers, function(a, b)
							return (tonumber(a.playing) or 0) < (tonumber(b.playing) or 0)
						end)
						targetServer = allValidServers[1]
					else
						table.sort(allValidServers, function(a, b)
							return (tonumber(a.playing) or 0) > (tonumber(b.playing) or 0)
						end)
						local topCount = math.min(#allValidServers, 5)
						targetServer = allValidServers[math.random(1, topCount)]
					end
				end

				if targetServer and targetServer.id then
					visited[tostring(targetServer.id)] = os.time()
					SaveVisitedServers(visited)
					QueueReExecute()
					pcall(function()
						Fluent:Notify({
							Title = "Server Hop",
							Content = "Found server with "
								.. tostring(targetServer.playing)
								.. " players! Teleporting...",
							Duration = 4,
						})
					end)
					task.wait(0.3)
					pcall(function()
						TeleportService:TeleportToPlaceInstance(placeId, targetServer.id, LocalPlayer)
					end)
					task.wait(5)
					isHoppingServer = false
					if Config.AutoHopSacredBeast or Config.AutoHopWeather or Config.AutoHopMerchant or Config.AutoHopGodSpirit then
						DoServerHop(mode)
					end
				else
					QueueReExecute()
					pcall(function()
						Fluent:Notify({
							Title = "Server Hop",
							Content = "Teleporting to random server...",
							Duration = 4,
						})
					end)
					task.wait(0.3)
					pcall(function()
						TeleportService:Teleport(placeId, LocalPlayer)
					end)
					task.wait(5)
					isHoppingServer = false
				end
			end)
		end

		Tabs.Server:AddSection("Server")

		Tabs.Server:AddButton({
			Title = "Rejoin",
			Callback = function()
				QueueReExecute()
				pcall(function()
					Fluent:Notify({
						Title = "Rejoin",
						Content = "Rejoining current server...",
						Duration = 3,
					})
				end)
				task.wait(0.3)
				TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
			end,
		})

		Tabs.Server:AddButton({
			Title = "Server Hop",
			Callback = function()
				DoServerHop("normal")
			end,
		})

		Tabs.Server:AddButton({
			Title = "Small Server",
			Callback = function()
				DoServerHop("low")
			end,
		})

		Tabs.Server:AddSection("JobId")

		local targetJobId = ""

		Tabs.Server:AddInput("JobIdInput", {
			Title = "JobId",
			Default = "",
			Placeholder = "Enter JobId...",
			Finished = false,
			Callback = function(Value)
				targetJobId = tostring(Value or ""):gsub("%s+", "")
			end,
		})

		Tabs.Server:AddButton({
			Title = "Join JobId",
			Callback = function()
				if targetJobId == "" then
					pcall(function()
						Fluent:Notify({
							Title = "Join JobId",
							Content = "Please enter a valid JobId",
							Duration = 3,
						})
					end)
					return
				end
				QueueReExecute()
				pcall(function()
					Fluent:Notify({
						Title = "Join JobId",
						Content = "Teleporting to " .. targetJobId .. "...",
						Duration = 3,
					})
				end)
				task.wait(0.3)
				TeleportService:TeleportToPlaceInstance(game.PlaceId, targetJobId, LocalPlayer)
			end,
		})

		Tabs.Server:AddButton({
			Title = "Copy Current JobId",
			Callback = function()
				local currentJobId = tostring(game.JobId or "")
				local copied = false
				pcall(function()
					if setclipboard then
						setclipboard(currentJobId)
						copied = true
					elseif toclipboard then
						toclipboard(currentJobId)
						copied = true
					elseif syn and syn.write_clipboard then
						syn.write_clipboard(currentJobId)
						copied = true
					end
				end)
				pcall(function()
					Fluent:Notify({
						Title = "Copy JobId",
						Content = copied and ("Copied: " .. currentJobId) or ("JobId: " .. currentJobId),
						Duration = 4,
					})
				end)
			end,
		})

		Tabs.Server:AddSection("Boss Hop")

		do
			local AutoHopSacredBeastToggleObj
			AutoHopSacredBeastToggleObj = Tabs.Server:AddToggle("AutoHopSacredBeastToggle", {
				Title = "Auto Hop Sacred Beast",
				Default = Config.AutoHopSacredBeast,
				Callback = function(Value)
					Config.AutoHopSacredBeast = Value
					SaveConfig()
					if Value then
						task.spawn(function()
							local ok, chuText = CheckChuTianjiaoDialogue(3.5)
							if not Config.AutoHopSacredBeast then
								return
							end
							local appeared = IsSacredBeastAppeared(chuText)
							local delaySec = Config.HopBossDelay or 5
							pcall(function()
								local msg = (chuText and chuText ~= "") and chuText or "No dialogue"
								if not appeared then
									msg = msg .. " | Hopping in " .. tostring(delaySec) .. "s..."
								end
								Fluent:Notify({
									Title = "Sacred Beast Hop",
									Content = msg,
									Duration = 6,
								})
							end)
							if appeared then
								Config.AutoHopSacredBeast = false
								SaveConfig()
								if AutoHopSacredBeastToggleObj then
									pcall(function()
										AutoHopSacredBeastToggleObj:SetValue(false)
									end)
								end
								local targetCF, islandName = GetSacredBeastIslandCFrame(chuText)
								local c = cachedChar or LocalPlayer.Character
								local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
								if targetCF and h then
									h.CFrame = targetCF
								end
								pcall(function()
									Fluent:Notify({
										Title = "Sacred Beast",
										Content = targetCF and ("Found Sacred Beast at " .. tostring(islandName) .. "! Teleporting...") or ("Sacred Beast appeared: " .. tostring(chuText)),
										Duration = 6,
									})
								end)
								task.spawn(function()
									NotifySacredBeastWebhook(chuText, islandName)
								end)
							else
								task.wait(delaySec)
								if Config.AutoHopSacredBeast and DoServerHop then
									DoServerHop("random")
								end
							end
						end)
					end
				end,
			})

			Tabs.Server:AddSlider("HopBossDelaySlider", {
				Title = "Delay Hop",
				Default = Config.HopBossDelay or 5,
				Min = 5,
				Max = 20,
				Rounding = 1,
				Callback = function(Value)
					Config.HopBossDelay = Value
					SaveConfig()
				end,
			})

			task.spawn(function()
				task.wait(2.5)
				if not Config.AutoHopSacredBeast then
					return
				end
				repeat
					task.wait(0.2)
				until (
						game:IsLoaded()
						and LocalPlayer.Character
						and (
							LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
							or LocalPlayer.Character:FindFirstChild("Head")
						)
					) or not Config.AutoHopSacredBeast
				if not Config.AutoHopSacredBeast then
					return
				end
				task.wait(1)
				local ok, chuText = CheckChuTianjiaoDialogue(3.5)
				if not Config.AutoHopSacredBeast then
					return
				end
				local appeared = IsSacredBeastAppeared(chuText)
				local delaySec = Config.HopBossDelay or 5
				pcall(function()
					local msg = (chuText and chuText ~= "") and chuText or "No dialogue"
					if not appeared then
						msg = msg .. " | Hopping in " .. tostring(delaySec) .. "s..."
					end
					Fluent:Notify({
						Title = "Sacred Beast Hop",
						Content = msg,
						Duration = 6,
					})
				end)
				if appeared then
					Config.AutoHopSacredBeast = false
					SaveConfig()
					if AutoHopSacredBeastToggleObj then
						pcall(function()
							AutoHopSacredBeastToggleObj:SetValue(false)
						end)
					end
					local targetCF, islandName = GetSacredBeastIslandCFrame(chuText)
					local c = cachedChar or LocalPlayer.Character
					local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
					if targetCF and h then
						h.CFrame = targetCF
					end
					pcall(function()
						Fluent:Notify({
							Title = "Sacred Beast",
							Content = targetCF and ("Found Sacred Beast at " .. tostring(islandName) .. "! Teleporting...") or ("Sacred Beast appeared: " .. tostring(chuText)),
							Duration = 6,
						})
					end)
					task.spawn(function()
						NotifySacredBeastWebhook(chuText, islandName)
					end)
				else
					task.wait(delaySec)
					if Config.AutoHopSacredBeast and DoServerHop then
						DoServerHop("random")
					end
				end
			end)
		end

		Tabs.Server:AddSection("Weather Hop")

		local AutoHopWeatherToggleObj
		AutoHopWeatherToggleObj = Tabs.Server:AddToggle("AutoHopWeatherToggle", {
			Title = "Auto Hop Weather",
			Default = Config.AutoHopWeather,
			Callback = function(Value)
				Config.AutoHopWeather = Value
				SaveConfig()
				if Value then
					task.spawn(function()
						local curWeather = tostring(workspace:GetAttribute("Weather") or "")
						local targetWeather = tostring(Config.SelectedWeather or "")
						if curWeather == "" then
							local startWait = os.clock()
							while (os.clock() - startWait) < 1.5 and curWeather == "" do
								curWeather = tostring(workspace:GetAttribute("Weather") or "")
								task.wait(0.1)
							end
						end
						if not Config.AutoHopWeather then
							return
						end
						if curWeather ~= "" and string.lower(curWeather) == string.lower(targetWeather) then
							Config.AutoHopWeather = false
							SaveConfig()
							if AutoHopWeatherToggleObj then
								pcall(function()
									AutoHopWeatherToggleObj:SetValue(false)
								end)
							end
							pcall(function()
								Fluent:Notify({
									Title = "Weather Hop",
									Content = "Already in target weather: " .. curWeather .. "! Auto Hop stopped.",
									Duration = 6,
								})
							end)
							task.spawn(function()
								SendWeatherWebhook(curWeather, "Current server has target weather: **" .. curWeather .. "**")
							end)
							return
						end
						local delaySec = Config.HopWeatherDelay or 5
						pcall(function()
							Fluent:Notify({
								Title = "Weather Hop",
								Content = "Current: "
									.. (curWeather ~= "" and curWeather or "Unknown")
									.. ". Target: "
									.. targetWeather
									.. ". Hopping in "
									.. tostring(delaySec)
									.. "s...",
								Duration = 5,
							})
						end)
						task.wait(delaySec)
						if Config.AutoHopWeather and DoServerHop then
							DoServerHop("random")
						end
					end)
				end
			end,
		})

		local weatherList = GetWeatherList()
		Tabs.Server:AddDropdown("SelectWeatherDropdown", {
			Title = "Select Weather",
			Values = weatherList,
			Default = Config.SelectedWeather,
			Multi = false,
			Callback = function(Value)
				Config.SelectedWeather = Value or "Thunderstorm"
				SaveConfig()
			end,
		})

		Tabs.Server:AddSlider("HopWeatherDelaySlider", {
			Title = "Delay Hop",
			Default = Config.HopWeatherDelay or 5,
			Min = 5,
			Max = 20,
			Rounding = 1,
			Callback = function(Value)
				Config.HopWeatherDelay = Value
				SaveConfig()
			end,
		})

		task.spawn(function()
			task.wait(2)
			if not Config.AutoHopWeather then
				return
			end
			repeat
				task.wait(0.2)
			until workspace:GetAttribute("Weather") or not Config.AutoHopWeather
			if not Config.AutoHopWeather then
				return
			end
			local curWeather = tostring(workspace:GetAttribute("Weather") or "")
			local targetWeather = tostring(Config.SelectedWeather or "")
			if curWeather ~= "" and string.lower(curWeather) == string.lower(targetWeather) then
				Config.AutoHopWeather = false
				SaveConfig()
				if AutoHopWeatherToggleObj then
					pcall(function()
						AutoHopWeatherToggleObj:SetValue(false)
					end)
				end
				pcall(function()
					Fluent:Notify({
						Title = "Weather Hop",
						Content = "Found target weather: " .. curWeather .. "! Auto Hop stopped.",
						Duration = 6,
					})
				end)
				task.spawn(function()
					SendWeatherWebhook(curWeather, "Found target weather: **" .. curWeather .. "**")
				end)
			else
				local delaySec = Config.HopWeatherDelay or 5
				pcall(function()
					Fluent:Notify({
						Title = "Weather Hop",
						Content = "Current: "
							.. (curWeather ~= "" and curWeather or "Unknown")
							.. ". Target: "
							.. targetWeather
							.. ". Hopping in "
							.. tostring(delaySec)
							.. "s...",
						Duration = 5,
					})
				end)
				task.wait(delaySec)
				if Config.AutoHopWeather then
					DoServerHop("random")
				end
			end
		end)

		local function ToHopMultiMap(list)
			local map = {}
			if type(list) == "table" then
				for _, v in ipairs(list) do
					map[v] = true
				end
			end
			return map
		end

		local function FindMatchingMerchant()
			local mInfo, tInfo, gList = FindSpecialEntities()
			for _, name in ipairs(Config.SelectedHopMerchants) do
				if name == "Maoshan" and mInfo and mInfo.pos then
					return { label = "Maoshan", pos = mInfo.pos, mInfo = mInfo, tInfo = tInfo, gList = gList }
				elseif name == "Taoist" and tInfo and tInfo.pos then
					return { label = "Taoist", pos = tInfo.pos, mInfo = mInfo, tInfo = tInfo, gList = gList }
				end
			end
			return nil
		end

		local function FindMatchingGodSpirit()
			local mInfo, tInfo, gList = FindSpecialEntities()
			local wanted = {}
			for _, colName in ipairs(Config.SelectedHopGodSpirits) do
				wanted[string.lower(colName)] = colName
			end
			for _, g in ipairs(gList) do
				local label = wanted[g.lower]
				if label and g.pos then
					return { label = label .. " God Spirit", pos = g.pos, mInfo = mInfo, tInfo = tInfo, gList = gList }
				end
			end
			return nil
		end

		local function RunEntityAutoHop(opts, isStartup)
			if not Config[opts.configKey] then
				return
			end
			if isStartup then
				task.wait(2.5)
				if not Config[opts.configKey] then
					return
				end
				repeat
					task.wait(0.2)
				until (
						game:IsLoaded()
						and LocalPlayer.Character
						and (
							LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
							or LocalPlayer.Character:FindFirstChild("Head")
						)
					) or not Config[opts.configKey]
				if not Config[opts.configKey] then
					return
				end
				task.wait(1)
			end
			local found = opts.findFn()
			if isStartup and not found then
				for _ = 1, 6 do
					if not Config[opts.configKey] then
						return
					end
					task.wait(0.25)
					found = opts.findFn()
					if found then
						break
					end
				end
			end
			if not Config[opts.configKey] then
				return
			end
			if found then
				Config[opts.configKey] = false
				SaveConfig()
				local toggleObj = opts.getToggle()
				if toggleObj then
					pcall(function()
						toggleObj:SetValue(false)
					end)
				end
				local c = cachedChar or LocalPlayer.Character
				local h = (c and c:FindFirstChild("HumanoidRootPart")) or cachedHrp
				if found.pos and h then
					h.CFrame = CFrame.new(found.pos + Vector3.new(0, 3, 0))
				end
				local isl = found.pos and GetNearestIslandName(found.pos) or "Unknown"
				pcall(function()
					Fluent:Notify({
						Title = opts.title,
						Content = "Found " .. found.label .. " at " .. isl .. "! Teleporting...",
						Duration = 6,
					})
				end)
				task.spawn(function()
					checkWebhookNotifications(found.mInfo, found.tInfo, found.gList or {})
				end)
			else
				local delaySec = Config[opts.delayKey] or 5
				pcall(function()
					Fluent:Notify({
						Title = opts.title,
						Content = opts.notFoundMsg .. " | Hopping in " .. tostring(delaySec) .. "s...",
						Duration = 5,
					})
				end)
				task.wait(delaySec)
				if Config[opts.configKey] and DoServerHop then
					DoServerHop("random")
				end
			end
		end

		Tabs.Server:AddSection("Merchant Hop")

		local AutoHopMerchantToggleObj
		local merchantHopOpts = {
			title = "Merchant Hop",
			configKey = "AutoHopMerchant",
			delayKey = "HopMerchantDelay",
			notFoundMsg = "No selected merchant spawned",
			findFn = FindMatchingMerchant,
			getToggle = function()
				return AutoHopMerchantToggleObj
			end,
		}

		AutoHopMerchantToggleObj = Tabs.Server:AddToggle("AutoHopMerchantToggle", {
			Title = "Auto Hop Merchant",
			Default = Config.AutoHopMerchant,
			Callback = function(Value)
				Config.AutoHopMerchant = Value
				SaveConfig()
				if Value then
					task.spawn(function()
						RunEntityAutoHop(merchantHopOpts, false)
					end)
				end
			end,
		})

		local merchantValidKeys = { "Maoshan", "Taoist" }
		Tabs.Server:AddDropdown("SelectHopMerchantDropdown", {
			Title = "Select Merchant",
			Values = merchantValidKeys,
			Default = ToHopMultiMap(Config.SelectedHopMerchants),
			Multi = true,
			Callback = function(Value)
				local picked = NormalizeHopSelection(Value, merchantValidKeys)
				if #picked > 0 then
					Config.SelectedHopMerchants = picked
					SaveConfig()
				end
			end,
		})

		Tabs.Server:AddSlider("HopMerchantDelaySlider", {
			Title = "Delay Hop",
			Default = Config.HopMerchantDelay or 5,
			Min = 5,
			Max = 20,
			Rounding = 1,
			Callback = function(Value)
				Config.HopMerchantDelay = Value
				SaveConfig()
			end,
		})

		task.spawn(function()
			RunEntityAutoHop(merchantHopOpts, true)
		end)

		Tabs.Server:AddSection("God Spirit Hop")

		local AutoHopGodSpiritToggleObj
		local godSpiritHopOpts = {
			title = "God Spirit Hop",
			configKey = "AutoHopGodSpirit",
			delayKey = "HopGodSpiritDelay",
			notFoundMsg = "No selected God Spirit spawned",
			findFn = FindMatchingGodSpirit,
			getToggle = function()
				return AutoHopGodSpiritToggleObj
			end,
		}

		AutoHopGodSpiritToggleObj = Tabs.Server:AddToggle("AutoHopGodSpiritToggle", {
			Title = "Auto Hop God Spirit",
			Default = Config.AutoHopGodSpirit,
			Callback = function(Value)
				Config.AutoHopGodSpirit = Value
				SaveConfig()
				if Value then
					task.spawn(function()
						RunEntityAutoHop(godSpiritHopOpts, false)
					end)
				end
			end,
		})

		local godSpiritValidKeys = { "Yellow", "Blue", "Green" }
		Tabs.Server:AddDropdown("SelectHopGodSpiritDropdown", {
			Title = "Select God Spirit",
			Values = godSpiritValidKeys,
			Default = ToHopMultiMap(Config.SelectedHopGodSpirits),
			Multi = true,
			Callback = function(Value)
				local picked = NormalizeHopSelection(Value, godSpiritValidKeys)
				if #picked > 0 then
					Config.SelectedHopGodSpirits = picked
					SaveConfig()
				end
			end,
		})

		Tabs.Server:AddSlider("HopGodSpiritDelaySlider", {
			Title = "Delay Hop",
			Default = Config.HopGodSpiritDelay or 5,
			Min = 5,
			Max = 20,
			Rounding = 1,
			Callback = function(Value)
				Config.HopGodSpiritDelay = Value
				SaveConfig()
			end,
		})

		task.spawn(function()
			RunEntityAutoHop(godSpiritHopOpts, true)
		end)
	end

	do
		Tabs.Webhook:AddSection("Webhook Settings")

		Tabs.Webhook:AddInput("WebhookUrlInput", {
			Title = "Webhook URL",
			Default = Config.WebhookUrl or "",
			Placeholder = "https://discord.com/api/webhooks/...",
			Numeric = false,
			Finished = false,
			Callback = function(Value)
				Config.WebhookUrl = tostring(Value or ""):gsub("%s+", "")
				Config.BossWebhookUrl = Config.WebhookUrl
				Config.WeatherWebhookUrl = Config.WebhookUrl
				SaveConfig()
			end,
		})

		Tabs.Webhook:AddSection("Notifications")

		Tabs.Webhook:AddToggle("WebhookSacredBeastToggle", {
			Title = "Sacred Beast Dialogue",
			Default = Config.WebhookSacredBeast,
			Callback = function(Value)
				Config.WebhookSacredBeast = Value
				SaveConfig()
			end,
		})


		Tabs.Webhook:AddToggle("WebhookWeatherToggle", {
			Title = "Weather",
			Default = Config.WebhookWeather,
			Callback = function(Value)
				Config.WebhookWeather = Value
				SaveConfig()
				if Value then
					local curW = tostring(workspace:GetAttribute("Weather") or "")
					CheckAndNotifyWeather(curW)
				end
			end,
		})

		Tabs.Webhook:AddToggle("WebhookMaoshanToggle", {
			Title = "Maoshan",
			Default = Config.WebhookMaoshan,
			Callback = function(Value)
				Config.WebhookMaoshan = Value
				SaveConfig()
			end,
		})

		Tabs.Webhook:AddToggle("WebhookTaoistToggle", {
			Title = "Taoist",
			Default = Config.WebhookTaoist,
			Callback = function(Value)
				Config.WebhookTaoist = Value
				SaveConfig()
			end,
		})

		Tabs.Webhook:AddToggle("WebhookGodSpiritToggle", {
			Title = "God Spirit",
			Default = Config.WebhookGodSpirit,
			Callback = function(Value)
				Config.WebhookGodSpirit = Value
				SaveConfig()
			end,
		})
	end

	Window:SelectTab(1)
end)()