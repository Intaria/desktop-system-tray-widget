/*
    SPDX-FileCopyrightText: 2013 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2015 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmaCore.ToolTipArea {
    id: tooltip

    property int iconSize: Kirigami.Units.iconSizes.smallMedium
    implicitWidth: Math.round(iconSize * 0.9)
    implicitHeight: Math.round(iconSize * 0.9)
    activeFocusOnTab: true

    Accessible.name: subText
    Accessible.description: i18n("Show all the items in the system tray in a popup")
    Accessible.role: Accessible.Button
    Accessible.onPressAction: systemTrayState.expanded = !systemTrayState.expanded

    Keys.onPressed: event => {
        switch (event.key) {
        case Qt.Key_Space:
        case Qt.Key_Enter:
        case Qt.Key_Return:
        case Qt.Key_Select:
            systemTrayState.expanded = !systemTrayState.expanded;
        }
    }

    subText: systemTrayState.expanded ? i18n("Close popup") : i18n("Show hidden icons")

    readonly property bool gridExpanded: systemTrayState.expanded && !systemTrayState.activeApplet

    readonly property string arrowIcon: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge:
            return gridExpanded ? "arrow-up" : "arrow-down";
        case PlasmaCore.Types.LeftEdge:
            return gridExpanded ? "arrow-left" : "arrow-right";
        case PlasmaCore.Types.RightEdge:
            return gridExpanded ? "arrow-right" : "arrow-left";
        default:
            return gridExpanded ? "arrow-down" : "arrow-up";
        }
    }

    property bool wasExpanded

    TapHandler {
        onPressedChanged: {
            if (pressed) {
                tooltip.wasExpanded = systemTrayState.expanded;
            }
        }
        onTapped: (eventPoint, button) => {
            systemTrayState.expanded = !tooltip.wasExpanded;
            expandedRepresentation.hiddenLayout.currentIndex = -1;
        }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.small
        height: width
        source: tooltip.arrowIcon
    }
}
