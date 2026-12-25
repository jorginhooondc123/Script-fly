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
local CleanupWin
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
    local minB = barBtn("□", -30, ROW_HOVER)

    -- body: tabs + page + footer
    local body = new("Frame", {Name = "Body", BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 38),
        Size = UDim2.new(1, -16, 1, -66), ZIndex = 3}, win)
    self.body = body
    local tabBar = new("Frame", {Name = "Tabs", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), ZIndex = 5}, body)
    new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Bottom}, tabBar)
    local page = new("Frame", {Name = "Page", BackgroundColor3 = PAGE, BorderSizePixel = 0, ClipsDescendants = true,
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

    -- drag by the title bar; only the input that started the drag can move the window
    local dragging, startPos, startInput, dragInput
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = holder.Position
            startInput = i.Position
            dragInput = i
        end
    end)
    self.conns[#self.conns + 1] = UIS.InputChanged:Connect(function(i)
        if not dragging then return end
        local isMouseMove = dragInput and dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and i.UserInputType == Enum.UserInputType.MouseMovement
        local isSameTouch = dragInput and dragInput.UserInputType == Enum.UserInputType.Touch
            and i == dragInput
        if isMouseMove or isSameTouch then
            local d = i.Position - startInput
            holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    self.conns[#self.conns + 1] = UIS.InputEnded:Connect(function(i)
        if dragging and i == dragInput then
            dragging, dragInput = false, nil
        end
    end)

    -- minimize (title bar only)
    local minimized = false
    minB.Activated:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        foot.Visible = not minimized
        -- Alterna instantaneamente, sem animacao de abrir/fechar.
        holder.Size = minimized and UDim2.fromOffset(W, 40) or UDim2.fromOffset(W, H)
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
        ScrollBarThickness = 5, ScrollBarImageColor3 = LINE, Visible = false, ClipsDescendants = true, ZIndex = 4}, self.page)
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
        local f = new("Frame", {BackgroundColor3 = ROW, BorderSizePixel = 0, ClipsDescendants = false, Size = UDim2.new(1, 0, 0, h), ZIndex = 5,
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
        local label = new("TextLabel", {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.new(0, 8, 0, 0), Font = FONT,
            Text = text, TextColor3 = DARK, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.None, ZIndex = 20}, f)
        return label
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
        local tl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 4), Size = UDim2.new(0, 0, 1, -8), AutomaticSize = Enum.AutomaticSize.X, Font = FONT,
            Text = text, TextColor3 = INK, TextSize = 13, TextTruncate = Enum.TextTruncate.None, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 20}, f)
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

    local activeSlider = nil -- trava global: apenas um slider pode ser arrastado por vez
    function tab:Slider(text, min, max, default, cb)
        local f = row(44)
        local lbl = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 3), Size = UDim2.new(0, 0, 0, 20), AutomaticSize = Enum.AutomaticSize.X, Font = FONT,
            Text = text, TextColor3 = INK, TextSize = 13, TextTruncate = Enum.TextTruncate.None, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 20}, f)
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
        local sliding, slideInput = false, nil
        local sliderToken = {}
        track.Active = true
        knob.Active = true
        local function fromX(x)
            local a = track.AbsolutePosition.X
            set(min + (max - min) * math.clamp((x - a) / math.max(track.AbsoluteSize.X, 1), 0, 1), true)
        end
        local function beginSlide(i)
            if sliding or (activeSlider ~= nil and activeSlider ~= sliderToken) then return end
            if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
            activeSlider = sliderToken
            sliding, slideInput = true, i
            fromX(i.Position.X)
        end
        -- O arraste começa somente ao tocar/clicar na trilha ou no botão do slider.
        track.InputBegan:Connect(beginSlide)
        knob.InputBegan:Connect(beginSlide)
        win.conns[#win.conns + 1] = UIS.InputChanged:Connect(function(i)
            if not sliding then return end
            local isMouseMove = slideInput and slideInput.UserInputType == Enum.UserInputType.MouseButton1
                and i.UserInputType == Enum.UserInputType.MouseMovement
            local isSameTouch = slideInput and slideInput.UserInputType == Enum.UserInputType.Touch
                and i == slideInput
            if isMouseMove or isSameTouch then fromX(i.Position.X) end
        end)
        win.conns[#win.conns + 1] = UIS.InputEnded:Connect(function(i)
            if sliding and i == slideInput then
                sliding, slideInput = false, nil
                if activeSlider == sliderToken then activeSlider = nil end
            end
        end)
        set(value, false)
        return {Set = function(v) set(v, true) end, Get = function() return value end}
    end

    -- checkbox dropdown: selected is a set {name = true}, cb receives a copy of the set on every click
    function tab:Dropdown(text, options, selected, cb, singleSelect)
        local HEAD, ITEM = 28, 20
        local visible = math.min(#options, 7) * ITEM
        local f = row(HEAD)
        f.ClipsDescendants = false
        local head = new("TextButton", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, HEAD), Text = "", AutoButtonColor = false, ZIndex = 6}, f)
        local dropdownTitle = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 10, 0, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Font = FONT,
            Text = text, TextColor3 = INK, TextSize = 13, TextTruncate = Enum.TextTruncate.None, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 20}, head)
        local sum = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.65, 0, 0, 0), Size = UDim2.new(0.35, -30, 1, 0), Font = FONT,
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
            local optionLabel = new("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 28, 0, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Font = FONT,
                Text = o, TextColor3 = INK, TextSize = 12, TextTruncate = Enum.TextTruncate.None, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 20}, b)
            b.MouseEnter:Connect(function() b.BackgroundTransparency = 0 b.BackgroundColor3 = ROW_HOVER end)
            b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
            b.Activated:Connect(function()
                if singleSelect then
                    -- so deixa escolher 1 opcao por vez: clicar na ja escolhida nao faz nada
                    -- (sempre fica com exatamente 1 marcada, nunca com 0 ou mais de 1)
                    if sel[o] then return end
                    sel = {}
                    sel[o] = true
                else
                    if sel[o] then sel[o] = nil else sel[o] = true end
                end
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
local S = {}
S.infoStats = {autofarmElapsed = 0, autofarmStartedAt = nil, hits = 0, healsUsed = 0}
function ComponentBuilder:Build()
    for _, list in pairs(ComponentBuilder.queue) do
        for _, e in ipairs(list) do
            pcall(register, e)
        end
    end
    ComponentBuilder.queue = {}

    local reg = ComponentBuilder.reg
    local FarmTab = CleanupWin:Tab("Autofarm")
    local InfoTab = CleanupWin:Tab("Info")
    InfoTab:Section("Statistics")
    local autofarmTimeLabel = InfoTab:Label("Autofarm active time: 00:00:00")
    local hitsLabel = InfoTab:Label("Hits taken this match: 0")
    local healsUsedLabel = InfoTab:Label("Healing items used this match: 0")
    local serverAgeLabel = InfoTab:Label("Server age: 00:00:00")
    local healsInventoryLabel = InfoTab:Label("Healing items in inventory: 0")
    local function formatInfoTime(seconds)
        seconds = math.max(0, math.floor(seconds or 0))
        local hours = math.floor(seconds / 3600)
        local minutes = math.floor((seconds % 3600) / 60)
        local secs = seconds % 60
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    end
    task.spawn(function()
        while CleanupWin do
            task.wait(1)
            pcall(function()
                local stats = S.infoStats or {}
                local total = stats.autofarmElapsed or 0
                if stats.autofarmStartedAt then total = total + (os.clock() - stats.autofarmStartedAt) end
                autofarmTimeLabel.Text = "Autofarm active time: " .. formatInfoTime(total)
                hitsLabel.Text = "Hits taken this match: " .. tostring(stats.hits or 0)
                healsUsedLabel.Text = "Healing items used this match: " .. tostring(stats.healsUsed or 0)
                serverAgeLabel.Text = "Server age: " .. formatInfoTime(workspace.DistributedGameTime)
                healsInventoryLabel.Text = "Healing items in inventory: " .. tostring(S.farm and S.farm.heals and S.farm.heals() or 0)
            end)
        end
    end)

    local function addRegisteredToggle(tab, name, label)
        local r = reg[name]
        if not r or r.kind ~= "toggle" then return end
        tab:Toggle(label or name, r.state, function(v)
            if r.set then r.set(v) end
        end)
    end

    local function addMulti(tab, name, label)
        local r = reg[name]
        if not r or r.kind ~= "multi" then return end
        local defaults = {}
        for _, item in ipairs(r.cfg.Default or {}) do defaults[item] = true end
        tab:Dropdown(label or name, r.cfg.Options or {}, defaults, function(map)
            pcall(r.cb, map)
        end)
    end

    -- AUTOFARM: one master pickup toggle controls all supported pickup types.
    -- (Dropdown "Autofarm Mode" removido -- so existe o comportamento Normal agora.)
    FarmTab:Section("Farm")
    addRegisteredToggle(FarmTab, "Autofarm")
    addRegisteredToggle(FarmTab, "Pick Up Items On Autofarm")

    -- Blacklist aparece imediatamente abaixo do toggle geral de coleta.
    addMulti(FarmTab, "Autofarm Pick Up Blacklist", "Pickup Blacklist")
    addRegisteredToggle(FarmTab, "Force Autofarm Get Items")

    -- AUTOFARM: automations remain independent instead of being hidden in a dropdown.
    FarmTab:Section("Items")
    addRegisteredToggle(FarmTab, "Auto Use Items")
    addRegisteredToggle(FarmTab, "Auto Use Extraction Items")
    addRegisteredToggle(FarmTab, "Auto Use Heal Items")

    FarmTab:Section("Gameplay")
    addRegisteredToggle(FarmTab, "Auto TP Elevator")
    addRegisteredToggle(FarmTab, "Auto Squirm Escape")
    addRegisteredToggle(FarmTab, "Instant Skillcheck")
    addRegisteredToggle(FarmTab, "Auto Vote Best Card")
    addRegisteredToggle(FarmTab, "Noclip")

    FarmTab:Section("Dandy Shop")
    addRegisteredToggle(FarmTab, "Auto Buy Dandy Shop")
    addMulti(FarmTab, "Auto Buy Dandy Shop Blacklist", "Dandy Shop Blacklist")

    -- CONFIGURAÇÕES: todas as opções de configuração ficam dentro da tab Autofarm.
    FarmTab:Section("Autofarm Settings")
    local sliderNames = {
        {name = "Dodge normal twisteds distance", label = "Dodge Normal Twisteds Distance"},
        {name = "Dodge dangerous twisteds distance", label = "Dodge Dangerous Twisteds"},
        {name = "Max Heals Limit", label = "Max Heals"},
    }
    for _, item in ipairs(sliderNames) do
        local r = reg[item.name]
        if r and r.kind == "slider" then
            local c = r.cfg
            FarmTab:Slider(item.label, c.Min or 1, c.Max or 50, c.Default or c.Min or 1, function(v)
                pcall(r.cb, v)
            end)
        end
    end

    local cond = reg["Auto TP Elevator Conditions"]
    if cond and cond.kind == "drop" then
        FarmTab:Section("Elevator")
        local opts = cond.cfg.Options or {}
        local selected = {}
        local default = cond.cfg.Default or opts[1]
        if type(default) == "string" then selected[default] = true end
        FarmTab:Dropdown("Auto TP Conditions", opts, selected, function(map)
            for _, option in ipairs(opts) do
                if map[option] then
                    pcall(cond.cb, option)
                    break
                end
            end
        end)
    end

    FarmTab:Section("Other Blacklists")
    addMulti(FarmTab, "Auto Vote Best Card Blacklist", "Best Card Blacklist")

    -- Ensure every registered toggle is represented once. Any future option not
    -- explicitly categorized above is placed in Autofarm rather than hidden.
    local placed = {
        ["Autofarm"] = true,
        ["Pick Up Items On Autofarm"] = true, ["Force Autofarm Get Items"] = true,
        ["Auto Use Items"] = true, ["Auto Use Extraction Items"] = true,
        ["Auto Use Heal Items"] = true,
        ["Auto TP Elevator"] = true, ["Auto Squirm Escape"] = true,
        ["Instant Skillcheck"] = true, ["Auto Vote Best Card"] = true,
        ["Noclip"] = true, ["Auto Buy Dandy Shop"] = true,
    }
    for name, r in pairs(reg) do
        if r.kind == "toggle" and not placed[name] then
            addRegisteredToggle(FarmTab, name)
            placed[name] = true
        end
    end

    CleanupWin:OnDestroy(function()
        for _, r in pairs(reg) do
            if r.kind == "toggle" and r.state and r.set then r.set(false) end
        end
    end)
end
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
-- "Ornaments" e uma pasta PROPRIA por mapa (irma de Items/Monsters/Generators,
-- confirmado no .rbxl do jogo), nao fica dentro de Items -- por isso o Ornament
-- nunca era detectado pelo pick up generico. Entra junto em "item" pra ser
-- tratado igual qualquer outro item coletavel (pickKind trata pelo nome).
local o = m:FindFirstChild("Ornaments")
if o then for _, x in ipairs(o:GetChildren()) do item[#item + 1] = x end end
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
elseif dn == "Items" or dn == "Ornaments" then for _, x in ipairs(d:GetChildren()) do item[#item + 1] = x end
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
-- Auto Use Ability: usa a habilidade do personagem repetidamente (portado do
-- Cleaner GUI). So chama de novo quando a chamada anterior terminar, pra nao
-- empilhar InvokeServer a cada frame.
do
local autoAbilityEnabled = false
local abilityBusy = false
RS.Heartbeat:Connect(function()
if autoAbilityEnabled and not abilityBusy then
abilityBusy = true
task.spawn(function()
pcall(function()
local char = me.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local ev = ReplicatedStorage:FindFirstChild("Events")
local ab = ev and ev:FindFirstChild("AbilityEvent")
if char and hrp and ab then
ab:InvokeServer(char, hrp.CFrame, false)
end
end)
abilityBusy = false
end)
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Ability",
CurrentValue = false,
Callback = function(v) autoAbilityEnabled = v end,
})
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
-- Trazido do Auto Buy do Yatta's Crazy GUI: confere se o jogador ja tem esse
-- item (nao-cura) guardado em algum slot do inventario, pra nao comprar outro
-- igual. So vale pra itens que nao sao de cura -- itens de cura continuam
-- controlados pelo "Heal Slots" (S.HEAL_SLOT_COUNT), que ja permite guardar
-- mais de um de proposito.
local function hasItemInInventory(itemName)
if not itemName then return false end
local inv = getInventory()
if not inv then return false end
for _, slot in ipairs(inv:GetChildren()) do
if slot.Name:match("^Slot%d+$") and slotFilled(slot) then
local v = slot
if not slot:IsA("ValueBase") then v = slot:FindFirstChild("Value") end
if v and v:IsA("ValueBase") and tostring(v.Value) == itemName then
return true
end
end
end
return false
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
-- Decoding is an ObjectValue: the server stores the active machine Instance,
-- not the literal string "Generator". This also detects Barnaby machines.
local decodingValue = d and d.Value
local activeMachine = typeof(decodingValue) == "Instance" and decodingValue.Parent ~= nil
return activeMachine or S.farm.gui()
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
if h.Health < lastHp - 0.01 then S.hitAt = tick() S.infoStats.hits = (S.infoStats.hits or 0) + 1 end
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
local function pickKind(it)
    local n = it.Name
    local F = S.farm
    -- PopBottle, Pop e FakeCapsule sao permanentemente excluidos da coleta (nao
    -- depende da blacklist, nunca e pega sob nenhuma circunstancia).
    if n == "PopBottle" or n == "Pop" or n == "FakeCapsule" then return nil end
    -- ResearchCapsule ja tem seu proprio caminho de deteccao/coleta la em cima
    -- (F.capList, que usa Name:find("ResearchCapsule") em vez de nome exato e
    -- ja respeita S.farm.bl.ResearchCapsule). Se o item aqui cair nesse mesmo
    -- grupo (mesmo que o nome do objeto direto em "Items" nao seja exatamente
    -- "ResearchCapsule", e sim algo que contenha esse texto), ele NAO deve
    -- passar pelo caminho generico "other" -- senao ele ignora a blacklist da
    -- capsula quando o nome exato nao bate com a chave "ResearchCapsule".
    if n:find("ResearchCapsule", 1, true) then return nil end
    if not F.picking() or F.bl[n] then return nil end

    -- O limite vale somente para curas; os demais itens continuam elegiveis.
    if hasAny(n, {"Bandage", "HealthKit"}) then
        if F.heals() < F.maxHeals then return "heal", true end
        return nil
    end

    -- (StarPillowLocal/StarPillow removido daqui -- agora tem automacao propria,
    -- "Auto Pick Up StarPillows", portada do Cleaner GUI, com seu proprio scanner
    -- e sua propria lista de twisteds ignorados -- ver S.pillowL/S.pillowSafe.)

    -- Qualquer outro item detectado pelo sistema de itens pode ser coletado, mas
    -- tambem ocupa espaco no inventario -- antes isso NAO checava inventario cheio
    -- (so cura e StarPillow checavam), entao o pick up tentava pegar item mesmo com
    -- o inventario lotado (ex: depois do Auto Buy encher os slots na loja).
    return "other", true
end
-- StarPillow: so pega se nao tem twisted a menos de 35 studs do item (portado do
-- Cleaner GUI). Lista propria de twisteds ignorados (diferente da IgnoreList geral
-- do Auto Hide) + Glisten passivo tambem nao conta.
S.pillowIgnore = {RodgerMonster = true, RazzleDazzleMonster = true, ConnieMonster = true, WaxwellMonster = true}
function S.glistenPassive(m)
    if m.Name ~= "GlistenMonster" then return false end
    local v = m:GetAttribute("GlistenRageTier")
    if v == nil then
        local c = m:FindFirstChild("GlistenRageTier", true)
        if c and c:IsA("ValueBase") then v = c.Value end
    end
    return tostring(v or ""):lower() == "passive"
end
function S.pillowSafe(pos)
    for _, m in ipairs(snap.mon) do
        if m.Parent and not S.monAlias[tostring(m.Name):lower()] and not S.pillowIgnore[m.Name] and not S.glistenPassive(m) then
            local r = partOf(m)
            if r and (r.Position - pos).Magnitude <= 35 then return false end
        end
    end
    return true
end
local function anyPickEnabled()
return S.farm.picking() or S.farm.pickPillow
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
function S.farm.targets(room, ignoreBlock)
local targets = {}
if S.pickBlocked() and not ignoreBlock then return targets end
if S.farm.picking() and not S.farm.bl.ResearchCapsule then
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
if part and prompt and prompt.Enabled and not S.farm.bad(it, part, prompt) then
targets[#targets + 1] = {part = part, prompt = prompt, rank = RANK[kind] or RANK.other}
end
end
end
end
end
end
-- StarPillow: automacao propria (toggle "Auto Pick Up StarPillows"), independente
-- do toggle geral de pick up -- portada do Cleaner GUI junto com S.pillowL/S.pillowSafe.
if S.farm.pickPillow and S.pillowL then
for inst in pairs(S.pillowL) do
if inst.Parent and inst:IsDescendantOf(workspace) then
local part = partOf(inst)
-- StarPillow nao tem clique: so pega encostando (firetouchinterest), nunca aperta prompt
if part and S.pillowSafe(part.Position) then
targets[#targets + 1] = {part = part, prompt = nil, rank = 1.5, center = true}
end
else
S.pillowL[inst] = nil
end
end
end
return targets
end
function S.farm.hasTargets()
local room = workspace:FindFirstChild("CurrentRoom")
if not room then return false end
-- ignoreBlock=true: isso e usado pelo "ITEMS PRIMEIRO" (RunAutoFarm) pra saber se
-- EXISTE item pendente, mesmo durante a pausa de pick up de 1s por hit/perseguicao
-- (S.pickBlocked). Sem isso, nessa janela de 1s o autofarm achava que nao tinha
-- nenhum item no chao e liberava pra ir fazer maquina antes de pegar os items.
return #S.farm.targets(room, true) > 0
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
local infoNow = workspace:FindFirstChild("Info")
local panicNow = infoNow and infoNow:FindFirstChild("Panic") and infoNow.Panic.Value == true
if panicNow then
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
-- StarPillowLocal e coletado por contato: revalida o raio durante toda a aproximacao.
-- Se um Twisted entrar nos 35 studs, cancela a aproximacao e retorna a posicao salva.
local pillowOk = true
for _ = 1, 5 do
if not (t.part.Parent and S.pillowSafe(t.part.Position)) then
pillowOk = false
break
end
hrp.CFrame = CFrame.new(t.part.Position)
task.wait()
end
if not pillowOk or not (t.part.Parent and S.pillowSafe(t.part.Position)) then
endCollecting(hrp)
return
end
else
hrp.CFrame = CFrame.new(ppos - Vector3.new(0, 7, 0))
task.wait()
end
if t.center then
-- Ultima verificacao imediatamente antes de permitir a coleta por contato.
if not (t.part.Parent and S.pillowSafe(t.part.Position)) then
endCollecting(hrp)
return
end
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
"Valve",
"Jawbreaker", "JumperCable", "ExtractionSpeedCandy", "SkillCheckCandy", "HealthKit",
"Bandage", "SpeedCandy", "StealthCandy", "StaminaCandy", "ProteinBar", "Tape",
"SmokeBomb", "Instructions", "AirHorn", "Gumball", "Chocolate",
"ChocolateBox", "DandyEasterEggs", "ChristmasCookie", "FakeCapsule", "BonBon",
"ResearchCapsule", "EjectButton", "Stopwatch", "Ornament", "Pumpkins", "Basket"
}
-- Auto Buy Dandy Shop
-- Usa somente a interação normal do ProximityPrompt, sem teleportes ou chamadas de executor.
--
-- REESCRITO a seu pedido (23/12): a blacklist e o limite de cura agora passam
-- por UMA UNICA funcao (isItemBuyable), chamada tanto na hora de montar a lista
-- de candidatos quanto imediatamente antes de CADA aperto no prompt (os 2 toques
-- da garantia de compra). Antes essas duas checagens eram escritas duas vezes
-- separadamente (podiam divergir uma da outra sem a gente perceber); agora so
-- existe um lugar que decide "pode comprar ou nao", entao nao tem como um
-- caminho esquecer de checar blacklist/cura e o outro nao.
do
-- Itens que ja vinham marcados na blacklist original do Auto Buy.
-- A lista e apenas o estado inicial do dropdown; todos os itens continuam
-- disponiveis para selecao/deselecao manual.
local defaultBlockedNames = {
    "SpeedCandy", "StealthCandy", "StaminaCandy", "ProteinBar",
    "SmokeBomb", "AirHorn", "Gumball", "Chocolate",
    "ChocolateBox", "FakeCapsule", "EjectButton", "Stopwatch",
}
local defaultBuyBlacklist = {}
local defaultBlockedSet = {}
for _, itemName in ipairs(defaultBlockedNames) do
    defaultBlockedSet[itemName] = true
end
for _, itemName in ipairs(S.itemList) do
    if defaultBlockedSet[itemName] then
        defaultBuyBlacklist[#defaultBuyBlacklist + 1] = itemName
    end
end

S.buyOn = false
S.buyBL = {}
for _, itemName in ipairs(defaultBuyBlacklist) do
    S.buyBL[itemName] = true
end

-- Espera 4s depois de ligar o Auto Buy antes de comprar o primeiro item (pedido
-- explicito). Reseta toda vez que o toggle for ligado de novo.
S.buyReadyAt = math.huge

ComponentBuilder:CreateToggle("Automations", {
    Name = "Auto Buy Dandy Shop",
    CurrentValue = false,
    Callback = function(v)
        S.buyOn = v
        if v then S.buyReadyAt = tick() + 4 end
    end,
})
ComponentBuilder:CreateMultiDropdown("Automations", {
    Name = "Auto Buy Dandy Shop Blacklist",
    Options = S.itemList,
    Default = defaultBuyBlacklist,
    -- Normaliza aqui o que a lib devolve: so guarda em S.buyBL as chaves cujo
    -- valor e true. Isso garante que S.buyBL[item] so pode ser "true" (bloqueado)
    -- ou "nil" (liberado) -- nunca "false" nem nenhum outro valor residual que
    -- possa confundir uma checagem "not S.buyBL[item]" em outro lugar do script.
    Callback = function(map)
        local bl = {}
        for itemName, selected in pairs(map or {}) do
            if selected == true then bl[itemName] = true end
        end
        S.buyBL = bl
    end,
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
    -- Nunca reconhecer PopBottle ou Pop como itens compraveis.
    if normalized:find("popbottle", 1, true) or normalized == "pop" then return nil end
    for _, entry in ipairs(normalizedItems) do
        if entry.key ~= "" and normalized:find(entry.key, 1, true) then
            return entry.name
        end
    end
    if normalized:find("medkit", 1, true) then return "HealthKit" end
    return nil
end

local function isHealItemName(itemName)
    return hasAny(itemName or "", {"Bandage", "HealthKit"})
end

-- Unica fonte de verdade pra "posso comprar esse item agora?". Qualquer lugar
-- do script que precisar decidir isso chama essa funcao -- nunca reescreve a
-- condicao na mao de novo.
local function isItemBuyable(itemName, balance, price)
    if not itemName then return false, "item nao identificado" end
    if S.buyBL[itemName] then return false, "blacklistado" end
    local isHeal = isHealItemName(itemName)
    if isHeal and S.farm.heals() >= S.farm.maxHeals then
        return false, "limite de cura atingido"
    end
    -- Trazido do Auto Buy do Yatta's Crazy GUI: nao compra outro igual se ja
    -- tiver um desse item guardado no inventario. So pra itens que NAO sao de
    -- cura -- cura usa o limite configuravel de Heal Slots, que ja permite
    -- guardar varios de proposito.
    if not isHeal and hasItemInInventory(itemName) then
        return false, "ja tem esse item guardado"
    end
    if not price then return false, "preco nao lido" end
    if not balance or balance < price then return false, "saldo insuficiente" end
    return true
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

-- Movimento ate o item da loja via AlignPosition/AlignOrientation, igual ao Auto Hide
-- (CFrame/Tween direto na HRP e instavel porque o Humanoid briga com a posicao forcada).
-- Usa attachments proprios (nomes diferentes dos do Auto Hide) pra nao conflitar caso
-- os dois sistemas rodem ao mesmo tempo.
local BUY_FORCE = 1e6
local BUY_SPEED = 24 -- studs por segundo
local BUY_RESPONSIVENESS = 25
local buyAlignPos, buyAlignOri, buyHrpAttach, buyTargetAttach

local function stopBuyAlign()
    if buyAlignPos then pcall(function() buyAlignPos:Destroy() end) buyAlignPos = nil end
    if buyAlignOri then pcall(function() buyAlignOri:Destroy() end) buyAlignOri = nil end
    if buyHrpAttach then pcall(function() buyHrpAttach:Destroy() end) buyHrpAttach = nil end
    if buyTargetAttach then pcall(function() buyTargetAttach:Destroy() end) buyTargetAttach = nil end
end

local function ensureBuyAlign(hrp)
    if buyAlignPos and buyAlignPos.Parent == hrp and buyHrpAttach and buyHrpAttach.Parent == hrp then
        return
    end
    stopBuyAlign()
    buyHrpAttach = Instance.new("Attachment")
    buyHrpAttach.Name = "TishaBuyAttach"
    buyHrpAttach.Parent = hrp
    buyTargetAttach = Instance.new("Attachment")
    buyTargetAttach.Name = "TishaBuyTarget"
    buyTargetAttach.Parent = workspace.Terrain
    buyAlignPos = Instance.new("AlignPosition")
    buyAlignPos.Mode = Enum.PositionAlignmentMode.TwoAttachment
    buyAlignPos.Attachment0 = buyHrpAttach
    buyAlignPos.Attachment1 = buyTargetAttach
    buyAlignPos.MaxForce = BUY_FORCE
    buyAlignPos.MaxVelocity = BUY_SPEED
    buyAlignPos.Responsiveness = BUY_RESPONSIVENESS
    buyAlignPos.RigidityEnabled = false
    buyAlignPos.Parent = hrp
    buyAlignOri = Instance.new("AlignOrientation")
    buyAlignOri.Mode = Enum.OrientationAlignmentMode.TwoAttachment
    buyAlignOri.Attachment0 = buyHrpAttach
    buyAlignOri.Attachment1 = buyTargetAttach
    buyAlignOri.MaxTorque = 1e6
    buyAlignOri.Responsiveness = BUY_RESPONSIVENESS
    buyAlignOri.Parent = hrp
end

local function setBuyTarget(cframe)
    if buyTargetAttach then
        buyTargetAttach.WorldCFrame = cframe
    end
end

local shopAttempted = {}
-- Guarda quando cada item foi marcado como "tentado", pra poder expirar essas
-- marcas sozinho (ver loop mais abaixo). Antes "shopAttempted" so era limpo
-- quando o andar mudava ou quando o Auto Buy era desligado -- se um item fosse
-- marcado como tentado por engano (ex: o saldo mudou por outro motivo durante
-- a compra, sem relacao com aquele item) ele ficava bloqueado pra sempre ate
-- religar o toggle manualmente. Motivo provavel de "autobuy para de comprar".
local shopAttemptedAt = {}
local shopBusy = false
-- Exposto em S (tabela compartilhada entre todos os blocos do script) porque o
-- Auto Use Extraction Items roda num bloco "do...end" separado deste e nao
-- enxerga "shopBusy" como local -- precisa checar isso pra nao usar item de
-- extracao comprado na loja enquanto ainda esta parado interagindo com o prompt
-- de compra (que pode ser confundido com estar "extraindo").
S.buyBusy = false

-- Rastreia se o ProximityPrompt de cada slot realmente "aparece" pro jogador local
-- (evento PromptShown/PromptHidden do proprio Roblox), em vez de so confiar em
-- distancia calculada manualmente -- Enabled=true nao quer dizer que o prompt ja
-- esta sendo mostrado na tela (depende de distancia/line-of-sight que o engine
-- calcula por conta propria).
local promptShownState = setmetatable({}, {__mode = "k"})
local function ensurePromptShownTracking(prompt)
    if promptShownState[prompt] ~= nil then return end
    promptShownState[prompt] = false
    prompt.PromptShown:Connect(function() promptShownState[prompt] = true end)
    prompt.PromptHidden:Connect(function() promptShownState[prompt] = false end)
end

-- Prioridade de compra (tier list): 1) HealthKit/Bandage (se nao estiver no limite
-- de cura), 2) itens de extracao (mesma lista usada pelo Auto Use Extraction Items),
-- 3) qualquer outro item. Dentro do mesmo tier, mantem a ordem em que os slots
-- apareceram (ordem original da loja).
local BUY_EXTR_ITEMS = {
    ExtractionSpeedCandy = true, Valve = true, SkillCheckCandy = true,
    JumperCable = true, BonBon = true, Instructions = true, Stopwatch = true,
}
local function buyTier(itemName)
    if isHealItemName(itemName) then return 1 end
    if BUY_EXTR_ITEMS[itemName] then return 2 end
    return 3
end

-- "So compra no 1o floor e depois para": a chave de shopAttempted era so
-- "NomeDoSlot:NomeDoItem". Como os Slots da loja sao as MESMAS instancias (dentro
-- do mesmo Elevator) em todo floor, so com o item mudando/reaparecendo, depois de
-- alguns floors o jogo roda sem itens novos porque o pool de combinacoes Slot+Item
-- ja foi todo marcado como "tentado" em floors anteriores -- mesmo que a loja tenha
-- reabastecido. Agora reseta shopAttempted toda vez que o CurrentRoom (floor) muda.
local lastShopRoom = nil
local function scanDandyShop()
    local room = workspace:FindFirstChild("CurrentRoom")
    if room ~= lastShopRoom then
        lastShopRoom = room
        shopAttempted = {}
        shopAttemptedAt = {}
    end

    local elevators = workspace:FindFirstChild("Elevators")
    local elevator = elevators and elevators:FindFirstChild("Elevator")
    local store = elevator and elevator:FindFirstChild("DandyStore")
    if not store then return end

    -- Trazido do Auto Buy do Yatta's Crazy GUI: antes de mexer em qualquer prompt,
    -- confere os 2 sinais que o proprio jogo usa pra indicar que a loja esta
    -- REALMENTE aberta e acessivel (nao so presente na sala). Evita tentar comprar
    -- com a loja fechada ou as portas do alcapao ainda nao liberadas.
    local info = workspace:FindFirstChild("Info")
    local storeOpenVal = info and info:FindFirstChild("DandyStoreOpen")
    if storeOpenVal and storeOpenVal:IsA("BoolValue") and not storeOpenVal.Value then
        return
    end
    local openTrapVal = elevator and elevator:FindFirstChild("OpenTrapDoors")
    if openTrapVal and openTrapVal:IsA("BoolValue") and not openTrapVal.Value then
        return
    end

    local character = me.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local balance = getTapeBalance()
    if balance == nil then return end

    -- 1a passada: so identifica os candidatos elegiveis (sem andar/comprar ainda),
    -- pra poder ordenar por prioridade antes de agir.
    local candidates = {}
    for _, slot in ipairs(store:GetChildren()) do
        if slot.Name:match("^Slot%d+$") then
            local prompt = slot:FindFirstChildWhichIsA("ProximityPrompt", true)
            if prompt and prompt.Enabled then
                ensurePromptShownTracking(prompt)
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
                local maxDistance = math.max(0, tonumber(prompt.MaxActivationDistance) or 0)

                if promptPart and not shopAttempted[key] and isItemBuyable(itemName, balance, price) then
                    candidates[#candidates + 1] = {
                        prompt = prompt, promptPart = promptPart, itemName = itemName,
                        key = key, maxDistance = maxDistance, price = price,
                        tier = buyTier(itemName),
                    }
                end
            end
        end
    end

    table.sort(candidates, function(a, b) return a.tier < b.tier end)

    -- Espera os 4s depois de ligar o Auto Buy antes da primeira compra (continua
    -- rastreando os prompts/candidatos normalmente nesse meio tempo, so nao compra).
    if tick() < (S.buyReadyAt or 0) then return end

    -- 2a passada: tenta comprar TODOS os candidatos elegiveis, na ordem de prioridade,
    -- um apos o outro na mesma chamada (nao para no primeiro) -- revalida saldo e
    -- limite de cura antes de cada um, ja que isso muda conforme vai comprando.
    for _, cand in ipairs(candidates) do
        if not S.buyOn then return end
        if not shopBusy and not shopAttempted[cand.key] then
            local prompt, promptPart, itemName, key, maxDistance, price =
                cand.prompt, cand.promptPart, cand.itemName, cand.key, cand.maxDistance, cand.price

            -- Recheca com a MESMA funcao usada pra montar a lista de candidatos --
            -- nao reescreve a condicao de novo aqui. Se algo mudou entre montar a
            -- lista e chegar nesse candidato (ex: outro item de cura comprado antes
            -- dele na mesma passada), isso pega a mudanca.
            local buyable = isItemBuyable(itemName, balance, price)
            local isHealItemNow = isHealItemName(itemName)

            if buyable and prompt.Parent and prompt.Enabled then
                    shopBusy = true
                    S.buyBusy = true
                    shopAttempted[key] = true
                    shopAttemptedAt[key] = tick()

                    -- Aproxima-se do item via AlignPosition/AlignOrientation (igual ao Auto Hide)
                    -- e só então usa o ProximityPrompt normal.
                    local ok = pcall(function()
                        local currentRoot = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
                        if not currentRoot or not prompt.Parent or not prompt.Enabled then return end

                        local approachDistance = math.clamp(maxDistance * 0.55, 2, 5)
                        local targetCFrame = promptPart.CFrame * CFrame.new(0, 0, -approachDistance)

                        ensureBuyAlign(currentRoot)
                        setBuyTarget(targetCFrame)

                        local arrived = false
                        local travelT0 = tick()
                        repeat
                            task.wait(0.1)
                            local h = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
                            if not h or not S.buyOn or not prompt.Parent or not prompt.Enabled then
                                stopBuyAlign()
                                return
                            end
                            if (h.Position - targetCFrame.Position).Magnitude <= 2 then
                                arrived = true
                            end
                        until arrived or tick() - travelT0 > 5
                        stopBuyAlign()
                        if not arrived then return end

                        if not S.buyOn or not prompt.Parent or not prompt.Enabled then return end
                        local updatedRoot = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
                        if not updatedRoot then return end
                        local updatedDistance = (updatedRoot.Position - promptPart.Position).Magnitude
                        if updatedDistance > maxDistance then return end

                        -- so compra quando o ProximityPrompt realmente aparecer pro jogador
                        -- (evento PromptShown), nao so por calculo de distancia
                        if not promptShownState[prompt] then
                            local shownT0 = tick()
                            repeat
                                task.wait(0.1)
                                if not S.buyOn or not prompt.Parent or not prompt.Enabled then return end
                            until promptShownState[prompt] or tick() - shownT0 > 3
                        end
                        if not promptShownState[prompt] then return end

                        -- Aperta o prompt 2x (pedido explicito) pra garantir a compra caso a
                        -- primeira vez tenha sido cedo demais e nao tenha registrado no server.
                        -- Recheca isItemBuyable ANTES DE CADA toque -- se o limite de cura (ou
                        -- a blacklist) mudar entre o 1o e o 2o toque, o 2o nao acontece.
                        for _ = 1, 2 do
                            if not S.buyOn or not prompt.Parent or not prompt.Enabled then break end
                            local currentBalance = getTapeBalance()
                            if not isItemBuyable(itemName, currentBalance, price) then break end
                            prompt:InputHoldBegin()
                            task.wait(math.max(0.1, tonumber(prompt.HoldDuration) or 0.1) + 0.1)
                            prompt:InputHoldEnd()
                            task.wait(0.15)
                        end
                    end)

                    -- Espera o saldo realmente mudar (ate 2s) em vez de um tempo fixo de 0.6s --
                    -- 0.6s podia nao ser suficiente pro inventario (e a contagem de cura) ser
                    -- atualizado pelo servidor antes do proximo candidato ser avaliado, o que
                    -- deixava o limite de cura comprar alem do configurado quando tinha mais
                    -- de um slot de cura na loja ao mesmo tempo.
                    local newBalance
                    local settleT0 = tick()
                    repeat
                        task.wait(0.1)
                        newBalance = getTapeBalance()
                    until (newBalance and newBalance ~= balance) or tick() - settleT0 > 2
                    -- Permite tentar de novo sempre que nao for possivel confirmar que a compra
                    -- realmente aconteceu: erro, saldo nao mudou OU nem foi possivel reler o
                    -- saldo (antes isso deixava o item marcado como "tentado" pra sempre, mesmo
                    -- sem confirmar a compra -- motivo provavel de "as vezes nao compra tudo").
                    if not ok or not newBalance or newBalance == balance then
                        shopAttempted[key] = nil
                        shopAttemptedAt[key] = nil
                    elseif isHealItemNow then
                        -- margem extra so pra cura: o saldo pode atualizar antes do item
                        -- entrar de fato no inventario, e e exatamente a contagem de cura
                        -- (nao o saldo) que decide se o proximo candidato de cura e bloqueado.
                        task.wait(0.3)
                    end
                    shopBusy = false
                    S.buyBusy = false
                    balance = newBalance or balance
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
            table.clear(shopAttemptedAt)
        else
            -- Expira sozinho qualquer marca de "tentado" com mais de 10s, igual
            -- ao que religar o toggle ja fazia manualmente (ver comentario acima
            -- de shopAttemptedAt). Assim um item marcado por engano nao fica
            -- bloqueado pro resto do andar.
            local now = tick()
            for key, markedAt in pairs(shopAttemptedAt) do
                if now - markedAt > 10 then
                    shopAttempted[key] = nil
                    shopAttemptedAt[key] = nil
                end
            end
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
if ev then ev:InvokeServer(char, slot) S.infoStats.healsUsed = (S.infoStats.healsUsed or 0) + 1 end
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
-- Auto Use Items: inclui itens comuns e itens de stamina, sem esperar a stamina baixar
do
local itemsOn, lastItem = false, -100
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
-- BonBon e Stopwatch ficam no Auto Use Extraction Items
local USE_ITEMS = {"Jawbreaker", "SpeedCandy", "StealthCandy", "SmokeBomb", "AirHorn", "Gumball", "Chocolate",
"ChocolateBox", "ChristmasCookie", "EjectButton", "PopBottle", "Pop", "ProteinBar", "StaminaCandy"}
local ITEM_KEY = {}
for _, n in ipairs(USE_ITEMS) do ITEM_KEY[n:lower()] = n end
task.spawn(function()
while true do
task.wait(0.1)
if itemsOn and tick() - lastItem > 0.5 then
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
local function isOnTreadmill()
-- O servidor marca explicitamente o personagem ao entrar em MovementTreadmill.
local char = me.Character
if char and char:GetAttribute("_GenIsTreadmill") == true then return true end
if me:GetAttribute("_GenIsTreadmill") == true then return true end
if char and char:GetAttribute("TreadmillMode") == true then return true end
if me:GetAttribute("TreadmillMode") == true then return true end
return false
end
local function isExtracting()
-- Treadmill nao e uma maquina de extracao: nunca consumir itens nela.
if isOnTreadmill() then return false end
-- Enquanto estiver interagindo com o prompt de compra do Auto Buy, nunca considerar
-- isso como "extraindo" (relato: usava item de extracao comprado na loja sem estar
-- extraindo de verdade, logo depois de uma compra).
if S.buyBusy then return false end
-- Usa so o sinal confirmado pelo servidor (S.farm.srv(), igual IsPlayerExtracting
-- do Autofarm), NAO S.farm.extracting()/S.farm.localExt -- esse flag interno do
-- RunAutoFarm e setado assim que ele comeca a apertar o prompt da maquina, antes
-- de confirmar que a extracao de fato comecou (fica ate 1.5s so tentando antes de
-- travar na maquina). Usar ele aqui fazia os itens de extracao serem usados cedo
-- demais, so de encostar/tentar numa maquina, sem estar extraindo de verdade.
if S.farm and type(S.farm.srv) == "function" and S.farm.srv() then
return true
end
-- Mantem o fallback do HUD para extracoes iniciadas fora do Autofarm.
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
-- (Quick Mode removido junto com o dropdown "Autofarm Mode" -- Autofarm sempre roda
-- no comportamento Normal agora.)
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

local function needHide()
    -- enquanto o script ainda esta encontrando os twisteds (varredura funda do andar
    -- apos trocar de sala), nao deixa o Auto Hide disparar com a lista incompleta
    if snap.scanning then return false end
    -- dentro do elevador o Auto Hide nao deve agir (nao tem como fugir la dentro mesmo,
    -- e nao faz sentido ficar tentando noclip/teleportar enquanto o elevador se move)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and inElevator(hrp) then return false end
    -- Pedido explicito: Auto Hide nao deve agir enquanto o autofarm esta pegando
    -- um item (collectingState = true, setado pela rotina de pick up em S.farm.targets/
    -- o loop de coleta). collectingState e o unico sinal usado pro autofarm saber se
    -- esta pegando item ou nao -- enquanto ele for true, needHide() sempre retorna false.
    if collectingState then return false end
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

--==================================================================
local RunService = RS
local NoclipConnection = nil
local noclipAuto = false
local noclipManual = false
local noclipOrig = setmetatable({}, {__mode = "k"})
local noclipCleaned = setmetatable({}, {__mode = "k"})

local noclipSuspended = false

local function restoreCollision()
    for part, was in pairs(noclipOrig) do
        pcall(function()
            if part.Parent then part.CanCollide = was end
        end)
    end
    noclipOrig = setmetatable({}, {__mode = "k"})
end

local function applyNoclip()
    local character = LocalPlayer.Character
    if not character then return end

    -- A pausa no elevador vale somente para o noclip automatico do Auto Hide.
    -- A toggle manual deve funcionar mesmo dentro do elevador.
    local root = character:FindFirstChild("HumanoidRootPart")
    local pauseForElevator = noclipAuto and not noclipManual and root and inElevator(root)
    if pauseForElevator then
        if not noclipSuspended then
            noclipSuspended = true
            restoreCollision()
        end
        return
    end

    noclipSuspended = false
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            if noclipOrig[part] == nil then
                noclipOrig[part] = part.CanCollide
            end
            -- Alguns jogos tem um script escutando essas propriedades e revertendo o
            -- CanCollide de volta pra true no frame seguinte; desconectar essas conexoes
            -- antes de aplicar e o que faz o noclip "pegar" de verdade. So faz isso uma
            -- vez por parte (cache em noclipCleaned) pra nao ficar re-desconectando
            -- (ja desconectado) toda vez que o Heartbeat chamar essa funcao.
            if not noclipCleaned[part] then
                noclipCleaned[part] = true
                if getconnections then
                    pcall(function()
                        for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanQuery"))) do conn:Disconnect() end
                        for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanCollide"))) do conn:Disconnect() end
                        for _, conn in ipairs(getconnections(part:GetPropertyChangedSignal("CanTouch"))) do conn:Disconnect() end
                        for _, conn in ipairs(getconnections(part.Changed)) do conn:Disconnect() end
                    end)
                end
            end
            part.CanCollide = false
        end
    end
end

local function updateNoclip()
    -- A toggle manual funciona independente do Autofarm estar ligado.
    -- noclipAuto (usado pelo Auto Hide) so fica true enquanto o Autofarm roda de qualquer forma.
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
local HIDE_SPEED = 22.5 -- studs por segundo (limite de velocidade do AlignPosition)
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
local HIDE_GENERATOR_BASE_MAX_DIST = 20 -- studs: so usa a Base do generator mais perto dentro dessa distancia

-- Pedido explicito: o Auto Hide prioriza a part "Base" do generator mais proximo do
-- jogador. So cai pro esconderijo normal (NoClip_Collider, logica de away/safe/best
-- abaixo) se essa Base estiver a mais de 20 studs de distancia.
local function nearestGeneratorBase(hrp)
    local best, bestDist = nil, math.huge
    for _, g in ipairs(snap.gen) do
        if g.Parent then
            local base = g:FindFirstChild("Base", true)
            if base and base:IsA("BasePart") then
                local dist = (base.Position - hrp.Position).Magnitude
                if dist < bestDist then
                    best, bestDist = base, dist
                end
            end
        end
    end
    return best, bestDist
end

-- Diz se a part "pick"/"current" devolvida por nearestCollider e a Base de algum
-- generator da sala atual (em vez de um NoClip_Collider comum). Usado so pra saber
-- qual estrategia de movimento aplicar (ver uso no RunAutoFarm): a Base precisa de
-- 2 fases (primeiro X/Z, depois a altura dela); um NoClip_Collider comum sempre usa
-- a altura atual do jogador, como antes.
local function partIsGeneratorBase(part)
    if not part then return false end
    for _, g in ipairs(snap.gen) do
        if g.Parent and g:FindFirstChild("Base", true) == part then
            return true
        end
    end
    return false
end

local function nearestCollider(hrp, current)
    local genBase, genBaseDist = nearestGeneratorBase(hrp)
    if genBase and genBaseDist <= HIDE_GENERATOR_BASE_MAX_DIST then
        return genBase, true
    end
    if tick() - colliderAt > 5 then
        colliderAt = tick()
        colliderList = {}
        -- Escaneia so a sala atual (igual o resto do script faz pra monstro/maquina),
        -- em vez do workspace inteiro. workspace:GetDescendants() varre literalmente
        -- tudo (decoracao, terreno, todo mundo no servidor) e isso e pesado o bastante
        -- pra travar o jogo por um instante toda vez que repete -- era a causa provavel
        -- da tela congelando/descongelando rapido de tempos em tempos.
        local scanRoot = workspace:FindFirstChild("CurrentRoom") or workspace
        for _, d in ipairs(scanRoot:GetDescendants()) do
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
    -- Se a peca escolhida (pela prioridade away > safe > best) estiver a mais de
    -- 50 studs do jogador, usa a mais proxima de todas (overall, sem filtro de
    -- tendril/ameaca) no lugar -- evita o Auto Hide tentar ir correndo ate um
    -- NoClip_Collider muito longe quando existe um bem mais perto disponivel.
    local HIDE_MAX_PREFERRED_DIST = 50
    local pick = awayBest or safeBest or best
    if pick then
        local pickDist = (pick.Position - hrp.Position).Magnitude
        if pickDist > HIDE_MAX_PREFERRED_DIST and best and best ~= pick then
            pick = best
        end
    end

    -- FIX ANTI-OSCILACAO: depois de escolher uma peca, mantem o mesmo alvo
    -- durante todo o deslocamento. A distancia relativa muda a cada frame e
    -- nao deve fazer o Auto Hide alternar entre duas pecas proximas.
    -- O alvo so e liberado se desaparecer, ficar bloqueado por mao/tendril, OU
    -- (bug reportado) se ele estiver a mais de 50 studs e existir uma peca bem
    -- mais perto disponivel -- antes o alvo "grudado" nunca era reavaliado por
    -- distancia, entao o Auto Hide podia ficar preso indo pra uma peca longe
    -- pra sempre mesmo com outra bem mais perto do jogador.
    if current and current.Parent and not hasTendril(current) then
        local currentDist = (current.Position - hrp.Position).Magnitude
        local tooFar = currentDist > HIDE_MAX_PREFERRED_DIST and best and best ~= current and bestDist < currentDist
        if not tooFar then
            return current, partIsGeneratorBase(current)
        end
    end
    return pick, partIsGeneratorBase(pick)
end

-- Alvo de esconderijo atual do Auto Hide (RunAutoFarm). Obs: isso era compartilhado
-- com o Eggson Mode (removido), que tambem usava NoClip_Collider pra se esconder;
-- a variavel ficou, mas hoje so o Auto Hide principal le/escreve nela.
local sharedHideTarget = nil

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

local function RunAutoFarm()
    task.spawn(function()
        local currentGen = nil
        local extractingGen = nil
        local localExtracting = false   -- flag local: setado ao disparar o prompt, limpo quando servidor confirma fim
        local localExtractingGen = nil  -- qual máquina está sendo feita localmente
        local localSince = 0            -- quando a flag local foi marcada
        local lastAmt, lastAmtAt = -1, 0 -- progresso da maquina travada
        local pickSince, pickIgnoreUntil = nil, 0
        -- "Force Autofarm Get Items": depois de abortar a extracao pra pegar um item,
        -- o servidor demora um pouco pra confirmar (o sinal/GUI de extracao ainda aparece
        -- por um instante) -- nessa janela, sem essa trava, o codigo achava que ainda
        -- estava extraindo e voltava a reposicionar o personagem na maquina, brigando
        -- com o loop de pick up que tambem tenta mover o personagem pro item ao mesmo
        -- tempo (motivo da extracao parecer "ligar e desligar" repetidamente).
        local forceAbortUntil = 0
        while Enabled do
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
                        veeBusy = false
            if char and hrp then keepStanding(char, hrp) end
            -- gravidade 0 só dentro do mapa; no elevador / panic fica normal
            if not collectingState then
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
                local hideTarget = sharedHideTarget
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
                        local col, colIsGenBase = nearestCollider(hrp, hideTarget)
                        if col then
                            local cpos
                            if colIsGenBase then
                                -- Pedido explicito: pra Base do generator, primeiro anda so no
                                -- horizontal (X/Z, mantendo a altura atual) ate chegar em cima
                                -- dela, e so DEPOIS de alinhado no horizontal sobe/desce ate a
                                -- altura (Y) real da Base.
                                local horiz = Vector3.new(col.Position.X - hrp.Position.X, 0, col.Position.Z - hrp.Position.Z).Magnitude
                                if horiz > 2 then
                                    cpos = Vector3.new(col.Position.X, hrp.Position.Y, col.Position.Z)
                                else
                                    cpos = col.Position
                                end
                            else
                                -- X e Z da peca, altura (Y) do proprio jogador
                                cpos = Vector3.new(col.Position.X, hrp.Position.Y, col.Position.Z)
                            end
                            local dist = (cpos - hrp.Position).Magnitude
                            if dist > 2 then
                                pinCF = nil
                                hideTarget = col
                                sharedHideTarget = col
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
                -- em modo panico o pick up NAO pega mais items, vai direto pro elevador
                -- (antes pegava os items restantes antes de ir; agora isso so acontece
                -- quando todas as maquinas ja terminaram, sem panico)
                if not panic and S.farm.picking() and tick() >= pickIgnoreUntil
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
            if S.farm.force and S.farm.picking() and tick() >= forceAbortUntil
                and (localExtracting or IsPlayerExtracting()) and S.farm.hasTargets() then
                pcall(AbortExtractions)
                localExtracting = false
                S.farm.localExt = false
                localExtractingGen = nil
                extractingGen = nil
                S.farm.srvAt = nil
                forceAbortUntil = tick() + 1
            end
            if tick() < forceAbortUntil then
                -- grace period: nao volta a reposicionar na maquina nem conta como
                -- "extraindo" enquanto o servidor ainda nao confirmou o abort.
                localExtracting = false
                task.wait(0.05)
                continue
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
            -- (tambem considera o toggle dedicado "Auto Pick Up StarPillows", que pode estar
            -- ligado sozinho, sem o toggle geral "Pick Up Items On Autofarm")
            -- GARANTIDO (pedido explicito): nao existe mais desistencia por tempo -- o autofarm
            -- so vai pra maquina quando nao houver NENHUM item pendente, ou quando "Force
            -- Autofarm Get Items" estiver ligado (unica forma manual de pular isso).
            local pendingItems = false
            if (S.farm.picking() or S.farm.pickPillow) and tick() >= pickIgnoreUntil then
                pendingItems = S.farm.hasTargets()
            end
            if (collectingState or pendingItems) and not S.farm.force then
                task.wait(0.05)
                continue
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
-- (Dropdown "Autofarm Mode" removido -- o Autofarm sempre roda no unico
-- comportamento que existia como Normal Mode.)
ComponentBuilder:CreateToggle("Automations", {
    Name = "Autofarm",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value
        if Value then
            if not S.infoStats.autofarmStartedAt then S.infoStats.autofarmStartedAt = os.clock() end
        else
            if S.infoStats.autofarmStartedAt then
                S.infoStats.autofarmElapsed = (S.infoStats.autofarmElapsed or 0) + (os.clock() - S.infoStats.autofarmStartedAt)
                S.infoStats.autofarmStartedAt = nil
            end
        end
        updateNoclip()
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
-- Auto Pick Up StarPillows: automacao independente (portada do Cleaner GUI), com
-- seu proprio scanner/lista de instancias em vez de depender do snap.item geral.
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up StarPillows",
CurrentValue = false,
Callback = function(v)
S.farm.pickPillow = v
if v and not S.pillowL then
S.pillowL = {}
local function scan(d)
if d.Name == "StarPillowLocal" or d.Name == "StarPillow" then
local p = d.Parent
if not (p and (p.Name == "StarPillowLocal" or p.Name == "StarPillow")) then S.pillowL[d] = true end
end
end
workspace.DescendantAdded:Connect(scan)
task.spawn(function()
local n = 0
for _, d in ipairs(workspace:GetDescendants()) do
scan(d)
n = n + 1
if n % 400 == 0 then task.wait() end
end
end)
end
end,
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
-- Dropdown de pickup usa os mesmos itens e a mesma selecao inicial do Auto Buy.
-- Nao adiciona nomes dinamicamente a partir dos objetos encontrados na sala.
-- OBS: "defaultBuyBlacklist" e local do bloco "Auto Buy Dandy Shop" la em cima,
-- nao existe aqui (esse bloco e um xpcall/closure separado) -- usar aquele nome
-- aqui dava erro (ipairs de nil) e abortava o resto deste xpcall, que e o motivo
-- do dropdown de Pickup Blacklist nunca ter aparecido na UI. Por isso a lista de
-- itens bloqueados por padrao e recalculada aqui, de forma independente.
-- FakeCapsule NAO entra aqui de proposito: ela agora e excluida permanentemente
-- do pick up direto no pickKind() (igual PopBottle/Pop), entao nao faz mais
-- sentido depender do dropdown de blacklist pra isso (poderia ser desmarcada
-- por engano e voltar a ser pega).
local pickupDefaultBlockedNames = {
    "SpeedCandy", "StealthCandy", "StaminaCandy", "ProteinBar",
    "SmokeBomb", "AirHorn", "Gumball", "Chocolate",
    "ChocolateBox", "EjectButton", "Stopwatch",
}
local pickupDefaultBlockedSet = {}
for _, itemName in ipairs(pickupDefaultBlockedNames) do
    pickupDefaultBlockedSet[itemName] = true
end

local pickupBlacklistItems = {}
for _, itemName in ipairs(S.itemList) do
    pickupBlacklistItems[#pickupBlacklistItems + 1] = itemName
end
table.sort(pickupBlacklistItems, function(a, b)
    return a:lower() < b:lower()
end)

local pickupBlacklistDefaults = {}
for _, itemName in ipairs(S.itemList) do
    if pickupDefaultBlockedSet[itemName] then
        pickupBlacklistDefaults[#pickupBlacklistDefaults + 1] = itemName
    end
end
S.farm.bl = {}
for _, itemName in ipairs(pickupBlacklistDefaults) do
    S.farm.bl[itemName] = true
end

ComponentBuilder:CreateMultiDropdown("Automations", {
    Name = "Autofarm Pick Up Blacklist",
    Options = pickupBlacklistItems,
    Default = pickupBlacklistDefaults,
    Callback = function(map) S.farm.bl = map or {} end,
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
-- AUTO SHELLY BOOST (sem interface própria; controlado pela toggle do painel)
do
    local shellyBoostOn = false
    local shellyBoostBusy = false
    local shellyBoostRange = 60
    local infiniteAbilityRangeOn = false
    local AbilityEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("AbilityEvent")

    local function isExtracting(character)
        local decoding = character and character:FindFirstChild("Decoding")
        return decoding ~= nil
            and decoding:IsA("ObjectValue")
            and decoding.Value ~= nil
    end

    -- Não seleciona jogadores com Vee Remote equipado e ativo.
    -- Nome interno do Trinket: "VeeRemote".
    -- Cada espaço fica em Character.Trinkets.Trinket1/Trinket2 e possui Active.
    local function hasActiveVeeRemote(character)
        local trinkets = character and character:FindFirstChild("Trinkets")
        if not trinkets then
            return false
        end

        local function normalizeName(value)
            if type(value) ~= "string" then
                return ""
            end
            return string.lower(value):gsub("[^%w]", "")
        end

        local function matchesVeeRemote(instance)
            if normalizeName(instance.Name) == "veeremote" then
                return true
            end

            if instance:IsA("StringValue")
                and normalizeName(instance.Value) == "veeremote" then
                return true
            end

            if instance:IsA("ObjectValue")
                and instance.Value
                and normalizeName(instance.Value.Name) == "veeremote" then
                return true
            end

            return false
        end

        for _, slotName in ipairs({"Trinket1", "Trinket2"}) do
            local slot = trinkets:FindFirstChild(slotName)
            if slot then
                local active = slot:FindFirstChild("Active")
                if active and active:IsA("BoolValue") and active.Value then
                    if matchesVeeRemote(slot) then
                        return true
                    end

                    for _, descendant in ipairs(slot:GetDescendants()) do
                        if matchesVeeRemote(descendant) then
                            return true
                        end
                    end
                end
            end
        end

        return false
    end

    local function getNearestExtractingPlayer()
        local character = me.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local inGamePlayers = workspace:FindFirstChild("InGamePlayers")
        if not root or not inGamePlayers then
            return nil
        end

        local nearest = nil
        -- Quando Infinite Ability Range estiver ativo, o Auto Shelly Boost
        -- também procura alvos até 500 studs. Caso contrário, mantém 60 studs.
        local shortestDistance = infiniteAbilityRangeOn and 500 or shellyBoostRange

        for _, target in ipairs(inGamePlayers:GetChildren()) do
            if target ~= character and target:IsA("Model")
                and target.PrimaryPart and isExtracting(target) then

                local humanoid = target:FindFirstChildOfClass("Humanoid")
                local targetRoot = target:FindFirstChild("HumanoidRootPart")
                local targetPlayer = Players:GetPlayerFromCharacter(target)

                if humanoid and humanoid.Health > 0 and targetRoot and targetPlayer
                    and not hasActiveVeeRemote(target) then
                    local distance = (root.Position - targetRoot.Position).Magnitude
                    if distance <= shortestDistance then
                        shortestDistance = distance
                        nearest = target
                    end
                end
            end
        end

        return nearest
    end

    task.spawn(function()
        while true do
            task.wait(0.35)

            if shellyBoostOn and not shellyBoostBusy then
                pcall(function()
                    local character = me.Character
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local abilities = character and character:FindFirstChild("Abilities")
                    local ability = abilities and abilities:FindFirstChild("Ability1")
                    local cooldown = ability and ability:FindFirstChild("CurrentCooldown")

                    if not (character and root and cooldown and cooldown.Value <= 0) then
                        return
                    end

                    local target = getNearestExtractingPlayer()
                    if not target then
                        return
                    end

                    shellyBoostBusy = true
                    local ok = pcall(function()
                        AbilityEvent:InvokeServer(character, root.CFrame, target)
                    end)
                    shellyBoostBusy = false
                end)

                -- Evita deixar a rotina travada caso alguma referência desapareça.
                if shellyBoostBusy then
                    shellyBoostBusy = false
                end
            end
        end
    end)

    ComponentBuilder:CreateToggle("Automations", {
        Name = "Auto Shelly Boost",
        CurrentValue = false,
        Callback = function(value)
            shellyBoostOn = value
        end,
    })

    -- Infinite Ability Range (patcha o PlayerRadius dos Toons listados para 500)
    local toonsWithExtendedRange = {
        Shelly = true,
        Sprout = true,
        Cosmo = true,
        Scraps = true,
        Glisten = true,
    }

    local function patchAbilityRanges()
        local getConnections = getconnections
        local getUpvalues = getupvalues
        if type(getConnections) ~= "function" or type(getUpvalues) ~= "function" then
            return
        end

        local okConnections, connections = pcall(getConnections, RunService.RenderStepped)
        if not okConnections or type(connections) ~= "table" then
            return
        end

        for _, connection in pairs(connections) do
            local func = connection.Function
            if type(func) == "function" then
                local okUpvalues, upvalues = pcall(getUpvalues, func)
                if okUpvalues and type(upvalues) == "table" then
                    for _, value in pairs(upvalues) do
                        if typeof(value) == "table" then
                            local okName, name = pcall(function()
                                return value.Name
                            end)
                            local okRadius, radius = pcall(function()
                                return value.PlayerRadius
                            end)

                            if okName and okRadius
                                and toonsWithExtendedRange[name]
                                and radius and radius ~= 500 then
                                pcall(function()
                                    value.PlayerRadius = 500
                                end)
                            end
                        end
                    end
                end
            end
        end
    end

    ComponentBuilder:CreateToggle("Automations", {
        Name = "Infinite Ability Range",
        CurrentValue = false,
        Callback = function(value)
            infiniteAbilityRangeOn = value
            if infiniteAbilityRangeOn then
                patchAbilityRanges()
            end
        end,
    })
end

-- Extras
do
local lp = Players.LocalPlayer
-- Anti AFK permanente: ativo automaticamente, sem toggle na interface.
pcall(function()
    local VU = game:GetService("VirtualUser")
    lp.Idled:Connect(function()
        VU:CaptureController()
        VU:ClickButton2(Vector2.new())
    end)
end)
end
ComponentBuilder:Build()
pcall(function() Window:SelectTab(1) end)
pcall(function()
WindUI:Notify({Title = "Tisha's Cleanup Crew", Content = "Tisha's Cleanup Crew loaded", Icon = "check", Duration = 6})
end)
