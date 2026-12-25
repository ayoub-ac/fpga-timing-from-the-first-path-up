library ieee;
use ieee.std_logic_1164.all;

entity hop is
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of hop is
  signal a, b : std_logic := '0';
begin
  process (clk)
  begin
    if rising_edge(clk) then
      a <= d;
      b <= not a;
    end if;
  end process;
  q <= b;
end architecture;
