-- Système d'Aura pour Chevaliers
-- Configuration des voies et techniques d'Aura

RPG_AURA_SYSTEM = {}

-- Configuration des voies d'Aura
RPG_AURA_SYSTEM.PATHS = {
    ["bastion"] = {
        name = "Bastion",
        icon = "🛡️",
        description = "Voie défensive axée sur la résistance et le soutien",
        color = Color(100, 150, 255),
        focus = "défense"
    },
    ["destructeur"] = {
        name = "Destructeur", 
        icon = "⚔️",
        description = "Voie offensive axée sur les dégâts et la puissance",
        color = Color(255, 100, 100),
        focus = "attaque"
    },
    ["celere"] = {
        name = "Célère",
        icon = "⚡", 
        description = "Voie de mobilité axée sur la vitesse et les combos",
        color = Color(255, 255, 100),
        focus = "mobilité"
    }
}

-- Configuration des sceaux (niveaux requis)
RPG_AURA_SYSTEM.SEALS = {
    [1] = { level = 1, name = "Premier Sceau", description = "Début de l'Aura" },
    [2] = { level = 20, name = "Deuxième Sceau", description = "Aura renforcée" },
    [3] = { level = 40, name = "Troisième Sceau", description = "Maîtrise intermédiaire" },
    [4] = { level = 60, name = "Quatrième Sceau", description = "Aura avancée" },
    [5] = { level = 80, name = "Cinquième Sceau", description = "Maîtrise experte" },
    [6] = { level = 100, name = "Sixième Sceau", description = "Aura supérieure" },
    [7] = { level = 120, name = "Septième Sceau", description = "Fusion complète" }
}

-- Techniques communes (tous chevaliers)
RPG_AURA_SYSTEM.COMMON_TECHNIQUES = {
    ["peau_mana"] = {
        name = "Peau de Mana",
        icon = "🛡️",
        mana_cost = 10,
        description = "Réduit les dégâts subis (5→25%)",
        effect = "damage_reduction",
        min_seal = 1,
        swep_class = "weapon_aura_peau_mana"
    },
    ["lame_vibrante"] = {
        name = "Lame Vibrante", 
        icon = "⚔️",
        mana_cost = 15,
        description = "Augmente dégâts de mêlée (10→30%)",
        effect = "melee_damage_boost",
        min_seal = 1,
        swep_class = "weapon_aura_lame_vibrante"
    },
    ["elan_mana"] = {
        name = "Élan de Mana",
        icon = "💨",
        mana_cost = 8,
        description = "+Vitesse déplacement (5→25%)",
        effect = "speed_boost",
        min_seal = 1,
        swep_class = "weapon_aura_elan_mana"
    },
    ["onde_pression"] = {
        name = "Onde de Pression",
        icon = "💥",
        mana_cost = 12,
        description = "Repousse ennemis proches",
        effect = "knockback",
        min_seal = 1,
        swep_class = "weapon_aura_onde_pression"
    },
    ["coup_aura"] = {
        name = "Coup d'Aura",
        icon = "⚡",
        mana_cost = 20,
        description = "Slash d'énergie à distance",
        effect = "ranged_slash",
        min_seal = 2,
        swep_class = "weapon_aura_coup_aura"
    }
}

-- Techniques Bastion
RPG_AURA_SYSTEM.BASTION_TECHNIQUES = {
    [1] = { -- Premier Sceau
        ["peau_fer"] = {
            name = "Peau de Fer",
            icon = "🛡️",
            mana_cost = 10,
            description = "+10% résistance",
            effect = "resistance_boost",
            swep_class = "weapon_aura_bastion_peau_fer"
        },
        ["frappe_lourde"] = {
            name = "Frappe Lourde",
            icon = "🔨",
            mana_cost = 15,
            description = "+20% dégâts",
            effect = "damage_boost",
            swep_class = "weapon_aura_bastion_frappe_lourde"
        },
        ["onde_pression_mineure"] = {
            name = "Onde de Pression Mineure",
            icon = "💨",
            mana_cost = 12,
            description = "Petit knockback",
            effect = "small_knockback",
            swep_class = "weapon_aura_bastion_onde_mineure"
        }
    },
    [2] = { -- Deuxième Sceau
        ["garde_renforcee"] = {
            name = "Garde Renforcée",
            icon = "🛡️",
            mana_cost = 15,
            description = "Réduit 25% dégâts",
            effect = "damage_reduction",
            swep_class = "weapon_aura_bastion_garde_renforcee"
        },
        ["coup_arret"] = {
            name = "Coup d'Arrêt",
            icon = "⛔",
            mana_cost = 18,
            description = "Stun 1 sec",
            effect = "stun",
            swep_class = "weapon_aura_bastion_coup_arret"
        },
        ["mur_chair"] = {
            name = "Mur de Chair",
            icon = "🧱",
            mana_cost = 20,
            description = "Réduit dégâts alliés proches",
            effect = "ally_protection",
            swep_class = "weapon_aura_bastion_mur_chair"
        }
    },
    [3] = { -- Troisième Sceau
        ["mur_mana"] = {
            name = "Mur de Mana",
            icon = "🔮",
            mana_cost = 25,
            description = "Absorbe dégâts magiques",
            effect = "magic_absorption",
            swep_class = "weapon_aura_bastion_mur_mana"
        },
        ["contre_brutal"] = {
            name = "Contre Brutal",
            icon = "⚔️",
            mana_cost = 22,
            description = "Stun 0,5 sec",
            effect = "counter_stun",
            swep_class = "weapon_aura_bastion_contre_brutal"
        },
        ["onde_defensive"] = {
            name = "Onde Défensive",
            icon = "🛡️",
            mana_cost = 20,
            description = "Repousse projectiles",
            effect = "projectile_deflection",
            swep_class = "weapon_aura_bastion_onde_defensive"
        }
    },
    [4] = { -- Quatrième Sceau
        ["pilier_acier"] = {
            name = "Pilier d'Acier",
            icon = "🏗️",
            mana_cost = 25,
            description = "+30% défense 10 sec",
            effect = "defense_boost",
            swep_class = "weapon_aura_bastion_pilier_acier"
        },
        ["impact_rempart"] = {
            name = "Impact du Rempart",
            icon = "💥",
            mana_cost = 28,
            description = "Cône, stun 0,5 sec",
            effect = "cone_stun",
            swep_class = "weapon_aura_bastion_impact_rempart"
        },
        ["bouclier_aura"] = {
            name = "Bouclier d'Aura",
            icon = "🛡️",
            mana_cost = 30,
            description = "-20% dégâts magiques",
            effect = "magic_resistance",
            swep_class = "weapon_aura_bastion_bouclier_aura"
        }
    },
    [5] = { -- Cinquième Sceau
        ["bouclier_ardent"] = {
            name = "Bouclier Ardent",
            icon = "🔥",
            mana_cost = 35,
            description = "Renvoie 25% dégâts",
            effect = "damage_reflection",
            swep_class = "weapon_aura_bastion_bouclier_ardent"
        },
        ["choc_sismique"] = {
            name = "Choc Sismique",
            icon = "🌍",
            mana_cost = 35,
            description = "Stun 1 sec zone moyenne",
            effect = "area_stun",
            swep_class = "weapon_aura_bastion_choc_sismique"
        },
        ["aura_protective"] = {
            name = "Aura Protectrice",
            icon = "✨",
            mana_cost = 30,
            description = "Buff alliés",
            effect = "ally_buff",
            swep_class = "weapon_aura_bastion_aura_protective"
        }
    },
    [6] = { -- Sixième Sceau
        ["peau_sacree"] = {
            name = "Peau Sacrée",
            icon = "👑",
            mana_cost = 40,
            description = "+50% résistance 8 sec",
            effect = "high_resistance",
            swep_class = "weapon_aura_bastion_peau_sacree"
        },
        ["jugement_implacable"] = {
            name = "Jugement Implacable",
            icon = "⚖️",
            mana_cost = 45,
            description = "Grande vague, stun 1,5 sec",
            effect = "large_wave_stun",
            swep_class = "weapon_aura_bastion_jugement_implacable"
        },
        ["bastion_vivant"] = {
            name = "Bastion Vivant",
            icon = "🏰",
            mana_cost = 35,
            description = "Immunité renversement/étourdissement",
            effect = "immunity",
            swep_class = "weapon_aura_bastion_bastion_vivant"
        }
    },
    [7] = { -- Septième Sceau
        ["rempart_absolu"] = {
            name = "Rempart Absolu",
            icon = "🛡️",
            mana_cost = 50,
            description = "Invulnérable 5 sec",
            effect = "invulnerability",
            swep_class = "weapon_aura_bastion_rempart_absolu"
        },
        ["colere_bastion"] = {
            name = "Colère du Bastion",
            icon = "😡",
            mana_cost = 55,
            description = "Onde, stun lourd 2 sec",
            effect = "heavy_stun_wave",
            swep_class = "weapon_aura_bastion_colere_bastion"
        },
        ["mur_ages"] = {
            name = "Mur des Âges",
            icon = "🏛️",
            mana_cost = 60,
            description = "Barrière fixe",
            effect = "permanent_barrier",
            swep_class = "weapon_aura_bastion_mur_ages"
        }
    }
}

-- Techniques Destructeur
RPG_AURA_SYSTEM.DESTRUCTEUR_TECHNIQUES = {
    [1] = { -- Premier Sceau
        ["epee_lumineuse"] = {
            name = "Épée Lumineuse",
            icon = "✨",
            mana_cost = 10,
            description = "+20% dégâts",
            effect = "damage_boost",
            swep_class = "weapon_aura_destructeur_epee_lumineuse"
        },
        ["coup_aura_mineur"] = {
            name = "Coup d'Aura Mineur",
            icon = "⚡",
            mana_cost = 12,
            description = "Petit slash",
            effect = "small_slash",
            swep_class = "weapon_aura_destructeur_coup_mineur"
        },
        ["armure_legere"] = {
            name = "Armure Légère",
            icon = "🛡️",
            mana_cost = 8,
            description = "+5% résistance",
            effect = "light_resistance",
            swep_class = "weapon_aura_destructeur_armure_legere"
        }
    },
    [2] = { -- Deuxième Sceau
        ["impact_rapide"] = {
            name = "Impact Rapide",
            icon = "💨",
            mana_cost = 15,
            description = "+30% dégâts",
            effect = "high_damage_boost",
            swep_class = "weapon_aura_destructeur_impact_rapide"
        },
        ["posture_guerre"] = {
            name = "Posture de Guerre",
            icon = "⚔️",
            mana_cost = 12,
            description = "+20% attaque / -10% défense",
            effect = "berserker_mode",
            swep_class = "weapon_aura_destructeur_posture_guerre"
        },
        ["frappe_rupture"] = {
            name = "Frappe de Rupture",
            icon = "💥",
            mana_cost = 20,
            description = "Stun 1,5 sec",
            effect = "long_stun",
            swep_class = "weapon_aura_destructeur_frappe_rupture"
        }
    },
    [3] = { -- Troisième Sceau
        ["frappe_tranchante"] = {
            name = "Frappe Tranchante",
            icon = "🗡️",
            mana_cost = 15,
            description = "Coupe projectiles",
            effect = "projectile_cut",
            swep_class = "weapon_aura_destructeur_frappe_tranchante"
        },
        ["lame_impact"] = {
            name = "Lame d'Impact",
            icon = "⚡",
            mana_cost = 18,
            description = "Cône, stun 0,5 sec",
            effect = "cone_impact",
            swep_class = "weapon_aura_destructeur_lame_impact"
        },
        ["aura_protective"] = {
            name = "Aura Protectrice",
            icon = "🛡️",
            mana_cost = 12,
            description = "-10% dégâts",
            effect = "damage_reduction",
            swep_class = "weapon_aura_destructeur_aura_protective"
        }
    },
    [4] = { -- Quatrième Sceau
        ["epee_ardente"] = {
            name = "Épée Ardente",
            icon = "🔥",
            mana_cost = 20,
            description = "Brûlure (5 DPS)",
            effect = "burn_damage",
            swep_class = "weapon_aura_destructeur_epee_ardente"
        },
        ["lame_hurleuse"] = {
            name = "Lame Hurleuse",
            icon = "🌪️",
            mana_cost = 25,
            description = "Slash longue portée",
            effect = "long_range_slash",
            swep_class = "weapon_aura_destructeur_lame_hurleuse"
        },
        ["posture_stable"] = {
            name = "Posture Stable",
            icon = "🏔️",
            mana_cost = 15,
            description = "Réduit reculs",
            effect = "knockback_resistance",
            swep_class = "weapon_aura_destructeur_posture_stable"
        }
    },
    [5] = { -- Cinquième Sceau
        ["massacre"] = {
            name = "Massacre",
            icon = "💀",
            mana_cost = 30,
            description = "Combo 3 coups, dernier stun 1 sec",
            effect = "combo_finisher",
            swep_class = "weapon_aura_destructeur_massacre"
        },
        ["onde_cinglante"] = {
            name = "Onde Cinglante",
            icon = "⚡",
            mana_cost = 28,
            description = "Lame frontale",
            effect = "frontal_blade",
            swep_class = "weapon_aura_destructeur_onde_cinglante"
        },
        ["rage_bataille"] = {
            name = "Rage de Bataille",
            icon = "😡",
            mana_cost = 25,
            description = "+30% dégâts, +20% vitesse 10 sec",
            effect = "battle_rage",
            swep_class = "weapon_aura_destructeur_rage_bataille"
        }
    },
    [6] = { -- Sixième Sceau
        ["lame_dragon"] = {
            name = "Lame du Dragon",
            icon = "🐉",
            mana_cost = 35,
            description = "Fissure verticale, stun 1,5 sec",
            effect = "dragon_slash",
            swep_class = "weapon_aura_destructeur_lame_dragon"
        },
        ["carnage_aura"] = {
            name = "Carnage d'Aura",
            icon = "💀",
            mana_cost = 35,
            description = "Vagues circulaires",
            effect = "circular_waves",
            swep_class = "weapon_aura_destructeur_carnage_aura"
        },
        ["peau_bataille"] = {
            name = "Peau de Bataille",
            icon = "🛡️",
            mana_cost = 30,
            description = "+30% résistance 10 sec",
            effect = "battle_resistance",
            swep_class = "weapon_aura_destructeur_peau_bataille"
        }
    },
    [7] = { -- Septième Sceau
        ["epee_ame"] = {
            name = "Épée de l'Âme",
            icon = "👻",
            mana_cost = 50,
            description = "Onde à chaque coup",
            effect = "soul_wave",
            swep_class = "weapon_aura_destructeur_epee_ame"
        },
        ["jugement_destructeur"] = {
            name = "Jugement du Destructeur",
            icon = "⚖️",
            mana_cost = 55,
            description = "Immense slash, stun lourd 2 sec AOE",
            effect = "ultimate_slash",
            swep_class = "weapon_aura_destructeur_jugement_destructeur"
        },
        ["fureur_finale"] = {
            name = "Fureur Finale",
            icon = "💀",
            mana_cost = 60,
            description = "Dégâts doublés 8 sec",
            effect = "final_fury",
            swep_class = "weapon_aura_destructeur_fureur_finale"
        }
    }
}

-- Techniques Célère
RPG_AURA_SYSTEM.CELERE_TECHNIQUES = {
    [1] = { -- Premier Sceau
        ["souffle_leger"] = {
            name = "Souffle Léger",
            icon = "💨",
            mana_cost = 8,
            description = "+10% vitesse",
            effect = "speed_boost",
            swep_class = "weapon_aura_celere_souffle_leger"
        },
        ["frappe_agile"] = {
            name = "Frappe Agile",
            icon = "⚡",
            mana_cost = 10,
            description = "+10% dégâts",
            effect = "agile_damage",
            swep_class = "weapon_aura_celere_frappe_agile"
        },
        ["coup_rapide"] = {
            name = "Coup Rapide",
            icon = "💨",
            mana_cost = 12,
            description = "Attaque double",
            effect = "double_attack",
            swep_class = "weapon_aura_celere_coup_rapide"
        }
    },
    [2] = { -- Deuxième Sceau
        ["eclair_pas"] = {
            name = "Éclair de Pas",
            icon = "⚡",
            mana_cost = 12,
            description = "Dash instantané",
            effect = "instant_dash",
            swep_class = "weapon_aura_celere_eclair_pas"
        },
        ["tranche_aura_mineure"] = {
            name = "Tranche d'Aura Mineure",
            icon = "🗡️",
            mana_cost = 12,
            description = "Petit slash",
            effect = "minor_slash",
            swep_class = "weapon_aura_celere_tranche_mineure"
        },
        ["peau_rapide"] = {
            name = "Peau Rapide",
            icon = "💨",
            mana_cost = 10,
            description = "+10% résistance après esquive",
            effect = "dodge_resistance",
            swep_class = "weapon_aura_celere_peau_rapide"
        }
    },
    [3] = { -- Troisième Sceau
        ["double_pas"] = {
            name = "Double Pas",
            icon = "⚡",
            mana_cost = 15,
            description = "Dash enchaîné",
            effect = "chain_dash",
            swep_class = "weapon_aura_celere_double_pas"
        },
        ["lame_rapide"] = {
            name = "Lame Rapide",
            icon = "🗡️",
            mana_cost = 15,
            description = "Combo 3 coups",
            effect = "rapid_combo",
            swep_class = "weapon_aura_celere_lame_rapide"
        },
        ["reflexe_instinctif"] = {
            name = "Réflexe Instinctif",
            icon = "🧠",
            mana_cost = 12,
            description = "Réduit dégâts après esquive",
            effect = "instinctive_dodge",
            swep_class = "weapon_aura_celere_reflexe_instinctif"
        }
    },
    [4] = { -- Quatrième Sceau
        ["croissant_aura"] = {
            name = "Croissant d'Aura",
            icon = "🌙",
            mana_cost = 20,
            description = "Slash incurvé à distance",
            effect = "curved_slash",
            swep_class = "weapon_aura_celere_croissant_aura"
        },
        ["bond_aerien"] = {
            name = "Bond Aérien",
            icon = "🦅",
            mana_cost = 15,
            description = "Double saut",
            effect = "double_jump",
            swep_class = "weapon_aura_celere_bond_aerien"
        },
        ["lame_protectrice"] = {
            name = "Lame Protectrice",
            icon = "🛡️",
            mana_cost = 15,
            description = "Esquive + contre automatique",
            effect = "auto_counter",
            swep_class = "weapon_aura_celere_lame_protectrice"
        }
    },
    [5] = { -- Cinquième Sceau
        ["rafale_coups"] = {
            name = "Rafale de Coups",
            icon = "💨",
            mana_cost = 25,
            description = "Combo 5 attaques rapides",
            effect = "rapid_combo_5",
            swep_class = "weapon_aura_celere_rafale_coups"
        },
        ["pas_fantome"] = {
            name = "Pas Fantôme",
            icon = "👻",
            mana_cost = 20,
            description = "Intangible 1 sec",
            effect = "intangible",
            swep_class = "weapon_aura_celere_pas_fantome"
        },
        ["lame_tourbillonnante"] = {
            name = "Lame Tourbillonnante",
            icon = "🌪️",
            mana_cost = 25,
            description = "Attaque circulaire AOE",
            effect = "circular_attack",
            swep_class = "weapon_aura_celere_lame_tourbillonnante"
        }
    },
    [6] = { -- Sixième Sceau
        ["tranche_fulgurante"] = {
            name = "Tranche Fulgurante",
            icon = "⚡",
            mana_cost = 30,
            description = "Slash longue portée, stun léger 0,5-1 sec",
            effect = "lightning_slash",
            swep_class = "weapon_aura_celere_tranche_fulgurante"
        },
        ["danse_ombres"] = {
            name = "Danse d'Ombres",
            icon = "💃",
            mana_cost = 28,
            description = "Série de dashs + coups",
            effect = "shadow_dance",
            swep_class = "weapon_aura_celere_danse_ombres"
        },
        ["corps_fluide"] = {
            name = "Corps Fluide",
            icon = "💧",
            mana_cost = 25,
            description = "+25% résistance 8 sec",
            effect = "fluid_resistance",
            swep_class = "weapon_aura_celere_corps_fluide"
        }
    },
    [7] = { -- Septième Sceau
        ["danse_divine"] = {
            name = "Danse Divine",
            icon = "👼",
            mana_cost = 50,
            description = "Vitesse doublée, attaques multipliées 8 sec",
            effect = "divine_dance",
            swep_class = "weapon_aura_celere_danse_divine"
        },
        ["pluie_lames"] = {
            name = "Pluie de Lames",
            icon = "🌧️",
            mana_cost = 55,
            description = "Rafale de slashs",
            effect = "blade_rain",
            swep_class = "weapon_aura_celere_pluie_lames"
        },
        ["eclair_ame"] = {
            name = "Éclair de l'Âme",
            icon = "⚡",
            mana_cost = 60,
            description = "Charge en ligne, stun moyen 1,5 sec",
            effect = "soul_charge",
            swep_class = "weapon_aura_celere_eclair_ame"
        }
    }
}

-- Fonctions utilitaires
function GetAuraPathInfo(pathName)
    return RPG_AURA_SYSTEM.PATHS[pathName]
end

function GetAuraSealInfo(sealLevel)
    return RPG_AURA_SYSTEM.SEALS[sealLevel]
end

function GetCommonTechnique(techniqueName)
    return RPG_AURA_SYSTEM.COMMON_TECHNIQUES[techniqueName]
end

function GetPathTechnique(pathName, sealLevel, techniqueName)
    if pathName == "bastion" then
        return RPG_AURA_SYSTEM.BASTION_TECHNIQUES[sealLevel] and RPG_AURA_SYSTEM.BASTION_TECHNIQUES[sealLevel][techniqueName]
    elseif pathName == "destructeur" then
        return RPG_AURA_SYSTEM.DESTRUCTEUR_TECHNIQUES[sealLevel] and RPG_AURA_SYSTEM.DESTRUCTEUR_TECHNIQUES[sealLevel][techniqueName]
    elseif pathName == "celere" then
        return RPG_AURA_SYSTEM.CELERE_TECHNIQUES[sealLevel] and RPG_AURA_SYSTEM.CELERE_TECHNIQUES[sealLevel][techniqueName]
    end
    return nil
end

function GetAllAuraPaths()
    return RPG_AURA_SYSTEM.PATHS
end

function GetAllAuraSeals()
    return RPG_AURA_SYSTEM.SEALS
end

function IsValidAuraPath(pathName)
    return RPG_AURA_SYSTEM.PATHS[pathName] ~= nil
end

function IsValidAuraSeal(sealLevel)
    return RPG_AURA_SYSTEM.SEALS[sealLevel] ~= nil
end

print("[RPG Aura System] Configuration des techniques d'Aura chargée !")
