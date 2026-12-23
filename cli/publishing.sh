changed_files() {
    local from=$1 to=$2
    rsync -rlcni --exclude='*.bak-*' --out-format='%i %n' "$from/" "$to/" |
        awk '/^[>c][fL]/ { rank = ($1 ~ /\+\+\+/) ? 0 : 1; sub(/^[^ ]+ +/, ""); print rank "\t" $0 }' |
        sort -n | cut -f2-
}

log_length() {
    qs -c ii log 2>/dev/null | wc -l || true
}

live_loads_since() {
    qs -c ii log 2>/dev/null | tail -n "+$(($1 + 1))" | grep -c 'Configuration Loaded' || true
}

remove_former_files() {
    local file
    for file in "${former_files[@]}"; do
        [[ -e $staging/$file ]] || rm -rf "${shell_dir:?}/${file:?}"
    done
    if [[ -d $staging/$kit ]]; then
        rsync -a --delete "$staging/$kit/" "$shell_dir/$kit/"
    else
        rm -rf "${shell_dir:?}/${kit:?}"
    fi
}

copy_changes() {
    local files file
    files=$(changed_files "$staging" "$shell_dir")
    while IFS= read -r file; do
        [[ -n $file ]] || continue
        mkdir -p "$(dirname "$shell_dir/$file")"
        cp -P "$staging/$file" "$shell_dir/$file"
    done <<<"$files"
    remove_former_files
    text "%1 files installed" "$(grep -c . <<<"$files" || true)"
}

reload_live_shell() {
    local lines=$1
    qs -c ii log >/dev/null 2>&1 || return 0
    sleep 3
    touch "$shell_dir/shell.qml"
    sleep 4
    if (($(live_loads_since "$lines") == 0)); then
        notify "Extensions installed, restart the shell to see them (Ctrl+Super+R)."
    fi
}

publish() {
    local lines
    if diff -rq "$staging" "$shell_dir" >/dev/null; then
        text "Nothing to change"
        return
    fi
    lines=$(log_length)
    copy_changes
    reload_live_shell "$lines"
}

apply() {
    is_illogical_impulse || { text "illogical-impulse was not found in %1" "$shell_dir"; return; }
    [[ -n ${WAYLAND_DISPLAY:-} ]] || { text "No Wayland session, nothing is changed"; return; }
    mkdir -p "$state_dir"
    exec 9>"$state_dir/lock"
    flock 9
    wait_until_upgrade_settles || { notify "An upgrade is still running, run \"ii-machines apply\" afterwards."; return; }
    work_dir=$(mktemp -d -p "$state_dir" work.XXXXXX)
    trap 'rm -rf "${work_dir:?}"' EXIT
    staging=$work_dir/staging
    cp -a "$shell_dir" "$staging"
    if ! compiles "$staging"; then
        notify "The shell already fails to compile without these changes, nothing is changed."
        return
    fi
    stage_extensions
    publish
    watch_packages
}
