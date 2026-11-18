-- Library and Use statements for IEEE packages
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity stm_cordic is
	Port(
	-- enter port declarations here
		clk, reset, start, finished: in std_logic;
		save, rst_op, s_res : out std_logic
	);
end stm_cordic;


ARCHITECTURE Behavioral OF stm_cordic IS
	-- insert local declarations here

	TYPE STATES IS (ST_WAIT, OPERATION, RESULT);
	SIGNAL nxt_state, act_state : STATES;
BEGIN

	STATE_MACHINE: PROCESS(clk, reset)
	BEGIN
		if(reset='1') then
			act_state <= ST_WAIT;
		elsif(rising_edge(clk)) then
			act_state <= nxt_state;
		end if;
	END PROCESS STATE_MACHINE;
	
	ST_TRANSITION_OUTPUTS: PROCESS(act_state, start, finished)
	BEGIN
		rst_op 	<= '0';
		save	<= '0';
		s_res	<= '0';
		case (act_state) is
			when ST_WAIT =>
				rst_op <= '1';

				if start='1' then
					nxt_state <= OPERATION;
				else
					nxt_state <= ST_WAIT;
				end if;
		
			when OPERATION =>
				save <= '1';
				
				if finished='1' then
					nxt_state <= RESULT;
				else
					nxt_state <= OPERATION;
				end if;
					
			when RESULT =>
				s_res <= '1';
				
				if start='1' then
					nxt_state <= OPERATION;
				else
					nxt_state <= RESULT;
				end if;
			
			when others =>
				nxt_state <= ST_WAIT;
		end case;
			
	END PROCESS ST_TRANSITION_OUTPUTS;

END Behavioral;
