# Système de Classes et Personnages RPG

## 🎭 Vue d'Ensemble

Le système de classes et personnages permet aux joueurs de créer jusqu'à **3 personnages** avec des classes différentes, chacun ayant ses propres statistiques, compétences et restrictions.

## 🛡️ Classes Disponibles

### Chevalier 🛡️
- **Description** : Guerrier tanky avec beaucoup de PV et de force
- **Bonus de stats** :
  - Force : +2
  - Vitalité : +3
  - Intelligence : -1
- **PV de départ** : 250
- **Accès à la magie** : Non
- **Objets de départ** : Épée, Bouclier

### Mage 🔮
- **Description** : Maître de la magie avec accès aux sorts
- **Bonus de stats** :
  - Force : -1
  - Agilité : +1
  - Vitalité : -1
  - Intelligence : +3
- **PV de départ** : 150
- **Accès à la magie** : Oui
- **Objets de départ** : Bâton magique

### Voleur 🗡️
- **Description** : Rapide et agile, spécialiste de la furtivité
- **Bonus de stats** :
  - Vitesse : +3
  - Force : +1
  - Agilité : +2
- **PV de départ** : 180
- **Accès à la magie** : Non
- **Objets de départ** : Dague, Crochetage

## 🧙 Races Disponibles

### Humain 👤
- **Description** : Race équilibrée
- **Bonus** : Aucun

### Elfe 🧝
- **Description** : Agile et intelligent
- **Bonus de stats** :
  - Vitesse : +1
  - Agilité : +2
  - Intelligence : +1
  - Force : -1
  - Vitalité : -1

### Nain 🧙
- **Description** : Fort et résistant
- **Bonus de stats** :
  - Force : +2
  - Vitalité : +2
  - Vitesse : -1
  - Agilité : -1

### Orc 👹
- **Description** : Très fort mais moins intelligent
- **Bonus de stats** :
  - Force : +3
  - Vitalité : +1
  - Intelligence : -2

## 🎮 Fonctionnalités

### Système de Slots
- **3 slots** de personnages par joueur
- **Données séparées** entre chaque personnage
- **Sauvegarde automatique** des données

### Création de Personnage
- **Nom personnalisé**
- **Choix de classe** (Chevalier, Mage, Voleur)
- **Choix de race** (Humain, Elfe, Nain, Orc)
- **Personnalisation d'apparence** :
  - Genre (Homme/Femme)
  - Modèle de joueur
  - Taille (0.7x à 1.3x)

### Restrictions de Classe
- **Menu de magie** : Uniquement pour les mages
- **Bâton magique** : Uniquement pour les mages
- **Objets de classe** : Spécifiques à chaque classe
- **Capacités spéciales** : Selon la classe

## 🔧 Interface

### Menu de Sélection
- **Affiché automatiquement** à la connexion
- **3 slots visibles** avec informations :
  - Nom du personnage
  - Classe et niveau
  - Dernière connexion
- **Boutons** : Jouer, Créer, Supprimer

### Menu de Création
- **Formulaire complet** de création
- **Prévisualisation** des bonus de classe/race
- **Validation** des données
- **Confirmation** de création

## 📊 Données Séparées

### Par Personnage
- **Niveau et XP**
- **Statistiques** (Vitesse, Force, Agilité, Vitalité, Intelligence)
- **Points de statistiques** disponibles
- **Santé** et santé maximale
- **Données magiques** (pour les mages) :
  - Mana et mana maximum
  - Points de compétence magique
  - Sorts appris
- **Inventaire** et objets
- **Apparence** et personnalisation

### Sauvegarde
- **Automatique** toutes les 5 minutes
- **À la déconnexion** du joueur
- **À l'arrêt** du serveur
- **Format JSON** pour la compatibilité

## 🚀 Installation

### Fichiers Requis
- `lua/autorun/shared/rpg_classes.lua` - Configuration des classes
- `lua/autorun/server/rpg_characters.lua` - Système de personnages
- `lua/autorun/client/rpg_character_creation.lua` - Interface de création
- `lua/autorun/server/rpg_character_network.lua` - Networking
- `lua/autorun/shared/rpg_class_restrictions.lua` - Restrictions de classe
- `magic_system/lua/autorun/shared/magic_rpg_integration.lua` - Intégration magique

### Networking
- `RPG_RequestCharacterData` - Demande des données
- `RPG_CharacterData` - Envoi des données
- `RPG_CreateCharacter` - Création de personnage
- `RPG_LoadCharacter` - Chargement de personnage
- `RPG_DeleteCharacter` - Suppression de personnage

## 📝 Commandes

### Joueur
- **Menu automatique** à la connexion
- `rpg_check_class` - Vérifier sa classe actuelle
- `magic_check_access` - Vérifier l'accès à la magie

### Admin
- `rpg_list_characters <joueur>` - Lister les personnages
- `rpg_delete_character <joueur> <slot>` - Supprimer un personnage

## 🎯 Intégration avec la Magie

### Restrictions
- **Menu de magie** (M) : Uniquement pour les mages
- **Bâton magique** : Donné automatiquement aux mages
- **Apprentissage** : Seuls les mages peuvent apprendre des sorts
- **Lancement** : Seuls les mages peuvent lancer des sorts

### Synchronisation
- **Données magiques** sauvegardées avec le personnage
- **Mana maximum** basé sur l'intelligence
- **Points de compétence** gagnés avec les niveaux
- **Sorts appris** conservés par personnage

## 🔍 Fonctions API

### Vérification de Classe
```lua
-- Obtenir la classe d'un joueur
local class = RPG_GetPlayerClass(ply)

-- Vérifier l'accès à une fonctionnalité
local canAccess = RPG_CheckAccess(ply, "magic_menu")
```

### Gestion de Personnage
```lua
-- Obtenir les personnages d'un joueur
local characters = GetPlayerCharacters(ply)

-- Charger un personnage
LoadPlayerCharacter(ply, slot)

-- Sauvegarder le personnage actuel
SaveCurrentCharacter(ply)
```

## 🧪 Tests

### Tests de Base
1. **Création** : Créer un personnage de chaque classe
2. **Chargement** : Charger différents personnages
3. **Restrictions** : Vérifier les restrictions de classe
4. **Sauvegarde** : Vérifier la persistance des données

### Tests d'Intégration
1. **Magie** : Vérifier l'accès selon la classe
2. **Stats** : Vérifier les bonus de classe/race
3. **Objets** : Vérifier les objets de départ
4. **Networking** : Tester avec plusieurs joueurs

## 🎉 Conclusion

Le système de classes et personnages offre une expérience de jeu riche et personnalisée, avec :

- ✅ **3 classes équilibrées** avec des spécialisations
- ✅ **4 races** avec des bonus variés
- ✅ **Personnalisation complète** des personnages
- ✅ **Séparation totale** des données entre personnages
- ✅ **Intégration parfaite** avec le système magique
- ✅ **Restrictions cohérentes** selon la classe

**Le système est prêt à être utilisé !** 🎭✨
