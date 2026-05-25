local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local arenasFolder = Workspace:WaitForChild("Arenas") --Arena
local pad1v1 = Workspace:WaitForChild("QueuePads"):WaitForChild("Pad1v1") --Matching start pad
local pad2v2 = Workspace:WaitForChild("QueuePads"):WaitForChild("Pad2v2") --2v2
local pad3v3 = Workspace:WaitForChild(("QueuePads"):WaitForChild("Pad3v3")) --3v3
local lobbySpawn = Workspace:WaitForChild("LobbySpawn") --spawn

local queue1v1 = {} --player data stored here
local queue2v2 = {} --2v2
local queue3v3 = {} --3v3
local Match_time_limit = 60 --time limit after match ends

pad1v1.Touched:Connect(function(hit)
	
	local character = hit.Parent
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid and humanoid.Health > 0 then --health of person should be greater than 0
		local player = Players:GetPlayerFromCharacter(character)
		
		if player then 
			-- Matchmaking here
			if not table.find(queue1v1,player)  and not table.find(queue2v2,player) and not table.find(queue3v3,player)  then --Check they arent already in queue
				table.insert(queue1v1,player)
				print(player.Name .. " joined the Queue. Queue size: " .. #queue1v1)
			end
		end
	end
end
)

pad2v2.Touched:Connect(function(hit) --2v2

	local character = hit.Parent
	local humanoid = character:FindFirstChild("Humanoid")
	if humanoid and humanoid.Health > 0 then
		local player = Players:GetPlayerFromCharacter(character)
		if player then 

			if not table.find(queue2v2,player) and not table.find(queue1v1,player) then -- check that the player is not in queue2v2 and queue1v1 already
				table.insert(queue2v2,player)
				print(player.Name .. " joined the Queue for 2v2. Queue size: " .. #queue2v2)
			end
		end
	end
end
)

pad3v3.Touched:Connect(function(hit)
	local character = hit.Parent
	local humanoid = character:FindFirstChild("Humanoid")

	if humanoid and humanoid.Health > 0 then
		local player = Players:GetPlayerFromCharacter(character)

		if player then
			
			if not table.find(queue3v3, player) and not table.find(queue2v2, player) and not table.find(queue1v1, player) then
				table.insert(queue3v3, player)
				print(player.Name .. " queued for 3v3! Size: " .. #queue3v3)
			end
		end
	end
end)

local function getFreeArena(expectedTag) -- Find an empty arena
	for _, arena in ipairs(arenasFolder:GetChildren()) do --ipairs return index and value of Arena models. Index doesnt matter but value is stored in arena variable
		if string.find(arena.Name, expectedTag) and arena:GetAttribute("IsBusy") == false then --Finds expectedTag in arena.Name(arena in arena1)
			return arena
		end
	end
	print("All arenas are full")
	return nil
end

--Match cleanup function

local function endMatch(playersList,arena,connections)
	for _, connection in pairs(connections) do
		if connection.Connected then connection:Disconnect() end
	end
	print("Match Ended. Teleporting back to lobby...")
	for _, player in ipairs(playersList) do
		if player and player.Character and player.Character:FindFirstChild("Humanoid") then
			player.Character.Humanoid.Health = player.Character.Humanoid.MaxHealth
			player.Character:PivotTo(lobbySpawn.CFrame)
		end
	end
	arena:SetAttribute("IsBusy",false)
end

--Main Match Initialization
local function start1v1Match(p1,p2)
	local arena = getFreeArena("Arena1v1")
	if not arena then return false end --No free arena available
	arena:SetAttribute("IsBusy",true) --locks the arena
	local char1 = p1.Character
	local char2 = p2.Character
	local hum1 = char1:FindFirstChild("Humanoid")
	local hum2 = char2:FindFirstChild("Humanoid")
	char1:PivotTo(arena.Spawn1.CFrame)
	char2:PivotTo(arena.Spawn2.CFrame)
	print("Fight " .. p1.Name .. "vs" .. p2.Name)
	
	local matchActive = true --prevents simulatenus deaths
	local deathconnections = {}
	--Win Condition 1: HP==0
	table.insert(deathconnections, hum1.Died:Connect(function()
		if matchActive then 
			matchActive = false
			print(p2.Name .. " Wins!")
					if p2:FindFirstChild("leaderstats") then --Give wins
				p2.leaderstats.Wins.Value += 1
			end
			endMatch({p1,p2},arena,deathconnections)
		end
	end))
	table.insert(deathconnections, hum2.Died:Connect(function()
		if matchActive then
			print(p1.Name .. " Wins!")
					if p1:FindFirstChild("leaderstats") then --Give wins
				p1.leaderstats.Wins.Value += 1
			end
			endMatch({p1,p2}, arena, deathconnections)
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

local function start2v2Match(p1, p2, p3, p4)
	
	local arena = getFreeArena("Arena2v2")

	if not arena then return false end -- No 2v2 arenas available

	
	local t1s1 = arena:FindFirstChild("T1_Spawn1")
	local t1s2 = arena:FindFirstChild("T1_Spawn2")
	local t2s1 = arena:FindFirstChild("T2_Spawn1")
	local t2s2 = arena:FindFirstChild("T2_Spawn2")

	if not (t1s1 and t1s2 and t2s1 and t2s2) then
		warn("Arena2v2 has no spawns!")
		return false
	end

	
	local c1, c2, c3, c4 = p1.Character, p2.Character, p3.Character, p4.Character
	if not (c1 and c2 and c3 and c4) then return false end

	local h1 = c1:FindFirstChild("Humanoid")
	local h2 = c2:FindFirstChild("Humanoid")
	local h3 = c3:FindFirstChild("Humanoid")
	local h4 = c4:FindFirstChild("Humanoid")
	if not (h1 and h2 and h3 and h4) then return false end

	
	arena:SetAttribute("IsBusy", true) --Lock Arenas
	c1:PivotTo(t1s1.CFrame)
	c2:PivotTo(t1s2.CFrame) -- p1 and p2 are Team 1

	c3:PivotTo(t2s1.CFrame)
	c4:PivotTo(t2s2.CFrame) -- p3 and p4 are Team 2

	print("2v2 STARTED: " .. p1.Name .. "&" .. p2.Name .. " VS " .. p3.Name .. "&" .. p4.Name)

	-
	local matchActive = true
	local deathConnections = {}
	local team1Alive = 2
	local team2Alive = 2

	
	local function onPlayerDied(teamNumber)
		if not matchActive then return end

		if teamNumber == 1 then
			team1Alive = team1Alive - 1
			if team1Alive <= 0 then
				matchActive = false
				print("Team 2 Wins!")
				for _, winner in ipairs({p3,p4}) do
					if winner:FindFirstChild("leaderstats") then
						winner.leaderstats.Wins.Value += 1
					end
				end
				endMatch({p1, p2, p3, p4}, arena, deathConnections)
			end
		elseif teamNumber == 2 then
			team2Alive = team2Alive - 1
			if team2Alive <= 0 then
				matchActive = false
				print("Team 1 Wins!")
				for _, winner in ipairs({p1,p2}) do
					if winner:FindFirstChild("leaderstats") then
						winner.leaderstats.Wins.Value += 1
					end
				end
				endMatch({p1, p2, p3, p4}, arena, deathConnections)
			end
		end
	end

	table.insert(deathConnections, h1.Died:Connect(function() onPlayerDied(1) end))
	table.insert(deathConnections, h2.Died:Connect(function() onPlayerDied(1) end))
	table.insert(deathConnections, h3.Died:Connect(function() onPlayerDied(2) end))
	table.insert(deathConnections, h4.Died:Connect(function() onPlayerDied(2) end))

	task.spawn(function()
		task.wait(Match_time_limit)
		if matchActive then
			matchActive = false
			print("Time's up! Draw.")
			endMatch({p1, p2, p3, p4}, arena, deathConnections)
		end
	end)

	return true
end

local function start3v3Match(p1, p2, p3, p4, p5, p6)
	local arena = getFreeArena("Arena3v3")
	if not arena then return false end


	local t1s1, t1s2, t1s3 = arena:FindFirstChild("T1_Spawn1"), arena:FindFirstChild("T1_Spawn2"), arena:FindFirstChild("T1_Spawn3")
	local t2s1, t2s2, t2s3 = arena:FindFirstChild("T2_Spawn1"), arena:FindFirstChild("T2_Spawn2"), arena:FindFirstChild("T2_Spawn3")
	if not (t1s1 and t1s2 and t1s3 and t2s1 and t2s2 and t2s3) then return false end


	local chars = {p1.Character, p2.Character, p3.Character, p4.Character, p5.Character, p6.Character}
	local hums = {}
	for i = 1, 6 do
		if not chars[i] then return false end
		hums[i] = chars[i]:FindFirstChild("Humanoid")
		if not hums[i] then return false end
	end

	
	arena:SetAttribute("IsBusy", true)
	chars[1]:PivotTo(t1s1.CFrame) chars[2]:PivotTo(t1s2.CFrame) chars[3]:PivotTo(t1s3.CFrame) -- Team 1
	chars[4]:PivotTo(t2s1.CFrame) chars[5]:PivotTo(t2s2.CFrame) chars[6]:PivotTo(t2s3.CFrame) -- Team 2


	local matchActive = true
	local deathConnections = {}
	local team1Alive = 3
	local team2Alive = 3
	local allPlayers = {p1, p2, p3, p4, p5, p6} 

	local function onPlayerDied(teamNumber)
		if not matchActive then return end
		if teamNumber == 1 then
			team1Alive = team1Alive - 1
			if team1Alive <= 0 then
				matchActive = false
				print("Team 2 Wins!")
				for _, winner in ipairs({p4,p5,p6}) do
					if winner:FindFirstChild("leaderstats") then
						winner.leaderstats.Wins.Value += 1
					end
				end
				endMatch(allPlayers, arena, deathConnections)
			end
		elseif teamNumber == 2 then
			team2Alive = team2Alive - 1
			if team2Alive <= 0 then
				matchActive = false
				print("Team 1 Wins!")
				for _, winner in ipairs({p1,p2,p3}) do
					if winner:FindFirstChild("leaderstats") then
						winner.leaderstats.Wins.Value += 1
					end
				end
				endMatch(allPlayers, arena, deathConnections)
			end
		end
	end

	
	table.insert(deathConnections, hums[1].Died:Connect(function() onPlayerDied(1) end))
	table.insert(deathConnections, hums[2].Died:Connect(function() onPlayerDied(1) end))
	table.insert(deathConnections, hums[3].Died:Connect(function() onPlayerDied(1) end))
	table.insert(deathConnections, hums[4].Died:Connect(function() onPlayerDied(2) end))
	table.insert(deathConnections, hums[5].Died:Connect(function() onPlayerDied(2) end))
	table.insert(deathConnections, hums[6].Died:Connect(function() onPlayerDied(2) end))


	task.spawn(function()
		task.wait(Match_time_limit)
		if matchActive then
			matchActive = false
			print("Time's up! Draw.")
			endMatch(allPlayers, arena, deathConnections)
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
		for i = #queue2v2, 1, -1 do
			local player = queue2v2[i]
			local character = player.Character
			if character and character:FindFirstChild("HumanoidRootPart") then
				local rootPart = character.HumanoidRootPart
				local distance = (rootPart.Position - pad2v2.Position).Magnitude
				if distance > PAD_RADIUS then
					table.remove(queue2v2,i)
					print(player.Name .. " was removed from the queue since he walked away. ")
				end
			else
				table.remove(queue2v2, i)
			end
		end
		if #queue2v2 >=4 then
			local p1 = queue2v2[1]
			local p2 = queue2v2[2]
			local p3 = queue2v2[3]
			local p4 = queue2v2[4]
			local success = start2v2Match(p1,p2,p3,p4)
			if success then
				for i = 1, 4 do
					table.remove(queue2v2,1)
				end
			end
		end	
		for i = #queue3v3, 1, -1 do 
			local player = queue3v3[i]
			local char = player.Character
			if char and char:FindFirstChild("HumanoidRootPart") then
				local dist = (char.HumanoidRootPart.Position - pad3v3.Position).Magnitude
				if dist > PAD_RADIUS then
					table.remove(queue3v3, i)
				end
			else
				table.remove(queue3v3, i)
			end
		end

		
		if #queue3v3 >= 6 then
			local success = start3v3Match(queue3v3[1], queue3v3[2], queue3v3[3], queue3v3[4], queue3v3[5], queue3v3[6])

			if success then
				for i = 1, 6 do
					table.remove(queue3v3, 1)
				end
			end
		end
	end
end)
