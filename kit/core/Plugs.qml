pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var chosenBar: Settings.values.bar

    function offered(outlet) {
        return Modules.names.filter(module => Modules.plugsOf(module)[outlet]);
    }

    function into(outlet) {
        const modules = offered(outlet);
        if (outlet === "bar" && chosenBar)
            return chosenBar.filter(module => modules.includes(module));
        return modules.filter(module => Settings.option(module, "places")[outlet] !== false);
    }

    function shows(module, outlet) {
        return into(outlet).includes(module);
    }

    function show(module, outlet, on) {
        if (outlet === "bar")
            Settings.save({ bar: on ? [...into(outlet), module] : into(outlet).filter(other => other !== module) });
        else
            Settings.save({ modules: { [module]: { places: { [outlet]: on } } } });
    }

    function urlOf(module, outlet) {
        const file = Modules.plugsOf(module)[outlet];
        return file ? Modules.urlOf(file) : "";
    }
}
