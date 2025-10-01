-- Magic System - Communication Réseau
-- Gestion des communications entre client et serveur pour la magie

-- Créer les messages réseau
util.AddNetworkString("Magic_RequestData")
util.AddNetworkString("Magic_SendData")
util.AddNetworkString("Magic_LearnSpell")
util.AddNetworkString("Magic_CastSpell")
util.AddNetworkString("Magic_Notification")

-- Réception des demandes de données du client
net.Receive("Magic_RequestData", function(len, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(ply)
    end
    
    local data = MAGIC_PLAYERS[steamid]
    local level = GetLevelFromXP(RPG_PLAYERS[steamid].totalXP)
    
    -- Préparer les données à envoyer
    local sendData = {
        mana = data.mana,
        maxMana = data.maxMana,
        skillPoints = data.skillPoints,
        spells = data.spells,
        level = level
    }
    
    -- Envoyer les données
    net.Start("Magic_SendData")
    net.WriteTable(sendData)
    net.Send(ply)
end)

-- Réception des demandes d'apprentissage de sorts
net.Receive("Magic_LearnSpell", function(len, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local element = net.ReadString()
    local circle = net.ReadUInt(8)
    local spellIndex = net.ReadUInt(8)
    
    local success = LearnSpell(ply, element, circle, spellIndex)
    
    if success then
        SendMagicNotification(ply, "Sort appris avec succès !", "success")
    else
        SendMagicNotification(ply, "Impossible d'apprendre ce sort !", "error")
    end
end)

-- Réception des demandes de lancement de sorts
net.Receive("Magic_CastSpell", function(len, ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local element = net.ReadString()
    local circle = net.ReadUInt(8)
    local spellIndex = net.ReadUInt(8)
    
    local success = CastSpell(ply, element, circle, spellIndex)
    
    if not success then
        SendMagicNotification(ply, "Impossible de lancer ce sort !", "error")
    end
end)

-- Fonction pour envoyer une notification magique
function SendMagicNotification(ply, message, type)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    net.Start("Magic_Notification")
    net.WriteString(message)
    net.WriteString(type or "info")
    net.Send(ply)
end

-- Commandes console
concommand.Add("magic_learn_spell", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    if not args[1] or not args[2] or not args[3] then
        ply:ChatPrint("Usage: magic_learn_spell <element> <circle> <spellIndex>")
        return
    end
    
    local element = string.upper(args[1])
    local circle = tonumber(args[2])
    local spellIndex = tonumber(args[3])
    
    if not circle or not spellIndex then
        ply:ChatPrint("❌ Paramètres invalides !")
        return
    end
    
    local success = LearnSpell(ply, element, circle, spellIndex)
    
    if success then
        ply:ChatPrint("✅ Sort appris avec succès !")
    else
        ply:ChatPrint("❌ Impossible d'apprendre ce sort !")
    end
end)

concommand.Add("magic_cast_spell", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    if not args[1] or not args[2] or not args[3] then
        ply:ChatPrint("Usage: magic_cast_spell <element> <circle> <spellIndex>")
        return
    end
    
    local element = string.upper(args[1])
    local circle = tonumber(args[2])
    local spellIndex = tonumber(args[3])
    
    if not circle or not spellIndex then
        ply:ChatPrint("❌ Paramètres invalides !")
        return
    end
    
    local success = CastSpell(ply, element, circle, spellIndex)
    
    if not success then
        ply:ChatPrint("❌ Impossible de lancer ce sort !")
    end
end)

concommand.Add("magic_stats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        ply:ChatPrint("❌ Données magiques non trouvées !")
        return
    end
    
    local data = MAGIC_PLAYERS[steamid]
    
    ply:ChatPrint("=== STATS MAGIQUES ===")
    ply:ChatPrint("Mana: " .. math.floor(data.mana) .. "/" .. data.maxMana)
    ply:ChatPrint("Points de compétence: " .. data.skillPoints)
    ply:ChatPrint("Régénération mana: " .. data.manaRegenRate .. "/sec")
    
    -- Compter les sorts appris
    local totalSpells = 0
    for element, circles in pairs(data.spells) do
        for circle, spells in pairs(circles) do
            for spellIndex, learned in pairs(spells) do
                if learned then
                    totalSpells = totalSpells + 1
                end
            end
        end
    end
    
    ply:ChatPrint("Sorts appris: " .. totalSpells)
end)

-- Commandes admin
concommand.Add("magic_give_skillpoints", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: magic_give_skillpoints <steamid> <amount>")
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
    
    AddSkillPoints(target, amount)
    ply:ChatPrint("✅ " .. amount .. " points de compétence donnés à " .. target:Name())
end)

concommand.Add("magic_give_mana", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: magic_give_mana <steamid> <amount>")
        return
    end
    
    local targetSteamID = args[1]
    local amount = tonumber(args[2])
    
    if not amount then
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
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(target)
    end
    
    MAGIC_PLAYERS[steamid].mana = math.min(MAGIC_PLAYERS[steamid].maxMana, MAGIC_PLAYERS[steamid].mana + amount)
    
    ply:ChatPrint("✅ " .. amount .. " mana donné à " .. target:Name())
    target:ChatPrint("🔮 Vous avez reçu " .. amount .. " mana !")
end)

concommand.Add("magic_reset", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] then
        ply:ChatPrint("Usage: magic_reset <steamid>")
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
    local filePath = "magic_system/" .. targetSteamID .. ".txt"
    if file.Exists(filePath, "DATA") then
        file.Delete(filePath)
    end
    
    -- Réinitialiser les données en mémoire
    MAGIC_PLAYERS[targetSteamID] = nil
    InitializeMagicPlayer(target)
    
    ply:ChatPrint("✅ Joueur " .. target:Name() .. " réinitialisé !")
    target:ChatPrint("🔄 Vos données magiques ont été réinitialisées !")
end)

-- Hook pour les commandes de chat
hook.Add("PlayerSay", "Magic_ChatCommands", function(ply, text, team)
    local args = string.Explode(" ", text)
    local command = string.lower(args[1])
    
    if command == "!magic" or command == "/magic" then
        -- Ouvrir le menu magique
        net.Start("Magic_RequestData")
        net.Send(ply)
        return ""
    elseif command == "!mana" or command == "/mana" then
        -- Afficher le mana
        local steamid = ply:SteamID()
        if MAGIC_PLAYERS[steamid] then
            local data = MAGIC_PLAYERS[steamid]
            ply:ChatPrint("🔮 Mana: " .. math.floor(data.mana) .. "/" .. data.maxMana)
        end
        return ""
    elseif command == "!spells" or command == "/spells" then
        -- Afficher les sorts appris
        local steamid = ply:SteamID()
        if MAGIC_PLAYERS[steamid] then
            local data = MAGIC_PLAYERS[steamid]
            ply:ChatPrint("=== SORTS APPRIS ===")
            
            for element, circles in pairs(data.spells) do
                local elementInfo = GetElementInfo(element)
                ply:ChatPrint(elementInfo.name .. ":")
                
                for circle, spells in pairs(circles) do
                    for spellIndex, learned in pairs(spells) do
                        if learned then
                            local spellInfo = GetSpellInfo(element, circle, spellIndex)
                            if spellInfo then
                                ply:ChatPrint("  - " .. spellInfo.name .. " (Cercle " .. circle .. ")")
                            end
                        end
                    end
                end
            end
        end
        return ""
    end
end)

-- Hook pour sauvegarder automatiquement
timer.Create("Magic_AutoSave", 300, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            SaveMagicPlayerData(ply)
        end
    end
    print("[Magic System] Sauvegarde automatique effectuée")
end)

print("[Magic System] Système réseau initialisé !")
