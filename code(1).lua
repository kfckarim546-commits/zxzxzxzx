if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PGui = LP:WaitForChild("PlayerGui")
local Cam = Workspace.CurrentCamera or Workspace:WaitForChild("Camera")

local BG_ASSET = "rbxassetid://13565024051"

local S = {
	Open = true, Tab = "Visuals",
	ESP = false, Box = true, Tracer = true, Dist = 350, Color = Color3.fromRGB(165, 130, 255), Aura = true,
	Aim = false, FOV = 130, Smooth = 0.25, Part = "Head",
	Spin = false, SpinSpeed = 25, TPIdx = 1,
	Invis = false, Alpha = 0.75, Money = 1000,
}

local function mk(cls, props, parent)
	local o = Instance.new(cls)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function tw(o, t, props)
	TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

if PGui:FindFirstChild("LiquidVisualStudio") then PGui.LiquidVisualStudio:Destroy() end

local Gui = mk("ScreenGui", { Name = "LiquidVisualStudio", ResetOnSpawn = false, IgnoreGuiInset = true }, PGui)

-- Кнопка открытия/закрытия на экране (работает даже без клавиш)
local ToggleBtn = mk("TextButton", {
	Size = UDim2.fromOffset(110, 32), Position = UDim2.fromOffset(16, 16),
	BackgroundColor3 = Color3.fromRGB(25, 22, 40), BackgroundTransparency = 0.2,
	Text = "✦ Menu", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.new(1, 1, 1),
}, Gui)
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, ToggleBtn)
mk("UIStroke", { Color = Color3.fromRGB(170, 135, 255), Thickness = 1.4 }, ToggleBtn)

local FOV = mk("Frame", {
	Size = UDim2.fromOffset(S.FOV * 2, S.FOV * 2), AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false,
}, Gui)
mk("UICorner", { CornerRadius = UDim.new(1, 0) }, FOV)
local FOVStroke = mk("UIStroke", { Color = S.Color, Thickness = 1.5, Transparency = 0.3 }, FOV)

local Main = mk("Frame", {
	Size = UDim2.fromOffset(550, 370), Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(16, 16, 24),
	BackgroundTransparency = 0.18, ClipsDescendants = true, Visible = S.Open,
}, Gui)
mk("UICorner", { CornerRadius = UDim.new(0, 18) }, Main)

local StrokeGrad = mk("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 210, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 130, 200)),
	}),
}, mk("UIStroke", { Thickness = 1.6, Transparency = 0.2, Color = Color3.new(1, 1, 1) }, Main))

mk("ImageLabel", {
	Size = UDim2.fromScale(1, 1), Image = BG_ASSET, ImageTransparency = 0.68,
	ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1,
}, Main)

mk("UIGradient", {
	Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(28, 22, 50), Color3.fromRGB(12, 16, 28)),
}, mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(15, 16, 26), BackgroundTransparency = 0.32 }, Main))

local drag, dStart, sPos = false, Vector3.zero, Main.Position
Main.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then drag, dStart, sPos = true, i.Position, Main.Position end
end)
UIS.InputChanged:Connect(function(i)
	if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
		local d = i.Position - dStart
		Main.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
end)

local Side = mk("Frame", {
	Size = UDim2.new(0, 145, 1, -24), Position = UDim2.fromOffset(12, 12),
	BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93,
}, Main)
mk("UICorner", { CornerRadius = UDim.new(0, 14) }, Side)
mk("TextLabel", {
	Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "✦ LIQUID STUDIO",
	Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromRGB(235, 225, 255),
}, Side)

local List = mk("ScrollingFrame", {
	Size = UDim2.new(1, -180, 1, -24), Position = UDim2.fromOffset(168, 12),
	BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Main)
mk("UIListLayout", { Padding = UDim.new(0, 8) }, List)

local Pages, TabBtns = {}, {}
local function addPage(tab, obj)
	Pages[tab] = Pages[tab] or {}
	table.insert(Pages[tab], obj)
	obj.Visible = (S.Tab == tab)
end

local function addToggle(tab, txt, getV, setV)
	local b = mk("TextButton", {
		Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false,
	}, List)
	mk("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	mk("TextLabel", {
		Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
		Text = txt, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium,
		TextSize = 13, TextColor3 = Color3.fromRGB(240, 240, 250),
	}, b)
	local pill = mk("Frame", {
		Size = UDim2.fromOffset(38, 20), Position = UDim2.new(1, -48, 0.5, -10),
		BackgroundColor3 = getV() and Color3.fromRGB(150, 115, 255) or Color3.fromRGB(50, 52, 68),
	}, b)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)
	local dot = mk("Frame", {
		Size = UDim2.fromOffset(14, 14), Position = getV() and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, pill)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
	b.MouseButton1Click:Connect(function()
		local nv = not getV()
		setV(nv)
		tw(pill, 0.18, { BackgroundColor3 = nv and Color3.fromRGB(150, 115, 255) or Color3.fromRGB(50, 52, 68) })
		tw(dot, 0.18, { Position = nv and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3) })
	end)
	addPage(tab, b)
end

local function addSlider(tab, txt, mn, mx, getV, setV)
	local c = mk("Frame", {
		Size = UDim2.new(1, -6, 0, 48), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.93,
	}, List)
	mk("UICorner", { CornerRadius = UDim.new(0, 10) }, c)
	local lbl = mk("TextLabel", {
		Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 4), BackgroundTransparency = 1,
		Text = string.format("%s: %.2f", txt, getV()), TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.fromRGB(220, 220, 235),
	}, c)
	local bar = mk("TextButton", {
		Size = UDim2.new(1, -20, 0, 8), Position = UDim2.fromOffset(10, 30),
		BackgroundColor3 = Color3.fromRGB(45, 48, 65), Text = "", AutoButtonColor = false,
	}, c)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	local fill = mk("Frame", {
		Size = UDim2.fromScale(math.clamp((getV() - mn) / (mx - mn), 0, 1), 1),
		BackgroundColor3 = Color3.fromRGB(165, 130, 255),
	}, bar)
	mk("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)
	local hold = false
	local function move(x)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = mn + (mx - mn) * a
		setV(v)
		fill.Size = UDim2.fromScale(a, 1)
		lbl.Text = string.format("%s: %.2f", txt, v)
	end
	bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then hold = true; move(i.Position.X) end end)
	UIS.InputChanged:Connect(function(i) if hold and i.UserInputType == Enum.UserInputType.MouseMovement then move(i.Position.X) end end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then hold = false end end)
	addPage(tab, c)
end

local function addBtn(tab, txt, fn)
	local b = mk("TextButton", {
		Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = Color3.fromRGB(145, 110, 255),
		BackgroundTransparency = 0.72, Text = txt, Font = Enum.Font.GothamBold,
		TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
	}, List)
	mk("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	b.MouseButton1Click:Connect(function()
		local r = fn()
		if r then b.Text = r end
	end)
	addPage(tab, b)
end

local Tabs = { "Visuals", "Aim & Camera", "Movement", "Player & Dev" }
for idx, name in ipairs(Tabs) do
	local tb = mk("TextButton", {
		Size = UDim2.new(1, -16, 0, 32), Position = UDim2.fromOffset(8, 44 + (idx - 1) * 38),
		BackgroundColor3 = Color3.fromRGB(165, 130, 255), BackgroundTransparency = (name == S.Tab) and 0.72 or 1,
		Text = name, Font = Enum.Font.GothamSemibold, TextSize = 12, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
	}, Side)
	mk("UICorner", { CornerRadius = UDim.new(0, 9) }, tb)
	TabBtns[name] = tb
	tb.MouseButton1Click:Connect(function()
		S.Tab = name
		for k, btn in pairs(TabBtns) do tw(btn, 0.15, { BackgroundTransparency = (k == name) and 0.72 or 1 }) end
		for p, items in pairs(Pages) do for _, it in ipairs(items) do it.Visible = (p == name) end end
	end)
end

addToggle("Visuals", "ESP игроков", function() return S.ESP end, function(v) S.ESP = v end)
addToggle("Visuals", "2D Бокс", function() return S.Box end, function(v) S.Box = v end)
addToggle("Visuals", "Трассера", function() return S.Tracer end, function(v) S.Tracer = v end)
addSlider("Visuals", "Дистанция ESP", 50, 1000, function() return S.Dist end, function(v) S.Dist = v end)
addBtn("Visuals", "Сменить цвет ESP", function()
	local pal = { Color3.fromRGB(165, 130, 255), Color3.fromRGB(90, 230, 255), Color3.fromRGB(255, 110, 190), Color3.fromRGB(120, 255, 170) }
	S.Color = pal[math.random(1, #pal)]
	FOVStroke.Color = S.Color
	return nil
end)
addToggle("Visuals", "Визуальный шлейф", function() return S.Aura end, function(v) S.Aura = v end)

addToggle("Aim & Camera", "Aim Assist (ПКМ)", function() return S.Aim end, function(v) S.Aim = v; FOV.Visible = v end)
addSlider("Aim & Camera", "Радиус FOV", 40, 350, function() return S.FOV end, function(v) S.FOV = v; FOV.Size = UDim2.fromOffset(v * 2, v * 2) end)
addSlider("Aim & Camera", "Плавность", 0.05, 1, function() return S.Smooth end, function(v) S.Smooth = v end)
addBtn("Aim & Camera", "Цель: Head", function() S.Part = (S.Part == "Head") and "HumanoidRootPart" or "Head"; return "Цель: " .. S.Part end)

addToggle("Movement", "Вращение (Spin)", function() return S.Spin end, function(v) S.Spin = v end)
addSlider("Movement", "Скорость Spin", 5, 100, function() return S.SpinSpeed end, function(v) S.SpinSpeed = v end)
addBtn("Movement", "Выбрать игрока для ТП", function()
	local t = {}
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p) end end
	if #t == 0 then return "Игроков нет" end
	S.TPIdx = (S.TPIdx % #t) + 1
	return "Цель ТП: " .. t[S.TPIdx].Name
end)
addBtn("Movement", "Телепортироваться", function()
	local t = {}
	for _, p in ipairs(Players:GetPlayers()) do if p ~= LP then table.insert(t, p) end end
	local target = t[S.TPIdx]
	local mr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	local tr = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
	if mr and tr then mr.CFrame = tr.CFrame * CFrame.new(0, 0, 3) end
	return nil
end)

addToggle("Player & Dev", "Невидимость (локально)", function() return S.Invis end, function(v) S.Invis = v end)
addSlider("Player & Dev", "Прозрачность", 0.2, 1, function() return S.Alpha end, function(v) S.Alpha = v end)
addSlider("Player & Dev", "Сумма валюты", 100, 50000, function() return S.Money end, function(v) S.Money = math.floor(v) end)
addBtn("Player & Dev", "Начислить валюту (тест)", function()
	local ls = LP:FindFirstChild("leaderstats") or mk("Folder", { Name = "leaderstats" }, LP)
	local cash = ls:FindFirstChild("Cash") or ls:FindFirstChild("Coins") or ls:FindFirstChild("Money") or mk("IntValue", { Name = "Cash", Value = 0 }, ls)
	if cash:IsA("IntValue") or cash:IsA("NumberValue") then cash.Value += S.Money end
	return nil
end)

local trail
local function setupTrail(char)
	local root = char:WaitForChild("HumanoidRootPart", 5)
	if not root then return end
	local a0 = mk("Attachment", { Position = Vector3.new(0, 1.4, 0) }, root)
	local a1 = mk("Attachment", { Position = Vector3.new(0, -1.4, 0) }, root)
	trail = mk("Trail", {
		Attachment0 = a0, Attachment1 = a1, Lifetime = 0.4, LightEmission = 0.75,
		Color = ColorSequence.new(Color3.fromRGB(175, 130, 255), Color3.fromRGB(90, 220, 255)),
		Transparency = NumberSequence.new(0.2, 1), Enabled = S.Aura,
	}, root)
end
if LP.Character then task.spawn(setupTrail, LP.Character) end
LP.CharacterAdded:Connect(function(c) task.spawn(setupTrail, c) end)

local ESPLayer = mk("Folder", { Name = "ESPLayer" }, Gui)
local Cache = {}
local function getESP(plr)
	if Cache[plr] then return Cache[plr] end
	local box = mk("Frame", { BackgroundTransparency = 1, Visible = false }, ESPLayer)
	local stroke = mk("UIStroke", { Thickness = 1.6, Color = S.Color }, box)
	mk("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
	local tag = mk("TextLabel", {
		Size = UDim2.new(1, 40, 0, 18), Position = UDim2.new(0.5, 0, 0, -20), AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextStrokeTransparency = 0.4, TextColor3 = Color3.new(1, 1, 1),
	}, box)
	local tracer = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false }, ESPLayer)
	Cache[plr] = { Box = box, Stroke = stroke, Tracer = tracer, Tag = tag }
	return Cache[plr]
end
Players.PlayerRemoving:Connect(function(p) if Cache[p] then Cache[p].Box:Destroy(); Cache[p].Tracer:Destroy(); Cache[p] = nil end end)

local rot = 0
RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		Cam = Workspace.CurrentCamera or Cam
		if not Cam then return end
		rot = (rot + 35 * dt) % 360
		StrokeGrad.Rotation = rot
		if trail and trail.Parent then trail.Enabled = S.Aura end

		local vp = Cam.ViewportSize
		local orig = Vector2.new(vp.X * 0.5, vp.Y)
		local mouse = UIS:GetMouseLocation()
		FOV.Position = UDim2.fromOffset(mouse.X, mouse.Y)

		local mc = LP.Character
		local mr = mc and mc:FindFirstChild("HumanoidRootPart")
		if mc and mr then
			if S.Spin then mr.CFrame = mr.CFrame * CFrame.Angles(0, math.rad(S.SpinSpeed * 60 * dt), 0) end
			for _, d in ipairs(mc:GetDescendants()) do
				if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
					d.LocalTransparencyModifier = S.Invis and S.Alpha or 0
				end
			end
		end

		local best, bestD = nil, S.FOV
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LP then
				local o = getESP(plr)
				local ch = plr.Character
				local rt = ch and ch:FindFirstChild("HumanoidRootPart")
				local hm = ch and ch:FindFirstChildOfClass("Humanoid")
				if rt and hm and hm.Health > 0 then
					local dist = (rt.Position - Cam.CFrame.Position).Magnitude
					local sp, vis = Cam:WorldToViewportPoint(rt.Position)
					if S.ESP and vis and dist <= S.Dist then
						local sc = 1000 / math.max(sp.Z, 1)
						local w, h = sc * 1.9, sc * 3.1
						o.Box.Visible = S.Box; o.Box.Size = UDim2.fromOffset(w, h); o.Box.Position = UDim2.fromOffset(sp.X - w * 0.5, sp.Y - h * 0.5)
						o.Stroke.Color = S.Color; o.Tag.Text = string.format("%s [%dm]", plr.Name, math.floor(dist))
						if S.Tracer then
							local tv = Vector2.new(sp.X, sp.Y + h * 0.5)
							local df = tv - orig
							o.Tracer.Visible = true; o.Tracer.BackgroundColor3 = S.Color
							o.Tracer.Size = UDim2.fromOffset(df.Magnitude, 1.5)
							o.Tracer.Position = UDim2.fromOffset((orig.X + tv.X) * 0.5, (orig.Y + tv.Y) * 0.5)
							o.Tracer.Rotation = math.deg(math.atan2(df.Y, df.X))
						else o.Tracer.Visible = false end
					else o.Box.Visible = false; o.Tracer.Visible = false end

					local aimP = ch:FindFirstChild(S.Part)
					if S.Aim and aimP then
						local ap, avis = Cam:WorldToViewportPoint(aimP.Position)
						if avis then
							local m = (Vector2.new(ap.X, ap.Y) - mouse).Magnitude
							if m < bestD then bestD = m; best = aimP end
						end
					end
				else o.Box.Visible = false; o.Tracer.Visible = false end
			end
		end

		if S.Aim and best and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			Cam.CFrame = Cam.CFrame:Lerp(CFrame.lookAt(Cam.CFrame.Position, best.Position), math.clamp(S.Smooth * 60 * dt, 0.05, 1))
		end
	end)
end)

local function setOpen(v)
	S.Open = v
	Main.Visible = v
end
ToggleBtn.MouseButton1Click:Connect(function() setOpen(not S.Open) end)
UIS.InputBegan:Connect(function(i, gp)
	if not gp and (i.KeyCode == Enum.KeyCode.RightShift or i.KeyCode == Enum.KeyCode.K) then setOpen(not S.Open) end
end)
