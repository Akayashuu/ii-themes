# ii-machines

Un kit de modules et de thèmes pour illogical-impulse (Quickshell) : machines (RAM, swap, disque, CPU), Promethee et crypto. Un thème est un seul fichier et peut redessiner chaque module. Le kit se réinstalle tout seul après chaque mise à jour du shell.

## Installation

```sh
./ii-machines install
```

## Commandes

| Commande | Effet |
|---|---|
| `ii-machines edit` | ouvre les réglages du popup, appliqués à la sauvegarde |
| `ii-machines theme` | liste les thèmes ; `theme city` en choisit un, `theme next` passe au suivant, `theme random` en tire un à chaque ouverture |
| `ii-machines new aurore` | crée le thème `aurore` et affiche le chemin de son fichier |
| `ii-machines extensions` | ouvre la liste des autres extensions à réinstaller |
| `ii-machines apply` | réinstalle ce qui manque, sans rien faire si tout est à jour |
| `ii-machines uninstall` | remet les fichiers d'origine et retire les unités systemd |

## Réglages

`~/.config/ii-machines/config.json`, voir `config.example.json`.

| Clé | Valeurs |
|---|---|
| `theme` | un des thèmes animés ci-dessous, `random` (un thème animé au hasard à chaque ouverture), `promethee` (carte sombre, DM Sans) ou `shell` (couleurs et police d'ii) |
| `animations` | `false` fige le pixel art |
| `accent` | couleur principale, vide pour celle du thème |
| `bar` | modules affichés dans la barre, dans l'ordre : `promethee`, `crypto` |
| `modules` | options par module : `promethee.socket`, `promethee.binary`, `crypto.binary`, vides par défaut |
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

## Ajouter un thème

```sh
ii-machines new aurore
ii-machines apply
ii-machines theme aurore
```

Le fichier créé dans `~/.config/ii-machines/themes` contient déjà une scène animée. Il est aussi réinstallé à chaque sauvegarde du dossier. Un thème qui ne compile pas est laissé de côté avec une notification, les autres restent. Pour l'ajouter au dépôt, il suffit de le déplacer dans `module/themes`.

Un thème minimal ne donne que ses couleurs :

```qml
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"
}
```

Les autres teintes (`inset`, `band`, `line`, `track`, `muted`, `neutral`, `faint`, `alert`, `positive`) et la police (`family`) en découlent et peuvent être fixées une par une. Une `scene` ajoute le pixel art à tous les modules.

### Redessiner un module

Un thème implémente les emplacements qu'il veut. Les autres gardent le rendu standard, à ses couleurs.

```qml
Theme {
    accent: "#3ddc6a"

    Override {
        slot: "bar.clock"

        KitLabel {
            text: DateTime.time
        }
    }
}
```

| Emplacement | Contenu | Propriétés reçues |
|---|---|---|
| `machines.popup` | popup ressources entier | aucune |
| `machines.card` | carte d'une machine | `machine` (ses réglages), `active` |
| `machines.scene` | animation d'une machine | `vitals` |
| `promethee.badge` | Promethee dans la barre, clics déjà gérés | `pressed`, `holdDuration` |
| `promethee.popup` | popup Promethee entier | aucune |
| `promethee.scene` | animation du popup Promethee | `vitals` |
| `crypto.badge` | crypto dans la barre, clics déjà gérés | aucune |
| `crypto.popup` | popup crypto entier | aucune |
| `crypto.scene` | animation du popup crypto | `vitals` |
| `bar.clock` | horloge de la barre, horizontale ou verticale | aucune |

`vitals` contient `awake`, `asleep`, `level`, `agitation` et `stormy`. `Style.vertical` indique le sens de la barre. Les données viennent des singletons `Promethee` et `Crypto`, et des services d'ii.

Exemples : `Matrix.qml` remplace l'horloge, `Claude.qml` remplace le badge Promethee.

## Ajouter un module

1. Créer `module/<nom>` avec son singleton de données, son panneau et son widget, chacun rendu par un `Slot`.
2. L'inscrire dans `registry` de `module/bar/BarModules.qml`.
3. L'ajouter à `bar` dans les réglages.

## Remplacer un morceau d'ii

Un fichier placé dans `overlay` prend la place du fichier d'ii au même chemin. L'original reste disponible sous le nom `Upstream<Fichier>` et sert de rendu standard. `overlay/modules/ii/bar/ClockWidget.qml` montre le principe : un `Slot`, avec l'original en `fallback`. Le shell peut ainsi être remplacé fichier par fichier sans rien casser.

## Extensions

`~/.config/ii-machines/extensions` contient, une par ligne, les extensions extérieures au kit : un nom, puis le chemin de l'installateur.

```
meteo ~/dev/meteo/install.sh
```

Un installateur doit pouvoir être relancé sans risque et écrire uniquement dans le dossier donné par `QS_DIR`.

## Fonctionnement

Une unité systemd surveille le dossier de la barre et celui des thèmes personnels. Quand une mise à jour est passée, le kit puis les extensions sont installés une par une dans une copie du shell. Cette copie est compilée à part, puis seuls les fichiers validés sont publiés. Une extension incompatible est laissée de côté avec une notification, les autres restent installées.
