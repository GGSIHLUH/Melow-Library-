--[[
    MelowLib v1.0  |  UI Library by Melow Hub
    Gaya: window gelap, tab bar geser di atas, 2 kolom (kiri/kanan) berisi group.
    Dokumentasi lengkap: lihat MelowLib_Docs.md  |  Contoh: MelowLib_Example.lua

    local Melow = loadstring(game:HttpGet("URL_MelowLib.lua"))()
    local Win   = Melow:CreateWindow({Title = "Melow Hub"})
    local Tab   = Win:CreateTab("Tab 1")
    local Left  = Tab:CreateGroup({Title = "Main", Side = "Left"})
    Left:CreateToggle({Title = "ESP", Callback = function(v) print(v) end})
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local Melow = {Version = "1.0", Icon = "rbxassetid://14035312471"}
local Window, Tab, Group = {}, {}, {}
Window.__index, Tab.__index, Group.__index = Window, Tab, Group

local Default = {
    Bg = Color3.fromRGB(15, 15, 18), Panel = Color3.fromRGB(21, 21, 25), Row = Color3.fromRGB(34, 34, 39),
    Pill = Color3.fromRGB(66, 66, 72), Off = Color3.fromRGB(80, 80, 88), Line = Color3.fromRGB(45, 45, 52),
    Text = Color3.fromRGB(236, 236, 242), Sub = Color3.fromRGB(150, 150, 162),
    A1 = Color3.fromRGB(80, 190, 255), A2 = Color3.fromRGB(175, 130, 255), A3 = Color3.fromRGB(255, 150, 255),
    Success = Color3.fromRGB(90, 220, 140), Warning = Color3.fromRGB(255, 200, 80), Error = Color3.fromRGB(255, 90, 110),
}

---------------------------------------------------------------- helper
local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function pad(o, l, t, r, b)
    return new("UIPadding", {PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or l or 0),
        PaddingRight = UDim.new(0, r or l or 0), PaddingBottom = UDim.new(0, b or t or l or 0)}, o)
end
local function tween(o, props, t)
    TweenService:Create(o, TweenInfo.new(t or .15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function seq(T)
    return ColorSequence.new({ColorSequenceKeypoint.new(0, T.A1), ColorSequenceKeypoint.new(.5, T.A2), ColorSequenceKeypoint.new(1, T.A3)})
end
local function grad(o, T, rot) return new("UIGradient", {Color = seq(T), Rotation = rot or 0}, o) end
local function stroke(o, th, color, trans)
    return new("UIStroke", {Thickness = th or 1, Color = color or Color3.new(1, 1, 1), Transparency = trans or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
end
local function text(parent, T, props)
    local p = {BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = T.Text,
        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}
    for k, v in pairs(props or {}) do p[k] = v end
    return new("TextLabel", p, parent)
end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i, held)
    return i == held or i.UserInputType == Enum.UserInputType.MouseMovement
end
local function bind(win, signal, fn)
    local c = signal:Connect(fn)
    win._conns[#win._conns + 1] = c
    return c
end

---------------------------------------------------------------- GROUP : dasar elemen
function Group:_ord() self._o = (self._o or 1) + 1; return self._o end
function Group:_row(h)
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, h or 36), BackgroundColor3 = self.T.Row, BorderSizePixel = 0,
        LayoutOrder = self:_ord()}, self.Frame)
    corner(f, 6)
    return f
end
function Group:_finish(obj, c, frame)
    obj.Frame = frame
    function obj:SetVisible(v) frame.Visible = v and true or false end
    function obj:Destroy() frame:Destroy() end
    if c.Flag then obj.Flag = c.Flag; self.Win.Flags[c.Flag] = obj end
    return obj
end
local function fire(cb, ...)
    if cb then task.spawn(cb, ...) end
end

-- Label
function Group:CreateLabel(c)
    if type(c) == "string" then c = {Title = c} end
    local lbl = text(self.Frame, self.T, {Size = UDim2.new(1, 0, 0, 20), Text = c.Title or "Label", TextColor3 = self.T.Sub,
        TextSize = 12, LayoutOrder = self:_ord(), TextWrapped = true})
    local obj = {}
    function obj:Set(t) lbl.Text = t end
    function obj:Get() return lbl.Text end
    return self:_finish(obj, c, lbl)
end

-- Paragraph
function Group:CreateParagraph(c)
    local T = self.T
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Row,
        BorderSizePixel = 0, LayoutOrder = self:_ord()}, self.Frame)
    corner(f, 6); pad(f, 10, 8, 10, 8)
    new("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, f)
    local t = text(f, T, {Size = UDim2.new(1, 0, 0, 16), Text = c.Title or "Title", Font = Enum.Font.GothamBold, LayoutOrder = 1})
    local d = text(f, T, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = c.Description or "",
        TextColor3 = T.Sub, TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2})
    local obj = {}
    function obj:Set(title, desc) if title then t.Text = title end; if desc then d.Text = desc end end
    return self:_finish(obj, c, f)
end

-- Section kecil / Divider
function Group:CreateSection(c)
    if type(c) == "string" then c = {Text = c} end
    local T = self.T
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = self:_ord()}, self.Frame)
    local l = text(f, T, {Size = UDim2.new(1, 0, 1, 0), Text = (c.Text or c.Title or "Section"):upper(), Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = Color3.new(1, 1, 1)})
    grad(l, T, 0)
    return self:_finish({}, c, f)
end
function Group:CreateDivider(c)
    c = c or {}
    local f = new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = self.T.Line, BorderSizePixel = 0, LayoutOrder = self:_ord()}, self.Frame)
    return self:_finish({}, c, f)
end

-- Button
function Group:CreateButton(c)
    local T = self.T
    local f = self:_row(36)
    local b = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = c.Title or "Button",
        TextColor3 = T.Text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false}, f)
    b.MouseButton1Click:Connect(function()
        f.BackgroundColor3 = T.Pill
        tween(f, {BackgroundColor3 = T.Row}, .25)
        fire(c.Callback)
    end)
    local obj = {}
    function obj:SetTitle(t) b.Text = t end
    function obj:Click() fire(c.Callback) end
    return self:_finish(obj, c, f)
end

-- Toggle
function Group:CreateToggle(c)
    local T = self.T
    local f = self:_row(36)
    local btn = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, f)
    local lbl = text(f, T, {Size = UDim2.new(1, -52, 1, 0), Position = UDim2.fromOffset(10, 0), Text = c.Title or "Toggle"})
    local ind = new("Frame", {Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -32, .5, -11), BackgroundColor3 = T.Off}, f)
    corner(ind, 11)
    local g = grad(ind, T, 45); g.Enabled = false
    local dot = new("Frame", {Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1}, ind)
    corner(dot, 4)
    local obj = {Value = false}
    function obj:Set(v, silent)
        v = v and true or false
        local changed = v ~= self.Value
        self.Value = v
        g.Enabled = v
        ind.BackgroundColor3 = v and Color3.new(1, 1, 1) or T.Off
        tween(dot, {BackgroundTransparency = v and 0 or 1}, .12)
        if changed and not silent then fire(c.Callback, v) end
    end
    function obj:Get() return self.Value end
    function obj:SetTitle(t) lbl.Text = t end
    btn.MouseButton1Click:Connect(function() obj:Set(not obj.Value) end)
    obj:Set(c.Default or false, true)
    if c.Default and c.FireOnLoad then task.defer(fire, c.Callback, true) end
    return self:_finish(obj, c, f)
end

-- Slider
function Group:CreateSlider(c)
    local T, win, col = self.T, self.Win, self.Column
    local min, max, inc = c.Min or 0, c.Max or 100, c.Increment or 1
    local dec = #(tostring(inc):match("%.(%d+)") or "")
    local suffix = c.Suffix or ""
    local f = self:_row(50)
    local lbl = text(f, T, {Size = UDim2.new(1, -70, 0, 24), Position = UDim2.fromOffset(10, 2), Text = c.Title or "Slider"})
    local vl = text(f, T, {Size = UDim2.fromOffset(60, 24), Position = UDim2.new(1, -70, 0, 2), TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = T.Sub, Text = ""})
    local track = new("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.fromOffset(10, 36), BackgroundColor3 = T.Off, BorderSizePixel = 0}, f)
    corner(track, 3)
    local fill = new("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
    corner(fill, 3); grad(fill, T, 0)
    local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.new(0, 0, .5, 0),
        BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
    corner(knob, 4)
    local hit = new("TextButton", {Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = ""}, f)
    local obj = {Value = min}
    function obj:Set(v, silent)
        v = math.clamp(tonumber(v) or min, min, max)
        v = math.floor((v - min) / inc + .5) * inc + min
        v = tonumber(string.format("%." .. dec .. "f", math.clamp(v, min, max)))
        local changed = v ~= self.Value
        self.Value = v
        vl.Text = string.format("%." .. dec .. "f", v) .. suffix
        local rel = (max == min) and 0 or (v - min) / (max - min)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, .5, 0)
        if changed and not silent then fire(c.Callback, v) end
    end
    function obj:Get() return self.Value end
    local function fromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        obj:Set(min + rel * (max - min))
    end
    local held
    hit.InputBegan:Connect(function(i)
        if isPress(i) then held = i; if col then col.ScrollingEnabled = false end; fromX(i.Position.X) end
    end)
    bind(win, UIS.InputChanged, function(i) if held and isMove(i, held) then fromX(i.Position.X) end end)
    bind(win, UIS.InputEnded, function(i)
        if held and (i == held or i.UserInputType == Enum.UserInputType.MouseButton1) then held = nil; if col then col.ScrollingEnabled = true end end
    end)
    obj:Set(c.Default or min, true)
    return self:_finish(obj, c, f)
end

-- Dropdown & Multi Dropdown
function Group:_dropdown(c, multi)
    local T, win = self.T, self.Win
    local f = self:_row(36)
    text(f, T, {Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(10, 0), Text = c.Title or (multi and "Multi Dropdown" or "Dropdown")})
    local box = new("TextButton", {Size = UDim2.fromOffset(130, 26), Position = UDim2.new(1, -140, .5, -13), BackgroundColor3 = T.Bg,
        Text = "", AutoButtonColor = false}, f)
    corner(box, 6); stroke(box, 1, T.Line)
    local val = text(box, T, {Size = UDim2.new(1, -26, 1, 0), Position = UDim2.fromOffset(8, 0), TextSize = 12, Font = Enum.Font.Gotham})
    text(box, T, {Size = UDim2.fromOffset(18, 26), Position = UDim2.new(1, -20, 0, 0), Text = "▾", TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Center})

    local pop = new("Frame", {Visible = false, BackgroundColor3 = T.Panel, ZIndex = 60, BorderSizePixel = 0}, win.Main)
    corner(pop, 8); stroke(pop, 1, T.Line)
    local sf = new("ScrollingFrame", {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = T.A2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, pop)
    new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, sf)

    local options = c.Options or {}
    local obj = {Options = options, Value = multi and {} or nil}
    local sel = {}       -- multi: dict
    local items = {}
    local placeholder = c.Placeholder or (multi and "None" or "Select...")

    local function list()
        local out = {}
        for _, o in ipairs(options) do if sel[o] then out[#out + 1] = o end end
        return out
    end
    local function refreshText()
        if multi then
            local l = list()
            val.Text = #l == 0 and placeholder or table.concat((function() local s = {}; for _, v in ipairs(l) do s[#s + 1] = tostring(v) end; return s end)(), ", ")
        else
            val.Text = obj.Value ~= nil and tostring(obj.Value) or placeholder
        end
        val.TextColor3 = (multi and #list() == 0 or (not multi and obj.Value == nil)) and T.Sub or T.Text
    end
    local function refreshItems()
        for opt, it in pairs(items) do
            local on = multi and sel[opt] or (not multi and obj.Value == opt)
            if multi then
                it.check.BackgroundColor3 = on and Color3.new(1, 1, 1) or T.Off
                it.grad.Enabled = on and true or false
            else
                it.lbl.TextColor3 = on and T.A2 or T.Text
            end
        end
    end
    function obj:Set(v, silent)
        if multi then
            sel = {}
            for _, o in ipairs(type(v) == "table" and v or {}) do sel[o] = true end
            self.Value = list()
            refreshText(); refreshItems()
            if not silent then fire(c.Callback, self.Value) end
        else
            self.Value = v
            refreshText(); refreshItems()
            if not silent then fire(c.Callback, v) end
        end
    end
    function obj:Get() return self.Value end
    local function build()
        for _, it in pairs(items) do it.btn:Destroy() end
        items = {}
        for i, opt in ipairs(options) do
            local b = new("TextButton", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = T.Row, BackgroundTransparency = 1, Text = "",
                AutoButtonColor = false, LayoutOrder = i}, sf)
            corner(b, 5)
            local it = {btn = b}
            if multi then
                it.check = new("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(8, 6), BackgroundColor3 = T.Off}, b)
                corner(it.check, 4)
                it.grad = grad(it.check, T, 45); it.grad.Enabled = false
                it.lbl = text(b, T, {Size = UDim2.new(1, -32, 1, 0), Position = UDim2.fromOffset(28, 0), Text = tostring(opt), TextSize = 12})
            else
                it.lbl = text(b, T, {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), Text = tostring(opt), TextSize = 12})
            end
            b.MouseEnter:Connect(function() b.BackgroundTransparency = 0 end)
            b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
            b.MouseButton1Click:Connect(function()
                if multi then
                    sel[opt] = not sel[opt] or nil
                    obj.Value = list(); refreshText(); refreshItems(); fire(c.Callback, obj.Value)
                else
                    win:_closePopup(); obj:Set(opt)
                end
            end)
            items[opt] = it
        end
        refreshItems()
    end
    function obj:Refresh(newOptions, keep)
        options = newOptions or {}; self.Options = options
        build()
        if multi then
            if not keep then sel = {} end
            for o in pairs(sel) do if not table.find(options, o) then sel[o] = nil end end
            self.Value = list()
        elseif not keep or not table.find(options, self.Value) then self.Value = nil end
        refreshText(); refreshItems()
    end
    box.MouseButton1Click:Connect(function()
        if win._popup and win._popup.frame == pop then win:_closePopup() return end
        win:_closePopup()
        win:_place(pop, box, math.max(box.AbsoluteSize.X / win._scale.Scale, 140), math.min(#options * 28 + 8, 180))
        win:_openPopup(pop)
    end)
    build()
    if multi then obj:Set(c.Default or {}, true) else if c.Default ~= nil then obj:Set(c.Default, true) else refreshText() end end
    return self:_finish(obj, c, f)
end
function Group:CreateDropdown(c) return self:_dropdown(c, false) end
function Group:CreateMultiDropdown(c) return self:_dropdown(c, true) end

-- Input text
function Group:CreateInput(c)
    local T = self.T
    local f = self:_row(36)
    local hasTitle = c.Title and c.Title ~= ""
    if hasTitle then text(f, T, {Size = UDim2.new(1, -150, 1, 0), Position = UDim2.fromOffset(10, 0), Text = c.Title}) end
    local tb = new("TextBox", {Size = hasTitle and UDim2.fromOffset(130, 26) or UDim2.new(1, -20, 0, 26),
        Position = hasTitle and UDim2.new(1, -140, .5, -13) or UDim2.fromOffset(10, 5), BackgroundColor3 = T.Bg, Text = c.Default or "",
        PlaceholderText = c.Placeholder or "Type here...", PlaceholderColor3 = T.Sub, TextColor3 = T.Text, Font = Enum.Font.Gotham,
        TextSize = 12, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, f)
    corner(tb, 6); pad(tb, 8, 0, 8, 0)
    local st = stroke(tb, 1, T.Line)
    tb.Focused:Connect(function() tween(st, {Color = T.A2}) end)
    if c.Numeric then
        tb:GetPropertyChangedSignal("Text"):Connect(function()
            local s = tb.Text:gsub("[^%d%.%-]", "")
            if s ~= tb.Text then tb.Text = s end
        end)
    end
    tb.FocusLost:Connect(function(enter)
        tween(st, {Color = T.Line})
        if c.RequireEnter and not enter then return end
        fire(c.Callback, tb.Text, enter)
    end)
    local obj = {}
    function obj:Get() return tb.Text end
    function obj:Set(v, silent) tb.Text = tostring(v or ""); if not silent then fire(c.Callback, tb.Text, false) end end
    return self:_finish(obj, c, f)
end

-- Keybind
function Group:CreateKeybind(c)
    local T, win = self.T, self.Win
    local f = self:_row(36)
    text(f, T, {Size = UDim2.new(1, -110, 1, 0), Position = UDim2.fromOffset(10, 0), Text = c.Title or "Keybind"})
    local btn = new("TextButton", {Size = UDim2.fromOffset(90, 26), Position = UDim2.new(1, -100, .5, -13), BackgroundColor3 = T.Bg,
        TextColor3 = T.Text, Font = Enum.Font.GothamMedium, TextSize = 12, AutoButtonColor = false, Text = ""}, f)
    corner(btn, 6); stroke(btn, 1, T.Line)
    local key, listening = nil, false
    local obj = {}
    local function show() btn.Text = listening and "..." or (key and key.Name or "None") end
    function obj:Set(v, silent)
        if type(v) == "string" then v = Enum.KeyCode[v] end
        key = v; show()
        if not silent then fire(c.Changed, key) end
    end
    function obj:Get() return key end
    btn.MouseButton1Click:Connect(function() listening = true; show() end)
    bind(win, UIS.InputBegan, function(i, gp)
        if listening then
            if i.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                obj:Set(i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode or nil)
            end
            return
        end
        if key and not gp and i.KeyCode == key then fire(c.Callback, key) end
    end)
    obj:Set(c.Default, true)
    return self:_finish(obj, c, f)
end

-- Color picker
function Group:CreateColorPicker(c)
    local T, win = self.T, self.Win
    local f = self:_row(36)
    text(f, T, {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(10, 0), Text = c.Title or "Color"})
    local sw = new("TextButton", {Size = UDim2.fromOffset(34, 20), Position = UDim2.new(1, -44, .5, -10), BackgroundColor3 = c.Default or Color3.new(1, 1, 1),
        Text = "", AutoButtonColor = false}, f)
    corner(sw, 5)
    local h, s, v = (c.Default or Color3.new(1, 1, 1)):ToHSV()
    local pop = new("Frame", {Visible = false, Size = UDim2.fromOffset(180, 156), BackgroundColor3 = T.Panel, ZIndex = 60, BorderSizePixel = 0}, win.Main)
    corner(pop, 8); stroke(pop, 1, T.Line)
    local sv = new("Frame", {Size = UDim2.fromOffset(160, 104), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        BorderSizePixel = 0, ClipsDescendants = true}, pop)
    corner(sv, 6)
    local white = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, sv)
    new("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})}, white)
    local black = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0}, sv)
    new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})}, black)
    local cur = new("Frame", {Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(.5, .5), BackgroundTransparency = 1}, sv)
    corner(cur, 5); stroke(cur, 2, Color3.new(1, 1, 1))
    local hue = new("Frame", {Size = UDim2.fromOffset(160, 14), Position = UDim2.fromOffset(10, 126), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, pop)
    corner(hue, 5)
    local ks = {}
    for i = 0, 6 do ks[#ks + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 == 1 and 0.999 or i / 6, 1, 1)) end
    new("UIGradient", {Color = ColorSequence.new(ks)}, hue)
    local hc = new("Frame", {Size = UDim2.fromOffset(6, 18), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(0, .5), BackgroundColor3 = Color3.new(1, 1, 1)}, hue)
    corner(hc, 3); stroke(hc, 1, Color3.new(0, 0, 0))

    local obj = {Value = c.Default or Color3.new(1, 1, 1)}
    local function apply(silent)
        obj.Value = Color3.fromHSV(h, s, v)
        sw.BackgroundColor3 = obj.Value
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        cur.Position = UDim2.fromScale(s, 1 - v)
        hc.Position = UDim2.fromScale(h, .5)
        if not silent then fire(c.Callback, obj.Value) end
    end
    function obj:Set(col, silent) h, s, v = col:ToHSV(); apply(silent) end
    function obj:Get() return obj.Value end
    local held, mode
    local function drag(i)
        if mode == "sv" then
            s = math.clamp((i.Position.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
            v = 1 - math.clamp((i.Position.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
        else
            h = math.clamp((i.Position.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 1)
        end
        apply()
    end
    sv.InputBegan:Connect(function(i) if isPress(i) then held, mode = i, "sv"; drag(i) end end)
    hue.InputBegan:Connect(function(i) if isPress(i) then held, mode = i, "hue"; drag(i) end end)
    bind(win, UIS.InputChanged, function(i) if held and isMove(i, held) then drag(i) end end)
    bind(win, UIS.InputEnded, function(i) if held and (i == held or i.UserInputType == Enum.UserInputType.MouseButton1) then held = nil end end)
    sw.MouseButton1Click:Connect(function()
        if win._popup and win._popup.frame == pop then win:_closePopup() return end
        win:_closePopup(); win:_place(pop, sw, 180, 156); win:_openPopup(pop)
    end)
    apply(true)
    return self:_finish(obj, c, f)
end

---------------------------------------------------------------- TAB
function Tab:CreateGroup(c)
    if type(c) == "string" then c = {Title = c} end
    c = c or {}
    local T = self.Window.T
    local col = ((c.Side or "Left"):lower() == "right") and self._right or self._left
    self._n = (self._n or 0) + 1
    local frame = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel,
        BorderSizePixel = 0, LayoutOrder = self._n}, col)
    corner(frame, 8); pad(frame, 8, 8, 8, 8)
    new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, frame)
    text(frame, T, {Size = UDim2.new(1, 0, 0, 18), Text = c.Title or "", Font = Enum.Font.GothamBold, TextSize = 13, LayoutOrder = 0})
    new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.Line, BorderSizePixel = 0, LayoutOrder = 1}, frame)
    return setmetatable({T = T, Win = self.Window, Tab = self, Frame = frame, Column = col, _o = 1}, Group)
end
function Tab:Left(title) return self:CreateGroup({Title = title, Side = "Left"}) end
function Tab:Right(title) return self:CreateGroup({Title = title, Side = "Right"}) end
function Tab:Select() self.Window:_select(self) end

---------------------------------------------------------------- WINDOW
function Window:_closePopup()
    local p = self._popup
    if p then self._popup = nil; p.frame.Visible = false; self._overlay.Visible = false end
end
function Window:_openPopup(frame)
    self._popup = {frame = frame}
    frame.Visible = true
    self._overlay.Visible = true
end
function Window:_place(frame, anchor, w, h)
    local sc = self._scale.Scale
    local mAbs = self.Main.AbsolutePosition
    local ax, ay = (anchor.AbsolutePosition.X - mAbs.X) / sc, (anchor.AbsolutePosition.Y - mAbs.Y) / sc
    local aw, ah = anchor.AbsoluteSize.X / sc, anchor.AbsoluteSize.Y / sc
    local mw, mh = self.Size.X, self.Size.Y
    local x = math.clamp(ax + aw - w, 6, math.max(mw - w - 6, 6))
    local y = ay + ah + 4
    if y + h > mh - 6 then y = ay - h - 4 end
    y = math.max(y, 6)
    frame.Size = UDim2.fromOffset(w, h)
    frame.Position = UDim2.fromOffset(x, y)
end
function Window:_select(tab)
    self:_closePopup()
    for _, t in ipairs(self.Tabs) do
        local on = t == tab
        t._page.Visible = on
        t._grad.Enabled = on
        tween(t._pill, {BackgroundColor3 = on and Color3.new(1, 1, 1) or self.T.Pill}, .15)
    end
    self.Current = tab
    pcall(function()
        local bar = self._tabbar
        local x = tab._pill.AbsolutePosition.X - bar.AbsolutePosition.X + bar.CanvasPosition.X
        bar.CanvasPosition = Vector2.new(math.max(0, x - bar.AbsoluteSize.X / 2 + tab._pill.AbsoluteSize.X / 2), 0)
    end)
end

function Window:CreateTab(c)
    if type(c) == "string" then c = {Title = c} end
    c = c or {}
    local T = self.T
    local tab = setmetatable({Window = self, Title = c.Title or "Tab"}, Tab)
    local pill = new("TextButton", {AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 30), BackgroundColor3 = T.Pill,
        Text = tab.Title, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false,
        LayoutOrder = #self.Tabs + 1}, self._tabbar)
    corner(pill, 7); pad(pill, 16, 0, 16, 0)
    tab._pill = pill
    tab._grad = new("UIGradient", {Color = seq(T), Rotation = 0, Enabled = false}, pill)
    local page = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, self._content)
    tab._page = page
    local function column(pos, size)
        local s = new("ScrollingFrame", {Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
            ScrollBarImageColor3 = T.A2, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y}, page)
        new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, s)
        pad(s, 0, 0, 5, 6)
        return s
    end
    tab._left = column(UDim2.new(0, 0, 0, 0), UDim2.new(.5, -4, 1, 0))
    tab._right = column(UDim2.new(.5, 4, 0, 0), UDim2.new(.5, -4, 1, 0))
    pill.MouseButton1Click:Connect(function() self:_select(tab) end)
    self.Tabs[#self.Tabs + 1] = tab
    if #self.Tabs == 1 then self:_select(tab) end
    return tab
end

function Window:Notify(c)
    if type(c) == "string" then c = {Title = c} end
    c = c or {}
    local T = self.T
    local dur = c.Duration or 3
    local col = (c.Type == "Success" and T.Success) or (c.Type == "Warning" and T.Warning) or (c.Type == "Error" and T.Error) or nil
    local wrap = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, self._notif)
    local card = new("CanvasGroup", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel,
        BorderSizePixel = 0, GroupTransparency = 1}, wrap)
    corner(card, 8); stroke(card, 1, T.Line)
    new("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, card)
    local bar = new("Frame", {Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = col or Color3.new(1, 1, 1), BorderSizePixel = 0, LayoutOrder = 0}, card)
    if not col then grad(bar, T, 0) end
    local body = new("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1}, card)
    pad(body, 10, 2, 10, 10)
    new("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, body)
    text(body, T, {Size = UDim2.new(1, 0, 0, 16), Text = c.Title or "Notification", Font = Enum.Font.GothamBold, LayoutOrder = 1})
    if c.Description and c.Description ~= "" then
        text(body, T, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = c.Description, TextColor3 = T.Sub,
            TextSize = 12, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2})
    end
    tween(card, {GroupTransparency = 0}, .2)
    tween(bar, {Size = UDim2.new(0, 0, 0, 3)}, dur)
    task.delay(dur, function()
        tween(card, {GroupTransparency = 1}, .25)
        task.wait(.3)
        wrap:Destroy()
    end)
end

function Window:Dialog(c)
    c = c or {}
    local T = self.T
    self:_closePopup()
    local shade = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = .45,
        Text = "", AutoButtonColor = false, ZIndex = 80}, self.Main)
    corner(shade, 10)
    local box = new("Frame", {AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5), Size = UDim2.fromOffset(280, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.Panel, BorderSizePixel = 0}, shade)
    corner(box, 10); pad(box, 14, 14, 14, 14)
    local st = stroke(box, 1.5); grad(st, T, 45)
    new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, box)
    text(box, T, {Size = UDim2.new(1, 0, 0, 20), Text = c.Title or "Konfirmasi", Font = Enum.Font.GothamBold, TextSize = 15, LayoutOrder = 1})
    text(box, T, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = c.Description or "", TextColor3 = T.Sub,
        TextSize = 13, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2})
    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 3}, box)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, row)
    local btns = c.Buttons or {{Text = "OK"}}
    for i, b in ipairs(btns) do
        local x = new("TextButton", {Size = UDim2.new(1 / #btns, -8 * (#btns - 1) / #btns, 1, 0), BackgroundColor3 = i == 1 and Color3.new(1, 1, 1) or T.Row,
            Text = b.Text or "OK", TextColor3 = i == 1 and Color3.new(0, 0, 0) or T.Text, Font = Enum.Font.GothamBold, TextSize = 13,
            AutoButtonColor = false, LayoutOrder = i}, row)
        corner(x, 7)
        if i == 1 then grad(x, T, 0) end
        x.MouseButton1Click:Connect(function() shade:Destroy(); fire(b.Callback) end)
    end
end

function Window:Show() self.Main.Visible = true end
function Window:Hide() self:_closePopup(); self.Main.Visible = false end
function Window:Toggle(v)
    if v == nil then v = not self.Main.Visible end
    if v then self:Show() else self:Hide() end
end
function Window:SetFloatingIcon(v) if self._icon then self._icon.Visible = v and true or false end end
function Window:Destroy()
    for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
    self.Gui:Destroy()
end

-- Config (simpan/muat semua elemen yang punya Flag)
local FOLDER = "MelowHub"
local function enc(v)
    if typeof(v) == "Color3" then return {__c = {v.R, v.G, v.B}} end
    if typeof(v) == "EnumItem" then return {__k = v.Name} end
    return v
end
local function dec(v)
    if type(v) == "table" then
        if v.__c then return Color3.new(v.__c[1], v.__c[2], v.__c[3]) end
        if v.__k then return Enum.KeyCode[v.__k] end
    end
    return v
end
function Window:SaveConfig(name)
    if not writefile then self:Notify({Title = "Config", Description = "Executor tidak mendukung writefile", Type = "Error"}) return false end
    if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
    local data = {}
    for flag, obj in pairs(self.Flags) do
        if obj.Get then
            local v = obj:Get()
            if type(v) == "table" and not (v.__c or v.__k) then
                local copy = {}; for i, x in ipairs(v) do copy[i] = enc(x) end; v = copy
            else v = enc(v) end
            data[flag] = v
        end
    end
    writefile(FOLDER .. "/" .. (name or "default") .. ".json", HttpService:JSONEncode(data))
    self:Notify({Title = "Config", Description = "Tersimpan: " .. (name or "default"), Type = "Success"})
    return true
end
function Window:LoadConfig(name)
    local path = FOLDER .. "/" .. (name or "default") .. ".json"
    if not (isfile and isfile(path)) then self:Notify({Title = "Config", Description = "File tidak ada", Type = "Warning"}) return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
    if not ok then return false end
    for flag, v in pairs(data) do
        local obj = self.Flags[flag]
        if obj and obj.Set then
            if type(v) == "table" and not (v.__c or v.__k) then for i, x in ipairs(v) do v[i] = dec(x) end else v = dec(v) end
            pcall(function() obj:Set(v) end)
        end
    end
    self:Notify({Title = "Config", Description = "Dimuat: " .. (name or "default"), Type = "Success"})
    return true
end
function Window:ListConfigs()
    local out = {}
    if listfiles and isfolder and isfolder(FOLDER) then
        for _, p in ipairs(listfiles(FOLDER)) do local n = p:match("([^/\\]+)%.json$"); if n then out[#out + 1] = n end end
    end
    return out
end

---------------------------------------------------------------- CreateWindow
function Melow:CreateWindow(cfg)
    cfg = cfg or {}
    local T = {}
    for k, v in pairs(Default) do T[k] = v end
    for k, v in pairs(cfg.Theme or {}) do T[k] = v end
    local size = cfg.Size
    if typeof(size) == "UDim2" then size = Vector2.new(size.X.Offset, size.Y.Offset) end
    size = size or Vector2.new(520, 320)
    local self = setmetatable({T = T, Flags = {}, Tabs = {}, _conns = {}, Size = size}, Window)

    local gui = Instance.new("ScreenGui")
    gui.Name = "ML" .. math.random(100000, 999999)
    gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 100
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) elseif protectgui then protectgui(gui) end end)
    pcall(function() gui.Parent = (gethui and gethui()) or CoreGui end)
    if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
    self.Gui = gui

    local Main = new("Frame", {Name = "Main", AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
        Size = UDim2.fromOffset(size.X, size.Y), BackgroundColor3 = T.Bg, BorderSizePixel = 0}, gui)
    corner(Main, 10)
    local ms = stroke(Main, 1.2, Color3.new(1, 1, 1), .35); grad(ms, T, 45)
    self.Main = Main
    self._scale = new("UIScale", {Scale = 1}, Main)

    -- header
    local header = new("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, Main)
    local grip = new("TextButton", {Size = UDim2.new(1, 0, 0, 10), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, header)
    local logo = new("ImageButton", {Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset(10, 7), BackgroundColor3 = T.Panel,
        Image = "", AutoButtonColor = false}, header)
    corner(logo, 8)
    new("ImageLabel", {Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
        Image = cfg.Icon or Melow.Icon, ScaleType = Enum.ScaleType.Fit}, logo)
    local tabbar = new("ScrollingFrame", {Position = UDim2.fromOffset(54, 9), Size = UDim2.new(1, -54 - 46, 0, 30), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X,
        ScrollingDirection = Enum.ScrollingDirection.X, ElasticBehavior = Enum.ElasticBehavior.Always}, header)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center}, tabbar)
    self._tabbar = tabbar
    local close = new("TextButton", {Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -38, 0, 9), BackgroundColor3 = T.Panel, Text = "✕",
        TextColor3 = T.Sub, Font = Enum.Font.GothamBold, TextSize = 13, AutoButtonColor = false}, header)
    corner(close, 7)
    close.MouseButton1Click:Connect(function() self:Hide() end)

    self._content = new("Frame", {Position = UDim2.fromOffset(8, 52), Size = UDim2.new(1, -16, 1, -60), BackgroundTransparency = 1}, Main)

    -- overlay popup
    self._overlay = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Visible = false, ZIndex = 55,
        AutoButtonColor = false}, Main)
    self._overlay.MouseButton1Click:Connect(function() self:_closePopup() end)

    -- notifikasi
    self._notif = new("Frame", {AnchorPoint = Vector2.new(.5, 0), Position = UDim2.new(.5, 0, 0, 14), Size = UDim2.fromOffset(260, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 200}, gui)
    new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center}, self._notif)
    local nscale = new("UIScale", {Scale = 1}, self._notif)

    -- auto fit layar kecil
    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local s = math.min(1, (vp.X * .94) / size.X, (vp.Y * .9) / size.Y)
        self._scale.Scale = s; nscale.Scale = math.max(s, .8)
    end
    fit()
    if workspace.CurrentCamera then bind(self, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit) end

    -- drag window (logo + strip atas)
    local drag, start, pos0
    local function dragStart(i)
        if isPress(i) then drag, start, pos0 = i, i.Position, Main.Position end
    end
    grip.InputBegan:Connect(dragStart); logo.InputBegan:Connect(dragStart)
    bind(self, UIS.InputChanged, function(i)
        if drag and isMove(i, drag) then
            local d = i.Position - start
            Main.Position = UDim2.new(pos0.X.Scale, pos0.X.Offset + d.X, pos0.Y.Scale, pos0.Y.Offset + d.Y)
        end
    end)
    bind(self, UIS.InputEnded, function(i) if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseButton1) then drag = nil end end)

    -- geser tab bar pakai mouse (touch sudah otomatis)
    local tdrag, tstart, tpos
    tabbar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then tdrag, tstart, tpos = true, i.Position.X, tabbar.CanvasPosition.X end
    end)
    bind(self, UIS.InputChanged, function(i)
        if tdrag and i.UserInputType == Enum.UserInputType.MouseMovement then
            tabbar.CanvasPosition = Vector2.new(math.max(0, tpos - (i.Position.X - tstart)), 0)
        end
    end)
    bind(self, UIS.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then tdrag = false end end)

    -- floating icon (TANPA outline)
    local fi = cfg.FloatingIcon
    if fi ~= false then
        fi = type(fi) == "table" and fi or {}
        local isz = fi.Size or 56
        local icon = new("ImageButton", {Name = "Floating", Size = UDim2.fromOffset(isz, isz), Position = fi.Position or UDim2.new(0, 14, .2, 0),
            BackgroundColor3 = Color3.fromRGB(14, 14, 18), Image = "", AutoButtonColor = false, ZIndex = 10}, gui)
        corner(icon, 12)
        new("ImageLabel", {Size = UDim2.new(1, -14, 1, -14), Position = UDim2.fromOffset(7, 7), BackgroundTransparency = 1,
            Image = fi.Image or cfg.Icon or Melow.Icon, ScaleType = Enum.ScaleType.Fit, ZIndex = 11}, icon)
        self._icon = icon
        local idrag, moved, s0, p0
        icon.InputBegan:Connect(function(i) if isPress(i) then idrag, moved, s0, p0 = i, false, i.Position, icon.Position end end)
        bind(self, UIS.InputChanged, function(i)
            if idrag and isMove(i, idrag) then
                local d = i.Position - s0
                if d.Magnitude > 8 then moved = true end
                if moved then icon.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y) end
            end
        end)
        bind(self, UIS.InputEnded, function(i)
            if idrag and (i == idrag or i.UserInputType == Enum.UserInputType.MouseButton1) then
                local m = moved; idrag = nil
                if not m then self:Toggle() end
            end
        end)
    end

    if cfg.ToggleKey then
        bind(self, UIS.InputBegan, function(i, gp) if not gp and i.KeyCode == cfg.ToggleKey then self:Toggle() end end)
    end
    return self
end

return Melow
