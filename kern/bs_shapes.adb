pragma SPARK_Mode (On);

package body BS_Shapes is

   function Shape_Height
     (Shape  : Shape_Kind;
      DX     : Integer;
      DY     : Integer;
      Orient : Orientation_Kind) return Grain_Count
   is
      RX : Integer;
      RY : Integer;
      AX : Natural;
      AY : Natural;
   begin
      if DX = Integer'First or else DY = Integer'First then
         return 0;
      end if;

      --  Rotate local offsets according to orientation.
      case Orient is
         when Orient_North =>
            RX := DX;
            RY := DY;
         when Orient_East =>
            RX := DY;
            RY := -DX;
         when Orient_South =>
            RX := -DX;
            RY := -DY;
         when Orient_West =>
            RX := -DY;
            RY := DX;
      end case;

      AX := abs RX;
      AY := abs RY;

      case Shape is
         when Shape_Flat =>
            return 0;

         when Shape_Lounger =>
            --  Sculpted pool-style lounger: width 5 (RX in -2..2), length 7 (RY in -3..3).
            --  Facing North (toward the canyon/stars at low Y):
            --  Backrest rises at RY = +2..+3, seat dip at RY = 0..+1,
            --  knee wave at RY = -1, footrest at RY = -3..-2.
            if AX > 2 or else AY > 3 then
               return 0;
            end if;
            declare
               Edge_Factor : constant Natural := (if AX = 2 then 2 else 3);
               Profile     : Natural;
            begin
               if RY = 3 then
                  Profile := 34;
               elsif RY = 2 then
                  Profile := 28;
               elsif RY = 1 then
                  Profile := 16;
               elsif RY = 0 then
                  Profile := 14;
               elsif RY = -1 then
                  Profile := 20;
               elsif RY = -2 then
                  Profile := 14;
               else
                  Profile := 10;
               end if;
               return Grain_Count ((Profile * Edge_Factor) / 3);
            end;

         when Shape_Bench =>
            --  Long canyon-view bench: RX in -4..4, RY in -1..1.
            if AX > 4 or else AY > 1 then
               return 0;
            end if;
            if RY = 1 then
               return 28;
            elsif RY = 0 then
               return 18;
            else
               return 14;
            end if;

         when Shape_Table =>
            --  Low communal table: RX in -2..2, RY in -2..2.
            if AX > 2 or else AY > 2 then
               return 0;
            end if;
            if AX <= 1 and then AY <= 1 then
               return 24;
            else
               return 18;
            end if;

         when Shape_Shelter =>
            --  Curved stargazer windbreak / half-dome arch: radius 4.
            if AX > 4 or else AY > 4 then
               return 0;
            end if;
            declare
               D2 : constant Natural := AX * AX + AY * AY;
            begin
               if D2 <= 16 and then D2 >= 6 and then RY >= -1 then
                  return 36;
               elsif D2 < 6 then
                  return 6;
               else
                  return 0;
               end if;
            end;

         when Shape_Wall =>
            --  Low sculpted rim wall: RX in -5..5, RY in -1..1.
            if AX > 5 or else AY > 1 then
               return 0;
            end if;
            if AY = 0 then
               return 38;
            else
               return 20;
            end if;
      end case;
   end Shape_Height;

   procedure Rebuild_Target
     (Manifests    : Manifest_Array;
      Total_Budget : Total_Grain_Count;
      Target       : out Grain_Grid)
   is
      Raw         : Grain_Grid;
      Raw_Sum     : Total_Grain_Count;
      Patch_Cells : Natural := 0;
      Excess      : Natural;
      Cut         : Natural;
      Leftover    : Natural;
      Base_Share  : Natural;
      Add_Amt     : Natural;
      Room        : Grain_Count;
   begin
      --  Pass 1: compute pure shape reliefs above the flat sand bed.
      for Y in Cell_Y loop
         for X in Cell_X loop
            if In_Sand_Patch (X, Y) then
               Patch_Cells := Patch_Cells + 1;
            end if;
            declare
               Best : Grain_Count := 0;
               H    : Grain_Count;
            begin
               for I in Manifest_Index loop
                  if Manifests (I).Active and then Manifests (I).Shape /= Shape_Flat then
                     H := Shape_Height
                       (Shape  => Manifests (I).Shape,
                        DX     => X - Manifests (I).Center_X,
                        DY     => Y - Manifests (I).Center_Y,
                        Orient => Manifests (I).Orient);
                     if H > Best then
                        Best := H;
                     end if;
                  end if;
               end loop;
               Raw (Y, X) := Best;
            end;
         end loop;
      end loop;

      Raw_Sum := Sum_Grains (Raw);

      --  Pass 2: if shape reliefs alone exceed Total_Budget, trim to budget.
      if Raw_Sum > Total_Budget then
         Excess := Raw_Sum - Total_Budget;
         for Y in Cell_Y loop
            pragma Loop_Invariant (Sum_Grains (Raw) = Total_Budget + Excess);
            for X in Cell_X loop
               pragma Loop_Invariant (Sum_Grains (Raw) = Total_Budget + Excess);
               if Excess > 0 and then Raw (Y, X) > 0 then
                  if Raw (Y, X) >= Excess then
                     Cut := Excess;
                  else
                     Cut := Raw (Y, X);
                  end if;
                  Raw (Y, X) := Raw (Y, X) - Cut;
                  Excess := Excess - Cut;
               end if;
            end loop;
         end loop;
      elsif Raw_Sum < Total_Budget and then Patch_Cells > 0 then
         --  Pass 3: spread remaining grains evenly across the blue sand patch
         --  so the surrounding sand bed stays smooth and flat.
         Leftover := Total_Budget - Raw_Sum;
         Base_Share := Leftover / Patch_Cells;
         for Y in Cell_Y loop
            pragma Loop_Invariant (Sum_Grains (Raw) + Leftover = Total_Budget);
            for X in Cell_X loop
               pragma Loop_Invariant (Sum_Grains (Raw) + Leftover = Total_Budget);
               if Leftover > 0 and then In_Sand_Patch (X, Y)
                 and then Raw (Y, X) < Max_Cell_Grains
               then
                  Room := Max_Cell_Grains - Raw (Y, X);
                  Add_Amt := Base_Share;
                  if Add_Amt > Leftover then
                     Add_Amt := Leftover;
                  end if;
                  if Add_Amt > Room then
                     Add_Amt := Room;
                  end if;
                  Raw (Y, X) := Raw (Y, X) + Add_Amt;
                  Leftover := Leftover - Add_Amt;
               end if;
            end loop;
         end loop;

         --  Spread any small remainder 1 grain per patch cell.
         for Y in Cell_Y loop
            pragma Loop_Invariant (Sum_Grains (Raw) + Leftover = Total_Budget);
            for X in Cell_X loop
               pragma Loop_Invariant (Sum_Grains (Raw) + Leftover = Total_Budget);
               if Leftover > 0 and then In_Sand_Patch (X, Y)
                 and then Raw (Y, X) < Max_Cell_Grains
               then
                  Raw (Y, X) := Raw (Y, X) + 1;
                  Leftover := Leftover - 1;
               end if;
            end loop;
         end loop;
      end if;

      Target := Raw;
   end Rebuild_Target;

end BS_Shapes;
