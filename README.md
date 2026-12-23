# ii-machines

Un kit de modules et de thèmes pour illogical-impulse (Quickshell) : machines (RAM, swap, disque, CPU), Promethee, crypto, date, musique, panneau de droite, fond d'écran et vue d'ensemble. Un thème est un seul fichier et peut redessiner chaque module. Le kit se réinstalle tout seul après chaque mise à jour du shell.

## Installation

```sh
./ii-machines install
```

## Commandes

| Commande | Effet |
|---|---|
| `ii-machines edit` | ouvre les réglages du popup, appliqués à la sauvegarde |
| `ii-machines theme` | liste les thèmes ; `theme city` en choisit un, `theme next` passe au suivant |
| `ii-machines theme random` | tire un thème au hasard ; `theme random space japan` se limite à une liste, `theme random hour` change toutes les heures |
| `ii-machines new aurore` | crée le thème `aurore` et affiche le chemin de son fichier |
| `ii-machines extensions` | ouvre la liste des autres extensions à réinstaller |
| `ii-machines apply` | réinstalle ce qui manque, sans rien faire si tout est à jour |
| `ii-machines uninstall` | remet les fichiers d'origine et retire les unités systemd |

## Réglages

`~/.config/ii-machines/config.json`, voir `config.example.json`.

| Clé | Valeurs |
|---|---|
| `theme` | un des thèmes animés ci-dessous, `random` (tirage au hasard) ou `promethee` (carte sombre standard, DM Sans) |
| `random` | réglages du tirage, voir [Mode aléatoire](#mode-aléatoire) |
| `animations` | `false` fige le pixel art |
| `accent` | couleur principale, vide pour celle du thème |
| `bar` | modules affichés dans la barre, dans l'ordre : `promethee`, `crypto` |
| `barLook` | barre verticale : `theme` (barre du kit, aux couleurs du thème) ou `ii` (barre d'origine) |
| `barWidth` | largeur de la barre du kit, de 56 à 96 pixels, 64 par défaut |
| `sidebar` | panneau de droite : `theme` (aux couleurs du thème) ou `ii` (panneau d'origine) |
| `wallpaper` | fond d'écran, voir [Fond d'écran](#fond-décran) : `theme`, `free`, `still` ou `ii` |
| `overview` | vue d'ensemble et recherche, voir [Vue d'ensemble](#vue-densemble) : `theme`, `ii`, ou une disposition imposée |
| `settings` | fenêtre Paramètres, voir [Paramètres](#paramètres) : `theme` (aux couleurs du thème) ou `ii` (fenêtre d'origine) |
| `launcher` | `true` remet le bouton du panneau de gauche d'ii (IA), masqué par défaut |
| `modules` | options par module, lues au démarrage du shell : `promethee.socket`, `promethee.binary`, `crypto.binary`, vides par défaut |
| `layout` | `columns` (machines côte à côte) ou `rows` (empilées) |
| `refreshSeconds` | intervalle de rafraîchissement |
| `metrics` | `ram`, `swap`, `cpu`, `disk` : la première hors disque est mise en avant, les disques ont leur encart |
| `fields` | `used`, `free`, `total`, `percent` : le premier est le gros chiffre, les autres le détail |
| `warnings` | seuil d'alerte en pourcentage par métrique |
| `machines` | `name`, `icon`, `host` (alias SSH, absent pour la machine locale), `disks` (`"auto"` ou liste de points de montage), `battery`, `scene` (nom d'un thème animé, ou `sea` pour celle d'`ascii` : une scène propre à cette machine, dans le rendu standard uniquement) |

`metrics` et `fields` peuvent aussi être définis par machine.

### Mode aléatoire

```json
"theme": "random",
"random": { "themes": ["space", "japan", "campfire"], "every": "hour" }
```

| Clé | Valeurs |
|---|---|
| `themes` | les thèmes à tirer, vide pour tous les thèmes animés |
| `every` | `popup` (nouveau thème à chaque popup), `hour` ou `day` |

La même chose en une commande : `ii-machines theme random space japan campfire hour`. `all` vide la liste. Un nom inconnu est refusé par la commande et ignoré dans le fichier.

### Thèmes animés

![Les thèmes animés](docs/themes.webp)

Toutes les machines partagent un seul paysage. Rien ne se coupe entre deux machines et les personnages passent de l'une à l'autre. La RAM façonne le relief, le CPU donne la vitesse.

| Thème | Paysage | Ce qui se déplace |
|---|---|---|
| `ascii` | mer de nuit, coffres pour les disques | une orque saute d'une machine à l'autre |
| `shell` | anneaux et vague lisse, couleurs d'ii | la vague |
| `chaaaaa` | vallée fleurie, un gros chat par machine | les petits chats |
| `france` | tour Eiffel, plaques de rue, jauges en ligne de métro | le bateau-mouche et les feux d'artifice |
| `bretagne` | phare et Gwenn-ha-du | les bateaux et le faisceau du phare |
| `city` | ville synthwave, un immeuble par mesure | les voitures et le dirigeable |
| `japan` | mont Fuji, soleil rouge, tanzaku | la jonque et la grue |
| `campfire` | forêt, un feu par machine | le renard |
| `space` | cockpit, planète à anneaux, cadrans | la fusée et l'astronaute |
| `deepseek` | fond marin, un sous-marin sur l'échelle de profondeur | la baleine et le banc de poissons |
| `mistral` | coucher de soleil rayé, moulin | le cerf-volant et les rafales |
| `llama` | Andes, un sommet et son drapeau par machine | la caravane de lamas |
| `noel` | un sapin par machine, cadeaux pour les disques | le traîneau |
| `rainbow` | ciel étoilé, jauges en arc-en-ciel | le chat et sa traînée |
| `tux` | aurore boréale et journal de démarrage | les manchots |
| `gemini` | constellation, un ruban relie les étoiles | le ruban et les étincelles |
| `gpt` | une seule conversation | le logo sur la vague |
| `claude` | un terminal, une invite | les mascottes |
| `grok` | trou noir et disque d'accrétion | l'astronaute |
| `singularity` | variante chaude de `grok` : disque en fusion, anneau de lumière | une station en orbite |
| `matrix` | pluie de glyphes et terminal | le lapin blanc |
| `dvd` | salon, une télé par machine | le logo rebondit de télé en télé |
| `snake` | écran LCD | un serpent fait le tour des machines |
| `tetris` | un puits commun | les pièces |
| `invaders` | une flotte, un bunker par disque | la flotte et le vaisseau |
| `pong` | un terrain commun, la RAM et le CPU au score | la balle |

Une machine hors ligne s'endort sous un voile, les autres restent éveillées. Quand tout est hors ligne, le paysage passe en gris. Il vire au rouge quand un seuil d'alerte de RAM est atteint. En `rows`, chaque machine a son propre paysage.

Promethee et crypto ont leur version de chaque thème, et le cours des dernières 24 h devient le relief : vagues, toits, montagnes, serpent ou pile de tetris.

![Promethee et crypto dans six thèmes](docs/modules.webp)

### Barre verticale

![La barre verticale dans les thèmes animés](docs/bars.webp)

Chaque thème animé a aussi son propre emblème Promethee et sa propre pièce crypto.

![Les emblèmes Promethee et crypto de chaque thème](docs/marks.png)

Toute la barre est un décor en pixel art animé, propre à chaque thème : la mer et son orque, le phare, le feu de camp, la ville néon. Le décor est net dans les deux espaces libres et voilé derrière les informations, qui restent lisibles. Il réagit à la machine : sa vitesse suit le processeur, et certains thèmes montrent la mémoire (le niveau de la mer, la longueur du serpent). `"animations": false` le fige.

De haut en bas :

| Bloc | Usage |
|---|---|
| Bureaux | numéro et application de chaque bureau occupé, clic pour y aller, `+` ouvre le premier libre, clic droit pour la vue d'ensemble |
| Musique | pochette (clics habituels), pause et titre suivant |
| Horloge, Promethee, crypto | survol pour le popup |
| Ressources | RAM, swap et processeur en pourcentage, en rouge au-delà du seuil d'ii |
| Zone de notification | icônes des applications, la flèche déplie les icônes masquées |
| État | volume (clic pour couper), micro (clic pour couper), réseau, Bluetooth et notifications (clic pour le panneau de droite) |

La molette règle la luminosité dans l'espace libre du haut et le volume dans celui du bas. La barre horizontale garde le rendu d'ii.

### Panneau de droite

Le panneau de droite prend le décor, les couleurs et les formes du thème. Chaque notification des douze dernières heures soulève le relief, une notification critique le fait virer au rouge, et le mode Ne pas déranger endort la scène. 
Les pages Wi-Fi, Bluetooth, Son, Micro et Veilleuse s'ouvrent dans le même décor :

| Page | Contenu |
|---|---|
| Wi-Fi | interrupteur, réseau en cours, réseaux trouvés avec leur signal, mot de passe demandé sur place |
| Bluetooth | interrupteur, appareils connectés, connus et trouvés, avec leur batterie |
| Son et Micro | niveau général, niveau de chaque application, choix de la sortie ou de l'entrée |
| Veilleuse | allumage, horaire, chaleur, luminosité, gamma et anti-éblouissement |

`"sidebar": "ii"` remet les boîtes de dialogue d'ii avec le reste du panneau.

### Paramètres

`Super+I` ouvre les Paramètres aux couleurs du thème. Les textes y sont plus grands qu'ailleurs, dans la police d'ii et sur des panneaux pleins.

| Page | Contenu |
|---|---|
| Galerie | tous les thèmes en vignettes, filtrés par famille, thème suivant ou précédent, tirage au hasard |
| Habillage | ce qui suit le thème (fond d'écran, barre, panneau, vue d'ensemble, cette fenêtre), couleur d'accent, animations, barre, fenêtre des machines |
| Rapide | fond d'écran, couleurs des applications, position de la barre |
| À propos | l'auteur du kit, illogical-impulse et la distribution, avec leurs liens |
| Les autres | les pages d'ii, avec les mêmes réglages |

Un clic s'applique tout de suite et ne touche pas aux autres clés de `config.json`. Si le fichier contient une erreur, la page le signale et n'écrit rien. `Ctrl+Page suivante` et `Ctrl+Page précédente` passent d'une page à l'autre.

`"settings": "ii"` remet la fenêtre d'origine. Pour revenir, `ii-machines edit` ouvre le fichier et `"theme"` rétablit celle du kit.

### Fond d'écran

Chaque thème anime aussi le bureau. `wallpaper` règle quand :

| Valeur | Effet |
|---|---|
| `theme` | animé, sauf derrière une fenêtre en plein écran ou l'écran verrouillé |
| `free` | animé seulement sur un bureau vide, image fixe sinon |
| `still` | image fixe du thème |
| `ii` | fond d'écran d'ii |

### Vue d'ensemble

![Six dispositions de la vue d'ensemble](docs/overviews.webp)

La touche Super ouvre les bureaux en plein écran, avec les vraies fenêtres en miniature. Chaque famille de thèmes a sa propre disposition :

| Disposition | Bureaux | Thèmes |
|---|---|---|
| `orbit` | satellites autour d'un astre, la molette les fait tourner | `grok`, `singularity`, `space`, `gemini`, `rainbow` |
| `quest` | étapes d'une carte, un héros marche jusqu'au bureau actif | `japan`, `noel`, `france`, `bretagne`, `claude`, `promethee`, `campfire`, `llama`, `tux`, `chaaaaa` |
| `tubes` | mur de vieilles télés, un bureau vide affiche un jeu ou de la neige | `dvd`, `pong`, `tetris`, `invaders`, `snake` |
| `skyline` | panneaux sur les toits d'une ville | `city` |
| `circuit` | puces reliées à un processeur | `matrix`, `ascii`, `gpt`, `mistral`, `deepseek`, `shell` |
| `grid` | grille simple sur le paysage du thème | thèmes sans disposition |

Partout, un clic ouvre le bureau ou la fenêtre, le clic du milieu ferme la fenêtre, et une fenêtre se glisse d'un bureau à l'autre. Taper du texte lance la recherche, dans une barre qui montre le paysage du thème et propose les modes : applications, calcul, emojis, presse-papiers, commande, web et actions. Mettre un nom de disposition dans `overview` l'impose à tous les thèmes.

### Date et musique

![La date et la musique dans six thèmes](docs/popups.webp)

Le survol de l'horloge ouvre la date : heure, avancée de la journée, phase de lune, calendrier du mois et tâches d'ii. Celui de la musique montre la pochette, le titre, la position et l'album. Le son façonne le relief en direct si `cava` est installé, sinon chaque titre a son propre relief, fixe.

Les clics de la musique ne changent pas : gauche ouvre le lecteur, milieu met en pause, droit passe au titre suivant.

## Ajouter un thème

```sh
ii-machines new aurore
ii-machines apply
ii-machines theme aurore
```

Le fichier créé dans `~/.config/ii-machines/themes` contient déjà un panorama animé, visible dans les cinq popups. Il est aussi réinstallé à chaque sauvegarde du dossier. Dans les Paramètres, un thème personnel est représenté par ses couleurs. Un thème qui ne compile pas est laissé de côté avec une notification, les autres restent. Pour l'ajouter au dépôt, il suffit de le déplacer dans `module/themes`, avec une vignette de 640 x 360 du même nom, en minuscules, dans `module/settings/thumbs`, et de l'ajouter à une famille dans `module/settings/Gallery.qml` (sans famille, il apparaît sous Perso).

Un thème minimal ne donne que ses couleurs :

```qml
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"
}
```

Les autres teintes (`inset`, `band`, `line`, `track`, `muted`, `neutral`, `faint`, `alert`, `positive`) et la police (`family`) en découlent et peuvent être fixées une par une. Une `scene` ajoute une bande de pixel art au rendu standard.

### Dessiner un panorama

L'emplacement `kit.backdrop` suffit à passer les cinq popups en plein paysage. Il est dessiné une seule fois derrière toutes les machines, donc tout se calcule à partir de `width`, jamais d'une position fixe.

```qml
import QtQuick
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"

    Override {
        slot: "kit.backdrop"

        World {
            id: world
            swing: 56

            PixelScene {
                anchors.fill: parent
                still: true
                vitals: world.vitals
                cue: world.outline
                onDrawn: context => {
                    for (let x = 0; x < columns; x++) {
                        const top = Math.round(world.surfaceAt(x * 3) / 3);
                        paintBlock(context, x, top, 1, rows - top, tint);
                    }
                }
            }
        }
    }
}
```

| Élément | Rôle |
|---|---|
| `World.surfaceAt(x)` | hauteur du sol à `x` : RAM de chaque machine, progression du niveau, cours de la crypto, lumière du jour ou son en cours |
| `World.horizon`, `World.swing` | hauteur moyenne et amplitude du relief |
| `World.module` | composition à suivre : `machines`, `promethee` ou `crypto`. La date reprend celle de `promethee`, la musique celle de `crypto` |
| `World.subject` | module réellement affiché, `clock` et `music` compris |
| `World.stations`, `World.sleepers` | nombre de machines, et lesquelles dorment |
| `World.travel`, `World.crossing(distance, largeur)` | distance parcourue au rythme du CPU, et position d'un personnage qui traverse tout le panorama |
| `PixelScene.still`, `PixelScene.cue` | décor fixe, redessiné seulement quand `cue` change : à utiliser pour tout ce qui ne bouge pas |
| `PixelSprite`, `PixelText` | personnage animé, texte en pixels |

`skin: Skin { ... }` règle les panneaux posés sur le paysage : `plate`, `edge`, `ink`, `dim`, `glow`, `alarm` et `rise` (rouge et vert de la barre), `sky`, `skyDim`, `skyShade`, `dusk` (voile d'une machine hors ligne), `border`, `radius`, `gap`, `padding`, `clearing` (hauteur de ciel libre) et `words`, qui renomme les titres `promethee`, `level`, `apps`, `crypto`, `coins`, `portfolio`, `clock`, `day`, `calendar`, `tasks` et `music`.

### Partir d'un thème existant

Un thème peut hériter d'un autre et ne changer que ce qu'il veut. `Singularity.qml` part ainsi de `Grok` :

```qml
import qs.modules.kit.core

Grok {
    card: "#0b0605"
    accent: "#ff9a4a"
}
```

### Régler le fond d'écran

Sans rien écrire, le fond d'écran reprend le panorama du thème. `outlook` choisit le module dont il suit la composition (`machines`, `promethee` ou `crypto`), `skyline` la hauteur de l'horizon (0.7 par défaut) et `definition` le nombre de lignes de pixels (480 par défaut). `focalHeight` indique la hauteur du sujet principal dans le paysage du panneau (165 pixels par défaut) : la barre de recherche, plus basse, se cadre dessus. `World.vista` vaut `true` quand le paysage sert de fond d'écran.

### Choisir une vue d'ensemble

```qml
import qs.modules.kit.core
import qs.modules.kit.overview

Theme {
    accent: "#f2a65a"

    Override {
        slot: "overview.realm"

        Quest {
            land: "#6f9a56"
            hero: Flora.cat
        }
    }
}
```

| Disposition | Principaux réglages |
|---|---|
| `Orbit` | `heart` (l'astre : `Globe`, `Vortex` ou un composant), `tracers` |
| `Quest` | `land`, `water`, `trail`, `lakes`, `flora`, `landmarks`, `hero`, `heroInks`, `flyer` |
| `Tubes` | `wall`, `shells`, `game` (`pong`, `dvd`, `snake`, `invaders`, `tetris`) |
| `Skyline` | `neon`, `zenith`, `dusk`, `walls`, `cars` |
| `Circuit` | `board`, `copper`, `resin`, `pulses`, `mascot`, `silkscreen` |

Pour une disposition inédite, `Realm` est la base : `berth(place)` donne la position d'un bureau, `casing` dessine ce qui l'entoure, `cover` ce qui passe devant. Les fenêtres, les clics, le glisser-déposer et la recherche sont déjà gérés.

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
| `kit.backdrop` | paysage des cinq popups | `vitals`, `relief`, `stations`, `sleepers`, `module` |
| `kit.wallpaper` | fond d'écran | `vitals`, `relief` |
| `kit.tile` | bouton du panneau de droite | `place`, `lit`, `hovered`, `pressed` |
| `kit.plate` | fond d'un panneau | `place`, `hot`, `title` |
| `kit.meter` | jauge | `ratio`, `ink` |
| `machines.popup` | popup ressources entier | aucune |
| `machines.world` | une machine posée sur le paysage | `machine`, `place` |
| `machines.card` | carte d'une machine | `machine` (ses réglages), `active` |
| `machines.scene` | animation d'une machine, rendu standard | `vitals` |
| `promethee.badge` | Promethee dans la barre, clics déjà gérés | `pressed`, `holdDuration` |
| `promethee.mark` | emblème Promethee de la barre verticale | `lit`, `halted`, `progress` |
| `promethee.popup` | popup Promethee entier | aucune |
| `promethee.scene` | animation du popup Promethee, rendu standard | `vitals` |
| `crypto.badge` | crypto dans la barre, clics déjà gérés | aucune |
| `crypto.mark` | pièce crypto de la barre verticale | `symbol`, `tone`, `alarmed` |
| `crypto.popup` | popup crypto entier | aucune |
| `crypto.scene` | animation du popup crypto, rendu standard | `vitals` |
| `clock.popup` | popup de la date entier | aucune |
| `clock.scene` | animation du popup de la date, rendu standard | `vitals` |
| `music.popup` | popup de la musique entier | aucune |
| `music.scene` | animation du popup de la musique, rendu standard | `vitals` |
| `sidebar.scene` | animation du panneau de droite, rendu standard | `vitals` |
| `overview.scene` | paysage derrière la disposition `grid` | `vitals`, `relief` |
| `overview.realm` | vue d'ensemble entière | `atlas` |
| `bar.music` | musique dans la barre, clics déjà gérés | aucune |
| `bar.clock` | horloge de la barre, horizontale ou verticale | aucune |
| `bar.world` | décor de la barre verticale, braises par défaut | `vitals`, `windows` |

`vitals` contient `awake`, `asleep`, `level`, `agitation` et `stormy`. `Style.vertical` indique le sens de la barre et `Style.dressed` si c'est celle du kit. `windows` donne la position et la hauteur des deux espaces libres de la barre.

`BarWorld` est la base d'un `bar.world` : `onSettled` peint le décor fixe une seule fois, `onDrawn` peint ce qui bouge, `upper` et `lower` sont les deux espaces libres en cases, et `patrol`, `drop`, `stamp` et `sprinkle` font traverser, tomber, dessiner et scintiller. Pour un mouvement continu, utilise `drift` : il avance plus vite quand le processeur travaille.

`BarMark` est la base de `promethee.mark` et `crypto.mark` : une toile de 22 par 18 cases où `onDrawn` peint l'emblème. `disc`, `flame` et `stamp` dessinent un disque, une flamme ou un sprite, `engrave` grave le symbole de la monnaie suivie (Bitcoin, Ethereum, Solana, sinon son initiale), et `centre` et `middle` donnent le milieu. La pause et l'alerte de prix sont ajoutées toutes seules. Un thème sans `promethee.mark` ni `crypto.mark` garde les logos d'origine.

Les données viennent des singletons `Promethee`, `Crypto`, `Clock` et `Music`, et des services d'ii.

Exemples : `Matrix.qml` remplace l'horloge, `Claude.qml` remplace le badge Promethee, `Ascii.qml` montre un panorama complet, `Gpt.qml` des popups entièrement redessinés.

`BlackHole` et `Accretion` sont des shaders en gros pixels, réutilisables dans n'importe quelle scène : `centre`, `girth`, `lean`, `heat` et `grain` règlent le trou noir. Leur source est dans `module/shaders`.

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

Une unité systemd surveille le dossier de la barre et celui des thèmes personnels. Quand une mise à jour est passée, le kit puis les extensions sont installés une par une dans une copie du shell. Cette copie est compilée à part, puis seuls les fichiers validés sont publiés. Si la fenêtre Paramètres ne compile plus, seule celle d'ii revient. Une extension incompatible est laissée de côté avec une notification, les autres restent installées.
