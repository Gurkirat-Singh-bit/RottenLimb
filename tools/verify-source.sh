#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
manifest="$project_dir/app/src/main/AndroidManifest.xml"
build_file="$project_dir/app/build.gradle.kts"

grep -Fq 'applicationId = "com.instagram.android"' "$build_file"
grep -Fq 'applicationId = "com.brave.browser"' "$build_file"
grep -Fq 'applicationId = "ch.protonvpn.android"' "$build_file"
grep -q 'enableKotlin = false' "$build_file"
grep -q 'android:hasCode="false"' "$manifest"

app_version=$(sed -n 's/^[[:space:]]*versionName = "\([^"]*\)"/\1/p' "$build_file")
app_version_code=$(sed -n 's/^[[:space:]]*versionCode = \([0-9][0-9]*\)$/\1/p' "$build_file")
for flavor in instagram brave protonvpn; do
    module_properties="$project_dir/magisk/$flavor/module.prop"
    module_version=$(sed -n 's/^version=//p' "$module_properties")
    module_version_code=$(sed -n 's/^versionCode=//p' "$module_properties")
    if [ -z "$app_version" ] || [ -z "$app_version_code" ] ||
        [ "$app_version" != "$module_version" ] || [ "$app_version_code" != "$module_version_code" ]; then
        echo "APK and Magisk versions must match in $module_properties" >&2
        exit 1
    fi
done

if grep -Eq '<(activity|activity-alias|service|receiver|provider)|uses-permission' "$manifest"; then
    echo "manifest must remain code-free and permission-free" >&2
    exit 1
fi

if find "$project_dir/app/src/main" -type f ! -name AndroidManifest.xml -print -quit | grep -q .; then
    echo "app source must contain only AndroidManifest.xml" >&2
    exit 1
fi

echo "source invariant check passed"
