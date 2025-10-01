-- Système de Deck Unifié pour Aura et Magie
-- Gestion des techniques en combat avec binds rapides

RPG_DECK_SYSTEM = {}

-- Configuration des binds
RPG_DECK_SYSTEM.BINDS = {
    [1] = "A",
    [2] = "R", 
    [3] = "T",
    [4] = "V",
    [5] = "E"
}

-- Configuration des decks
RPG_DECK_SYSTEM.MAX_DECKS = 3
RPG_DECK_SYSTEM.MAX_TECHNIQUES_PER_DECK = 5
RPG_DECK_SYSTEM.SWITCH_BIND = "F"

-- Structure d'un deck
local function CreateEmptyDeck()
    return {
        name = "Deck 1",
        techniques = {
            [1] = nil, -- A
            [2] = nil, -- R
            [3] = nil, -- T
            [4] = nil, -- V
            [5] = nil  -- E
        },
        created_at = os.time(),
        last_used = os.time()
    }
end

-- Structure des données de deck d'un joueur
local function CreateEmptyDeckData()
    return {
        current_deck = 1,
        decks = {
            [1] = CreateEmptyDeck(),
            [2] = CreateEmptyDeck(),
            [3] = CreateEmptyDeck()
        },
        cooldowns = {
            [1] = 0, -- A
            [2] = 0, -- R
            [3] = 0, -- T
            [4] = 0, -- V
            [5] = 0  -- E
        },
        last_switch = 0
    }
end

-- Techniques d'Aura (basées sur votre liste précédente)
RPG_DECK_SYSTEM.AURA_TECHNIQUES = {
    -- Techniques communes
    ["peau_mana"] = {
        name = "Peau de Mana",
        icon = "🛡️",
        mana_cost = 10,
        cooldown = 30,
        duration = 20,
        description = "Réduit les dégâts subis (5→25%)",
        effect = "damage_reduction",
        min_seal = 1,
        path = "common",
        type = "buff"
    },
    ["lame_vibrante"] = {
        name = "Lame Vibrante",
        icon = "⚔️",
        mana_cost = 15,
        cooldown = 25,
        duration = 15,
        description = "Augmente dégâts de mêlée (10→30%)",
        effect = "melee_damage_boost",
        min_seal = 1,
        path = "common",
        type = "buff"
    },
    ["elan_mana"] = {
        name = "Élan de Mana",
        icon = "💨",
        mana_cost = 8,
        cooldown = 20,
        duration = 10,
        description = "+Vitesse déplacement (5→25%)",
        effect = "speed_boost",
        min_seal = 1,
        path = "common",
        type = "buff"
    },
    ["onde_pression"] = {
        name = "Onde de Pression",
        icon = "💥",
        mana_cost = 12,
        cooldown = 15,
        duration = 0,
        description = "Repousse ennemis proches",
        effect = "knockback",
        min_seal = 1,
        path = "common",
        type = "instant"
    },
    ["coup_aura"] = {
        name = "Coup d'Aura",
        icon = "⚡",
        mana_cost = 20,
        cooldown = 35,
        duration = 0,
        description = "Slash d'énergie à distance",
        effect = "ranged_slash",
        min_seal = 2,
        path = "common",
        type = "instant"
    },
    
    -- Techniques Bastion
    ["bastion_peau_fer"] = {
        name = "Peau de Fer",
        icon = "🛡️",
        mana_cost = 10,
        cooldown = 30,
        duration = 25,
        description = "+10% résistance",
        effect = "resistance_boost",
        min_seal = 1,
        path = "bastion",
        type = "buff"
    },
    ["bastion_frappe_lourde"] = {
        name = "Frappe Lourde",
        icon = "🔨",
        mana_cost = 15,
        cooldown = 20,
        duration = 0,
        description = "+20% dégâts",
        effect = "damage_boost",
        min_seal = 1,
        path = "bastion",
        type = "instant"
    },
    ["bastion_garde_renforcee"] = {
        name = "Garde Renforcée",
        icon = "🛡️",
        mana_cost = 15,
        cooldown = 35,
        duration = 30,
        description = "Réduit 25% dégâts",
        effect = "damage_reduction",
        min_seal = 2,
        path = "bastion",
        type = "buff"
    },
    ["bastion_rempart_absolu"] = {
        name = "Rempart Absolu",
        icon = "🛡️",
        mana_cost = 50,
        cooldown = 120,
        duration = 5,
        description = "Invulnérable 5 sec",
        effect = "invulnerability",
        min_seal = 7,
        path = "bastion",
        type = "buff"
    },
    
    -- Techniques Destructeur
    ["destructeur_epee_lumineuse"] = {
        name = "Épée Lumineuse",
        icon = "✨",
        mana_cost = 10,
        cooldown = 25,
        duration = 20,
        description = "+20% dégâts",
        effect = "damage_boost",
        min_seal = 1,
        path = "destructeur",
        type = "buff"
    },
    ["destructeur_impact_rapide"] = {
        name = "Impact Rapide",
        icon = "💨",
        mana_cost = 15,
        cooldown = 20,
        duration = 0,
        description = "+30% dégâts",
        effect = "high_damage_boost",
        min_seal = 2,
        path = "destructeur",
        type = "instant"
    },
    ["destructeur_jugement_destructeur"] = {
        name = "Jugement du Destructeur",
        icon = "⚖️",
        mana_cost = 55,
        cooldown = 90,
        duration = 0,
        description = "Immense slash, stun lourd 2 sec AOE",
        effect = "ultimate_slash",
        min_seal = 7,
        path = "destructeur",
        type = "instant"
    },
    
    -- Techniques Célère
    ["celere_souffle_leger"] = {
        name = "Souffle Léger",
        icon = "💨",
        mana_cost = 8,
        cooldown = 20,
        duration = 15,
        description = "+10% vitesse",
        effect = "speed_boost",
        min_seal = 1,
        path = "celere",
        type = "buff"
    },
    ["celere_eclair_pas"] = {
        name = "Éclair de Pas",
        icon = "⚡",
        mana_cost = 12,
        cooldown = 15,
        duration = 0,
        description = "Dash instantané",
        effect = "instant_dash",
        min_seal = 2,
        path = "celere",
        type = "instant"
    },
    ["celere_danse_divine"] = {
        name = "Danse Divine",
        icon = "👼",
        mana_cost = 50,
        cooldown = 100,
        duration = 8,
        description = "Vitesse doublée, attaques multipliées 8 sec",
        effect = "divine_dance",
        min_seal = 7,
        path = "celere",
        type = "buff"
    }
}

-- Techniques de Magie (basées sur votre liste précédente)
RPG_DECK_SYSTEM.MAGIC_TECHNIQUES = {
    -- Feu
    ["feu_etincelle"] = {
        name = "Étincelle",
        icon = "🔥",
        mana_cost = 5,
        cooldown = 10,
        duration = 0,
        description = "Petite flamme qui brûle l'ennemi",
        effect = "fire_damage",
        min_circle = 1,
        element = "fire",
        type = "instant"
    },
    ["feu_boule_feu"] = {
        name = "Boule de Feu",
        icon = "🔥",
        mana_cost = 15,
        cooldown = 20,
        duration = 0,
        description = "Projectile de feu explosif",
        effect = "fireball",
        min_circle = 2,
        element = "fire",
        type = "projectile"
    },
    ["feu_mur_feu"] = {
        name = "Mur de Feu",
        icon = "🔥",
        mana_cost = 30,
        cooldown = 45,
        duration = 15,
        description = "Barrière de flammes",
        effect = "fire_wall",
        min_circle = 4,
        element = "fire",
        type = "area"
    },
    
    -- Eau
    ["eau_jet_eau"] = {
        name = "Jet d'Eau",
        icon = "💧",
        mana_cost = 8,
        cooldown = 12,
        duration = 0,
        description = "Jet d'eau puissant",
        effect = "water_jet",
        min_circle = 1,
        element = "water",
        type = "instant"
    },
    ["eau_soin"] = {
        name = "Soin",
        icon = "💚",
        mana_cost = 12,
        cooldown = 25,
        duration = 0,
        description = "Restaure la santé",
        effect = "heal",
        min_circle = 2,
        element = "water",
        type = "instant"
    },
    ["eau_tsunami"] = {
        name = "Tsunami",
        icon = "🌊",
        mana_cost = 50,
        cooldown = 90,
        duration = 0,
        description = "Vague géante destructrice",
        effect = "tsunami",
        min_circle = 7,
        element = "water",
        type = "area"
    },
    
    -- Pierre
    ["pierre_rocher"] = {
        name = "Rocher",
        icon = "🪨",
        mana_cost = 10,
        cooldown = 15,
        duration = 0,
        description = "Lance un rocher",
        effect = "rock_throw",
        min_circle = 1,
        element = "earth",
        type = "projectile"
    },
    ["pierre_mur_pierre"] = {
        name = "Mur de Pierre",
        icon = "🧱",
        mana_cost = 25,
        cooldown = 40,
        duration = 20,
        description = "Barrière de pierre",
        effect = "stone_wall",
        min_circle = 3,
        element = "earth",
        type = "area"
    },
    
    -- Vent
    ["vent_rafale"] = {
        name = "Rafale",
        icon = "💨",
        mana_cost = 8,
        cooldown = 12,
        duration = 0,
        description = "Rafale de vent",
        effect = "wind_blast",
        min_circle = 1,
        element = "air",
        type = "instant"
    },
    ["vent_tornade"] = {
        name = "Tornade",
        icon = "🌪️",
        mana_cost = 35,
        cooldown = 60,
        duration = 10,
        description = "Tornade destructrice",
        effect = "tornado",
        min_circle = 5,
        element = "air",
        type = "area"
    },
    
    -- Glace
    ["glace_glacon"] = {
        name = "Glacon",
        icon = "🧊",
        mana_cost = 10,
        cooldown = 15,
        duration = 0,
        description = "Lance un glacon",
        effect = "ice_shard",
        min_circle = 1,
        element = "ice",
        type = "projectile"
    },
    ["glace_blizzard"] = {
        name = "Blizzard",
        icon = "❄️",
        mana_cost = 40,
        cooldown = 80,
        duration = 12,
        description = "Tempête de glace",
        effect = "blizzard",
        min_circle = 6,
        element = "ice",
        type = "area"
    },
    
    -- Foudre
    ["foudre_eclair"] = {
        name = "Éclair",
        icon = "⚡",
        mana_cost = 12,
        cooldown = 18,
        duration = 0,
        description = "Éclair instantané",
        effect = "lightning",
        min_circle = 2,
        element = "lightning",
        type = "instant"
    },
    ["foudre_orage"] = {
        name = "Orage",
        icon = "⛈️",
        mana_cost = 45,
        cooldown = 100,
        duration = 15,
        description = "Orage destructeur",
        effect = "thunderstorm",
        min_circle = 7,
        element = "lightning",
        type = "area"
    }
}

-- Fonctions utilitaires
function GetDeckBindName(bindIndex)
    return RPG_DECK_SYSTEM.BINDS[bindIndex]
end

function GetAuraTechnique(techniqueName)
    return RPG_DECK_SYSTEM.AURA_TECHNIQUES[techniqueName]
end

function GetMagicTechnique(techniqueName)
    return RPG_DECK_SYSTEM.MAGIC_TECHNIQUES[techniqueName]
end

function GetAllAuraTechniques()
    return RPG_DECK_SYSTEM.AURA_TECHNIQUES
end

function GetAllMagicTechniques()
    return RPG_DECK_SYSTEM.MAGIC_TECHNIQUES
end

function CreateEmptyDeck()
    return {
        name = "Deck 1",
        techniques = {
            [1] = nil, -- A
            [2] = nil, -- R
            [3] = nil, -- T
            [4] = nil, -- V
            [5] = nil  -- E
        },
        created_at = os.time(),
        last_used = os.time()
    }
end

function CreateEmptyDeckData()
    return {
        current_deck = 1,
        decks = {
            [1] = CreateEmptyDeck(),
            [2] = CreateEmptyDeck(),
            [3] = CreateEmptyDeck()
        },
        cooldowns = {
            [1] = 0, -- A
            [2] = 0, -- R
            [3] = 0, -- T
            [4] = 0, -- V
            [5] = 0  -- E
        },
        last_switch = 0
    }
end

function IsValidDeckIndex(index)
    return index >= 1 and index <= RPG_DECK_SYSTEM.MAX_DECKS
end

function IsValidBindIndex(index)
    return index >= 1 and index <= RPG_DECK_SYSTEM.MAX_TECHNIQUES_PER_DECK
end

print("[RPG Deck System] Système de deck unifié chargé !")
