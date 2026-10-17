`include "uvm_macros.svh"
import uvm_pkg::*;

class cordic_item extends uvm_sequence_item;
    `uvm_object_utils(cordic_item)

    localparam int MAX_WIDTH = 32;
    localparam int MAX_FRAC_WIDTH = MAX_WIDTH - 4;

    cordic_agent_config cfg;
    int unsigned width;
    int unsigned configured_fw;

    rand bit mode; // 0: hyperbolic, 1: circular
    rand logic [2:0] decimal;
    rand logic [MAX_FRAC_WIDTH-1:0] frac;

    logic [MAX_WIDTH-1:0] x;
    logic [MAX_WIDTH-1:0] y;
    logic [MAX_WIDTH-1:0] z;
    logic [MAX_WIDTH-1:0] z_res;

    // Limite de fração efetiva, calculado por decimal e modo.
    bit valid_hyperbolic [1:6];
    bit valid_circular [1:6];
    longint unsigned max_fraction_hyperbolic [1:6];
    longint unsigned max_fraction_circular [1:6];

    // Valores reais derivados de cfg para os cálculos procedurais.
    real fixed_scale;
    real max_positive;
    real hyperbolic_limit;
    real circular_limit;
    real circular_gain;
    real safety_margin;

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

    function automatic real quantized_sigma(
        input real value,
        input real scale
    );
        return $floor(value * scale + 0.5) / scale;
    endfunction

    // Testa se uma fração representável mantém a entrada dentro da região
    // válida e, no modo circular, se o ganho não excede o máximo positivo.
    function automatic bit candidate_valid(
        input int d,
        input longint unsigned fraction_code,
        input bit circular
    );
        real fraction;
        real input_x;
        real input_y;
        real input_angle;
        real output_bound;

        fraction = real'(fraction_code) / fixed_scale;
        input_x = real'(d + 1) + fraction;
        input_y = real'(d - 1) + fraction;

        if ((input_x > max_positive) || (input_y > max_positive))
            return 0;

        if (circular) begin
            input_angle = $atan(input_y / input_x);
            output_bound = circular_gain *
                $sqrt((input_x * input_x) + (input_y * input_y));

            if (((input_angle + safety_margin) > circular_limit) ||
                (output_bound > max_positive) ||
                (input_angle > max_positive))
                return 0;
        end else begin
            if (input_y >= input_x)
                return 0;

            input_angle = atanh_approx(input_y / input_x);
            if (((input_angle + safety_margin) > hyperbolic_limit) ||
                (input_angle > max_positive))
                return 0;
        end

        return 1;
    endfunction

    // Busca por bisseção a maior fração válida. A validade é monotônica
    // com frac para a forma de entradas gerada por este item.
    function automatic bit find_max_fraction(
        input int d,
        input bit circular,
        output longint unsigned max_code
    );
        longint signed low_code;
        longint signed high_code;
        longint signed mid_code;

        max_code = 0;
        low_code = 0;
        high_code = (64'd1 << configured_fw) - 1;

        if (!candidate_valid(d, 0, circular))
            return 0;

        while (low_code < high_code) begin
            mid_code = (low_code + high_code + 1) / 2;
            if (candidate_valid(d, longint'(mid_code), circular))
                low_code = mid_code;
            else
                high_code = mid_code - 1;
        end

        max_code = longint'(low_code);
        return 1;
    endfunction

    function void pre_randomize();
        int j;
        int d;
        real hyper_sigma;
        real circular_sigma;
        longint unsigned fraction_limit;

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
        fixed_scale = 2.0 ** configured_fw;
        max_positive = (2.0 ** (cfg.iw - 1)) - (1.0 / fixed_scale);
        safety_margin = 1.0 / fixed_scale;

        hyperbolic_limit = 0.0;
        circular_limit = 0.0;
        circular_gain = 1.0;

        for (j = 1; j <= cfg.iterations; j++) begin
            hyper_sigma = quantized_sigma(
                atanh_approx(2.0 ** (-j)), fixed_scale);
            circular_sigma = quantized_sigma(
                $atan(2.0 ** (-j)), fixed_scale);

            hyperbolic_limit += hyper_sigma;
            circular_limit += circular_sigma;
            circular_gain *= $sqrt(1.0 + (2.0 ** (-2*j)));

            if ((j == 4) || (j == 13))
                hyperbolic_limit += hyper_sigma;
        end

        fraction_limit = (64'd1 << configured_fw) - 1;
        for (d = 1; d <= 6; d++) begin
            max_fraction_hyperbolic[d] = 0;
            max_fraction_circular[d] = 0;

            valid_hyperbolic[d] =
                find_max_fraction(d, 0, max_fraction_hyperbolic[d]);
            valid_circular[d] =
                find_max_fraction(d, 1, max_fraction_circular[d]);
        end
    endfunction

    constraint input_domain {
        decimal inside {[3'd1:3'd6]};

        foreach (valid_hyperbolic[d]) {
            if ((mode == 1'b0) && (decimal == d)) {
                valid_hyperbolic[d] == 1'b1;
                (frac >> (MAX_FRAC_WIDTH - configured_fw))
                    <= max_fraction_hyperbolic[d];
            }
        }

        foreach (valid_circular[d]) {
            if ((mode == 1'b1) && (decimal == d)) {
                valid_circular[d] == 1'b1;
                (frac >> (MAX_FRAC_WIDTH - configured_fw))
                    <= max_fraction_circular[d];
            }
        }
    }

    function void post_randomize();
        longint unsigned scale_int;
        longint unsigned fraction_code;
        longint unsigned x_raw;
        longint unsigned y_raw;
        longint unsigned step;
        longint unsigned fractional_x;

        scale_int = 64'd1 << configured_fw;
        fraction_code = frac >> (MAX_FRAC_WIDTH - configured_fw);

        x_raw = (longint'(decimal) + 1) * scale_int + fraction_code;
        y_raw = (longint'(decimal) - 1) * scale_int + fraction_code;

        // Ponto fixo alinhado à direita: IW inclui o bit de sinal.
        x = x_raw;
        y = y_raw;
        z = '0;

        fractional_x = x_raw & (scale_int - 1);
        if (configured_fw < 2) begin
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
