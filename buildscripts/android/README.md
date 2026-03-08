# MuseScore Studio - Android Build

## Prerequisites

1. **Android SDK** with Build Tools 34+
2. **Android NDK** r25+ (r26 recommended)
3. **Qt 6.8+** for Android (arm64-v8a and/or x86_64)
4. **CMake 3.22+**
5. **Ninja** build system
6. **JDK 17**

## Environment Setup

Set the following environment variables:

```bash
export ANDROID_SDK_ROOT=~/Android/Sdk
export ANDROID_NDK_ROOT=~/Android/Sdk/ndk/26.1.10909125
export QT_ANDROID_PATH=~/Qt/6.8.0/android_arm64_v8a
export QT_HOST_PATH=~/Qt/6.8.0/gcc_64
```

## Building

### Option 1: Using the build script

```bash
cd buildscripts/android
./build_android.sh debug    # or release
```

### Option 2: Using Android Studio

1. Open the `android/` directory in Android Studio
2. Ensure SDK/NDK paths are configured in `local.properties`
3. Build and run normally

### Option 3: Manual CMake build

```bash
mkdir build.android && cd build.android

cmake .. \
    -G Ninja \
    -DCMAKE_BUILD_TYPE=Debug \
    -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_ROOT/build/cmake/android.toolchain.cmake \
    -DANDROID_ABI=arm64-v8a \
    -DANDROID_PLATFORM=android-26 \
    -DANDROID_STL=c++_shared \
    -DQT_HOST_PATH=$QT_HOST_PATH \
    -DCMAKE_FIND_ROOT_PATH=$QT_ANDROID_PATH \
    -DCMAKE_PREFIX_PATH=$QT_ANDROID_PATH/lib/cmake \
    -DMUSESCORE_BUILD_CONFIGURATION=app-android

cmake --build . --parallel $(nproc)
```

## Supported ABIs

- `arm64-v8a` (primary target, most modern Android devices)
- `x86_64` (for emulators)

## Architecture Notes

The Android port uses:
- **OpenSL ES** for audio output (available on Android API 21+)
- **Qt 6 for Android** for the UI framework (QML)
- Standard Android NDK toolchain for native code compilation
- Touch-adapted QML components in `src/appshell/qml/MuseScore/AppShell/Mobile/`

## Known Limitations

This is an experimental port. Current limitations:
- No MIDI device support yet
- Printing is not available
- Cloud/account features are disabled
- Some import/export formats are disabled to reduce binary size
- VST plugin support is not available on Android
