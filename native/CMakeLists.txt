# What KWin and KDE's settings need as compiled code. Everything else of Hale's desktop is QML, one folder up.
cmake_minimum_required(VERSION 3.22)
project(hale-native LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
find_package(ECM 6.0 REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})
include(KDEInstallDirs)
include(KDECMakeSettings)
include(KDECompilerSettings NO_POLICY_SCOPE)
add_compile_options(-Wall -Wextra -Werror=return-type)

add_subdirectory(frame)
add_subdirectory(settings)
