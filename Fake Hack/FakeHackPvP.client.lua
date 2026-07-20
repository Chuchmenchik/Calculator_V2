-- LocalScript entry point.
-- Place this script in StarterPlayer > StarterPlayerScripts.
-- All feature implementations live in the Features folder.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local context = {
	Config = require(script.Parent.FakeHackConfig),
	State = require(script.Parent.FakeHackState),
	LocalPlayer = localPlayer,
	Camera = Workspace.CurrentCamera,
}

context.Targeting = require(script.Parent.Modules.Targeting)
context.UI = require(script.Parent.Modules.UI).Create(context)

local Aimbot = require(script.Parent.Features.Aimbot)
local AntiRecoil = require(script.Parent.Features.AntiRecoil)
local TriggerBot = require(script.Parent.Features.TriggerBot)
local ESP = require(script.Parent.Features.ESP)
local FOV = require(script.Parent.Features.FOV)
local Fly = require(script.Parent.Features.Fly)
local Noclip = require(script.Parent.Features.Noclip)
local WalkSpeed = require(script.Parent.Features.WalkSpeed)
local BunnyHop = require(script.Parent.Features.BunnyHop)
local SpinBot = require(script.Parent.Features.SpinBot)
local RageBot = require(script.Parent.Features.RageBot)
local Connection = require(script.Parent.Features.Connection)
local Settings = require(script.Parent.Features.Settings)
local Input = require(script.Parent.Features.Input)

local modules = {
	Aimbot,
	AntiRecoil,
	TriggerBot,
	ESP,
	FOV,
	Fly,
	Noclip,
	WalkSpeed,
	BunnyHop,
	SpinBot,
	RageBot,
	Connection,
	Settings,
	Input,
}

for _, module in ipairs(modules) do
	module.Init(context)
end

context.UI:SelectTab("Combat")

local hue = 0
local renderStepName = "FakeHackPvP"
RunService:UnbindFromRenderStep(renderStepName)
RunService:BindToRenderStep(renderStepName, Enum.RenderPriority.Camera.Value + 1, function(deltaTime)
		context.Camera = Workspace.CurrentCamera or context.Camera
		hue = (hue + deltaTime * 0.2) % 1

		local rainbow = Color3.fromHSV(hue, 1, 1)
		local accent = context.State.MenuRainbow and rainbow or Color3.fromRGB(80, 170, 255)
		context.CurrentAccent = accent
		context.UI:UpdateAccent(accent)
		FOV.Update(context, accent, rainbow)
		ESP.Update(context, rainbow)

		local target = Aimbot.Update(context)
		target = RageBot.Update(context, target)
		context.AimTarget = target
		TriggerBot.Update(context, target)
		AntiRecoil.Update(context)

		WalkSpeed.Update(context)
		Noclip.Update(context)
		SpinBot.Update(context)
		BunnyHop.Update(context)
		Fly.Update(context)
	end)
