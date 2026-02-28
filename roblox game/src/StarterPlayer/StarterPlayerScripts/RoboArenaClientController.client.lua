--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local configFolder = ReplicatedStorage:WaitForChild("Config")
local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local assetRegistry = require(configFolder:WaitForChild("AssetRegistry"))
local theme = require(sharedFolder:WaitForChild("PremiumTheme"))

local clientEvents = ReplicatedStorage:WaitForChild("RoboArenaClientEvents")
local battleCinematic = clientEvents:WaitForChild("BattleCinematic")
local hazardPulse = clientEvents:WaitForChild("HazardPulse")
local robotAnimationState = clientEvents:WaitForChild("RobotAnimationState")
local tutorialPrompt = clientEvents:WaitForChild("TutorialPrompt")

local function playSound(soundId: string, volume: number?)
	if soundId == "rbxassetid://0" then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = volume or 0.6
	sound.Parent = SoundService
	sound:Play()
	sound.Ended:Once(function()
		sound:Destroy()
	end)
end

local function ensurePostFx()
	local blur = Lighting:FindFirstChild("RoboArenaBlur") or Instance.new("BlurEffect")
	blur.Name = "RoboArenaBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local bloom = Lighting:FindFirstChild("RoboArenaBloom") or Instance.new("BloomEffect")
	bloom.Name = "RoboArenaBloom"
	bloom.Intensity = 0.35
	bloom.Size = 24
	bloom.Threshold = 1.1
	bloom.Parent = Lighting

	return blur
end

local blurEffect = ensurePostFx()

local playerGui = player:WaitForChild("PlayerGui")
local hud = Instance.new("ScreenGui")
hud.Name = "RoboArenaPremiumHud"
hud.ResetOnSpawn = false
hud.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.AnchorPoint = Vector2.new(0.5, 1)
panel.Position = UDim2.fromScale(0.5, 0.95)
panel.Size = UDim2.fromScale(0.56, 0.14)
panel.BackgroundColor3 = theme.Colors.Panel
panel.BackgroundTransparency = 0.18
panel.Parent = hud

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = theme.Colors.Border
stroke.Thickness = 2
stroke.Parent = panel

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, theme.Colors.NeonA),
	ColorSequenceKeypoint.new(1, theme.Colors.NeonB),
})
gradient.Rotation = 25
gradient.Parent = stroke

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.fromScale(1, 0.28)
title.BackgroundTransparency = 1
title.Text = "ROBO ARENA // MISSION FEED"
title.TextColor3 = theme.Colors.TextAccent
title.Font = theme.Typography.Header
title.TextScaled = true
title.Parent = panel

local text = Instance.new("TextLabel")
text.Name = "TutorialText"
text.AnchorPoint = Vector2.new(0.5, 1)
text.Position = UDim2.fromScale(0.5, 1)
text.Size = UDim2.fromScale(0.95, 0.7)
text.BackgroundTransparency = 1
text.TextColor3 = theme.Colors.TextPrimary
text.TextWrapped = true
text.Font = theme.Typography.Body
text.TextScaled = true
text.Text = "Initializing premium systems..."
text.Parent = panel

local function pulsePanel(color: Color3)
	local tweenIn = TweenService:Create(panel, TweenInfo.new(theme.Motion.Fast, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		BackgroundTransparency = theme.VFX.PulseMin,
		BackgroundColor3 = color,
	})
	local tweenOut = TweenService:Create(panel, TweenInfo.new(theme.Motion.Medium, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		BackgroundTransparency = theme.VFX.PulseMax,
		BackgroundColor3 = theme.Colors.Panel,
	})
	tweenIn:Play()
	tweenIn.Completed:Wait()
	tweenOut:Play()
end

local function setStatus(message: string, accent: Color3?)
	text.Text = message
	if accent then
		stroke.Color = accent
	else
		stroke.Color = theme.Colors.Border
	end
end

battleCinematic.OnClientEvent:Connect(function(payload)
	if payload.Phase == "Start" then
		setStatus("Battle initializing: " .. tostring(payload.Mode or "Unknown"), theme.Colors.NeonA)
		TweenService:Create(blurEffect, TweenInfo.new(theme.Motion.Fast), {Size = 6}):Play()
		playSound(assetRegistry.Sounds.UISweep, 0.5)
		pulsePanel(theme.Colors.Panel)
	elseif payload.Phase == "End" then
		TweenService:Create(blurEffect, TweenInfo.new(theme.Motion.Medium), {Size = 0}):Play()
		if payload.DidWin then
			setStatus("Victory secured. Great execution.", theme.Colors.Victory)
			playSound(assetRegistry.Sounds.VictorySting, 0.7)
		else
			setStatus("Defeat detected. Recalibrate and retry.", theme.Colors.Danger)
			playSound(assetRegistry.Sounds.DefeatTone, 0.7)
		end
	elseif payload.Phase == "ZoneIntro" then
		setStatus("Entering zone: " .. tostring(payload.ZoneName), theme.Colors.TextAccent)
		local zoneName = payload.ZoneName
		if zoneName == "Training" then
			playSound(assetRegistry.Sounds.AmbientTraining, 0.35)
		elseif zoneName == "Industrial" then
			playSound(assetRegistry.Sounds.AmbientIndustrial, 0.35)
		elseif zoneName == "Cyber" then
			playSound(assetRegistry.Sounds.AmbientCyber, 0.35)
		elseif zoneName == "Elite" then
			playSound(assetRegistry.Sounds.AmbientElite, 0.35)
		end
	end
end)

hazardPulse.OnClientEvent:Connect(function(payload)
	if payload.Intensity and payload.Intensity > 0.25 then
		pulsePanel(theme.Colors.Danger)
		playSound(assetRegistry.Sounds.HitSpark, 0.25)
	end
end)

robotAnimationState.OnClientEvent:Connect(function(payload)
	if payload.State == "CombatReady" then
		setStatus("Combat systems online", theme.Colors.NeonA)
		playSound(assetRegistry.Sounds.LaserShot, 0.25)
	elseif payload.State == "PartInstalled" then
		setStatus("Upgrade installed successfully", theme.Colors.TextAccent)
		playSound(assetRegistry.Sounds.UISweep, 0.4)
	elseif payload.State == "GraphicsPresetUpdated" then
		setStatus("Graphics preset updated", theme.Colors.TextAccent)
		playSound(assetRegistry.Sounds.UISweep, 0.2)
	end
end)

tutorialPrompt.OnClientEvent:Connect(function(payload)
	if not payload then return end
	local msg = string.format("Tutorial %d: %s", payload.Step or 1, payload.Text or "")
	if payload.Completed then
		msg = "Tutorial Complete! You are fully mission-ready."
	end
	setStatus(msg, theme.Colors.TextAccent)
	playSound(assetRegistry.Sounds.UISweep, 0.35)
end)

print("Robo Arena premium client controller ready for", player.Name)