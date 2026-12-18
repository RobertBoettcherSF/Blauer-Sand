pragma SPARK_Mode (On);

with BS_Sim;

package body BS_Codec is

   procedure Put_U32 (Buf : in out State_Buffer; Pos : Byte_Index; Val : Unsigned_32)
     with Pre  => Pos <= Buffer_Size - 3,
          Post => (for all K in Byte_Index =>
                     (if K < Pos or else K > Pos + 3 then Buf (K) = Buf'Old (K)))
   is
   begin
      Buf (Pos)     := Unsigned_8 (Val and 16#FF#);
      Buf (Pos + 1) := Unsigned_8 (Shift_Right (Val, 8) and 16#FF#);
      Buf (Pos + 2) := Unsigned_8 (Shift_Right (Val, 16) and 16#FF#);
      Buf (Pos + 3) := Unsigned_8 (Shift_Right (Val, 24) and 16#FF#);
   end Put_U32;

   function Get_U32 (Buf : State_Buffer; Pos : Byte_Index) return Unsigned_32
     with Pre => Pos <= Buffer_Size - 3
   is
      B0 : constant Unsigned_32 := Unsigned_32 (Buf (Pos));
      B1 : constant Unsigned_32 := Shift_Left (Unsigned_32 (Buf (Pos + 1)), 8);
      B2 : constant Unsigned_32 := Shift_Left (Unsigned_32 (Buf (Pos + 2)), 16);
      B3 : constant Unsigned_32 := Shift_Left (Unsigned_32 (Buf (Pos + 3)), 24);
   begin
      return B0 or B1 or B2 or B3;
   end Get_U32;

   function Buffer_Checksum (Buf : State_Buffer) return Unsigned_32 is
      H : Unsigned_32 := 16#811C_9DC5#;
   begin
      for I in 1 .. Buffer_Size - 4 loop
         H := (H xor Unsigned_32 (Buf (I))) * 16#0100_0193#;
      end loop;
      return H;
   end Buffer_Checksum;

   procedure Serialize (S : World_State; Buf : out State_Buffer) is
      P : Natural := 17;
      C : Unsigned_32;
   begin
      Buf := [others => 0];
      Buf (1) := Unsigned_8 (Character'Pos ('B'));
      Buf (2) := Unsigned_8 (Character'Pos ('S'));
      Buf (3) := Unsigned_8 (S.Version);
      Buf (4) := 0;
      Put_U32 (Buf, 5, Unsigned_32 (S.Tick));
      Put_U32 (Buf, 9, Unsigned_32 (S.Total_Grains));
      Put_U32 (Buf, 13, BS_Sim.State_Hash (S));

      for Y in Cell_Y loop
         pragma Loop_Invariant (P = 17 + Y * Grid_W);
         for X in Cell_X loop
            pragma Loop_Invariant (P = 17 + Y * Grid_W + X);
            Buf (P) := Unsigned_8 (S.Grains (Y, X));
            P := P + 1;
         end loop;
      end loop;

      for Y in Cell_Y loop
         pragma Loop_Invariant (P = 17 + Cell_Count + Y * Grid_W);
         for X in Cell_X loop
            pragma Loop_Invariant (P = 17 + Cell_Count + Y * Grid_W + X);
            Buf (P) := Unsigned_8 (S.Target (Y, X));
            P := P + 1;
         end loop;
      end loop;

      for I in Slot_Id loop
         pragma Loop_Invariant (P = 17 + 2 * Cell_Count + (I - 1) * 6);
         Buf (P)     := Unsigned_8 (Slot_Control'Pos (S.Slots (I).Control));
         Buf (P + 1) := Unsigned_8 (S.Slots (I).Pos_X);
         Buf (P + 2) := Unsigned_8 (S.Slots (I).Pos_Y);
         Buf (P + 3) := Unsigned_8 (S.Slots (I).Target_X);
         Buf (P + 4) := Unsigned_8 (S.Slots (I).Target_Y);
         Buf (P + 5) := Unsigned_8 (Person_Posture'Pos (S.Slots (I).Posture));
         P := P + 6;
      end loop;

      for I in Manifest_Index loop
         pragma Loop_Invariant
           (P = 17 + 2 * Cell_Count + Max_Slots * 6 + (I - 1) * 6);
         Buf (P)     := (if S.Manifests (I).Active then 1 else 0);
         Buf (P + 1) := Unsigned_8 (S.Manifests (I).Owner);
         Buf (P + 2) := Unsigned_8 (Shape_Kind'Pos (S.Manifests (I).Shape));
         Buf (P + 3) := Unsigned_8 (S.Manifests (I).Center_X);
         Buf (P + 4) := Unsigned_8 (S.Manifests (I).Center_Y);
         Buf (P + 5) := Unsigned_8 (Orientation_Kind'Pos (S.Manifests (I).Orient));
         P := P + 6;
      end loop;

      Buf (P) := Unsigned_8 (S.Next_Slot_M);
      C := Buffer_Checksum (Buf);
      Put_U32 (Buf, Buffer_Size - 3, C);
   end Serialize;

   procedure Deserialize
     (Buf : State_Buffer;
      S   : out World_State;
      Ok  : out Boolean)
   is
      P        : Natural := 17;
      Raw_Tick : Unsigned_32;
      Raw_Tot  : Unsigned_32;
      Raw_Hash : Unsigned_32;
      Raw_Csum : Unsigned_32;
   begin
      S := (Version      => State_Version,
            Tick         => 0,
            Total_Grains => 0,
            Grains       => [others => [others => 0]],
            Target       => [others => [others => 0]],
            Slots        => [others => (Control  => Slot_Empty,
                                        Pos_X    => 0,
                                        Pos_Y    => 0,
                                        Target_X => 0,
                                        Target_Y => 0,
                                        Posture  => Posture_Standing)],
            Manifests    => [others => (Active   => False,
                                        Owner    => 1,
                                        Shape    => Shape_Flat,
                                        Center_X => 0,
                                        Center_Y => 0,
                                        Orient   => Orient_North)],
            Next_Slot_M  => 1);
      Ok := False;

      if Buf (1) /= Unsigned_8 (Character'Pos ('B'))
        or else Buf (2) /= Unsigned_8 (Character'Pos ('S'))
        or else Buf (3) /= Unsigned_8 (State_Version)
      then
         return;
      end if;

      Raw_Csum := Get_U32 (Buf, Buffer_Size - 3);
      if Raw_Csum /= Buffer_Checksum (Buf) then
         return;
      end if;

      Raw_Tick := Get_U32 (Buf, 5);
      Raw_Tot  := Get_U32 (Buf, 9);
      Raw_Hash := Get_U32 (Buf, 13);

      if Raw_Tick > Unsigned_32 (Max_Tick)
        or else Raw_Tot > Unsigned_32 (Total_Grain_Count'Last)
      then
         return;
      end if;

      S.Tick := Tick_Count (Raw_Tick);
      S.Total_Grains := Total_Grain_Count (Raw_Tot);

      for Y in Cell_Y loop
         pragma Loop_Invariant (P = 17 + Y * Grid_W);
         for X in Cell_X loop
            pragma Loop_Invariant (P = 17 + Y * Grid_W + X);
            if Natural (Buf (P)) > Max_Cell_Grains then
               return;
            end if;
            S.Grains (Y, X) := Grain_Count (Buf (P));
            P := P + 1;
         end loop;
      end loop;

      for Y in Cell_Y loop
         pragma Loop_Invariant (P = 17 + Cell_Count + Y * Grid_W);
         for X in Cell_X loop
            pragma Loop_Invariant (P = 17 + Cell_Count + Y * Grid_W + X);
            if Natural (Buf (P)) > Max_Cell_Grains then
               return;
            end if;
            S.Target (Y, X) := Grain_Count (Buf (P));
            P := P + 1;
         end loop;
      end loop;

      for I in Slot_Id loop
         pragma Loop_Invariant (P = 17 + 2 * Cell_Count + (I - 1) * 6);
         if Natural (Buf (P)) > Slot_Control'Pos (Slot_Control'Last)
           or else Natural (Buf (P + 1)) > Cell_X'Last
           or else Natural (Buf (P + 2)) > Cell_Y'Last
           or else Natural (Buf (P + 3)) > Cell_X'Last
           or else Natural (Buf (P + 4)) > Cell_Y'Last
           or else Natural (Buf (P + 5)) > Person_Posture'Pos (Person_Posture'Last)
         then
            return;
         end if;
         S.Slots (I) := (Control  => Slot_Control'Val (Natural (Buf (P))),
                         Pos_X    => Cell_X (Buf (P + 1)),
                         Pos_Y    => Cell_Y (Buf (P + 2)),
                         Target_X => Cell_X (Buf (P + 3)),
                         Target_Y => Cell_Y (Buf (P + 4)),
                         Posture  => Person_Posture'Val (Natural (Buf (P + 5))));
         P := P + 6;
      end loop;

      for I in Manifest_Index loop
         pragma Loop_Invariant
           (P = 17 + 2 * Cell_Count + Max_Slots * 6 + (I - 1) * 6);
         if Buf (P) > 1
           or else Natural (Buf (P + 1)) < Slot_Id'First
           or else Natural (Buf (P + 1)) > Slot_Id'Last
           or else Natural (Buf (P + 2)) > Shape_Kind'Pos (Shape_Kind'Last)
           or else Natural (Buf (P + 3)) > Cell_X'Last
           or else Natural (Buf (P + 4)) > Cell_Y'Last
           or else Natural (Buf (P + 5)) > Orientation_Kind'Pos (Orientation_Kind'Last)
         then
            return;
         end if;
         S.Manifests (I) := (Active   => Buf (P) = 1,
                             Owner    => Slot_Id (Buf (P + 1)),
                             Shape    => Shape_Kind'Val (Natural (Buf (P + 2))),
                             Center_X => Cell_X (Buf (P + 3)),
                             Center_Y => Cell_Y (Buf (P + 4)),
                             Orient   => Orientation_Kind'Val (Natural (Buf (P + 5))));
         P := P + 6;
      end loop;

      if Natural (Buf (P)) < Manifest_Index'First
        or else Natural (Buf (P)) > Manifest_Index'Last
      then
         return;
      end if;
      S.Next_Slot_M := Manifest_Index (Buf (P));

      if not State_Valid (S) then
         return;
      end if;

      if BS_Sim.State_Hash (S) /= Raw_Hash then
         return;
      end if;

      Ok := True;
   end Deserialize;

end BS_Codec;
