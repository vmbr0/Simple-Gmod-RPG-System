-- Restrictions de Classe pour les Voleurs
-- Gestion des restrictions d'accès aux systèmes

-- Fonction pour vérifier l'accès aux systèmes pour les voleurs
function CheckRogueSystemAccess(ply, systemName)
    if not IsValid(ply) then return false, "Joueur invalide" end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false, "Seuls les voleurs peuvent accéder à ce système"
    end
    
    -- Vérifications spécifiques selon le système
    if systemName == "magic" then
        return false, "Les voleurs ne peuvent pas utiliser la magie"
    elseif systemName == "aura" then
        return false, "Les voleurs ne peuvent pas utiliser l'Aura"
    elseif systemName == "rogue" then
        return true, "OK"
    elseif systemName == "deck" then
        return true, "OK"
    end
    
    return false, "Système non reconnu"
end

-- Fonction pour vérifier l'accès au menu de voleur
function CheckRogueMenuAccess(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    return true
end

-- Fonction pour vérifier l'accès au système de deck pour les voleurs
function CheckRogueDeckAccess(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    -- Vérifier qu'un courant est sélectionné
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData or not rogueData.selected_current then
        return false
    end
    
    return true
end

-- Hook pour vérifier l'accès au menu de voleur
hook.Add("PlayerBindPress", "Rogue_CheckMenuAccess", function(ply, bind, pressed)
    if not pressed then return end
    
    -- Vérifier si c'est la touche pour ouvrir le menu de voleur
    if bind == "+reload" then -- F3 par défaut
        if ply == LocalPlayer() then
            if not CheckRogueMenuAccess(ply) then
                timer.Simple(0.1, function()
                    ply:ChatPrint("❌ Seuls les voleurs peuvent accéder au menu de Flux d'Ombre !")
                end)
                return true -- Empêcher l'ouverture
            end
        end
    end
end)

-- Hook pour vérifier l'accès au système de deck
hook.Add("PlayerBindPress", "Rogue_CheckDeckAccess", function(ply, bind, pressed)
    if not pressed then return end
    
    -- Vérifier si c'est la touche pour ouvrir le menu de deck
    if bind == "+use" then -- F2 par défaut
        if ply == LocalPlayer() then
            local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
            if character and character.class == "voleur" then
                if not CheckRogueDeckAccess(ply) then
                    timer.Simple(0.1, function()
                        ply:ChatPrint("❌ Vous devez d'abord choisir un courant de voleur !")
                    end)
                    return true -- Empêcher l'ouverture
                end
            end
        end
    end
end)

-- Hook pour empêcher l'accès aux autres systèmes
hook.Add("PlayerBindPress", "Rogue_BlockOtherSystems", function(ply, bind, pressed)
    if not pressed then return end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return
    end
    
    -- Empêcher l'accès au menu de magie (M)
    if bind == "+showscores" then -- M par défaut
        if ply == LocalPlayer() then
            timer.Simple(0.1, function()
                ply:ChatPrint("❌ Les voleurs ne peuvent pas utiliser la magie !")
            end)
            return true
        end
    end
    
    -- Empêcher l'accès au menu d'Aura (F1)
    if bind == "+showscores" then -- F1 par défaut
        if ply == LocalPlayer() then
            timer.Simple(0.1, function()
                ply:ChatPrint("❌ Les voleurs ne peuvent pas utiliser l'Aura !")
            end)
            return true
        end
    end
end)

-- Hook pour empêcher l'utilisation du bâton magique
hook.Add("PlayerCanPickupWeapon", "Rogue_BlockMagicStaff", function(ply, weapon)
    if not IsValid(ply) or not IsValid(weapon) then return end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return
    end
    
    -- Empêcher l'utilisation du bâton magique
    if weapon:GetClass() == "weapon_magic_staff" then
        ply:ChatPrint("❌ Les voleurs ne peuvent pas utiliser le bâton magique !")
        return false
    end
end)

-- Hook pour empêcher l'apprentissage de techniques d'autres classes
hook.Add("RPG_LearnTechnique", "Rogue_BlockOtherTechniques", function(ply, techniqueType)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return true
    end
    
    -- Empêcher l'apprentissage de techniques de magie ou d'Aura
    if techniqueType == "magic" or techniqueType == "aura" then
        ply:ChatPrint("❌ Les voleurs ne peuvent pas apprendre de techniques de " .. techniqueType .. " !")
        return false
    end
    
    return true
end)

-- Commande pour vérifier les restrictions de voleur
concommand.Add("rogue_check_restrictions", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then
        ply:ChatPrint("❌ Aucun personnage trouvé !")
        return
    end
    
    ply:ChatPrint("📋 Restrictions pour " .. character.class .. ":")
    
    if character.class == "voleur" then
        ply:ChatPrint("  ✅ Accès au Flux d'Ombre")
        ply:ChatPrint("  ✅ Accès au système de deck")
        ply:ChatPrint("  ❌ Pas d'accès à la magie")
        ply:ChatPrint("  ❌ Pas d'accès à l'Aura")
        ply:ChatPrint("  ❌ Pas d'accès au bâton magique")
        
        local rogueData = GetPlayerRogueData(ply)
        if rogueData then
            ply:ChatPrint("  📊 Courant: " .. (rogueData.selected_current or "Aucun"))
            ply:ChatPrint("  📊 Étape: " .. rogueData.current_step)
            ply:ChatPrint("  📊 Flux: " .. rogueData.shadow_flux)
        end
    else
        ply:ChatPrint("  ❌ Pas d'accès au Flux d'Ombre")
        ply:ChatPrint("  ❌ Pas d'accès aux techniques de voleur")
    end
end)

-- Commande pour forcer l'accès (admin uniquement)
concommand.Add("rogue_force_access", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local targetName = args[1]
    local systemName = args[2]
    
    if not targetName or not systemName then
        if IsValid(ply) then
            ply:ChatPrint("❌ Usage: rogue_force_access <joueur> <système>")
        else
            print("❌ Usage: rogue_force_access <joueur> <système>")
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
    
    local character = GetPlayerCharacter(target, target.RPG_CurrentCharacterSlot)
    if not character then
        if IsValid(ply) then
            ply:ChatPrint("❌ Aucun personnage trouvé pour ce joueur !")
        else
            print("❌ Aucun personnage trouvé pour ce joueur !")
        end
        return
    end
    
    if character.class ~= "voleur" then
        if IsValid(ply) then
            ply:ChatPrint("❌ Ce joueur n'est pas un voleur !")
        else
            print("❌ Ce joueur n'est pas un voleur !")
        end
        return
    end
    
    -- Forcer l'accès selon le système
    if systemName == "magic" then
        -- Donner temporairement accès à la magie
        target.RogueForceMagicAccess = true
        target:ChatPrint("🔓 Accès temporaire à la magie accordé !")
    elseif systemName == "aura" then
        -- Donner temporairement accès à l'Aura
        target.RogueForceAuraAccess = true
        target:ChatPrint("🔓 Accès temporaire à l'Aura accordé !")
    end
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Accès forcé pour " .. target:Nick() .. " au système " .. systemName)
    else
        print("✅ Accès forcé pour " .. target:Nick() .. " au système " .. systemName)
    end
end)

-- Hook pour vérifier les accès forcés
hook.Add("RPG_CheckSystemAccess", "Rogue_ForceAccess", function(ply, systemName)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    -- Vérifier les accès forcés
    if systemName == "magic" and ply.RogueForceMagicAccess then
        return true
    elseif systemName == "aura" and ply.RogueForceAuraAccess then
        return true
    end
    
    return false
end)

-- Fonction pour les autres addons pour vérifier les restrictions
function RPG_CheckRogueRestrictions(ply, systemName)
    return CheckRogueSystemAccess(ply, systemName)
end

-- Fonction pour vérifier l'accès au menu de voleur
function RPG_CheckRogueMenuAccess(ply)
    return CheckRogueMenuAccess(ply)
end

-- Fonction pour vérifier l'accès au deck pour les voleurs
function RPG_CheckRogueDeckAccess(ply)
    return CheckRogueDeckAccess(ply)
end

print("[RPG Rogue Restrictions] Système de restrictions de voleur chargé !")
