watched_packages=$units_dir/ii-themes.path.d/packages.conf

watch_list() {
    mkdir -p "$settings_dir"/{themes,modules}
    echo "[Path]"
    {
        find "$settings_dir/themes" "$settings_dir/modules" -mindepth 1 -type d
        added_extensions | xargs -r -d '\n' -I '{}' find '{}' -type d
    } | sort | sed 's/^/PathChanged=/'
}

watch_packages() {
    local wanted
    [[ -f $units_dir/ii-themes.path ]] || return 0
    wanted=$(watch_list)
    [[ $wanted != "$(cat "$watched_packages" 2>/dev/null || echo "[Path]")" ]] || return 0
    mkdir -p "$(dirname "$watched_packages")"
    printf '%s\n' "$wanted" >"$watched_packages"
    systemctl --user daemon-reload
    systemctl --user restart ii-themes.path
}

install_units() {
    local unit
    mkdir -p "$units_dir"
    for unit in "${units[@]}"; do
        sed "s|@SOURCE@|$source_dir|" "$source_dir/systemd/$unit" >"$units_dir/$unit"
    done
    systemctl --user daemon-reload
    systemctl --user enable --now ii-themes.path
    systemctl --user enable ii-themes.service
    watch_packages
}

remove_units() {
    local unit
    systemctl --user disable --now "${units[@]}" || true
    for unit in "${units[@]}" ii-themes.path.d/packages.conf; do
        rm -f "${units_dir:?}/${unit:?}"
    done
    systemctl --user daemon-reload
}

install() {
    mkdir -p "$settings_dir"/{themes,modules,translations}
    [[ -f $config_file ]] || cp "$source_dir/config.example.json" "$config_file"
    [[ -f $extensions_list ]] || touch "$extensions_list"
    apply
    install_units
}

uninstall() {
    remove_units
    is_ours "$shell_dir/$kit/bar/BarModules.qml" || return 0
    take_the_lock
    open_staging
    restore_upstream "$staging"
    publish
    python3 -B "$source_dir/kit/applications/paint.py" restore
}
