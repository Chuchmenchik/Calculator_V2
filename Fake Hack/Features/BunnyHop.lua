local BunnyHop = {}

function BunnyHop.Init(context)
	local ui = context.UI
	local playerPage = ui.Pages.Player

	ui:CreateToggle(playerPage, "BunnyHop", "BunnyHop", 4)
	ui:CreateSlider(playerPage, "BunnyHop Speed", 16, 100, "BunnyHopSpeed", 8)

	local jumpBox = Instance.new("TextBox")
	jumpBox.Size = UDim2.new(1, -8, 0, 28)
	jumpBox.LayoutOrder = 12
	jumpBox.Text = tostring(context.Config.BunnyHopJumps)
	jumpBox.PlaceholderText = "Jumps before BunnyHop"
	jumpBox.TextColor3 = Color3.new(1, 1, 1)
	jumpBox.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
	jumpBox.Parent = playerPage
	jumpBox.FocusLost:Connect(function()
		context.Config.BunnyHopJumps = math.max(1, tonumber(jumpBox.Text) or 3)
		jumpBox.Text = tostring(context.Config.BunnyHopJumps)
	end)
end

function BunnyHop.Update(context)
	local state = context.State
	if not state.BunnyHop then
		return
	end

	local character = context.LocalPlayer.Character
	local humanoid = context.Targeting.HumanoidOf(character)
	local root = context.Targeting.RootOf(character)
	if not character or not humanoid or not root then
		return
	end

	if humanoid.FloorMaterial ~= Enum.Material.Air and state.JumpCount >= context.Config.BunnyHopJumps then
		humanoid.Jump = true
		root.AssemblyLinearVelocity = Vector3.new(
			root.AssemblyLinearVelocity.X,
			humanoid.JumpPower,
			root.AssemblyLinearVelocity.Z
		) + root.CFrame.LookVector * context.Config.BunnyHopSpeed
	end
end

return BunnyHop
