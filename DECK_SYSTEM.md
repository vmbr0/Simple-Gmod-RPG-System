# Système de Deck Unifié pour Aura et Magie

## 🎴 Vue d'Ensemble

Le système de deck unifié remplace les SWEPs individuels par un système plus élégant et pratique. Il permet aux chevaliers et mages de créer des decks personnalisés avec des techniques assignées à des binds rapides.

## 🎯 Fonctionnalités Principales

### Système de Deck
- **3 decks maximum** par joueur
- **5 techniques par deck** (binds A/R/T/V/E)
- **Changement de deck instantané** (bind F)
- **Personnalisation complète** hors combat

### Binds de Combat
- **A** : Technique 1
- **R** : Technique 2
- **T** : Technique 3
- **V** : Technique 4
- **E** : Technique 5
- **F** : Changer de deck

### Gestion du Mana et Cooldowns
- **Consommation automatique** de mana
- **Cooldowns individuels** par technique
- **Affichage en temps réel** sur le HUD
- **Vérifications automatiques** des ressources

## 🛡️ Techniques d'Aura

### Techniques Communes (Tous Chevaliers)
1. **Peau de Mana** (10 mana, 30s CD) : Réduit les dégâts subis (5→25%)
2. **Lame Vibrante** (15 mana, 25s CD) : Augmente dégâts de mêlée (10→30%)
3. **Élan de Mana** (8 mana, 20s CD) : +Vitesse déplacement (5→25%)
4. **Onde de Pression** (12 mana, 15s CD) : Repousse ennemis proches
5. **Coup d'Aura** (20 mana, 35s CD) : Slash d'énergie à distance

### Techniques Bastion 🛡️
- **Peau de Fer** (10 mana, 30s CD) : +10% résistance
- **Frappe Lourde** (15 mana, 20s CD) : +20% dégâts
- **Garde Renforcée** (15 mana, 35s CD) : Réduit 25% dégâts
- **Rempart Absolu** (50 mana, 120s CD) : Invulnérable 5 sec

### Techniques Destructeur ⚔️
- **Épée Lumineuse** (10 mana, 25s CD) : +20% dégâts
- **Impact Rapide** (15 mana, 20s CD) : +30% dégâts
- **Jugement du Destructeur** (55 mana, 90s CD) : Immense slash AOE

### Techniques Célère ⚡
- **Souffle Léger** (8 mana, 20s CD) : +10% vitesse
- **Éclair de Pas** (12 mana, 15s CD) : Dash instantané
- **Danse Divine** (50 mana, 100s CD) : Vitesse doublée 8 sec

## 🔮 Techniques de Magie

### Feu 🔥
- **Étincelle** (5 mana, 10s CD) : Petite flamme qui brûle
- **Boule de Feu** (15 mana, 20s CD) : Projectile de feu explosif
- **Mur de Feu** (30 mana, 45s CD) : Barrière de flammes

### Eau 💧
- **Jet d'Eau** (8 mana, 12s CD) : Jet d'eau puissant
- **Soin** (12 mana, 25s CD) : Restaure la santé
- **Tsunami** (50 mana, 90s CD) : Vague géante destructrice

### Pierre 🪨
- **Rocher** (10 mana, 15s CD) : Lance un rocher
- **Mur de Pierre** (25 mana, 40s CD) : Barrière de pierre

### Vent 💨
- **Rafale** (8 mana, 12s CD) : Rafale de vent
- **Tornade** (35 mana, 60s CD) : Tornade destructrice

### Glace 🧊
- **Glacon** (10 mana, 15s CD) : Lance un glacon
- **Blizzard** (40 mana, 80s CD) : Tempête de glace

### Foudre ⚡
- **Éclair** (12 mana, 18s CD) : Éclair instantané
- **Orage** (45 mana, 100s CD) : Orage destructeur

## 🎮 Interface et Contrôles

### Menu de Personnalisation (F2)
- **Panel gauche** : Techniques disponibles
- **Panel droit** : Gestion des 3 decks
- **Onglets** : Un par deck
- **Binds** : A/R/T/V/E pour chaque deck

### HUD de Combat
- **Position** : Coin bas-droit de l'écran
- **Binds visuels** : A/R/T/V/E avec icônes
- **Cooldowns** : Temps restant affiché
- **Mana** : Barre de mana en temps réel
- **Deck actuel** : Indicateur du deck sélectionné

### Utilisation en Combat
1. **Assigner** les techniques dans le menu (F2)
2. **Utiliser** les binds A/R/T/V/E en combat
3. **Changer** de deck avec F
4. **Surveiller** le mana et les cooldowns

## 🔧 Intégration RPG

### Synchronisation Automatique
- **Niveaux RPG** ↔ **Techniques disponibles**
- **Sceaux d'Aura** ↔ **Techniques d'Aura**
- **Cercles de Magie** ↔ **Sorts de Magie**
- **Voies** ↔ **Techniques spécialisées**

### Restrictions de Classe
- **Chevaliers** : Accès uniquement aux techniques d'Aura
- **Mages** : Accès uniquement aux techniques de Magie
- **Voleurs** : Aucun accès au système de deck

### Gestion du Mana
- **Consommation** : Techniques consomment du mana
- **Régénération** : Mana régénéré automatiquement
- **Calcul** : Basé sur l'intelligence du personnage

## 🎨 Effets Visuels

### Couleurs par Type
- **Aura** : Blanc (255, 255, 255)
- **Magie** : Violet (255, 150, 255)

### Couleurs par Voie/Élément
- **Bastion** : Bleu (100, 150, 255)
- **Destructeur** : Rouge (255, 100, 100)
- **Célère** : Jaune (255, 255, 100)
- **Feu** : Rouge (255, 100, 100)
- **Eau** : Bleu (100, 150, 255)
- **Pierre** : Marron (150, 100, 50)
- **Vent** : Gris (200, 200, 200)
- **Glace** : Bleu clair (150, 200, 255)
- **Foudre** : Jaune (255, 255, 100)

### Types d'Effets
- **Particules** : MuzzleFlash avec couleurs
- **Sons** : Sons d'énergie variés
- **Slash** : Effets de lame
- **Projectile** : Effets de projectile
- **Zone** : Effets de zone
- **Buff** : Effets autour du joueur
- **Soin** : Effets de soin
- **Dégâts** : Effets de dégâts

## 📝 Commandes

### Joueur
- `deck_menu` : Ouvrir le menu de personnalisation
- `deck_check_access` : Vérifier l'accès au système
- `deck_sync` : Synchroniser avec le RPG
- `deck_list_available` : Lister les techniques disponibles

### Admin
- `deck_give_technique <joueur> <technique> [type]` : Donner une technique
- `deck_list_techniques <joueur>` : Lister les techniques d'un joueur
- `deck_reset <joueur>` : Réinitialiser les données de deck

## 🚀 Installation

### Fichiers Requis
- `lua/autorun/shared/rpg_deck_system.lua` - Configuration des techniques
- `lua/autorun/server/rpg_deck_player.lua` - Gestion des joueurs
- `lua/autorun/client/rpg_deck_ui.lua` - Interface de personnalisation
- `lua/autorun/client/rpg_deck_combat.lua` - Système de combat
- `lua/autorun/server/rpg_deck_network.lua` - Networking
- `lua/autorun/client/rpg_deck_effects.lua` - Effets visuels
- `lua/autorun/shared/rpg_deck_integration.lua` - Intégration RPG

### Dépendances
- Système RPG existant
- Système de personnages
- Système de classes
- Système d'Aura (pour chevaliers)
- Système de Magie (pour mages)

## 🧪 Tests

### Tests de Base
1. **Créer un chevalier/mage** et vérifier l'accès au deck
2. **Ouvrir le menu** (F2) et assigner des techniques
3. **Utiliser les binds** A/R/T/V/E en combat
4. **Changer de deck** avec F
5. **Vérifier** le mana et les cooldowns

### Tests Avancés
1. **Monter de niveau** et vérifier les nouvelles techniques
2. **Changer de classe** et vérifier les restrictions
3. **Tester** tous les types d'effets visuels
4. **Vérifier** la synchronisation des données

## 🔍 Dépannage

### Problèmes Courants
1. **Accès refusé** : Vérifier que c'est un chevalier ou mage
2. **Techniques non disponibles** : Vérifier le niveau/sceau/cercle
3. **Effets ne fonctionnent pas** : Vérifier les données de deck
4. **Menu ne s'ouvre pas** : Vérifier la touche F2

### Solutions
1. **Redémarrer** le serveur
2. **Vérifier** les logs de démarrage
3. **Tester** avec `deck_check_access`
4. **Synchroniser** avec `deck_sync`

## 📊 Statistiques

- **Total techniques** : 20+ (Aura + Magie)
- **Decks par joueur** : 3
- **Techniques par deck** : 5
- **Binds de combat** : 5 (A/R/T/V/E)
- **Changement de deck** : 1 (F)
- **Classes compatibles** : 2 (Chevalier, Mage)
- **Effets visuels** : 8 types différents

## 🎉 Avantages du Système de Deck

### Par rapport aux SWEPs individuels :
- ✅ **Plus pratique** : Un seul système au lieu de 84+ SWEPs
- ✅ **Plus flexible** : Personnalisation complète des decks
- ✅ **Plus rapide** : Binds instantanés en combat
- ✅ **Plus organisé** : Interface claire et intuitive
- ✅ **Plus équilibré** : Gestion cohérente du mana et cooldowns
- ✅ **Plus immersif** : Effets visuels selon la voie/élément

### Fonctionnalités uniques :
- ✅ **3 decks** pour différentes stratégies
- ✅ **Changement instantané** de deck en combat
- ✅ **Personnalisation complète** hors combat
- ✅ **Intégration parfaite** avec le système RPG
- ✅ **Effets visuels** et sonores immersifs
- ✅ **Gestion automatique** du mana et cooldowns

## 🎯 Conclusion

Le système de deck unifié offre une expérience de combat moderne et flexible pour les chevaliers et mages, remplaçant efficacement les SWEPs individuels par un système plus pratique et immersif.

**Le système de deck est prêt à être utilisé !** 🎴✨
