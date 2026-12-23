# ii-machines

[English](README.md)

Des thèmes et des modules pour [illogical-impulse](https://github.com/end-4/dots-hyprland) (Quickshell). Un thème redessine tout le shell, de la barre à l'écran de verrouillage, et colore les bordures des fenêtres, le terminal et les applis. Le kit se réinstalle tout seul après chaque mise à jour du shell.

![Les thèmes animés](docs/themes.webp)

## Installation

```sh
./ii-machines install
```

Il faut `jq`, `python3` et un illogical-impulse qui fonctionne. `./ii-machines uninstall` remet tous les fichiers d'origine.

## Utilisation

| Commande | Effet |
|---|---|
| `ii-machines theme` | liste les thèmes ; `theme city` en choisit un, `theme next` passe au suivant |
| `ii-machines theme random` | tire un thème ; `theme random space japan hour` tire entre deux, toutes les heures |
| `ii-machines new aurora` | crée le thème `aurora` et affiche son dossier |
| `ii-machines edit` | ouvre les réglages, appliqués à la sauvegarde |
| `ii-machines extensions` | ouvre la liste des autres extensions à réinstaller |
| `ii-machines apply` | réinstalle ce qui manque, ne fait rien sinon |

`Super+I` ouvre les mêmes réglages dans une fenêtre, avec la galerie des thèmes.

## Étendre le kit

Un thème ou un module est un dossier avec un manifeste JSON. Déposé dans `~/.config/ii-machines`, il est vérifié, compilé à part, puis publié. Un paquet qui échoue est laissé de côté avec une notification, le reste continue de marcher.

Les pages détaillées sont en anglais : [thèmes](docs/themes.md), [emplacements](docs/slots.md), [modules](docs/modules.md), [traductions](docs/translations.md), [réglages](docs/settings.md) et [architecture](docs/architecture.md).

L'interface suit la langue du shell. L'anglais et le français sont complets.

## Vérifier une modification

```sh
tools/lint.py
tests/run
```
