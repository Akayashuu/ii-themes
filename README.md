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
| `ii-machines extensions` | ouvre la liste des extensions à réinstaller |
| `ii-machines apply` | réinstalle ce qui manque, sans rien faire si tout est à jour |
| `ii-machines uninstall` | remet le popup d'origine et retire les unités systemd |

## Réglages du popup

`~/.config/ii-machines/config.json`, voir `config.example.json`.

| Clé | Valeurs |
|---|---|
| `theme` | `promethee` (carte sombre, DM Sans), `ascii` (terminal et pixel art animé) ou `shell` (couleurs et police d'ii) |
| `animations` | `false` fige le pixel art du thème `ascii` |
| `accent` | couleur de la barre principale, vide pour celle du thème |
| `layout` | `columns` (machines côte à côte) ou `rows` (empilées) |
| `refreshSeconds` | intervalle de rafraîchissement |
| `metrics` | `ram`, `swap`, `cpu`, `disk` : la première hors disque est mise en avant, les disques ont leur encart |
| `fields` | `used`, `free`, `total`, `percent` : le premier est le gros chiffre, les autres le détail |
| `warnings` | seuil d'alerte en pourcentage par métrique |
| `machines` | `name`, `icon`, `host` (alias SSH, absent pour la machine locale), `disks` (`"auto"` ou liste de points de montage), `battery` |

`metrics` et `fields` peuvent aussi être définis par machine.

### Thème `ascii`

![Thème ascii](docs/ascii.gif)

La mer représente la machine : son niveau suit la RAM, la houle et la vitesse de l'orque suivent le CPU. Elle devient rouge au seuil d'alerte de la RAM, et l'orque dort quand la machine est hors ligne.

## Extensions

`~/.config/ii-machines/extensions` contient une extension par ligne : un nom, puis le chemin de son installateur.

```
cryptobar ~/dev/cryptobar/quickshell/install.sh
promethee ~/dev/promethee-linux/clients/quickshell/install.sh
```

Un installateur doit pouvoir être relancé sans risque et écrire uniquement dans le dossier donné par `QS_DIR`.

## Fonctionnement

Une unité systemd surveille le dossier de la barre. Quand une mise à jour est passée, les extensions sont installées une par une dans une copie du shell. Cette copie est compilée à part, puis seuls les fichiers validés sont publiés. Une extension incompatible est laissée de côté avec une notification, les autres restent installées.
