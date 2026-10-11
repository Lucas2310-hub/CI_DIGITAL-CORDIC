library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cordic_memory_hiperbolic is
    Port( iteration : in STD_LOGIC_VECTOR (4 downto 0);
          sigma : out SIGNED (31 downto 0));
end cordic_memory_hiperbolic;

architecture Behavioral of cordic_memory_hiperbolic is
begin

  process(iteration)
  begin
    if iteration = "00000" then
      sigma <= (others => '0');
    elsif iteration = "00001" then
      sigma <= "00001000110010011111010100111101";
    elsif iteration = "00010" then
      sigma <= "00000100000101100010101110111110";
    elsif iteration = "00011" then
      sigma <= "00000010000000101011000100100011";
    elsif iteration = "00100" then
      sigma <= "00000001000000000101010110001000";
    elsif iteration = "00101" then
      sigma <= "00000000100000000000101010101100";
    elsif iteration = "00110" then
      sigma <= "00000000010000000000000101010101";
    elsif iteration = "00111" then
      sigma <= "00000000001000000000000000101010";
    elsif iteration = "01000" then
      sigma <= "00000000000100000000000000000101";
    elsif iteration = "01001" then
      sigma <= "00000000000010000000000000000000";
    elsif iteration = "01010" then
      sigma <= "00000000000001000000000000000000";
    elsif iteration = "01011" then
      sigma <= "00000000000000100000000000000000";
    elsif iteration = "01100" then
      sigma <= "00000000000000010000000000000000";
    elsif iteration = "01101" then
      sigma <= "00000000000000001000000000000000";
    elsif iteration = "01110" then
      sigma <= "00000000000000000100000000000000";
    elsif iteration = "01111" then
      sigma <= "00000000000000000010000000000000";
    elsif iteration = "10000" then
      sigma <= "00000000000000000001000000000000";
    elsif iteration = "10001" then
      sigma <= "00000000000000000000100000000000";
    elsif iteration = "10010" then
      sigma <= "00000000000000000000010000000000";
    elsif iteration = "10011" then
      sigma <= "00000000000000000000001000000000";
    elsif iteration = "10100" then
      sigma <= "00000000000000000000000100000000";
    else
      sigma <= (others => '0');
    end if;
  end process;

end Behavioral;
