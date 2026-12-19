/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // состояние стрелки: только видимость popup (ставится HiddenPopup.onVisibleChanged)
    property bool trayExpanded: false

    SniBridge {
        id: bridge
    }

    AppMenu {
        id: menuHost
        bridge: bridge
    }

    // как у системного лотка: перечисленные — в панели, остальное — в popup
    readonly property var panelIdsList: {
        const raw = Plasmoid.configuration.panelIds || "";
        return raw.split(",").map(s => s.trim()).filter(s => s.length > 0);
    }

    readonly property var visibleItems: bridge.items.filter(
        it => panelIdsList.includes(it.id) && it.status !== "Passive")
    readonly property var hiddenItems: bridge.items.filter(
        it => !panelIdsList.includes(it.id) || it.status === "Passive")

    // полоса: стрелка СЛЕВА (как у форка), затем иконки.
    // itemSize — как у upstream: roundedIconSize от высоты панели
    compactRepresentation: RowLayout {
        id: stripRow
        spacing: Kirigami.Units.smallSpacing * 2

        // форк: scaleIconsToFit=false, iconSize=SmallMedium по умолчанию
        readonly property int itemSize: Kirigami.Units.iconSizes.smallMedium

        ExpanderArrow {
            Layout.fillHeight: true
            Layout.preferredWidth: Math.round(stripRow.itemSize * 0.9)
            iconSize: stripRow.itemSize
            expanded: root.trayExpanded
            visible: root.hiddenItems.length > 0

            onToggled: root.expanded = !root.expanded
        }

        Repeater {
            model: root.visibleItems

            TrayItem {
                required property var modelData
                required property int index

                item: modelData
                inHiddenLayout: false
                bridge: bridge
                Layout.fillHeight: true
                Layout.preferredWidth: stripRow.itemSize

                onMenuRequested: item => menuHost.openFor(item, this)
            }
        }
    }

    fullRepresentation: HiddenPopup {
        hiddenItems: root.hiddenItems
        bridge: bridge

        onPopupVisibilityChanged: visible => root.trayExpanded = visible
        onItemClicked: root.expanded = false
        onMenuRequested: item => {
            root.expanded = false;
            menuHost.openFor(item, root);
        }
    }
}
