local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
local genv = (getgenv and getgenv()) or {}
-- runs the external arcade machine script as soon as this script executes (a failure here does not stop the rest)
task.spawn(function()
pcall(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/christmas-cookie/extensions/refs/heads/main/arcademachine", true))()
end)
end)
do
local function killAC(v)
if v.Name == "AntiCheatTrigger" then
local ok = pcall(function() v:Destroy() end)
if ok then print("tisha deleted AntiCheatTrigger") end
return ok
end
return false
end
workspace.DescendantAdded:Connect(killAC)
task.spawn(function()
local n = 0
for _, v in ipairs(game:GetDescendants()) do
if v.Name == "AntiCheatTrigger" then killAC(v) end
n = n + 1
if n % 1000 == 0 then task.wait() end
end
end)
end
pcall(function() if genv.TishaUI then genv.TishaUI:Destroy() end end)
pcall(function() if genv.TishaConn then genv.TishaConn:Disconnect() end end)
pcall(function() if genv.TishaConn2 then genv.TishaConn2:Disconnect() end end)
local WHITE = Color3.fromRGB(255, 255, 255)
task.wait(5)
pcall(function() if genv.TishaCleanupCrew then genv.TishaCleanupCrew:Destroy() end end)
local CleanupWin, CleanupTab
do
local UIS = game:GetService("UserInputService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local old = pg:FindFirstChild("TishaCleanupCrew")
if old then old:Destroy() end
local FONT = Enum.Font.Code
local WHITE = Color3.fromRGB(255, 255, 255)
local FRAME = Color3.fromRGB(200, 221, 246)   -- window body
local PAGE = Color3.fromRGB(240, 247, 255)    -- page background
local ROW = Color3.fromRGB(255, 255, 255)     -- option rows
local ROW_HOVER = Color3.fromRGB(226, 238, 252)
local LINE = Color3.fromRGB(150, 178, 218)    -- thin outlines
local DARK = Color3.fromRGB(38, 66, 116)
local INK = Color3.fromRGB(14, 32, 70)
local ACCENT = Color3.fromRGB(30, 110, 220)
local ACCENT_LIGHT = Color3.fromRGB(90, 170, 245)

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    -- Roblox auto-translates text (e.g. Settings -> Configuracoes) which overflows the boxes: turn it off
    if o:IsA("TextLabel") or o:IsA("TextButton") then o.AutoLocalize = false end
    o.Parent = parent
    return o
end

local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function stroke(o, col, th, tr) return new("UIStroke", {Color = col, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function grad(o, top, bottom, rot) return new("UIGradient", {Color = ColorSequence.new(top, bottom), Rotation = rot or 90}, o) end

local function tween(o, props, t)
    TweenService:Create(o, TweenInfo.new(t or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- background color that changes on hover
local function hover(o, base, over)
    o.MouseEnter:Connect(function() tween(o, {BackgroundColor3 = over}) end)
    o.MouseLeave:Connect(function() tween(o, {BackgroundColor3 = base}) end)
end

local CleanupCrew = {}
CleanupCrew.__index = CleanupCrew

function CleanupCrew.new(title)
    title = title or "Tisha's Cleanup Crew"
    local self = setmetatable({tabs = {}, order = {}, active = nil, toggles = {}, conns = {}, cleanups = {}, dead = false}, CleanupCrew)

    local gui = new("ScreenGui", {Name = "TishaCleanupCrew", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60}, pg)
    self.gui = gui

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
    -- Janela mais compacta na altura e mais larga proporcionalmente.
    local W = math.clamp(math.floor(vp.X * 0.58), 340, 430)
    local H = math.clamp(math.floor(vp.Y * 0.88), 280, 500)

    -- holder moves/minimizes as one; shadow and window are siblings inside it
    -- ancorado no topo (nao no centro) para que minimizar/restaurar encolha e cresca
    -- sempre pra baixo, mantendo o topo fixo no lugar
    local holder = new("Frame", {Name = "Holder", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0.5, -H / 2), Size = UDim2.fromOffset(W, H)}, gui)
    local shadow = new("Frame", {Name = "Shadow", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.62, BorderSizePixel = 0,
        Position = UDim2.fromOffset(4, 5), Size = UDim2.new(1, 0, 1, 0), ZIndex = 1}, holder)
    round(shadow, 8)
    local win = new("Frame", {Name = "Window", BackgroundColor3 = FRAME, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), ZIndex = 2}, holder)
    round(win, 8)
    stroke(win, INK, 2)
    grad(win, Color3.fromRGB(214, 231, 250), Color3.fromRGB(184, 208, 240))
    self.holder, self.win = holder, win

    -- title bar: blue gradient, glossy highlight, little window icon
    local bar = new("Frame", {Name = "Title", BackgroundColor3 = WHITE, BorderSizePixel = 0,
        Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(1, -8, 0, 28), ZIndex = 4}, win)
    round(bar, 5)
    grad(bar, Color3.fromRGB(12, 48, 150), ACCENT_LIGHT, 0)
    local gloss = new("Frame", {BackgroundColor3 = WHITE, BackgroundTransparency = 0.86, BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0.5, 0), ZIndex = 5}, bar)
    round(gloss, 5)
    local icon = new("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(14, 14), ZIndex = 6}, bar)
    round(icon, 3)
    stroke(icon, INK, 1)
    new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 4), ZIndex = 7}, icon)
    new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 28, 0, 0), Size = UDim2.new(1, -90, 1, 0),
        Font = FONT, Text = title, TextColor3 = WHITE, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd, TextStrokeColor3 = INK, TextStrokeTransparency = 0.5, ZIndex = 6}, bar)

    local function barBtn(txt, offset, hoverCol)
        local b = new("TextButton", {BackgroundColor3 = FRAME, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offset, 0.5, 0), Size = UDim2.fromOffset(22, 20), Font = FONT, Text = txt,
            TextColor3 = INK, TextSize = 12, AutoButtonColor = false, ZIndex = 6}, bar)
        round(b, 4)
        stroke(b, INK, 1, 0.3)
        hover(b, FRAME, hoverCol)
        return b
    end
    local closeB = barBtn("X", -4, Color3.fromRGB(255, 150, 150))
    local minB = barBtn("_", -30, ROW_HOVER)

    -- body: tabs + page + footer
    local body = new("Frame", {Name = "Body", BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 38),
        Size = UDim2.new(1, -16, 1, -66), ZIndex = 3}, win)
    self.body = body
    local tabBar = new("Frame", {Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), ZIndex = 5}, body)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Bottom}, tabBar)
    local page = new("Frame", {Name = "Page", BackgroundColor3 = PAGE, BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0, 24), Size = UDim2.new(1, 0, 1, -24), ZIndex = 3}, body)
    round(page, 5)
    stroke(page, LINE, 1.5)
    self.tabBar, self.page = tabBar, page

    -- footer: credits, and the version a little further to the right
    local foot = new("Frame", {Name = "Footer", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 12, 1, -4), Size = UDim2.new(1, -24, 0, 18), ZIndex = 4}, win)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12),
        VerticalAlignment = Enum.VerticalAlignment.Center}, foot)
    local footer = new("TextLabel", {Name = "Status", BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X, Font = FONT, Text = "Created by: jorginhoo._ and zeb", TextColor3 = DARK,
        TextSize = 10, ZIndex = 4}, foot)
    new("TextLabel", {Name = "Version", BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X, Font = FONT, Text = "v:1.0", TextColor3 = ACCENT,
        TextSize = 10, ZIndex = 4}, foot)
    self.footer = footer

    -- drag by the title bar
    local dragging, startPos, startInput
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, startPos, startInput = true, holder.Position, i.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    self.conns[#self.conns + 1] = UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startInput
            holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)

    -- minimize (title bar only)
    local minimized = false
    minB.Activated:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        foot.Visible = not minimized
        tween(holder, {Size = minimized and UDim2.fromOffset(W, 40) or UDim2.fromOffset(W, H)}, 0.18)
    end)
    -- confirmation popup (same style as the window); Yes destroys the whole GUI
    local overlay = new("TextButton", {Name = "ConfirmOverlay", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55,
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), Text = "", AutoButtonColor = false, Active = true, Visible = false, ZIndex = 30}, gui)
    local dW = math.clamp(W - 20, 230, 300)
    local dlg = new("Frame", {BackgroundColor3 = FRAME, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(dW, 150), ZIndex = 31}, overlay)
    round(dlg, 8)
    stroke(dlg, INK, 2)
    grad(dlg, Color3.fromRGB(214, 231, 250), Color3.fromRGB(184, 208, 240))
    local dbar = new("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.new(0, 4, 0, 4),
        Size = UDim2.new(1, -8, 0, 24), ZIndex = 32}, dlg)
    round(dbar, 5)
    grad(dbar, Color3.fromRGB(12, 48, 150), ACCENT_LIGHT, 0)
    new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(1, -20, 1, 0), Font = FONT,
        Text = "Warning", TextColor3 = WHITE, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left,
        TextStrokeColor3 = INK, TextStrokeTransparency = 0.5, ZIndex = 33}, dbar)
    local msg = new("Frame", {BackgroundColor3 = PAGE, BorderSizePixel = 0, Position = UDim2.new(0, 8, 0, 36),
        Size = UDim2.new(1, -16, 0, 60), ZIndex = 32}, dlg)
    round(msg, 5)
    stroke(msg, LINE, 1.5)
    new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 4), Size = UDim2.new(1, -16, 1, -8), Font = FONT,
        Text = "Do you really want to do this? It's irreversible.", TextColor3 = INK, TextSize = 12, TextWrapped = true,
        ZIndex = 33}, msg)
    local function dBtn(text, x, top, bottom)
        local b = new("TextButton", {BackgroundColor3 = WHITE, BorderSizePixel = 0, Position = UDim2.new(x, x == 0 and 8 or 4, 1, -40),
            Size = UDim2.new(0.5, -12, 0, 32), Font = FONT, Text = text, TextColor3 = WHITE, TextSize = 14, AutoButtonColor = false,
            TextStrokeColor3 = INK, TextStrokeTransparency = 0.6, ZIndex = 32}, dlg)
        round(b, 5)
        stroke(b, INK, 1, 0.3)
        grad(b, top, bottom)
        b.MouseButton1Down:Connect(function() tween(b, {Size = UDim2.new(0.5, -16, 0, 30)}, 0.06) end)
        local function up() tween(b, {Size = UDim2.new(0.5, -12, 0, 32)}, 0.08) end
        b.MouseButton1Up:Connect(up)
        b.MouseLeave:Connect(up)
        return b
    end
    local yesB = dBtn("Yes", 0, Color3.fromRGB(240, 120, 120), Color3.fromRGB(190, 40, 40))
    local noB = dBtn("No", 0.5, ACCENT_LIGHT, Color3.fromRGB(16, 84, 190))
    closeB.Activated:Connect(function() overlay.Visible = true end)
    noB.Activated:Connect(function() overlay.Visible = false end)
    yesB.Activated:Connect(function() self:Destroy() end)

    return self
end

-- register a function that runs when the GUI is deleted (stop loops, restore gravity/collision, disconnect events)
function CleanupCrew:OnDestroy(fn)
    self.cleanups[#self.cleanups + 1] = fn
end

-- delete everything: turn off every toggle (their callbacks run with false), run the cleanups, disconnect, remove the GUI
function CleanupCrew:Destroy()
    if self.dead then return end
    self.dead = true
    for _, t in ipairs(self.toggles) do
        pcall(function() if t.Get() then t.Set(false) end end)
    end
    for _, fn in ipairs(self.cleanups) do pcall(fn) end
    for _, c in ipairs(self.conns) do pcall(function() c:Disconnect() end) end
    self.gui:Destroy()
end

function CleanupCrew:Status(text)
    self.footer.Text = text
end

function CleanupCrew:Tab(name)
    local tab = {name = name}
    local tw = math.ceil(TextService:GetTextSize(name, 13, FONT, Vector2.new(1000, 100)).X) + 22
    local btn = new("TextButton", {BackgroundColor3 = FRAME, BorderSizePixel = 0, Size = UDim2.fromOffset(tw, 24),
        Font = FONT, Text = name, TextColor3 = INK, TextSize = 13, AutoButtonColor = false, ZIndex = 4}, self.tabBar)
    round(btn, 5)
    stroke(btn, LINE, 1.5)
    local scroll = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, 5, 0, 7),
        Size = UDim2.new(1, -10, 1, -12), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 5, ScrollBarImageColor3 = LINE, Visible = false, ZIndex = 4}, self.page)
    new("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
    new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)}, scroll)
    tab.btn, tab.scroll, tab.tw = btn, scroll, tw
    self.tabs[name] = tab
    self.order[#self.order + 1] = name

    local win = self
    local function select()
        for _, n in ipairs(win.order) do
            local t = win.tabs[n]
            local on = n == name
            t.scroll.Visible = on
            t.on = on
            -- the active tab is the same color as the page and overlaps its top line, so it looks attached
            t.btn.BackgroundColor3 = on and PAGE or FRAME
            t.btn.Size = UDim2.fromOffset(t.tw, on and 27 or 24)
            t.btn.ZIndex = on and 6 or 4
        end
    end
    btn.Activated:Connect(select)
    btn.MouseEnter:Connect(function() if not tab.on then tween(btn, {BackgroundColor3 = ROW_HOVER}) end end)
    btn.MouseLeave:Connect(function() if not tab.on then tween(btn, {BackgroundColor3 = FRAME}) end end)
    if not self.active then self.active = name select() end

    local nextOrder = 0
    local function row(h)
        nextOrder = nextOrder + 1
        local f = new("Frame", {BackgroundColor3 = ROW, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, h), ZIndex = 5,
            LayoutOrder = nextOrder}, scroll)
        round(f, 5)
        stroke(f, LINE, 1, 0.4)
        return f
    end

    function tab:Section(text)
        nextOrder = nextOrder + 1
        local f = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = nextOrder, ZIndex = 5}, scroll)
        local l = new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Font = FONT,
            Text = string.upper(text), TextColor3 = ACCENT, TextSize = 11, ZIndex = 6}, f)
        new("UIPadding", {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 6)}, l)
        new("Frame", {BackgroundColor3 = LINE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(1, 0, 0, 1), ZIndex = 4}, f)
        l.BackgroundColor3 = PAGE
        l.BackgroundTransparency = 0
    end

    function tab:Label(text)
        local f = row(22)
        new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0), Font = FONT,
            Text = text, TextColor3 = DARK, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, f)
    end

    function tab:Button(text, cb)
        local f = row(28)
        f.BackgroundColor3 = ACCENT
        grad(f, ACCENT_LIGHT, Color3.fromRGB(16, 84, 190))
        local b = new("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, -8), Position = UDim2.new(0, 6, 0, 4), Font = FONT, Text = text,
            TextColor3 = WHITE, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            TextStrokeColor3 = INK, TextStrokeTransparency = 0.6, AutoButtonColor = false, ZIndex = 6}, f)
        new("UITextSizeConstraint", {MaxTextSize = 13, MinTextSize = 7}, b)
        b.MouseButton1Down:Connect(function() tween(f, {Size = UDim2.new(1, -4, 0, 26)}, 0.06) end)
        local function up() tween(f, {Size = UDim2.new(1, 0, 0, 28)}, 0.08) end
        b.MouseButton1Up:Connect(up)
        b.MouseLeave:Connect(up)
        b.Activated:Connect(function() if cb then task.spawn(cb) end end)
    end

    function tab:Toggle(text, default, cb)
        local f = row(28)
        local tl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(1, -62, 1, -8), Font = FONT,
            Text = text, TextColor3 = INK, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6}, f)
        new("UITextSizeConstraint", {MaxTextSize = 13, MinTextSize = 7}, tl)
        -- retro switch: sunken track with a square knob that slides
        local track = new("TextButton", {BackgroundColor3 = DARK, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(38, 20), Text = "", AutoButtonColor = false, ZIndex = 6}, f)
        round(track, 4)
        stroke(track, INK, 1)
        local knob = new("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(14, 14), ZIndex = 7}, track)
        round(knob, 3)
        local value = default == true
        local function set(v, fire, instant)
            value = v
            local props1 = {BackgroundColor3 = v and ACCENT or DARK}
            local props2 = {Position = v and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)}
            if instant then
                track.BackgroundColor3 = props1.BackgroundColor3
                knob.Position = props2.Position
            else
                tween(track, props1)
                tween(knob, props2)
            end
            if fire and cb then task.spawn(cb, v) end
        end
        track.Activated:Connect(function() set(not value, true) end)
        f.MouseEnter:Connect(function() tween(f, {BackgroundColor3 = ROW_HOVER}) end)
        f.MouseLeave:Connect(function() tween(f, {BackgroundColor3 = ROW}) end)
        set(value, false, true)
        local ctl = {Set = function(v) set(v, true) end, Get = function() return value end}
        win.toggles[#win.toggles + 1] = ctl
        return ctl
    end

    function tab:Slider(text, min, max, default, cb)
        local f = row(44)
        local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 3), Size = UDim2.new(1, -70, 0, 20), Font = FONT,
            Text = text, TextColor3 = INK, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 6}, f)
        local val = new("TextLabel", {BackgroundColor3 = PAGE, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 4),
            Size = UDim2.fromOffset(44, 18), Font = FONT, Text = "", TextColor3 = ACCENT, TextSize = 12, ZIndex = 6}, f)
        round(val, 4)
        stroke(val, LINE, 1, 0.3)
        local track = new("Frame", {BackgroundColor3 = DARK, BorderSizePixel = 0, Position = UDim2.new(0, 12, 0, 32),
            Size = UDim2.new(1, -24, 0, 8), ZIndex = 6}, f)
        round(track, 4)
        local fill = new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0, Size = UDim2.new(0, 0, 1, 0), ZIndex = 7}, track)
        round(fill, 4)
        grad(fill, ACCENT_LIGHT, ACCENT, 90)
        local knob = new("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), ZIndex = 8}, track)
        round(knob, 4)
        stroke(knob, ACCENT, 2)
        local value = default
        local function set(v, fire)
            v = math.clamp(math.floor(v + 0.5), min, max)
            value = v
            local a = (v - min) / math.max(max - min, 1)
            fill.Size = UDim2.new(a, 0, 1, 0)
            knob.Position = UDim2.new(a, 0, 0.5, 0)
            val.Text = tostring(v)
            if fire and cb then task.spawn(cb, v) end
        end
        local sliding = false
        local function fromX(x)
            local a = track.AbsolutePosition.X
            set(min + (max - min) * math.clamp((x - a) / math.max(track.AbsoluteSize.X, 1), 0, 1), true)
        end
        f.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                sliding = true
                fromX(i.Position.X)
                i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then sliding = false end
                end)
            end
        end)
        win.conns[#win.conns + 1] = UIS.InputChanged:Connect(function(i)
            if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                fromX(i.Position.X)
            end
        end)
        set(value, false)
        return {Set = function(v) set(v, true) end, Get = function() return value end}
    end

    -- checkbox dropdown: selected is a set {name = true}, cb receives a copy of the set on every click
    function tab:Dropdown(text, options, selected, cb)
        local HEAD, ITEM = 28, 20
        local visible = math.min(#options, 7) * ITEM
        local f = row(HEAD)
        f.ClipsDescendants = true
        local head = new("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD), Text = "", AutoButtonColor = false, ZIndex = 6}, f)
        new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0.55, -10, 1, 0), Font = FONT,
            Text = text, TextColor3 = INK, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, head)
        local sum = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.55, 0, 0, 0), Size = UDim2.new(0.45, -30, 1, 0), Font = FONT,
            Text = "", TextColor3 = ACCENT, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 7}, head)
        local arrow = new("TextLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(14, 14), Font = FONT, Text = "+", TextColor3 = INK, TextSize = 14, ZIndex = 7}, head)
        local list = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, 6, 0, HEAD),
            Size = UDim2.new(1, -12, 0, visible), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4, ScrollBarImageColor3 = LINE, Visible = false, ZIndex = 7}, f)
        new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, list)
        local sel = {}
        for k, v in pairs(selected or {}) do if v then sel[k] = true end end
        local marks = {}
        local function refresh()
            local n, first = 0, nil
            for _, o in ipairs(options) do
                marks[o].Visible = sel[o] == true
                if sel[o] then n = n + 1 first = first or o end
            end
            sum.Text = n == 0 and "None" or (n == 1 and first or (n .. " selected"))
        end
        local open = false
        local function setOpen(v)
            open = v
            list.Visible = v
            arrow.Text = v and "-" or "+"
            f.Size = UDim2.new(1, 0, 0, v and (HEAD + visible + 6) or HEAD)
        end
        for i, o in ipairs(options) do
            local b = new("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, -6, 0, ITEM), Text = "", AutoButtonColor = false,
                LayoutOrder = i, ZIndex = 8}, list)
            local box = new("Frame", {BackgroundColor3 = PAGE, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0),
                Size = UDim2.fromOffset(14, 14), ZIndex = 9}, b)
            round(box, 3)
            stroke(box, ACCENT, 1.5)
            marks[o] = new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.fromOffset(8, 8), Visible = false, ZIndex = 10}, box)
            round(marks[o], 2)
            new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 28, 0, 0), Size = UDim2.new(1, -30, 1, 0), Font = FONT,
                Text = o, TextColor3 = INK, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 9}, b)
            b.MouseEnter:Connect(function() b.BackgroundTransparency = 0 b.BackgroundColor3 = ROW_HOVER end)
            b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
            b.Activated:Connect(function()
                if sel[o] then sel[o] = nil else sel[o] = true end
                refresh()
                if cb then
                    local c = {}
                    for k in pairs(sel) do c[k] = true end
                    task.spawn(cb, c)
                end
            end)
        end
        head.Activated:Connect(function() setOpen(not open) end)
        refresh()
    end

    return tab
end


CleanupWin = CleanupCrew.new("Tisha's Cleanup Crew")
CleanupTab = CleanupWin:Tab("Autofarm")
genv.TishaCleanupCrew = CleanupWin
end
local CREDITS = "Created by: jorginhoo._ and zeb"
-- same API the options use; Notify shows a short message in the footer
local WindUI = {}
function WindUI:Notify(o)
if type(o) ~= "table" or not CleanupWin or CleanupWin.dead then return end
local msg = tostring(o.Title or "") .. ": " .. tostring(o.Content or "")
if #msg > 30 then msg = msg:sub(1, 29) .. "." end
CleanupWin:Status(msg)
task.delay(tonumber(o.Duration) or 4, function()
if CleanupWin and not CleanupWin.dead then CleanupWin:Status(CREDITS) end
end)
end
local Window = {SelectTab = function() end}
-- the only options shown in the GUI; every other option still exists but stays hidden
local SHOWN = {"Dodge normal twisteds distance", "Dodge dangerous twisteds distance", "Max Heals Limit"}
local SHOWN_LABEL = {["Dodge normal twisteds distance"] = "Dodge Normal", ["Dodge dangerous twisteds distance"] = "Dodge Dangerous", ["Max Heals Limit"] = "Max Heals"}
-- options of the "Autofarm Actions" dropdown: pick = which item flag it turns on, use = which hidden toggles it turns on
local FARM_ACTIONS = {
{name = "Auto Pick Up Capsules", pick = "caps"},
{name = "Auto Pick Up Extraction Items", pick = "extr"},
{name = "Auto Pick Up Tapes", pick = "tape"},
{name = "Auto Pick Up StarPillows", pick = "pillow"},
{name = "Auto Pick Up Event Items", pick = "event"},
{name = "Auto Use Items", use = {"Auto Use Items"}},
{name = "Auto Use Extraction Items", use = {"Auto Use Extraction Items"}},
{name = "Auto Use Stamina Items", use = {"Auto Use Stamina Items"}},
{name = "Auto Use Heals", pick = "heal", use = {"Auto Use Heal Items"}},
{name = "Auto TP Elevator", use = {"Auto TP Elevator"}},
{name = "Auto Squirm Escape", use = {"Auto Squirm Escape"}},
{name = "Instant Skillcheck", use = {"Instant Skillcheck"}},
{name = "Auto Vote Best Card", use = {"Auto Vote Best Card"}},
{name = "Anti AFK", use = {"Anti AFK"}},
{name = "Force Get Items", use = {"Force Autofarm Get Items"}},
{name = "Auto Encounter Twisteds (Experimental)", use = {"Auto Encounter Twisteds On Panic (Experimental)"}},
}
local ACTIONS_DEFAULT = {}
for _, n in ipairs({"Auto Pick Up Capsules", "Auto Pick Up Extraction Items", "Auto Pick Up Tapes", "Auto Use Items",
"Auto Use Extraction Items", "Auto Use Stamina Items", "Auto Use Heals", "Auto TP Elevator", "Auto Squirm Escape",
"Instant Skillcheck", "Auto Vote Best Card", "Anti AFK"}) do ACTIONS_DEFAULT[n] = true end
local ACT = {caps = false, event = false, heal = false, extr = false, tape = false, pillow = false}
local ComponentBuilder = {queue = {}, seq = 0, reg = {}}
local function queue(kind, tabName, config)
ComponentBuilder.seq = ComponentBuilder.seq + 1
local q = ComponentBuilder.queue
q[tabName] = q[tabName] or {}
q[tabName][#q[tabName] + 1] = {kind = kind, config = config, seq = ComponentBuilder.seq}
end
function ComponentBuilder:CreateToggle(tabName, config) queue("toggle", tabName, config) end
function ComponentBuilder:CreateButton(tabName, config) queue("button", tabName, config) end
function ComponentBuilder:CreateSlider(tabName, config) queue("slider", tabName, config) end
function ComponentBuilder:CreateDropdown(tabName, config) queue("drop", tabName, config) end
function ComponentBuilder:CreateMultiDropdown(tabName, config) queue("multi", tabName, config) end
-- registers an option (hidden) and applies its default exactly like before
local function register(e)
local c = e.config
local name = c.Name or "Option"
local cb = c.Callback or function() end
local r = {kind = e.kind, cfg = c, cb = cb, state = false}
ComponentBuilder.reg[name] = r
if e.kind == "toggle" then
r.state = c.CurrentValue or false
function r.set(v)
r.state = v
pcall(cb, v)
end
if r.state then pcall(cb, true) end
elseif e.kind == "drop" then
local opts = c.Options or {}
pcall(cb, c.Default or opts[1])
elseif e.kind == "multi" then
local map = {}
for _, n in ipairs(c.Default or {}) do map[n] = true end
pcall(cb, map)
end
end
function ComponentBuilder:Build()
for tabName, list in pairs(ComponentBuilder.queue) do
for _, e in ipairs(list) do
pcall(register, e)
end
end
ComponentBuilder.queue = {}
local reg = ComponentBuilder.reg
local farmOn = false
local actSel = ACTIONS_DEFAULT
local function applyActions()
local want, anyPick = {}, false
for _, a in ipairs(FARM_ACTIONS) do
local on = farmOn and actSel[a.name] == true
if a.pick then
ACT[a.pick] = on
if on then anyPick = true end
end
for _, n in ipairs(a.use or {}) do want[n] = want[n] or on end
end
local pr = reg["Pick Up Items On Autofarm"]
if pr and pr.set and pr.state ~= anyPick then pr.set(anyPick) end
for n, w in pairs(want) do
local r = reg[n]
if r and r.set and r.state ~= w then r.set(w) end
end
end
CleanupTab:Section("Farm")
CleanupTab:Toggle("Autofarm", false, function(v)
farmOn = v
local af = reg["Autofarm"]
if v then
applyActions()
if af and af.set then af.set(true) end
else
if af and af.set then af.set(false) end
applyActions()
end
end)
local actionNames = {}
for _, a in ipairs(FARM_ACTIONS) do actionNames[#actionNames + 1] = a.name end
CleanupTab:Dropdown("Autofarm Actions", actionNames, ACTIONS_DEFAULT, function(map)
actSel = map
applyActions()
end)
local blr = reg["Autofarm Pick Up Blacklist"]
if blr then
CleanupTab:Dropdown("Auto Pick Up Items Blacklist", blr.cfg.Options or {}, {}, function(map) pcall(blr.cb, map) end)
end
local buyToggle = reg["Auto Buy Dandy Shop"]
local buyBlacklist = reg["Auto Buy Dandy Shop Blacklist"]
if buyToggle or buyBlacklist then
CleanupTab:Section("Dandy Shop")
if buyToggle then
CleanupTab:Toggle("Auto Buy Dandy Shop", buyToggle.state, function(v)
if buyToggle.set then buyToggle.set(v) end
end)
end
if buyBlacklist then
local defaults = {}
for _, name in ipairs(buyBlacklist.cfg.Default or {}) do defaults[name] = true end
CleanupTab:Dropdown("Auto Buy Dandy Shop Blacklist", buyBlacklist.cfg.Options or {}, defaults, function(map)
pcall(buyBlacklist.cb, map)
end)
end
end
-- everything starts off until Autofarm is turned on
applyActions()
CleanupTab:Section("Settings")
for _, n in ipairs(SHOWN) do
local r = reg[n]
if r and r.kind == "slider" then
local c = r.cfg
CleanupTab:Slider(SHOWN_LABEL[n] or n, c.Min or 1, c.Max or 50, c.Default or c.Min or 1, function(v) pcall(r.cb, v) end)
end
end
-- deleting the GUI turns every option off, including the hidden ones
CleanupWin:OnDestroy(function()
for _, r in pairs(reg) do
if r.kind == "toggle" and r.state and r.set then r.set(false) end
end
end)
end
local S = {}
local genProg = {}
local function partOf(x)
if x:IsA("BasePart") then return x end
if x:IsA("Model") then
local hrp = x:FindFirstChild("HumanoidRootPart")
if hrp then return hrp end
return x.PrimaryPart or x:FindFirstChildWhichIsA("BasePart", true)
end
return x:FindFirstChildWhichIsA("BasePart", true)
end
S.monAlias = {lethalanchorsoundtwisted = "DiodaMonster"}
local snap = {mon = {}, gen = {}, item = {}}
task.spawn(function()
while true do
local mon, gen, item = {}, {}, {}
local r = workspace:FindFirstChild("CurrentRoom")
if r then
for _, m in ipairs(r:GetChildren()) do
local a = m:FindFirstChild("Monsters")
if a then for _, x in ipairs(a:GetChildren()) do mon[#mon + 1] = x end end
local b = m:FindFirstChild("Generators")
if b then for _, x in ipairs(b:GetChildren()) do gen[#gen + 1] = x end end
local c = m:FindFirstChild("Items")
if c then for _, x in ipairs(c:GetChildren()) do item[#item + 1] = x end end
end
-- andar com estrutura diferente: procura as pastas em qualquer nivel
if #gen == 0 and #item == 0 and #mon == 0 and snap.deepUsed and tick() - (snap.deepAt or -100) <= 1 then
mon, gen, item = snap.mon, snap.gen, snap.item
elseif #gen == 0 and #item == 0 and #mon == 0 and tick() - (snap.deepAt or -100) > 1 then
snap.deepAt = tick()
-- varredura funda: enquanto roda, a lista de twisteds pode estar incompleta,
-- entao o Auto Hide nao deve disparar com base nela (ver needHide())
snap.scanning = true
for _, d in ipairs(r:GetDescendants()) do
if d:IsA("Folder") or d:IsA("Model") then
local dn = d.Name
if dn == "Generators" then for _, x in ipairs(d:GetChildren()) do gen[#gen + 1] = x end
elseif dn == "Items" then for _, x in ipairs(d:GetChildren()) do item[#item + 1] = x end
elseif dn == "Monsters" then for _, x in ipairs(d:GetChildren()) do mon[#mon + 1] = x end end
end
end
snap.deepUsed = (#gen + #item + #mon) > 0
snap.scanning = false
end
else
snap.deepUsed = false
end
snap.mon, snap.gen, snap.item = mon, gen, item
task.wait(0.2)
end
end)
local haz = {tend = {}, hand = {}}
haz.handNames = {BlotHand = true, BlotHand_L = true, BlotHand_R = true}
haz.cls = {Part = true, MeshPart = true, UnionOperation = true, WedgePart = true, CornerWedgePart = true,
TrussPart = true, SpawnLocation = true, Seat = true, VehicleSeat = true, Model = true, Decal = true, Texture = true}
local function inPlayer(v)
local a = v
while a and a ~= workspace do
if a:IsA("Model") and Players:GetPlayerFromCharacter(a) then return true end
a = a.Parent
end
return false
end
local function hazKind(v, n)
n = n or v.Name:lower()
if n:find("tendril", 1, true) or n:find("tentacle", 1, true) then return "tend" end
if n:find("puddle", 1, true) then return nil end
if haz.handNames[v.Name] and v:IsA("Model") then return "hand" end
end
local function hazClass(v)
return haz.cls[v.ClassName] == true
end
local function hazScan(v)
if not hazClass(v) then return end
local n = v.Name:lower()
if not (n:find("tendril", 1, true) or n:find("tentacle", 1, true)
or n:find("hand", 1, true) or n:find("blot", 1, true)) then return end
local isDecal = v:IsA("Decal") or v:IsA("Texture")
local t = isDecal and v.Parent or v
if not (t and (t:IsA("BasePart") or t:IsA("Model"))) then return end
local k = hazKind(v, n)
if not k then return end
if v == t then
local p = t.Parent
if p and (p:IsA("BasePart") or p:IsA("Model")) and hazKind(p) == k then return end
end
if inPlayer(t) then return end
haz[k][t] = true
end
local hazStarted = false
local function hazStart()
if hazStarted then return end
hazStarted = true
for _, v in ipairs(workspace:GetDescendants()) do hazScan(v) end
workspace.DescendantAdded:Connect(hazScan)
end
local veeBusy = false
local autoCalibrationEnabled = false
local autoElevatorEnabled = false
do
local autoSquirmEnabled = false
local squirmGrabbed = false
local squirmDir = "left"
task.spawn(function()
local ev = ReplicatedStorage:WaitForChild("Events")
local remote = ev:WaitForChild("TwistedSquirmGrab")
remote.OnClientEvent:Connect(function(action)
if action == "GrabStart" then
squirmGrabbed = true
elseif action == "GrabEnd" then
squirmGrabbed = false
end
end)
while true do
task.wait(0.06)
if autoSquirmEnabled and squirmGrabbed then
pcall(function()
if squirmDir == "left" then
remote:FireServer("Struggle", "left")
squirmDir = "right"
else
remote:FireServer("Struggle", "right")
squirmDir = "left"
end
end)
end
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Squirm Escape",
CurrentValue = false,
Callback = function(v) autoSquirmEnabled = v end,
})
end
local skillOrig = nil
do
local WHITE_GJ = Color3.new(1, 1, 1)
local function styleGJ(l)
if l:GetAttribute("TishaStyled2") then return end
l:SetAttribute("TishaStyled2", true)
local main = l:FindFirstChildOfClass("UIGradient")
if not main then
main = Instance.new("UIGradient")
main.Name = "TishaGJ"
main.Parent = l
end
for _, c in ipairs(l:GetChildren()) do
if c:IsA("UIGradient") and c ~= main then c.Enabled = false end
end
main.Enabled = true
main.Color = ColorSequence.new(Color3.fromRGB(246, 235, 155), Color3.fromRGB(243, 220, 104))
main.Rotation = 90
main.Offset = Vector2.new(0, 0)
main.Transparency = NumberSequence.new(0)
if not l:FindFirstChild("TishaGJ2") then
local st = Instance.new("UIStroke")
st.Name = "TishaGJ2"
st.Color = Color3.new(0, 0, 0)
st.Thickness = 1
st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
st.Parent = l
end
-- o degradê dourado do label tambem pinta a borda: um degradê preto dentro da borda garante a cor preta
local gjStroke = l:FindFirstChild("TishaGJ2")
if gjStroke and not gjStroke:FindFirstChild("TishaGJStroke") then
local sg = Instance.new("UIGradient")
sg.Name = "TishaGJStroke"
sg.Color = ColorSequence.new(Color3.new(0, 0, 0))
sg.Parent = gjStroke
end
l.TextColor3 = WHITE_GJ
l:GetPropertyChangedSignal("TextColor3"):Connect(function()
if l.TextColor3 ~= WHITE_GJ then l.TextColor3 = WHITE_GJ end
end)
end
task.spawn(function()
while true do
pcall(function()
local g = pg:FindFirstChild("Skillchecks")
local m = g and g:FindFirstChild("Shared")
local l = m and m:FindFirstChild("Result")
if l then styleGJ(l) end
end)
task.wait(1)
end
end)
end
local function skillSuper()
task.spawn(function()
pcall(function()
local g = pg:FindFirstChild("Skillchecks")
local m = g and g:FindFirstChild("Shared")
local l = m and m:FindFirstChild("Result")
if not l then return end
S.gjTweens = S.gjTweens or {}
for _, tw in ipairs(S.gjTweens) do pcall(function() tw:Cancel() end) end
S.gjTweens = {}
local st = l:FindFirstChild("TishaGJ2")
if not l:GetAttribute("TishaGJBusy") then
S.gjVis, S.gjTrans = l.Visible, l.TextTransparency
end
local tok = (l:GetAttribute("TishaGJTok") or 0) + 1
l:SetAttribute("TishaGJTok", tok)
l:SetAttribute("TishaGJBusy", true)
l.Text = "Great Job!"
l.TextTransparency = 0
if st then st.Transparency = 0 end
l.Visible = true
task.wait(1.7)
if l:GetAttribute("TishaGJTok") ~= tok then return end
local info = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local t1 = TweenService:Create(l, info, {TextTransparency = 1})
S.gjTweens[#S.gjTweens + 1] = t1
t1:Play()
if st then
local t2 = TweenService:Create(st, info, {Transparency = 1})
S.gjTweens[#S.gjTweens + 1] = t2
t2:Play()
end
task.wait(0.45)
if l:GetAttribute("TishaGJTok") ~= tok then return end
if l.Text == "Great Job!" then
l.Visible = S.gjVis
l.TextTransparency = S.gjTrans
end
if st then st.Transparency = 0 end
l:SetAttribute("TishaGJBusy", nil)
end)
end)
return "supercomplete"
end
local function calibrationStep()
if not autoCalibrationEnabled and not skillOrig then return end
local ev = ReplicatedStorage:FindFirstChild("Events")
ev = ev and ev:FindFirstChild("SkillcheckUpdate")
if not ev then return end
local cur = getcallbackvalue and getcallbackvalue(ev, "OnClientInvoke")
if autoCalibrationEnabled then
if cur ~= skillSuper then
if cur ~= nil then skillOrig = cur end
ev.OnClientInvoke = skillSuper
end
else
if skillOrig and cur == skillSuper then ev.OnClientInvoke = skillOrig end
skillOrig = nil
end
end
task.spawn(function()
while true do
task.wait(0.2)
pcall(calibrationStep)
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Instant Skillcheck",
CurrentValue = false,
Callback = function(v)
autoCalibrationEnabled = v
pcall(calibrationStep)
end,
})
local function getElevatorPos()
local e = workspace:FindFirstChild("Elevators")
e = e and e:FindFirstChild("Elevator")
if not e then return nil end
local b = e:FindFirstChild("Base")
if b and b:IsA("BasePart") then return b.Position + Vector3.new(0, 4, 0) end
return e:GetPivot().Position + Vector3.new(0, 4, 0)
end
local function allGeneratorsDone()
local info = workspace:FindFirstChild("Info")
local c = info and info:FindFirstChild("GeneratorsCompleted") and info.GeneratorsCompleted.Value
local r = info and info:FindFirstChild("RequiredGenerators") and info.RequiredGenerators.Value
if type(c) == "number" and type(r) == "number" and r > 0 then return c >= r end
return false
end
local function isInsideElevator(hrp)
local e = workspace:FindFirstChild("Elevators")
e = e and e:FindFirstChild("Elevator")
if not e then return false end
local ok, cf, size = pcall(function() return e:GetBoundingBox() end)
if not ok or not cf then return false end
local rel = cf:PointToObjectSpace(hrp.Position)
return math.abs(rel.X) <= size.X / 2 + 2
and math.abs(rel.Z) <= size.Z / 2 + 2
and math.abs(rel.Y) <= size.Y / 2 + 8
end
do
local elevatorArmed = true
local elevatorNotDoneSince = nil
local elevatorFirstTp = nil
local elevCond = "Instant"
local elevGo = false
local panicStart, panicLastTp = nil, -100
local timerCache, timerAt = nil, -100
-- tempo restante do elevador: procura um valor com nome de timer em Info / Elevators
local function elevTimeLeft()
local now = tick()
if now - timerAt < 0.5 then return timerCache end
timerAt = now
timerCache = nil
local function parse(v)
local x = v.Value
if type(x) == "number" then return x end
if type(x) == "string" then
local m, sc = x:match("^(%d+):(%d+)$")
if m then return tonumber(m) * 60 + tonumber(sc) end
return tonumber(x)
end
return nil
end
local roots = {workspace:FindFirstChild("Info"), workspace:FindFirstChild("Elevators")}
for _, root in ipairs(roots) do
if root then
for _, d in ipairs(root:GetDescendants()) do
if d:IsA("ValueBase") then
local n = d.Name:lower()
if n:find("time", 1, true) or n:find("countdown", 1, true) then
local t = parse(d)
if t then
timerCache = t
return t
end
end
end
end
end
end
return nil
end
local function everyoneReady()
local igp = workspace:FindFirstChild("InGamePlayers")
if igp then
for _, f in ipairs(igp:GetChildren()) do
if f.Name ~= me.Name then
local st = f:FindFirstChild("Stats")
local ie = st and st:FindFirstChild("InElevator")
if ie and ie:IsA("BoolValue") and ie.Value then return true end
end
end
end
local t = elevTimeLeft()
return t ~= nil and t > 0 and t <= 5
end
RS.Stepped:Connect(function()
if not autoElevatorEnabled or veeBusy then return end
local Info = workspace:FindFirstChild("Info")
local panic = Info and Info:FindFirstChild("Panic") and Info.Panic.Value == true
local done = allGeneratorsDone()
if not (panic or done) then
panicStart = nil
elevGo = false
elevatorNotDoneSince = elevatorNotDoneSince or tick()
if tick() - elevatorNotDoneSince >= 3 then
elevatorArmed = true
elevatorFirstTp = nil
end
return
end
elevatorNotDoneSince = nil
if elevCond == "Everyone At Elevator" and not elevGo then
if everyoneReady() then elevGo = true else return end
end
local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
if not hrp then return end
if panic then
-- modo panico: teleporta a cada 0.5s durante 4s
panicStart = panicStart or tick()
if tick() - panicStart > 4 then return end
if tick() - panicLastTp >= 0.5 then
panicLastTp = tick()
local pos = getElevatorPos()
if pos then hrp.CFrame = CFrame.new(pos) end
end
return
end
if not elevatorArmed then return end
if isInsideElevator(hrp) then
elevatorArmed = false
return
end
if elevatorFirstTp and tick() - elevatorFirstTp > 1.5 then
elevatorArmed = false
return
end
local pos = getElevatorPos()
if pos then
elevatorFirstTp = elevatorFirstTp or tick()
hrp.CFrame = CFrame.new(pos)
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto TP Elevator",
CurrentValue = false,
Callback = function(v)
autoElevatorEnabled = v
elevatorArmed = true
elevatorNotDoneSince = nil
elevatorFirstTp = nil
panicStart = nil
elevGo = false
end,
})
ComponentBuilder:CreateDropdown("Automations", {
Name = "Auto TP Elevator Conditions",
Options = {"Instant", "Everyone At Elevator"},
Default = "Instant",
Callback = function(v)
elevCond = v
elevGo = false
panicStart = nil
end,
})
end
local savedPosition = nil
local originalGravity = 196.2
local collectingState = false
local RANK = {caps = 1, heal = 2, tape = 3, event = 4, extr = 5, other = 6}
local PICK = ACT
local INVENTORY_MAX = 3
local function slotFilled(slot)
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if not (v and v:IsA("ValueBase")) then return false end
local x = v.Value
return x ~= nil and x ~= "" and x ~= false and tostring(x):lower() ~= "none"
end
local function getInventory()
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and (igp:FindFirstChild(me.Name) or igp:FindFirstChild(tostring(me.UserId)))
return mine and mine:FindFirstChild("Inventory")
end
local function inventoryFull()
local inv = getInventory()
if not inv then return false end
local filled, cap = 0, INVENTORY_MAX
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") and slotFilled(slot) then
filled = filled + 1
if slot.Name == "Slot4" then cap = 4 end
end
end
return filled >= cap
end
local function hasAny(n, list)
for _, w in ipairs(list) do
if n:find(w, 1, true) then return true end
end
return false
end
S.farm = {on = false, pick = true, bl = {}, maxHeals = 2, hAt = -100, hN = 0}
function S.farm.stopText(t)
local u = tostring(t):upper()
return u:find("STOP EXTRACTING", 1, true) ~= nil or u:find("PARAR A EXTRA", 1, true) ~= nil
or u:find("PARAR EXTRA", 1, true) ~= nil
end
function S.farm.gui()
local F = S.farm
-- o jogo pode ter mais de um label com o texto de parar a extracao (um escondido, outro no HUD):
-- guarda TODOS e vale se qualquer um estiver visivel
if not F.guiList or tick() - (F.guiAt or -100) > 2 then
F.guiAt = tick()
F.guiList = {}
for _, d in ipairs(pg:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and S.farm.stopText(d.Text) then
F.guiList[#F.guiList + 1] = d
end
end
end
for _, o in ipairs(F.guiList) do
if o.Parent and S.farm.stopText(o.Text) then
local shown = true
local a = o
while a and a ~= pg do
if a:IsA("GuiObject") and not a.Visible then shown = false break end
if a:IsA("ScreenGui") and not a.Enabled then shown = false break end
a = a.Parent
end
if shown then return true end
end
end
return false
end
function S.farm.raw()
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
local d = mine and mine:FindFirstChild("Decoding")
return (d and d.Value == "Generator") or S.farm.gui()
end
function S.farm.srv()
local F = S.farm
if F.raw() then F.srvAt = tick() end
-- segura 0.6s depois do ultimo sinal (o valor do servidor pode piscar)
return tick() - (F.srvAt or -100) < 0.6
end
S.farm.barnC = setmetatable({}, {__mode = "k"})
function S.farm.isBarn(g)
if not g then return false end
local c = S.farm.barnC[g]
if c == nil then
c = g:FindFirstChild("ScreenBorder", true) ~= nil
S.farm.barnC[g] = c
end
return c
end
function S.farm.extracting()
return S.farm.localExt == true or S.farm.srv()
end
function S.farm.picking()
local F = S.farm
if not (F.on and F.pick) then return false end
if F.extracting() and not F.force then return false end
return true
end
-- Pick-up pausa: 5s depois de tomar hit, e 5s depois de um twisted te perseguir/ver
S.hitAt, S.chaseAt = -100, -100
task.spawn(function()
local lastHp, lastHum = nil, nil
while true do
task.wait(0.1)
pcall(function()
local c = me.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
if h then
if h ~= lastHum then lastHum = h lastHp = h.Health end
if h.Health < lastHp - 0.01 then S.hitAt = tick() end
lastHp = h.Health
end
for _, m in ipairs(snap.mon) do
local cv = m:FindFirstChild("ChasingValue")
if cv and (cv.Value == me.Name or (cv:IsA("ObjectValue") and cv.Value and cv.Value.Name == me.Name)) then
S.chaseAt = tick()
break
end
end
end)
end
end)
function S.pickBlocked()
local now = tick()
return now - S.hitAt < 1 or now - S.chaseAt < 1
end
function S.farm.heals()
local F = S.farm
if tick() - F.hAt < 0.1 then return F.hN end
F.hAt = tick()
local n = 0
local inv = getInventory()
if inv then
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") then
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if v and v:IsA("ValueBase") then
local x = v.Value
if typeof(x) == "Instance" then x = x.Name end
x = tostring(x or "")
if x:find("Bandage", 1, true) or x:find("HealthKit", 1, true) then n = n + 1 end
end
end
end
end
F.hN = n
return n
end
local function pickKindStarPillow(it)
local n = it.Name
if n == "StarPillowLocal" then
if PICK.pillow then return "other", true end
return nil
end
end
local function pickKind(it)
local n = it.Name
if n:find("Fake", 1, true) or n:find("Stopwatch", 1, true) then return nil end
local F = S.farm
if not F.picking() or F.bl[n] then return nil end
if hasAny(n, {"Bandage", "HealthKit"}) then
if PICK.heal and F.heals() < F.maxHeals then return "heal", true end
return nil
end
if hasAny(n, {"JumperCable", "SkillCheckCandy", "ExtractionSpeedCandy", "Instructions"}) then
if PICK.extr then return "extr", true end
return nil
end
if n:find("Tape", 1, true) then
if PICK.tape then return "tape", false end
return nil
end
local pillowKind, pillowNeedsInv = pickKindStarPillow(it)
if pillowKind then return pillowKind, pillowNeedsInv end
if n == "StarPillowLocal" then return nil end
if hasAny(n, {"Pumpkin", "Ornament", "Basket"}) then
if PICK.event then return "event", false end
return nil
end
return nil
end
local function anyPickEnabled()
return S.farm.picking()
end
local function endCollecting(hrp)
if collectingState then
collectingState = false
workspace.Gravity = originalGravity
local h = hrp or (me.Character and me.Character:FindFirstChild("HumanoidRootPart"))
if savedPosition and h then h.CFrame = savedPosition end
savedPosition = nil
end
end
function S.farm.bad(...)
for _, o in ipairs({...}) do
local x = o
while x and x ~= workspace do
if x.Name == "GigiHoard" or x.Name == "Noclip" or x.Name == "NoClip_Collider" then return true end
x = x.Parent
end
end
return false
end
function S.farm.targets(room)
local targets = {}
if S.pickBlocked() then return targets end
if S.farm.picking() and PICK.caps and not S.farm.bl.ResearchCapsule then
local F = S.farm
if tick() - (F.capAt or -100) > 0.5 or F.capRoom ~= room then
F.capAt = tick()
F.capRoom = room
F.capList = {}
for _, m in ipairs(room:GetDescendants()) do
if m.Name:find("ResearchCapsule", 1, true) and (m:IsA("Model") or m:IsA("BasePart")) then
F.capList[#F.capList + 1] = m
end
end
end
for _, m in ipairs(F.capList) do
if m.Parent then
local part = partOf(m)
local prompt = m:FindFirstChildWhichIsA("ProximityPrompt", true)
if part and prompt and prompt.Enabled and not S.farm.bad(m, part, prompt) then
targets[#targets + 1] = {part = part, prompt = prompt, rank = RANK.caps}
end
end
end
end
if S.farm.picking() then
local full = nil
for _, it in ipairs(snap.item) do
if it.Parent then
local kind, needsInv = pickKind(it)
if kind then
if needsInv then
if full == nil then full = inventoryFull() end
end
if not (needsInv and full) then
local part = partOf(it)
local prompt = it:FindFirstChildWhichIsA("ProximityPrompt", true)
local isStarPillow = it.Name == "StarPillowLocal" or it.Name:find("StarPillow", 1, true) ~= nil
-- StarPillows podem ser coletados por contato e nao ter ProximityPrompt.
if part and ((prompt and prompt.Enabled) or (isStarPillow and not prompt))
and not S.farm.bad(it, part, prompt) then
targets[#targets + 1] = {part = part, prompt = prompt, rank = RANK[kind], center = isStarPillow}
end
end
end
end
end
end
return targets
end
function S.farm.hasTargets()
local room = workspace:FindFirstChild("CurrentRoom")
if not room then return false end
return #S.farm.targets(room) > 0
end
task.spawn(function()
while true do
task.wait()
if anyPickEnabled() then
pcall(function()
local char = me.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local room = workspace:FindFirstChild("CurrentRoom")
if not (hrp and room) then
if collectingState then
savedPosition = nil
endCollecting(hrp)
end
return
end
if veeBusy then return end
if S.farm.extracting() and not S.farm.force then
if collectingState then
savedPosition = nil
endCollecting(hrp)
end
return
end
local targets = S.farm.targets(room)
if #targets > 0 then
if not collectingState then
collectingState = true
savedPosition = hrp.CFrame
if workspace.Gravity > 0 then
originalGravity = workspace.Gravity
end
workspace.Gravity = 0
end
local t = targets[1]
for i = 2, #targets do
if targets[i].rank < t.rank then t = targets[i] end
end
local ppos = t.part.Position
pcall(function()
local par = t.prompt and t.prompt.Parent
if par and par:IsA("BasePart") then ppos = par.Position
elseif par and par:IsA("Attachment") then ppos = par.WorldPosition end
end)
if t.center then
-- StarPillowLocal: posiciona o personagem exatamente no centro da peça.
for _ = 1, 5 do
hrp.CFrame = CFrame.new(t.part.Position)
task.wait()
end
else
hrp.CFrame = CFrame.new(ppos - Vector3.new(0, 7, 0))
task.wait()
end
if t.center then
elseif not t.prompt then
if firetouchinterest then
pcall(function()
firetouchinterest(hrp, t.part, 0)
firetouchinterest(hrp, t.part, 1)
end)
end
elseif t.prompt and fireproximityprompt then
pcall(function()
t.prompt.HoldDuration = 0
t.prompt.RequiresLineOfSight = false
end)
for _ = 1, 12 do
fireproximityprompt(t.prompt)
end
end

else
endCollecting(hrp)
end
end)
else
endCollecting()
-- nenhum pick-up ligado: nao precisa checar a cada frame
task.wait(0.1)
end
end
end)
task.spawn(function()
while true do
task.wait(0.25)
local now = tick()
for _, g in ipairs(snap.gen) do
local st = g:FindFirstChild("Stats")
local cVal = st and st:FindFirstChild("CurrentAmount")
if cVal then
local amt = math.floor(tonumber(cVal.Value) or 0)
local pr = genProg[g]
if not pr then
genProg[g] = {v = amt, t = -100}
elseif pr.v ~= amt then
pr.v = amt
pr.t = now
end
end
end
end
end)
S.itemList = {
"StarPillow", "Valve",
"Jawbreaker", "JumperCable", "ExtractionSpeedCandy", "SkillCheckCandy", "HealthKit",
"Bandage", "SpeedCandy", "StealthCandy", "StaminaCandy", "ProteinBar", "Tape",
"SmokeBomb", "Instructions", "AirHorn", "Gumball", "PopBottle", "Pop", "Chocolate",
"ChocolateBox", "DandyEasterEggs", "ChristmasCookie", "FakeCapsule", "BonBon",
"ResearchCapsule", "EjectButton", "Stopwatch", "Ornament", "Pumpkins", "Basket"
}
-- Auto Buy Dandy Shop
-- Usa somente a interação normal do ProximityPrompt, sem teleportes ou chamadas de executor.
do
local allowed = {}
for _, name in ipairs({"Bandage", "HealthKit", "ExtractionSpeedCandy", "SkillCheckCandy", "Jawbreaker", "JumperCable",
"Instructions", "BonBon", "Valve", "ResearchCapsule", "Tape", "Pumpkins", "Basket", "DandyEasterEggs",
"ChristmasCookie", "Ornament"}) do
allowed[name] = true
end

local defaultBuyBlacklist = {}
for _, name in ipairs(S.itemList) do
    if not allowed[name] then defaultBuyBlacklist[#defaultBuyBlacklist + 1] = name end
end

S.buyOn = false
S.buyBL = {}
for _, name in ipairs(defaultBuyBlacklist) do S.buyBL[name] = true end

ComponentBuilder:CreateToggle("Automations", {
    Name = "Auto Buy Dandy Shop",
    CurrentValue = false,
    Callback = function(v) S.buyOn = v end,
})
ComponentBuilder:CreateMultiDropdown("Automations", {
    Name = "Auto Buy Dandy Shop Blacklist",
    Options = S.itemList,
    Default = defaultBuyBlacklist,
    Callback = function(map) S.buyBL = map or {} end,
})

local normalizedItems = {}
for _, name in ipairs(S.itemList) do
    normalizedItems[#normalizedItems + 1] = {
        key = name:lower():gsub("[^%a]", ""),
        name = name
    }
end
table.sort(normalizedItems, function(a, b) return #a.key > #b.key end)

local function matchShopItem(text)
    if type(text) ~= "string" then return nil end
    local normalized = text:lower():gsub("[^%a]", "")
    for _, entry in ipairs(normalizedItems) do
        if entry.key ~= "" and normalized:find(entry.key, 1, true) then
            return entry.name
        end
    end
    if normalized:find("medkit", 1, true) then return "HealthKit" end
    return nil
end

local function readShopPrice(prompt)
    local text = tostring(prompt.ObjectText or "") .. " " .. tostring(prompt.ActionText or "")
    local price = text:match("(%d+)%s*[Tt]apes?")
    if not price then return nil end
    return tonumber(price)
end

local function getTapeBalance()
    local info = workspace:FindFirstChild("Info")
    local stats = info and info:FindFirstChild("PlayerStats")
    local playerStats = stats and stats:FindFirstChild(me.Name)
    local value = playerStats and playerStats:FindFirstChild("SurvivalPoints")
    return value and tonumber(value.Value) or nil
end

local shopAttempted = {}
local shopBusy = false

local function scanDandyShop()
    local elevators = workspace:FindFirstChild("Elevators")
    local elevator = elevators and elevators:FindFirstChild("Elevator")
    local store = elevator and elevator:FindFirstChild("DandyStore")
    if not store then return end

    local character = me.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local balance = getTapeBalance()
    if balance == nil then return end

    for _, slot in ipairs(store:GetChildren()) do
        if not S.buyOn then return end
        if slot.Name:match("^Slot%d+$") then
            local prompt = slot:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then
                local itemName = matchShopItem(tostring(slot:GetAttribute("Item") or ""))
                    or matchShopItem(tostring(slot:GetAttribute("ItemName") or ""))
                    or matchShopItem(prompt.ObjectText)
                    or matchShopItem(prompt.ActionText)

                if not itemName then
                    for _, descendant in ipairs(slot:GetDescendants()) do
                        itemName = matchShopItem(descendant.Name)
                        if not itemName and descendant:IsA("StringValue") then
                            itemName = matchShopItem(descendant.Value)
                        end
                        if itemName then break end
                    end
                end

                local price = readShopPrice(prompt)
                local key = slot.Name .. ":" .. tostring(itemName or "unknown")
                local promptPart = prompt.Parent
                while promptPart and not promptPart:IsA("BasePart") do
                    promptPart = promptPart.Parent
                end
                local distance = promptPart and (root.Position - promptPart.Position).Magnitude or math.huge
                local maxDistance = math.max(0, tonumber(prompt.MaxActivationDistance) or 0)

                if itemName
                    and not S.buyBL[itemName]
                    and price
                    and balance >= price
                    and distance <= maxDistance
                    and not shopAttempted[key]
                    and not shopBusy then

                    shopBusy = true
                    shopAttempted[key] = true

                    -- Dispara apenas a interação padrão quando o personagem já está no alcance.
                    local ok = pcall(function()
                        prompt:InputHoldBegin()
                        task.wait(math.max(0.1, tonumber(prompt.HoldDuration) or 0.1) + 0.1)
                        prompt:InputHoldEnd()
                    end)

                    task.wait(0.6)
                    local newBalance = getTapeBalance()
                    if not ok or (newBalance and newBalance == balance) then
                        -- Permite tentar novamente caso o servidor não tenha aceitado a interação.
                        shopAttempted[key] = nil
                    end
                    shopBusy = false
                    balance = newBalance or balance
                end
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.35)
        if S.buyOn and not shopBusy then
            pcall(scanDandyShop)
        end
        if not S.buyOn then
            table.clear(shopAttempted)
        end
    end
end)
end
-- Visuals: Item ESP blacklist
-- Visuals: FOV
-- Automations: Auto Heal
do
local healOn, healBusy, lastHeal = false, false, 0
local TWO_LIFE = {shelly = true, vee = true, astro = true, sprout = true, pebble = true, bassie = true, bobette = true, gourdy = true}
local function toonIs2Life()
local c = me.Character
local list = {c and c.Name}
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
if mine then list[#list + 1] = mine:GetAttribute("ToonName") end
for _, a in ipairs({"Toon", "Character", "CharacterName", "SelectedToon", "ToonName"}) do
list[#list + 1] = me:GetAttribute(a)
end
for _, n in ipairs(list) do
if type(n) == "string" and TWO_LIFE[n:lower():gsub("monster", "")] then return true end
end
return false
end
local function slotItem(slot)
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if not (v and v:IsA("ValueBase")) then return "" end
local x = v.Value
if typeof(x) == "Instance" then x = x.Name end
return tostring(x or ""):lower()
end
local function findSlot(inv, kind)
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") then
local n = slotItem(slot)
if kind == "band" and n:find("bandage", 1, true) then return slot end
if kind == "kit" and (n:find("healthkit", 1, true) or n:find("medkit", 1, true) or n:find("health kit", 1, true)) then return slot end
end
end
return nil
end
task.spawn(function()
while true do
task.wait(0.25)
if healOn and not healBusy then
pcall(function()
local char = me.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local inv = char and char:FindFirstChild("Inventory")
if not inv then
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
inv = mine and mine:FindFirstChild("Inventory")
end
if not (hum and inv) or hum.Health <= 0 then return end
local max = hum.MaxHealth
if max > 10 then max = 3 end
if toonIs2Life() then max = 2 end
local hp = math.floor(hum.Health + 0.5)
local missing = max - hp
if missing <= 0 or tick() - lastHeal < 1.5 then return end
local band, kit = findSlot(inv, "band"), findSlot(inv, "kit")
local slot
if max <= 2 then
if band and kit then
slot = (math.random() < 0.75) and band or kit
else
slot = band or kit
end
elseif missing == 1 then
slot = band
else
slot = kit or band
end
if slot then
healBusy = true
lastHeal = tick()
task.spawn(function()
pcall(function()
local ev = ReplicatedStorage:FindFirstChild("Events")
ev = ev and ev:FindFirstChild("ItemEvent")
if ev then ev:InvokeServer(char, slot) end
end)
healBusy = false
end)
end
end)
end
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Heal Items",
CurrentValue = false,
Callback = function(v) healOn = v end,
})
end
-- Automations: Auto Use Stamina Items
do
local staminaOn = false
local lastStam = -100
local function myInventory()
local char = me.Character
local inv = char and char:FindFirstChild("Inventory")
if inv then return inv, char end
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
return mine and mine:FindFirstChild("Inventory"), char
end
local function slotName(slot)
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if not (v and v:IsA("ValueBase")) then return "" end
local x = v.Value
if typeof(x) == "Instance" then x = x.Name end
return tostring(x or ""):lower()
end
task.spawn(function()
while true do
task.wait(0.15)
if staminaOn and tick() - lastStam > 1 then
pcall(function()
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
local st = mine and mine:FindFirstChild("Stats")
local cs = st and st:FindFirstChild("CurrentStamina")
local stam = cs and tonumber(cs.Value)
if not stam or stam > 20 then return end
local inv, char = myInventory()
if not (inv and char) then return end
-- 15 ou menos: PopBottle e Pop; 20 ou menos: ProteinBar e StaminaCandy
local order = {}
if stam <= 15 then order[#order + 1] = "popbottle" order[#order + 1] = "pop" end
order[#order + 1] = "proteinbar"
order[#order + 1] = "staminacandy"
for _, key in ipairs(order) do
for _, slot in ipairs(inv:GetChildren()) do
local n = slotName(slot):gsub("[^%a]", "")
local hit = false
if slot.Name:match("^Slot%d+$") then
if key == "pop" then hit = n:find("pop", 1, true) ~= nil and not n:find("popbottle", 1, true)
else hit = n:find(key, 1, true) ~= nil end
end
if hit then
lastStam = tick()
local ev = ReplicatedStorage:FindFirstChild("Events")
ev = ev and ev:FindFirstChild("ItemEvent")
if ev then task.spawn(function() pcall(function() ev:InvokeServer(char, slot) end) end) end
return
end
end
end
end)
end
end
end)
-- Auto Use Items: itens que nao tem opcao propria de auto usar
local itemsOn, lastItem = false, -100
-- BonBon e Stopwatch ficam no Auto Use Extraction Items
local USE_ITEMS = {"Jawbreaker", "SpeedCandy", "StealthCandy", "SmokeBomb", "AirHorn", "Gumball", "Chocolate",
"ChocolateBox", "ChristmasCookie", "EjectButton"}
local ITEM_KEY = {}
for _, n in ipairs(USE_ITEMS) do ITEM_KEY[n:lower()] = n end
task.spawn(function()
while true do
task.wait(0.1)
if itemsOn and tick() - lastItem > 0.5 and workspace:FindFirstChild("CurrentRoom") then
pcall(function()
local inv, char = myInventory()
if not (inv and char) then return end
local hum = char:FindFirstChildOfClass("Humanoid")
if not hum or hum.Health <= 0 then return end
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") then
local nm = ITEM_KEY[(slotName(slot):gsub("[^%a]", ""))]
if nm then
lastItem = tick()
local ev = ReplicatedStorage:FindFirstChild("Events")
ev = ev and ev:FindFirstChild("ItemEvent")
if ev then task.spawn(function() pcall(function() ev:InvokeServer(char, slot) end) end) end
return
end
end
end
end)
end
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Items",
CurrentValue = false,
Callback = function(v) itemsOn = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Stamina Items",
CurrentValue = false,
Callback = function(v) staminaOn = v end,
})
end
-- Automations: Auto Use Extraction Items
do
local extrOn, extrBusy = false, false
local extrUsed = {}
local extrScan = 0
local function guiShown(o)
local a = o
while a and a ~= pg do
if a:IsA("GuiObject") and not a.Visible then return false end
if a:IsA("ScreenGui") and not a.Enabled then return false end
a = a.Parent
end
return true
end
local EXTR_ITEMS = {"extractionspeedcandy", "valve", "skillcheckcandy", "jumpercable", "bonbon", "instructions", "stopwatch"}
local function slotName(slot)
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if not (v and v:IsA("ValueBase")) then return "" end
local x = v.Value
if typeof(x) == "Instance" then x = x.Name end
return tostring(x or ""):lower()
end
local extrLabels = {}
local function isExtracting()
-- versao antiga: so usa os items quando o texto STOP EXTRACTING aparece na tela.
-- o jogo agora tem outro label com esse texto (Settings, sempre escondido), entao guarda TODOS e vale se algum esta visivel
if tick() - extrScan > 2 then
extrScan = tick()
extrLabels = {}
for _, d in ipairs(pg:GetDescendants()) do
if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text:upper():find("STOP EXTRACTING", 1, true) then
extrLabels[#extrLabels + 1] = d
end
end
end
for _, o in ipairs(extrLabels) do
if o.Parent and guiShown(o) then return true end
end
return false
end
task.spawn(function()
while true do
task.wait(0.25)
if extrOn then
pcall(function()
if not isExtracting() then
extrUsed = {}
return
end
if extrBusy then return end
local char = me.Character
local inv = char and char:FindFirstChild("Inventory")
if not inv then
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
inv = mine and mine:FindFirstChild("Inventory")
end
if not (char and inv) then return end
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") then
local name = slotName(slot)
for _, key in ipairs(EXTR_ITEMS) do
if name:find(key, 1, true) then
local id = slot.Name .. ":" .. name
if not extrUsed[id] then
extrUsed[id] = true
extrBusy = true
task.spawn(function()
pcall(function()
local ev = ReplicatedStorage:FindFirstChild("Events")
ev = ev and ev:FindFirstChild("ItemEvent")
if ev then ev:InvokeServer(char, slot) end
end)
task.wait(0.3)
extrBusy = false
end)
return
end
end
end
end
end
end)
end
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Extraction Items",
CurrentValue = false,
Callback = function(v)
extrOn = v
extrUsed = {}
end,
})
end
-- Automations: Autofarm (do Plagg Hub)
xpcall(function()
local LocalPlayer = me
local Enabled = false
local DefaultGravity = workspace.Gravity
local SprintThread = nil
local avoidDist = 35
local avoidDangerDist = 65
S.Dangerous = {
    ["DessaMonster"] = true,
    ["DiodaMonster"] = true,
    ["DandyMonster"] = true,
    ["DyleMonster"] = true,
    ["BassieMonster"] = true,
    ["ScrapsMonster"] = true,
    ["GoobMonster"] = true,
    ["GigiMonster"] = true,
    ["GingerMonster"] = true,
    ["SproutMonster"] = true,
}
local DangerousTwisteds = S.Dangerous
local IgnoreList = {
    ["RazzleDazzleMonster"] = true,
    ["SquirmMonster"] = true,
    ["RodgerMonster"] = true,
    ["WaxwellMonster"] = true,
    ["BlottMonster"] = true
}

local IsDangerNear
local function SafeTeleport(targetCFrame)
    -- Revalida o ponto no instante do teleporte usando as distancias Dodge escolhidas.
    -- Se qualquer Twisted estiver dentro do limite, cancela o teleporte.
    if not targetCFrame or IsDangerNear(targetCFrame.Position) then
        return false
    end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char:PivotTo(targetCFrame)
        return true
    end
    return false
end

local function IsPlayerExtracting()
    return S.farm.srv()
end

-- Glisten com GlistenRageTier = Passive nao conta como perigo (attribute ou valor filho)
function S.passive(m)
if m.Name ~= "GlistenMonster" then return false end
local v = m:GetAttribute("GlistenRageTier")
if v == nil then
local c = m:FindFirstChild("GlistenRageTier")
if c and c:IsA("ValueBase") then v = c.Value end
end
return v ~= nil and tostring(v):lower() == "passive"
end
local function IsBeingChased()
    local room = workspace:FindFirstChild("CurrentRoom")
    if not room then
        return false
    end
    for _, map in pairs(room:GetChildren()) do
        local mFolder = map:FindFirstChild("Monsters")
        if mFolder then
            for _, m in pairs(mFolder:GetChildren()) do
                if not IgnoreList[m.Name] and not S.passive(m) then
                    local cv = m:FindFirstChild("ChasingValue")
                    if cv and (cv.Value == LocalPlayer.Name or (cv:IsA("ObjectValue") and cv.Value and cv.Value.Name == LocalPlayer.Name)) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

local HAND_RADIUS = 5
local handCache, handAt = {}, -100
local function handPositions()
    if tick() - handAt < 0.1 then return handCache end
    handAt = tick()
    pcall(hazStart)
    local list = {}
    handCache = list
    for t in pairs(haz.hand) do
        if t.Parent then
            local ok, p = pcall(function()
                if t:IsA("BasePart") then return t.Position end
                return t:GetPivot().Position
            end)
            if ok and p then list[#list + 1] = p end
        end
    end
    return list
end

local function monRootOf(m)
    local r = m:FindFirstChild("HumanoidRootPart")
    if r and r:IsA("BasePart") then return r end
    -- sem HumanoidRootPart: so aceita se for mesmo um twisted (nome termina em Monster)
    if tostring(m.Name):match("Monster$") then
        r = m.PrimaryPart
        if r and r:IsA("BasePart") then return r end
        return m:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end
-- twisted perto de pos? usa o snap (inclui andares com estrutura diferente) + a pasta Monsters direto
local function monsterNear(pos)
    local seen = {}
    local function chk(m)
        if seen[m] or not m.Parent or IgnoreList[m.Name] or S.monAlias[tostring(m.Name):lower()] or S.passive(m) then return false end
        seen[m] = true
        local root = monRootOf(m)
        if not root then return false end
        local limit = DangerousTwisteds[m.Name] and avoidDangerDist or avoidDist
        local dist = (root.Position - pos).Magnitude
        return dist <= limit
    end
    for _, m in ipairs(snap.mon) do
        if chk(m) then return true end
    end
    local room = workspace:FindFirstChild("CurrentRoom")
    if room then
        for _, map in pairs(room:GetChildren()) do
            local mf = map:FindFirstChild("Monsters")
            if mf then
                for _, m in pairs(mf:GetChildren()) do
                    if m:IsA("Folder") then
                        for _, m2 in pairs(m:GetChildren()) do
                            if chk(m2) then return true end
                        end
                    elseif chk(m) then return true end
                end
            end
        end
    end
    return false
end
-- pos dentro (ou a ate 4 studs) de algum Sprout Tendril
local function insideTendril(pos)
    pcall(hazStart)
    for t in pairs(haz.tend) do
        if t.Parent then
            local ok, cf, size = pcall(function()
                if t:IsA("BasePart") then return t.CFrame, t.Size end
                return t:GetBoundingBox()
            end)
            if ok and cf and size then
                local rel = cf:PointToObjectSpace(pos)
                local half = size / 2 + Vector3.new(4, 4, 4)
                if math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z then
                    return true
                end
            end
        end
    end
    return false
end
IsDangerNear = function(pos)
    for _, hp in ipairs(handPositions()) do
        if (hp - pos).Magnitude <= HAND_RADIUS then
            return true
        end
    end
    if insideTendril(pos) then return true end
    return monsterNear(pos)
end

local hideAt = nil
local function threatNear(pos)
    return monsterNear(pos)
end
local function needHide()
    -- enquanto o script ainda esta encontrando os twisteds (varredura funda do andar
    -- apos trocar de sala), nao deixa o Auto Hide disparar com a lista incompleta
    if snap.scanning then return false end
    return IsBeingChased() or (hideAt ~= nil and threatNear(hideAt))
end

local function AbortExtractions()
    local room = workspace:FindFirstChild("CurrentRoom")
    if not room then
        return
    end
    for _, map in pairs(room:GetChildren()) do
        local gens = map:FindFirstChild("Generators")
        if gens then
            for _, gen in pairs(gens:GetChildren()) do
                local stats = gen:FindFirstChild("Stats")
                local stopRemote = stats and stats:FindFirstChild("StopInteracting")
                if stopRemote then
                    stopRemote:FireServer("Stop")
                end
            end
        end
    end
end

local function getElevatorPos()
    local e = workspace:FindFirstChild("Elevators")
    e = e and e:FindFirstChild("Elevator")
    if not e then return nil end
    local b = e:FindFirstChild("Base")
    if b and b:IsA("BasePart") then return b.Position + Vector3.new(0, 4, 0) end
    return e:GetPivot().Position + Vector3.new(0, 4, 0)
end

local function allGeneratorsDone()
    local info = workspace:FindFirstChild("Info")
    local c = info and info:FindFirstChild("GeneratorsCompleted") and info.GeneratorsCompleted.Value
    local r = info and info:FindFirstChild("RequiredGenerators") and info.RequiredGenerators.Value
    if type(c) == "number" and type(r) == "number" and r > 0 then return c >= r end
    return false
end

local function inElevator(hrp)
    local e = workspace:FindFirstChild("Elevators")
    e = e and e:FindFirstChild("Elevator")
    if not e then return false end
    local ok, cf, size = pcall(function() return e:GetBoundingBox() end)
    if not ok or not cf then return false end
    local rel = cf:PointToObjectSpace(hrp.Position)
    return math.abs(rel.X) <= size.X / 2 + 2
        and math.abs(rel.Z) <= size.Z / 2 + 2
        and math.abs(rel.Y) <= size.Y / 2 + 8
end

--==================================================================
local RunService = RS
local NoclipConnection = nil
local noclipAuto = false
local noclipManual = false
local noclipOrig = setmetatable({}, {__mode = "k"})

local noclipSuspended = false

local function restoreCollision()
    for part, was in pairs(noclipOrig) do
        pcall(function()
            if part.Parent then part.CanCollide = was end
        end)
    end
    noclipOrig = setmetatable({}, {__mode = "k"})
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local NoclipConnection = nil

local function applyNoclip()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanQuery"))) do conn:Disconnect() end
            for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanCollide"))) do conn:Disconnect() end
            for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanTouch"))) do conn:Disconnect() end
            for _, conn in ipairs(getconnections(part.Changed)) do conn:Disconnect() end
            part.CanCollide = false
        end
    end
end

local function updateNoclip()
    -- O noclip continua ativo se Auto Hide/Autofarm OU a toggle manual estiverem ligados.
    local want = noclipAuto or noclipManual
    if want then
        if not NoclipConnection then
            NoclipConnection = RunService.Heartbeat:Connect(applyNoclip)
        end
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        restoreCollision()
    end
end

ComponentBuilder:CreateToggle("Automations", {
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(value)
        noclipManual = value
        updateNoclip()
    end,
})

--==================================================================
-- AUTOFARM PERSISTENTE
--==================================================================
-- Movimento do Auto Hide via AlignPosition/AlignOrientation (fisica) em vez de
-- CFrame/Tween direto na HRP. Isso evita o Humanoid "brigar" com a posicao forcada
-- (que causava instabilidade), e permite trocar de alvo a qualquer momento sem
-- precisar recriar um tween do zero a cada frame.
local HIDE_FORCE = 1e6
local HIDE_SPEED = 20 -- studs por segundo (limite de velocidade do AlignPosition)
local HIDE_RESPONSIVENESS = 25 -- mais alto = chega mais rapido / mais "grudento"
local colliderList, colliderAt = {}, -100
local hideAligning = false -- true enquanto AlignPosition/AlignOrientation estao puxando o personagem
local alignPos, alignOri, hrpAttach, targetAttach

local function stopHideMove()
    hideAligning = false
    if alignPos then pcall(function() alignPos:Destroy() end) alignPos = nil end
    if alignOri then pcall(function() alignOri:Destroy() end) alignOri = nil end
    if hrpAttach then pcall(function() hrpAttach:Destroy() end) hrpAttach = nil end
    if targetAttach then pcall(function() targetAttach:Destroy() end) targetAttach = nil end
end
-- mantem compatibilidade com o nome antigo usado em outros pontos do script
local cancelTween = stopHideMove

local function ensureHideAlign(hrp)
    if alignPos and alignPos.Parent == hrp and hrpAttach and hrpAttach.Parent == hrp then
        return
    end
    stopHideMove()
    hrpAttach = Instance.new("Attachment")
    hrpAttach.Name = "TishaHideAttach"
    hrpAttach.Parent = hrp
    targetAttach = Instance.new("Attachment")
    targetAttach.Name = "TishaHideTarget"
    targetAttach.Parent = workspace.Terrain
    alignPos = Instance.new("AlignPosition")
    alignPos.Mode = Enum.PositionAlignmentMode.TwoAttachment
    alignPos.Attachment0 = hrpAttach
    alignPos.Attachment1 = targetAttach
    alignPos.MaxForce = HIDE_FORCE
    alignPos.MaxVelocity = HIDE_SPEED
    alignPos.Responsiveness = HIDE_RESPONSIVENESS
    alignPos.RigidityEnabled = false
    alignPos.Parent = hrp
    alignOri = Instance.new("AlignOrientation")
    alignOri.Mode = Enum.OrientationAlignmentMode.TwoAttachment
    alignOri.Attachment0 = hrpAttach
    alignOri.Attachment1 = targetAttach
    alignOri.MaxTorque = 1e6
    alignOri.Responsiveness = HIDE_RESPONSIVENESS
    alignOri.Parent = hrp
    hideAligning = true
end

local function setHideTarget(cpos, lookCF)
    if targetAttach then
        targetAttach.WorldCFrame = CFrame.new(cpos) * (lookCF and lookCF.Rotation or CFrame.new().Rotation)
    end
end

local HIDE_SWITCH_MARGIN = 5 -- studs: so troca de peca-alvo se a nova for pelo menos isso mais perto
local function nearestCollider(hrp, current)
    if tick() - colliderAt > 5 then
        colliderAt = tick()
        colliderList = {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if (d.Name == "NoClip_Collider" or d.Name == "NoClip") and d:IsA("BasePart") then
                local skip = d.Parent and (d.Parent.Name == "GigiHoard" or d.Parent.Name == "InformationBoard" or d.Parent.Name == "Fence" or d.Parent.Name == "wire") or false
                local a = d.Parent
                while a and a ~= workspace do
                    local ln = a.Name:lower()
                    if a.Name == "Column" then skip = true break end
                    if ln:find("plant", 1, true) then skip = true break end
                    if ln:find("crate", 1, true) then skip = true break end
                    if a.Name == "Pot" then skip = true break end
                    if a.Name == "GigiHoard" or a.Name == "InformationBoard" or a.Name == "Fence" or a.Name == "wire" then skip = true break end
                    a = a.Parent
                end
                local mdl = d:FindFirstAncestorOfClass("Model")
                if not skip and not (mdl and mdl:FindFirstChildOfClass("Humanoid")) then
                    colliderList[#colliderList + 1] = d
                end
            end
        end
    end
    pcall(hazStart)
    local tpos = {}
    for t in pairs(haz.tend) do
        if t.Parent then
            local ok, p = pcall(function()
                if t:IsA("BasePart") then return t.Position end
                return t:GetPivot().Position
            end)
            if ok and p then tpos[#tpos + 1] = p end
        end
    end
    local hpos = handPositions()
    local function hasHand(c)
        if #hpos == 0 then return false end
        local half = c.Size / 2 + Vector3.new(HAND_RADIUS, HAND_RADIUS, HAND_RADIUS)
        for _, p in ipairs(hpos) do
            local rel = c.CFrame:PointToObjectSpace(p)
            if math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z then
                return true
            end
        end
        return false
    end
    local function hasTendril(c)
        if hasHand(c) then return true end
        if #tpos == 0 then return false end
        local half = c.Size / 2 + Vector3.new(4, 4, 4)
        for _, p in ipairs(tpos) do
            local rel = c.CFrame:PointToObjectSpace(p)
            if math.abs(rel.X) <= half.X and math.abs(rel.Y) <= half.Y and math.abs(rel.Z) <= half.Z then
                return true
            end
        end
        return false
    end
    -- twisteds que te ameacam (te perseguindo ou dentro da distancia de desvio): o esconderijo tem que ficar do
    -- lado oposto, mais longe deles do que voce ja esta
    local threats = {}
    for _, m in ipairs(snap.mon) do
        if m.Parent and not IgnoreList[m.Name] and not S.monAlias[tostring(m.Name):lower()] and not S.passive(m) then
            local root = monRootOf(m)
            if root then
                local cv = m:FindFirstChild("ChasingValue")
                local chasing = cv and (cv.Value == LocalPlayer.Name or (cv:IsA("ObjectValue") and cv.Value and cv.Value.Name == LocalPlayer.Name))
                local limit = DangerousTwisteds[m.Name] and avoidDangerDist or avoidDist
                if chasing or (root.Position - hrp.Position).Magnitude <= limit then
                    threats[#threats + 1] = root.Position
                end
            end
        end
    end
    local function away(c)
        for _, tp in ipairs(threats) do
            if (c.Position - tp).Magnitude <= (hrp.Position - tp).Magnitude then return false end
        end
        return true
    end
    local best, bestDist = nil, math.huge
    local safeBest, safeDist = nil, math.huge
    local awayBest, awayDist = nil, math.huge
    for _, c in ipairs(colliderList) do
        if c.Parent then
            local dist = (c.Position - hrp.Position).Magnitude
            if dist < bestDist then
                best, bestDist = c, dist
            end
            if not hasTendril(c) then
                if dist < safeDist then
                    safeBest, safeDist = c, dist
                end
                if dist < awayDist and away(c) then
                    awayBest, awayDist = c, dist
                end
            end
        end
    end
    -- histerese: enquanto o alvo atual continuar valido (ainda existe, ainda seguro,
    -- ainda "away" das ameacas), so troca pra outro se ele for consideravelmente
    -- melhor -- senao o personagem fica trocando de peca toda hora so porque a
    -- propria posicao dele mudou um pouco, e nunca chega em lugar nenhum
    if current and current.Parent and not hasTendril(current) and away(current) then
        local curDist = (current.Position - hrp.Position).Magnitude
        if awayBest and awayBest ~= current and awayDist < curDist - HIDE_SWITCH_MARGIN then
            return awayBest
        end
        return current
    end
    return awayBest or safeBest or best
end

local function genDone(g)
    local st = g:FindFirstChild("Stats")
    local c = st and st:FindFirstChild("Completed")
    return c ~= nil and c.Value == true
end

-- mantém o personagem SEMPRE em pé (sem deitar / sem inclinar)
local standingChar = nil

local function uprightCF(pos, refCF)
    local look = refCF.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
    return CFrame.lookAt(pos, pos + flat.Unit)
end

local function frontSpot(g, fallbackPos)
    local v = g:FindFirstChild("Valve", true)
    if v and not v:IsA("BasePart") then v = v:FindFirstChildWhichIsA("BasePart", true) end
    local vp = (v and v.Position) or fallbackPos
    local center = g:GetPivot().Position
    local d = Vector3.new(vp.X - center.X, 0, vp.Z - center.Z)
    if d.Magnitude < 0.5 and v then
        local lv = v.CFrame.LookVector
        d = Vector3.new(lv.X, 0, lv.Z)
    end
    if d.Magnitude < 0.01 then d = Vector3.new(0, 0, 1) end
    local pos = vp + d.Unit * 3 + Vector3.new(0, 2, 0)
    -- fica no chao (na coordenada X/Z do ponto) em vez de flutuar: evita lag back
    pcall(function()
        local ch = me.Character
        local h = ch and ch:FindFirstChildOfClass("Humanoid")
        local root = ch and ch:FindFirstChild("HumanoidRootPart")
        local hover = ((h and h.HipHeight) or 2) + ((root and root.Size.Y / 2) or 1)
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = {ch, g}
        local hit = workspace:Raycast(Vector3.new(pos.X, vp.Y + 3, pos.Z), Vector3.new(0, -80, 0), rp)
        if hit then pos = Vector3.new(pos.X, hit.Position.Y + hover + 0.2, pos.Z) end
    end)
    return CFrame.lookAt(pos, Vector3.new(vp.X, pos.Y, vp.Z))
end

local function keepStanding(char, hrp)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hum and hrp) then return end
    pcall(function()
        if standingChar ~= char then
            standingChar = char
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        end
        hum.PlatformStand = false
        hum.Sit = false
        local st = hum:GetState()
        if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll
            or st == Enum.HumanoidStateType.PlatformStanding or st == Enum.HumanoidStateType.Physics then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end)
    -- se estiver inclinado/deitado, endireita (sem mexer enquanto o tween roda)
    local tweening = hideAligning
    if not tweening and not hrp.Anchored and hrp.CFrame.UpVector.Y < 0.99 then
        hrp.CFrame = uprightCF(hrp.Position, hrp.CFrame)
    end
end

local function minMonsterDist(pos)
    local best = 1e4
    local room = workspace:FindFirstChild("CurrentRoom")
    if not room then return best end
    for _, map in pairs(room:GetChildren()) do
        local mf = map:FindFirstChild("Monsters")
        if mf then
            for _, m in pairs(mf:GetChildren()) do
                local root = m:FindFirstChild("HumanoidRootPart")
                if root and not IgnoreList[m.Name] and not S.passive(m) then
                    local d = (root.Position - pos).Magnitude
                    if d < best then best = d end
                end
            end
        end
    end
    return best
end
local function genBusy(g)
    local pr = genProg[g]
    return pr ~= nil and tick() - pr.t < 1.5
end
-- Auto Encounter Twisteds On Panic (experimental): in panic it follows each twisted 20 studs above it, gravity 0
do
local E = {on = false, active = false, time = 1.5, skip = {
RodgerMonster = true, RazzleDazzleMonster = true, ConnieMonster = true,
DandyMonster = true, DyleMonster = true, BlottMonster = true, SquirmMonster = true, WaxwellMonster = true}}
S.enc = E
local done, cur, curAt = {}, nil, 0
local function nextTarget()
for _, m in ipairs(snap.mon) do
if m.Parent and not done[m] and not E.skip[m.Name] and tostring(m.Name):match("Monster$") and monRootOf(m) then
return m
end
end
end
function E.pending()
return E.on and (cur ~= nil or nextTarget() ~= nil)
end
local function release()
cur = nil
if E.active then
E.active = false
workspace.Gravity = (DefaultGravity > 0) and DefaultGravity or 196.2
end
end
RS.Heartbeat:Connect(function()
local info = workspace:FindFirstChild("Info")
local panic = info and info:FindFirstChild("Panic") and info.Panic.Value == true
if not panic then done = {} end
local char = me.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (E.on and panic and hrp and workspace:FindFirstChild("CurrentRoom")) then
release()
return
end
if collectingState then return end
if cur and (not cur.Parent or not monRootOf(cur) or tick() - curAt >= E.time) then
done[cur] = true
cur = nil
end
if not cur then
cur = nextTarget()
curAt = tick()
end
local root = cur and monRootOf(cur)
if not root then
release()
return
end
E.active = true
workspace.Gravity = 0
hrp.AssemblyLinearVelocity = Vector3.zero
hrp.AssemblyAngularVelocity = Vector3.zero
hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 20, 0)) * hrp.CFrame.Rotation
end)
end
local function RunAutoFarm()
    task.spawn(function()
        local currentGen = nil
        local extractingGen = nil
        local localExtracting = false   -- flag local: setado ao disparar o prompt, limpo quando servidor confirma fim
        local localExtractingGen = nil  -- qual máquina está sendo feita localmente
        local localSince = 0            -- quando a flag local foi marcada
        local lastAmt, lastAmtAt = -1, 0 -- progresso da maquina travada
        local pickSince, pickIgnoreUntil = nil, 0
        while Enabled do
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        veeBusy = false
            if char and hrp then keepStanding(char, hrp) end
            -- gravidade 0 só dentro do mapa; no elevador / panic fica normal
            if not collectingState and not S.enc.active then
                local roomNow = workspace:FindFirstChild("CurrentRoom")
                local infoNow = workspace:FindFirstChild("Info")
                local panicNow = infoNow and infoNow:FindFirstChild("Panic") and infoNow.Panic.Value == true
                local wantZero = roomNow ~= nil and not panicNow and not allGeneratorsDone() and not (hrp and inElevator(hrp))
                local normalGrav = (DefaultGravity > 0) and DefaultGravity or 196.2
                local g = wantZero and 0 or normalGrav
                if workspace.Gravity ~= g then workspace.Gravity = g end
            end

            -- guarda continua: em qualquer momento que voce esta numa maquina (extraindo, apertando o prompt
            -- ou preso nela) e um twisted entra na distancia, para e se esconde
            local atMachine = IsPlayerExtracting() or localExtracting
                or (currentGen ~= nil and hrp ~= nil and currentGen.Parent ~= nil
                    and (currentGen:GetPivot().Position - hrp.Position).Magnitude < 20)
            if hrp and not hideAt and atMachine and not snap.scanning and threatNear(hrp.Position) then
                hideAt = hrp.Position
                AbortExtractions()
            end

            -- Twisted TE VIU (chasing) ou perto da maquina: noclip + tween (velocidade 20) ate a coluna mais proxima
            local firstHide = S.farm.startHide and workspace:FindFirstChild("CurrentRoom") ~= nil
                and hrp ~= nil and not inElevator(hrp) and not allGeneratorsDone()
            if needHide() or firstHide then
                if collectingState then collectingState = false savedPosition = nil end
                veeBusy = true
                noclipAuto = true
                updateNoclip()
                local hideDone = false
                task.spawn(function()
                    while Enabled and not hideDone do
                        AbortExtractions()
                        task.wait(0.1)
                    end
                end)
                local hideTarget = nil
                local hideT0, arrivedAt = tick(), nil
                -- NAO ancora o HRP (parte ancorada nao replica a posicao pro servidor e voce
                -- leva dano onde o servidor acha que voce esta). Fixa a posicao todo frame.
                local pinCF = nil
                local safeSince = nil
                local pinConn = RS.Heartbeat:Connect(function()
                    if pinCF then
                        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if h then
                            h.AssemblyLinearVelocity = Vector3.zero
                            h.AssemblyAngularVelocity = Vector3.zero
                            h.CFrame = pinCF
                        end
                    end
                end)
                repeat
                    char = LocalPlayer.Character
                    hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.AssemblyAngularVelocity = Vector3.zero
                        keepStanding(char, hrp)
                        local col = nearestCollider(hrp, hideTarget)
                        if col then
                            -- X e Z da peca, altura (Y) do proprio jogador
                            local cpos = Vector3.new(col.Position.X, hrp.Position.Y, col.Position.Z)
                            local dist = (cpos - hrp.Position).Magnitude
                            if dist > 2 then
                                pinCF = nil
                                hideTarget = col
                                ensureHideAlign(hrp)
                                setHideTarget(cpos, hrp.CFrame)
                            else
                                -- chegou: fica preso dentro da peça, sem poder se mexer
                                stopHideMove()
                                hrp.Anchored = false
                                arrivedAt = arrivedAt or tick()
                                pinCF = pinCF or (CFrame.new(cpos) * hrp.CFrame.Rotation)
                                hrp.CFrame = pinCF
                            end
                        end
                    end
                    -- So retoma o Autofarm depois de 1 segundo inteiro sem Twisted
                    -- dentro das distancias Dodge, tanto do jogador quanto da maquina.
                    local machineForResume = currentGen or extractingGen or localExtractingGen or S.farm.lockGen
                    local machineThreat = false
                    if machineForResume and machineForResume.Parent then
                        local ok, machinePos = pcall(function() return machineForResume:GetPivot().Position end)
                        if ok and machinePos then
                            machineThreat = monsterNear(machinePos)
                        end
                    end
                    local playerThreat = hrp and monsterNear(hrp.Position) or false
                    if IsBeingChased() or playerThreat or machineThreat then
                        safeSince = nil
                    elseif not firstHide then
                        safeSince = safeSince or tick()
                    end
                    -- A ocultacao inicial tambem precisa terminar antes de comecar a contar.
                    if firstHide and arrivedAt and tick() - arrivedAt >= 1 then
                        firstHide = false
                    end
                    task.wait(0.1)
                until not Enabled or (safeSince and tick() - safeSince >= 1)
                hideDone = true
                S.farm.startHide = false
                pinCF = nil
                pinConn:Disconnect()
                cancelTween()
                local hNow = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hNow then hNow.Anchored = false end
                task.wait(0.05)
                hideAt = nil
                noclipAuto = false
                updateNoclip()
                veeBusy = false
                currentGen = nil
                extractingGen = nil
                continue
            end

            -- Auto TP Elevator: panic ou todas as máquinas prontas -> vai pro elevador e fica lá
            local Info = workspace:FindFirstChild("Info")
            local panic = Info and Info:FindFirstChild("Panic") and Info.Panic.Value == true
            if panic or allGeneratorsDone() then
                -- modo panico: pega os items antes de ir pro elevador (mesma regra de tempo limite de 8s)
                if panic and S.farm.picking() and tick() >= pickIgnoreUntil
                    and (collectingState or S.farm.hasTargets()) then
                    pickSince = pickSince or tick()
                    if tick() - pickSince > 8 and not S.farm.force then
                        pickIgnoreUntil = tick() + 10
                        pickSince = nil
                    else
                        task.wait(0.05)
                        continue
                    end
                else
                    pickSince = nil
                end
                -- Auto Encounter Twisteds On Panic: lets it follow the twisteds before going to the elevator
                if panic and S.enc.pending() then
                    veeBusy = true
                    task.wait(0.1)
                    continue
                end
                if collectingState then collectingState = false savedPosition = nil end
                veeBusy = true
                if hrp and not inElevator(hrp) then
                    local epos = getElevatorPos()
                    if epos then
                        hrp.AssemblyLinearVelocity = Vector3.zero
                        hrp.CFrame = uprightCF(epos, hrp.CFrame)
                    end
                end
                task.wait(0.2)
                continue
            end
            local Room = workspace:FindFirstChild("CurrentRoom")

            -- Se está extraindo (flag local OU servidor confirmou), NÃO faz mais nada
            -- (nem items, nem troca de máquina) até a extração acabar
            -- limpa flag local assim que servidor confirma que parou
            -- TRAVA: depois de apertar o prompt fica preso na maquina ate ela terminar,
            -- sumir, ou ficar 6s sem nenhum progresso nem sinal de extracao
            -- Force Autofarm Get Items: para de extrair pra pegar os items
            if S.farm.force and S.farm.picking() and (localExtracting or IsPlayerExtracting()) and S.farm.hasTargets() then
                pcall(AbortExtractions)
                localExtracting = false
                S.farm.localExt = false
                localExtractingGen = nil
                extractingGen = nil
                S.farm.srvAt = nil
            end
            if localExtracting then
                local lg = localExtractingGen
                if not lg or not lg.Parent or genDone(lg) then
                    localExtracting = false
                    S.farm.localExt = false
                    localExtractingGen = nil
                else
                    local st = lg:FindFirstChild("Stats")
                    local ca = st and st:FindFirstChild("CurrentAmount")
                    local amt = ca and tonumber(ca.Value) or 0
                    if amt ~= lastAmt then
                        lastAmt = amt
                        lastAmtAt = tick()
                    end
                    if IsPlayerExtracting() then lastAmtAt = tick() end
                    if tick() - math.max(localSince, lastAmtAt) > (S.farm.isBarn(lg) and 15 or 4) then
                        localExtracting = false
                        S.farm.localExt = false
                        localExtractingGen = nil
                    end
                end
            end
            if localExtracting or IsPlayerExtracting() then
                -- registra qual máquina está sendo usada (para travamento)
                if localExtractingGen and localExtractingGen.Parent then
                    extractingGen = localExtractingGen
                end
                if not extractingGen then
                    -- tenta descobrir a máquina mais próxima do jogador como âncora
                    if hrp and Room then
                        local closestG, closestD = nil, math.huge
                        for _, map in pairs(Room:GetChildren()) do
                            local gens = map:FindFirstChild("Generators")
                            if gens then
                                for _, g in pairs(gens:GetChildren()) do
                                    if not genDone(g) then
                                        local d = (g:GetPivot().Position - hrp.Position).Magnitude
                                        if d < closestD then closestD = d closestG = g end
                                    end
                                end
                            end
                        end
                        extractingGen = closestG or currentGen
                    end
                end
                -- fica parado na máquina atual, sem teleportar
                if extractingGen and extractingGen.Parent and not genDone(extractingGen) then
                    -- so volta pro MESMO ponto onde apertou o prompt (antes recalculava pelo centro da maquina,
                    -- que pode ficar a mais de 8 studs do prompt e te tirava de la no meio da extracao)
                    local spot = (extractingGen == S.farm.lockGen) and S.farm.lockSpot or nil
                    if hrp and spot then
                        if (hrp.Position - spot.Position).Magnitude > 8 then
                            SafeTeleport(spot)
                        elseif spot.LookVector:Dot(hrp.CFrame.LookVector) < 0.9 then
                            -- so gira para ficar de frente com a valve
                            hrp.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + spot.LookVector)
                        end
                    end
                else
                    -- máquina terminou ou sumiu
                    currentGen = nil
                    extractingGen = nil
                    localExtracting = false
                    S.farm.localExt = false
                    localExtractingGen = nil
                end
                task.wait(0.1)
                continue
            end

            -- Extração terminou: limpa os locks
            extractingGen = nil
            localExtracting = false
            S.farm.localExt = false
            localExtractingGen = nil

            -- ITEMS PRIMEIRO: o pick up padrao coleta (em segundo plano) e o autofarm espera ele terminar
            local pendingItems = false
            if S.farm.picking() and tick() >= pickIgnoreUntil then
                pendingItems = S.farm.hasTargets()
            end
            if collectingState or pendingItems then
                pickSince = pickSince or tick()
                if tick() - pickSince > 8 and not S.farm.force then
                    -- item impossivel de pegar: ignora items por 10s e vai pra maquina
                    pickIgnoreUntil = tick() + 10
                    pickSince = nil
                else
                    task.wait(0.05)
                    continue
                end
            else
                pickSince = nil
            end

            if Room and hrp then
                local targetGen, targetPrompt = nil, nil
                local bestDist = math.huge
                for _, map in pairs(Room:GetChildren()) do
                    local gens = map:FindFirstChild("Generators")
                    if gens then
                        for _, g in pairs(gens:GetChildren()) do
                            if not genDone(g) then
                                local p = g:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if p and p.Enabled then
                                    local pos = g:GetPivot().Position
                                    if not IsDangerNear(pos) then
                                        local d = (pos - hrp.Position).Magnitude
                                        -- always the safest machine: farthest from any twisted, distance only breaks ties
                                        local score = -minMonsterDist(pos) + d * 0.01
                                        if genBusy(g) then score = math.huge end
                                        if score < bestDist then
                                            bestDist = score
                                            targetGen = g
                                            targetPrompt = p
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                currentGen = targetGen
                if targetGen then
                    -- vai ate o proprio prompt (o centro da maquina pode ficar fora do alcance)
                    local ppos = targetGen:GetPivot().Position
                    pcall(function()
                        local par = targetPrompt.Parent
                        if par:IsA("BasePart") then ppos = par.Position
                        elseif par:IsA("Attachment") then ppos = par.WorldPosition end
                    end)
                    local spot = frontSpot(targetGen, ppos)
                    -- twisted chegou perto enquanto escolhia: cancela e escolhe de novo
                    if IsDangerNear(ppos) or IsDangerNear(spot.Position) then
                        currentGen = nil
                        task.wait(0.1)
                        continue
                    end
                    local teleported = SafeTeleport(spot)
                    if teleported and targetPrompt and targetPrompt.Enabled and fireproximityprompt then
                        pcall(function()
                            targetPrompt.HoldDuration = 0
                            targetPrompt.RequiresLineOfSight = false
                        end)
                        -- da tempo do servidor registrar a nova posicao antes de apertar
                        task.wait(0.12)
                        -- aperta o prompt muito rapido ate a extracao comecar
                        local t0 = tick()
                        local barn = S.farm.isBarn(targetGen)
                        repeat
                            if IsDangerNear(spot.Position) then break end
                            local h2 = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if h2 and (h2.Position - spot.Position).Magnitude > 5 then
                                if not SafeTeleport(spot) then break end
                            end
                            for _ = 1, (barn and 1 or 6) do
                                if IsDangerNear(spot.Position) then break end
                                fireproximityprompt(targetPrompt)
                            end
                            task.wait(0.05)
                        until not Enabled or IsPlayerExtracting() or genDone(targetGen)
                            or not targetPrompt.Parent or needHide() or tick() - t0 > 1.5
                            or IsDangerNear(spot.Position) or (barn and tick() - t0 > 0.3)
                        -- trava na maquina assim que aperta o prompt (como na versao que funcionava); se nao
                        -- houver progresso nem sinal por 4s (15s no Barnaby) a trava solta
                        if not IsDangerNear(spot.Position) and targetGen.Parent and targetPrompt.Parent then
                            S.farm.lockGen = targetGen
                            S.farm.lockSpot = spot
                            localExtracting = true
                            localSince = tick()
                            lastAmtAt = tick()
                            lastAmt = -1
                            S.farm.localExt = true
                            localExtractingGen = targetGen
                        end
                    end
                end
            end
            if not currentGen then task.wait(0.15) else task.wait() end
        end
        cancelTween()
        local hEnd = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hEnd then hEnd.Anchored = false end
        noclipAuto = false
        updateNoclip()
        veeBusy = false
    end)
end
ComponentBuilder:CreateToggle("Automations", {
    Name = "Autofarm",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value
        S.farm.on = Value
        S.farm.startHide = Value
        if Enabled then
            if workspace.Gravity > 0 then DefaultGravity = workspace.Gravity end
            workspace.Gravity = 0
            RunAutoFarm()
            SprintThread = task.spawn(function()
                local lp = game.Players.LocalPlayer
                local rs = game:GetService("ReplicatedStorage")
                local sprintEvent = rs:WaitForChild("Events"):WaitForChild("SprintEvent")
                local isSprinting = false
                while Enabled and task.wait(0.2) do
                    local stats = workspace:FindFirstChild("InGamePlayers") and workspace.InGamePlayers:FindFirstChild(lp.Name) and workspace.InGamePlayers[lp.Name]:FindFirstChild("Stats") and workspace.InGamePlayers[lp.Name].Stats:FindFirstChild("CurrentStamina")
                    if stats then
                        local stam = stats.Value
                        if not isSprinting and (stam > 20) then
                            sprintEvent:FireServer(true)
                            isSprinting = true
                        elseif isSprinting and (stam < 20) then
                            sprintEvent:FireServer(false)
                            isSprinting = false
                        elseif not isSprinting and (stam >= 40) then
                            sprintEvent:FireServer(true)
                            isSprinting = true
                        end
                    end
                end
            end)
        else
            workspace.Gravity = DefaultGravity
            if SprintThread then
                task.cancel(SprintThread)
                SprintThread = nil
            end
            pcall(function()
                ReplicatedStorage.Events.SprintEvent:FireServer(false)
            end)
        end
    end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Encounter Twisteds On Panic (Experimental)",
CurrentValue = false,
Callback = function(v) S.enc.on = v end,
})
ComponentBuilder:CreateSlider("Automations", {
Name = "Dodge normal twisteds distance",
Min = 10,
Max = 100,
Default = 35,
Step = 1,
Callback = function(v) avoidDist = v end,
})
ComponentBuilder:CreateSlider("Automations", {
Name = "Dodge dangerous twisteds distance",
Min = 10,
Max = 150,
Default = 65,
Step = 1,
Callback = function(v) avoidDangerDist = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Pick Up Items On Autofarm",
CurrentValue = false,
Callback = function(v) S.farm.pick = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Force Autofarm Get Items",
CurrentValue = false,
Callback = function(v) S.farm.force = v end,
})
ComponentBuilder:CreateSlider("Automations", {
Name = "Max Heals Limit",
Min = 0,
Max = 4,
Default = 2,
Step = 1,
Callback = function(v) S.farm.maxHeals = v end,
})
do
ComponentBuilder:CreateMultiDropdown("Automations", {
Name = "Autofarm Pick Up Blacklist",
Options = S.itemList,
Default = {},
Callback = function(map) S.farm.bl = map end,
})
end
end, function(e) return e end)
-- Automations: Auto Vote Card
do
local CARDS = {"First Aid", "Medical Attention", "Blind Grab", "Lost and Found", "Spare Change", "Penny Pincher",
"Frugal", "Decency", "Etiquette", "Well-Paced", "Endurance", "TIME'S UP", "Sparkplug", "Piping Tape",
"Frost Shield", "Air Freshener", "Electrician", "Avaricious", "Covetous", "Suppression", "Tech Savvy", "Rehearsal", "Practice"}
local cardKey = {}
for _, c in ipairs(CARDS) do cardKey[c:lower():gsub("[^%a]", "")] = c end
local bestOn, bestBL = false, {}
-- nome da carta -> o que ela faz (usado na blacklist)
local LABEL = {
["First Aid"] = "Heal 1", ["Medical Attention"] = "Heal 2",
["Blind Grab"] = "Random Item 1", ["Lost and Found"] = "Random Item 2",
["Spare Change"] = "Tapes 1", ["Penny Pincher"] = "Tapes 2",
["Frugal"] = "Shop Discount",
["Decency"] = "Panic Time 1", ["Etiquette"] = "Panic Time 2",
["Well-Paced"] = "Max Stamina 1", ["Endurance"] = "Max Stamina 2",
["TIME'S UP"] = "Dyle Floor Challenge",
["Sparkplug"] = "Blackout Glow",
["Piping Tape"] = "Less Ichor Leak",
["Frost Shield"] = "Less Iced Over",
["Air Freshener"] = "Less Spring Fever",
["Electrician"] = "Less Blackout",
["Avaricious"] = "Rare Loot 1", ["Covetous"] = "Rare Loot 2",
["Suppression"] = "Slower Panic Twisteds",
["Tech Savvy"] = "Faster Machines",
["Rehearsal"] = "Ability Cooldown 1", ["Practice"] = "Ability Cooldown 2",
}
local LABEL_CARD, LABEL_LIST = {}, {}
for _, c in ipairs(CARDS) do
local l = LABEL[c]
if l then
LABEL_CARD[l] = c
-- Tech Savvy (Faster Machines) e sempre a 1a escolha e nao pode ir pra blacklist
if c ~= "Tech Savvy" then LABEL_LIST[#LABEL_LIST + 1] = l end
end
end
-- melhor -> pior (menor numero = melhor)
local RANK = {}
for i, group in ipairs({
{"Tech Savvy"}, {"First Aid", "Medical Attention"}, {"Avaricious", "Covetous"}, {"Well-Paced", "Endurance"},
{"Rehearsal", "Practice"}, {"Decency", "Etiquette"}, {"Suppression"}, {"Electrician"}, {"Piping Tape"},
{"Frugal"}, {"Blind Grab", "Lost and Found"},
{"Spare Change", "Penny Pincher"}, {"Sparkplug"}, {"Frost Shield", "Air Freshener"}, {"TIME'S UP"},
}) do
for _, n in ipairs(group) do RANK[n] = i end
end
local lastClick = setmetatable({}, {__mode = "k"})
local function shown(o)
    local x = o
    while x and x:IsA("GuiObject") do
        if not x.Visible then return false end
        x = x.Parent
    end
    local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
    return sg == nil or sg.Enabled
end
local function findButton(lbl)
    local x = lbl
    for _ = 1, 6 do
        if not x or not x:IsA("GuiObject") then break end
        if x:IsA("GuiButton") then return x end
        local b = x:FindFirstChildWhichIsA("GuiButton", true)
        if b and x ~= lbl then return b end
        x = x.Parent
    end
    return nil
end
local function press(b)
    if not getconnections then return end
    for _, sig in ipairs({b.Activated, b.MouseButton1Click, b.MouseButton1Down, b.MouseButton1Up}) do
        pcall(function()
            for _, c in ipairs(getconnections(sig)) do pcall(function() c:Fire() end) end
        end)
    end
end
local TWO_LIFE = {shelly = true, vee = true, astro = true, sprout = true, pebble = true, bassie = true, bobette = true, gourdy = true}
local function lowLife()
local c = me.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
if not h or h.Health <= 0 then return false end
local list = {c and c.Name}
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
if mine then list[#list + 1] = mine:GetAttribute("ToonName") end
for _, a in ipairs({"Toon", "Character", "CharacterName", "SelectedToon", "ToonName"}) do
list[#list + 1] = me:GetAttribute(a)
end
local two = false
for _, n in ipairs(list) do
if type(n) == "string" and TWO_LIFE[n:lower():gsub("monster", "")] then two = true end
end
local hp = math.floor(h.Health + 0.5)
-- toon de 2 vidas: cura se estiver com 1; os outros: com 2 ou menos
if two then return hp <= 1 end
return hp <= 2
end
local function fullLife()
local c = me.Character
local h = c and c:FindFirstChildOfClass("Humanoid")
return h ~= nil and h.Health > 0 and h.Health >= h.MaxHealth
end
local function voteStep()
    local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return end
    local found, seenBtn = {}, {}
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local t = d.Text
            if #t > 0 and #t < 40 then
                local card = cardKey[t:lower():gsub("<[^>]+>", ""):gsub("[^%a]", "")]
                if card and shown(d) then
                    local b = findButton(d)
                    if b and not seenBtn[b] then
                        seenBtn[b] = true
                        found[#found + 1] = {card = card, btn = b}
                    end
                end
            end
        end
    end
    if #found < 2 then return end
    -- vida baixa: forca votar na carta de cura (ignora a blacklist)
    if lowLife() then
        for _, f in ipairs(found) do
            if f.card == "First Aid" or f.card == "Medical Attention" then
                if tick() - (lastClick[f.btn] or -100) > 4 then
                    lastClick[f.btn] = tick()
                    press(f.btn)
                end
                return
            end
        end
    end
    do
        local pick, pr = nil, 1e9
        local full = fullLife()
        for pass = 1, 2 do
            for _, f in ipairs(found) do
                local heal = f.card == "First Aid" or f.card == "Medical Attention"
                -- vida cheia: nao vota em cura (so se nao sobrar outra opcao)
                if (pass == 2 or not (full and heal)) and (not bestBL[f.card] or f.card == "Tech Savvy") then
                    local r = RANK[f.card] or 50
                    if r < pr then pick, pr = f, r end
                end
            end
            if pick then break end
        end
        if pick and tick() - (lastClick[pick.btn] or -100) > 4 then
            lastClick[pick.btn] = tick()
            press(pick.btn)
        end
        return
    end
end
task.spawn(function()
    while true do
        task.wait(0.6)
        if bestOn then pcall(voteStep) end
    end
end)
local DEFAULT_BL = {"Random Item 1", "Random Item 2", "Panic Time 1", "Panic Time 2", "Slower Panic Twisteds",
"Dyle Floor Challenge", "Blackout Glow", "Less Blackout"}
for _, l in ipairs(DEFAULT_BL) do bestBL[LABEL_CARD[l]] = true end
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Vote Best Card",
CurrentValue = false,
Callback = function(v) bestOn = v end,
})
ComponentBuilder:CreateMultiDropdown("Automations", {
Name = "Auto Vote Best Card Blacklist",
Options = LABEL_LIST,
Default = DEFAULT_BL,
Callback = function(map)
local bl = {}
for label, on in pairs(map) do
if on and LABEL_CARD[label] then bl[LABEL_CARD[label]] = true end
end
bestBL = bl
end,
})
end
-- Extras
do
local lp = Players.LocalPlayer
-- Player: Anti AFK
local afkOn = true
pcall(function()
    local VU = game:GetService("VirtualUser")
    lp.Idled:Connect(function()
        if afkOn then
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end
    end)
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Anti AFK",
CurrentValue = true,
Callback = function(v) afkOn = v end,
})
end
ComponentBuilder:Build()
pcall(function() Window:SelectTab(1) end)
pcall(function()
WindUI:Notify({Title = "Tisha's Cleanup Crew", Content = "Tisha's Cleanup Crew loaded", Icon = "check", Duration = 6})
end)
