pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.services
import qs.modules.common
import qs.modules.common.functions
import qs.modules.kit.core

Singleton {
    id: root
    property bool dark: Appearance.m3colors.darkmode
    property string scenery: "theme"
    readonly property bool scenic: Settings.values.wallpaper !== "ii"
    readonly property string worn: scenic ? "" : FileUtils.trimFileProtocol(Config.options.background.wallpaperPath)
    readonly property string place: Wallpapers.effectiveDirectory
    readonly property string printSize: "x-large"
    readonly property int count: {
        const listing = Wallpapers.folderModel;
        return Array.from({ length: listing.count }, (_, index) => listing.get(index, "fileIsDir")).filter(isFolder => !isFolder).length;
    }
    readonly property var folders: [
        { icon: "home", name: Lang.tr("Home"), path: Directories.home },
        { icon: "docs", name: Lang.tr("Documents"), path: Directories.documents },
        { icon: "download", name: Lang.tr("Downloads"), path: Directories.downloads },
        { icon: "image", name: Lang.tr("Pictures"), path: Directories.pictures },
        { icon: "movie", name: Lang.tr("Videos"), path: Directories.videos },
        { icon: "wallpaper", name: Lang.tr("Wallpapers"), path: `${Directories.pictures}/Wallpapers` },
        ...(Config.options.policies.weeb === 1 ? [{ icon: "favorite", name: Lang.tr("Homework"), path: `${Directories.pictures}/homework` }] : [])
    ].map(folder => Object.assign(folder, { path: FileUtils.trimFileProtocol(folder.path) })).filter((folder, index, known) => known.findIndex(other => other.path === folder.path) === index)
    readonly property var trail: {
        const steps = place.split("/").filter(step => step !== "");
        const named = steps.map((name, index) => ({ name, path: "/" + steps.slice(0, index + 1).join("/") }));
        return [{ name: "/", path: "/" }, ...named].slice(-4);
    }
    readonly property var vitals: ({
        awake: true,
        asleep: false,
        level: Math.min(1, count / 40),
        agitation: Wallpapers.thumbnailGenerationRunning ? 0.9 : 0.25,
        stormy: false
    })

    onScenicChanged: remember()
    Component.onCompleted: remember()

    function remember() {
        if (scenic)
            scenery = Settings.values.wallpaper;
    }

    function visit(path) {
        Wallpapers.setDirectory(path);
    }

    function hang(path) {
        Wallpapers.select(path, dark);
    }

    function surprise() {
        Wallpapers.randomFromCurrentFolder(dark);
    }

    function restoreScenery() {
        Settings.save({ wallpaper: scenery });
        close();
    }

    function browse(always) {
        if (always)
            Config.options.wallpaperSelector.useSystemFileDialog = true;
        Wallpapers.openFallbackPicker(dark);
        close();
    }

    function visitCopied() {
        const copied = Cliphist.entries[0] ?? "";
        if (!/^\d+\tfile:\/\/\S+/.test(copied))
            return false;
        visit(FileUtils.trimFileProtocol(decodeURIComponent(StringUtils.cleanCliphistEntry(copied))));
        return true;
    }

    function develop() {
        Wallpapers.generateThumbnail(printSize);
    }

    function close() {
        GlobalStates.wallpaperSelectorOpen = false;
    }
}
