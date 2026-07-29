-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

library work;
use work.project_config_pkg.all;


entity hiperbolic_cordic is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
	Port(
	-- enter port declarations here
		clk, reset, start: in std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0);
		finished : out std_logic
	);
end hiperbolic_cordic;


ARCHITECTURE Structural OF hiperbolic_cordic IS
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
		clk, save, rst_op, s_res: in std_logic;
		finished: out std_logic;
		x, y, z: in std_logic_vector(WIDTH-1 DOWNTO 0);
		x_res, y_res, z_res: out std_logic_vector(WIDTH-1 DOWNTO 0)
	);
	END COMPONENT;

	COMPONENT cordic_memory IS
	Port( 
		iteracao : in STD_LOGIC_VECTOR (4 downto 0);
        saida : out SIGNED (CFG.DATA_WIDTH-1 downto 0)
	);
	END COMPONENT;
	
	SIGNAL rst_op, s_res, save, finished_sig: STD_LOGIC;
	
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
		s_res => s_res,
		finished => finished_sig,
		x => x,
		y => y,
		z => z,
		x_res => x_res,
		y_res => y_res,
		z_res => z_res
	);

	
	
	finished <= s_res;

END Structural;
