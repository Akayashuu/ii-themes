import QtQuick
import QtQuick.Layouts
import qs.modules.kit.music

MusicWidget {
    Layout.fillHeight: true
    upstream: Component {
        UpstreamMedia {}
    }
}
