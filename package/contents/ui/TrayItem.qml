/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

// Иконка приложения (SNI): порт отрисовки из форка лотка
// (AbstractItem + StatusNotifierItem) — тултип, нажим, пульс внимания.
PlasmaCore.ToolTipArea {
    id: trayItem

    required property var item
    required property bool inHiddenLayout
    required property var bridge

    readonly property bool needsAttention: item.status === "NeedsAttention"
    readonly property bool pressed: mouseArea.containsPress

    mainText: item.tooltipTitle || item.title
    subText: item.tooltipSubtitle
    textFormat: Text.AutoText
    active: inHiddenLayout || subText.length > 0

    implicitWidth: inHiddenLayout ? cellSize : width
    implicitHeight: inHiddenLayout ? cellSize : height

    // размеры: в панели — от высоты апплета, в popup — от сетки
    property int cellSize: Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.smallSpacing * 2

    // пульс при запросе внимания
    SequentialAnimation on opacity {
        running: trayItem.needsAttention && Kirigami.Units.longDuration > 0
        loops: Animation.Infinite
        NumberAnimation {
            from: 1.0; to: 0.4
            duration: Kirigami.Units.longDuration * 2
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            from: 0.4; to: 1.0
            duration: Kirigami.Units.longDuration * 2
            easing.type: Easing.InOutQuad
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        z: trayItem.inHiddenLayout ? 1 : 0

        onClicked: mouse => {
            trayItem.anyClick();
            switch (mouse.button) {
            case Qt.LeftButton:
                trayItem.activate();
                break;
            case Qt.RightButton:
                trayItem.openMenu();
                break;
            case Qt.MiddleButton:
                trayItem.secondaryActivate();
                break;
            }
        }

        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0) {
                bridge.exec("bash -c 'busctl --user call " + trayItem.item.service
                    + " " + trayItem.item.path + " org.kde.StatusNotifierItem Scroll is "
                    + wheel.angleDelta.y + " \"vertical\"'");
            }
        }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        // как upstream AbstractItem: в панели roundedIconSize от высоты,
        // в popup — iconSizes.medium
        width: trayItem.inHiddenLayout
            ? Kirigami.Units.iconSizes.medium
            : Kirigami.Units.iconSizes.roundedIconSize(
                Math.min(trayItem.width, trayItem.height))
        height: width
        source: {
            if (trayItem.needsAttention && trayItem.item.attentionIcon) {
                return trayItem.item.attentionIcon;
            }
            return trayItem.item.icon;
        }
        active: trayItem.containsMouse
        scale: trayItem.pressed ? 0.85 : 1.0

        Behavior on scale {
            NumberAnimation {
                duration: Kirigami.Units.shortDuration
                easing.type: Easing.OutQuad
            }
        }
    }

    function activate() {
        if (item.itemIsMenu) {
            openMenu();
            return;
        }
        bridge.exec("bash -c 'busctl --user call " + item.service + " " + item.path
            + " org.kde.StatusNotifierItem Activate ii 0 0'");
    }

    function secondaryActivate() {
        bridge.exec("bash -c 'busctl --user call " + item.service + " " + item.path
            + " org.kde.StatusNotifierItem SecondaryActivate ii 0 0'");
    }

    signal menuRequested(var item)
    signal anyClick()

    function openMenu() {
        menuRequested(item);
    }
}
