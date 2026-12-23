user_themes=$settings_dir/themes

theme_names() {
    local file name
    for file in "$source_dir"/kit/themes/*/theme.json "$user_themes"/*/theme.json "$user_themes"/[A-Z]*.qml; do
        [[ -f $file ]] || continue
        name=${file%/theme.json}
        name=${name##*/}
        name=${name%.qml}
        echo "${name,}"
    done | sort -u
}

is_theme() {
    [[ " $(theme_names | paste -sd ' ') " == *" $1 "* ]]
}

reject_unknown_theme() {
    text "Unknown theme: %1 (%2)" "$1" "$(theme_names | paste -sd ' ')" >&2
    return 2
}

change_config() {
    local updated
    updated=$(jq "$@") || return 1
    printf '%s\n' "$updated" >"$config_file"
}

describe_draw() {
    local drawn
    drawn=$(jq -r '.random.themes // [] | join(", ")' "$config_file")
    [[ -n $drawn ]] || drawn=$(text "every animated theme")
    case $(jq -r '.random.every // "popup"' "$config_file") in
        hour) text "  draw: %1, one per hour" "$drawn" ;;
        day) text "  draw: %1, one per day" "$drawn" ;;
        *) text "  draw: %1, one per opening" "$drawn" ;;
    esac
}

choose_draw() {
    local word every='' reset=false drawn=()
    for word in "$@"; do
        case $word in
            popup | hour | day) every=$word ;;
            all) reset=true ;;
            *)
                is_theme "$word" || { reject_unknown_theme "$word"; return; }
                drawn+=("$word")
                ;;
        esac
    done
    change_config --arg every "$every" --argjson reset "$reset" '
        .theme = "random"
        | .random = ((.random // {}) + { themes: (.random.themes // []), every: (.random.every // "popup") })
        | if $every != "" then .random.every = $every else . end
        | if $reset or ($ARGS.positional | length) > 0 then .random.themes = $ARGS.positional else . end
    ' "$config_file" --args "${drawn[@]}"
    describe_draw
}

list_themes() {
    local current=$1 name
    while IFS= read -r name; do
        [[ $name == "$current" ]] && echo "* $name" || echo "  $name"
    done < <(theme_names; echo random)
    [[ $current != random ]] || describe_draw
}

theme_after() {
    { theme_names; echo random; } | awk -v current="$1" '
        NR == 1 { first = $0 }
        NR > 1 && previous == current { following = $0 }
        { previous = $0 }
        END { print following == "" ? first : following }'
}

choose_theme() {
    local wanted=${1:-} current
    current=$(jq -r '.theme // "promethee"' "$config_file")
    [[ $wanted != next ]] || wanted=$(theme_after "$current")
    case $wanted in
        '') list_themes "$current" ;;
        random) choose_draw "${@:2}" ;;
        *)
            is_theme "$wanted" || { reject_unknown_theme "$wanted"; return; }
            change_config --arg theme "$wanted" '.theme = $theme' "$config_file"
            text "Theme: %1" "$wanted"
            ;;
    esac
}

new_theme() {
    local name=${1:-} folder
    if [[ ! $name =~ ^[a-zA-Z][a-zA-Z0-9_]*$ || ${name,} == random ]]; then
        text "Give a name made of letters and digits: %1" "ii-machines new aurora" >&2
        return 2
    fi
    folder=$user_themes/${name,}
    if is_theme "${name,}"; then
        text "The %1 theme already exists" "${name,}" >&2
        return 2
    fi
    mkdir -p "$folder"
    cp "$source_dir/templates/theme/Theme.qml" "$folder/${name^}.qml"
    jq --arg title "${name^}" '.title = $title' "$source_dir/templates/theme/theme.json" >"$folder/theme.json"
    echo "$folder"
}
