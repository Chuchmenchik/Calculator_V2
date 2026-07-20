local UserInputService = game:GetService("UserInputService")

local Input = {}

function Input.Init(context)
	local state = context.State
	local config = context.Config
	local ui = context.UI

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end

		if input.KeyCode == config.MenuKey then
			ui.Menu.Visible = not ui.Menu.Visible
		end
		if input.KeyCode == config.AimKey then
			state.AimHeld = true
		end
		if input.KeyCode == config.TriggerKey then
			state.TriggerHeld = true
		end
		if input.KeyCode == config.FlyKey then
			state.Fly = not state.Fly
		end
		if input.KeyCode == config.NoclipKey then
			state.Noclip = not state.Noclip
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == config.AimKey then
			state.AimHeld = false
		end
		if input.KeyCode == config.TriggerKey then
			state.TriggerHeld = false
		end
	end)

	UserInputService.JumpRequest:Connect(function()
		state.JumpCount = state.JumpCount + 1
	end)

	context.LocalPlayer.CharacterAdded:Connect(function()
		state.JumpCount = 0
	end)
end

return Input
