# Essai : afficher pourquoi le drone refuse de s'armer (Touch UI)

Prototype essayé en simulateur seulement (EdgeTX 2.12.6), jamais sur une vraie radio.
Il faut Betaflight 4.1 ou plus récent et les scripts du `master` actuel (972eeb1) déjà installés sur la radio.

> **Retirer les hélices avant de commencer.**

Code à relire : [comparaison avec `master`](https://github.com/betaflight/betaflight-tx-lua-scripts/compare/master...Canaill51:betaflight-tx-lua-scripts:feat/arming-blockers)

## Installation

1. Télécharger les deux fichiers : [touch_cfg.lua](https://github.com/Canaill51/betaflight-tx-lua-scripts/raw/feat/arming-blockers/src/SCRIPTS/BF/ui/touch_cfg.lua) et [touch_status.lua](https://github.com/Canaill51/betaflight-tx-lua-scripts/raw/feat/arming-blockers/src/SCRIPTS/BF/ui/touch_status.lua)
   (clic droit, « Enregistrer le lien sous »).
2. Sur la carte SD, dans `SCRIPTS/BF/ui`, mettre de côté les deux fichiers du même nom.
3. Au même endroit, supprimer `touch_cfg.luac` et `touch_status.luac` s'ils existent.
4. Copier les deux fichiers téléchargés, puis ouvrir « Betaflight setup » en Touch UI.

## Essai

Batterie branchée, USB débranché, drone désarmé. Attendre 2 à 3 secondes après chaque changement.

| Étape | Résultat attendu |
|---|---|
| 1. Drone à plat, gaz en bas | `DISARMED`, sauf si une autre raison bloque |
| 2. Monter les gaz | `CAN'T ARM`, `THROTTLE` |
| 3. Gaz en bas, pencher nettement le drone | `CAN'T ARM`, `ANGLE` (si l'accéléromètre est actif) |
| 4. Toucher le bandeau du bas | page Tools, liste `WHY IT CAN'T ARM` |
| 5. Tout remettre en ordre | retour à `DISARMED` |
| 6. Hélices retirées, armer puis désarmer | `ARMED`, sans liste |

Avec un interrupteur de pré-armement, `NOPREARM` reste affiché tant qu'il n'est pas activé : c'est normal.

## À noter

- Radio, version d'EdgeTX, liaison (ELRS, Crossfire…), version de Betaflight.
- Les raisons affichées sont-elles les mêmes que dans l'OSD ?
- Une photo du tableau de bord et une de la page Tools pendant un blocage.
- Lenteur, texte coupé ou message d'erreur éventuel.

## Retour en arrière

Supprimer les deux `.luac`, puis remettre les deux fichiers mis de côté.

## Captures (simulateur, TX15 et TX16S)

![Captures du simulateur](essai-armement.png)
