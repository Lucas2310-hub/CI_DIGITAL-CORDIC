-- Testbench simples para cordic_param.
-- Formato de cada linha de cordic_input.txt:
--   mode x y z
--   mode: 0 = hiperbólico, 1 = trigonométrico
--   x, y e z: vetores hexadecimais com WIDTH dígitos.
-- Exemplo para WIDTH=32: 0 30000000 10000000 00000000
--
-- A simulação deve ser iniciada no diretório que contém cordic_input.txt.
-- As saídas válidas são registradas em cordic_output.txt, também em hexadecimal.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_textio.all;
use std.textio.all;

library work;
use work.project_config_pkg.all;

entity cordic_param_file_tb is
end entity cordic_param_file_tb;

architecture simulation of cordic_param_file_tb is

    constant WIDTH      : natural := CFG.DATA_WIDTH;
    constant ITERATIONS : natural := CFG.ITERATIONS;
    constant PIPELINE   : boolean := CFG.PIPELINED;
    constant CLK_PERIOD : time := 10 ns;

    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';
    signal start    : std_logic := '0';
    signal mode     : std_logic := '0';
    signal x, y, z  : std_logic_vector(WIDTH-1 downto 0) := (others => '0');
    signal x_res    : std_logic_vector(WIDTH-1 downto 0);
    signal y_res    : std_logic_vector(WIDTH-1 downto 0);
    signal z_res    : std_logic_vector(WIDTH-1 downto 0);
    signal finished : std_logic;

    file input_file  : text;
    file output_file : text;

begin

    clk <= not clk after CLK_PERIOD / 2;

    dut : entity work.cordic_param
        generic map (
            WIDTH      => WIDTH,
            ITERATIONS => ITERATIONS,
            PIPELINE   => PIPELINE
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
        variable input_status : file_open_status;
        variable output_status : file_open_status;
        variable input_line : line;
        variable output_line : line;
        variable mode_value : std_logic;
        variable x_value, y_value, z_value :
            std_logic_vector(WIDTH-1 downto 0);
    begin
        file_open(input_status, input_file, "cordic_input.txt", read_mode);
        assert input_status = open_ok
            report "Nao foi possivel abrir cordic_input.txt no diretorio de execucao."
            severity failure;

        file_open(output_status, output_file, "cordic_output.txt", write_mode);
        assert output_status = open_ok
            report "Nao foi possivel criar cordic_output.txt."
            severity failure;

        write(output_line, string'("mode x y z x_res y_res z_res"));
        writeline(output_file, output_line);

        reset <= '1';
        start <= '0';
        wait for 3 * CLK_PERIOD;
        wait until falling_edge(clk);
        reset <= '0';

        while not endfile(input_file) loop
            readline(input_file, input_line);
            read(input_line, mode_value);
            hread(input_line, x_value);
            hread(input_line, y_value);
            hread(input_line, z_value);

            -- Aplica os dados antes da borda que aceita o start.
            wait until falling_edge(clk);
            mode <= mode_value;
            x <= x_value;
            y <= y_value;
            z <= z_value;
            start <= '1';

            -- start permanece ativo por um ciclo de clock.
            wait until falling_edge(clk);
            start <= '0';

            -- Aguarda a indicação de validade do próprio DUT.
            loop
                wait until rising_edge(clk);
                exit when finished = '1';
            end loop;

            -- finished='1' indica que x_res, y_res e z_res são válidos.
            write(output_line, mode_value);
            write(output_line, string'(" "));
            hwrite(output_line, x_value);
            write(output_line, string'(" "));
            hwrite(output_line, y_value);
            write(output_line, string'(" "));
            hwrite(output_line, z_value);
            write(output_line, string'(" "));
            hwrite(output_line, x_res);
            write(output_line, string'(" "));
            hwrite(output_line, y_res);
            write(output_line, string'(" "));
            hwrite(output_line, z_res);
            writeline(output_file, output_line);
        end loop;

        file_close(input_file);
        file_close(output_file);
        report "Fim da simulacao por arquivo." severity note;
        wait;
    end process;

end architecture simulation;
