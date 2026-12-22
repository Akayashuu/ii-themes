import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

ColumnLayout {
    id: root
    property bool active: false
    property bool configInvalid: false
    property var columnWidths: ({})
    property var settings: defaults
    spacing: 8

    readonly property var defaults: ({
        refreshSeconds: 3,
        metrics: ["ram", "swap", "disk", "cpu"],
        fields: ["used", "free", "total"],
        warnings: { ram: 95, swap: 85, disk: 90, cpu: 90 },
        machines: [{ name: "Local", icon: "desktop_windows" }]
    })

    function applyConfig(text) {
        try {
            const parsed = JSON.parse(text);
            const warnings = Object.assign({}, defaults.warnings, parsed.warnings);
            columnWidths = {};
            settings = Object.assign({}, defaults, parsed, { warnings });
            configInvalid = false;
        } catch (error) {
            console.warn("[ii-machines] invalid config:", error);
            configInvalid = true;
        }
    }

    function reserveColumn(metric, width) {
        if (width > (columnWidths[metric] ?? 0))
            columnWidths = Object.assign({}, columnWidths, { [metric]: width });
    }

    FileView {
        id: configFile
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/ii-machines/config.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.applyConfig(text())
    }

    MachineRow {
        visible: root.configInvalid
        warning: true
        icon: "error"
        label: "config.json invalide, derniers réglages valides conservés"
    }

    Repeater {
        model: root.settings.machines
        delegate: MachineSection {
            required property var modelData
            required property int index
            Layout.fillWidth: true
            machine: modelData
            settings: root.settings
            active: root.active
            columnWidths: root.columnWidths
            separated: index > 0
            onColumnMeasured: (metric, width) => root.reserveColumn(metric, width)
        }
    }
}
