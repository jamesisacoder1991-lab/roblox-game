-- ROBO ARENA: MASTER BUILDER DELUXE
-- Full server foundation: progression, robot management, durability, cosmetics, AI team battles.

local Game = game
local Players = Game:GetService("Players")
local ReplicatedStorage = Game:GetService("ReplicatedStorage")
local HttpService = Game:GetService("HttpService")
local DataStoreService = Game:GetService("DataStoreService")
local MarketplaceService = Game:GetService("MarketplaceService")

local Config = {
    SkillPerInstall = 6,
    SkillPerWinBase = 24,
    SkillPerLossBase = 10,
    BaseBattleCurrency = 90,
    BattleDuration = 170,
    SellRatio = 0.45,
    TransferCostByRarity = { Common = 0, Rare = 25, Epic = 65, Legendary = 140 },
    RepairCostPerDurability = 1.25,
    SchemaVersion = 1,
    AutosaveSeconds = 180,
    MatchmakingTickSeconds = 3,

    AdminUserIds = { 123456789 }, -- replace with your real Roblox UserId(s)
    AdminRateLimitSeconds = 1.0,

    FreeGarageSlots = 6,
    FreeInventoryPartCap = 120,
    FreeDailyRareAttempts = 5,

    CurrencyPackCatalog = {
        Starter = { ProductId = 1001001, Robux = 29, Currency = 1000 },
        Builder = { ProductId = 1001002, Robux = 79, Currency = 3200 },
    },

    ConvenienceProducts = {
        SkipRepairWait = { ProductId = 1002001, Robux = 15 },
        ExtraRareAttempts = { ProductId = 1002002, Robux = 20, ExtraAttempts = 3 },
        GarageSlot = { ProductId = 1002003, Robux = 35, Slots = 2 },
        InventorySlot = { ProductId = 1002004, Robux = 25, Slots = 30 },
        EventPass = { ProductId = 1002005, Robux = 120, DurationSeconds = 7 * 24 * 60 * 60 },
        PremiumChallengePack = { ProductId = 1002006, Robux = 45, ExtraChallenges = 3 },
    },

    CrateCatalog = {
        PremiumGearCrate = { ProductId = 1003001, Robux = 50, CurrencyBoost = 0.10, DurationSeconds = 3600, CosmeticPool = { "Skin_Neon", "Paint_Red", "Paint_Blue", "Decal_Thunder" } },
    },

    LevelThresholds = { 0, 100, 200, 350, 500, 850, 1200, 1600, 2000, 2600 },

    Ranks = {
        { Name = "Rookie", MinLevel = 1, MinSkill = 0, RewardMultiplier = 1.00, UnlockRarity = "Common", TeamLimit = 1 },
        { Name = "Amateur", MinLevel = 3, MinSkill = 200, RewardMultiplier = 1.25, UnlockRarity = "Rare", TeamLimit = 2 },
        { Name = "Pro", MinLevel = 5, MinSkill = 500, RewardMultiplier = 1.55, UnlockRarity = "Epic", TeamLimit = 3 },
        { Name = "Elite", MinLevel = 7, MinSkill = 1200, RewardMultiplier = 1.95, UnlockRarity = "Legendary", TeamLimit = 4 },
        { Name = "Legend", MinLevel = 9, MinSkill = 2000, RewardMultiplier = 2.40, UnlockRarity = "Legendary", TeamLimit = 5 },
    },

    RarityOrder = { Common = 1, Rare = 2, Epic = 3, Legendary = 4 },
    StarterParts = { "CPU_Common", "Motor_Common", "Armor_Common" },

    HazardByRank = {
        Rookie = { SpawnRate = 0.10, MinDamage = 2, MaxDamage = 5, SlowChance = 0.05 },
        Amateur = { SpawnRate = 0.18, MinDamage = 4, MaxDamage = 8, SlowChance = 0.09 },
        Pro = { SpawnRate = 0.28, MinDamage = 6, MaxDamage = 11, SlowChance = 0.12 },
        Elite = { SpawnRate = 0.38, MinDamage = 9, MaxDamage = 15, SlowChance = 0.15 },
        Legend = { SpawnRate = 0.50, MinDamage = 12, MaxDamage = 20, SlowChance = 0.20 },
    },

    NpcTiers = {
        Rookie = { MinPlayerRank = "Rookie", MinLevel = 1, MaxLevel = 2, TeamSize = { 1, 1 }, PowerScale = 0.78, RewardScale = 0.9 },
        Amateur = { MinPlayerRank = "Amateur", MinLevel = 3, MaxLevel = 4, TeamSize = { 1, 2 }, PowerScale = 0.92, RewardScale = 1.15 },
        Pro = { MinPlayerRank = "Pro", MinLevel = 5, MaxLevel = 6, TeamSize = { 2, 3 }, PowerScale = 1.08, RewardScale = 1.45 },
        Elite = { MinPlayerRank = "Elite", MinLevel = 7, MaxLevel = 8, TeamSize = { 3, 4 }, PowerScale = 1.28, RewardScale = 1.90 },
        Legend = { MinPlayerRank = "Legend", MinLevel = 9, MaxLevel = 10, TeamSize = { 4, 5 }, PowerScale = 1.50, RewardScale = 2.35 },
    },

    PartCatalog = {
        CPU_Common = { Type = "CPU", Rarity = "Common", Cost = 90, MinLevel = 1, MinRank = "Rookie", Power = 8 },
        Motor_Common = { Type = "Motor", Rarity = "Common", Cost = 100, MinLevel = 1, MinRank = "Rookie", Power = 9 },
        Armor_Common = { Type = "Armor", Rarity = "Common", Cost = 110, MinLevel = 1, MinRank = "Rookie", Power = 10 },
        Sensor_Common = { Type = "Sensor", Rarity = "Common", Cost = 120, MinLevel = 2, MinRank = "Rookie", Power = 11 },
        GPU_Common = { Type = "GPU", Rarity = "Common", Cost = 120, MinLevel = 2, MinRank = "Rookie", Power = 11 },

        Weapon_Rare = { Type = "Weapon", Rarity = "Rare", Cost = 260, MinLevel = 3, MinRank = "Amateur", Power = 16 },
        CPU_Rare = { Type = "CPU", Rarity = "Rare", Cost = 220, MinLevel = 3, MinRank = "Amateur", Power = 14 },
        Armor_Rare = { Type = "Armor", Rarity = "Rare", Cost = 250, MinLevel = 3, MinRank = "Amateur", Power = 16 },
        Sensor_Rare = { Type = "Sensor", Rarity = "Rare", Cost = 280, MinLevel = 4, MinRank = "Amateur", Power = 15 },
        GPU_Rare = { Type = "GPU", Rarity = "Rare", Cost = 280, MinLevel = 4, MinRank = "Amateur", Power = 15 },

        Weapon_Epic = { Type = "Weapon", Rarity = "Epic", Cost = 620, MinLevel = 5, MinRank = "Pro", Power = 22 },
        CPU_Epic = { Type = "CPU", Rarity = "Epic", Cost = 540, MinLevel = 5, MinRank = "Pro", Power = 20 },
        Armor_Epic = { Type = "Armor", Rarity = "Epic", Cost = 600, MinLevel = 5, MinRank = "Pro", Power = 21 },
        Sensor_Epic = { Type = "Sensor", Rarity = "Epic", Cost = 680, MinLevel = 6, MinRank = "Pro", Power = 20 },

        Weapon_Legendary = { Type = "Weapon", Rarity = "Legendary", Cost = 1500, MinLevel = 7, MinRank = "Elite", Power = 30 },
        CPU_Legendary = { Type = "CPU", Rarity = "Legendary", Cost = 1400, MinLevel = 7, MinRank = "Elite", Power = 28 },
        Armor_Legendary = { Type = "Armor", Rarity = "Legendary", Cost = 1600, MinLevel = 7, MinRank = "Elite", Power = 32 },
        Sensor_Legendary = { Type = "Sensor", Rarity = "Legendary", Cost = 1700, MinLevel = 8, MinRank = "Elite", Power = 29 },
    },

    CosmeticCatalog = {
        Paint_Red = { Cost = 120 },
        Paint_Blue = { Cost = 120 },
        Decal_Thunder = { Cost = 300 },
        Skin_Neon = { Cost = 600 },
        Skin_Champion = { Cost = 0, UnlockAchievement = "WinStreak3" },
    },

    AttachmentCatalog = {
        Wings_Flair = { Cost = 450, CosmeticOnly = true },
        Shield_Event = { Cost = 800, EventBuff = { Type = "Shielded", Value = 0.08 } },
        Booster_Event = { Cost = 900, EventBuff = { Type = "QuickBoost", Value = 0.10 } },
    },

    VisualConfig = {
        ColorPalette = {
            Primary = "#00E5FF",
            Secondary = "#FF3EF2",
            Accent = "#6BFF8B",
            Danger = "#FF5A5A",
            NeutralDark = "#1A1F2A",
        },
        Lighting = {
            MobileFriendly = true,
            NeonGlowIntensity = 0.65,
            DynamicShadows = false,
            DirectionalLightEnabled = true,
        },
        ParticleBudget = {
            Low = 60,
            Medium = 120,
            High = 200,
        },
        GraphicsPresets = {
            Low = { ParticleScale = 0.45, GlowScale = 0.5, ShadowDetail = 0.2 },
            Medium = { ParticleScale = 0.75, GlowScale = 0.8, ShadowDetail = 0.45 },
            High = { ParticleScale = 1.0, GlowScale = 1.0, ShadowDetail = 0.8 },
        },
        ArenaZones = {
            Training = { Theme = "CleanNeonGrid", Hazards = { "ConveyorBelt" }, Ambient = "SoftBlue" },
            Industrial = { Theme = "MetalPlatforms", Hazards = { "Spikes", "ConveyorBelt" }, Ambient = "AmberSteel" },
            Cyber = { Theme = "NeonCity", Hazards = { "MagneticField", "ElectricFloor" }, Ambient = "PurpleSky" },
            Elite = { Theme = "EnergyBarrier", Hazards = { "Spikes", "ElectricFloor", "MagneticField" }, Ambient = "CyanCore" },
        },
        AnimationProfiles = {
            Idle = { Breathing = true, JointSway = true, HeadRotation = true },
            Movement = { Inertia = true, TurnEasing = true, BoostTrail = true },
            Attack = { ChargeUpFlash = true, Recoil = true, ProjectilePulse = true },
            Damage = { Sparks = true, Smoke = true, ArmorFlash = true },
            BuffDebuff = { BuffAura = true, DebuffFlicker = true },
            EndStates = { VictoryPose = true, DefeatShutdown = true },
        },
        PostProcessing = {
            Bloom = { Intensity = 0.35, Size = 24, Threshold = 1.1 },
            ColorCorrection = { Saturation = 0.08, Contrast = 0.1, Brightness = 0.02, TintColor = "#C8F6FF" },
            Atmosphere = { Density = 0.28, Haze = 1.4, Glare = 0.15, Color = "#7FD9FF", Decay = "#3A5A84" },
        },
        PremiumFX = {
            NeonPanelPulseHz = 0.6,
            HologramScanlineAlpha = 0.12,
            WeaponTrailLifetime = 0.18,
            ImpactSparkBurst = 12,
        },
    },
}

local function clamp(v, minV, maxV)
    if v < minV then return minV end
    if v > maxV then return maxV end
    return v
end

local function deepCopy(tbl)
    local out = {}
    for k, val in pairs(tbl) do
        out[k] = type(val) == "table" and deepCopy(val) or val
    end
    return out
end

local function getRankIndex(rankName)
    for index, rankData in ipairs(Config.Ranks) do
        if rankData.Name == rankName then return index end
    end
    return 1
end

local function getTeamLimitForRank(rankName)
    local idx = getRankIndex(rankName)
    return Config.Ranks[idx].TeamLimit
end

local function addCount(map, key, amount)
    map[key] = (map[key] or 0) + amount
end

local function spendCount(map, key, amount)
    local current = map[key] or 0
    if current < amount then return false end
    map[key] = current - amount
    if map[key] <= 0 then map[key] = nil end
    return true
end

local PlayerDataService = {}
PlayerDataService.__index = PlayerDataService

function PlayerDataService.new()
    local self = setmetatable({}, PlayerDataService)
    self.PlayerData = {}
    return self
end

function PlayerDataService:InitializePlayer(player)
    self.PlayerData[player.UserId] = {
        Skill = 0,
        Level = 1,
        Rank = "Rookie",
        RankIndex = 1,
        RankingScore = 1000,
        Currency = 320,
        Wins = 0,
        Losses = 0,
        TotalBattles = 0,
        Inventory = {},
        RepairKits = 0,
        GarageSlotLimit = Config.FreeGarageSlots,
        InventoryPartLimit = Config.FreeInventoryPartCap,
        DailyRareAttempts = Config.FreeDailyRareAttempts,
        DailyChallenges = { Base = 3, Bonus = 0 },
        ActiveBoosts = {},
        EventPass = { Active = false, ExpiresAt = 0 },
        GraphicsSettings = { Preset = "Medium", ParticleScale = 0.75, GlowScale = 0.8, ShadowDetail = 0.45 },
        Tutorial = { Completed = false, Step = 1 },
        GarageRobots = {},
        ActiveTeam = {},
        UnlockedCosmetics = {},
        UnlockedAttachments = {},
        Achievements = {
            PerfectInstalls = 0,
            WinStreak = 0,
            Unlocked = {},
        },
    }
end

function PlayerDataService:GetPlayerData(player)
    return self.PlayerData[player.UserId]
end

function PlayerDataService:GetLevelFromSkill(skill)
    local level = 1
    for index, threshold in ipairs(Config.LevelThresholds) do
        if skill >= threshold then level = index else break end
    end
    return clamp(level, 1, 10)
end

function PlayerDataService:UpdateRankForData(data)
    local oldRank = data.Rank
    local nextRankIndex = data.RankIndex

    for index, rankData in ipairs(Config.Ranks) do
        if index > nextRankIndex and data.Level >= rankData.MinLevel and data.Skill >= rankData.MinSkill then
            nextRankIndex = index
        end
    end

    data.RankIndex = nextRankIndex
    data.Rank = Config.Ranks[nextRankIndex].Name
    return oldRank ~= data.Rank
end

function PlayerDataService:AddSkill(player, amount)
    local data = self:GetPlayerData(player)
    if not data then return false, false end

    data.Skill += math.max(0, amount)
    local oldLevel = data.Level
    data.Level = self:GetLevelFromSkill(data.Skill)

    local leveledUp = data.Level > oldLevel
    local rankUp = self:UpdateRankForData(data)
    return leveledUp, rankUp
end

function PlayerDataService:AddCurrency(player, amount)
    local data = self:GetPlayerData(player)
    if data then data.Currency += math.max(0, amount) end
end

function PlayerDataService:SpendCurrency(player, amount)
    local data = self:GetPlayerData(player)
    if not data or data.Currency < amount then return false end
    data.Currency -= amount
    return true
end

function PlayerDataService:AdjustRankingScore(player, delta)
    local data = self:GetPlayerData(player)
    if data then data.RankingScore = math.max(0, data.RankingScore + delta) end
end

function PlayerDataService:RecordBattleResult(player, didWin)
    local data = self:GetPlayerData(player)
    if not data then return end

    data.TotalBattles += 1
    if didWin then
        data.Wins += 1
        data.Achievements.WinStreak += 1
    else
        data.Losses += 1
        data.Achievements.WinStreak = 0
    end

    if data.Achievements.WinStreak >= 3 then
        data.Achievements.Unlocked.WinStreak3 = true
        data.UnlockedCosmetics.Skin_Champion = true
    end
end

function PlayerDataService:GetProgressionSnapshot(player)
    local data = self:GetPlayerData(player)
    if not data then return nil end

    return {
        Skill = data.Skill,
        Level = data.Level,
        Rank = data.Rank,
        RankingScore = data.RankingScore,
        Currency = data.Currency,
        Wins = data.Wins,
        Losses = data.Losses,
        TotalBattles = data.TotalBattles,
        ActiveTeamSize = #data.ActiveTeam,
        TeamLimit = getTeamLimitForRank(data.Rank),
        GarageCount = #data.GarageRobots,
        Achievements = deepCopy(data.Achievements),
    }
end

function PlayerDataService:GetTotalInventoryCount(player)
    local data = self:GetPlayerData(player)
    if not data then return 0 end
    local total = 0
    for _, count in pairs(data.Inventory) do
        total += count
    end
    return total
end

function PlayerDataService:HasActiveCurrencyBoost(player)
    local data = self:GetPlayerData(player)
    if not data then return 0 end
    local now = os.time()
    local boost = 0
    for i = #data.ActiveBoosts, 1, -1 do
        local b = data.ActiveBoosts[i]
        if b.ExpiresAt <= now then
            table.remove(data.ActiveBoosts, i)
        elseif b.Type == "Currency" then
            boost = math.max(boost, b.Value)
        end
    end
    return boost
end


local RobotBuilder = {}
RobotBuilder.__index = RobotBuilder

function RobotBuilder.new(playerDataService)
    local self = setmetatable({}, RobotBuilder)
    self.PlayerDataService = playerDataService
    return self
end

function RobotBuilder:IsPartUnlockedForPlayer(player, partId)
    local data = self.PlayerDataService:GetPlayerData(player)
    local part = Config.PartCatalog[partId]
    if not data or not part then return false, "Invalid player or part" end

    if data.Level < part.MinLevel then return false, "Level too low" end
    if data.RankIndex < getRankIndex(part.MinRank) then return false, "Rank too low" end

    local maxRarity = Config.Ranks[data.RankIndex].UnlockRarity
    if Config.RarityOrder[part.Rarity] > Config.RarityOrder[maxRarity] then
        return false, "Rarity locked"
    end

    return true, "Unlocked"
end

function RobotBuilder:CreateEmptyRobot(player, name)
    return {
        Id = HttpService:GenerateGUID(false),
        Owner = player.UserId,
        Name = name or (player.Name .. " Bot"),
        Role = "Attacker",
        Parts = {},
        Stats = { HP = 25, Attack = 5, AttackSpeed = 1, Defense = 1, Speed = 1, Accuracy = 55 },
        Buffs = {},
        Debuffs = {},
        Cosmetics = { Color = nil, Decal = nil, Skin = nil },
        Attachment = nil,
        Metadata = { InstallHistory = {} },
    }
end

function RobotBuilder:ApplyPartStatDelta(robot, part, isRemoving)
    local baseQuality = (part.Quality or 1)
    local durabilityScale = clamp((part.Durability or 100) / 100, 0.60, 1)
    local mult = baseQuality * durabilityScale * (part.Working and 1 or 0.45)
    if isRemoving then mult *= -1 end
    local p = part.Power

    if part.Type == "CPU" then
        robot.Stats.AttackSpeed += p * 0.06 * mult
    elseif part.Type == "GPU" then
        robot.Stats.Accuracy += p * 0.90 * mult
    elseif part.Type == "Motor" then
        robot.Stats.Speed += p * 0.08 * mult
    elseif part.Type == "Armor" then
        robot.Stats.HP += p * 1.20 * mult
        robot.Stats.Defense += p * 0.30 * mult
    elseif part.Type == "Weapon" then
        robot.Stats.Attack += p * 0.92 * mult
    elseif part.Type == "Sensor" then
        robot.Stats.Accuracy += p * 0.65 * mult
    end
end

function RobotBuilder:RecalculateRobotStats(robot)
    robot.Stats = { HP = 25, Attack = 5, AttackSpeed = 1, Defense = 1, Speed = 1, Accuracy = 55 }
    for _, part in ipairs(robot.Parts) do
        self:ApplyPartStatDelta(robot, part, false)
    end

    robot.Buffs = {}
    robot.Debuffs = {}
    for _, part in ipairs(robot.Parts) do
        if part.Working and part.Quality >= 0.92 then
            table.insert(robot.Buffs, { Type = "PerfectInstall", Value = 0.10 })
        elseif not part.Working then
            table.insert(robot.Debuffs, { Type = "Malfunction", Value = 0.08 })
        end
        if part.Durability and part.Durability <= 25 then
            table.insert(robot.Debuffs, { Type = "WornPart", Value = 0.06 })
        end
    end

    if robot.Attachment and Config.AttachmentCatalog[robot.Attachment] then
        local buff = Config.AttachmentCatalog[robot.Attachment].EventBuff
        if buff then table.insert(robot.Buffs, deepCopy(buff)) end
    end
end

function RobotBuilder:GiveStarterRobot(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:CreateEmptyRobot(player)

    for _, partId in ipairs(Config.StarterParts) do
        local part = Config.PartCatalog[partId]
        table.insert(robot.Parts, {
            Id = partId,
            Type = part.Type,
            Rarity = part.Rarity,
            Power = part.Power,
            Quality = 0.8,
            Working = true,
            Durability = 100,
            Installation = { Wiring = 0.8, Screwing = 0.8, Placement = 0.8 },
            Owner = player.UserId,
        })
    end

    self:RecalculateRobotStats(robot)
    table.insert(data.GarageRobots, robot)
    data.ActiveTeam = { robot.Id }
    return robot
end

function RobotBuilder:FindRobot(player, robotId)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return nil end
    for _, robot in ipairs(data.GarageRobots) do
        if robot.Id == robotId then return robot end
    end
    return nil
end

function RobotBuilder:GetUnlockedPartsForPlayer(player)
    local out = {}
    for partId, part in pairs(Config.PartCatalog) do
        local unlocked = self:IsPartUnlockedForPlayer(player, partId)
        if unlocked then out[partId] = deepCopy(part) end
    end
    return out
end

function RobotBuilder:GetNextUnlocksForPlayer(player)
    local upcoming = {}
    for partId, part in pairs(Config.PartCatalog) do
        local unlocked = self:IsPartUnlockedForPlayer(player, partId)
        if not unlocked then
            table.insert(upcoming, { Id = partId, MinLevel = part.MinLevel, MinRank = part.MinRank, Rarity = part.Rarity })
        end
    end
    table.sort(upcoming, function(a, b)
        if a.MinLevel == b.MinLevel then return getRankIndex(a.MinRank) < getRankIndex(b.MinRank) end
        return a.MinLevel < b.MinLevel
    end)
    return upcoming
end

function RobotBuilder:BuyPart(player, partId)
    local data = self.PlayerDataService:GetPlayerData(player)
    local part = Config.PartCatalog[partId]
    if not data or not part then return false, "Unknown part" end

    local unlocked, reason = self:IsPartUnlockedForPlayer(player, partId)
    if not unlocked then return false, reason end
    if self.PlayerDataService:GetTotalInventoryCount(player) >= data.InventoryPartLimit then
        return false, "Inventory full"
    end
    if not self.PlayerDataService:SpendCurrency(player, part.Cost) then return false, "Not enough currency" end

    addCount(data.Inventory, partId, 1)
    return true, { InventoryCount = data.Inventory[partId], Currency = data.Currency }
end

function RobotBuilder:SellPart(player, partId, quantity)
    local data = self.PlayerDataService:GetPlayerData(player)
    local part = Config.PartCatalog[partId]
    if not data or not part then return false, "Unknown part" end

    local qty = clamp(math.floor(quantity or 1), 1, 99)
    if not spendCount(data.Inventory, partId, qty) then return false, "Not enough parts in inventory" end

    local refund = math.floor(part.Cost * Config.SellRatio * qty)
    self.PlayerDataService:AddCurrency(player, refund)
    return true, { CurrencyGained = refund, Currency = data.Currency }
end

function RobotBuilder:CreateExtraRobot(player, robotName)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false, "Missing player data" end
    if #data.GarageRobots >= data.GarageSlotLimit then
        return false, "Garage full"
    end

    for _, requiredPart in ipairs(Config.StarterParts) do
        if (data.Inventory[requiredPart] or 0) < 1 then
            return false, "Need starter components in inventory: " .. requiredPart
        end
    end

    for _, requiredPart in ipairs(Config.StarterParts) do spendCount(data.Inventory, requiredPart, 1) end

    local robot = self:CreateEmptyRobot(player, robotName)
    for _, requiredPart in ipairs(Config.StarterParts) do
        local part = Config.PartCatalog[requiredPart]
        table.insert(robot.Parts, {
            Id = requiredPart,
            Type = part.Type,
            Rarity = part.Rarity,
            Power = part.Power,
            Quality = 0.75,
            Working = true,
            Durability = 100,
            Installation = { Wiring = 0.75, Screwing = 0.75, Placement = 0.75 },
            Owner = player.UserId,
        })
    end
    self:RecalculateRobotStats(robot)

    table.insert(data.GarageRobots, robot)
    if #data.ActiveTeam < getTeamLimitForRank(data.Rank) then table.insert(data.ActiveTeam, robot.Id) end
    return true, robot
end

function RobotBuilder:GenerateInstallOutcome(player, part, minigameScores)
    local data = self.PlayerDataService:GetPlayerData(player)
    local rarityPenalty = ({ Common = 0.00, Rare = 0.03, Epic = 0.07, Legendary = 0.12 })[part.Rarity] or 0

    local wiring = clamp((minigameScores and minigameScores.Wiring) or 0.55, 0.3, 1)
    local screwing = clamp((minigameScores and minigameScores.Screwing) or 0.55, 0.3, 1)
    local placement = clamp((minigameScores and minigameScores.Placement) or 0.55, 0.3, 1)

    local cpuWeight = (part.Type == "CPU") and 0.55 or 0.25
    local screwWeight = ((part.Type == "Armor" or part.Type == "Motor" or part.Type == "Weapon") and 0.50 or 0.25)
    local placeWeight = ((part.Type == "Sensor" or part.Type == "GPU" or part.Type == "Weapon") and 0.45 or 0.25)

    local weightSum = cpuWeight + screwWeight + placeWeight
    local quality = (wiring * cpuWeight + screwing * screwWeight + placement * placeWeight) / weightSum
    local successChance = clamp((0.50 + data.Level * 0.03 - rarityPenalty) * quality, 0.18, 0.97)
    local working = math.random() < successChance

    return quality, working, { Wiring = wiring, Screwing = screwing, Placement = placement }
end

function RobotBuilder:InstallPart(player, robotId, partId, minigameScores)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:FindRobot(player, robotId)
    local part = Config.PartCatalog[partId]
    if not data or not robot then return false, "Robot not found" end
    if not part then return false, "Unknown part" end

    local unlocked, reason = self:IsPartUnlockedForPlayer(player, partId)
    if not unlocked then return false, reason end
    if part.Rarity ~= "Common" and data.DailyRareAttempts <= 0 then
        return false, "No rare install attempts left today"
    end
    if not spendCount(data.Inventory, partId, 1) then return false, "Part not in inventory" end

    local quality, working, channels = self:GenerateInstallOutcome(player, part, minigameScores)
    local builtPart = {
        Id = partId,
        Type = part.Type,
        Rarity = part.Rarity,
        Power = part.Power,
        Quality = quality,
        Working = working,
        Durability = 100,
        Installation = channels,
        Owner = player.UserId,
    }

    table.insert(robot.Parts, builtPart)
    table.insert(robot.Metadata.InstallHistory, { PartId = partId, Quality = quality, Owner = player.UserId })

    self:RecalculateRobotStats(robot)
    if working and quality >= 0.92 then
        data.Achievements.PerfectInstalls += 1
    end

    if part.Rarity ~= "Common" then data.DailyRareAttempts -= 1 end
    self.PlayerDataService:AddSkill(player, math.floor(Config.SkillPerInstall * quality))
    return true, builtPart
end

function RobotBuilder:RemovePart(player, robotId, partIndex)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:FindRobot(player, robotId)
    if not data or not robot then return false, "Robot not found" end

    local index = math.floor(partIndex or 0)
    local part = robot.Parts[index]
    if not part then return false, "Part index invalid" end

    table.remove(robot.Parts, index)
    self:RecalculateRobotStats(robot)
    addCount(data.Inventory, part.Id, 1)

    return true, { RemovedPart = part.Id, InventoryCount = data.Inventory[part.Id] }
end

function RobotBuilder:TransferPartBetweenRobots(player, fromRobotId, toRobotId, partIndex)
    local data = self.PlayerDataService:GetPlayerData(player)
    local fromRobot = self:FindRobot(player, fromRobotId)
    local toRobot = self:FindRobot(player, toRobotId)
    if not data or not fromRobot or not toRobot then return false, "Robot not found" end

    local index = math.floor(partIndex or 0)
    local part = fromRobot.Parts[index]
    if not part then return false, "Part index invalid" end

    local transferCost = Config.TransferCostByRarity[part.Rarity] or 0
    if transferCost > 0 and not self.PlayerDataService:SpendCurrency(player, transferCost) then
        return false, "Not enough currency to transfer"
    end

    table.remove(fromRobot.Parts, index)
    table.insert(toRobot.Parts, part)
    self:RecalculateRobotStats(fromRobot)
    self:RecalculateRobotStats(toRobot)

    return true, { TransferCost = transferCost, Currency = data.Currency }
end

function RobotBuilder:RepairRobotPart(player, robotId, partIndex, useKit)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:FindRobot(player, robotId)
    if not data or not robot then return false, "Robot not found" end

    local index = math.floor(partIndex or 0)
    local part = robot.Parts[index]
    if not part then return false, "Part index invalid" end

    if (part.Durability or 100) >= 100 then return true, { Repaired = 0, Currency = data.Currency } end

    if useKit and data.RepairKits > 0 then
        data.RepairKits -= 1
        part.Durability = 100
    else
        local missing = 100 - (part.Durability or 100)
        local cost = math.floor(missing * Config.RepairCostPerDurability)
        if not self.PlayerDataService:SpendCurrency(player, cost) then return false, "Not enough currency" end
        part.Durability = 100
    end

    self:RecalculateRobotStats(robot)
    return true, { Durability = part.Durability, Currency = data.Currency, RepairKits = data.RepairKits }
end

function RobotBuilder:ApplyCosmetic(player, robotId, category, cosmeticId)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:FindRobot(player, robotId)
    local cosmetic = Config.CosmeticCatalog[cosmeticId]
    if not data or not robot or not cosmetic then return false, "Invalid request" end

    if cosmetic.UnlockAchievement and not data.Achievements.Unlocked[cosmetic.UnlockAchievement] then
        return false, "Cosmetic locked"
    end

    if cosmetic.Cost > 0 and not self.PlayerDataService:SpendCurrency(player, cosmetic.Cost) then
        return false, "Not enough currency"
    end

    if category == "Color" then robot.Cosmetics.Color = cosmeticId
    elseif category == "Decal" then robot.Cosmetics.Decal = cosmeticId
    elseif category == "Skin" then robot.Cosmetics.Skin = cosmeticId
    else return false, "Unknown cosmetic category" end

    data.UnlockedCosmetics[cosmeticId] = true
    return true, { Cosmetics = deepCopy(robot.Cosmetics), Currency = data.Currency }
end

function RobotBuilder:EquipAttachment(player, robotId, attachmentId)
    local data = self.PlayerDataService:GetPlayerData(player)
    local robot = self:FindRobot(player, robotId)
    local attachment = Config.AttachmentCatalog[attachmentId]
    if not data or not robot or not attachment then return false, "Invalid attachment" end

    if not self.PlayerDataService:SpendCurrency(player, attachment.Cost) then return false, "Not enough currency" end

    robot.Attachment = attachmentId
    data.UnlockedAttachments[attachmentId] = true
    self:RecalculateRobotStats(robot)

    return true, { Attachment = attachmentId, Currency = data.Currency }
end

function RobotBuilder:SetActiveTeam(player, robotIds)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false, "No player data" end

    local teamLimit = getTeamLimitForRank(data.Rank)
    if type(robotIds) ~= "table" or #robotIds < 1 or #robotIds > teamLimit then
        return false, "Team size must be between 1 and " .. teamLimit
    end

    local seen, valid = {}, {}
    for _, robotId in ipairs(robotIds) do
        if not seen[robotId] then
            if not self:FindRobot(player, robotId) then return false, "Robot not found: " .. tostring(robotId) end
            table.insert(valid, robotId)
            seen[robotId] = true
        end
    end

    data.ActiveTeam = valid
    return true, valid
end

function RobotBuilder:GetActiveTeamRobots(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return {} end

    local team = {}
    for _, id in ipairs(data.ActiveTeam) do
        local robot = self:FindRobot(player, id)
        if robot then table.insert(team, robot) end
    end

    if #team == 0 and #data.GarageRobots > 0 then
        team = { data.GarageRobots[1] }
    end

    return team
end

function RobotBuilder:ApplyDurabilityLossToTeam(team, intensity)
    for _, robot in ipairs(team) do
        for _, part in ipairs(robot.Parts) do
            local loss = math.random(1, 3) + intensity
            part.Durability = clamp((part.Durability or 100) - loss, 0, 100)
        end
        self:RecalculateRobotStats(robot)
    end
end

local NpcBattleService = {}
NpcBattleService.__index = NpcBattleService

function NpcBattleService.new(playerDataService)
    return setmetatable({ PlayerDataService = playerDataService }, NpcBattleService)
end

function NpcBattleService:GetAvailableNpcTiers(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return {} end

    local out = {}
    for name, tier in pairs(Config.NpcTiers) do
        if data.RankIndex >= getRankIndex(tier.MinPlayerRank) then
            table.insert(out, { Name = name, LevelRange = { tier.MinLevel, tier.MaxLevel }, TeamSize = tier.TeamSize })
        end
    end
    table.sort(out, function(a, b) return getRankIndex(a.Name) < getRankIndex(b.Name) end)
    return out
end

function NpcBattleService:GetPartPoolForTier(tierName)
    local tier = Config.NpcTiers[tierName]
    if not tier then return {} end

    local pool = {}
    for partId, part in pairs(Config.PartCatalog) do
        local rankOk = getRankIndex(part.MinRank) <= getRankIndex(tierName)
        local levelOk = part.MinLevel >= tier.MinLevel and part.MinLevel <= tier.MaxLevel
        if rankOk and levelOk then
            table.insert(pool, { Id = partId, Type = part.Type, Rarity = part.Rarity, Power = part.Power })
        end
    end
    return pool
end

function NpcBattleService:BuildNpcRobotFromPool(tierName, partPool)
    local tier = Config.NpcTiers[tierName]
    local robot = {
        Id = HttpService:GenerateGUID(false),
        Owner = 0,
        Name = tierName .. " NPC Bot",
        Role = "Attacker",
        Parts = {},
        Stats = { HP = 24, Attack = 6, AttackSpeed = 1, Defense = 1, Speed = 1, Accuracy = 58 },
        Buffs = {},
        Debuffs = {},
        Cosmetics = {},
        Metadata = { InstallHistory = {} },
    }

    local partCount = clamp(getRankIndex(tierName) + 2, 3, 6)
    for _ = 1, partCount do
        if #partPool == 0 then break end
        local pick = partPool[math.random(1, #partPool)]
        local quality = clamp(0.75 + math.random() * 0.15, 0.75, 0.90)
        local p = pick.Power
        local m = quality * tier.PowerScale

        table.insert(robot.Parts, {
            Id = pick.Id,
            Type = pick.Type,
            Rarity = pick.Rarity,
            Power = p,
            Quality = quality,
            Working = true,
            Durability = 100,
        })

        if pick.Type == "CPU" then robot.Stats.AttackSpeed += p * 0.055 * m
        elseif pick.Type == "GPU" then robot.Stats.Accuracy += p * 0.82 * m
        elseif pick.Type == "Motor" then robot.Stats.Speed += p * 0.07 * m
        elseif pick.Type == "Armor" then robot.Stats.HP += p * 1.15 * m; robot.Stats.Defense += p * 0.28 * m
        elseif pick.Type == "Weapon" then robot.Stats.Attack += p * 0.88 * m
        elseif pick.Type == "Sensor" then robot.Stats.Accuracy += p * 0.58 * m end
    end

    if tierName == "Legend" then
        table.insert(robot.Buffs, { Type = "HazardDodge", Value = 0.18 })
    end

    return robot
end

function NpcBattleService:CreateNpcTeamForPlayer(player, requestedTier)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return nil, "No player data" end

    local tierName = requestedTier
    if not tierName then
        local available = self:GetAvailableNpcTiers(player)
        if #available == 0 then return nil, "No NPC tiers available" end
        tierName = available[math.random(1, #available)].Name
    end

    local tier = Config.NpcTiers[tierName]
    if not tier then return nil, "Unknown NPC tier" end
    if data.RankIndex < getRankIndex(tier.MinPlayerRank) then return nil, "Tier locked for your rank" end

    local pool = self:GetPartPoolForTier(tierName)
    local size = math.random(tier.TeamSize[1], tier.TeamSize[2])

    local team = {}
    for _ = 1, size do
        table.insert(team, self:BuildNpcRobotFromPool(tierName, pool))
    end

    return { Tier = tierName, Team = team }
end

function NpcBattleService:GrantBattleRewards(player, npcTier, didWin, isPvP)
    local data = self.PlayerDataService:GetPlayerData(player)
    local tier = Config.NpcTiers[npcTier]
    if not data or not tier then return nil end

    local rankData = Config.Ranks[data.RankIndex]
    local modeScale = isPvP and 1.35 or 1.0
    local currency = math.floor(Config.BaseBattleCurrency * tier.RewardScale * rankData.RewardMultiplier * modeScale)
    local skill = math.floor((didWin and Config.SkillPerWinBase or Config.SkillPerLossBase) * tier.RewardScale * modeScale)

    if not didWin then currency = math.floor(currency * 0.35) end

    local currencyBoost = self.PlayerDataService:HasActiveCurrencyBoost(player)
    currency = math.floor(currency * (1 + currencyBoost))
    self.PlayerDataService:RecordBattleResult(player, didWin)
    self.PlayerDataService:AddCurrency(player, currency)
    local leveledUp, rankUp = self.PlayerDataService:AddSkill(player, skill)

    return {
        CurrencyEarned = currency,
        SkillEarned = skill,
        LeveledUp = leveledUp,
        RankUp = rankUp,
        UpdatedProgress = self.PlayerDataService:GetProgressionSnapshot(player),
    }
end

local BattleSystem = {}
BattleSystem.__index = BattleSystem

function BattleSystem.new()
    return setmetatable({ ActiveBattles = {} }, BattleSystem)
end

function BattleSystem:InitializeTeamState(team)
    local state = {}
    for index, robot in ipairs(team) do
        state[index] = { Robot = robot, HP = robot.Stats.HP, SlowTicks = 0 }
    end
    return state
end

function BattleSystem:GetAliveCount(teamState)
    local alive = 0
    for _, unit in ipairs(teamState) do if unit.HP > 0 then alive += 1 end end
    return alive
end

function BattleSystem:PickTarget(attackerUnit, enemyTeam)
    local best, bestScore
    for _, unit in ipairs(enemyTeam) do
        if unit.HP > 0 then
            local hpScore = unit.HP
            local speedProximity = math.abs((attackerUnit.Robot.Stats.Speed or 1) - (unit.Robot.Stats.Speed or 1))
            local score = hpScore + speedProximity * 4
            if not bestScore or score < bestScore then
                bestScore = score
                best = unit
            end
        end
    end
    return best
end

function BattleSystem:CalculateDamage(attacker, defender, slowTicks)
    local attack = attacker.Stats.Attack
    local defense = defender.Stats.Defense
    local attackSpeed = attacker.Stats.AttackSpeed
    local accuracy = clamp(attacker.Stats.Accuracy / 100, 0.12, 0.96)

    if slowTicks > 0 then attackSpeed *= 0.75 end

    for _, buff in ipairs(attacker.Buffs) do attack *= (1 + buff.Value) end
    for _, debuff in ipairs(attacker.Debuffs) do attack *= (1 - debuff.Value) end
    for _, debuff in ipairs(defender.Debuffs) do defense *= (1 - debuff.Value * 0.45) end
    for _, buff in ipairs(defender.Buffs) do
        if buff.Type == "Shielded" then defense *= (1 + buff.Value) end
    end

    if math.random() > accuracy then return 0 end
    return math.max(1, (attack * (1 + attackSpeed * 0.1)) - defense)
end

function BattleSystem:SpawnHazard(profile)
    local types = { "Spikes", "ConveyorBelt", "MagneticField", "ElectricFloor" }
    return {
        Type = types[math.random(1, #types)],
        Duration = math.random(2, 6),
        Damage = math.random(profile.MinDamage, profile.MaxDamage),
    }
end

function BattleSystem:CanAvoidHazard(robot)
    local speed = robot.Stats.Speed or 1
    local accuracy = robot.Stats.Accuracy or 50
    local sensorMotorChance = clamp((speed * 0.02) + (accuracy / 600), 0, 0.35)

    for _, buff in ipairs(robot.Buffs) do
        if buff.Type == "HazardDodge" then
            sensorMotorChance = sensorMotorChance + buff.Value
        end
    end

    return math.random() < clamp(sensorMotorChance, 0, 0.6)
end

function BattleSystem:ApplyHazards(hazards, teamA, teamB, profile)
    local function applyToRandomTeam(team)
        local alive = {}
        for _, unit in ipairs(team) do if unit.HP > 0 then table.insert(alive, unit) end end
        if #alive == 0 then return end

        local unit = alive[math.random(1, #alive)]
        if self:CanAvoidHazard(unit.Robot) then return end

        unit.HP -= profile.Damage
        if math.random() < profile.SlowChance then unit.SlowTicks = 2 end
    end

    for index = #hazards, 1, -1 do
        local hazard = hazards[index]
        profile.Damage = hazard.Damage
        applyToRandomTeam(teamA)
        applyToRandomTeam(teamB)
        hazard.Duration -= 1
        if hazard.Duration <= 0 then table.remove(hazards, index) end
    end
end

function BattleSystem:CreateBattle(teamA, teamB, hazardRank)
    teamA = teamA or {}
    teamB = teamB or {}
    if #teamA == 0 then
        warn("[ROBO ARENA] Empty teamA in CreateBattle, injecting fallback")
        table.insert(teamA, { Stats = { HP = 25, Attack = 4, AttackSpeed = 1, Defense = 1, Speed = 1, Accuracy = 50 }, Buffs = {}, Debuffs = {}, Parts = {} })
    end
    if #teamB == 0 then
        warn("[ROBO ARENA] Empty teamB in CreateBattle, injecting fallback")
        table.insert(teamB, { Stats = { HP = 25, Attack = 4, AttackSpeed = 1, Defense = 1, Speed = 1, Accuracy = 50 }, Buffs = {}, Debuffs = {}, Parts = {} })
    end

    local profile = deepCopy(Config.HazardByRank[hazardRank] or Config.HazardByRank.Rookie)
    local battle = {
        TeamA = self:InitializeTeamState(teamA),
        TeamB = self:InitializeTeamState(teamB),
        Hazards = {},
        Time = 0,
        Winner = nil,
        HazardProfile = profile,
    }
    table.insert(self.ActiveBattles, battle)
    return battle
end

function BattleSystem:TickTeamAttack(attackingTeam, defendingTeam)
    for _, attackerUnit in ipairs(attackingTeam) do
        if attackerUnit.HP > 0 then
            local target = self:PickTarget(attackerUnit, defendingTeam)
            if target then target.HP -= self:CalculateDamage(attackerUnit.Robot, target.Robot, attackerUnit.SlowTicks) end
        end
        if attackerUnit.SlowTicks > 0 then attackerUnit.SlowTicks -= 1 end
    end
end

function BattleSystem:SimulateBattle(battle)
    while battle.Time < Config.BattleDuration and self:GetAliveCount(battle.TeamA) > 0 and self:GetAliveCount(battle.TeamB) > 0 do
        self:TickTeamAttack(battle.TeamA, battle.TeamB)
        if self:GetAliveCount(battle.TeamB) <= 0 then battle.Winner = "A" break end

        self:TickTeamAttack(battle.TeamB, battle.TeamA)
        if self:GetAliveCount(battle.TeamA) <= 0 then battle.Winner = "B" break end

        if math.random() < battle.HazardProfile.SpawnRate then
            table.insert(battle.Hazards, self:SpawnHazard(battle.HazardProfile))
        end

        self:ApplyHazards(battle.Hazards, battle.TeamA, battle.TeamB, battle.HazardProfile)
        if self:GetAliveCount(battle.TeamA) <= 0 then battle.Winner = "B" break end
        if self:GetAliveCount(battle.TeamB) <= 0 then battle.Winner = "A" break end

        battle.Time += 1
        task.wait(0.05)
    end

    if not battle.Winner then
        battle.Winner = (self:GetAliveCount(battle.TeamA) >= self:GetAliveCount(battle.TeamB)) and "A" or "B"
    end

    return {
        Winner = battle.Winner,
        TeamAAlive = self:GetAliveCount(battle.TeamA),
        TeamBAlive = self:GetAliveCount(battle.TeamB),
        Turns = battle.Time,
    }
end

local MinigameSystem = {}
MinigameSystem.__index = MinigameSystem

function MinigameSystem.new()
    return setmetatable({}, MinigameSystem)
end

function MinigameSystem:GenerateInstallScores(partRarity, difficulty)
    local base = ({ Easy = 0.62, Medium = 0.52, Hard = 0.42, Expert = 0.35 })[difficulty] or 0.5
    local rarityPenalty = ({ Common = 0.00, Rare = 0.03, Epic = 0.07, Legendary = 0.12 })[partRarity] or 0
    local floor = clamp(base - rarityPenalty, 0.25, 0.85)

    local function score() return clamp(floor + math.random() * 0.45, 0.25, 1) end
    return { Wiring = score(), Screwing = score(), Placement = score() }
end

local playerDataService = PlayerDataService.new()
local robotBuilder = RobotBuilder.new(playerDataService)
local npcBattleService = NpcBattleService.new(playerDataService)
local battleSystem = BattleSystem.new()
local minigameSystem = MinigameSystem.new()

local SecurityService = {}
SecurityService.__index = SecurityService

function SecurityService.new()
    return setmetatable({ SuspiciousAttempts = {} }, SecurityService)
end

function SecurityService:Flag(player, reason, payload)
    local log = {
        UserId = player and player.UserId or -1,
        Name = player and player.Name or "Unknown",
        Reason = reason,
        Payload = payload,
        Time = os.time(),
    }
    table.insert(self.SuspiciousAttempts, log)
    warn("[ROBO ARENA][SECURITY]", reason, HttpService:JSONEncode(log))
end

function SecurityService:IsAdmin(player)
    if not player then return false end
    for _, userId in ipairs(Config.AdminUserIds) do
        if player.UserId == userId then
            return true
        end
    end
    return false
end

function SecurityService:RequireAdmin(player, context, payload)
    if self:IsAdmin(player) then
        return true
    end
    self:Flag(player, "Unauthorized admin attempt: " .. tostring(context), payload or {})
    return false
end

local PersistenceService = {}
PersistenceService.__index = PersistenceService

function PersistenceService.new(playerDataService)
    local self = setmetatable({}, PersistenceService)
    self.PlayerDataService = playerDataService
    self.Store = DataStoreService:GetDataStore("RoboArenaPlayerData_v" .. tostring(Config.SchemaVersion))
    return self
end

function PersistenceService:MigrateData(rawData)
    if not rawData then return nil end
    local data = deepCopy(rawData)
    data.SchemaVersion = data.SchemaVersion or 0

    if data.SchemaVersion < 1 then
        data.RepairKits = data.RepairKits or 0
        data.UnlockedCosmetics = data.UnlockedCosmetics or {}
        data.UnlockedAttachments = data.UnlockedAttachments or {}
        data.Achievements = data.Achievements or { PerfectInstalls = 0, WinStreak = 0, Unlocked = {} }
        data.SchemaVersion = 1
    end

    return data
end

function PersistenceService:SavePlayer(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return end
    local payload = deepCopy(data)
    payload.SchemaVersion = Config.SchemaVersion

    local key = tostring(player.UserId)
    local ok, err = pcall(function()
        self.Store:SetAsync(key, payload)
    end)
    if not ok then
        warn("[ROBO ARENA][SAVE FAILED]", player.Name, err)
    end
end

function PersistenceService:LoadPlayer(player)
    local key = tostring(player.UserId)
    local ok, loaded = pcall(function()
        return self.Store:GetAsync(key)
    end)
    if not ok then
        warn("[ROBO ARENA][LOAD FAILED]", player.Name, loaded)
        return
    end
    if loaded then
        local migrated = self:MigrateData(loaded)
        self.PlayerDataService.PlayerData[player.UserId] = migrated
    end
end

function PersistenceService:StartAutosaveLoop()
    task.spawn(function()
        while true do
            task.wait(Config.AutosaveSeconds)
            for _, player in ipairs(Players:GetPlayers()) do
                self:SavePlayer(player)
            end
        end
    end)
end

local MatchmakingService = {}
MatchmakingService.__index = MatchmakingService

function MatchmakingService.new(playerDataService, robotBuilder, battleSystem, npcBattleService, securityService)
    return setmetatable({
        Queue = {},
        PlayerDataService = playerDataService,
        RobotBuilder = robotBuilder,
        BattleSystem = battleSystem,
        NpcBattleService = npcBattleService,
        SecurityService = securityService,
    }, MatchmakingService)
end

function MatchmakingService:Enqueue(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false, "No player data" end
    for _, entry in ipairs(self.Queue) do
        if entry.Player == player then return false, "Already in queue" end
    end
    table.insert(self.Queue, { Player = player, RankIndex = data.RankIndex, Score = data.RankingScore, Time = os.clock() })
    return true, "Queued"
end

function MatchmakingService:Dequeue(player)
    for i, entry in ipairs(self.Queue) do
        if entry.Player == player then
            table.remove(self.Queue, i)
            return true
        end
    end
    return false
end

function MatchmakingService:FindPair()
    table.sort(self.Queue, function(a,b) return a.Time < b.Time end)
    for i=1,#self.Queue do
        local a = self.Queue[i]
        for j=i+1,#self.Queue do
            local b = self.Queue[j]
            local rankGap = math.abs(a.RankIndex - b.RankIndex)
            local scoreGap = math.abs(a.Score - b.Score)
            if rankGap <= 1 and scoreGap <= 220 then
                return i,j
            end
        end
    end
    return nil,nil
end

function MatchmakingService:ResolveQueuedMatches()
    local i,j = self:FindPair()
    if not i or not j then return end

    local a = self.Queue[i]
    local b = self.Queue[j]
    if not a.Player.Parent or not b.Player.Parent then
        if b and b.Player and (not b.Player.Parent) then table.remove(self.Queue, j) end
        if a and a.Player and (not a.Player.Parent) then table.remove(self.Queue, i) end
        return
    end

    table.remove(self.Queue, j)
    table.remove(self.Queue, i)

    local dataA = self.PlayerDataService:GetPlayerData(a.Player)
    local dataB = self.PlayerDataService:GetPlayerData(b.Player)
    if not dataA or not dataB then return end

    local teamA = self.RobotBuilder:GetActiveTeamRobots(a.Player)
    local teamB = self.RobotBuilder:GetActiveTeamRobots(b.Player)
    local hazardRank = (dataA.RankIndex >= dataB.RankIndex) and dataA.Rank or dataB.Rank

    local battle = self.BattleSystem:CreateBattle(teamA, teamB, hazardRank)
    local result = self.BattleSystem:SimulateBattle(battle)
    local aWon = result.Winner == "A"

    local rewardTier = aWon and dataB.Rank or dataA.Rank
    self.NpcBattleService:GrantBattleRewards(a.Player, rewardTier, aWon, true)
    self.NpcBattleService:GrantBattleRewards(b.Player, rewardTier, not aWon, true)
    self.PlayerDataService:AdjustRankingScore(a.Player, aWon and 18 or -12)
    self.PlayerDataService:AdjustRankingScore(b.Player, aWon and -12 or 18)

    self.RobotBuilder:ApplyDurabilityLossToTeam(teamA, 2)
    self.RobotBuilder:ApplyDurabilityLossToTeam(teamB, 2)
end

function MatchmakingService:StartQueueLoop()
    task.spawn(function()
        while true do
            task.wait(Config.MatchmakingTickSeconds)
            self:ResolveQueuedMatches()
        end
    end)
end

local EventSchedulerService = {}
EventSchedulerService.__index = EventSchedulerService

function EventSchedulerService.new()
    local self = setmetatable({}, EventSchedulerService)
    self.ActiveEvent = {
        Name = "Standard Season",
        EndsAt = os.time() + 7 * 24 * 60 * 60,
        ExtraHazards = {},
        SeasonalCosmetics = {},
        LimitedNpcTier = nil,
    }
    return self
end

function EventSchedulerService:GetEventState()
    return deepCopy(self.ActiveEvent)
end

local securityService = SecurityService.new()
local persistenceService = PersistenceService.new(playerDataService)
local eventSchedulerService = EventSchedulerService.new()
local matchmakingService = MatchmakingService.new(playerDataService, robotBuilder, battleSystem, npcBattleService, securityService)

local VisualsService = {}
VisualsService.__index = VisualsService

function VisualsService.new(playerDataService)
    return setmetatable({ PlayerDataService = playerDataService }, VisualsService)
end

function VisualsService:GetVisualConfig()
    return deepCopy(Config.VisualConfig)
end

function VisualsService:GetZoneBlueprint(zoneName)
    local zone = Config.VisualConfig.ArenaZones[zoneName]
    if not zone then return nil, "Unknown zone" end
    return deepCopy(zone)
end

function VisualsService:SetGraphicsPreset(player, preset)
    local data = self.PlayerDataService:GetPlayerData(player)
    local p = Config.VisualConfig.GraphicsPresets[preset]
    if not data or not p then return false, "Unknown preset" end

    data.GraphicsSettings = { Preset = preset, ParticleScale = p.ParticleScale, GlowScale = p.GlowScale, ShadowDetail = p.ShadowDetail }
    return true, deepCopy(data.GraphicsSettings)
end

function VisualsService:GetRobotVisualState(robot)
    local rarityScore = 1
    for _, part in ipairs(robot.Parts) do
        rarityScore = math.max(rarityScore, Config.RarityOrder[part.Rarity] or 1)
    end

    return {
        RarityTier = rarityScore,
        SuggestedGlow = rarityScore >= 3,
        SuggestedEnergyTrail = (robot.Stats.Speed or 0) > 6,
        SuggestedDamageFX = (robot.Stats.HP or 0) < 40 and "Medium" or "Low",
    }
end

local visualsService = VisualsService.new(playerDataService)

local TutorialService = {}
TutorialService.__index = TutorialService

function TutorialService.new(playerDataService)
    return setmetatable({
        PlayerDataService = playerDataService,
        Steps = {
            [1] = "Welcome to Robo Arena! Create/inspect your starter robot.",
            [2] = "Buy a part from the shop and install it.",
            [3] = "Start a Rookie NPC battle.",
            [4] = "Set your graphics preset and open your dashboard.",
            [5] = "Great job! Tutorial complete.",
        },
    }, TutorialService)
end

function TutorialService:GetState(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return nil end
    local step = data.Tutorial and data.Tutorial.Step or 1
    local completed = data.Tutorial and data.Tutorial.Completed or false
    return {
        Step = step,
        Completed = completed,
        Text = self.Steps[step] or self.Steps[5],
    }
end

function TutorialService:Advance(player)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false, "No player data" end

    data.Tutorial = data.Tutorial or { Completed = false, Step = 1 }
    if data.Tutorial.Completed then
        return true, self:GetState(player)
    end

    data.Tutorial.Step += 1
    if data.Tutorial.Step >= 5 then
        data.Tutorial.Step = 5
        data.Tutorial.Completed = true
    end

    return true, self:GetState(player)
end

local tutorialService = TutorialService.new(playerDataService)

local AdminService = {}
AdminService.__index = AdminService

function AdminService.new(playerDataService, robotBuilder, battleSystem, securityService)
    return setmetatable({
        PlayerDataService = playerDataService,
        RobotBuilder = robotBuilder,
        BattleSystem = battleSystem,
        SecurityService = securityService,
        LastCommandAt = {},
        ForcedMinigameScores = {},
    }, AdminService)
end

function AdminService:CheckRateLimit(player)
    local now = os.clock()
    local last = self.LastCommandAt[player.UserId] or 0
    if (now - last) < Config.AdminRateLimitSeconds then
        return false
    end
    self.LastCommandAt[player.UserId] = now
    return true
end

function AdminService:RunCommand(player, commandName, args)
    if not self.SecurityService:RequireAdmin(player, commandName, { args = args }) then
        return false, "Unauthorized"
    end
    if not self:CheckRateLimit(player) then
        self.SecurityService:Flag(player, "Admin command rate limit", { command = commandName })
        return false, "Rate limited"
    end

    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false, "Missing player data" end
    args = args or {}

    local commands = {
        GrantCurrency = function()
            local amount = clamp(math.floor(tonumber(args.Amount) or 0), 1, 100000)
            self.PlayerDataService:AddCurrency(player, amount)
            return true, { Currency = data.Currency }
        end,
        GrantSkill = function()
            local amount = clamp(math.floor(tonumber(args.Amount) or 0), 1, 100000)
            self.PlayerDataService:AddSkill(player, amount)
            return true, self.PlayerDataService:GetProgressionSnapshot(player)
        end,
        UnlockPart = function()
            local partId = tostring(args.PartId or "")
            if Config.PartCatalog[partId] == nil then return false, "Unknown part" end
            addCount(data.Inventory, partId, 1)
            return true, { PartId = partId, InventoryCount = data.Inventory[partId] }
        end,
        ForceMinigame = function()
            local mode = tostring(args.Mode or "") -- success/failure/clear
            if mode == "success" then
                self.ForcedMinigameScores[player.UserId] = { Wiring = 1, Screwing = 1, Placement = 1 }
            elseif mode == "failure" then
                self.ForcedMinigameScores[player.UserId] = { Wiring = 0.3, Screwing = 0.3, Placement = 0.3 }
            elseif mode == "clear" then
                self.ForcedMinigameScores[player.UserId] = nil
            else
                return false, "Mode must be success/failure/clear"
            end
            return true, { Forced = self.ForcedMinigameScores[player.UserId] }
        end,
        SetRankForTesting = function()
            local rankName = tostring(args.Rank or "Rookie")
            local idx = getRankIndex(rankName)
            data.RankIndex = idx
            data.Rank = Config.Ranks[idx].Name
            data.Level = math.max(data.Level, Config.Ranks[idx].MinLevel)
            data.Skill = math.max(data.Skill, Config.Ranks[idx].MinSkill)
            return true, self.PlayerDataService:GetProgressionSnapshot(player)
        end,
        DebugRobot = function()
            local robotId = tostring(args.RobotId or "")
            local robot = self.RobotBuilder:FindRobot(player, robotId)
            if not robot then return false, "Robot not found" end
            return true, { Stats = deepCopy(robot.Stats), Buffs = deepCopy(robot.Buffs), Debuffs = deepCopy(robot.Debuffs), Parts = deepCopy(robot.Parts) }
        end,
    }

    local fn = commands[commandName]
    if not fn then
        self.SecurityService:Flag(player, "Invalid admin command", { command = commandName })
        return false, "Command not allowed"
    end

    return fn()
end

local adminService = AdminService.new(playerDataService, robotBuilder, battleSystem, securityService)

local MonetizationService = {}
MonetizationService.__index = MonetizationService

function MonetizationService.new(playerDataService)
    return setmetatable({ PlayerDataService = playerDataService }, MonetizationService)
end

function MonetizationService:GetProductIdFromRequest(kind, itemId)
    if kind == "CurrencyPack" then
        local entry = Config.CurrencyPackCatalog[itemId]
        return entry and entry.ProductId
    elseif kind == "Convenience" then
        local entry = Config.ConvenienceProducts[itemId]
        return entry and entry.ProductId
    elseif kind == "Crate" then
        local entry = Config.CrateCatalog[itemId]
        return entry and entry.ProductId
    end
    return nil
end

function MonetizationService:PromptPurchase(player, kind, itemId)
    local productId = self:GetProductIdFromRequest(kind, itemId)
    if not productId then return false, "Unknown monetization item" end

    MarketplaceService:PromptProductPurchase(player, productId)
    return true, { Prompted = true, ProductId = productId, Kind = kind, ItemId = itemId }
end

function MonetizationService:GrantCurrencyPackByProductId(player, productId)
    for packId, pack in pairs(Config.CurrencyPackCatalog) do
        if pack.ProductId == productId then
            local data = self.PlayerDataService:GetPlayerData(player)
            if not data then return false end
            self.PlayerDataService:AddCurrency(player, pack.Currency)
            return true, { Type = "CurrencyPack", Id = packId }
        end
    end
    return false
end

function MonetizationService:GrantConvenienceByProductId(player, productId)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false end

    for productIdName, product in pairs(Config.ConvenienceProducts) do
        if product.ProductId == productId then
            if productIdName == "ExtraRareAttempts" then
                data.DailyRareAttempts += product.ExtraAttempts
            elseif productIdName == "GarageSlot" then
                data.GarageSlotLimit += product.Slots
            elseif productIdName == "InventorySlot" then
                data.InventoryPartLimit += product.Slots
            elseif productIdName == "EventPass" then
                data.EventPass.Active = true
                data.EventPass.ExpiresAt = os.time() + product.DurationSeconds
            elseif productIdName == "PremiumChallengePack" then
                data.DailyChallenges.Bonus += product.ExtraChallenges
            elseif productIdName == "SkipRepairWait" then
                -- Hook for timer-based systems; no immediate stat grant.
            end
            return true, { Type = "Convenience", Id = productIdName }
        end
    end

    return false
end

function MonetizationService:GrantCrateByProductId(player, productId)
    local data = self.PlayerDataService:GetPlayerData(player)
    if not data then return false end

    for crateId, crate in pairs(Config.CrateCatalog) do
        if crate.ProductId == productId then
            local pool = crate.CosmeticPool
            local cosmetic = pool[math.random(1, #pool)]
            data.UnlockedCosmetics[cosmetic] = true
            table.insert(data.ActiveBoosts, {
                Type = "Currency",
                Value = crate.CurrencyBoost,
                ExpiresAt = os.time() + crate.DurationSeconds,
            })
            return true, { Type = "Crate", Id = crateId, Cosmetic = cosmetic }
        end
    end

    return false
end

function MonetizationService:HandleDeveloperReceipt(receiptInfo)
    local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
    if not player then
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    local productId = receiptInfo.ProductId
    local granted = self:GrantCurrencyPackByProductId(player, productId)
    if not granted then granted = self:GrantConvenienceByProductId(player, productId) end
    if not granted then granted = self:GrantCrateByProductId(player, productId) end

    if not granted then
        warn("[ROBO ARENA][MONETIZATION] Unknown product receipt", productId)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end

    return Enum.ProductPurchaseDecision.PurchaseGranted
end

local monetizationService = MonetizationService.new(playerDataService)
MarketplaceService.ProcessReceipt = function(receiptInfo)
    local ok, decision = pcall(function()
        return monetizationService:HandleDeveloperReceipt(receiptInfo)
    end)
    if not ok then
        warn("[ROBO ARENA][MONETIZATION] ProcessReceipt error", decision)
        return Enum.ProductPurchaseDecision.NotProcessedYet
    end
    return decision
end

Players.PlayerAdded:Connect(function(player)
    playerDataService:InitializePlayer(player)
    persistenceService:LoadPlayer(player)

    local data = playerDataService:GetPlayerData(player)
    data.DailyRareAttempts = data.DailyRareAttempts or Config.FreeDailyRareAttempts
    data.DailyChallenges = data.DailyChallenges or { Base = 3, Bonus = 0 }
    data.ActiveBoosts = data.ActiveBoosts or {}
    data.GarageSlotLimit = data.GarageSlotLimit or Config.FreeGarageSlots
    data.InventoryPartLimit = data.InventoryPartLimit or Config.FreeInventoryPartCap

    if #data.GarageRobots == 0 then
        robotBuilder:GiveStarterRobot(player)
    end

    tutorialEvent:FireClient(player, tutorialService:GetState(player))
end)

Players.PlayerRemoving:Connect(function(player)
    persistenceService:SavePlayer(player)
    matchmakingService:Dequeue(player)
    playerDataService.PlayerData[player.UserId] = nil
end)

persistenceService:StartAutosaveLoop()
matchmakingService:StartQueueLoop()

local remotesFolder = ReplicatedStorage:FindFirstChild("RoboArenaRemotes") or Instance.new("Folder")
remotesFolder.Name = "RoboArenaRemotes"
remotesFolder.Parent = ReplicatedStorage

local clientEventsFolder = ReplicatedStorage:FindFirstChild("RoboArenaClientEvents") or Instance.new("Folder")
clientEventsFolder.Name = "RoboArenaClientEvents"
clientEventsFolder.Parent = ReplicatedStorage

local function ensureRemoteEvent(name)
    local re = clientEventsFolder:FindFirstChild(name) or Instance.new("RemoteEvent")
    re.Name = name
    re.Parent = clientEventsFolder
    return re
end

local battleCinematicEvent = ensureRemoteEvent("BattleCinematic")
local hazardPulseEvent = ensureRemoteEvent("HazardPulse")
local robotAnimationEvent = ensureRemoteEvent("RobotAnimationState")
local tutorialEvent = ensureRemoteEvent("TutorialPrompt")

local function ensureRemoteFunction(name)
    local rf = remotesFolder:FindFirstChild(name) or Instance.new("RemoteFunction")
    rf.Name = name
    rf.Parent = remotesFolder
    return rf
end

local function validateProductionReadiness()
    local ok, assets = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Config"):WaitForChild("AssetRegistry"))
    end)
    if not ok then
        warn("[ROBO ARENA] Missing AssetRegistry module in ReplicatedStorage/Config")
        return
    end

    local missing = 0
    for _, group in pairs(assets) do
        if type(group) == "table" then
            for _, entry in pairs(group) do
                if type(entry) == "string" and entry == "rbxassetid://0" then
                    missing += 1
                elseif type(entry) == "table" then
                    for _, v in pairs(entry) do
                        if type(v) == "string" and v == "rbxassetid://0" then
                            missing += 1
                        end
                    end
                end
            end
        end
    end

    if missing > 0 then
        warn("[ROBO ARENA] AssetRegistry still has placeholder assets:", missing)
    end

    local seenProductIds = {}
    local function trackProductId(productId, source)
        if not productId then return end
        if seenProductIds[productId] then
            warn("[ROBO ARENA] Duplicate ProductId detected", productId, source, "and", seenProductIds[productId])
        else
            seenProductIds[productId] = source
        end
    end

    for packId, pack in pairs(Config.CurrencyPackCatalog) do
        trackProductId(pack.ProductId, "CurrencyPack:" .. packId)
    end
    for productId, def in pairs(Config.ConvenienceProducts) do
        trackProductId(def.ProductId, "Convenience:" .. productId)
    end
    for crateId, crate in pairs(Config.CrateCatalog) do
        trackProductId(crate.ProductId, "Crate:" .. crateId)
    end

    if #Config.AdminUserIds == 0 then
        warn("[ROBO ARENA] No AdminUserIds configured")
    end

    for rankName, hazard in pairs(Config.HazardByRank) do
        if hazard.MinDamage > hazard.MaxDamage then
            warn("[ROBO ARENA] Invalid hazard profile range", rankName)
        end
    end
end

local getProgressionRF = ensureRemoteFunction("GetProgression")
local getUnlockedPartsRF = ensureRemoteFunction("GetUnlockedParts")
local getProgressionDashboardRF = ensureRemoteFunction("GetProgressionDashboard")
local buyPartRF = ensureRemoteFunction("BuyPart")
local sellPartRF = ensureRemoteFunction("SellPart")
local installPartRF = ensureRemoteFunction("InstallPart")
local removePartRF = ensureRemoteFunction("RemovePart")
local transferPartRF = ensureRemoteFunction("TransferPart")
local repairPartRF = ensureRemoteFunction("RepairPart")
local createExtraRobotRF = ensureRemoteFunction("CreateExtraRobot")
local setActiveTeamRF = ensureRemoteFunction("SetActiveTeam")
local applyCosmeticRF = ensureRemoteFunction("ApplyCosmetic")
local equipAttachmentRF = ensureRemoteFunction("EquipAttachment")
local startNpcBattleRF = ensureRemoteFunction("StartNpcBattle")
local startPvpBattleRF = ensureRemoteFunction("StartPvpBattle")
local joinMatchmakingRF = ensureRemoteFunction("JoinMatchmakingQueue")
local leaveMatchmakingRF = ensureRemoteFunction("LeaveMatchmakingQueue")
local getEventStateRF = ensureRemoteFunction("GetEventState")
local buyCurrencyPackRF = ensureRemoteFunction("BuyCurrencyPack")
local purchaseConvenienceRF = ensureRemoteFunction("PurchaseConvenience")
local openPremiumCrateRF = ensureRemoteFunction("OpenPremiumCrate")
local getVisualConfigRF = ensureRemoteFunction("GetVisualConfig")

local internalFolder = ReplicatedStorage:FindFirstChild("_RoboArenaInternal") or Instance.new("Folder")
internalFolder.Name = "_RoboArenaInternal"
internalFolder.Parent = ReplicatedStorage
local adminCommandRF = internalFolder:FindFirstChild("AdminCommand") or Instance.new("RemoteFunction")
adminCommandRF.Name = "AdminCommand"
adminCommandRF.Parent = internalFolder
local getZoneBlueprintRF = ensureRemoteFunction("GetZoneBlueprint")
local setGraphicsPresetRF = ensureRemoteFunction("SetGraphicsPreset")
local getTutorialStateRF = ensureRemoteFunction("GetTutorialState")
local advanceTutorialRF = ensureRemoteFunction("AdvanceTutorial")

local function requirePlayerData(player)
    if not playerDataService:GetPlayerData(player) then
        securityService:Flag(player, "Missing player data in remote call", {})
        return false, "Player data unavailable"
    end
    return true
end

getProgressionRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return playerDataService:GetProgressionSnapshot(player)
end

getUnlockedPartsRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:GetUnlockedPartsForPlayer(player)
end

getProgressionDashboardRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    local data = playerDataService:GetPlayerData(player)
    return {
        Progress = playerDataService:GetProgressionSnapshot(player),
        Inventory = data and deepCopy(data.Inventory) or {},
        GarageRobots = data and deepCopy(data.GarageRobots) or {},
        ActiveTeam = data and deepCopy(data.ActiveTeam) or {},
        AvailableNpcTiers = npcBattleService:GetAvailableNpcTiers(player),
        NextPartUnlocks = robotBuilder:GetNextUnlocksForPlayer(player),
        Cosmetics = data and deepCopy(data.UnlockedCosmetics) or {},
        Attachments = data and deepCopy(data.UnlockedAttachments) or {},
        DailyRareAttempts = data and data.DailyRareAttempts or 0,
        GarageSlotLimit = data and data.GarageSlotLimit or Config.FreeGarageSlots,
        InventoryPartLimit = data and data.InventoryPartLimit or Config.FreeInventoryPartCap,
        EventPass = data and deepCopy(data.EventPass) or { Active = false, ExpiresAt = 0 },
        ActiveBoosts = data and deepCopy(data.ActiveBoosts) or {},
        GraphicsSettings = data and deepCopy(data.GraphicsSettings) or deepCopy(Config.VisualConfig.GraphicsPresets.Medium),
        Tutorial = data and deepCopy(data.Tutorial) or { Completed = false, Step = 1 },
    }
end

buyPartRF.OnServerInvoke = function(player, partId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:BuyPart(player, partId)
end

sellPartRF.OnServerInvoke = function(player, partId, qty)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:SellPart(player, partId, qty)
end

installPartRF.OnServerInvoke = function(player, robotId, partId, minigameScores, difficulty)
    if type(robotId) ~= "string" or type(partId) ~= "string" then
        securityService:Flag(player, "Invalid install payload", { robotId = robotId, partId = partId })
        return false, "Invalid payload"
    end

    local scores = minigameScores
    local forced = adminService.ForcedMinigameScores[player.UserId]
    if forced then
        scores = deepCopy(forced)
    end
    if not scores then
        local part = Config.PartCatalog[partId]
        scores = minigameSystem:GenerateInstallScores(part and part.Rarity or "Common", difficulty)
    end
    local success, result = robotBuilder:InstallPart(player, robotId, partId, scores)
    if success then
        local robot = robotBuilder:FindRobot(player, robotId)
        if robot then
            robotAnimationEvent:FireClient(player, { State = "PartInstalled", RobotId = robotId, VisualState = visualsService:GetRobotVisualState(robot) })
        end
    end
    return success, result
end

removePartRF.OnServerInvoke = function(player, robotId, partIndex)
    return robotBuilder:RemovePart(player, robotId, partIndex)
end

transferPartRF.OnServerInvoke = function(player, fromRobotId, toRobotId, partIndex)
    if fromRobotId == toRobotId then
        securityService:Flag(player, "Transfer to same robot blocked", { robotId = fromRobotId })
        return false, "Cannot transfer to same robot"
    end
    return robotBuilder:TransferPartBetweenRobots(player, fromRobotId, toRobotId, partIndex)
end

repairPartRF.OnServerInvoke = function(player, robotId, partIndex, useKit)
    return robotBuilder:RepairRobotPart(player, robotId, partIndex, useKit)
end

createExtraRobotRF.OnServerInvoke = function(player, name)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:CreateExtraRobot(player, name)
end

setActiveTeamRF.OnServerInvoke = function(player, robotIds)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:SetActiveTeam(player, robotIds)
end

applyCosmeticRF.OnServerInvoke = function(player, robotId, category, cosmeticId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:ApplyCosmetic(player, robotId, category, cosmeticId)
end

equipAttachmentRF.OnServerInvoke = function(player, robotId, attachmentId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return robotBuilder:EquipAttachment(player, robotId, attachmentId)
end

local function emitBattleStart(player, mode, enemyLabel)
    battleCinematicEvent:FireClient(player, {
        Phase = "Start",
        Mode = mode,
        Enemy = enemyLabel,
        Timestamp = os.time(),
    })
end

local function emitBattleEnd(player, mode, didWin, summary)
    battleCinematicEvent:FireClient(player, {
        Phase = "End",
        Mode = mode,
        DidWin = didWin,
        Summary = summary,
        Timestamp = os.time(),
    })
end

startNpcBattleRF.OnServerInvoke = function(player, requestedTier)
    if requestedTier ~= nil and type(requestedTier) ~= "string" then
        securityService:Flag(player, "Invalid requestedTier payload", { requestedTier = requestedTier })
        return false, "Invalid payload"
    end
    local playerData = playerDataService:GetPlayerData(player)
    if not playerData then return false, "Missing player data" end

    local npcData, err = npcBattleService:CreateNpcTeamForPlayer(player, requestedTier)
    if not npcData then return false, err end

    local playerTeam = robotBuilder:GetActiveTeamRobots(player)
    emitBattleStart(player, "PvE", npcData.Tier)
    local zoneByTier = ({ Rookie = "Training", Amateur = "Industrial", Pro = "Cyber", Elite = "Elite", Legend = "Elite" })[npcData.Tier] or "Training"
    local zone = visualsService:GetZoneBlueprint(zoneByTier)
    if zone then
        battleCinematicEvent:FireClient(player, { Phase = "ZoneIntro", ZoneName = zoneByTier, Zone = zone, Style = visualsService:GetVisualConfig() })
    end
    robotAnimationEvent:FireClient(player, { State = "CombatReady", Mode = "PvE" })
    local battle = battleSystem:CreateBattle(playerTeam, npcData.Team, playerData.Rank)
    local result = battleSystem:SimulateBattle(battle)
    local didWin = result.Winner == "A"

    local rewards = npcBattleService:GrantBattleRewards(player, npcData.Tier, didWin, false)
    robotBuilder:ApplyDurabilityLossToTeam(playerTeam, 1)
    hazardPulseEvent:FireClient(player, { Intensity = Config.HazardByRank[playerData.Rank].SpawnRate, Mode = "PvE" })
    emitBattleEnd(player, "PvE", didWin, result)

    return true, { Mode = "PvE", DidWin = didWin, NpcTier = npcData.Tier, Battle = result, Rewards = rewards }
end

startPvpBattleRF.OnServerInvoke = function(player, opponentUserId)
    if type(opponentUserId) ~= "number" and type(opponentUserId) ~= "string" then
        securityService:Flag(player, "Invalid opponentUserId payload", { opponentUserId = opponentUserId })
        return false, "Invalid payload"
    end
    if opponentUserId == player.UserId then
        securityService:Flag(player, "Self PvP attempt", { opponentUserId = opponentUserId })
        return false, "Cannot battle yourself"
    end
    local opponent = Players:GetPlayerByUserId(tonumber(opponentUserId))
    if not opponent then return false, "Opponent not online" end

    local dataA = playerDataService:GetPlayerData(player)
    local dataB = playerDataService:GetPlayerData(opponent)
    if not dataA or not dataB then return false, "Missing player data" end

    if dataB.RankIndex > dataA.RankIndex then
        return false, "Cannot challenge a higher-rank opponent yet"
    end

    local teamA = robotBuilder:GetActiveTeamRobots(player)
    local teamB = robotBuilder:GetActiveTeamRobots(opponent)
    emitBattleStart(player, "PvP", opponent.Name)
    emitBattleStart(opponent, "PvP", player.Name)
    robotAnimationEvent:FireClient(player, { State = "CombatReady", Mode = "PvP" })
    robotAnimationEvent:FireClient(opponent, { State = "CombatReady", Mode = "PvP" })
    local hazardRank = (dataA.RankIndex >= dataB.RankIndex) and dataA.Rank or dataB.Rank

    local battle = battleSystem:CreateBattle(teamA, teamB, hazardRank)
    local result = battleSystem:SimulateBattle(battle)
    local playerWon = result.Winner == "A"

    local rewardTier = playerWon and dataB.Rank or dataA.Rank
    local rewardsA = npcBattleService:GrantBattleRewards(player, rewardTier, playerWon, true)
    local rewardsB = npcBattleService:GrantBattleRewards(opponent, rewardTier, not playerWon, true)

    playerDataService:AdjustRankingScore(player, playerWon and 18 or -12)
    playerDataService:AdjustRankingScore(opponent, playerWon and -12 or 18)

    robotBuilder:ApplyDurabilityLossToTeam(teamA, 2)
    robotBuilder:ApplyDurabilityLossToTeam(teamB, 2)
    hazardPulseEvent:FireClient(player, { Intensity = Config.HazardByRank[hazardRank].SpawnRate, Mode = "PvP" })
    emitBattleEnd(player, "PvP", playerWon, result)
    emitBattleEnd(opponent, "PvP", not playerWon, result)

    return true, {
        Mode = "PvP",
        DidWin = playerWon,
        Battle = result,
        Rewards = rewardsA,
        OpponentRewards = rewardsB,
    }
end




getVisualConfigRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return visualsService:GetVisualConfig()
end

getZoneBlueprintRF.OnServerInvoke = function(player, zoneName)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    local zone, zoneErr = visualsService:GetZoneBlueprint(zoneName)
    if not zone then return false, zoneErr end
    return true, zone
end

setGraphicsPresetRF.OnServerInvoke = function(player, preset)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    local applied, settingsOrErr = visualsService:SetGraphicsPreset(player, preset)
    if not applied then return false, settingsOrErr end
    robotAnimationEvent:FireClient(player, { State = "GraphicsPresetUpdated", Settings = settingsOrErr })
    return true, settingsOrErr
end

getTutorialStateRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return true, tutorialService:GetState(player)
end

advanceTutorialRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    local advanced, stateOrErr = tutorialService:Advance(player)
    if advanced then
        tutorialEvent:FireClient(player, stateOrErr)
    end
    return advanced, stateOrErr
end

buyCurrencyPackRF.OnServerInvoke = function(player, packId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return monetizationService:PromptPurchase(player, "CurrencyPack", packId)
end

purchaseConvenienceRF.OnServerInvoke = function(player, productId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return monetizationService:PromptPurchase(player, "Convenience", productId)
end

openPremiumCrateRF.OnServerInvoke = function(player, crateId)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return monetizationService:PromptPurchase(player, "Crate", crateId)
end

joinMatchmakingRF.OnServerInvoke = function(player)
    local ok, err = requirePlayerData(player)
    if not ok then return false, err end
    return matchmakingService:Enqueue(player)
end

leaveMatchmakingRF.OnServerInvoke = function(player)
    local removed = matchmakingService:Dequeue(player)
    return removed, removed and "Removed from queue" or "Not in queue"
end

getEventStateRF.OnServerInvoke = function()
    return eventSchedulerService:GetEventState()
end

adminCommandRF.OnServerInvoke = function(player, commandName, args)
    return adminService:RunCommand(player, tostring(commandName or ""), args)
end

validateProductionReadiness()
print("ROBO ARENA comprehensive systems initialized.")