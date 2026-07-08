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
      saida <= "00000100000101100010101110111111";
    elsif unsigned(iteracao) = "00010" then
      saida <= "00000010000000101011000100100100";
    elsif unsigned(iteracao) = "00011" then
      saida <= "00000001000000000101010110001001";
    elsif unsigned(iteracao) = "00100" then
      saida <= "00000000100000000000101010101100";
    elsif unsigned(iteracao) = "00101" then
      saida <= "00000000010000000000000101010101";
    elsif unsigned(iteracao) = "00110" then
      saida <= "00000000001000000000000000101011";
    elsif unsigned(iteracao) = "00111" then
      saida <= "00000000000100000000000000000101";
    elsif unsigned(iteracao) = "01000" then
      saida <= "00000000000010000000000000000001";
    elsif unsigned(iteracao) = "01001" then
      saida <= "00000000000001000000000000000000";
    elsif unsigned(iteracao) = "01010" then
      saida <= "00000000000000100000000000000000";
    elsif unsigned(iteracao) = "01011" then
      saida <= "00000000000000010000000000000000";
    elsif unsigned(iteracao) = "01100" then
      saida <= "00000000000000001000000000000000";
    elsif unsigned(iteracao) = "01101" then
      saida <= "00000000000000000100000000000000";
    elsif unsigned(iteracao) = "01110" then
      saida <= "00000000000000000010000000000000";
    elsif unsigned(iteracao) = "01111" then
      saida <= "00000000000000000001000000000000";
    elsif unsigned(iteracao) = "10000" then
      saida <= "00000000000000000000100000000000";
    elsif unsigned(iteracao) = "10001" then
      saida <= "00000000000000000000010000000000";
    elsif unsigned(iteracao) = "10010" then
      saida <= "00000000000000000000001000000000";
    elsif unsigned(iteracao) = "10011" then
      saida <= "00000000000000000000000100000000";
    else
      saida <= (others => '0');
    end if;
  end process;

end behavioral;
