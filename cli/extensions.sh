extensions_list=$settings_dir/extensions
checkouts_dir=${XDG_DATA_HOME:-$HOME/.local/share}/ii-themes/extensions
extension_home=ii-themes
programs_dir=$source_dir/programs

is_remote() {
    [[ $1 =~ ^(https|ssh)://|^git@ ]]
}

is_installer() {
    [[ $1 == *.sh ]]
}

registered_extensions() {
    [[ -f $extensions_list ]] || return 0
    awk 'NF > 1 { name = $1; sub(/^[ \t]*[^ \t]+[ \t]+/, ""); print name "\t" $0 }' "$extensions_list"
}

source_of() {
    registered_extensions | awk -F '\t' -v name="$1" '$1 == name { print $2; exit }'
}

checkout_of() {
    local address=${1%/} owner
    address=${address%.git}
    owner=${address%/*}
    echo "$checkouts_dir/${owner##*[:/]}-${address##*/}"
}

root_of() {
    is_remote "$1" && checkout_of "$1" || echo "${1/#\~/$HOME}"
}

package_of() {
    local name=$1 root
    root=$(root_of "$2")
    if [[ -f $root/$extension_home/$name/module.json ]]; then
        echo "$root/$extension_home/$name"
    elif [[ -f $root/module.json && ${root##*/} == "$name" ]]; then
        echo "$root"
    fi
}

packages_in() {
    local root=$1 manifest
    for manifest in "$root"/module.json "$root/$extension_home"/*/module.json; do
        [[ -f $manifest ]] || continue
        basename "$(dirname "$manifest")"
    done
}

shipped_extensions() {
    dirname -- "$source_dir"/extensions/*/module.json
}

usable_shipped_extensions() {
    local package
    while IFS= read -r package; do
        [[ -n $(missing_commands "$package") ]] || echo "$package"
    done < <(shipped_extensions)
}

is_shipped() {
    [[ -n $1 && -f $source_dir/extensions/$1/module.json ]]
}

added_extensions() {
    local name origin package
    while IFS=$'\t' read -r name origin; do
        is_installer "$origin" && continue
        package=$(package_of "$name" "$origin")
        [[ -z $package ]] || echo "$package"
    done < <(registered_extensions)
}

report_lost_extensions() {
    local name origin
    while IFS=$'\t' read -r name origin; do
        is_installer "$origin" && continue
        [[ -n $(package_of "$name" "$origin") ]] || notify "%1: extension not found (%2)" "$name" "$origin"
    done < <(registered_extensions)
}

plugs_of() {
    jq -r '((if .widget then { bar: .widget } else {} end) + (.plugs // {})) | keys_unsorted | join(", ")' "$1/module.json"
}

chosen_binary() {
    jq -r --arg name "$1" '.modules[$name].binary // empty' "$config_file" 2>/dev/null || true
}

required_commands() {
    jq -r --arg binary "$(chosen_binary "${1##*/}")" \
        '.requires // [] | if $binary != "" and . != [] then .[0] = $binary else . end | .[]' "$1/module.json"
}

missing_commands() {
    local command
    while IFS= read -r command; do
        PATH=$HOME/.local/bin:$HOME/.cargo/bin:$PATH command -v -- "$command" >/dev/null || echo "$command"
    done < <(required_commands "$1")
}

report_missing_commands() {
    local name=$1 command
    while IFS= read -r command; do
        text "%1 needs the %2 command, which is not installed" "$name" "$command"
        [[ ! -x $programs_dir/$command/install.sh ]] || text "To install it: %1" "$programs_dir/$command/install.sh"
    done < <(missing_commands "$2")
}

show_in_bar() {
    [[ -f $config_file && ", $(plugs_of "$2")," == *", bar,"* ]] || return 0
    change_config --arg name "$1" 'if .bar then .bar = .bar - [$name] + [$name] else . end' "$config_file"
}

take_out_of_bar() {
    [[ -f $config_file ]] || return 0
    change_config --arg name "$1" 'if .bar then .bar -= [$name] else . end' "$config_file"
}

is_free_name() {
    ! is_shipped "$1" && [[ ! -d $source_dir/kit/$1 && ! -d $settings_dir/modules/$1 && -z $(source_of "$1") ]]
}

fetch() {
    local checkout
    checkout=$(checkout_of "$1")
    if [[ -d $checkout ]]; then
        git -C "$checkout" pull --quiet --ff-only
    else
        mkdir -p "$checkouts_dir"
        git clone --quiet --depth 1 -- "$1" "$checkout"
    fi
}

register() {
    local name=$1 origin=$2 package
    if is_shipped "$name"; then
        text "%1 already comes with ii-themes" "$name" >&2
        report_missing_commands "$name" "$source_dir/extensions/$name" >&2
        return 2
    fi
    if ! is_free_name "$name"; then
        text "The name %1 is already taken" "$name" >&2
        return 2
    fi
    mkdir -p "$settings_dir"
    printf '%s %s\n' "$name" "$origin" >>"$extensions_list"
    package=$(package_of "$name" "$origin")
    show_in_bar "$name" "$package"
    text "%1 is added: %2" "$name" "$(plugs_of "$package")"
    report_missing_commands "$name" "$package"
}

add_extension() {
    local origin=${1:-} names name
    if is_remote "$origin"; then
        fetch "$origin" || return
    elif [[ -d $origin ]]; then
        origin=$(realpath "$origin")
    else
        text "Give the folder or the git address of an extension" >&2
        return 2
    fi
    names=$(packages_in "$(root_of "$origin")")
    if [[ -z $names ]]; then
        text "No extension in %1: it needs an ii-themes/<name>/module.json file" "$origin" >&2
        return 2
    fi
    text "An extension runs with your rights: only add those you trust."
    for name in $names; do
        register "$name" "$origin" || { forget_checkout "$origin"; return 2; }
    done
    apply
}

forget_checkout() {
    local checkout
    is_remote "$1" || return 0
    ! registered_extensions | cut -f2 | grep -qxF -- "$1" || return 0
    checkout=$(checkout_of "$1")
    rm -rf "${checkouts_dir:?}/${checkout##*/}"
}

reject_unknown_extension() {
    text "Unknown extension: %1" "$1" >&2
    return 2
}

remove_extension() {
    local name=${1:-} origin kept
    if is_shipped "$name"; then
        text "%1 comes with ii-themes: the Extensions page of the settings chooses where it shows" "$name" >&2
        return 2
    fi
    origin=$(source_of "$name")
    [[ -n $origin ]] || { reject_unknown_extension "$name"; return; }
    kept=$(awk -v name="$name" '$1 != name' "$extensions_list")
    printf '%s' "${kept:+$kept$'\n'}" >"$extensions_list"
    take_out_of_bar "$name"
    forget_checkout "$origin"
    text "%1 is removed" "$name"
    apply
}

update_extensions() {
    local wanted=${1:-} name origin
    [[ -z $wanted || -n $(source_of "$wanted") ]] || { reject_unknown_extension "$wanted"; return; }
    while IFS=$'\t' read -r name origin; do
        [[ -z $wanted || $name == "$wanted" ]] && is_remote "$origin" || continue
        fetch "$origin" && text "%1 is up to date" "$name" || text "%1 could not be updated" "$name" >&2
    done < <(registered_extensions)
    apply
}

describe_extension() {
    local name=$1 origin=$2 package=$3
    echo "$name  $origin"
    [[ -n $package ]] || return 0
    echo "  $(plugs_of "$package")"
    report_missing_commands "$name" "$package" | sed 's/^/  /'
}

list_extensions() {
    local name origin package
    while IFS= read -r package; do
        describe_extension "${package##*/}" "$(text "comes with ii-themes")" "$package"
    done < <(shipped_extensions)
    while IFS=$'\t' read -r name origin; do
        describe_extension "$name" "$origin" "$(package_of "$name" "$origin")"
    done < <(registered_extensions)
}

new_extension() {
    local name=${1:-} folder part
    if [[ ! $name =~ ^[a-z][a-zA-Z0-9_]*$ ]]; then
        text "Give a name made of letters and digits: %1" "ii-themes extension new weather" >&2
        return 2
    fi
    if ! is_free_name "$name"; then
        text "The name %1 is already taken" "$name" >&2
        return 2
    fi
    folder=$settings_dir/modules/$name
    mkdir -p "$folder"
    for part in Widget Settings; do
        sed "s/@name@/$name/g" "$source_dir/templates/extension/$part.qml" >"$folder/${name^}$part.qml"
    done
    jq --arg title "${name^}" '.title = $title | .plugs |= map_values($title + .)' "$source_dir/templates/extension/module.json" >"$folder/module.json"
    show_in_bar "$name" "$folder"
    echo "$folder"
}

check_extension() {
    local folder=${1:-}
    if [[ ! -f $folder/module.json ]]; then
        text "Give the folder of an extension: it holds a module.json file" >&2
        return 2
    fi
    folder=$(realpath "$folder")
    python3 -B "$source_dir/tools/lint.py" "$folder" && text "%1 follows the rules" "${folder##*/}"
}

manage_extensions() {
    case ${1:-} in
        '') list_extensions ;;
        add) add_extension "${2:-}" ;;
        remove) remove_extension "${2:-}" ;;
        update) update_extensions "${2:-}" ;;
        check) check_extension "${2:-}" ;;
        new) new_extension "${2:-}" ;;
        edit) "${EDITOR:-nano}" "$extensions_list" ;;
        *) usage ;;
    esac
}
