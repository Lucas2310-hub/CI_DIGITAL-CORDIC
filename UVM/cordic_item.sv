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

    // atanh(v) = 0.5*ln((1+v)/(1-v)).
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

    function void pre_randomize();
        real scale;
        real max_positive;
        real domain_max;
        real safe_hyperbolic_angle;
        real safe_circular_angle;
        real hyperbolic_ratio_limit;
        real circular_ratio_limit;
        real hyperbolic_x_limit;
        real circular_x_limit;
        real overflow_discriminant;
        real overflow_x_limit;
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

        // Mantém a forma original: x >= 2 e y = x - 2.
        // x < 8 preserva o intervalo original decimal=1..6.
        min_x_raw = 2 * scale_int;
        domain_max = 8.0 - (1.0 / scale);

        // Limitar o ângulo à região coberta pela primeira microiteração
        // garante convergência para qualquer ITERATIONS >= 1.
        safe_hyperbolic_angle =
            quantized_sigma(atanh_approx(0.5), scale) - (0.5 / scale);
        safe_circular_angle =
            quantized_sigma($atan(0.5), scale) - (0.5 / scale);

        hyperbolic_ratio_limit =
            ($exp(2.0 * safe_hyperbolic_angle) - 1.0) /
            ($exp(2.0 * safe_hyperbolic_angle) + 1.0);
        circular_ratio_limit = $tan(safe_circular_angle);

        // Como y=x-2, y/x = 1-2/x. Converte o limite da razão
        // em um limite simples para x.
        hyperbolic_x_limit = 2.0 / (1.0 - hyperbolic_ratio_limit);
        circular_x_limit = 2.0 / (1.0 - circular_ratio_limit);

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
        if (hyperbolic_x_limit > domain_max)
            hyperbolic_x_limit = domain_max;

        if (circular_x_limit > max_positive)
            circular_x_limit = max_positive;
        if (circular_x_limit > domain_max)
            circular_x_limit = domain_max;
        if (circular_x_limit > overflow_x_limit)
            circular_x_limit = overflow_x_limit;

        max_x_hyperbolic_raw =
            longint'($floor(hyperbolic_x_limit * scale));
        max_x_circular_raw =
            longint'($floor(circular_x_limit * scale));

        // Nunca exceder o maior inteiro positivo codificável.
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

        // x e y compartilham exatamente a mesma parte fracionária.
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
