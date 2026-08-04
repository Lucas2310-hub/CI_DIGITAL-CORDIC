`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_fifo extends uvm_tlm_fifo #(cordic_item);
    `uvm_component_utils(cordic_fifo)

    function new(string name = "cordic_fifo", uvm_component parent = null);
        super.new(name, parent, 10);
    endfunction
endclass
