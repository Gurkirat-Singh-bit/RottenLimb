#!/bin/sh
set -eu

if [ "$#" -ne 4 ] || [ ! -f "$1" ] || [ ! -f "$2" ]; then
    echo "usage: $0 /path/to/module.zip /path/to/reservation.apk flavor module-directory" >&2
    exit 2
fi

module=$1
apk=$2
flavor=$3
module_dir=$4
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
apk_entry="system/app/$module_dir/$module_dir.apk"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT HUP INT TERM

entries=$(unzip -Z1 "$module")
entries=$(printf '%s\n' "$entries" | LC_ALL=C sort)
expected=$(printf '%s\n' module.prop "$apk_entry")

if [ "$entries" != "$expected" ]; then
    echo "Magisk archive contains unexpected files" >&2
    printf '%s\n' "$entries" >&2
    exit 1
fi

unzip -p "$module" module.prop > "$tmp_dir/module.prop"
cmp "$project_dir/magisk/$flavor/module.prop" "$tmp_dir/module.prop"
unzip -p "$module" "$apk_entry" > "$tmp_dir/embedded.apk"
cmp "$apk" "$tmp_dir/embedded.apk"

echo "Magisk module invariant check passed"

