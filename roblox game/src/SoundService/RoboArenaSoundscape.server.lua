--!strict
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local assets = require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("AssetRegistry"))

local folder = SoundService:FindFirstChild("RoboArena") or Instance.new("Folder")
folder.Name = "RoboArena"
folder.Parent = SoundService

for name, soundId in pairs(assets.Sounds) do
	local sound = folder:FindFirstChild(name) or Instance.new("Sound")
	sound.Name = name
	sound.SoundId = soundId
	sound.Volume = 0.5
	sound.RollOffMaxDistance = 120
	sound.Parent = folder
end