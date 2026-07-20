local Players = game:GetService("Players")
local Targeting = require(script.Parent.Parent.Modules.Targeting)

local ESP = {
	Highlights = {},
}

local function applyESP(context, player)
	if player == context.LocalPlayer or not player.Character or ESP.Highlights[player] then
		return
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "FakeHackESP"
	highlight.Adornee = player.Character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = player.Character
	ESP.Highlights[player] = highlight
end

local function cleanupESP(player)
	if ESP.Highlights[player] then
		ESP.Highlights[player]:Destroy()
		ESP.Highlights[player] = nil
	end
end

function ESP.Init(context)
	local ui = context.UI
	local visualsPage = ui.Pages.Visuals

	ui:CreateHeader(visualsPage, "Visuals", 1)
	ui:CreateToggle(visualsPage, "ESP Through Walls", "ESP", 2)
	ui:CreateToggle(visualsPage, "Chams", "Chams", 3)
	ui:CreateToggle(visualsPage, "ESP Rainbow", "ESPRainbow", 7)

	Players.PlayerAdded:Connect(function(player)
		applyESP(context, player)
	end)
	Players.PlayerRemoving:Connect(cleanupESP)

	for _, player in ipairs(Players:GetPlayers()) do
		applyESP(context, player)
	end
end

function ESP.Update(context, rainbow)
	local state = context.State
	local accent = context.CurrentAccent

	for player, highlight in pairs(ESP.Highlights) do
		if player.Character then
			local part = Targeting.PartOf(context, player.Character)
			highlight.Enabled = state.ESP
			highlight.FillTransparency = state.Chams and 0.35 or 1
			highlight.FillColor = (context.AimTarget and context.AimTarget.Parent == player.Character)
				and Color3.fromRGB(255, 0, 0)
				or (state.ESPRainbow and rainbow or accent)
			highlight.OutlineColor = highlight.FillColor
		else
			cleanupESP(player)
		end
	end
end

return ESP
