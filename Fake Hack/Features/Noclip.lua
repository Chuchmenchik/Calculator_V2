local Noclip = {}

function Noclip.Init(context)
	local ui = context.UI
	ui:CreateToggle(ui.Pages.Player, "Noclip", "Noclip", 3)
	ui:CreateKeyButton(ui.Pages.Player, "Noclip Key", "NoclipKey", 11)
end

function Noclip.Update(context)
	if not context.State.Noclip then
		return
	end

	local character = context.LocalPlayer.Character
	if not character then
		return
	end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
end

return Noclip
