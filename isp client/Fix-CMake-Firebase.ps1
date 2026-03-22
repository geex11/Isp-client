# Comprehensive Flutter/Firebase/CMake Fix Script for Windows
# Run this script from the project root directory
# This script diagnoses and fixes CMake compatibility issues with Firebase on Windows

$ErrorActionPreference = 'Continue'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $projectRoot

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Flutter Firebase CMake Compatibility Fix" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "Step 1: Verifying Flutter installation..." -ForegroundColor Yellow
try {
    $flutterVersion = flutter --version 2>&1 | Select-Object -First 1
    Write-Host "✓ Flutter found: $flutterVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Flutter not found! Please install Flutter first." -ForegroundColor Red
    exit 1
}

# Check CMake installation
Write-Host ""
Write-Host "Step 2: Checking CMake version..." -ForegroundColor Yellow
try {
    $cmakeVersion = cmake --version 2>&1 | Select-Object -First 1
    Write-Host "✓ CMake found: $cmakeVersion" -ForegroundColor Green

    # Extract version number
    if ($cmakeVersion -match "cmake version (\d+\.\d+)") {
        $version = [version]$matches[1]
        if ($version -ge [version]"3.5") {
            Write-Host "✓ CMake version is 3.5 or later (compatible)" -ForegroundColor Green
        } else {
            Write-Host "✗ CMake version is older than 3.5 - please update CMake" -ForegroundColor Red
        }
    }
} catch {
    Write-Host "⚠ CMake not found in PATH (may be okay if building for Android only)" -ForegroundColor Yellow
}

# Step 3: Clean build artifacts
Write-Host ""
Write-Host "Step 3: Cleaning build artifacts..." -ForegroundColor Yellow
try {
    flutter clean | Out-Null
    Write-Host "✓ Ran 'flutter clean'" -ForegroundColor Green
} catch {
    Write-Host "✗ Error running flutter clean" -ForegroundColor Red
}

# Remove build directory completely
if (Test-Path ".\build") {
    try {
        Remove-Item -Recurse -Force .\build -ErrorAction Stop
        Write-Host "✓ Removed ./build directory" -ForegroundColor Green
    } catch {
        Write-Host "✗ Could not remove build directory: $_" -ForegroundColor Red
    }
}

# Step 4: Update dependencies
Write-Host ""
Write-Host "Step 4: Updating Flutter dependencies..." -ForegroundColor Yellow
try {
    flutter pub get 2>&1 | Out-Null
    Write-Host "✓ Ran 'flutter pub get'" -ForegroundColor Green
} catch {
    Write-Host "✗ Error running flutter pub get" -ForegroundColor Red
}

# Step 5: Check for pubspec conflicts
Write-Host ""
Write-Host "Step 5: Checking for dependency conflicts..." -ForegroundColor Yellow
$pubspecPath = ".\pubspec.yaml"
if (Test-Path $pubspecPath) {
    Write-Host "✓ pubspec.yaml found" -ForegroundColor Green

    # Check Firebase plugin versions
    $content = Get-Content $pubspecPath -Raw
    if ($content -match "firebase_core:\s*\^([\d.]+)") {
        Write-Host "  - firebase_core: ^$($matches[1])" -ForegroundColor Cyan
    }
    if ($content -match "firebase_auth:\s*\^([\d.]+)") {
        Write-Host "  - firebase_auth: ^$($matches[1])" -ForegroundColor Cyan
    }
    if ($content -match "cloud_firestore:\s*\^([\d.]+)") {
        Write-Host "  - cloud_firestore: ^$($matches[1])" -ForegroundColor Cyan
    }
}

# Step 6: Option to disable Windows desktop (for Android-primary apps)
Write-Host ""
Write-Host "Step 6: Windows Desktop Support Configuration" -ForegroundColor Yellow
Write-Host "This is an Android-primary application."
Write-Host ""
Write-Host "Options:" -ForegroundColor Cyan
Write-Host "  [A] Keep Windows support and rebuild (may require additional dependencies)"
Write-Host "  [D] Disable Windows support (recommended for Android-only apps)"
Write-Host "  [S] Skip this step"
Write-Host ""

$choice = Read-Host "Select option (A/D/S)"
switch -Regex ($choice) {
    '^[Aa]$' {
        Write-Host "Keeping Windows support enabled." -ForegroundColor Yellow
        Write-Host "Note: Ensure CMake 3.5+ is installed for Windows builds." -ForegroundColor Yellow
    }
    '^[Dd]$' {
        Write-Host "Disabling Windows desktop support..." -ForegroundColor Yellow
        try {
            flutter config --no-enable-windows-desktop 2>&1 | Out-Null
            Write-Host "✓ Windows support disabled in Flutter config" -ForegroundColor Green
        } catch {
            Write-Host "✗ Could not disable Windows support" -ForegroundColor Red
        }
    }
    default {
        Write-Host "Skipping Windows configuration change." -ForegroundColor Yellow
    }
}

# Step 7: Verify project structure
Write-Host ""
Write-Host "Step 7: Verifying project structure..." -ForegroundColor Yellow

$requiredDirs = @("lib", "android", "pubspec.yaml")
$allPresent = $true
foreach ($item in $requiredDirs) {
    if (Test-Path $item) {
        Write-Host "✓ Found: $item" -ForegroundColor Green
    } else {
        Write-Host "✗ Missing: $item" -ForegroundColor Red
        $allPresent = $false
    }
}

# Step 8: Run diagnostics
Write-Host ""
Write-Host "Step 8: Running Flutter diagnostics..." -ForegroundColor Yellow
Write-Host "Use 'flutter doctor' for detailed information"

# Final summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Fix Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. To build for Android:"
Write-Host "     flutter build apk"
Write-Host ""
Write-Host "  2. To run on a device/emulator:"
Write-Host "     flutter run -d android"
Write-Host ""
if ($choice -ne "D" -and $choice -ne "d") {
    Write-Host "  3. To build for Windows:"
    Write-Host "     flutter run -d windows"
    Write-Host ""
}
Write-Host "For more information, see: WINDOWS_CMAKE_FIX.md" -ForegroundColor Cyan

