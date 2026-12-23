# Changelog

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
semantic versioning.

## [Unreleased]

## [0.4.0] - 2026-12-23

### Changed

- cryptobar lives in the [ii-themes](https://github.com/Akayashuu/ii-themes)
  repository, under `programs/cryptobar`. The crypto extension comes with
  ii-themes: `ii-themes extension add` is no longer needed.
- The focused field of the window is outlined in the text colour of the GTK
  theme instead of a fixed blue.

## [0.3.1] - 2026-12-23

### Fixed

- `install.sh` works from the release archive: it installs the binary that comes
  with it instead of looking for the sources.

## [0.3.0] - 2026-12-23

### Added

- Extension for [ii-themes](https://github.com/Akayashuu/ii-themes)
  (`ii-themes/crypto`): bar, right panel, search, lock screen and settings,
  drawn by each of 26 themes.
  `ii-themes extension add https://github.com/Akayashuu/cryptobar`.

### Removed

- **Breaking**: the `quickshell/` folder and its installer, which patched the
  files of the shell. The ii-themes extension replaces them.

### Security

- Dependencies updated, among them four with a published advisory:
  RUSTSEC-2026-0486, RUSTSEC-2026-0649, RUSTSEC-2026-0650 and
  RUSTSEC-2026-0659.
- The README claimed that watched addresses never leave the machine. They are
  sent to the public endpoint of their chain, and the documentation now says so.

### Fixed

- `cryptobar refresh` keeps the last wallet balances instead of erasing them.
- The `Retry-After` header of CoinGecko is honoured.
- `coins`, `wallets` or `alerts` written as inline tables are no longer
  overwritten by the settings of the window.
- `cryptobar portfolio` aligns its total with the rows.
- Window: switching the currency no longer shows the prices of the previous one,
  an unreadable number in an alert is reported instead of ignored, and a
  disabled wallet says so. Percentages and drawn logos keep their size in the
  list.
- The window opens from the disk cache without waiting for the network; the
  prices are refreshed once it is on screen.
- A failed refresh no longer empties the window: the prices on screen stay,
  flagged as stale. Before the first answer the window says it is loading
  instead of blaming the network.
- Hyprland rules for the Lua config provider (`hypr/cryptobar.lua`): with
  `hyprland.lua`, `cryptobar.conf` is never read and the window opened tiled.
- `cryptobar bar` with an empty cache and no network prints one
  `cryptobar: ...` line on stderr with the reason, then renders the module
  with the tooltip `stale data: network unavailable`, instead of failing
  without a word.
- `cryptobar bar --watch` says when alerts are paused: while the state file
  cannot be read, the alerts are not checked, and the watch says so once next
  to the state warning.

### Changed

- Rust 1.100 is the minimum version to build from source.
- A second `cryptobar popup` closes the window when it has the focus, and
  brings it to the front otherwise.
- The popup status line grades its messages by severity: a repaired corrupt
  state file is info, a state file that cannot be read or written is a warning
  in amber, and other failures stay red.

## [0.2.1] - 2026-08-22

### Changed

- The window is navigated through tabs (Prices, Portfolio, Alerts, Settings)
  instead of a single column where the portfolio and the settings fell below
  the fold, with nothing to say they had to be scrolled to.

### Fixed

- The window stylesheet is loaded above `~/.config/gtk-4.0/gtk.css`: a desktop
  theme that repaints every button no longer decides how the tabs look.

## [0.2.0] - 2026-08-22

### Added

- Read-only portfolio watched by **public address**: balances read from
  mempool.space (Bitcoin), `ethereum-rpc.publicnode.com` (Ethereum) and
  `api.mainnet-beta.solana.com` (Solana), with no API key. A private key or a
  recovery phrase is rejected before anything is written to disk.
- `cryptobar portfolio` command: valuation, shares and 24 h gain in the
  terminal.
- Price alerts (`[[alerts]]`) on an upper threshold, a lower threshold and the
  24 h change amplitude, re-arming when the price comes back under the
  threshold, with a desktop notification from `cryptobar bar --watch`.
- `cryptobar select <N>` command, to display a given cryptocurrency.
- Complete GTK4 window: cryptocurrency search with logos, curve over five
  ranges, PNG and CSV export, list of the watched cryptocurrencies, portfolio,
  alerts and grouped settings: the whole configuration is editable from the
  window, preserving the comments and the ordering of the TOML file.
- Official cryptocurrency logos, cached on disk, in the window as well as in
  the Quickshell widgets.
- Quickshell integration for dots-hyprland (`quickshell/`): singleton service
  shared by every screen, horizontal widget, vertical widget, tooltip,
  idempotent installer.
- `cryptobar bar --markup none`: output without Pango markup, for the bars that
  display plain text.
- Extended JSON line: `symbol`, `price`, `percent`, `sparkline`, `trend`,
  `stale`, `icon`, `glyph`, `color`, `foreground`, `coins` (every watched
  cryptocurrency with its series normalised within `[0, 1]`), `alerts` and
  `portfolio`.

### Changed

- The Quickshell widgets draw the curve on a canvas and show a native panel
  instead of a monospace text block. The vertical bar is reduced to the logo,
  the price and the change.

## [0.1.0] - 2026-08-21

First release.

### Added

- Waybar module: Unicode sparkline, scroll to cycle, detailed tooltip with the
  1 h / 24 h / 7 d changes, CSS classes following the trend.
- Braille chart in the terminal, sized to its actual dimensions, with a
  labelled ordinate axis.
- GTK4 window with a vector curve, behind an optional feature enabled by
  default.
- CoinGecko id search (`cryptobar coins <term>`).
- Configuration management (`init`, `path`, `check`) with strict validation and
  explicit messages.
- Disk cache with a TTL, atomic writes, advisory lock and exponential backoff;
  degrades to stale data rather than to an empty module.
- Instant Waybar refresh through `SIGRTMIN+n`.
