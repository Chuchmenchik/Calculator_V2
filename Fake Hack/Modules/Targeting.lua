local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Targeting = {}

function Targeting.CharOf(player)
	return player and player.Character
end

function Targeting.HumanoidOf(character)
	return character and character:FindFirstChildOfClass("Humanoid")
end

function Targeting.RootOf(character)
	return character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
end

function Targeting.PartOf(context, character)
	if not character then
		return nil
	end
	if context.Config.AimPart == "Torso" then
		return character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Torso")
			or Targeting.RootOf(character)
	end
	return character:FindFirstChild(context.Config.AimPart)
		or character:FindFirstChild("Head")
		or Targeting.RootOf(character)
end

function Targeting.IsBot(player)
	return player:IsA("Model")
		or (player:IsA("Player") and player.Character and player.Character:GetAttribute("IsBot") == true)
end

function Targeting.IsVisible(context, character, part, check)
	if not check then
		return true
	end
	if not character or not part then
		return false
	end

	local camera = context.Camera
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {context.LocalPlayer.Character, character}
	return Workspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params) == nil
end

function Targeting.ValidPlayer(context, player, forRage)
	local state = context.State
	if player == context.LocalPlayer or not player.Character then
		return false
	end

	local humanoid = Targeting.HumanoidOf(player.Character)
	local part = Targeting.PartOf(context, player.Character)
	if not humanoid or humanoid.Health <= 0 or not part then
		return false
	end

	if (forRage and state.RageTeamCheck or not forRage and state.AimTeamCheck)
		and player.Team == context.LocalPlayer.Team then
		return false
	end
	if not (forRage and state.RageBots or not forRage and state.AimBots) and Targeting.IsBot(player) then
		return false
	end
	return true, part
end

function Targeting.FindTarget(context, forRage)
	local best
	local bestDistance = math.huge
	local camera = context.Camera
	local state = context.State

	for _, player in ipairs(Players:GetPlayers()) do
		local valid, part = Targeting.ValidPlayer(context, player, forRage)
		local wallCheck = forRage and state.RageWallCheck or state.AimWallCheck
		if valid and Targeting.IsVisible(context, player.Character, part, wallCheck) then
			local screenPosition, onScreen = camera:WorldToViewportPoint(part.Position)
			local distance
			if forRage then
				distance = (part.Position - camera.CFrame.Position).Magnitude
			else
				distance = (Vector2.new(screenPosition.X, screenPosition.Y) - UserInputService:GetMouseLocation()).Magnitude
			end

			if (forRage or onScreen)
				and (forRage or distance <= context.Config.FovRadius)
				and distance < bestDistance then
				best = part
				bestDistance = distance
			end
		end
	end

	return best
end

return Targeting
