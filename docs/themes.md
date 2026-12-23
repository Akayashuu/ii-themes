# Themes

A theme is a folder. It gives colours, then redraws the [slots](slots.md) it wants. Everything it leaves alone keeps the standard look, in its colours.

- [Themes of the kit](#themes-of-the-kit)
- [Write a theme](#write-a-theme)
- [Draw a panorama](#draw-a-panorama)
- [Panels](#panels)
- [Bar](#bar)
- [Wallpaper](#wallpaper)
- [Overview](#overview)
- [Start from another theme](#start-from-another-theme)

## Themes of the kit

All machines share one landscape. Memory shapes the relief, the processor sets the speed, and characters walk from one machine to the next.

| Theme | Landscape | What moves |
|---|---|---|
| `ascii` | night sea, chests for the disks | an orca leaps between machines |
| `shell` | rings and a smooth wave, colours of the shell | the wave |
| `chaaaaa` | flowered valley, one big cat per machine | the kittens |
| `france` | Eiffel tower, street plates, metro line gauges | the river boat and the fireworks |
| `bretagne` | lighthouse and Breton flag | the boats and the beam |
| `city` | synthwave city, one tower per measure | the cars and the airship |
| `japan` | mount Fuji, red sun, paper wishes | the junk and the crane |
| `campfire` | forest, one fire per machine | the fox |
| `space` | cockpit, ringed planet, dials | the rocket and the astronaut |
| `deepseek` | sea floor, one submarine on the depth scale | the whale and the shoal |
| `mistral` | striped sunset, windmill | the kite and the gusts |
| `llama` | Andes, one summit and its flag per machine | the llama caravan |
| `noel` | one tree per machine, presents for the disks | the sleigh |
| `rainbow` | starry sky, rainbow gauges | the cat and its trail |
| `tux` | northern lights and a boot log | the penguins |
| `gemini` | constellation, a ribbon links the stars | the ribbon and the sparks |
| `gpt` | one conversation | the logo on the wave |
| `claude` | one terminal, one prompt | the mascots |
| `grok` | black hole and accretion disk | the astronaut |
| `singularity` | warm variant of `grok`, molten disk | a station in orbit |
| `pandemonium` | gothic capital of Hell on a lake of lava, one pit per machine | the horned idol, the lava falls, the chained souls and the imps |
| `pandemoniumSupabase` | possessed variant of `pandemonium`, databases for towers. A parody, not affiliated with Supabase | the horned bolt and its tail, the chained elephants |
| `matrix` | rain of glyphs and a terminal | the white rabbit |
| `dvd` | living room, one television per machine | the logo bounces between screens |
| `snake` | LCD screen | a snake circles the machines |
| `tetris` | one shared well | the pieces |
| `invaders` | one fleet, one bunker per disk | the fleet and the ship |
| `pong` | one shared court, memory and processor as score | the ball |
| `promethee` | plain dark card, a volcano as wallpaper | the lava |

A machine that is offline falls asleep under a veil. When all of them are, the landscape turns grey. It turns red when a memory warning is reached.

[The README](../README.md#the-themes) shows them all in motion.

![The popup of an extension in six themes](crypto.webp)

## Write a theme

```sh
ii-themes new aurora
ii-themes apply
ii-themes theme aurora
```

`new` copies [the template](../templates/theme) to `~/.config/ii-themes/themes/aurora`. The folder is watched: saving its manifest or its files applies it again.

```
aurora/
├── theme.json
├── Aurora.qml
├── preview.png
└── translations/
    └── fr.json
```

| File | Role |
|---|---|
| `theme.json` | manifest, required |
| `Aurora.qml` | theme itself, required, named after the folder with a capital |
| `preview.png` | thumbnail of the gallery, 640 x 360. Without it, the gallery shows the colours |
| `translations/` | words of the theme, see [Translations](translations.md) |

Other `.qml` files of the folder are private components of the theme.

A theme of the kit also needs its clip for the README, `docs/gallery/<name>.webp`, 640 x 360. `python3 tools/reference.py` then adds it to the table.

### Manifest

```json
{
  "api": 3,
  "title": "Aurora",
  "author": "Your name",
  "groups": ["Space"]
}
```

| Key | Value |
|---|---|
| `api` | version of the contract the theme was written for, required, `3` today. `1` and `2` are still accepted |
| `title` | name in the gallery |
| `author` | credit in the gallery |
| `groups` | filters of the gallery. A new name creates a new filter |

A theme is refused, with the reason in a notification, when its manifest is invalid, when it asks for a newer API, when its main file is missing, when it overrides a slot that does not exist, or when it does not compile.

### Colours

```qml
import qs.modules.kit.core

Theme {
    card: "#14161d"
    accent: "#f2a65a"
    text: "#f1ece4"
}
```

The other tones (`inset`, `band`, `line`, `track`, `muted`, `neutral`, `faint`, `alert`, `positive`) derive from these three and can be set one by one. `family` sets the font. `scene` adds a strip of pixel art to the standard look. `followsShell: true` is for a theme whose colours come from the wallpaper, like `shell`: the kit then leaves the colours of the shell and of the applications alone.

## Draw a panorama

Filling `kit.backdrop` turns every popup into a full landscape. It is drawn once behind all the machines, so compute everything from `width`, never from a fixed position.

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

| Element | Role |
|---|---|
| `World.surfaceAt(x)` | height of the ground at `x`: memory of each machine, progress of the level, price of the coin, daylight or sound |
| `World.horizon`, `World.swing` | mean height and amplitude of the relief |
| `World.module` | composition to follow: `machines`, `promethee` or `crypto` |
| `World.subject` | module really shown, `clock` and `music` included |
| `World.stations`, `World.sleepers` | number of machines, and which ones sleep |
| `World.travel`, `World.crossing(distance, width)` | distance covered at the pace of the processor, and position of a character crossing the panorama |
| `PixelScene.still`, `PixelScene.cue` | fixed scenery, painted again only when `cue` changes. Use it for all that does not move |
| `PixelSprite`, `PixelText` | animated character, text in pixels |
| `Beat` | rhythm of an animation, in place of a repeating `Timer`: `interval`, `running` and `onTriggered`. All beats share one metronome and stop with the animations |
| `PixelScene.summit` | first row that shows. The rest of the screen is behind a window or the horizon of the bar, so start the loops there |
| `PixelScene.eachRun(length, valueAt, visit)` | groups equal neighbours, so that a row of one colour is one rectangle |
| `PixelScene.paintWater(context, crests, beds, layers)` | body of water in layers `{ ink, depth }`, from a crest to a bed per column |
| `Flipbook` | drawing with a few poses, painted once in `onDrawn: (context, pose)` then flipped by `pose`. Painted again when `look` changes |
| `Glyphs` | turns every pixel of the scene it holds into a letter of `alphabet` |
| `Aurora`, `Silk`, `Bands` | northern lights, folded ribbon and stripes that follow the relief of a `World`, coloured by `inks` |
| `Ribbon` | base of the three above, for a shader of your own that follows the relief |
| `Strip` | row of colours handed to a shader as a `texture` |
| `Abyss` | small black hole and its halo, set by `core`, `reach`, `tilt`, `swirl` and `tint` |
| `BlackHole`, `Accretion` | chunky pixel shaders, set by `centre`, `girth`, `lean`, `heat` and `grain` |
| `Inferno` | sky of embers over a lake of lava, set by the six colours of `blaze`, from pitch to white, `shore`, `hearth`, `heat` and `grain` |
| `Idol` | sculpted horned head, set by `blaze`, `centre`, `girth`, `gaze`, `waking`, `fury`, `roar` and `grain`. `possessed` turns it into a bolt |

`vitals` holds `awake`, `asleep`, `level`, `agitation` and `stormy`, and `hue` when the module shown has a colour of its own.

### Keep it light

The landscape is on screen all day, so a theme should stay under 15 % of one core with the horizontal bar. `tests/cost.py aurora` measures it on an invisible screen, `--vertical` with the vertical bar, and `tests/cost.py` alone measures all the themes of the kit. It tells apart the seconds spent when the theme arrives and the share it uses afterwards. `--panels` also opens each panel, which may use up to 25 % while it is open.

| When | Do |
|---|---|
| something does not move | `PixelScene.still`, with a `cue` that changes only when the drawing does. Add the load to the `cue` when the scene shows it |
| something moves without changing shape | move the item, do not paint it again |
| something alternates between a few shapes | `Flipbook` or `PixelSprite` |
| the whole surface changes at every beat | a shader: `Ribbon`, or a `ShaderEffect` of your own |

The shaders of the kit are in `kit/shaders`. `pixels.glsl` holds the dithering and the noise, `ribbon.glsl` the relief. Run `tools/shaders.py` after a change, it needs the shader tools of Qt 6 (`qt6-shadertools` on Arch).

## Panels

`skin: Skin { ... }` sets the panels laid on the landscape.

| Property | Role |
|---|---|
| `plate`, `edge`, `border`, `radius` | background and outline |
| `ink`, `dim`, `glow`, `alarm`, `rise` | text, secondary text, highlight, alert, gain |
| `sky`, `skyDim`, `skyShade` | text laid straight on the landscape |
| `dusk` | veil of an offline machine |
| `frame` | colours running around the active window |
| `gap`, `padding`, `clearing` | spacing, and height of free sky |
| `words` | new titles for `promethee`, `level`, `apps`, `crypto`, `coins`, `portfolio`, `clock`, `day`, `calendar`, `tasks` and `music` |

For a complete redesign, override a slot and read the data from the `Promethee`, `Clock` and `Music` singletons, or from the services of the shell:

```qml
Override {
    slot: "bar.clock"

    KitLabel {
        text: DateTime.time
    }
}
```

## Bar

![The bar in twelve themes](bars.webp)

The bar belongs to the kit and stands on any edge of the screen. The theme chooses its form, and [`barLook`](settings.md#surfaces) can impose one on every theme:

```qml
bar: BarLayout {
    form: "islands"
    radius: 12
}
```

| Form | Look |
|---|---|
| `strip` | full band along the edge, the default |
| `islands` | three plates, with the scenery in the windows between them |
| `horizon` | no edge: the bar melts into the wallpaper, and the scenery clears around the widgets |
| `capsule` | one compact plate, centred, with the wallpaper on both sides |

`radius` rounds the plates of `islands` and `capsule`, `skin.radius` by default.

![The four forms, worn by the Christmas theme](bar-forms.webp)

Three slots draw the scenery:

| Slot | Shown |
|---|---|
| `bar.world` | in the vertical bar, except in a `capsule`. Pixel embers by default |
| `kit.strand` | in the horizontal bar, except in a `capsule`. The ground of the panorama by default |
| `bar.horizon` | in the horizontal bar of the `horizon` form, in place of `kit.strand` |

`bar.horizon` receives `clusters`, the three groups of widgets as `{ from, to }` in pixels along the bar. `Brink` uses it to open a black hole behind the clock, on the edge of the screen, which a vertical bar is too narrow to hold: `tint` and `blaze` colour it, `middle`, `reach` and `swirl` tell where it stands and how far it has turned.

`Style.vertical` tells the direction of the bar and `Style.dressed` whether it is the one of the kit.

`BarWorld` is the base of `bar.world`. `onSettled` paints the fixed scenery once, `onDrawn` paints what moves. `upper` and `lower` are the two free spaces, in cells. `patrol`, `drop`, `stamp` and `sprinkle` cross, fall, draw and sparkle. `drift` moves faster when the processor works.

`BarMark` is the base of `promethee.mark` and of the emblems of the extensions, a canvas of 22 by 18 cells painted in `onDrawn`. `disc`, `flame` and `stamp` draw, `engrave` carves a symbol. Pauses and alerts are added on their own. Without these slots, the original logos stay.

![The emblems of each theme](marks.png)

## Panels

Everything the shell opens takes the form of the bar, from the sidebars to the lock screen. A theme picks another one with `panels`, and [`panelLook`](settings.md#surfaces) can impose one on every theme:

```qml
panels: PanelLayout {
    form: "capsule"
}
```

| Form | Sidebars | Notifications | Volume | Search |
|---|---|---|---|---|
| `horizon` | the landscape runs behind everything | cards with their scene, top right | card with its scene | field over the landscape |
| `islands` | separate plates under a header card | pills, top centre | pill | field and modes on two plates |
| `capsule` | arcade cabinet, the scenery on a framed screen | cartridges, bottom right, growing upwards | large score and cells | scenery on a small screen beside the field |
| `strip` | flat sheet with a rail of buttons | flat bands against the edge, a bar counts down | flat band that fills up | everything on one line |

`notices.emblem` and `indicators.scene` only show in the `horizon` form.

![The four forms of the panels](panel-forms.webp)

The scenes follow the same choice:

| Form | Dock | Player | Session menu | Keyboard |
|---|---|---|---|---|
| `horizon` | the landscape fades in under the icons | record sleeve over the scenery | the scene of the theme, or a parade | scenery on the side |
| `islands` | one plate per group of icons | a plate for the title, two for the keys | grid of tiles | keys on a plate, tools beside it |
| `capsule` | cabinet with a small screen | console with a screen and cells | game menu beside a screen | cabinet with a marquee |
| `strip` | flat shelf across the edge | one line, the progress underneath | band across the screen | flat shelf across the edge |

| Form | Capture | Floating widgets | Lock screen |
|---|---|---|---|
| `horizon` | marching frame | title over a slice of scenery | clock in the landscape |
| `islands` | thin frame with handles | title and content on two plates | three plates, stacked |
| `capsule` | brackets, the size as a score | cabinet with a marquee | cabinet with the clock on its screen |
| `strip` | two rails across the screen | flat sheet under a bright rail | large clock beside a rail |

`session.stage`, `music.player` and `capture.frame` belong to the form the theme was drawn for. They step aside when `panelLook` imposes another one.

![Session menu, player and keyboard in the four forms](scene-forms.webp)

## Terminal

The landscape and the postcard of the terminal are taken from `kit.backdrop` and the wallpaper, there is nothing to draw. `prompt` shapes the line where commands are typed:

```qml
prompt: TerminalPrompt {
    edge: "flames"
    linked: true
    glyph: "♆"
    trouble: "☠"
    inks: ["#d8401c", "#ffb338"]
}
```

| Property | Role | Default |
|---|---|---|
| `edge` | ends of the segments: `dither`, `pills`, `arrows`, `slants`, `flames`, `pixels` or `blocks`. `brackets` and `plain` have no fill | `dither` |
| `linked` | joins the two lines of the prompt with a thin rail | `false` |
| `glyph` | sign before the command | `❯` |
| `trouble` | same sign after a failure | `✕` |
| `inks` | colours of the folder and of the branch | `skin.frame` |

Choose signs one column wide: an emoji takes two and shifts the line. The colours are lightened or darkened when they would be hard to read.

## Wallpaper

The wallpaper reuses the panorama, with nothing to write.

| Property | Role | Default |
|---|---|---|
| `outlook` | composition to follow: `machines`, `promethee` or `crypto` | `machines` |
| `skyline` | height of the horizon | `0.7` |
| `definition` | number of pixel rows | `480` |
| `focalHeight` | height of the main subject, used to frame the search bar | `165` |

`World.vista` is `true` when the landscape is the wallpaper. `World.concealed` is the height hidden at the top of the landscape: 0 except behind the horizontal bar and the dock, which show only the ground.

## Overview

![Six layouts of the overview](overviews.webp)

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

| Layout | Main settings |
|---|---|
| `Orbit` | `heart` (`Globe`, `Vortex` or a component), `tracers` |
| `Quest` | `land`, `water`, `trail`, `lakes`, `flora`, `landmarks`, `hero`, `heroInks`, `flyer` |
| `Tubes` | `wall`, `shells`, `game` (`pong`, `dvd`, `snake`, `invaders`, `tetris`) |
| `Skyline` | `neon`, `zenith`, `dusk`, `walls`, `cars` |
| `Circuit` | `board`, `copper`, `resin`, `pulses`, `mascot`, `silkscreen` |

For a new layout, start from `Realm`: `berth(place)` places a workspace, `casing` draws around it, `cover` draws in front. Windows, clicks, dragging and search are already handled.

## Start from another theme

Import its folder and change what you want. `Singularity.qml` starts from `Grok` this way:

```qml
import qs.modules.kit.core
import qs.modules.kit.themes.grok

Grok {
    card: "#0b0605"
    accent: "#ff9a4a"
}
```

A theme written as a single file in `~/.config/ii-themes/themes` still works. The kit wraps it in a folder while installing.
