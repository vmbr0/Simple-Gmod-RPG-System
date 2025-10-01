-- Magic System - Commandes Administrateur
-- Commandes avancées pour la gestion du système magique

-- Commande pour donner des sorts à un joueur
concommand.Add("magic_give_spell", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] or not args[3] or not args[4] then
        ply:ChatPrint("Usage: magic_give_spell <steamid> <element> <circle> <spellIndex>")
        ply:ChatPrint("Éléments: FIRE, WATER, EARTH, AIR, ICE, LIGHTNING")
        return
    end
    
    local targetSteamID = args[1]
    local element = string.upper(args[2])
    local circle = tonumber(args[3])
    local spellIndex = tonumber(args[4])
    
    if not circle or not spellIndex then
        ply:ChatPrint("❌ Cercle ou index invalide !")
        return
    end
    
    local target = nil
    for _, p in pairs(player.GetAll()) do
        if p:SteamID() == targetSteamID then
            target = p
            break
        end
    end
    
    if not target then
        ply:ChatPrint("❌ Joueur non trouvé !")
        return
    end
    
    local steamid = target:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(target)
    end
    
    -- Initialiser les structures si nécessaire
    if not MAGIC_PLAYERS[steamid].spells[element] then
        MAGIC_PLAYERS[steamid].spells[element] = {}
    end
    if not MAGIC_PLAYERS[steamid].spells[element][circle] then
        MAGIC_PLAYERS[steamid].spells[element][circle] = {}
    end
    
    -- Donner le sort
    MAGIC_PLAYERS[steamid].spells[element][circle][spellIndex] = true
    SaveMagicPlayerData(target)
    
    local spellInfo = GetSpellInfo(element, circle, spellIndex)
    local elementInfo = GetElementInfo(element)
    
    ply:ChatPrint("✅ Sort " .. spellInfo.name .. " donné à " .. target:Name())
    target:ChatPrint("🎁 Vous avez reçu le sort " .. spellInfo.name .. " (" .. elementInfo.name .. ") !")
end)

-- Commande pour définir le niveau magique d'un joueur
concommand.Add("magic_set_level", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: magic_set_level <steamid> <level>")
        return
    end
    
    local targetSteamID = args[1]
    local targetLevel = tonumber(args[2])
    
    if not targetLevel or targetLevel < 1 or targetLevel > 120 then
        ply:ChatPrint("❌ Niveau invalide ! (1-120)")
        return
    end
    
    local target = nil
    for _, p in pairs(player.GetAll()) do
        if p:SteamID() == targetSteamID then
            target = p
            break
        end
    end
    
    if not target then
        ply:ChatPrint("❌ Joueur non trouvé !")
        return
    end
    
    local steamid = target:SteamID()
    if not MAGIC_PLAYERS[steamid] then
        InitializeMagicPlayer(target)
    end
    
    -- Calculer les points de compétence pour ce niveau
    local skillPoints = (targetLevel - 1) * MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL
    MAGIC_PLAYERS[steamid].skillPoints = skillPoints
    
    -- Appliquer les bonus d'intelligence
    ApplyIntelligenceBonus(target)
    
    SaveMagicPlayerData(target)
    
    ply:ChatPrint("✅ " .. target:Name() .. " défini au niveau magique " .. targetLevel)
    target:ChatPrint("🎉 Votre niveau magique a été défini à " .. targetLevel .. " !")
end)

-- Commande pour réinitialiser toutes les données magiques
concommand.Add("magic_resetall", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    -- Supprimer tous les fichiers de données
    local files, _ = file.Find("magic_system/*.txt", "DATA")
    for _, filename in ipairs(files) do
        file.Delete("magic_system/" .. filename)
    end
    
    -- Réinitialiser toutes les données en mémoire
    MAGIC_PLAYERS = {}
    
    -- Réinitialiser tous les joueurs connectés
    for _, p in pairs(player.GetAll()) do
        InitializeMagicPlayer(p)
    end
    
    ply:ChatPrint("✅ Toutes les données magiques ont été réinitialisées !")
    
    -- Notifier tous les joueurs
    for _, p in pairs(player.GetAll()) do
        p:ChatPrint("🔄 Toutes les données magiques ont été réinitialisées par un administrateur !")
    end
end)

-- Commande pour sauvegarder manuellement
concommand.Add("magic_save", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local saved = 0
    for _, p in pairs(player.GetAll()) do
        if IsValid(p) then
            SaveMagicPlayerData(p)
            saved = saved + 1
        end
    end
    
    ply:ChatPrint("✅ " .. saved .. " joueurs sauvegardés !")
end)

-- Commande pour afficher les statistiques détaillées
concommand.Add("magic_detailedstats", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local totalPlayers = 0
    local totalMana = 0
    local totalSkillPoints = 0
    local totalSpells = 0
    local elementStats = {}
    
    for steamid, data in pairs(MAGIC_PLAYERS) do
        totalPlayers = totalPlayers + 1
        totalMana = totalMana + data.mana
        totalSkillPoints = totalSkillPoints + data.skillPoints
        
        -- Compter les sorts par élément
        for element, circles in pairs(data.spells) do
            if not elementStats[element] then
                elementStats[element] = 0
            end
            
            for circle, spells in pairs(circles) do
                for spellIndex, learned in pairs(spells) do
                    if learned then
                        totalSpells = totalSpells + 1
                        elementStats[element] = elementStats[element] + 1
                    end
                end
            end
        end
    end
    
    ply:ChatPrint("=== STATISTIQUES DÉTAILLÉES MAGIE ===")
    ply:ChatPrint("Joueurs enregistrés: " .. totalPlayers)
    ply:ChatPrint("Mana total: " .. totalMana)
    ply:ChatPrint("Points de compétence total: " .. totalSkillPoints)
    ply:ChatPrint("Sorts appris total: " .. totalSpells)
    ply:ChatPrint("=== SORTS PAR ÉLÉMENT ===")
    
    for element, count in pairs(elementStats) do
        local elementInfo = GetElementInfo(element)
        ply:ChatPrint(elementInfo.name .. ": " .. count .. " sorts")
    end
end)

-- Commande pour modifier la configuration en temps réel
concommand.Add("magic_config", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    if not args[1] or not args[2] then
        ply:ChatPrint("Usage: magic_config <setting> <value>")
        ply:ChatPrint("Paramètres disponibles:")
        ply:ChatPrint("- base_mana <number>")
        ply:ChatPrint("- mana_regen_rate <number>")
        ply:ChatPrint("- skill_points_per_level <number>")
        return
    end
    
    local setting = args[1]
    local value = tonumber(args[2])
    
    if not value then
        ply:ChatPrint("❌ Valeur invalide !")
        return
    end
    
    local validSettings = {
        base_mana = "BASE_MANA",
        mana_regen_rate = "MANA_REGEN_RATE",
        skill_points_per_level = "SKILL_POINTS_PER_LEVEL"
    }
    
    if not validSettings[setting] then
        ply:ChatPrint("❌ Paramètre invalide !")
        return
    end
    
    local configKey = validSettings[setting]
    local oldValue = MAGIC_CONFIG[configKey]
    MAGIC_CONFIG[configKey] = value
    
    ply:ChatPrint("✅ " .. setting .. " modifié de " .. oldValue .. " à " .. value)
    
    -- Appliquer les changements si nécessaire
    if setting == "base_mana" then
        for _, p in pairs(player.GetAll()) do
            if IsValid(p) then
                ApplyIntelligenceBonus(p)
            end
        end
    end
end)

-- Commande pour exporter les données
concommand.Add("magic_export", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local exportData = {
        timestamp = os.time(),
        total_players = 0,
        players = {}
    }
    
    for steamid, data in pairs(MAGIC_PLAYERS) do
        exportData.total_players = exportData.total_players + 1
        exportData.players[steamid] = {
            mana = data.mana,
            maxMana = data.maxMana,
            skillPoints = data.skillPoints,
            spells = data.spells
        }
    end
    
    local jsonData = util.TableToJSON(exportData, true)
    file.Write("magic_system/export_" .. os.time() .. ".json", jsonData)
    
    ply:ChatPrint("✅ Données exportées vers magic_system/export_" .. os.time() .. ".json")
end)

-- Commande pour importer des données
concommand.Add("magic_import", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsSuperAdmin() then
        ply:ChatPrint("❌ Vous devez être SuperAdmin !")
        return
    end
    
    if not args[1] then
        ply:ChatPrint("Usage: magic_import <filename>")
        return
    end
    
    local filename = args[1]
    local filePath = "magic_system/" .. filename
    
    if not file.Exists(filePath, "DATA") then
        ply:ChatPrint("❌ Fichier non trouvé !")
        return
    end
    
    local jsonData = file.Read(filePath, "DATA")
    local importData = util.JSONToTable(jsonData)
    
    if not importData or not importData.players then
        ply:ChatPrint("❌ Format de fichier invalide !")
        return
    end
    
    local imported = 0
    for steamid, data in pairs(importData.players) do
        MAGIC_PLAYERS[steamid] = {
            mana = data.mana or MAGIC_CONFIG.BASE_MANA,
            maxMana = data.maxMana or MAGIC_CONFIG.BASE_MANA,
            skillPoints = data.skillPoints or 0,
            spells = data.spells or {
                FIRE = {}, WATER = {}, EARTH = {}, AIR = {}, ICE = {}, LIGHTNING = {}
            },
            lastManaRegen = CurTime(),
            manaRegenDelay = 0,
            activeEffects = {},
            spellCooldowns = {}
        }
        imported = imported + 1
    end
    
    ply:ChatPrint("✅ " .. imported .. " joueurs importés !")
end)

-- Commande pour afficher l'aide des commandes admin
concommand.Add("magic_adminhelp", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    ply:ChatPrint("=== COMMANDES ADMIN MAGIE ===")
    ply:ChatPrint("magic_give_skillpoints <steamid> <amount> - Donner des points de compétence")
    ply:ChatPrint("magic_give_mana <steamid> <amount> - Donner du mana")
    ply:ChatPrint("magic_give_spell <steamid> <element> <circle> <spellIndex> - Donner un sort")
    ply:ChatPrint("magic_set_level <steamid> <level> - Définir le niveau magique")
    ply:ChatPrint("magic_reset <steamid> - Réinitialiser un joueur")
    ply:ChatPrint("magic_resetall - Réinitialiser tout (SuperAdmin)")
    ply:ChatPrint("magic_save - Sauvegarder manuellement")
    ply:ChatPrint("magic_stats - Statistiques du serveur")
    ply:ChatPrint("magic_detailedstats - Statistiques détaillées")
    ply:ChatPrint("magic_config <setting> <value> - Modifier la config (SuperAdmin)")
    ply:ChatPrint("magic_export - Exporter les données")
    ply:ChatPrint("magic_import <filename> - Importer des données (SuperAdmin)")
    ply:ChatPrint("magic_test - Exécuter les tests")
    ply:ChatPrint("magic_adminhelp - Afficher cette aide")
end)

-- Hook pour afficher l'aide admin au démarrage pour les admins
hook.Add("PlayerInitialSpawn", "Magic_AdminHelp", function(ply)
    if ply:IsAdmin() then
        timer.Simple(10, function()
            if IsValid(ply) then
                ply:ChatPrint("💡 Tapez 'magic_adminhelp' pour voir les commandes admin magie")
            end
        end)
    end
end)

print("[Magic System] Commandes administrateur initialisées !")
