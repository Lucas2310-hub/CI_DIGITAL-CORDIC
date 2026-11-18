`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_monitor extends uvm_monitor;
    `uvm_component_utils(cordic_monitor)

    virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)) vif;
    uvm_analysis_port #(cordic_item) item_collected_port;
    cordic_agent_config cfg;

    cordic_item pending_trans;
    cordic_item pending_queue[$];

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual hiperbolic_cordic_param_if #(.WIDTH(`WIDTH)))::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set")

        if (!uvm_config_db#(cordic_agent_config)::get(this, "", "agent_cfg", cfg))
            `uvm_fatal("NOCFG", "Agent config not set")
    endfunction

    // Registra os operandos presentes na interface.
    function automatic cordic_item capture_input();
        cordic_item t;
        t = cordic_item::type_id::create("t");
        t.width = cfg.width;
        t.mode  = vif.mode;
        t.x     = vif.x;
        t.y     = vif.y;
        t.z     = vif.z;
        return t;
    endfunction

    // Completa e publica uma transacao para o scoreboard.
    function void publish_result(cordic_item t);
        t.z_res = vif.z_res;
        item_collected_port.write(t);

        `uvm_info("MON",
            $sformatf("Monitored: %s", t.convert2string()),
            UVM_MEDIUM)
    endfunction

    virtual task run_phase(uvm_phase phase);
        bit prev_fin;
        cordic_item t;
        int unsigned input_count = 0;
        int unsigned output_count = 0;

        prev_fin = 0;

        forever begin
            // Amostra os sinais existentes antes das atualizacoes da borda.
            // Evita capturar os novos estimulos dirigidos pelo clocking block
            // na mesma borda em que o DUT aceita os estimulos anteriores.
            @(posedge vif.clk);

            if (vif.rst) begin
                prev_fin = 0;
                pending_trans = null;
                pending_queue.delete();
                continue;
            end

            if (cfg.pipeline_mode) begin
                // Em pipeline, start identifica cada entrada valida.
                if (vif.start === 1'b1) begin
                    pending_queue.push_back(capture_input());
                    input_count++;
                end

                // finished e o start atrasado pelo datapath.
                // Portanto, pode ficar alto em ciclos consecutivos.
                if (vif.finished === 1'b1) begin
                    if (pending_queue.size() == 0) begin
                        `uvm_error("MON", "finished sem transacao pendente")
                    end
                    else begin
                        t = pending_queue.pop_front();
                        publish_result(t);
                        output_count++;
                    end
                end
            end
            else begin
                // FSM: uma entrada por operacao.
                if (vif.start === 1'b1)
                    pending_trans = capture_input();

                // A FSM usa a borda de subida de finished.
                if ((vif.finished === 1'b1) && !prev_fin) begin
                    if (pending_trans == null) begin
                        `uvm_error("MON", "finished sem transacao FSM pendente")
                    end
                    else begin
                        publish_result(pending_trans);
                        pending_trans = null;
                    end
                end
            end

            prev_fin = (vif.finished === 1'b1);
        end
    endtask

endclass
