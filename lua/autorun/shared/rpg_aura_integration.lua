-- Intégration Aura/RPG
-- Intégration entre le système d'Aura et le système RPG existant

-- Fonction pour vérifier l'accès à l'Aura
function CanPlayerUseAura(ply)
    if not IsValid(ply) then return false end
    
    -- Vérifier que c'est un chevalier
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character or character.class ~= "chevalier" then
        return false
    end
    
    return true
end

-- Fonction pour obtenir le niveau d'Aura d'un joueur
function GetPlayerAuraLevel(ply)
    if not CanPlayerUseAura(ply) then return 0 end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return 0 end
    
    local currentLevel = character.level or 1
    local auraLevel = 0
    
    -- Calculer le niveau d'Aura basé sur le niveau RPG
    for seal = 7, 1, -1 do
        local sealInfo = GetAuraSealInfo(seal)
        if sealInfo and currentLevel >= sealInfo.level then
            auraLevel = seal
            break
        end
    end
    
    return auraLevel
end

-- Fonction pour calculer les points d'Aura disponibles
function CalculateAuraPoints(ply)
    if not CanPlayerUseAura(ply) then return 0 end
    
    local auraLevel = GetPlayerAuraLevel(ply)
    local totalPoints = 0
    
    -- 2 points par sceau débloqué
    for seal = 1, auraLevel do
        totalPoints = totalPoints + 2
    end
    
    return totalPoints
end

-- Fonction pour synchroniser les données d'Aura avec le RPG
function SyncAuraWithRPG(ply)
    if not IsValid(ply) or not CanPlayerUseAura(ply) then return false end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData then return false end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return false end
    
    -- Mettre à jour le sceau actuel
    local currentLevel = character.level or 1
    local newSeal = 1
    
    for seal = 7, 1, -1 do
        local sealInfo = GetAuraSealInfo(seal)
        if sealInfo and currentLevel >= sealInfo.level then
            newSeal = seal
            break
        end
    end
    
    auraData.current_seal = newSeal
    
    -- Recalculer les points d'Aura
    local totalPoints = CalculateAuraPoints(ply)
    local usedPoints = 0
    
    -- Compter les points utilisés
    for _, technique in pairs(auraData.learned_techniques.common or {}) do
        if technique then usedPoints = usedPoints + 1 end
    end
    
    for path, techniques in pairs(auraData.learned_techniques) do
        if path ~= "common" then
            for _, technique in pairs(techniques) do
                if technique then usedPoints = usedPoints + 1 end
            end
        end
    end
    
    auraData.aura_points = math.max(0, totalPoints - usedPoints)
    
    -- Sauvegarder
    SavePlayerAuraData(ply)
    
    return true
end

-- Fonction pour appliquer les bonus d'Aura aux statistiques RPG
function ApplyAuraBonuses(ply)
    if not IsValid(ply) or not CanPlayerUseAura(ply) then return end
    
    local auraData = GetPlayerAuraData(ply)
    if not auraData or not auraData.active_aura then return end
    
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if not character then return end
    
    local pathName = auraData.selected_path
    if not pathName then return end
    
    local pathInfo = GetAuraPathInfo(pathName)
    if not pathInfo then return end
    
    local sealBonus = auraData.current_seal * 0.1 -- 10% par sceau
    
    -- Appliquer les bonus selon la voie
    if pathName == "bastion" then
        -- Bonus défensif
        local defenseBonus = math.floor(character.stats.vitality * sealBonus)
        ply:SetMaxHealth(ply:GetMaxHealth() + defenseBonus)
        
    elseif pathName == "destructeur" then
        -- Bonus offensif (sera géré par les SWEPs)
        ply.AuraDamageBonus = sealBonus
        
    elseif pathName == "celere" then
        -- Bonus de vitesse (sera géré par les SWEPs)
        ply.AuraSpeedBonus = sealBonus
    end
end

-- Fonction pour retirer les bonus d'Aura
function RemoveAuraBonuses(ply)
    if not IsValid(ply) then return end
    
    ply.AuraDamageBonus = nil
    ply.AuraSpeedBonus = nil
    
    -- Restaurer la santé maximale
    local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
    if character then
        ply:SetMaxHealth(character.max_health or 200)
        if ply:Health() > ply:GetMaxHealth() then
            ply:SetHealth(ply:GetMaxHealth())
        end
    end
end

-- Hook pour synchroniser l'Aura lors des montées de niveau
hook.Add("RPG_LevelUp", "Aura_LevelUp", function(ply, newLevel)
    if not IsValid(ply) then return end
    
    timer.Simple(1, function()
        if IsValid(ply) and CanPlayerUseAura(ply) then
            SyncAuraWithRPG(ply)
            
            local auraData = GetPlayerAuraData(ply)
            if auraData then
                local newSeal = GetPlayerAuraLevel(ply)
                if newSeal > auraData.current_seal then
                    ply:ChatPrint("🛡️ Nouveau sceau d'Aura débloqué ! (Sceau " .. newSeal .. ")")
                end
            end
        end
    end)
end)

-- Hook pour appliquer les bonus d'Aura au spawn
hook.Add("PlayerSpawn", "Aura_ApplyBonuses", function(ply)
    if not IsValid(ply) then return end
    
    timer.Simple(2, function()
        if IsValid(ply) and CanPlayerUseAura(ply) then
            local auraData = GetPlayerAuraData(ply)
            if auraData and auraData.active_aura then
                ApplyAuraBonuses(ply)
            end
        end
    end)
end)

-- Hook pour retirer les bonus d'Aura à la mort
hook.Add("PlayerDeath", "Aura_RemoveBonuses", function(ply)
    if not IsValid(ply) then return end
    
    RemoveAuraBonuses(ply)
end)

-- Hook pour vérifier l'accès au menu d'Aura
hook.Add("PlayerBindPress", "Aura_CheckAccess", function(ply, bind, pressed)
    if not pressed then return end
    
    -- Vérifier si c'est la touche pour ouvrir le menu d'Aura
    if bind == "+showscores" then -- F1 par défaut
        if ply == LocalPlayer() then
            if not CanPlayerUseAura(ply) then
                timer.Simple(0.1, function()
                    ply:ChatPrint("❌ Seuls les chevaliers peuvent accéder au menu d'Aura !")
                end)
                return true -- Empêcher l'ouverture
            end
        end
    end
end)

-- Commande pour vérifier l'accès à l'Aura
concommand.Add("aura_check_access", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanPlayerUseAura(ply) then
        ply:ChatPrint("✅ Vous avez accès à l'Aura !")
        
        local character = GetPlayerCharacter(ply, ply.RPG_CurrentCharacterSlot)
        if character then
            ply:ChatPrint("🎭 Classe: " .. character.class)
            ply:ChatPrint("📊 Niveau: " .. character.level)
            ply:ChatPrint("🛡️ Sceau d'Aura: " .. GetPlayerAuraLevel(ply))
        end
    else
        ply:ChatPrint("❌ Vous n'avez pas accès à l'Aura !")
        ply:ChatPrint("💡 Seuls les chevaliers peuvent utiliser l'Aura.")
    end
end)

-- Commande pour synchroniser l'Aura
concommand.Add("aura_sync", function(ply, cmd, args)
    if not IsValid(ply) then return end
    
    if CanPlayerUseAura(ply) then
        local success = SyncAuraWithRPG(ply)
        if success then
            ply:ChatPrint("✅ Données d'Aura synchronisées avec le RPG !")
        else
            ply:ChatPrint("❌ Erreur lors de la synchronisation !")
        end
    else
        ply:ChatPrint("❌ Seuls les chevaliers peuvent synchroniser l'Aura !")
    end
end)

-- Fonction pour les autres addons pour vérifier l'accès à l'Aura
function RPG_CheckAuraAccess(ply)
    return CanPlayerUseAura(ply)
end

-- Fonction pour obtenir le niveau d'Aura d'un joueur
function RPG_GetPlayerAuraLevel(ply)
    return GetPlayerAuraLevel(ply)
end

-- Fonction pour obtenir les données d'Aura d'un joueur
function RPG_GetPlayerAuraData(ply)
    return GetPlayerAuraData(ply)
end

print("[RPG Aura Integration] Intégration Aura/RPG chargée !")
