import QtQuick
import QtQuick.Layouts
import qs.modules.common
import qs.modules.kit.music

MusicWidget {
    Layout.fillHeight: true
    implicitWidth: Appearance.sizes.verticalBarWidth
    upstream: Component {
        UpstreamVerticalMedia {}
    }
}
