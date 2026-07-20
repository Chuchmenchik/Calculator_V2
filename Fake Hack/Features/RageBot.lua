local Targeting = require(script.Parent.Parent.Modules.Targeting)

local RageBot = {}

local function aimAt(context, target)
	local camera = context.Camera
	local targetCFrame = CFrame.lookAt(camera.CFrame.Position, target.Position)
	if context.Config.AimSpeed >= 10 then
		camera.CFrame = targetCFrame
	else
		camera.CFrame = camera.CFrame:Lerp(targetCFrame, context.Config.AimSpeed / 10)
	end
end

function RageBot.Init(context)
	local page = context.UI.Pages.Rage
	context.UI:CreateHeader(page, "RageBot", 1)
	context.UI:CreateToggle(page, "RageBot", "RageBot", 2)
	context.UI:CreateToggle(page, "Rage Wall Check", "RageWallCheck", 3)
	context.UI:CreateToggle(page, "Rage Team Check", "RageTeamCheck", 4)
	context.UI:CreateToggle(page, "Rage AutoShot", "RageAutoShot", 5)
end

function RageBot.Update(context, fallbackTarget)
	if not context.State.RageBot then
		return fallbackTarget
	end

	local target = Targeting.FindTarget(context, true)
	if target then
		aimAt(context, target)
	end
	return target
end

return RageBot
