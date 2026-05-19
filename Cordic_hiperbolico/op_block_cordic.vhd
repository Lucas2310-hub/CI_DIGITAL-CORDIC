-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity op_block_cordic is
	Generic(
		WIDTH: integer range 12 to 32 := 12;
		ITERATIONS: integer range 7 to 20 := 7);
	Port(
	-- enter port declarations here
		clk, save, rst_op, s_res: in std_logic;
		finished: out std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
end op_block_cordic;


ARCHITECTURE Behavioral OF op_block_cordic IS
	
	TYPE MEM_CONSTS_t IS ARRAY(0 TO ITERATIONS) OF SIGNED(WIDTH-1 DOWNTO 0);
	TYPE ALPHAS_t IS ARRAY(0 TO 20) OF SIGNED (31 DOWNTO 0);
	CONSTANT MEM_COMPLETE: ALPHAS_t := ("00000000000000000000000000000000", "00001000110010011111010100111101", "00000100000101100010101110111110", "00000010000000101011000100100011", "00000001000000000101010110001000", "00000000100000000000101010101100",
	"00000000010000000000000101010101", "00000000001000000000000000101010", "00000000000100000000000000000101", "00000000000010000000000000000000", "00000000000001000000000000000000", "00000000000000100000000000000000",
	"00000000000000010000000000000000", "00000000000000001000000000000000", "00000000000000000100000000000000", "00000000000000000010000000000000", "00000000000000000001000000000000", "00000000000000000000100000000000",
	"00000000000000000000010000000000", "00000000000000000000001000000000", "00000000000000000000000100000000");
	
	IMPURE FUNCTION INIT_RAM_BIN RETURN MEM_CONSTS_t IS
		VARIABLE content: MEM_CONSTS_t;
	BEGIN
		FOR i IN 0 TO ITERATIONS LOOP
			FOR j IN 0 TO WIDTH-1 LOOP
				content(i)(j) := MEM_COMPLETE(i)(31-WIDTH+1+j);
			END LOOP;
		END LOOP;
		
		RETURN content;
	END FUNCTION;
	
	SIGNAL ALPHAS: MEM_CONSTS_t := INIT_RAM_BIN;
	SIGNAL fst_it, load, finished_sig: STD_LOGIC;
	SIGNAL counter_out: STD_LOGIC_VECTOR(5 DOWNTO 0);
	SIGNAL x_mux_int, y_mux_int, z_mux_int: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_mux, y_mux, z_mux: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_shift, x_shift_int, y_shift, y_shift_int: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_int, y_int: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_reg, y_reg, z_reg: STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	SIGNAL x_calc, x_calc_int, y_calc, y_calc_int, z_calc, z_calc_int: SIGNED(WIDTH-1 DOWNTO 0);
	SIGNAL z_mem: integer := 1;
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
	VARIABLE cnt_i: UNSIGNED(5 DOWNTO 0) := (OTHERS => '0');
	BEGIN
		if(rst_op='1') then
			cnt_i := (OTHERS => '0');
			finished_sig <= '0';
		elsif (rising_edge(clk)) then
			finished_sig <= '0';
			if(load='1') then
				if(cnt_i=ITERATIONS) then
					cnt_i := (OTHERS => '0');
					finished_sig <= '1';
				else
					cnt_i := cnt_i+1;
				end if;
			end if;
			

		end if;
		
		counter_out <= std_logic_vector(cnt_i);
	END PROCESS COUNTER;
	
	fst_it <= 	'1' when counter_out = (counter_out'RANGE => '0') else
				'0';
	Z_mem	<= to_integer(unsigned(counter_out));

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
	SHIFTER_INT_X: PROCESS(x_reg,counter_out)
	VARIABLE shift_amt: integer;
	VARIABLE shifting : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(unsigned(counter_out));		

		IF shift_amt = 0 THEN
			shifting := (OTHERS => '0');
		ELSE
			shifting := std_logic_vector(shift_right(signed(x_reg), shift_amt));
		END IF;
		
		x_shift_int <= shifting;
	END PROCESS SHIFTER_INT_X;

	SHIFTER_INT_Y : PROCESS(y_reg, counter_out)
    	VARIABLE shift_amt : integer;
    	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
    		shift_amt := to_integer(unsigned(counter_out));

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
	z_calc_int  <= 	signed(z_reg)-ALPHAS(z_mem) 	when y_reg(y_reg'HIGH)='1' else
				signed(z_reg)+ALPHAS(z_mem);
				
	-- Itermediate muxes
	x_mux_int <= std_logic_vector(x_calc_int)	when to_integer(unsigned(counter_out))=4 or to_integer(unsigned(counter_out))=13 else x_reg;
	y_mux_int <= std_logic_vector(y_calc_int)	when to_integer(unsigned(counter_out))=4 or to_integer(unsigned(counter_out))=13 else y_reg;
	z_mux_int <= std_logic_vector(z_calc_int)	when to_integer(unsigned(counter_out))=4 or to_integer(unsigned(counter_out))=13 else z_reg;
	
	-- Shifters
	SHIFTER_X : PROCESS(x_mux_int, counter_out)
	VARIABLE shift_amt : integer;
	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(unsigned(counter_out));

		IF shift_amt = 0 THEN
		        shifting := (OTHERS => '0');
		ELSE
		        shifting := std_logic_vector(shift_right(signed(x_mux_int), shift_amt));
		END IF;

	x_shift <= shifting;
	END PROCESS;


	SHIFTER_Y : PROCESS(y_mux_int, counter_out)
	VARIABLE shift_amt : integer;
	VARIABLE shifting  : STD_LOGIC_VECTOR(WIDTH-1 DOWNTO 0);
	BEGIN
		shift_amt := to_integer(unsigned(counter_out));

		IF shift_amt = 0 THEN
		        shifting := (OTHERS => '0');
		ELSE
		        shifting := std_logic_vector(shift_right(signed(y_mux_int), shift_amt));
		END IF;

		y_shift <= shifting;
	END PROCESS;

	
	-- SUMs and SUBs
	x_calc  <= 	signed(x_mux_int)+signed(y_shift) 	when y_mux_int(y_mux_int'HIGH)='1' else
				signed(x_mux_int)-signed(y_shift);
	y_calc  <= 	signed(y_mux_int)+signed(x_shift) 	when y_mux_int(y_mux_int'HIGH)='1' else
				signed(y_mux_int)-signed(x_shift);
	z_calc  <= 	signed(z_mux_int)-ALPHAS(z_mem) 	when y_mux_int(y_mux_int'HIGH)='1' else
				signed(z_mux_int)+ALPHAS(z_mem);				
	
	-- Result
	x_res <= std_logic_vector(x_calc);
	y_res <= std_logic_vector(y_calc);
	z_res <= std_logic_vector(z_calc);

END Behavioral;
