# Bâton Magique - Documentation

## 🎯 Vue d'Ensemble

Le **Bâton Magique** est un SWEP unique qui permet de sélectionner et lancer les sorts appris dans l'arbre de compétences magiques. C'est l'interface principale pour utiliser la magie en jeu.

## 🔮 Fonctionnalités

### Interface du Bâton
- **Modèle 3D** : Bâton magique visible dans les mains
- **HUD intégré** : Affichage du sort sélectionné
- **Sélection visuelle** : Interface pour choisir les sorts
- **Effets visuels** : Particules et sons selon l'élément

### Contrôles
- **Clic gauche** : Lancer le sort sélectionné
- **Clic droit** : Changer de sort (cycle)
- **R (Recharger)** : Ouvrir l'interface de sélection
- **M** : Ouvrir l'arbre de compétences (comme avant)

## 🎮 Utilisation

### 1. Obtenir le Bâton
- **Automatique** : Donné à chaque spawn
- **Commande** : `give_magic_staff`
- **Admin** : `give_magic_staff` pour tous les joueurs

### 2. Sélectionner un Sort
- **Cycle rapide** : Clic droit pour changer
- **Sélection précise** : R pour ouvrir l'interface
- **Arbre complet** : M pour apprendre de nouveaux sorts

### 3. Lancer un Sort
- **Clic gauche** : Lance le sort sélectionné
- **Vérification** : Mana et cooldowns automatiques
- **Effets** : Visuels et sonores selon l'élément

## 🎨 Interface

### HUD du Bâton
```
┌─────────────────────────────────────┐
│           🔥 Étincelle              │
│        Feu - Cercle 1               │
│    Mana: 5 (Vous: 100/100)         │
│   Petite flamme qui brûle l'ennemi  │
│ Clic gauche: Lancer | Clic droit:   │
│ Changer | R: Sélectionner           │
└─────────────────────────────────────┘
```

### Interface de Sélection
- **Liste organisée** par élément
- **Informations complètes** : nom, cercle, coût
- **Sélection visuelle** : surbrillance du sort actuel
- **Tri automatique** : par élément et cercle

## ⚙️ Configuration

### Modèles
```lua
MAGIC_STAFF_MODELS = {
    viewmodel = "models/weapons/c_staff.mdl",
    worldmodel = "models/weapons/w_staff.mdl"
}
```

### Sons
```lua
MAGIC_STAFF_SOUNDS = {
    cast = "ambient/energy/spark",
    select = "buttons/button15.wav",
    error = "buttons/button10.wav"
}
```

### Effets
```lua
MAGIC_STAFF_EFFECTS = {
    cast = "MuzzleFlash",
    select = "ThumperDust"
}
```

## 🔧 Personnalisation

### Changer les Modèles
1. Modifier `MAGIC_STAFF_MODELS` dans `shared.lua`
2. Placer les modèles dans `models/weapons/`
3. Redémarrer le serveur

### Changer les Sons
1. Modifier `MAGIC_STAFF_SOUNDS` dans `shared.lua`
2. Placer les sons dans `sound/`
3. Redémarrer le serveur

### Changer les Effets
1. Modifier `MAGIC_STAFF_EFFECTS` dans `shared.lua`
2. Utiliser les effets disponibles dans Garry's Mod
3. Redémarrer le serveur

## 🎯 Avantages du SWEP

### Par rapport à l'interface seule :
- ✅ **Plus immersif** : Bâton visible dans les mains
- ✅ **Plus rapide** : Clic gauche pour lancer
- ✅ **Plus intuitif** : Interface d'arme familière
- ✅ **Plus visuel** : Effets sur le bâton

### Par rapport aux SWEPs individuels :
- ✅ **Plus léger** : Un seul SWEP au lieu de 84
- ✅ **Plus flexible** : Sorts dynamiques
- ✅ **Plus organisé** : Interface unifiée
- ✅ **Plus maintenable** : Un seul système

## 🚀 Installation

### Fichiers Requis
- `lua/weapons/weapon_magic_staff/swep.lua`
- `lua/weapons/weapon_magic_staff/shared.lua`
- `lua/weapons/weapon_magic_staff/cl_init.lua`
- `lua/weapons/weapon_magic_staff/init.lua`

### Installation
1. Placer les fichiers dans le dossier `weapons/`
2. Redémarrer le serveur
3. Le bâton sera automatiquement donné aux joueurs

## 🧪 Tests

### Tests de Base
1. **Spawn** : Vérifier que le bâton est donné
2. **Sélection** : Tester le changement de sort
3. **Lancement** : Tester le lancement de sort
4. **Interface** : Tester l'ouverture de l'interface

### Tests Avancés
1. **Mana** : Vérifier la consommation de mana
2. **Cooldowns** : Vérifier les délais entre sorts
3. **Effets** : Vérifier les effets visuels
4. **Sons** : Vérifier les sons

## 🔍 Dépannage

### Problèmes Courants
1. **Bâton non donné** : Vérifier les hooks
2. **Sorts non visibles** : Vérifier les données magiques
3. **Interface ne s'ouvre pas** : Vérifier les permissions
4. **Effets ne fonctionnent pas** : Vérifier les modèles

### Solutions
1. **Redémarrer** le serveur
2. **Vérifier** les logs de démarrage
3. **Tester** avec `magic_test`
4. **Vérifier** les permissions

## 📝 Commandes

### Commandes Utilisateur
- `give_magic_staff` : Donner le bâton (admin)

### Commandes Admin
- `give_magic_staff` : Donner à tous les joueurs

## 🎉 Conclusion

Le **Bâton Magique** est l'interface parfaite pour utiliser la magie en jeu. Il combine l'immersion d'un SWEP avec la flexibilité d'un système de sorts dynamique.

### Points Forts
- ✅ Interface intuitive et immersive
- ✅ Intégration parfaite avec le système magique
- ✅ Effets visuels et sonores
- ✅ Facile à utiliser et à personnaliser

---

**Le Bâton Magique est prêt à être utilisé !** 🔮✨
