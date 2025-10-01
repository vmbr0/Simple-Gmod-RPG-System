-- Système de Classes RPG
-- Configuration des classes disponibles

RPG_CLASSES = {}

-- Configuration des classes
RPG_CLASSES.CONFIG = {
    ["chevalier"] = {
        name = "Chevalier",
        icon = "🛡️",
        description = "Guerrier tanky avec beaucoup de PV et de force",
        color = Color(150, 150, 255),
        stats_bonus = {
            speed = 0,
            force = 2,
            agility = 0,
            vitality = 3,
            intelligence = -1
        },
        starting_health = 250,
        can_use_magic = false,
        starting_items = {"weapon_sword", "weapon_shield"}
    },
    ["mage"] = {
        name = "Mage",
        icon = "🔮",
        description = "Maître de la magie avec accès aux sorts",
        color = Color(255, 150, 255),
        stats_bonus = {
            speed = 0,
            force = -1,
            agility = 1,
            vitality = -1,
            intelligence = 3
        },
        starting_health = 150,
        can_use_magic = true,
        starting_items = {"weapon_magic_staff"}
    },
    ["voleur"] = {
        name = "Voleur",
        icon = "🗡️",
        description = "Rapide et agile, spécialiste de la furtivité",
        color = Color(150, 255, 150),
        stats_bonus = {
            speed = 3,
            force = 1,
            agility = 2,
            vitality = 0,
            intelligence = 0
        },
        starting_health = 180,
        can_use_magic = false,
        starting_items = {"weapon_dagger", "weapon_lockpick"}
    }
}

-- Races disponibles
RPG_CLASSES.RACES = {
    ["humain"] = {
        name = "Humain",
        icon = "👤",
        description = "Race équilibrée",
        stats_bonus = {speed = 0, force = 0, agility = 0, vitality = 0, intelligence = 0}
    },
    ["elfe"] = {
        name = "Elfe",
        icon = "🧝",
        description = "Agile et intelligent",
        stats_bonus = {speed = 1, force = -1, agility = 2, vitality = -1, intelligence = 1}
    },
    ["nain"] = {
        name = "Nain",
        icon = "🧙",
        description = "Fort et résistant",
        stats_bonus = {speed = -1, force = 2, agility = -1, vitality = 2, intelligence = 0}
    },
    ["orc"] = {
        name = "Orc",
        icon = "👹",
        description = "Très fort mais moins intelligent",
        stats_bonus = {speed = 0, force = 3, agility = 0, vitality = 1, intelligence = -2}
    }
}

-- Fonctions utilitaires
function GetClassInfo(className)
    return RPG_CLASSES.CONFIG[className]
end

function GetRaceInfo(raceName)
    return RPG_CLASSES.RACES[raceName]
end

function GetAllClasses()
    return RPG_CLASSES.CONFIG
end

function GetAllRaces()
    return RPG_CLASSES.RACES
end

function IsValidClass(className)
    return RPG_CLASSES.CONFIG[className] ~= nil
end

function IsValidRace(raceName)
    return RPG_CLASSES.RACES[raceName] ~= nil
end

function CanUseClass(ply, className)
    if not IsValid(ply) or not IsValidClass(className) then return false end
    -- Ici on peut ajouter des restrictions plus tard
    return true
end
