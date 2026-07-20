local WalkSpeed = {}

function WalkSpeed.Init(context)
	local ui = context.UI
	ui:CreateSlider(ui.Pages.Player, "WalkSpeed", 16, 150, "WalkSpeed", 6)
end

function WalkSpeed.Update(context)
	local humanoid = context.Targeting.HumanoidOf(context.LocalPlayer.Character)
	if humanoid then
		humanoid.WalkSpeed = context.Config.WalkSpeed
	end
end

return WalkSpeed
