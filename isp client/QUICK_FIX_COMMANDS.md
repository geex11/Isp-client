#!/bin/bash
# Quick Reference: Commands to Fix and Build Your Flutter Project

## IMMEDIATE FIXES - Run These Commands in Order

### Option 1: Automated Fix (RECOMMENDED - Handles Everything)
```powershell
powershell -ExecutionPolicy Bypass -File .\Fix-CMake-Firebase.ps1
```
This script will:
- Clean build artifacts
- Update dependencies
- Optionally disable Windows support
- Verify your setup

---

### Option 2: Manual Step-by-Step Fix

# Step 1: Clean Everything
```powershell
flutter clean
Remove-Item -Recurse -Force .\build -ErrorAction Continue
```

# Step 2: Update Dependencies
```powershell
flutter pub get
```

# Step 3: (OPTIONAL) Disable Windows Support (Recommended for Android App)
```powershell
flutter config --no-enable-windows-desktop
```

# Step 4: Build and Test
```powershell
# Test build for Android (emulator)
flutter run -d android

# Or build APK
flutter build apk
```

---

## VERIFICATION COMMANDS

# Check Flutter setup
```powershell
flutter doctor -v
```

# Check CMake version
```powershell
cmake --version
```

# Check dependency versions
```powershell
flutter pub outdated --no-dev-dependencies
```

# List available devices
```powershell
flutter devices
```

---

## COMMON BUILD COMMANDS

# Run on connected device/emulator
```powershell
flutter run -d android
```

# Build APK (release)
```powershell
flutter build apk --release
```

# Build APK (debug)
```powershell
flutter build apk --debug
```

# Run on Windows (if Windows support is enabled)
```powershell
flutter run -d windows
```

# Clean build
```powershell
flutter clean
Remove-Item -Recurse -Force .\build -ErrorAction Continue
flutter pub get
```

---

## TROUBLESHOOTING COMMANDS

# Clear pub cache
```powershell
flutter pub cache clean
```

# Get fresh dependencies
```powershell
Remove-Item pubspec.lock -Force -ErrorAction Continue
flutter pub get
```

# Analyze dart code
```powershell
flutter analyze
```

# Run tests
```powershell
flutter test
```

# Check platform channels
```powershell
flutter doctor -v
```

---

## WINDOWS-SPECIFIC COMMANDS

# Check if Windows desktop support is enabled
```powershell
flutter config --list | findstr enable-windows
```

# Enable Windows desktop support
```powershell
flutter config --enable-windows-desktop
```

# Disable Windows desktop support (Recommended for Android-only)
```powershell
flutter config --no-enable-windows-desktop
```

# Build for Windows
```powershell
flutter run -d windows
```

---

## FIREBASE-SPECIFIC COMMANDS

# Check Firebase plugin status
```powershell
grep -n "firebase" pubspec.lock | head -20
```

# Update Firebase plugins
```powershell
flutter pub add firebase_core@latest firebase_auth@latest cloud_firestore@latest
```

---

## FINAL WORKING COMMAND

After applying the fixes, use this to run your app:

```powershell
cd "E:\isp client\isp client"
flutter clean
Remove-Item -Recurse -Force .\build -ErrorAction Continue
flutter pub get
flutter run -d android
```

This will:
1. Go to project directory
2. Clean previous build
3. Remove build artifacts
4. Update/verify dependencies
5. Run on Android device/emulator

---

## IF YOU WANT TO KEEP WINDOWS SUPPORT

```powershell
flutter config --enable-windows-desktop
flutter clean
Remove-Item -Recurse -Force .\build -ErrorAction Continue
flutter pub get
flutter run -d windows
```

**Note**: Requires CMake 3.5+ installed and Windows development tools

---

## EXPECTED RESULTS

✓ After running the fix, you should see:
- No CMake errors
- "Successfully built" message
- App running on device/emulator within 2-5 minutes
- No warnings about Firebase or CMake compatibility

✗ If you still see errors:
- Check `flutter doctor -v` output
- Verify CMake 3.5+ is installed
- Try `flutter pub cache clean` and restart
- Check log output: `flutter run -d android > log.txt 2>&1`

---

For detailed information, see:
- FIREBASE_CMAKE_FIX_COMPLETE.md (comprehensive guide)
- WINDOWS_CMAKE_FIX.md (Windows-specific info)

