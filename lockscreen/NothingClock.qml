/*
    SPDX-FileCopyrightText: 2016 David Edmundson <davidedmundson@kde.org>
    SPDX-FileCopyrightText: 2025 Thomas Duckworth <tduck@filotimoproject.org>
    SPDX-License-Identifier: LGPL-2.0-or-later

    Based on Clock.qml from KDE's org.kde.breeze.components.

    Lock screen clock in the style of the Nothing "digital clock large"
    desktop widget with its "Arrow Subway" font (ArrowNS2).

    Drop-in replacement for org.kde.breeze.components Clock inside
    LockScreenUi.qml. ArrowNS2 only has the digits 0-9, so the time is
    shown without a separator (12:26 -> 1226), as on the widget.
*/

import QtQuick
import QtQuick.Layouts

import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: root

    // Match the desktop widget's settings.
    property bool use24HourFormat: false
    property bool showDate: false

    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    FontLoader {
        id: arrowFont
        source: Qt.resolvedUrl("ArrowNS2.ttf")
    }

    function timeText(dt) {
        let hours = dt.getHours();
        if (!root.use24HourFormat) {
            hours = hours % 12;
            if (hours === 0) {
                hours = 12;
            }
        }
        const minutes = dt.getMinutes();
        return hours.toString() + (minutes < 10 ? "0" : "") + minutes;
    }

    PlasmaComponents3.Label {
        text: root.timeText(timeSource.dateTime)
        textFormat: Text.PlainText
        // Stock font as a fallback if the font file can't be loaded.
        font.family: arrowFont.status === FontLoader.Ready ? arrowFont.name : Kirigami.Theme.defaultFont.family
        font.pointSize: Math.round(Kirigami.Theme.defaultFont.pointSize * 7.2)
        font.letterSpacing: 0
        color: "#ffffff"
        style: root.softwareRendering ? Text.Outline : Text.Normal
        styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"
        renderType: Text.NativeRendering
        Layout.alignment: Qt.AlignHCenter
    }

    PlasmaComponents3.Label {
        visible: root.showDate
        text: Qt.formatDate(timeSource.dateTime, Qt.locale(), Locale.LongFormat)
        textFormat: Text.PlainText
        style: root.softwareRendering ? Text.Outline : Text.Normal
        styleColor: root.softwareRendering ? Kirigami.Theme.backgroundColor : "transparent"
        font.pointSize: Math.round(Kirigami.Theme.defaultFont.pointSize * 2.4)
        renderType: Text.NativeRendering
        Layout.alignment: Qt.AlignHCenter
    }

    PlasmaClock.Clock {
        id: timeSource
        trackSeconds: false
    }
}
