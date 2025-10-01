-- Magic System - Configuration
-- Configuration complète du système de magie

MAGIC_CONFIG = {
    -- Système de mana
    BASE_MANA = 100,
    MANA_REGEN_RATE = 1.0, -- mana par seconde
    MANA_REGEN_DELAY = 2.0, -- délai avant régénération
    
    -- Système de compétences
    SKILL_POINTS_PER_LEVEL = 2,
    MAX_SKILL_POINTS = 240, -- 120 niveaux * 2 points
    
    -- Cercles de magie
    CIRCLES = {
        [1] = {level_required = 1,   mana_multiplier = 1.0,  power_multiplier = 1.0},
        [2] = {level_required = 20,  mana_multiplier = 1.2,  power_multiplier = 1.5},
        [3] = {level_required = 40,  mana_multiplier = 1.5,  power_multiplier = 2.0},
        [4] = {level_required = 60,  mana_multiplier = 1.8,  power_multiplier = 2.5},
        [5] = {level_required = 80,  mana_multiplier = 2.0,  power_multiplier = 3.0},
        [6] = {level_required = 100, mana_multiplier = 2.5,  power_multiplier = 4.0},
        [7] = {level_required = 120, mana_multiplier = 3.0,  power_multiplier = 5.0}
    },
    
    -- Éléments
    ELEMENTS = {
        FIRE = {
            name = "Feu",
            color = Color(255, 100, 100),
            icon = "🔥",
            description = "Magie destructive et enflammée"
        },
        WATER = {
            name = "Eau", 
            color = Color(100, 150, 255),
            icon = "🌊",
            description = "Magie de guérison et de purification"
        },
        EARTH = {
            name = "Pierre",
            color = Color(139, 69, 19),
            icon = "⛰️", 
            description = "Magie de protection et de construction"
        },
        AIR = {
            name = "Vent",
            color = Color(200, 200, 255),
            icon = "🌪️",
            description = "Magie de mobilité et de vitesse"
        },
        ICE = {
            name = "Glace",
            color = Color(150, 200, 255),
            icon = "❄️",
            description = "Magie de contrôle et de ralentissement"
        },
        LIGHTNING = {
            name = "Foudre",
            color = Color(255, 255, 100),
            icon = "⚡",
            description = "Magie de puissance et de vitesse"
        }
    }
}

-- Sorts par élément et cercle
MAGIC_SPELLS = {
    FIRE = {
        [1] = {
            {name = "Étincelle", mana_cost = 5, description = "Petite flamme qui brûle l'ennemi", effect = "damage", power = 10},
            {name = "Flamme de Poing", mana_cost = 10, description = "Enflamme les poings pour plus de dégâts", effect = "buff", power = 15}
        },
        [2] = {
            {name = "Flèche de Feu", mana_cost = 20, description = "Projectile enflammé", effect = "projectile", power = 25},
            {name = "Mur de Braises", mana_cost = 25, description = "Crée un mur de feu", effect = "wall", power = 30}
        },
        [3] = {
            {name = "Boule de Feu", mana_cost = 35, description = "Explosion de feu", effect = "explosion", power = 40},
            {name = "Enchantement Ardent", mana_cost = 40, description = "Enflamme l'arme", effect = "weapon_buff", power = 45}
        },
        [4] = {
            {name = "Tempête de Flammes", mana_cost = 50, description = "Tempête de feu autour du joueur", effect = "aoe", power = 60},
            {name = "Armure Incandescente", mana_cost = 45, description = "Protection de feu", effect = "armor", power = 55}
        },
        [5] = {
            {name = "Pluie de Météores", mana_cost = 70, description = "Météores du ciel", effect = "meteor", power = 80},
            {name = "Serpent de Feu", mana_cost = 65, description = "Serpent de feu qui suit l'ennemi", effect = "homing", power = 75}
        },
        [6] = {
            {name = "Soleil Noir", mana_cost = 90, description = "Sphère de feu destructrice", effect = "orb", power = 100},
            {name = "Brasier Infini", mana_cost = 85, description = "Feu éternel", effect = "persistent", power = 95}
        },
        [7] = {
            {name = "Courroux Solaire", mana_cost = 120, description = "Colère du soleil", effect = "ultimate", power = 150},
            {name = "Flamme Éternelle", mana_cost = 110, description = "Flamme qui ne s'éteint jamais", effect = "eternal", power = 140}
        }
    },
    
    WATER = {
        [1] = {
            {name = "Jet d'Eau", mana_cost = 5, description = "Jet d'eau qui repousse", effect = "push", power = 10},
            {name = "Purification Mineure", mana_cost = 10, description = "Guérit les blessures mineures", effect = "heal", power = 15}
        },
        [2] = {
            {name = "Fouet Liquide", mana_cost = 20, description = "Fouet d'eau", effect = "whip", power = 25},
            {name = "Voile Brumeux", mana_cost = 25, description = "Crée un brouillard", effect = "fog", power = 30}
        },
        [3] = {
            {name = "Mur d'Eau", mana_cost = 35, description = "Mur d'eau protecteur", effect = "wall", power = 40},
            {name = "Soin des Blessures", mana_cost = 30, description = "Guérison avancée", effect = "heal", power = 35}
        },
        [4] = {
            {name = "Prison d'Eau", mana_cost = 50, description = "Emprisonne dans l'eau", effect = "trap", power = 60},
            {name = "Vague Déferlante", mana_cost = 45, description = "Vague destructrice", effect = "wave", power = 55}
        },
        [5] = {
            {name = "Torrent Sacré", mana_cost = 70, description = "Torrent de guérison", effect = "heal_aoe", power = 80},
            {name = "Typhon", mana_cost = 65, description = "Tempête d'eau", effect = "storm", power = 75}
        },
        [6] = {
            {name = "Avatar de l'Océan", mana_cost = 90, description = "Invoque l'avatar de l'océan", effect = "summon", power = 100},
            {name = "Déluge Ancestral", mana_cost = 85, description = "Déluge destructeur", effect = "flood", power = 95}
        },
        [7] = {
            {name = "Mer Vivante", mana_cost = 120, description = "La mer prend vie", effect = "ultimate", power = 150},
            {name = "Chant des Profondeurs", mana_cost = 110, description = "Chant mystique des profondeurs", effect = "charm", power = 140}
        }
    },
    
    EARTH = {
        [1] = {
            {name = "Projectile de Pierre", mana_cost = 5, description = "Lance une pierre", effect = "projectile", power = 10},
            {name = "Peau de Roche", mana_cost = 10, description = "Renforce la peau", effect = "armor", power = 15}
        },
        [2] = {
            {name = "Mur de Pierre", mana_cost = 20, description = "Crée un mur de pierre", effect = "wall", power = 25},
            {name = "Piège Rochers", mana_cost = 25, description = "Piège de rochers", effect = "trap", power = 30}
        },
        [3] = {
            {name = "Golem Mineur", mana_cost = 35, description = "Invoque un petit golem", effect = "summon", power = 40},
            {name = "Onde Sismique", mana_cost = 40, description = "Onde de choc", effect = "shockwave", power = 45}
        },
        [4] = {
            {name = "Armure de Granit", mana_cost = 50, description = "Armure de pierre", effect = "armor", power = 60},
            {name = "Pilier Écrasant", mana_cost = 45, description = "Pilier qui écrase", effect = "crush", power = 55}
        },
        [5] = {
            {name = "Séisme", mana_cost = 70, description = "Tremblement de terre", effect = "earthquake", power = 80},
            {name = "Golem Colossal", mana_cost = 65, description = "Golem géant", effect = "summon", power = 75}
        },
        [6] = {
            {name = "Montagne en Marche", mana_cost = 90, description = "Montagne qui marche", effect = "mountain", power = 100},
            {name = "Prison de Basalte", mana_cost = 85, description = "Prison de pierre", effect = "prison", power = 95}
        },
        [7] = {
            {name = "Royaume Minéral", mana_cost = 120, description = "Crée un royaume de pierre", effect = "ultimate", power = 150},
            {name = "Cœur de la Terre", mana_cost = 110, description = "Puissance de la terre", effect = "earth_power", power = 140}
        }
    },
    
    AIR = {
        [1] = {
            {name = "Bourrasque", mana_cost = 5, description = "Vent qui repousse", effect = "push", power = 10},
            {name = "Souffle d'Allègement", mana_cost = 10, description = "Réduit le poids", effect = "lightness", power = 15}
        },
        [2] = {
            {name = "Lame de Vent", mana_cost = 20, description = "Lame d'air tranchante", effect = "blade", power = 25},
            {name = "Voile de Brise", mana_cost = 25, description = "Améliore la vitesse", effect = "speed", power = 30}
        },
        [3] = {
            {name = "Tornade Mineure", mana_cost = 35, description = "Petite tornade", effect = "tornado", power = 40},
            {name = "Bond Aérien", mana_cost = 30, description = "Saut amélioré", effect = "jump", power = 35}
        },
        [4] = {
            {name = "Mur de Vent", mana_cost = 50, description = "Mur d'air", effect = "wall", power = 60},
            {name = "Cyclone", mana_cost = 45, description = "Cyclone destructeur", effect = "cyclone", power = 55}
        },
        [5] = {
            {name = "Ouragan", mana_cost = 70, description = "Ouragan puissant", effect = "hurricane", power = 80},
            {name = "Lames Invisibles", mana_cost = 65, description = "Lames d'air invisibles", effect = "invisible_blades", power = 75}
        },
        [6] = {
            {name = "Avatar des Tempêtes", mana_cost = 90, description = "Avatar du vent", effect = "summon", power = 100},
            {name = "Respiration Céleste", mana_cost = 85, description = "Respiration du ciel", effect = "breath", power = 95}
        },
        [7] = {
            {name = "Tempête Primordiale", mana_cost = 120, description = "Tempête originelle", effect = "ultimate", power = 150},
            {name = "Souffle du Ciel", mana_cost = 110, description = "Souffle divin", effect = "divine_breath", power = 140}
        }
    },
    
    ICE = {
        [1] = {
            {name = "Éclat de Givre", mana_cost = 5, description = "Éclat de glace", effect = "projectile", power = 10},
            {name = "Givre au Sol", mana_cost = 10, description = "Glace au sol", effect = "ice_ground", power = 15}
        },
        [2] = {
            {name = "Dard de Glace", mana_cost = 20, description = "Dard de glace", effect = "projectile", power = 25},
            {name = "Bouclier de Givre", mana_cost = 25, description = "Bouclier de glace", effect = "shield", power = 30}
        },
        [3] = {
            {name = "Prison de Glace", mana_cost = 35, description = "Emprisonne dans la glace", effect = "trap", power = 40},
            {name = "Vent Hivernal", mana_cost = 30, description = "Vent glacial", effect = "wind", power = 35}
        },
        [4] = {
            {name = "Tempête de Neige", mana_cost = 50, description = "Tempête de neige", effect = "blizzard", power = 60},
            {name = "Arme de Glace", mana_cost = 45, description = "Crée une arme de glace", effect = "weapon", power = 55}
        },
        [5] = {
            {name = "Blizzard", mana_cost = 70, description = "Blizzard puissant", effect = "blizzard", power = 80},
            {name = "Colosse de Glace", mana_cost = 65, description = "Golem de glace", effect = "summon", power = 75}
        },
        [6] = {
            {name = "Cercueil Éternel", mana_cost = 90, description = "Cercueil de glace", effect = "coffin", power = 100},
            {name = "Hiver Sans Fin", mana_cost = 85, description = "Hiver éternel", effect = "eternal_winter", power = 95}
        },
        [7] = {
            {name = "Cœur du Gel", mana_cost = 120, description = "Cœur de glace", effect = "ultimate", power = 150},
            {name = "Vague de Glace", mana_cost = 110, description = "Vague de glace", effect = "ice_wave", power = 140}
        }
    },
    
    LIGHTNING = {
        [1] = {
            {name = "Étincelle", mana_cost = 5, description = "Petite étincelle", effect = "spark", power = 10},
            {name = "Décharge Mineure", mana_cost = 10, description = "Petite décharge", effect = "shock", power = 15}
        },
        [2] = {
            {name = "Flèche Électrique", mana_cost = 20, description = "Flèche de foudre", effect = "projectile", power = 25},
            {name = "Champ Statique", mana_cost = 25, description = "Champ électrique", effect = "field", power = 30}
        },
        [3] = {
            {name = "Chaîne d'Éclairs", mana_cost = 35, description = "Éclair en chaîne", effect = "chain", power = 40},
            {name = "Armure Fulgurante", mana_cost = 30, description = "Armure électrique", effect = "armor", power = 35}
        },
        [4] = {
            {name = "Orage Localisé", mana_cost = 50, description = "Orage local", effect = "storm", power = 60},
            {name = "Lance de Foudre", mana_cost = 45, description = "Lance de foudre", effect = "spear", power = 55}
        },
        [5] = {
            {name = "Tempête Foudroyante", mana_cost = 70, description = "Tempête de foudre", effect = "lightning_storm", power = 80},
            {name = "Dragon de Foudre", mana_cost = 65, description = "Dragon électrique", effect = "summon", power = 75}
        },
        [6] = {
            {name = "Avatar de l'Orage", mana_cost = 90, description = "Avatar de foudre", effect = "summon", power = 100},
            {name = "Jugement Divin", mana_cost = 85, description = "Jugement de foudre", effect = "judgment", power = 95}
        },
        [7] = {
            {name = "Cœur de l'Orage", mana_cost = 120, description = "Cœur de foudre", effect = "ultimate", power = 150},
            {name = "Cataclysme Fulgurant", mana_cost = 110, description = "Cataclysme de foudre", effect = "cataclysm", power = 140}
        }
    }
}

-- Fonctions utilitaires
function GetSpellInfo(element, circle, spellIndex)
    if not MAGIC_SPELLS[element] or not MAGIC_SPELLS[element][circle] then
        return nil
    end
    
    return MAGIC_SPELLS[element][circle][spellIndex]
end

function GetElementInfo(element)
    return MAGIC_CONFIG.ELEMENTS[element]
end

function GetCircleInfo(circle)
    return MAGIC_CONFIG.CIRCLES[circle]
end

function CanLearnSpell(ply, element, circle, spellIndex)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    
    local circleInfo = GetCircleInfo(circle)
    if not circleInfo then return false end
    
    local level = GetLevelFromXP(RPG_PLAYERS[ply:SteamID()].totalXP)
    if level < circleInfo.level_required then return false end
    
    -- Vérifier si le sort est déjà appris
    local steamid = ply:SteamID()
    if MAGIC_PLAYERS[steamid] and MAGIC_PLAYERS[steamid].spells[element] and MAGIC_PLAYERS[steamid].spells[element][circle] and MAGIC_PLAYERS[steamid].spells[element][circle][spellIndex] then
        return false
    end
    
    return true
end

print("[Magic System] Configuration chargée !")
