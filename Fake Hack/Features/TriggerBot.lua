local Targeting = require(script.Parent.Parent.Modules.Targeting)

local TriggerBot = {}

local function shoot(context)
	local character = context.LocalPlayer.Character
	if not character then
		return
	end

	local tool = character:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end
end

function TriggerBot.Init(context)
	local ui = context.UI
	local combatPage = ui.Pages.Combat

	ui:CreateToggle(combatPage, "Trigger Bot", "Trigger", 4)
	ui:CreateToggle(combatPage, "Trigger Always Active", "TriggerAlways", 5)
	ui:CreateToggle(combatPage, "Trigger Wall Check", "TriggerWallCheck", 9)
	ui:CreateToggle(combatPage, "Trigger Team Check", "TriggerTeamCheck", 10)
	ui:CreateToggle(combatPage, "Trigger NPC/Bots", "TriggerBots", 11)
end

function TriggerBot.Update(context, currentTarget)
	local state = context.State
	local triggering = state.TriggerAlways or state.TriggerHeld
	if not ((state.Trigger and triggering) or (state.RageBot and state.RageAutoShot)) then
		return
	end

	local target = currentTarget or Targeting.FindTarget(context, false)
	if target and Targeting.IsVisible(context, target.Parent, target, state.TriggerWallCheck) then
		shoot(context)
	end
end

return TriggerBot
