# Contributing

Themes, extensions, translations, fixes and bug reports are all welcome, in English or in French.

## Where to start

| You want to | Read |
|---|---|
| report a bug or suggest something | [open an issue](https://github.com/Akayashuu/ii-themes/issues/new/choose) |
| report a security problem | [SECURITY.md](SECURITY.md), not a public issue |
| draw a theme | [Themes](docs/themes.md) |
| show another application in the shell | [Extensions](docs/extensions.md). An extension lives in its own repository, yours or the one of the application |
| add or correct a language | [Translations](docs/translations.md) |
| change the kit itself | [Architecture](docs/architecture.md) |

For a large change to the kit, open an issue first, so that nobody draws or writes the same thing twice.

## Work on a copy

```sh
git clone https://github.com/<you>/ii-themes
cd ii-themes
./ii-themes apply
```

`apply` compiles the kit in a copy of your shell, then publishes it only if it works. `./ii-themes uninstall` puts every original file back.

## Check your change

```sh
tools/lint.py
tests/run quick
tests/run
```

The complete run starts a real shell on an invisible screen and needs `sway`. It never touches your session. The [checks](docs/architecture.md#checks) also run in a bare Arch Linux image, which is what every pull request goes through.

A change under `programs/cryptobar` has its own check: `programs/cryptobar/scripts/check.sh`.

## Rules

- The code has no comments. A clear name or a small function says it instead.
- Text shown to the user goes through `Lang.tr`, and comes with its French translation.
- Prose uses commas, colons and full stops, never a dash as punctuation.
- After a change to a `module.json`, run `tools/reference.py` to rewrite the tables of the documentation.
- A theme must stay light. `tests/cost.py` measures it.

The lint checks the first three and tells when the tables are outdated.

## Themes and artwork

Draw the theme yourself, in code. Do not add a logo file, a picture, a font or a sound taken from a product, a game or a film: a tribute is redrawn, never copied. Say in the pull request what inspired it.

A theme of the kit comes with its `preview.png` and its clip for the README, both described in [Themes](docs/themes.md#write-a-theme).

## Pull requests

Keep one subject per pull request, and start its title and its commits with a verb: `Give the dock of tux its ice floe`. For anything visible, attach a capture, and check that it shows nothing private.

Contributions are published under the licence of the part they change: [GPL-3.0](LICENSE) for the kit, [MIT](programs/cryptobar/LICENSE) for `programs/cryptobar`.

Everyone taking part follows the [code of conduct](CODE_OF_CONDUCT.md).
