--[[
  RAILSIDE ADMIN PANEL  (Material 3)
  Один файл, вставить ДВА раза с одинаковым кодом:
    1) ServerScriptService                 -> Script
    2) StarterPlayer > StarterPlayerScripts -> LocalScript
  Game Settings > Security > Enable Studio Access to API Services (для пресетов).
  Открыть / закрыть: RightShift или круглая кнопка слева.
]]

local ADMINS = {
	-- [123456789] = true,   -- UserId других админов
}
local DEFAULT_WALLPAPER = "" -- сюда ID картинки, загруженной в Roblox, например "1234567890"

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local REMOTE_NAME = "RailsideAdminRemote"

---------------------------------------------------------------- SERVER
if RunService:IsServer() then
	local DSS = game:GetService("DataStoreService")
	local okStore, store = pcall(function() return DSS:GetDataStore("RailsideAdminPresets_v1") end)

	local function isAdmin(p)
		if RunService:IsStudio() or ADMINS[p.UserId] then return true end
		if game.CreatorType == Enum.CreatorType.User then return p.UserId == game.CreatorId end
		local ok, rank = pcall(function() return p:GetRankInGroup(game.CreatorId) end)
		return ok and rank == 255
	end

	if RS:FindFirstChild(REMOTE_NAME) then
		warn("[Railside] серверная часть уже запущена, удали лишнюю копию Script")
		return
	end
	local remote = Instance.new("RemoteFunction")
	remote.Name = REMOTE_NAME

	local function rootOf(p)
		return p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	end

	remote.OnServerInvoke = function(player, action, a, b)
		if not isAdmin(player) then return false, "no access" end
		if action == "auth" then return true end

		if action == "save" or action == "load" or action == "delete" then
			if type(a) ~= "number" or a ~= math.floor(a) or a < 1 or a > 5 then return false, "bad slot" end
			if not okStore then return false, "DataStore unavailable" end
			local key = player.UserId .. "_" .. a
			local ok, res = pcall(function()
				if action == "save" then
					if type(b) ~= "table" then error("bad data") end
					store:SetAsync(key, b)
					return true
				elseif action == "delete" then
					store:RemoveAsync(key)
					return true
				end
				return (store:GetAsync(key))
			end)
			if not ok then return false, tostring(res) end
			if res == nil then return false, "empty" end
			return true, res
		end

		if typeof(a) ~= "Instance" or not a:IsA("Player") or a.Parent ~= Players then
			return false, "player not found"
		end
		local char = a.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root, myRoot = rootOf(a), rootOf(player)
		if action == "kick" then
			a:Kick("Kicked by Railside admin")
		elseif action == "bring" and root and myRoot then
			if hum then hum.Sit = false end
			char:PivotTo(myRoot.CFrame * CFrame.new(0, 0, -5))
		elseif action == "heal" and hum then
			hum.Health = hum.MaxHealth
		elseif action == "freeze" and root then
			root.Anchored = not root.Anchored
		elseif action == "respawn" then
			a:LoadCharacter()
		else
			return false, "unavailable"
		end
		return true
	end
	remote.Parent = RS
	return
end

---------------------------------------------------------------- CLIENT
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local lp = Players.LocalPlayer
local remote = RS:WaitForChild(REMOTE_NAME, 15)
if not remote or not remote:InvokeServer("auth") then return end
if not script:IsDescendantOf(lp:WaitForChild("PlayerScripts")) then
	warn("[Railside] LocalScript должен лежать в StarterPlayer > StarterPlayerScripts")
	return
end
if lp:GetAttribute("RailsideLoaded") then
	warn("[Railside] панель уже запущена, удали лишнюю копию LocalScript")
	return
end
lp:SetAttribute("RailsideLoaded", true)

local DEFAULTS = {
	lang = "ru", hue = 0.75, sat = 0.55, dark = true,
	alpha = 0.08, corner = 24, anim = true, animSpeed = 1,
	wallpaper = DEFAULT_WALLPAPER, wallOn = true, wallDim = 0.55,
	sound = 1, customSound = "", volume = 0.4,
	esp = false, box = true, boxFill = false, thick = 2, names = true, health = true,
	dist = true, tracers = true, tracerFrom = 1, chams = false, chamsAlpha = 0.6,
	espHue = 0.0, teamColor = false, hideTeam = false, maxDist = 2000, textSize = 13,
	trains = false, trainWord = "train", trainHue = 0.12,
	fly = false, flySpeed = 80, speedOn = false, speed = 40, jumpOn = false, jump = 90,
	noclip = false, infJump = false, clickTp = false,
	fovOn = false, fov = 90, zoom = 128,
	bright = false, timeOn = false, time = 14, noFog = false, gravOn = false, grav = 196,
}
local S = table.clone(DEFAULTS)

local function L(ru, en) if S.lang == "ru" then return ru end return en end
local C = {}
local function palette()
	local h, s = S.hue, S.sat
	if S.dark then
		C.bg = Color3.fromHSV(h, s * 0.25, 0.09)
		C.card = Color3.fromHSV(h, s * 0.28, 0.16)
		C.high = Color3.fromHSV(h, s * 0.3, 0.24)
		C.primary = Color3.fromHSV(h, s * 0.6, 1)
		C.onPrimary = Color3.fromHSV(h, s, 0.25)
		C.text = Color3.fromHSV(h, 0.06, 0.95)
		C.sub = Color3.fromHSV(h, 0.12, 0.72)
	else
		C.bg = Color3.fromHSV(h, s * 0.06, 0.99)
		C.card = Color3.fromHSV(h, s * 0.12, 0.95)
		C.high = Color3.fromHSV(h, s * 0.2, 0.89)
		C.primary = Color3.fromHSV(h, s, 0.58)
		C.onPrimary = Color3.new(1, 1, 1)
		C.text = Color3.fromHSV(h, 0.25, 0.12)
		C.sub = Color3.fromHSV(h, 0.2, 0.35)
	end
end

local SOUNDS = {
	{ "Click", "rbxasset://sounds/clickfast.wav" },
	{ "Switch", "rbxasset://sounds/switch.wav" },
	{ "Button", "rbxasset://sounds/button.wav" },
	{ "Ping", "rbxasset://sounds/electronicpingshort.wav" },
	{ "Custom ID", "" },
	{ "Off", "" },
}
local function assetId(v)
	local n = tostring(v):match("%d+")
	return n and ("rbxassetid://" .. n) or ""
end
local snd = Instance.new("Sound")
snd.Name = "RailsideClick"
snd.Parent = SoundService
local function click()
	local id = SOUNDS[S.sound] and SOUNDS[S.sound][2] or ""
	if S.sound == 5 then id = assetId(S.customSound) end
	if id == "" then return end
	snd.SoundId = id
	snd.Volume = S.volume
	SoundService:PlayLocalSound(snd)
end

local function new(class, props, parent)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) return new("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function tween(o, t, props)
	if not S.anim then
		for k, v in pairs(props) do o[k] = v end
		return
	end
	TS:Create(o, TweenInfo.new(t / S.animSpeed, Enum.EasingStyle.Quint), props):Play()
end

local gui = new("ScreenGui", { Name = "RailsideAdmin", ResetOnSpawn = false, DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, lp:WaitForChild("PlayerGui"))
local espGui = new("ScreenGui", { Name = "RailsideESP", ResetOnSpawn = false, IgnoreGuiInset = true,
	DisplayOrder = 90 }, lp.PlayerGui)

local win, pages, preview, toast
local currentTab, visible = 1, true
local winPos = UDim2.fromScale(0.43, 0.5)
local drag, slide = nil, nil
local build

local function notify(msg)
	if not toast then return end
	local t = toast
	t.Text = "  " .. msg .. "  "
	t.Visible = true
	task.delay(2.5, function() if t.Parent then t.Visible = false end end)
end
local function call(action, a, b)
	local ok, good, res = pcall(function() return remote:InvokeServer(action, a, b) end)
	if not ok then notify(tostring(good)) return false end
	if not good then notify(tostring(res)) return false end
	return true, res
end

local function press(btn, fn)
	local sc = new("UIScale", {}, btn)
	btn.Activated:Connect(function()
		click()
		if S.anim then
			sc.Scale = 0.93
			tween(sc, 0.35, { Scale = 1 })
		end
		fn()
	end)
end

---------------------------------------------------------------- widgets
local order = 0
local function row(page, h)
	order = order + 1
	local f = new("Frame", { Size = UDim2.new(1, -8, 0, h), BackgroundColor3 = C.card,
		BackgroundTransparency = S.alpha, LayoutOrder = order }, page)
	round(f, math.min(S.corner, 18))
	return f
end
local function label(parent, text, props)
	local t = new("TextLabel", { BackgroundTransparency = 1, Text = text, TextColor3 = C.text,
		Font = Enum.Font.GothamMedium, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -90, 1, 0) }, parent)
	for k, v in pairs(props or {}) do t[k] = v end
	return t
end
local function section(page, text)
	local f = row(page, 28)
	f.BackgroundTransparency = 1
	label(f, text, { TextColor3 = C.primary, Font = Enum.Font.GothamBold, TextSize = 13 })
end
local function toggle(page, text, key)
	local f = row(page, 48)
	label(f, text)
	local b = new("TextButton", { Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(52, 32) }, f)
	round(b, 16)
	local st = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2, Color = C.sub }, b)
	local k = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5) }, b)
	round(k, 16)
	local function draw()
		local on = S[key]
		st.Enabled = not on
		tween(b, 0.25, { BackgroundColor3 = on and C.primary or C.high })
		tween(k, 0.25, { Position = UDim2.new(0, on and 36 or 16, 0.5, 0),
			Size = UDim2.fromOffset(on and 24 or 16, on and 24 or 16),
			BackgroundColor3 = on and C.onPrimary or C.sub })
	end
	draw()
	press(b, function() S[key] = not S[key] draw() end)
end
local function slider(page, text, key, min, max, step, onRelease)
	local f = row(page, 64)
	local t = label(f, "", { Size = UDim2.new(1, -32, 0, 32) })
	local hit = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Position = UDim2.new(0, 20, 0, 28), Size = UDim2.new(1, -40, 0, 32) }, f)
	local track = new("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 8), BackgroundColor3 = C.high }, hit)
	round(track, 4)
	local fill = new("Frame", { BackgroundColor3 = C.primary }, track)
	round(fill, 4)
	local knob = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 28),
		BackgroundColor3 = C.primary }, hit)
	round(knob, 3)
	local function draw()
		local p = math.clamp((S[key] - min) / (max - min), 0, 1)
		fill.Size = UDim2.fromScale(p, 1)
		knob.Position = UDim2.fromScale(p, 0.5)
		t.Text = text .. ":  " .. tostring(math.floor(S[key] * 100 + 0.5) / 100)
	end
	draw()
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			click()
			page.ScrollingEnabled = false
			slide = { done = function() page.ScrollingEnabled = true if onRelease then onRelease() end end,
				move = function(x)
					local p = math.clamp((x - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1)
					local v = min + (max - min) * p
					S[key] = math.clamp(math.floor(v / step + 0.5) * step, min, max)
					draw()
				end }
			slide.move(i.Position.X)
		end
	end)
end
local function button(page, text, fn)
	local f = row(page, 44)
	f.BackgroundTransparency = 1
	local b = new("TextButton", { Text = text, AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.primary, TextColor3 = C.onPrimary, Font = Enum.Font.GothamBold, TextSize = 14 }, f)
	round(b, math.min(S.corner, 22))
	press(b, fn)
	return b
end
local function choice(page, text, key, names, onChange)
	if not names[S[key]] then S[key] = 1 end
	local b
	b = button(page, text .. ":  " .. names[S[key]], function()
		S[key] = S[key] % #names + 1
		b.Text = text .. ":  " .. names[S[key]]
		if onChange then onChange() end
	end)
end
local function input(page, text, key, onChange)
	local f = row(page, 74)
	label(f, text, { Size = UDim2.new(1, -32, 0, 30) })
	local box = new("TextBox", { Text = tostring(S[key]), ClearTextOnFocus = false, PlaceholderText = "...",
		Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 34), BackgroundColor3 = C.high,
		TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 14 }, f)
	round(box, 12)
	box.FocusLost:Connect(function()
		S[key] = box.Text
		if onChange then onChange() end
	end)
end
local function hues(page, text, key, onPick)
	local f = row(page, 78)
	label(f, text, { Size = UDim2.new(1, -32, 0, 32) })
	for n = 0, 9 do
		local b = new("TextButton", { Text = "", AutoButtonColor = false,
			Position = UDim2.new(n / 10, 8, 0, 36), Size = UDim2.new(0.1, -8, 0, 30),
			BackgroundColor3 = Color3.fromHSV(n / 10, 0.75, 0.95) }, f)
		round(b, 15)
		local st = new("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 2,
			Color = C.text, Enabled = math.abs(S[key] - n / 10) < 0.01 }, b)
		press(b, function()
			S[key] = n / 10
			for _, c in ipairs(f:GetChildren()) do
				local s2 = c:FindFirstChildOfClass("UIStroke")
				if s2 then s2.Enabled = false end
			end
			st.Enabled = true
			if onPick then onPick() end
		end)
	end
end

---------------------------------------------------------------- pages
local selected, spectating = nil, nil
local function rebuild() task.defer(function() build() end) end

local tabs = {
	{ "👁", "ESP", "ESP", function(p)
		section(p, L("ОСНОВНОЕ", "GENERAL"))
		toggle(p, "ESP", "esp")
		toggle(p, L("Скрыть свою команду", "Hide my team"), "hideTeam")
		slider(p, L("Макс. дистанция", "Max distance"), "maxDist", 100, 10000, 100)
		section(p, "BOX")
		toggle(p, "Box", "box")
		toggle(p, L("Заливка", "Fill"), "boxFill")
		slider(p, L("Толщина линий", "Line thickness"), "thick", 1, 5, 1)
		section(p, "TRACERS")
		toggle(p, "Tracers", "tracers")
		choice(p, L("Начало линии", "Origin"), "tracerFrom", { L("Низ", "Bottom"), L("Центр", "Center"), L("Верх", "Top") })
		section(p, L("ИНФО", "INFO"))
		toggle(p, L("Имена", "Names"), "names")
		toggle(p, L("Здоровье", "Health"), "health")
		toggle(p, L("Дистанция", "Distance"), "dist")
		slider(p, L("Размер текста", "Text size"), "textSize", 9, 22, 1)
		section(p, "CHAMS")
		toggle(p, "Chams", "chams")
		slider(p, L("Прозрачность chams", "Chams transparency"), "chamsAlpha", 0, 1, 0.05)
		section(p, L("ЦВЕТ", "COLOR"))
		toggle(p, L("Цвет команды", "Team color"), "teamColor")
		hues(p, L("Цвет ESP", "ESP color"), "espHue")
	end },
	{ "🚆", "Поезда", "Trains", function(p)
		section(p, L("ПОДСВЕТКА ПОЕЗДОВ", "TRAIN HIGHLIGHT"))
		toggle(p, L("Подсвечивать поезда", "Highlight trains"), "trains")
		input(p, L("Часть имени модели поезда", "Part of train model name"), "trainWord")
		hues(p, L("Цвет", "Color"), "trainHue")
	end },
	{ "🏃", "Движение", "Movement", function(p)
		section(p, "FLY")
		toggle(p, "Fly (WASD, Space, Ctrl)", "fly")
		slider(p, L("Скорость полёта", "Fly speed"), "flySpeed", 10, 500, 5)
		section(p, "SPEED / JUMP")
		toggle(p, "Speed", "speedOn")
		slider(p, "WalkSpeed", "speed", 16, 300, 1)
		toggle(p, L("Сила прыжка", "Jump power"), "jumpOn")
		slider(p, "JumpPower", "jump", 50, 400, 5)
		section(p, L("ДРУГОЕ", "OTHER"))
		toggle(p, "Noclip", "noclip")
		toggle(p, L("Бесконечный прыжок", "Infinite jump"), "infJump")
		toggle(p, L("Телепорт: Ctrl + клик", "Teleport: Ctrl + click"), "clickTp")
	end },
	{ "👥", "Игроки", "Players", function(p)
		section(p, L("ВЫБРАН: ", "SELECTED: ") .. (selected and selected.Parent and selected.Name or "-"))
		local function act(text, fn)
			button(p, text, function()
				if selected and selected.Parent then fn(selected) else notify(L("Выбери игрока", "Select a player")) end
			end)
		end
		act(L("Следить камерой", "Spectate"), function(t) spectating = t end)
		button(p, L("Перестать следить", "Stop spectating"), function()
			spectating = nil
			local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if h then workspace.CurrentCamera.CameraSubject = h end
		end)
		act(L("ТП к игроку", "Go to player"), function(t)
			if t.Character and lp.Character then lp.Character:PivotTo(t.Character:GetPivot() * CFrame.new(0, 0, 5)) end
		end)
		act(L("ТП игрока ко мне", "Bring"), function(t) call("bring", t) end)
		act(L("Вылечить", "Heal"), function(t) call("heal", t) end)
		act(L("Заморозить / разморозить", "Freeze / unfreeze"), function(t) call("freeze", t) end)
		act("Respawn", function(t) call("respawn", t) end)
		local armed
		act("Kick", function(t)
			if armed == t then call("kick", t) armed = nil
			else armed = t notify(L("Нажми ещё раз для кика", "Press again to kick")) end
		end)
		section(p, L("СПИСОК", "LIST"))
		for _, pl in ipairs(Players:GetPlayers()) do
			button(p, pl.DisplayName .. "  @" .. pl.Name, function() selected = pl rebuild() end)
		end
		button(p, L("Обновить список", "Refresh list"), rebuild)
	end },
	{ "🎥", "Камера", "Camera", function(p)
		section(p, L("КАМЕРА", "CAMERA"))
		toggle(p, L("Свой FOV", "Custom FOV"), "fovOn")
		slider(p, "FOV", "fov", 30, 120, 1)
		slider(p, L("Макс. отдаление", "Max zoom"), "zoom", 20, 1000, 10)
	end },
	{ "🌍", "Мир", "World", function(p)
		section(p, L("ТОЛЬКО У ТЕБЯ НА ЭКРАНЕ", "LOCAL ONLY"))
		toggle(p, "Fullbright", "bright")
		toggle(p, L("Убрать туман", "No fog"), "noFog")
		toggle(p, L("Своё время суток", "Custom time"), "timeOn")
		slider(p, L("Время", "Time"), "time", 0, 24, 0.25)
		toggle(p, L("Своя гравитация", "Custom gravity"), "gravOn")
		slider(p, L("Гравитация", "Gravity"), "grav", 0, 400, 2)
	end },
	{ "🎨", "Стиль", "Style", function(p)
		section(p, "MATERIAL 3")
		hues(p, L("Цвет интерфейса", "Interface color"), "hue", rebuild)
		slider(p, L("Насыщенность", "Saturation"), "sat", 0, 1, 0.05, rebuild)
		toggle(p, L("Тёмная тема", "Dark theme"), "dark")
		button(p, L("Применить тему", "Apply theme"), rebuild)
		section(p, L("ОКНО", "WINDOW"))
		slider(p, L("Прозрачность", "Transparency"), "alpha", 0, 0.8, 0.02, rebuild)
		slider(p, L("Скругление", "Corner radius"), "corner", 0, 48, 2, rebuild)
		section(p, L("АНИМАЦИИ", "ANIMATIONS"))
		toggle(p, L("Анимации нажатия", "Press animations"), "anim")
		slider(p, L("Скорость анимаций", "Animation speed"), "animSpeed", 0.5, 3, 0.1)
		section(p, L("ОБОИ", "WALLPAPER"))
		toggle(p, L("Показывать обои", "Show wallpaper"), "wallOn")
		input(p, L("ID твоей картинки из Roblox", "Your Roblox image ID"), "wallpaper", rebuild)
		slider(p, L("Затемнение обоев", "Wallpaper dim"), "wallDim", 0, 1, 0.05, rebuild)
		button(p, L("Обои по умолчанию", "Default wallpaper"), function() S.wallpaper = DEFAULT_WALLPAPER rebuild() end)
		section(p, L("ЗВУК", "SOUND"))
		local names = {}
		for i, s in ipairs(SOUNDS) do names[i] = s[1] end
		choice(p, L("Звук нажатия", "Click sound"), "sound", names, click)
		input(p, L("ID своего звука (для Custom ID)", "Custom sound ID"), "customSound")
		slider(p, L("Громкость", "Volume"), "volume", 0, 1, 0.05)
	end },
	{ "⚙", "Настройки", "Settings", function(p)
		section(p, L("ЯЗЫК", "LANGUAGE"))
		button(p, L("Русский  →  English", "English  →  Русский"), function()
			S.lang = S.lang == "ru" and "en" or "ru"
			rebuild()
		end)
		section(p, L("ПРЕСЕТЫ", "PRESETS"))
		for slot = 1, 5 do
			local f = row(p, 48)
			label(f, L("Пресет ", "Preset ") .. slot)
			local acts = {
				{ "💾", function()
					if call("save", slot, S) then notify(L("Сохранено", "Saved")) end
				end },
				{ "📂", function()
					local ok, data = call("load", slot)
					if ok and type(data) == "table" then
						for k, d in pairs(DEFAULTS) do
							if type(data[k]) == type(d) then S[k] = data[k] else S[k] = d end
						end
						rebuild()
					end
				end },
				{ "🗑", function()
					if call("delete", slot) then notify(L("Удалено", "Deleted")) end
				end },
			}
			for n, a in ipairs(acts) do
				local b = new("TextButton", { Text = a[1], AutoButtonColor = false, TextSize = 17,
					AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10 - (3 - n) * 46, 0.5, 0),
					Size = UDim2.fromOffset(40, 36), BackgroundColor3 = C.high }, f)
				round(b, 18)
				press(b, a[2])
			end
		end
		section(p, L("СБРОС", "RESET"))
		button(p, L("Сбросить все настройки", "Reset all settings"), function()
			S = table.clone(DEFAULTS)
			rebuild()
		end)
	end },
}

---------------------------------------------------------------- window + preview
local pv = {}
local function buildPreview()
	preview = new("Frame", { Position = UDim2.new(1, 12, 0, 0), Size = UDim2.fromOffset(210, 320),
		BackgroundColor3 = C.bg, BackgroundTransparency = S.alpha }, win)
	round(preview, S.corner)
	label(preview, L("Предпросмотр ESP", "ESP preview"), { Size = UDim2.new(1, -16, 0, 38), TextColor3 = C.primary })
	pv = { parts = {} }
	local body = { { 89, 90, 32, 32 }, { 80, 124, 50, 66 }, { 55, 124, 23, 66 }, { 132, 124, 23, 66 },
		{ 80, 192, 24, 66 }, { 106, 192, 24, 66 } }
	for _, r in ipairs(body) do
		local part = new("Frame", { Position = UDim2.fromOffset(r[1], r[2]), Size = UDim2.fromOffset(r[3], r[4]) }, preview)
		round(part, 6)
		table.insert(pv.parts, part)
	end
	pv.box = new("Frame", { Position = UDim2.fromOffset(46, 80), Size = UDim2.fromOffset(118, 188) }, preview)
	pv.stroke = new("UIStroke", {}, pv.box)
	pv.name = label(preview, "Player", { Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Center })
	pv.dist = label(preview, "42 m", { Position = UDim2.fromOffset(0, 270), Size = UDim2.new(1, 0, 0, 20),
		TextXAlignment = Enum.TextXAlignment.Center })
	pv.hp = new("Frame", { Position = UDim2.fromOffset(36, 127), Size = UDim2.fromOffset(5, 141),
		BackgroundColor3 = Color3.fromRGB(70, 220, 100) }, preview)
	pv.tracer = new("Frame", { AnchorPoint = Vector2.new(0.5, 0) }, preview)
end

build = function()
	palette()
	slide, drag = nil, nil
	gui:ClearAllChildren()
	order = 0

	local fab = new("TextButton", { Text = "🚆", TextSize = 24, AutoButtonColor = false,
		Position = UDim2.new(0, 12, 0.35, 0), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = C.primary }, gui)
	round(fab, 18)

	win = new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = winPos, Visible = visible,
		Size = UDim2.fromOffset(620, 430), BackgroundColor3 = C.bg, BackgroundTransparency = S.alpha, Active = true }, gui)
	round(win, S.corner)
	local scale = new("UIScale", {}, win)
	local vp = workspace.CurrentCamera.ViewportSize
	scale.Scale = math.clamp(math.min((vp.X - 20) / 850, (vp.Y - 60) / 440), 0.4, 1)
	press(fab, function()
		visible = not visible
		win.Visible = visible
	end)

	local img = assetId(S.wallpaper)
	if S.wallOn and img ~= "" then
		local bg = new("ImageLabel", { Size = UDim2.fromScale(1, 1), Image = img, BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop, ImageTransparency = S.alpha }, win)
		round(bg, S.corner)
		local dim = new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.bg,
			BackgroundTransparency = 1 - S.wallDim }, bg)
		round(dim, S.corner)
	end

	local top = new("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 48), ZIndex = 2 }, win)
	label(top, "RAILSIDE  ADMIN", { Position = UDim2.fromOffset(22, 0), Font = Enum.Font.GothamBlack, TextSize = 17 })
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = { start = i.Position, pos = win.Position }
		end
	end)
	local close = new("TextButton", { Text = "✕", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.high,
		TextColor3 = C.text, TextSize = 15, ZIndex = 3 }, top)
	round(close, 17)
	press(close, function() visible = false win.Visible = false end)

	local rail = new("ScrollingFrame", { Position = UDim2.fromOffset(10, 52), Size = UDim2.new(0, 138, 1, -62),
		BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y }, win)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, rail)
	pages = {}
	local tabBtns = {}
	local function show(n)
		currentTab = n
		for i, pg in ipairs(pages) do
			pg.Visible = i == n
			tween(tabBtns[i], 0.25, { BackgroundTransparency = i == n and 0 or 1 })
			tabBtns[i].TextColor3 = i == n and C.onPrimary or C.text
		end
		preview.Visible = n == 1
		if S.anim then
			pages[n].Position = UDim2.fromOffset(158, 72)
			tween(pages[n], 0.35, { Position = UDim2.fromOffset(158, 52) })
		end
	end
	for i, t in ipairs(tabs) do
		local b = new("TextButton", { Text = "  " .. t[1] .. "  " .. L(t[2], t[3]), AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 41), BackgroundColor3 = C.primary, BackgroundTransparency = 1,
			TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i }, rail)
		round(b, 20)
		tabBtns[i] = b
		press(b, function() show(i) end)
		local pg = new("ScrollingFrame", { Position = UDim2.fromOffset(158, 52), Size = UDim2.new(1, -168, 1, -62),
			BackgroundTransparency = 1, ScrollBarThickness = 3, ScrollBarImageColor3 = C.primary,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, win)
		new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
		pages[i] = pg
		t[4](pg)
	end

	buildPreview()
	toast = new("TextLabel", { Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 10),
		Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.high,
		TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 14 }, win)
	round(toast, 19)
	show(currentTab)
end

---------------------------------------------------------------- input
UIS.InputChanged:Connect(function(i)
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	if slide then slide.move(i.Position.X) end
	if drag then
		local d = i.Position - drag.start
		winPos = drag.pos + UDim2.fromOffset(d.X, d.Y)
		win.Position = winPos
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		if slide then
			local done = slide.done
			slide = nil
			done()
		end
		drag = nil
	end
end)
UIS.InputBegan:Connect(function(i, busy)
	if busy then return end
	if i.KeyCode == Enum.KeyCode.RightShift then
		visible = not visible
		win.Visible = visible
	elseif i.UserInputType == Enum.UserInputType.MouseButton1 and S.clickTp
		and UIS:IsKeyDown(Enum.KeyCode.LeftControl) and lp.Character then
		local m = lp:GetMouse()
		if m.Target then lp.Character:PivotTo(CFrame.new(m.Hit.Position + Vector3.new(0, 4, 0))) end
	end
end)
UIS.JumpRequest:Connect(function()
	local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if S.infJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

---------------------------------------------------------------- features
local saved = {}
local function override(id, on, obj, prop, value)
	local e = saved[id]
	if e and e.obj ~= obj then saved[id] = nil e = nil end
	if not obj then return end
	if on then
		if not e then saved[id] = { obj = obj, prop = prop, old = obj[prop] } end
		obj[prop] = value
	elseif e then
		obj[prop] = e.old
		saved[id] = nil
	end
end

local noclipped = {}
local ncParts, ncChar, ncNext = {}, nil, 0
RunService.Stepped:Connect(function()
	local char = lp.Character
	if S.noclip and char then
		if char ~= ncChar or os.clock() > ncNext then
			ncChar, ncParts, ncNext = char, char:GetDescendants(), os.clock() + 0.5
		end
		for _, d in ipairs(ncParts) do
			if d:IsA("BasePart") and d.CanCollide then
				noclipped[d] = true
				d.CanCollide = false
			end
		end
	elseif next(noclipped) then
		for d in pairs(noclipped) do d.CanCollide = true end
		noclipped = {}
	end
end)

local flying = nil
RunService.RenderStepped:Connect(function(dt)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera

	if S.fly and root then
		if flying ~= root then flying = root end
		root.Anchored = true
		local dir = Vector3.zero
		if not UIS:GetFocusedTextBox() then
			local cf = cam.CFrame
			local keys = { { "W", cf.LookVector }, { "S", -cf.LookVector }, { "D", cf.RightVector },
				{ "A", -cf.RightVector }, { "Space", Vector3.yAxis }, { "LeftControl", -Vector3.yAxis } }
			for _, k in ipairs(keys) do
				if UIS:IsKeyDown(Enum.KeyCode[k[1]]) then dir = dir + k[2] end
			end
		end
		if hum and dir.Magnitude == 0 then dir = hum.MoveDirection end
		if dir.Magnitude > 0 then root.CFrame = root.CFrame + dir.Unit * S.flySpeed * dt end
	elseif flying then
		if flying.Parent then flying.Anchored = false end
		flying = nil
	end

	override("speed", S.speedOn, hum, "WalkSpeed", S.speed)
	override("usejp", S.jumpOn, hum, "UseJumpPower", true)
	override("jump", S.jumpOn, hum, "JumpPower", S.jump)
	override("fov", S.fovOn, cam, "FieldOfView", S.fov)
	override("zoom", S.zoom ~= DEFAULTS.zoom, lp, "CameraMaxZoomDistance", S.zoom)
	override("grav", S.gravOn, workspace, "Gravity", S.grav)
	override("time", S.timeOn, Lighting, "ClockTime", S.time)
	override("fog", S.noFog, Lighting, "FogEnd", 1e6)
	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	override("atm", S.noFog, atm, "Density", 0)
	override("bright", S.bright, Lighting, "Brightness", 3)
	override("ambient", S.bright, Lighting, "Ambient", Color3.new(1, 1, 1))
	override("shadows", S.bright, Lighting, "GlobalShadows", false)

	if spectating then
		local th = spectating.Parent and spectating.Character and spectating.Character:FindFirstChildOfClass("Humanoid")
		if th then
			cam.CameraSubject = th
		elseif not spectating.Parent then
			spectating = nil
			if hum then cam.CameraSubject = hum end
		end
	end
end)

---------------------------------------------------------------- ESP
local esp = {}
local function makeEsp()
	local e = {}
	e.box = new("Frame", { Visible = false }, espGui)
	e.stroke = new("UIStroke", {}, e.box)
	e.text = new("TextLabel", { Visible = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(220, 40), Font = Enum.Font.GothamBold, TextStrokeTransparency = 0.3,
		TextYAlignment = Enum.TextYAlignment.Bottom }, espGui)
	e.hp = new("Frame", { Visible = false, AnchorPoint = Vector2.new(1, 1) }, espGui)
	e.line = new("Frame", { Visible = false, AnchorPoint = Vector2.new(0.5, 0.5) }, espGui)
	e.hl = new("Highlight", { Enabled = false, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, espGui)
	return e
end
local function hide(e)
	e.box.Visible = false e.text.Visible = false e.hp.Visible = false e.line.Visible = false
	e.hl.Enabled = false e.hl.Adornee = nil
end
Players.PlayerRemoving:Connect(function(p)
	local e = esp[p]
	if e then
		for _, k in ipairs({ "box", "text", "hp", "line", "hl" }) do e[k]:Destroy() end
		esp[p] = nil
	end
end)

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	local chamsUsed = 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp then
			local e = esp[p]
			if not e then e = makeEsp() esp[p] = e end
			local char = p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local d = root and (root.Position - cam.CFrame.Position).Magnitude
			local same = lp.Team ~= nil and p.Team == lp.Team
			if not S.esp or not root or not hum or hum.Health <= 0 or d > S.maxDist or (S.hideTeam and same) then
				hide(e)
			else
				local col = (S.teamColor and p.Team) and p.TeamColor.Color or Color3.fromHSV(S.espHue, 0.8, 1)
				local useChams = S.chams and chamsUsed < 15
				if useChams then chamsUsed = chamsUsed + 1 end
				e.hl.Adornee = useChams and char or nil
				e.hl.Enabled = useChams
				e.hl.FillColor = col
				e.hl.FillTransparency = S.chamsAlpha
				local top, on1 = cam:WorldToViewportPoint(root.Position + Vector3.new(0, 3, 0))
				local bot, on2 = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.2, 0))
				local h = math.abs(bot.Y - top.Y)
				local vis = (on1 or on2) and top.Z > 0.5 and bot.Z > 0.5 and h < cam.ViewportSize.Y * 2
				local w = h * 0.6
				local x, y = (top.X + bot.X) / 2, math.min(top.Y, bot.Y)

				e.box.Visible = vis and S.box
				e.box.Position = UDim2.fromOffset(x - w / 2, y)
				e.box.Size = UDim2.fromOffset(w, h)
				e.box.BackgroundColor3 = col
				e.box.BackgroundTransparency = S.boxFill and 0.75 or 1
				e.stroke.Color = col
				e.stroke.Thickness = S.thick

				local txt = S.names and p.DisplayName or ""
				if S.dist then txt = txt .. "  [" .. math.floor(d) .. "]" end
				e.text.Visible = vis and (S.names or S.dist)
				e.text.Text = txt
				e.text.TextSize = S.textSize
				e.text.TextColor3 = col
				e.text.Position = UDim2.fromOffset(x, y - 3)

				local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				e.hp.Visible = vis and S.health
				e.hp.Position = UDim2.fromOffset(x - w / 2 - 4, y + h)
				e.hp.Size = UDim2.fromOffset(4, h * hp)
				e.hp.BackgroundColor3 = Color3.fromHSV(hp * 0.33, 0.8, 0.95)

				local vs = cam.ViewportSize
				local from = Vector2.new(vs.X / 2, ({ vs.Y, vs.Y / 2, 0 })[S.tracerFrom] or vs.Y)
				local diff = Vector2.new(x, y + h) - from
				e.line.Visible = vis and S.tracers
				e.line.Position = UDim2.fromOffset(from.X + diff.X / 2, from.Y + diff.Y / 2)
				e.line.Size = UDim2.fromOffset(diff.Magnitude, S.thick)
				e.line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
				e.line.BackgroundColor3 = col
			end
		end
	end

	if preview and preview.Parent and preview.Visible then
		local col = Color3.fromHSV(S.espHue, 0.8, 1)
		local on = S.esp
		for _, part in ipairs(pv.parts) do
			part.BackgroundColor3 = (on and S.chams) and col or C.high
			part.BackgroundTransparency = (on and S.chams) and S.chamsAlpha * 0.9 or 0
		end
		pv.box.Visible = on and S.box
		pv.box.BackgroundColor3 = col
		pv.box.BackgroundTransparency = S.boxFill and 0.75 or 1
		pv.stroke.Color = col
		pv.stroke.Thickness = S.thick
		pv.name.Visible = on and S.names
		pv.name.TextColor3 = col
		pv.name.TextSize = S.textSize
		pv.dist.Visible = on and S.dist
		pv.dist.TextColor3 = col
		pv.hp.Visible = on and S.health
		pv.tracer.Visible = on and S.tracers
		pv.tracer.BackgroundColor3 = col
		local y0, y1 = ({ 318, 294, 40 })[S.tracerFrom], S.tracerFrom == 3 and 80 or 268
		pv.tracer.Position = UDim2.fromOffset(105, math.min(y0, y1))
		pv.tracer.Size = UDim2.fromOffset(S.thick, math.abs(y1 - y0))
	end
end)

---------------------------------------------------------------- trains
task.spawn(function()
	local marks = {}
	while task.wait(1) do
		local word = string.lower(tostring(S.trainWord))
		local found, count = {}, 0
		if S.trains and word ~= "" then
			local queue, i = { workspace }, 1
			-- обход по кусочкам, чтобы большая карта не вешала игру
			while queue[i] and count < 15 and S.trains do
				local m = queue[i]
				i = i + 1
				if i % 400 == 0 then task.wait() end
				for _, child in ipairs(m:GetChildren()) do
					if child:IsA("Model") or child:IsA("Folder") then table.insert(queue, child) end
				end
				if m:IsA("Model") and m.Parent and string.find(string.lower(m.Name), word, 1, true) then
					local parent = m:FindFirstAncestorOfClass("Model")
					if not (parent and found[parent]) then
						found[m] = true
						count = count + 1
						if not marks[m] then
							marks[m] = new("Highlight", { Adornee = m, FillTransparency = 0.7,
								DepthMode = Enum.HighlightDepthMode.AlwaysOnTop }, espGui)
						end
						marks[m].FillColor = Color3.fromHSV(S.trainHue, 0.8, 1)
					end
				end
			end
		end
		for m, h in pairs(marks) do
			if not found[m] then h:Destroy() marks[m] = nil end
		end
	end
end)

build()
