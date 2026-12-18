#!/bin/sh
# Single entry point for Blauer-Sand tests.
# One summary line per suite, "smoke ok" last, exit code is the verdict.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$ROOT"

if [ -n "${GNATMAKE:-}" ]; then
  GM="$GNATMAKE"
elif [ -x /workspace/gnat123/bin/gnatmake ]; then
  GM=/workspace/gnat123/bin/gnatmake
else
  GM=gnatmake
fi

OBJDIR="obj/test"
rm -rf "$OBJDIR"
mkdir -p "$OBJDIR"

FLAGS="-gnat2022 -gnata -gnatwa -gnatwe"

# 1. Core kernel tests
"$GM" -q $FLAGS -Ikern -Itests -D "$OBJDIR" -o "$OBJDIR/test_kern" tests/test_kern.adb -bargs -static
"$OBJDIR/test_kern"

# 2. Bidirectional INV contract documentation check
"$GM" -q $FLAGS -Itests -D "$OBJDIR" -o "$OBJDIR/test_inv_docs" tests/test_inv_docs.adb -bargs -static
"$OBJDIR/test_inv_docs"

# 3. Native -gnata host ABI smoke test (D-027)
"$GM" -q $FLAGS -Ikern -Ihost -Itests -D "$OBJDIR" -o "$OBJDIR/test_host_smoke" tests/test_host_smoke.adb -bargs -static
"$OBJDIR/test_host_smoke" > "$OBJDIR/native-smoke.txt"
NATIVE_HASH=$(cat "$OBJDIR/native-smoke.txt")

# 4. Optional WASM build + native-vs-wasm hash match when AdaWebPack & node are present
A=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
if [ -x "$A/usr/bin/llvm-gcc" ] && command -v node >/dev/null 2>&1 && (command -v wasm-ld >/dev/null 2>&1 || [ -x /workspace/bin/wasm-ld ]); then
  sh tools/build_wasm.sh
  node tools/wasm_check.mjs obj/wasm/blauer_sand.wasm > "$OBJDIR/wasm-smoke.txt"
  if ! cmp -s "$OBJDIR/native-smoke.txt" "$OBJDIR/wasm-smoke.txt"; then
    echo "wasm FAIL: native ($NATIVE_HASH) != wasm ($(cat "$OBJDIR/wasm-smoke.txt"))" >&2
    exit 1
  fi
  echo "wasm ok ($NATIVE_HASH)"
fi

echo "smoke ok ($NATIVE_HASH)"
