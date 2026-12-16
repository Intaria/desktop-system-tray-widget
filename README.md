# Системный лоток

Форк виджета «Системный лоток» KDE Plasma: C++-плагин + QML-пакет (KPackage).

Based on kde/plasma-workspace@b69064a.

## Структура

- `package/` — QML-пакет: `contents/ui/`, `contents/config/`, `metadata.json`
- `src/` — C++-плагин, фабрика `K_PLUGIN_CLASS_WITH_JSON`
- `vendor/` — libdbusmenuqt, dbus-описания, `systemtraytypedefs.h`
- `dist/` — результат сборки: `intaria.desktop-system-tray-widget.so`

## Сборка

```sh
cmake -B build -S .
cmake --build build
```

Зависимости: `cmake`, `extra-cmake-modules`, Qt6 (DBus Gui GuiPrivate Quick Qml Widgets), KF6 (Config CoreAddons IconThemes I18n ItemModels JobWidgets KIO Service StatusNotifierItem WindowSystem XmlGui), Plasma (libplasma).

## Установка

```sh
kpackagetool6 --type Plasma/Applet -i package/
sudo cp dist/intaria.desktop-system-tray-widget.so /usr/lib/qt6/plugins/plasma/applets/
```

Обновление: `kpackagetool6 --type Plasma/Applet -u package/`, копирование `.so` повторить.
