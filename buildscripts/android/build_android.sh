#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-only
# MuseScore Studio - Android Build Script
#
# Prerequisites:
#   - Android SDK with NDK installed
#   - Qt 6.8+ for Android (arm64-v8a and/or x86_64)
#   - ANDROID_SDK_ROOT environment variable set
#   - ANDROID_NDK_ROOT environment variable set (or auto-detected from SDK)
#   - QT_ANDROID_PATH pointing to Qt Android installation (e.g., ~/Qt/6.8.0/android_arm64_v8a)
#   - QT_HOST_PATH pointing to Qt host tools (e.g., ~/Qt/6.8.0/gcc_64)
#
# Usage:
#   ./build_android.sh [debug|release]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"
BUILD_TYPE="${1:-debug}"
BUILD_DIR="${SOURCE_DIR}/build.android/${BUILD_TYPE}"

# Validate environment
if [ -z "${ANDROID_SDK_ROOT}" ]; then
    echo "ERROR: ANDROID_SDK_ROOT is not set"
    exit 1
fi

if [ -z "${ANDROID_NDK_ROOT}" ]; then
    # Try to auto-detect NDK from SDK
    ANDROID_NDK_ROOT=$(ls -d "${ANDROID_SDK_ROOT}/ndk/"* 2>/dev/null | sort -V | tail -1)
    if [ -z "${ANDROID_NDK_ROOT}" ]; then
        echo "ERROR: ANDROID_NDK_ROOT is not set and could not be auto-detected"
        exit 1
    fi
    echo "Auto-detected NDK: ${ANDROID_NDK_ROOT}"
fi

if [ -z "${QT_ANDROID_PATH}" ]; then
    echo "ERROR: QT_ANDROID_PATH is not set (e.g., ~/Qt/6.8.0/android_arm64_v8a)"
    exit 1
fi

if [ -z "${QT_HOST_PATH}" ]; then
    echo "ERROR: QT_HOST_PATH is not set (e.g., ~/Qt/6.8.0/gcc_64)"
    exit 1
fi

echo "========================================"
echo "MuseScore Android Build"
echo "========================================"
echo "Source:     ${SOURCE_DIR}"
echo "Build:      ${BUILD_DIR}"
echo "Build type: ${BUILD_TYPE}"
echo "SDK:        ${ANDROID_SDK_ROOT}"
echo "NDK:        ${ANDROID_NDK_ROOT}"
echo "Qt Android: ${QT_ANDROID_PATH}"
echo "Qt Host:    ${QT_HOST_PATH}"
echo "========================================"

CMAKE_BUILD_TYPE="Debug"
if [ "${BUILD_TYPE}" = "release" ]; then
    CMAKE_BUILD_TYPE="Release"
fi

mkdir -p "${BUILD_DIR}"

cmake -S "${SOURCE_DIR}" -B "${BUILD_DIR}" \
    -G Ninja \
    -DCMAKE_BUILD_TYPE="${CMAKE_BUILD_TYPE}" \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK_ROOT}/build/cmake/android.toolchain.cmake" \
    -DANDROID_ABI=arm64-v8a \
    -DANDROID_PLATFORM=android-26 \
    -DANDROID_STL=c++_shared \
    -DQT_HOST_PATH="${QT_HOST_PATH}" \
    -DCMAKE_FIND_ROOT_PATH="${QT_ANDROID_PATH}" \
    -DCMAKE_PREFIX_PATH="${QT_ANDROID_PATH}/lib/cmake" \
    -DMUSESCORE_BUILD_CONFIGURATION=app-android \
    -DMUSE_APP_BUILD_MODE=dev

cmake --build "${BUILD_DIR}" --parallel $(nproc)

echo ""
echo "Build complete! Output in: ${BUILD_DIR}"
echo ""
echo "To build the APK, use Android Studio or run:"
echo "  cd ${SOURCE_DIR}/android && ./gradlew assembleDebug"
