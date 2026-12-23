import QtQuick

QtObject {
    default property list<Override> overrides

    function component(slot) {
        return Array.from(overrides).reverse().find(override => override.slot === slot)?.content ?? null;
    }
}
