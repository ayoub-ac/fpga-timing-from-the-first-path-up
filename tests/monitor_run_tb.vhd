library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

-- The monitor at work for 20 us: SIZE is the strength of the vibration. For the activity file of Chapter 23.
entity monitor_run_tb is
  generic (SIZE : integer := 1000);
end entity;

architecture test of monitor_run_tb is
  signal clk, clk_cfg, limit_we, arm, fired : std_logic := '0';
  signal sample, value : signed(17 downto 0) := (others => '0');
  signal sel : unsigned(5 downto 0) := (others => '0');
begin
  clk     <= not clk after 2.5 ns;
  clk_cfg <= not clk_cfg after 4 ns;
  dut : entity work.monitor generic map (STEP => 4)
    port map (clk => clk, clk_cfg => clk_cfg, sample => sample, delay => to_unsigned(20, 10), limit_in => "000100" & x"00000000", limit_we => limit_we,
              arm => arm, fired => fired, sel => sel, value => value);
  process
    variable s1, s2 : positive := 7;
    variable r      : real;
    variable t      : real := 0.0;
  begin
    limit_we <= '1'; wait until rising_edge(clk_cfg); wait until rising_edge(clk_cfg); limit_we <= '0';
    loop
      wait until rising_edge(clk);
      uniform(s1, s2, r);
      t := t + 1.0;
      sample <= to_signed(integer(real(SIZE) * (sin(t / 40.0) + 0.1 * (r - 0.5))), 18) after 100 ps;
      arm    <= '1' after 100 ps;
    end loop;
  end process;
end architecture;
