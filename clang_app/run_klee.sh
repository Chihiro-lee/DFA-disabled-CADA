#!/usr/bin/env bash
set -euo pipefail
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
input=${1:?Usage: coverage.cmd APP_OR_C_OR_BC [SECONDS]}
seconds=${2:-7200}
clang_bin=${CLANG:-clang-13}
app=$(basename -- "$input")
app=${app%.c}
app=${app%.bc}
keep_results=0
if [[ -n "${CADA_EXPERIMENT_ROOT:-}" ]]; then
    experiment_root=$CADA_EXPERIMENT_ROOT
    keep_results=1
else
    experiment_root=$(mktemp -d "${TMPDIR:-/tmp}/cada-klee-coverage.XXXXXXXX")
    trap 'rm -rf -- "$experiment_root"' EXIT
fi
export TMPDIR="$experiment_root/build/tmp"
out_dir="$experiment_root/results/klee/$app"
mkdir -p "$experiment_root/results/klee" "$experiment_root/build/klee" "$TMPDIR"
bitcode="$experiment_root/build/klee/$app.bc"
if [[ "$input" == *.bc ]]; then
    cp -- "$input" "$bitcode"
else
    source=$input
    if [[ "$input" != *.c ]]; then source="$input.c"; fi
    if [[ ! -f "$source" ]]; then source="$script_dir/$source"; fi
    "$clang_bin" -emit-llvm -c -g -O0 -Xclang -disable-O0-optnone \
        "$source" -o "$bitcode"
fi
search_options=()
if [[ -n "${CADA_KLEE_SEARCH:-}" ]]; then search_options+=("--search=$CADA_KLEE_SEARCH"); fi
if [[ "${CADA_KLEE_WRITE_TESTS:-0}" == 0 ]]; then search_options+=(--write-no-tests); fi
if klee "${search_options[@]}" --max-time="${seconds}s" --output-dir="$out_dir" \
    "$bitcode" > "$experiment_root/results/klee/$app.log" 2>&1; then
    :
else
    status=$?
    cat -- "$experiment_root/results/klee/$app.log" >&2
    exit "$status"
fi
klee-stats --print-columns 'Path,ICov(%),ICovered,IUncovered' "$out_dir" > "$experiment_root/results/klee/$app.stats"
output_options=()
if [[ "$keep_results" == 1 ]]; then output_options+=(--output "$experiment_root/results/klee/$app.json"); fi
python3 -B "$script_dir/../toolchain/symbolic_exe/coverage_metrics.py" "$app" \
    --results-dir "$experiment_root/results" "${output_options[@]}"
