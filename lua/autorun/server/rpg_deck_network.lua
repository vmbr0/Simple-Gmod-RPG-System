-- Networking pour le Système de Deck
-- Gestion de la communication client-serveur pour les decks

-- Déclaration des messages réseau
util.AddNetworkString("RPG_RequestDeckData")
util.AddNetworkString("RPG_DeckData")
util.AddNetworkString("RPG_AssignTechniqueToBind")
util.AddNetworkString("RPG_TechniqueAssigned")
util.AddNetworkString("RPG_RemoveTechniqueFromBind")
util.AddNetworkString("RPG_TechniqueRemoved")
util.AddNetworkString("RPG_SwitchDeck")
util.AddNetworkString("RPG_DeckSwitched")
util.AddNetworkString("RPG_UseTechnique")
util.AddNetworkString("RPG_TechniqueUsed")
util.AddNetworkString("RPG_RenameDeck")
util.AddNetworkString("RPG_DeckRenamed")

-- Demande des données de deck
net.Receive("RPG_RequestDeckData", function(len, ply)
    if not IsValid(ply) then return end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then
        ply:ChatPrint("❌ Aucune donnée de deck trouvée !")
        return
    end
    
    net.Start("RPG_DeckData")
    net.WriteTable(deckData)
    net.Send(ply)
end)

-- Assignation d'une technique à un bind
net.Receive("RPG_AssignTechniqueToBind", function(len, ply)
    if not IsValid(ply) then return end
    
    local deckIndex = net.ReadInt(8)
    local bindIndex = net.ReadInt(8)
    local techniqueName = net.ReadString()
    local techniqueType = net.ReadString()
    
    local success = AssignTechniqueToBind(ply, deckIndex, bindIndex, techniqueName, techniqueType)
    
    net.Start("RPG_TechniqueAssigned")
    net.WriteBool(success)
    net.WriteString(techniqueName)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local deckData = GetPlayerDeckData(ply)
        if deckData then
            net.Start("RPG_DeckData")
            net.WriteTable(deckData)
            net.Send(ply)
        end
    end
end)

-- Retrait d'une technique d'un bind
net.Receive("RPG_RemoveTechniqueFromBind", function(len, ply)
    if not IsValid(ply) then return end
    
    local deckIndex = net.ReadInt(8)
    local bindIndex = net.ReadInt(8)
    
    local success = RemoveTechniqueFromBind(ply, deckIndex, bindIndex)
    
    net.Start("RPG_TechniqueRemoved")
    net.WriteBool(success)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local deckData = GetPlayerDeckData(ply)
        if deckData then
            net.Start("RPG_DeckData")
            net.WriteTable(deckData)
            net.Send(ply)
        end
    end
end)

-- Changement de deck
net.Receive("RPG_SwitchDeck", function(len, ply)
    if not IsValid(ply) then return end
    
    local deckIndex = net.ReadInt(8)
    
    local success = false
    if deckIndex == 0 then
        -- Changer au deck suivant
        local deckData = GetPlayerDeckData(ply)
        if deckData then
            local nextDeck = deckData.current_deck + 1
            if nextDeck > 3 then
                nextDeck = 1
            end
            success = SwitchDeck(ply, nextDeck)
        end
    else
        success = SwitchDeck(ply, deckIndex)
    end
    
    net.Start("RPG_DeckSwitched")
    net.WriteBool(success)
    net.WriteInt(deckIndex)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local deckData = GetPlayerDeckData(ply)
        if deckData then
            net.Start("RPG_DeckData")
            net.WriteTable(deckData)
            net.Send(ply)
        end
    end
end)

-- Utilisation d'une technique
net.Receive("RPG_UseTechnique", function(len, ply)
    if not IsValid(ply) then return end
    
    local bindIndex = net.ReadInt(8)
    
    local success = UseTechnique(ply, bindIndex)
    
    net.Start("RPG_TechniqueUsed")
    net.WriteBool(success)
    net.WriteString("Technique")
    net.WriteInt(bindIndex)
    net.Send(ply)
    
    if success then
        -- Envoyer les données mises à jour
        local deckData = GetPlayerDeckData(ply)
        if deckData then
            net.Start("RPG_DeckData")
            net.WriteTable(deckData)
            net.Send(ply)
        end
    end
end)

-- Renommage d'un deck
net.Receive("RPG_RenameDeck", function(len, ply)
    if not IsValid(ply) then return end
    
    local deckIndex = net.ReadInt(8)
    local newName = net.ReadString()
    
    if not IsValidDeckIndex(deckIndex) then
        ply:ChatPrint("❌ Index de deck invalide !")
        return
    end
    
    if string.len(newName) < 1 or string.len(newName) > 20 then
        ply:ChatPrint("❌ Nom de deck invalide (1-20 caractères) !")
        return
    end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then
        ply:ChatPrint("❌ Aucune donnée de deck trouvée !")
        return
    end
    
    deckData.decks[deckIndex].name = newName
    SavePlayerDeckData(ply)
    
    net.Start("RPG_DeckRenamed")
    net.WriteBool(true)
    net.WriteString(newName)
    net.Send(ply)
    
    ply:ChatPrint("✅ Deck renommé en '" .. newName .. "' !")
end)

-- Commandes admin pour les decks
concommand.Add("deck_give_technique", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local techniqueName = args[2]
    local techniqueType = args[3] or "aura"
    
    if not targetName or not techniqueName then
        if IsValid(ply) then
            ply:ChatPrint("❌ Usage: deck_give_technique <joueur> <technique> [type]")
        else
            print("❌ Usage: deck_give_technique <joueur> <technique> [type]")
        end
        return
    end
    
    local target = nil
    for _, p in pairs(player.GetAll()) do
        if string.lower(p:Nick()) == string.lower(targetName) then
            target = p
            break
        end
    end
    
    if not IsValid(target) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Joueur non trouvé !")
        else
            print("❌ Joueur non trouvé !")
        end
        return
    end
    
    -- Vérifier que la technique existe
    local technique = nil
    if techniqueType == "aura" then
        technique = GetAuraTechnique(techniqueName)
    elseif techniqueType == "magic" then
        technique = GetMagicTechnique(techniqueName)
    end
    
    if not technique then
        if IsValid(ply) then
            ply:ChatPrint("❌ Technique non trouvée !")
        else
            print("❌ Technique non trouvée !")
        end
        return
    end
    
    -- Assigner la technique au premier bind libre du premier deck
    local deckData = GetPlayerDeckData(target)
    if deckData then
        for bindIndex = 1, 5 do
            if not deckData.decks[1].techniques[bindIndex] then
                local success = AssignTechniqueToBind(target, 1, bindIndex, techniqueName, techniqueType)
                if success then
                    if IsValid(ply) then
                        ply:ChatPrint("✅ Technique '" .. techniqueName .. "' donnée à " .. target:Nick())
                    else
                        print("✅ Technique '" .. techniqueName .. "' donnée à " .. target:Nick())
                    end
                    target:ChatPrint("🎴 Technique '" .. techniqueName .. "' ajoutée à votre deck !")
                end
                return
            end
        end
    end
    
    if IsValid(ply) then
        ply:ChatPrint("❌ Aucun bind libre dans le deck !")
    else
        print("❌ Aucun bind libre dans le deck !")
    end
end)

concommand.Add("deck_list_techniques", function(ply, cmd, args)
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
    
    local deckData = GetPlayerDeckData(target)
    if not deckData then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucune donnée de deck pour ce joueur !")
        else
            print("❌ Aucune donnée de deck pour ce joueur !")
        end
        return
    end
    
    local message = "📋 Decks de " .. target:Nick() .. ":\n"
    message = message .. "Deck actuel: " .. deckData.current_deck .. "\n\n"
    
    for deckIndex = 1, 3 do
        local deck = deckData.decks[deckIndex]
        message = message .. "Deck " .. deckIndex .. " (" .. deck.name .. "):\n"
        
        for bindIndex = 1, 5 do
            local technique = deck.techniques[bindIndex]
            local bindName = GetDeckBindName(bindIndex)
            if technique then
                message = message .. "  " .. bindName .. ": " .. technique.name .. " (" .. technique.type .. ")\n"
            else
                message = message .. "  " .. bindName .. ": Vide\n"
            end
        end
        message = message .. "\n"
    end
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

concommand.Add("deck_reset", function(ply, cmd, args)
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
    RPG_DECK_PLAYERS[steamid] = nil
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Données de deck de " .. target:Nick() .. " réinitialisées !")
    else
        print("✅ Données de deck de " .. target:Nick() .. " réinitialisées !")
    end
    
    target:ChatPrint("🎴 Vos données de deck ont été réinitialisées !")
end)

-- Commande pour ouvrir le menu de deck
concommand.Add("deck_menu", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    -- Vérifier que c'est un chevalier ou un mage
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or (character.class ~= "chevalier" and character.class ~= "mage") then
        ply:ChatPrint("❌ Seuls les chevaliers et mages peuvent accéder au menu de deck !")
        return
    end
    
    -- Envoyer les données de deck
    local deckData = GetPlayerDeckData(ply)
    if deckData then
        net.Start("RPG_DeckData")
        net.WriteTable(deckData)
        net.Send(ply)
    end
end)

print("[RPG Deck Network] Système de networking de deck chargé !")
