local Targeting = require(script.Parent.Parent.Modules.Targeting)

local Aimbot = {}

local function aimAt(context, target)
	local camera = context.Camera
	local targetCFrame = CFrame.lookAt(camera.CFrame.Position, target.Position)
	if context.Config.AimSpeed >= 10 then
		camera.CFrame = targetCFrame
	else
		camera.CFrame = camera.CFrame:Lerp(targetCFrame, context.Config.AimSpeed / 10)
	end
end

function Aimbot.Init(context)
	local ui = context.UI
	local config = context.Config
	local state = context.State
	local combatPage = ui.Pages.Combat

	ui:CreateHeader(combatPage, "Combat", 1)
	ui:CreateToggle(combatPage, "Aimbot", "Aimbot", 2)
	ui:CreateToggle(combatPage, "Aimbot Always Active", "AimAlways", 3)
	ui:CreateToggle(combatPage, "Aim Wall Check", "AimWallCheck", 6)
	ui:CreateToggle(combatPage, "Aim Team Check", "AimTeamCheck", 7)
	ui:CreateToggle(combatPage, "Aim NPC/Bots", "AimBots", 8)

	ui:CreateSlider(combatPage, "Aimbot FOV (px)", 10, 300, "FovRadius", 12)
	ui:CreateSlider(combatPage, "Aim Speed", 1, 10, "AimSpeed", 13)
	ui:CreateKeyButton(combatPage, "Aim Key", "AimKey", 14)
	ui:CreateKeyButton(combatPage, "Trigger Key", "TriggerKey", 15)

	local targetPartButton = ui:CreateButton(combatPage, "Target Part: " .. config.AimPart, 16)
	targetPartButton.Activated:Connect(function()
		config.AimPart = config.AimPart == "Head" and "Torso"
			or config.AimPart == "Torso" and "HumanoidRootPart"
			or "Head"
		targetPartButton.Text = "Target Part: " .. config.AimPart
	end)

	context.Controls.AimbotTargetPart = targetPartButton
	state.AimHeld = false
end

function Aimbot.Update(context)
	local state = context.State
	if state.RageBot then
		return nil
	end

	local aiming = state.AimAlways or state.AimHeld
	local target = state.Aimbot and aiming and Targeting.FindTarget(context, false) or nil
	if target then
		aimAt(context, target)
	end
	return target
end

return Aimbot
