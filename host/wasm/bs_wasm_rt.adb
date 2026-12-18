package body BS_Wasm_Rt is

   procedure JS_Trap (Line : Integer)
     with Import, Convention => C, External_Name => "bs_js_trap", No_Return;

   procedure Last_Chance_Handler
     (Msg  : System.Address;
      Line : Integer)
   is
      pragma Unreferenced (Msg);
   begin
      JS_Trap (Line);
   end Last_Chance_Handler;

end BS_Wasm_Rt;
