-- RPG System - Initialisation Serveur
-- Système RPG complet avec progression, stats et niveaux

-- Charger la configuration partagée pour éviter toute redéfinition
if SERVER then
    include("autorun/shared/rpg_config.lua")
end

-- Variables globales
RPG_PLAYERS = {}
RPG_DATA = {}

-- Fonction pour calculer l'XP nécessaire pour le niveau suivant
function CalculateXPForLevel(level)
    if level >= RPG_CONFIG.MAX_LEVEL then
        return 0
    end
    return math.floor(100 * math.pow(1.1, level))
end

-- Fonction pour obtenir le niveau à partir de l'XP total
function GetLevelFromXP(totalXP)
    local level = 1
    local xpNeeded = 0
    
    while level < RPG_CONFIG.MAX_LEVEL do
        xpNeeded = xpNeeded + CalculateXPForLevel(level)
        if totalXP < xpNeeded then
            return level
        end
        level = level + 1
    end
    
    return RPG_CONFIG.MAX_LEVEL
end

-- Fonction pour obtenir l'XP du niveau actuel
function GetCurrentLevelXP(totalXP)
    local level = GetLevelFromXP(totalXP)
    local xpForCurrentLevel = 0
    
    for i = 1, level - 1 do
        xpForCurrentLevel = xpForCurrentLevel + CalculateXPForLevel(i)
    end
    
    return totalXP - xpForCurrentLevel
end

-- Fonction pour obtenir l'XP nécessaire pour le prochain niveau
function GetXPNeededForNextLevel(totalXP)
    local level = GetLevelFromXP(totalXP)
    if level >= RPG_CONFIG.MAX_LEVEL then
        return 0
    end
    return CalculateXPForLevel(level) - GetCurrentLevelXP(totalXP)
end

-- Fonction pour ajouter de l'XP à un joueur
function AddXP(ply, amount, reason)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(ply)
    end
    
    local oldLevel = GetLevelFromXP(RPG_PLAYERS[steamid].totalXP)
    RPG_PLAYERS[steamid].totalXP = RPG_PLAYERS[steamid].totalXP + amount
    local newLevel = GetLevelFromXP(RPG_PLAYERS[steamid].totalXP)
    
    -- Ajouter des points de stats si niveau supérieur
    if newLevel > oldLevel then
        local levelsGained = newLevel - oldLevel
        RPG_PLAYERS[steamid].statPoints = RPG_PLAYERS[steamid].statPoints + (levelsGained * RPG_CONFIG.STATS_PER_LEVEL)
        
        -- Notification de niveau supérieur
        ply:ChatPrint("🎉 Niveau " .. newLevel .. " atteint ! +" .. (levelsGained * RPG_CONFIG.STATS_PER_LEVEL) .. " points de stats")
        
        -- Appliquer les nouveaux stats
        ApplyPlayerStats(ply)
    end
    
    -- Notification XP
    if reason then
        ply:ChatPrint("+" .. amount .. " XP (" .. reason .. ")")
    end
    
    -- Sauvegarder les données
    SavePlayerData(ply)
end

-- Fonction pour initialiser un joueur
function InitializePlayer(ply)
    local steamid = ply:SteamID()
    
    RPG_PLAYERS[steamid] = {
        totalXP = 0,
        level = 1,
        statPoints = 0,
        stats = {
            speed = 0,
            force = 0,
            agility = 0,
            vitality = 0,
            intelligence = 0
        },
        playtime = 0,
        runningTime = 0,
        propHitTime = 0,
        lastRunningCheck = CurTime(),
        lastPropHit = 0,
        mana = RPG_CONFIG.BASE_MANA,
        maxMana = RPG_CONFIG.BASE_MANA,
        lastManaRegen = CurTime(),
        lastHPRegen = CurTime()
    }
    
    -- Charger les données sauvegardées
    LoadPlayerData(ply)
end

-- Fonction pour appliquer les stats d'un joueur
function ApplyPlayerStats(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = RPG_PLAYERS[steamid]
    
    -- Calculer les valeurs finales
    local speedMultiplier = 1 + (data.stats.speed * RPG_CONFIG.SPEED_MULTIPLIER)
    local jumpMultiplier = 1 + (data.stats.agility * RPG_CONFIG.AGILITY_MULTIPLIER)
    local vitalityMultiplier = math.pow(1 + RPG_CONFIG.VITALITY_MULTIPLIER, data.stats.vitality)
    
    -- Appliquer la vitesse
    ply:SetWalkSpeed(200 * speedMultiplier)
    ply:SetRunSpeed(400 * speedMultiplier)
    
    -- Appliquer le saut
    ply:SetJumpPower(200 * jumpMultiplier)
    
    -- Appliquer la vie
    local baseHP = RPG_CONFIG.BASE_HP
    if IsPlayerInWhitelist(ply, RPG_CONFIG.WHITELIST_HIGH) then
        baseHP = RPG_CONFIG.MAX_HP
    elseif IsPlayerInWhitelist(ply, RPG_CONFIG.WHITELIST_BASE) then
        baseHP = RPG_CONFIG.BASE_HP
    end
    
    local maxHP = math.floor(baseHP * vitalityMultiplier)
    ply:SetMaxHealth(maxHP)
    ply:SetHealth(maxHP)
    
    -- Appliquer le mana
    local maxMana = RPG_CONFIG.BASE_MANA + (data.stats.intelligence * 10)
    data.maxMana = maxMana
    if data.mana > maxMana then
        data.mana = maxMana
    end
end

-- Fonction pour vérifier si un joueur est dans une whitelist
function IsPlayerInWhitelist(ply, whitelist)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    for _, usergroup in ipairs(whitelist) do
        if ply:GetUserGroup() == usergroup then
            return true
        end
    end
    
    return false
end

-- Fonction pour sauvegarder les données d'un joueur
function SavePlayerData(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return end
    
    local data = {
        totalXP = RPG_PLAYERS[steamid].totalXP,
        statPoints = RPG_PLAYERS[steamid].statPoints,
        stats = RPG_PLAYERS[steamid].stats,
        playtime = RPG_PLAYERS[steamid].playtime
    }
    
    if not file.Exists("rpg_system", "DATA") then
        file.CreateDir("rpg_system")
    end
    file.Write("rpg_system/" .. steamid .. ".txt", util.TableToJSON(data))
end

-- Fonction pour charger les données d'un joueur
function LoadPlayerData(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    local filePath = "rpg_system/" .. steamid .. ".txt"
    
    if file.Exists(filePath, "DATA") then
        local jsonData = file.Read(filePath, "DATA")
        local data = util.JSONToTable(jsonData)
        
        if data then
            RPG_PLAYERS[steamid].totalXP = data.totalXP or 0
            RPG_PLAYERS[steamid].statPoints = data.statPoints or 0
            RPG_PLAYERS[steamid].stats = data.stats or {
                speed = 0,
                force = 0,
                agility = 0,
                vitality = 0,
                intelligence = 0
            }
            RPG_PLAYERS[steamid].playtime = data.playtime or 0
        end
    end
    
    -- Mettre à jour le niveau
    RPG_PLAYERS[steamid].level = GetLevelFromXP(RPG_PLAYERS[steamid].totalXP)
end

-- Événements
hook.Add("PlayerInitialSpawn", "RPG_PlayerSpawn", function(ply)
    InitializePlayer(ply)
    timer.Simple(1, function()
        if IsValid(ply) then
            ApplyPlayerStats(ply)
        end
    end)
end)

hook.Add("PlayerDisconnected", "RPG_PlayerDisconnect", function(ply)
    if IsValid(ply) then
        SavePlayerData(ply)
    end
end)

-- Timer pour l'XP de playtime
timer.Create("RPG_PlaytimeXP", 60, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) and RPG_PLAYERS[ply:SteamID()] then
            AddXP(ply, RPG_CONFIG.XP_PLAYTIME or 10, "Playtime")
            RPG_PLAYERS[ply:SteamID()].playtime = RPG_PLAYERS[ply:SteamID()].playtime + 60
        end
    end
end)

-- Timer pour la régénération
timer.Create("RPG_Regeneration", 1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) and RPG_PLAYERS[ply:SteamID()] then
            local data = RPG_PLAYERS[ply:SteamID()]
            
            -- Régénération de mana
            if data.mana < data.maxMana then
                local regenAmount = RPG_CONFIG.INTELLIGENCE_MANA_REGEN * data.stats.intelligence
                if regenAmount > 0 then
                    data.mana = math.min(data.maxMana, data.mana + regenAmount)
                end
            end
            
            -- Régénération de vie
            if ply:Health() < ply:GetMaxHealth() then
                local regenAmount = RPG_CONFIG.INTELLIGENCE_HP_REGEN * data.stats.intelligence
                if regenAmount > 0 then
                    ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + regenAmount))
                end
            end
        end
    end
end)

print("[RPG System] Système RPG initialisé avec succès !")
