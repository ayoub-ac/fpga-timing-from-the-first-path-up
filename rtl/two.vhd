library ieee;
use ieee.std_logic_1164.all;

entity two is
  port (clk_a, clk_b, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of two is
  signal a, b : std_logic := '0';
begin
  process (clk_a)
  begin
    if rising_edge(clk_a) then
      a <= d; q <= b;
    end if;
  end process;
  process (clk_b)
  begin
    if rising_edge(clk_b) then
      b <= a;
    end if;
  end process;
end architecture;
