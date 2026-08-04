`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_sequence extends uvm_sequence #(cordic_item);
    `uvm_object_utils(cordic_sequence)
    `uvm_declare_p_sequencer(cordic_sequencer)
    
    rand int num_transactions = 100;

    function new(string name = "cordic_sequence");
        super.new(name);
    endfunction

    virtual task body();
        cordic_item trans_item;

        for (int i = 0; i < num_transactions; i++) begin
            trans_item = cordic_item::type_id::create($sformatf("cordic_item%0d", i));
            trans_item.width = p_sequencer.cfg.width;

            if (!trans_item.randomize())
                `uvm_error("SEQ", "Falha na randomização")

            `uvm_info("SEQ", $sformatf("Gerado: %s", trans_item.convert2string()), UVM_LOW)

            start_item(trans_item);
            finish_item(trans_item);


            trans_item.cordic_coverage.sample();
        end
    endtask

endclass

