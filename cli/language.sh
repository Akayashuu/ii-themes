declare -A translations=()

shell_language() {
    local chosen
    chosen=$(jq -r '.language.ui // "auto"' "$config_home/illogical-impulse/config.json" 2>/dev/null) || chosen=auto
    [[ -n $chosen && $chosen != auto ]] || chosen=${LC_ALL:-${LC_MESSAGES:-${LANG:-en_US}}}
    echo "${chosen%%.*}"
}

load_translations() {
    local language folder catalogue key value
    command -v jq >/dev/null || return 0
    language=$(shell_language)
    for folder in "$source_dir/kit/translations" "$settings_dir/translations"; do
        for catalogue in "$folder/${language%%_*}.json" "$folder/$language.json"; do
            [[ -f $catalogue ]] || continue
            while IFS=$'\t' read -r key value; do
                translations[$key]=$value
            done < <(jq -r 'to_entries[] | select(.value | type == "string" and . != "") | [.key, .value] | @tsv' "$catalogue")
        done
    done
}

text() {
    local sentence=${translations[$1]:-$1} place
    shift
    for ((place = $#; place > 0; place--)); do
        sentence=${sentence//"%$place"/"${!place}"}
    done
    printf '%s\n' "$sentence"
}

notify() {
    local sentence
    sentence=$(text "$@")
    echo "$sentence"
    notify-send -a ii-themes "$(text "illogical-impulse extensions")" "$sentence" 2>/dev/null || true
}
