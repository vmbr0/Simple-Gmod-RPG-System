-- Magic System - Test Final
-- Test complet du système magique

-- Fonction pour tester l'intégration complète
local function TestCompleteIntegration()
    print("[Magic Final Test] === TEST D'INTÉGRATION COMPLÈTE ===")
    
    -- Test 1: Vérifier la configuration
    print("Test 1: Configuration...")
    if not MAGIC_CONFIG then
        print("  ❌ MAGIC_CONFIG non défini")
        return false
    end
    if not MAGIC_SPELLS then
        print("  ❌ MAGIC_SPELLS non défini")
        return false
    end
    print("  ✅ Configuration OK")
    
    -- Test 2: Vérifier les fonctions critiques
    print("Test 2: Fonctions critiques...")
    local criticalFunctions = {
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
    
    for _, funcName in ipairs(criticalFunctions) do
        if not _G[funcName] then
            print("  ❌ Fonction " .. funcName .. " manquante")
            return false
        end
    end
    print("  ✅ Fonctions critiques OK")
    
    -- Test 3: Vérifier les sorts
    print("Test 3: Sorts...")
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    local totalSpells = 0
    
    for _, element in ipairs(elements) do
        if not MAGIC_SPELLS[element] then
            print("  ❌ Sorts pour " .. element .. " manquants")
            return false
        end
        
        for circle = 1, 7 do
            if not MAGIC_SPELLS[element][circle] then
                print("  ❌ Sorts pour " .. element .. " Cercle " .. circle .. " manquants")
                return false
            end
            
            for i, spell in ipairs(MAGIC_SPELLS[element][circle]) do
                totalSpells = totalSpells + 1
                
                if not spell.name or not spell.mana_cost or not spell.description or not spell.effect or not spell.power then
                    print("  ❌ Sort invalide: " .. element .. " Cercle " .. circle .. " Index " .. i)
                    return false
                end
            end
        end
    end
    
    if totalSpells ~= 84 then
        print("  ❌ Nombre de sorts incorrect: " .. totalSpells .. " (attendu: 84)")
        return false
    end
    print("  ✅ Sorts OK (" .. totalSpells .. " sorts)")
    
    -- Test 4: Vérifier les cercles
    print("Test 4: Cercles...")
    for circle = 1, 7 do
        local circleInfo = GetCircleInfo(circle)
        if not circleInfo then
            print("  ❌ Cercle " .. circle .. " manquant")
            return false
        end
        
        if not circleInfo.level_required or not circleInfo.mana_multiplier or not circleInfo.power_multiplier then
            print("  ❌ Cercle " .. circle .. " invalide")
            return false
        end
    end
    print("  ✅ Cercles OK")
    
    -- Test 5: Vérifier les éléments
    print("Test 5: Éléments...")
    for _, element in ipairs(elements) do
        local elementInfo = GetElementInfo(element)
        if not elementInfo then
            print("  ❌ Élément " .. element .. " manquant")
            return false
        end
        
        if not elementInfo.name or not elementInfo.color or not elementInfo.icon then
            print("  ❌ Élément " .. element .. " invalide")
            return false
        end
    end
    print("  ✅ Éléments OK")
    
    -- Test 6: Vérifier la compatibilité RPG
    print("Test 6: Compatibilité RPG...")
    if not _G.RPG_CONFIG then
        print("  ⚠️ Système RPG non détecté - fonctionnalités limitées")
    else
        print("  ✅ Système RPG détecté")
    end
    
    -- Test 7: Vérifier les permissions
    print("Test 7: Permissions...")
    local dataPath = "magic_system/"
    if not file.Exists(dataPath, "DATA") then
        file.CreateDir(dataPath)
    end
    
    local testFile = dataPath .. "test.txt"
    file.Write(testFile, "test")
    
    if file.Exists(testFile, "DATA") then
        file.Delete(testFile)
        print("  ✅ Permissions OK")
    else
        print("  ❌ Permissions insuffisantes")
        return false
    end
    
    -- Test 8: Vérifier les messages réseau
    print("Test 8: Messages réseau...")
    local networkStrings = {
        "Magic_RequestData",
        "Magic_SendData",
        "Magic_LearnSpell",
        "Magic_CastSpell",
        "Magic_Notification"
    }
    
    for _, netString in ipairs(networkStrings) do
        if not util.NetworkStringToID(netString) then
            print("  ❌ Message réseau " .. netString .. " manquant")
            return false
        end
    end
    print("  ✅ Messages réseau OK")
    
    -- Test 9: Vérifier les commandes
    print("Test 9: Commandes...")
    local commands = {
        "magic_learn_spell",
        "magic_cast_spell",
        "magic_stats",
        "magic_test",
        "magic_version"
    }
    
    for _, cmd in ipairs(commands) do
        if not concommand.GetTable()[cmd] then
            print("  ❌ Commande " .. cmd .. " manquante")
            return false
        end
    end
    print("  ✅ Commandes OK")
    
    -- Test 10: Vérifier les timers
    print("Test 10: Timers...")
    local timers = {
        "Magic_ManaRegen",
        "Magic_AutoSave",
        "Magic_AutoCleanup"
    }
    
    for _, timerName in ipairs(timers) do
        if not timer.Exists(timerName) then
            print("  ❌ Timer " .. timerName .. " manquant")
            return false
        end
    end
    print("  ✅ Timers OK")
    
    print("[Magic Final Test] === TEST D'INTÉGRATION TERMINÉ ===")
    print("✅ Tous les tests ont réussi ! Le système magique est prêt à l'emploi.")
    
    return true
end

-- Fonction pour tester les performances
local function TestPerformance()
    print("[Magic Final Test] === TEST DE PERFORMANCE ===")
    
    local startTime = SysTime()
    
    -- Test de création de joueurs
    local testPlayers = {}
    for i = 1, 100 do
        testPlayers[i] = {
            steamid = "STEAM_0:1:" .. i,
            mana = 100,
            maxMana = 100,
            skillPoints = 10,
            spells = {
                FIRE = {[1] = {[1] = true}},
                WATER = {[1] = {[1] = true}},
                EARTH = {[1] = {[1] = true}},
                AIR = {[1] = {[1] = true}},
                ICE = {[1] = {[1] = true}},
                LIGHTNING = {[1] = {[1] = true}}
            }
        }
    end
    
    local creationTime = SysTime() - startTime
    print("Création de 100 joueurs: " .. math.Round(creationTime * 1000, 2) .. "ms")
    
    -- Test de sauvegarde
    startTime = SysTime()
    for i = 1, 100 do
        local jsonData = util.TableToJSON(testPlayers[i], true)
        file.Write("magic_system/test_" .. i .. ".txt", jsonData)
    end
    
    local saveTime = SysTime() - startTime
    print("Sauvegarde de 100 joueurs: " .. math.Round(saveTime * 1000, 2) .. "ms")
    
    -- Test de chargement
    startTime = SysTime()
    for i = 1, 100 do
        local jsonData = file.Read("magic_system/test_" .. i .. ".txt", "DATA")
        local data = util.JSONToTable(jsonData)
    end
    
    local loadTime = SysTime() - startTime
    print("Chargement de 100 joueurs: " .. math.Round(loadTime * 1000, 2) .. "ms")
    
    -- Nettoyage
    for i = 1, 100 do
        file.Delete("magic_system/test_" .. i .. ".txt")
    end
    
    print("[Magic Final Test] === TEST DE PERFORMANCE TERMINÉ ===")
end

-- Fonction pour tester la stabilité
local function TestStability()
    print("[Magic Final Test] === TEST DE STABILITÉ ===")
    
    -- Test de gestion d'erreurs
    local function TestErrorHandling()
        -- Test avec des paramètres invalides
        local result1 = LearnSpell(nil, "INVALID", 999, 999)
        if result1 then
            print("  ❌ LearnSpell n'a pas géré les paramètres invalides")
            return false
        end
        
        local result2 = CastSpell(nil, "INVALID", 999, 999)
        if result2 then
            print("  ❌ CastSpell n'a pas géré les paramètres invalides")
            return false
        end
        
        local result3 = GetSpellInfo("INVALID", 999, 999)
        if result3 then
            print("  ❌ GetSpellInfo n'a pas géré les paramètres invalides")
            return false
        end
        
        print("  ✅ Gestion d'erreurs OK")
        return true
    end
    
    -- Test de limites
    local function TestLimits()
        -- Test des limites de mana
        if MAGIC_CONFIG.BASE_MANA < 1 or MAGIC_CONFIG.BASE_MANA > 10000 then
            print("  ❌ Limite de mana invalide")
            return false
        end
        
        -- Test des limites de sorts
        local totalSpells = 0
        for element, circles in pairs(MAGIC_SPELLS) do
            for circle, spells in pairs(circles) do
                totalSpells = totalSpells + #spells
            end
        end
        
        if totalSpells > 1000 then
            print("  ❌ Trop de sorts: " .. totalSpells)
            return false
        end
        
        print("  ✅ Limites OK")
        return true
    end
    
    -- Test de cohérence
    local function TestConsistency()
        -- Vérifier que tous les cercles ont des sorts
        for element, circles in pairs(MAGIC_SPELLS) do
            for circle = 1, 7 do
                if not circles[circle] or #circles[circle] == 0 then
                    print("  ❌ Cercle " .. circle .. " de " .. element .. " vide")
                    return false
                end
            end
        end
        
        -- Vérifier que tous les éléments ont des sorts
        for element, circles in pairs(MAGIC_SPELLS) do
            local elementSpells = 0
            for circle, spells in pairs(circles) do
                elementSpells = elementSpells + #spells
            end
            
            if elementSpells == 0 then
                print("  ❌ Élément " .. element .. " sans sorts")
                return false
            end
        end
        
        print("  ✅ Cohérence OK")
        return true
    end
    
    local success = true
    success = success and TestErrorHandling()
    success = success and TestLimits()
    success = success and TestConsistency()
    
    if success then
        print("[Magic Final Test] === TEST DE STABILITÉ TERMINÉ ===")
        print("✅ Tous les tests de stabilité ont réussi !")
    else
        print("[Magic Final Test] === TEST DE STABILITÉ TERMINÉ ===")
        print("❌ Des problèmes de stabilité ont été détectés !")
    end
    
    return success
end

-- Commande pour exécuter tous les tests
concommand.Add("magic_final_test", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    print("[Magic Final Test] === DÉBUT DES TESTS FINAUX ===")
    
    local success = true
    success = success and TestCompleteIntegration()
    success = success and TestStability()
    
    if success then
        TestPerformance()
        print("[Magic Final Test] === TOUS LES TESTS ONT RÉUSSI ===")
        print("🎉 Le système magique est prêt à l'emploi !")
        
        if IsValid(ply) then
            ply:ChatPrint("✅ Tests finaux réussis ! Le système magique est opérationnel.")
        end
    else
        print("[Magic Final Test] === CERTAINS TESTS ONT ÉCHOUÉ ===")
        print("❌ Le système magique nécessite des corrections.")
        
        if IsValid(ply) then
            ply:ChatPrint("❌ Tests finaux échoués ! Vérifiez la console pour plus de détails.")
        end
    end
end)

-- Exécuter les tests automatiquement au démarrage
timer.Simple(10, function()
    print("[Magic Final Test] Exécution des tests automatiques...")
    
    if TestCompleteIntegration() then
        print("[Magic Final Test] ✅ Système magique opérationnel !")
    else
        print("[Magic Final Test] ❌ Problèmes détectés dans le système magique !")
    end
end)

-- Fonction pour afficher le résumé final
local function ShowFinalSummary()
    print("=== RÉSUMÉ FINAL DU SYSTÈME MAGIQUE ===")
    print("Version: 1.0.0")
    print("Date: 2024-09-24")
    print("Éléments: 6 (Feu, Eau, Pierre, Vent, Glace, Foudre)")
    print("Cercles: 7 par élément")
    print("Sorts: 84 au total")
    print("Fonctionnalités:")
    print("  - Système de mana et régénération")
    print("  - Arbre de compétences")
    print("  - Interface utilisateur")
    print("  - Effets visuels et sonores")
    print("  - Sauvegarde automatique")
    print("  - Commandes administrateur")
    print("  - Tests et validation")
    print("  - Compatibilité RPG")
    print("  - Documentation complète")
    print("=== FIN DU RÉSUMÉ ===")
end

-- Afficher le résumé au démarrage
timer.Simple(5, ShowFinalSummary)

print("[Magic Final Test] Système de tests finaux initialisé !")
