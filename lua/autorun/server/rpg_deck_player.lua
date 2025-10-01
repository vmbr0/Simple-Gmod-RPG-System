-- Gestion des Joueurs - Système de Deck
-- Gestion des données de deck des joueurs

RPG_DECK_PLAYERS = {}

-- Obtenir les données de deck d'un joueur
function GetPlayerDeckData(ply)
    if not IsValid(ply) then return nil end
    
    local steamid = ply:SteamID()
    if not RPG_DECK_PLAYERS[steamid] then
        RPG_DECK_PLAYERS[steamid] = CreateEmptyDeckData()
    end
    
    return RPG_DECK_PLAYERS[steamid]
end

-- Sauvegarder les données de deck d'un joueur
function SavePlayerDeckData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    -- Sauvegarder dans les données du personnage
    character.deck_data = table.Copy(deckData)
    
    -- Sauvegarder le personnage
    local characters = GetPlayerCharacters(ply)
    SavePlayerCharacters(ply, characters)
    
    return true
end

-- Charger les données de deck d'un joueur
function LoadPlayerDeckData(ply)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.name == "" then return false end
    
    -- Vérifier que c'est un chevalier ou un mage
    if character.class ~= "chevalier" and character.class ~= "mage" then
        return false
    end
    
    local steamid = ply:SteamID()
    
    if character.deck_data then
        -- Charger les données existantes
        RPG_DECK_PLAYERS[steamid] = table.Copy(character.deck_data)
    else
        -- Créer de nouvelles données
        RPG_DECK_PLAYERS[steamid] = CreateEmptyDeckData()
    end
    
    ply:ChatPrint("🎴 Données de deck chargées !")
    
    return true
end

-- Vérifier si un joueur peut utiliser une technique
function CanPlayerUseTechnique(ply, techniqueName, techniqueType)
    if not IsValid(ply) then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return false end
    
    -- Vérifier la classe
    if character.class == "chevalier" and techniqueType ~= "aura" then
        return false
    elseif character.class == "mage" and techniqueType ~= "magic" then
        return false
    elseif character.class ~= "chevalier" and character.class ~= "mage" then
        return false
    end
    
    local technique = nil
    if techniqueType == "aura" then
        technique = GetAuraTechnique(techniqueName)
    elseif techniqueType == "magic" then
        technique = GetMagicTechnique(techniqueName)
    end
    
    if not technique then return false end
    
    -- Vérifier le niveau/sceau/cercle
    if techniqueType == "aura" then
        local auraData = GetPlayerAuraData(ply)
        if not auraData then return false end
        
        -- Vérifier le sceau
        if auraData.current_seal < technique.min_seal then
            return false
        end
        
        -- Vérifier la voie pour les techniques spécialisées
        if technique.path ~= "common" then
            if auraData.selected_path ~= technique.path and auraData.second_path ~= technique.path then
                return false
            end
        end
    elseif techniqueType == "magic" then
        local magicData = GetPlayerMagicData(ply)
        if not magicData then return false end
        
        -- Vérifier le cercle
        if magicData.current_circle < technique.min_circle then
            return false
        end
    end
    
    return true
end

-- Assigner une technique à un bind
function AssignTechniqueToBind(ply, deckIndex, bindIndex, techniqueName, techniqueType)
    if not IsValid(ply) then return false end
    
    if not IsValidDeckIndex(deckIndex) or not IsValidBindIndex(bindIndex) then
        return false
    end
    
    if not CanPlayerUseTechnique(ply, techniqueName, techniqueType) then
        ply:ChatPrint("❌ Vous ne pouvez pas utiliser cette technique !")
        return false
    end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    -- Assigner la technique
    deckData.decks[deckIndex].techniques[bindIndex] = {
        name = techniqueName,
        type = techniqueType
    }
    
    SavePlayerDeckData(ply)
    
    local bindName = GetDeckBindName(bindIndex)
    ply:ChatPrint("✅ Technique assignée à " .. bindName .. " !")
    
    return true
end

-- Retirer une technique d'un bind
function RemoveTechniqueFromBind(ply, deckIndex, bindIndex)
    if not IsValid(ply) then return false end
    
    if not IsValidDeckIndex(deckIndex) or not IsValidBindIndex(bindIndex) then
        return false
    end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    -- Retirer la technique
    deckData.decks[deckIndex].techniques[bindIndex] = nil
    
    SavePlayerDeckData(ply)
    
    local bindName = GetDeckBindName(bindIndex)
    ply:ChatPrint("🗑️ Technique retirée de " .. bindName .. " !")
    
    return true
end

-- Changer de deck
function SwitchDeck(ply, deckIndex)
    if not IsValid(ply) then return false end
    
    if not IsValidDeckIndex(deckIndex) then
        return false
    end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    local currentTime = CurTime()
    if currentTime - deckData.last_switch < 1 then
        ply:ChatPrint("❌ Changement de deck trop rapide !")
        return false
    end
    
    deckData.current_deck = deckIndex
    deckData.last_switch = currentTime
    
    -- Réinitialiser les cooldowns
    for i = 1, 5 do
        deckData.cooldowns[i] = 0
    end
    
    SavePlayerDeckData(ply)
    
    ply:ChatPrint("🎴 Deck " .. deckIndex .. " sélectionné !")
    
    return true
end

-- Utiliser une technique
function UseTechnique(ply, bindIndex)
    if not IsValid(ply) then return false end
    
    if not IsValidBindIndex(bindIndex) then
        return false
    end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    local currentDeck = deckData.decks[deckData.current_deck]
    if not currentDeck then return false end
    
    local techniqueData = currentDeck.techniques[bindIndex]
    if not techniqueData then
        ply:ChatPrint("❌ Aucune technique assignée à ce bind !")
        return false
    end
    
    -- Vérifier le cooldown
    local currentTime = CurTime()
    if currentTime < deckData.cooldowns[bindIndex] then
        local timeLeft = deckData.cooldowns[bindIndex] - currentTime
        ply:ChatPrint("❌ Cooldown restant: " .. math.ceil(timeLeft) .. "s")
        return false
    end
    
    -- Obtenir les informations de la technique
    local technique = nil
    if techniqueData.type == "aura" then
        technique = GetAuraTechnique(techniqueData.name)
    elseif techniqueData.type == "magic" then
        technique = GetMagicTechnique(techniqueData.name)
    end
    
    if not technique then
        ply:ChatPrint("❌ Technique non trouvée !")
        return false
    end
    
    -- Vérifier le mana
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return false end
    
    if character.mana < technique.mana_cost then
        ply:ChatPrint("❌ Mana insuffisant ! (" .. character.mana .. "/" .. technique.mana_cost .. ")")
        return false
    end
    
    -- Consommer le mana
    character.mana = character.mana - technique.mana_cost
    
    -- Définir le cooldown
    deckData.cooldowns[bindIndex] = currentTime + technique.cooldown
    
    -- Sauvegarder
    SavePlayerDeckData(ply)
    
    -- Lancer la technique
    ExecuteTechnique(ply, technique, techniqueData.type)
    
    local bindName = GetDeckBindName(bindIndex)
    ply:ChatPrint("✨ " .. technique.name .. " lancée ! (Bind: " .. bindName .. ")")
    
    return true
end

-- Exécuter une technique
function ExecuteTechnique(ply, technique, techniqueType)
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
    if technique.effect == "damage_reduction" then
        ply.AuraDamageReduction = 0.1 + (technique.min_seal * 0.05)
        timer.Simple(technique.duration, function()
            if IsValid(ply) then
                ply.AuraDamageReduction = nil
            end
        end)
    elseif technique.effect == "speed_boost" then
        ply.AuraSpeedBoost = 0.1 + (technique.min_seal * 0.05)
        timer.Simple(technique.duration, function()
            if IsValid(ply) then
                ply.AuraSpeedBoost = nil
            end
        end)
    elseif technique.effect == "heal" then
        local healAmount = 50 + (technique.min_circle * 10)
        ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + healAmount))
    elseif technique.effect == "fire_damage" then
        -- Dégâts de feu sur les ennemis proches
        local enemies = ents.FindInSphere(ply:GetPos(), 200)
        for _, ent in pairs(enemies) do
            if IsValid(ent) and ent:IsPlayer() and ent ~= ply then
                local dmginfo = DamageInfo()
                dmginfo:SetDamage(25 + (technique.min_circle * 5))
                dmginfo:SetAttacker(ply)
                dmginfo:SetDamageType(DMG_BURN)
                ent:TakeDamageInfo(dmginfo)
            end
        end
    end
    
    -- Hook pour les autres effets
    hook.Run("TechniqueExecuted", ply, technique, techniqueType)
end

-- Obtenir les techniques disponibles pour un joueur
function GetAvailableTechniques(ply)
    if not IsValid(ply) then return {} end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return {} end
    
    local available = {}
    
    if character.class == "chevalier" then
        local auraData = GetPlayerAuraData(ply)
        if auraData then
            for name, technique in pairs(GetAllAuraTechniques()) do
                if CanPlayerUseTechnique(ply, name, "aura") then
                    available[name] = technique
                end
            end
        end
    elseif character.class == "mage" then
        local magicData = GetPlayerMagicData(ply)
        if magicData then
            for name, technique in pairs(GetAllMagicTechniques()) do
                if CanPlayerUseTechnique(ply, name, "magic") then
                    available[name] = technique
                end
            end
        end
    end
    
    return available
end

-- Hooks
hook.Add("RPG_CharacterLoaded", "Deck_LoadCharacter", function(ply, character, slot)
    if character.class == "chevalier" or character.class == "mage" then
        timer.Simple(1, function()
            if IsValid(ply) then
                LoadPlayerDeckData(ply)
            end
        end)
    end
end)

hook.Add("PlayerDisconnected", "Deck_SavePlayer", function(ply)
    SavePlayerDeckData(ply)
end)

hook.Add("ShutDown", "Deck_SaveAll", function()
    for _, ply in pairs(player.GetAll()) do
        SavePlayerDeckData(ply)
    end
end)

print("[RPG Deck Player] Système de gestion des joueurs de deck chargé !")
