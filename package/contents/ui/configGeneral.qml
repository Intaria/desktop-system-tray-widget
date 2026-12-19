/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.kcmutils as KCMUtils
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

KCMUtils.SimpleKCM {
    id: configPage

    signal configurationChanged

    property alias cfg_panelIds: panelField.text
    property alias cfg_maxRowIcons: maxRowSpin.value

    Kirigami.FormLayout {
        anchors.fill: parent

        PlasmaComponents3.TextField {
            id: panelField
            Kirigami.FormData.label: i18n("В панели (id через запятую):")
            placeholderText: "TelegramDesktop, steam"
            onTextChanged: configPage.configurationChanged()
        }

        PlasmaComponents3.SpinBox {
            id: maxRowSpin
            Kirigami.FormData.label: i18n("Иконок в ряд popup:")
            from: 4
            to: 16
            onValueModified: configPage.configurationChanged()
        }
    }
}
