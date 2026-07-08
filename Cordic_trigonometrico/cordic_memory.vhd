library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cordic_memory is
    Port( iteracao : in STD_LOGIC_VECTOR (4 downto 0);
          saida : out STD_LOGIC_VECTOR (31 downto 0));
end cordic_memory;

architecture Behavioral of cordic_memory is

begin

  process(iteracao)
  begin
    if unsigned(iteracao) = "00000" then
      saida <= (others => '0');
    elsif unsigned(iteracao) = "00001" then
      saida <= "00000111011010110001100111000001";
    elsif unsigned(iteracao) = "00010" then
      saida <= "00000011111010110110111010111111";
    elsif unsigned(iteracao) = "00011" then
      saida <= "00000001111111010101101110101010";
    elsif unsigned(iteracao) = "00100" then
      saida <= "00000000111111111010101011011110";
    elsif unsigned(iteracao) = "00101" then
      saida <= "00000000011111111111010101010111";
    elsif unsigned(iteracao) = "00110" then
      saida <= "00000000001111111111111010101011";
    elsif unsigned(iteracao) = "00111" then
      saida <= "00000000000111111111111111010101";
    elsif unsigned(iteracao) = "01000" then
      saida <= "00000000000011111111111111111011";
    elsif unsigned(iteracao) = "01001" then
      saida <= "00000000000001111111111111111111";
    elsif unsigned(iteracao) = "01010" then
      saida <= "00000000000001000000000000000000";
    elsif unsigned(iteracao) = "01011" then
      saida <= "00000000000000100000000000000000";
    elsif unsigned(iteracao) = "01100" then
      saida <= "00000000000000010000000000000000";
    elsif unsigned(iteracao) = "01101" then
      saida <= "00000000000000001000000000000000";
    elsif unsigned(iteracao) = "01110" then
      saida <= "00000000000000000100000000000000";
    elsif unsigned(iteracao) = "01111" then
      saida <= "00000000000000000010000000000000";
    elsif unsigned(iteracao) = "10000" then
      saida <= "00000000000000000001000000000000";
    elsif unsigned(iteracao) = "10001" then
      saida <= "00000000000000000000100000000000";
    elsif unsigned(iteracao) = "10010" then
      saida <= "00000000000000000000010000000000";
    elsif unsigned(iteracao) = "10011" then
      saida <= "00000000000000000000001000000000";
    else
      saida <= (others => '0');
    end if;
  end process;

end behavioral;
