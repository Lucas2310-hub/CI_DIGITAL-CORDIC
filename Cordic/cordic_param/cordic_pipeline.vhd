-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

library work;
use work.cordic_pkg.all;
use work.project_config_pkg.all;

entity cordic_pipeline is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
	-- enter port declarations here
		clk, reset: in std_logic;
		mode: in std_logic; -- 0: hyperbolic, 1: trigonometric
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
end cordic_pipeline;


ARCHITECTURE Behavioral OF cordic_pipeline IS
	
	TYPE SIGNALS_t IS ARRAY(1 TO ITERATIONS) OF SIGNED(WIDTH-1 DOWNTO 0);
	TYPE SIGNALS_int IS ARRAY(2 TO ITERATIONS) OF SIGNED(WIDTH-1 DOWNTO 0);
	type MODES_t is array(1 to ITERATIONS) of STD_LOGIC;
	TYPE ALPHAS_t IS ARRAY(1 TO 20) OF SIGNED(31 DOWNTO 0);
	constant MEM_COMPLETE_H: ALPHAS_t := (
			"00001000110010011111010100111101",
			"00000100000101100010101110111110",
			"00000010000000101011000100100011",
			"00000001000000000101010110001000",
			"00000000100000000000101010101100",
			"00000000010000000000000101010101",
			"00000000001000000000000000101010",
			"00000000000100000000000000000101",
			"00000000000010000000000000000000",
			"00000000000001000000000000000000",
			"00000000000000100000000000000000",
			"00000000000000010000000000000000",
			"00000000000000001000000000000000",
			"00000000000000000100000000000000",
			"00000000000000000010000000000000",
			"00000000000000000001000000000000",
			"00000000000000000000100000000000",
			"00000000000000000000010000000000",
			"00000000000000000000001000000000",
			"00000000000000000000000100000000"
		);

		constant MEM_COMPLETE_T: ALPHAS_t := (
			"00000111011010110001100111000001",
			"00000011111010110110111010111111",
			"00000001111111010101101110101001",
			"00000000111111111010101011011101",
			"00000000011111111111010101010110",
			"00000000001111111111111010101010",
			"00000000000111111111111111010101",
			"00000000000011111111111111111010",
			"00000000000001111111111111111111",
			"00000000000000111111111111111111",
			"00000000000000011111111111111111",
			"00000000000000001111111111111111",
			"00000000000000000111111111111111",
			"00000000000000000011111111111111",
			"00000000000000000001111111111111",
			"00000000000000000000111111111111",
			"00000000000000000000011111111111",
			"00000000000000000000001111111111",
			"00000000000000000000000111111111",
			"00000000000000000000000011111111"
		);

	constant HYPERBOLIC_MODE: std_logic := '0';
	
	IMPURE FUNCTION INIT_ROM_BIN_T RETURN SIGNALS_t IS
		VARIABLE content: SIGNALS_t;
	BEGIN
		FOR i IN 1 TO ITERATIONS LOOP
			FOR j IN 0 TO WIDTH-1 LOOP
				content(i)(j) := MEM_COMPLETE_T(i)(31-WIDTH+1+j);
			END LOOP;
		END LOOP;
		
		RETURN content;
	END FUNCTION;
	
	IMPURE FUNCTION INIT_RAM_BIN_H RETURN SIGNALS_t IS
		VARIABLE content: SIGNALS_t;
	BEGIN
		FOR i IN 1 TO ITERATIONS LOOP
			FOR j IN 0 TO WIDTH-1 LOOP
				content(i)(j) := MEM_COMPLETE_H(i)(31-WIDTH+1+j);
			END LOOP;
		END LOOP;
		
		RETURN content;
	END FUNCTION;
	
	SIGNAL ALPHAS_hip: SIGNALS_t := INIT_RAM_BIN_H;
	SIGNAL ALPHAS_trig: SIGNALS_t := INIT_ROM_BIN_T;
	SIGNAL ALPHAS: SIGNALS_t;

	SIGNAL mode_reg: MODES_t;

	SIGNAL x_reg, y_reg, z_reg: SIGNALS_t;
	SIGNAL x_shift, y_shift: SIGNALS_t;
	SIGNAL x_int, xc_int, y_int, yc_int, zc_int: SIGNALS_int;
	SIGNAL xc_int_h, yc_int_h, zc_int_h: SIGNALS_int;
	SIGNAL x_calc, y_calc, z_calc: SIGNALS_t;

BEGIN

	STEPs: FOR j IN 1 TO ITERATIONS GENERATE
		
		-- First iteration - receive the entrances
		FST_STEP: IF j=1 GENERATE

			ALPHAS(1) <= ALPHAS_hip(1) WHEN mode=HYPERBOLIC_MODE ELSE ALPHAS_trig(1);

            x_shift(1) <= shift_right(signed(x), 1)
				when mode = HYPERBOLIC_MODE
				else signed(x);	
            y_shift(1) <= shift_right(signed(y), 1)
				when mode = HYPERBOLIC_MODE
				else signed(y);	
			-- SUMs and SUBs
            x_calc(1) <= signed(x) + y_shift(1)
                         when ((mode = HYPERBOLIC_MODE and y(y'HIGH) = '1') or
                               (mode /= HYPERBOLIC_MODE and y(y'HIGH) = '0'))
                         else
                         signed(x) - y_shift(1);
			y_calc(1)  <= 	signed(y)+x_shift(1) 	when y(y'HIGH)='1' else signed(y)-x_shift(1);
			z_calc(1)  <= 	signed(z)-ALPHAS(1) 	when y(y'HIGH)='1' else signed(z)+ALPHAS(1);
		END GENERATE FST_STEP;
		
		-- Iterations 2 to n - receive the last signal of the vector
		OTHERS_STEP: IF j>1 GENERATE
            
			ALPHAS(j) <= ALPHAS_hip(j)
				when mode_reg(j-1) = HYPERBOLIC_MODE
				else ALPHAS_trig(j);		

			x_shift(j) <= shift_right(x_reg(j-1), j) 
				when mode_reg(j-1) = HYPERBOLIC_MODE
				else shift_right(x_reg(j-1), j-1);
            y_shift(j) <= shift_right(y_reg(j-1), j)
				when mode_reg(j-1) = HYPERBOLIC_MODE
				else shift_right(y_reg(j-1), j-1);
			
			-- Double iteration in one clock's cycle for 4 and 13 iterations
			INTERMEDIATE_ITERATION: IF (j=4 OR j=13) GENERATE
			
                xc_int_h(j) <= x_reg(j-1) + y_shift(j)
                               when y_reg(j-1)(y_reg(j-1)'HIGH) = '1'
                               else
                               x_reg(j-1) - y_shift(j);
				yc_int_h(j)  <= 	y_reg(j-1)+x_shift(j)	when y_reg(j-1)(y_reg(j-1)'HIGH)='1' else
							y_reg(j-1)-x_shift(j);
				zc_int_h(j)  <= 	z_reg(j-1)-ALPHAS(j) 	when y_reg(j-1)(y_reg(j-1)'HIGH)='1' else
							z_reg(j-1)+ALPHAS(j);

				x_int(j) <= shift_right(xc_int_h(j), j) when mode_reg(j-1)=HYPERBOLIC_MODE else x_shift(j);
				xc_int(j) <= xc_int_h(j) when mode_reg(j-1)=HYPERBOLIC_MODE else x_reg(j-1);
                y_int(j) <= shift_right(yc_int_h(j), j) when mode_reg(j-1)=HYPERBOLIC_MODE else y_shift(j);
				yc_int(j) <= yc_int_h(j) when mode_reg(j-1)=HYPERBOLIC_MODE else y_reg(j-1);
				zc_int(j) <= zc_int_h(j) when mode_reg(j-1)=HYPERBOLIC_MODE else z_reg(j-1);
			
			END GENERATE INTERMEDIATE_ITERATION;
			
			INTERMEDIATE_OTHERS_IT: IF (j/=4 AND j/=13) GENERATE
				x_int(j)  <= x_shift(j);
				xc_int(j) <= x_reg(j-1);
				y_int(j)  <= y_shift(j);
				yc_int(j) <= y_reg(j-1);
				zc_int(j) <= z_reg(j-1);
			END GENERATE INTERMEDIATE_OTHERS_IT;
			
			-- SUMs and SUBs
            x_calc(j) <= xc_int(j) + y_int(j)
                         when ((mode_reg(j-1) = HYPERBOLIC_MODE and
                                yc_int(j)(yc_int(j)'HIGH) = '1') or
                               (mode_reg(j-1) /= HYPERBOLIC_MODE and
                                yc_int(j)(yc_int(j)'HIGH) = '0'))
                         else
                         xc_int(j) - y_int(j);
			y_calc(j)  <= 	yc_int(j)+x_int(j) 	when yc_int(j)(yc_int(j)'HIGH)='1' else
						yc_int(j)-x_int(j);
			z_calc(j)  <= 	zc_int(j)-ALPHAS(j) 	when yc_int(j)(yc_int(j)'HIGH)='1' else
						zc_int(j)+ALPHAS(j);
		END GENERATE OTHERS_STEP;
		
		-- Pipeline's registers
		INT_REGs: PROCESS(clk, reset)
		BEGIN
		if reset='1' then
			x_reg(j) <= (OTHERS => '0');
			y_reg(j) <= (OTHERS => '0');
			z_reg(j) <= (OTHERS => '0');
			mode_reg(j) <= HYPERBOLIC_MODE;
		elsif rising_edge(clk) then
			x_reg(j) <= x_calc(j);
			y_reg(j) <= y_calc(j);
			z_reg(j) <= z_calc(j);

			if j=1 then
				mode_reg(j) <= mode;
			else
				mode_reg(j) <= mode_reg(j-1);
			end if;
		end if;
		
		END PROCESS INT_REGs;
		
	END GENERATE STEPs;
	
	x_res <= std_logic_vector(x_reg(ITERATIONS));
	y_res <= std_logic_vector(y_reg(ITERATIONS));
	z_res <= std_logic_vector(z_reg(ITERATIONS));
	
	
END Behavioral;
