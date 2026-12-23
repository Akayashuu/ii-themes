promethee_logo=$HOME/.local/share/icons/hicolor/512x512/apps/promethee.png
promethee_fonts=${PROMETHEE_SOURCE:-$HOME/dev/promethee-linux}/dist/app/.vite/renderer

is_ours() {
    grep -qE 'qs\.modules\.kit|MachinesPanel' "$1" 2>/dev/null
}

overlays() {
    (cd "$source_dir/overlay" && find . -name '*.qml' -printf '%P\n')
}

upstream_copy() {
    echo "$(dirname "$1")/Upstream$(basename "$1")"
}

restore_retired_windows() {
    local target=$1 file copy
    [[ -d $upstream_dir ]] || return 0
    while IFS= read -r file; do
        [[ ! -f $source_dir/overlay/$file ]] || continue
        ! is_ours "$target/$file" || cp "$upstream_dir/$file" "$target/$file"
        copy=$(upstream_copy "$file")
        rm -f "${target:?}/${copy:?}"
    done < <(cd "$upstream_dir" && find . -name '*.qml' -printf '%P\n')
}

restore_upstream() {
    local target=$1 file copy
    adopt_former_popup
    python3 "$source_dir/tools/wire.py" remove "$target" || return 1
    restore_retired_windows "$target"
    while IFS= read -r file; do
        if is_ours "$target/$file"; then
            cp "$upstream_dir/$file" "$target/$file"
        else
            mkdir -p "$(dirname "$upstream_dir/$file")"
            cp "$target/$file" "$upstream_dir/$file"
        fi
        copy=$(upstream_copy "$file")
        rm -f "${target:?}/${copy:?}"
    done < <(overlays)
    for file in "$kit" "${former_files[@]}"; do
        rm -rf "${target:?}/${file:?}"
    done
}

install_overlays() {
    local target=$1 file
    while IFS= read -r file; do
        cp "$target/$file" "$target/$(upstream_copy "$file")" || return 1
        cp "$source_dir/overlay/$file" "$target/$file" || return 1
    done < <(overlays)
}

install_packages() {
    local target=$1 name reason rejected extensions=()
    cp -r "$source_dir/kit" "$target/$kit" || return 1
    mapfile -t extensions < <(usable_shipped_extensions; added_extensions)
    rejected=$(python3 "$source_dir/tools/packages.py" gather "$target/$kit" "$settings_dir" "${extensions[@]}") || return 1
    while IFS=$'\t' read -r name reason; do
        [[ -z $name ]] || notify "%1 is ignored: %2." "$name" "$(text "$reason")"
    done <<<"$rejected"
}

install_assets() {
    local assets=$1/assets font
    if [[ ! -f $assets/promethee-mark.png && -f $promethee_logo ]]; then
        python3 "$source_dir/tools/mark.py" "$promethee_logo" "$assets/promethee-mark.png" || text "The Promethee logo could not be converted, an icon replaces it"
    fi
    font=$(find "$promethee_fonts" -name 'DMSans-*.ttf' ! -name '*Italic*' -print -quit 2>/dev/null) || true
    if [[ ! -f $assets/fonts/DMSans.ttf && -n $font ]]; then
        install -Dm644 "$font" "$assets/fonts/DMSans.ttf"
    fi
}

install_kit() {
    local target=$1
    restore_upstream "$target" &&
        install_packages "$target" &&
        python3 "$source_dir/tools/wire.py" add "$target" &&
        install_overlays "$target" &&
        install_assets "$target"
}
