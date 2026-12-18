--  Native -gnata smoke test for BS_Host ABI (D-027).
--  Produces deterministic hash lines that tools/wasm_check.mjs compares byte-for-byte.

with Ada.Text_IO;      use Ada.Text_IO;
with Ada.Command_Line; use Ada.Command_Line;
with Interfaces;       use Interfaces;
with BS_Host;          use BS_Host;

procedure Test_Host_Smoke is
   Hex_Digits : constant String := "0123456789abcdef";

   function Hex32 (V : Unsigned_32) return String is
      Res : String (1 .. 8);
      Tmp : Unsigned_32 := V;
   begin
      for I in reverse 1 .. 8 loop
         Res (I) := Hex_Digits (Natural (Tmp and 16#F#) + 1);
         Tmp := Shift_Right (Tmp, 4);
      end loop;
      return Res;
   end Hex32;

   procedure Expect (Cond : Boolean; Msg : String) is
   begin
      if not Cond then
         Put_Line ("SMOKE FAIL: " & Msg);
         Set_Exit_Status (Failure);
         raise Program_Error with Msg;
      end if;
   end Expect;

   H0, H1, H2, H3, H4 : Unsigned_32;
   Sz : Integer;
begin
   Expect (Get_Grid_W = 40 and then Get_Grid_H = 24, "grid dimensions");
   Expect (Get_Max_Slots = 6 and then Get_Max_Manifests = 12, "capacities");

   --  Scenario 1: Leitmotif 25 ticks
   Init_Leitmotif;
   H0 := Get_Hash;
   Expect (Step_Ticks (25) = 1, "step 25");
   H1 := Get_Hash;
   Expect (Get_Tick = 25, "tick 25");
   Expect (Get_Formation_Pct >= 80, "formation >= 80");
   Expect (Get_Slot_Posture (1) = 3, "slot 1 stargazing");
   Expect (Get_Manifest_Active (1) = 1 and then Get_Manifest_Shape (1) = 1, "lounger 1");
   Expect (Get_Grain (12, 13) > 0 and then Get_Target (12, 13) > 0, "lounger 1 cells");
   Expect (Is_In_Patch (19, 12) = 1 and then Is_In_Patch (0, 0) = 0, "patch mask");

   --  Scenario 2: Manifest bench + wall + configure slot 4
   Expect (Cmd_Set_Slot (4, 1, 22, 16) = 1, "set slot 4 human");
   Expect (Cmd_Manifest (4, 2, 20, 14, 0) = 1, "manifest bench");
   Expect (Cmd_Manifest (1, 5, 19, 9, 0) = 1, "manifest wall");
   Expect (Cmd_Move_Person (4, 20, 14) = 1, "move person 4");
   Expect (Step_Ticks (15) = 1, "step 15");
   H2 := Get_Hash;

   --  Scenario 3: Serialize & deserialize round-trip
   Sz := Serialize_State;
   Expect (Sz = 2049, "serialize size 2049");
   Expect (Get_Buf_Byte (1) = 66 and then Get_Buf_Byte (2) = 83, "magic BS");
   Expect (Cmd_Dissolve = 1, "dissolve");
   Expect (Step_Ticks (10) = 1, "step 10 after dissolve");
   H3 := Get_Hash;
   Expect (Deserialize_State = 1, "deserialize restores pre-dissolve state");
   H4 := Get_Hash;
   Expect (H4 = H2, "restored hash equals H2");

   --  Scenario 4: Invalid arguments rejected without silent clamps
   Expect (Step_Ticks (-1) = 0, "negative step rejected");
   Expect (Cmd_Manifest (99, 1, 10, 10, 0) = 0, "invalid actor rejected");
   Expect (Cmd_Set_Slot (0, 1, 10, 10) = 0, "invalid slot rejected");
   Expect (Set_Buf_Byte (1, 0) = 1, "corrupt byte 1");
   Expect (Deserialize_State = 0, "corrupted buffer rejected");

   --  Scenario 5: Reset leitmotif & init empty
   Expect (Cmd_Reset_Leitmotif = 1, "reset leitmotif");
   Init_Empty;
   Expect (Get_Total_Grains > 0, "empty patch has grains");

   Put_Line ("H0=" & Hex32 (H0)
             & " H1=" & Hex32 (H1)
             & " H2=" & Hex32 (H2)
             & " H3=" & Hex32 (H3)
             & " H4=" & Hex32 (H4));
   Set_Exit_Status (Success);
end Test_Host_Smoke;
