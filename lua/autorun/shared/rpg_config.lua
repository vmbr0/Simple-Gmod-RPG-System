-- RPG System - Configuration et Équilibrage
-- Fichier de configuration centralisé pour le système RPG

-- Configuration principale
RPG_CONFIG = RPG_CONFIG or {}

-- Niveaux et progression
RPG_CONFIG.MAX_LEVEL = 120
RPG_CONFIG.STATS_PER_LEVEL = 5
RPG_CONFIG.XP_BASE_MULTIPLIER = 1.0

-- Points de vie de base par whitelist
RPG_CONFIG.BASE_HP = 200
RPG_CONFIG.MAX_HP = 15000
RPG_CONFIG.BASE_MANA = 100

-- Multiplicateurs de stats
RPG_CONFIG.SPEED_MULTIPLIER = 0.02      -- +2% de vitesse par niveau
RPG_CONFIG.FORCE_MULTIPLIER = 0.03      -- +3% de dégâts par niveau
RPG_CONFIG.AGILITY_MULTIPLIER = 0.02    -- +2% de saut par niveau
RPG_CONFIG.VITALITY_MULTIPLIER = 0.05   -- +5% de vie par niveau (exponentiel)
RPG_CONFIG.INTELLIGENCE_MANA_REGEN = 0.5 -- +0.5 mana/sec par niveau
RPG_CONFIG.INTELLIGENCE_HP_REGEN = 0.2  -- +0.2 vie/sec par niveau

-- Gains XP
RPG_CONFIG.XP_PLAYTIME = 10             -- XP par minute de jeu
RPG_CONFIG.XP_RUNNING = 0.1             -- XP par seconde de course
RPG_CONFIG.XP_KILL_BONUS = 50           -- XP par niveau de différence
RPG_CONFIG.XP_PROP_HIT = 0.05           -- XP par seconde de frappe de prop

-- Whitelists
RPG_CONFIG.WHITELIST_BASE = {
    "user",
    "vip",
    "premium",
    "donator"
}

RPG_CONFIG.WHITELIST_HIGH = {
    "admin",
    "superadmin",
    "owner",
    "moderator",
    "helper"
}

-- Seuils de déblocage
RPG_CONFIG.INTELLIGENCE_UNLOCK_LEVEL = 20
RPG_CONFIG.DOUBLE_JUMP_UNLOCK_AGILITY = 10

-- Coûts de mana pour les armes
RPG_CONFIG.WEAPON_MANA_COSTS = {
    ["weapon_rpg"] = 20,
    ["weapon_crossbow"] = 15,
    ["weapon_slam"] = 25,
    ["weapon_physcannon"] = 5,
    ["weapon_physgun"] = 3
}

-- Limites de stats
RPG_CONFIG.MAX_STAT_LEVELS = {
    speed = 100,
    force = 100,
    agility = 100,
    vitality = 100,
    intelligence = 100
}

-- Configuration des effets visuels
RPG_CONFIG.VISUAL_EFFECTS = {
    double_jump_particle = "ThumperDust",
    xp_gain_particle = "MuzzleFlash",
    prop_hit_particle = "Impact",
    level_up_sound = "buttons/button15.wav",
    xp_gain_sound = "buttons/button9.wav"
}

-- Configuration de l'interface
RPG_CONFIG.UI = {
    menu_key = KEY_K,
    notification_duration = 3,
    xp_notification_duration = 2,
    level_notification_duration = 5,
    hud_scale = 1.0
}

-- Messages et textes
RPG_CONFIG.MESSAGES = {
    level_up = "🎉 Niveau %d atteint ! +%d points de stats",
    xp_gain = "+%d XP (%s)",
    kill_bonus = "💀 Kill de joueur de niveau supérieur ! +%d XP",
    double_jump = "🦘 Double saut !",
    mana_insufficient = "❌ Mana insuffisant ! (%d/%d requis)",
    stat_added = "✅ +%d points en %s",
    intelligence_locked = "❌ L'intelligence se débloque au niveau 20 !",
    points_insufficient = "❌ Points de stats insuffisants !"
}

-- Fonction pour obtenir la configuration
function GetRPGConfig()
    return RPG_CONFIG
end

-- Fonction pour modifier la configuration (admin seulement)
function SetRPGConfig(key, value)
    if not IsValid(LocalPlayer()) or not LocalPlayer():IsAdmin() then
        return false
    end
    
    RPG_CONFIG[key] = value
    return true
end

-- Fonction pour calculer les valeurs finales des stats
function CalculateStatValue(baseValue, statLevel, multiplier, isExponential)
    if isExponential then
        return baseValue * math.pow(1 + multiplier, statLevel)
    else
        return baseValue * (1 + statLevel * multiplier)
    end
end

-- Fonction pour obtenir le multiplicateur de vitesse
function GetSpeedMultiplier(statLevel)
    return CalculateStatValue(1, statLevel, RPG_CONFIG.SPEED_MULTIPLIER, false)
end

-- Fonction pour obtenir le multiplicateur de dégâts
function GetDamageMultiplier(statLevel)
    return CalculateStatValue(1, statLevel, RPG_CONFIG.FORCE_MULTIPLIER, false)
end

-- Fonction pour obtenir le multiplicateur de saut
function GetJumpMultiplier(statLevel)
    return CalculateStatValue(1, statLevel, RPG_CONFIG.AGILITY_MULTIPLIER, false)
end

-- Fonction pour obtenir le multiplicateur de vie
function GetHealthMultiplier(statLevel)
    return CalculateStatValue(1, statLevel, RPG_CONFIG.VITALITY_MULTIPLIER, true)
end

-- Fonction pour obtenir la régénération de mana
function GetManaRegen(statLevel)
    return RPG_CONFIG.INTELLIGENCE_MANA_REGEN * statLevel
end

-- Fonction pour obtenir la régénération de vie
function GetHealthRegen(statLevel)
    return RPG_CONFIG.INTELLIGENCE_HP_REGEN * statLevel
end

-- Fonction pour vérifier si un joueur est dans une whitelist
function IsPlayerInWhitelist(ply, whitelist)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    for _, usergroup in ipairs(whitelist) do
        if ply:GetUserGroup() == usergroup then
            return true
        end
    end
    
    return false
end

-- Fonction pour obtenir la vie de base d'un joueur
function GetPlayerBaseHealth(ply)
    if IsPlayerInWhitelist(ply, RPG_CONFIG.WHITELIST_HIGH) then
        return RPG_CONFIG.MAX_HP
    elseif IsPlayerInWhitelist(ply, RPG_CONFIG.WHITELIST_BASE) then
        return RPG_CONFIG.BASE_HP
    else
        return RPG_CONFIG.BASE_HP
    end
end

-- Fonction pour obtenir le coût de mana d'une arme
function GetWeaponManaCost(weaponClass)
    return RPG_CONFIG.WEAPON_MANA_COSTS[weaponClass] or 0
end

-- Fonction pour vérifier si une stat est débloquée
function IsStatUnlocked(statName, playerLevel)
    if statName == "intelligence" then
        return playerLevel >= RPG_CONFIG.INTELLIGENCE_UNLOCK_LEVEL
    end
    
    return true
end

-- Fonction pour obtenir le niveau maximum d'une stat
function GetMaxStatLevel(statName)
    return RPG_CONFIG.MAX_STAT_LEVELS[statName] or 100
end

-- Fonction pour formater un message
function FormatRPCMessage(messageKey, ...)
    local message = RPG_CONFIG.MESSAGES[messageKey]
    if not message then return "" end
    
    return string.format(message, ...)
end

-- Configuration des couleurs
RPG_CONFIG.COLORS = {
    primary = Color(41, 128, 185),
    secondary = Color(52, 73, 94),
    success = Color(46, 204, 113),
    warning = Color(241, 196, 15),
    danger = Color(231, 76, 60),
    dark = Color(44, 62, 80),
    light = Color(236, 240, 241),
    text = Color(255, 255, 255),
    xp = Color(155, 89, 182),
    level = Color(230, 126, 34)
}

-- Fonction pour obtenir une couleur
function GetRPGColor(colorName)
    return RPG_CONFIG.COLORS[colorName] or Color(255, 255, 255)
end

-- Configuration des sons
RPG_CONFIG.SOUNDS = {
    level_up = "buttons/button15.wav",
    xp_gain = "buttons/button9.wav",
    stat_add = "buttons/button14.wav",
    error = "buttons/button10.wav",
    success = "buttons/button3.wav"
}

-- Fonction pour jouer un son
function PlayRPGSound(soundName, volume)
    if CLIENT then
        volume = volume or 1.0
        local soundFile = RPG_CONFIG.SOUNDS[soundName]
        if soundFile and surface and surface.PlaySound then
            surface.PlaySound(soundFile)
        end
    end
end

-- Configuration des particules
RPG_CONFIG.PARTICLES = {
    double_jump = "ThumperDust",
    xp_gain = "MuzzleFlash",
    prop_hit = "Impact",
    level_up = "Explosion"
}

-- Fonction pour créer un effet de particule
function CreateRPGEffect(effectName, pos, scale)
    scale = scale or 1.0
    local particleName = RPG_CONFIG.PARTICLES[effectName]
    if particleName then
        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        effectdata:SetMagnitude(scale)
        effectdata:SetScale(scale)
        util.Effect(particleName, effectdata)
    end
end

print("[RPG System] Configuration chargée !")
