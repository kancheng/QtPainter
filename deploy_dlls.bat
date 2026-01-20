@echo off
REM Deployment script: copy MinGW runtime DLLs to the exe directory
REM Fixes missing libgcc_s_seh-1.dll and libstdc++-6.dll errors

setlocal enabledelayedexpansion

REM Set exe output directory (modify if your build path is different)
set EXE_DIR=build\Desktop_Qt_6_10_1_MinGW_64_bit-Debug
set EXE_NAME=appinit.exe

REM Common MinGW installation paths
set MINGW_PATHS[0]=C:\Qt\Tools\mingw1310_64\bin
set MINGW_PATHS[1]=C:\mingw64\bin
set MINGW_PATHS[2]=C:\Qt\Tools\mingw1120_64\bin
set MINGW_PATHS[3]=C:\Program Files\mingw-w64\bin

REM DLLs that must be copied beside the exe
set DLLS=libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll

REM Search for MinGW bin directory
set MINGW_BIN=
for /L %%i in (0,1,3) do (
    if exist "!MINGW_PATHS[%%i]!" (
        set MINGW_BIN=!MINGW_PATHS[%%i]!
        goto :found
    )
)

REM If not found, try to locate it from PATH using gcc.exe
where gcc.exe >nul 2>&1
if %ERRORLEVEL% == 0 (
    for /f "tokens=*" %%i in ('where gcc.exe') do (
        set GCC_PATH=%%i
        set MINGW_BIN=!GCC_PATH:~0,-8!bin
        goto :found
    )
)

:found
if "%MINGW_BIN%"=="" (
    echo ERROR: Cannot find MinGW installation directory.
    echo Please set MINGW_BIN variable manually or install MinGW.
    pause
    exit /b 1
)

echo Found MinGW at: %MINGW_BIN%
echo.

REM Check if target exe directory exists
if not exist "%EXE_DIR%" (
    echo ERROR: Target directory does not exist: %EXE_DIR%
    pause
    exit /b 1
)

REM Copy required DLLs
echo Copying DLLs to %EXE_DIR%...
for %%d in (%DLLS%) do (
    if exist "%MINGW_BIN%\%%d" (
        copy /Y "%MINGW_BIN%\%%d" "%EXE_DIR%\" >nul
        if %ERRORLEVEL% == 0 (
            echo [OK] Copied: %%d
        ) else (
            echo [FAIL] Failed to copy: %%d
        )
    ) else (
        echo [WARN] DLL not found: %%d
    )
)

echo.
echo Deployment completed!
echo.
pause
