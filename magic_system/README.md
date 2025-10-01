# Système de Magie pour Garry's Mod

Un addon complet de système de magie avec arbre de compétences et sorts pour Garry's Mod, compatible avec le système RPG existant.

## 🎮 Fonctionnalités

### Système de Mana
- **Mana de base** : 100 points
- **Régénération** : 1 mana/seconde (améliorable avec l'intelligence)
- **Délai de régénération** : 2 secondes après utilisation
- **Bonus d'intelligence** : +10 mana et +0.5 régénération par niveau

### Arbre de Compétences
- **6 éléments** : Feu, Eau, Pierre, Vent, Glace, Foudre
- **7 cercles** par élément (1-7)
- **2 points de compétence** par niveau RPG
- **Progression par cercles** avec niveaux requis

### Cercles de Magie
| Cercle | Niveau Requis | Multiplicateur Mana | Multiplicateur Puissance |
|--------|---------------|-------------------|-------------------------|
| 1      | 1             | 1.0x              | 1.0x                    |
| 2      | 20            | 1.2x              | 1.5x                    |
| 3      | 40            | 1.5x              | 2.0x                    |
| 4      | 60            | 1.8x              | 2.5x                    |
| 5      | 80            | 2.0x              | 3.0x                    |
| 6      | 100           | 2.5x              | 4.0x                    |
| 7      | 120           | 3.0x              | 5.0x                    |

## 🔥 Sorts par Élément

### Feu 🔥
- **Cercle 1** : Étincelle (5 mana), Flamme de Poing (10 mana)
- **Cercle 2** : Flèche de Feu (20 mana), Mur de Braises (25 mana)
- **Cercle 3** : Boule de Feu (35 mana), Enchantement Ardent (40 mana)
- **Cercle 4** : Tempête de Flammes (50 mana), Armure Incandescente (45 mana)
- **Cercle 5** : Pluie de Météores (70 mana), Serpent de Feu (65 mana)
- **Cercle 6** : Soleil Noir (90 mana), Brasier Infini (85 mana)
- **Cercle 7** : Courroux Solaire (120 mana), Flamme Éternelle (110 mana)

### Eau 🌊
- **Cercle 1** : Jet d'Eau (5 mana), Purification Mineure (10 mana)
- **Cercle 2** : Fouet Liquide (20 mana), Voile Brumeux (25 mana)
- **Cercle 3** : Mur d'Eau (35 mana), Soin des Blessures (30 mana)
- **Cercle 4** : Prison d'Eau (50 mana), Vague Déferlante (45 mana)
- **Cercle 5** : Torrent Sacré (70 mana), Typhon (65 mana)
- **Cercle 6** : Avatar de l'Océan (90 mana), Déluge Ancestral (85 mana)
- **Cercle 7** : Mer Vivante (120 mana), Chant des Profondeurs (110 mana)

### Pierre ⛰️
- **Cercle 1** : Projectile de Pierre (5 mana), Peau de Roche (10 mana)
- **Cercle 2** : Mur de Pierre (20 mana), Piège Rochers (25 mana)
- **Cercle 3** : Golem Mineur (35 mana), Onde Sismique (40 mana)
- **Cercle 4** : Armure de Granit (50 mana), Pilier Écrasant (45 mana)
- **Cercle 5** : Séisme (70 mana), Golem Colossal (65 mana)
- **Cercle 6** : Montagne en Marche (90 mana), Prison de Basalte (85 mana)
- **Cercle 7** : Royaume Minéral (120 mana), Cœur de la Terre (110 mana)

### Vent 🌪️
- **Cercle 1** : Bourrasque (5 mana), Souffle d'Allègement (10 mana)
- **Cercle 2** : Lame de Vent (20 mana), Voile de Brise (25 mana)
- **Cercle 3** : Tornade Mineure (35 mana), Bond Aérien (30 mana)
- **Cercle 4** : Mur de Vent (50 mana), Cyclone (45 mana)
- **Cercle 5** : Ouragan (70 mana), Lames Invisibles (65 mana)
- **Cercle 6** : Avatar des Tempêtes (90 mana), Respiration Céleste (85 mana)
- **Cercle 7** : Tempête Primordiale (120 mana), Souffle du Ciel (110 mana)

### Glace ❄️
- **Cercle 1** : Éclat de Givre (5 mana), Givre au Sol (10 mana)
- **Cercle 2** : Dard de Glace (20 mana), Bouclier de Givre (25 mana)
- **Cercle 3** : Prison de Glace (35 mana), Vent Hivernal (30 mana)
- **Cercle 4** : Tempête de Neige (50 mana), Arme de Glace (45 mana)
- **Cercle 5** : Blizzard (70 mana), Colosse de Glace (65 mana)
- **Cercle 6** : Cercueil Éternel (90 mana), Hiver Sans Fin (85 mana)
- **Cercle 7** : Cœur du Gel (120 mana), Vague de Glace (110 mana)

### Foudre ⚡
- **Cercle 1** : Étincelle (5 mana), Décharge Mineure (10 mana)
- **Cercle 2** : Flèche Électrique (20 mana), Champ Statique (25 mana)
- **Cercle 3** : Chaîne d'Éclairs (35 mana), Armure Fulgurante (30 mana)
- **Cercle 4** : Orage Localisé (50 mana), Lance de Foudre (45 mana)
- **Cercle 5** : Tempête Foudroyante (70 mana), Dragon de Foudre (65 mana)
- **Cercle 6** : Avatar de l'Orage (90 mana), Jugement Divin (85 mana)
- **Cercle 7** : Cœur de l'Orage (120 mana), Cataclysme Fulgurant (110 mana)

## 📁 Structure des Fichiers

```
magic_system/
├── addon.txt
├── README.md
└── lua/
    ├── autorun/
    │   ├── server/
    │   │   ├── magic_player.lua      # Gestion des joueurs magiques
    │   │   ├── magic_network.lua     # Communication réseau
    │   │   └── magic_effects.lua     # Effets magiques
    │   ├── client/
    │   │   ├── magic_ui.lua          # Interface utilisateur
    │   │   └── magic_notifications.lua # Notifications
    │   └── shared/
    │       └── magic_config.lua      # Configuration
```

## 🚀 Installation

1. **Téléchargez** tous les fichiers de l'addon
2. **Placez** le dossier `magic_system` dans votre dossier `addons` de Garry's Mod
3. **Assurez-vous** que le système RPG est installé et fonctionnel
4. **Redémarrez** votre serveur
5. **Profitez** du système de magie !

## 🎯 Utilisation

### Commandes de Base
- **Touche M** : Ouvrir l'arbre de compétences magiques
- **!magic** : Ouvrir l'arbre de compétences
- **!mana** : Afficher le mana actuel
- **!spells** : Afficher les sorts appris

### Commandes Admin
- **magic_give_skillpoints <steamid> <amount>** : Donner des points de compétence
- **magic_give_mana <steamid> <amount>** : Donner du mana
- **magic_reset <steamid>** : Réinitialiser un joueur
- **magic_stats** : Afficher les statistiques magiques

### Interface
- **Sélecteur d'éléments** : Choisir l'élément à étudier
- **Sélecteur de cercles** : Naviguer entre les cercles
- **Arbre de sorts** : Voir et apprendre les sorts
- **Informations** : Mana, points de compétence, niveau

## ⚙️ Configuration

Le fichier `magic_config.lua` contient toutes les configurations :
- Coûts en mana des sorts
- Multiplicateurs par cercle
- Effets des sorts
- Couleurs et sons

## 🔧 Personnalisation

### Modifier les Coûts de Mana
```lua
MAGIC_SPELLS.FIRE[1][1].mana_cost = 10  -- Étincelle
MAGIC_SPELLS.FIRE[1][2].mana_cost = 15  -- Flamme de Poing
```

### Modifier les Multiplicateurs
```lua
MAGIC_CONFIG.CIRCLES[2].mana_multiplier = 1.5  -- Cercle 2
MAGIC_CONFIG.CIRCLES[2].power_multiplier = 2.0 -- Cercle 2
```

### Ajouter de Nouveaux Sorts
```lua
MAGIC_SPELLS.FIRE[1][3] = {
    name = "Nouveau Sort",
    mana_cost = 15,
    description = "Description du sort",
    effect = "damage",
    power = 20
}
```

## 📊 Équilibrage

Le système est conçu pour être équilibré :
- **Progression par cercles** pour éviter la surpuissance
- **Coûts en mana** qui augmentent avec les cercles
- **Multiplicateurs** qui rendent les sorts plus puissants
- **Intégration** avec le système RPG existant

## 🎨 Effets Visuels

- **Particules** pour chaque élément
- **Sons** uniques par type de sort
- **Notifications** colorées pour les événements
- **HUD** avec barres de mana et informations

## 💾 Sauvegarde

Les données magiques sont automatiquement sauvegardées :
- **À la déconnexion** du joueur
- **Toutes les 5 minutes** automatiquement
- **Format JSON** dans le dossier `data/magic_system/`

## 🔗 Compatibilité

- **Système RPG** : Intégration complète
- **Stats d'intelligence** : Bonus de mana et régénération
- **Niveaux RPG** : Points de compétence automatiques
- **Sauvegarde** : Compatible avec le système existant

## 🐛 Dépannage

### Problèmes Courants
1. **Menu ne s'ouvre pas** : Vérifiez que la touche M n'est pas utilisée
2. **Sorts ne fonctionnent pas** : Vérifiez le mana et les prérequis
3. **Données perdues** : Vérifiez les permissions du dossier `data/`

### Logs
Le système affiche des messages dans la console :
- `[Magic System] Système de magie initialisé !`
- `[Magic System] Sauvegarde automatique effectuée`

## 📝 Changelog

### Version 1.0
- Système de magie complet
- 6 éléments avec 7 cercles chacun
- 84 sorts au total
- Interface utilisateur complète
- Effets visuels et sonores
- Intégration avec le système RPG

## 🤝 Support

Pour toute question ou problème :
1. Vérifiez la console pour les erreurs
2. Consultez ce README
3. Vérifiez la compatibilité avec le système RPG

## 📄 Licence

Cet addon est fourni tel quel. Vous pouvez le modifier et le redistribuer selon vos besoins.

---

**Amusez-vous bien avec la magie !** 🔮✨
