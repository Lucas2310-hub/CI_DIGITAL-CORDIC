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

    constraint reasonable_values {
        decimal inside {[1:3'b110]};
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
