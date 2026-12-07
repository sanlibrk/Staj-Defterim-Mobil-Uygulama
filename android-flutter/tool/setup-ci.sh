#!/usr/bin/env bash
set -euo pipefail
work="$RUNNER_TEMP/flutter-android"
git clone --quiet --depth 1 --branch 3.50.2 https://github.com/flutter/flutter.git "$work"
test "$(git -C "$work" rev-parse HEAD)" = 7ba05ddf9b7af365a5d690bd7c42718d74a17a75
git -C "$work" switch --quiet --create stable
git -C "$work" update-ref refs/remotes/origin/stable HEAD
git -C "$work" config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
git -C "$work" branch --set-upstream-to=origin/stable stable
export PATH="$work/bin:$PATH"
echo "$work/bin" >> "$GITHUB_PATH"
export FLUTTER_SUPPRESS_ANALYTICS=true
flutter --version | grep -F "Flutter 3.50.2"
sdk="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/usr/local/lib/android/sdk}}"
manager="$sdk/cmdline-tools/latest/bin/sdkmanager"
if [[ ! -x "$manager" ]]; then
  sdk="$RUNNER_TEMP/android-sdk"
  mkdir -p "$sdk/cmdline-tools"
  zip="$RUNNER_TEMP/android-cmdline.zip"
  curl --fail --silent --show-error --retry 3 --location https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip --output "$zip"
  echo "5fdcc763663eefb86a5b8879697aa6088b041e70  $zip" | sha1sum -c -
  unzip -q "$zip" -d "$sdk/cmdline-tools"
  mv "$sdk/cmdline-tools/cmdline-tools" "$sdk/cmdline-tools/latest"
  manager="$sdk/cmdline-tools/latest/bin/sdkmanager"
  "$manager" --sdk_root="$sdk" --licenses < <(yes) >/dev/null
fi
echo "ANDROID_HOME=$sdk" >> "$GITHUB_ENV"
echo "ANDROID_SDK_ROOT=$sdk" >> "$GITHUB_ENV"
"$manager" --sdk_root="$sdk" "platform-tools" "platforms;android-35" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358" "cmake;3.22.1"
test -s "$sdk/platforms/android-35/android.jar"
test -s "$sdk/platforms/android-36/android.jar"
