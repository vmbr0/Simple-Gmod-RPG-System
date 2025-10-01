# Système RPG pour Garry's Mod

Un addon complet de système RPG avec progression, stats et niveaux pour Garry's Mod.

## 🎮 Fonctionnalités

### Système de Niveaux
- **Maximum 120 niveaux** avec progression exponentielle
- **XP nécessaire** : `100 * (1.1 ^ niveau_actuel)`
- **5 points de stats** par niveau gagné

### Mécaniques de Gain XP
- **Playtime** : 10 XP par minute de jeu
- **Course** : 0.1 XP par seconde de course
- **Kills** : 50 XP × différence de niveau (si victime de niveau supérieur)
- **Frappe de props** : 0.05 XP par seconde de frappe

### Statistiques
- **Vitesse** : +2% de vitesse de déplacement par niveau
- **Force** : +3% de dégâts par niveau
- **Agilité** : +2% de vitesse de saut par niveau + double saut (niveau 10+)
- **Vitalité** : +5% de vie par niveau (exponentiel)
- **Intelligence** (niveau 20+) : +0.5 mana/sec et +0.2 vie/sec par niveau

### Système de Whitelist
- **Base** (user, vip, premium) : 200 HP de base
- **Haute** (admin, superadmin, owner, moderator) : 15 000 HP de base

## 📁 Structure des Fichiers

```
rpg_system/
├── addon.txt
├── README.md
└── lua/
    ├── autorun/
    │   ├── server/
    │   │   ├── rpg_init.lua          # Initialisation serveur
    │   │   ├── rpg_xp_system.lua     # Système de gain XP
    │   │   └── rpg_network.lua       # Communication réseau
    │   ├── client/
    │   │   ├── rpg_menu.lua          # Menu d'interface
    │   │   └── rpg_notifications.lua # Notifications et effets
    │   └── shared/
    │       └── rpg_config.lua        # Configuration
```

## 🚀 Installation

1. **Téléchargez** tous les fichiers de l'addon
2. **Placez** le dossier `rpg_system` dans votre dossier `addons` de Garry's Mod
3. **Redémarrez** votre serveur
4. **Profitez** du système RPG !

## 🎯 Utilisation

### Commandes de Base
- **Touche K** : Ouvrir le menu RPG
- **!rpg** : Ouvrir le menu RPG
- **!stats** : Afficher les stats dans le chat
- **!help** : Afficher l'aide

### Commandes Admin
- **rpg_givexp <steamid> <amount>** : Donner de l'XP à un joueur
- **rpg_reset <steamid>** : Réinitialiser un joueur
- **rpg_serverstats** : Afficher les statistiques du serveur

### Interface
- **Menu principal** : Affichage des stats, XP, points disponibles
- **Système de stats** : Ajout de points avec boutons +1 et +5
- **Barres de progression** : Vie, mana, XP
- **Notifications** : Gains XP, montées de niveau

## ⚙️ Configuration

Le fichier `rpg_config.lua` contient toutes les configurations :
- Multiplicateurs de stats
- Gains XP
- Whitelists
- Effets visuels
- Couleurs et sons

## 🔧 Personnalisation

### Modifier les Gains XP
```lua
RPG_CONFIG.XP_PLAYTIME = 10        -- XP par minute
RPG_CONFIG.XP_RUNNING = 0.1        -- XP par seconde de course
RPG_CONFIG.XP_KILL_BONUS = 50      -- XP par niveau de différence
```

### Modifier les Multiplicateurs
```lua
RPG_CONFIG.SPEED_MULTIPLIER = 0.02     -- +2% par niveau
RPG_CONFIG.FORCE_MULTIPLIER = 0.03     -- +3% par niveau
RPG_CONFIG.VITALITY_MULTIPLIER = 0.05  -- +5% par niveau
```

### Ajouter des Whitelists
```lua
RPG_CONFIG.WHITELIST_BASE = {"user", "vip", "premium"}
RPG_CONFIG.WHITELIST_HIGH = {"admin", "superadmin", "owner"}
```

## 📊 Équilibrage

Le système est conçu pour être équilibré :
- **Progression exponentielle** pour éviter la surpuissance rapide
- **Limites de stats** pour maintenir l'équilibre
- **Coûts de mana** pour les armes puissantes
- **Seuils de déblocage** pour l'intelligence

## 🎨 Effets Visuels

- **Particules** pour les double sauts
- **Notifications** colorées pour les gains XP
- **Barres de progression** sur l'HUD
- **Effets sonores** pour les événements importants

## 💾 Sauvegarde

Les données des joueurs sont automatiquement sauvegardées :
- **À la déconnexion** du joueur
- **Toutes les 5 minutes** automatiquement
- **Format JSON** dans le dossier `data/rpg_system/`

## 🐛 Dépannage

### Problèmes Courants
1. **Menu ne s'ouvre pas** : Vérifiez que la touche K n'est pas utilisée par un autre addon
2. **Stats ne s'appliquent pas** : Redémarrez le serveur
3. **Données perdues** : Vérifiez les permissions du dossier `data/`

### Logs
Le système affiche des messages dans la console :
- `[RPG System] Système RPG initialisé avec succès !`
- `[RPG System] Sauvegarde automatique effectuée`

## 📝 Changelog

### Version 1.0
- Système de niveaux complet (1-120)
- 5 statistiques avec effets
- Menu d'interface utilisateur
- Système de gain XP
- Sauvegarde automatique
- Effets visuels et sonores

## 🤝 Support

Pour toute question ou problème :
1. Vérifiez la console pour les erreurs
2. Consultez ce README
3. Vérifiez la compatibilité avec vos autres addons

## 📄 Licence

Cet addon est fourni tel quel. Vous pouvez le modifier et le redistribuer selon vos besoins.

---

**Amusez-vous bien avec le système RPG !** 🎮✨
