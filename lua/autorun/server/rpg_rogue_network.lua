-- Networking pour le Système de Voleur
-- Gestion de la communication client-serveur pour les voleurs

-- Déclaration des messages réseau
util.AddNetworkString("RPG_RequestRogueData")
util.AddNetworkString("RPG_RogueData")
util.AddNetworkString("RPG_SelectRogueCurrent")
util.AddNetworkString("RPG_LearnRogueTechnique")
util.AddNetworkString("RPG_RogueLearned")
util.AddNetworkString("RPG_ToggleShadowFlux")
util.AddNetworkString("RPG_ShadowFluxToggled")

-- Demande des données de voleur
net.Receive("RPG_RequestRogueData", function(len, ply)
    if not IsValid(ply) then return end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then
        ply:ChatPrint("❌ Aucune donnée de voleur trouvée !")
        return
    end
    
    net.Start("RPG_RogueData")
    net.WriteTable(rogueData)
    net.Send(ply)
end)

-- Sélection d'un courant de voleur
net.Receive("RPG_SelectRogueCurrent", function(len, ply)
    if not IsValid(ply) then return end
    
    local currentName = net.ReadString()
    local success = SelectRogueCurrent(ply, currentName)
    
    if success then
        local currentInfo = GetRogueCurrentInfo(currentName)
        if currentInfo then
            ply:ChatPrint("🌌 Courant '" .. currentInfo.name .. "' sélectionné !")
        end
    end
end)

-- Apprentissage d'une technique de voleur
net.Receive("RPG_LearnRogueTechnique", function(len, ply)
    if not IsValid(ply) then return end
    
    local currentName = net.ReadString()
    local techniqueName = net.ReadString()
    local stepLevel = net.ReadInt(8)
    
    local success = LearnRogueTechnique(ply, currentName, techniqueName, stepLevel)
    
    net.Start("RPG_RogueLearned")
    net.WriteBool(success)
    net.WriteString(techniqueName)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local rogueData = GetPlayerRogueData(ply)
        if rogueData then
            net.Start("RPG_RogueData")
            net.WriteTable(rogueData)
            net.Send(ply)
        end
    end
end)

-- Activation/Désactivation du Flux d'Ombre
net.Receive("RPG_ToggleShadowFlux", function(len, ply)
    if not IsValid(ply) then return end
    
    local success = ToggleShadowFlux(ply)
    
    net.Start("RPG_ShadowFluxToggled")
    net.WriteBool(success)
    net.WriteBool(GetPlayerRogueData(ply) and GetPlayerRogueData(ply).active_shadow_flux or false)
    net.Send(ply)
end)

-- Commandes admin pour les voleurs
concommand.Add("rogue_give_flux", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local flux = tonumber(args[2]) or 1
    
    local target = nil
    if targetName then
        for _, p in pairs(player.GetAll()) do
            if string.lower(p:Nick()) == string.lower(targetName) then
                target = p
                break
            end
        end
    else
        target = ply
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Joueur non trouvé !")
        else
            print("❌ Joueur non trouvé !")
        end
        return
    end
    
    local rogueData = GetPlayerRogueData(target)
    if not rogueData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée de voleur pour ce joueur !")
        else
            print("❌ Aucune donnée de voleur pour ce joueur !")
        end
        return
    end
    
    rogueData.shadow_flux = rogueData.shadow_flux + flux
    SavePlayerRogueData(target)
    
    if IsValid(ply) then
        ply:ChatPrint("✅ " .. flux .. " point(s) de Flux d'Ombre donné(s) à " .. target:Nick())
    else
        print("✅ " .. flux .. " point(s) de Flux d'Ombre donné(s) à " .. target:Nick())
    end
    
    target:ChatPrint("🌌 Vous avez reçu " .. flux .. " point(s) de Flux d'Ombre !")
end)

concommand.Add("rogue_set_step", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local stepLevel = tonumber(args[2])
    
    if not stepLevel or stepLevel < 1 or stepLevel > 7 then
        if IsValid(ply) then
            ply:ChatPrint("❌ Niveau d'étape invalide (1-7) !")
        else
            print("❌ Niveau d'étape invalide (1-7) !")
        end
        return
    end
    
    local target = nil
    if targetName then
        for _, p in pairs(player.GetAll()) do
            if string.lower(p:Nick()) == string.lower(targetName) then
                target = p
                break
            end
        end
    else
        target = ply
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Joueur non trouvé !")
        else
            print("❌ Joueur non trouvé !")
        end
        return
    end
    
    local rogueData = GetPlayerRogueData(target)
    if not rogueData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée de voleur pour ce joueur !")
        else
            print("❌ Aucune donnée de voleur pour ce joueur !")
        end
        return
    end
    
    rogueData.current_step = stepLevel
    SavePlayerRogueData(target)
    
    local stepInfo = GetRogueShadowStepInfo(stepLevel)
    local stepName = stepInfo and stepInfo.name or "Étape " .. stepLevel
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Étape de " .. target:Nick() .. " définie sur " .. stepName)
    else
        print("✅ Étape de " .. target:Nick() .. " définie sur " .. stepName)
    end
    
    target:ChatPrint("🌌 Votre étape a été définie sur " .. stepName .. " !")
end)

concommand.Add("rogue_list_techniques", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    
    local target = nil
    if targetName then
        for _, p in pairs(player.GetAll()) do
            if string.lower(p:Nick()) == string.lower(targetName) then
                target = p
                break
            end
        end
    else
        target = ply
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Joueur non trouvé !")
        else
            print("❌ Joueur non trouvé !")
        end
        return
    end
    
    local rogueData = GetPlayerRogueData(target)
    if not rogueData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée de voleur pour ce joueur !")
        else
            print("❌ Aucune donnée de voleur pour ce joueur !")
        end
        return
    end
    
    local message = "📋 Techniques de voleur de " .. target:Nick() .. ":\n"
    message = message .. "Courant: " .. (rogueData.selected_current or "Aucun") .. "\n"
    message = message .. "Étape: " .. rogueData.current_step .. "\n"
    message = message .. "Flux: " .. rogueData.shadow_flux .. "\n\n"
    
    -- Techniques par courant
    for current, techniques in pairs(rogueData.learned_techniques) do
        if next(techniques) then
            message = message .. "Techniques " .. current .. ":\n"
            for technique, learned in pairs(techniques) do
                if learned then
                    message = message .. "  ✅ " .. technique .. "\n"
                end
            end
        end
    end
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

concommand.Add("rogue_reset", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    
    local target = nil
    if targetName then
        for _, p in pairs(player.GetAll()) do
            if string.lower(p:Nick()) == string.lower(targetName) then
                target = p
                break
            end
        end
    else
        target = ply
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Joueur non trouvé !")
        else
            print("❌ Joueur non trouvé !")
        end
        return
    end
    
    local steamid = target:SteamID()
    RPG_ROGUE_PLAYERS[steamid] = nil
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Données de voleur de " .. target:Nick() .. " réinitialisées !")
    else
        print("✅ Données de voleur de " .. target:Nick() .. " réinitialisées !")
    end
    
    target:ChatPrint("🌌 Vos données de voleur ont été réinitialisées !")
end)

-- Commande pour ouvrir le menu de voleur
concommand.Add("rogue_menu", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        ply:ChatPrint("❌ Seuls les voleurs peuvent accéder au menu de Flux d'Ombre !")
        return
    end
    
    -- Envoyer les données de voleur
    local rogueData = GetPlayerRogueData(ply)
    if rogueData then
        net.Start("RPG_RogueData")
        net.WriteTable(rogueData)
        net.Send(ply)
    end
end)

print("[RPG Rogue Network] Système de networking de voleur chargé !")
