find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui)
find_package(KF6 6.0 REQUIRED COMPONENTS Config CoreAddons)
find_package(KDecoration3 REQUIRED)

# The name of the file is the name under which kwinrc asks for it.
kcoreaddons_add_plugin(org.halelinux.frame SOURCES button.cpp frame.cpp shadow.cpp INSTALL_NAMESPACE "org.kde.kdecoration3")
target_link_libraries(org.halelinux.frame PRIVATE Qt6::Core Qt6::Gui KF6::ConfigCore KF6::CoreAddons KDecoration3::KDecoration)
