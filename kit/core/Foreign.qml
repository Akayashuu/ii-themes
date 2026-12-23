pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root
    readonly property var origin: /https?:\/\/[a-z0-9-]+(\.[a-z0-9-]+)*(:\d+)?(?=[\/?#\s]|$)/gi
    readonly property var openable: /^(https?:\/\/|mailto:)/i
    readonly property var local: /^(\/(?!\/)|file:|image:)/i
    readonly property var tag: /<(\/?)([a-z][a-z0-9]*)([^<>]*)>|</gi
    readonly property var plainTags: ["b", "strong", "i", "em", "u", "s", "p", "br", "ul", "ol", "li"]

    function sites(text) {
        return [...new Set(text.match(origin) ?? [])];
    }

    function open(address) {
        if (openable.test(address))
            Qt.openUrlExternally(address);
    }

    function picture(source) {
        return local.test(source) ? source : "";
    }

    function attribute(attributes, name) {
        const found = attributes.match(new RegExp(`\\b${name}\\s*=\\s*(?:"([^"]*)"|'([^'"]*)'|([^\\s"'>]+))`, "i")) ?? [];
        return found[1] ?? found[2] ?? found[3] ?? "";
    }

    function opened(name, property, value) {
        return `<${name} ${property}="${value}">`;
    }

    function rebuilt(name, attributes) {
        if (plainTags.includes(name))
            return `<${name}>`;
        const target = attribute(attributes, "href");
        if (name === "a")
            return openable.test(target) ? opened("a", "href", target) : "<a>";
        const source = name === "img" ? picture(attribute(attributes, "src")) : "";
        return source === "" ? "" : opened("img", "src", source);
    }

    function markup(content) {
        return content.replace(tag, (whole, closing, name, attributes) => {
            if (whole === "<")
                return "&lt;";
            const known = name.toLowerCase();
            if (closing === "")
                return rebuilt(known, attributes);
            return known === "a" || plainTags.includes(known) ? `</${known}>` : "";
        });
    }
}
