require_programs() {
    local program missing=()
    for program in "${required_programs[@]}"; do
        command -v "$program" >/dev/null || missing+=("$program")
    done
    ((${#missing[@]} == 0)) && return
    text "Install these programs first: %1" "${missing[*]}" >&2
    exit 1
}

expose_to_scanner() {
    local candidate=$1 name
    for name in shell settings welcome; do
        [[ ! -f $candidate/$name.qml ]] || mv "$candidate/$name.qml" "$candidate/Candidate${name^}.qml"
    done
}

compiles() {
    local candidate=$work_dir/candidate log=$work_dir/check.log checker verdict=1
    rm -rf "${work_dir:?}/candidate"
    cp -a "$1" "$candidate"
    expose_to_scanner "$candidate"
    cp "$source_dir/tools/check.qml" "$candidate/shell.qml"
    : >"$log"
    timeout 30 qs -p "$candidate" --no-color >"$log" 2>&1 &
    checker=$!
    while kill -0 "$checker" 2>/dev/null && ! grep -qE 'candidate-(compiles|fails)|Failed to load configuration' "$log"; do
        sleep 0.1
    done
    kill "$checker" 2>/dev/null || true
    wait "$checker" 2>/dev/null || true
    if grep -q 'candidate-compiles' "$log"; then
        verdict=0
    else
        grep -A 12 -E 'candidate-fails|Failed to load configuration' "$log" || true
    fi
    return "$verdict"
}

failures() {
    grep -oP "$1-\K[\w/.]+(?=-fails)" "$work_dir/check.log" | sort -u
}

explain_failure() {
    grep -A 4 "$1-fails" "$work_dir/check.log"
}

kit_module_fails() {
    local name
    for name in $(failures module); do
        if [[ -d $source_dir/kit/$name ]]; then
            explain_failure "module-$name"
            return 0
        fi
    done
    return 1
}

drop_broken_packages() {
    local target=$1 kind name dropped=()
    for kind in theme module dress; do
        for name in $(failures "$kind"); do
            explain_failure "$kind-$name"
            [[ $kind == theme ]] && dropped+=("themes/$name") || dropped+=("$name")
            notify "%1 does not compile, it is left out." "$name"
        done
    done
    ((${#dropped[@]} == 0)) || python3 "$source_dir/tools/packages.py" drop "$target/$kit" "${dropped[@]}"
}

restore_broken_windows() {
    local target=$1 name original
    for name in $(failures window); do
        explain_failure "window-$name"
        original=$target/$(upstream_copy "$name.qml")
        [[ -f $original ]] || continue
        mv "$original" "$target/$name.qml"
        notify "The %1 window does not work with this version, the one from ii is kept." "$name"
    done
}
