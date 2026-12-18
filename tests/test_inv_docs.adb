--  Plain-Ada bidirectional contract-name check:
--  Every "--  INV: Name" (or "-- INV: Name") in kern/*.ads must appear as
--  "### INV: Name" in docs/kern-vertraege.md, and vice versa.

with Ada.Text_IO;       use Ada.Text_IO;
with Ada.Directories;   use Ada.Directories;
with Ada.Command_Line;  use Ada.Command_Line;
with Ada.Strings.Fixed; use Ada.Strings.Fixed;

procedure Test_Inv_Docs is
   Max_Names : constant Positive := 256;
   Max_Len   : constant Positive := 80;

   type Name_Entry is record
      Text : String (1 .. Max_Len) := [others => ' '];
      Len  : Natural := 0;
   end record;

   type Name_List is array (1 .. Max_Names) of Name_Entry;

   Code_Names : Name_List;
   Code_Count : Natural := 0;
   Doc_Names  : Name_List;
   Doc_Count  : Natural := 0;
   Errors     : Natural := 0;

   function Is_Ident_Char (C : Character) return Boolean is
     ((C >= 'A' and then C <= 'Z')
      or else (C >= 'a' and then C <= 'z')
      or else (C >= '0' and then C <= '9')
      or else C = '_');

   function Equals (A : Name_Entry; B : Name_Entry) return Boolean is
   begin
      if A.Len /= B.Len then
         return False;
      end if;
      return A.Text (1 .. A.Len) = B.Text (1 .. B.Len);
   end Equals;

   function Contains (List : Name_List; Count : Natural; Item : Name_Entry) return Boolean is
   begin
      for I in 1 .. Count loop
         if Equals (List (I), Item) then
            return True;
         end if;
      end loop;
      return False;
   end Contains;

   procedure Add_Name
     (List   : in out Name_List;
      Count  : in out Natural;
      Raw    : String;
      Source : String)
   is
      Entry_Val : Name_Entry;
      End_Idx   : Natural := Raw'First;
   begin
      while End_Idx <= Raw'Last and then Is_Ident_Char (Raw (End_Idx)) loop
         End_Idx := End_Idx + 1;
      end loop;
      if End_Idx = Raw'First then
         Put_Line ("ERROR: empty INV name in " & Source);
         Errors := Errors + 1;
         return;
      end if;
      declare
         Tok : constant String := Raw (Raw'First .. End_Idx - 1);
      begin
         if Tok'Length > Max_Len then
            Put_Line ("ERROR: INV name too long in " & Source & ": " & Tok);
            Errors := Errors + 1;
            return;
         end if;
         Entry_Val.Len := Tok'Length;
         Entry_Val.Text (1 .. Tok'Length) := Tok;
         if Contains (List, Count, Entry_Val) then
            Put_Line ("ERROR: duplicate INV name '" & Tok & "' in " & Source);
            Errors := Errors + 1;
            return;
         end if;
         if Count >= Max_Names then
            Put_Line ("ERROR: too many INV names");
            Errors := Errors + 1;
            return;
         end if;
         Count := Count + 1;
         List (Count) := Entry_Val;
      end;
   end Add_Name;

   procedure Scan_Code_File (Path : String) is
      F    : File_Type;
      Line : String (1 .. 512);
      Last : Natural;
      Pos  : Natural;
   begin
      Open (F, In_File, Path);
      while not End_Of_File (F) loop
         Get_Line (F, Line, Last);
         declare
            S : constant String := Line (1 .. Last);
         begin
            Pos := Index (S, "INV: ");
            if Pos > 0 then
               --  Ensure it is inside an Ada comment (-- ... INV: )
               declare
                  Cmt : constant Natural := Index (S (S'First .. Pos), "--");
               begin
                  if Cmt > 0 then
                     Add_Name (Code_Names, Code_Count, S (Pos + 5 .. S'Last), Path);
                  end if;
               end;
            end if;
         end;
      end loop;
      Close (F);
   end Scan_Code_File;

   procedure Scan_Doc_File (Path : String) is
      F    : File_Type;
      Line : String (1 .. 512);
      Last : Natural;
      Tag  : constant String := "### INV: ";
   begin
      Open (F, In_File, Path);
      while not End_Of_File (F) loop
         Get_Line (F, Line, Last);
         if Last >= Tag'Length and then Line (1 .. Tag'Length) = Tag then
            Add_Name (Doc_Names, Doc_Count, Line (Tag'Length + 1 .. Last), Path);
         end if;
      end loop;
      Close (F);
   end Scan_Doc_File;

   Search : Search_Type;
   Item   : Directory_Entry_Type;
begin
   Start_Search (Search, "kern", "*.ads");
   while More_Entries (Search) loop
      Get_Next_Entry (Search, Item);
      Scan_Code_File (Full_Name (Item));
   end loop;
   End_Search (Search);

   Scan_Doc_File ("docs/kern-vertraege.md");

   if Code_Count = 0 then
      Put_Line ("ERROR: no INV contracts found in kern/*.ads");
      Errors := Errors + 1;
   end if;

   for I in 1 .. Code_Count loop
      if not Contains (Doc_Names, Doc_Count, Code_Names (I)) then
         Put_Line ("ERROR: missing in docs/kern-vertraege.md: "
                   & Code_Names (I).Text (1 .. Code_Names (I).Len));
         Errors := Errors + 1;
      end if;
   end loop;

   for I in 1 .. Doc_Count loop
      if not Contains (Code_Names, Code_Count, Doc_Names (I)) then
         Put_Line ("ERROR: missing in kern/*.ads: "
                   & Doc_Names (I).Text (1 .. Doc_Names (I).Len));
         Errors := Errors + 1;
      end if;
   end loop;

   if Errors = 0 then
      Put_Line ("inv-docs ok (" & Natural'Image (Code_Count) & " contracts matched both ways)");
      Set_Exit_Status (Success);
   else
      Put_Line ("inv-docs FAIL (" & Natural'Image (Errors) & " errors)");
      Set_Exit_Status (Failure);
   end if;
end Test_Inv_Docs;
