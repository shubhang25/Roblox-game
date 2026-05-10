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

--Match cleanup function
local function endMatch(player1,player2,arena,connections)
	for _,connection in pairs(connections) do --Disconnect listner to prevent memory leak
		if connection.Connected then connection:Disconnected() end
	end
	print("Match Ended. Teleporting back to lobby...")
	--Heal and teleport back to the lobby
	if player1.Character and player1.Character:FindFirstChild("Humanoid") then
		player1.Character.Humanoid.Health = player1.Character.Humanoid.MaxHealth
		player1.Character:PivotTo(lobbySpawn.CFrame)
	end
	if player2.Character and player2.Character:FindFirstChild("Humanoid") then
		player2.Character.Humanoid.Health = player2.Character.Humanoid.MaxHealth
		player2.Character:PivotTo(lobbySpawn.CFrame)
	end
	arena:SetAttribute("IsBusy",false)
end

--Main Match Initialization
local function start1v1Match(player1,player2)
	local arena = getFreeArena()
	if not arena then return false end --No free arena available
	arena:SetAttribute("IsBusy",true) --locks the arena
	local char1 = player1.Character
	local char2 = player2.Character
	local hum1 = char1:FindFirstChild("Humanoid")
	local hum2 = char2:FindFirstChild("Humanoid")
	char1:PivotTo(arena.Spawn1.CFrame)
	char2:PivotTo(arena.Spawn2.CFrame)
	print("Fight " .. player1.Name .. "vs" .. player2.Name)
	
	local matchActive = true --prevents simulatenus deaths
	local deathconnections = {}
	--Win Condition 1: HP==0
	table.insert(deathconnections, hum1.Died:Connect(function()
		if matchActive then 
			matchActive = false
			print(player2.Name .. " Wins!")
			endMatch(player1,player2,arena,deathconnections)
		end
	end))
	table.insert(deathconnections, hum2.Died:Connect(function()
		if matchActive then
			print(player1.Name .. " Wins!")
			endMatch(player1, player2, arena, deathconnections)
		end
	end))
	--Win condition 2: Time limit(Runs separately.)
	task.spawn(function()
		task.wait(Match_time_limit) --Waits till limit is reached
		if matchActive then
			matchActive = false
			print("Time's up! It's a draw") --Match draws
			endMatch(player1, player2, arena, deathconnections)
		end
	end)
	return true
end

local PAD_RADIUS = 8 --Pad's radius(diagonal)
task.spawn(function() --Runs infinitely in seperate single thread 
	while task.wait(1) do --Pauses for 1 second to avoid crash
		for i = #queue1v1, 1, -1 do --Running from below(removing 1st person will shift the index)
			local player = queue1v1[i]
			local character = player.Character
			if character and character:FindFirstChild("HumanoidRootPart") then --If player exists
				local rootPart = character.HumanoidRootPart
				local distance = (rootPart.Position - pad1v1.Position).Magnitude
				if distance > PAD_RADIUS then --If player is away from pad
					table.remove(queue1v1, i)
					print(player.Name .. " was removed from the queue since he walked away.")
				end
			else --If player got disconnected or reset
				table.remove(queue1v1, i)
			end
		end
		--Matchmaking starts
		if #queue1v1 >=2  then --more than 2 player in queue
			local p1 = queue1v1[1]
			local p2 = queue1v1[1]
			local success = start1v1Match(p1, p2) --match starts
			if success then
				table.remove(queue1v1, 1)  --removes players from queue
				table.remove(queue1v1, 1)  --removes 2nd player as its index is now 1
			end
		end
	end
end)
