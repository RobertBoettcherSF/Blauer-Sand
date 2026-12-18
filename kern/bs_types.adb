pragma SPARK_Mode (On);

package body BS_Types is

   function In_Sand_Patch (X : Cell_X; Y : Cell_Y) return Boolean is
      --  Elliptical blue-sand patch near the canyon rim.
      --  Center (19, 12), horizontal radius 17, vertical radius 9.
      DX : constant Integer := X - 19;
      DY : constant Integer := Y - 12;
      --  (DX/17)^2 + (DY/9)^2 <= 1  <=>  DX^2 * 81 + DY^2 * 289 <= 23409
      LHS : constant Integer := (DX * DX * 81) + (DY * DY * 289);
   begin
      return LHS <= 23409;
   end In_Sand_Patch;

   function Sum_Grains (G : Grain_Grid) return Total_Grain_Count is
      Acc : Total_Grain_Count := 0;
   begin
      for Y in Cell_Y loop
         pragma Loop_Invariant
           (Acc <= Y * Grid_W * Max_Cell_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant
              (Acc <= (Y * Grid_W + X) * Max_Cell_Grains);
            Acc := Acc + G (Y, X);
         end loop;
      end loop;
      return Acc;
   end Sum_Grains;

end BS_Types;
