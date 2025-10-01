# Système d'Aura pour Chevaliers

## 🛡️ Vue d'Ensemble

Le système d'Aura est un système de compétences spécialisé pour les chevaliers, permettant d'utiliser des techniques magiques basées sur l'Aura. Il comprend 3 voies spécialisées et 84 techniques uniques.

## 🎯 Fonctionnalités Principales

### Système de Sceaux
- **7 Sceaux** de progression (niveau 1 à 120)
- **Progression exponentielle** selon le niveau RPG
- **Déblocage automatique** des sceaux avec les niveaux

### Voies d'Aura
- **🛡️ Bastion** : Voie défensive et de soutien
- **⚔️ Destructeur** : Voie offensive et de dégâts
- **⚡ Célère** : Voie de mobilité et de vitesse

### Techniques
- **84 techniques** au total
- **5 techniques communes** (tous chevaliers)
- **21 techniques par voie** (7 sceaux × 3 techniques)
- **SWEPs individuels** pour chaque technique

## 🛡️ Voies d'Aura

### Bastion 🛡️
**Focus** : Défense, résistance, soutien

**Caractéristiques** :
- Bonus défensifs
- Techniques de protection
- Soutien aux alliés
- Résistance aux dégâts

**Techniques notables** :
- Peau de Fer (Sceau 1) : +10% résistance
- Rempart Absolu (Sceau 7) : Invulnérabilité 5 sec
- Mur des Âges (Sceau 7) : Barrière fixe

### Destructeur ⚔️
**Focus** : Dégâts, puissance, attaques directes

**Caractéristiques** :
- Bonus offensifs
- Techniques de dégâts
- Attaques à distance
- Dégâts de zone

**Techniques notables** :
- Épée Lumineuse (Sceau 1) : +20% dégâts
- Jugement du Destructeur (Sceau 7) : Immense slash AOE
- Fureur Finale (Sceau 7) : Dégâts doublés 8 sec

### Célère ⚡
**Focus** : Mobilité, vitesse, combos

**Caractéristiques** :
- Bonus de vitesse
- Techniques de mobilité
- Attaques rapides
- Esquives et contre-attaques

**Techniques notables** :
- Souffle Léger (Sceau 1) : +10% vitesse
- Danse Divine (Sceau 7) : Vitesse doublée 8 sec
- Éclair de l'Âme (Sceau 7) : Charge en ligne

## 🌐 Techniques Communes

Tous les chevaliers peuvent apprendre ces techniques :

1. **Peau de Mana** (10 mana) : Réduit les dégâts subis (5→25%)
2. **Lame Vibrante** (15 mana) : Augmente dégâts de mêlée (10→30%)
3. **Élan de Mana** (8 mana) : +Vitesse déplacement (5→25%)
4. **Onde de Pression** (12 mana) : Repousse ennemis proches
5. **Coup d'Aura** (20 mana) : Slash d'énergie à distance

## 📊 Système de Progression

### Sceaux et Niveaux
- **Sceau 1** : Niveau 1
- **Sceau 2** : Niveau 20
- **Sceau 3** : Niveau 40
- **Sceau 4** : Niveau 60
- **Sceau 5** : Niveau 80
- **Sceau 6** : Niveau 100
- **Sceau 7** : Niveau 120

### Points d'Aura
- **2 points** par sceau débloqué
- **1 point** requis par technique
- **Calcul automatique** selon le niveau

### Spécialisations Multiples
- **Niveau 90** requis pour une deuxième voie
- **Limitation** : 4ème sceau maximum pour la deuxième voie
- **Choix unique** : Une seule deuxième voie possible

## 🎮 Interface et Contrôles

### Menu d'Aura
- **Touche F1** : Ouvrir le menu d'Aura
- **Onglets** : Communes, Bastion, Destructeur, Célère
- **Informations** : Points, sceau, voie, statut

### Utilisation des Techniques
- **Clic gauche** : Activer/Désactiver la technique
- **HUD intégré** : Informations sur la technique active
- **Effets visuels** : Particules et sons selon la voie

### Restrictions d'Accès
- **Chevaliers uniquement** : Seuls les chevaliers peuvent utiliser l'Aura
- **Vérification automatique** : Accès vérifié à chaque utilisation
- **Messages d'erreur** : Notifications claires pour les non-chevaliers

## 🔧 Intégration RPG

### Synchronisation
- **Niveaux RPG** ↔ **Sceaux d'Aura** (automatique)
- **Points d'Aura** ↔ **Progression RPG** (calculé)
- **Sauvegarde** : Données intégrées aux personnages

### Bonus Statistiques
- **Bastion** : Bonus défensifs (vitalité)
- **Destructeur** : Bonus offensifs (force)
- **Célère** : Bonus de vitesse (agilité)

### Mana
- **Consommation** : Techniques consomment du mana
- **Régénération** : Mana régénéré automatiquement
- **Calcul** : Basé sur l'intelligence du personnage

## 🎨 Effets Visuels

### Couleurs par Voie
- **Bastion** : Bleu (100, 150, 255)
- **Destructeur** : Rouge (255, 100, 100)
- **Célère** : Jaune (255, 255, 100)
- **Communes** : Blanc (255, 255, 255)

### Types d'Effets
- **Particules** : MuzzleFlash avec couleurs
- **Sons** : Sons d'énergie variés
- **Halo** : Effet autour du joueur
- **Slash** : Effets de lame
- **Zone** : Effets de zone
- **Dash** : Effets de mouvement

## 📝 Commandes

### Joueur
- `aura_menu` : Ouvrir le menu d'Aura
- `aura_check_access` : Vérifier l'accès à l'Aura
- `aura_sync` : Synchroniser avec le RPG
- `aura_check_restrictions` : Vérifier les restrictions
- `aura_choose_second_path <voie>` : Choisir une deuxième voie

### Admin
- `aura_give_points <joueur> <points>` : Donner des points d'Aura
- `aura_set_seal <joueur> <sceau>` : Définir le sceau d'un joueur
- `aura_list_techniques <joueur>` : Lister les techniques d'un joueur
- `aura_reset <joueur>` : Réinitialiser les données d'Aura
- `aura_force_second_path <joueur> <voie>` : Forcer une deuxième voie

## 🚀 Installation

### Fichiers Requis
- `lua/autorun/shared/rpg_aura_system.lua` - Configuration des techniques
- `lua/autorun/server/rpg_aura_player.lua` - Gestion des joueurs
- `lua/autorun/client/rpg_aura_ui.lua` - Interface utilisateur
- `lua/autorun/server/rpg_aura_network.lua` - Networking
- `lua/autorun/client/rpg_aura_effects.lua` - Effets visuels
- `lua/autorun/shared/rpg_aura_integration.lua` - Intégration RPG
- `lua/autorun/server/rpg_aura_restrictions.lua` - Restrictions
- `lua/autorun/server/rpg_aura_swep_generator.lua` - Générateur de SWEPs

### Dépendances
- Système RPG existant
- Système de personnages
- Système de classes

## 🧪 Tests

### Tests de Base
1. **Créer un chevalier** et vérifier l'accès à l'Aura
2. **Choisir une voie** et apprendre des techniques
3. **Utiliser les techniques** et vérifier les effets
4. **Monter de niveau** et vérifier le déblocage des sceaux

### Tests Avancés
1. **Deuxième voie** : Vérifier les restrictions niveau 90
2. **Limitations** : Vérifier la limite du 4ème sceau
3. **Effets visuels** : Vérifier les particules et sons
4. **Intégration** : Vérifier la synchronisation RPG

## 🔍 Dépannage

### Problèmes Courants
1. **Accès refusé** : Vérifier que c'est un chevalier
2. **Techniques non disponibles** : Vérifier le sceau requis
3. **Effets ne fonctionnent pas** : Vérifier les données d'Aura
4. **Deuxième voie bloquée** : Vérifier le niveau 90

### Solutions
1. **Redémarrer** le serveur
2. **Vérifier** les logs de démarrage
3. **Tester** avec `aura_check_access`
4. **Synchroniser** avec `aura_sync`

## 📊 Statistiques

- **Total techniques** : 84
- **Techniques communes** : 5
- **Techniques par voie** : 21
- **Sceaux** : 7
- **Voies** : 3
- **SWEPs générés** : 84
- **Niveau maximum** : 120
- **Deuxième voie** : Niveau 90+

## 🎉 Conclusion

Le système d'Aura offre une expérience de jeu riche et spécialisée pour les chevaliers, avec :

- ✅ **84 techniques uniques** avec SWEPs individuels
- ✅ **3 voies spécialisées** avec des focus différents
- ✅ **Progression équilibrée** sur 7 sceaux
- ✅ **Spécialisations multiples** avec restrictions
- ✅ **Intégration parfaite** avec le système RPG
- ✅ **Effets visuels** et sonores immersifs
- ✅ **Interface intuitive** et complète

**Le système d'Aura est prêt à être utilisé !** 🛡️✨
