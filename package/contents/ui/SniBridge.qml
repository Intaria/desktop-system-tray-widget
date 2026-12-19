/*
    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.plasma.plasma5support as Plasma5Support

// Мост к SNI-демону: запуск демона (systemd-run, как CAVA у визуализатора),
// поллинг состояния, выполнение команд (busctl) поверх DataSource.
Item {
    id: bridge

    property var items: []
    property bool running: false

    readonly property string statePath: "/tmp/opencode/sni-state.json"
    readonly property string daemonPath: "~/.local/bin/app-tray-bridge"
    readonly property string unitName: "app-tray-bridge"

    // метка живости демона (mtime файла состояния обновляется каждые 3с)
    property real lastAliveMs: 0
    property int watchdogFails: 0

    function exec(cmd) {
        command.connectedSources = [cmd];
    }

    function start() {
        startDebounce.restart();
    }

    function _doStart() {
        // PartOf: умирает вместе с шеллом; живой вне systemd-юнита шелла — ок
        command.connectedSources = ["bash -c 'systemctl --user stop " + unitName + " 2>/dev/null; "
            + "systemd-run --user --unit=" + unitName
            + " --property=PartOf=plasma-plasmashell.service "
            + daemonPath + " 2>/dev/null'"];
        running = true;
        lastAliveMs = Date.now();
        firstPoll.restart();
    }

    function _poll() {
        reader.connectedSources = ["bash -c 'cat " + statePath + " 2>/dev/null; "
            + "echo T$(stat -c %Y " + statePath + " 2>/dev/null || echo 0)'"];
    }

    Timer {
        id: startDebounce
        interval: 400
        onTriggered: bridge._doStart()
    }

    Timer {
        id: firstPoll
        interval: 300
        onTriggered: bridge._poll()
    }

    // Разовые команды: busctl-вызовы к элементам (клики, активация, меню)
    Plasma5Support.DataSource {
        id: command
        engine: "executable"
        interval: 0

        onNewData: (sourceName, data) => command.disconnectSource(sourceName)
    }

    // Чтение состояния: атомарная замена файла демоном — строка всегда целая
    Plasma5Support.DataSource {
        id: reader
        engine: "executable"
        interval: 0

        onNewData: (sourceName, data) => {
            reader.disconnectSource(sourceName);

            const output = (data["stdout"] || "").trim();
            if (output.length === 0) {
                pollDelay.restart();
                return;
            }

            const lines = output.split("\n").map(l => l.trim()).filter(l => l.length > 0);
            if (lines.length === 0) {
                pollDelay.restart();
                return;
            }

            if (lines[lines.length - 1].startsWith("T")) {
                const mtime = parseInt(lines[lines.length - 1].substring(1), 10) || 0;
                if (mtime > 0) {
                    bridge.lastAliveMs = mtime * 1000;
                }
                lines.pop();
            }

            if (lines.length === 0) {
                pollDelay.restart();
                return;
            }

            try {
                const state = JSON.parse(lines[0]);
                bridge.items = state.items ?? [];
            } catch (e) {
                // битый кадр — следующий тик перепарсит
            }

            pollDelay.restart();
        }
    }

    Timer {
        id: pollDelay
        interval: 300
        onTriggered: {
            if (bridge.running) {
                bridge._poll();
            }
        }
    }

    // Watchdog: демон пишет состояние каждые 3с; тишина 8с — перезапуск.
    // Бэкофф: первые попытки быстро, дальше раз в минуту
    Timer {
        id: watchdog
        interval: 8000
        repeat: true
        running: bridge.running
        onTriggered: {
            if (Date.now() - bridge.lastAliveMs > 8000) {
                bridge.watchdogFails++;
                watchdog.interval = Math.min(8000 * Math.pow(2, bridge.watchdogFails - 1), 60000);
                console.log("AppTray: bridge stalled, restart #" + bridge.watchdogFails);
                bridge.start();
                watchdog.restart();
            } else if (bridge.watchdogFails > 0) {
                bridge.watchdogFails = 0;
                watchdog.interval = 8000;
            }
        }
    }

    Component.onCompleted: {
        command.connectedSources = ["bash -c 'test -x " + daemonPath
            + " && echo ok || echo missing'"];
        startDebounce.restart();
    }
}
