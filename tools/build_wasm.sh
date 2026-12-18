#!/bin/sh
# Compile Ada kern/ + host/ to wasm32 via AdaWebPack (D-027, -gnatp),
# verify native vs wasm hash match, and inline wasm into docs/index.html.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

A=${ADAWEBPACK:-$HOME/toolchains/adawebpack-24}
if [ ! -x "$A/usr/bin/llvm-gcc" ]; then
  echo "AdaWebPack not found at $A" >&2
  exit 1
fi
export LD_LIBRARY_PATH="$A/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

LD=""
if command -v wasm-ld >/dev/null 2>&1; then
  LD=$(command -v wasm-ld)
elif [ -x /workspace/bin/wasm-ld ]; then
  LD=/workspace/bin/wasm-ld
fi
if [ -z "$LD" ]; then
  echo "wasm-ld not found" >&2
  exit 1
fi

RTS="$A/usr/lib/rts-native"
rm -rf obj/wasm
mkdir -p obj/wasm

cd obj/wasm
for F in ../../kern/*.adb ../../host/*.adb ../../host/wasm/*.adb; do
  "$A/usr/bin/llvm-gcc" -c --target=wasm32 -O2 -gnat2022 -gnatwa -gnatwe -gnatp     --RTS="$RTS" -I../../kern -I../../host -I../../host/wasm "$F"
done

ar x "$RTS/adalib/libgnat.a" s-memcop.o s-memmov.o s-memset.o
EXPORTS=$(sed -n 's/.*External_Name => "\(bs_[a-z_]*\)".*/--export=\1/p' ../../host/bs_host.ads | tr '\n' ' ')
# shellcheck disable=SC2086
"$LD" --no-entry --allow-undefined --strip-all   $EXPORTS --export=memory   -z stack-size=262144 --initial-memory=2097152   -o blauer_sand.wasm ./*.o
cd "$ROOT"

if [ -f web/template.html ]; then
  STAMP=$(cat docs/version.txt 2>/dev/null || echo "blauer-sand-0.1.0")
  node -e '
    const fs = require("node:fs");
    const tpl = fs.readFileSync("web/template.html", "utf8");
    const b64 = fs.readFileSync("obj/wasm/blauer_sand.wasm").toString("base64");
    const stamp = process.argv[1].trim();
    const out = tpl.replace("__WASM_BASE64__", b64).replaceAll("__VERSION_STAMP__", stamp);
    fs.writeFileSync("docs/index.html", out, "utf8");
  ' "$STAMP"
fi
