# Modules

A module is a folder of `kit/` with a `module.json`. The bar, the lock screen, the clock and the settings are modules, and so is every [extension](extensions.md) once it is installed: same manifest, same rules. That page describes the manifest, the slots and the data. This one covers what the kit itself uses to host them.

## Open an outlet

Declare the place in the manifest of the module that hosts it:

```json
"outlets": {
  "sidebar.right": {
    "title": "Right panel",
    "purpose": "tab of the board at the bottom of the right sidebar",
    "receives": []
  }
}
```

| Key | Value |
|---|---|
| `title` | name of its switch in the Settings window. Without it, the place cannot be turned off |
| `purpose` | what goes there, for the [table of the outlets](extensions.md#outlets) |
| `receives` | properties given to the content |

Then show what plugs into it. `Outlet` stacks everything in a column:

```qml
Outlet {
    name: "overview"
    given: ({ query: root.query })
}
```

For another arrangement, `Plugs.into("clock")` lists the modules to show, in order, and `Plug` loads one of them:

| Property of `Plug` | Role |
|---|---|
| `module`, `outlet` | what to load, and for which place |
| `given` | properties of the content, kept up to date |
| `filled` | `true` once the content is there and takes some height: hide the frame otherwise |

A plug that fails to load leaves its place empty and writes the reason in the journal.

## Replace a piece of the shell

A file in `overlay` takes the place of the file of the shell at the same path. The original stays next to it as `Upstream<File>` and serves as the standard look. [`overlay/modules/ii/bar/ClockWidget.qml`](../overlay/modules/ii/bar/ClockWidget.qml) shows the principle: a `Slot`, with the original in `fallback`.

To let the user choose between the theme and the original, declare a surface in the manifest and wrap both in `Surface`:

```json
"surfaces": { "session": { "title": "Session menu" } }
```

```qml
Surface {
    surface: "session"
    themed: Component {
        SessionDoor {}
    }
    original: Component {
        UpstreamSessionScreen {}
    }
}
```

The switch then appears in the Settings window and in `surfaces` of the [settings](settings.md). If the themed version fails to load, the original takes over. `Surfaces.themed("session")` gives the same answer anywhere else.

`Summons` gives a window the commands and global shortcuts the shell expects: `name` is the target of `qs ipc`, `opened` its state, and `called` asks for a new one.

An overlay must import something from `qs.modules.kit`. This is how the kit recognises its own files after an update.
