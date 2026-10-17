`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_item extends uvm_sequence_item;
    `uvm_object_utils(cordic_item)

    localparam int MAX_WIDTH = 32;
    localparam int MAX_FRAC_WIDTH = MAX_WIDTH - 4;

    cordic_agent_config cfg;
    int unsigned width;

    rand bit mode; // 0: hyperbolic, 1: circular
    rand logic [2:0] decimal;
    rand logic [MAX_FRAC_WIDTH-1:0] frac;

    logic [MAX_WIDTH-1:0] x;
    logic [MAX_WIDTH-1:0] y;
    logic [MAX_WIDTH-1:0] z;
    logic [MAX_WIDTH-1:0] z_res;

    // Calculados em pre_randomize() a partir de cfg.
    int unsigned max_decimal_hyperbolic;
    int unsigned max_decimal_circular;

    int quartil;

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
        cfg = null;
    endfunction

    // Aproxima atanh(x) pela identidade
    // atanh(x) = 0.5*ln((1+x)/(1-x)).
    function automatic real atanh_approx(input real value);
        if ((value <= -1.0) || (value >= 1.0))
            return 1.0e30;
        return 0.5 * $ln((1.0 + value) / (1.0 - value));
    endfunction

    // As constantes sigma da ROM são arredondadas para FW bits.
    // O alcance usado aqui reproduz esse arredondamento.
    function automatic real quantized_sigma(
        input real value,
        input real scale
    );
        return $floor(value * scale + 0.5) / scale;
    endfunction

    function void pre_randomize();
        int j;
        int d;
        real scale;
        real fraction_max;
        real max_positive;
        real hyperbolic_limit;
        real circular_limit;
        real circular_gain;
        real input_x;
        real input_y;
        real input_angle;
        real safety_margin;

        if (cfg == null)
            `uvm_fatal("ITEM_CFG", "cordic_item.cfg deve ser configurado antes de randomize()")

        if ((cfg.width == 0) || (cfg.width > MAX_WIDTH) ||
            (cfg.iw < 2) || (cfg.fw == 0) ||
            (cfg.fw > MAX_FRAC_WIDTH) ||
            (cfg.iw + cfg.fw != cfg.width) ||
            (cfg.iterations == 0))
            `uvm_fatal("ITEM_CFG",
                $sformatf("Configuracao invalida: WIDTH=%0d IW=%0d FW=%0d ITERATIONS=%0d",
                          cfg.width, cfg.iw, cfg.fw, cfg.iterations))

        width = cfg.width;
        scale = 2.0 ** cfg.fw;
        fraction_max = 1.0 - (1.0 / scale);
        max_positive = (2.0 ** (cfg.iw - 1)) - (1.0 / scale);

        hyperbolic_limit = 0.0;
        circular_limit = 0.0;
        circular_gain = 1.0;

        for (j = 1; j <= cfg.iterations; j++) begin
            real hyper_sigma;
            real circular_sigma;

            hyper_sigma = quantized_sigma(
                atanh_approx(2.0 ** (-j)), scale);
            circular_sigma = quantized_sigma(
                $atan(2.0 ** (-j)), scale);

            hyperbolic_limit += hyper_sigma;
            circular_limit += circular_sigma;
            circular_gain *= $sqrt(1.0 + (2.0 ** (-2*j)));

            if ((j == 4) || (j == 13))
                hyperbolic_limit += hyper_sigma;
        end

        // Margem de um LSB para absorver truncamentos da datapath.
        safety_margin = 1.0 / scale;
        max_decimal_hyperbolic = 0;
        max_decimal_circular = 0;

        // decimal é de 3 bits e o gerador original usa [1:6].
        // Para cada valor, testa-se a maior fração possível; valores
        // menores de frac também são seguros pela monotonicidade de x,y.
        for (d = 1; d <= 6; d++) begin
            input_x = real'(d + 1) + fraction_max;
            input_y = real'(d - 1) + fraction_max;

            if ((input_x <= max_positive) &&
                (input_y <= max_positive) &&
                (input_y < input_x) &&
                ((atanh_approx(input_y / input_x) + safety_margin)
                    <= hyperbolic_limit))
                max_decimal_hyperbolic = d;

            input_angle = $atan(input_y / input_x);
            if ((input_x <= max_positive) &&
                (input_y <= max_positive) &&
                ((input_angle + safety_margin) <= circular_limit) &&
                ((circular_gain * $sqrt((input_x * input_x) +
                                        (input_y * input_y)))
                    <= max_positive))
                max_decimal_circular = d;
        end
    endfunction

    constraint input_domain {
        decimal inside {[3'd1:3'd6]};

        if (mode == 1'b1)
            decimal <= max_decimal_circular;
        else
            decimal <= max_decimal_hyperbolic;
    }

    function void post_randomize();
        longint unsigned scale_int;
        longint unsigned fraction_code;
        longint unsigned x_raw;
        longint unsigned y_raw;
        longint unsigned step;
        longint unsigned fractional_x;

        scale_int = 64'd1 << cfg.fw;
        fraction_code = longint'(frac) >> (MAX_FRAC_WIDTH - cfg.fw);

        x_raw = (longint'(decimal) + 1) * scale_int + fraction_code;
        y_raw = (longint'(decimal) - 1) * scale_int + fraction_code;

        // As entradas são armazenadas alinhadas à direita; os bits
        // acima de cfg.width são descartados pelo próprio barramento.
        x = x_raw;
        y = y_raw;
        z = '0;

        fractional_x = x_raw & (scale_int - 1);
        if (cfg.fw < 2) begin
            quartil = 0;
        end else begin
            step = scale_int / 4;
            if (fractional_x < step) quartil = 0;
            else if (fractional_x < 2*step) quartil = 1;
            else if (fractional_x < 3*step) quartil = 2;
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
