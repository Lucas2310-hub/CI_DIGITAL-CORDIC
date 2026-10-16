library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cordic_memory_trigon is
    Port( iteration : in STD_LOGIC_VECTOR (4 downto 0);
          sigma : out SIGNED (31 downto 0));
end cordic_memory_trigon;

architecture Behavioral of cordic_memory_trigon is
begin

  process(iteration)
  begin
    if iteration = "00000" then
      sigma <= "00001100100100001111110110101010";
    elsif iteration = "00001" then
      sigma <= "00000111011010110001100111000001";
    elsif iteration = "00010" then
      sigma <= "00000011111010110110111010111111";
    elsif iteration = "00011" then
      sigma <= "00000001111111010101101110101001";
    elsif iteration = "00100" then
      sigma <= "00000000111111111010101011011101";
    elsif iteration = "00101" then
      sigma <= "00000000011111111111010101010110";
    elsif iteration = "00110" then
      sigma <= "00000000001111111111111010101010";
    elsif iteration = "00111" then
      sigma <= "00000000000111111111111111010101";
    elsif iteration = "01000" then
      sigma <= "00000000000011111111111111111010";
    elsif iteration = "01001" then
      sigma <= "00000000000001111111111111111111";
    elsif iteration = "01010" then
      sigma <= "00000000000000111111111111111111";
    elsif iteration = "01011" then
      sigma <= "00000000000000011111111111111111";
    elsif iteration = "01100" then
      sigma <= "00000000000000001111111111111111";
    elsif iteration = "01101" then
      sigma <= "00000000000000000111111111111111";
    elsif iteration = "01110" then
      sigma <= "00000000000000000011111111111111";
    elsif iteration = "01111" then
      sigma <= "00000000000000000001111111111111";
    elsif iteration = "10000" then
      sigma <= "00000000000000000000111111111111";
    elsif iteration = "10001" then
      sigma <= "00000000000000000000011111111111";
    elsif iteration = "10010" then
      sigma <= "00000000000000000000001111111111";
    elsif iteration = "10011" then
      sigma <= "00000000000000000000000111111111";
    elsif iteration = "10100" then
      sigma <= "00000000000000000000000011111111";
    else
      sigma <= (others => '0');
    end if;
  end process;

end Behavioral;
