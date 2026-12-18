# Kernel Contracts (kern-vertraege)

Every SPARK contract and invariant in `kern/*.ads` is tagged with a `--  INV: Name` comment and documented here.
The plain-Ada test `tests/test_inv_docs.adb` verifies both directions: every name in `kern/*.ads` must appear below, and every name below must exist in `kern/*.ads`.

## BS_Types (`kern/bs_types.ads`)

### INV: State_Version_Positive
`State_Version` is a positive format version number (`1`) embedded in `World_State` and serialized snapshots so future schema changes remain explicit and versioned.

### INV: Grid_Dimensions_Valid
The sand-patch simulation grid has fixed positive dimensions (`Grid_W = 40`, `Grid_H = 24`, `Cell_Count = 960`), avoiding dynamic allocation and guaranteeing deterministic indexing.

### INV: Grain_Height_Bounded
Each cell holds `Grain_Count` in `0 .. Max_Cell_Grains` (`120`), and `Total_Grain_Count` is bounded by `Cell_Count * Max_Cell_Grains`, preventing integer overflow during summation and grain transfer.

### INV: Patch_Base_Grain_Depth
`Base_Patch_Grains` (`24`) is the initial uniform grain depth placed on every cell inside the elliptical blue-sand patch at the canyon rim.

### INV: Player_Slot_Range
Player slots are bounded to `1 .. Max_Slots` (`1 .. 6`), each interchangeably `Slot_Empty`, `Slot_Human`, or `Slot_AI` per S-023 multiplayer-ready design.

### INV: Manifestation_Capacity
Up to `Max_Manifestations` (`12`) active shape manifestations can coexist on the sand patch simultaneously in fixed-size storage.

### INV: Tick_Counter_Monotonic
`Tick_Count` is bounded by `0 .. Max_Tick` (`1_000_000_000`), preventing wraparound during simulation stepping.

### INV: Patch_Mask_Geometry
`In_Sand_Patch (X, Y)` defines the pure, deterministic elliptical mask of the blue-sand patch near the canyon rim.

### INV: Grid_Sum_Exact
`Sum_Grains (G)` returns the exact sum of all cell grain counts across the grid without overflow.

### INV: World_State_Valid
`State_Valid (S)` holds whenever `S.Version = State_Version`, `Sum_Grains (S.Grains) = S.Total_Grains`, and `Sum_Grains (S.Target) <= S.Total_Grains`.

## BS_Shapes (`kern/bs_shapes.ads`)

### INV: Shape_Contribution_Bounded
`Shape_Height` returns a non-negative elevation in `0 .. Max_Cell_Grains` for any `Shape_Kind`, relative offset, and orientation without overflowing.

### INV: Target_Conserves_Budget
`Rebuild_Target` computes a target elevation grid from active manifestations whose total grain sum never exceeds `Total_Budget`.

## BS_Sim (`kern/bs_sim.ads`)

### INV: Init_Patch_Valid
`Init_Empty` produces a valid `World_State` at `Tick = 0` with strictly positive `Total_Grains`.

### INV: Leitmotif_Scene_Configured
`Init_Leitmotif` produces a valid opening scene at `Tick = 0` with three people (slots 1..3) and three active pool-style loungers (two together on the left, one on the right).

### INV: Command_Preserves_Validity
`Apply_Command` accepts any `Command` on a valid `World_State`, preserves `State_Valid (S)`, and never creates or destroys sand grains (`S.Total_Grains = S.Total_Grains'Old`).

### INV: Step_Conserves_Grains
`Step` advances the simulation by exactly one tick, preserves `State_Valid (S)`, and strictly conserves total sand mass (`S.Total_Grains = S.Total_Grains'Old`).

### INV: Formation_Progress_Bounded
`Formation_Percent` returns a completion percentage in `0 .. 100` measuring how closely the current sand grains match the target shape profile.

### INV: Deterministic_State_Hash
`State_Hash` computes a deterministic 32-bit FNV-1a digest over all fields of `World_State`, used to verify bit-exact equivalence between native Ada and WebAssembly builds.

## BS_Codec (`kern/bs_codec.ads`)

### INV: Codec_Buffer_Size_Exact
`Buffer_Size` (`2049` bytes) is the exact fixed byte length of a serialized `World_State` snapshot including header, grids, slots, manifestations, and checksum.

### INV: Serialize_Produces_Versioned_Header
`Serialize` writes the magic bytes `'B'`, `'S'` and `State_Version` at bytes `1 .. 3` along with the full state and FNV-1a checksum.

### INV: Deserialize_Validates_State
`Deserialize` rejects any buffer with invalid magic, version, checksum, out-of-range fields, or hash mismatch, and guarantees `State_Valid (S)` whenever `Ok = True`.
