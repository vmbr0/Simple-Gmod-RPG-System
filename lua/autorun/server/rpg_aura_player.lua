-- Gestion des Joueurs - Système d'Aura
-- Gestion des données d'Aura des chevaliers

RPG_AURA_PLAYERS = {}

-- Structure des données d'Aura d'un joueur
local function CreateEmptyAuraData()
    return {
        selected_path = nil,           -- Voie choisie (bastion, destructeur, celere)
        second_path = nil,             -- Deuxième voie (niveau 90+)
        current_seal = 1,              -- Sceau actuel
        aura_points = 0,               -- Points d'Aura disponibles
        learned_techniques = {         -- Techniques apprises
            common = {},               -- Techniques communes
            bastion = {},              -- Techniques Bastion
            destructeur = {},          -- Techniques Destructeur
            celere = {}                -- Techniques Célère
        },
        active_aura = false,           -- Aura activée
        aura_intensity = 0,            -- Intensité de l'Aura (0-100)
        last_aura_update = CurTime(),  -- Dernière mise à jour
        aura_effects = {}              -- Effets actifs
    }
end

-- Obtenir les données d'Aura d'un joueur
function GetPlayerAuraData(ply)
    if not IsValid(ply) then return nil end
    
    local steamid = ply:SteamID()
    if not RPG_AURA_PLAYERS[steamid] then
        RPG_AURA_PLAYERS[steamid] = CreateEmptyAuraData()
    end
    
    return RPG_AURA_PLAYERS[steamid]
end

-- Sauvegarder les données d'Aura d'un joueur
function SavePlayerAuraData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Sauvegarder dans les données du personnage
    character.aura_data = table.Copy(auraData)
    
    -- Sauvegarder le personnage
    local characters = GetPlayerCharacters(ply)
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Charger les données d'Aura d'un joueur
function LoadPlayerAuraData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    -- Vérifier que c'est un chevalier
    if character.class ~= "chevalier" then return false end
    
    local steamid = ply:SteamID()
    
    if character.aura_data then
        -- Charger les données existantes
        RPG_AURA_PLAYERS[steamid] = table.Copy(character.aura_data)
    else
        -- Créer de nouvelles données
        RPG_AURA_PLAYERS[steamid] = CreateEmptyAuraData()
    end
    
    -- Calculer le sceau actuel basé sur le niveau
    local currentLevel = character.level or 1
    local currentSeal = 1
    
    for seal = 7, 1, -1 do
        local sealInfo = GetAuraSealInfo(seal)
        if sealInfo and currentLevel >= sealInfo.level then
            currentSeal = seal
            break
        end
    end
    
    RPG_AURA_PLAYERS[steamid].current_seal = currentSeal
    
    -- Calculer les points d'Aura disponibles
    local auraPoints = 0
    for seal = 1, currentSeal do
        auraPoints = auraPoints + 2 -- 2 points par sceau
    end
    
    -- Soustraire les points utilisés
    local usedPoints = 0
    local auraData = RPG_AURA_PLAYERS[steamid]
    
    for _, technique in pairs(auraData.learned_techniques.common) do
        if technique then usedPoints = usedPoints + 1 end
    end
    
    for path, techniques in pairs(auraData.learned_techniques) do
        if path ~= "common" then
            for _, technique in pairs(techniques) do
                if technique then usedPoints = usedPoints + 1 end
            end
        end
    end
    
    auraData.aura_points = math.max(0, auraPoints - usedPoints)
    
    ply:ChatPrint("🛡️ Données d'Aura chargées ! Sceau " .. currentSeal .. " débloqué.")
    
    return true
end

-- Choisir une voie d'Aura
function SelectAuraPath(ply, pathName)
    if not IsValid(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        ply:ChatPrint("❌ Seuls les chevaliers peuvent utiliser l'Aura !")
        return false
    end
    
    -- Vérifier que la voie est valide
    if not IsValidAuraPath(pathName) then
        ply:ChatPrint("❌ Voie d'Aura invalide !")
        return false
    end
    
    -- Vérifier si le joueur a déjà une voie
    if auraData.selected_path and auraData.selected_path ~= pathName then
        ply:ChatPrint("❌ Vous avez déjà choisi la voie " .. auraData.selected_path .. " !")
        return false
    end
    
    -- Vérifier le niveau pour la deuxième voie
    local currentLevel = character.level or 1
    if auraData.second_path and currentLevel < 90 then
        ply:ChatPrint("❌ Niveau 90 requis pour une deuxième voie !")
        return false
    end
    
    -- Assigner la voie
    if not auraData.selected_path then
        auraData.selected_path = pathName
        ply:ChatPrint("🛡️ Voie d'Aura '" .. pathName .. "' sélectionnée !")
    else
        auraData.second_path = pathName
        ply:ChatPrint("🛡️ Deuxième voie d'Aura '" .. pathName .. "' sélectionnée !")
    end
    
    SavePlayerAuraData(ply)
    return true
end

-- Apprendre une technique d'Aura
function LearnAuraTechnique(ply, techniqueType, techniqueName, sealLevel)
    if not IsValid(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        ply:ChatPrint("❌ Seuls les chevaliers peuvent apprendre des techniques d'Aura !")
        return false
    end
    
    -- Vérifier les points d'Aura
    if auraData.aura_points <= 0 then
        ply:ChatPrint("❌ Points d'Aura insuffisants !")
        return false
    end
    
    -- Vérifier le sceau requis
    if sealLevel > auraData.current_seal then
        ply:ChatPrint("❌ Sceau " .. sealLevel .. " requis !")
        return false
    end
    
    -- Obtenir les informations de la technique
    local technique = nil
    if techniqueType == "common" then
        technique = GetCommonTechnique(techniqueName)
    else
        technique = GetPathTechnique(techniqueType, sealLevel, techniqueName)
    end
    
    if not technique then
        ply:ChatPrint("❌ Technique non trouvée !")
        return false
    end
    
    -- Vérifier si déjà apprise
    if auraData.learned_techniques[techniqueType] and auraData.learned_techniques[techniqueType][techniqueName] then
        ply:ChatPrint("❌ Technique déjà apprise !")
        return false
    end
    
    -- Vérifier la voie pour les techniques spécialisées
    if techniqueType ~= "common" then
        if techniqueType ~= auraData.selected_path and techniqueType ~= auraData.second_path then
            ply:ChatPrint("❌ Vous devez maîtriser la voie " .. techniqueType .. " !")
            return false
        end
    end
    
    -- Apprendre la technique
    if not auraData.learned_techniques[techniqueType] then
        auraData.learned_techniques[techniqueType] = {}
    end
    
    auraData.learned_techniques[techniqueType][techniqueName] = true
    auraData.aura_points = auraData.aura_points - 1
    
    -- Donner le SWEP
    ply:Give(technique.swep_class)
    
    ply:ChatPrint("✅ Technique '" .. technique.name .. "' apprise !")
    SavePlayerAuraData(ply)
    
    return true
end

-- Activer/Désactiver l'Aura
function ToggleAura(ply)
    if not IsValid(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        ply:ChatPrint("❌ Seuls les chevaliers peuvent activer l'Aura !")
        return false
    end
    
    -- Vérifier qu'une voie est sélectionnée
    if not auraData.selected_path then
        ply:ChatPrint("❌ Vous devez d'abord choisir une voie d'Aura !")
        return false
    end
    
    auraData.active_aura = not auraData.active_aura
    
    if auraData.active_aura then
        ply:ChatPrint("🛡️ Aura activée !")
        StartAuraEffects(ply)
    else
        ply:ChatPrint("🛡️ Aura désactivée !")
        StopAuraEffects(ply)
    end
    
    return true
end

-- Démarrer les effets d'Aura
function StartAuraEffects(ply)
    if not IsValid(ply) then return end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return end
    
    -- Appliquer les bonus de base selon la voie
    local pathInfo = GetAuraPathInfo(auraData.selected_path)
    if not pathInfo then return end
    
    -- Bonus selon la voie et le sceau
    local sealBonus = auraData.current_seal * 0.1 -- 10% par sceau
    
    if auraData.selected_path == "bastion" then
        -- Bonus défensif
        ply:SetHealth(ply:Health() + (50 * sealBonus))
        ply:SetMaxHealth(ply:GetMaxHealth() + (50 * sealBonus))
    elseif auraData.selected_path == "destructeur" then
        -- Bonus offensif (sera géré par les SWEPs)
    elseif auraData.selected_path == "celere" then
        -- Bonus de vitesse (sera géré par les SWEPs)
    end
    
    -- Effet visuel
    local effectdata = EffectData()
    effectdata:SetOrigin(ply:GetPos())
    effectdata:SetMagnitude(1)
    effectdata:SetScale(1)
    util.Effect("MuzzleFlash", effectdata)
end

-- Arrêter les effets d'Aura
function StopAuraEffects(ply)
    if not IsValid(ply) then return end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return end
    
    -- Retirer les bonus
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if character then
        ply:SetMaxHealth(character.max_health or 200)
        if ply:Health() > ply:GetMaxHealth() then
            ply:SetHealth(ply:GetMaxHealth())
        end
    end
end

-- Mettre à jour l'intensité de l'Aura
function UpdateAuraIntensity(ply)
    if not IsValid(ply) then return end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData or not auraData.active_aura then return end
    
    local currentTime = CurTime()
    local timeDiff = currentTime - auraData.last_aura_update
    
    -- L'intensité augmente avec le temps et les actions
    if timeDiff > 1 then
        auraData.aura_intensity = math.min(100, auraData.aura_intensity + 1)
        auraData.last_aura_update = currentTime
    end
end

-- Hooks
hook.Add("RPG_CharacterLoaded", "Aura_LoadCharacter", function(ply, character, slot)
    if character.class == "chevalier" then
        timer.Simple(1, function()
            if IsValid(ply) then
                LoadPlayerAuraData(ply)
            end
        end)
    end
end)

hook.Add("PlayerDisconnected", "Aura_SavePlayer", function(ply)
    SavePlayerAuraData(ply)
end)

hook.Add("ShutDown", "Aura_SaveAll", function()
    for _, ply in pairs(player.GetAll()) do
        SavePlayerAuraData(ply)
    end
end)

-- Timer pour mettre à jour l'Aura
timer.Create("Aura_UpdateIntensity", 1, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            UpdateAuraIntensity(ply)
        end
    end
end)

print("[RPG Aura Player] Système de gestion des joueurs d'Aura chargé !")
