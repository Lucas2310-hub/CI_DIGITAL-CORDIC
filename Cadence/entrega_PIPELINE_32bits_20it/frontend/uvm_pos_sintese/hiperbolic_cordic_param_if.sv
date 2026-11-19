`include "uvm_macros.svh"
import uvm_pkg::*;

interface hiperbolic_cordic_param_if #(parameter int WIDTH = 12) (input logic clk, input logic rst); // A interface é sincronizada por um clk

    // Constantes
    int width;
    initial width = WIDTH;
    bit pipeline_mode;
    int iterations;

    // Entradas
    logic start;
    logic mode; // 0: hyperbolic, 1: trigonometric (circular)
    logic [WIDTH-1:0] x;
    logic [WIDTH-1:0] y;
    logic [WIDTH-1:0] z;

    // Saídas
    logic [WIDTH-1:0] z_res; 
    logic [WIDTH-1:0] x_res;
    logic [WIDTH-1:0] y_res;
    logic finished;

    // Clocking Block para o Testbench (TB)
    clocking tb_cb @(posedge clk);
        default input #1step output #1step; // Configuração de timing padrão
        
        // Sinais que o TB lê (saídas do DUT)
        input  z_res, finished;
        
        // Sinais que o TB escreve (entradas do DUT)
        output start, mode, x, y, z;
    endclocking

    // Modport para o Testbench
    // O TB usará o clocking block para interagir
    modport TB (clocking tb_cb, input clk, input rst);

    // Modport para o DUT (Design Under Test)
    // Mapeia os sinais da interface para as portas do módulo 'hiperbolic_cordic_param'
    modport DUT (
        input  clk,
        input  rst,
        input  start,
        input  mode,
        input  x,
        input  y,
        input  z,
        output x_res,
        output y_res,
        output z_res,
        output finished
    );

    initial begin
        start = 0;
        mode = 0;
        x = '0;
        y = '0;
        z = '0;
    end

endinterface
