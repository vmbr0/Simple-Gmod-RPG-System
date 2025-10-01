# Commandes - Système de Magie

## Commandes Utilisateur

### Commandes de Base
| Commande | Description | Exemple |
|----------|-------------|---------|
| `!magic` | Ouvrir l'arbre de compétences | `!magic` |
| `!mana` | Afficher le mana actuel | `!mana` |
| `!spells` | Afficher les sorts appris | `!spells` |
| `!help` | Afficher l'aide | `!help` |

### Touches
| Touche | Action |
|--------|--------|
| `M` | Ouvrir l'arbre de compétences magiques |

### Commandes Console
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_stats` | Afficher les statistiques magiques | `magic_stats` |
| `magic_learn_spell` | Apprendre un sort | `magic_learn_spell FIRE 1 1` |
| `magic_cast_spell` | Lancer un sort | `magic_cast_spell FIRE 1 1` |

## Commandes Administrateur

### Gestion des Joueurs
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_give_skillpoints` | Donner des points de compétence | `magic_give_skillpoints STEAM_0:1:123456 10` |
| `magic_give_mana` | Donner du mana | `magic_give_mana STEAM_0:1:123456 50` |
| `magic_give_spell` | Donner un sort | `magic_give_spell STEAM_0:1:123456 FIRE 1 1` |
| `magic_set_level` | Définir le niveau magique | `magic_set_level STEAM_0:1:123456 25` |
| `magic_reset` | Réinitialiser un joueur | `magic_reset STEAM_0:1:123456` |

### Gestion du Système
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_resetall` | Réinitialiser tout (SuperAdmin) | `magic_resetall` |
| `magic_save` | Sauvegarder manuellement | `magic_save` |
| `magic_stats` | Statistiques du serveur | `magic_stats` |
| `magic_detailedstats` | Statistiques détaillées | `magic_detailedstats` |

### Configuration
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_config` | Modifier la config (SuperAdmin) | `magic_config base_mana 150` |
| `magic_export` | Exporter les données | `magic_export` |
| `magic_import` | Importer des données (SuperAdmin) | `magic_import backup.json` |

### Maintenance
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_test` | Exécuter les tests | `magic_test` |
| `magic_check` | Vérification du système | `magic_check` |
| `magic_cleanup` | Nettoyage des données | `magic_cleanup` |
| `magic_optimize` | Optimisation des performances | `magic_optimize` |
| `magic_diagnostic` | Rapport de diagnostic | `magic_diagnostic` |

### Aide
| Commande | Description | Usage |
|----------|-------------|-------|
| `magic_adminhelp` | Aide des commandes admin | `magic_adminhelp` |
| `magic_version` | Version du système | `magic_version` |

## Paramètres des Commandes

### Éléments
- `FIRE` - Feu 🔥
- `WATER` - Eau 🌊
- `EARTH` - Pierre ⛰️
- `AIR` - Vent 🌪️
- `ICE` - Glace ❄️
- `LIGHTNING` - Foudre ⚡

### Cercles
- `1` - Cercle 1 (Niveau 1+)
- `2` - Cercle 2 (Niveau 20+)
- `3` - Cercle 3 (Niveau 40+)
- `4` - Cercle 4 (Niveau 60+)
- `5` - Cercle 5 (Niveau 80+)
- `6` - Cercle 6 (Niveau 100+)
- `7` - Cercle 7 (Niveau 120+)

### Index des Sorts
- `1` - Premier sort du cercle
- `2` - Deuxième sort du cercle

## Exemples d'Utilisation

### Apprendre un Sort
```
magic_learn_spell FIRE 1 1
```
Apprend le premier sort du premier cercle de feu (Étincelle).

### Lancer un Sort
```
magic_cast_spell FIRE 1 1
```
Lance le premier sort du premier cercle de feu (Étincelle).

### Donner des Points de Compétence
```
magic_give_skillpoints STEAM_0:1:123456 10
```
Donne 10 points de compétence au joueur avec le SteamID spécifié.

### Modifier la Configuration
```
magic_config base_mana 150
```
Modifie le mana de base de 100 à 150.

## Permissions Requises

### Utilisateur Standard
- Accès aux commandes de base
- Ouverture du menu magique
- Apprentissage et lancement de sorts

### Administrateur
- Toutes les commandes utilisateur
- Gestion des joueurs
- Statistiques du serveur
- Maintenance du système

### Super Administrateur
- Toutes les commandes administrateur
- Réinitialisation complète
- Modification de la configuration
- Import/Export des données

## Codes d'Erreur

### Erreurs Communes
- `❌ Mana insuffisant !` - Pas assez de mana pour lancer le sort
- `❌ Points de compétence insuffisants !` - Pas assez de points pour apprendre
- `❌ Niveau insuffisant !` - Niveau RPG trop bas pour le cercle
- `❌ Sort déjà appris !` - Le sort est déjà connu
- `❌ Sort en cooldown !` - Le sort est en attente

### Solutions
1. **Mana insuffisant** : Attendre la régénération ou augmenter l'intelligence
2. **Points insuffisants** : Monter de niveau RPG pour gagner des points
3. **Niveau insuffisant** : Continuer à jouer pour monter de niveau
4. **Sort déjà appris** : Choisir un autre sort
5. **Sort en cooldown** : Attendre la fin du cooldown

## Conseils d'Utilisation

### Pour les Joueurs
- Utilisez `!magic` pour ouvrir l'arbre de compétences
- Apprenez les sorts de base avant les sorts avancés
- Gérez votre mana efficacement
- Montez de niveau RPG pour débloquer plus de sorts

### Pour les Administrateurs
- Utilisez `magic_stats` pour surveiller le serveur
- Effectuez des sauvegardes régulières avec `magic_export`
- Surveillez les performances avec `magic_diagnostic`
- Testez les modifications avec `magic_test`

### Pour les Super Administrateurs
- Modifiez la configuration avec prudence
- Testez les changements sur un serveur de test
- Sauvegardez avant les modifications importantes
- Documentez les changements personnalisés

---

**Note** : Remplacez `STEAM_0:1:123456` par le SteamID réel du joueur cible.
