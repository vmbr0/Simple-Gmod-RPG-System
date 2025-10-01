-- Système de Restrictions d'Aura
-- Gestion des restrictions pour les spécialisations multiples

-- Fonction pour vérifier si un joueur peut choisir une deuxième voie
function CanChooseSecondPath(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        return false
    end
    
    local currentLevel = character.level or 1
    return currentLevel >= 90
end

-- Fonction pour vérifier si un joueur peut apprendre une technique d'une voie
function CanLearnPathTechnique(ply, pathName)
    if not IsValid(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Vérifier la première voie
    if auraData.selected_path == pathName then
        return true
    end
    
    -- Vérifier la deuxième voie
    if auraData.second_path == pathName then
        return true
    end
    
    return false
end

-- Fonction pour vérifier les restrictions de niveau pour la deuxième voie
function CheckSecondPathRestrictions(ply, pathName)
    if not IsValid(ply) then return false, "Joueur invalide" end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        return false, "Seuls les chevaliers peuvent utiliser l'Aura"
    end
    
    local currentLevel = character.level or 1
    
    -- Vérifier le niveau minimum
    if currentLevel < 90 then
        return false, "Niveau 90 requis pour une deuxième voie"
    end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then
        return false, "Aucune donnée d'Aura trouvée"
    end
    
    -- Vérifier qu'une première voie est sélectionnée
    if not auraData.selected_path then
        return false, "Vous devez d'abord choisir une première voie"
    end
    
    -- Vérifier que ce n'est pas la même voie
    if auraData.selected_path == pathName then
        return false, "Vous ne pouvez pas choisir la même voie deux fois"
    end
    
    -- Vérifier qu'une deuxième voie n'est pas déjà sélectionnée
    if auraData.second_path then
        return false, "Vous avez déjà une deuxième voie sélectionnée"
    end
    
    return true, "OK"
end

-- Fonction pour vérifier les restrictions de sceau pour la deuxième voie
function CheckSecondPathSealRestrictions(ply, pathName, sealLevel)
    if not IsValid(ply) then return false, "Joueur invalide" end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then
        return false, "Aucune donnée d'Aura trouvée"
    end
    
    -- Vérifier que la voie est accessible
    if not CanLearnPathTechnique(ply, pathName) then
        return false, "Vous ne maîtrisez pas cette voie"
    end
    
    -- Vérifier les restrictions de sceau pour la deuxième voie
    if auraData.second_path == pathName then
        -- La deuxième voie est limitée au 4ème sceau maximum
        if sealLevel > 4 then
            return false, "La deuxième voie est limitée au 4ème sceau maximum"
        end
    end
    
    return true, "OK"
end

-- Fonction pour sélectionner une deuxième voie
function SelectSecondAuraPath(ply, pathName)
    if not IsValid(ply) then return false end
    
    local canSelect, reason = CheckSecondPathRestrictions(ply, pathName)
    if not canSelect then
        ply:ChatPrint("❌ " .. reason)
        return false
    end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Sélectionner la deuxième voie
    auraData.second_path = pathName
    
    -- Sauvegarder
    SavePlayerAuraData(ply)
    
    local pathInfo = GetAuraPathInfo(pathName)
    if pathInfo then
        ply:ChatPrint("🛡️ Deuxième voie d'Aura '" .. pathInfo.name .. "' sélectionnée !")
        ply:ChatPrint("💡 Cette voie est limitée au 4ème sceau maximum.")
    end
    
    return true
end

-- Fonction pour apprendre une technique de deuxième voie
function LearnSecondPathTechnique(ply, pathName, techniqueName, sealLevel)
    if not IsValid(ply) then return false end
    
    local canLearn, reason = CheckSecondPathSealRestrictions(ply, pathName, sealLevel)
    if not canLearn then
        ply:ChatPrint("❌ " .. reason)
        return false
    end
    
    -- Utiliser la fonction d'apprentissage normale
    return LearnAuraTechnique(ply, pathName, techniqueName, sealLevel)
end

-- Fonction pour obtenir les informations sur les restrictions
function GetAuraRestrictionsInfo(ply)
    if not IsValid(ply) then return {} end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        return { error = "Seuls les chevaliers peuvent utiliser l'Aura" }
    end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then
        return { error = "Aucune donnée d'Aura trouvée" }
    end
    
    local currentLevel = character.level or 1
    local canChooseSecond = CanChooseSecondPath(ply)
    
    local info = {
        current_level = currentLevel,
        can_choose_second = canChooseSecond,
        first_path = auraData.selected_path,
        second_path = auraData.second_path,
        current_seal = auraData.current_seal,
        aura_points = auraData.aura_points
    }
    
    if canChooseSecond then
        info.second_path_available = true
        info.second_path_max_seal = 4
    else
        info.level_required = 90
    end
    
    return info
end

-- Hook pour vérifier les restrictions lors de l'apprentissage
hook.Add("Aura_LearnTechnique", "Aura_CheckRestrictions", function(ply, pathName, techniqueName, sealLevel)
    if not IsValid(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Vérifier si c'est une technique de deuxième voie
    if auraData.second_path == pathName then
        local canLearn, reason = CheckSecondPathSealRestrictions(ply, pathName, sealLevel)
        if not canLearn then
            ply:ChatPrint("❌ " .. reason)
            return false
        end
    end
    
    return true
end)

-- Commandes admin pour gérer les restrictions
concommand.Add("aura_force_second_path", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local pathName = args[2]
    
    if not targetName or not pathName then
        if IsValid(ply) then
            ply:ChatPrint("❌ Usage: aura_force_second_path <joueur> <voie>")
        else
            print("❌ Usage: aura_force_second_path <joueur> <voie>")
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
    
    if not IsValidAuraPath(pathName) then
        if IsValid(ply) then
            ply:ChatPrint("❌ Voie d'Aura invalide !")
        else
            print("❌ Voie d'Aura invalide !")
        end
        return
    end
    
    local success = SelectSecondAuraPath(target, pathName)
    
    if success then
        if IsValid(ply) then
            ply:ChatPrint("✅ Deuxième voie '" .. pathName .. "' forcée pour " .. target:Nick())
        else
            print("✅ Deuxième voie '" .. pathName .. "' forcée pour " .. target:Nick())
        end
    end
end)

concommand.Add("aura_check_restrictions", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    local info = GetAuraRestrictionsInfo(ply)
    
    if info.error then
        ply:ChatPrint("❌ " .. info.error)
        return
    end
    
    ply:ChatPrint("📋 Informations sur les restrictions d'Aura:")
    ply:ChatPrint("  Niveau actuel: " .. info.current_level)
    ply:ChatPrint("  Première voie: " .. (info.first_path or "Aucune"))
    ply:ChatPrint("  Deuxième voie: " .. (info.second_path or "Aucune"))
    ply:ChatPrint("  Sceau actuel: " .. info.current_seal)
    ply:ChatPrint("  Points d'Aura: " .. info.aura_points)
    
    if info.can_choose_second then
        ply:ChatPrint("  ✅ Vous pouvez choisir une deuxième voie")
        if info.second_path then
            ply:ChatPrint("  ⚠️ Deuxième voie limitée au sceau " .. info.second_path_max_seal)
        end
    else
        ply:ChatPrint("  ❌ Niveau " .. info.level_required .. " requis pour une deuxième voie")
    end
end)

-- Commande pour choisir une deuxième voie
concommand.Add("aura_choose_second_path", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    local pathName = args[1]
    
    if not pathName then
        ply:ChatPrint("❌ Usage: aura_choose_second_path <voie>")
        ply:ChatPrint("💡 Voies disponibles: bastion, destructeur, celere")
        return
    end
    
    local success = SelectSecondAuraPath(ply, pathName)
    
    if not success then
        ply:ChatPrint("❌ Impossible de sélectionner cette voie !")
    end
end)

print("[RPG Aura Restrictions] Système de restrictions d'Aura chargé !")
