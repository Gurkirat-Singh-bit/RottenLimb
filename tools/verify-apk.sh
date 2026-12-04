#!/bin/sh
set -eu

if [ "$#" -ne 2 ] || [ ! -f "$1" ]; then
    echo "usage: $0 /path/to/reservation.apk package-id" >&2
    exit 2
fi

: "${APKSIGNER:?set APKSIGNER to the Android SDK apksigner path}"
: "${APKANALYZER:?set APKANALYZER to the Android SDK apkanalyzer path}"

apk=$1
package_id=$2
manifest=$("$APKANALYZER" manifest print "$apk")

"$APKSIGNER" verify --verbose --print-certs "$apk"
actual_package=$("$APKANALYZER" manifest application-id "$apk")
if [ "$actual_package" != "$package_id" ]; then
    echo "Expected package ID $package_id, found $actual_package" >&2
    exit 1
fi
printf '%s\n' "$manifest" | grep -q 'android:hasCode="false"'

if printf '%s\n' "$manifest" | grep -Eq '<(uses-permission|permission)|<(activity|activity-alias|service|receiver|provider|instrumentation)([[:space:]/>]|$)|android:debuggable="true"'; then
    echo "APK contains a permission, executable component, or debug flag" >&2
    exit 1
fi

entries=$(unzip -Z1 "$apk")
executable_entries=$(printf '%s\n' "$entries" | grep -E '(^|/)classes[^/]*\.dex$|(^|/)lib/' || true)
if [ -n "$executable_entries" ]; then
    echo "APK contains DEX or native executable code" >&2
    printf '%s\n' "$executable_entries" >&2
    unzip -l "$apk" >&2
    exit 1
fi

echo "APK invariant check passed"
