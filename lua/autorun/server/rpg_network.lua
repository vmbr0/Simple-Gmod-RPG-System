-- RPG System - Communication Réseau
-- Gestion des communications entre client et serveur

-- Créer les messages réseau
util.AddNetworkString("RPG_RequestData")
util.AddNetworkString("RPG_SendData")
util.AddNetworkString("RPG_AddStat")
util.AddNetworkString("RPG_Notification")
util.AddNetworkString("RPG_OpenMenu")

-- Réception des demandes de données du client
net.Receive("RPG_RequestData", function(len, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(ply)
    end
    
    local data = RPG_PLAYERS[steamid]
    local level = GetLevelFromXP(data.totalXP)
    local currentXP = GetCurrentLevelXP(data.totalXP)
    local xpNeeded = GetXPNeededForNextLevel(data.totalXP)
    
    -- Préparer les données à envoyer
    local sendData = {
        level = level,
        totalXP = data.totalXP,
        currentXP = currentXP,
        xpNeeded = xpNeeded,
        statPoints = data.statPoints,
        stats = data.stats,
        health = ply:Health(),
        maxHealth = ply:GetMaxHealth(),
        mana = data.mana,
        maxMana = data.maxMana,
        playtime = data.playtime
    }
    
    -- Envoyer les données
    net.Start("RPG_SendData")
    net.WriteTable(sendData)
    net.Send(ply)
end)

-- Fonction pour envoyer une notification au joueur
function SendRPGNotification(ply, message, type)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    net.Start("RPG_Notification")
    net.WriteString(message)
    net.WriteString(type or "info")
    net.Send(ply)
end

-- Hook pour les notifications automatiques
hook.Add("PlayerSay", "RPG_ChatCommands", function(ply, text, team)
    local args = string.Explode(" ", text)
    local command = string.lower(args[1])
    
    if command == "!rpg" or command == "/rpg" then
        -- Envoyer les données et une commande d'ouverture de menu au client
        local steamid = ply:SteamID()
        if not RPG_PLAYERS[steamid] then
            InitializePlayer(ply)
        end

        -- Envoyer d'abord les données
        local data = RPG_PLAYERS[steamid]
        local level = GetLevelFromXP(data.totalXP)
        local currentXP = GetCurrentLevelXP(data.totalXP)
        local xpNeeded = GetXPNeededForNextLevel(data.totalXP)

        local sendData = {
            level = level,
            totalXP = data.totalXP,
            currentXP = currentXP,
            xpNeeded = xpNeeded,
            statPoints = data.statPoints,
            stats = data.stats,
            health = ply:Health(),
            maxHealth = ply:GetMaxHealth(),
            mana = data.mana,
            maxMana = data.maxMana,
            playtime = data.playtime
        }

        net.Start("RPG_SendData")
        net.WriteTable(sendData)
        net.Send(ply)

        -- Puis demander l'ouverture du menu côté client
        net.Start("RPG_OpenMenu")
        net.Send(ply)
        return ""
    elseif command == "!stats" or command == "/stats" then
        -- Afficher les stats dans le chat
        local steamid = ply:SteamID()
        if RPG_PLAYERS[steamid] then
            local data = RPG_PLAYERS[steamid]
            local level = GetLevelFromXP(data.totalXP)
            local currentXP = GetCurrentLevelXP(data.totalXP)
            local xpNeeded = GetXPNeededForNextLevel(data.totalXP)
            
            ply:ChatPrint("=== STATS RPG ===")
            ply:ChatPrint("Niveau: " .. level .. "/" .. RPG_CONFIG.MAX_LEVEL)
            ply:ChatPrint("XP: " .. currentXP .. "/" .. (currentXP + xpNeeded))
            ply:ChatPrint("Points disponibles: " .. data.statPoints)
            ply:ChatPrint("Vie: " .. math.floor(ply:Health()) .. "/" .. ply:GetMaxHealth())
            ply:ChatPrint("Mana: " .. math.floor(data.mana) .. "/" .. data.maxMana)
        end
        return ""
    elseif command == "!help" or command == "/help" then
        ply:ChatPrint("=== COMMANDES RPG ===")
        ply:ChatPrint("!rpg - Ouvrir le menu RPG")
        ply:ChatPrint("!stats - Afficher les stats")
        ply:ChatPrint("!help - Afficher cette aide")
        ply:ChatPrint("Touche K - Ouvrir le menu RPG")
        return ""
    end
end)

-- Commande pour les administrateurs
concommand.Add("rpg_givexp", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: rpg_givexp <steamid> <amount>")
        return
    end
    
    local targetSteamID = args[1]
    local amount = tonumber(args[2])
    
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
    
    AddXP(target, amount, "Donné par " .. ply:Name())
    ply:ChatPrint("✅ " .. amount .. " XP donné à " .. target:Name())
end)

-- Commande pour réinitialiser un joueur
concommand.Add("rpg_reset", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] then
        ply:ChatPrint("Usage: rpg_reset <steamid>")
        return
    end
    
    local targetSteamID = args[1]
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
    
    -- Supprimer le fichier de données
    local filePath = "rpg_system/" .. targetSteamID .. ".txt"
    if file.Exists(filePath, "DATA") then
        file.Delete(filePath)
    end
    
    -- Réinitialiser les données en mémoire
    RPG_PLAYERS[targetSteamID] = nil
    InitializePlayer(target)
    
    ply:ChatPrint("✅ Joueur " .. target:Name() .. " réinitialisé !")
    target:ChatPrint("🔄 Vos données RPG ont été réinitialisées !")
end)

-- Commande pour afficher les statistiques du serveur
concommand.Add("rpg_serverstats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local totalPlayers = 0
    local totalXP = 0
    local highestLevel = 0
    local highestLevelPlayer = nil
    
    for steamid, data in pairs(RPG_PLAYERS) do
        totalPlayers = totalPlayers + 1
        totalXP = totalXP + data.totalXP
        
        local level = GetLevelFromXP(data.totalXP)
        if level > highestLevel then
            highestLevel = level
            for _, p in pairs(player.GetAll()) do
                if p:SteamID() == steamid then
                    highestLevelPlayer = p:Name()
                    break
                end
            end
        end
    end
    
    ply:ChatPrint("=== STATISTIQUES SERVEUR ===")
    ply:ChatPrint("Joueurs enregistrés: " .. totalPlayers)
    ply:ChatPrint("XP total distribué: " .. totalXP)
    ply:ChatPrint("Niveau le plus élevé: " .. highestLevel .. " (" .. (highestLevelPlayer or "Hors ligne") .. ")")
end)

-- Hook pour sauvegarder automatiquement toutes les 5 minutes
timer.Create("RPG_AutoSave", 300, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            SavePlayerData(ply)
        end
    end
    print("[RPG System] Sauvegarde automatique effectuée")
end)

-- Hook pour nettoyer les données des joueurs déconnectés
timer.Create("RPG_Cleanup", 600, 0, function()
    local currentPlayers = {}
    for _, ply in pairs(player.GetAll()) do
        currentPlayers[ply:SteamID()] = true
    end
    
    for steamid, _ in pairs(RPG_PLAYERS) do
        if not currentPlayers[steamid] then
            -- Le joueur n'est plus connecté, on peut nettoyer ses données temporaires
            -- mais on garde les données sauvegardées
        end
    end
end)

print("[RPG System] Système réseau initialisé !")

-- Commande serveur pour ajouter des points de stats
concommand.Add("rpg_addstat", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    local statKey = args[1]
    local amount = tonumber(args[2]) or 0
    if not statKey or amount <= 0 then
        ply:ChatPrint("Usage: rpg_addstat <speed|force|agility|vitality|intelligence> <amount>")
        return
    end

    local validStats = { speed = true, force = true, agility = true, vitality = true, intelligence = true }
    if not validStats[statKey] then
        ply:ChatPrint("❌ Stat invalide: " .. tostring(statKey))
        return
    end

    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then
        InitializePlayer(ply)
    end

    local data = RPG_PLAYERS[steamid]
    if amount > data.statPoints then
        ply:ChatPrint("❌ Points de stats insuffisants !")
        return
    end

    -- Vérifier déblocage intelligence
    if statKey == "intelligence" then
        local level = GetLevelFromXP(data.totalXP)
        if not IsStatUnlocked("intelligence", level) then
            ply:ChatPrint("❌ L'intelligence se débloque au niveau " .. tostring(RPG_CONFIG.INTELLIGENCE_UNLOCK_LEVEL) .. " !")
            return
        end
    end

    -- Appliquer limites
    local current = data.stats[statKey] or 0
    local maxStat = GetMaxStatLevel(statKey)
    local addable = math.min(amount, maxStat - current)
    if addable <= 0 then
        ply:ChatPrint("❌ Niveau maximum atteint pour la stat " .. statKey)
        return
    end

    data.stats[statKey] = current + addable
    data.statPoints = data.statPoints - addable

    ApplyPlayerStats(ply)
    SavePlayerData(ply)

    ply:ChatPrint("✅ +" .. addable .. " points en " .. statKey)

    -- Retour d'info/UI
    local level = GetLevelFromXP(data.totalXP)
    local currentXP = GetCurrentLevelXP(data.totalXP)
    local xpNeeded = GetXPNeededForNextLevel(data.totalXP)
    local sendData = {
        level = level,
        totalXP = data.totalXP,
        currentXP = currentXP,
        xpNeeded = xpNeeded,
        statPoints = data.statPoints,
        stats = data.stats,
        health = ply:Health(),
        maxHealth = ply:GetMaxHealth(),
        mana = data.mana,
        maxMana = data.maxMana,
        playtime = data.playtime
    }
    net.Start("RPG_SendData")
    net.WriteTable(sendData)
    net.Send(ply)
end)
