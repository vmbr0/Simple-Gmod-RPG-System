# Système de Voleur - Flux d'Ombre

## 🌌 Vue d'ensemble

Le système de voleur introduit le **Flux d'Ombre**, une énergie subtile qui permet aux voleurs de maîtriser trois courants distincts de techniques. Chaque voleur progresse à travers 7 étapes du Flux d'Ombre, débloquant de nouvelles capacités et techniques.

## 🎭 Classes et Accès

### Classe Voleur
- **Accès exclusif** au système de Flux d'Ombre
- **Accès** au système de deck unifié
- **Restrictions** : Pas d'accès à la magie ou à l'Aura
- **Spécialisation** : Furtivité, perception et mobilité

## 🌊 Les Trois Courants

### 1. 🌌 Courant de l'Ombre
**Focus** : Furtivité maximale, invisibilité longue durée, illusions pour tromper l'ennemi

**Techniques principales** :
- **Invisibilité** : Disparaître des regards
- **Illusions** : Créer des doubles trompeurs
- **Camouflage** : Se fondre dans l'environnement
- **Traversée** : Passer à travers obstacles

### 2. 🦅 Courant du Faucon
**Focus** : Perception et détection des ennemis à distance, voir à travers obstacles fins

**Techniques principales** :
- **Détection** : Percevoir ennemis cachés
- **Vision** : Voir à travers obstacles
- **Perception** : Sentir les intentions
- **Radar** : Détecter dans une zone étendue

### 3. ⚡ Courant de l'Éclair
**Focus** : Vitesse et mobilité, dash, attaques rapides et déplacements surprenants

**Techniques principales** :
- **Dash** : Déplacements instantanés
- **Vitesse** : Bonus de mobilité
- **Attaques rapides** : Combos éclair
- **Traversée** : Franchir obstacles

## 📈 Progression - Les 7 Étapes du Flux d'Ombre

### Étape 1 : L'Ombre naissante (Niveau 1)
- **Techniques de base** pour chaque courant
- **2 points de Flux d'Ombre** disponibles
- **Apprentissage** des fondamentaux

### Étape 2 : L'Ombre fugace (Niveau 20)
- **Techniques intermédiaires** débloquées
- **4 points de Flux d'Ombre** disponibles
- **Maîtrise** des bases

### Étape 3 : L'Ombre fluide (Niveau 40)
- **Techniques avancées** accessibles
- **6 points de Flux d'Ombre** disponibles
- **Fluidité** dans l'utilisation

### Étape 4 : L'Ombre spectrale (Niveau 60)
- **Techniques spécialisées** débloquées
- **8 points de Flux d'Ombre** disponibles
- **Forme spectrale** de l'ombre

### Étape 5 : L'Ombre astrale (Niveau 80)
- **Techniques puissantes** accessibles
- **10 points de Flux d'Ombre** disponibles
- **Transcendance** physique

### Étape 6 : L'Ombre insaisissable (Niveau 100)
- **Techniques maîtrisées** débloquées
- **12 points de Flux d'Ombre** disponibles
- **Insaisissabilité** totale

### Étape 7 : L'Ombre absolue (Niveau 120)
- **Techniques ultimes** accessibles
- **14 points de Flux d'Ombre** disponibles
- **Maîtrise absolue** du Flux d'Ombre

## 🎯 Système de Spécialisation

### Choix Initial
- **Un seul courant** peut être choisi au début
- **Techniques exclusives** à ce courant
- **Progression** dans la voie choisie

### Deuxième Spécialisation (Niveau 90)
- **Deuxième courant** peut être appris
- **Limitation** : Seulement jusqu'à l'étape 4
- **Polyvalence** accrue

## 🎴 Intégration avec le Système de Deck

### Accès au Deck
- **3 decks maximum** par voleur
- **5 techniques actives** par deck
- **Binds rapides** : A, R, T, V, E
- **Switch de deck** : F

### Techniques Disponibles
- **Seulement les techniques apprises** peuvent être assignées
- **Vérification automatique** des prérequis
- **Gestion de l'éther** (mana pour voleurs)

## ⚡ Mécaniques de Combat

### Éther (Mana des Voleurs)
- **Consommation** automatique lors de l'utilisation
- **Régénération** lente ou via objets
- **Coût** variable selon la technique

### Cooldowns
- **Temps de recharge** après utilisation
- **Affichage** en temps réel sur le HUD
- **Gestion** automatique par le système

### Effets Visuels
- **Particules** spécifiques à chaque courant
- **Sons** distinctifs
- **Feedback** visuel pour l'activation

## 🎮 Interface Utilisateur

### Menu Principal (F3)
- **Onglets** pour chaque courant
- **Arbre de compétences** visuel
- **Informations** détaillées sur chaque technique
- **Boutons** d'apprentissage

### HUD de Combat
- **Affichage** des cooldowns
- **Niveau d'éther** restant
- **Indicateur** de deck actif
- **Effets** visuels en temps réel

## 🔧 Commandes et Administration

### Commandes Joueur
- `rogue_menu` : Ouvrir le menu de voleur
- `rogue_deck_check` : Vérifier l'accès au deck

### Commandes Admin
- `rogue_give_flux <joueur> <points>` : Donner des points de Flux d'Ombre
- `rogue_set_step <joueur> <étape>` : Définir l'étape d'un joueur
- `rogue_list_techniques <joueur>` : Lister les techniques d'un joueur
- `rogue_reset <joueur>` : Réinitialiser les données de voleur
- `rogue_check_restrictions <joueur>` : Vérifier les restrictions
- `rogue_force_access <joueur> <système>` : Forcer l'accès à un système

## 🔒 Restrictions et Sécurité

### Restrictions de Classe
- **Voleurs uniquement** : Accès au Flux d'Ombre
- **Pas de magie** : Interdiction d'utiliser la magie
- **Pas d'Aura** : Interdiction d'utiliser l'Aura
- **Pas de bâton magique** : Interdiction d'équiper

### Vérifications
- **Automatiques** lors de l'utilisation
- **Messages d'erreur** explicites
- **Prévention** des exploits

## 📁 Structure des Fichiers

```
rpg_system/
├── lua/autorun/shared/
│   ├── rpg_rogue_system.lua          # Configuration des techniques
│   ├── rpg_rogue_deck_integration.lua # Intégration avec le deck
│   └── rpg_rogue_restrictions.lua    # Restrictions de classe
├── lua/autorun/server/
│   ├── rpg_rogue_player.lua          # Gestion des joueurs
│   └── rpg_rogue_network.lua         # Communication réseau
├── lua/autorun/client/
│   ├── rpg_rogue_ui.lua              # Interface utilisateur
│   └── rpg_rogue_effects.lua         # Effets visuels
└── ROGUE_SYSTEM.md                   # Cette documentation
```

## 🚀 Installation et Configuration

### Prérequis
- **Système RPG** de base installé
- **Système de classes** activé
- **Système de deck** fonctionnel

### Installation
1. **Copier** tous les fichiers dans le dossier `rpg_system`
2. **Redémarrer** le serveur
3. **Vérifier** les logs pour les erreurs
4. **Tester** avec un personnage voleur

### Configuration
- **Modifier** `rpg_rogue_system.lua` pour ajuster les techniques
- **Personnaliser** les effets dans `rpg_rogue_effects.lua`
- **Ajuster** les restrictions dans `rpg_rogue_restrictions.lua`

## 🐛 Dépannage

### Problèmes Courants
- **Menu ne s'ouvre pas** : Vérifier que le joueur est un voleur
- **Techniques non disponibles** : Vérifier l'étape et les points de Flux
- **Effets visuels manquants** : Vérifier les fichiers d'effets
- **Restrictions bloquantes** : Vérifier la classe du personnage

### Logs et Debug
- **Messages de console** pour le chargement
- **Erreurs réseau** dans les logs serveur
- **Problèmes d'interface** dans les logs client

## 🔮 Évolutions Futures

### Fonctionnalités Prévues
- **Nouveaux courants** de voleur
- **Techniques combinées** entre courants
- **Système de guildes** de voleurs
- **Quêtes spécialisées** pour voleurs

### Extensibilité
- **Ajout facile** de nouvelles techniques
- **Modification** des coûts et cooldowns
- **Personnalisation** des effets visuels
- **Intégration** avec d'autres systèmes

---

**Note** : Ce système est entièrement intégré avec le système RPG de base et compatible avec le système de deck unifié. Toutes les techniques de voleur utilisent l'éther (mana) et respectent les cooldowns du système de deck.
