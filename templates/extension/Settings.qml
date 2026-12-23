import QtQuick
import qs.modules.kit.controls
import qs.modules.kit.core

KitField {
    width: parent?.width ?? 0
    label: Settings.option("@name@", "greeting") || "@name@"
    onSubmitted: Settings.save({ modules: { "@name@": { greeting: text } } })
}
