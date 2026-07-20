-- Fake Hack PvP: client-side training/demo LocalScript.
-- Put this file in StarterPlayerScripts. It is intended for your own Roblox place.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Config = {
	FovRadius = 75, AimSpeed = 10, WalkSpeed = 16, FlySpeed = 50,
	SpinSpeed = 8, BunnyHopSpeed = 28, BunnyHopJumps = 3,
	AimPart = "Head", AimKey = Enum.KeyCode.X, TriggerKey = Enum.KeyCode.V,
	FlyKey = Enum.KeyCode.F, NoclipKey = Enum.KeyCode.N,
}

local State = {
	Aimbot = true, AimAlways = false, Trigger = true, TriggerAlways = false,
	RageBot = false, RageWallCheck = true, RageTeamCheck = true, RageAutoShot = false,
	AimWallCheck = false, AimTeamCheck = false, AimBots = false,
	TriggerWallCheck = false, TriggerTeamCheck = false, TriggerBots = false,
	ESP = true, Chams = true, Fov = true, AntiRecoil = false,
	Fly = false, Noclip = false, BunnyHop = false, SpinBot = false,
	FakeLag = false, FakePing = false, MenuRainbow = false, FovRainbow = false,
	ESPRainbow = false, AimHeld = false, TriggerHeld = false, JumpCount = 0,
}

local COLORS = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255), Color3.fromRGB(255, 220, 70)}
local hue, targetPart, highlights, aimTarget = 0, nil, {}, nil
local function charOf(p) return p and p.Character end
local function humanoidOf(c) return c and c:FindFirstChildOfClass("Humanoid") end
local function rootOf(c) return c and (c:FindFirstChild("HumanoidRootPart") or c.PrimaryPart) end
local function partOf(c)
	if Config.AimPart == "Torso" then return c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") or rootOf(c)) end
	return c and (c:FindFirstChild(Config.AimPart) or c:FindFirstChild("Head") or rootOf(c))
end

local function isBot(p)
	return p:IsA("Model") or (p:IsA("Player") and p.Character and p.Character:GetAttribute("IsBot") == true)
end

local function visible(c, part, check)
	if not check then return true end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {LP.Character, c}
	return Workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params) == nil
end

local function validPlayer(p, forRage)
	if p == LP or not p.Character then return false end
	local h, part = humanoidOf(p.Character), partOf(p.Character)
	if not h or h.Health <= 0 or not part then return false end
	if (forRage and State.RageTeamCheck or not forRage and State.AimTeamCheck) and p.Team == LP.Team then return false end
	if not (forRage and State.RageBots or not forRage and State.AimBots) and isBot(p) then return false end
	return true, part
end

local function findTarget(forRage)
	local best, bestDistance = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		local ok, part = validPlayer(p, forRage)
		local wallCheck = forRage and State.RageWallCheck or State.AimWallCheck
		if ok and visible(p.Character, part, wallCheck) then
			local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
			local distance = forRage and (part.Position - Camera.CFrame.Position).Magnitude
				or (Vector2.new(screen.X, screen.Y) - UIS:GetMouseLocation()).Magnitude
			if (forRage or onScreen) and (forRage or distance <= Config.FovRadius) and distance < bestDistance then
				best, bestDistance = part, distance
			end
		end
	end
	return best
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "FakeHackPvP", false, true
gui.Parent = LP:WaitForChild("PlayerGui")

local fov = Instance.new("Frame")
fov.Name, fov.AnchorPoint, fov.Position = "AimbotFOV", Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
fov.Size, fov.BackgroundTransparency, fov.BorderSizePixel = UDim2.fromOffset(150, 150), 1, 0
fov.Parent = gui
Instance.new("UICorner", fov).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fov); fovStroke.Thickness = 2

local menu = Instance.new("Frame")
menu.Name, menu.Size, menu.Position = "Menu", UDim2.fromOffset(640, 440), UDim2.fromScale(.5, .5)
menu.AnchorPoint, menu.BackgroundColor3, menu.Visible = Vector2.new(.5, .5), Color3.fromRGB(18, 18, 22), true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)
local menuStroke = Instance.new("UIStroke", menu); menuStroke.Thickness = 2
local title = Instance.new("TextLabel", menu); title.Size = UDim2.new(1, -20, 0, 34); title.Position = UDim2.fromOffset(10, 4); title.BackgroundTransparency = 1; title.Text = "FAKE HACK // PvP TRAINING"; title.TextXAlignment = Enum.TextXAlignment.Left; title.Font = Enum.Font.SourceSansBold; title.TextSize = 16

local tabs = Instance.new("Frame", menu); tabs.Size = UDim2.fromOffset(130, 382); tabs.Position = UDim2.fromOffset(10, 45); tabs.BackgroundTransparency = 1
local tabLayout = Instance.new("UIListLayout", tabs); tabLayout.Padding = UDim.new(0, 5)
local pages, activePage = {}, nil
local function page(name)
	local p = Instance.new("ScrollingFrame", menu); p.Name = name; p.Size = UDim2.fromOffset(470, 380); p.Position = UDim2.fromOffset(155, 45); p.BackgroundTransparency = 1; p.BorderSizePixel = 0; p.ScrollBarThickness = 3; p.Visible = false; p.CanvasSize = UDim2.fromOffset(0, 900)
	local l = Instance.new("UIListLayout", p); l.Padding = UDim.new(0, 5)
	pages[name] = p; return p
end
local function button(parent, text)
	local b = Instance.new("TextButton", parent); b.Size = UDim2.new(1, -8, 0, 28); b.BackgroundColor3 = Color3.fromRGB(30, 30, 36); b.TextColor3 = Color3.new(1, 1, 1); b.Text = text; b.Font = Enum.Font.SourceSans; b.TextSize = 13; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4); return b
end
local function header(parent, text)
	local l = Instance.new("TextLabel", parent); l.Size = UDim2.new(1, -8, 0, 24); l.BackgroundTransparency = 1; l.Text = "— " .. text:upper() .. " —"; l.TextColor3 = Color3.fromRGB(170, 170, 180); l.Font = Enum.Font.SourceSansBold; l.TextSize = 12; return l
end
local function toggle(parent, label, key)
	local b = button(parent, label .. ": " .. (State[key] and "ON" or "OFF")); b.Activated:Connect(function() State[key] = not State[key]; b.Text = label .. ": " .. (State[key] and "ON" or "OFF") end); return b
end
local function slider(parent, label, min, max, key)
	local b = button(parent, label .. ": " .. Config[key]); b.Activated:Connect(function() Config[key] = (Config[key] >= max and min or Config[key] + 1); b.Text = label .. ": " .. Config[key] end); return b
end
local function keyButton(parent, label, key)
	local b = button(parent, label .. ": [" .. Config[key].Name .. "]"); local waiting = false
	b.Activated:Connect(function() waiting = true; b.Text = label .. ": press key" end)
	UIS.InputBegan:Connect(function(i)
		if waiting and i.UserInputType == Enum.UserInputType.Keyboard then Config[key] = i.KeyCode; waiting = false; b.Text = label .. ": [" .. i.KeyCode.Name .. "]" end
	end); return b
end

local combat, visuals, player, settings, rage, connection = page("Combat"), page("Visuals"), page("Player"), page("Settings"), page("Rage"), page("Connection")
local tabNames = {"Combat", "Visuals", "Player", "Settings", "Rage", "Connection"}
for _, n in ipairs(tabNames) do local b = button(tabs, n); b.Activated:Connect(function() for name, p in pairs(pages) do p.Visible = name == n end end) end
pages.Combat.Visible = true

header(combat, "Combat"); toggle(combat, "Aimbot", "Aimbot"); toggle(combat, "Aimbot Always Active", "AimAlways"); toggle(combat, "Trigger Bot", "Trigger"); toggle(combat, "Trigger Always Active", "TriggerAlways"); toggle(combat, "Aim Wall Check", "AimWallCheck"); toggle(combat, "Aim Team Check", "AimTeamCheck"); toggle(combat, "Aim NPC/Bots", "AimBots"); toggle(combat, "Trigger Wall Check", "TriggerWallCheck"); toggle(combat, "Trigger Team Check", "TriggerTeamCheck"); toggle(combat, "Trigger NPC/Bots", "TriggerBots"); slider(combat, "Aimbot FOV (px)", 10, 300, "FovRadius"); slider(combat, "Aim Speed", 1, 10, "AimSpeed"); keyButton(combat, "Aim Key", "AimKey"); keyButton(combat, "Trigger Key", "TriggerKey")
local aimPart = button(combat, "Target Part: " .. Config.AimPart); aimPart.Activated:Connect(function() Config.AimPart = Config.AimPart == "Head" and "Torso" or Config.AimPart == "Torso" and "HumanoidRootPart" or "Head"; aimPart.Text = "Target Part: " .. Config.AimPart end)
toggle(combat, "Anti Recoil", "AntiRecoil")
header(visuals, "Visuals"); toggle(visuals, "ESP Through Walls", "ESP"); toggle(visuals, "Chams", "Chams"); toggle(visuals, "FOV Circle", "Fov"); toggle(visuals, "FOV Rainbow", "FovRainbow"); toggle(visuals, "ESP Rainbow", "ESPRainbow"); toggle(visuals, "Menu Rainbow", "MenuRainbow"); slider(visuals, "FOV Radius", 10, 300, "FovRadius")
header(player, "Movement"); toggle(player, "Fly", "Fly"); toggle(player, "Noclip", "Noclip"); toggle(player, "BunnyHop", "BunnyHop"); toggle(player, "SpinBot", "SpinBot"); slider(player, "WalkSpeed", 16, 150, "WalkSpeed"); slider(player, "Fly Speed", 10, 150, "FlySpeed"); slider(player, "BunnyHop Speed", 16, 100, "BunnyHopSpeed"); slider(player, "Spin Speed", 1, 20, "SpinSpeed"); keyButton(player, "Fly Key", "FlyKey"); keyButton(player, "Noclip Key", "NoclipKey")
local jumpBox = Instance.new("TextBox", player); jumpBox.Size = UDim2.new(1, -8, 0, 28); jumpBox.Text = tostring(Config.BunnyHopJumps); jumpBox.PlaceholderText = "Jumps before BunnyHop"; jumpBox.TextColor3 = Color3.new(1,1,1); jumpBox.BackgroundColor3 = Color3.fromRGB(30,30,36); jumpBox.FocusLost:Connect(function() Config.BunnyHopJumps = math.max(1, tonumber(jumpBox.Text) or 3); jumpBox.Text = tostring(Config.BunnyHopJumps) end)
header(settings, "Interface"); button(settings, "Menu key: RightControl (fixed)"); local close = button(settings, "Close menu"); close.Activated:Connect(function() menu.Visible = false end)
header(rage, "RageBot"); toggle(rage, "RageBot", "RageBot"); toggle(rage, "Rage Wall Check", "RageWallCheck"); toggle(rage, "Rage Team Check", "RageTeamCheck"); toggle(rage, "Rage AutoShot", "RageAutoShot")
header(connection, "Connection"); toggle(connection, "Fake Lag", "FakeLag"); toggle(connection, "Fake Ping", "FakePing"); local rejoin = button(connection, "Rejoin Server"); rejoin.Activated:Connect(function() TeleportService:Teleport(game.PlaceId, LP) end); local hop = button(connection, "Server Hop"); hop.Activated:Connect(function() TeleportService:Teleport(game.PlaceId, LP) end)

local function shoot()
	local c = LP.Character; if not c then return end
	local tool = c:FindFirstChildOfClass("Tool"); if tool then pcall(function() tool:Activate() end) end
end
local function applyESP(p)
	if p == LP or not p.Character or highlights[p] then return end
	local h = Instance.new("Highlight"); h.Name = "FakeHackESP"; h.Adornee = p.Character; h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop; h.Parent = p.Character; highlights[p] = h
end
local function movement(dt)
	local c, h, root = LP.Character, humanoidOf(LP.Character), rootOf(LP.Character); if not c or not h or not root then return end
	h.WalkSpeed = Config.WalkSpeed
	if State.Noclip then for _, v in ipairs(c:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
	if State.SpinBot then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Config.SpinSpeed * 10), 0) end
	if State.BunnyHop and h.FloorMaterial ~= Enum.Material.Air and State.JumpCount >= Config.BunnyHopJumps then h.Jump = true; root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, root.JumpPower, root.AssemblyLinearVelocity.Z) + root.CFrame.LookVector * Config.BunnyHopSpeed end
	if State.Fly then h.PlatformStand = true; root.AssemblyLinearVelocity = Camera.CFrame.LookVector * Config.FlySpeed else h.PlatformStand = false end
end

UIS.InputBegan:Connect(function(i, processed)
	if processed then return end
	if i.KeyCode == Config.MenuKey then menu.Visible = not menu.Visible end
	if i.KeyCode == Config.AimKey then State.AimHeld = true end
	if i.KeyCode == Config.TriggerKey then State.TriggerHeld = true end
	if i.KeyCode == Config.FlyKey then State.Fly = not State.Fly end
	if i.KeyCode == Config.NoclipKey then State.Noclip = not State.Noclip end
end)
UIS.InputEnded:Connect(function(i) if i.KeyCode == Config.AimKey then State.AimHeld = false end; if i.KeyCode == Config.TriggerKey then State.TriggerHeld = false end end)
UIS.JumpRequest:Connect(function() State.JumpCount += 1 end)
LP.CharacterAdded:Connect(function() State.JumpCount = 0 end)
Players.PlayerAdded:Connect(applyESP)
Players.PlayerRemoving:Connect(function(p) if highlights[p] then highlights[p]:Destroy(); highlights[p] = nil end end)
for _, p in ipairs(Players:GetPlayers()) do applyESP(p) end

RunService:BindToRenderStep("FakeHackPvP", Enum.RenderPriority.Camera.Value + 1, function(dt)
	hue = (hue + dt * .2) % 1; local rainbow = Color3.fromHSV(hue, 1, 1); local accent = State.MenuRainbow and rainbow or Color3.fromRGB(80, 170, 255); menuStroke.Color = accent; title.TextColor3 = accent; fovStroke.Color = State.FovRainbow and rainbow or accent; fov.Size = UDim2.fromOffset(Config.FovRadius * 2, Config.FovRadius * 2); fov.Visible = State.Fov
	for p, h in pairs(highlights) do if p.Character then local part = partOf(p.Character); local onScreen = part and Camera:WorldToViewportPoint(part.Position); h.Enabled = State.ESP; h.FillTransparency = State.Chams and .35 or 1; h.FillColor = (aimTarget and aimTarget.Parent == p.Character) and Color3.fromRGB(255, 0, 0) or (State.ESPRainbow and rainbow or accent); h.OutlineColor = h.FillColor end end
	local aiming = State.AimAlways or State.AimHeld; local target = State.RageBot and findTarget(true) or (State.Aimbot and aiming and findTarget(false)); aimTarget = target
	if target then local cf = CFrame.lookAt(Camera.CFrame.Position, target.Position); Camera.CFrame = Config.AimSpeed >= 10 and cf or Camera.CFrame:Lerp(cf, Config.AimSpeed / 10) end
	local triggering = State.TriggerAlways or State.TriggerHeld; if (State.Trigger and triggering) or (State.RageBot and State.RageAutoShot) then local t = target or findTarget(false); if t and visible(t.Parent, t, State.TriggerWallCheck) then shoot() end end
	movement(dt)
end)
