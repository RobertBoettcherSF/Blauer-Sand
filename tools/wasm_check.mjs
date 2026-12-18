#!/usr/bin/env node
// Runs the exact same BS_Host ABI scenario as tests/test_host_smoke.adb against
// obj/wasm/blauer_sand.wasm and prints the deterministic hash line for byte-for-byte cmp.

import fs from "node:fs";

const wasmPath = process.argv[2];
if (!wasmPath) {
  console.error("Usage: node tools/wasm_check.mjs <path-to-wasm>");
  process.exit(2);
}

const bytes = fs.readFileSync(wasmPath);
const imports = {
  env: {
    bs_js_trap(line) {
      throw new Error("Ada last-chance trap at line " + line);
    },
  },
};

const { instance } = await WebAssembly.instantiate(bytes, imports);
const e = instance.exports;

function expect(cond, msg) {
  if (!cond) {
    console.error("WASM SMOKE FAIL:", msg);
    process.exit(1);
  }
}

function hex32(v) {
  return (v >>> 0).toString(16).padStart(8, "0");
}

expect(e.bs_grid_w() === 40 && e.bs_grid_h() === 24, "grid dimensions");
expect(e.bs_max_slots() === 6 && e.bs_max_manifests() === 12, "capacities");

// Scenario 1: Leitmotif 25 ticks
e.bs_init_leitmotif();
const h0 = e.bs_get_hash();
expect(e.bs_step(25) === 1, "step 25");
const h1 = e.bs_get_hash();
expect(e.bs_get_tick() === 25, "tick 25");
expect(e.bs_get_formation_pct() >= 80, "formation >= 80");
expect(e.bs_get_slot_posture(1) === 3, "slot 1 stargazing");
expect(e.bs_get_manifest_active(1) === 1 && e.bs_get_manifest_shape(1) === 1, "lounger 1");
expect(e.bs_get_grain(12, 13) > 0 && e.bs_get_target(12, 13) > 0, "lounger 1 cells");
expect(e.bs_in_patch(19, 12) === 1 && e.bs_in_patch(0, 0) === 0, "patch mask");

// Scenario 2: Manifest bench + wall + configure slot 4
expect(e.bs_cmd_set_slot(4, 1, 22, 16) === 1, "set slot 4 human");
expect(e.bs_cmd_manifest(4, 2, 20, 14, 0) === 1, "manifest bench");
expect(e.bs_cmd_manifest(1, 5, 19, 9, 0) === 1, "manifest wall");
expect(e.bs_cmd_move_person(4, 20, 14) === 1, "move person 4");
expect(e.bs_step(15) === 1, "step 15");
const h2 = e.bs_get_hash();

// Scenario 3: Serialize & deserialize round-trip
const sz = e.bs_serialize();
expect(sz === 2049, "serialize size 2049");
expect(e.bs_buf_byte(1) === 66 && e.bs_buf_byte(2) === 83, "magic BS");
expect(e.bs_cmd_dissolve() === 1, "dissolve");
expect(e.bs_step(10) === 1, "step 10 after dissolve");
const h3 = e.bs_get_hash();
expect(e.bs_deserialize() === 1, "deserialize restores pre-dissolve state");
const h4 = e.bs_get_hash();
expect((h4 >>> 0) === (h2 >>> 0), "restored hash equals H2");

// Scenario 4: Invalid arguments rejected without silent clamps
expect(e.bs_step(-1) === 0, "negative step rejected");
expect(e.bs_cmd_manifest(99, 1, 10, 10, 0) === 0, "invalid actor rejected");
expect(e.bs_cmd_set_slot(0, 1, 10, 10) === 0, "invalid slot rejected");
expect(e.bs_set_buf_byte(1, 0) === 1, "corrupt byte 1");
expect(e.bs_deserialize() === 0, "corrupted buffer rejected");

// Scenario 5: Reset leitmotif & init empty
expect(e.bs_cmd_reset_leitmotif() === 1, "reset leitmotif");
e.bs_init_empty();
expect(e.bs_get_total_grains() > 0, "empty patch has grains");

console.log(`H0=${hex32(h0)} H1=${hex32(h1)} H2=${hex32(h2)} H3=${hex32(h3)} H4=${hex32(h4)}`);
