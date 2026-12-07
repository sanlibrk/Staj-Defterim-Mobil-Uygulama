#!/usr/bin/env bash
set -euo pipefail
bundle="${1:?Usage: verify-aab.sh app.aab bundletool.jar}"
tool="${2:?Missing bundletool.jar}"
java -jar "$tool" validate --bundle="$bundle"
java -jar "$tool" dump config --bundle="$bundle" | grep -F PAGE_ALIGNMENT_16K
manifest=$(java -jar "$tool" dump manifest --bundle="$bundle" --module=base)
grep -F 'package="com.sanlibrk.stajdefteri"' <<<"$manifest"
grep -F 'android:targetSdkVersion="36"' <<<"$manifest"
grep -F 'android.permission.RECORD_AUDIO' <<<"$manifest"
grep -F 'android:allowBackup="false"' <<<"$manifest"
grep -F 'android.hardware.microphone' <<<"$manifest" | grep -F 'android:required="false"'
if grep -Eq 'android:debuggable="true"|android.permission.INTERNET|android.permission.READ_MEDIA_IMAGES|android.permission.READ_EXTERNAL_STORAGE' <<<"$manifest"; then
  echo 'Unexpected debugging, network or broad file permission in release' >&2
  exit 1
fi
objdump="${ANDROID_HOME:?}/ndk/28.2.13676358/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-objdump"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
unzip -qq "$bundle" 'base/lib/*/*.so' -d "$work"
for abi in arm64-v8a x86_64; do
  test -s "$work/base/lib/$abi/libflutter.so"
  for so in "$work/base/lib/$abi/"*.so; do
    "$objdump" -p "$so" | awk '
      $1 == "LOAD" { count++; if (substr($NF, 4) + 0 < 14) invalid=1 }
      END { exit (count == 0 || invalid) }
    ' || { printf 'Invalid 16 KiB ELF alignment: %s\n' "$so" >&2; exit 1; }
  done
done
