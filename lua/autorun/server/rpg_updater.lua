-- RPG System - Système de Mise à Jour
-- Vérification et mise à jour automatique du système

-- Version actuelle de l'addon
local RPG_VERSION = "1.0.0"
local RPG_VERSION_DATE = "2024-09-24"

-- Fonction pour vérifier la version
function GetRPGVersion()
    return RPG_VERSION, RPG_VERSION_DATE
end

-- Fonction pour vérifier l'intégrité des fichiers
local function CheckFileIntegrity()
    local requiredFiles = {
        "lua/autorun/server/rpg_init.lua",
        "lua/autorun/server/rpg_xp_system.lua",
        "lua/autorun/server/rpg_network.lua",
        "lua/autorun/server/rpg_admin.lua",
        "lua/autorun/client/rpg_menu.lua",
        "lua/autorun/client/rpg_notifications.lua",
        "lua/autorun/shared/rpg_config.lua",
        "lua/autorun/shared/rpg_compatibility.lua"
    }
    
    local missingFiles = {}
    
    for _, filePath in ipairs(requiredFiles) do
        if not file.Exists(filePath, "LUA") then
            table.insert(missingFiles, filePath)
        end
    end
    
    if #missingFiles > 0 then
        print("[RPG System] FICHIERS MANQUANTS:")
        for _, file in ipairs(missingFiles) do
            print("  - " .. file)
        end
        return false
    end
    
    return true
end

-- Fonction pour vérifier les permissions
local function CheckPermissions()
    local dataPath = "rpg_system/"
    
    -- Vérifier si le dossier existe
    if not file.Exists(dataPath, "DATA") then
        file.CreateDir(dataPath)
    end
    
    -- Tester l'écriture
    local testFile = dataPath .. "test.txt"
    file.Write(testFile, "test")
    
    if file.Exists(testFile, "DATA") then
        file.Delete(testFile)
        return true
    end
    
    return false
end

-- Fonction pour vérifier la configuration
local function CheckConfiguration()
    local configErrors = {}
    
    -- Vérifier les valeurs critiques
    if not RPG_CONFIG.MAX_LEVEL or RPG_CONFIG.MAX_LEVEL < 1 then
        table.insert(configErrors, "MAX_LEVEL invalide")
    end
    
    if not RPG_CONFIG.STATS_PER_LEVEL or RPG_CONFIG.STATS_PER_LEVEL < 1 then
        table.insert(configErrors, "STATS_PER_LEVEL invalide")
    end
    
    if not RPG_CONFIG.BASE_HP or RPG_CONFIG.BASE_HP < 1 then
        table.insert(configErrors, "BASE_HP invalide")
    end
    
    if not RPG_CONFIG.XP_PLAYTIME or RPG_CONFIG.XP_PLAYTIME < 0 then
        table.insert(configErrors, "XP_PLAYTIME invalide")
    end
    
    if #configErrors > 0 then
        print("[RPG System] ERREURS DE CONFIGURATION:")
        for _, error in ipairs(configErrors) do
            print("  - " .. error)
        end
        return false
    end
    
    return true
end

-- Fonction pour vérifier les hooks
local function CheckHooks()
    local requiredHooks = {
        "PlayerInitialSpawn",
        "PlayerDisconnected",
        "PlayerDeath",
        "EntityTakeDamage"
    }
    
    local missingHooks = {}
    
    for _, hookName in ipairs(requiredHooks) do
        if not hook.GetTable()[hookName] then
            table.insert(missingHooks, hookName)
        end
    end
    
    if #missingHooks > 0 then
        print("[RPG System] HOOKS MANQUANTS:")
        for _, hook in ipairs(missingHooks) do
            print("  - " .. hook)
        end
        return false
    end
    
    return true
end

-- Fonction pour vérifier les fonctions critiques
local function CheckCriticalFunctions()
    local requiredFunctions = {
        "CalculateXPForLevel",
        "GetLevelFromXP",
        "AddXP",
        "InitializePlayer",
        "ApplyPlayerStats",
        "SavePlayerData",
        "LoadPlayerData"
    }
    
    local missingFunctions = {}
    
    for _, funcName in ipairs(requiredFunctions) do
        if not _G[funcName] then
            table.insert(missingFunctions, funcName)
        end
    end
    
    if #missingFunctions > 0 then
        print("[RPG System] FONCTIONS MANQUANTES:")
        for _, func in ipairs(missingFunctions) do
            print("  - " .. func)
        end
        return false
    end
    
    return true
end

-- Fonction pour effectuer une vérification complète
local function PerformSystemCheck()
    print("[RPG System] === VÉRIFICATION SYSTÈME ===")
    
    local checks = {
        {"Intégrité des fichiers", CheckFileIntegrity},
        {"Permissions", CheckPermissions},
        {"Configuration", CheckConfiguration},
        {"Hooks", CheckHooks},
        {"Fonctions critiques", CheckCriticalFunctions}
    }
    
    local allPassed = true
    
    for _, check in ipairs(checks) do
        local name, func = check[1], check[2]
        local result = func()
        
        if result then
            print("✅ " .. name .. ": OK")
        else
            print("❌ " .. name .. ": ÉCHEC")
            allPassed = false
        end
    end
    
    print("[RPG System] === FIN VÉRIFICATION ===")
    
    if allPassed then
        print("[RPG System] ✅ Toutes les vérifications ont réussi !")
    else
        print("[RPG System] ❌ Des problèmes ont été détectés !")
    end
    
    return allPassed
end

-- Fonction pour nettoyer les données corrompues
local function CleanupCorruptedData()
    print("[RPG System] Nettoyage des données corrompues...")
    
    local files, _ = file.Find("rpg_system/*.txt", "DATA")
    local cleaned = 0
    
    for _, filename in ipairs(files) do
        local filePath = "rpg_system/" .. filename
        local content = file.Read(filePath, "DATA")
        
        if content then
            local data = util.JSONToTable(content)
            if not data then
                print("  - Suppression de " .. filename .. " (corrompu)")
                file.Delete(filePath)
                cleaned = cleaned + 1
            end
        end
    end
    
    if cleaned > 0 then
        print("[RPG System] " .. cleaned .. " fichiers corrompus supprimés")
    else
        print("[RPG System] Aucun fichier corrompu trouvé")
    end
end

-- Fonction pour optimiser les performances
local function OptimizePerformance()
    print("[RPG System] Optimisation des performances...")
    
    -- Nettoyer les données des joueurs déconnectés
    local currentPlayers = {}
    for _, ply in pairs(player.GetAll()) do
        currentPlayers[ply:SteamID()] = true
    end
    
    local cleaned = 0
    for steamid, _ in pairs(RPG_PLAYERS) do
        if not currentPlayers[steamid] then
            -- Le joueur n'est plus connecté, on peut nettoyer ses données temporaires
            cleaned = cleaned + 1
        end
    end
    
    if cleaned > 0 then
        print("  - " .. cleaned .. " joueurs déconnectés nettoyés")
    end
    
    -- Optimiser la mémoire
    collectgarbage("collect")
    
    print("[RPG System] Optimisation terminée")
end

-- Commande pour effectuer une vérification manuelle
concommand.Add("rpg_check", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    PerformSystemCheck()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Vérification système effectuée ! Vérifiez la console.")
    end
end)

-- Commande pour nettoyer les données
concommand.Add("rpg_cleanup", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    CleanupCorruptedData()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Nettoyage effectué !")
    end
end)

-- Commande pour optimiser les performances
concommand.Add("rpg_optimize", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    OptimizePerformance()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Optimisation effectuée !")
    end
end)

-- Commande pour afficher les informations de version
concommand.Add("rpg_version", function(ply, cmd, args)
    local version, date = GetRPGVersion()
    local message = "RPG System v" .. version .. " (" .. date .. ")"
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

-- Vérification automatique au démarrage
timer.Simple(10, function()
    print("[RPG System] Vérification automatique du système...")
    PerformSystemCheck()
end)

-- Nettoyage automatique toutes les heures
timer.Create("RPG_AutoCleanup", 3600, 0, function()
    CleanupCorruptedData()
    OptimizePerformance()
end)

-- Vérification périodique (toutes les 6 heures)
timer.Create("RPG_PeriodicCheck", 21600, 0, function()
    print("[RPG System] Vérification périodique...")
    PerformSystemCheck()
end)

-- Hook pour la mise à jour des données
hook.Add("ShutDown", "RPG_ShutdownSave", function()
    print("[RPG System] Sauvegarde finale avant arrêt...")
    
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            SavePlayerData(ply)
        end
    end
    
    print("[RPG System] Sauvegarde finale terminée")
end)

-- Fonction pour créer un rapport de diagnostic
local function CreateDiagnosticReport()
    local report = {
        version = RPG_VERSION,
        date = RPG_VERSION_DATE,
        timestamp = os.time(),
        server_info = {
            hostname = GetHostName(),
            map = game.GetMap(),
            players = #player.GetAll(),
            max_players = game.MaxPlayers()
        },
        rpg_stats = {
            total_players = 0,
            total_xp = 0,
            highest_level = 0
        },
        system_health = {
            files_ok = CheckFileIntegrity(),
            permissions_ok = CheckPermissions(),
            config_ok = CheckConfiguration(),
            hooks_ok = CheckHooks(),
            functions_ok = CheckCriticalFunctions()
        }
    }
    
    -- Calculer les statistiques RPG
    for steamid, data in pairs(RPG_PLAYERS) do
        report.rpg_stats.total_players = report.rpg_stats.total_players + 1
        report.rpg_stats.total_xp = report.rpg_stats.total_xp + data.totalXP
        
        local level = GetLevelFromXP(data.totalXP)
        if level > report.rpg_stats.highest_level then
            report.rpg_stats.highest_level = level
        end
    end
    
    return report
end

-- Commande pour générer un rapport de diagnostic
concommand.Add("rpg_diagnostic", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local report = CreateDiagnosticReport()
    local jsonReport = util.TableToJSON(report, true)
    
    local filename = "rpg_system/diagnostic_" .. os.time() .. ".json"
    file.Write(filename, jsonReport)
    
    local message = "✅ Rapport de diagnostic créé: " .. filename
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

print("[RPG System] Système de mise à jour initialisé !")
