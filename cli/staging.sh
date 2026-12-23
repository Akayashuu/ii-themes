is_illogical_impulse() {
    [[ -f $shell_dir/shell.qml && -f $shell_dir/modules/ii/bar/BarContent.qml && -f $shell_dir/modules/common/Config.qml ]]
}

wait_until_upgrade_settles() {
    for _ in {1..150}; do
        if ! pgrep -x rsync >/dev/null && [[ -z $(find "$shell_dir" -newerct '4 seconds ago' -print -quit) ]]; then
            return
        fi
        sleep 2
    done
    return 1
}

run_installer() {
    local name=$1 installer=$2 target=$3
    if [[ $name == kit ]]; then
        install_kit "$target"
    else
        QS_DIR=$target bash "$installer"
    fi
}

stage_extension() {
    local name=$1 installer=${2:-} attempt=$work_dir/attempt log=$work_dir/installer.log
    if [[ $name != kit && ! -f $installer ]]; then
        notify "%1: installer not found (%2)" "$name" "$installer"
        return
    fi
    rm -rf "${work_dir:?}/attempt"
    cp -a "$staging" "$attempt"
    if ! run_installer "$name" "$installer" "$attempt" >"$log" 2>&1; then
        cat "$log"
        notify "%1: cannot be wired into this version, extension left out." "$name"
        return
    fi
    [[ $name != kit ]] || cat "$log"
    if diff -rq "$attempt" "$staging" >/dev/null; then
        text "%1: already up to date" "$name"
        return
    fi
    if ! compiles "$attempt" || kit_module_fails; then
        notify "%1: does not work with this version, extension left out." "$name"
        return
    fi
    drop_broken_packages "$attempt"
    restore_broken_windows "$attempt"
    rm -rf "${work_dir:?}/staging"
    mv "$attempt" "$staging"
    text "%1: ready" "$name"
}

stage_extensions() {
    local name installer
    stage_extension kit
    [[ ! -d $staging/$kit ]] || drop_former_extensions
    [[ -f $settings_dir/extensions ]] || return 0
    while read -r name installer <&3; do
        [[ -z $name ]] || stage_extension "$name" "${installer/#\~/$HOME}"
    done 3<"$settings_dir/extensions"
}
