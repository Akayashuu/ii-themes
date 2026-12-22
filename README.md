# ii-machines

Affiche la RAM, le swap, le disque et le CPU de plusieurs machines dans le popup ressources d'illogical-impulse (Quickshell), et réinstalle les extensions locales après chaque mise à jour du shell.

## Installation

```sh
./ii-machines install
```

## Commandes

| Commande | Effet |
|---|---|
| `ii-machines edit` | ouvre les réglages du popup, appliqués à la sauvegarde |
| `ii-machines theme` | liste les thèmes ; `theme city` en choisit un, `theme next` passe au suivant, `theme random` en tire un à chaque ouverture |
| `ii-machines extensions` | ouvre la liste des extensions à réinstaller |
| `ii-machines apply` | réinstalle ce qui manque, sans rien faire si tout est à jour |
| `ii-machines uninstall` | remet le popup d'origine et retire les unités systemd |

## Réglages du popup

`~/.config/ii-machines/config.json`, voir `config.example.json`.

| Clé | Valeurs |
|---|---|
| `theme` | un des thèmes animés ci-dessous, `random` (un thème animé au hasard à chaque ouverture), `promethee` (carte sombre, DM Sans) ou `shell` (couleurs et police d'ii) |
| `animations` | `false` fige le pixel art |
| `accent` | couleur principale, vide pour celle du thème |
| `layout` | `columns` (machines côte à côte) ou `rows` (empilées) |
| `refreshSeconds` | intervalle de rafraîchissement |
| `metrics` | `ram`, `swap`, `cpu`, `disk` : la première hors disque est mise en avant, les disques ont leur encart |
| `fields` | `used`, `free`, `total`, `percent` : le premier est le gros chiffre, les autres le détail |
| `warnings` | seuil d'alerte en pourcentage par métrique |
| `machines` | `name`, `icon`, `host` (alias SSH, absent pour la machine locale), `disks` (`"auto"` ou liste de points de montage), `battery`, `scene` (nom d'un thème animé, ou `sea` pour celle d'`ascii` : une scène propre à cette machine) |

`metrics` et `fields` peuvent aussi être définis par machine.

### Thèmes animés

![Les 23 thèmes animés](docs/themes.gif)

| Thème | RAM | CPU |
|---|---|---|
| `ascii` | niveau de la mer | houle et vitesse de l'orque |
| `space` | épaisseur de la nébuleuse | vitesse et flamme de la fusée |
| `campfire` | largeur du foyer | hauteur des flammes |
| `city` | fenêtres allumées | vitesse de la voiture |
| `matrix` | densité de la pluie | vitesse de chute |
| `claude` | rayons du soleil | vitesse de la mascotte et du soleil |
| `gpt` | lignes de texte | vitesse d'écriture |
| `mistral` | nombre de rafales | force du vent |
| `gemini` | nombre d'étoiles | vitesse de scintillement |
| `grok` | taille du disque d'accrétion | vitesse de rotation |
| `llama` | hauteur des montagnes | vitesse du lama |
| `deepseek` | nombre de bulles | vitesse de la baleine |
| `france` | étages éclairés de la tour Eiffel | drapeau, scintillement et feux d'artifice |
| `bretagne` | hauteur de la mer | houle, drapeau et phare |
| `japan` | pétales de cerisier | vitesse de chute |
| `noel` | épaisseur de la neige | guirlande et flocons |
| `tux` | hauteur de l'aurore | vitesse des manchots |
| `tetris` | hauteur de la pile | vitesse des pièces |
| `snake` | longueur du serpent | vitesse du serpent |
| `invaders` | nombre d'envahisseurs | vitesse d'avance |
| `pong` | score de gauche | score de droite et vitesse de la balle |
| `rainbow` | longueur de l'arc-en-ciel | vitesse du chat |
| `dvd` | nombre de logos | vitesse des logos |

Hors ligne, la scène passe en gris et s'endort. Elle vire au rouge quand la RAM atteint son seuil d'alerte.

## Extensions

`~/.config/ii-machines/extensions` contient une extension par ligne : un nom, puis le chemin de son installateur.

```
cryptobar ~/dev/cryptobar/quickshell/install.sh
promethee ~/dev/promethee-linux/clients/quickshell/install.sh
```

Un installateur doit pouvoir être relancé sans risque et écrire uniquement dans le dossier donné par `QS_DIR`.

## Fonctionnement

Une unité systemd surveille le dossier de la barre. Quand une mise à jour est passée, les extensions sont installées une par une dans une copie du shell. Cette copie est compilée à part, puis seuls les fichiers validés sont publiés. Une extension incompatible est laissée de côté avec une notification, les autres restent installées.
