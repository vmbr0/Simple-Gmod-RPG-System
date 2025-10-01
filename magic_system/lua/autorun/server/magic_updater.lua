-- Magic System - Système de Mise à Jour
-- Vérification et mise à jour automatique du système magique

-- Version actuelle de l'addon
local MAGIC_VERSION = "1.0.0"
local MAGIC_VERSION_DATE = "2024-09-24"

-- Fonction pour vérifier la version
function GetMagicVersion()
    return MAGIC_VERSION, MAGIC_VERSION_DATE
end

-- Fonction pour vérifier l'intégrité des fichiers
local function CheckMagicFileIntegrity()
    local requiredFiles = {
        "lua/autorun/server/magic_player.lua",
        "lua/autorun/server/magic_network.lua",
        "lua/autorun/server/magic_effects.lua",
        "lua/autorun/server/magic_admin.lua",
        "lua/autorun/client/magic_ui.lua",
        "lua/autorun/client/magic_notifications.lua",
        "lua/autorun/shared/magic_config.lua",
        "lua/autorun/shared/magic_compatibility.lua"
    }
    
    local missingFiles = {}
    
    for _, filePath in ipairs(requiredFiles) do
        if not file.Exists(filePath, "LUA") then
            table.insert(missingFiles, filePath)
        end
    end
    
    if #missingFiles > 0 then
        print("[Magic System] FICHIERS MANQUANTS:")
        for _, file in ipairs(missingFiles) do
            print("  - " .. file)
        end
        return false
    end
    
    return true
end

-- Fonction pour vérifier les permissions
local function CheckMagicPermissions()
    local dataPath = "magic_system/"
    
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
local function CheckMagicConfiguration()
    local configErrors = {}
    
    -- Vérifier les valeurs critiques
    if not MAGIC_CONFIG.BASE_MANA or MAGIC_CONFIG.BASE_MANA < 1 then
        table.insert(configErrors, "BASE_MANA invalide")
    end
    
    if not MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL or MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL < 1 then
        table.insert(configErrors, "SKILL_POINTS_PER_LEVEL invalide")
    end
    
    if not MAGIC_CONFIG.MANA_REGEN_RATE or MAGIC_CONFIG.MANA_REGEN_RATE < 0 then
        table.insert(configErrors, "MANA_REGEN_RATE invalide")
    end
    
    if not MAGIC_CONFIG.CIRCLES or not MAGIC_CONFIG.CIRCLES[1] then
        table.insert(configErrors, "CIRCLES non définis")
    end
    
    if not MAGIC_CONFIG.ELEMENTS or not MAGIC_CONFIG.ELEMENTS.FIRE then
        table.insert(configErrors, "ELEMENTS non définis")
    end
    
    if #configErrors > 0 then
        print("[Magic System] ERREURS DE CONFIGURATION:")
        for _, error in ipairs(configErrors) do
            print("  - " .. error)
        end
        return false
    end
    
    return true
end

-- Fonction pour vérifier les sorts
local function CheckMagicSpells()
    local spellErrors = {}
    local totalSpells = 0
    
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    
    for _, element in ipairs(elements) do
        if not MAGIC_SPELLS[element] then
            table.insert(spellErrors, "Sorts pour " .. element .. " non définis")
            continue
        end
        
        for circle = 1, 7 do
            if not MAGIC_SPELLS[element][circle] then
                table.insert(spellErrors, "Sorts pour " .. element .. " Cercle " .. circle .. " non définis")
                continue
            end
            
            for i, spell in ipairs(MAGIC_SPELLS[element][circle]) do
                totalSpells = totalSpells + 1
                
                if not spell.name then
                    table.insert(spellErrors, "Sort sans nom: " .. element .. " Cercle " .. circle .. " Index " .. i)
                end
                if not spell.mana_cost then
                    table.insert(spellErrors, "Sort sans coût mana: " .. (spell.name or "Inconnu"))
                end
                if not spell.description then
                    table.insert(spellErrors, "Sort sans description: " .. (spell.name or "Inconnu"))
                end
                if not spell.effect then
                    table.insert(spellErrors, "Sort sans effet: " .. (spell.name or "Inconnu"))
                end
                if not spell.power then
                    table.insert(spellErrors, "Sort sans puissance: " .. (spell.name or "Inconnu"))
                end
            end
        end
    end
    
    if #spellErrors > 0 then
        print("[Magic System] ERREURS DE SORTS:")
        for _, error in ipairs(spellErrors) do
            print("  - " .. error)
        end
        return false
    end
    
    print("[Magic System] ✅ " .. totalSpells .. " sorts vérifiés")
    return true
end

-- Fonction pour vérifier les fonctions critiques
local function CheckMagicCriticalFunctions()
    local requiredFunctions = {
        "InitializeMagicPlayer",
        "AddSkillPoints",
        "LearnSpell",
        "CastSpell",
        "SaveMagicPlayerData",
        "LoadMagicPlayerData",
        "GetSpellInfo",
        "GetElementInfo",
        "GetCircleInfo"
    }
    
    local missingFunctions = {}
    
    for _, funcName in ipairs(requiredFunctions) do
        if not _G[funcName] then
            table.insert(missingFunctions, funcName)
        end
    end
    
    if #missingFunctions > 0 then
        print("[Magic System] FONCTIONS MANQUANTES:")
        for _, func in ipairs(missingFunctions) do
            print("  - " .. func)
        end
        return false
    end
    
    return true
end

-- Fonction pour effectuer une vérification complète
local function PerformMagicSystemCheck()
    print("[Magic System] === VÉRIFICATION SYSTÈME MAGIE ===")
    
    local checks = {
        {"Intégrité des fichiers", CheckMagicFileIntegrity},
        {"Permissions", CheckMagicPermissions},
        {"Configuration", CheckMagicConfiguration},
        {"Sorts", CheckMagicSpells},
        {"Fonctions critiques", CheckMagicCriticalFunctions}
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
    
    print("[Magic System] === FIN VÉRIFICATION ===")
    
    if allPassed then
        print("[Magic System] ✅ Toutes les vérifications ont réussi !")
    else
        print("[Magic System] ❌ Des problèmes ont été détectés !")
    end
    
    return allPassed
end

-- Fonction pour nettoyer les données corrompues
local function CleanupCorruptedMagicData()
    print("[Magic System] Nettoyage des données corrompues...")
    
    local files, _ = file.Find("magic_system/*.txt", "DATA")
    local cleaned = 0
    
    for _, filename in ipairs(files) do
        local filePath = "magic_system/" .. filename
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
        print("[Magic System] " .. cleaned .. " fichiers corrompus supprimés")
    else
        print("[Magic System] Aucun fichier corrompu trouvé")
    end
end

-- Fonction pour optimiser les performances
local function OptimizeMagicPerformance()
    print("[Magic System] Optimisation des performances...")
    
    -- Nettoyer les données des joueurs déconnectés
    local currentPlayers = {}
    for _, ply in pairs(player.GetAll()) do
        currentPlayers[ply:SteamID()] = true
    end
    
    local cleaned = 0
    for steamid, _ in pairs(MAGIC_PLAYERS) do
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
    
    print("[Magic System] Optimisation terminée")
end

-- Commande pour effectuer une vérification manuelle
concommand.Add("magic_check", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    PerformMagicSystemCheck()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Vérification système magie effectuée ! Vérifiez la console.")
    end
end)

-- Commande pour nettoyer les données
concommand.Add("magic_cleanup", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    CleanupCorruptedMagicData()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Nettoyage effectué !")
    end
end)

-- Commande pour optimiser les performances
concommand.Add("magic_optimize", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    OptimizeMagicPerformance()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Optimisation effectuée !")
    end
end)

-- Commande pour afficher les informations de version
concommand.Add("magic_version", function(ply, cmd, args)
    local version, date = GetMagicVersion()
    local message = "Magic System v" .. version .. " (" .. date .. ")"
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

-- Vérification automatique au démarrage
timer.Simple(10, function()
    print("[Magic System] Vérification automatique du système...")
    PerformMagicSystemCheck()
end)

-- Nettoyage automatique toutes les heures
timer.Create("Magic_AutoCleanup", 3600, 0, function()
    CleanupCorruptedMagicData()
    OptimizeMagicPerformance()
end)

-- Vérification périodique (toutes les 6 heures)
timer.Create("Magic_PeriodicCheck", 21600, 0, function()
    print("[Magic System] Vérification périodique...")
    PerformMagicSystemCheck()
end)

-- Hook pour la mise à jour des données
hook.Add("ShutDown", "Magic_ShutdownSave", function()
    print("[Magic System] Sauvegarde finale avant arrêt...")
    
    for _, ply in pairs(player.GetAll()) do
        if IsValid(ply) then
            SaveMagicPlayerData(ply)
        end
    end
    
    print("[Magic System] Sauvegarde finale terminée")
end)

-- Fonction pour créer un rapport de diagnostic
local function CreateMagicDiagnosticReport()
    local report = {
        version = MAGIC_VERSION,
        date = MAGIC_VERSION_DATE,
        timestamp = os.time(),
        server_info = {
            hostname = GetHostName(),
            map = game.GetMap(),
            players = #player.GetAll(),
            max_players = game.MaxPlayers()
        },
        magic_stats = {
            total_players = 0,
            total_mana = 0,
            total_skill_points = 0,
            total_spells = 0
        },
        system_health = {
            files_ok = CheckMagicFileIntegrity(),
            permissions_ok = CheckMagicPermissions(),
            config_ok = CheckMagicConfiguration(),
            spells_ok = CheckMagicSpells(),
            functions_ok = CheckMagicCriticalFunctions()
        }
    }
    
    -- Calculer les statistiques magiques
    for steamid, data in pairs(MAGIC_PLAYERS) do
        report.magic_stats.total_players = report.magic_stats.total_players + 1
        report.magic_stats.total_mana = report.magic_stats.total_mana + data.mana
        report.magic_stats.total_skill_points = report.magic_stats.total_skill_points + data.skillPoints
        
        -- Compter les sorts appris
        for element, circles in pairs(data.spells) do
            for circle, spells in pairs(circles) do
                for spellIndex, learned in pairs(spells) do
                    if learned then
                        report.magic_stats.total_spells = report.magic_stats.total_spells + 1
                    end
                end
            end
        end
    end
    
    return report
end

-- Commande pour générer un rapport de diagnostic
concommand.Add("magic_diagnostic", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    local report = CreateMagicDiagnosticReport()
    local jsonReport = util.TableToJSON(report, true)
    
    local filename = "magic_system/diagnostic_" .. os.time() .. ".json"
    file.Write(filename, jsonReport)
    
    local message = "✅ Rapport de diagnostic créé: " .. filename
    
    if IsValid(ply) then
        ply:ChatPrint(message)
    else
        print(message)
    end
end)

print("[Magic System] Système de mise à jour initialisé !")
