#!/usr/bin/env bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

info() { printf '\033[1;34m::\033[0m %s\n' "$1"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$1" >&2; }

cd "$(dirname "$0")"

if [ -f Cargo.toml ]; then
  command -v cargo >/dev/null || { warn "cargo is required"; exit 1; }
  info "building in release mode"
  cargo build --release --locked
  binary=target/release/cryptobar
else
  binary=cryptobar
fi

info "installing the binary into $PREFIX/bin"
install -Dm755 "$binary" "$PREFIX/bin/cryptobar"

info "writing the default configuration when missing"
"$PREFIX/bin/cryptobar" config init 2>/dev/null || info "configuration already present, kept"

info "dropping the integration samples"
install -Dm644 waybar/crypto.jsonc "$CONFIG_HOME/waybar/cryptobar.jsonc"
install -Dm644 waybar/style.css "$CONFIG_HOME/waybar/cryptobar.css"
install -Dm644 hypr/cryptobar.conf "$CONFIG_HOME/hypr/cryptobar.conf"
install -Dm644 hypr/cryptobar.lua "$CONFIG_HOME/hypr/cryptobar.lua"

cat <<'MSG'

Installation complete. What is left to wire up, depending on your setup:

  1. Quickshell (illogical-impulse), through ii-themes:
       the crypto extension comes with it and shows up after `ii-themes apply`

  2. Waybar: in ~/.config/waybar/config.jsonc, copy the "custom/crypto"
     block from ~/.config/waybar/cryptobar.jsonc and add "custom/crypto" to
     modules-right (or left/center).
     Then in ~/.config/waybar/style.css:
       @import "cryptobar.css";

  3. Hyprland, so the window opens floating and centred instead of tiled.
     Check your provider with `hyprctl systeminfo | grep configProvider`, then:
     Lua provider (hyprland.lua reads ~/.config/hypr/cryptobar.lua), add:
       require("cryptobar")
     Legacy provider (hyprland.conf reads ~/.config/hypr/cryptobar.conf), add:
       source = ~/.config/hypr/cryptobar.conf

Make sure ~/.local/bin is in your PATH, then:
  cryptobar bar

To watch a wallet, add a PUBLIC ADDRESS from the window (cryptobar popup,
"Watched addresses" section). cryptobar never accepts a private key nor a
recovery phrase.
MSG
