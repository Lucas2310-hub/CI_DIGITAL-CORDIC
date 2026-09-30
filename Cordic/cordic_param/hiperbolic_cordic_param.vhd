-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity hiperbolic_cordic_param is
	Generic(
		WIDTH: integer range 12 to 32 := 32;
		ITERATIONS: integer range 7 to 20:= 20;
		PIPELINE: boolean := FALSE);
	Port(
	-- enter port declarations here
		clk, reset, start: in std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
end hiperbolic_cordic_param;


ARCHITECTURE Structural OF hiperbolic_cordic_param IS
	-- insert local declarations here

	COMPONENT hiperbolic_cordic IS
	Generic(
		WIDTH: integer range 12 to 32 := 12;
		ITERATIONS: integer range 7 to 20:= 7);
	Port(
		clk, reset, start: in std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
	END COMPONENT;

	COMPONENT hiperbolic_cordic_pipeline IS
	Generic(
		WIDTH: integer range 12 to 32 := 12;
		ITERATIONS: integer range 7 to 20:= 7);
	Port(
	-- enter port declarations here
		clk, reset: in std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
	END COMPONENT;
	
BEGIN

	PIPELINE_TRUE: IF PIPELINE=TRUE GENERATE
		PIPELINED : hiperbolic_cordic_pipeline
		GENERIC MAP(
			WIDTH => WIDTH,
			ITERATIONS => ITERATIONS)
		PORT MAP(
		-- enter port connections here.
			clk => clk,
			reset => reset,
			x => x,
			y => y,
			z => z,
			x_res => x_res,
			y_res => y_res,
			z_res => z_res
		);
	END GENERATE PIPELINE_TRUE;

	PIPELINE_FALSE: IF PIPELINE=FALSE GENERATE
		STM : hiperbolic_cordic
		GENERIC MAP(
			WIDTH => WIDTH,
			ITERATIONS => ITERATIONS)
		PORT MAP(
		-- enter port connections here.
			clk => clk,
			reset => reset,
			start => start,
			x => x,
			y => y,
			z => z,
			x_res => x_res,
			y_res => y_res,
			z_res => z_res,
			finished => finished
		);
	END GENERATE PIPELINE_FALSE;

END Structural;
