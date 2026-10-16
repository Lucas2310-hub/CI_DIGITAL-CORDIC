library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;

library std;
use std.textio.all;

entity cordic_param_troubleshooting_tb is
end entity;

architecture sim of cordic_param_troubleshooting_tb is
    constant WIDTH      : natural := 32;
    constant ITERATIONS : natural := 20;
    constant PERIOD     : time := 10 ns;

    -- Valores em ponto fixo Q4.28, coerentes com project_config_pkg.
    constant MODE_HYPERBOLIC : std_logic := '0';

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal mode     : std_logic := MODE_HYPERBOLIC;
    signal x, y, z  : std_logic_vector(WIDTH-1 downto 0) := (others => '0');
    signal x_res    : std_logic_vector(WIDTH-1 downto 0);
    signal y_res    : std_logic_vector(WIDTH-1 downto 0);
    signal z_res    : std_logic_vector(WIDTH-1 downto 0);
    signal finished : std_logic;

    file output_file : text;
begin
    clk <= not clk after PERIOD / 2;

    dut : entity work.cordic_param
        generic map (
            WIDTH      => WIDTH,
            ITERATIONS => ITERATIONS,
            PIPELINE   => false
        )
        port map (
            clk      => clk,
            reset    => reset,
            start    => start,
            mode     => mode,
            x        => x,
            y        => y,
            z        => z,
            x_res    => x_res,
            y_res    => y_res,
            z_res    => z_res,
            finished => finished
        );

    stimulus : process
        variable output_line : line;

        procedure record_valid_result(constant sample_id : in natural) is
        begin
            -- finished só volta a zero quando a FSM aceita a nova operação.
            wait until rising_edge(clk);
            start <= '0';
            wait for 1 ns;
            if finished = '1' then
                wait until finished = '0';
            end if;
            wait until finished = '1';

            write(output_line, integer'image(sample_id));
            write(output_line, string'(" "));
            write(output_line, mode);
            write(output_line, string'(" "));
            write(output_line, x);
            write(output_line, string'(" "));
            write(output_line, y);
            write(output_line, string'(" "));
            write(output_line, z);
            write(output_line, string'(" "));
            write(output_line, x_res);
            write(output_line, string'(" "));
            write(output_line, y_res);
            write(output_line, string'(" "));
            write(output_line, z_res);
            writeline(output_file, output_line);
        end procedure;
    begin
        mode <= MODE_HYPERBOLIC;
        start <= '0';
        x <= (others => '0');
        y <= (others => '0');
        z <= (others => '0');

        file_open(output_file, "cordic_debug_output.txt", write_mode);
        write(output_line, string'("sample mode x y z x_res y_res z_res (binary)"));
        writeline(output_file, output_line);

        wait for 2 * PERIOD;
        wait until falling_edge(clk);
        reset <= '0';

        -- Para n=2: x=n+1=3, y=n-1=1, z=0.
        wait until falling_edge(clk);
        x <= x"30000000";
        y <= x"10000000";
        z <= x"00000000";
        start <= '1';
        record_valid_result(1);

        -- Para n=4: x=5, y=3, z=0.
        wait until falling_edge(clk);
        x <= x"50000000";
        y <= x"30000000";
        z <= x"00000000";
        start <= '1';
        record_valid_result(2);

        -- Para n=6: x=7, y=5, z=0 (dentro da faixa positiva de Q4.28).
        wait until falling_edge(clk);
        x <= x"70000000";
        y <= x"50000000";
        z <= x"00000000";
        start <= '1';
        record_valid_result(3);

        file_close(output_file);
        wait;
    end process;
end architecture;
