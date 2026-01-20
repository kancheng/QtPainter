# Qt Simple Painter - Practice Project

This is a **Qt 6 practice example project** demonstrating a simple drawing/painting application built with Qt Quick (QML) and C++.

![Demo](demo.png)

## Project Overview

A minimal drawing application that allows users to:
- Draw on a canvas with customizable brush sizes
- Select from preset colors
- Clear the canvas

**Technologies:**
- Qt 6.10.1
- Qt Quick (QML)
- MinGW 64-bit compiler
- CMake build system

## Project Structure

```
init/
├── CMakeLists.txt      # CMake build configuration
├── main.cpp            # Application entry point
├── Main.qml            # Main QML UI definition
├── demo.png            # Application demo screenshot
├── deploy_dlls.bat     # Batch script to deploy MinGW runtime DLLs
├── deploy_dlls.ps1     # PowerShell script to deploy MinGW runtime DLLs
└── README.md           # This file
```

## Building the Project

### Prerequisites

- Qt 6.10.1 (or compatible version)
- MinGW 64-bit compiler
- CMake 3.16 or later

### Build Steps

1. Open the project in Qt Creator
2. Select the kit: **Desktop Qt 6.10.1 MinGW 64-bit**
3. Build the project (Ctrl+B)
4. The executable will be generated in:
   ```
   build/Desktop_Qt_6_10_1_MinGW_64_bit-Debug/appinit.exe
   ```

## Common Runtime Issues and Solutions

### Error: "Cannot locate program entry point _Z14qt_assert_XPKcS0_S0_i"

This error occurs when the executable loads **incompatible Qt DLLs** from your system PATH or another Qt installation.

**Root Cause:**
- Your exe was compiled with one version/compiler of Qt
- But at runtime, it loads Qt DLLs from a different version or compiler (e.g., MSVC vs MinGW, or different Qt versions)

**This is NOT a code error** - it's a DLL deployment/version mismatch issue.

### Solution: Proper DLL Deployment

#### Step 1: Deploy Qt DLLs using windeployqt

1. Open **Qt 6.10.1 (MinGW 64-bit) Command Prompt** from the Start Menu
2. Navigate to your exe directory:
   ```bat
   cd C:\Users\Documents\init\build\Desktop_Qt_6_10_1_MinGW_64_bit-Debug
   ```
3. Run windeployqt:
   ```bat
   windeployqt --qmldir ..\..\ appinit.exe
   ```
   The `--qmldir` flag ensures QML modules are also deployed correctly.

   This will copy all **matching Qt DLLs** to the exe directory.

#### Step 2: Deploy MinGW Runtime DLLs

After deploying Qt DLLs, you still need MinGW runtime DLLs:
- `libgcc_s_seh-1.dll`
- `libstdc++-6.dll`
- `libwinpthread-1.dll`

**Option A: Use the provided batch script**
```bat
deploy_dlls.bat
```

**Option B: Use the PowerShell script**
```powershell
.\deploy_dlls.ps1
```

These scripts will:
- Automatically locate your MinGW installation
- Copy the required runtime DLLs to the build directory

#### Complete Deployment Workflow

1. Build the project in Qt Creator
2. Run `windeployqt` (Step 1 above)
3. Run `deploy_dlls.bat` or `deploy_dlls.ps1` (Step 2 above)
4. Now you can double-click `appinit.exe` and it should run correctly

### Verification

To check which Qt DLLs are being loaded:

```bat
where Qt6Core.dll
```

If this shows a path from a different Qt version or compiler, that's the source of the problem.

### Why This Happens

- **Windows DLL search order**: System PATH → Current directory → System directories
- If PATH contains another Qt installation, Windows may load those DLLs first
- **windeployqt** ensures the correct Qt DLLs are in the exe directory (highest priority)

## Running the Application

### From Qt Creator (Recommended for Development)

Simply press the **Run** button (green play icon) in Qt Creator. This ensures the correct Qt environment is used.

### Standalone Execution

After proper DLL deployment (see above), you can:
- Double-click `appinit.exe` in the build directory
- Or run it from command line

## Build Configuration Notes

The project uses **static linking** for MinGW runtime libraries to avoid missing `libgcc_s_seh-1.dll` and `libstdc++-6.dll` errors. This is configured in `CMakeLists.txt`:

```cmake
if(MINGW)
    set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -static-libgcc -static-libstdc++")
    set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -static-libgcc")
endif()
```

However, you still need to deploy Qt DLLs separately using `windeployqt`.

## Troubleshooting

### Issue: Application runs in Qt Creator but not when double-clicked

**Solution:** This confirms a DLL path issue. Follow the deployment steps above.

### Issue: "Missing libgcc_s_seh-1.dll"

**Solution:** Run `deploy_dlls.bat` or `deploy_dlls.ps1` to copy MinGW runtime DLLs.

### Issue: "Cannot locate program entry point qt_xxx"

**Solution:** This is a Qt DLL version mismatch. Use `windeployqt` to deploy the correct Qt DLLs.

## Development Notes

This is a **learning/practice project** for:
- Qt Quick (QML) UI development
- Canvas drawing operations
- Mouse event handling in QML
- CMake configuration for Qt projects
- DLL deployment on Windows

## License

GNU GENERAL PUBLIC LICENSE Version 3

This is a practice/example project for educational purposes.
