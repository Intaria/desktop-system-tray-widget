/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

// Стрелка-экспандер: порт из форка (без фона, без ротации).
// Состояние приходит свойством expanded (видимость popup) — контекстные
// меню его не трогают, переворачивается только сам лоток.
PlasmaCore.ToolTipArea {
    id: expander

    property bool expanded: false
    property int iconSize: Kirigami.Units.iconSizes.smallMedium
    // ячейка от iconSize (как у форка), Layout задаёт только высоту

    implicitWidth: Math.round(iconSize * 0.9)
    implicitHeight: Math.round(iconSize * 0.9)
    activeFocusOnTab: true

    Accessible.name: i18n("Show hidden icons")
    subText: expanded ? i18n("Close popup") : i18n("Show hidden icons")

    readonly property string arrowIcon: {
        switch (Plasmoid.location) {
        case PlasmaCore.Types.TopEdge:
            return expanded ? "arrow-up" : "arrow-down";
        case PlasmaCore.Types.LeftEdge:
            return expanded ? "arrow-left" : "arrow-right";
        case PlasmaCore.Types.RightEdge:
            return expanded ? "arrow-right" : "arrow-left";
        default:
            return expanded ? "arrow-down" : "arrow-up";
        }
    }

    signal toggled()

    TapHandler {
        onTapped: expander.toggled()
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.small
        height: width
        source: expander.arrowIcon
    }
}
