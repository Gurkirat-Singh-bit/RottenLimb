#!/bin/sh
set -eu

if [ "$#" -ne 3 ] || [ ! -f "$1" ]; then
    echo "usage: $0 /path/to/signed-reservation.apk flavor module-directory" >&2
    exit 2
fi

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
flavor=$2
module_dir=$3
output="$project_dir/dist/rottenlimb-$flavor-magisk.zip"
stage_dir=$(mktemp -d)
trap 'rm -rf "$stage_dir"' EXIT HUP INT TERM
apk_entry="system/app/$module_dir/$module_dir.apk"

mkdir -p "$stage_dir/system/app/$module_dir" "$project_dir/dist"
cp "$project_dir/magisk/$flavor/module.prop" "$stage_dir/module.prop"
cp "$1" "$stage_dir/$apk_entry"

rm -f "$output"
(cd "$stage_dir" && zip -q "$output" module.prop "$apk_entry")
echo "$output"

