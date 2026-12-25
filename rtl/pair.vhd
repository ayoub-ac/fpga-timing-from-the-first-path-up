library ieee;
use ieee.std_logic_1164.all;

entity pair is
  port (clk : in std_logic;
        x   : in std_logic_vector(4 downto 0);
        odd, all_on : out std_logic);
end entity;

architecture rtl of pair is
  signal r : std_logic_vector(4 downto 0);
begin
  -- [body
  process (clk)
  begin
    if rising_edge(clk) then
      r <= x;
      odd <= r(0) xor r(1) xor r(2) xor r(3) xor r(4);
      all_on <= r(0) and r(1) and r(2) and r(3) and r(4);
    end if;
  end process;
  -- ]body
end architecture;
