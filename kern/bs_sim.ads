--  Blauer Sand: deterministic simulation engine.
--  Blue sand grains migrate smoothly from surplus cells to deficit cells to
--  manifest whatever shapes people intend, while strictly conserving total mass.

pragma SPARK_Mode (On);

with Interfaces; use Interfaces;
with BS_Types;   use BS_Types;

package BS_Sim is

   --  INV: Init_Patch_Valid
   procedure Init_Empty (S : out World_State)
     with Post => State_Valid (S) and then S.Tick = 0 and then S.Total_Grains > 0;

   --  INV: Leitmotif_Scene_Configured
   procedure Init_Leitmotif (S : out World_State)
     with Post =>
       State_Valid (S)
       and then S.Tick = 0
       and then S.Slots (1).Control = Slot_Human
       and then S.Slots (2).Control = Slot_AI
       and then S.Slots (3).Control = Slot_AI
       and then S.Manifests (1).Active
       and then S.Manifests (2).Active
       and then S.Manifests (3).Active
       and then S.Manifests (1).Shape = Shape_Lounger
       and then S.Manifests (2).Shape = Shape_Lounger
       and then S.Manifests (3).Shape = Shape_Lounger;

   --  INV: Command_Preserves_Validity
   procedure Apply_Command (S : in out World_State; Cmd : Command)
     with Pre  => State_Valid (S),
          Post => State_Valid (S) and then S.Total_Grains = S.Total_Grains'Old;

   --  INV: Step_Conserves_Grains
   procedure Step (S : in out World_State)
     with Pre  => State_Valid (S) and then S.Tick < Max_Tick,
          Post => State_Valid (S)
                  and then S.Total_Grains = S.Total_Grains'Old
                  and then S.Tick = S.Tick'Old + 1;

   --  INV: Formation_Progress_Bounded
   function Formation_Percent (S : World_State) return Natural
     with Pre  => State_Valid (S),
          Post => Formation_Percent'Result <= 100;

   --  INV: Deterministic_State_Hash
   function State_Hash (S : World_State) return Unsigned_32;

end BS_Sim;
