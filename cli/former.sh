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
    if grep -qE "$former_extensions" "$extensions_list"; then
        sed -i -E "\\#$former_extensions#d" "$extensions_list"
        text "The former installers of Promethee and cryptobar are removed from %1" "$extensions_list"
        text "Promethee is part of the kit. For cryptobar: %1" "ii-themes extension add https://github.com/Akayashuu/cryptobar"
    fi
}
