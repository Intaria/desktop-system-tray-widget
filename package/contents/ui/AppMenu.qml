/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.components as PlasmaComponents3

// Контекстное меню приложения из DBusMenu-дерева (JSON от моста).
// QQC2 не имеет динамического API для сабменю — дерево сериализуется
// в QML-строку (сабменю внутри строки декларативны) и создаётся
// одним createQmlObject; пункты несут nodeId, клики связываются с мостом.
Item {
    id: menuHost

    property var bridge: null

    // текущий SNI-элемент, для которого открыто меню
    property var current: null
    property var activeMenu: null

    function esc(text) {
        return JSON.stringify(String(text ?? ""));
    }

    function buildItem(node) {
        const checkable = node.type === "checkmark" || node.type === "radio";
        const checked = checkable && node.state === 1;
        const shortcut = node.shortcut ? "\t" + node.shortcut : "";
        let s = "PlasmaComponents3.MenuItem { property int nodeId: " + (node.id ?? 0)
            + "; text: " + esc((node.label ?? "") + shortcut)
            + "; enabled: " + (node.enabled !== false);
        if (node["icon-name"]) {
            s += "; icon.name: " + esc(node["icon-name"]);
        }
        if (checkable) {
            s += "; checkable: true; checked: " + checked;
        }
        return s + " }";
    }

    function buildNode(node) {
        if (node.type === "separator") {
            return "PlasmaComponents3.MenuSeparator {}";
        }
        if (node["children-display"] === "submenu" && node.children && node.children.length > 0) {
            let inner = "";
            for (let i = 0; i < node.children.length; i++) {
                inner += buildNode(node.children[i]);
            }
            return "PlasmaComponents3.Menu { popupType: QQC2.Popup.Window; title: " + esc(node.label)
                + "; enabled: " + (node.enabled !== false) + inner + " }";
        }
        return buildItem(node);
    }

    function openFor(sniItem, caller) {
        close();
        if (!sniItem.menu || !sniItem.menu.children || !sniItem.menu.children.length) {
            return;
        }

        let body = "";
        const nodes = sniItem.menu.children;
        for (let i = 0; i < nodes.length; i++) {
            body += buildNode(nodes[i]);
        }

        const qml = "import QtQuick\n"
            + "import QtQuick.Controls as QQC2\n"
            + "import org.kde.plasma.components as PlasmaComponents3\n"
            + "PlasmaComponents3.Menu {\n"
            + "    popupType: QQC2.Popup.Window\n"
            + "    onClosed: menuHost.onMenuClosed()\n"
            + body
            + "}\n";

        current = sniItem;
        try {
            activeMenu = Qt.createQmlObject(qml, menuHost);
        } catch (e) {
            console.log("AppTray: menu build failed: " + e);
            current = null;
            return;
        }

        connectMenu(activeMenu);
        activeMenu.popup(caller, caller.width / 2, caller.height / 2);
    }

    function onMenuClosed() {
        const menu = activeMenu;
        activeMenu = null;
        current = null;
        if (menu) {
            Qt.callLater(() => menu.destroy());
        }
    }

    function connectMenu(menu) {
        for (let i = 0; i < menu.count; i++) {
            const entry = menu.itemAt(i);
            if (!entry) {
                continue;
            }
            if (entry.nodeId !== undefined) {
                const id = entry.nodeId;
                const sni = current;
                entry.triggered.connect(() => {
                    bridge.exec("bash -c 'busctl --user call "
                        + sni.service + " " + sni.menuPath
                        + " com.canonical.dbusmenu Event isvu " + id
                        + " clicked i 0 " + Math.floor(Date.now() / 1000) + "'");
                });
            }
            if (entry.subMenu) {
                connectMenu(entry.subMenu);
            }
        }
    }

    function close() {
        if (activeMenu) {
            const menu = activeMenu;
            activeMenu = null;
            current = null;
            Qt.callLater(() => menu.destroy());
        } else {
            current = null;
        }
    }
}
