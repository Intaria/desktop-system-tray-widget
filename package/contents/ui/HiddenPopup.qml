/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

// Popup скрытых элементов: сетка с авторазмером — порт математики
// ExpandedRepresentation форка (maxRowIcons, без заголовка и скролла)
Item {
    id: popupRoot

    required property var hiddenItems
    required property var bridge

    signal itemClicked()
    signal menuRequested(var item)

    readonly property int gridCell: Kirigami.Units.iconSizes.smallMedium
        + Kirigami.Units.smallSpacing * 3
    readonly property int gridColumns: Math.max(1,
        Math.min(hiddenItems.length, Plasmoid.configuration.maxRowIcons || 8))
    readonly property int gridRows: Math.max(1,
        Math.ceil(hiddenItems.length / gridColumns))

    implicitWidth: gridColumns * gridCell + Kirigami.Units.smallSpacing * 2
    implicitHeight: gridRows * gridCell + Kirigami.Units.smallSpacing * 2

    Grid {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        columns: popupRoot.gridColumns

        Repeater {
            model: popupRoot.hiddenItems

            TrayItem {
                required property var modelData
                required property int index

                item: modelData
                inHiddenLayout: true
                bridge: popupRoot.bridge
                cellSize: popupRoot.gridCell
                width: popupRoot.gridCell
                height: popupRoot.gridCell

                onAnyClick: popupRoot.itemClicked()
                onMenuRequested: it => popupRoot.menuRequested(it)
            }
        }
    }
}
