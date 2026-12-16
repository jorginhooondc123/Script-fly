local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
-- cache da pasta Events (evita FindFirstChild repetido em toda automação que usa remotes)
local _eventsFolder
local function getEvents()
if not _eventsFolder then _eventsFolder = ReplicatedStorage:FindFirstChild("Events") end
return _eventsFolder
end
local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")
-- Dandy's World API Library (did-i-leave-the-oven-on): centraliza panic/inventario/chasing/etc.
-- se o loadstring falhar (github fora do ar, mudou a url, etc.), cai pros metodos manuais que ja existiam
local API
do
local ok, lib = pcall(function()
return loadstring(game:HttpGet("https://raw.githubusercontent.com/did-i-leave-the-oven-on/Dandy-s-World-API-Library/refs/heads/main/Dandy's%20World%20API%20Library.lua"))()
end)
if ok then API = lib end
end
local genv = (getgenv and getgenv()) or {}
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
local BLACK = Color3.new(0, 0, 0)
local RED = Color3.fromRGB(255, 40, 40)
local GREEN = Color3.fromRGB(60, 255, 120)
local ZERO = Vector3.new(0, 0, 0)
local TAG_UP = Vector3.new(0, 0, 0)
local BLUE = Color3.fromRGB(56, 160, 255)
local THEMES
do
local BG = Color3.fromRGB(244, 250, 255)
local PANEL = Color3.fromRGB(226, 242, 255)
local TEXT = Color3.fromRGB(24, 52, 92)
local SUB = Color3.fromRGB(96, 134, 184)
THEMES = {
White = {
bg = BG, mainBg = BG, surface = WHITE, panel = PANEL, text = TEXT, sub = SUB,
accent = BLUE, border = Color3.fromRGB(150, 205, 255),
},
Black = {
bg = Color3.fromRGB(18, 20, 26), mainBg = Color3.fromRGB(22, 25, 32), surface = Color3.fromRGB(29, 32, 41),
panel = Color3.fromRGB(46, 51, 64), text = Color3.fromRGB(226, 234, 248),
sub = Color3.fromRGB(128, 144, 172), accent = Color3.fromRGB(58, 134, 255),
border = Color3.fromRGB(66, 96, 142),
},
}
end
local T = THEMES.White
local themeHooks = {}
local themed = {}
local function paint(o, prop, key)
themed[#themed + 1] = {o, prop, key}
o[prop] = T[key]
end
local function mk(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
o.Parent = parent
return o
end
local function round(o, r)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, r)
c.Parent = o
end
local function stroke(o, th)
local s = Instance.new("UIStroke")
s.Thickness = th
s.Color = WHITE
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Parent = o
return s
end
local function outline(o)
local s = Instance.new("UIStroke")
s.Thickness = 1
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Parent = o
paint(s, "Color", "border")
end
local function makeDraggable(btn)
local dragging, dragInput, dragStart, startPos
local state = {moved = false}
btn.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
state.moved = false
dragStart = input.Position
startPos = btn.Position
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
end
end)
end
end)
btn.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
dragInput = input
end
end)
UIS.InputChanged:Connect(function(input)
if input == dragInput and dragging then
local delta = input.Position - dragStart
if delta.Magnitude > 8 then state.moved = true end
if state.moved then
btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
end
end)
return state
end
task.wait(5)
local gui = Instance.new("ScreenGui")
gui.Name = "TishaCleanerGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
local okParent = pcall(function() gui.Parent = (gethui and gethui()) or pg end)
if not okParent or not gui.Parent then gui.Parent = pg end
end
genv.TishaUI = gui
local function applyTheme(name)
T = THEMES[name] or THEMES.White
for i = #themed, 1, -1 do
local e = themed[i]
if e[1].Parent then
e[1][e[2]] = T[e[3]]
else
table.remove(themed, i)
end
end
for _, f in ipairs(themeHooks) do pcall(f) end
end
local ComponentBuilder = {queue = {}, seq = 0}
local WindUI = {}
do
local IMG = "rbxassetid://125702985812849"
local main = mk("Frame", {
Name = "Main",
Size = UDim2.fromOffset(470, 300),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
BorderSizePixel = 0,
Active = true,
Visible = true,
}, gui)
paint(main, "BackgroundColor3", "mainBg")
round(main, 16)
local uiScale = mk("UIScale", {}, main)
paint(stroke(main, 3), "Color", "accent")
mk("TextLabel", {
Size = UDim2.fromOffset(300, 34),
Position = UDim2.fromOffset(18, 8),
BackgroundTransparency = 1,
Text = "TISHA'S CLEANER GUI",
Font = Enum.Font.FredokaOne,
TextSize = 19,
TextColor3 = BLUE,
TextXAlignment = Enum.TextXAlignment.Left,
}, main)
local version = mk("TextLabel", {
Size = UDim2.fromOffset(70, 34),
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -52, 0, 8),
BackgroundTransparency = 1,
Text = "V:1.0",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Right,
}, main)
paint(version, "TextColor3", "sub")
local closeBtn = mk("TextButton", {
Size = UDim2.fromOffset(34, 34),
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(1, -6, 0, 6),
Text = "X",
Font = Enum.Font.GothamBold,
TextSize = 16,
TextColor3 = BLUE,
AutoButtonColor = true,
BorderSizePixel = 0,
ZIndex = 5,
}, main)
paint(closeBtn, "BackgroundColor3", "surface")
round(closeBtn, 17)
paint(stroke(closeBtn, 2.5), "Color", "accent")
local dragZone = mk("Frame", {
Size = UDim2.new(1, -60, 0, 44),
BackgroundTransparency = 1,
}, main)
local activeDragInput, dragStart, startPos = nil, nil, nil
dragZone.InputBegan:Connect(function(input)
if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not activeDragInput then
activeDragInput = input
dragStart = input.Position
startPos = main.Position
end
end)
UIS.InputChanged:Connect(function(input)
if input == activeDragInput then
local d = (input.Position - dragStart) / uiScale.Scale
main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
startPos.Y.Scale, startPos.Y.Offset + d.Y)
end
end)
UIS.InputEnded:Connect(function(input)
if input == activeDragInput then
activeDragInput = nil
end
end)
local GAP = 8
local ROW_H = 36
local TABS = {"Player", "Visuals", "Automations", "Teleport", "Scripts", "Config"}
local contentPages = {}
for _, name in ipairs(TABS) do
local page = mk("ScrollingFrame", {
Position = UDim2.fromOffset(176, 96),
Size = UDim2.new(1, -190, 1, -110),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 4,
Visible = false,
}, main)
mk("UIListLayout", {Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder}, page)
mk("UIPadding", {PaddingRight = UDim.new(0, 8)}, page)
contentPages[name] = page
end
local tabsFrame = mk("ScrollingFrame", {
Position = UDim2.fromOffset(14, 52),
Size = UDim2.fromOffset(136, 160),
BackgroundTransparency = 1,
BorderSizePixel = 0,
CanvasSize = UDim2.new(0, 0, 0, 0),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollBarThickness = 3,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, main)
mk("UIListLayout", {Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder}, tabsFrame)
mk("UIPadding", {PaddingRight = UDim.new(0, 8)}, tabsFrame)
local currentSelectedTab = "Player"
local tabButtons = {}
local searchBox
local function filterElements()
if not searchBox then return end
local query = searchBox.Text:lower()
local activePage = contentPages[currentSelectedTab]
if not activePage then return end
for _, child in ipairs(activePage:GetChildren()) do
if child:IsA("GuiObject") and child.Name == "ItemContainer" then
local textLabel = child:FindFirstChild("SearchText", true)
if textLabel and not (textLabel:IsA("TextButton") or textLabel:IsA("TextLabel") or textLabel:IsA("TextBox")) then
textLabel = textLabel:FindFirstChildWhichIsA("TextLabel", true)
end
if textLabel then
child.Visible = query == "" or textLabel.Text:lower():find(query, 1, true) ~= nil
end
end
end
end
local function selectTab(name)
currentSelectedTab = name
for n, b in pairs(tabButtons) do
local on = (n == name)
b.BackgroundColor3 = on and T.accent or T.surface
b.TextColor3 = on and WHITE or T.text
contentPages[n].Visible = on
end
filterElements()
end
themeHooks[#themeHooks + 1] = function() selectTab(currentSelectedTab) end
for i, name in ipairs(TABS) do
local b = mk("TextButton", {
Size = UDim2.new(1, 0, 0, ROW_H),
Text = name,
Font = Enum.Font.FredokaOne,
TextSize = 15,
AutoButtonColor = false,
BorderSizePixel = 0,
LayoutOrder = i,
}, tabsFrame)
round(b, 10)
outline(b)
tabButtons[name] = b
b.Activated:Connect(function() selectTab(name) end)
end
selectTab("Player")
local sep = mk("Frame", {
Position = UDim2.fromOffset(160, 52),
Size = UDim2.new(0, 3, 1, -70),
BackgroundColor3 = WHITE,
BorderSizePixel = 0,
}, main)
round(sep, 2)
paint(sep, "BackgroundColor3", "accent")
searchBox = mk("TextBox", {
Position = UDim2.fromOffset(176, 52),
Size = UDim2.new(1, -176 - 14, 0, 34),
Text = "",
PlaceholderText = "Search",
Font = Enum.Font.GothamMedium,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Left,
ClearTextOnFocus = false,
BorderSizePixel = 0,
}, main)
paint(searchBox, "BackgroundColor3", "surface")
paint(searchBox, "TextColor3", "text")
paint(searchBox, "PlaceholderColor3", "sub")
round(searchBox, 10)
mk("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, searchBox)
outline(searchBox)
searchBox:GetPropertyChangedSignal("Text"):Connect(filterElements)
local OLD = {}
function OLD.onTap(btn, fn)
local startPos = nil
local last = 0
btn.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
startPos = input.Position
end
end)
btn.Activated:Connect(function(input)
local now = tick()
if now - last < 0.2 then return end
if startPos and input and input.Position and (input.Position - startPos).Magnitude > 12 then
startPos = nil
return
end
startPos = nil
last = now
fn()
end)
end
local rowCount = 0
local function newRow(tabName, height, order)
rowCount = rowCount + 1
local row = mk("Frame", {
Name = "ItemContainer",
LayoutOrder = order or (100 + rowCount),
Size = UDim2.new(1, 0, 0, height),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, contentPages[tabName])
row:SetAttribute("Opt", OLD.rowName)
return row
end
function OLD:CreateToggle(tabName, config)
local name = config.Name or "Toggle"
OLD.rowName = name
local callback = config.Callback or function() end
local currentValue = config.CurrentValue or false
local toggleBtn = mk("TextButton", {
Name = "SearchText",
Size = UDim2.new(1, 0, 1, 0),
Font = Enum.Font.GothamBold,
TextSize = 14,
AutoButtonColor = false,
BorderSizePixel = 0,
}, newRow(tabName, ROW_H, config.Order))
round(toggleBtn, 8)
outline(toggleBtn)
local function refresh()
toggleBtn.Text = "  " .. name .. ": " .. (currentValue and "ON" or "OFF")
toggleBtn.BackgroundColor3 = currentValue and T.accent or T.surface
toggleBtn.TextColor3 = currentValue and WHITE or T.text
end
themeHooks[#themeHooks + 1] = refresh
refresh()
if currentValue then pcall(callback, true) end
OLD.onTap(toggleBtn, function()
currentValue = not currentValue
refresh()
pcall(callback, currentValue)
end)
end
function OLD:CreateButton(tabName, config)
local name = config.Name or "Button"
OLD.rowName = name
local callback = config.Callback or function() end
local btn = mk("TextButton", {
Name = "SearchText",
Size = UDim2.new(1, 0, 1, 0),
Text = "  " .. name,
Font = Enum.Font.GothamBold,
TextSize = 14,
AutoButtonColor = false,
BorderSizePixel = 0,
}, newRow(tabName, ROW_H))
paint(btn, "BackgroundColor3", "surface")
paint(btn, "TextColor3", "text")
round(btn, 8)
outline(btn)
OLD.onTap(btn, function()
pcall(callback)
end)
end
function OLD:CreateSlider(tabName, config)
local name = config.Name or "Slider"
OLD.rowName = name
local min = config.Min or 1
local max = config.Max or 50
local default = config.Default or 25
local step = config.Step or 1
local callback = config.Callback or function() end
local currentVal = default
local sliderFrame = mk("Frame", {
Name = "SearchText",
Size = UDim2.new(1, 0, 1, 0),
BorderSizePixel = 0,
}, newRow(tabName, 54))
paint(sliderFrame, "BackgroundColor3", "surface")
round(sliderFrame, 8)
outline(sliderFrame)
local label = mk("TextLabel", {
Size = UDim2.new(1, -84, 0, 22),
Position = UDim2.fromOffset(6, 4),
BackgroundTransparency = 1,
Text = "  " .. name,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
}, sliderFrame)
paint(label, "TextColor3", "text")
local box = mk("TextBox", {
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -8, 0, 5),
Size = UDim2.fromOffset(62, 22),
Font = Enum.Font.GothamBold,
TextSize = 13,
ClearTextOnFocus = true,
BorderSizePixel = 0,
}, sliderFrame)
paint(box, "BackgroundColor3", "panel")
paint(box, "TextColor3", "text")
round(box, 6)
local bar = mk("TextButton", {
Size = UDim2.new(1, -16, 0, 14),
Position = UDim2.fromOffset(8, 32),
Text = "",
AutoButtonColor = false,
BorderSizePixel = 0,
}, sliderFrame)
paint(bar, "BackgroundColor3", "panel")
round(bar, 6)
local fill = mk("Frame", {
Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
BorderSizePixel = 0,
}, bar)
paint(fill, "BackgroundColor3", "accent")
round(fill, 6)
local function formatVal(v)
if step < 1 then
return string.format("%.1f", v)
end
return tostring(math.floor(v + 0.5))
end
box.Text = formatVal(currentVal)
local function setVal(v)
currentVal = math.clamp(min + math.floor((v - min) / step + 0.5) * step, min, max)
fill.Size = UDim2.new((currentVal - min) / (max - min), 0, 1, 0)
box.Text = formatVal(currentVal)
pcall(callback, currentVal)
end
box.FocusLost:Connect(function()
local n = tonumber(box.Text)
if n then setVal(n) else box.Text = formatVal(currentVal) end
end)
local activeSliderInput = nil
bar.InputBegan:Connect(function(input)
if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not activeSliderInput then
activeSliderInput = input
end
end)
UIS.InputChanged:Connect(function(input)
if input == activeSliderInput then
local pos = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
setVal(min + pos * (max - min))
end
end)
UIS.InputEnded:Connect(function(input)
if input == activeSliderInput then
activeSliderInput = nil
end
end)
end
function OLD:CreateDropdown(tabName, config)
local name = config.Name or "Dropdown"
OLD.rowName = name
local options = config.Options or {}
local callback = config.Callback or function() end
local current = config.Default or options[1]
local HEAD, ROW = ROW_H, 30
local open = false
local wrapper = newRow(tabName, HEAD)
wrapper.ClipsDescendants = true
local head = mk("TextButton", {
Name = "SearchText",
Size = UDim2.new(1, 0, 0, HEAD),
Font = Enum.Font.GothamBold,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
AutoButtonColor = false,
BorderSizePixel = 0,
}, wrapper)
paint(head, "BackgroundColor3", "surface")
paint(head, "TextColor3", "text")
round(head, 8)
outline(head)
local arrow = mk("TextLabel", {
Size = UDim2.fromOffset(28, HEAD),
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -4, 0, 0),
BackgroundTransparency = 1,
Text = "▼",
Font = Enum.Font.GothamBold,
TextSize = 12,
}, head)
paint(arrow, "TextColor3", "sub")
local buttons = {}
local function refresh()
head.Text = name .. ": " .. tostring(current)
for opt, b in pairs(buttons) do
local on = opt == current
b.BackgroundColor3 = on and T.accent or T.panel
b.TextColor3 = on and WHITE or T.text
end
end
local function setOpen(state)
open = state
arrow.Text = open and "▲" or "▼"
local h = open and (HEAD + 4 + #options * ROW) or HEAD
TweenService:Create(wrapper, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, h)}):Play()
end
for i, opt in ipairs(options) do
local b = mk("TextButton", {
Name = "Option",
Size = UDim2.new(1, 0, 0, ROW - 4),
Position = UDim2.fromOffset(0, HEAD + 4 + (i - 1) * ROW),
Text = opt,
Font = Enum.Font.GothamBold,
TextSize = 13,
AutoButtonColor = false,
BorderSizePixel = 0,
}, wrapper)
round(b, 8)
buttons[opt] = b
OLD.onTap(b, function()
current = opt
refresh()
setOpen(false)
pcall(callback, opt)
end)
end
themeHooks[#themeHooks + 1] = refresh
refresh()
OLD.onTap(head, function() setOpen(not open) end)
end
function OLD:CreateMultiDropdown(tabName, config)
local name = config.Name or "Multi Dropdown"
OLD.rowName = name
local options = config.Options or {}
local callback = config.Callback or function() end
local selected = {}
for _, k in ipairs(config.Default or {}) do selected[k] = true end
local HEAD, ROW = ROW_H, 30
local open = false
local wrapper = newRow(tabName, HEAD)
wrapper.ClipsDescendants = true
local head = mk("TextButton", {
Name = "SearchText",
Size = UDim2.new(1, 0, 0, HEAD),
Font = Enum.Font.GothamBold,
TextSize = 14,
TextXAlignment = Enum.TextXAlignment.Center,
AutoButtonColor = false,
BorderSizePixel = 0,
}, wrapper)
paint(head, "BackgroundColor3", "surface")
paint(head, "TextColor3", "text")
round(head, 8)
outline(head)
local arrow = mk("TextLabel", {
Size = UDim2.fromOffset(28, HEAD),
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, -4, 0, 0),
BackgroundTransparency = 1,
Text = "▼",
Font = Enum.Font.GothamBold,
TextSize = 12,
}, head)
paint(arrow, "TextColor3", "sub")
local buttons = {}
local function refresh()
local n = 0
for _ in pairs(selected) do n = n + 1 end
head.Text = name .. ": " .. (n == 0 and "None" or (n .. " selected"))
for opt, b in pairs(buttons) do
local on = selected[opt] == true
b.BackgroundColor3 = on and T.accent or T.panel
b.TextColor3 = on and WHITE or T.text
end
end
local function setOpen(state)
open = state
arrow.Text = open and "▲" or "▼"
local h = open and (HEAD + 4 + #options * ROW) or HEAD
TweenService:Create(wrapper, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {Size = UDim2.new(1, 0, 0, h)}):Play()
end
for i, opt in ipairs(options) do
local b = mk("TextButton", {
Name = "Option",
Size = UDim2.new(1, 0, 0, ROW - 4),
Position = UDim2.fromOffset(0, HEAD + 4 + (i - 1) * ROW),
Text = opt,
Font = Enum.Font.GothamBold,
TextSize = 13,
AutoButtonColor = false,
BorderSizePixel = 0,
}, wrapper)
round(b, 8)
buttons[opt] = b
OLD.onTap(b, function()
if selected[opt] then selected[opt] = nil else selected[opt] = true end
refresh()
local copy = {}
for k in pairs(selected) do copy[k] = true end
pcall(callback, copy)
end)
end
themeHooks[#themeHooks + 1] = refresh
refresh()
OLD.onTap(head, function() setOpen(not open) end)
end
local footImg = mk("ImageLabel", {
Position = UDim2.fromOffset(14, 222),
Size = UDim2.fromOffset(64, 64),
Image = IMG,
ScaleType = Enum.ScaleType.Fit,
BorderSizePixel = 0,
}, main)
paint(footImg, "BackgroundColor3", "surface")
round(footImg, 8)
paint(stroke(footImg, 2.5), "Color", "accent")
local openBtn = mk("ImageButton", {
Name = "Open",
Size = UDim2.fromOffset(54, 54),
Position = UDim2.new(0, 12, 0.4, 0),
Image = IMG,
ScaleType = Enum.ScaleType.Fit,
AutoButtonColor = false,
BorderSizePixel = 0,
Active = true,
}, gui)
paint(openBtn, "BackgroundColor3", "bg")
-- cantos mais arredondados (estilo "icone de app" como o Looey), em vez do quase-quadrado de antes
local openBtnCorner = Instance.new("UICorner")
openBtnCorner.CornerRadius = UDim.new(0, 14)
openBtnCorner.Parent = openBtn
paint(stroke(openBtn, 3), "Color", "accent")
do
local activeOpenInput, moved = nil, false
local sPos, sBtn
openBtn.InputBegan:Connect(function(input)
if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not activeOpenInput then
activeOpenInput = input
moved = false
sPos = input.Position
sBtn = openBtn.Position
end
end)
genv.TishaConn2 = UIS.InputChanged:Connect(function(input)
if input == activeOpenInput then
local d = input.Position - sPos
if d.Magnitude > 8 then moved = true end
if moved then
openBtn.Position = UDim2.new(sBtn.X.Scale, sBtn.X.Offset + d.X,
sBtn.Y.Scale, sBtn.Y.Offset + d.Y)
end
end
end)
UIS.InputEnded:Connect(function(input)
if input == activeOpenInput then
if not moved then main.Visible = not main.Visible end
activeOpenInput = nil
end
end)
end
closeBtn.Activated:Connect(function()
main.Visible = false
end)
local SIZE_OPTIONS = {"Small", "Medium", "Large"}
local GUI_SCALES = {Small = 0.8, Medium = 1, Large = 1.2}
local ICON_SIZES = {Small = 40, Medium = 54, Large = 72}
OLD:CreateDropdown("Config", {
Name = "GUI Size",
Options = SIZE_OPTIONS,
Default = "Medium",
Callback = function(v) uiScale.Scale = GUI_SCALES[v] or 1 end,
})
OLD:CreateDropdown("Config", {
Name = "Icon Size",
Options = SIZE_OPTIONS,
Default = "Medium",
Callback = function(v)
local s = ICON_SIZES[v] or 54
openBtn.Size = UDim2.fromOffset(s, s)
openBtnCorner.CornerRadius = UDim.new(0, math.floor(s * 0.26))
end,
})
OLD:CreateDropdown("Config", {
Name = "Color GUI Sections",
Options = {"White", "Black"},
Default = "White",
Callback = applyTheme,
})
local function queue(kind, tabName, config)
ComponentBuilder.seq = ComponentBuilder.seq + 1
local q = ComponentBuilder.queue
q[tabName] = q[tabName] or {}
q[tabName][#q[tabName] + 1] = {kind = kind, config = config, seq = ComponentBuilder.seq}
end
function ComponentBuilder:CreateToggle(tabName, config) queue("Toggle", tabName, config) end
function ComponentBuilder:CreateButton(tabName, config) queue("Button", tabName, config) end
function ComponentBuilder:CreateSlider(tabName, config) queue("Slider", tabName, config) end
function ComponentBuilder:CreateDropdown(tabName, config) queue("Dropdown", tabName, config) end
function ComponentBuilder:CreateMultiDropdown(tabName, config) queue("MultiDropdown", tabName, config) end
-- as opcoes so sao criadas aqui no final (na ordem em que foram declaradas), como antes
function ComponentBuilder:Build()
local q = ComponentBuilder.queue
ComponentBuilder.queue = {}
for tabName, list in pairs(q) do
if contentPages[tabName] then
local pos = {}
for i, n in ipairs(ComponentBuilder.order and ComponentBuilder.order[tabName] or {}) do pos[n] = i end
table.sort(list, function(x, y)
local px, py = pos[x.config.Name] or (1000 + x.seq), pos[y.config.Name] or (1000 + y.seq)
return px < py
end)
for _, e in ipairs(list) do
pcall(OLD["Create" .. e.kind], OLD, tabName, e.config)
end
end
end
filterElements()
end
-- avisos (cartao no canto, como o antigo)
local notifs = {}
function WindUI:Notify(o)
pcall(function()
if type(o) ~= "table" then return end
local text = tostring(o.Content or o.Title or "")
if o.Title and o.Title ~= "Tisha's Cleaner GUI" and o.Content then text = tostring(o.Title) .. ": " .. tostring(o.Content) end
local idx = #notifs + 1
local yOff = -70 - (idx - 1) * 58
local OUT = UDim2.new(1, 20, 1, yOff)
local card = mk("Frame", {Size = UDim2.fromOffset(260, 50), Position = OUT, BorderSizePixel = 0, ZIndex = 10}, gui)
notifs[idx] = card
paint(card, "BackgroundColor3", "mainBg")
round(card, 12)
paint(stroke(card, 2), "Color", "accent")
paint(mk("TextLabel", {
Size = UDim2.new(1, -40, 1, 0),
Position = UDim2.fromOffset(12, 0),
BackgroundTransparency = 1,
Text = text,
Font = Enum.Font.FredokaOne,
TextSize = 13,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 11,
}, card), "TextColor3", "text")
local xb = mk("TextButton", {
Size = UDim2.fromOffset(24, 24),
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -8, 0.5, 0),
Text = "X",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = BLUE,
AutoButtonColor = true,
BorderSizePixel = 0,
ZIndex = 12,
}, card)
paint(xb, "BackgroundColor3", "surface")
round(xb, 12)
paint(stroke(xb, 1.5), "Color", "accent")
local gone = false
local function remove()
if gone then return end
gone = true
local tw = TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = OUT})
tw:Play()
tw.Completed:Connect(function()
notifs[idx] = nil
pcall(function() card:Destroy() end)
end)
end
xb.Activated:Connect(remove)
task.spawn(function()
task.wait(0.1)
TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(1, -275, 1, yOff)}):Play()
task.wait(tonumber(o.Duration) or 7)
remove()
end)
end)
end
end
local S = {
esItem = false, esTw = false, esGen = false, esPl = false, esHand = false,
noTags = false, noTagKind = {item = true, twist = true, gen = true, plr = true, tend = true, hand = true, pud = true}, size = 8
}
local camPos = ZERO
local torsoCache = {}
local itemCache = {}
local genCompleteTimes = {}
local genProg = {}
local function inWorld(i)
return i.Parent ~= nil and i:IsDescendantOf(workspace)
end
local function partOf(x)
if x:IsA("BasePart") then return x end
if x:IsA("Model") then
local hrp = x:FindFirstChild("HumanoidRootPart")
if hrp then return hrp end
return x.PrimaryPart or x:FindFirstChildWhichIsA("BasePart", true)
end
return x:FindFirstChildWhichIsA("BasePart", true)
end
local function torsoOf(x)
local t = torsoCache[x]
if t and t.Parent then return t end
t = x:FindFirstChild("UpperTorso") or x:FindFirstChild("Torso")
or x:FindFirstChild("HumanoidRootPart") or partOf(x)
torsoCache[x] = t
return t
end
S.headCache = setmetatable({}, {__mode = "k"})
local function headOf(x)
local h = S.headCache[x]
if h and h.Parent then return h end
h = x:FindFirstChild("Head")
if not (h and h:IsA("BasePart")) then h = torsoOf(x) end
S.headCache[x] = h
return h
end
local HEAD_UP = Vector3.new(0, 0, 0)
local function plateOf(g)
local valve = g:FindFirstChild("Valve", true)
if valve then
if valve:IsA("BasePart") then return valve end
local bp = valve:FindFirstChildWhichIsA("BasePart", true)
if bp then return bp end
end
local p = g:FindFirstChild("Top_Diamond_Plate", true)
if p and not p:IsA("BasePart") then
p = p:FindFirstChildWhichIsA("BasePart", true)
end
return p or partOf(g)
end
S.plateCache = setmetatable({}, {__mode = "k"})
local function topPlateOf(g)
local cached = S.plateCache[g]
if cached and cached.Parent then return cached end
local res
local plate = g:FindFirstChild("Top_Diamond_Plate", true)
if plate then
if plate:IsA("BasePart") then res = plate
else res = plate:FindFirstChildWhichIsA("BasePart", true) end
end
res = res or plateOf(g)
S.plateCache[g] = res
return res
end
S.monAlias = {lethalanchorsoundtwisted = "DiodaMonster"}
-- percorre os descendentes em pedacos de 400 (cede o frame), em vez de travar tudo de uma vez
function S.eachDesc(root, fn)
local n = 0
for _, d in ipairs(root:GetDescendants()) do
fn(d)
n = n + 1
if n % 400 == 0 then task.wait() end
end
end
function S.monKey(m)
local n = tostring(m.Name)
return S.monAlias[n:lower()] or n
end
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
for _, d in ipairs(r:GetDescendants()) do
if d:IsA("Folder") or d:IsA("Model") then
local dn = d.Name
if dn == "Generators" then for _, x in ipairs(d:GetChildren()) do gen[#gen + 1] = x end
elseif dn == "Items" then for _, x in ipairs(d:GetChildren()) do item[#item + 1] = x end
elseif dn == "Monsters" then for _, x in ipairs(d:GetChildren()) do mon[#mon + 1] = x end end
end
end
snap.deepUsed = (#gen + #item + #mon) > 0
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
workspace.DescendantAdded:Connect(hazScan)
S.eachDesc(workspace, hazScan)
end
local reg = {item = {}, twist = {}, gen = {}, plr = {}, hand = {}, pil = {}}
local seen = {}
local sizeCache = {}
local function getSize(sz, lines)
local key = sz * 100 + lines
local c = sizeCache[key]
if not c then
c = UDim2.new(0, 400, 0, math.ceil(sz * 1.25) * lines)
sizeCache[key] = c
end
return c
end
local function newGui(part, off)
local g = Instance.new("BillboardGui")
g.Name = "PlaggESP"
g.AlwaysOnTop = true
g.StudsOffset = off
g.Adornee = part
g.Parent = part
local t = Instance.new("TextLabel")
t.Name = "T"
t.Size = UDim2.new(1, 0, 1, 0)
t.BackgroundTransparency = 1
t.TextScaled = false
t.TextWrapped = false
t.FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold)
t.TextStrokeColor3 = BLACK
t.TextStrokeTransparency = 0
t.Parent = g
return g, t
end
local function put(kind, target, part, txt, color, stroke, outline, fill, fillT, noHl, offOverride)
local bag = reg[kind]
local r = bag[target]
if not r then
r = {}
bag[target] = r
end
seen[r] = true
r.t = tick()
local tagOn = not (S.noTags and not S.noTagKind[kind])
if tagOn then
local off = offOverride or ((kind == "plr" or kind == "twist") and ZERO or TAG_UP)
if not r.gui or not r.gui.Parent or r.part ~= part then
if r.gui then r.gui:Destroy() end
r.gui, r.lbl = newGui(part, off)
r.part = part
end
if r.gui.StudsOffset ~= off then r.gui.StudsOffset = off end
local lines = txt:find("\n", 1, true) and 2 or 1
local sz = getSize(S.size, lines)
if r.gui.Size ~= sz then r.gui.Size = sz end
if r.lbl.Text ~= txt then r.lbl.Text = txt end
if r.lbl.TextSize ~= S.size then r.lbl.TextSize = S.size end
local sc = stroke or BLACK
if r.lbl.TextStrokeColor3 ~= sc then r.lbl.TextStrokeColor3 = sc end
if r.lbl.TextColor3 ~= color then r.lbl.TextColor3 = color end
elseif r.gui then
r.gui:Destroy()
r.gui, r.lbl, r.part = nil, nil, nil
end
if not noHl then
local hasHl = r.hl and r.hl.Parent
if not hasHl and (S.hlN or 0) >= 95 then
-- limite de highlights: usa SelectionBox no lugar
if r.hl then r.hl:Destroy() r.hl = nil end
if not r.sb or not r.sb.Parent then
local b = Instance.new("SelectionBox")
b.Name = "TishaSB"
b.LineThickness = 0.06
b.SurfaceTransparency = 1
b.Adornee = target
b.Parent = pg
r.sb = b
end
local oc = outline or color
if r.sb.Color3 ~= oc then r.sb.Color3 = oc end
else
if r.sb then r.sb:Destroy() r.sb = nil end
S.hlN = (S.hlN or 0) + 1
if not r.hl or not r.hl.Parent then
local h = Instance.new("Highlight")
h.Name = "PlaggHL"
h.OutlineTransparency = 0
h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
h.Parent = target
r.hl = h
end
local oc = outline or color
local fc = fill or color
local ft = fillT or 1
if r.hl.OutlineColor ~= oc then r.hl.OutlineColor = oc end
if r.hl.FillColor ~= fc then r.hl.FillColor = fc end
if r.hl.FillTransparency ~= ft then r.hl.FillTransparency = ft end
end
elseif r.hl or r.sb then
if r.hl then r.hl:Destroy() r.hl = nil end
if r.sb then r.sb:Destroy() r.sb = nil end
end
end
local function sweep(force)
for _, bag in pairs(reg) do
for target, r in pairs(bag) do
if force or not target.Parent or (not seen[r] and tick() - (r.t or 0) > 0.35) then
if r.gui then pcall(function() r.gui:Destroy() end) end
if r.hl then pcall(function() r.hl:Destroy() end) end
if r.sb then pcall(function() r.sb:Destroy() end) end
bag[target] = nil
end
end
end
seen = {}
S.hlN = 0
end
local function footprint(inst, part)
local ok, size = pcall(function()
if inst:IsA("Model") then return inst:GetExtentsSize() end
return part.Size
end)
if not ok or not size then size = part.Size end
return math.max(math.max(size.X, size.Z) / 2, 2)
end
local function nearestN(set, n, overlap)
local list = {}
for inst in pairs(set) do
if inWorld(inst) then
local part = partOf(inst)
if part then list[#list + 1] = {inst, part, (part.Position - camPos).Magnitude} end
else
set[inst] = nil
end
end
local cap = overlap and 120 or 400
if #list > cap then
table.sort(list, function(a, b) return a[3] < b[3] end)
for i = #list, cap + 1, -1 do list[i] = nil end
end
if overlap then
local top = {}
for _, e in ipairs(list) do
local hidden = false
local a = e[1].Parent
local depth = 0
while a and a ~= workspace and depth < 12 do
if set[a] then hidden = true break end
a = a.Parent
depth = depth + 1
end
if not hidden then
e[4] = footprint(e[1], e[2])
top[#top + 1] = e
end
end
S.prevNear = S.prevNear or {}
local prev = S.prevNear[set] or {}
table.sort(top, function(a, b)
local pa, pb = prev[a[1]] == true, prev[b[1]] == true
if pa ~= pb then return pa end
return a[3] < b[3]
end)
local out = {}
for _, e in ipairs(top) do
local dup = false
local ep = e[2].Position
for _, k in ipairs(out) do
local kp = k[2].Position
local dx, dz = ep.X - kp.X, ep.Z - kp.Z
local reach = e[4] + k[4]
if dx * dx + dz * dz <= reach * reach then
dup = true
break
end
end
if not dup then
out[#out + 1] = e
if #out >= n then break end
end
end
local np = {}
for _, e in ipairs(out) do np[e[1]] = true end
S.prevNear[set] = np
return out
end
if #list <= n then return list end
table.sort(list, function(a, b) return a[3] < b[3] end)
for i = n + 1, #list do list[i] = nil end
return list
end
local function itemLabel(it)
local pp = it:FindFirstChildWhichIsA("ProximityPrompt", true)
local t = pp and pp.ObjectText
if type(t) == "string" and t ~= "" then
-- texto generico (ex.: "Pick-up", traduzido pelo Roblox como "Pegar"): usa o nome do objeto
local g = t:lower():gsub("[^%a]", "")
local generic = {pickup = true, pegar = true, coletar = true, collect = true, take = true, grab = true,
interact = true, interagir = true, usar = true, use = true, pick = true}
if not generic[g] then return t end
end
return (tostring(it.Name):gsub("(%l)(%u)", "%1 %2"))
end
-- Paleta nova dos itens: uma cor neon por categoria (comida = lima, skillcheck = laranja,
-- extração/utilidade = violeta eletrico, furtividade = ciano, cura = rosa choque)
local NEON_LIME = Color3.fromRGB(173, 255, 47)
local NEON_ORANGE = Color3.fromRGB(255, 140, 0)
local NEON_VIOLET = Color3.fromRGB(155, 0, 255)
local NEON_CYAN = Color3.fromRGB(0, 229, 255)
local NEON_YELLOW = Color3.fromRGB(255, 230, 0)
local NEON_PINK = Color3.fromRGB(255, 20, 147)
local NEON_CORAL = Color3.fromRGB(255, 111, 97)
local ITEM_STYLES = {
{"jawbreaker", NEON_LIME, WHITE},
{"proteinbar", NEON_LIME, WHITE},
{"skillcheck", NEON_ORANGE, WHITE},
{"extraction", NEON_VIOLET, WHITE},
{"stealth", NEON_CYAN, WHITE},
{"speedcandy", NEON_YELLOW, WHITE},
{"jumper", NEON_VIOLET, WHITE},
{"instruction", NEON_VIOLET, WHITE},
{"bandage", NEON_PINK, WHITE},
{"healthkit", NEON_PINK, WHITE},
{"chocolate", NEON_LIME, WHITE},
{"candy", NEON_LIME, WHITE},
{"pop", NEON_LIME, WHITE},
{"gumball", NEON_LIME, WHITE},
{"horn", NEON_YELLOW, WHITE},
{"tape", NEON_LIME, WHITE},
{"ornament", NEON_LIME, WHITE, "gr"},
{"christmascookie", NEON_LIME, WHITE, "gr"},
{"basket", NEON_CORAL, WHITE, "pastel"},
{"stopwatch", NEON_ORANGE, WHITE},
{"bonbon", NEON_VIOLET, WHITE},
{"valve", NEON_VIOLET, WHITE},
{"smokebomb", NEON_VIOLET, WHITE},
{"dandyeasteregg", NEON_LIME, WHITE},
{"ejectbutton", Color3.fromRGB(255, 196, 0), WHITE},
}
local function itemStyle(name)
local n = tostring(name):lower()
for _, st in ipairs(ITEM_STYLES) do
if n:find(st[1], 1, true) then return st[2], st[3], st[4] end
end
return WHITE, WHITE
end
local function shortName(b)
if b == "RazzleDazzle" then return "R&D" end
return b
end
local function researchOf(raw)
raw = tostring(raw)
if API then
local ok, pct = pcall(API.GetTwistedResearchFromPlayer, raw, me)
if ok and type(pct) == "number" then return pct end
end
local pd = ReplicatedStorage:FindFirstChild("PlayerData")
local mine = pd and pd:FindFirstChild(tostring(me.UserId))
local rs = mine and mine:FindFirstChild("Research")
if not rs then return nil end
local base = raw:gsub("Monster", "")
local e = rs:FindFirstChild(base .. "Monster") or rs:FindFirstChild(raw) or rs:FindFirstChild(base)
if not e then
local want = (base .. "monster"):lower()
for _, c in ipairs(rs:GetChildren()) do
local cn = c.Name:lower()
if cn == want or cn == base:lower() then e = c break end
end
end
if not e then return 0 end
local v = e
if not e:IsA("ValueBase") then
v = e:FindFirstChild("Value") or e:FindFirstChildWhichIsA("ValueBase", true)
end
if v and v:IsA("ValueBase") then
local x = v.Value
if type(x) == "number" then return math.floor(x * 100 + 0.5) / 100 end
if type(x) == "string" then return tonumber(x) end
end
return nil
end
local function capTwisted(it)
local pr = it:FindFirstChild("Prompt", true)
local m = pr and pr:FindFirstChild("Monster", true)
local v = m
if m and not m:IsA("ValueBase") then v = m:FindFirstChild("Value", true) end
if v and v:IsA("ValueBase") then
local x = v.Value
if typeof(x) == "Instance" then x = x.Name end
if x ~= nil and tostring(x) ~= "" then
local raw = tostring(x)
local base = raw:gsub("Monster", "")
local txt = shortName(base)
local pct = researchOf(raw)
if pct then txt = txt .. " | " .. math.floor(pct + 0.5) .. "%" end
return txt, base
end
end
end
local function itemData(it)
local now = tick()
local c = itemCache[it]
if not c then
local n = it.Name:lower()
c = {t = -100}
if n:find("capsule", 1, true) and n:find("fake", 1, true) then
c.fake = true
c.label = "Fake Capsule"
c.color = RED
c.stroke = WHITE
elseif n:find("capsule", 1, true) then
c.cap = true
c.label = "Research Capsule"
elseif n:find("pumpkin", 1, true) then
c.pump = true
c.kind = "pumpkin"
c.label = "Pumpkin"
end
c.pillow = (n:gsub("[^%a]", "")):find("starpillow", 1, true) ~= nil
itemCache[it] = c
end
if not c.part or not c.part.Parent then c.part = partOf(it) end
if not c.cap and not c.pump and not c.fake and not it.Name:lower():find("fake", 1, true) and now - (c.t3 or -100) >= 1 then
c.t3 = now
if capTwisted(it) then
c.cap = true
c.label = "Research Capsule"
end
end
if now - c.t >= 3 then
c.t = now
if not c.cap and not c.pump and not c.fake then
c.label = itemLabel(it)
c.color, c.stroke, c.anim = itemStyle(it.Name)
end
end
if c.cap and now - (c.t2 or -100) >= 1 then
c.t2 = now
local tw, base = capTwisted(it)
c.twBase = base
local rn = base and S.rarityName and S.rarityName(base)
local l1 = rn and ("Research Capsule | " .. rn) or "Research Capsule"
c.label = tw and (l1 .. "\n" .. tw) or l1
end
return c, c.label
end
local RARITY = {}
for rarity, list in pairs({
common = {"Boxten", "Brusha", "Cosmo", "Looey", "Poppy", "Shrimpo", "Tisha", "Yatta"},
uncommon = {"Brightney", "Connie", "Finn", "RazzleDazzle", "Razzle", "Dazzle", "Rodger", "Teagan", "Toodles"},
rare = {"Blot", "Flutter", "Gigi", "Glisten", "Goob", "Scraps", "Squirm", "Waxwell"},
main = {"Astro", "Pebble", "Shelly", "Sprout", "Vee"},
lethal = {"Dandy", "Dyle", "Dessa", "Dioda"},
}) do
for _, n in ipairs(list) do RARITY[n:lower()] = rarity end
end
function S.rarityName(base)
local r = RARITY[tostring(base):lower()]
return r and (r:sub(1, 1):upper() .. r:sub(2)) or nil
end
-- Cada raridade de capsula com cor própria (antes "common" e "uncommon" usavam a mesma cor por engano)
local RARE_BLUE = Color3.fromRGB(0, 200, 255)
local COMMON_GREEN = Color3.fromRGB(80, 255, 120)
local UNCOMMON_GOLD = Color3.fromRGB(255, 221, 51)
local DEFAULT_RARITY_COLOR = Color3.fromRGB(255, 150, 0)
local function capColor(base)
local r = RARITY[tostring(base):lower()]
if r == "common" then return COMMON_GREEN end
if r == "uncommon" then return UNCOMMON_GOLD end
if r == "rare" then return RARE_BLUE end
if r == "main" then return Color3.fromHSV((tick() * 0.5) % 1, 1, 1) end
if r == "lethal" then
local pulse = (math.sin(tick() * 4) + 1) / 2
return Color3.fromRGB(255, 20 + pulse * 40, 40)
end
return DEFAULT_RARITY_COLOR
end
local function pumpColor()
local t = (math.sin(tick() * 3) + 1) / 2
return Color3.fromHSV(0.11 - t * 0.05, 1, 1)
end
local S_nofog = false
local S_fb = false
local S_fb2 = false
local S_day = false
local function keeper()
local store = setmetatable({}, {__mode = "k"})
local function set(i, p, v)
local t = store[i]
if not t then t = {} store[i] = t end
if t[p] == nil then t[p] = i[p] end
if i[p] ~= v then i[p] = v end
end
local function undo()
for i, t in pairs(store) do
for p, v in pairs(t) do
pcall(function() i[p] = v end)
end
end
store = setmetatable({}, {__mode = "k"})
end
return set, undo
end
local fogSet, fogUndo = keeper()
local brSet, brUndo = keeper()
local dtSet, dtUndo = keeper()
local atmosAt = 0
local ccAt = 0
local function worldLighting()
if S_day then
dtSet(Lighting, "ClockTime", 14)
end
if S_nofog then
local now = tick()
if now - atmosAt > 2 then
atmosAt = now
for _, a in ipairs(Lighting:GetChildren()) do
if a:IsA("Atmosphere") then
fogSet(a, "Density", 0)
fogSet(a, "Offset", 0)
fogSet(a, "Haze", 0)
fogSet(a, "Glare", 0)
end
end
end
fogSet(Lighting, "FogEnd", 1e9)
fogSet(Lighting, "FogStart", 1e9)
end
if S_fb or S_fb2 then
local full = S_fb
brSet(Lighting, "Brightness", full and 2 or 1)
if full then brSet(Lighting, "ClockTime", 14) end
brSet(Lighting, "GlobalShadows", false)
local amb = full and WHITE or Color3.fromRGB(150, 150, 150)
brSet(Lighting, "Ambient", amb)
brSet(Lighting, "OutdoorAmbient", amb)
brSet(Lighting, "ExposureCompensation", 0)
local now = tick()
if now - ccAt > 0.5 then
ccAt = now
for _, parent in ipairs({Lighting, workspace.CurrentCamera}) do
if parent then
for _, e in ipairs(parent:GetChildren()) do
if e:IsA("ColorCorrectionEffect") then
brSet(e, "Brightness", 0)
brSet(e, "TintColor", WHITE)
end
end
end
end
end
end
end
S.twLbl = setmetatable({}, {__mode = "k"})
-- Paleta nova de cores do ESP (neon, cada categoria com uma cor própria em vez do esquema antigo de HSV genérico)
S.TW_RED = Color3.fromRGB(255, 23, 68)      -- Twisteds: vermelho-magenta neon (perigo)
S.C_TEND = Color3.fromRGB(124, 252, 0)      -- Sprout Tendril: verde toxico
S.C_HAND = Color3.fromRGB(191, 0, 255)      -- Blot's Hand: roxo neon
S.PIL_LIGHT = Color3.fromRGB(255, 221, 89)  -- StarPillow: dourado claro (tema "estrela")
S.PIL_DARK = Color3.fromRGB(255, 140, 0)    -- StarPillow: laranja/dourado escuro
S.C_PUD = Color3.fromRGB(168, 0, 230)       -- Ichor Puddles: roxo venenoso
S.GEN_GRAY = Color3.fromRGB(255, 196, 0)    -- Geradores: dourado/âmbar eletrico (em vez de cinza)
RS.RenderStepped:Connect(function(dt)
local any = S.esTw or S.esGen or S.esPl or S.esHand or S.esItem or S.esPil
S.acc = (S.acc or 0) + dt
if not any and S.espWas then
S.espWas = false
sweep(true)
end
if any and S.acc >= 0.12 then
S.acc = 0
S.espWas = true
-- ESP Twisteds
if S.esTw then
for _, m in ipairs(snap.mon) do
local part = headOf(m)
if part then
local lbl = S.twLbl[m]
if not lbl then
lbl = "Twisted " .. shortName((S.monKey(m):gsub("Monster", "")))
S.twLbl[m] = lbl
end
put("twist", m, part, lbl, S.TW_RED, WHITE, S.TW_RED, S.TW_RED, 0.5, nil, HEAD_UP) end
end
end
-- ESP Generators
if S.esGen then
local nowTick = tick()
for _, g in ipairs(snap.gen) do
local st = g:FindFirstChild("Stats")
local completed = st and st:FindFirstChild("Completed") and st.Completed.Value == true
if completed then
if not genCompleteTimes[g] then
genCompleteTimes[g] = nowTick + 1
end
else
genCompleteTimes[g] = nil
end
if not completed or (genCompleteTimes[g] and nowTick < genCompleteTimes[g]) then
local part = topPlateOf(g)
if part then
local curAmt, reqAmt = 0, 0
if st then
local cVal = st:FindFirstChild("CurrentAmount")
local rVal = st:FindFirstChild("RequiredAmount")
if cVal and rVal then
curAmt, reqAmt = math.floor(cVal.Value or 0), math.floor(rVal.Value or 0)
end
end
local pr = genProg[g]
if not pr then
pr = {v = curAmt, t = -100}
genProg[g] = pr
end
if pr.v ~= curAmt then
pr.v = curAmt
pr.t = nowTick
end
local txt
if nowTick - pr.t < 1.5 then
txt = "Generator (" .. curAmt .. "/" .. reqAmt .. ")\nbeing completed"
else
txt = "Generator\n(" .. curAmt .. "/" .. reqAmt .. ")"
end
put("gen", g, part, txt, WHITE, S.GEN_GRAY, S.GEN_GRAY, WHITE, 0.5, false)
end
end
end
end
-- ESP Players
if S.esPl then
for _, p in ipairs(Players:GetPlayers()) do
local c = p ~= me and p.Character
if c then
local hum = c:FindFirstChildOfClass("Humanoid")
local part = headOf(c)
if hum and part and hum.Health > 0 then put("plr", c, part, p.Name, Color3.fromRGB(0, 255, 163), BLACK, WHITE, nil, nil, nil, HEAD_UP) end
end
end
end
-- Blot Hands ESP
if S.esHand then
local cam = workspace.CurrentCamera
if cam then camPos = cam.CFrame.Position end
for _, e in ipairs(nearestN(haz.hand, 20)) do
put("hand", e[1], e[2], "Blot's Hand", S.C_HAND, WHITE, S.C_HAND, S.C_HAND, 0.5, false)
end
end
-- ESP Items
if S.esItem then
local pc = pumpColor()
for _, it in ipairs(snap.item) do
local c, label = itemData(it)
local bl = S.itemBL
local blocked = c.pillow or (bl and (bl[it.Name] or (c.cap and bl.ResearchCapsule) or (c.fake and bl.FakeCapsule) or (c.pump and bl.Pumpkins)))
if c.part and not blocked then
local color, stroke, hl = c.color or WHITE, c.stroke or WHITE, nil
if c.cap then
color, stroke, hl = capColor(c.twBase), WHITE, GREEN
if tostring(c.twBase or ""):lower() == "bobette" then color = WHITE end
elseif c.kind == "pumpkin" then
color = pc
elseif c.anim == "pastel" then
color = NEON_CORAL
stroke = WHITE
elseif c.anim == "gr" then
-- pisca entre lima e dourado
local t = (math.sin(tick() * 3) + 1) / 2
color = NEON_LIME:Lerp(UNCOMMON_GOLD, t)
end
hl = hl or color
put("item", it, c.part, label, color, stroke, hl, hl, 1, false)
local r = reg.item[it]
if r then
r.anim = (c.kind == "pumpkin") and "pumpkin" or nil
end
if r and c.cap and tostring(c.twBase or ""):lower() == "bobette" then
local t = tick()
local top = Color3.fromHSV((t * 0.5) % 1, 1, 1)
local blink = Color3.fromRGB(255, 0, 0):Lerp(Color3.fromRGB(0, 255, 0), (math.sin(t * 6) + 1) / 2)
if r.lbl then
local gd = r.lbl:FindFirstChild("TishaBob")
if not gd then
gd = Instance.new("UIGradient")
gd.Name = "TishaBob"
gd.Rotation = 90
gd.Parent = r.lbl
end
gd.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, top),
ColorSequenceKeypoint.new(0.48, top),
ColorSequenceKeypoint.new(0.52, blink),
ColorSequenceKeypoint.new(1, blink),
})
end
if r.hl then
r.hl.OutlineColor = WHITE
r.hl.FillColor = (math.sin(t * 3) > 0) and top or blink
r.hl.FillTransparency = 0.5
end
end
end
end
end
-- ESP StarPillows: StarPillow = azul claro; StarPillowLocal = azul escuro ("Dark StarPillow"); texto e bordas brancas
if S.esPil and S.pilL then
for inst, nm in pairs(S.pilL) do
if inst.Parent then
local pp = partOf(inst)
if pp then
if nm == "StarPillowLocal" then
put("pil", inst, pp, "Dark StarPillow", S.PIL_DARK, WHITE, S.PIL_DARK, S.PIL_DARK, 0.5, false)
else
put("pil", inst, pp, "StarPillow", S.PIL_LIGHT, WHITE, S.PIL_LIGHT, S.PIL_LIGHT, 0.5, false)
end
end
else
S.pilL[inst] = nil
end
end
end
sweep()
end
if S_nofog or S_fb or S_fb2 or S_day then
worldLighting()
end
end)
local noclipEnabled = false
local noclipOrig = setmetatable({}, {__mode = "k"})
local noclipCleaned = setmetatable({}, {__mode = "k"})
local function cleanPart(part)
if noclipCleaned[part] or not getconnections then return end
noclipCleaned[part] = true
local signals = {
part:GetPropertyChangedSignal("CanQuery"),
part:GetPropertyChangedSignal("CanCollide"),
part:GetPropertyChangedSignal("CanTouch"),
part.Changed,
}
for _, sig in ipairs(signals) do
pcall(function()
for _, conn in ipairs(getconnections(sig)) do conn:Disconnect() end
end)
end
end
local ncParts, ncChar, ncAt = {}, nil, -100
local function hookNoclipPart(part)
pcall(function()
if noclipOrig[part] == nil then
noclipOrig[part] = part.CanCollide
pcall(cleanPart, part)
ComponentBuilder.ncHooked = ComponentBuilder.ncHooked or setmetatable({}, {__mode = "k"})
if not ComponentBuilder.ncHooked[part] then
ComponentBuilder.ncHooked[part] = true
part:GetPropertyChangedSignal("CanCollide"):Connect(function()
if noclipEnabled and part.CanCollide then part.CanCollide = false end
end)
end
end
end)
end
-- a lista de partes e remontada 1x por segundo (antes varria o personagem inteiro 3x por frame)
local function noclipStep()
local character = me.Character
if not character then return end
local now = tick()
if ncChar ~= character or now - ncAt > 1 then
ncChar, ncAt = character, now
ncParts = {}
for _, part in ipairs(character:GetDescendants()) do
if part:IsA("BasePart") then
ncParts[#ncParts + 1] = part
hookNoclipPart(part)
end
end
end
for i = 1, #ncParts do
local part = ncParts[i]
if part.CanCollide then part.CanCollide = false end
end
end
local function stopNoclip()
for part, was in pairs(noclipOrig) do
pcall(function()
if part.Parent then part.CanCollide = was end
end)
end
noclipOrig = setmetatable({}, {__mode = "k"})
end
local function updateNoclip()
if not noclipEnabled then stopNoclip() end
end
local function setNoclip(state)
noclipEnabled = state
updateNoclip()
end
do
genv.TishaNoclipGen = (genv.TishaNoclipGen or 0) + 1
local myGen = genv.TishaNoclipGen
for _, sig in ipairs({RS.Stepped, RS.Heartbeat, RS.RenderStepped}) do
local conn
conn = sig:Connect(function()
if genv.TishaNoclipGen ~= myGen then
conn:Disconnect()
if noclipEnabled then
noclipEnabled = false
stopNoclip()
end
return
end
if noclipEnabled then pcall(noclipStep) end
end)
end
end
me.CharacterAdded:Connect(function(char)
noclipOrig = setmetatable({}, {__mode = "k"})
noclipCleaned = setmetatable({}, {__mode = "k"})
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Noclip",
CurrentValue = false,
Callback = function(Value)
setNoclip(Value)
end,
})
local flyActive = false
local flySpeed = 25
local gravityOriginal = workspace.Gravity
if gravityOriginal < 1 then gravityOriginal = 196.2 end
local function setFly(state)
flyActive = state
if state then
if workspace.Gravity > 0 then gravityOriginal = workspace.Gravity end
workspace.Gravity = 0
else
workspace.Gravity = gravityOriginal
end
end
local tpwActive = false
local tpwSpeed = 2
local tpwExtOn = false
local tpwExtSpeed = 2
local tpwExtAt, tpwExtNow = 0, false
RS.Heartbeat:Connect(function(dt)
if not (flyActive or tpwActive or tpwExtOn) then return end
local character = me.Character
local hrp = character and character:FindFirstChild("HumanoidRootPart")
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not (hrp and humanoid) then return end
if flyActive then
if workspace.Gravity ~= 0 then workspace.Gravity = 0 end
local cam = workspace.CurrentCamera
local look = cam.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z).Unit
local right = Vector3.new(-flat.Z, 0, flat.X)
local dir = humanoid.MoveDirection
local mv = ZERO
if dir.Magnitude > 0.01 then
mv = look * dir:Dot(flat) + cam.CFrame.RightVector * dir:Dot(right)
else
local f = (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
local r = (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
local u = (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 1 or 0)
mv = look * f + cam.CFrame.RightVector * r + Vector3.new(0, u, 0)
end
hrp.AssemblyLinearVelocity = ZERO
if mv.Magnitude > 0.01 and flySpeed > 0 then
hrp.CFrame = hrp.CFrame + mv.Unit * (flySpeed * dt)
end
end
local dir = humanoid.MoveDirection
local spd = tpwActive and tpwSpeed or 0
if tpwExtOn then
local nowT = tick()
if nowT - tpwExtAt > 0.15 then
tpwExtAt = nowT
tpwExtNow = (S.farm and S.farm.extracting and S.farm.extracting()) == true
end
if tpwExtNow then spd = tpwExtSpeed end
end
if spd > 0 and dir.Magnitude > 0.01 then
hrp.CFrame = hrp.CFrame + dir * (spd * 10 * dt)
end
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Fly",
CurrentValue = false,
Callback = setFly,
})
ComponentBuilder:CreateSlider("Player", {
Name = "Fly Speed",
Min = 1,
Max = 35,
Default = 25,
Callback = function(Value) flySpeed = Value end,
})
local speedActive = false
local walkSpeedValue = 25
local altSpeedOn = false
local altT0 = 0
local altSprintSet = false
-- speedGame = ultimo valor que o JOGO escreveu (qualquer valor diferente do que o script colocou); e o que volta ao desligar
local speedGame, speedWrote = nil, nil
RS.Heartbeat:Connect(function()
if not speedActive or altSpeedOn then return end
local character = me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not humanoid then return end
local ws = humanoid.WalkSpeed
if ws ~= speedWrote then speedGame = ws end
if ws ~= walkSpeedValue then humanoid.WalkSpeed = walkSpeedValue end
speedWrote = walkSpeedValue
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Speed",
CurrentValue = false,
Callback = function(Value)
speedActive = Value
local character = me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if Value then
speedGame, speedWrote = nil, nil
elseif humanoid and speedGame and humanoid.WalkSpeed == speedWrote then
-- devolve a velocidade do jogo (nunca um 16 fixo)
humanoid.WalkSpeed = speedGame
end
speedWrote = nil
end,
})
ComponentBuilder:CreateSlider("Player", {
Name = "Speed Value",
Min = 1,
Max = 75,
Default = 25,
Callback = function(Value)
walkSpeedValue = Value
end,
})
-- Alt Speed: 35 por 0.5s, velocidade do jogo por 0.25s, repete.
-- O jogo continua mandando na velocidade: o script so acompanha o que o JOGO escreveu por ultimo
-- (qualquer valor diferente do que o proprio script colocou) e devolve exatamente isso depois do boost.
-- Se o jogo te parou (velocidade 0: extraindo, Squirm...) o script nao aplica o boost.
local ALT_SPEED = 35
local altGame, altWrote = nil, nil
RS.Heartbeat:Connect(function()
if not altSpeedOn then return end
local character = me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not humanoid then return end
local ws = humanoid.WalkSpeed
if ws ~= altWrote then altGame = ws end
local boost = (tick() - altT0) % 1 < 0.5
if boost and altGame and altGame > 0 then
if ws ~= ALT_SPEED then humanoid.WalkSpeed = ALT_SPEED end
altWrote = ALT_SPEED
elseif altGame then
if ws ~= altGame then humanoid.WalkSpeed = altGame end
altWrote = altGame
boost = false
end
-- anima como se estivesse correndo, sem avisar o servidor (nao gasta stamina)
local stt = character:FindFirstChild("Stats")
local spr = stt and stt:FindFirstChild("Sprinting")
if spr then
if boost then
if spr.Value ~= true then spr.Value = true altSprintSet = true end
elseif altSprintSet then
spr.Value = false
altSprintSet = false
end
end
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Alt Speed",
CurrentValue = false,
Callback = function(Value)
altSpeedOn = Value
altT0 = tick()
if not Value then
local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
if hum and altGame and hum.WalkSpeed == ALT_SPEED then hum.WalkSpeed = altGame end
end
altGame, altWrote = nil, nil
if not Value then
local character = me.Character
if altSprintSet then
local stt = character and character:FindFirstChild("Stats")
local spr = stt and stt:FindFirstChild("Sprinting")
if spr then spr.Value = false end
altSprintSet = false
end
end
end,
})
-- Infinite Sprint: igual o truque do Alt Speed (Stats.Sprinting = true so no client,
-- nunca manda SprintEvent:FireServer pro servidor), mas continuo, sem pulsar.
local SPRINT_SPEED = 35
local sprintOn = false
local sprintSet = false
local sprintGame, sprintWrote = nil, nil
RS.Heartbeat:Connect(function()
if not sprintOn then return end
local character = me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not humanoid then return end
local ws = humanoid.WalkSpeed
if ws ~= sprintWrote then sprintGame = ws end
if sprintGame and sprintGame > 0 then
if ws ~= SPRINT_SPEED then humanoid.WalkSpeed = SPRINT_SPEED end
sprintWrote = SPRINT_SPEED
local stt = character:FindFirstChild("Stats")
local spr = stt and stt:FindFirstChild("Sprinting")
if spr and spr.Value ~= true then
spr.Value = true
sprintSet = true
end
end
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Infinite Sprint",
CurrentValue = false,
Callback = function(Value)
sprintOn = Value
local character = me.Character
local humanoid = character and character:FindFirstChildOfClass("Humanoid")
if not Value then
if humanoid and sprintGame and humanoid.WalkSpeed == sprintWrote then
humanoid.WalkSpeed = sprintGame
end
if sprintSet then
local stt = character and character:FindFirstChild("Stats")
local spr = stt and stt:FindFirstChild("Sprinting")
if spr then spr.Value = false end
sprintSet = false
end
end
sprintGame, sprintWrote = nil, nil
end,
})
ComponentBuilder:CreateSlider("Player", {
Name = "Infinite Sprint Speed",
Min = 1,
Max = 75,
Default = 35,
Callback = function(Value)
SPRINT_SPEED = Value
end,
})
ComponentBuilder:CreateToggle("Player", {
Name = "TP Walk",
CurrentValue = false,
Callback = function(v) tpwActive = v end,
})
ComponentBuilder:CreateToggle("Player", {
Name = "TP Walk Only On Extract",
CurrentValue = false,
Callback = function(v) tpwExtOn = v tpwExtNow = false end,
})
ComponentBuilder:CreateSlider("Player", {
Name = "TP Walk On Extract Value",
Min = 0,
Max = 10,
Default = 2,
Step = 0.1,
Callback = function(v) tpwExtSpeed = v end,
})
ComponentBuilder:CreateSlider("Player", {
Name = "TP Walk Speed",
Min = 0,
Max = 10,
Default = 2,
Step = 0.1,
Callback = function(v) tpwSpeed = v end,
})
local rngOrig = {}
local rngToons = {Shelly = true, Sprout = true, Cosmo = true, Scraps = true, Glisten = true}
local function rangeScan(restore)
local connections = getconnections(RS.RenderStepped)
for _, conn in pairs(connections) do
local func = conn.Function
if func then
local ok, upvals = pcall(getupvalues, func)
if ok and upvals then
for _, val in pairs(upvals) do
if typeof(val) == "table" then
local ok2, name = pcall(function() return val.Name end)
local ok3, radius = pcall(function() return val.PlayerRadius end)
if ok2 and ok3 and rngToons[name] and radius then
if restore then
local o = rngOrig[val]
if o then val.PlayerRadius = o rngOrig[val] = nil end
elseif radius ~= 500 then
if rngOrig[val] == nil then rngOrig[val] = radius end
val.PlayerRadius = 500
end
end
end
end
end
end
end
end
ComponentBuilder:CreateToggle("Player", {
Name = "Infinite Ability Range",
CurrentValue = false,
Callback = function(v)
if v then pcall(rangeScan, false) else pcall(rangeScan, true) end
end,
})
do
-- Ichor Puddles ESP (logica do Looey): uma Highlight + um nome por poca, achada pelo nome do objeto.
-- Fonte, tamanho e cor sao os mesmos dos outros ESPs do Tisha.
local PUD_NAMES = {
Ichor_Puddle_01 = "Ichor Puddle",
Ichor_Puddle_02 = "Ichor Puddle",
Ichor_Puddle_03 = "Ichor Puddle",
FinnIchorPuddle = "Finn Ichor Puddle",
}
local pudOn, pudConn = false, nil
local pudList = {}
local function applyPud(obj)
if obj:FindFirstChild("TishaPudESP") then return end
local label = PUD_NAMES[obj.Name]
if not label then return end
local folder = Instance.new("Folder")
folder.Name = "TishaPudESP"
folder.Parent = obj
local hl = Instance.new("Highlight")
hl.Name = "TishaPud"
hl.Adornee = obj
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillColor = S.C_PUD
hl.OutlineColor = S.C_PUD
hl.FillTransparency = 0.5
hl.OutlineTransparency = 0
hl.Parent = folder
local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)) or (obj:IsA("BasePart") and obj) or nil
if part then
local g = Instance.new("BillboardGui")
g.Name = "TishaPudTag"
g.Adornee = part
g.AlwaysOnTop = true
g.Size = UDim2.fromOffset(160, 24)
g.StudsOffset = Vector3.new(0, 2.5, 0)
g.MaxDistance = 100000
g.Enabled = not (S.noTags and not S.noTagKind.pud)
local t = Instance.new("TextLabel")
t.Name = "T"
t.BackgroundTransparency = 1
t.Size = UDim2.fromScale(1, 1)
t.Text = label
t.TextColor3 = S.C_PUD
t.TextStrokeColor3 = BLACK
t.TextStrokeTransparency = 0
t.FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold)
t.TextSize = S.size or 8
t.Parent = g
g.Parent = folder
pudList[#pudList + 1] = {folder = folder, gui = g, lbl = t}
else
pudList[#pudList + 1] = {folder = folder}
end
end
function S.pudSet(v)
pudOn = v
if v then
if pudConn then pudConn:Disconnect() end
pudConn = workspace.DescendantAdded:Connect(function(obj)
if not pudOn or not PUD_NAMES[obj.Name] then return end
task.wait(0.1)
if pudOn and obj.Parent then applyPud(obj) end
end)
S.eachDesc(workspace, applyPud)
else
if pudConn then pudConn:Disconnect() pudConn = nil end
for _, e in ipairs(pudList) do
if e.folder then e.folder:Destroy() end
end
pudList = {}
end
end
-- mantem fonte / tamanho / "Remove ESP Nametags" em dia
task.spawn(function()
while true do
task.wait(0.5)
if pudOn then
local on = not (S.noTags and not S.noTagKind.pud)
for i = #pudList, 1, -1 do
local e = pudList[i]
if not e.folder.Parent then
table.remove(pudList, i)
elseif e.gui then
if e.gui.Enabled ~= on then e.gui.Enabled = on end
if e.lbl.TextSize ~= (S.size or 8) then e.lbl.TextSize = S.size or 8 end
end
end
end
end
end)
end
do
-- Sprout Tendril ESP (logica do Looey): uma Highlight + um nome por tendril, achado pelo nome do objeto.
-- Fonte, tamanho e cor sao os mesmos dos outros ESPs do Tisha.
local TEND_NAMES = {SproutTendril = "Twisted Sprout Tendril"}
local tendOn, tendConn = false, nil
local tendList = {}
local function applyTend(obj)
if obj:FindFirstChild("TishaTendESP") then return end
local label = TEND_NAMES[obj.Name]
if not label then return end
local folder = Instance.new("Folder")
folder.Name = "TishaTendESP"
folder.Parent = obj
local hl = Instance.new("Highlight")
hl.Name = "TishaTend"
hl.Adornee = obj
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillColor = S.C_TEND
hl.OutlineColor = S.C_TEND
hl.FillTransparency = 0.5
hl.OutlineTransparency = 0
hl.Parent = folder
local part = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)) or (obj:IsA("BasePart") and obj) or nil
if part then
local g = Instance.new("BillboardGui")
g.Name = "TishaTendTag"
g.Adornee = part
g.AlwaysOnTop = true
g.Size = UDim2.fromOffset(160, 24)
g.StudsOffset = Vector3.new(0, 2.5, 0)
g.MaxDistance = 100000
g.Enabled = not (S.noTags and not S.noTagKind.tend)
local t = Instance.new("TextLabel")
t.Name = "T"
t.BackgroundTransparency = 1
t.Size = UDim2.fromScale(1, 1)
t.Text = label
t.TextColor3 = S.C_TEND
t.TextStrokeColor3 = BLACK
t.TextStrokeTransparency = 0
t.FontFace = Font.new("rbxasset://fonts/families/Inter.json", Enum.FontWeight.Bold)
t.TextSize = S.size or 8
t.Parent = g
g.Parent = folder
tendList[#tendList + 1] = {folder = folder, gui = g, lbl = t}
else
tendList[#tendList + 1] = {folder = folder}
end
end
function S.tendSet(v)
tendOn = v
if v then
if tendConn then tendConn:Disconnect() end
tendConn = workspace.DescendantAdded:Connect(function(obj)
if not tendOn or not TEND_NAMES[obj.Name] then return end
task.wait(0.1)
if tendOn and obj.Parent then applyTend(obj) end
end)
S.eachDesc(workspace, applyTend)
else
if tendConn then tendConn:Disconnect() tendConn = nil end
for _, e in ipairs(tendList) do
if e.folder then e.folder:Destroy() end
end
tendList = {}
end
end
-- mantem fonte / tamanho / "Remove ESP Nametags" em dia
task.spawn(function()
while true do
task.wait(0.5)
if tendOn then
local on = not (S.noTags and not S.noTagKind.tend)
for i = #tendList, 1, -1 do
local e = tendList[i]
if not e.folder.Parent then
table.remove(tendList, i)
elseif e.gui then
if e.gui.Enabled ~= on then e.gui.Enabled = on end
if e.lbl.TextSize ~= (S.size or 8) then e.lbl.TextSize = S.size or 8 end
end
end
end
end
end)
end
ComponentBuilder:CreateToggle("Visuals", {Name = "ESP Items", CurrentValue = false, Callback = function(v) S.esItem = v end})
ComponentBuilder:CreateToggle("Visuals", {Name = "ESP StarPillows", CurrentValue = false, Callback = function(v) S.esPil = v if v and S.startPil then S.startPil() end end})
ComponentBuilder:CreateToggle("Visuals", {Name = "ESP Twisteds", CurrentValue = false, Callback = function(v) S.esTw = v end})
ComponentBuilder:CreateToggle("Visuals", {Name = "ESP Generators", CurrentValue = false, Callback = function(v) S.esGen = v end})
ComponentBuilder:CreateToggle("Visuals", {Name = "ESP Players", CurrentValue = false, Callback = function(v) S.esPl = v end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Sprout Tendril ESP", CurrentValue = false, Callback = function(v) S.tendSet(v) end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Blot Hands ESP", CurrentValue = false, Callback = function(v) S.esHand = v if v then hazStart() end end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Ichor Puddles ESP", CurrentValue = false, Callback = function(v) S.pudSet(v) end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Remove ESP Nametags", CurrentValue = false, Callback = function(v) S.noTags = v end})
ComponentBuilder:CreateMultiDropdown("Visuals", {
Name = "Remove ESP Nametag Blacklist",
Options = {"ESP Items", "ESP Twisteds", "ESP Generators", "ESP Players", "ESP Sprout Tendril", "ESP Blot's Hands", "ESP Ichor Puddles"},
Default = {"ESP Items", "ESP Twisteds", "ESP Generators", "ESP Players", "ESP Sprout Tendril", "ESP Blot's Hands", "ESP Ichor Puddles"},
Callback = function(map)
S.noTagKind = {
item = map["ESP Items"], twist = map["ESP Twisteds"], gen = map["ESP Generators"],
plr = map["ESP Players"], tend = map["ESP Sprout Tendril"], hand = map["ESP Blot's Hands"], pud = map["ESP Ichor Puddles"],
}
end,
})
ComponentBuilder:CreateSlider("Visuals", {Name = "ESP Text Size", Min = 1, Max = 25, Default = 8, Step = 1, Callback = function(v) S.size = v end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Full Bright", CurrentValue = false, Callback = function(v) S_fb = v brUndo() end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Day Time", CurrentValue = false, Callback = function(v) S_day = v if not v then dtUndo() end end})
ComponentBuilder:CreateToggle("Visuals", {Name = "Alt Full Bright", CurrentValue = false, Callback = function(v) S_fb2 = v brUndo() end})
ComponentBuilder:CreateToggle("Visuals", {Name = "No Fog", CurrentValue = false, Callback = function(v) S_nofog = v if not v then fogUndo() end end})
do
-- Noclip Cam: a camera nao e mais empurrada pelas paredes (hook no Popper do PlayerModule)
local hooked = false
local function hookPopper()
if hooked then return true end
local ok = pcall(function()
local cm = me:WaitForChild("PlayerScripts", 5):WaitForChild("PlayerModule", 5):WaitForChild("CameraModule", 5)
local zc = cm:FindFirstChild("ZoomController")
local pop = (zc and zc:FindFirstChild("Popper")) or cm:FindFirstChild("Poppercam")
local m = require(pop)
if type(m) == "function" then
local old
old = hookfunction(m, function(...)
if S.noclipCam then
local f, d = ...
if typeof(f) == "CFrame" and type(d) == "number" then return d end
end
return old(...)
end)
else
local old = m.Update
m.Update = function(self, dt, cf, focus, ...)
if S.noclipCam then return cf, focus end
return old(self, dt, cf, focus, ...)
end
end
end)
hooked = ok
return ok
end
ComponentBuilder:CreateToggle("Visuals", {Name = "Noclip Cam", CurrentValue = false, Callback = function(v)
S.noclipCam = v
if v then
if not hookPopper() then
S.noclipCam = false
WindUI:Notify({Title = "Tisha's Cleaner GUI", Content = "Noclip Cam is not supported by your executor.", Icon = "x", Duration = 4})
end
end
end})
end
local antiPopupOn = false
local popUpAddedConn = nil
local function setPopupConns(enable)
if not getconnections then return end
pcall(function()
local ev = getEvents()
local pe = ev and ev:FindFirstChild("PopUpEvent")
if pe then
for _, conn in ipairs(getconnections(pe.OnClientEvent)) do
if enable then conn:Enable() else conn:Disable() end
end
end
end)
end
ComponentBuilder:CreateToggle("Visuals", {
Name = "Anti Vee Pop-ups",
CurrentValue = false,
Callback = function(v)
antiPopupOn = v
if v then
setPopupConns(false)
if not popUpAddedConn then
popUpAddedConn = ReplicatedStorage.DescendantAdded:Connect(function(d)
if antiPopupOn and d.Name == "PopUpEvent" and d:IsA("RemoteEvent") then
pcall(function()
for _, conn in ipairs(getconnections(d.OnClientEvent)) do conn:Disable() end
end)
end
end)
end
else
if popUpAddedConn then
popUpAddedConn:Disconnect()
popUpAddedConn = nil
end
setPopupConns(true)
end
end,
})
-- HumanoidRootPart do jogador local, ou nil se não tiver personagem (usado em todas as automações)
local function myHRP()
local c = me.Character
return c and c:FindFirstChild("HumanoidRootPart")
end
local autoAbilityEnabled = false
local veeEnabled, veeBusy = false, false
local autoCalibrationEnabled = false
local autoElevatorEnabled = false
local abilityBusy = false
RS.Heartbeat:Connect(function()
if autoAbilityEnabled and not abilityBusy then
abilityBusy = true
-- so chama de novo quando a anterior voltar (antes empilhava um InvokeServer por frame)
task.spawn(function()
pcall(function()
local char = me.Character
local hrp = myHRP()
local ev = getEvents()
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
local nowT = tick()
if nowT - (S.gjLast or -100) < 0.3 then return "supercomplete" end
S.gjLast = nowT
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
-- Hook via hookfunction (igual o Looey Circus GUI fazia) em vez de ficar trocando
-- OnClientInvoke e reconfirmando com getcallbackvalue o tempo todo (isso que causava o lag).
-- Com hookfunction a gente so precisa instalar o hook UMA vez; ligar/desligar o toggle so
-- muda uma flag que o hook confere a cada chamada -- sem polling nenhum rodando em loop.
local skillHookInstalled = false
local function installSkillHook()
if skillHookInstalled then return end
if not (hookfunction and getcallbackvalue) then return end
local ev = getEvents()
ev = ev and ev:FindFirstChild("SkillcheckUpdate")
if not ev then return end
local ogcb = getcallbackvalue(ev, "OnClientInvoke")
if not ogcb then return end
local hook
hook = hookfunction(ogcb, function(...)
if autoCalibrationEnabled then return skillSuper() end
return hook(...)
end)
skillHookInstalled = true
end
ComponentBuilder:CreateToggle("Automations", {
Name = "Instant Skillcheck",
CurrentValue = false,
Callback = function(v)
autoCalibrationEnabled = v
if v then installSkillHook() end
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
if API then
local c = API.GetGameInfo("machinesCompleted")
local r = API.GetGameInfo("machinesRequired")
if type(c) == "number" and type(r) == "number" and r > 0 then return c >= r end
return false
end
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
if S.timerObj and S.timerObj.Parent then
local t = parse(S.timerObj)
if t then
timerCache = t
return t
end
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
S.timerObj = d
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
local panic
if API then panic = API.Panicking() else
local Info = workspace:FindFirstChild("Info")
panic = Info and Info:FindFirstChild("Panic") and Info.Panic.Value == true
end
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
local hrp = myHRP()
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
-- ===== Coleta automática (capsulas, itens de evento, cura, extração, fitas, StarPillows) =====
local savedPosition = nil
local originalGravity = 196.2
local collectingState = false
local RANK = {caps = 1, heal = 2, tape = 3, event = 4, extr = 5, other = 6}
local PICK = {caps = false, event = false, heal = false, extr = false, tape = false, pillow = false}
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
if slot.Name:match("^Slot%d+$") then
local isFull
if API then
local n = tonumber(slot.Name:match("%d+"))
local ok, item = pcall(API.FetchItemInPlayerInventorySlot, me, n)
if ok then isFull = (item ~= nil and item ~= "None") end
end
if isFull == nil then isFull = slotFilled(slot) end
if isFull then filled = filled + 1 end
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
S.farm = {}
function S.farm.stopText(t)
local u = tostring(t):upper()
return u:find("STOP EXTRACTING", 1, true) ~= nil or u:find("PARAR A EXTRA", 1, true) ~= nil
or u:find("PARAR EXTRA", 1, true) ~= nil
end
function S.farm.gui()
local F = S.farm
-- o jogo pode ter mais de um label com o texto de parar a extracao (um escondido, outro no HUD):
-- guarda TODOS e vale se qualquer um estiver visivel
if not F.guiList then F.guiList = {} end
if not F.guiBusy and tick() - (F.guiAt or -100) > 5 then
-- varre a PlayerGui em segundo plano, em pedacos (antes era um GetDescendants inteiro a cada 2s = travada)
F.guiBusy = true
task.spawn(function()
local list = {}
pcall(S.eachDesc, pg, function(d)
if (d:IsA("TextLabel") or d:IsA("TextButton")) and S.farm.stopText(d.Text) then
list[#list + 1] = d
end
end)
F.guiList = list
F.guiAt = tick()
F.guiBusy = false
end)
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
function S.farm.extracting()
local F = S.farm
local now = tick()
if now - (F.rawAt or -100) > 0.1 then
F.rawAt = now
if F.raw() then F.srvAt = now end
end
-- segura 0.6s depois do ultimo sinal (o valor do servidor pode piscar)
return tick() - (F.srvAt or -100) < 0.6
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
if API then
local ok, chasing = pcall(API.GetTwistedsChasingPlayer, me, "number")
if ok and type(chasing) == "number" and chasing > 0 then S.chaseAt = tick() end
else
for _, m in ipairs(snap.mon) do
local cv = m:FindFirstChild("ChasingValue")
if cv and (cv.Value == me.Name or (cv:IsA("ObjectValue") and cv.Value and cv.Value.Name == me.Name)) then
S.chaseAt = tick()
break
end
end
end
end)
end
end)
function S.pickBlocked()
local now = tick()
return now - S.hitAt < 1 or now - S.chaseAt < 1
end
local function pickKind(it)
local n = it.Name
if n:find("Fake", 1, true) or n:find("Stopwatch", 1, true) then return nil end
if PICK.event and hasAny(n, {"Pumpkin", "Ornament", "Basket"}) then return "event", false end
if PICK.heal and hasAny(n, {"Bandage", "HealthKit"}) then return "heal", true end
if PICK.extr and hasAny(n, {"JumperCable", "SkillCheckCandy", "ExtractionSpeedCandy", "Instructions"}) then return "extr", true end
if PICK.tape and n:find("Tape", 1, true) then return "tape", false end
return nil
end
local function anyPickEnabled()
return PICK.caps or PICK.event or PICK.heal or PICK.extr or PICK.tape or PICK.pillow
end
-- Sai do modo "coletando" (restaura gravidade e volta pra posição antes de flutuar até o item)
local function endCollecting(hrp)
if not collectingState then return end
collectingState = false
workspace.Gravity = originalGravity
local h = hrp or myHRP()
if savedPosition and h then h.CFrame = savedPosition end
savedPosition = nil
end

-- endCollecting() mas garantindo que não sobra posição salva de uma tentativa anterior
local function abortCollecting(hrp)
savedPosition = nil
endCollecting(hrp)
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
-- StarPillows: so pega se nao tem twisted a menos de 35 studs do item
-- twisteds que nao contam na distancia de 35 studs do StarPillow
S.pillowIgnore = {RodgerMonster = true, RazzleDazzleMonster = true, ConnieMonster = true, WaxwellMonster = true}
-- Glisten com GlistenRageTier = passive tambem nao conta (attribute ou valor filho)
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
local r = torsoOf(m)
if r and (r.Position - pos).Magnitude <= 35 then return false end
end
end
return true
end
function S.farm.targets(room)
local targets = {}
if S.pickBlocked() then return targets end
if PICK.caps then
local F = S.farm
if F.capRoom ~= room then
-- varre a sala UMA vez e depois so reage a objetos novos (antes varria tudo a cada 0.5s = travada periodica)
F.capRoom = room
F.capList = {}
local function addCap(m)
if m.Name:find("ResearchCapsule", 1, true) and (m:IsA("Model") or m:IsA("BasePart")) then
F.capList[#F.capList + 1] = m
end
end
for _, m in ipairs(room:GetDescendants()) do addCap(m) end
room.DescendantAdded:Connect(addCap)
end
for i = #F.capList, 1, -1 do
local m = F.capList[i]
if not m.Parent then
table.remove(F.capList, i)
else
local part = partOf(m)
local prompt = m:FindFirstChildWhichIsA("ProximityPrompt", true)
if part and prompt and prompt.Enabled and not S.farm.bad(m, part, prompt) then
targets[#targets + 1] = {part = part, prompt = prompt, rank = RANK.caps}
end
end
end
end
if PICK.event or PICK.heal or PICK.extr or PICK.tape then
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
targets[#targets + 1] = {part = part, prompt = prompt, rank = RANK[kind]}
end
end
end
end
end
end
if PICK.pillow and S.pillowL then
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
task.spawn(function()
while true do
task.wait(0.05)
if not anyPickEnabled() then
endCollecting()
-- nenhum pick-up ligado: não precisa checar a cada frame
task.wait(0.1)
continue
end
pcall(function()
local hrp = myHRP()
local room = workspace:FindFirstChild("CurrentRoom")
if not (hrp and room) then
abortCollecting(hrp)
return
end
if veeBusy then return end
if S.farm.extracting() then
abortCollecting(hrp)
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
-- vai ate o proprio prompt (pode ficar longe do centro do item)
local ppos = t.part.Position
pcall(function()
local par = t.prompt and t.prompt.Parent
if par and par:IsA("BasePart") then ppos = par.Position
elseif par:IsA("Attachment") then ppos = par.WorldPosition end
end)
if t.center then
-- StarPillow: teleporta varias vezes para o centro do item (sem ficar abaixo dele)
local cpos = t.part.Position
for _ = 1, 5 do
hrp.CFrame = CFrame.new(cpos)
task.wait()
end
else
hrp.CFrame = CFrame.new(ppos - Vector3.new(0, 7, 0))
task.wait()
end
if t.center then
-- StarPillow: so teleporte, nada de toque simulado nem clique
elseif not t.prompt then
-- item de encostar: o teleporte ja encosta; reforca com firetouchinterest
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
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up Capsules",
CurrentValue = false,
Callback = function(v) PICK.caps = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up Event Currency",
CurrentValue = false,
Callback = function(v) PICK.event = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up Heals",
CurrentValue = false,
Callback = function(v) PICK.heal = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up Extraction Items",
CurrentValue = false,
Callback = function(v) PICK.extr = v end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up StarPillows",
CurrentValue = false,
Callback = function(v)
PICK.pillow = v
if v and not S.pillowL then
S.pillowL = {}
local function scan(d)
if d.Name == "StarPillowLocal" or d.Name == "StarPillow" then
local p = d.Parent
if not (p and (p.Name == "StarPillowLocal" or p.Name == "StarPillow")) then S.pillowL[d] = true end
end
end
workspace.DescendantAdded:Connect(scan)
S.eachDesc(workspace, scan)
end
end,
})
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Pick Up Tapes",
CurrentValue = false,
Callback = function(v) PICK.tape = v end,
})
-- ===== Auto Use Vee Remote (extração automática nos geradores) =====
local veeSeen = setmetatable({}, {__mode = "k"})
local veePending = {}
local veeDone = false
local veeCool = 0
local veeTry = setmetatable({}, {__mode = "k"})
local function veeThreshold(m)
local n = m.Name
return (n:find("Dyle", 1, true) or n:find("Dandy", 1, true) or n:find("Dessa", 1, true) or n:find("Dioda", 1, true)) and 70 or 35
end
local function veeMargin(part)
local best = math.huge
for _, m in ipairs(snap.mon) do
local mp = torsoOf(m)
if mp then
best = math.min(best, (mp.Position - part.Position).Magnitude - veeThreshold(m))
end
end
return best
end
local function startMachine(g)
local valve = g:FindFirstChild("Valve", true)
local prompt = valve and valve:FindFirstChildWhichIsA("ProximityPrompt", true)
if not prompt then
for _, d in ipairs(g:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled then prompt = d break end
end
end
if prompt and prompt.Enabled and fireproximityprompt then
pcall(function()
prompt.HoldDuration = 0
prompt.RequiresLineOfSight = false
end)
for _ = 1, 3 do fireproximityprompt(prompt) end
end
end
local VEE_STAY, VEE_TRIES = 1.5, 20
local function machineDone(g)
local st = g:FindFirstChild("Stats")
local c = st and st:FindFirstChild("Completed")
return c ~= nil and c.Value == true
end
local function machineAmount(g)
local st = g:FindFirstChild("Stats")
local c = st and st:FindFirstChild("CurrentAmount")
return c and tonumber(c.Value) or 0
end
local function useVee(g)
local hrp = myHRP()
local part = plateOf(g)
if not (hrp and part) then return false end
veeBusy = true
S.veeRun = true
local back = hrp.CFrame
local ok = false
pcall(function()
for _ = 1, VEE_TRIES do
if not g.Parent or machineDone(g) then ok = true break end
local startAmount = machineAmount(g)
local t0 = tick()
local fired1, fired2 = false, false
while tick() - t0 < VEE_STAY do
local h = myHRP()
local p = plateOf(g)
if not (h and p) then return end
local target = p.CFrame + Vector3.new(0, 3, 0)
if (h.Position - target.Position).Magnitude > 6 then
h.AssemblyLinearVelocity = ZERO
h.CFrame = target
end
local el = tick() - t0
if not fired1 and el >= 0.3 then fired1 = true startMachine(g) end
if not fired2 and el >= 0.8 then fired2 = true startMachine(g) end
task.wait(0.05)
end
if not g.Parent or machineDone(g) or machineAmount(g) > startAmount then ok = true break end
end
end)
local h2 = myHRP()
if h2 then
h2.AssemblyLinearVelocity = ZERO
h2.CFrame = back
end
S.veeRun = false
veeBusy = false
return ok
end
task.spawn(function()
while true do
task.wait(0.3)
if #snap.gen == 0 then veeDone = false end
-- veeBusy preso (ninguem usando de fato): solta
if veeBusy and not S.veeRun then veeBusy = false end
if veeEnabled and not veeDone and not veeBusy and tick() >= veeCool and not S.farm.extracting() then
pcall(function()
for _, g in ipairs(snap.gen) do
if not veeSeen[g] then
veeSeen[g] = true
veePending[#veePending + 1] = g
end
end
local bestIdx, bestMargin
for i = #veePending, 1, -1 do
local g = veePending[i]
local st = g:FindFirstChild("Stats")
local done = st and st:FindFirstChild("Completed") and st.Completed.Value == true
if not g.Parent or done then
table.remove(veePending, i)
else
local part = plateOf(g)
if part then
local mg = veeMargin(part)
if mg >= 0 and (not bestMargin or mg > bestMargin) then
bestIdx, bestMargin = i, mg
end
end
end
end
if bestIdx then
endCollecting()
local vg = table.remove(veePending, bestIdx)
veeDone = useVee(vg)
if not veeDone then
-- falhou: nao perde a maquina, tenta de novo (ate 3x) depois de 2s
veeTry[vg] = (veeTry[vg] or 0) + 1
if veeTry[vg] <= 3 and vg.Parent then veePending[#veePending + 1] = vg end
veeCool = tick() + 2
end
end
end)
end
end
end)
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Use Vee Remote",
CurrentValue = false,
Callback = function(v)
veeEnabled = v
-- se o Vee Remote ja foi usado neste andar (veeDone), ligar de novo NAO procura outra maquina:
-- veeDone so volta a false quando o andar acaba (sem geradores)
if v and not veeDone then
veePending = {}
veeCool = 0
veeTry = setmetatable({}, {__mode = "k"})
veeSeen = setmetatable({}, {__mode = "k"})
end
end,
})
local tpSkipMonster = true
local tpMonsterDist = 35
local tpDangerDist = 65
local GEN_BUSY_TIME = 1.5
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
-- limpa geradores de andares antigos (a tabela crescia a cada andar)
for g in pairs(genProg) do
if not g.Parent then genProg[g] = nil end
end
end
end)
local function getClosestGen()
local bestGen, shortestDist, bestModel = nil, math.huge, nil
local hrp = myHRP()
if not hrp then return nil end
for _, g in ipairs(snap.gen) do
local st = g:FindFirstChild("Stats")
local completed = st and st:FindFirstChild("Completed") and st.Completed.Value == true
local pr = genProg[g]
local busy = pr ~= nil and tick() - pr.t < GEN_BUSY_TIME
if not completed and not busy then
local part = plateOf(g)
if part then
local dist = (part.Position - hrp.Position).Magnitude
if dist < shortestDist then
if tpSkipMonster then
local safe = true
for _, m in ipairs(snap.mon) do
local mPart = torsoOf(m)
local lim = tpMonsterDist
if S.Dangerous and S.Dangerous[m.Name] and tpDangerDist > lim then lim = tpDangerDist end
if mPart and (mPart.Position - part.Position).Magnitude <= lim then
safe = false
break
end
end
if safe then
shortestDist = dist
bestGen = part
bestModel = g
end
else
shortestDist = dist
bestGen = part
bestModel = g
end
end
end
end
end
return bestGen, bestModel
end
local function getClosestTopPlate()
local bestPart, shortestDist = nil, math.huge
local hrp = myHRP()
if not hrp then return nil end
for _, g in ipairs(snap.gen) do
local part = topPlateOf(g)
if part then
local dist = (part.Position - hrp.Position).Magnitude
if dist < shortestDist then
shortestDist = dist
bestPart = part
end
end
end
return bestPart
end
local function tpTo(part, gen)
local hrp = myHRP()
if not (hrp and part) then return end
-- maquina: teleporta na frente da valve, olhando pra ela
if gen and S.frontSpot then
local ok, cf = pcall(S.frontSpot, gen, part.Position)
if ok and cf then
hrp.AssemblyLinearVelocity = ZERO
hrp.AssemblyAngularVelocity = ZERO
hrp.CFrame = cf
-- garante que o personagem fique em pe (sem cair/deitar)
local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
if hum then
pcall(function()
hum.PlatformStand = false
hum.Sit = false
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end)
end
return
end
end
-- so a posicao da peca; a rotacao da peca (que pode ser torta) nao e copiada
local pos = part.Position + Vector3.new(0, 3, 0)
local look = hrp.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
hrp.AssemblyLinearVelocity = ZERO
hrp.AssemblyAngularVelocity = ZERO
hrp.CFrame = CFrame.lookAt(pos, pos + flat)
end
ComponentBuilder:CreateButton("Teleport", {
Name = "TP To Generator",
Callback = function() tpTo(getClosestGen()) end,
})
ComponentBuilder:CreateButton("Teleport", {
Name = "TP Above Gen",
Callback = function() tpTo(getClosestTopPlate()) end,
})
ComponentBuilder:CreateToggle("Teleport", {
Name = "Skip Machines With Twisted Near",
CurrentValue = true,
Callback = function(v) tpSkipMonster = v end,
})
ComponentBuilder:CreateSlider("Teleport", {
Name = "Twisted Distance",
Min = 10,
Max = 100,
Default = 35,
Step = 1,
Callback = function(v) tpMonsterDist = v end,
})
local floatBtns = {}
-- visual unico de todos os botoes flutuantes: quadrado preto arredondado, texto branco quebrado em linhas
S.floatAll = {}
-- lado do botao: 13% do menor lado da tela, entre 40 e 100 px (celular pequeno ate monitor grande)
function S.floatSide()
local a = gui.AbsoluteSize
return math.clamp(math.floor(math.min(a.X, a.Y) * 0.13), 40, 100)
end
function S.floatFit(b)
local side = S.floatSide()
b.Size = UDim2.fromOffset(side, side)
b.TextSize = math.max(10, math.floor(side * 0.19))
local c = b:FindFirstChildOfClass("UICorner")
if c then c.CornerRadius = UDim.new(0, math.floor(side * 0.2)) end
end
function S.floatLook(name, text, idx)
local side = S.floatSide()
local b = mk("TextButton", {
Name = name,
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(side, side),
Position = UDim2.new(0.5, (idx - 1.5) * side * 1.12, 0.7, 0),
BackgroundColor3 = BLACK,
BackgroundTransparency = 0,
Text = text,
Font = Enum.Font.GothamMedium,
TextSize = 15,
TextColor3 = WHITE,
TextWrapped = true,
AutoButtonColor = false,
BorderSizePixel = 0,
ZIndex = 25,
}, gui)
round(b, 16)
S.floatAll[#S.floatAll + 1] = b
S.floatFit(b)
return b
end
-- acompanha o tamanho da tela (girar o celular, redimensionar a janela)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
for _, b in ipairs(S.floatAll) do S.floatFit(b) end
end)
local function floatToggle(text, idx, getTarget)
return function(v)
local b = floatBtns[text]
if v and not b then
b = S.floatLook("Float" .. text:gsub(" ", ""), text, idx)
local drag = makeDraggable(b)
b.Activated:Connect(function()
if not drag.moved then tpTo(getTarget()) end
end)
floatBtns[text] = b
end
if b then b.Visible = v end
end
end
ComponentBuilder:CreateToggle("Teleport", {
Name = "TP Generator Button",
CurrentValue = false,
Callback = floatToggle("TP Generator", 0, getClosestGen),
})
ComponentBuilder:CreateToggle("Teleport", {
Name = "TP Above Gen Button",
CurrentValue = false,
Callback = floatToggle("TP Above Gen", 1, getClosestTopPlate),
})
do
-- Bassie Bone Button: 1 clique = usa a habilidade, usa o item do Slot1 e aperta bem rapido o prompt do item que cair
local boneBtn = nil
local boneLast = -100
local function boneRun()
if tick() - boneLast < 0.25 then return end
boneLast = tick()
task.spawn(function()
pcall(function()
local char = me.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (char and hrp) then return end
local ev = getEvents()
local ab = ev and ev:FindFirstChild("AbilityEvent")
local itemEv = ev and ev:FindFirstChild("ItemEvent")
-- prompts de itens novos que aparecem nos proximos segundos (o item que caiu)
local started = tick()
local armed = false
local dropName = ""
local conn
conn = workspace.DescendantAdded:Connect(function(d)
if not d:IsA("ProximityPrompt") then return end
-- so o prompt de um ITEM dropado (dentro de uma pasta "Items"); ignora qualquer outro prompt novo
if not d:FindFirstAncestor("Items") then return end
-- so conta o que aparece DEPOIS de usar o item (item dropado); items que ja existiam ou spawnam em outro momento sao ignorados
if not armed then return end
task.spawn(function()
-- so o item dropado: o modelo do prompt tem que ter o nome do item que estava no Slot1
local m = d
while m.Parent and m.Parent.Name ~= "Items" do m = m.Parent end
local mn = tostring(m.Name):lower():gsub("[^%a]", "")
if dropName ~= "" and not (mn:find(dropName, 1, true) or dropName:find(mn, 1, true)) then return end
pcall(function()
d.HoldDuration = 0
d.RequiresLineOfSight = false
d.MaxActivationDistance = 1000
end)
local t0 = tick()
while d.Parent and d.Enabled and tick() - t0 < 3 do
for _ = 1, 15 do
if fireproximityprompt then pcall(fireproximityprompt, d) end
end
task.wait()
end
end)
end)
-- 1) habilidade
if ab then pcall(function() ab:InvokeServer(char, hrp.CFrame, false) end) end
task.wait(0.010)
-- 2) item do Slot1
local inv = char:FindFirstChild("Inventory")
if not inv then
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
inv = mine and mine:FindFirstChild("Inventory")
end
local slot = inv and inv:FindFirstChild("Slot1")
do

local sv = slot and (slot:IsA("ValueBase") and slot or slot:FindFirstChild("Value"))

local x = sv and sv.Value

if typeof(x) == "Instance" then x = x.Name end

dropName = tostring(x or ""):lower():gsub("[^%a]", "")

end

armed = true
started = tick()
if slot and itemEv then pcall(function() itemEv:InvokeServer(char, slot) end) end
-- escuta o drop por 2s depois de usar o item
while tick() - started < 2 do task.wait(0.1) end
conn:Disconnect()
end)
end)
end
ComponentBuilder:CreateToggle("Player", {
Name = "Bassie Bone Button",
CurrentValue = false,
Callback = function(v)
if v and not boneBtn then
boneBtn = S.floatLook("FloatBassieBone", "Bassie Bone", 2)
local drag = makeDraggable(boneBtn)
boneBtn.Activated:Connect(function()
if not drag.moved then boneRun() end
end)
end
if boneBtn then boneBtn.Visible = v end
end,
})
end
do
-- Moonwalk: o personagem anda olhando para o lado oposto ao que esta andando.
-- Ao desligar (ou trocar de personagem) devolve o AutoRotate que o jogo tinha.
local mwOn = false
local mwHum, mwAuto = nil, nil
local function mwRestore()
if mwHum and mwHum.Parent and mwAuto ~= nil then mwHum.AutoRotate = mwAuto end
mwHum, mwAuto = nil, nil
end
RS.RenderStepped:Connect(function()
if not mwOn then return end
local char = me.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local root = char and char:FindFirstChild("HumanoidRootPart")
if not (hum and root) then return end
if hum ~= mwHum then
mwRestore()
mwHum, mwAuto = hum, hum.AutoRotate
end
if hum.AutoRotate then hum.AutoRotate = false end
if hum.Health <= 0 or hum.Sit then return end
local dir = hum.MoveDirection
if Vector3.new(dir.X, 0, dir.Z).Magnitude > 0.05 then
local flat = Vector3.new(-dir.X, 0, -dir.Z).Unit
local pos = root.Position
root.CFrame = CFrame.lookAt(pos, pos + flat)
end
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Moonwalk",
CurrentValue = false,
Callback = function(v)
mwOn = v
if not v then mwRestore() end
end,
})
end
S.itemList = {
"StarPillow", "Valve",
"Jawbreaker", "JumperCable", "ExtractionSpeedCandy", "SkillCheckCandy", "HealthKit",
"Bandage", "SpeedCandy", "StealthCandy", "StaminaCandy", "ProteinBar", "Tape",
"SmokeBomb", "Instructions", "AirHorn", "Gumball", "PopBottle", "Pop", "Chocolate",
"ChocolateBox", "DandyEasterEggs", "ChristmasCookie", "FakeCapsule", "BonBon",
"ResearchCapsule", "EjectButton", "Stopwatch", "Ornament", "Pumpkins", "Basket"
}
-- Visuals: Item ESP blacklist
S.itemBL = {}
ComponentBuilder:CreateMultiDropdown("Visuals", {
Name = "Item ESP Blacklist",
Options = S.itemList,
Callback = function(map) S.itemBL = map end,
})
-- Visuals: FOV
do
local fovVal, fovConn = 70, nil
ComponentBuilder:CreateToggle("Visuals", {
Name = "FOV Changer",
CurrentValue = false,
Callback = function(v)
if v then
if not fovConn then
fovConn = RS.RenderStepped:Connect(function()
local cam = workspace.CurrentCamera
if cam then cam.FieldOfView = fovVal end
end)
end
else
if fovConn then fovConn:Disconnect() fovConn = nil end
local cam = workspace.CurrentCamera
if cam then cam.FieldOfView = 70 end
end
end,
})
ComponentBuilder:CreateSlider("Visuals", {
Name = "FOV Value",
Min = 10,
Max = 120,
Default = 70,
Callback = function(v) fovVal = v end,
})
end
-- Teleport: elevator button
do
local function elevatorPart()
local e = workspace:FindFirstChild("Elevators")
e = e and e:FindFirstChild("Elevator")
if not e then return nil end
local b = e:FindFirstChild("Base")
if b and b:IsA("BasePart") then return b end
return partOf(e)
end
ComponentBuilder:CreateButton("Teleport", {
Name = "TP To Elevator",
Callback = function() tpTo(elevatorPart()) end,
})
ComponentBuilder:CreateToggle("Teleport", {
Name = "TP Elevator Button",
CurrentValue = false,
Callback = floatToggle("TP Elevator", 3, elevatorPart),
})
end
-- Player: Anti Slip
do
local slipOn, slipConn = false, nil
local slipProps = PhysicalProperties.new(15, 3, 0, 1, 1)
local slipDefaults = {}
local function slipApply(char)
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
if slipDefaults[part] == nil then slipDefaults[part] = part.CustomPhysicalProperties or false end
part.CustomPhysicalProperties = slipProps
end
end
end
ComponentBuilder:CreateToggle("Player", {
Name = "Anti Slip",
CurrentValue = false,
Callback = function(v)
slipOn = v
local char = me.Character
if v then
if char then slipApply(char) end
if not slipConn then
slipConn = RS.RenderStepped:Connect(function(dt)
local c = me.Character
local hum = c and c:FindFirstChildOfClass("Humanoid")
local root = c and c:FindFirstChild("HumanoidRootPart")
if hum and root and hum.Health > 0 and hum.MoveDirection.Magnitude == 0 then
local vel = root.AssemblyLinearVelocity
if Vector3.new(vel.X, 0, vel.Z).Magnitude > 0.5 then
local k = math.clamp(dt * 25, 0, 1)
root.AssemblyLinearVelocity = Vector3.new(vel.X * (1 - k), vel.Y, vel.Z * (1 - k))
end
end
end)
end
else
if slipConn then slipConn:Disconnect() slipConn = nil end
for part, old in pairs(slipDefaults) do
pcall(function() part.CustomPhysicalProperties = old or nil end)
end
slipDefaults = {}
end
end,
})
me.CharacterAdded:Connect(function(char)
if slipOn then
task.delay(1, function()
if slipOn and char.Parent then slipApply(char) end
end)
end
end)
end
-- Player: Item Aura + blacklist
do
local auraOn, auraBL = false, {}
ComponentBuilder:CreateToggle("Player", {
Name = "Item Aura",
CurrentValue = false,
Callback = function(v) auraOn = v end,
})
ComponentBuilder:CreateMultiDropdown("Player", {
Name = "Item Aura Blacklist",
Options = S.itemList,
Callback = function(map) auraBL = map end,
})
task.spawn(function()
while true do
if auraOn and fireproximityprompt then
pcall(function()
local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
if not hrp then return end
for _, it in ipairs(snap.item) do
if it.Parent then
local c = itemData(it)
local blocked = c.fake or it.Name:lower():find("fake", 1, true)
or auraBL[it.Name] or (c.cap and auraBL.ResearchCapsule) or (c.pump and auraBL.Pumpkins)
if not blocked then
local part = partOf(it)
local prompt = it:FindFirstChildWhichIsA("ProximityPrompt", true)
if part and prompt and prompt.Enabled
and (part.Position - hrp.Position).Magnitude <= (prompt.MaxActivationDistance or 10) then
fireproximityprompt(prompt)
end
end
end
end
end)
task.wait(0.25)
else
task.wait(0.25)
end
end
end)
end
-- Player: Jump
do
local jumpOn, jumpPow, infJump = false, 50, false
local jumpOrigPower, jumpOrigUse = nil, nil
local function myHum()
local c = me.Character
return c and c:FindFirstChildOfClass("Humanoid"), c
end
RS.Heartbeat:Connect(function()
if not (jumpOn or infJump) then return end
local h, c = myHum()
if not h then return end
if jumpOn then
h.UseJumpPower = true
h.JumpPower = jumpPow
end
pcall(function() c:SetAttribute("CanJump", true) end)
end)
ComponentBuilder:CreateToggle("Player", {
Name = "Enable Jump",
CurrentValue = false,
Callback = function(v)
jumpOn = v
local h = myHum()
if v then
if h then jumpOrigPower, jumpOrigUse = h.JumpPower, h.UseJumpPower end
elseif h and jumpOrigPower then
h.UseJumpPower = jumpOrigUse
h.JumpPower = jumpOrigPower
end
end,
})
ComponentBuilder:CreateSlider("Player", {
Name = "Jump Power",
Min = 10,
Max = 250,
Default = 50,
Step = 5,
Callback = function(v) jumpPow = v end,
})
ComponentBuilder:CreateToggle("Player", {
Name = "Infinite Jump",
CurrentValue = false,
Callback = function(v) infJump = v end,
})
UIS.JumpRequest:Connect(function()
if infJump then
local h = myHum()
if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end
end)
end
-- Automations: Auto Heal
do
local healOn, healBusy, lastHeal = false, false, 0
local TWO_LIFE = {shelly = true, vee = true, astro = true, sprout = true, pebble = true, bassie = true, bobette = true, gourdy = true}
local function toonIs2Life()
if API then
local ok, toon = pcall(API.GetPlayerToon, me)
if ok and type(toon) == "string" then return TWO_LIFE[toon:lower():gsub("monster", "")] == true end
end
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
local ev = getEvents()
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
-- Automations: Auto Hide Connie + Auto Use Stamina Items
do
local connieOn, staminaOn = false, false
local chasedPrev, lastConnie, lastStam = false, -100, -100
local function toonIsConnie()
if API then
local ok, toon = pcall(API.GetPlayerToon, me)
if ok and type(toon) == "string" then return toon:lower():find("connie", 1, true) ~= nil end
end
local list = {me.Character and me.Character.Name}
local igp = workspace:FindFirstChild("InGamePlayers")
local mine = igp and igp:FindFirstChild(me.Name)
if mine then list[#list + 1] = mine:GetAttribute("ToonName") end
for _, a in ipairs({"Toon", "Character", "CharacterName", "SelectedToon", "ToonName"}) do
list[#list + 1] = me:GetAttribute(a)
end
for _, n in ipairs(list) do
if type(n) == "string" and n:lower():find("connie", 1, true) then return true end
end
return false
end
local function beingChased()
if API then
local ok, chasing = pcall(API.GetTwistedsChasingPlayer, me, "number")
if ok and type(chasing) == "number" then return chasing > 0 end
end
local room = workspace:FindFirstChild("CurrentRoom")
if not room then return false end
for _, map in ipairs(room:GetChildren()) do
local mf = map:FindFirstChild("Monsters")
if mf then
for _, m in ipairs(mf:GetChildren()) do
local cv = m:FindFirstChild("ChasingValue")
if cv and (cv.Value == me.Name or (cv:IsA("ObjectValue") and cv.Value and cv.Value.Name == me.Name)) then
return true
end
end
end
end
return false
end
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
if connieOn then
pcall(function()
local chased = beingChased()
-- usa a habilidade da Connie so quando um twisted comeca a te ver
if chased and not chasedPrev and tick() - lastConnie > 2 and toonIsConnie() then
lastConnie = tick()
local char = me.Character
local hrp = myHRP()
local ev = getEvents()
local ab = ev and ev:FindFirstChild("AbilityEvent")
if char and hrp and ab then
task.spawn(function() pcall(function() ab:InvokeServer(char, hrp.CFrame, false) end) end)
end
end
chasedPrev = chased
end)
else
chasedPrev = false
end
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
local ev = getEvents()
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
local ev = getEvents()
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
Name = "Auto Hide Connie",
CurrentValue = false,
Callback = function(v) connieOn = v chasedPrev = false end,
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
-- labels com o texto STOP EXTRACTING (o jogo tem mais de um, um deles sempre escondido): guarda todos e vale se algum esta visivel.
-- antes varria a PlayerGui inteira a cada 2s (travada periodica); agora varre UMA vez e depois so reage a labels novos / texto alterado
local extrLabels = {}
local extrHooked = setmetatable({}, {__mode = "k"})
local extrStarted = false
local function extrCheck(d)
if d.Text:upper():find("STOP EXTRACTING", 1, true) then extrLabels[d] = true else extrLabels[d] = nil end
end
local function extrHook(d)
if (d:IsA("TextLabel") or d:IsA("TextButton")) and not extrHooked[d] then
extrHooked[d] = true
extrCheck(d)
d:GetPropertyChangedSignal("Text"):Connect(function() extrCheck(d) end)
end
end
local function extrStart()
if extrStarted then return end
extrStarted = true
pg.DescendantAdded:Connect(extrHook)
for _, d in ipairs(pg:GetDescendants()) do extrHook(d) end
end
local function isExtracting()
for o in pairs(extrLabels) do
if not o.Parent then
extrLabels[o] = nil
elseif guiShown(o) then
return true
end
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
local ev = getEvents()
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
if v then extrStart() end
end,
})
end
-- Teleport: lista de twisteds perigosos e posicao na frente da maquina (usados pelos botoes de teleporte)
do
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
S.frontSpot = frontSpot
end
-- Automations: Auto Barnaby
do
local barnLoaded = false
ComponentBuilder:CreateButton("Automations", {
Name = "Auto Barnaby",
Callback = function()
if barnLoaded then return end
barnLoaded = true
local ok = pcall(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/christmas-cookie/extensions/refs/heads/main/arcademachine", true))()
end)
if not ok then barnLoaded = false end
end,
})
end
do
local swimOn, swimHooked, swimGen = false, false, 0
local function barnabify(session)
if session.tishaGen == swimGen then return end
session.tishaGen = swimGen
local myGen = swimGen
-- botao END GAME (encerra a partida)
pcall(function()
local uisource = ReplicatedStorage.SharedData.ArcadeGames.SwimmyBarnaby.ClientUI
local customui = uisource:Clone()
customui.Name = "end me"
if customui:IsA("ScreenGui") then customui.DisplayOrder = 999999999 end
customui.Parent = pg
local bottom = customui.Bottom
local mobile = bottom.Mobile
local unpressed = mobile.Unpressed
local textlabel = unpressed.TextLabel
local hint = bottom.Hint
textlabel.Text = "END GAME"
bottom.Visible = true
hint.Visible = false
bottom.ZIndex = 9e9
mobile.ZIndex = 9e9
unpressed.ZIndex = 9e9
textlabel.ZIndex = 9e9
mobile.Activated:Connect(function()
session.forcekill = true
customui:Destroy()
end)
task.spawn(function()
while customui.Parent and swimOn and swimGen == myGen and not session.forcekill and session.SessionId do
task.wait(0.5)
end
pcall(function() customui:Destroy() end)
end)
end)
session.forcekill = false
if type(session.tick) == "function" or (getmetatable(session) and session.tick) then
local oldtick = session.tick
session.tick = function(self, ...)
if not swimOn then return oldtick(self, ...) end
if self.forcekill then return -1 end
local result = oldtick(self, ...)
if result == -1 then return 0 end
return result
end
end
if type(session.Jump) == "function" then
local oldJump = session.Jump
session.Jump = function(...)
if swimOn then return end
return oldJump(...)
end
end
if session.Fish and type(session.Fish.Jump) == "function" then
local oldFJump = session.Fish.Jump
session.Fish.Jump = function(...)
if swimOn then return end
return oldFJump(...)
end
end
if session.Fish then
pcall(function() session.Fish:SetGravity(0) end)
if session.Fish.Part then
task.spawn(function()
while session.SessionId and not session.forcekill and swimOn and swimGen == myGen do
pcall(function()
local cf = session.Fish.Part:GetPivot()
session.Fish.Part:PivotTo(CFrame.new(cf.X, 0, cf.Z))
end)
task.wait()
end
end)
end
end
task.spawn(function()
while session.SessionId and not session.forcekill and swimOn and swimGen == myGen do
pcall(function()
if session.Parent then
for _, child in ipairs(session.Parent:GetChildren()) do
if child:IsA("Model") and (child.Name:find("Obstacle") or child:FindFirstChild("BendySeaweed")) then
for _, descendant in ipairs(child:GetDescendants()) do
if descendant:IsA("BasePart") then
descendant.CanCollide = false
descendant.CanTouch = false
descendant:Destroy()
end
end
end
end
end
end)
task.wait()
end
end)
end
local function installSwim()
if swimHooked then return end
swimHooked = true
pcall(function()
local barnabymodule = require(ReplicatedStorage.SharedData.ArcadeGames.SwimmyBarnaby)
local oldstart = barnabymodule.Start
barnabymodule.Start = function(self, creators)
if swimOn and creators and creators.Obstacle then
local oldvein = creators.Obstacle
creators.Obstacle = function(...)
local vein = oldvein(...)
if vein and vein.Model then
pcall(function()
for _, part in ipairs(vein.Model:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide = false
part.CanTouch = false
end
end
end)
end
return vein
end
end
local res = oldstart(self, creators)
if swimOn then barnabify(self) end
return res
end
end)
end
local function scanSwim()
pcall(function()
for _, v in ipairs(getgc(true)) do
if type(v) == "table" and rawget(v, "GAME_CONFIG") and rawget(v, "SessionId") then
barnabify(v)
end
end
end)
end
ComponentBuilder:CreateToggle("Automations", {
Name = "Auto Swimmy Barnaby On Lobby",
CurrentValue = false,
Callback = function(v)
swimOn = v
if v then
swimGen = swimGen + 1
installSwim()
scanSwim()
end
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
-- Organiza a ordem das opcoes em cada aba
do
local ORDER = {
Player = {
"Noclip", "Fly", "Fly Speed", "Speed", "Speed Value", "Alt Speed", "TP Walk", "TP Walk Speed", "TP Walk Only On Extract", "TP Walk On Extract Value", "Anti Slip",
"Enable Jump", "Jump Power", "Infinite Jump",
"Infinite Ability Range", "Bassie Bone Button", "Moonwalk",
"Item Aura", "Item Aura Blacklist",
},
Visuals = {
"ESP Items", "ESP StarPillows", "Item ESP Blacklist", "ESP Twisteds", "ESP Generators", "ESP Players",
"Sprout Tendril ESP", "Blot Hands ESP", "Ichor Puddles ESP",
"ESP Text Size", "Remove ESP Nametags", "Remove ESP Nametag Blacklist",
"Full Bright", "Alt Full Bright", "Day Time", "No Fog", "Noclip Cam",
"FOV Changer", "FOV Value", "Anti Vee Pop-ups",
},
Automations = {
"Auto Barnaby", "Auto Swimmy Barnaby On Lobby", "Instant Skillcheck", "Auto Squirm Escape", "Auto Use Vee Remote", "Auto Use Ability", "Auto Hide Connie",
"Auto Use Items", "Auto Use Heal Items", "Auto Use Extraction Items", "Auto Use Stamina Items", "Auto TP Elevator", "Auto TP Elevator Conditions",
"Auto Pick Up Capsules", "Auto Pick Up Heals", "Auto Pick Up Extraction Items",
"Auto Pick Up Tapes", "Auto Pick Up Event Currency", "Auto Pick Up StarPillows",
},
Teleport = {
"TP To Generator", "TP Above Gen", "TP To Elevator", "TP Generator Button", "TP Above Gen Button",
"TP Elevator Button", "Skip Machines With Twisted Near", "Twisted Distance",
},
}
ComponentBuilder.order = ORDER
end
-- ESP StarPillows scanner: so objetos chamados exatamente StarPillow ou StarPillowLocal
do
S.pilL = {}
local started = false
local function pilScan(d)
local n = d.Name
if (n == "StarPillow" or n == "StarPillowLocal") and (d:IsA("BasePart") or d:IsA("Model")) then
local p = d.Parent
if p and (p.Name == "StarPillow" or p.Name == "StarPillowLocal") then return end
if inPlayer(d) then return end
S.pilL[d] = n
end
end
S.startPil = function()
if started then return end
started = true
workspace.DescendantAdded:Connect(pilScan)
S.eachDesc(workspace, pilScan)
end
end
do
local LIST = {
{"Riddance", [[loadstring(game:HttpGet("https://raw.githubusercontent.com/riddance-club/script/refs/heads/main/loader.lua"))()]]},
{"Looey's Circus gui", [[loadstring(game:HttpGet("https://raw.githubusercontent.com/SlasamBr/Looeyayles/refs/heads/main/Deltarune%20script%20trust"))()]]},
{"Yatta's crazy gui", [[loadstring(game:HttpGet("https://raw.githubusercontent.com/BluuGuy-Sure/BluuHead-Dandy-s-World/refs/heads/main/JustThisOnce.lua"))()]]},
{"Boxten sex gui", [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Team-Noxious/Roblox/refs/heads/main/Loader.lua"))({load = "Boxten Sex GUI"})]]},
}
for _, e in ipairs(LIST) do
local name, code = e[1], e[2]
ComponentBuilder:CreateButton("Scripts", {
Name = name,
Callback = function()
local copy = setclipboard or toclipboard or (syn and syn.write_clipboard) or (Clipboard and Clipboard.set)
local ok = copy and pcall(copy, code)
pcall(function()
WindUI:Notify({
Title = name,
Content = ok and "Loadstring copied!" or "Could not copy (executor has no clipboard function)",
Icon = ok and "check" or "x",
Duration = 4,
})
end)
end,
})
end
end
ComponentBuilder:Build()
pcall(function()
WindUI:Notify({Title = "Tisha's Cleaner GUI", Content = "Tisha's Cleaner GUI loaded", Icon = "check", Duration = 6})
end)
