library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library work;
use work.cordic_pkg.all;
use work.project_config_pkg.all;

entity cordic_memory is
	Generic(
		WIDTH: natural range SMALL_CONFIG.DATA_WIDTH to BIG_CONFIG.DATA_WIDTH := CFG.DATA_WIDTH;
		ITERATIONS: natural range SMALL_CONFIG.ITERATIONS TO BIG_CONFIG.ITERATIONS := CFG.ITERATIONS);
    Port(
        iteration : in STD_LOGIC_VECTOR (4 downto 0);
        mode    : in STD_LOGIC; -- 0: hyperbolic, 1: trigonometric
        sigma : out SIGNED (31 downto 0)
        );
end cordic_memory;

architecture Behavioral of cordic_memory is

    COMPONENT cordic_memory_hiperbolic IS
	Port( 
		iteration : in STD_LOGIC_VECTOR (4 downto 0);
        sigma : out SIGNED (CFG.DATA_WIDTH-1 downto 0)
	);
	END COMPONENT;
    
    COMPONENT cordic_memory_trigon IS
	Port( 
		iteration : in STD_LOGIC_VECTOR (4 downto 0);
        sigma : out SIGNED (CFG.DATA_WIDTH-1 downto 0)
	);
	END COMPONENT;
    
    signal sigma_h, sigma_t: SIGNED (CFG.DATA_WIDTH-1 downto 0);

begin

    cordic_memory_hiperbolic_inst : cordic_memory_hiperbolic
        port map(
            iteration => iteration,
            sigma => sigma_h
        );

    cordic_memory_trigon_inst : cordic_memory_trigon
        port map(
            iteration => iteration,
            sigma => sigma_t
        );

    process(mode, sigma_h, sigma_t)
    begin
        if mode = '0' then
            sigma <= sigma_h;
        else
            sigma <= sigma_t;
        end if;
    end process;

end behavioral;
