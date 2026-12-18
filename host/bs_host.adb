with BS_Types; use BS_Types;
with BS_Sim;
with BS_Codec; use BS_Codec;

package body BS_Host is

   World       : World_State;
   Initialized : Boolean := False;
   Host_Buf    : State_Buffer := [others => 0];

   procedure Ensure_Init is
   begin
      if not Initialized then
         BS_Sim.Init_Leitmotif (World);
         Initialized := True;
      end if;
   end Ensure_Init;

   procedure Init_Leitmotif is
   begin
      BS_Sim.Init_Leitmotif (World);
      Initialized := True;
   end Init_Leitmotif;

   procedure Init_Empty is
   begin
      BS_Sim.Init_Empty (World);
      Initialized := True;
   end Init_Empty;

   function Step_Ticks (Count : Integer) return Integer is
   begin
      Ensure_Init;
      if Count < 0 or else Count > Max_Tick - World.Tick then
         return 0;
      end if;
      for I in 1 .. Count loop
         BS_Sim.Step (World);
      end loop;
      return 1;
   end Step_Ticks;

   function Cmd_Manifest
     (Actor  : Integer;
      Shape  : Integer;
      X      : Integer;
      Y      : Integer;
      Orient : Integer) return Integer
   is
      Cmd : Command;
   begin
      Ensure_Init;
      if Actor < Slot_Id'First or else Actor > Slot_Id'Last
        or else Shape < 0 or else Shape > Shape_Kind'Pos (Shape_Kind'Last)
        or else X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
        or else Orient < 0 or else Orient > Orientation_Kind'Pos (Orientation_Kind'Last)
      then
         return 0;
      end if;
      Cmd := (Kind     => Cmd_Manifest_Shape,
              Actor    => Slot_Id (Actor),
              Shape    => Shape_Kind'Val (Shape),
              Target_X => Cell_X (X),
              Target_Y => Cell_Y (Y),
              Orient   => Orientation_Kind'Val (Orient),
              Control  => Slot_Empty);
      BS_Sim.Apply_Command (World, Cmd);
      return 1;
   end Cmd_Manifest;

   function Cmd_Dissolve return Integer is
      Cmd : constant Command := (Kind => Cmd_Dissolve_All, others => <>);
   begin
      Ensure_Init;
      BS_Sim.Apply_Command (World, Cmd);
      return 1;
   end Cmd_Dissolve;

   function Cmd_Reset_Leitmotif return Integer is
      Cmd : constant Command := (Kind => Cmd_Reset_Leitmotif, others => <>);
   begin
      Ensure_Init;
      BS_Sim.Apply_Command (World, Cmd);
      return 1;
   end Cmd_Reset_Leitmotif;

   function Cmd_Set_Slot
     (Actor   : Integer;
      Control : Integer;
      X       : Integer;
      Y       : Integer) return Integer
   is
      Cmd : Command;
   begin
      Ensure_Init;
      if Actor < Slot_Id'First or else Actor > Slot_Id'Last
        or else Control < 0 or else Control > Slot_Control'Pos (Slot_Control'Last)
        or else X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
      then
         return 0;
      end if;
      Cmd := (Kind     => Cmd_Set_Slot,
              Actor    => Slot_Id (Actor),
              Shape    => Shape_Flat,
              Target_X => Cell_X (X),
              Target_Y => Cell_Y (Y),
              Orient   => Orient_North,
              Control  => Slot_Control'Val (Control));
      BS_Sim.Apply_Command (World, Cmd);
      return 1;
   end Cmd_Set_Slot;

   function Cmd_Move_Person
     (Actor : Integer;
      X     : Integer;
      Y     : Integer) return Integer
   is
      Cmd : Command;
   begin
      Ensure_Init;
      if Actor < Slot_Id'First or else Actor > Slot_Id'Last
        or else X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
      then
         return 0;
      end if;
      Cmd := (Kind     => Cmd_Move_Person,
              Actor    => Slot_Id (Actor),
              Shape    => Shape_Flat,
              Target_X => Cell_X (X),
              Target_Y => Cell_Y (Y),
              Orient   => Orient_North,
              Control  => Slot_Empty);
      BS_Sim.Apply_Command (World, Cmd);
      return 1;
   end Cmd_Move_Person;

   function Get_Grid_W return Integer is (Grid_W);
   function Get_Grid_H return Integer is (Grid_H);
   function Get_Max_Slots return Integer is (Max_Slots);
   function Get_Max_Manifests return Integer is (Max_Manifestations);

   function Get_Tick return Integer is
   begin
      Ensure_Init;
      return World.Tick;
   end Get_Tick;

   function Get_Total_Grains return Integer is
   begin
      Ensure_Init;
      return World.Total_Grains;
   end Get_Total_Grains;

   function Get_Formation_Pct return Integer is
   begin
      Ensure_Init;
      return BS_Sim.Formation_Percent (World);
   end Get_Formation_Pct;

   function Get_Hash return Unsigned_32 is
   begin
      Ensure_Init;
      return BS_Sim.State_Hash (World);
   end Get_Hash;

   function Get_Grain (X : Integer; Y : Integer) return Integer is
   begin
      Ensure_Init;
      if X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
      then
         return -1;
      end if;
      return World.Grains (Cell_Y (Y), Cell_X (X));
   end Get_Grain;

   function Get_Target (X : Integer; Y : Integer) return Integer is
   begin
      Ensure_Init;
      if X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
      then
         return -1;
      end if;
      return World.Target (Cell_Y (Y), Cell_X (X));
   end Get_Target;

   function Is_In_Patch (X : Integer; Y : Integer) return Integer is
   begin
      if X < Cell_X'First or else X > Cell_X'Last
        or else Y < Cell_Y'First or else Y > Cell_Y'Last
      then
         return 0;
      end if;
      return (if In_Sand_Patch (Cell_X (X), Cell_Y (Y)) then 1 else 0);
   end Is_In_Patch;

   function Get_Slot_Control (Slot : Integer) return Integer is
   begin
      Ensure_Init;
      if Slot < Slot_Id'First or else Slot > Slot_Id'Last then
         return -1;
      end if;
      return Slot_Control'Pos (World.Slots (Slot_Id (Slot)).Control);
   end Get_Slot_Control;

   function Get_Slot_X (Slot : Integer) return Integer is
   begin
      Ensure_Init;
      if Slot < Slot_Id'First or else Slot > Slot_Id'Last then
         return -1;
      end if;
      return World.Slots (Slot_Id (Slot)).Pos_X;
   end Get_Slot_X;

   function Get_Slot_Y (Slot : Integer) return Integer is
   begin
      Ensure_Init;
      if Slot < Slot_Id'First or else Slot > Slot_Id'Last then
         return -1;
      end if;
      return World.Slots (Slot_Id (Slot)).Pos_Y;
   end Get_Slot_Y;

   function Get_Slot_Posture (Slot : Integer) return Integer is
   begin
      Ensure_Init;
      if Slot < Slot_Id'First or else Slot > Slot_Id'Last then
         return -1;
      end if;
      return Person_Posture'Pos (World.Slots (Slot_Id (Slot)).Posture);
   end Get_Slot_Posture;

   function Get_Manifest_Active (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return (if World.Manifests (Manifest_Index (Idx)).Active then 1 else 0);
   end Get_Manifest_Active;

   function Get_Manifest_Shape (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return Shape_Kind'Pos (World.Manifests (Manifest_Index (Idx)).Shape);
   end Get_Manifest_Shape;

   function Get_Manifest_X (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return World.Manifests (Manifest_Index (Idx)).Center_X;
   end Get_Manifest_X;

   function Get_Manifest_Y (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return World.Manifests (Manifest_Index (Idx)).Center_Y;
   end Get_Manifest_Y;

   function Get_Manifest_Orient (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return Orientation_Kind'Pos (World.Manifests (Manifest_Index (Idx)).Orient);
   end Get_Manifest_Orient;

   function Get_Manifest_Owner (Idx : Integer) return Integer is
   begin
      Ensure_Init;
      if Idx < Manifest_Index'First or else Idx > Manifest_Index'Last then
         return -1;
      end if;
      return World.Manifests (Manifest_Index (Idx)).Owner;
   end Get_Manifest_Owner;

   function Serialize_State return Integer is
   begin
      Ensure_Init;
      BS_Codec.Serialize (World, Host_Buf);
      return Buffer_Size;
   end Serialize_State;

   function Get_Buf_Byte (Idx : Integer) return Integer is
   begin
      if Idx < Byte_Index'First or else Idx > Byte_Index'Last then
         return -1;
      end if;
      return Integer (Host_Buf (Byte_Index (Idx)));
   end Get_Buf_Byte;

   function Set_Buf_Byte (Idx : Integer; Val : Integer) return Integer is
   begin
      if Idx < Byte_Index'First or else Idx > Byte_Index'Last
        or else Val < 0 or else Val > 255
      then
         return 0;
      end if;
      Host_Buf (Byte_Index (Idx)) := Unsigned_8 (Val);
      return 1;
   end Set_Buf_Byte;

   function Deserialize_State return Integer is
      Loaded : World_State;
      Ok     : Boolean;
   begin
      BS_Codec.Deserialize (Host_Buf, Loaded, Ok);
      if not Ok then
         return 0;
      end if;
      World := Loaded;
      Initialized := True;
      return 1;
   end Deserialize_State;

end BS_Host;
