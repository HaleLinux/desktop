find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Widgets Quick QuickControls2 QuickWidgets)
find_package(KF6 6.0 REQUIRED COMPONENTS Auth Config CoreAddons DBusAddons KCMUtils WindowSystem)

file(GLOB pages RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS qml/*)
add_executable(hale-settings catalogue.cpp host.cpp look.cpp main.cpp window.cpp)
qt_add_resources(hale-settings content PREFIX "/" FILES ${pages} data/table.json)
target_link_libraries(hale-settings PRIVATE
    Qt6::Core Qt6::Gui Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::QuickWidgets
    KF6::AuthCore KF6::ConfigCore KF6::ConfigGui KF6::CoreAddons KF6::DBusAddons KF6::KCMUtils KF6::KCMUtilsCore KF6::KCMUtilsQuick KF6::WindowSystem)
install(TARGETS hale-settings ${KDE_INSTALL_TARGETS_DEFAULT_ARGS})
install(FILES data/org.halelinux.settings.desktop DESTINATION ${KDE_INSTALL_APPDIR})
