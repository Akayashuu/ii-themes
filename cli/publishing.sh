log_length() {
    qs -c ii log 2>/dev/null | wc -l || true
}

live_shell_says() {
    local message=$1 since=$2 patience=$3 deadline
    deadline=$((SECONDS + patience))
    while ((SECONDS <= deadline)); do
        ! qs -c ii log 2>/dev/null | tail -n "+$((since + 1))" | grep -c "$message" >/dev/null || return 0
        sleep 0.5
    done
    return 1
}

live_shell_reloads() {
    local since=$1
    live_shell_says 'Reloading configuration' "$since" 4 &&
        live_shell_says 'Configuration Loaded\|Failed to load configuration' "$since" 15 &&
        live_shell_says 'Configuration Loaded' "$since" 0
}

ask_live_shell() {
    qs -c ii ipc show 2>/dev/null | grep -x "target iiThemes" >/dev/null && qs -c ii ipc call iiThemes "$1" >/dev/null 2>&1
}

reload_live_shell() {
    local since=$1
    qs -c ii log >/dev/null 2>&1 || return 0
    ! live_shell_reloads "$since" || return 0
    since=$(log_length)
    ! ask_live_shell reload || ! live_shell_reloads "$since" || return 0
    if ask_live_shell restart; then
        text "The shell restarts to show them"
    else
        notify "Extensions installed, restart the shell to see them (Ctrl+Super+R)."
    fi
}

open_staging() {
    work_dir=$(mktemp -d -p "$state_dir" work.XXXXXX)
    trap 'rm -rf "${work_dir:?}"' EXIT
    staging=$work_dir/staging
    cp -a "$shell_dir" "$staging"
    python3 -B "$source_dir/tools/publish.py" list "$staging" >"$work_dir/known"
}

publish() {
    local since count
    since=$(log_length)
    count=$(python3 -B "$source_dir/tools/publish.py" publish "$staging" "$shell_dir" "$work_dir/known")
    if ((count == 0)); then
        text "Nothing to change"
        return
    fi
    text "%1 files installed" "$count"
    reload_live_shell "$since"
}

take_the_lock() {
    mkdir -p "$state_dir"
    exec 9>"$state_dir/lock"
    flock 9
}

apply() {
    is_illogical_impulse || { text "illogical-impulse was not found in %1" "$shell_dir"; return; }
    [[ -n ${WAYLAND_DISPLAY:-} ]] || { text "No Wayland session, nothing is changed"; return; }
    take_the_lock
    mkdir -p "$shell_settings_dir"
    wait_until_upgrade_settles || { notify "An upgrade is still running, run \"ii-themes apply\" afterwards."; return; }
    open_staging
    if ! compiles "$staging"; then
        notify "The shell already fails to compile without these changes, nothing is changed."
        return
    fi
    stage_extensions
    publish
    watch_packages
}
