-- RPG System - Commandes Administrateur
-- Commandes avancées pour la gestion du système RPG

-- Commande pour donner des points de stats
concommand.Add("rpg_givestats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] or not args[3] then
        ply:ChatPrint("Usage: rpg_givestats <steamid> <stat> <amount>")
        ply:ChatPrint("Stats disponibles: speed, force, agility, vitality, intelligence")
        return
    end
    
    local targetSteamID = args[1]
    local statName = string.lower(args[2])
    local amount = tonumber(args[3])
    
    if not amount or amount <= 0 then
        ply:ChatPrint("❌ Montant invalide !")
        return
    end
    
    local target = nil
    for _, p in pairs(player.GetAll()) do
        if p:SteamID() == targetSteamID then
            target = p
            break
        end
    end
    
    if not target then
        ply:ChatPrint("❌ Joueur non trouvé !")
        return
    end
    
    local steamid = target:SteamID()
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(target)
    end
    
    if not RPG_PLAYERS[steamid].stats[statName] then
        ply:ChatPrint("❌ Stat invalide !")
        return
    end
    
    RPG_PLAYERS[steamid].stats[statName] = RPG_PLAYERS[steamid].stats[statName] + amount
    ApplyPlayerStats(target)
    SavePlayerData(target)
    
    ply:ChatPrint("✅ " .. amount .. " points de " .. statName .. " donnés à " .. target:Name())
    target:ChatPrint("🎁 Vous avez reçu " .. amount .. " points de " .. statName .. " !")
end)

-- Commande pour définir le niveau d'un joueur
concommand.Add("rpg_setlevel", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: rpg_setlevel <steamid> <level>")
        return
    end
    
    local targetSteamID = args[1]
    local targetLevel = tonumber(args[2])
    
    if not targetLevel or targetLevel < 1 or targetLevel > RPG_CONFIG.MAX_LEVEL then
        ply:ChatPrint("❌ Niveau invalide ! (1-" .. RPG_CONFIG.MAX_LEVEL .. ")")
        return
    end
    
    local target = nil
    for _, p in pairs(player.GetAll()) do
        if p:SteamID() == targetSteamID then
            target = p
            break
        end
    end
    
    if not target then
        ply:ChatPrint("❌ Joueur non trouvé !")
        return
    end
    
    local steamid = target:SteamID()
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(target)
    end
    
    -- Calculer l'XP nécessaire pour ce niveau
    local requiredXP = 0
    for i = 1, targetLevel - 1 do
        requiredXP = requiredXP + CalculateXPForLevel(i)
    end
    
    RPG_PLAYERS[steamid].totalXP = requiredXP
    RPG_PLAYERS[steamid].level = targetLevel
    
    -- Donner les points de stats pour les niveaux gagnés
    local levelsGained = targetLevel - 1
    RPG_PLAYERS[steamid].statPoints = levelsGained * RPG_CONFIG.STATS_PER_LEVEL
    
    ApplyPlayerStats(target)
    SavePlayerData(target)
    
    ply:ChatPrint("✅ " .. target:Name() .. " défini au niveau " .. targetLevel)
    target:ChatPrint("🎉 Vous avez été défini au niveau " .. targetLevel .. " !")
end)

-- Commande pour réinitialiser toutes les données
concommand.Add("rpg_resetall", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    -- Supprimer tous les fichiers de données
    local files, _ = file.Find("rpg_system/*.txt", "DATA")
    for _, filename in ipairs(files) do
        file.Delete("rpg_system/" .. filename)
    end
    
    -- Réinitialiser toutes les données en mémoire
    RPG_PLAYERS = {}
    
    -- Réinitialiser tous les joueurs connectés
    for _, p in pairs(player.GetAll()) do
        InitializePlayer(p)
        ApplyPlayerStats(p)
    end
    
    ply:ChatPrint("✅ Toutes les données RPG ont été réinitialisées !")
    
    -- Notifier tous les joueurs
    for _, p in pairs(player.GetAll()) do
        p:ChatPrint("🔄 Toutes les données RPG ont été réinitialisées par un administrateur !")
    end
end)

-- Commande pour sauvegarder manuellement
concommand.Add("rpg_save", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local saved = 0
    for _, p in pairs(player.GetAll()) do
        if IsValid(p) then
            SavePlayerData(p)
            saved = saved + 1
        end
    end
    
    ply:ChatPrint("✅ " .. saved .. " joueurs sauvegardés !")
end)

-- Commande pour afficher les statistiques détaillées
concommand.Add("rpg_detailedstats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local totalPlayers = 0
    local totalXP = 0
    local highestLevel = 0
    local highestLevelPlayer = nil
    local averageLevel = 0
    local levelDistribution = {}
    
    for steamid, data in pairs(RPG_PLAYERS) do
        totalPlayers = totalPlayers + 1
        totalXP = totalXP + data.totalXP
        
        local level = GetLevelFromXP(data.totalXP)
        averageLevel = averageLevel + level
        
        if level > highestLevel then
            highestLevel = level
            for _, p in pairs(player.GetAll()) do
                if p:SteamID() == steamid then
                    highestLevelPlayer = p:Name()
                    break
                end
            end
        end
        
        -- Distribution des niveaux
        local levelRange = math.floor(level / 10) * 10
        levelDistribution[levelRange] = (levelDistribution[levelRange] or 0) + 1
    end
    
    averageLevel = math.floor(averageLevel / totalPlayers)
    
    ply:ChatPrint("=== STATISTIQUES DÉTAILLÉES ===")
    ply:ChatPrint("Joueurs enregistrés: " .. totalPlayers)
    ply:ChatPrint("XP total distribué: " .. totalXP)
    ply:ChatPrint("Niveau moyen: " .. averageLevel)
    ply:ChatPrint("Niveau le plus élevé: " .. highestLevel .. " (" .. (highestLevelPlayer or "Hors ligne") .. ")")
    ply:ChatPrint("=== DISTRIBUTION DES NIVEAUX ===")
    
    for levelRange, count in pairs(levelDistribution) do
        ply:ChatPrint("Niveaux " .. levelRange .. "-" .. (levelRange + 9) .. ": " .. count .. " joueurs")
    end
end)

-- Commande pour modifier la configuration en temps réel
concommand.Add("rpg_config", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: rpg_config <setting> <value>")
        ply:ChatPrint("Paramètres disponibles:")
        ply:ChatPrint("- max_level <number>")
        ply:ChatPrint("- stats_per_level <number>")
        ply:ChatPrint("- xp_playtime <number>")
        ply:ChatPrint("- xp_running <number>")
        ply:ChatPrint("- xp_kill_bonus <number>")
        return
    end
    
    local setting = args[1]
    local value = tonumber(args[2])
    
    if not value then
        ply:ChatPrint("❌ Valeur invalide !")
        return
    end
    
    local validSettings = {
        max_level = "MAX_LEVEL",
        stats_per_level = "STATS_PER_LEVEL",
        xp_playtime = "XP_PLAYTIME",
        xp_running = "XP_RUNNING",
        xp_kill_bonus = "XP_KILL_BONUS"
    }
    
    if not validSettings[setting] then
        ply:ChatPrint("❌ Paramètre invalide !")
        return
    end
    
    local configKey = validSettings[setting]
    local oldValue = RPG_CONFIG[configKey]
    RPG_CONFIG[configKey] = value
    
    ply:ChatPrint("✅ " .. setting .. " modifié de " .. oldValue .. " à " .. value)
    
    -- Appliquer les changements si nécessaire
    if setting == "max_level" then
        for _, p in pairs(player.GetAll()) do
            if IsValid(p) then
                ApplyPlayerStats(p)
            end
        end
    end
end)

-- Commande pour exporter les données
concommand.Add("rpg_export", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local exportData = {
        timestamp = os.time(),
        total_players = 0,
        players = {}
    }
    
    for steamid, data in pairs(RPG_PLAYERS) do
        exportData.total_players = exportData.total_players + 1
        exportData.players[steamid] = {
            totalXP = data.totalXP,
            level = GetLevelFromXP(data.totalXP),
            statPoints = data.statPoints,
            stats = data.stats,
            playtime = data.playtime
        }
    end
    
    local jsonData = util.TableToJSON(exportData, true)
    file.Write("rpg_system/export_" .. os.time() .. ".json", jsonData)
    
    ply:ChatPrint("✅ Données exportées vers rpg_system/export_" .. os.time() .. ".json")
end)

-- Commande pour importer des données
concommand.Add("rpg_import", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    if not args[1] then
        ply:ChatPrint("Usage: rpg_import <filename>")
        return
    end
    
    local filename = args[1]
    local filePath = "rpg_system/" .. filename
    
    if not file.Exists(filePath, "DATA") then
        ply:ChatPrint("❌ Fichier non trouvé !")
        return
    end
    
    local jsonData = file.Read(filePath, "DATA")
    local importData = util.JSONToTable(jsonData)
    
    if not importData or not importData.players then
        ply:ChatPrint("❌ Format de fichier invalide !")
        return
    end
    
    local imported = 0
    for steamid, data in pairs(importData.players) do
        RPG_PLAYERS[steamid] = {
            totalXP = data.totalXP or 0,
            statPoints = data.statPoints or 0,
            stats = data.stats or {
                speed = 0,
                force = 0,
                agility = 0,
                vitality = 0,
                intelligence = 0
            },
            playtime = data.playtime or 0,
            mana = RPG_CONFIG.BASE_MANA,
            maxMana = RPG_CONFIG.BASE_MANA,
            lastManaRegen = CurTime(),
            lastHPRegen = CurTime()
        }
        imported = imported + 1
    end
    
    ply:ChatPrint("✅ " .. imported .. " joueurs importés !")
end)

-- Commande pour afficher l'aide des commandes admin
concommand.Add("rpg_adminhelp", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    ply:ChatPrint("=== COMMANDES ADMIN RPG ===")
    ply:ChatPrint("rpg_givexp <steamid> <amount> - Donner de l'XP")
    ply:ChatPrint("rpg_givestats <steamid> <stat> <amount> - Donner des points de stats")
    ply:ChatPrint("rpg_setlevel <steamid> <level> - Définir le niveau")
    ply:ChatPrint("rpg_reset <steamid> - Réinitialiser un joueur")
    ply:ChatPrint("rpg_resetall - Réinitialiser tout (SuperAdmin)")
    ply:ChatPrint("rpg_save - Sauvegarder manuellement")
    ply:ChatPrint("rpg_serverstats - Statistiques du serveur")
    ply:ChatPrint("rpg_detailedstats - Statistiques détaillées")
    ply:ChatPrint("rpg_config <setting> <value> - Modifier la config (SuperAdmin)")
    ply:ChatPrint("rpg_export - Exporter les données")
    ply:ChatPrint("rpg_import <filename> - Importer des données (SuperAdmin)")
    ply:ChatPrint("rpg_test - Exécuter les tests")
    ply:ChatPrint("rpg_adminhelp - Afficher cette aide")
end)

-- Hook pour afficher l'aide admin au démarrage pour les admins
hook.Add("PlayerInitialSpawn", "RPG_AdminHelp", function(ply)
    if ply:IsAdmin() then
        timer.Simple(10, function()
            if IsValid(ply) then
                ply:ChatPrint("💡 Tapez 'rpg_adminhelp' pour voir les commandes admin RPG")
            end
        end)
    end
end)

print("[RPG System] Commandes administrateur initialisées !")
