# PowerShell deployment script: copy MinGW runtime DLLs beside the exe
# Fixes missing libgcc_s_seh-1.dll and libstdc++-6.dll errors

# Configure exe output directory (modify according to your build path)
$ExeDir = "build\Desktop_Qt_6_10_1_MinGW_64_bit-Debug"
$ExeName = "appinit.exe"

# Common MinGW installation paths
$MingwPaths = @(
    "C:\Qt\Tools\mingw1310_64\bin",
    "C:\mingw64\bin",
    "C:\Qt\Tools\mingw1120_64\bin",
    "C:\Program Files\mingw-w64\bin"
)

# DLLs that must be copied beside the exe
$RequiredDlls = @(
    "libgcc_s_seh-1.dll",
    "libstdc++-6.dll",
    "libwinpthread-1.dll"
)

# Find MinGW bin directory
$MingwBin = $null

foreach ($path in $MingwPaths) {
    if (Test-Path $path) {
        $MingwBin = $path
        break
    }
}

# If not found, try to locate it from PATH using gcc.exe
if ($null -eq $MingwBin) {
    $gccPath = Get-Command gcc.exe -ErrorAction SilentlyContinue
    if ($gccPath) {
        $MingwBin = Join-Path (Split-Path (Split-Path $gccPath.Source)) "bin"
        if (-not (Test-Path $MingwBin)) {
            $MingwBin = $null
        }
    }
}

if ($null -eq $MingwBin) {
    Write-Host "ERROR: Cannot find MinGW installation directory." -ForegroundColor Red
    Write-Host "Please set `$MingwBin variable manually or install MinGW." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Found MinGW at: $MingwBin" -ForegroundColor Green
Write-Host ""

# Check if target exe directory exists
if (-not (Test-Path $ExeDir)) {
    Write-Host "ERROR: Target directory does not exist: $ExeDir" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Copy required DLLs
Write-Host "Copying DLLs to $ExeDir..." -ForegroundColor Yellow
$successCount = 0
$failCount = 0

foreach ($dll in $RequiredDlls) {
    $sourcePath = Join-Path $MingwBin $dll
    $destPath = Join-Path $ExeDir $dll
    
    if (Test-Path $sourcePath) {
        try {
            Copy-Item -Path $sourcePath -Destination $destPath -Force
            Write-Host "[OK] Copied: $dll" -ForegroundColor Green
            $successCount++
        } catch {
            Write-Host "[FAIL] Failed to copy: $dll - $_" -ForegroundColor Red
            $failCount++
        }
    } else {
        Write-Host "[WARN] DLL not found: $dll" -ForegroundColor Yellow
        $failCount++
    }
}

Write-Host ""
Write-Host "Deployment completed! (Success: $successCount, Failed: $failCount)" -ForegroundColor Cyan
Write-Host ""
Read-Host "Press Enter to exit"
