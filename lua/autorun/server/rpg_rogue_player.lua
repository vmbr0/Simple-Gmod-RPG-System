-- Gestion des Joueurs - Système de Voleur
-- Gestion des données de voleur et Flux d'Ombre

RPG_ROGUE_PLAYERS = {}

-- Structure des données de voleur d'un joueur
local function CreateEmptyRogueData()
    return {
        selected_current = nil,           -- Courant choisi (ombre, faucon, eclair)
        second_current = nil,             -- Deuxième courant (niveau 90+)
        current_step = 1,                 -- Étape actuelle du Flux d'Ombre
        shadow_flux = 0,                  -- Points de Flux d'Ombre disponibles
        learned_techniques = {            -- Techniques apprises
            ombre = {},                   -- Techniques Ombre
            faucon = {},                  -- Techniques Faucon
            eclair = {}                   -- Techniques Éclair
        },
        active_shadow_flux = false,       -- Flux d'Ombre activé
        shadow_intensity = 0,             -- Intensité du Flux d'Ombre (0-100)
        last_flux_update = CurTime(),     -- Dernière mise à jour
        shadow_effects = {}               -- Effets actifs
    }
end

-- Obtenir les données de voleur d'un joueur
function GetPlayerRogueData(ply)
    if not IsValid(ply) then return nil end
    
    local steamid = ply:SteamID()
    if not RPG_ROGUE_PLAYERS[steamid] then
        RPG_ROGUE_PLAYERS[steamid] = CreateEmptyRogueData()
    end
    
    return RPG_ROGUE_PLAYERS[steamid]
end

-- Sauvegarder les données de voleur d'un joueur
function SavePlayerRogueData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return false end
    
    -- Sauvegarder dans les données du personnage
    character.rogue_data = table.Copy(rogueData)
    
    -- Sauvegarder le personnage
    local characters = GetPlayerCharacters(ply)
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Charger les données de voleur d'un joueur
function LoadPlayerRogueData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    -- Vérifier que c'est un voleur
    if character.class ~= "voleur" then return false end
    
    local steamid = ply:SteamID()
    
    if character.rogue_data then
        -- Charger les données existantes
        RPG_ROGUE_PLAYERS[steamid] = table.Copy(character.rogue_data)
    else
        -- Créer de nouvelles données
        RPG_ROGUE_PLAYERS[steamid] = CreateEmptyRogueData()
    end
    
    -- Calculer l'étape actuelle basée sur le niveau
    local currentLevel = character.level or 1
    local currentStep = 1
    
    for step = 7, 1, -1 do
        local stepInfo = GetRogueShadowStepInfo(step)
        if stepInfo and currentLevel >= stepInfo.level then
            currentStep = step
            break
        end
    end
    
    RPG_ROGUE_PLAYERS[steamid].current_step = currentStep
    
    -- Calculer les points de Flux d'Ombre disponibles
    local shadowFlux = 0
    for step = 1, currentStep do
        shadowFlux = shadowFlux + 2 -- 2 points par étape
    end
    
    -- Soustraire les points utilisés
    local usedPoints = 0
    local rogueData = RPG_ROGUE_PLAYERS[steamid]
    
    for current, techniques in pairs(rogueData.learned_techniques) do
        for _, technique in pairs(techniques) do
            if technique then usedPoints = usedPoints + 1 end
        end
    end
    
    rogueData.shadow_flux = math.max(0, shadowFlux - usedPoints)
    
    ply:ChatPrint("🌌 Données de Flux d'Ombre chargées ! Étape " .. currentStep .. " débloquée.")
    
    return true
end

-- Choisir un courant de voleur
function SelectRogueCurrent(ply, currentName)
    if not IsValid(ply) then return false end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return false end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        ply:ChatPrint("❌ Seuls les voleurs peuvent utiliser le Flux d'Ombre !")
        return false
    end
    
    -- Vérifier que le courant est valide
    if not IsValidRogueCurrent(currentName) then
        ply:ChatPrint("❌ Courant de voleur invalide !")
        return false
    end
    
    -- Vérifier si le joueur a déjà un courant
    if rogueData.selected_current and rogueData.selected_current ~= currentName then
        ply:ChatPrint("❌ Vous avez déjà choisi le courant " .. rogueData.selected_current .. " !")
        return false
    end
    
    -- Vérifier le niveau pour le deuxième courant
    local currentLevel = character.level or 1
    if rogueData.second_current and currentLevel < 90 then
        ply:ChatPrint("❌ Niveau 90 requis pour un deuxième courant !")
        return false
    end
    
    -- Assigner le courant
    if not rogueData.selected_current then
        rogueData.selected_current = currentName
        ply:ChatPrint("🌌 Courant de voleur '" .. currentName .. "' sélectionné !")
    else
        rogueData.second_current = currentName
        ply:ChatPrint("🌌 Deuxième courant de voleur '" .. currentName .. "' sélectionné !")
    end
    
    SavePlayerRogueData(ply)
    return true
end

-- Apprendre une technique de voleur
function LearnRogueTechnique(ply, currentName, techniqueName, stepLevel)
    if not IsValid(ply) then return false end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return false end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        ply:ChatPrint("❌ Seuls les voleurs peuvent apprendre des techniques de voleur !")
        return false
    end
    
    -- Vérifier les points de Flux d'Ombre
    if rogueData.shadow_flux <= 0 then
        ply:ChatPrint("❌ Points de Flux d'Ombre insuffisants !")
        return false
    end
    
    -- Vérifier l'étape requise
    if stepLevel > rogueData.current_step then
        ply:ChatPrint("❌ Étape " .. stepLevel .. " requise !")
        return false
    end
    
    -- Obtenir les informations de la technique
    local technique = GetRogueTechnique(currentName, stepLevel, techniqueName)
    if not technique then
        ply:ChatPrint("❌ Technique non trouvée !")
        return false
    end
    
    -- Vérifier si déjà apprise
    if rogueData.learned_techniques[currentName] and rogueData.learned_techniques[currentName][techniqueName] then
        ply:ChatPrint("❌ Technique déjà apprise !")
        return false
    end
    
    -- Vérifier le courant pour les techniques spécialisées
    if currentName ~= "common" then
        if currentName ~= rogueData.selected_current and currentName ~= rogueData.second_current then
            ply:ChatPrint("❌ Vous devez maîtriser le courant " .. currentName .. " !")
            return false
        end
    end
    
    -- Apprendre la technique
    if not rogueData.learned_techniques[currentName] then
        rogueData.learned_techniques[currentName] = {}
    end
    
    rogueData.learned_techniques[currentName][techniqueName] = true
    rogueData.shadow_flux = rogueData.shadow_flux - 1
    
    ply:ChatPrint("✅ Technique '" .. technique.name .. "' apprise !")
    SavePlayerRogueData(ply)
    
    return true
end

-- Activer/Désactiver le Flux d'Ombre
function ToggleShadowFlux(ply)
    if not IsValid(ply) then return false end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return false end
    
    -- Vérifier que c'est un voleur
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "voleur" then
        ply:ChatPrint("❌ Seuls les voleurs peuvent activer le Flux d'Ombre !")
        return false
    end
    
    -- Vérifier qu'un courant est sélectionné
    if not rogueData.selected_current then
        ply:ChatPrint("❌ Vous devez d'abord choisir un courant de voleur !")
        return false
    end
    
    rogueData.active_shadow_flux = not rogueData.active_shadow_flux
    
    if rogueData.active_shadow_flux then
        ply:ChatPrint("🌌 Flux d'Ombre activé !")
        StartShadowFluxEffects(ply)
    else
        ply:ChatPrint("🌌 Flux d'Ombre désactivé !")
        StopShadowFluxEffects(ply)
    end
    
    return true
end

-- Démarrer les effets du Flux d'Ombre
function StartShadowFluxEffects(ply)
    if not IsValid(ply) then return end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return end
    
    -- Appliquer les bonus de base selon le courant
    local currentInfo = GetRogueCurrentInfo(rogueData.selected_current)
    if not currentInfo then return end
    
    -- Bonus selon le courant et l'étape
    local stepBonus = rogueData.current_step * 0.1 -- 10% par étape
    
    if rogueData.selected_current == "ombre" then
        -- Bonus furtivité
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.2)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.1)
    elseif rogueData.selected_current == "faucon" then
        -- Bonus perception (sera géré par les techniques)
    elseif rogueData.selected_current == "eclair" then
        -- Bonus de vitesse
        ply:SetWalkSpeed(ply:GetWalkSpeed() * 1.3)
        ply:SetRunSpeed(ply:GetRunSpeed() * 1.2)
    end
    
    -- Effet visuel
    local effectdata = EffectData()
    effectdata:SetOrigin(ply:GetPos())
    effectdata:SetMagnitude(1)
    effectdata:SetScale(1)
    util.Effect("MuzzleFlash", effectdata)
end

-- Arrêter les effets du Flux d'Ombre
function StopShadowFluxEffects(ply)
    if not IsValid(ply) then return end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData then return end
    
    -- Retirer les bonus
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if character then
        ply:SetWalkSpeed(character.walk_speed or 200)
        ply:SetRunSpeed(character.run_speed or 400)
    end
end

-- Mettre à jour l'intensité du Flux d'Ombre
function UpdateShadowFluxIntensity(ply)
    if not IsValid(ply) then return end
    
    local rogueData = GetPlayerRogueData(ply)
    if not rogueData or not rogueData.active_shadow_flux then return end
    
    local currentTime = CurTime()
    local timeDiff = currentTime - rogueData.last_flux_update
    
    -- L'intensité augmente avec le temps et les actions
    if timeDiff > 1 then
        rogueData.shadow_intensity = math.min(100, rogueData.shadow_intensity + 1)
        rogueData.last_flux_update = currentTime
    end
end

-- Hooks
hook.Add("RPG_CharacterLoaded", "Rogue_LoadCharacter", function(ply, character, slot)
    if character.class == "voleur" then
        timer.Simple(1, function()
            if IsValid(ply) then
                LoadPlayerRogueData(ply)
            end
        end)
    end
end)

hook.Add("PlayerDisconnected", "Rogue_SavePlayer", function(ply)
    SavePlayerRogueData(ply)
end)

hook.Add("ShutDown", "Rogue_SaveAll", function()
    for _, ply in pairs(player.GetAll()) do
        SavePlayerRogueData(ply)
    end
end)

-- Timer pour mettre à jour le Flux d'Ombre
timer.Create("Rogue_UpdateFluxIntensity", 1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            UpdateShadowFluxIntensity(ply)
        end
    end
end)

print("[RPG Rogue Player] Système de gestion des joueurs de voleur chargé !")
