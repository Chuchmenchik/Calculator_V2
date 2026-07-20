local FOV = {}

function FOV.Init(context)
	local ui = context.UI
	local state = context.State
	local visualsPage = ui.Pages.Visuals

	local circle = Instance.new("Frame")
	circle.Name = "AimbotFOV"
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.fromScale(0.5, 0.5)
	circle.Size = UDim2.fromOffset(context.Config.FovRadius * 2, context.Config.FovRadius * 2)
	circle.BackgroundTransparency = 1
	circle.BorderSizePixel = 0
	circle.Parent = ui.Gui
	Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = circle

	ui.Fov = circle
	ui.FovStroke = stroke

	ui:CreateToggle(visualsPage, "FOV Circle", "Fov", 4)
	ui:CreateSlider(visualsPage, "FOV Radius", 10, 300, "FovRadius", 5)
	ui:CreateToggle(visualsPage, "FOV Rainbow", "FovRainbow", 6)
	ui:CreateToggle(visualsPage, "Menu Rainbow", "MenuRainbow", 8)

	state.Fov = true
end

function FOV.Update(context, accent, rainbow)
	local state = context.State
	local circle = context.UI.Fov
	local stroke = context.UI.FovStroke
	if not circle or not stroke then
		return
	end

	stroke.Color = state.FovRainbow and rainbow or accent
	circle.Size = UDim2.fromOffset(context.Config.FovRadius * 2, context.Config.FovRadius * 2)
	circle.Visible = state.Fov
end

return FOV
