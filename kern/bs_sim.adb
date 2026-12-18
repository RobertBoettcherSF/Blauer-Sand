pragma SPARK_Mode (On);

with BS_Shapes; use BS_Shapes;

package body BS_Sim is

   procedure Fill_Base_Patch (S : out World_State) is
      Total : Total_Grain_Count := 0;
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

      for Y in Cell_Y loop
         pragma Loop_Invariant (Sum_Grains (S.Grains) = Total);
         pragma Loop_Invariant (Total <= Y * Grid_W * Max_Cell_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant (Sum_Grains (S.Grains) = Total);
            pragma Loop_Invariant
              (Total <= (Y * Grid_W + X) * Max_Cell_Grains);
            if In_Sand_Patch (X, Y) then
               S.Grains (Y, X) := Base_Patch_Grains;
               S.Target (Y, X) := Base_Patch_Grains;
               Total := Total + Base_Patch_Grains;
            end if;
         end loop;
      end loop;

      S.Total_Grains := Total;
      --  Prove at least one cell is in the patch: (19, 12) has DX=0, DY=0 => LHS=0 <= 23409.
      pragma Assert (In_Sand_Patch (19, 12));
      pragma Assert (S.Grains (12, 19) = Base_Patch_Grains);
      pragma Assert (S.Total_Grains >= Base_Patch_Grains);
   end Fill_Base_Patch;

   procedure Init_Empty (S : out World_State) is
   begin
      Fill_Base_Patch (S);
      S.Slots (1) := (Control  => Slot_Human,
                      Pos_X    => 19,
                      Pos_Y    => 19,
                      Target_X => 19,
                      Target_Y => 14,
                      Posture  => Posture_Standing);
   end Init_Empty;

   procedure Init_Leitmotif (S : out World_State) is
   begin
      Fill_Base_Patch (S);

      --  Three people walk up to the canyon rim and decide to sit down:
      --  two loungers together on the left, one on the right, looking at the stars.
      S.Slots (1) := (Control  => Slot_Human,
                      Pos_X    => 10,
                      Pos_Y    => 22,
                      Target_X => 12,
                      Target_Y => 13,
                      Posture  => Posture_Walking);
      S.Slots (2) := (Control  => Slot_AI,
                      Pos_X    => 18,
                      Pos_Y    => 23,
                      Target_X => 18,
                      Target_Y => 13,
                      Posture  => Posture_Walking);
      S.Slots (3) := (Control  => Slot_AI,
                      Pos_X    => 30,
                      Pos_Y    => 22,
                      Target_X => 28,
                      Target_Y => 13,
                      Posture  => Posture_Walking);

      S.Manifests (1) := (Active   => True,
                          Owner    => 1,
                          Shape    => Shape_Lounger,
                          Center_X => 12,
                          Center_Y => 13,
                          Orient   => Orient_North);
      S.Manifests (2) := (Active   => True,
                          Owner    => 2,
                          Shape    => Shape_Lounger,
                          Center_X => 18,
                          Center_Y => 13,
                          Orient   => Orient_North);
      S.Manifests (3) := (Active   => True,
                          Owner    => 3,
                          Shape    => Shape_Lounger,
                          Center_X => 28,
                          Center_Y => 13,
                          Orient   => Orient_North);
      S.Next_Slot_M := 4;

      Rebuild_Target (S.Manifests, S.Total_Grains, S.Target);
   end Init_Leitmotif;

   procedure Apply_Command (S : in out World_State; Cmd : Command) is
      Saved_Total : constant Total_Grain_Count := S.Total_Grains;
   begin
      case Cmd.Kind is
         when Cmd_Noop =>
            null;

         when Cmd_Reset_Leitmotif =>
            --  Preserve total grains by rebuilding manifestations & slots on current patch.
            S.Manifests := [others => (Active   => False,
                                       Owner    => 1,
                                       Shape    => Shape_Flat,
                                       Center_X => 0,
                                       Center_Y => 0,
                                       Orient   => Orient_North)];
            S.Slots := [others => (Control  => Slot_Empty,
                                   Pos_X    => 0,
                                   Pos_Y    => 0,
                                   Target_X => 0,
                                   Target_Y => 0,
                                   Posture  => Posture_Standing)];
            S.Slots (1) := (Control  => Slot_Human,
                            Pos_X    => 10,
                            Pos_Y    => 22,
                            Target_X => 12,
                            Target_Y => 13,
                            Posture  => Posture_Walking);
            S.Slots (2) := (Control  => Slot_AI,
                            Pos_X    => 18,
                            Pos_Y    => 23,
                            Target_X => 18,
                            Target_Y => 13,
                            Posture  => Posture_Walking);
            S.Slots (3) := (Control  => Slot_AI,
                            Pos_X    => 30,
                            Pos_Y    => 22,
                            Target_X => 28,
                            Target_Y => 13,
                            Posture  => Posture_Walking);
            S.Manifests (1) := (Active   => True,
                                Owner    => 1,
                                Shape    => Shape_Lounger,
                                Center_X => 12,
                                Center_Y => 13,
                                Orient   => Orient_North);
            S.Manifests (2) := (Active   => True,
                                Owner    => 2,
                                Shape    => Shape_Lounger,
                                Center_X => 18,
                                Center_Y => 13,
                                Orient   => Orient_North);
            S.Manifests (3) := (Active   => True,
                                Owner    => 3,
                                Shape    => Shape_Lounger,
                                Center_X => 28,
                                Center_Y => 13,
                                Orient   => Orient_North);
            S.Next_Slot_M := 4;
            Rebuild_Target (S.Manifests, Saved_Total, S.Target);

         when Cmd_Dissolve_All =>
            S.Manifests := [others => (Active   => False,
                                       Owner    => 1,
                                       Shape    => Shape_Flat,
                                       Center_X => 0,
                                       Center_Y => 0,
                                       Orient   => Orient_North)];
            S.Next_Slot_M := 1;
            for I in Slot_Id loop
               if S.Slots (I).Control /= Slot_Empty then
                  S.Slots (I).Posture := Posture_Standing;
               end if;
            end loop;
            Rebuild_Target (S.Manifests, Saved_Total, S.Target);

         when Cmd_Manifest_Shape =>
            if Cmd.Shape = Shape_Flat then
               --  Clear any manifestation near the requested point.
               for I in Manifest_Index loop
                  if S.Manifests (I).Active then
                     declare
                        DX : constant Integer :=
                          S.Manifests (I).Center_X - Cmd.Target_X;
                        DY : constant Integer :=
                          S.Manifests (I).Center_Y - Cmd.Target_Y;
                     begin
                        if DX >= -3 and then DX <= 3 and then DY >= -3 and then DY <= 3 then
                           S.Manifests (I).Active := False;
                        end if;
                     end;
                  end if;
               end loop;
            else
               declare
                  Idx : constant Manifest_Index := S.Next_Slot_M;
               begin
                  S.Manifests (Idx) := (Active   => True,
                                        Owner    => Cmd.Actor,
                                        Shape    => Cmd.Shape,
                                        Center_X => Cmd.Target_X,
                                        Center_Y => Cmd.Target_Y,
                                        Orient   => Cmd.Orient);
                  if S.Next_Slot_M < Max_Manifestations then
                     S.Next_Slot_M := S.Next_Slot_M + 1;
                  else
                     S.Next_Slot_M := 1;
                  end if;
               end;

               --  If the acting slot is active, walk toward the newly intended shape.
               if S.Slots (Cmd.Actor).Control /= Slot_Empty then
                  S.Slots (Cmd.Actor).Target_X := Cmd.Target_X;
                  S.Slots (Cmd.Actor).Target_Y := Cmd.Target_Y;
                  S.Slots (Cmd.Actor).Posture := Posture_Walking;
               end if;
            end if;
            Rebuild_Target (S.Manifests, Saved_Total, S.Target);

         when Cmd_Set_Slot =>
            S.Slots (Cmd.Actor).Control := Cmd.Control;
            if Cmd.Control = Slot_Empty then
               S.Slots (Cmd.Actor).Posture := Posture_Standing;
            else
               S.Slots (Cmd.Actor).Pos_X := Cmd.Target_X;
               S.Slots (Cmd.Actor).Pos_Y := Cmd.Target_Y;
               S.Slots (Cmd.Actor).Target_X := Cmd.Target_X;
               S.Slots (Cmd.Actor).Target_Y := Cmd.Target_Y;
               S.Slots (Cmd.Actor).Posture := Posture_Standing;
            end if;

         when Cmd_Move_Person =>
            if S.Slots (Cmd.Actor).Control /= Slot_Empty then
               S.Slots (Cmd.Actor).Target_X := Cmd.Target_X;
               S.Slots (Cmd.Actor).Target_Y := Cmd.Target_Y;
               S.Slots (Cmd.Actor).Posture := Posture_Walking;
            end if;
      end case;
   end Apply_Command;

   procedure Step (S : in out World_State) is
      --  Move grains in strict mass-conserving passes without edge pileup:
      --  1. Measure total deficit capacity this tick (at most Max_Rate per cell).
      --  2. Harvest at most that budget from surplus cells.
      --  3. Feed deficit cells from the harvested pool.
      Budget     : Total_Grain_Count := 0;
      Pool       : Total_Grain_Count := 0;
      Max_Rate   : constant Grain_Count := 3;
      Delta_Val  : Grain_Count;
      Room       : Grain_Count;
      Take       : Grain_Count;
      Give       : Grain_Count;
   begin
      --  Pass 1: measure total deficit capacity this tick.
      for Y in Cell_Y loop
         pragma Loop_Invariant (Budget <= Y * Grid_W * Max_Cell_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant (Budget <= (Y * Grid_W + X) * Max_Cell_Grains);
            if S.Grains (Y, X) < S.Target (Y, X) then
               Delta_Val := S.Target (Y, X) - S.Grains (Y, X);
               if Delta_Val > Max_Rate then
                  Delta_Val := Max_Rate;
               end if;
               Room := Max_Cell_Grains - S.Grains (Y, X);
               if Delta_Val > Room then
                  Delta_Val := Room;
               end if;
               Budget := Budget + Delta_Val;
            end if;
         end loop;
      end loop;

      --  Pass 2: harvest surplus grains up to Budget (at most Max_Rate per cell).
      for Y in Cell_Y loop
         pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
            if Pool < Budget and then S.Grains (Y, X) > S.Target (Y, X) then
               Delta_Val := S.Grains (Y, X) - S.Target (Y, X);
               if Delta_Val > Max_Rate then
                  Delta_Val := Max_Rate;
               end if;
               if Budget - Pool < Delta_Val then
                  Take := Budget - Pool;
               else
                  Take := Delta_Val;
               end if;
               S.Grains (Y, X) := S.Grains (Y, X) - Take;
               Pool := Pool + Take;
            end if;
         end loop;
      end loop;

      --  Pass 3: feed deficit cells from Pool (up to Max_Rate per cell).
      for Y in Cell_Y loop
         pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
            if Pool > 0 and then S.Grains (Y, X) < S.Target (Y, X) then
               Delta_Val := S.Target (Y, X) - S.Grains (Y, X);
               if Delta_Val > Max_Rate then
                  Delta_Val := Max_Rate;
               end if;
               Room := Max_Cell_Grains - S.Grains (Y, X);
               if Delta_Val > Room then
                  Delta_Val := Room;
               end if;
               if Pool >= Delta_Val then
                  Give := Delta_Val;
               else
                  Give := Pool;
               end if;
               S.Grains (Y, X) := S.Grains (Y, X) + Give;
               Pool := Pool - Give;
            end if;
         end loop;
      end loop;

      --  Pass 4 (fallback guarantee for proof): if any pool remains, deposit
      --  in any cell with room. Since Total_Grains <= Cell_Count * Max_Cell_Grains,
      --  Pool is guaranteed to reach 0.
      if Pool > 0 then
         for Y in Cell_Y loop
            pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
            for X in Cell_X loop
               pragma Loop_Invariant (Sum_Grains (S.Grains) + Pool = S.Total_Grains);
               if Pool > 0 and then S.Grains (Y, X) < Max_Cell_Grains then
                  Room := Max_Cell_Grains - S.Grains (Y, X);
                  if Pool >= Room then
                     Give := Room;
                  else
                     Give := Pool;
                  end if;
                  S.Grains (Y, X) := S.Grains (Y, X) + Give;
                  Pool := Pool - Give;
               end if;
            end loop;
         end loop;
      end if;

      --  Advance people (both Human and AI slots move identically).
      for I in Slot_Id loop
         if S.Slots (I).Control /= Slot_Empty then
            if S.Slots (I).Pos_X < S.Slots (I).Target_X then
               S.Slots (I).Pos_X := S.Slots (I).Pos_X + 1;
            elsif S.Slots (I).Pos_X > S.Slots (I).Target_X then
               S.Slots (I).Pos_X := S.Slots (I).Pos_X - 1;
            end if;

            if S.Slots (I).Pos_Y < S.Slots (I).Target_Y then
               S.Slots (I).Pos_Y := S.Slots (I).Pos_Y + 1;
            elsif S.Slots (I).Pos_Y > S.Slots (I).Target_Y then
               S.Slots (I).Pos_Y := S.Slots (I).Pos_Y - 1;
            end if;

            if S.Slots (I).Pos_X = S.Slots (I).Target_X
              and then S.Slots (I).Pos_Y = S.Slots (I).Target_Y
            then
               --  Once arrived at a formed lounger/bench, sit and stargaze.
               if S.Grains (S.Slots (I).Pos_Y, S.Slots (I).Pos_X) >= 20 then
                  if S.Slots (I).Posture = Posture_Sitting then
                     S.Slots (I).Posture := Posture_Stargazing;
                  elsif S.Slots (I).Posture /= Posture_Stargazing then
                     S.Slots (I).Posture := Posture_Sitting;
                  end if;
               else
                  S.Slots (I).Posture := Posture_Standing;
               end if;
            else
               S.Slots (I).Posture := Posture_Walking;
            end if;
         end if;
      end loop;

      S.Tick := S.Tick + 1;
   end Step;

   function Formation_Percent (S : World_State) return Natural is
      Need_Sum : Total_Grain_Count := 0;
      Met_Sum  : Total_Grain_Count := 0;
      Met_Cell : Grain_Count;
   begin
      for Y in Cell_Y loop
         pragma Loop_Invariant (Met_Sum <= Need_Sum);
         pragma Loop_Invariant
           (Need_Sum <= Y * Grid_W * Max_Cell_Grains);
         for X in Cell_X loop
            pragma Loop_Invariant (Met_Sum <= Need_Sum);
            pragma Loop_Invariant
              (Need_Sum <= (Y * Grid_W + X) * Max_Cell_Grains);
            Need_Sum := Need_Sum + S.Target (Y, X);
            if S.Grains (Y, X) <= S.Target (Y, X) then
               Met_Cell := S.Grains (Y, X);
            else
               Met_Cell := S.Target (Y, X);
            end if;
            Met_Sum := Met_Sum + Met_Cell;
         end loop;
      end loop;

      if Need_Sum = 0 then
         return 100;
      else
         return Natural ((Long_Long_Integer (Met_Sum) * 100) / Long_Long_Integer (Need_Sum));
      end if;
   end Formation_Percent;

   function Mix (H : Unsigned_32; V : Unsigned_32) return Unsigned_32 is
   begin
      return (H xor V) * 16#0100_0193#;
   end Mix;

   function State_Hash (S : World_State) return Unsigned_32 is
      H : Unsigned_32 := 16#811C_9DC5#;
   begin
      H := Mix (H, Unsigned_32 (S.Version));
      H := Mix (H, Unsigned_32 (S.Tick));
      H := Mix (H, Unsigned_32 (S.Total_Grains));
      for Y in Cell_Y loop
         for X in Cell_X loop
            H := Mix (H, Unsigned_32 (S.Grains (Y, X)));
            H := Mix (H, Unsigned_32 (S.Target (Y, X)));
         end loop;
      end loop;
      for I in Slot_Id loop
         H := Mix (H, Unsigned_32 (Slot_Control'Pos (S.Slots (I).Control)));
         H := Mix (H, Unsigned_32 (S.Slots (I).Pos_X));
         H := Mix (H, Unsigned_32 (S.Slots (I).Pos_Y));
         H := Mix (H, Unsigned_32 (S.Slots (I).Target_X));
         H := Mix (H, Unsigned_32 (S.Slots (I).Target_Y));
         H := Mix (H, Unsigned_32 (Person_Posture'Pos (S.Slots (I).Posture)));
      end loop;
      for I in Manifest_Index loop
         H := Mix (H, (if S.Manifests (I).Active then 1 else 0));
         H := Mix (H, Unsigned_32 (S.Manifests (I).Owner));
         H := Mix (H, Unsigned_32 (Shape_Kind'Pos (S.Manifests (I).Shape)));
         H := Mix (H, Unsigned_32 (S.Manifests (I).Center_X));
         H := Mix (H, Unsigned_32 (S.Manifests (I).Center_Y));
         H := Mix (H, Unsigned_32 (Orientation_Kind'Pos (S.Manifests (I).Orient)));
      end loop;
      return H;
   end State_Hash;

end BS_Sim;
