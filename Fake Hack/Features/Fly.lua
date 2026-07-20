local Fly = {}

function Fly.Init(context)
	local ui = context.UI
	local playerPage = ui.Pages.Player

	ui:CreateToggle(playerPage, "Fly", "Fly", 2)
	ui:CreateSlider(playerPage, "Fly Speed", 10, 150, "FlySpeed", 7)
	ui:CreateKeyButton(playerPage, "Fly Key", "FlyKey", 10)
end

function Fly.Update(context)
	local character = context.LocalPlayer.Character
	local humanoid = context.Targeting.HumanoidOf(character)
	local root = context.Targeting.RootOf(character)
	if not character or not humanoid or not root then
		return
	end

	if context.State.Fly then
		humanoid.PlatformStand = true
		root.AssemblyLinearVelocity = context.Camera.CFrame.LookVector * context.Config.FlySpeed
	else
		humanoid.PlatformStand = false
	end
end

return Fly
