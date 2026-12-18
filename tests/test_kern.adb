--  Plain-Ada test suite for Blauer Sand core (kern/).

with Ada.Text_IO;      use Ada.Text_IO;
with Ada.Command_Line; use Ada.Command_Line;
with Interfaces;       use Interfaces;
with BS_Types;         use BS_Types;
with BS_Sim;           use BS_Sim;
with BS_Codec;         use BS_Codec;

procedure Test_Kern is
   Passed : Natural := 0;
   Failed : Natural := 0;

   procedure Check (Cond : Boolean; Name : String) is
   begin
      if Cond then
         Passed := Passed + 1;
      else
         Failed := Failed + 1;
         Put_Line ("FAIL: " & Name);
      end if;
   end Check;

   S1, S2, S3 : World_State;
   Buf        : State_Buffer;
   Ok         : Boolean;
   Initial_Total : Total_Grain_Count;
begin
   --  1. Init_Empty check
   Init_Empty (S1);
   Check (State_Valid (S1), "Init_Empty produces valid state");
   Check (S1.Total_Grains > 0, "Init_Empty has non-zero blue sand grains");
   Check (S1.Slots (1).Control = Slot_Human, "Init_Empty sets slot 1 human");

   --  2. Leitmotif scene check: 3 people, 3 loungers (2 left, 1 right)
   Init_Leitmotif (S1);
   Initial_Total := S1.Total_Grains;
   Check (State_Valid (S1), "Init_Leitmotif valid");
   Check (S1.Manifests (1).Center_X = 12 and then S1.Manifests (2).Center_X = 18
          and then S1.Manifests (3).Center_X = 28,
          "Leitmotif places two loungers together on left and one on right");

   --  Step 30 ticks and verify conservation at every tick
   declare
      All_Conserved : Boolean := True;
   begin
      for T in 1 .. 30 loop
         Step (S1);
         if Sum_Grains (S1.Grains) /= Initial_Total
           or else S1.Total_Grains /= Initial_Total
         then
            All_Conserved := False;
         end if;
      end loop;
      Check (All_Conserved, "30 leitmotif steps strictly conserve total grains");
   end;

   Check (Formation_Percent (S1) >= 85, "Leitmotif loungers reach >= 85% formation");
   Check (S1.Grains (5, 19) <= Base_Patch_Grains + 2,
          "Surrounding blue sand bed stays flat without edge pileup");
   Check (S1.Slots (1).Posture = Posture_Stargazing
          and then S1.Slots (2).Posture = Posture_Stargazing
          and then S1.Slots (3).Posture = Posture_Stargazing,
          "All three people sit down and look at the stars");

   --  3. Human will manifests arbitrary shapes anywhere on the patch
   Apply_Command
     (S1,
      (Kind     => Cmd_Manifest_Shape,
       Actor    => 1,
       Shape    => Shape_Shelter,
       Target_X => 20,
       Target_Y => 11,
       Orient   => Orient_North,
       Control  => Slot_Empty));
   Apply_Command
     (S1,
      (Kind     => Cmd_Manifest_Shape,
       Actor    => 4,
       Shape    => Shape_Table,
       Target_X => 24,
       Target_Y => 15,
       Orient   => Orient_East,
       Control  => Slot_Empty));
   Apply_Command
     (S1,
      (Kind     => Cmd_Set_Slot,
       Actor    => 4,
       Shape    => Shape_Flat,
       Target_X => 24,
       Target_Y => 16,
       Orient   => Orient_North,
       Control  => Slot_Human));
   Apply_Command
     (S1,
      (Kind     => Cmd_Set_Slot,
       Actor    => 6,
       Shape    => Shape_Flat,
       Target_X => 15,
       Target_Y => 16,
       Orient   => Orient_North,
       Control  => Slot_AI));

   for T in 1 .. 25 loop
      Step (S1);
   end loop;
   Check (Sum_Grains (S1.Grains) = Initial_Total,
          "Manifesting shelter + table + extra slots conserves grains");
   Check (S1.Slots (4).Control = Slot_Human and then S1.Slots (6).Control = Slot_AI,
          "Slots 1..6 support interchangeable Human and AI controls");

   --  4. Dissolve back to flat sand
   Apply_Command (S1, (Kind => Cmd_Dissolve_All, others => <>));
   for T in 1 .. 25 loop
      Step (S1);
   end loop;
   Check (Sum_Grains (S1.Grains) = Initial_Total,
          "Dissolve all conserves grains");
   Check (not S1.Manifests (1).Active, "Dissolve clears manifestations");

   --  5. Serialization round-trip & tamper detection
   Init_Leitmotif (S2);
   for T in 1 .. 15 loop
      Step (S2);
   end loop;
   Serialize (S2, Buf);
   Deserialize (Buf, S3, Ok);
   Check (Ok, "Deserialize succeeds on valid serialized buffer");
   Check (State_Hash (S2) = State_Hash (S3),
          "Serialized round-trip preserves exact State_Hash");

   Buf (42) := Buf (42) xor 16#55#;
   Deserialize (Buf, S3, Ok);
   Check (not Ok, "Deserialize rejects tampered buffer");

   --  6. Determinism check
   Init_Leitmotif (S1);
   Init_Leitmotif (S2);
   for T in 1 .. 20 loop
      Step (S1);
      Step (S2);
   end loop;
   Check (State_Hash (S1) = State_Hash (S2),
          "Identical runs produce identical deterministic State_Hash");

   if Failed = 0 then
      Put_Line ("kern ok (" & Natural'Image (Passed) & " checks)");
      Set_Exit_Status (Success);
   else
      Put_Line ("kern FAIL (" & Natural'Image (Failed) & " failed)");
      Set_Exit_Status (Failure);
   end if;
end Test_Kern;
