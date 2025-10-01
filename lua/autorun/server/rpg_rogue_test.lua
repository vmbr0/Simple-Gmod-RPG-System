-- Test du Système de Voleur
-- Vérification du bon fonctionnement du système de voleur

-- Fonction de test principale
function TestRogueSystem()
    print("🧪 [TEST] Début des tests du système de voleur...")
    
    -- Test 1: Configuration des techniques
    TestRogueTechniques()
    
    -- Test 2: Système de progression
    TestRogueProgression()
    
    -- Test 3: Intégration avec le deck
    TestRogueDeckIntegration()
    
    -- Test 4: Restrictions de classe
    TestRogueRestrictions()
    
    print("✅ [TEST] Tests du système de voleur terminés !")
end

-- Test des techniques de voleur
function TestRogueTechniques()
    print("🔍 [TEST] Test des techniques de voleur...")
    
    -- Vérifier que les courants existent
    if not RPG_ROGUE_SYSTEM or not RPG_ROGUE_SYSTEM.CURRENTS then
        print("❌ [TEST] Erreur: Configuration des courants manquante !")
        return false
    end
    
    local currents = RPG_ROGUE_SYSTEM.CURRENTS
    if not currents.ombre or not currents.faucon or not currents.eclair then
        print("❌ [TEST] Erreur: Courants de voleur manquants !")
        return false
    end
    
    print("✅ [TEST] Courants de voleur: " .. currents.ombre.name .. ", " .. currents.faucon.name .. ", " .. currents.eclair.name)
    
    -- Vérifier les étapes
    if not RPG_ROGUE_SYSTEM.SHADOW_STEPS then
        print("❌ [TEST] Erreur: Configuration des étapes manquante !")
        return false
    end
    
    local steps = RPG_ROGUE_SYSTEM.SHADOW_STEPS
    if not steps[1] or not steps[7] then
        print("❌ [TEST] Erreur: Étapes du Flux d'Ombre manquantes !")
        return false
    end
    
    print("✅ [TEST] Étapes du Flux d'Ombre: " .. steps[1].name .. " à " .. steps[7].name)
    
    -- Vérifier quelques techniques
    local ombreTech = GetRogueTechnique("ombre", 1, "pas_ombre")
    if not ombreTech then
        print("❌ [TEST] Erreur: Technique Ombre manquante !")
        return false
    end
    
    print("✅ [TEST] Technique Ombre: " .. ombreTech.name .. " (Coût: " .. ombreTech.ether_cost .. " éther)")
    
    local fauconTech = GetRogueTechnique("faucon", 1, "detection_immediate")
    if not fauconTech then
        print("❌ [TEST] Erreur: Technique Faucon manquante !")
        return false
    end
    
    print("✅ [TEST] Technique Faucon: " .. fauconTech.name .. " (Coût: " .. fauconTech.ether_cost .. " éther)")
    
    local eclairTech = GetRogueTechnique("eclair", 1, "dash_rapide")
    if not eclairTech then
        print("❌ [TEST] Erreur: Technique Éclair manquante !")
        return false
    end
    
    print("✅ [TEST] Technique Éclair: " .. eclairTech.name .. " (Coût: " .. eclairTech.ether_cost .. " éther)")
    
    return true
end

-- Test du système de progression
function TestRogueProgression()
    print("📈 [TEST] Test du système de progression...")
    
    -- Créer un joueur de test
    local testPly = {
        SteamID = function() return "TEST_PLAYER" end,
        ChatPrint = function(self, msg) print("💬 [TEST PLAYER] " .. msg) end
    }
    
    -- Simuler des données de personnage
    testPly.RPG_CurrentCharacterSlot = 1
    testPly.character = {
        class = "voleur",
        level = 25,
        name = "TestVoleur"
    }
    
    -- Simuler des données de voleur
    RPG_ROGUE_PLAYERS = RPG_ROGUE_PLAYERS or {}
    RPG_ROGUE_PLAYERS["TEST_PLAYER"] = {
        selected_current = "ombre",
        current_step = 2,
        shadow_flux = 4,
        learned_techniques = {
            ombre = { pas_ombre = true, sens_mouvement = true },
            faucon = {},
            eclair = {}
        }
    }
    
    -- Test de sélection de courant
    local success = SelectRogueCurrent(testPly, "ombre")
    if not success then
        print("❌ [TEST] Erreur: Impossible de sélectionner le courant Ombre !")
        return false
    end
    
    print("✅ [TEST] Courant Ombre sélectionné avec succès")
    
    -- Test d'apprentissage de technique
    local learnSuccess = LearnRogueTechnique(testPly, "ombre", "invisibilite_fugace", 2)
    if not learnSuccess then
        print("❌ [TEST] Erreur: Impossible d'apprendre la technique d'invisibilité !")
        return false
    end
    
    print("✅ [TEST] Technique d'invisibilité apprise avec succès")
    
    -- Test de vérification des techniques apprises
    local rogueData = GetPlayerRogueData(testPly)
    if not rogueData or not rogueData.learned_techniques.ombre.invisibilite_fugace then
        print("❌ [TEST] Erreur: Technique non sauvegardée !")
        return false
    end
    
    print("✅ [TEST] Technique sauvegardée correctement")
    
    return true
end

-- Test de l'intégration avec le deck
function TestRogueDeckIntegration()
    print("🎴 [TEST] Test de l'intégration avec le deck...")
    
    -- Créer un joueur de test
    local testPly = {
        SteamID = function() return "TEST_PLAYER" end,
        ChatPrint = function(self, msg) print("💬 [TEST PLAYER] " .. msg) end
    }
    
    testPly.RPG_CurrentCharacterSlot = 1
    testPly.character = {
        class = "voleur",
        level = 25,
        name = "TestVoleur"
    }
    
    -- Simuler des données de voleur
    RPG_ROGUE_PLAYERS = RPG_ROGUE_PLAYERS or {}
    RPG_ROGUE_PLAYERS["TEST_PLAYER"] = {
        selected_current = "ombre",
        current_step = 2,
        shadow_flux = 2,
        learned_techniques = {
            ombre = { pas_ombre = true, invisibilite_fugace = true },
            faucon = {},
            eclair = {}
        }
    }
    
    -- Test d'accès au deck
    local canUseDeck = CanRogueUseDeck(testPly)
    if not canUseDeck then
        print("❌ [TEST] Erreur: Le voleur ne peut pas utiliser le deck !")
        return false
    end
    
    print("✅ [TEST] Accès au deck confirmé pour le voleur")
    
    -- Test des techniques disponibles
    local availableTechs = GetRogueAvailableTechniques(testPly)
    local techCount = 0
    for _ in pairs(availableTechs) do techCount = techCount + 1 end
    
    if techCount == 0 then
        print("❌ [TEST] Erreur: Aucune technique disponible pour le deck !")
        return false
    end
    
    print("✅ [TEST] " .. techCount .. " techniques disponibles pour le deck")
    
    -- Test d'exécution de technique
    local executeSuccess = ExecuteRogueTechnique(testPly, "pas_ombre", "ombre")
    if not executeSuccess then
        print("❌ [TEST] Erreur: Impossible d'exécuter la technique !")
        return false
    end
    
    print("✅ [TEST] Technique exécutée avec succès")
    
    return true
end

-- Test des restrictions de classe
function TestRogueRestrictions()
    print("🔒 [TEST] Test des restrictions de classe...")
    
    -- Créer un joueur de test voleur
    local testRogue = {
        SteamID = function() return "TEST_ROGUE" end,
        ChatPrint = function(self, msg) print("💬 [TEST ROGUE] " .. msg) end
    }
    
    testRogue.RPG_CurrentCharacterSlot = 1
    testRogue.character = {
        class = "voleur",
        level = 25,
        name = "TestVoleur"
    }
    
    -- Créer un joueur de test mage
    local testMage = {
        SteamID = function() return "TEST_MAGE" end,
        ChatPrint = function(self, msg) print("💬 [TEST MAGE] " .. msg) end
    }
    
    testMage.RPG_CurrentCharacterSlot = 1
    testMage.character = {
        class = "mage",
        level = 25,
        name = "TestMage"
    }
    
    -- Test d'accès au système de voleur
    local rogueAccess, rogueMsg = CheckRogueSystemAccess(testRogue, "rogue")
    if not rogueAccess then
        print("❌ [TEST] Erreur: Le voleur n'a pas accès au système de voleur !")
        return false
    end
    
    print("✅ [TEST] Accès au système de voleur confirmé pour le voleur")
    
    -- Test de restriction pour le mage
    local mageAccess, mageMsg = CheckRogueSystemAccess(testMage, "rogue")
    if mageAccess then
        print("❌ [TEST] Erreur: Le mage a accès au système de voleur !")
        return false
    end
    
    print("✅ [TEST] Restriction confirmée: " .. mageMsg)
    
    -- Test d'accès au menu de voleur
    local menuAccess = CheckRogueMenuAccess(testRogue)
    if not menuAccess then
        print("❌ [TEST] Erreur: Le voleur n'a pas accès au menu !")
        return false
    end
    
    print("✅ [TEST] Accès au menu de voleur confirmé")
    
    local mageMenuAccess = CheckRogueMenuAccess(testMage)
    if mageMenuAccess then
        print("❌ [TEST] Erreur: Le mage a accès au menu de voleur !")
        return false
    end
    
    print("✅ [TEST] Restriction du menu confirmée pour le mage")
    
    return true
end

-- Commande de test
concommand.Add("rogue_test_system", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    TestRogueSystem()
    
    if IsValid(ply) then
        ply:ChatPrint("🧪 Tests du système de voleur terminés ! Vérifiez la console.")
    else
        print("🧪 Tests du système de voleur terminés !")
    end
end)

-- Test automatique au chargement
timer.Simple(5, function()
    print("🧪 [AUTO-TEST] Lancement automatique des tests du système de voleur...")
    TestRogueSystem()
end)

print("[RPG Rogue Test] Système de test de voleur chargé !")
