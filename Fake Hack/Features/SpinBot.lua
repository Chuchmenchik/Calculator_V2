local SpinBot = {}

function SpinBot.Init(context)
	local ui = context.UI
	local playerPage = ui.Pages.Player

	ui:CreateToggle(playerPage, "SpinBot", "SpinBot", 5)
	ui:CreateSlider(playerPage, "Spin Speed", 1, 20, "SpinSpeed", 9)
end

function SpinBot.Update(context)
	if not context.State.SpinBot then
		return
	end

	local root = context.Targeting.RootOf(context.LocalPlayer.Character)
	if root then
		root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(context.Config.SpinSpeed * 10), 0)
	end
end

return SpinBot
