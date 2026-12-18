--  Blauer Sand: pure target-heightfield generator for manifested shapes.

pragma SPARK_Mode (On);

with BS_Types; use BS_Types;

package BS_Shapes is

   --  INV: Shape_Contribution_Bounded
   function Shape_Height
     (Shape  : Shape_Kind;
      DX     : Integer;
      DY     : Integer;
      Orient : Orientation_Kind) return Grain_Count
     with Post => Shape_Height'Result <= Max_Cell_Grains;

   --  INV: Target_Conserves_Budget
   procedure Rebuild_Target
     (Manifests    : Manifest_Array;
      Total_Budget : Total_Grain_Count;
      Target       : out Grain_Grid)
     with Post => Sum_Grains (Target) <= Total_Budget;

end BS_Shapes;
