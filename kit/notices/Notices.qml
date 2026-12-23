pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.modules.common.functions
import qs.modules.kit.core
import qs.services

Singleton {
    readonly property var waiting: Notifications.popupAppNameList

    function isCritical(notice) {
        return notice.urgency === NotificationUrgency.Critical.toString();
    }

    function bodyOf(notice) {
        const harmless = Foreign.markup(notice?.body ?? "");
        return NotificationUtils.processNotificationBody(harmless, (notice?.appName || notice?.summary) ?? "").trim().replace(/\n/g, "<br/>");
    }

    function momentOf(group) {
        return Lang.tr(NotificationUtils.getFriendlyNotifTimeString(group?.time ?? 0));
    }

    function groupOf(application) {
        return Notifications.popupGroupsByAppName[application] ?? null;
    }

    function hold(notices) {
        notices.filter(notice => notice.timer).forEach(notice => Notifications.cancelTimeout(notice.notificationId));
    }

    function release(notices) {
        notices.map(notice => notice.notificationId).forEach(id => Notifications.timeoutNotification(id));
    }

    function discard(notices) {
        notices.map(notice => notice.notificationId).forEach(id => Notifications.discardNotification(id));
    }
}
