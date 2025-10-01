-- Networking pour le Système d'Aura
-- Gestion de la communication client-serveur pour l'Aura

-- Déclaration des messages réseau
util.AddNetworkString("RPG_RequestAuraData")
util.AddNetworkString("RPG_AuraData")
util.AddNetworkString("RPG_SelectAuraPath")
util.AddNetworkString("RPG_LearnAuraTechnique")
util.AddNetworkString("RPG_AuraLearned")
util.AddNetworkString("RPG_ToggleAura")
util.AddNetworkString("RPG_AuraToggled")

-- Demande des données d'Aura
net.Receive("RPG_RequestAuraData", function(len, ply)
    if not IsValid(ply) then return end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then
        ply:ChatPrint("❌ Aucune donnée d'Aura trouvée !")
        return
    end
    
    net.Start("RPG_AuraData")
    net.WriteTable(auraData)
    net.Send(ply)
end)

-- Sélection d'une voie d'Aura
net.Receive("RPG_SelectAuraPath", function(len, ply)
    if not IsValid(ply) then return end
    
    local pathName = net.ReadString()
    local success = SelectAuraPath(ply, pathName)
    
    if success then
        local pathInfo = GetAuraPathInfo(pathName)
        if pathInfo then
            ply:ChatPrint("🛡️ Voie '" .. pathInfo.name .. "' sélectionnée !")
        end
    end
end)

-- Apprentissage d'une technique d'Aura
net.Receive("RPG_LearnAuraTechnique", function(len, ply)
    if not IsValid(ply) then return end
    
    local techniqueType = net.ReadString()
    local techniqueName = net.ReadString()
    local sealLevel = net.ReadInt(8)
    
    local success = LearnAuraTechnique(ply, techniqueType, techniqueName, sealLevel)
    
    net.Start("RPG_AuraLearned")
    net.WriteBool(success)
    net.WriteString(techniqueName)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local auraData = GetPlayerAuraData(ply)
        if auraData then
            net.Start("RPG_AuraData")
            net.WriteTable(auraData)
            net.Send(ply)
        end
    end
end)

-- Activation/Désactivation de l'Aura
net.Receive("RPG_ToggleAura", function(len, ply)
    if not IsValid(ply) then return end
    
    local success = ToggleAura(ply)
    
    net.Start("RPG_AuraToggled")
    net.WriteBool(success)
    net.WriteBool(GetPlayerAuraData(ply) and GetPlayerAuraData(ply).active_aura or false)
    net.Send(ply)
end)

-- Commandes admin pour l'Aura
concommand.Add("aura_give_points", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local points = tonumber(args[2]) or 1
    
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
    
    local auraData = GetPlayerAuraData(target)
    if not auraData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée d'Aura pour ce joueur !")
        else
            print("❌ Aucune donnée d'Aura pour ce joueur !")
        end
        return
    end
    
    auraData.aura_points = auraData.aura_points + points
    SavePlayerAuraData(target)
    
    if IsValid(ply) then
        ply:ChatPrint("✅ " .. points .. " point(s) d'Aura donné(s) à " .. target:Nick())
    else
        print("✅ " .. points .. " point(s) d'Aura donné(s) à " .. target:Nick())
    end
    
    target:ChatPrint("🛡️ Vous avez reçu " .. points .. " point(s) d'Aura !")
end)

concommand.Add("aura_set_seal", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local sealLevel = tonumber(args[2])
    
    if not sealLevel or sealLevel < 1 or sealLevel > 7 then
        if IsValid(ply) then
            ply:ChatPrint("❌ Niveau de sceau invalide (1-7) !")
        else
            print("❌ Niveau de sceau invalide (1-7) !")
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
    
    local auraData = GetPlayerAuraData(target)
    if not auraData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée d'Aura pour ce joueur !")
        else
            print("❌ Aucune donnée d'Aura pour ce joueur !")
        end
        return
    end
    
    auraData.current_seal = sealLevel
    SavePlayerAuraData(target)
    
    local sealInfo = GetAuraSealInfo(sealLevel)
    local sealName = sealInfo and sealInfo.name or "Sceau " .. sealLevel
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Sceau de " .. target:Nick() .. " défini sur " .. sealName)
    else
        print("✅ Sceau de " .. target:Nick() .. " défini sur " .. sealName)
    end
    
    target:ChatPrint("🛡️ Votre sceau a été défini sur " .. sealName .. " !")
end)

concommand.Add("aura_list_techniques", function(ply, cmd, args)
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
    
    local auraData = GetPlayerAuraData(target)
    if not auraData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée d'Aura pour ce joueur !")
        else
            print("❌ Aucune donnée d'Aura pour ce joueur !")
        end
        return
    end
    
    local message = "📋 Techniques d'Aura de " .. target:Nick() .. ":\n"
    message = message .. "Voie: " .. (auraData.selected_path or "Aucune") .. "\n"
    message = message .. "Sceau: " .. auraData.current_seal .. "\n"
    message = message .. "Points: " .. auraData.aura_points .. "\n\n"
    
    -- Techniques communes
    message = message .. "Techniques Communes:\n"
    for technique, learned in pairs(auraData.learned_techniques.common or {}) do
        if learned then
            message = message .. "  ✅ " .. technique .. "\n"
        end
    end
    
    -- Techniques de voie
    for path, techniques in pairs(auraData.learned_techniques) do
        if path ~= "common" and next(techniques) then
            message = message .. "\nTechniques " .. path .. ":\n"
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

concommand.Add("aura_reset", function(ply, cmd, args)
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
    RPG_AURA_PLAYERS[steamid] = nil
    
    -- Retirer tous les SWEPs d'Aura
    for _, weapon in pairs(target:GetWeapons()) do
        if string.StartWith(weapon:GetClass(), "weapon_aura_") then
            target:StripWeapon(weapon:GetClass())
        end
    end
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Données d'Aura de " .. target:Nick() .. " réinitialisées !")
    else
        print("✅ Données d'Aura de " .. target:Nick() .. " réinitialisées !")
    end
    
    target:ChatPrint("🛡️ Vos données d'Aura ont été réinitialisées !")
end)

-- Commande pour ouvrir le menu d'Aura
concommand.Add("aura_menu", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        ply:ChatPrint("❌ Seuls les chevaliers peuvent accéder au menu d'Aura !")
        return
    end
    
    -- Envoyer les données d'Aura
    local auraData = GetPlayerAuraData(ply)
    if auraData then
        net.Start("RPG_AuraData")
        net.WriteTable(auraData)
        net.Send(ply)
    end
end)

print("[RPG Aura Network] Système de networking d'Aura chargé !")
