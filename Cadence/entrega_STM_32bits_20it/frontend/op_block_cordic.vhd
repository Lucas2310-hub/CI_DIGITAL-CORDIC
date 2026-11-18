-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.project_config_pkg.all;
use work.cordic_pkg.all;


entity op_block_cordic is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
	-- enter port declarations here
		clk, save, rst_op: in std_logic;
		mode: in std_logic;
		finished: out std_logic;
		iteration: out std_logic_vector(4 DOWNTO 0);
		sigma: in signed(WIDTH-1 DOWNTO 0);
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
end op_block_cordic;


ARCHITECTURE Behavioral OF op_block_cordic IS
	
	SIGNAL fst_it, load, finished_sig: STD_LOGIC;
	SIGNAL counter_out, counter_in: UNSIGNED(4 DOWNTO 0);
	SIGNAL x_mux_int, y_mux_int, z_mux_int: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_mux, y_mux, z_mux: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_shift, x_shift_int, y_shift, y_shift_int: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_reg, y_reg, z_reg: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_calc, x_calc_int, y_calc, y_calc_int, z_calc, z_calc_int: SIGNED(WIDTH-1 DOWNTO 0);
BEGIN

	load 	<= save AND (NOT finished_sig);
	finished<= finished_sig;

	-- Entrance MUXES
	x_mux  <= 	x							when fst_it='1' else
				std_logic_vector(x_calc);
	y_mux  <= 	y							when fst_it='1' else
				std_logic_vector(y_calc);
	z_mux  <= 	z							when fst_it='1' else
				std_logic_vector(z_calc);

	COUNTER: PROCESS(clk, rst_op)
	VARIABLE cnt_i: UNSIGNED(counter_out'RANGE) := (OTHERS => '0');
	BEGIN
		if(rst_op='1') then
			cnt_i := (OTHERS => '0');
			finished_sig <= '0';
		elsif (rising_edge(clk)) then
			finished_sig <= '0';
			if(load='1') then
				if(cnt_i=to_unsigned(ITERATIONS, cnt_i'length)) then
					cnt_i := (OTHERS => '0');
					finished_sig <= '1';
				else
					cnt_i := cnt_i+1;
				end if;
			end if;
			

		end if;
		
		counter_out <= cnt_i;
	END PROCESS COUNTER;
	
	fst_it 		<= 	'1' when counter_out = (counter_out'RANGE => '0') else
				'0';
	counter_in 	<= 	counter_out-1 when mode ='1' AND fst_it='0' else counter_out;
	iteration	<= std_logic_vector(counter_in);

	REGISTERS: PROCESS(clk, rst_op)
	BEGIN
		if(rst_op='1') then
			x_reg <= (OTHERS => '0');
			y_reg <= (OTHERS => '0');
			z_reg <= (OTHERS => '0');
		elsif (rising_edge(clk)) then
			if(load='1') then
				x_reg <= x_mux;
				y_reg <= y_mux;
				z_reg <= z_mux;
			else
				x_reg <= x_reg;
				y_reg <= y_reg;
				z_reg <= z_reg;
			end if;
		end if;
	END PROCESS REGISTERS;

	-- Intermediate shifters to repeated iterations
	SHIFTER_INT_X: PROCESS(x_reg,counter_in)
	VARIABLE shift_amt: integer;
	VARIABLE shifting : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(counter_in);		

		IF shift_amt = 0 THEN
			shifting := (OTHERS => '0');
		ELSE
			shifting := std_logic_vector(shift_right(signed(x_reg), shift_amt));
		END IF;
		
		x_shift_int <= shifting;
	END PROCESS SHIFTER_INT_X;

	SHIFTER_INT_Y : PROCESS(y_reg, counter_in)
    	VARIABLE shift_amt : integer;
    	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
    		shift_amt := to_integer(counter_in);

		IF shift_amt = 0 THEN
		        shifting := (OTHERS => '0');
		ELSE
		        shifting := std_logic_vector(shift_right(signed(y_reg), shift_amt));
		END IF;

		y_shift_int <= shifting;
	END PROCESS;

	
	-- Intermediate SUMs and SUBs to repeated iterations
	x_calc_int  <= 	signed(x_reg)+signed(y_shift_int) 	when y_reg(y_reg'HIGH)='1' else
				signed(x_reg)-signed(y_shift_int);
	y_calc_int  <= 	signed(y_reg)+signed(x_shift_int) 	when y_reg(y_reg'HIGH)='1' else
				signed(y_reg)-signed(x_shift_int);
	z_calc_int  <= 	signed(z_reg)-sigma 	when y_reg(y_reg'HIGH)='1' else
				signed(z_reg)+sigma;
				
	-- Itermediate muxes
    x_mux_int <= std_logic_vector(x_calc_int)
                 when ((to_integer(counter_in) = 4 or to_integer(counter_in) = 13) and mode = '0')
                 else x_reg;

    y_mux_int <= std_logic_vector(y_calc_int)
                 when ((to_integer(counter_in) = 4 or to_integer(counter_in) = 13) and mode = '0')
                 else y_reg;

    z_mux_int <= std_logic_vector(z_calc_int)
                 when ((to_integer(counter_in) = 4 or to_integer(counter_in) = 13) and mode = '0')
                 else z_reg;
	
	-- Shifters
	SHIFTER_X : PROCESS(mode, x_mux_int, counter_in)
	VARIABLE shift_amt : integer;
	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(counter_in);

		IF shift_amt = 0 AND mode = '0' THEN
		        shifting := (OTHERS => '0');
		ELSE
		        shifting := std_logic_vector(shift_right(signed(x_mux_int), shift_amt));
		END IF;

	x_shift <= shifting;
	END PROCESS;


	SHIFTER_Y : PROCESS(mode, y_mux_int, counter_in)
	VARIABLE shift_amt : integer;
	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(counter_in);

		IF shift_amt = 0 AND mode = '0' THEN
		        shifting := (OTHERS => '0');
		ELSE
		        shifting := std_logic_vector(shift_right(signed(y_mux_int), shift_amt));
		END IF;

		y_shift <= shifting;
	END PROCESS;

	
	-- SUMs and SUBs
    x_calc <= signed(x_mux_int) + signed(y_shift)
              when ((mode = '0' and y_mux_int(y_mux_int'HIGH) = '1') or
                    (mode = '1' and y_mux_int(y_mux_int'HIGH) = '0'))
              else
              signed(x_mux_int) - signed(y_shift);
	y_calc  <= 	signed(y_mux_int)+signed(x_shift) 	when y_mux_int(y_mux_int'HIGH)='1' else
				signed(y_mux_int)-signed(x_shift);
	z_calc  <= 	signed(z_mux_int)-sigma 	when y_mux_int(y_mux_int'HIGH)='1' else
				signed(z_mux_int)+sigma;				
	
	-- Result
	x_res <= x_reg;
	y_res <= y_reg;
	z_res <= z_reg;

END Behavioral;
