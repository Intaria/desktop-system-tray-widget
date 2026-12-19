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

    SniBridge {
        id: bridge
    }

    AppMenu {
        id: menuHost
        bridge: bridge
    }

    // разделение: панель vs popup
    // как у системного лотка: перечисленные — в панели, остальное — в popup
    readonly property var panelIdsList: {
        const raw = Plasmoid.configuration.panelIds || "";
        return raw.split(",").map(s => s.trim()).filter(s => s.length > 0);
    }

    readonly property var visibleItems: bridge.items.filter(
        it => panelIdsList.includes(it.id) && it.status !== "Passive")
    readonly property var hiddenItems: bridge.items.filter(
        it => !panelIdsList.includes(it.id) || it.status === "Passive")

    compactRepresentation: RowLayout {
        id: stripRow
        spacing: Kirigami.Units.smallSpacing

        Repeater {
            model: root.visibleItems

            TrayItem {
                required property var modelData
                required property int index

                item: modelData
                inHiddenLayout: false
                bridge: bridge
                Layout.fillHeight: true
                Layout.preferredWidth: height

                onMenuRequested: item => menuHost.openFor(item, this)
            }
        }

        ExpanderArrow {
            Layout.fillHeight: true
            Layout.preferredWidth: height
            visible: root.hiddenItems.length > 0
        }
    }

    fullRepresentation: HiddenPopup {
        hiddenItems: root.hiddenItems
        bridge: bridge

        onItemClicked: Plasmoid.expanded = false
        onMenuRequested: item => {
            Plasmoid.expanded = false;
            menuHost.openFor(item, root);
        }
    }
}
