--  Blauer Sand: core types, grid bounds, player slots, and commands.
--  Design follows S-023: 1..6 interchangeable AI/human slots, deterministic
--  versioned state, and a single command path for local, network, and replay.

pragma SPARK_Mode (On);

package BS_Types is

   --  INV: State_Version_Positive
   State_Version : constant Positive := 1;

   --  INV: Grid_Dimensions_Valid
   Grid_W : constant Positive := 40;
   Grid_H : constant Positive := 24;
   Cell_Count : constant Positive := Grid_W * Grid_H;

   subtype Cell_X is Natural range 0 .. Grid_W - 1;
   subtype Cell_Y is Natural range 0 .. Grid_H - 1;

   --  INV: Grain_Height_Bounded
   Max_Cell_Grains : constant Natural := 120;
   subtype Grain_Count is Natural range 0 .. Max_Cell_Grains;
   subtype Total_Grain_Count is Natural range 0 .. Cell_Count * Max_Cell_Grains;

   --  INV: Patch_Base_Grain_Depth
   Base_Patch_Grains : constant Grain_Count := 24;

   type Grain_Grid is array (Cell_Y, Cell_X) of Grain_Count;

   --  INV: Player_Slot_Range
   Max_Slots : constant Positive := 6;
   subtype Slot_Id is Positive range 1 .. Max_Slots;

   type Slot_Control is (Slot_Empty, Slot_Human, Slot_AI);

   type Person_Posture is (Posture_Walking, Posture_Standing, Posture_Sitting, Posture_Stargazing);

   --  Open command shape catalogue; new shapes can be added at the end.
   type Shape_Kind is
     (Shape_Flat,
      Shape_Lounger,
      Shape_Bench,
      Shape_Table,
      Shape_Shelter,
      Shape_Wall);

   type Orientation_Kind is (Orient_North, Orient_East, Orient_South, Orient_West);

   --  INV: Manifestation_Capacity
   Max_Manifestations : constant Positive := 12;
   subtype Manifest_Index is Positive range 1 .. Max_Manifestations;

   type Manifestation is record
      Active   : Boolean := False;
      Owner    : Slot_Id := 1;
      Shape    : Shape_Kind := Shape_Flat;
      Center_X : Cell_X := 0;
      Center_Y : Cell_Y := 0;
      Orient   : Orientation_Kind := Orient_North;
   end record;

   type Manifest_Array is array (Manifest_Index) of Manifestation;

   type Person_Slot is record
      Control  : Slot_Control := Slot_Empty;
      Pos_X    : Cell_X := 0;
      Pos_Y    : Cell_Y := 0;
      Target_X : Cell_X := 0;
      Target_Y : Cell_Y := 0;
      Posture  : Person_Posture := Posture_Standing;
   end record;

   type Slot_Array is array (Slot_Id) of Person_Slot;

   type Command_Kind is
     (Cmd_Noop,
      Cmd_Reset_Leitmotif,
      Cmd_Dissolve_All,
      Cmd_Manifest_Shape,
      Cmd_Set_Slot,
      Cmd_Move_Person);

   type Command is record
      Kind     : Command_Kind := Cmd_Noop;
      Actor    : Slot_Id := 1;
      Shape    : Shape_Kind := Shape_Flat;
      Target_X : Cell_X := 0;
      Target_Y : Cell_Y := 0;
      Orient   : Orientation_Kind := Orient_North;
      Control  : Slot_Control := Slot_Empty;
   end record;

   --  INV: Tick_Counter_Monotonic
   Max_Tick : constant Natural := 1_000_000_000;
   subtype Tick_Count is Natural range 0 .. Max_Tick;

   type World_State is record
      Version      : Positive := State_Version;
      Tick         : Tick_Count := 0;
      Total_Grains : Total_Grain_Count := 0;
      Grains       : Grain_Grid := [others => [others => 0]];
      Target       : Grain_Grid := [others => [others => 0]];
      Slots        : Slot_Array := [others => (Control  => Slot_Empty,
                                               Pos_X    => 0,
                                               Pos_Y    => 0,
                                               Target_X => 0,
                                               Target_Y => 0,
                                               Posture  => Posture_Standing)];
      Manifests    : Manifest_Array := [others => (Active   => False,
                                                   Owner    => 1,
                                                   Shape    => Shape_Flat,
                                                   Center_X => 0,
                                                   Center_Y => 0,
                                                   Orient   => Orient_North)];
      Next_Slot_M  : Manifest_Index := 1;
   end record;

   --  INV: Patch_Mask_Geometry
   function In_Sand_Patch (X : Cell_X; Y : Cell_Y) return Boolean;

   --  INV: Grid_Sum_Exact
   function Sum_Grains (G : Grain_Grid) return Total_Grain_Count;

   --  INV: World_State_Valid
   function State_Valid (S : World_State) return Boolean is
     (S.Version = State_Version
      and then Sum_Grains (S.Grains) = S.Total_Grains
      and then Sum_Grains (S.Target) <= S.Total_Grains);

end BS_Types;
