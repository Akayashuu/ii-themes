former_popup=$state_dir/ResourcesPopup.upstream.qml
former_files=(
    modules/ii/machines
    modules/ii/bar/{PrometheeGlyph,PrometheeHistogram,PrometheeStyle,PrometheeWidget,PrometheeWidgetPopup}.qml
    modules/ii/bar/{CryptoCoinIcon,CryptoSparkline,CryptoWidget,CryptoWidgetPopup}.qml
    modules/ii/verticalBar/{VerticalPrometheeWidget,VerticalCryptoWidget}.qml
    services/{Promethee,Crypto}.qml
)
former_extensions='(cryptobar/quickshell|promethee-linux/clients/quickshell)/install\.sh'

adopt_former_popup() {
    [[ -f $former_popup ]] || return 0
    mkdir -p "$upstream_dir/modules/ii/bar"
    mv -n "$former_popup" "$upstream_dir/modules/ii/bar/ResourcesPopup.qml"
}

drop_former_extensions() {
    local list=$settings_dir/extensions
    if grep -qE "$former_extensions" "$list" 2>/dev/null; then
        sed -i -E "\\#$former_extensions#d" "$list"
        text "Promethee and cryptobar are now part of the kit, removed from %1" "$list"
    fi
}
