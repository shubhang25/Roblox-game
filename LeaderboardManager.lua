local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService") --Store data online
local playerDatabase = DataStoreService:GetDataStore("FighterData_v1")
--Listen when player connects to server
Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	local wins = Instance.new("IntValue") --wins
	wins.Name = "Wins"
	wins.Value = 0
	wins.Parent = leaderstats
	local kills = Instance.new("IntValue") --kills
	kills.Name = "KIlls"
	kills.Value = 0 
	kills.Parent = leaderstats
	
	local playerKey = "Player_" .. player.UserId --unique player key to identify players
	local savedData = nil
	local success, errorMessage = pcall(function()
		savedData = playerDatabase:GetAsync(playerKey)
	end)
	if success then
		if savedData then --if saveddata already exists for player
			wins.Value = savedData.Wins or 0
			kills.Value = savedData.Kills or 0
			print("Successfully loaded data for " .. player.Name)
		else --if new player is there
			wins.Value = 0
			kills.Value = 0
			print(player.Name .. " is a new player!")
		end
	else
		warn("Database Error: Could not load data for " ..player.Name.. " - " ..errorMessage)
	end
end)
--Server Shutdown Protocol
game:BindToClose(function()
	print("Server shutting down. Saving all active player data...")
	-- We create a task for every player still in the server
	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(function()
			local playerKey = "Player_" .. player.UserId
			local dataToSave = {
				Wins  = player.leaderstats.Wins.Value,
				Kills = player.leaderstats.Kills.Value
			}
			--Force the save
			pcall(function()
				playerDatabase:SetAsync(playerKey, dataToSave)
			end)
		end)
	end
	-- Hold the server open for exactly 3 seconds to let the cloud catch up
	task.wait(3)
end)
