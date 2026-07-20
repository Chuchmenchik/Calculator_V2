local UserInputService = game:GetService("UserInputService")

local UI = {}

local function setTextColor(button, color)
	if button then
		button.TextColor3 = color
	end
end

function UI.Create(context)
	local config = context.Config
	local state = context.State
	local localPlayer = context.LocalPlayer

	local self = {
		Controls = {},
		Pages = {},
		TabButtons = {},
	}

	local gui = Instance.new("ScreenGui")
	gui.Name = "FakeHackPvP"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = localPlayer:WaitForChild("PlayerGui")
	self.Gui = gui

	local menu = Instance.new("Frame")
	menu.Name = "Menu"
	menu.Size = UDim2.fromOffset(640, 440)
	menu.Position = UDim2.fromScale(0.5, 0.5)
	menu.AnchorPoint = Vector2.new(0.5, 0.5)
	menu.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	menu.Visible = true
	menu.Parent = gui
	Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 8)

	local menuStroke = Instance.new("UIStroke")
	menuStroke.Thickness = 2
	menuStroke.Parent = menu

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -20, 0, 34)
	title.Position = UDim2.fromOffset(10, 4)
	title.BackgroundTransparency = 1
	title.Text = "FAKE HACK // PvP TRAINING"
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Font = Enum.Font.SourceSansBold
	title.TextSize = 16
	title.Parent = menu

	local tabs = Instance.new("Frame")
	tabs.Size = UDim2.fromOffset(130, 382)
	tabs.Position = UDim2.fromOffset(10, 45)
	tabs.BackgroundTransparency = 1
	tabs.Parent = menu
	local tabLayout = Instance.new("UIListLayout")
	tabLayout.Padding = UDim.new(0, 5)
	tabLayout.Parent = tabs

	self.Menu = menu
	self.MenuStroke = menuStroke
	self.Title = title
	self.Tabs = tabs

	function self:CreatePage(name)
		local page = Instance.new("ScrollingFrame")
		page.Name = name
		page.Size = UDim2.fromOffset(470, 380)
		page.Position = UDim2.fromOffset(155, 45)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.Visible = false
		page.CanvasSize = UDim2.fromOffset(0, 900)
		page.Parent = menu

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 5)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = page

		self.Pages[name] = page
		return page
	end

	function self:CreateButton(parent, text, layoutOrder)
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1, -8, 0, 28)
		button.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Text = text
		button.Font = Enum.Font.SourceSans
		button.TextSize = 13
		button.LayoutOrder = layoutOrder or 0
		button.Parent = parent
		Instance.new("UICorner", button).CornerRadius = UDim.new(0, 4)
		return button
	end

	function self:CreateHeader(parent, text, layoutOrder)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -8, 0, 24)
		label.BackgroundTransparency = 1
		label.Text = "- " .. string.upper(text) .. " -"
		label.TextColor3 = Color3.fromRGB(170, 170, 180)
		label.Font = Enum.Font.SourceSansBold
		label.TextSize = 12
		label.LayoutOrder = layoutOrder or 0
		label.Parent = parent
		return label
	end

	function self:CreateToggle(parent, label, stateKey, layoutOrder, onChanged)
		local button = self:CreateButton(parent, label .. ": " .. (state[stateKey] and "ON" or "OFF"), layoutOrder)
		local function refresh()
			button.Text = label .. ": " .. (state[stateKey] and "ON" or "OFF")
			if onChanged then
				onChanged(state[stateKey], button)
			end
		end
		button.Activated:Connect(function()
			state[stateKey] = not state[stateKey]
			refresh()
		end)
		return button, refresh
	end

	function self:CreateSlider(parent, label, minimum, maximum, configKey, layoutOrder)
		local button = self:CreateButton(parent, label .. ": " .. config[configKey], layoutOrder)
		button.Activated:Connect(function()
			config[configKey] = config[configKey] >= maximum and minimum or config[configKey] + 1
			button.Text = label .. ": " .. config[configKey]
		end)
		return button
	end

	function self:CreateKeyButton(parent, label, configKey, layoutOrder)
		local button = self:CreateButton(parent, label .. ": [" .. config[configKey].Name .. "]", layoutOrder)
		local waiting = false

		button.Activated:Connect(function()
			waiting = true
			button.Text = label .. ": press key"
		end)

		UserInputService.InputBegan:Connect(function(input)
			if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
				config[configKey] = input.KeyCode
				waiting = false
				button.Text = label .. ": [" .. input.KeyCode.Name .. "]"
			end
		end)

		return button
	end

	function self:SelectTab(name)
		for pageName, page in pairs(self.Pages) do
			page.Visible = pageName == name
		end
		for tabName, button in pairs(self.TabButtons) do
			button.UIStroke.Enabled = tabName == name
		end
	end

	function self:CreateTab(name, layoutOrder)
		local button = self:CreateButton(tabs, name, layoutOrder)
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 1
		stroke.Enabled = false
		stroke.Parent = button
		button.Activated:Connect(function()
			self:SelectTab(name)
		end)
		self.TabButtons[name] = button
		return button
	end

	function self:UpdateAccent(accent)
		self.MenuStroke.Color = accent
		self.Title.TextColor3 = accent
	end

	local pageNames = {"Combat", "Visuals", "Player", "Settings", "Rage", "Connection"}
	for index, name in ipairs(pageNames) do
		self:CreatePage(name)
		self:CreateTab(name, index)
	end

	function self:Close()
		self.Menu.Visible = false
	end

	return self
end

return UI
