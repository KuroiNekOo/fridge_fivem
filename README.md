# Fridge FiveM

Système de frigo avec conservation des aliments pour FiveM.

## Fonctionnalités

- Les items périssables se dégradent plus lentement dans un frigo
- Création de frigos dynamique via commande
- Intégration ox_target pour l'interaction
- Barre de dégradation visuelle correcte

## Dépendances

- [ox_inventory](https://github.com/overextended/ox_inventory)
- [ox_target](https://github.com/overextended/ox_target)

## Installation

1. Placer le dossier `fridge_fivem` dans vos resources
2. Ajouter `ensure fridge_fivem` dans votre `server.cfg`
3. Configurer le multiplicateur dans `config.lua`

## Configuration

```lua
-- config.lua
Config.DecayMultiplier = 2.0  -- Les items durent 2x plus longtemps dans le frigo
```

| Multiplicateur | Effet |
|----------------|-------|
| 1.0 | Aucun effet (dégradation normale) |
| 2.0 | 2x plus lent |
| 5.0 | 5x plus lent |
| 10.0 | 10x plus lent |

## Commandes

### /createfridge [label] [slots] [maxWeight]

Crée un frigo à la position actuelle du joueur.

```
/createfridge                           -> "Frigo", 20 slots, 50kg
/createfridge "Frigo Maison"            -> Label personnalisé
/createfridge "Frigo Maison" 30         -> 30 slots
/createfridge "Frigo Maison" 30 100000  -> 30 slots, 100kg
```

L'ID du frigo est généré automatiquement : `serverID:x:y:z`

## Fonctionnement technique

ox_inventory utilise un **timestamp Unix** pour la durabilité des items (`metadata.durability` = date d'expiration).

**Quand un item entre dans le frigo :**
- Le temps restant est multiplié par `DecayMultiplier`
- Le champ `degrade` est aussi multiplié pour que la barre soit correcte

**Quand un item sort du frigo :**
- Le temps restant est divisé par `DecayMultiplier`
- Le champ `degrade` est restauré à sa valeur originale

**Exemple avec une pomme (degrade = 1 min, multiplicateur = 2x) :**

| Étape | Temps restant | Barre |
|-------|---------------|-------|
| Pomme à 50% | 30s | 50% |
| Entre dans frigo | 60s | 50% |
| Après 30s dans frigo | 30s | 25% |
| Sort du frigo | 15s | 25% |

## Auteur

Xam42
