--[[
	MELOW LIB  v1.0   (UI library buatan sendiri, tanpa download library lain)

	Tampilan : jendela gelap sudut membulat, logo kiri atas, tab pil horizontal di atas,
	           panel kiri = kontrol, panel kanan = "Status Server", floating icon kotak membulat.
	Warna    : neon biru - ungu - pink (dari logo Melow)

	PAKAI:
		local MelowLib = loadstring(game:HttpGet("LINK_RAW_FILE_INI"))()
		local Lib = MelowLib.new()
		local Window = Lib:CreateWindow({ Title = "Melow Hub", Subtitle = "v1.0", Theme = "Purple" })
		local Tab = Window:CreateTab({ Title = "Home" })
		Tab:CreateToggle({ Title = "ESP", Default = false, Callback = function(v) end })

	Elemen tab : CreateSection, CreateParagraph, CreateLabel, CreateToggle, CreateSlider,
	             CreateButton, CreateDropdown (Multi = true untuk banyak pilihan),
	             CreateInput / CreateTextbox, CreateKeybind
	Window     : CreateTab, CreateSeparator, CreateStatus, Notify, Toggle, SetVisible, Destroy
	Key system : Lib:CreateKeySystem -> CreateButton, CreateSocialButton, GetText, Notify, Destroy
	Theme      : "Purple" (default, warna logo), "Blue", "Pink", "Green", "Red", "Dark"
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")
local LocalPlayer = Players.LocalPlayer

local MelowLib = { Version = "1.0", Name = "Melow Hub", DefaultIcon = 14035312471 }
MelowLib.__index = MelowLib

-- ================= warna =================
local WHITE = Color3.new(1, 1, 1)
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local C = {
	BG = rgb(14, 14, 16), BAR = rgb(26, 26, 29), PANEL = rgb(21, 21, 24),
	ROW = rgb(38, 38, 42), ROW2 = rgb(52, 52, 58), PILL = rgb(80, 80, 86),
	TEXT = rgb(238, 238, 244), SUB = rgb(150, 150, 162), STROKE = rgb(52, 52, 60),
	TRACK = rgb(64, 64, 70), KNOB = rgb(232, 232, 238),
}
local THEMES = {
	Purple = { rgb(80, 170, 255), rgb(170, 130, 255), rgb(255, 150, 250) },
	Blue = { rgb(70, 200, 255), rgb(60, 140, 255), rgb(110, 110, 255) },
	Pink = { rgb(255, 130, 200), rgb(255, 90, 160), rgb(255, 180, 225) },
	Green = { rgb(90, 255, 170), rgb(50, 220, 120), rgb(170, 255, 120) },
	Red = { rgb(255, 120, 120), rgb(255, 60, 85), rgb(255, 160, 90) },
	Dark = { rgb(235, 235, 240), rgb(175, 175, 188), rgb(235, 235, 240) },
}
local function palette(name) return THEMES[name] or THEMES.Purple end
local function seq(p)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, p[1]), ColorSequenceKeypoint.new(0.5, p[2]), ColorSequenceKeypoint.new(1, p[3]),
	})
end

-- ================= helper =================
local V2 = Vector2.new
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r) return mk("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function plainStroke(o, color, th, tr)
	return mk("UIStroke", { Color = color or C.STROKE, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function grad(o, p, rot) return mk("UIGradient", { Color = seq(p), Rotation = rot or 0 }, o) end
local function gstroke(o, p, th)
	local s = mk("UIStroke", { Color = WHITE, Thickness = th or 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
	local g = grad(s, p, 35)
	return s, g
end
local function tween(o, t, props, style)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function randName(n)
	local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local t = {}
	for i = 1, n or 12 do
		local k = math.random(1, #chars)
		t[i] = chars:sub(k, k)
	end
	return table.concat(t)
end
local function assetUrl(id)
	if id == nil or id == "" then return "" end
	local s = tostring(id)
	if s:find("rbxassetid://", 1, true) or s:find("http", 1, true) then return s end
	if s:match("^%d+$") then return "rbxassetid://" .. s end
	return ""
end
local function newGui()
	local g = mk("ScreenGui", {
		Name = randName(14), ResetOnSpawn = false, DisplayOrder = 9999, IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	pcall(function()
		if syn and syn.protect_gui then syn.protect_gui(g) elseif protectgui then protectgui(g) end
	end)
	local ok = pcall(function() g.Parent = (gethui and gethui()) or CoreGui end)
	if not ok or not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
	return g
end
local function fmtNum(v, step)
	if step and step >= 1 then return tostring(math.floor(v + 0.5)) end
	return tostring(math.floor(v * 100 + 0.5) / 100)
end

-- ================= notifikasi =================
local function makeNotifier(gui, p)
	local host = mk("Frame", {
		AnchorPoint = V2(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromOffset(290, 400),
		BackgroundTransparency = 1, ZIndex = 200,
	}, gui)
	mk("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
	}, host)
	local n = 0
	return function(cfg)
		cfg = cfg or {}
		n += 1
		local f = mk("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.BAR,
			BorderSizePixel = 0, LayoutOrder = n, ZIndex = 201,
		}, host)
		corner(f, 10)
		gstroke(f, p, 1.4)
		mk("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 9), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
		mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, f)
		mk("TextLabel", {
			Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tostring(cfg.Title or MelowLib.Name),
			TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
			LayoutOrder = 1, ZIndex = 202,
		}, f)
		local body = tostring(cfg.Description or cfg.Text or cfg.Content or "")
		if body ~= "" then
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = body,
				TextColor3 = C.SUB, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 202,
			}, f)
		end
		task.delay(tonumber(cfg.Duration) or 3, function()
			if f.Parent then f:Destroy() end
		end)
	end
end

-- ================= constructor =================
function MelowLib.new()
	return setmetatable({ _windows = {}, _keys = {} }, MelowLib)
end

function MelowLib:Destroy()
	for _, w in ipairs(self._windows) do pcall(function() w:Destroy() end) end
	for _, k in ipairs(self._keys) do pcall(function() k:Destroy() end) end
end

-- ================= KEY SYSTEM =================
function MelowLib:CreateKeySystem(cfg)
	cfg = cfg or {}
	local p = palette(cfg.Theme)
	local KS = {}
	local gui = newGui()
	local notify = makeNotifier(gui, p)

	mk("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35,
		BorderSizePixel = 0, Active = true,
	}, gui)
	local card = mk("Frame", {
		AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 0),
		AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.BG, BorderSizePixel = 0,
	}, gui)
	corner(card, 14)
	gstroke(card, p, 1.8)
	mk("UIPadding", { PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 18), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, card)
	mk("UIListLayout", { Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, card)

	local logoBox = mk("Frame", { Size = UDim2.fromOffset(56, 56), BackgroundColor3 = C.BAR, BorderSizePixel = 0, LayoutOrder = 1 }, card)
	corner(logoBox, 12)
	mk("ImageLabel", {
		Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1,
		Image = assetUrl(cfg.Icon or MelowLib.DefaultIcon), ScaleType = Enum.ScaleType.Fit,
	}, logoBox)
	local title = mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = tostring(cfg.Title or "Authentication"),
		TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 20, LayoutOrder = 2,
	}, card)
	grad(title, p, 0)
	mk("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tostring(cfg.Subtitle or "Masukkan key untuk melanjutkan"),
		TextColor3 = C.SUB, Font = Enum.Font.Gotham, TextSize = 12, LayoutOrder = 3,
	}, card)

	local boxF = mk("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.ROW, BorderSizePixel = 0, LayoutOrder = 4 }, card)
	corner(boxF, 8)
	plainStroke(boxF, C.STROKE, 1)
	local box = mk("TextBox", {
		Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, Text = "",
		PlaceholderText = "Enter key...", PlaceholderColor3 = C.SUB, TextColor3 = C.TEXT, Font = Enum.Font.Gotham,
		TextSize = 13, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
	}, boxF)

	local btnHost = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 5 }, card)
	mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, btnHost)
	local socialHost = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 6 }, card)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
	}, socialHost)

	local btnOrder = 0
	function KS:CreateButton(c)
		c = c or {}
		btnOrder += 1
		local b = mk("TextButton", {
			Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = WHITE, Text = tostring(c.Description or c.Title or "Button"),
			TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, LayoutOrder = btnOrder,
		}, btnHost)
		corner(b, 8)
		grad(b, p, 0)
		b.Activated:Connect(function() if c.Callback then task.spawn(c.Callback) end end)
		return b
	end
	function KS:CreateSocialButton(c)
		c = c or {}
		local b = mk("TextButton", {
			Size = UDim2.fromOffset(100, 30), BackgroundColor3 = C.ROW, Text = tostring(c.Type or "Link"), TextColor3 = C.TEXT,
			Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, LayoutOrder = tonumber(c.Order) or 1,
		}, socialHost)
		corner(b, 8)
		plainStroke(b, C.STROKE, 1)
		b.Activated:Connect(function()
			if c.Link and setclipboard then pcall(setclipboard, tostring(c.Link)) end
			notify({ Title = tostring(c.Type or "Link"), Description = "Link disalin", Duration = 2 })
		end)
		return b
	end
	function KS:GetText() return box.Text end
	function KS:SetText(t) box.Text = tostring(t or "") end
	function KS:Notify(c) notify(c) end
	function KS:Destroy() if gui then gui:Destroy() gui = nil end end

	table.insert(self._keys, KS)
	return KS
end

-- ================= WINDOW =================
function MelowLib:CreateWindow(cfg)
	cfg = cfg or {}
	local p = palette(cfg.Theme)
	local W = { _tabs = {}, _conns = {}, _tweens = {}, _running = true, _statusRows = {} }

	local gui = newGui()
	W.Gui = gui
	local notify = makeNotifier(gui, p)
	function W:Notify(c) notify(c) end

	-- ukuran
	local WW, WH = 560, 420
	if typeof(cfg.Size) == "Vector2" then WW, WH = cfg.Size.X, cfg.Size.Y
	elseif typeof(cfg.Size) == "UDim2" then WW, WH = cfg.Size.X.Offset, cfg.Size.Y.Offset end
	WW, WH = math.max(WW, 420), math.max(WH, 320)

	local holder = mk("Frame", {
		AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WW, WH), BackgroundTransparency = 1,
	}, gui)
	local fitScale = mk("UIScale", { Scale = 1 }, holder)
	local function fit()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		fitScale.Scale = math.clamp(math.min(vp.X / (WW + 30), vp.Y / (WH + 30)), 0.45, 1.25)
	end
	fit()
	if workspace.CurrentCamera then
		table.insert(W._conns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))
	end

	local main = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BorderSizePixel = 0, ClipsDescendants = true }, holder)
	corner(main, 12)
	local popScale = mk("UIScale", { Scale = 1 }, main)
	do
		local _, sg = gstroke(main, p, 1.8)
		sg.Rotation = 0
		local spin = TweenService:Create(sg, TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Rotation = 360 })
		spin:Play()
		table.insert(W._tweens, spin)
	end

	-- ---------- top bar ----------
	local bar = mk("Frame", {
		Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 48), BackgroundColor3 = C.BAR, BorderSizePixel = 0, Active = true,
	}, main)
	corner(bar, 10)
	local iconId = cfg.Icon or MelowLib.DefaultIcon
	mk("ImageLabel", {
		Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1,
		Image = assetUrl(iconId), ScaleType = Enum.ScaleType.Fit,
	}, bar)
	local tabsFrame = mk("ScrollingFrame", {
		Position = UDim2.fromOffset(52, 0), Size = UDim2.new(1, -100, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.X,
	}, bar)
	mk("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabsFrame)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 8) }, tabsFrame)

	local minBtn = mk("TextButton", {
		AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = C.PILL,
		Text = "–", TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 18, AutoButtonColor = false,
	}, bar)
	corner(minBtn, 8)

	do -- geser jendela lewat top bar
		local dragging, startMouse, startPos
		table.insert(W._conns, bar.InputBegan:Connect(function(i)
			if isPress(i) then dragging, startMouse, startPos = true, i.Position, holder.Position end
		end))
		table.insert(W._conns, UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = (i.Position - startMouse) / fitScale.Scale
				holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end))
		table.insert(W._conns, UserInputService.InputEnded:Connect(function(i)
			if isPress(i) then dragging = false end
		end))
	end

	-- ---------- body ----------
	local cp = cfg.ConfigPanel
	local showStatus = not (type(cp) == "table" and cp.Enabled == false)
	local body = mk("Frame", { Position = UDim2.fromOffset(10, 66), Size = UDim2.new(1, -20, 1, -76), BackgroundTransparency = 1 }, main)
	local left = mk("Frame", {
		Size = showStatus and UDim2.new(0.5, -4, 1, 0) or UDim2.fromScale(1, 1), BackgroundColor3 = C.PANEL, BorderSizePixel = 0,
	}, body)
	corner(left, 10)
	plainStroke(left, C.STROKE, 1)

	local statusList
	if showStatus then
		local right = mk("Frame", {
			AnchorPoint = V2(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = C.PANEL, BorderSizePixel = 0,
		}, body)
		corner(right, 10)
		plainStroke(right, C.STROKE, 1)
		mk("TextLabel", {
			Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
			Text = tostring((type(cp) == "table" and cp.Title) or "Status Server"), TextColor3 = C.TEXT,
			Font = Enum.Font.GothamBold, TextSize = 14,
		}, right)
		local line = mk("Frame", { Position = UDim2.fromOffset(12, 34), Size = UDim2.new(1, -24, 0, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, right)
		grad(line, p, 0)
		statusList = mk("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, ScrollBarImageColor3 = p[2], CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, right)
		mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, statusList)
		mk("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }, statusList)

		-- judul (TitleConfig)
		local tc = cfg.TitleConfig
		local words = (type(tc) == "table" and tc.Words) or { tostring(cfg.Title or MelowLib.Name) }
		local useGrad = not (type(tc) == "table" and tc.Gradient == false)
		local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 1 }, statusList)
		mk("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
		}, row)
		for i, w in ipairs(words) do
			local text, colors = w, nil
			if type(w) == "table" then text, colors = w.Text, w.Colors end
			local l = mk("TextLabel", {
				Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = tostring(text),
				TextColor3 = WHITE, Font = Enum.Font.GothamBlack, TextSize = 22, LayoutOrder = i,
			}, row)
			if useGrad then
				mk("UIGradient", { Color = (type(colors) == "table" and colors[1]) and ColorSequence.new(colors[1], colors[2] or colors[1]) or seq(p) }, l)
			end
		end
		if cfg.Subtitle then
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Text = tostring(cfg.Subtitle), TextColor3 = C.SUB,
				Font = Enum.Font.Gotham, TextSize = 12, LayoutOrder = 2,
			}, statusList)
		end
	end

	local statusOrder = 10
	local function addStatus(label, value)
		if not statusList then return nil end
		statusOrder += 1
		local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.ROW, BorderSizePixel = 0, LayoutOrder = statusOrder }, statusList)
		corner(f, 8)
		mk("TextLabel", {
			Position = UDim2.fromOffset(10, 0), Size = UDim2.new(0.5, -10, 1, 0), BackgroundTransparency = 1, Text = tostring(label),
			TextColor3 = C.SUB, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		}, f)
		local v = mk("TextLabel", {
			AnchorPoint = V2(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0.5, -10, 1, 0), BackgroundTransparency = 1,
			Text = tostring(value or ""), TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
		}, f)
		local obj = {}
		function obj:Set(x) v.Text = tostring(x) end
		function obj:SetTitle(x) f:FindFirstChildOfClass("TextLabel").Text = tostring(x) end
		return obj
	end
	function W:CreateStatus(c)
		c = c or {}
		return addStatus(c.Title or c.Name or "Info", c.Description or c.Value or "")
	end

	if showStatus then
		local flags = type(cp) == "table" and cp or {}
		local profileRow, fpsRow, pingRow, playersRow, timeRow
		if flags.Profile ~= false then
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.ROW, BorderSizePixel = 0, LayoutOrder = 3 }, statusList)
			corner(f, 8)
			local av = mk("ImageLabel", { Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = C.BAR, BorderSizePixel = 0 }, f)
			corner(av, 16)
			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and av.Parent then av.Image = img end
			end)
			mk("TextLabel", {
				Position = UDim2.fromOffset(48, 5), Size = UDim2.new(1, -56, 0, 18), BackgroundTransparency = 1, Text = LocalPlayer.DisplayName,
				TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, f)
			mk("TextLabel", {
				Position = UDim2.fromOffset(48, 23), Size = UDim2.new(1, -56, 0, 16), BackgroundTransparency = 1, Text = "@" .. LocalPlayer.Name,
				TextColor3 = C.SUB, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, f)
		end
		if flags.Fps ~= false then fpsRow = addStatus("FPS", "-") end
		if flags.Ping ~= false then pingRow = addStatus("Ping", "-") end
		playersRow = addStatus("Players", "-")
		timeRow = addStatus("Waktu main", "00:00")
		if flags.Theme then addStatus("Theme", tostring(cfg.Theme or "Purple")) end

		local frames, last, fps = 0, os.clock(), 0
		table.insert(W._conns, RunService.Heartbeat:Connect(function()
			frames += 1
			local now = os.clock()
			if now - last >= 0.5 then
				fps = math.floor(frames / (now - last) + 0.5)
				frames, last = 0, now
			end
		end))
		local t0 = os.clock()
		task.spawn(function()
			while W._running do
				if fpsRow then fpsRow:Set(fps) end
				if pingRow then
					local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
					pingRow:Set(ok and (math.floor(v + 0.5) .. " ms") or "-")
				end
				playersRow:Set(#Players:GetPlayers() .. "/" .. Players.MaxPlayers)
				local s = math.floor(os.clock() - t0)
				timeRow:Set(string.format("%02d:%02d", s // 60, s % 60))
				task.wait(0.5)
			end
		end)
	end

	-- ---------- popup list (dropdown) ----------
	local popup
	local function closePopup()
		if popup then popup:Destroy() popup = nil end
	end
	local function openList(titleText, options, selected, multi, onPick)
		closePopup()
		popup = mk("TextButton", {
			Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Text = "",
			AutoButtonColor = false, ZIndex = 60,
		}, main)
		popup.Activated:Connect(closePopup)
		local h = math.min(math.max(#options, 1), 7) * 34 + 58
		local box = mk("Frame", {
			AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(math.min(320, WW - 40), h),
			BackgroundColor3 = C.PANEL, BorderSizePixel = 0, Active = true, ZIndex = 61,
		}, popup)
		corner(box, 12)
		gstroke(box, p, 1.4)
		mk("TextLabel", {
			Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 30), BackgroundTransparency = 1, Text = tostring(titleText),
			TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 62,
		}, box)
		local list = mk("ScrollingFrame", {
			Position = UDim2.fromOffset(8, 40), Size = UDim2.new(1, -16, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 62,
		}, box)
		mk("UIListLayout", { Padding = UDim.new(0, 4) }, list)
		local sel = {}
		if multi then
			for k in pairs(selected) do sel[k] = true end
		end
		for _, opt in ipairs(options) do
			local name = tostring(opt)
			local on = multi and sel[name] or (not multi and tostring(selected) == name)
			local b = mk("TextButton", {
				Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = on and C.ROW2 or C.ROW, Text = (multi and (on and "✓  " or "    ") or "") .. name,
				TextColor3 = on and p[2] or C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false, ZIndex = 63,
				TextXAlignment = multi and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
			}, list)
			corner(b, 8)
			if multi then mk("UIPadding", { PaddingLeft = UDim.new(0, 12) }, b) end
			b.Activated:Connect(function()
				if multi then
					sel[name] = not sel[name] or nil
					local isOn = sel[name] == true
					b.Text = (isOn and "✓  " or "    ") .. name
					b.TextColor3 = isOn and p[2] or C.TEXT
					b.BackgroundColor3 = isOn and C.ROW2 or C.ROW
					local out = {}
					for _, o in ipairs(options) do
						if sel[tostring(o)] then out[#out + 1] = o end
					end
					onPick(out)
				else
					closePopup()
					onPick(opt)
				end
			end)
		end
	end

	-- ---------- tab ----------
	local tabOrder = 0
	local function selectTab(tab)
		for _, t in ipairs(W._tabs) do
			local on = (t == tab)
			t._page.Visible = on
			t._grad.Enabled = on
			t._btn.BackgroundColor3 = on and WHITE or C.PILL
		end
		W._current = tab
	end

	function W:CreateSeparator(c)
		c = type(c) == "table" and c or { Text = c }
		tabOrder += 1
		mk("TextLabel", {
			Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
			Text = tostring(c.Text or c.Title or ""), TextColor3 = C.SUB, Font = Enum.Font.GothamBold, TextSize = 11,
			LayoutOrder = tabOrder,
		}, tabsFrame)
	end

	function W:CreateTab(c)
		c = c or {}
		local name = tostring(c.Title or c.Name or "Tab")
		tabOrder += 1
		local tab = { Name = name }
		local iconUrl = assetUrl(c.Icon)
		if iconUrl:find("rbxassetid://%d+") == nil then iconUrl = "" end

		local btn = mk("TextButton", {
			Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.PILL, Text = name,
			TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false, LayoutOrder = tabOrder,
		}, tabsFrame)
		corner(btn, 8)
		mk("UIPadding", { PaddingLeft = UDim.new(0, iconUrl ~= "" and 30 or 14), PaddingRight = UDim.new(0, 14) }, btn)
		local g = grad(btn, p, 0)
		g.Enabled = false
		if iconUrl ~= "" then
			mk("ImageLabel", { Position = UDim2.fromOffset(-22, 8), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Image = iconUrl }, btn)
		end

		local page = mk("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = p[2], CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
		}, left)
		mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
		mk("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }, page)

		tab._btn, tab._grad, tab._page = btn, g, page
		btn.Activated:Connect(function() selectTab(tab) end)
		W._tabs[#W._tabs + 1] = tab
		if #W._tabs == 1 then selectTab(tab) end
		function tab:Select() selectTab(tab) end

		local n = 0
		local function order() n += 1 return n end
		local function row(height)
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, height or 40), BackgroundColor3 = C.ROW, BorderSizePixel = 0, LayoutOrder = order() }, page)
			corner(f, 8)
			return f
		end
		local function label(parent, text, w)
			return mk("TextLabel", {
				Position = UDim2.fromOffset(12, 0), Size = UDim2.new(w or 1, -24, 1, 0), BackgroundTransparency = 1, Text = tostring(text),
				TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, parent)
		end

		function tab:CreateSection(sc)
			sc = type(sc) == "table" and sc or { Text = sc }
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = order() }, page)
			mk("TextLabel", {
				Size = UDim2.new(1, 0, 1, -6), BackgroundTransparency = 1, Text = tostring(sc.Text or sc.Title or ""):upper(),
				TextColor3 = C.SUB, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left,
			}, f)
			local line = mk("Frame", { AnchorPoint = V2(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, f)
			grad(line, p, 0)
			return {}
		end

		function tab:CreateParagraph(pc)
			pc = pc or {}
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.ROW, BorderSizePixel = 0, LayoutOrder = order() }, page)
			corner(f, 8)
			mk("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }, f)
			mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
			local t = mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = tostring(pc.Title or ""),
				TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1,
			}, f)
			local dText = tostring(pc.Description or pc.Desc or pc.Content or "")
			local d = mk("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = dText,
				TextColor3 = C.SUB, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = 2, Visible = dText ~= "",
			}, f)
			local obj = {}
			function obj:SetTitle(x) t.Text = tostring(x) end
			function obj:SetDescription(x) d.Text = tostring(x) d.Visible = tostring(x) ~= "" end
			obj.SetDesc = obj.SetDescription
			function obj:Set(x)
				x = type(x) == "table" and x or { Description = x }
				if x.Title then obj:SetTitle(x.Title) end
				local nd = x.Description or x.Desc or x.Content
				if nd ~= nil then obj:SetDescription(nd) end
			end
			obj.Update = obj.Set
			function obj:Destroy() f:Destroy() end
			return obj
		end

		function tab:CreateLabel(lc)
			lc = type(lc) == "table" and lc or { Text = lc }
			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = order() }, page)
			local l = mk("TextLabel", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tostring(lc.Text or lc.Title or ""), TextColor3 = C.SUB,
				Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
			}, f)
			local obj = {}
			function obj:Set(x) l.Text = tostring(x) end
			return obj
		end

		function tab:CreateToggle(tc)
			tc = tc or {}
			local state = (tc.Default == true) or (tc.Value == true)
			local f = row(40)
			label(f, tc.Title or tc.Name or "Toggle", 1)
			local circle = mk("Frame", {
				AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(24, 24),
				BackgroundColor3 = C.TRACK, BorderSizePixel = 0,
			}, f)
			corner(circle, 12)
			local cg = grad(circle, p, 45)
			cg.Enabled = false
			local dot = mk("Frame", {
				AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
				BackgroundColor3 = C.BG, BorderSizePixel = 0,
			}, circle)
			corner(dot, 6)
			local function paint(anim)
				circle.BackgroundColor3 = state and WHITE or C.TRACK
				cg.Enabled = state
				tween(dot, anim and 0.15 or 0, { Size = state and UDim2.fromOffset(10, 10) or UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
			end
			paint(false)
			local obj = {}
			local function set(v, silent)
				v = v and true or false
				if v == state then return end
				state = v
				paint(true)
				if not silent and tc.Callback then task.spawn(tc.Callback, state) end
			end
			local hit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3 }, f)
			hit.Activated:Connect(function() set(not state) end)
			function obj:Set(v, silent) set(v, silent) end
			function obj:Get() return state end
			function obj:Destroy() f:Destroy() end
			return obj
		end

		function tab:CreateButton(bc)
			bc = bc or {}
			local text = tostring(bc.Title or bc.Name or bc.Description or "Button")
			local sub = (bc.Title or bc.Name) and bc.Description and tostring(bc.Description) or nil
			local f = row(sub and 52 or 40)
			f.BackgroundColor3 = C.ROW
			local t = mk("TextLabel", {
				Position = UDim2.fromOffset(8, sub and 7 or 0), Size = UDim2.new(1, -16, 0, sub and 20 or 40), BackgroundTransparency = 1,
				Text = text, TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
			}, f)
			if sub then
				mk("TextLabel", {
					Position = UDim2.fromOffset(8, 27), Size = UDim2.new(1, -16, 0, 18), BackgroundTransparency = 1, Text = sub,
					TextColor3 = C.SUB, Font = Enum.Font.Gotham, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
				}, f)
			end
			local hit = mk("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3 }, f)
			hit.MouseEnter:Connect(function() tween(f, 0.12, { BackgroundColor3 = C.ROW2 }) end)
			hit.MouseLeave:Connect(function() tween(f, 0.12, { BackgroundColor3 = C.ROW }) end)
			hit.Activated:Connect(function()
				f.BackgroundColor3 = p[2]
				tween(f, 0.3, { BackgroundColor3 = C.ROW })
				if bc.Callback then task.spawn(bc.Callback) end
			end)
			local obj = {}
			function obj:SetTitle(x) t.Text = tostring(x) end
			function obj:Destroy() f:Destroy() end
			return obj
		end

		function tab:CreateSlider(sc)
			sc = sc or {}
			local min, max = tonumber(sc.Min) or 0, tonumber(sc.Max) or 100
			if max <= min then max = min + 1 end
			local step = tonumber(sc.Step or sc.Increment) or 1
			local suffix = tostring(sc.Suffix or "")
			local function snap(v)
				v = math.clamp(v, min, max)
				return math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
			end
			local value = snap(tonumber(sc.Default or sc.Value) or min)

			local f = mk("Frame", { Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = order() }, page)
			mk("TextLabel", {
				Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -70, 0, 20), BackgroundTransparency = 1, Text = tostring(sc.Title or sc.Name or "Slider"),
				TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, f)
			local vl = mk("TextLabel", {
				AnchorPoint = V2(1, 0), Position = UDim2.new(1, -4, 0, 2), Size = UDim2.fromOffset(66, 20), BackgroundTransparency = 1, Text = "",
				TextColor3 = C.SUB, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right,
			}, f)
			local trk = mk("Frame", { Position = UDim2.fromOffset(4, 32), Size = UDim2.new(1, -8, 0, 8), BackgroundColor3 = C.TRACK, BorderSizePixel = 0 }, f)
			corner(trk, 4)
			local fill = mk("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0 }, trk)
			corner(fill, 4)
			grad(fill, p, 0)
			local knob = mk("Frame", {
				AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(12, 20), BackgroundColor3 = C.KNOB,
				BorderSizePixel = 0, ZIndex = 3,
			}, trk)
			corner(knob, 5)
			local function render()
				local fr = (value - min) / (max - min)
				fill.Size = UDim2.fromScale(fr, 1)
				knob.Position = UDim2.fromScale(fr, 0.5)
				vl.Text = fmtNum(value, step) .. suffix
			end
			render()
			local dragging = false
			local function setFrom(input)
				local w = trk.AbsoluteSize.X
				if w <= 0 then return end
				local v = snap(min + math.clamp((input.Position.X - trk.AbsolutePosition.X) / w, 0, 1) * (max - min))
				if v ~= value then
					value = v
					render()
					if sc.Callback then task.spawn(sc.Callback, value) end
				end
			end
			local hit = mk("TextButton", { Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "", ZIndex = 4 }, f)
			hit.InputBegan:Connect(function(i)
				if isPress(i) then
					dragging = true
					page.ScrollingEnabled = false
					setFrom(i)
				end
			end)
			table.insert(W._conns, UserInputService.InputChanged:Connect(function(i)
				if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setFrom(i) end
			end))
			table.insert(W._conns, UserInputService.InputEnded:Connect(function(i)
				if dragging and isPress(i) then
					dragging = false
					page.ScrollingEnabled = true
				end
			end))
			local obj = {}
			function obj:Set(v, silent)
				value = snap(tonumber(v) or value)
				render()
				if not silent and sc.Callback then task.spawn(sc.Callback, value) end
			end
			function obj:Get() return value end
			function obj:Destroy() f:Destroy() end
			return obj
		end

		function tab:CreateDropdown(dc)
			dc = dc or {}
			local options = dc.Options or dc.Values or {}
			local multi = dc.Multi == true or dc.MultiSelect == true
			local selected
			if multi then
				selected = {}
				local d = dc.Default
				if type(d) == "table" then for _, v in ipairs(d) do selected[tostring(v)] = true end
				elseif d ~= nil then selected[tostring(d)] = true end
			else
				selected = dc.Default or dc.Value or options[1]
			end
			local f = row(40)
			label(f, dc.Title or dc.Name or "Dropdown", 0.5)
			local boxF = mk("TextButton", {
				AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.5, -4, 0, 28), BackgroundColor3 = C.BAR,
				Text = "", AutoButtonColor = false,
			}, f)
			corner(boxF, 7)
			plainStroke(boxF, C.STROKE, 1)
			local txt = mk("TextLabel", {
				Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -24, 1, 0), BackgroundTransparency = 1, Text = "",
				TextColor3 = C.TEXT, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, boxF)
			mk("TextLabel", {
				AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
				Text = "▾", TextColor3 = C.SUB, Font = Enum.Font.GothamBold, TextSize = 12,
			}, boxF)
			local function shown()
				if multi then
					local out = {}
					for _, o in ipairs(options) do if selected[tostring(o)] then out[#out + 1] = tostring(o) end end
					return #out > 0 and table.concat(out, ", ") or "-"
				end
				return selected ~= nil and tostring(selected) or "-"
			end
			txt.Text = shown()
			local function list()
				if not multi then return selected end
				local out = {}
				for _, o in ipairs(options) do if selected[tostring(o)] then out[#out + 1] = o end end
				return out
			end
			boxF.Activated:Connect(function()
				openList(dc.Title or dc.Name or "Pilih", options, selected, multi, function(v)
					if multi then
						selected = {}
						for _, o in ipairs(v) do selected[tostring(o)] = true end
					else
						selected = v
					end
					txt.Text = shown()
					if dc.Callback then task.spawn(dc.Callback, list()) end
				end)
			end)
			local obj = {}
			function obj:Set(v)
				if multi then
					selected = {}
					for _, o in ipairs(type(v) == "table" and v or { v }) do selected[tostring(o)] = true end
				else
					selected = v
				end
				txt.Text = shown()
			end
			function obj:Get() return list() end
			function obj:Refresh(newOptions)
				options = newOptions or options
				if not multi and selected == nil then selected = options[1] end
				txt.Text = shown()
			end
			function obj:Destroy() f:Destroy() end
			return obj
		end

		function tab:CreateInput(ic)
			ic = ic or {}
			local f = row(40)
			label(f, ic.Title or ic.Name or "Input", 0.5)
			local boxF = mk("Frame", {
				AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.5, -4, 0, 28), BackgroundColor3 = C.BAR, BorderSizePixel = 0,
			}, f)
			corner(boxF, 7)
			plainStroke(boxF, C.STROKE, 1)
			local box = mk("TextBox", {
				Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1, Text = tostring(ic.Default or ic.Value or ""),
				PlaceholderText = tostring(ic.Placeholder or ""), PlaceholderColor3 = C.SUB, TextColor3 = C.TEXT, Font = Enum.Font.Gotham,
				TextSize = 12, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
			}, boxF)
			box.FocusLost:Connect(function(enter)
				if ic.Callback then task.spawn(ic.Callback, box.Text, enter) end
			end)
			local obj = {}
			function obj:Set(v) box.Text = tostring(v) end
			function obj:Get() return box.Text end
			function obj:Destroy() f:Destroy() end
			return obj
		end
		tab.CreateTextbox = tab.CreateInput
		tab.CreateTextBox = tab.CreateInput

		function tab:CreateKeybind(kc)
			kc = kc or {}
			local key = kc.Default or Enum.KeyCode.F
			local f = row(40)
			label(f, kc.Title or kc.Name or "Keybind", 0.6)
			local b = mk("TextButton", {
				AnchorPoint = V2(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(90, 28), BackgroundColor3 = C.BAR,
				Text = key.Name, TextColor3 = C.TEXT, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false,
			}, f)
			corner(b, 7)
			plainStroke(b, C.STROKE, 1)
			local listening = false
			b.Activated:Connect(function()
				listening = true
				b.Text = "..."
			end)
			table.insert(W._conns, UserInputService.InputBegan:Connect(function(input, processed)
				if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
				if listening then
					listening = false
					key = input.KeyCode
					b.Text = key.Name
					if kc.OnChange then task.spawn(kc.OnChange, key) end
				elseif not processed and input.KeyCode == key then
					if kc.Callback then task.spawn(kc.Callback) end
				end
			end))
			local obj = {}
			function obj:Get() return key end
			return obj
		end

		return tab
	end

	-- ---------- toggle buka/tutup ----------
	local visible = true
	function W:SetVisible(v)
		visible = v and true or false
		holder.Visible = visible
		if visible then
			popScale.Scale = 0.92
			tween(popScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		else
			closePopup()
		end
	end
	function W:Toggle() W:SetVisible(not visible) end
	function W:IsVisible() return visible end
	function W:SelectTab(name)
		for _, t in ipairs(W._tabs) do if t.Name == name then selectTab(t) end end
	end
	minBtn.Activated:Connect(function() W:SetVisible(false) end)

	local toggleKey = cfg.ToggleKey
	if toggleKey == nil then toggleKey = Enum.KeyCode.RightShift end
	if toggleKey then
		table.insert(W._conns, UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == toggleKey then W:Toggle() end
		end))
	end

	-- ---------- floating icon (kotak membulat) ----------
	local fi = cfg.FloatingIcon
	if fi ~= false then
		local fsize = (type(fi) == "table" and tonumber(fi.Size)) or 52
		local fpos = (type(fi) == "table" and fi.Position) or UDim2.new(0, 16, 0.22, 0)
		local ib = mk("ImageButton", {
			Name = "FloatingIcon", Position = fpos, Size = UDim2.fromOffset(fsize, fsize), BackgroundColor3 = C.BG, BorderSizePixel = 0,
			AutoButtonColor = false, Image = "", Active = true, ZIndex = 90,
		}, gui)
		corner(ib, math.floor(fsize * 0.2))
		gstroke(ib, p, 1.6)
		local pad = math.floor(fsize * 0.12)
		local img = mk("ImageLabel", {
			Position = UDim2.fromOffset(pad, pad), Size = UDim2.new(1, -pad * 2, 1, -pad * 2), BackgroundTransparency = 1,
			Image = assetUrl((type(fi) == "table" and fi.Icon) or iconId), ScaleType = Enum.ScaleType.Fit, ZIndex = 91,
		}, ib)
		local fallback = mk("TextLabel", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "M", TextColor3 = WHITE, Font = Enum.Font.GothamBlack,
			TextSize = math.floor(fsize * 0.5), ZIndex = 90,
		}, ib)
		grad(fallback, p, 45)
		task.spawn(function()
			for _ = 1, 40 do
				if not img.Parent then return end
				if img.IsLoaded then
					fallback.Visible = false
					return
				end
				task.wait(0.25)
			end
		end)

		local dragging, moved, startMouse, startPos
		table.insert(W._conns, ib.InputBegan:Connect(function(i)
			if isPress(i) then dragging, moved, startMouse, startPos = true, false, i.Position, ib.Position end
		end))
		table.insert(W._conns, UserInputService.InputChanged:Connect(function(i)
			if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - startMouse
				if d.Magnitude > 6 then moved = true end
				if moved then
					ib.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end
		end))
		table.insert(W._conns, UserInputService.InputEnded:Connect(function(i)
			if dragging and isPress(i) then
				dragging = false
				if not moved then W:Toggle() end
			end
		end))
		W._icon = ib
	end

	function W:Destroy()
		W._running = false
		for _, c in ipairs(W._conns) do pcall(function() c:Disconnect() end) end
		for _, t in ipairs(W._tweens) do pcall(function() t:Cancel() end) end
		if gui then gui:Destroy() end
	end

	table.insert(self._windows, W)
	return W
end

return MelowLib
