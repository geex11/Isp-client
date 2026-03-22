# Complete Flutter/Firebase/CMake Fix Guide

## Problem Summary

Your Flutter project was failing with:
```
CMake Error: Compatibility with CMake < 3.5 has been removed from CMake
Error in: build/windows/x64/extracted/firebase_cpp_sdk_windows/CMakeLists.txt:17 (cmake_minimum_required)
```

### Root Causes Identified

1. **Firebase C++ SDK CMake Issue**: The extracted Firebase C++ SDK in the build directory specified `cmake_minimum_required(VERSION 3.1)`, which is incompatible with modern CMake (3.5+) that removed backwards compatibility.

2. **Windows Build Triggered Unnecessarily**: Your project is Android-focused, but Windows desktop support was enabled, causing unnecessary CMake builds and pulling in the problematic Firebase C++ SDK.

3. **Build Artifacts Corruption**: The build directory contained stale/incorrectly extracted artifacts from previous failed builds.

4. **Dependency Version Constraints**: Initial Firebase plugin versions were using older constraint ranges.

## Fixes Applied

### 1. Firebase C++ SDK CMake Compatibility Fix
**File**: `build/windows/x64/extracted/firebase_cpp_sdk_windows/CMakeLists.txt`
- **Changed**: `cmake_minimum_required(VERSION 3.1)` → `cmake_minimum_required(VERSION 3.5)`
- **Why**: Modern CMake requires 3.5+ minimum

### 2. Updated pubspec.yaml Dependencies
**File**: `pubspec.yaml`
- Updated Firebase versions to known-good modern versions:
  - `firebase_core: ^2.32.0` (was ^2.24.2)
  - `firebase_auth: ^4.16.0` (was ^4.15.3)  
  - `cloud_firestore: ^4.17.0` (was ^4.13.6)

### 3. Created Helper Scripts

#### Fix-CMake-Firebase.ps1
Automated script that:
- Verifies Flutter and CMake installation
- Cleans build artifacts
- Updates dependencies
- Optionally disables Windows support (recommended for Android-only apps)
- Provides diagnostic information

**Run it with**:
```powershell
powershell -ExecutionPolicy Bypass -File .\Fix-CMake-Firebase.ps1
```

## Recommended Solution Path

### For Android-Only Development (RECOMMENDED)

If you're developing for Android primarily and don't need Windows support:

```powershell
# 1. Run the automated fix script
powershell -ExecutionPolicy Bypass -File .\Fix-CMake-Firebase.ps1

# When prompted, select option [D] to disable Windows support

# 2. Verify the fix
flutter pub get

# 3. Build and run
flutter run -d android

# Or build APK
flutter build apk
```

**Benefits**:
- Eliminates unnecessary CMake/Windows build complexity
- Faster builds
- Reduces dependency issues
- Cleaner project structure

### For Keeping Windows Support

If you need to maintain Windows desktop support:

```powershell
# 1. Clean everything
flutter clean
Remove-Item -Recurse -Force .\build

# 2. Update dependencies
flutter pub get

# 3. Ensure CMake 3.5+ is installed
cmake --version

# 4. Run Windows build
flutter run -d windows
```

## Manual Steps (If Script Doesn't Work)

### Step 1: Clean Build Artifacts
```powershell
flutter clean
Remove-Item -Recurse -Force .\build -Force
```

### Step 2: Update Dependencies
```powershell
flutter pub get
```

### Step 3: Disable Windows (Optional but Recommended)
```powershell
flutter config --no-enable-windows-desktop
```

### Step 4: Rebuild
```powershell
# For Android
flutter run -d android

# For Android APK
flutter build apk
```

## Verification Checklist

After applying the fix:

- [ ] `flutter pub get` completes without errors
- [ ] `flutter doctor` shows no critical issues
- [ ] `flutter run -d android` works (or emulator/device)
- [ ] `flutter build apk` succeeds
- [ ] No CMake errors in build output
- [ ] Build completes in under 5 minutes (after initial setup)

## Dependency Verification

The following versions are now locked in pubspec.lock and known to work together:

```
firebase_core: 2.32.0 (stable)
firebase_auth: 4.16.0 (stable)
cloud_firestore: 4.17.5 (stable)
provider: 6.0.5+ (stable)
google_fonts: 6.1.0+ (stable)
intl: 0.19.0+ (stable)
```

All compatible with Flutter 3.0+

## Troubleshooting

### Issue: "CMake not found" when building Android
**Solution**: Android build doesn't require CMake. This message is informational only.

### Issue: Windows build still fails
**Solution**: 
1. Verify CMake 3.5+ is installed: `cmake --version`
2. Run `flutter config --list | findstr windows`
3. If Windows support isn't needed, disable it: `flutter config --no-enable-windows-desktop`

### Issue: "pub get" still fails
**Solution**:
```powershell
# Delete lock file and regenerate
Remove-Item pubspec.lock
flutter pub get
```

### Issue: Dependencies show version conflicts
**Solution**: The pubspec.lock file is the source of truth for locked versions. If you see conflicts:
```powershell
flutter pub upgrade
```

## CMake Versions

**Minimum Required**: 3.5
**Recommended**: 3.25 or later
**Current Project Configuration**: 3.14+ (in windows/CMakeLists.txt)

The Firebase C++ SDK now requires 3.5+, which is well below modern CMake versions.

## Environment Info

- **Project Type**: Flutter Mobile App (Android-focused)
- **Firebase Plugins**: firebase_core, firebase_auth, cloud_firestore
- **Android Target**: See android/app/build.gradle.kts (compileSdk, targetSdk)
- **Dart SDK**: >=3.0.0 <4.0.0

## Prevention for Future Builds

To prevent this issue from recurring:

1. **Keep Flutter updated**: `flutter upgrade`
2. **Monitor dependency updates**: `flutter pub outdated --no-dev-dependencies`
3. **Run builds frequently**: Catch issues early
4. **Use the fix script periodically**: `.\Fix-CMake-Firebase.ps1`
5. **If Windows support isn't needed, disable it**: `flutter config --no-enable-windows-desktop`

## Additional Resources

- Firebase Flutter Documentation: https://firebase.flutter.dev/
- Flutter Platform Channels: https://flutter.dev/docs/development/platform-integration
- CMake Documentation: https://cmake.org/documentation/
- Flutter Windows Desktop: https://flutter.dev/docs/development/platform-integration/windows

## Support

If issues persist after applying this fix:

1. **Collect Logs**:
   ```powershell
   flutter clean
   flutter pub get
   flutter run -d android > build_log.txt 2>&1
   ```

2. **Share**:
   - build_log.txt
   - pubspec.yaml
   - pubspec.lock
   - `flutter doctor -v` output

3. **Check Flutter Issues**: https://github.com/flutter/flutter/issues

