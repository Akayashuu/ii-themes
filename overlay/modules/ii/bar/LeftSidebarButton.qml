import qs.modules.kit.core

UpstreamLeftSidebarButton {
    visible: Settings.values.launcher && (aiChatEnabled || translatorEnabled || animeEnabled)
}
