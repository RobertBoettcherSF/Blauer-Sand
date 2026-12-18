# Glossary

Single source of terms used in code, data, docs, and UI.

| Term | Meaning | Identifier (code / data / UI) |
| --- | --- | --- |
| Blue sand | Grain-sized programmable nanites forming a patch on the canyon rim | `BS_Types.Grain_Grid`, `Grains` |
| Sand patch | Elliptical area on the canyon rim covered by blue sand grains | `BS_Types.In_Sand_Patch` |
| Manifestation | A shape intended by a person at a chosen grid place and orientation | `BS_Types.Manifestation`, `Cmd_Manifest_Shape` |
| Shape | One of the formable structures (lounger, bench, table, shelter, wall, or flat) | `BS_Types.Shape_Kind` |
| Lounger | Sculpted pool-style reclining chair rising smoothly from the blue sand | `BS_Types.Shape_Lounger` |
| Leitmotif | Opening scene: three people walk up to the canyon, intend three loungers (two left, one right), sit down, and look at the stars | `BS_Sim.Init_Leitmotif` |
| Player slot | One of 1..6 interchangeable Human or AI participants | `BS_Types.Slot_Id`, `BS_Types.Slot_Control` |
| Command | Deterministic action record shared by local play, future network play, and replay | `BS_Types.Command`, `BS_Sim.Apply_Command` |
| State snapshot | Versioned 2049-byte serialized world state with checksum | `BS_Codec.State_Buffer`, `BS_Codec.Serialize` |
