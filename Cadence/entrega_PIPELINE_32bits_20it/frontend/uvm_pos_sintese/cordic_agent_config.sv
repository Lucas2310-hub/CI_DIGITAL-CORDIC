`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_agent_config extends uvm_object;
   `uvm_object_utils(cordic_agent_config)

   // Largura da palavra do DUT
   int unsigned width;
   // Iterações do CORDIC
   int unsigned iterations;
   // Modo do cordic
   bit pipeline_mode;
   
   // Configuração do ponto fixo
   int unsigned iw;
   int unsigned fw;

   // Interface virtual
   virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)) vif;

   function new(string name = "cordic_agent_config");
      super.new(name);
      vif = null;
   endfunction

   function void load_plusargs();
      int value;

      if (!$value$plusargs("IW=%d", value))
         `uvm_fatal("CFG", "Plusarg IW nao informado")
      iw = value;

      if (!$value$plusargs("FW=%d", value))
         `uvm_fatal("CFG", "Plusarg FW nao informado")
      fw = value;
   endfunction

endclass
