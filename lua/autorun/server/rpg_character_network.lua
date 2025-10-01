-- Networking pour le Système de Personnages
-- Gestion de la communication client-serveur

-- Déclaration des messages réseau
util.AddNetworkString("RPG_RequestCharacterData")
util.AddNetworkString("RPG_CharacterData")
util.AddNetworkString("RPG_CreateCharacter")
util.AddNetworkString("RPG_CharacterCreated")
util.AddNetworkString("RPG_LoadCharacter")
util.AddNetworkString("RPG_DeleteCharacter")
util.AddNetworkString("RPG_CharacterLoaded")
util.AddNetworkString("RPG_OpenCharacterMenu")

-- Demande des données de personnage
net.Receive("RPG_RequestCharacterData", function(len, ply)
    if not IsValid(ply) then return end
    
    local characters = GetPlayerCharacters(ply)
    
    net.Start("RPG_CharacterData")
    net.WriteTable(characters)
    net.Send(ply)
end)

-- Création d'un personnage
net.Receive("RPG_CreateCharacter", function(len, ply)
    if not IsValid(ply) then return end
    
    local slot = net.ReadInt(8)
    local characterData = net.ReadTable()
    
    -- Validation des données
    if not characterData.name or characterData.name == "" then
        net.Start("RPG_CharacterCreated")
        net.WriteBool(false)
        net.Send(ply)
        return
    end
    
    if not IsValidClass(characterData.class) then
        characterData.class = "chevalier"
    end
    
    if not IsValidRace(characterData.race) then
        characterData.race = "humain"
    end
    
    -- Créer le personnage
    local success = CreatePlayerCharacter(ply, slot, characterData)
    
    net.Start("RPG_CharacterCreated")
    net.WriteBool(success)
    net.Send(ply)
    
    if success then
        ply:ChatPrint("🎭 Personnage '" .. characterData.name .. "' créé avec succès !")
        
        -- Log
        local classInfo = GetClassInfo(characterData.class)
        local className = classInfo and classInfo.name or characterData.class
        print("[RPG Characters] " .. ply:Nick() .. " a créé le personnage '" .. characterData.name .. "' (" .. className .. ") dans le slot " .. slot)
    end
end)

-- Chargement d'un personnage
net.Receive("RPG_LoadCharacter", function(len, ply)
    if not IsValid(ply) then return end
    
    local slot = net.ReadInt(8)
    local success = LoadPlayerCharacter(ply, slot)
    
    if success then
        local character = GetPlayerCharacter(ply, slot)
        if character then
            ply:ChatPrint("🎭 Bienvenue, " .. character.name .. " !")
            
            -- Log
            print("[RPG Characters] " .. ply:Nick() .. " a chargé le personnage '" .. character.name .. "' (slot " .. slot .. ")")
            
            -- Hook pour autres systèmes
            hook.Run("RPG_CharacterLoaded", ply, character, slot)
        end
    else
        ply:ChatPrint("❌ Impossible de charger ce personnage !")
    end
end)

-- Suppression d'un personnage
net.Receive("RPG_DeleteCharacter", function(len, ply)
    if not IsValid(ply) then return end
    
    local slot = net.ReadInt(8)
    local character = GetPlayerCharacter(ply, slot)
    
    if character and character.name ~= "" then
        local characterName = character.name
        local success = DeletePlayerCharacter(ply, slot)
        
        if success then
            ply:ChatPrint("🗑️ Personnage '" .. characterName .. "' supprimé !")
            
            -- Log
            print("[RPG Characters] " .. ply:Nick() .. " a supprimé le personnage '" .. characterName .. "' (slot " .. slot .. ")")
        end
    end
end)

-- Commandes admin
concommand.Add("rpg_list_characters", function(ply, cmd, args)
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
    
    local characters = GetPlayerCharacters(target)
    local message = "📋 Personnages de " .. target:Nick() .. ":\n"
    
    for slot = 1, 3 do
        local character = characters[slot]
        if character and character.name ~= "" then
            local classInfo = GetClassInfo(character.class)
            local className = classInfo and classInfo.name or character.class
            message = message .. "  Slot " .. slot .. ": " .. character.name .. " (" .. className .. " niveau " .. character.level .. ")\n"
        else
            message = message .. "  Slot " .. slot .. ": Vide\n"
        end
    end
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

concommand.Add("rpg_delete_character", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local slotStr = args[2]
    
    if not targetName or not slotStr then
        if IsValid(ply) then
            ply:ChatPrint("❌ Usage: rpg_delete_character <joueur> <slot>")
        else
            print("❌ Usage: rpg_delete_character <joueur> <slot>")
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
    
    local slot = tonumber(slotStr)
    if not slot or slot < 1 or slot > 3 then
        if IsValid(ply) then
            ply:ChatPrint("❌ Slot invalide (1-3) !")
        else
            print("❌ Slot invalide (1-3) !")
        end
        return
    end
    
    local character = GetPlayerCharacter(target, slot)
    if not character or character.name == "" then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucun personnage dans ce slot !")
        else
            print("❌ Aucun personnage dans ce slot !")
        end
        return
    end
    
    local characterName = character.name
    local success = DeletePlayerCharacter(target, slot)
    
    if success then
        if IsValid(ply) then
            ply:ChatPrint("✅ Personnage '" .. characterName .. "' supprimé !")
        else
            print("✅ Personnage '" .. characterName .. "' supprimé !")
        end
        target:ChatPrint("🗑️ Votre personnage '" .. characterName .. "' a été supprimé par un administrateur !")
    end
end)

-- Hook pour sauvegarder périodiquement
timer.Create("RPG_AutoSaveCharacters", 300, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) and ply.RPG_CurrentCharacterSlot then
            SaveCurrentCharacter(ply)
        end
    end
end)

print("[RPG Character Network] Système de networking des personnages chargé !")

-- Ouvrir le menu de personnage à la première connexion
hook.Add("PlayerInitialSpawn", "RPG_OpenCharacterMenuOnJoin", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) then
            net.Start("RPG_OpenCharacterMenu")
            net.Send(ply)
        end
    end)
end)
