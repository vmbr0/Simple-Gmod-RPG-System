-- Intégration Voleur/Deck
-- Intégration entre le système de voleur et le système de deck

-- Fonction pour vérifier l'accès au système de deck pour les voleurs
function CanRogueUseDeck(ply)
    if not IsValid(ply) then return false end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    return true
end

-- Fonction pour obtenir les techniques de voleur disponibles pour le deck
function GetRogueAvailableTechniques(ply)
    if not IsValid(ply) or not CanRogueUseDeck(ply) then return {} end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return {} end
    
    local available = {}
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return {} end
    
    -- Techniques du Courant de l'Ombre
    if rogueData.selected_current == "ombre" or rogueData.second_current == "ombre" then
        for step = 1, rogueData.current_step do
            local techniques = RPG_ROGUE_SYSTEM.OMBRE_TECHNIQUES[step]
            if techniques then
                for name, technique in pairs(techniques) do
                    if CanRogueUseTechnique(ply, name, "ombre") then
                        available[name] = technique
                    end
                end
            end
        end
    end
    
    -- Techniques du Courant du Faucon
    if rogueData.selected_current == "faucon" or rogueData.second_current == "faucon" then
        for step = 1, rogueData.current_step do
            local techniques = RPG_ROGUE_SYSTEM.FAUCON_TECHNIQUES[step]
            if techniques then
                for name, technique in pairs(techniques) do
                    if CanRogueUseTechnique(ply, name, "faucon") then
                        available[name] = technique
                    end
                end
            end
        end
    end
    
    -- Techniques du Courant de l'Éclair
    if rogueData.selected_current == "eclair" or rogueData.second_current == "eclair" then
        for step = 1, rogueData.current_step do
            local techniques = RPG_ROGUE_SYSTEM.ECLAIR_TECHNIQUES[step]
            if techniques then
                for name, technique in pairs(techniques) do
                    if CanRogueUseTechnique(ply, name, "eclair") then
                        available[name] = technique
                    end
                end
            end
        end
    end
    
    return available
end

-- Fonction pour vérifier si un voleur peut utiliser une technique
function CanRogueUseTechnique(ply, techniqueName, currentName)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return false end
    
    -- Vérifier que la technique est apprise
    if not rogueData.learned_techniques[currentName] or not rogueData.learned_techniques[currentName][techniqueName] then
        return false
    end
    
    return true
end

-- Fonction pour exécuter une technique de voleur via le deck
function ExecuteRogueTechnique(ply, techniqueName, currentName)
    if not IsValid(ply) then return false end
    
    if not CanRogueUseTechnique(ply, techniqueName, currentName) then
        ply:ChatPrint("❌ Vous ne pouvez pas utiliser cette technique !")
        return false
    end
    
    local technique = nil
    if currentName == "ombre" then
        for step = 1, 7 do
            local techniques = RPG_ROGUE_SYSTEM.OMBRE_TECHNIQUES[step]
            if techniques and techniques[techniqueName] then
                technique = techniques[techniqueName]
                break
            end
        end
    elseif currentName == "faucon" then
        for step = 1, 7 do
            local techniques = RPG_ROGUE_SYSTEM.FAUCON_TECHNIQUES[step]
            if techniques and techniques[techniqueName] then
                technique = techniques[techniqueName]
                break
            end
        end
    elseif currentName == "eclair" then
        for step = 1, 7 do
            local techniques = RPG_ROGUE_SYSTEM.ECLAIR_TECHNIQUES[step]
            if techniques and techniques[techniqueName] then
                technique = techniques[techniqueName]
                break
            end
        end
    end
    
    if not technique then
        ply:ChatPrint("❌ Technique non trouvée !")
        return false
    end
    
    -- Vérifier l'éther (mana pour les voleurs)
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return false end
    
    -- Les voleurs utilisent le mana comme éther
    if character.mana < technique.ether_cost then
        ply:ChatPrint("❌ Éther insuffisant ! (" .. character.mana .. "/" .. technique.ether_cost .. ")")
        return false
    end
    
    -- Consommer l'éther (mana)
    character.mana = character.mana - technique.ether_cost
    
    -- Sauvegarder
    local characters = GetPlayerCharacters(ply)
    SavePlayerCharacters(ply, characters)
    
    -- Exécuter la technique
    ExecuteRogueTechniqueEffect(ply, technique, currentName)
    
    ply:ChatPrint("✨ " .. technique.name .. " exécutée !")
    
    return true
end

-- Fonction pour exécuter les effets d'une technique de voleur
function ExecuteRogueTechniqueEffect(ply, technique, currentName)
    if not IsValid(ply) or not technique then return end
    
    -- Effet visuel
    local effectdata = EffectData()
    effectdata:SetOrigin(ply:GetPos())
    effectdata:SetMagnitude(1)
    effectdata:SetScale(1)
    util.Effect("MuzzleFlash", effectdata)
    
    -- Son
    ply:EmitSound("ambient/energy/spark" .. math.random(1, 6) .. ".wav")
    
    -- Appliquer l'effet selon le type
    if technique.effect == "shadow_blend" or technique.effect == "fleet_invisibility" or technique.effect == "perfect_invisibility" then
        ply.RogueInvisibility = true
        timer.Simple(technique.duration, function()
            if IsValid(ply) then
                ply.RogueInvisibility = nil
            end
        end)
    elseif technique.effect == "quick_dash" or technique.effect == "double_dash" or technique.effect == "multiple_dash" then
        -- Dash vers l'avant
        local forward = ply:GetForward()
        local dashDistance = 200
        local newPos = ply:GetPos() + (forward * dashDistance)
        ply:SetPos(newPos)
    elseif technique.effect == "immediate_detection" or technique.effect == "enhanced_detection" or technique.effect == "ultimate_perception" then
        -- Détection des ennemis proches
        local enemies = ents.FindInSphere(ply:GetPos(), 300)
        for _, ent in pairs(enemies) do
            if IsValid(ent) and ent:IsPlayer() and ent ~= ply then
                -- Marquer l'ennemi (effet visuel)
                ent.RogueDetected = true
                timer.Simple(technique.duration, function()
                    if IsValid(ent) then
                        ent.RogueDetected = nil
                    end
                end)
            end
        end
    elseif technique.effect == "extended_sprint" or technique.effect == "supreme_mobility" then
        -- Bonus de vitesse
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.5)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.3)
        timer.Simple(technique.duration, function()
            if IsValid(ply) then
                local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
                if character then
                    ply:SetWalkSpeed(character.walk_speed or 200)
                    ply:SetRunSpeed(character.run_speed or 400)
                end
            end
        end)
    end
    
    -- Hook pour les autres effets
    hook.Run("RogueTechniqueExecuted", ply, technique, currentName)
end

-- Hook pour intégrer les voleurs avec le système de deck
hook.Add("Deck_GetAvailableTechniques", "Rogue_DeckIntegration", function(ply)
    if not IsValid(ply) then return {} end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return {}
    end
    
    return GetRogueAvailableTechniques(ply)
end)

-- Hook pour exécuter les techniques de voleur via le deck
hook.Add("Deck_ExecuteTechnique", "Rogue_DeckExecution", function(ply, techniqueName, techniqueType)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        return false
    end
    
    -- Déterminer le courant basé sur le nom de la technique
    local currentName = nil
    local rogueData = GetPlayerRogueData(ply)
    if rogueData then
        for current, techniques in pairs(rogueData.learned_techniques) do
            if techniques[techniqueName] then
                currentName = current
                break
            end
        end
    end
    
    if not currentName then
        return false
    end
    
    return ExecuteRogueTechnique(ply, techniqueName, currentName)
end)

-- Hook pour synchroniser les voleurs avec le système de deck
hook.Add("RPG_LevelUp", "Rogue_DeckLevelUp", function(ply, newLevel)
    if not IsValid(ply) then return end
    
    timer.Simple(1, function()
        if IsValid(ply) and CanRogueUseDeck(ply) then
            local availableTechniques = GetRogueAvailableTechniques(ply)
            local count = 0
            for _ in pairs(availableTechniques) do count = count + 1 end
            
            if count > 0 then
                ply:ChatPrint("🎴 " .. count .. " nouvelles techniques de voleur disponibles pour vos decks !")
            end
        end
    end)
end)

-- Commande pour vérifier l'accès au deck pour les voleurs
concommand.Add("rogue_deck_check", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanRogueUseDeck(ply) then
        ply:ChatPrint("✅ Vous avez accès au système de deck en tant que voleur !")
        
        local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
        if character then
            ply:ChatPrint("🎭 Classe: " .. character.class)
            ply:ChatPrint("📊 Niveau: " .. character.level)
            
            local availableTechniques = GetRogueAvailableTechniques(ply)
            local count = 0
            for _ in pairs(availableTechniques) do count = count + 1 end
            ply:ChatPrint("🎴 Techniques disponibles: " .. count)
        end
    else
        ply:ChatPrint("❌ Vous n'avez pas accès au système de deck !")
        ply:ChatPrint("💡 Seuls les voleurs peuvent utiliser les decks.")
    end
end)

-- Fonction pour les autres addons pour vérifier l'accès au deck pour les voleurs
function RPG_CheckRogueDeckAccess(ply)
    return CanRogueUseDeck(ply)
end

-- Fonction pour obtenir les techniques de voleur disponibles
function RPG_GetRogueAvailableTechniques(ply)
    return GetRogueAvailableTechniques(ply)
end

print("[RPG Rogue Deck Integration] Intégration voleur/deck chargée !")
