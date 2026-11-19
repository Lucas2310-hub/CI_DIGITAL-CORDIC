-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

library work;
use work.cordic_pkg.all;
use work.project_config_pkg.all;


entity cordic_rtl is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
	-- enter port declarations here
		clk, reset, start: in std_logic;
		mode: in std_logic; -- 0: hyperbolic, 1: trigonometric
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
end cordic_rtl;


ARCHITECTURE Structural OF cordic_rtl IS
	-- insert local declarations here

	COMPONENT stm_cordic IS
	Port(
	-- enter port declarations here
		clk, reset, start, finished: in std_logic;
		save, rst_op, s_res : out std_logic
	);
	END COMPONENT;

	COMPONENT op_block_cordic IS
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
	-- enter port declarations here
		clk, save, rst_op: in std_logic;
		mode: in std_logic; -- 0: hyperbolic, 1: trigonometric
		finished: out std_logic;
		iteration: out std_logic_vector(4 DOWNTO 0);
		sigma: in signed(WIDTH-1 DOWNTO 0);
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
	END COMPONENT;

	COMPONENT cordic_memory IS
	Port( 
		iteration : in STD_LOGIC_VECTOR (4 downto 0);
		mode	: in STD_LOGIC; -- 0: hyperbolic, 1: trigonometric
        sigma : out SIGNED (CFG.DATA_WIDTH-1 downto 0)
	);
	END COMPONENT;
	
	SIGNAL rst_op, s_res, save, finished_sig: STD_LOGIC;
	SIGNAL mode_sig: STD_LOGIC;
	SIGNAL iteration: STD_LOGIC_VECTOR (4 downto 0);
	SIGNAL sigma: SIGNED (WIDTH-1 downto 0);
	
BEGIN

	
	STATE_MACHINE : stm_cordic
	PORT MAP(
	-- enter port connections here.
		clk => clk,
		reset => reset,
		start => start,
		finished => finished_sig,
		save => save,
		rst_op => rst_op,
		s_res => s_res
	);
	
	OP_BLOCK: op_block_cordic
	GENERIC MAP(
		WIDTH => WIDTH,
		ITERATIONS => ITERATIONS)
	PORT MAP(
		clk => clk,
		save => save,
		rst_op => rst_op,
		mode => mode_sig,
		finished => finished_sig,
		iteration => iteration,
		sigma => sigma,
		x => x,
		y => y,
		z => z,
		x_res => x_res,
		y_res => y_res,
		z_res => z_res
	);

	MEMORY: cordic_memory
	PORT MAP(
		iteration => iteration,
		mode => mode_sig,
		sigma => sigma
	);

	process(clk, reset)
	begin
		if reset = '1' then
			mode_sig <= '0';
		elsif rising_edge(clk) then
			if start = '1' and save = '0' then
				mode_sig <= mode;
			else
				mode_sig <= mode_sig;
			end if;
		end if;

	end process;
	
	
	finished <= s_res;

END Structural;
