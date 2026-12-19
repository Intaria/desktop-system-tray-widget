# App Tray — лоток иконок приложений (SNI)

Собственный хостинг SNI-иконок без форка системного лотка:
демон-мост (Python/Gio) пассивно слушает `org.kde.StatusNotifierWatcher`
(его держит kded6 — конфликтов нет), вынимает иконки/тултипы/меню
(DBusMenu) и пишет атомарно JSON-состояние; QML-апплет читает его
поллингом и рисует полосу/попап/меню. Клики уходят прямыми busctl-
вызовами к приложениям.

Зависимости: python-gobject, PIL. Системный лоток при этом остаётся
стоковым (обновляется с Plasma) и держит только системные плазмоиды,
SNI-элементы в нём отключаются через `disabledStatusNotifiers`.

## Структура

- `package/` — плазмоид `intaria.desktop-app-tray`
- `daemon/app-tray-bridge` — демон (юнит `app-tray-bridge`, PartOf шелла)
- Состояние: `/tmp/opencode/sni-state.json` (запись только при изменении,
  heartbeat через utime)

## Установка

Демон → `~/.local/bin/app-tray-bridge`, пакет через kpackagetool6.
Модуль os-config: `widgets/default/app-tray` (установка + размещение +
конфиг panelIds + отключение SNI у стокового лотка).
