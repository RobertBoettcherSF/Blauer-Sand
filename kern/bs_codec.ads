--  Blauer Sand: deterministic, versioned state serialization (S-023).

pragma SPARK_Mode (On);

with Interfaces; use Interfaces;
with BS_Types;   use BS_Types;

package BS_Codec is

   --  Header (16 bytes) + Grains (960) + Target (960)
   --  + Slots (6 * 6 = 36) + Manifests (12 * 6 = 72) + Next_Slot_M (1) + Checksum (4)
   --  = 2049 bytes.
   --  INV: Codec_Buffer_Size_Exact
   Buffer_Size : constant Positive :=
     16 + Cell_Count + Cell_Count + (Max_Slots * 6) + (Max_Manifestations * 6) + 1 + 4;

   subtype Byte_Index is Positive range 1 .. Buffer_Size;
   type State_Buffer is array (Byte_Index) of Unsigned_8;

   --  INV: Serialize_Produces_Versioned_Header
   procedure Serialize (S : World_State; Buf : out State_Buffer)
     with Pre  => State_Valid (S),
          Post => Buf (1) = Unsigned_8 (Character'Pos ('B'))
                  and then Buf (2) = Unsigned_8 (Character'Pos ('S'))
                  and then Buf (3) = Unsigned_8 (State_Version);

   --  INV: Deserialize_Validates_State
   procedure Deserialize
     (Buf : State_Buffer;
      S   : out World_State;
      Ok  : out Boolean)
     with Post => (if Ok then State_Valid (S));

end BS_Codec;
