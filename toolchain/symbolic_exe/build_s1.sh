#!/usr/bin/env bash
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(cd -- "$script_dir/../.." && pwd)
toolchain_dir="$repo_dir/toolchain"
modifier_wrapper="$script_dir/instrument_for_symex.py"
selected_app=${1:-}
build_root=${CADA_BUILD_ROOT:-"$repo_dir/build"}
bin_root=${CADA_BIN_ROOT:-"$repo_dir/bin"}
optimization=${CADA_OPTIMISATION:-0}
mkdir -p "$build_root/tmp" "$bin_root"
export TMPDIR="$build_root/tmp"
ln -sfn "$toolchain_dir" "$build_root/toolchain"
ln -sfn "$repo_dir/TCM" "$build_root/TCM"
for source in "$repo_dir"/APP/S1/*.c; do
    app=$(basename -- "$source" .c)
    if [[ -n "$selected_app" && "$app" != "$selected_app" ]]; then continue; fi
    build_dir="$build_root/$app"
    mkdir -p "$build_dir"
    cp -a "$repo_dir/UpdateApplication/." "$build_dir/"
    rm -rf "$build_dir/src" "$build_dir/asm" "$build_dir/obj"
    mkdir -p "$build_dir/src"
    cp -a "$source" "$build_dir/src/"
    make -C "$build_dir" TOOLCHAIN_DIR="$toolchain_dir" MODIFIER="$modifier_wrapper" OPTIMISATION="$optimization" > "$build_dir/build.log" 2>&1
    make -C "$build_dir" TOOLCHAIN_DIR="$toolchain_dir" MODIFIER="$modifier_wrapper" OPTIMISATION="$optimization" libraries >> "$build_dir/build.log" 2>&1
    for helper in "$build_dir"/src/helper*.s; do
        if [[ -f "$helper" ]]; then
            mv "$helper" "$build_dir/src/instrumented_$(basename -- "$helper")"
        fi
    done
    make -C "$build_dir" TOOLCHAIN_DIR="$toolchain_dir" clean >> "$build_dir/build.log" 2>&1
    make -C "$build_dir" TOOLCHAIN_DIR="$toolchain_dir" MODIFIER="$modifier_wrapper" OPTIMISATION="$optimization" >> "$build_dir/build.log" 2>&1
    cp -a "$build_dir/appWithNoMetadata.out" "$bin_root/$app.out"
    printf 'Built %s\n' "$app"
done
