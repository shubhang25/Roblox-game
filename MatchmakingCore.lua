local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local arenasFolder = Workspace:WaitForChild("Arenas") --Arena
local pad1v1 = Workspace:WaitForChild("QueuePads"):WaitForChild("Pad1v1") --Matching start pad
local lobbySpawn = Workspace:WaitForChild("LobbySpawn") --spawn

local queue1v1 = {} --player data stored here
local Match_time_limit = 60 --time limit after match ends

pad1v1.Touched:Connect(function(hit)
	
	local character = hit.Parent
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid and humanoid.Health > 0 then --health of person should be greater than 0
		local player = Players:GetPlayerFromCharacter(character)
		
		if player then 
			-- Matchmaking here
			if not table.find(queue1v1,player) then --Check they arent already in queue
				table.insert(queue1v1,player)
				print(player.Name .. " joined the Queue. Queue size: " .. #queue1v1)
			end
		end
	end
end)

local function getFreeArena() -- Find an empty arena
	for _, arena in ipairs(arenasFolder:GetChildren()) do --ipairs return index and value of Arena models. Index doesnt matter but value is stored in arena variable
		if arena:GetAttribute("IsBusy") == false then
			return arena
		end
	end
	return nil
end
