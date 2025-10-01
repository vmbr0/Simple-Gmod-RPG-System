# Documentation Technique - Système de Magie

## Architecture du Système

### Structure des Fichiers
```
magic_system/
├── addon.txt                           # Informations de l'addon
├── README.md                           # Documentation utilisateur
├── TECHNICAL.md                        # Documentation technique
└── lua/
    ├── autorun/
    │   ├── server/
    │   │   ├── magic_player.lua        # Gestion des joueurs magiques
    │   │   ├── magic_network.lua       # Communication réseau
    │   │   ├── magic_effects.lua       # Effets magiques
    │   │   ├── magic_admin.lua         # Commandes administrateur
    │   │   ├── magic_test.lua          # Tests et validation
    │   │   └── magic_updater.lua       # Mise à jour et maintenance
    │   ├── client/
    │   │   ├── magic_ui.lua            # Interface utilisateur
    │   │   └── magic_notifications.lua # Notifications client
    │   └── shared/
    │       ├── magic_config.lua        # Configuration
    │       └── magic_compatibility.lua # Compatibilité RPG
```

## Configuration

### Variables Globales
- `MAGIC_CONFIG` : Configuration principale du système
- `MAGIC_SPELLS` : Définition de tous les sorts
- `MAGIC_PLAYERS` : Données magiques des joueurs

### Structure des Données

#### MAGIC_CONFIG
```lua
MAGIC_CONFIG = {
    BASE_MANA = 100,                    -- Mana de base
    MANA_REGEN_RATE = 1.0,             -- Régénération mana/sec
    MANA_REGEN_DELAY = 2.0,            -- Délai avant régénération
    SKILL_POINTS_PER_LEVEL = 2,        -- Points par niveau
    CIRCLES = {                         -- Configuration des cercles
        [1] = {level_required = 1, mana_multiplier = 1.0, power_multiplier = 1.0},
        -- ...
    },
    ELEMENTS = {                        -- Configuration des éléments
        FIRE = {name = "Feu", color = Color(255, 100, 100), icon = "🔥"},
        -- ...
    }
}
```

#### MAGIC_SPELLS
```lua
MAGIC_SPELLS = {
    FIRE = {
        [1] = {                         -- Cercle 1
            {name = "Étincelle", mana_cost = 5, description = "...", effect = "damage", power = 10},
            -- ...
        },
        -- ...
    },
    -- ...
}
```

#### MAGIC_PLAYERS
```lua
MAGIC_PLAYERS[steamid] = {
    mana = 100,                         -- Mana actuel
    maxMana = 100,                      -- Mana maximum
    skillPoints = 0,                    -- Points de compétence
    spells = {                          -- Sorts appris
        FIRE = {[1] = {[1] = true}},    -- [cercle][index] = appris
        -- ...
    },
    lastManaRegen = CurTime(),          -- Dernière régénération
    manaRegenDelay = 0,                 -- Délai de régénération
    activeEffects = {},                 -- Effets actifs
    spellCooldowns = {}                 -- Cooldowns des sorts
}
```

## API du Système

### Fonctions Principales

#### Gestion des Joueurs
- `InitializeMagicPlayer(ply)` : Initialise un joueur magique
- `AddSkillPoints(ply, amount)` : Ajoute des points de compétence
- `LearnSpell(ply, element, circle, spellIndex)` : Apprend un sort
- `CastSpell(ply, element, circle, spellIndex)` : Lance un sort
- `SaveMagicPlayerData(ply)` : Sauvegarde les données
- `LoadMagicPlayerData(ply)` : Charge les données

#### Utilitaires
- `GetSpellInfo(element, circle, spellIndex)` : Informations d'un sort
- `GetElementInfo(element)` : Informations d'un élément
- `GetCircleInfo(circle)` : Informations d'un cercle
- `KnowsSpell(ply, element, circle, spellIndex)` : Vérifie si un sort est appris
- `CanLearnSpell(ply, element, circle, spellIndex)` : Vérifie si un sort peut être appris

#### Effets Magiques
- `CreateMagicProjectile(ply, element, power)` : Crée un projectile
- `CreateMagicExplosion(pos, element, power)` : Crée une explosion
- `CreateMagicWall(ply, element, power)` : Crée un mur
- `CreateMagicSummon(ply, element, power)` : Crée une invocation
- `CreateMagicAOE(ply, element, power)` : Crée une zone d'effet
- `ApplyMagicBuff(ply, element, power, duration)` : Applique un buff
- `ApplyMagicArmor(ply, element, power, duration)` : Applique une armure

### Hooks Disponibles

#### Serveur
- `RPG_LevelUp` : Déclenché lors d'une montée de niveau RPG
- `RPG_StatsChanged` : Déclenché lors d'un changement de stat
- `PlayerInitialSpawn` : Initialisation des joueurs
- `PlayerDisconnected` : Sauvegarde des données

#### Client
- `PlayerButtonDown` : Gestion des touches (M pour le menu)
- `HUDPaint` : Affichage de l'interface
- `OnEntityCreated` : Effets visuels

## Communication Réseau

### Messages Réseau
- `Magic_RequestData` : Demande de données du client
- `Magic_SendData` : Envoi de données au client
- `Magic_LearnSpell` : Apprentissage d'un sort
- `Magic_CastSpell` : Lancement d'un sort
- `Magic_Notification` : Notification au client

### Format des Données
```lua
-- Données envoyées au client
{
    mana = 100,
    maxMana = 100,
    skillPoints = 5,
    spells = {...},
    level = 25
}
```

## Interface Utilisateur

### Composants Principaux
- **Sélecteur d'éléments** : Navigation entre les 6 éléments
- **Sélecteur de cercles** : Navigation entre les 7 cercles
- **Arbre de sorts** : Affichage et apprentissage des sorts
- **Informations joueur** : Mana, points, niveau
- **Informations sort** : Détails sur les sorts

### Couleurs et Thème
```lua
local magicColors = {
    primary = Color(100, 50, 200),      -- Couleur principale
    fire = Color(255, 100, 100),        -- Feu
    water = Color(100, 150, 255),       -- Eau
    earth = Color(139, 69, 19),         -- Pierre
    air = Color(200, 200, 255),         -- Vent
    ice = Color(150, 200, 255),         -- Glace
    lightning = Color(255, 255, 100),   -- Foudre
    -- ...
}
```

## Sauvegarde et Persistance

### Format de Sauvegarde
```json
{
    "mana": 100,
    "maxMana": 100,
    "skillPoints": 5,
    "spells": {
        "FIRE": {
            "1": {
                "1": true,
                "2": true
            }
        }
    }
}
```

### Emplacement des Fichiers
- **Données joueurs** : `data/magic_system/[steamid].txt`
- **Exports** : `data/magic_system/export_[timestamp].json`
- **Diagnostics** : `data/magic_system/diagnostic_[timestamp].json`

## Tests et Validation

### Tests Automatiques
- Vérification de la configuration
- Validation des sorts
- Test des fonctions critiques
- Vérification de l'équilibrage
- Test de compatibilité RPG

### Commandes de Test
- `magic_test` : Exécute tous les tests
- `magic_check` : Vérification du système
- `magic_cleanup` : Nettoyage des données
- `magic_optimize` : Optimisation des performances

## Performance et Optimisation

### Optimisations Implémentées
- **Nettoyage automatique** des joueurs déconnectés
- **Sauvegarde périodique** toutes les 5 minutes
- **Gestion mémoire** avec collectgarbage
- **Cooldowns** pour éviter le spam
- **Limitation des effets** simultanés

### Métriques de Performance
- Nombre de joueurs actifs
- Utilisation mémoire
- Temps de réponse des sorts
- Fréquence des sauvegardes

## Sécurité

### Vérifications de Sécurité
- Validation des paramètres d'entrée
- Vérification des permissions
- Limitation des coûts en ressources
- Protection contre les exploits

### Commandes Administrateur
- Toutes les commandes admin vérifient les permissions
- Logs des actions administratives
- Possibilité de réinitialisation complète

## Débogage

### Logs et Messages
- Messages de démarrage et d'initialisation
- Erreurs de configuration
- Problèmes de compatibilité
- Statistiques de performance

### Outils de Débogage
- Commandes de diagnostic
- Rapports de système
- Tests de validation
- Vérification d'intégrité

## Extensibilité

### Ajout de Nouveaux Sorts
1. Ajouter le sort dans `MAGIC_SPELLS`
2. Implémenter l'effet dans `magic_effects.lua`
3. Ajouter les tests dans `magic_test.lua`
4. Mettre à jour la documentation

### Ajout de Nouveaux Éléments
1. Ajouter l'élément dans `MAGIC_CONFIG.ELEMENTS`
2. Créer les sorts dans `MAGIC_SPELLS`
3. Implémenter les effets spécifiques
4. Mettre à jour l'interface utilisateur

### Modification de la Configuration
- Toutes les valeurs sont centralisées dans `magic_config.lua`
- Possibilité de modification en temps réel (admin)
- Validation automatique des valeurs

## Compatibilité

### Système RPG
- Intégration complète avec le système RPG existant
- Utilisation des stats d'intelligence
- Points de compétence basés sur les niveaux RPG
- Sauvegarde compatible

### Autres Addons
- Vérification des conflits potentiels
- Hooks pour l'intégration
- API publique pour l'extension

## Maintenance

### Tâches Régulières
- Nettoyage des données corrompues
- Optimisation des performances
- Vérification de l'intégrité
- Mise à jour des statistiques

### Surveillance
- Monitoring des erreurs
- Vérification de la compatibilité
- Tests de performance
- Validation des données

---

**Note** : Cette documentation est destinée aux développeurs et administrateurs. Pour l'utilisation du système, consultez le README.md.
