-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library work;
use work.cordic_pkg.all;
use work.project_config_pkg.all;

entity cordic_param is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS;
		PIPELINE: boolean := CFG.PIPELINED);
	Port(
	-- enter port declarations here
		clk, reset, start: in std_logic;
		mode: in std_logic; -- 0: hyperbolic, 1: trigonometric
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
end cordic_param;


ARCHITECTURE Structural OF cordic_param IS
	-- insert local declarations here

	COMPONENT cordic_rtl IS
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
		clk, reset, start: in std_logic;
		mode: in std_logic; -- 0: hyperbolic, 1: trigonometric
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
	END COMPONENT;

	COMPONENT cordic_pipeline IS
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
	END COMPONENT;

	signal finished_sig: STD_LOGIC_VECTOR(ITERATIONS DOWNTO 0);
	
BEGIN

	PIPELINE_TRUE: IF PIPELINE=TRUE GENERATE
		
		finished_sig(0) <= start;
		finished <= finished_sig(ITERATIONS);

		PIPELINE_VALID: PROCESS(clk, reset)
		BEGIN
			if reset='1' then
				finished_sig(ITERATIONS DOWNTO 1) <= (OTHERS => '0');
			elsif rising_edge(clk) then
				for i in 1 to ITERATIONS loop
					finished_sig(i) <= finished_sig(i-1);
				end loop;
			end if;
		END PROCESS PIPELINE_VALID;
	
		PIPELINED : cordic_pipeline
		GENERIC MAP(
			WIDTH => WIDTH,
			ITERATIONS => ITERATIONS)
		PORT MAP(
		-- enter port connections here.
			clk => clk,
			reset => reset,
			mode => mode,
			x => x,
			y => y,
			z => z,
			x_res => x_res,
			y_res => y_res,
			z_res => z_res
		);
	END GENERATE PIPELINE_TRUE;

	PIPELINE_FALSE: IF PIPELINE=FALSE GENERATE
		STM : cordic_rtl
		GENERIC MAP(
			WIDTH => WIDTH,
			ITERATIONS => ITERATIONS)
		PORT MAP(
		-- enter port connections here.
			clk => clk,
			reset => reset,
			start => start,
			mode => mode,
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
