-- Magic System - Tests et Validation
-- Fichier de test pour vérifier le bon fonctionnement du système magique

-- Fonction pour tester la configuration
local function TestMagicConfiguration()
    print("[Magic Test] Test de la configuration...")
    
    -- Vérifier les éléments
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    for _, element in ipairs(elements) do
        local elementInfo = GetElementInfo(element)
        if elementInfo then
            print("  ✅ Élément " .. element .. ": " .. elementInfo.name)
        else
            print("  ❌ Élément " .. element .. " non trouvé")
        end
    end
    
    -- Vérifier les cercles
    for circle = 1, 7 do
        local circleInfo = GetCircleInfo(circle)
        if circleInfo then
            print("  ✅ Cercle " .. circle .. ": Niveau " .. circleInfo.level_required)
        else
            print("  ❌ Cercle " .. circle .. " non trouvé")
        end
    end
    
    print("[Magic Test] Tests de configuration terminés.")
end

-- Fonction pour tester les sorts
local function TestMagicSpells()
    print("[Magic Test] Test des sorts...")
    
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    local totalSpells = 0
    
    for _, element in ipairs(elements) do
        local elementSpells = 0
        for circle = 1, 7 do
            local spells = MAGIC_SPELLS[element] and MAGIC_SPELLS[element][circle] or {}
            for i, spell in ipairs(spells) do
                elementSpells = elementSpells + 1
                totalSpells = totalSpells + 1
                
                -- Vérifier les propriétés du sort
                if not spell.name then
                    print("  ❌ Sort sans nom: " .. element .. " Cercle " .. circle .. " Index " .. i)
                end
                if not spell.mana_cost then
                    print("  ❌ Sort sans coût mana: " .. spell.name)
                end
                if not spell.description then
                    print("  ❌ Sort sans description: " .. spell.name)
                end
                if not spell.effect then
                    print("  ❌ Sort sans effet: " .. spell.name)
                end
                if not spell.power then
                    print("  ❌ Sort sans puissance: " .. spell.name)
                end
            end
        end
        
        local elementInfo = GetElementInfo(element)
        print("  ✅ " .. elementInfo.name .. ": " .. elementSpells .. " sorts")
    end
    
    print("  ✅ Total: " .. totalSpells .. " sorts")
    print("[Magic Test] Tests de sorts terminés.")
end

-- Fonction pour tester les fonctions utilitaires
local function TestMagicFunctions()
    print("[Magic Test] Test des fonctions...")
    
    -- Test GetSpellInfo
    local spellInfo = GetSpellInfo("FIRE", 1, 1)
    if spellInfo then
        print("  ✅ GetSpellInfo: " .. spellInfo.name)
    else
        print("  ❌ GetSpellInfo échoué")
    end
    
    -- Test GetElementInfo
    local elementInfo = GetElementInfo("FIRE")
    if elementInfo then
        print("  ✅ GetElementInfo: " .. elementInfo.name)
    else
        print("  ❌ GetElementInfo échoué")
    end
    
    -- Test GetCircleInfo
    local circleInfo = GetCircleInfo(1)
    if circleInfo then
        print("  ✅ GetCircleInfo: Niveau " .. circleInfo.level_required)
    else
        print("  ❌ GetCircleInfo échoué")
    end
    
    print("[Magic Test] Tests de fonctions terminés.")
end

-- Fonction pour tester l'équilibrage
local function TestMagicBalancing()
    print("[Magic Test] Test de l'équilibrage...")
    
    -- Test des coûts de mana
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    for _, element in ipairs(elements) do
        for circle = 1, 7 do
            local spells = MAGIC_SPELLS[element] and MAGIC_SPELLS[element][circle] or {}
            for i, spell in ipairs(spells) do
                local circleInfo = GetCircleInfo(circle)
                local finalCost = math.floor(spell.mana_cost * circleInfo.mana_multiplier)
                
                if finalCost > 200 then
                    print("  ⚠️ Coût mana élevé: " .. spell.name .. " (" .. finalCost .. " mana)")
                end
                
                if finalCost < 1 then
                    print("  ❌ Coût mana invalide: " .. spell.name .. " (" .. finalCost .. " mana)")
                end
            end
        end
    end
    
    -- Test des multiplicateurs
    for circle = 1, 7 do
        local circleInfo = GetCircleInfo(circle)
        if circleInfo.mana_multiplier < 1.0 then
            print("  ❌ Multiplicateur mana invalide: Cercle " .. circle)
        end
        if circleInfo.power_multiplier < 1.0 then
            print("  ❌ Multiplicateur puissance invalide: Cercle " .. circle)
        end
    end
    
    print("[Magic Test] Tests d'équilibrage terminés.")
end

-- Fonction pour tester la compatibilité RPG
local function TestRPGCompatibility()
    print("[Magic Test] Test de compatibilité RPG...")
    
    -- Vérifier les fonctions RPG
    if not _G.GetLevelFromXP then
        print("  ❌ Fonction GetLevelFromXP non trouvée")
    else
        print("  ✅ Fonction GetLevelFromXP trouvée")
    end
    
    if not _G.RPG_PLAYERS then
        print("  ❌ Variable RPG_PLAYERS non trouvée")
    else
        print("  ✅ Variable RPG_PLAYERS trouvée")
    end
    
    if not _G.RPG_CONFIG then
        print("  ❌ Variable RPG_CONFIG non trouvée")
    else
        print("  ✅ Variable RPG_CONFIG trouvée")
    end
    
    print("[Magic Test] Tests de compatibilité terminés.")
end

-- Fonction pour valider les données
local function ValidateMagicData()
    print("[Magic Test] Validation des données...")
    
    -- Vérifier la configuration
    if not MAGIC_CONFIG then
        print("  ❌ MAGIC_CONFIG non défini")
        return false
    end
    
    if not MAGIC_CONFIG.BASE_MANA then
        print("  ❌ BASE_MANA non défini")
        return false
    end
    
    if not MAGIC_CONFIG.SKILL_POINTS_PER_LEVEL then
        print("  ❌ SKILL_POINTS_PER_LEVEL non défini")
        return false
    end
    
    -- Vérifier les sorts
    if not MAGIC_SPELLS then
        print("  ❌ MAGIC_SPELLS non défini")
        return false
    end
    
    -- Vérifier les éléments
    local elements = {"FIRE", "WATER", "EARTH", "AIR", "ICE", "LIGHTNING"}
    for _, element in ipairs(elements) do
        if not MAGIC_SPELLS[element] then
            print("  ❌ Sorts pour " .. element .. " non définis")
            return false
        end
    end
    
    print("  ✅ Toutes les données sont valides")
    return true
end

-- Exécuter tous les tests
local function RunAllMagicTests()
    print("=== DÉBUT DES TESTS MAGIE ===")
    
    if not ValidateMagicData() then
        print("❌ Validation des données échouée")
        return
    end
    
    TestMagicConfiguration()
    TestMagicSpells()
    TestMagicFunctions()
    TestMagicBalancing()
    TestRPGCompatibility()
    
    print("=== FIN DES TESTS MAGIE ===")
    print("Tous les tests ont été exécutés. Vérifiez les résultats ci-dessus.")
end

-- Commande pour exécuter les tests
concommand.Add("magic_test", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    RunAllMagicTests()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Tests magie exécutés ! Vérifiez la console serveur.")
    end
end)

-- Exécuter les tests automatiquement au démarrage
timer.Simple(5, function()
    print("[Magic System] Exécution des tests automatiques...")
    RunAllMagicTests()
end)

-- Fonction pour afficher les statistiques de test
local function ShowMagicTestStats()
    print("=== STATISTIQUES DE TEST MAGIE ===")
    print("Configuration chargée: " .. tostring(MAGIC_CONFIG ~= nil))
    print("Sorts chargés: " .. tostring(MAGIC_SPELLS ~= nil))
    print("Fonctions utilitaires disponibles: " .. tostring(GetSpellInfo ~= nil))
    print("Système de joueurs actif: " .. tostring(MAGIC_PLAYERS ~= nil))
    print("=== FIN STATISTIQUES ===")
end

-- Afficher les statistiques au démarrage
timer.Simple(2, ShowMagicTestStats)

print("[Magic System] Système de tests initialisé !")
