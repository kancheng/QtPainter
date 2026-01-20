cmake_minimum_required(VERSION 3.16)

project(init VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Statically link MinGW/GCC runtime (to avoid missing libgcc_s_seh-1.dll and libstdc++-6.dll issues)
# If using the MinGW compiler, statically link the GCC runtime
if(MINGW)
    # Statically link libgcc and libstdc++
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -static-libgcc -static-libstdc++")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -static-libgcc")
    message(STATUS "MinGW detected: Using static linking for GCC runtime libraries")
endif()

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appinit
    main.cpp
)

qt_add_qml_module(appinit
    URI init
    QML_FILES
        Main.qml
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appinit PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appinit
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appinit
    PRIVATE Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS appinit
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
