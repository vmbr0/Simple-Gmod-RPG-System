-- Magic System - Configuration Avancée
-- Configuration avancée pour les serveurs personnalisés

-- Configuration des serveurs
MAGIC_SERVER_CONFIG = {
    -- Mode de jeu
    GAME_MODE = "sandbox", -- sandbox, darkrp, ttt, etc.
    
    -- Limites de performance
    MAX_PROJECTILES = 50,           -- Nombre maximum de projectiles simultanés
    MAX_SUMMONS = 10,               -- Nombre maximum d'invocations simultanées
    MAX_EFFECTS_PER_PLAYER = 5,     -- Nombre maximum d'effets par joueur
    
    -- Délais et cooldowns
    GLOBAL_COOLDOWN = 1.0,          -- Cooldown global entre les sorts
    SPELL_COOLDOWN = 2.0,           -- Cooldown par sort
    MANA_REGEN_DELAY = 2.0,         -- Délai avant régénération
    
    -- Limites de mana
    MAX_MANA = 1000,                -- Mana maximum possible
    MIN_MANA = 10,                  -- Mana minimum possible
    
    -- Limites de sorts
    MAX_SPELLS_PER_ELEMENT = 14,    -- Maximum 2 sorts par cercle
    MAX_TOTAL_SPELLS = 84,          -- Total des sorts disponibles
    
    -- Configuration des dégâts
    DAMAGE_MULTIPLIER = 1.0,        -- Multiplicateur global des dégâts
    HEALING_MULTIPLIER = 1.0,       -- Multiplicateur global de la guérison
    ARMOR_MULTIPLIER = 1.0,         -- Multiplicateur global de l'armure
    
    -- Configuration des effets
    EFFECT_DURATION_MULTIPLIER = 1.0, -- Multiplicateur de durée des effets
    EFFECT_POWER_MULTIPLIER = 1.0,    -- Multiplicateur de puissance des effets
    
    -- Configuration des projectiles
    PROJECTILE_SPEED = 1000,        -- Vitesse des projectiles
    PROJECTILE_LIFETIME = 5.0,      -- Durée de vie des projectiles
    PROJECTILE_DAMAGE_RADIUS = 100, -- Rayon de dégâts des projectiles
    
    -- Configuration des invocations
    SUMMON_LIFETIME = 60.0,         -- Durée de vie des invocations
    SUMMON_HEALTH_MULTIPLIER = 1.0, -- Multiplicateur de vie des invocations
    SUMMON_DAMAGE_MULTIPLIER = 1.0, -- Multiplicateur de dégâts des invocations
    
    -- Configuration des murs
    WALL_LIFETIME = 30.0,           -- Durée de vie des murs
    WALL_HEALTH = 1000,             -- Vie des murs
    WALL_DAMAGE_RESISTANCE = 0.5,   -- Résistance aux dégâts des murs
    
    -- Configuration des zones d'effet
    AOE_RADIUS_MULTIPLIER = 1.0,    -- Multiplicateur de rayon des AOE
    AOE_DURATION_MULTIPLIER = 1.0,  -- Multiplicateur de durée des AOE
    
    -- Configuration des buffs
    BUFF_DURATION_MULTIPLIER = 1.0, -- Multiplicateur de durée des buffs
    BUFF_POWER_MULTIPLIER = 1.0,    -- Multiplicateur de puissance des buffs
    
    -- Configuration des armures
    ARMOR_DURATION_MULTIPLIER = 1.0, -- Multiplicateur de durée des armures
    ARMOR_POWER_MULTIPLIER = 1.0,    -- Multiplicateur de puissance des armures
    
    -- Configuration des sons
    SOUND_VOLUME = 1.0,             -- Volume des sons
    SOUND_DISTANCE = 1000,          -- Distance d'audition des sons
    
    -- Configuration des particules
    PARTICLE_DENSITY = 1.0,         -- Densité des particules
    PARTICLE_LIFETIME = 2.0,        -- Durée de vie des particules
    
    -- Configuration de l'interface
    UI_SCALE = 1.0,                 -- Échelle de l'interface
    UI_OPACITY = 0.9,               -- Opacité de l'interface
    UI_ANIMATION_SPEED = 1.0,       -- Vitesse des animations
    
    -- Configuration des notifications
    NOTIFICATION_DURATION = 3.0,    -- Durée des notifications
    NOTIFICATION_MAX_COUNT = 5,     -- Nombre maximum de notifications
    
    -- Configuration des sauvegardes
    AUTO_SAVE_INTERVAL = 300,       -- Intervalle de sauvegarde automatique (secondes)
    BACKUP_INTERVAL = 3600,         -- Intervalle de sauvegarde de sécurité (secondes)
    MAX_BACKUPS = 10,               -- Nombre maximum de sauvegardes
    
    -- Configuration des logs
    LOG_LEVEL = 2,                  -- Niveau de log (0=aucun, 1=erreurs, 2=warnings, 3=info, 4=debug)
    LOG_FILE = "magic_system.log",  -- Fichier de log
    LOG_MAX_SIZE = 10485760,        -- Taille maximum du fichier de log (10MB)
    
    -- Configuration de la sécurité
    ENABLE_ANTI_CHEAT = true,       -- Activer l'anti-triche
    ENABLE_RATE_LIMITING = true,    -- Activer la limitation de taux
    MAX_SPELLS_PER_MINUTE = 30,     -- Maximum de sorts par minute
    MAX_MANA_GAIN_PER_MINUTE = 100, -- Maximum de gain de mana par minute
    
    -- Configuration des événements
    ENABLE_EVENTS = true,           -- Activer les événements
    EVENT_COOLDOWN = 300,           -- Cooldown entre les événements (secondes)
    EVENT_DURATION = 60,            -- Durée des événements (secondes)
    
    -- Configuration des récompenses
    ENABLE_REWARDS = true,          -- Activer les récompenses
    REWARD_INTERVAL = 600,          -- Intervalle des récompenses (secondes)
    REWARD_AMOUNT = 10,             -- Montant des récompenses
    
    -- Configuration des défis
    ENABLE_CHALLENGES = true,       -- Activer les défis
    CHALLENGE_DURATION = 1800,      -- Durée des défis (secondes)
    CHALLENGE_REWARD = 50,          -- Récompense des défis
    
    -- Configuration des guildes
    ENABLE_GUILDS = false,          -- Activer les guildes
    GUILD_MAX_MEMBERS = 10,         -- Nombre maximum de membres par guilde
    GUILD_LEVEL_REQUIREMENT = 20,   -- Niveau requis pour créer une guilde
    
    -- Configuration des tournois
    ENABLE_TOURNAMENTS = false,     -- Activer les tournois
    TOURNAMENT_INTERVAL = 7200,     -- Intervalle des tournois (secondes)
    TOURNAMENT_REWARD = 100,        -- Récompense des tournois
    
    -- Configuration des métiers
    ENABLE_CRAFTING = false,        -- Activer l'artisanat
    CRAFTING_LEVEL_REQUIREMENT = 30, -- Niveau requis pour l'artisanat
    CRAFTING_MATERIALS = {},        -- Matériaux d'artisanat
    
    -- Configuration des quêtes
    ENABLE_QUESTS = false,          -- Activer les quêtes
    QUEST_LEVEL_REQUIREMENT = 15,   -- Niveau requis pour les quêtes
    QUEST_REWARD_MULTIPLIER = 1.0,  -- Multiplicateur de récompense des quêtes
    
    -- Configuration des zones
    ENABLE_ZONES = false,           -- Activer les zones
    ZONE_LEVEL_REQUIREMENT = 25,    -- Niveau requis pour les zones
    ZONE_DIFFICULTY_MULTIPLIER = 1.0, -- Multiplicateur de difficulté des zones
    
    -- Configuration des boss
    ENABLE_BOSSES = false,          -- Activer les boss
    BOSS_LEVEL_REQUIREMENT = 50,    -- Niveau requis pour les boss
    BOSS_REWARD_MULTIPLIER = 2.0,   -- Multiplicateur de récompense des boss
    
    -- Configuration des donjons
    ENABLE_DUNGEONS = false,        -- Activer les donjons
    DUNGEON_LEVEL_REQUIREMENT = 40, -- Niveau requis pour les donjons
    DUNGEON_DIFFICULTY_MULTIPLIER = 1.5, -- Multiplicateur de difficulté des donjons
    
    -- Configuration des raids
    ENABLE_RAIDS = false,           -- Activer les raids
    RAID_LEVEL_REQUIREMENT = 60,    -- Niveau requis pour les raids
    RAID_PLAYER_REQUIREMENT = 5,    -- Nombre de joueurs requis pour les raids
    
    -- Configuration des PvP
    ENABLE_PVP = true,              -- Activer le PvP
    PVP_LEVEL_REQUIREMENT = 10,     -- Niveau requis pour le PvP
    PVP_REWARD_MULTIPLIER = 1.5,    -- Multiplicateur de récompense du PvP
    
    -- Configuration des équipes
    ENABLE_TEAMS = false,           -- Activer les équipes
    TEAM_MAX_MEMBERS = 5,           -- Nombre maximum de membres par équipe
    TEAM_LEVEL_REQUIREMENT = 20,    -- Niveau requis pour créer une équipe
    
    -- Configuration des alliances
    ENABLE_ALLIANCES = false,       -- Activer les alliances
    ALLIANCE_MAX_TEAMS = 3,         -- Nombre maximum d'équipes par alliance
    ALLIANCE_LEVEL_REQUIREMENT = 30, -- Niveau requis pour créer une alliance
    
    -- Configuration des territoires
    ENABLE_TERRITORIES = false,     -- Activer les territoires
    TERRITORY_LEVEL_REQUIREMENT = 40, -- Niveau requis pour les territoires
    TERRITORY_DEFENSE_MULTIPLIER = 1.2, -- Multiplicateur de défense des territoires
    
    -- Configuration des ressources
    ENABLE_RESOURCES = false,       -- Activer les ressources
    RESOURCE_LEVEL_REQUIREMENT = 25, -- Niveau requis pour les ressources
    RESOURCE_GENERATION_RATE = 1.0, -- Taux de génération des ressources
    
    -- Configuration du commerce
    ENABLE_TRADING = false,         -- Activer le commerce
    TRADING_LEVEL_REQUIREMENT = 20, -- Niveau requis pour le commerce
    TRADING_TAX_RATE = 0.1,         -- Taux de taxe du commerce
    
    -- Configuration des enchères
    ENABLE_AUCTIONS = false,        -- Activer les enchères
    AUCTION_LEVEL_REQUIREMENT = 30, -- Niveau requis pour les enchères
    AUCTION_DURATION = 3600,        -- Durée des enchères (secondes)
    
    -- Configuration des prêts
    ENABLE_LOANS = false,           -- Activer les prêts
    LOAN_LEVEL_REQUIREMENT = 35,    -- Niveau requis pour les prêts
    LOAN_INTEREST_RATE = 0.05,      -- Taux d'intérêt des prêts
    
    -- Configuration des assurances
    ENABLE_INSURANCE = false,       -- Activer les assurances
    INSURANCE_LEVEL_REQUIREMENT = 40, -- Niveau requis pour les assurances
    INSURANCE_PREMIUM_RATE = 0.02,  -- Taux de prime des assurances
    
    -- Configuration des investissements
    ENABLE_INVESTMENTS = false,     -- Activer les investissements
    INVESTMENT_LEVEL_REQUIREMENT = 45, -- Niveau requis pour les investissements
    INVESTMENT_RETURN_RATE = 0.03,  -- Taux de retour des investissements
    
    -- Configuration des paris
    ENABLE_BETTING = false,         -- Activer les paris
    BETTING_LEVEL_REQUIREMENT = 25, -- Niveau requis pour les paris
    BETTING_MAX_AMOUNT = 1000,      -- Montant maximum des paris
    
    -- Configuration des loteries
    ENABLE_LOTTERIES = false,       -- Activer les loteries
    LOTTERY_LEVEL_REQUIREMENT = 20, -- Niveau requis pour les loteries
    LOTTERY_TICKET_PRICE = 10,      -- Prix des billets de loterie
    
    -- Configuration des casinos
    ENABLE_CASINOS = false,         -- Activer les casinos
    CASINO_LEVEL_REQUIREMENT = 30,  -- Niveau requis pour les casinos
    CASINO_HOUSE_EDGE = 0.05,       -- Avantage de la maison des casinos
    
    -- Configuration des courses
    ENABLE_RACES = false,           -- Activer les courses
    RACE_LEVEL_REQUIREMENT = 15,    -- Niveau requis pour les courses
    RACE_REWARD_MULTIPLIER = 1.2,   -- Multiplicateur de récompense des courses
    
    -- Configuration des compétitions
    ENABLE_COMPETITIONS = false,    -- Activer les compétitions
    COMPETITION_LEVEL_REQUIREMENT = 35, -- Niveau requis pour les compétitions
    COMPETITION_REWARD_MULTIPLIER = 2.0, -- Multiplicateur de récompense des compétitions
    
    -- Configuration des championnats
    ENABLE_CHAMPIONSHIPS = false,   -- Activer les championnats
    CHAMPIONSHIP_LEVEL_REQUIREMENT = 50, -- Niveau requis pour les championnats
    CHAMPIONSHIP_REWARD_MULTIPLIER = 3.0, -- Multiplicateur de récompense des championnats
    
    -- Configuration des ligues
    ENABLE_LEAGUES = false,         -- Activer les ligues
    LEAGUE_LEVEL_REQUIREMENT = 60,  -- Niveau requis pour les ligues
    LEAGUE_REWARD_MULTIPLIER = 4.0, -- Multiplicateur de récompense des ligues
    
    -- Configuration des divisions
    ENABLE_DIVISIONS = false,       -- Activer les divisions
    DIVISION_LEVEL_REQUIREMENT = 70, -- Niveau requis pour les divisions
    DIVISION_REWARD_MULTIPLIER = 5.0, -- Multiplicateur de récompense des divisions
    
    -- Configuration des conférences
    ENABLE_CONFERENCES = false,     -- Activer les conférences
    CONFERENCE_LEVEL_REQUIREMENT = 80, -- Niveau requis pour les conférences
    CONFERENCE_REWARD_MULTIPLIER = 6.0, -- Multiplicateur de récompense des conférences
    
    -- Configuration des championnats du monde
    ENABLE_WORLD_CHAMPIONSHIPS = false, -- Activer les championnats du monde
    WORLD_CHAMPIONSHIP_LEVEL_REQUIREMENT = 100, -- Niveau requis pour les championnats du monde
    WORLD_CHAMPIONSHIP_REWARD_MULTIPLIER = 10.0, -- Multiplicateur de récompense des championnats du monde
}

-- Fonction pour obtenir la configuration du serveur
function GetServerConfig()
    return MAGIC_SERVER_CONFIG
end

-- Fonction pour modifier la configuration du serveur
function SetServerConfig(key, value)
    if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then
        return false
    end
    
    MAGIC_SERVER_CONFIG[key] = value
    return true
end

-- Fonction pour réinitialiser la configuration du serveur
function ResetServerConfig()
    if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then
        return false
    end
    
    -- Recharger la configuration par défaut
    include("autorun/shared/magic_advanced_config.lua")
    return true
end

-- Fonction pour sauvegarder la configuration du serveur
function SaveServerConfig()
    if not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then
        return false
    end
    
    local jsonData = util.TableToJSON(MAGIC_SERVER_CONFIG, true)
    file.Write("magic_system/server_config.json", jsonData)
    return true
end

-- Fonction pour charger la configuration du serveur
function LoadServerConfig()
    local filePath = "magic_system/server_config.json"
    
    if file.Exists(filePath, "DATA") then
        local jsonData = file.Read(filePath, "DATA")
        local data = util.JSONToTable(jsonData)
        
        if data then
            for key, value in pairs(data) do
                MAGIC_SERVER_CONFIG[key] = value
            end
            return true
        end
    end
    
    return false
end

-- Charger la configuration au démarrage
timer.Simple(1, function()
    LoadServerConfig()
    print("[Magic System] Configuration avancée chargée")
end)

-- Sauvegarder la configuration à l'arrêt
hook.Add("ShutDown", "Magic_SaveServerConfig", function()
    SaveServerConfig()
    print("[Magic System] Configuration avancée sauvegardée")
end)

print("[Magic System] Configuration avancée initialisée !")
