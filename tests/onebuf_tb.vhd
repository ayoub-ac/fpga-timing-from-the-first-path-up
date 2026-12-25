library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

-- Both forms of onebuf get the same 20,000 random cycles.
entity onebuf_tb is
end entity;

architecture sim of onebuf_tb is
  signal clk, we      : std_logic := '0';
  signal wa, ra       : unsigned(5 downto 0) := (others => '0');
  signal d, q1, q2    : std_logic_vector(15 downto 0) := (others => '0');
begin
  a : entity work.onebuf generic map (SHORT => true)  port map (clk, we, wa, ra, d, q1);
  b : entity work.onebuf generic map (SHORT => false) port map (clk, we, wa, ra, d, q2);

  process
    variable s1, s2 : positive := 7;
    variable r      : real;
    impure function random(n : positive) return natural is
    begin
      uniform(s1, s2, r);
      return integer(floor(r * real(n)));
    end function;
  begin
    for i in 1 to 20_000 loop
      we <= '1' when random(2) = 1 else '0';
      wa <= to_unsigned(random(64), 6);
      ra <= to_unsigned(random(64), 6);
      d  <= std_logic_vector(to_unsigned(random(65536), 16));
      wait for 5 ns; clk <= '1';
      wait for 5 ns; clk <= '0';
      assert q1 = q2 report "the two forms differ" severity failure;
    end loop;
    report "onebuf: 20000 cycles, both forms equal, last value " & to_hstring(q1);
    wait;
  end process;
end architecture;
