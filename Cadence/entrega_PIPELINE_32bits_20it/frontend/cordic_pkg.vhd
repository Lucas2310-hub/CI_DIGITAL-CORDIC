package cordic_pkg is

    type t_cordic_consts is record
        DATA_WIDTH : natural;
        INT_BITS   : natural;
        FRAC_BITS  : natural;
        ITERATIONS : natural;
        PIPELINED  : boolean;
    end record;

    constant BIG_CONFIG : t_cordic_consts := (
        DATA_WIDTH => 32,
        INT_BITS   => 4,
        FRAC_BITS  => 28,
        ITERATIONS => 20,
        PIPELINED  => false
    );

    constant SMALL_CONFIG : t_cordic_consts := (
        DATA_WIDTH => 12,
        INT_BITS   => 4,
        FRAC_BITS  => 8,
        ITERATIONS => 7,
        PIPELINED  => false       
    );

end package;