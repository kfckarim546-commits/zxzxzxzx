--!strict
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

-- Замените на свой rbxassetid://ID после загрузки картинки в Creator Hub
local BG_ASSET = "rbxassetid://13565024051"

local State = {
	Open = true,
	Tab = "Visuals",
	ESP = false,
	ESPBox = true,
	ESPTracer = true,
	ESPDist = 350,
	ESPColor = Color3.fromRGB(165, 130, 255),
	VisualAura = true,
	Aim = false,
	AimFOV = 130,
	AimSmooth = 0.25,
	AimPart = "Head",
	Spin = false,
	SpinSpeed = 25,
	TPIndex = 1,
	Invis = false,
	InvisAlpha = 0.75,
	MoneyAmount = 1000,
}

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		(obj :: any)[k] = v
	end
	if parent then obj.Parent = parent end
	return obj
end

local function anim(obj: Instance, t: number, props: { [string]: any })
	TweenService:Create(obj, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- Удаляем старый GUI при повторном запуске скрипта
local oldGui = PlayerGui:FindFirstChild("LiquidVisualStudio")
if oldGui then oldGui:Destroy() end

local Gui = make("ScreenGui", {
	Name = "LiquidVisualStudio",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local FOV = make("Frame", {
	Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2),
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	BackgroundTransparency = 1,
	Visible = false,
}, Gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, FOV)
local FOVStroke = make("UIStroke", { Color = State.ESPColor, Thickness = 1.5, Transparency = 0.3 }, FOV)

local Main = make("Frame", {
	Size = UDim2.fromOffset(560, 380),
	Position = UDim2.fromScale(0.5, 0.5),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.fromRGB(16, 16, 24),
	BackgroundTransparency = 0.18,
	ClipsDescendants = true,
	Visible = true,
}, Gui)
make("UICorner", { CornerRadius = UDim.new(0, 18) }, Main)

local MainStroke = make("UIStroke", { Thickness = 1.6, Transparency = 0.2, Color = Color3.new(1, 1, 1) }, Main)
local StrokeGrad = make("UIGradient", {
	Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 140, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 210, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 130, 200)),
	}),
}, MainStroke)

make("ImageLabel", {
	Size = UDim2.fromScale(1, 1),
	Image = BG_ASSET,
	ImageTransparency = 0.68,
	ScaleType = Enum.ScaleType.Crop,
	BackgroundTransparency = 1,
}, Main)

local Glass = make("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(15, 16, 26),
	BackgroundTransparency = 0.32,
}, Main)
make("UIGradient", {
	Rotation = 45,
	Color = ColorSequence.new(Color3.fromRGB(28, 22, 50), Color3.fromRGB(12, 16, 28)),
}, Glass)

-- Плавное перетаскивание без создания лишних Tween каждый кадр
local dragging = false
local dragStart = Vector3.zero
local startPos = Main.Position

Main.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local d = input.Position - dragStart
		Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
	end
end)

-- Боковое меню
local Side = make("Frame", {
	Size = UDim2.new(0, 150, 1, -24),
	Position = UDim2.fromOffset(12, 12),
	BackgroundColor3 = Color3.new(1, 1, 1),
	BackgroundTransparency = 0.93,
}, Main)
make("UICorner", { CornerRadius = UDim.new(0, 14) }, Side)
make("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.85 }, Side)

make("TextLabel", {
	Size = UDim2.new(1, 0, 0, 42),
	BackgroundTransparency = 1,
	Text = "✦ LIQUID STUDIO",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = Color3.fromRGB(235, 225, 255),
}, Side)

local List = make("ScrollingFrame", {
	Size = UDim2.new(1, -186, 1, -24),
	Position = UDim2.fromOffset(174, 12),
	BackgroundTransparency = 1,
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = Color3.fromRGB(180, 150, 255),
	CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Main)
make("UIListLayout", { Padding = UDim.new(0, 8) }, List)

local Pages: { [string]: { GuiObject } } = {}
local function attach(tab: string, item: GuiObject)
	Pages[tab] = Pages[tab] or {}
	table.insert(Pages[tab], item)
	item.Visible = (State.Tab == tab)
end

local function addToggle(tab: string, label: string, getV: () -> boolean, setV: (boolean) -> ())
	local btn = make("TextButton", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.92,
		Text = "",
		AutoButtonColor = false,
	}, List)
	make("UICorner", { CornerRadius = UDim.new(0, 11) }, btn)
	local st = make("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.88 }, btn)

	make("TextLabel", {
		Size = UDim2.new(1, -60, 1, 0),
		Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1,
		Text = label,
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(240, 240, 250),
	}, btn)

	local pill = make("Frame", {
		Size = UDim2.fromOffset(40, 20),
		Position = UDim2.new(1, -50, 0.5, -10),
		BackgroundColor3 = getV() and Color3.fromRGB(150, 115, 255) or Color3.fromRGB(50, 52, 68),
	}, btn)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, pill)

	local dot = make("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = getV() and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3),
		BackgroundColor3 = Color3.new(1, 1, 1),
	}, pill)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

	btn.MouseButton1Click:Connect(function()
		local nv = not getV()
		setV(nv)
		anim(pill, 0.2, { BackgroundColor3 = nv and Color3.fromRGB(150, 115, 255) or Color3.fromRGB(50, 52, 68) })
		anim(dot, 0.2, { Position = nv and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) })
		anim(st, 0.2, { Transparency = nv and 0.45 or 0.88 })
	end)
	attach(tab, btn)
end

local function addSlider(tab: string, label: string, minV: number, maxV: number, getV: () -> number, setV: (number) -> ())
	local card = make("Frame", {
		Size = UDim2.new(1, -6, 0, 50),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.93,
	}, List)
	make("UICorner", { CornerRadius = UDim.new(0, 11) }, card)

	local txt = make("TextLabel", {
		Size = UDim2.new(1, -24, 0, 22),
		Position = UDim2.fromOffset(12, 4),
		BackgroundTransparency = 1,
		Text = string.format("%s: %.2f", label, getV()),
		TextXAlignment = Enum.TextXAlignment.Left,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(220, 220, 235),
	}, card)

	local bar = make("TextButton", {
		Size = UDim2.new(1, -24, 0, 8),
		Position = UDim2.fromOffset(12, 32),
		BackgroundColor3 = Color3.fromRGB(45, 48, 65),
		Text = "",
		AutoButtonColor = false,
	}, card)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)

	local fill = make("Frame", {
		Size = UDim2.fromScale(math.clamp((getV() - minV) / (maxV - minV), 0, 1), 1),
		BackgroundColor3 = Color3.fromRGB(165, 130, 255),
	}, bar)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, fill)

	local sliding = false
	local function setAt(x: number)
		local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = minV + (maxV - minV) * a
		setV(v)
		fill.Size = UDim2.fromScale(a, 1)
		txt.Text = string.format("%s: %.2f", label, v)
	end

	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = true
			setAt(i.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if sliding and i.UserInputType == Enum.UserInputType.MouseMovement then
			setAt(i.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
	end)
	attach(tab, card)
end

local function addBtn(tab: string, label: string, fn: () -> string?)
	local btn = make("TextButton", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = Color3.fromRGB(145, 110, 255),
		BackgroundTransparency = 0.72,
		Text = label,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false,
	}, List)
	make("UICorner", { CornerRadius = UDim.new(0, 11) }, btn)
	make("UIStroke", { Color = Color3.fromRGB(200, 175, 255), Transparency = 0.5 }, btn)

	btn.MouseButton1Click:Connect(function()
		btn.BackgroundTransparency = 0.45
		local res = fn()
		if res then btn.Text = res end
		task.delay(0.15, function()
			if btn.Parent then anim(btn, 0.2, { BackgroundTransparency = 0.72 }) end
		end)
	end)
	attach(tab, btn)
end

-- Вкладки
local Tabs = { "Visuals", "Aim & Camera", "Movement", "Player & Dev" }
local TabBtns: { [string]: TextButton } = {}
for idx, name in ipairs(Tabs) do
	local tb = make("TextButton", {
		Size = UDim2.new(1, -16, 0, 34),
		Position = UDim2.fromOffset(8, 46 + (idx - 1) * 40),
		BackgroundColor3 = Color3.fromRGB(165, 130, 255),
		BackgroundTransparency = (name == State.Tab) and 0.72 or 1,
		Text = name,
		Font = Enum.Font.GothamSemibold,
		TextSize = 13,
		TextColor3 = Color3.fromRGB(245, 245, 255),
		AutoButtonColor = false,
	}, Side)
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, tb)
	TabBtns[name] = tb

	tb.MouseButton1Click:Connect(function()
		State.Tab = name
		for k, b in pairs(TabBtns) do
			anim(b, 0.18, { BackgroundTransparency = (k == name) and 0.72 or 1 })
		end
		for page, items in pairs(Pages) do
			for _, it in ipairs(items) do
				it.Visible = (page == name)
			end
		end
	end)
end

-- Функции
addToggle("Visuals", "ESP игроков", function() return State.ESP end, function(v) State.ESP = v end)
addToggle("Visuals", "2D Бокс", function() return State.ESPBox end, function(v) State.ESPBox = v end)
addToggle("Visuals", "Трассера", function() return State.ESPTracer end, function(v) State.ESPTracer = v end)
addSlider("Visuals", "Дистанция ESP", 50, 1000, function() return State.ESPDist end, function(v) State.ESPDist = v end)
addBtn("Visuals", "Сменить цвет ESP", function()
	local colors = {
		Color3.fromRGB(165, 130, 255),
		Color3.fromRGB(90, 230, 255),
		Color3.fromRGB(255, 110, 190),
		Color3.fromRGB(120, 255, 170),
	}
	State.ESPColor = colors[math.random(1, #colors)]
	FOVStroke.Color = State.ESPColor
	return nil
end)
addToggle("Visuals", "Визуальный шлейф", function() return State.VisualAura end, function(v) State.VisualAura = v end)

addToggle("Aim & Camera", "Aim Assist (ПКМ)", function() return State.Aim end, function(v)
	State.Aim = v
	FOV.Visible = v
end)
addSlider("Aim & Camera", "Радиус FOV", 40, 350, function() return State.AimFOV end, function(v)
	State.AimFOV = v
	FOV.Size = UDim2.fromOffset(v * 2, v * 2)
end)
addSlider("Aim & Camera", "Плавность", 0.05, 1, function() return State.AimSmooth end, function(v) State.AimSmooth = v end)
addBtn("Aim & Camera", "Цель: Head", function()
	State.AimPart = (State.AimPart == "Head") and "HumanoidRootPart" or "Head"
	return "Цель: " .. State.AimPart
end)

addToggle("Movement", "Вращение (Spin)", function() return State.Spin end, function(v) State.Spin = v end)
addSlider("Movement", "Скорость вращения", 5, 100, function() return State.SpinSpeed end, function(v) State.SpinSpeed = v end)
addBtn("Movement", "Выбрать игрока для ТП", function()
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(others, p) end
	end
	if #others == 0 then return "Игроков нет" end
	State.TPIndex = ((State.TPIndex) % #others) + 1
	return "Цель ТП: " .. others[State.TPIndex].Name
end)
addBtn("Movement", "Телепортироваться", function()
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then table.insert(others, p) end
	end
	local target = others[State.TPIndex]
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local tRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if myRoot and tRoot then
		myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
	end
	return nil
end)

addToggle("Player & Dev", "Невидимость (локально)", function() return State.Invis end, function(v) State.Invis = v end)
addSlider("Player & Dev", "Прозрачность", 0.2, 1, function() return State.InvisAlpha end, function(v) State.InvisAlpha = v end)
addSlider("Player & Dev", "Сумма валюты", 100, 50000, function() return State.MoneyAmount end, function(v) State.MoneyAmount = math.floor(v) end)
addBtn("Player & Dev", "Начислить валюту (тест)", function()
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	if not ls then ls = make("Folder", { Name = "leaderstats" }, LocalPlayer) end
	local cash = ls:FindFirstChild("Cash") or ls:FindFirstChild("Coins") or ls:FindFirstChild("Money")
	if not cash then cash = make("IntValue", { Name = "Cash", Value = 0 }, ls) end
	if cash:IsA("IntValue") or cash:IsA("NumberValue") then
		cash.Value += State.MoneyAmount
	end
	return nil
end)

-- Шлейф персонажа без лишних циклов
local activeTrail: Trail? = nil
local function setupChar(char: Model)
	local root = char:WaitForChild("HumanoidRootPart", 5) :: BasePart?
	if not root then return end
	local a0 = make("Attachment", { Position = Vector3.new(0, 1.4, 0) }, root)
	local a1 = make("Attachment", { Position = Vector3.new(0, -1.4, 0) }, root)
	activeTrail = make("Trail", {
		Attachment0 = a0,
		Attachment1 = a1,
		Lifetime = 0.4,
		LightEmission = 0.75,
		Color = ColorSequence.new(Color3.fromRGB(175, 130, 255), Color3.fromRGB(90, 220, 255)),
		Transparency = NumberSequence.new(0.2, 1),
		Enabled = State.VisualAura,
	}, root)
end

if LocalPlayer.Character then task.spawn(setupChar, LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c) task.spawn(setupChar, c) end)

-- ESP слой
local ESPLayer = make("Folder", { Name = "ESPLayer" }, Gui)
local Cache: { [Player]: { Box: Frame, Stroke: UIStroke, Tracer: Frame, Tag: TextLabel } } = {}

local function getESP(plr: Player)
	if Cache[plr] then return Cache[plr] end
	local box = make("Frame", { BackgroundTransparency = 1, Visible = false }, ESPLayer)
	local stroke = make("UIStroke", { Thickness = 1.6, Color = State.ESPColor }, box)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, box)
	local tag = make("TextLabel", {
		Size = UDim2.new(1, 40, 0, 18),
		Position = UDim2.new(0.5, 0, 0, -20),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextStrokeTransparency = 0.4,
		TextColor3 = Color3.new(1, 1, 1),
	}, box)
	local tracer = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false }, ESPLayer)
	Cache[plr] = { Box = box, Stroke = stroke, Tracer = tracer, Tag = tag }
	return Cache[plr]
end

Players.PlayerRemoving:Connect(function(plr)
	if Cache[plr] then
		Cache[plr].Box:Destroy()
		Cache[plr].Tracer:Destroy()
		Cache[plr] = nil
	end
end)

-- Основной цикл кадров + вращение рамки
local gradAngle = 0
RunService.RenderStepped:Connect(function(dt)
	Camera = Workspace.CurrentCamera or Camera
	if not Camera then return end

	gradAngle = (gradAngle + 35 * dt) % 360
	StrokeGrad.Rotation = gradAngle

	if activeTrail and activeTrail.Parent then
		activeTrail.Enabled = State.VisualAura
	end

	local vp = Camera.ViewportSize
	local origin = Vector2.new(vp.X * 0.5, vp.Y)
	local mouse = UserInputService:GetMouseLocation()
	FOV.Position = UDim2.fromOffset(mouse.X, mouse.Y)

	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart") :: BasePart?
	if myChar and myRoot then
		if State.Spin then
			myRoot.CFrame = myRoot.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed * 60 * dt), 0)
		end
		for _, d in ipairs(myChar:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
				d.LocalTransparencyModifier = State.Invis and State.InvisAlpha or 0
			end
		end
	end

	local best: BasePart? = nil
	local bestMag = State.AimFOV

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local o = getESP(plr)
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if root and hum and hum.Health > 0 then
				local dist = (root.Position - Camera.CFrame.Position).Magnitude
				local sp, vis = Camera:WorldToViewportPoint(root.Position)

				if State.ESP and vis and dist <= State.ESPDist then
					local sc = 1000 / math.max(sp.Z, 1)
					local w, h = sc * 1.9, sc * 3.1
					o.Box.Visible = State.ESPBox
					o.Box.Size = UDim2.fromOffset(w, h)
					o.Box.Position = UDim2.fromOffset(sp.X - w * 0.5, sp.Y - h * 0.5)
					o.Stroke.Color = State.ESPColor
					o.Tag.Text = string.format("%s [%dm]", plr.Name, math.floor(dist))

					if State.ESPTracer then
						local tVec = Vector2.new(sp.X, sp.Y + h * 0.5)
						local diff = tVec - origin
						o.Tracer.Visible = true
						o.Tracer.BackgroundColor3 = State.ESPColor
						o.Tracer.Size = UDim2.fromOffset(diff.Magnitude, 1.5)
						o.Tracer.Position = UDim2.fromOffset((origin.X + tVec.X) * 0.5, (origin.Y + tVec.Y) * 0.5)
						o.Tracer.Rotation = math.deg(math.atan2(diff.Y, diff.X))
					else
						o.Tracer.Visible = false
					end
				else
					o.Box.Visible = false
					o.Tracer.Visible = false
				end

				local part = char:FindFirstChild(State.AimPart) :: BasePart?
				if State.Aim and part then
					local ap, avis = Camera:WorldToViewportPoint(part.Position)
					if avis then
						local m = (Vector2.new(ap.X, ap.Y) - mouse).Magnitude
						if m < bestMag then
							bestMag = m
							best = part
						end
					end
				end
			else
				o.Box.Visible = false
				o.Tracer.Visible = false
			end
		end
	end

	if State.Aim and best and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		local goal = CFrame.lookAt(Camera.CFrame.Position, best.Position)
		Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(State.AimSmooth * 60 * dt, 0.05, 1))
	end
end)

-- Открыть / скрыть меню (RightShift или K)
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.K then
		State.Open = not State.Open
		if State.Open then
			Main.Visible = true
			Main.Size = UDim2.fromOffset(510, 340)
			anim(Main, 0.2, { Size = UDim2.fromOffset(560, 380), BackgroundTransparency = 0.18 })
		else
			anim(Main, 0.16, { Size = UDim2.fromOffset(510, 340), BackgroundTransparency = 1 })
			task.delay(0.16, function()
				if not State.Open then Main.Visible = false end
			end)
		end
	end
end)
