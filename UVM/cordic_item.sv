`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_item extends uvm_sequence_item;
    `uvm_object_utils(cordic_item)

    localparam int MAX_WIDTH = 32;

    cordic_agent_config cfg;
    int unsigned width;

    rand bit mode; // 0: hyperbolic, 1: circular
    rand logic [2:0] decimal;
    rand logic [MAX_WIDTH-5:0] frac;

    logic [MAX_WIDTH-1:0] x;
    logic [MAX_WIDTH-1:0] y;
    logic [MAX_WIDTH-1:0] z;
    logic [MAX_WIDTH-1:0] z_res;

    int quartil;

    // Covergroup
    covergroup cordic_coverage with function sample();
        coverpoint mode {
            bins hyperbolic = {0};
            bins circular   = {1};
        }

        coverpoint decimal {
            bins low  = {[1:2]};
            bins mid  = {[3:4]};
            bins high = {[5:6]};
        }

        coverpoint quartil {
            bins Q1 = {0};
            bins Q2 = {1};
            bins Q3 = {2};
            bins Q4 = {3};
        }

        coverpoint frac;

        cross decimal, quartil;
        cross mode, decimal;
    endgroup

    function new(string name = "cordic_item");
        super.new(name);
        cordic_coverage = new();
    endfunction

    // O item gera x = decimal+1+f e y = decimal-1+f.
    // Para IW=4, o maior positivo representável é menor que 8.
    // O modo circular tem ganho <= 1.647; decimal<=2 implica
    // sqrt(x^2+y^2) < sqrt(4^2+2^2), logo x_res < 7.37.
    // No modo hiperbólico, com ITERATIONS>=4, decimal<=6 mantém
    // atanh(y/x) < atanh(6/8) ~= 0.973, abaixo do alcance iterativo.
    constraint input_domain {
        decimal inside {[3'd1:3'd6]};

        if (mode == 1'b1)
            decimal inside {[3'd1:3'd2]};
    }

    function void post_randomize();
        int unsigned step;
        int unsigned xv;

        x = {1'b0, decimal+1, frac}>>(MAX_WIDTH-width);
        y = {1'b0, decimal-1, frac}>>(MAX_WIDTH-width);
        z = '0;

        step = (1 << (width-4)) / 4;
        xv = x & ((1 << (width-4)) - 1);

        if (xv < step) quartil = 0;
        else if (xv < 2*step) quartil = 1;
        else if (xv < 3*step) quartil = 2;
        else quartil = 3;
    endfunction

    function string convert2string();
        return $sformatf(
            "mode=%0d | x=0x%h | y=0x%h | z=0x%h -> z_res=0x%h",
            mode, x, y, z, z_res
        );
    endfunction

endclass
