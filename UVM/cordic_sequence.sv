`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_sequence extends uvm_sequence #(cordic_item);
    `uvm_object_utils(cordic_sequence)
    `uvm_declare_p_sequencer(cordic_sequencer)
    
    rand int num_transactions = 100;

    // Seleção do algoritmo (0: hiperbólico, 1: circular)
    bit default_mode = 0;
    bit mixed_modes = 0;

    function new(string name = "cordic_sequence");
        super.new(name);
    endfunction

    virtual task body();
        cordic_item trans_item;
        bit selected_mode;

        for (int i = 0; i < num_transactions; i++) begin
            trans_item = cordic_item::type_id::create($sformatf("cordic_item%0d", i));

            // A configuração precisa estar no item antes de randomize(),
            // pois pre_randomize() calcula os domínios válidos com ela.
            trans_item.cfg   = p_sequencer.cfg;
            trans_item.width = p_sequencer.cfg.width;

            // Modo fixo ou alternado, mantendo os demais campos aleatórios.
            selected_mode = mixed_modes ? bit'(i % 2) : default_mode;

            if (!trans_item.randomize() with {
                mode == local::selected_mode;
            })
                `uvm_fatal("SEQ", "Falha na randomização")

            `uvm_info("SEQ",
                $sformatf("Gerado: %s", trans_item.convert2string()),
                UVM_LOW)

            start_item(trans_item);
            finish_item(trans_item);

            trans_item.cordic_coverage.sample();
        end
    endtask

endclass
