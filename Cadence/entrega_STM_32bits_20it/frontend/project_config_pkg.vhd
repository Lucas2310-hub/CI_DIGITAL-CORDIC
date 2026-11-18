library ieee;
use ieee.std_logic_1164.all;

library work;
use work.cordic_pkg.all;

package project_config_pkg is

    ------------------------------------------------------------------
    -- Arquivo gerado automaticamente.
    -- NÃO EDITE MANUALMENTE.
    ------------------------------------------------------------------

    constant CFG : t_cordic_consts := (
        DATA_WIDTH => 32,
        INT_BITS  => 4,
        FRAC_BITS => 28,
        ITERATIONS => 20,
        PIPELINED => FALSE
    );

end package;

package body project_config_pkg is
end package body;
