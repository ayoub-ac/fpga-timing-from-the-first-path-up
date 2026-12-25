library ieee;
use ieee.std_logic_1164.all;

entity after_delay is
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of after_delay is
  signal a, n1, n2, n3, n4 : std_logic := '0';
begin
  -- [after_delay
  n1 <= not a  after 1 ns;
  n2 <= not n1 after 1 ns;
  n3 <= not n2 after 1 ns;
  n4 <= not n3 after 1 ns;
  -- ]after_delay
  process (clk)
  begin
    if rising_edge(clk) then
      a <= d;
      q <= n4;
    end if;
  end process;
end architecture;
