--  Minimal WASM last-chance handler for AdaWebPack builds.

with System;

package BS_Wasm_Rt is

   procedure Last_Chance_Handler
     (Msg  : System.Address;
      Line : Integer)
     with Export, Convention => C, External_Name => "__gnat_last_chance_handler",
          No_Return;

end BS_Wasm_Rt;
