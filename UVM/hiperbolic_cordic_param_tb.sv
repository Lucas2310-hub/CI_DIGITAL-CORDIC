`include "uvm_macros.svh"
import uvm_pkg::*;

`ifndef WIDTH
    `define WIDTH 12
`endif

`ifndef ITERATIONS
    `define ITERATIONS 8
`endif

`ifndef PIPELINE_MODE
    `define PIPELINE_MODE 0
`endif


module hiperbolic_cordic_param_tb;

    localparam WIDTH         = `WIDTH;
    localparam PIPELINE_MODE = `PIPELINE_MODE;
    localparam ITERATIONS    = `ITERATIONS;

    logic clk;
    logic rst;

    //---------------------------------------------
    // Interface
    //---------------------------------------------
    hiperbolic_cordic_param_if #(.WIDTH(WIDTH)) hcp_if0 (clk, rst);

    //---------------------------------------------
    // DUT
    //---------------------------------------------
    hiperbolic_cordic_param
    #(
        .WIDTH(WIDTH),
        .ITERATIONS(ITERATIONS),
        .PIPELINE(PIPELINE_MODE)
    )
    dut (
        .clk      (clk),
        .start    (hcp_if0.start),
        .mode     (hcp_if0.mode), // 0 hyperbolic, 1 circular
        .reset    (rst),
        .x        (hcp_if0.x),
        .y        (hcp_if0.y),
        .z        (hcp_if0.z),
        .x_res    (hcp_if0.x_res),
        .y_res    (hcp_if0.y_res),
        .z_res    (hcp_if0.z_res),
        .finished (hcp_if0.finished)
    );

    //---------------------------------------------
    // Clock
    //---------------------------------------------
    always #5 clk = ~clk;

    //---------------------------------------------
    // Reset (ativo alto)
    //---------------------------------------------
    initial begin
        clk = 0;
        rst = 1;
        repeat(2) @(hcp_if0.tb_cb);
        rst = 0;
    end

    //---------------------------------------------
    // Configuração de parâmetros na interface
    //---------------------------------------------
    initial begin
        hcp_if0.width         = WIDTH;
        hcp_if0.iterations    = ITERATIONS;
        hcp_if0.pipeline_mode = PIPELINE_MODE;
    end

    //---------------------------------------------
    // UVM
    //---------------------------------------------
    initial begin

        uvm_config_db#(virtual hiperbolic_cordic_param_if)::set(
            null,
            "*",
            "vif",
            hcp_if0
        );

        run_test("cordic_test");
    end

endmodule
