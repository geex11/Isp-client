# Windows CMake Compatibility Fix

## Problem
The Firebase C++ SDK was extracted to the build directory with `cmake_minimum_required(VERSION 3.1)`, which is incompatible with modern CMake versions (3.5+).

## Solution Applied
1. Updated Firebase C++ SDK CMakeLists.txt from version 3.1 to 3.5
   - File: `build/windows/x64/extracted/firebase_cpp_sdk_windows/CMakeLists.txt`
   - This is a temporary fix for the generated build, but the permanent solution is to rebuild

2. For permanent fix, Windows builds need to be avoided for Android-primary projects using Firebase

## Permanent Fix: Disable Windows Build (Recommended for Android App)

Since this is primarily an Android app, Windows builds can be disabled:

```bash
# Remove Windows build support to avoid CMake issues
flutter config --no-enable-windows-desktop

# Clean everything
flutter clean
Remove-Item -Recurse -Force .\build

# Rebuild for Android only
flutter pub get
```

## Alternative: Keep Windows Support

If Windows support is needed:

```bash
# Keep Windows enabled but rebuild it fresh
flutter clean
Remove-Item -Recurse -Force .\build

# Ensure pubspec.yaml dependencies are compatible with Flutter
flutter pub get

# Build for Windows
flutter run -d windows
```

## Verification

After applying the fix:
```bash
# For Android target
flutter run -d android

# Or
flutter build apk
```

## Notes
- Modern Flutter/Firebase plugins handle CMake configuration automatically
- The extracted build directory is regenerated on each build
- Disabling Windows desktop support removes unnecessary complexity for mobile-first apps

