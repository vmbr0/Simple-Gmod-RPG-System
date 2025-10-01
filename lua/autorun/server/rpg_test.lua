-- RPG System - Tests et Validation
-- Fichier de test pour vérifier le bon fonctionnement du système

-- Fonction pour tester les calculs de niveau
local function TestLevelCalculations()
    print("[RPG Test] Test des calculs de niveau...")
    
    -- Test niveau 1
    local xpLevel1 = CalculateXPForLevel(1)
    print("XP pour niveau 1: " .. xpLevel1 .. " (attendu: 100)")
    
    -- Test niveau 10
    local xpLevel10 = CalculateXPForLevel(10)
    print("XP pour niveau 10: " .. xpLevel10 .. " (attendu: ~259)")
    
    -- Test niveau 50
    local xpLevel50 = CalculateXPForLevel(50)
    print("XP pour niveau 50: " .. xpLevel50 .. " (attendu: ~11739)")
    
    -- Test conversion XP vers niveau
    local levelFromXP = GetLevelFromXP(100)
    print("Niveau pour 100 XP: " .. levelFromXP .. " (attendu: 1)")
    
    local levelFromXP2 = GetLevelFromXP(1000)
    print("Niveau pour 1000 XP: " .. levelFromXP2 .. " (attendu: ~3)")
    
    print("[RPG Test] Tests de calculs terminés.")
end

-- Fonction pour tester les multiplicateurs de stats
local function TestStatMultipliers()
    print("[RPG Test] Test des multiplicateurs de stats...")
    
    -- Test vitesse
    local speedMult = GetSpeedMultiplier(10)
    print("Multiplicateur vitesse niveau 10: " .. speedMult .. " (attendu: 1.2)")
    
    -- Test force
    local forceMult = GetDamageMultiplier(20)
    print("Multiplicateur force niveau 20: " .. forceMult .. " (attendu: 1.6)")
    
    -- Test vitalité (exponentiel)
    local healthMult = GetHealthMultiplier(5)
    print("Multiplicateur vie niveau 5: " .. healthMult .. " (attendu: ~1.28)")
    
    -- Test régénération
    local manaRegen = GetManaRegen(10)
    print("Régénération mana niveau 10: " .. manaRegen .. " (attendu: 5)")
    
    print("[RPG Test] Tests de multiplicateurs terminés.")
end

-- Fonction pour tester les whitelists
local function TestWhitelists()
    print("[RPG Test] Test des whitelists...")
    
    -- Créer un joueur fictif pour les tests
    local testPlayer = {
        GetUserGroup = function() return "user" end,
        IsPlayer = function() return true end
    }
    
    local isBase = IsPlayerInWhitelist(testPlayer, RPG_CONFIG.WHITELIST_BASE)
    print("Joueur 'user' dans whitelist base: " .. tostring(isBase) .. " (attendu: true)")
    
    local isHigh = IsPlayerInWhitelist(testPlayer, RPG_CONFIG.WHITELIST_HIGH)
    print("Joueur 'user' dans whitelist haute: " .. tostring(isHigh) .. " (attendu: false)")
    
    testPlayer.GetUserGroup = function() return "admin" end
    local isHighAdmin = IsPlayerInWhitelist(testPlayer, RPG_CONFIG.WHITELIST_HIGH)
    print("Joueur 'admin' dans whitelist haute: " .. tostring(isHighAdmin) .. " (attendu: true)")
    
    print("[RPG Test] Tests de whitelists terminés.")
end

-- Fonction pour tester la configuration
local function TestConfiguration()
    print("[RPG Test] Test de la configuration...")
    
    print("Niveau maximum: " .. RPG_CONFIG.MAX_LEVEL .. " (attendu: 120)")
    print("Points par niveau: " .. RPG_CONFIG.STATS_PER_LEVEL .. " (attendu: 5)")
    print("Vie de base: " .. RPG_CONFIG.BASE_HP .. " (attendu: 200)")
    print("Vie maximum: " .. RPG_CONFIG.MAX_HP .. " (attendu: 15000)")
    print("XP playtime: " .. RPG_CONFIG.XP_PLAYTIME .. " (attendu: 10)")
    print("Multiplicateur vitesse: " .. RPG_CONFIG.SPEED_MULTIPLIER .. " (attendu: 0.02)")
    
    print("[RPG Test] Tests de configuration terminés.")
end

-- Fonction pour tester les messages
local function TestMessages()
    print("[RPG Test] Test des messages...")
    
    local levelUpMsg = FormatRPCMessage("level_up", 5, 25)
    print("Message niveau supérieur: " .. levelUpMsg)
    
    local xpGainMsg = FormatRPCMessage("xp_gain", 50, "Course")
    print("Message gain XP: " .. xpGainMsg)
    
    print("[RPG Test] Tests de messages terminés.")
end

-- Fonction pour valider l'équilibrage
local function ValidateBalancing()
    print("[RPG Test] Validation de l'équilibrage...")
    
    -- Test progression des niveaux
    local totalXPLevel10 = 0
    for i = 1, 9 do
        totalXPLevel10 = totalXPLevel10 + CalculateXPForLevel(i)
    end
    print("XP total pour atteindre niveau 10: " .. totalXPLevel10)
    
    local totalXPLevel50 = 0
    for i = 1, 49 do
        totalXPLevel50 = totalXPLevel50 + CalculateXPForLevel(i)
    end
    print("XP total pour atteindre niveau 50: " .. totalXPLevel50)
    
    -- Test multiplicateurs à haut niveau
    local speedLevel50 = GetSpeedMultiplier(50)
    print("Vitesse niveau 50: " .. speedLevel50 .. "x (attendu: 2x)")
    
    local healthLevel50 = GetHealthMultiplier(50)
    print("Vie niveau 50: " .. healthLevel50 .. "x (attendu: ~11.5x)")
    
    print("[RPG Test] Validation d'équilibrage terminée.")
end

-- Fonction pour tester les limites
local function TestLimits()
    print("[RPG Test] Test des limites...")
    
    -- Test niveau maximum
    local maxLevelXP = CalculateXPForLevel(RPG_CONFIG.MAX_LEVEL)
    print("XP pour niveau maximum: " .. maxLevelXP)
    
    -- Test stats maximum
    for statName, maxLevel in pairs(RPG_CONFIG.MAX_STAT_LEVELS) do
        print("Stat " .. statName .. " maximum: " .. maxLevel)
    end
    
    -- Test déblocage intelligence
    local intUnlocked = IsStatUnlocked("intelligence", 20)
    print("Intelligence débloquée niveau 20: " .. tostring(intUnlocked) .. " (attendu: true)")
    
    local intLocked = IsStatUnlocked("intelligence", 19)
    print("Intelligence débloquée niveau 19: " .. tostring(intLocked) .. " (attendu: false)")
    
    print("[RPG Test] Tests de limites terminés.")
end

-- Exécuter tous les tests
local function RunAllTests()
    print("=== DÉBUT DES TESTS RPG ===")
    
    TestConfiguration()
    TestLevelCalculations()
    TestStatMultipliers()
    TestWhitelists()
    TestMessages()
    ValidateBalancing()
    TestLimits()
    
    print("=== FIN DES TESTS RPG ===")
    print("Tous les tests ont été exécutés. Vérifiez les résultats ci-dessus.")
end

-- Commande pour exécuter les tests
concommand.Add("rpg_test", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("❌ Vous n'avez pas les permissions !")
        return
    end
    
    RunAllTests()
    
    if IsValid(ply) then
        ply:ChatPrint("✅ Tests RPG exécutés ! Vérifiez la console serveur.")
    end
end)

-- Exécuter les tests automatiquement au démarrage
timer.Simple(5, function()
    print("[RPG System] Exécution des tests automatiques...")
    RunAllTests()
end)

-- Fonction pour afficher les statistiques de test
local function ShowTestStats()
    print("=== STATISTIQUES DE TEST ===")
    print("Configuration chargée: " .. tostring(RPG_CONFIG ~= nil))
    print("Fonctions de calcul disponibles: " .. tostring(CalculateXPForLevel ~= nil))
    print("Système de whitelist actif: " .. tostring(RPG_CONFIG.WHITELIST_BASE ~= nil))
    print("Messages configurés: " .. tostring(RPG_CONFIG.MESSAGES ~= nil))
    print("=== FIN STATISTIQUES ===")
end

-- Afficher les statistiques au démarrage
timer.Simple(2, ShowTestStats)

print("[RPG System] Système de tests initialisé !")
