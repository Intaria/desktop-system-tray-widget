/*
    SPDX-FileCopyrightText: 2016 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2020 Nate Graham <nate@kde.org>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

Item {
    id: popup

    readonly property int gridCell: Kirigami.Units.iconSizes.smallMedium + Kirigami.Units.smallSpacing * 3
    readonly property int gridColumns: Math.max(1, Math.min(hiddenLayout.itemCount, Plasmoid.configuration.maxRowIcons))
    readonly property int gridRows: Math.max(1, Math.ceil(hiddenLayout.itemCount / gridColumns))

    property alias hiddenLayout: hiddenItemsView.layout
    property alias plasmoidContainer: container

    Layout.minimumWidth: systemTrayState.activeApplet ? Kirigami.Units.gridUnit * 24 : gridColumns * gridCell + Kirigami.Units.smallSpacing * 2
    Layout.minimumHeight: systemTrayState.activeApplet ? Kirigami.Units.gridUnit * 24 : gridRows * gridCell + Kirigami.Units.smallSpacing * 2
    Layout.preferredWidth: systemTrayState.activeApplet
        ? Math.max(systemTrayState.activeApplet.fullRepresentationItem?.implicitWidth ?? 0, Kirigami.Units.gridUnit * 24)
        : gridColumns * gridCell + Kirigami.Units.smallSpacing * 2
    Layout.preferredHeight: systemTrayState.activeApplet
        ? Math.max(systemTrayState.activeApplet.fullRepresentationItem?.implicitHeight ?? 0, Kirigami.Units.gridUnit * 24)
        : Math.max(gridRows * gridCell, hiddenLayout.contentHeight) + Kirigami.Units.smallSpacing * 2

    HoverHandler {
        onHoveredChanged: if (!hovered) {
            hiddenLayout.currentIndex = -1;
        }
    }

    // Grid view of all available items
    HiddenItemsView {
        id: hiddenItemsView
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        visible: !systemTrayState.activeApplet

        onVisibleChanged: {
            if (visible) {
                layout.forceActiveFocus();
                systemTrayState.oldVisualIndex = systemTrayState.newVisualIndex = -1;
            }
        }
    }

    // Container for currently visible item
    PlasmoidPopupsContainer {
        id: container
        anchors.fill: parent
        anchors.topMargin: mergeHeadings ? 0 : dialog.topPadding
        visible: systemTrayState.activeApplet

        onVisibleChanged: {
            if (visible) {
                forceActiveFocus();
            }
        }
    }

    // Footer
    PlasmaExtras.PlasmoidHeading {
        id: plasmoidFooter
        position: PlasmaComponents.ToolBar.Footer
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
        }
        visible: container.appletHasFooter
        height: container.footerHeight
        z: -9999
    }
}
