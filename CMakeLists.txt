cmake_minimum_required(VERSION 3.25)

project(desktop-system-tray-widget)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_INCLUDE_CURRENT_DIR ON)
set(CMAKE_INCLUDE_CURRENT_DIR_IN_INTERFACE ON)

add_definitions(-DTRANSLATION_DOMAIN=\"plasma_applet_org.kde.plasma.systemtray\")

find_package(ECM REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(ECMQtDeclareLoggingCategory)

find_package(Qt6 REQUIRED COMPONENTS DBus Gui Quick Qml Widgets)
find_package(Qt6GuiPrivate REQUIRED NO_MODULE)
find_package(KF6 REQUIRED COMPONENTS
    Config
    CoreAddons
    IconThemes
    I18n
    ItemModels
    JobWidgets
    KIO
    Service
    StatusNotifierItem
    WindowSystem
    XmlGui
)
find_package(Plasma REQUIRED)
find_package(PlasmaQuick REQUIRED)

include_directories(src vendor/statusnotifierwatcher)

set(systemtray_SRCS
    src/dbusserviceobserver.cpp src/dbusserviceobserver.h
    src/plasmoidregistry.cpp src/plasmoidregistry.h
    src/statusnotifieritemhost.cpp src/statusnotifieritemhost.h
    src/statusnotifieritemsource.cpp src/statusnotifieritemsource.h
    src/systemtraysettings.cpp src/systemtraysettings.h
    src/systemtrayconfigmodel.cpp src/systemtrayconfigmodel.h
    src/systemtraytypes.cpp
    src/systemtraymodel.cpp
    src/sortedsystemtraymodel.cpp src/sortedsystemtraymodel.h
    src/systemtray.cpp src/systemtray.h
)

qt_add_dbus_interface(systemtray_SRCS ${KSTATUSNOTIFIERITEM_DBUS_INTERFACES_DIR}/kf6_org.kde.StatusNotifierWatcher.xml statusnotifierwatcher_interface)
qt_add_dbus_interface(systemtray_SRCS vendor/dbus/org.freedesktop.DBus.Properties.xml dbusproperties)

set(statusnotifieritem_xml ${KSTATUSNOTIFIERITEM_DBUS_INTERFACES_DIR}/kf6_org.kde.StatusNotifierItem.xml)
set_source_files_properties(${statusnotifieritem_xml} PROPERTIES
    NO_NAMESPACE false
    INCLUDE "systemtraytypes.h"
    CLASSNAME OrgKdeStatusNotifierItem
)
qt_add_dbus_interface(systemtray_SRCS ${statusnotifieritem_xml} statusnotifieritem_interface)

ecm_qt_declare_logging_category(systemtray_SRCS HEADER debug.h
    IDENTIFIER SYSTEM_TRAY
    CATEGORY_NAME kde.systemtray
    DEFAULT_SEVERITY Info
    DESCRIPTION "plasma applet systemtray"
)

file(READ "${CMAKE_CURRENT_SOURCE_DIR}/package/metadata.json" _tray_metadata)
string(JSON _tray_metadata REMOVE "${_tray_metadata}" KPlugin Id)
file(WRITE "${CMAKE_CURRENT_SOURCE_DIR}/src/metadata-embedded.json" "${_tray_metadata}")

add_subdirectory(vendor/libdbusmenuqt)

add_library(intaria.desktop-system-tray-widget MODULE ${systemtray_SRCS})
set_target_properties(intaria.desktop-system-tray-widget PROPERTIES
    PREFIX ""
    LIBRARY_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/dist
)
target_link_libraries(intaria.desktop-system-tray-widget PRIVATE
    Qt::DBus
    Qt::Gui
    Qt::GuiPrivate
    Qt::Quick
    Qt::Qml
    Qt::Widgets
    KF6::ConfigCore
    KF6::CoreAddons
    KF6::IconThemes
    KF6::I18n
    KF6::ItemModels
    KF6::JobWidgets
    KF6::KIOGui
    KF6::Service
    KF6::StatusNotifierItem
    KF6::WindowSystem
    KF6::XmlGui
    Plasma::Plasma
    Plasma::PlasmaQuick
    dbusmenuqt
)
