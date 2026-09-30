-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;


entity hiperbolic_cordic_pipeline is
	Generic(
		WIDTH: integer range 12 to 32 := 12;
		ITERATIONS: integer range 7 to 20:= 7);
	Port(
	-- enter port declarations here
		clk, reset: in std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
end hiperbolic_cordic_pipeline;


ARCHITECTURE Behavioral OF hiperbolic_cordic_pipeline IS
	
	--TYPE ALPHAS_t IS ARRAY(1 TO 20) OF SIGNED(31 DOWNTO 0);
	TYPE SIGNALS_t IS ARRAY(1 TO ITERATIONS) OF SIGNED(WIDTH-1 DOWNTO 0);
	TYPE SIGNALS_int IS ARRAY(2 TO ITERATIONS) OF SIGNED(WIDTH-1 DOWNTO 0);
	TYPE ALPHAS_t IS ARRAY(1 TO 20) OF SIGNED(31 DOWNTO 0);
	CONSTANT MEM_COMPLETE: ALPHAS_t := ("00001000110010011111010100111101", "00000100000101100010101110111110", "00000010000000101011000100100011", "00000001000000000101010110001000", "00000000100000000000101010101100",
	"00000000010000000000000101010101", "00000000001000000000000000101010", "00000000000100000000000000000101", "00000000000010000000000000000000", "00000000000001000000000000000000", "00000000000000100000000000000000",
	"00000000000000010000000000000000", "00000000000000001000000000000000", "00000000000000000100000000000000", "00000000000000000010000000000000", "00000000000000000001000000000000", "00000000000000000000100000000000",
	"00000000000000000000010000000000", "00000000000000000000001000000000", "00000000000000000000000100000000");
	
	IMPURE FUNCTION INIT_RAM_BIN RETURN SIGNALS_t IS
		VARIABLE content: SIGNALS_t;
	BEGIN
		FOR i IN 1 TO ITERATIONS LOOP
			FOR j IN 0 TO WIDTH-1 LOOP
				content(i)(j) := MEM_COMPLETE(i)(31-WIDTH+1+j);
			END LOOP;
		END LOOP;
		
		RETURN content;
	END FUNCTION;
	
	SIGNAL ALPHAS: SIGNALS_t := INIT_RAM_BIN;
	SIGNAL fst_it, finished_cnt: STD_LOGIC;
	SIGNAL counter_out, reg_counter_out: STD_LOGIC_VECTOR(5 DOWNTO 0);
	SIGNAL x_reg, y_reg, z_reg: SIGNALS_t;
	SIGNAL x_shift, y_shift: SIGNALS_t;
	SIGNAL x_int, xc_int, y_int, yc_int, zc_int: SIGNALS_int;
	SIGNAL x_calc, y_calc, z_calc: SIGNALS_t;
	SIGNAL z_mem: integer := 1;
BEGIN

	STEPs: FOR j IN 1 TO ITERATIONS GENERATE
		
		-- First iteration - receive the entrances
		FST_STEP: IF j=1 GENERATE
			x_shift(1) <= signed(x(x'HIGH) & x(x'HIGH DOWNTO 1));
			y_shift(1) <= signed(y(y'HIGH) & y(y'HIGH DOWNTO 1));
			-- SUMs and SUBs
			x_calc(1)  <= 	signed(x)+y_shift(1) 	when y(y'HIGH)='1' else
						signed(x)-y_shift(1) 		when y(y'HIGH)='0';
			y_calc(1)  <= 	signed(y)+x_shift(1) 	when y(y'HIGH)='1' else
						signed(y)-x_shift(1) 		when y(y'HIGH)='0';
			z_calc(1)  <= 	signed(z)-ALPHAS(1) 	when y(y'HIGH)='1' else
						signed(z)+ALPHAS(1)	 	when y(y'HIGH)='0';
		END GENERATE FST_STEP;
		
		-- Iterations 2 to n - receive the last signal of the vector
		OTHERS_STEP: IF j>1 GENERATE
			SHIFTER_X: PROCESS(x_reg(j-1))
			VARIABLE shifting: SIGNED(WIDTH-1 DOWNTO 0);
			BEGIN
				shifting := x_reg(j-1);
				FOR i IN 0 TO j-1 LOOP
						shifting := shifting(shifting'HIGH) & shifting(shifting'HIGH DOWNTO 1);
				END LOOP;
				
				x_shift(j) <= shifting;
			END PROCESS SHIFTER_X;

			SHIFTER_Y: PROCESS(y_reg(j-1))
			VARIABLE shifting: SIGNED(WIDTH-1 DOWNTO 0);
			BEGIN
				shifting := y_reg(j-1);
				FOR i IN 0 TO j-1 LOOP
						shifting := shifting(shifting'HIGH) & shifting(shifting'HIGH DOWNTO 1);
				END LOOP;

				y_shift(j) <= shifting;
			END PROCESS SHIFTER_Y;
			
			-- Double iteration in one clock's cycle for 4 and 13 iterations
			INTERMEDIATE_ITERATION: IF (j=4 OR j=13) GENERATE
			
				xc_int(j)  <= 	x_reg(j-1)+y_shift(j)	when y_calc(j-1)(y_calc'HIGH)='1' else
						x_reg(j-1)-y_shift(j);
				yc_int(j)  <= 	y_reg(j-1)+x_shift(j)	when y_calc(j-1)(y_calc'HIGH)='1' else
							y_reg(j-1)-x_shift(j);
				zc_int(j)  <= 	z_reg(j-1)-ALPHAS(j) 	when y_calc(j-1)(y_calc'HIGH)='1' else
							z_reg(j-1)+ALPHAS(j);

				SHIFTER_INT_X: PROCESS(xc_int(j))
				VARIABLE shifting: SIGNED(WIDTH-1 DOWNTO 0);
				BEGIN
					shifting := xc_int(j);
					FOR i IN 0 TO j-1 LOOP
							shifting := shifting(shifting'HIGH) & shifting(shifting'HIGH DOWNTO 1);
					END LOOP;
					
					x_int(j) <= shifting;
				END PROCESS SHIFTER_INT_X;

				SHIFTER_INT_Y: PROCESS(yc_int(j))
				VARIABLE shifting: SIGNED(WIDTH-1 DOWNTO 0);
				BEGIN
					shifting := yc_int(j);
					FOR i IN 0 TO j-1 LOOP
							shifting := shifting(shifting'HIGH) & shifting(shifting'HIGH DOWNTO 1);
					END LOOP;

					y_int(j) <= shifting;
				END PROCESS SHIFTER_INT_Y;

			
			END GENERATE INTERMEDIATE_ITERATION;
			
			INTERMEDIATE_OTHERS_IT: IF (j/=4 AND j/=13) GENERATE
				x_int(j)  <= x_shift(j);
				xc_int(j) <= x_reg(j-1);
				y_int(j)  <= y_shift(j);
				yc_int(j) <= y_reg(j-1);
				zc_int(j) <= z_reg(j-1);
			END GENERATE INTERMEDIATE_OTHERS_IT;
			
			-- SUMs and SUBs
			x_calc(j)  <= 	xc_int(j)+y_int(j) 	when yc_int(j)(yc_int'HIGH)='1' else
						xc_int(j)-y_int(j);
			y_calc(j)  <= 	yc_int(j)+x_int(j) 	when yc_int(j)(yc_int'HIGH)='1' else
						yc_int(j)-x_int(j);
			z_calc(j)  <= 	zc_int(j)-ALPHAS(j) 	when yc_int(j)(yc_int'HIGH)='1' else
						zc_int(j)+ALPHAS(j);
		END GENERATE OTHERS_STEP;
		
		-- Pipeline's registers
		INT_REGs: PROCESS(clk, reset)
		BEGIN
		if reset='1' then
			x_reg(j) <= (OTHERS => '0');
			y_reg(j) <= (OTHERS => '0');
			z_reg(j) <= (OTHERS => '0');
		elsif rising_edge(clk) then
			x_reg(j) <= x_calc(j);
			y_reg(j) <= y_calc(j);
			z_reg(j) <= z_calc(j);
		end if;
		
		END PROCESS INT_REGs;
		
	END GENERATE STEPs;
	
	x_res <= std_logic_vector(x_reg(ITERATIONS));
	y_res <= std_logic_vector(y_reg(ITERATIONS));
	z_res <= std_logic_vector(z_reg(ITERATIONS));
	
	
END Behavioral;
