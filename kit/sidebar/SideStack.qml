import QtQuick

QtObject {
    id: root
    required property rect desk
    required property real gap
    required property list<Item> order
    required property Item filler
    readonly property int hub: order.indexOf(filler)

    function reach(items) {
        return items.reduce((total, item) => total + item.height + gap, 0);
    }

    function placeOf(item) {
        const rank = order.indexOf(item);
        if (rank <= hub)
            return desk.y + reach(order.slice(0, rank));
        return desk.y + desk.height + gap - reach(order.slice(rank));
    }

    readonly property real fill: Math.max(0, desk.height - reach(order.filter(item => item !== filler)))
}
