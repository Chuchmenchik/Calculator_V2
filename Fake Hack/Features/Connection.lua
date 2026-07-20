local TeleportService = game:GetService("TeleportService")

local Connection = {}

local function teleportToCurrentPlace(context)
	TeleportService:Teleport(game.PlaceId, context.LocalPlayer)
end

function Connection.Init(context)
	local page = context.UI.Pages.Connection
	context.UI:CreateHeader(page, "Connection", 1)
	context.UI:CreateToggle(page, "Fake Lag", "FakeLag", 2)
	context.UI:CreateToggle(page, "Fake Ping", "FakePing", 3)

	local rejoin = context.UI:CreateButton(page, "Rejoin Server", 4)
	rejoin.Activated:Connect(function()
		teleportToCurrentPlace(context)
	end)

	local serverHop = context.UI:CreateButton(page, "Server Hop", 5)
	serverHop.Activated:Connect(function()
		teleportToCurrentPlace(context)
	end)
end

return Connection
