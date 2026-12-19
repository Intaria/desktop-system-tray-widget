/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid

// Popup скрытых SNI-элементов — точный порт ExpandedRepresentation +
// HiddenItemsView форка: ScrollView без скроллбаров, GridView с хайлайтом,
// авторазмер окна через Layout.minimum/preferred (maxRowIcons).
Item {
    id: popup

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

    Layout.minimumWidth: gridColumns * gridCell + Kirigami.Units.smallSpacing * 2
    Layout.minimumHeight: gridRows * gridCell + Kirigami.Units.smallSpacing * 2
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

    // состояние стрелки: только видимость самого popup, не меню
    signal popupVisibilityChanged(bool visible)
    onVisibleChanged: popupVisibilityChanged(visible)

    HoverHandler {
        onHoveredChanged: if (!hovered) {
            grid.currentIndex = -1;
        }
    }

    PlasmaComponents3.ScrollView {
        id: hiddenTasksView
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        hoverEnabled: true
        background: null

        QQC2.ScrollBar.vertical.policy: QQC2.ScrollBar.AlwaysOff
        QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

        GridView {
            id: grid

            readonly property int columns: popup.gridColumns

            cellWidth: Math.floor(hiddenTasksView.availableWidth / columns)
            cellHeight: popup.gridCell

            currentIndex: -1
            highlight: PlasmaExtras.Highlight {}
            highlightMoveDuration: 0

            pixelAligned: true
            keyNavigationEnabled: true
            activeFocusOnTab: true

            model: popup.hiddenItems

            delegate: TrayItem {
                id: cell

                required property var modelData
                required property int index

                item: modelData
                inHiddenLayout: true
                bridge: popup.bridge
                cellSize: popup.gridCell
                width: grid.cellWidth
                height: grid.cellHeight

                onAnyClick: popup.itemClicked()
                onMenuRequested: it => popup.menuRequested(it)
            }

            onActiveFocusChanged: {
                if (activeFocus && currentIndex === -1) {
                    currentIndex = 0;
                } else if (!activeFocus && currentIndex >= 0) {
                    currentIndex = -1;
                }
            }
        }
    }
}
