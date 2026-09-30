`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_agent_config extends uvm_object;
   `uvm_object_utils(cordic_agent_config)

   // Largura da palavra do DUT
   int unsigned width;
   // Modo do cordic
   bit pipeline_mode;
      
   // Interface virtual
   virtual hiperbolic_cordic_param_if vif;

   function new(string name = "cordic_agent_config");
      super.new(name);
      width = 32;           // default
      pipeline_mode = 0;    // default
      vif = null;
   endfunction
endclass
