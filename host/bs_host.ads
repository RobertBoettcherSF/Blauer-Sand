--  Blauer Sand: integer-only C/WASM host ABI.
--  Exposes deterministic simulation control, queries, and serialization
--  using only fixed-size static storage (web-safe Ada subset).

with Interfaces; use Interfaces;

package BS_Host is

   procedure Init_Leitmotif
     with Export, Convention => C, External_Name => "bs_init_leitmotif";

   procedure Init_Empty
     with Export, Convention => C, External_Name => "bs_init_empty";

   function Step_Ticks (Count : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_step";

   function Cmd_Manifest
     (Actor  : Integer;
      Shape  : Integer;
      X      : Integer;
      Y      : Integer;
      Orient : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_cmd_manifest";

   function Cmd_Dissolve return Integer
     with Export, Convention => C, External_Name => "bs_cmd_dissolve";

   function Cmd_Reset_Leitmotif return Integer
     with Export, Convention => C, External_Name => "bs_cmd_reset_leitmotif";

   function Cmd_Set_Slot
     (Actor   : Integer;
      Control : Integer;
      X       : Integer;
      Y       : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_cmd_set_slot";

   function Cmd_Move_Person
     (Actor : Integer;
      X     : Integer;
      Y     : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_cmd_move_person";

   function Get_Grid_W return Integer
     with Export, Convention => C, External_Name => "bs_grid_w";

   function Get_Grid_H return Integer
     with Export, Convention => C, External_Name => "bs_grid_h";

   function Get_Max_Slots return Integer
     with Export, Convention => C, External_Name => "bs_max_slots";

   function Get_Max_Manifests return Integer
     with Export, Convention => C, External_Name => "bs_max_manifests";

   function Get_Tick return Integer
     with Export, Convention => C, External_Name => "bs_get_tick";

   function Get_Total_Grains return Integer
     with Export, Convention => C, External_Name => "bs_get_total_grains";

   function Get_Formation_Pct return Integer
     with Export, Convention => C, External_Name => "bs_get_formation_pct";

   function Get_Hash return Unsigned_32
     with Export, Convention => C, External_Name => "bs_get_hash";

   function Get_Grain (X : Integer; Y : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_grain";

   function Get_Target (X : Integer; Y : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_target";

   function Is_In_Patch (X : Integer; Y : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_in_patch";

   function Get_Slot_Control (Slot : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_slot_control";

   function Get_Slot_X (Slot : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_slot_x";

   function Get_Slot_Y (Slot : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_slot_y";

   function Get_Slot_Posture (Slot : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_slot_posture";

   function Get_Manifest_Active (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_active";

   function Get_Manifest_Shape (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_shape";

   function Get_Manifest_X (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_x";

   function Get_Manifest_Y (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_y";

   function Get_Manifest_Orient (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_orient";

   function Get_Manifest_Owner (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_get_manifest_owner";

   function Serialize_State return Integer
     with Export, Convention => C, External_Name => "bs_serialize";

   function Get_Buf_Byte (Idx : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_buf_byte";

   function Set_Buf_Byte (Idx : Integer; Val : Integer) return Integer
     with Export, Convention => C, External_Name => "bs_set_buf_byte";

   function Deserialize_State return Integer
     with Export, Convention => C, External_Name => "bs_deserialize";

end BS_Host;
