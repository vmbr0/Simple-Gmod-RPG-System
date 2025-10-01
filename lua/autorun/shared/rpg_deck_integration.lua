-- Intégration Deck/RPG/Magie/Aura
-- Intégration entre le système de deck et les systèmes existants

-- Fonction pour vérifier l'accès au système de deck
function CanPlayerUseDeck(ply)
    if not IsValid(ply) then return false end
    
    -- Vérifier que c'est un chevalier ou un mage
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or (character.class ~= "chevalier" and character.class ~= "mage") then
        return false
    end
    
    return true
end

-- Fonction pour synchroniser les données de deck avec le RPG
function SyncDeckWithRPG(ply)
    if not IsValid(ply) or not CanPlayerUseDeck(ply) then return false end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return false end
    
    -- Vérifier que les techniques assignées sont toujours valides
    for deckIndex = 1, 3 do
        local deck = deckData.decks[deckIndex]
        if deck then
            for bindIndex = 1, 5 do
                local techniqueData = deck.techniques[bindIndex]
                if techniqueData then
                    if not CanPlayerUseTechnique(ply, techniqueData.name, techniqueData.type) then
                        -- Retirer la technique si elle n'est plus accessible
                        deck.techniques[bindIndex] = nil
                        ply:ChatPrint("⚠️ Technique '" .. techniqueData.name .. "' retirée (plus accessible)")
                    end
                end
            end
        end
    end
    
    SavePlayerDeckData(ply)
    return true
end

-- Fonction pour obtenir les techniques disponibles pour un joueur
function GetPlayerAvailableTechniques(ply)
    if not IsValid(ply) or not CanPlayerUseDeck(ply) then return {} end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return {} end
    
    local available = {}
    
    if character.class == "chevalier" then
        -- Techniques d'Aura
        local auraData = GetPlayerAuraData(ply)
        if auraData then
            for name, technique in pairs(GetAllAuraTechniques()) do
                if CanPlayerUseTechnique(ply, name, "aura") then
                    available[name] = technique
                end
            end
        end
    elseif character.class == "mage" then
        -- Techniques de Magie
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

-- Fonction pour appliquer les bonus de techniques actives
function ApplyActiveTechniqueBonuses(ply)
    if not IsValid(ply) or not CanPlayerUseDeck(ply) then return end
    
    local deckData = GetPlayerDeckData(ply)
    if not deckData then return end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return end
    
    -- Réinitialiser les bonus
    ply.AuraDamageReduction = nil
    ply.AuraSpeedBoost = nil
    ply.AuraDamageBonus = nil
    ply.MagicDamageBonus = nil
    ply.MagicSpeedBonus = nil
    
    -- Appliquer les bonus des techniques actives
    local currentDeck = deckData.decks[deckData.current_deck]
    if currentDeck then
        for bindIndex = 1, 5 do
            local techniqueData = currentDeck.techniques[bindIndex]
            if techniqueData then
                local technique = nil
                if techniqueData.type == "aura" then
                    technique = GetAuraTechnique(techniqueData.name)
                elseif techniqueData.type == "magic" then
                    technique = GetMagicTechnique(techniqueData.name)
                end
                
                if technique and technique.effect then
                    -- Appliquer les bonus selon l'effet
                    if technique.effect == "damage_reduction" then
                        ply.AuraDamageReduction = 0.1 + (technique.min_seal * 0.05)
                    elseif technique.effect == "speed_boost" then
                        ply.AuraSpeedBoost = 0.1 + (technique.min_seal * 0.05)
                    elseif technique.effect == "damage_boost" then
                        if techniqueData.type == "aura" then
                            ply.AuraDamageBonus = 0.1 + (technique.min_seal * 0.05)
                        else
                            ply.MagicDamageBonus = 0.1 + (technique.min_circle * 0.05)
                        end
                    end
                end
            end
        end
    end
end

-- Fonction pour retirer les bonus de techniques
function RemoveActiveTechniqueBonuses(ply)
    if not IsValid(ply) then return end
    
    ply.AuraDamageReduction = nil
    ply.AuraSpeedBoost = nil
    ply.AuraDamageBonus = nil
    ply.MagicDamageBonus = nil
    ply.MagicSpeedBonus = nil
end

-- Hook pour synchroniser les decks lors des montées de niveau
hook.Add("RPG_LevelUp", "Deck_LevelUp", function(ply, newLevel)
    if not IsValid(ply) then return end
    
    timer.Simple(1, function()
        if IsValid(ply) and CanPlayerUseDeck(ply) then
            SyncDeckWithRPG(ply)
            
            local availableTechniques = GetPlayerAvailableTechniques(ply)
            local count = 0
            for _ in pairs(availableTechniques) do count = count + 1 end
            
            if count > 0 then
                ply:ChatPrint("🎴 " .. count .. " nouvelles techniques disponibles pour vos decks !")
            end
        end
    end)
end)

-- Hook pour appliquer les bonus au spawn
hook.Add("PlayerSpawn", "Deck_ApplyBonuses", function(ply)
    if not IsValid(ply) then return end
    
    timer.Simple(2, function()
        if IsValid(ply) and CanPlayerUseDeck(ply) then
            ApplyActiveTechniqueBonuses(ply)
        end
    end)
end)

-- Hook pour retirer les bonus à la mort
hook.Add("PlayerDeath", "Deck_RemoveBonuses", function(ply)
    if not IsValid(ply) then return end
    
    RemoveActiveTechniqueBonuses(ply)
end)

-- Hook pour vérifier l'accès au menu de deck
hook.Add("PlayerBindPress", "Deck_CheckAccess", function(ply, bind, pressed)
    if not pressed then return end
    
    -- Vérifier si c'est la touche pour ouvrir le menu de deck
    if bind == "+use" then -- F2 par défaut
        if ply == LocalPlayer() then
            if not CanPlayerUseDeck(ply) then
                timer.Simple(0.1, function()
                    ply:ChatPrint("❌ Seuls les chevaliers et mages peuvent accéder au menu de deck !")
                end)
                return true -- Empêcher l'ouverture
            end
        end
    end
end)

-- Hook pour les effets de techniques
hook.Add("TechniqueExecuted", "Deck_IntegrationEffects", function(ply, technique, techniqueType)
    if not IsValid(ply) then return end
    
    -- Appliquer les bonus après l'exécution
    timer.Simple(0.1, function()
        if IsValid(ply) then
            ApplyActiveTechniqueBonuses(ply)
        end
    end)
end)

-- Hook pour les changements de deck
hook.Add("DeckSwitched", "Deck_IntegrationSwitch", function(ply, deckIndex)
    if not IsValid(ply) then return end
    
    -- Appliquer les nouveaux bonus
    timer.Simple(0.1, function()
        if IsValid(ply) then
            ApplyActiveTechniqueBonuses(ply)
        end
    end)
end)

-- Commande pour vérifier l'accès au deck
concommand.Add("deck_check_access", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanPlayerUseDeck(ply) then
        ply:ChatPrint("✅ Vous avez accès au système de deck !")
        
        local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
        if character then
            ply:ChatPrint("🎭 Classe: " .. character.class)
            ply:ChatPrint("📊 Niveau: " .. character.level)
            
            local availableTechniques = GetPlayerAvailableTechniques(ply)
            local count = 0
            for _ in pairs(availableTechniques) do count = count + 1 end
            ply:ChatPrint("🎴 Techniques disponibles: " .. count)
        end
    else
        ply:ChatPrint("❌ Vous n'avez pas accès au système de deck !")
        ply:ChatPrint("💡 Seuls les chevaliers et mages peuvent utiliser les decks.")
    end
end)

-- Commande pour synchroniser les decks
concommand.Add("deck_sync", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanPlayerUseDeck(ply) then
        local success = SyncDeckWithRPG(ply)
        if success then
            ply:ChatPrint("✅ Decks synchronisés avec le RPG !")
        else
            ply:ChatPrint("❌ Erreur lors de la synchronisation !")
        end
    else
        ply:ChatPrint("❌ Seuls les chevaliers et mages peuvent synchroniser les decks !")
    end
end)

-- Commande pour lister les techniques disponibles
concommand.Add("deck_list_available", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanPlayerUseDeck(ply) then
        local availableTechniques = GetPlayerAvailableTechniques(ply)
        local count = 0
        
        ply:ChatPrint("📋 Techniques disponibles pour vos decks:")
        
        for name, technique in pairs(availableTechniques) do
            count = count + 1
            ply:ChatPrint("  " .. technique.icon .. " " .. technique.name .. " (Mana: " .. technique.mana_cost .. ", CD: " .. technique.cooldown .. "s)")
        end
        
        ply:ChatPrint("Total: " .. count .. " techniques disponibles")
    else
        ply:ChatPrint("❌ Seuls les chevaliers et mages peuvent lister les techniques !")
    end
end)

-- Fonction pour les autres addons pour vérifier l'accès au deck
function RPG_CheckDeckAccess(ply)
    return CanPlayerUseDeck(ply)
end

-- Fonction pour obtenir les techniques disponibles d'un joueur
function RPG_GetPlayerAvailableTechniques(ply)
    return GetPlayerAvailableTechniques(ply)
end

-- Fonction pour obtenir les données de deck d'un joueur
function RPG_GetPlayerDeckData(ply)
    return GetPlayerDeckData(ply)
end

-- Fonction pour synchroniser les decks d'un joueur
function RPG_SyncPlayerDeck(ply)
    return SyncDeckWithRPG(ply)
end

print("[RPG Deck Integration] Intégration deck/RPG/magie/aura chargée !")
