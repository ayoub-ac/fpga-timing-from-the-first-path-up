library ieee;
use ieee.std_logic_1164.all;

entity toobig is
  generic (N : positive := 21000);
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of toobig is
  signal r : std_logic_vector(N + 5 downto 0) := (others => '0');
begin
  process (clk)
  begin
    if rising_edge(clk) then
      r(5 downto 0) <= r(4 downto 0) & d;
      for i in 6 to r'high loop
        r(i) <= r(i - 1) xor (r(i - 2) and r(i - 3)) xor (r(i - 4) and r(i - 5) and r(i - 6));
      end loop;
    end if;
  end process;
  q <= r(r'high);
end architecture;
