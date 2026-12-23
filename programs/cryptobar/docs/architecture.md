# Architecture

One crate, `crates/cryptobar`, of the CLI kind: a library that holds the logic
and a binary that parses the arguments, calls one command and turns a failure
into one line on stderr and one exit code.

## Layers

From the outside in. `model` depends on nothing, and nothing depends on
`commands` or `ui`.

| Layer | Modules | Role |
|---|---|---|
| Entry | `main`, `cli`, `exit`, `report` | arguments, exit codes of `sysexits.h`, one line per failure |
| Surfaces | `commands`, `ui::popup` | one module per subcommand, and the GTK4 window behind the `popup` feature |
| Context | `app` | wires the configuration, the paths, the price source and the state together |
| Rendering | `render` | data to text: Waybar JSON, braille chart, sparkline, formats. No I/O |
| Rules | `alerts`, `portfolio` | which alerts fire, what the balances are worth |
| Access | `source`, `onchain`, `http` | CoinGecko, the three chains, the disk cache in front of them |
| Storage | `config`, `config_edit`, `state`, `files`, `paths` | reading, editing in place, atomic writes |
| Domain | `model`, `numeric`, `clock` | validated ids, currencies, ranges, quotes |

## Rules

- A value is checked once, when it is parsed, and its type carries the result: a
  `CoinId` that exists is safe in a URL and in a path.
- One `thiserror` enum per layer. No `unwrap`, no `panic`, no swallowed failure:
  the lints of `Cargo.toml` refuse them.
- The network sits behind the `PriceSource` trait. Tests never reach it.
- GTK stays on its thread. The window sends the slow work to a worker thread and
  receives a `Msg`.
- The bar never waits for the network when the cache can answer.

## Contracts

| Contract | Read by |
|---|---|
| JSON line of `cryptobar bar` | Waybar, the ii-themes extension, Ags, Eww |
| `config.toml` | the user and the window, which edits it in place |
| Exit codes, documented in `main.rs` | scripts |

A field can be added to the JSON line. Removing or renaming one is a breaking
change.

## The ii-themes extension

`extensions/crypto`, at the root of the repository, holds QML and a manifest, and no logic about prices: it runs
`cryptobar bar --watch --markup none` and draws what it reads. Its contract is
described in [the documentation of the extensions](../../../docs/extensions.md),
and the lint of ii-themes checks both sides together.
