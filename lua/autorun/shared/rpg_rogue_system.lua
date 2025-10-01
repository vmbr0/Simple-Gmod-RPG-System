-- Système de Voleur - Flux d'Ombre
-- Configuration des courants et techniques pour les voleurs

RPG_ROGUE_SYSTEM = {}

-- Configuration des courants de voleur
RPG_ROGUE_SYSTEM.CURRENTS = {
    ["ombre"] = {
        name = "Courant de l'Ombre",
        icon = "🌌",
        description = "Furtivité maximale, invisibilité longue durée, illusions pour tromper l'ennemi",
        color = Color(100, 50, 150),
        focus = "furtivité"
    },
    ["faucon"] = {
        name = "Courant du Faucon",
        icon = "🦅",
        description = "Perception et détection des ennemis à distance, voir à travers obstacles fins",
        color = Color(150, 100, 50),
        focus = "perception"
    },
    ["eclair"] = {
        name = "Courant de l'Éclair",
        icon = "⚡",
        description = "Vitesse et mobilité, dash, attaques rapides et déplacements surprenants",
        color = Color(255, 200, 100),
        focus = "mobilité"
    }
}

-- Configuration des étapes du Flux d'Ombre
RPG_ROGUE_SYSTEM.SHADOW_STEPS = {
    [1] = { level = 1, name = "L'Ombre naissante", description = "Premiers pas dans l'art de l'ombre" },
    [2] = { level = 20, name = "L'Ombre fugace", description = "L'ombre devient plus fluide" },
    [3] = { level = 40, name = "L'Ombre fluide", description = "Maîtrise intermédiaire de l'ombre" },
    [4] = { level = 60, name = "L'Ombre spectrale", description = "L'ombre prend forme spectrale" },
    [5] = { level = 80, name = "L'Ombre astrale", description = "L'ombre transcende le physique" },
    [6] = { level = 100, name = "L'Ombre insaisissable", description = "L'ombre devient insaisissable" },
    [7] = { level = 120, name = "L'Ombre absolue", description = "Maîtrise absolue de l'ombre" }
}

-- Techniques du Courant de l'Ombre
RPG_ROGUE_SYSTEM.OMBRE_TECHNIQUES = {
    [1] = { -- L'Ombre naissante
        ["pas_ombre"] = {
            name = "Pas dans l'ombre",
            icon = "👤",
            ether_cost = 5,
            cooldown = 5,
            duration = 3,
            description = "Se fond brièvement dans les ombres",
            effect = "shadow_blend",
            swep_class = "weapon_rogue_ombre_pas_ombre"
        },
        ["sens_mouvement"] = {
            name = "Sens du mouvement",
            icon = "👁️",
            ether_cost = 3,
            cooldown = 3,
            duration = 5,
            description = "Détecte ennemis proches",
            effect = "movement_sense",
            swep_class = "weapon_rogue_ombre_sens_mouvement"
        }
    },
    [2] = { -- L'Ombre fugace
        ["invisibilite_fugace"] = {
            name = "Invisibilité fugace",
            icon = "👻",
            ether_cost = 8,
            cooldown = 8,
            duration = 5,
            description = "Disparaît des regards quelques secondes",
            effect = "fleet_invisibility",
            swep_class = "weapon_rogue_ombre_invisibilite_fugace"
        },
        ["deplacement_silencieux"] = {
            name = "Déplacement silencieux",
            icon = "👣",
            ether_cost = 6,
            cooldown = 6,
            duration = 0,
            description = "Déplacement rapide sans alerter ennemis",
            effect = "silent_movement",
            swep_class = "weapon_rogue_ombre_deplacement_silencieux"
        }
    },
    [3] = { -- L'Ombre fluide
        ["double_illusion_mineure"] = {
            name = "Double illusion mineure",
            icon = "🪞",
            ether_cost = 10,
            cooldown = 10,
            duration = 8,
            description = "Crée un reflet trompeur",
            effect = "minor_illusion",
            swep_class = "weapon_rogue_ombre_double_illusion_mineure"
        },
        ["chaine_pas_silencieux"] = {
            name = "Chaîne de pas silencieux",
            icon = "🔗",
            ether_cost = 9,
            cooldown = 8,
            duration = 0,
            description = "Enchaîne plusieurs déplacements furtifs",
            effect = "silent_chain",
            swep_class = "weapon_rogue_ombre_chaine_pas_silencieux"
        }
    },
    [4] = { -- L'Ombre spectrale
        ["camouflage_partiel"] = {
            name = "Camouflage partiel",
            icon = "🎭",
            ether_cost = 12,
            cooldown = 12,
            duration = 10,
            description = "Se fond dans l'environnement",
            effect = "partial_camouflage",
            swep_class = "weapon_rogue_ombre_camouflage_partiel"
        },
        ["illusions_perturbantes"] = {
            name = "Illusions perturbantes",
            icon = "🌀",
            ether_cost = 14,
            cooldown = 14,
            duration = 12,
            description = "Plusieurs doubles mineurs pour distraire",
            effect = "disturbing_illusions",
            swep_class = "weapon_rogue_ombre_illusions_perturbantes"
        }
    },
    [5] = { -- L'Ombre astrale
        ["fumee_fantomatique"] = {
            name = "Fumée fantomatique",
            icon = "💨",
            ether_cost = 16,
            cooldown = 16,
            duration = 15,
            description = "Traînée illusoire qui confond poursuivants",
            effect = "phantom_smoke",
            swep_class = "weapon_rogue_ombre_fumee_fantomatique"
        },
        ["traversee_obstacles_legers"] = {
            name = "Traversée d'obstacles légers",
            icon = "🚪",
            ether_cost = 18,
            cooldown = 15,
            duration = 0,
            description = "Passe à travers barrières mineures",
            effect = "light_obstacle_pass",
            swep_class = "weapon_rogue_ombre_traversee_obstacles_legers"
        }
    },
    [6] = { -- L'Ombre insaisissable
        ["fusion_ombre"] = {
            name = "Fusion avec l'ombre",
            icon = "🌑",
            ether_cost = 22,
            cooldown = 18,
            duration = 12,
            description = "Mouvement fluide, presque imperceptible",
            effect = "shadow_fusion",
            swep_class = "weapon_rogue_ombre_fusion_ombre"
        },
        ["illusions_avancees"] = {
            name = "Illusions avancées",
            icon = "🎪",
            ether_cost = 24,
            cooldown = 20,
            duration = 15,
            description = "Doubles presque tangibles attirant plusieurs ennemis",
            effect = "advanced_illusions",
            swep_class = "weapon_rogue_ombre_illusions_avancees"
        }
    },
    [7] = { -- L'Ombre absolue
        ["invisibilite_parfaite"] = {
            name = "Invisibilité parfaite",
            icon = "👻",
            ether_cost = 30,
            cooldown = 25,
            duration = 20,
            description = "Indétectable pour tous",
            effect = "perfect_invisibility",
            swep_class = "weapon_rogue_ombre_invisibilite_parfaite"
        },
        ["ombres_multiples"] = {
            name = "Ombres multiples",
            icon = "👥",
            ether_cost = 32,
            cooldown = 25,
            duration = 18,
            description = "Plusieurs reflets réalistes pour tromper ennemis",
            effect = "multiple_shadows",
            swep_class = "weapon_rogue_ombre_ombres_multiples"
        },
        ["transcendance_ombres"] = {
            name = "Transcendance des ombres",
            icon = "🌌",
            ether_cost = 35,
            cooldown = 30,
            duration = 0,
            description = "Déplacement à travers murs et obstacles solides",
            effect = "shadow_transcendence",
            swep_class = "weapon_rogue_ombre_transcendance_ombres"
        }
    }
}

-- Techniques du Courant du Faucon
RPG_ROGUE_SYSTEM.FAUCON_TECHNIQUES = {
    [1] = { -- L'Ombre naissante
        ["detection_immediate"] = {
            name = "Détection immédiate",
            icon = "👁️",
            ether_cost = 4,
            cooldown = 4,
            duration = 6,
            description = "Perçoit ennemis proches",
            effect = "immediate_detection",
            swep_class = "weapon_rogue_faucon_detection_immediate"
        }
    },
    [2] = { -- L'Ombre fugace
        ["vision_accrue"] = {
            name = "Vision accrue",
            icon = "🔍",
            ether_cost = 6,
            cooldown = 6,
            duration = 8,
            description = "Voit mieux dans l'obscurité ou obstacles légers",
            effect = "enhanced_vision",
            swep_class = "weapon_rogue_faucon_vision_accrue"
        }
    },
    [3] = { -- L'Ombre fluide
        ["detection_amelioree"] = {
            name = "Détection améliorée",
            icon = "🎯",
            ether_cost = 9,
            cooldown = 8,
            duration = 10,
            description = "Perçoit ennemis cachés ou partiellement dissimulés",
            effect = "enhanced_detection",
            swep_class = "weapon_rogue_faucon_detection_amelioree"
        },
        ["flair_subtil"] = {
            name = "Flair subtil",
            icon = "👃",
            ether_cost = 8,
            cooldown = 7,
            duration = 8,
            description = "Ressent mouvements et intentions des adversaires proches",
            effect = "subtle_flair",
            swep_class = "weapon_rogue_faucon_flair_subtil"
        }
    },
    [4] = { -- L'Ombre spectrale
        ["radar_furtif"] = {
            name = "Radar furtif",
            icon = "📡",
            ether_cost = 12,
            cooldown = 10,
            duration = 12,
            description = "Perçoit ennemis dans une zone étendue",
            effect = "stealth_radar",
            swep_class = "weapon_rogue_faucon_radar_furtif"
        },
        ["vision_obstacles_legers"] = {
            name = "Vision à travers obstacles légers",
            icon = "👁️‍🗨️",
            ether_cost = 14,
            cooldown = 12,
            duration = 10,
            description = "Détecte silhouettes derrière cloisons fines",
            effect = "light_obstacle_vision",
            swep_class = "weapon_rogue_faucon_vision_obstacles_legers"
        }
    },
    [5] = { -- L'Ombre astrale
        ["perception_distante"] = {
            name = "Perception distante",
            icon = "🔭",
            ether_cost = 18,
            cooldown = 15,
            duration = 15,
            description = "Sente la présence d'ennemis à longue portée",
            effect = "distant_perception",
            swep_class = "weapon_rogue_faucon_perception_distante"
        }
    },
    [6] = { -- L'Ombre insaisissable
        ["vision_etendue"] = {
            name = "Vision étendue",
            icon = "👁️",
            ether_cost = 22,
            cooldown = 18,
            duration = 12,
            description = "Voit à travers murs fins et structures légères",
            effect = "extended_vision",
            swep_class = "weapon_rogue_faucon_vision_etendue"
        }
    },
    [7] = { -- L'Ombre absolue
        ["perception_ultime"] = {
            name = "Perception ultime",
            icon = "🌟",
            ether_cost = 28,
            cooldown = 20,
            duration = 20,
            description = "Détecte tous les ennemis dans l'environnement",
            effect = "ultimate_perception",
            swep_class = "weapon_rogue_faucon_perception_ultime"
        },
        ["vision_invisible"] = {
            name = "Vision de l'invisible",
            icon = "👁️‍🗨️",
            ether_cost = 32,
            cooldown = 22,
            duration = 18,
            description = "Voit à travers obstacles épais et détecte toutes les présences ennemies",
            effect = "invisible_vision",
            swep_class = "weapon_rogue_faucon_vision_invisible"
        }
    }
}

-- Techniques du Courant de l'Éclair
RPG_ROGUE_SYSTEM.ECLAIR_TECHNIQUES = {
    [1] = { -- L'Ombre naissante
        ["dash_rapide"] = {
            name = "Dash rapide",
            icon = "💨",
            ether_cost = 5,
            cooldown = 5,
            duration = 0,
            description = "Déplacement instantané court",
            effect = "quick_dash",
            swep_class = "weapon_rogue_eclair_dash_rapide"
        }
    },
    [2] = { -- L'Ombre fugace
        ["attaque_surprise"] = {
            name = "Attaque surprise",
            icon = "🗡️",
            ether_cost = 8,
            cooldown = 6,
            duration = 0,
            description = "Frappe rapide depuis l'ombre ou après dash",
            effect = "surprise_attack",
            swep_class = "weapon_rogue_eclair_attaque_surprise"
        }
    },
    [3] = { -- L'Ombre fluide
        ["double_dash"] = {
            name = "Double dash",
            icon = "⚡",
            ether_cost = 10,
            cooldown = 8,
            duration = 0,
            description = "Enchaîne deux déplacements rapides",
            effect = "double_dash",
            swep_class = "weapon_rogue_eclair_double_dash"
        },
        ["combo_eclair"] = {
            name = "Combo éclair",
            icon = "⚡",
            ether_cost = 12,
            cooldown = 10,
            duration = 0,
            description = "Attaque rapide en succession",
            effect = "lightning_combo",
            swep_class = "weapon_rogue_eclair_combo_eclair"
        }
    },
    [4] = { -- L'Ombre spectrale
        ["deplacement_agile"] = {
            name = "Déplacement agile",
            icon = "🤸",
            ether_cost = 14,
            cooldown = 12,
            duration = 8,
            description = "Saut et esquive améliorés",
            effect = "agile_movement",
            swep_class = "weapon_rogue_eclair_deplacement_agile"
        },
        ["attaque_courant"] = {
            name = "Attaque en courant",
            icon = "🏃",
            ether_cost = 16,
            cooldown = 12,
            duration = 0,
            description = "Frappe pendant le dash",
            effect = "running_attack",
            swep_class = "weapon_rogue_eclair_attaque_courant"
        }
    },
    [5] = { -- L'Ombre astrale
        ["sprint_prolonge"] = {
            name = "Sprint prolongé",
            icon = "🏃‍♂️",
            ether_cost = 18,
            cooldown = 15,
            duration = 12,
            description = "Vitesse accrue sur durée prolongée",
            effect = "extended_sprint",
            swep_class = "weapon_rogue_eclair_sprint_prolonge"
        },
        ["deplacement_fantome"] = {
            name = "Déplacement fantôme",
            icon = "👻",
            ether_cost = 20,
            cooldown = 16,
            duration = 0,
            description = "Dash traversant légèrement ennemis",
            effect = "phantom_movement",
            swep_class = "weapon_rogue_eclair_deplacement_fantome"
        }
    },
    [6] = { -- L'Ombre insaisissable
        ["traverse_obstacles_legers"] = {
            name = "Traverse obstacles légers",
            icon = "🚪",
            ether_cost = 22,
            cooldown = 18,
            duration = 0,
            description = "Franchit barrières mineures",
            effect = "light_obstacle_traverse",
            swep_class = "weapon_rogue_eclair_traverse_obstacles_legers"
        },
        ["dash_multiple"] = {
            name = "Dash multiple",
            icon = "⚡",
            ether_cost = 24,
            cooldown = 20,
            duration = 0,
            description = "Plusieurs déplacements rapides consécutifs",
            effect = "multiple_dash",
            swep_class = "weapon_rogue_eclair_dash_multiple"
        }
    },
    [7] = { -- L'Ombre absolue
        ["mobilite_supreme"] = {
            name = "Mobilité suprême",
            icon = "🌟",
            ether_cost = 28,
            cooldown = 20,
            duration = 15,
            description = "Vitesse et fluidité maximales",
            effect = "supreme_mobility",
            swep_class = "weapon_rogue_eclair_mobilite_supreme"
        },
        ["dash_ultime"] = {
            name = "Dash ultime",
            icon = "⚡",
            ether_cost = 32,
            cooldown = 22,
            duration = 0,
            description = "Déplacements multiples + attaques surprises",
            effect = "ultimate_dash",
            swep_class = "weapon_rogue_eclair_dash_ultime"
        },
        ["transcendance_physique"] = {
            name = "Transcendance physique",
            icon = "🌌",
            ether_cost = 35,
            cooldown = 25,
            duration = 0,
            description = "Franchit murs et obstacles solides à volonté",
            effect = "physical_transcendence",
            swep_class = "weapon_rogue_eclair_transcendance_physique"
        }
    }
}

-- Fonctions utilitaires
function GetRogueCurrentInfo(currentName)
    return RPG_ROGUE_SYSTEM.CURRENTS[currentName]
end

function GetRogueShadowStepInfo(stepLevel)
    return RPG_ROGUE_SYSTEM.SHADOW_STEPS[stepLevel]
end

function GetRogueTechnique(currentName, stepLevel, techniqueName)
    if currentName == "ombre" then
        return RPG_ROGUE_SYSTEM.OMBRE_TECHNIQUES[stepLevel] and RPG_ROGUE_SYSTEM.OMBRE_TECHNIQUES[stepLevel][techniqueName]
    elseif currentName == "faucon" then
        return RPG_ROGUE_SYSTEM.FAUCON_TECHNIQUES[stepLevel] and RPG_ROGUE_SYSTEM.FAUCON_TECHNIQUES[stepLevel][techniqueName]
    elseif currentName == "eclair" then
        return RPG_ROGUE_SYSTEM.ECLAIR_TECHNIQUES[stepLevel] and RPG_ROGUE_SYSTEM.ECLAIR_TECHNIQUES[stepLevel][techniqueName]
    end
    return nil
end

function GetAllRogueCurrents()
    return RPG_ROGUE_SYSTEM.CURRENTS
end

function GetAllRogueShadowSteps()
    return RPG_ROGUE_SYSTEM.SHADOW_STEPS
end

function IsValidRogueCurrent(currentName)
    return RPG_ROGUE_SYSTEM.CURRENTS[currentName] ~= nil
end

function IsValidRogueShadowStep(stepLevel)
    return RPG_ROGUE_SYSTEM.SHADOW_STEPS[stepLevel] ~= nil
end

print("[RPG Rogue System] Configuration des techniques de voleur chargée !")
