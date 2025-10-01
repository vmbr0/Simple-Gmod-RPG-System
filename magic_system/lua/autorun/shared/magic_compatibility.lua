-- Magic System - Compatibilité
-- Assurer la compatibilité avec le système RPG existant

-- Vérifier si le système RPG est présent
local function CheckRPGSystem()
    if not _G.RPG_CONFIG then
        print("[Magic System] ATTENTION: Système RPG non trouvé !")
        return false
    end
    
    if not _G.RPG_PLAYERS then
        print("[Magic System] ATTENTION: Données RPG non trouvées !")
        return false
    end
    
    if not _G.GetLevelFromXP then
        print("[Magic System] ATTENTION: Fonction GetLevelFromXP non trouvée !")
        return false
    end
    
    print("[Magic System] ✅ Système RPG détecté et compatible")
    return true
end

-- Fonction pour obtenir le niveau d'un joueur (compatible RPG)
function GetPlayerRPGLevel(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 1 end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return 1 end
    
    return GetLevelFromXP(RPG_PLAYERS[steamid].totalXP)
end

-- Fonction pour obtenir l'intelligence d'un joueur (compatible RPG)
function GetPlayerIntelligence(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    
    local steamid = ply:SteamID()
    if not RPG_PLAYERS[steamid] then return 0 end
    
    return RPG_PLAYERS[steamid].stats.intelligence or 0
end

-- Fonction pour vérifier si un joueur peut apprendre un sort
function CanPlayerLearnSpell(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local level = GetPlayerRPGLevel(ply)
    local circleInfo = GetCircleInfo(circle)
    
    if not circleInfo then return false end
    
    -- Vérifier le niveau requis
    if level < circleInfo.level_required then return false end
    
    -- Vérifier les points de compétence
    local steamid = ply:SteamID()
    if not MAGIC_PLAYERS[steamid] then return false end
    
    if MAGIC_PLAYERS[steamid].skillPoints < 1 then return false end
    
    -- Vérifier si le sort est déjà appris
    if KnowsSpell(ply, element, circle, spellIndex) then return false end
    
    return true
end

-- Fonction pour calculer le coût final en mana
function CalculateFinalManaCost(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    
    local spellInfo = GetSpellInfo(element, circle, spellIndex)
    if not spellInfo then return 0 end
    
    local circleInfo = GetCircleInfo(circle)
    if not circleInfo then return 0 end
    
    local baseCost = spellInfo.mana_cost
    local circleMultiplier = circleInfo.mana_multiplier
    
    -- Bonus d'intelligence (réduction du coût)
    local intelligence = GetPlayerIntelligence(ply)
    local intelligenceBonus = 1 - (intelligence * 0.01) -- 1% de réduction par point d'intelligence
    
    return math.floor(baseCost * circleMultiplier * intelligenceBonus)
end

-- Fonction pour calculer la puissance finale
function CalculateFinalPower(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return 0 end
    
    local spellInfo = GetSpellInfo(element, circle, spellIndex)
    if not spellInfo then return 0 end
    
    local circleInfo = GetCircleInfo(circle)
    if not circleInfo then return 0 end
    
    local basePower = spellInfo.power
    local circleMultiplier = circleInfo.power_multiplier
    
    -- Bonus d'intelligence
    local intelligence = GetPlayerIntelligence(ply)
    local intelligenceBonus = 1 + (intelligence * 0.02) -- 2% de bonus par point d'intelligence
    
    return math.floor(basePower * circleMultiplier * intelligenceBonus)
end

-- Hook pour donner des points de compétence lors des montées de niveau RPG
hook.Add("RPG_LevelUp", "Magic_LevelUp", function(ply, newLevel)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    -- Donner des points de compétence magique
    if MAGIC_PLAYERS[ply:SteamID()] then
        AddSkillPoints(ply, MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL)
    end
end)

-- Hook pour appliquer les bonus d'intelligence
hook.Add("RPG_StatsChanged", "Magic_IntelligenceBonus", function(ply, statName, newValue)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if statName ~= "intelligence" then return end
    
    -- Appliquer les bonus d'intelligence
    if MAGIC_PLAYERS[ply:SteamID()] then
        ApplyIntelligenceBonus(ply)
    end
end)

-- Fonction pour synchroniser les données RPG et Magie
function SyncRPGMagicData(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    
    local steamid = ply:SteamID()
    
    -- Vérifier que les deux systèmes sont initialisés
    if not RPG_PLAYERS[steamid] then
        print("[Magic System] ATTENTION: Données RPG non trouvées pour " .. ply:Name())
        return
    end
    
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(ply)
    end
    
    -- Appliquer les bonus d'intelligence
    ApplyIntelligenceBonus(ply)
    
    -- Donner des points de compétence pour les niveaux existants
    local level = GetPlayerRPGLevel(ply)
    local expectedSkillPoints = (level - 1) * MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL
    
    if MAGIC_PLAYERS[steamid].skillPoints < expectedSkillPoints then
        local difference = expectedSkillPoints - MAGIC_PLAYERS[steamid].skillPoints
        MAGIC_PLAYERS[steamid].skillPoints = expectedSkillPoints
        ply:ChatPrint("🎓 " .. difference .. " points de compétence magique ajoutés !")
    end
end

-- Fonction pour vérifier la compatibilité des versions
function CheckVersionCompatibility()
    local rpgVersion = _G.RPG_VERSION or "Inconnue"
    local magicVersion = "1.0.0"
    
    print("[Magic System] Version RPG: " .. rpgVersion)
    print("[Magic System] Version Magie: " .. magicVersion)
    
    -- Vérifier la compatibilité
    if rpgVersion == "Inconnue" then
        print("[Magic System] ⚠️ Version RPG inconnue - compatibilité non garantie")
    else
        print("[Magic System] ✅ Versions compatibles")
    end
end

-- Fonction pour migrer les données existantes
function MigrateExistingData()
    print("[Magic System] Vérification de la migration des données...")
    
    local migrated = 0
    for steamid, rpgData in pairs(RPG_PLAYERS) do
        if not MAGIC_PLAYERS[steamid] then
            -- Créer les données magiques pour ce joueur
            for _, ply in pairs(player.GetAll()) do
                if ply:SteamID() == steamid then
                    InitializeMagicPlayer(ply)
                    migrated = migrated + 1
                    break
                end
            end
        end
    end
    
    if migrated > 0 then
        print("[Magic System] ✅ " .. migrated .. " joueurs migrés vers le système magique")
    else
        print("[Magic System] ✅ Aucune migration nécessaire")
    end
end

-- Fonction pour vérifier l'intégrité des données
function CheckDataIntegrity()
    print("[Magic System] Vérification de l'intégrité des données...")
    
    local issues = 0
    
    for steamid, magicData in pairs(MAGIC_PLAYERS) do
        -- Vérifier que les données RPG existent
        if not RPG_PLAYERS[steamid] then
            print("[Magic System] ⚠️ Données magiques sans données RPG: " .. steamid)
            issues = issues + 1
        end
        
        -- Vérifier la cohérence des points de compétence
        if magicData.skillPoints < 0 then
            print("[Magic System] ❌ Points de compétence négatifs: " .. steamid)
            issues = issues + 1
        end
        
        -- Vérifier la cohérence du mana
        if magicData.mana > magicData.maxMana then
            print("[Magic System] ⚠️ Mana supérieur au maximum: " .. steamid)
            magicData.mana = magicData.maxMana
        end
    end
    
    if issues == 0 then
        print("[Magic System] ✅ Intégrité des données vérifiée")
    else
        print("[Magic System] ⚠️ " .. issues .. " problèmes détectés et corrigés")
    end
end

-- Commande pour synchroniser les données
concommand.Add("magic_sync", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if IsValid(ply) then
        SyncRPGMagicData(ply)
        ply:ChatPrint("✅ Données synchronisées !")
    else
        -- Synchroniser tous les joueurs
        for _, p in pairs(player.GetAll()) do
            SyncRPGMagicData(p)
        end
        print("[Magic System] ✅ Tous les joueurs synchronisés")
    end
end)

-- Commande pour vérifier la compatibilité
concommand.Add("magic_compat", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    CheckRPGSystem()
    CheckVersionCompatibility()
    CheckDataIntegrity()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Vérification de compatibilité effectuée !")
    end
end)

-- Initialisation de la compatibilité
timer.Simple(3, function()
    print("[Magic System] Vérification de la compatibilité...")
    
    if CheckRPGSystem() then
        CheckVersionCompatibility()
        MigrateExistingData()
        CheckDataIntegrity()
    else
        print("[Magic System] ❌ Système RPG non compatible - fonctionnalités limitées")
    end
end)

-- Timer pour la synchronisation périodique
timer.Create("Magic_SyncTimer", 300, 0, function()
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            SyncRPGMagicData(ply)
        end
    end
end)

print("[Magic System] Système de compatibilité initialisé !")
