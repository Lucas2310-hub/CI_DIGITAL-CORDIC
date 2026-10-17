`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_item extends uvm_sequence_item;
    `uvm_object_utils(cordic_item)

    localparam int MAX_WIDTH = 32;
    localparam int MAX_FRAC_WIDTH = MAX_WIDTH - 4;
    localparam real CIRCULAR_GAIN_UPPER = 1.647;

    cordic_agent_config cfg;
    int unsigned width;
    int unsigned configured_fw;

    rand bit mode; // 0: hyperbolic, 1: circular
    rand logic [MAX_WIDTH-1:0] x;

    logic [MAX_WIDTH-1:0] y;
    logic [MAX_WIDTH-1:0] z;
    logic [MAX_WIDTH-1:0] z_res;

    // Campos derivados de x, preservados para cobertura.
    logic [2:0] decimal;
    logic [MAX_FRAC_WIDTH-1:0] frac;
    int quartil;

    longint unsigned min_x_raw;
    longint unsigned max_x_hyperbolic_raw;
    longint unsigned max_x_circular_raw;

    covergroup cordic_coverage with function sample();
        coverpoint mode {
            bins hyperbolic = {0};
            bins circular   = {1};
        }

        coverpoint decimal {
            bins low  = {1};
            bins mid  = {2};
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
        cfg = null;
    endfunction

    function void pre_randomize();
        real scale;
        real max_positive;
        real overflow_discriminant;
        real overflow_x_limit;
        real hyperbolic_x_limit;
        real circular_x_limit;
        longint unsigned scale_int;
        longint unsigned raw_max_positive;

        if (cfg == null)
            `uvm_fatal("ITEM_CFG",
                "cordic_item.cfg deve ser configurado antes de randomize()")

        if ((cfg.width == 0) || (cfg.width > MAX_WIDTH) ||
            (cfg.iw < 2) || (cfg.fw == 0) ||
            (cfg.fw > MAX_FRAC_WIDTH) ||
            (cfg.iw + cfg.fw != cfg.width) ||
            (cfg.iterations == 0))
            `uvm_fatal("ITEM_CFG",
                $sformatf("Configuracao invalida: WIDTH=%0d IW=%0d FW=%0d ITERATIONS=%0d",
                          cfg.width, cfg.iw, cfg.fw, cfg.iterations))

        width = cfg.width;
        configured_fw = cfg.fw;
        scale = 2.0 ** configured_fw;
        scale_int = 64'd1 << configured_fw;
        max_positive = (2.0 ** (cfg.iw - 1)) - (1.0 / scale);
        raw_max_positive = (64'd1 << (cfg.width - 1)) - 1;

        min_x_raw = 2 * scale_int;

        // Limite simples: x<=10/3 implica y=x-2 e y/x<=0.4.
        // atan(0.4) e atanh(0.4) ficam abaixo da primeira microiteracao
        // circular e hiperbolica, mesmo com as constantes quantizadas.
        hyperbolic_x_limit = 10.0 / 3.0;
        circular_x_limit = 10.0 / 3.0;

        // Ganho circular limitado por 1.647. Resolve
        // 1.647*sqrt(x^2+(x-2)^2) <= max_positive.
        overflow_discriminant =
            ((max_positive / CIRCULAR_GAIN_UPPER) ** 2) / 2.0 - 1.0;
        if (overflow_discriminant >= 0.0)
            overflow_x_limit = 1.0 + $sqrt(overflow_discriminant);
        else
            overflow_x_limit = 0.0;

        if (hyperbolic_x_limit > max_positive)
            hyperbolic_x_limit = max_positive;
        if (circular_x_limit > max_positive)
            circular_x_limit = max_positive;
        if (circular_x_limit > overflow_x_limit)
            circular_x_limit = overflow_x_limit;

        max_x_hyperbolic_raw =
            longint'($floor(hyperbolic_x_limit * scale));
        max_x_circular_raw =
            longint'($floor(circular_x_limit * scale));

        if (max_x_hyperbolic_raw > raw_max_positive)
            max_x_hyperbolic_raw = raw_max_positive;
        if (max_x_circular_raw > raw_max_positive)
            max_x_circular_raw = raw_max_positive;

        if ((max_x_hyperbolic_raw < min_x_raw) &&
            (max_x_circular_raw < min_x_raw))
            `uvm_fatal("ITEM_DOMAIN",
                $sformatf("IW=%0d FW=%0d nao representa nenhuma entrada valida",
                          cfg.iw, cfg.fw))
    endfunction

    constraint input_domain {
        x >= min_x_raw;

        if (mode == 1'b1)
            x <= max_x_circular_raw;
        else
            x <= max_x_hyperbolic_raw;
    }

    function void post_randomize();
        longint unsigned scale_int;
        longint unsigned x_raw;
        longint unsigned y_raw;
        longint unsigned fraction_code;
        longint unsigned step;

        scale_int = 64'd1 << configured_fw;
        x_raw = x;
        y_raw = x_raw - (2 * scale_int);

        // y é derivado de x: a diferença é exatamente 2 e as frações
        // ficam alinhadas sem uma segunda variável aleatória.
        y = y_raw;
        z = '0;

        decimal = (x_raw >> configured_fw) - 1;
        fraction_code = x_raw & (scale_int - 1);
        frac = fraction_code << (MAX_FRAC_WIDTH - configured_fw);

        if (configured_fw < 2) begin
            quartil = 0;
        end else begin
            step = scale_int / 4;
            if (fraction_code < step) quartil = 0;
            else if (fraction_code < 2*step) quartil = 1;
            else if (fraction_code < 3*step) quartil = 2;
            else quartil = 3;
        end
    endfunction

    function string convert2string();
        return $sformatf(
            "mode=%0d | x=0x%h | y=0x%h | z=0x%h -> z_res=0x%h",
            mode, x, y, z, z_res
        );
    endfunction

endclass
