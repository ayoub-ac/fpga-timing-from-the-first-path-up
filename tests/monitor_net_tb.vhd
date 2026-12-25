library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

-- The routed netlist of the monitor at work for 20 us, for the activity file of Chapter 23. SIZE is the strength of the vibration.
entity monitor_net_tb is
  generic (SIZE : integer := 1000);
end entity;

architecture test of monitor_net_tb is
  component monitor is
    port (clk, clk_cfg : in std_logic; sample : in std_logic_vector(17 downto 0); delay : in std_logic_vector(9 downto 0);
          limit_in : in std_logic_vector(37 downto 0); limit_we, arm : in std_logic; fired : out std_logic;
          sel : in std_logic_vector(5 downto 0); value : out std_logic_vector(17 downto 0));
  end component;
  signal clk, clk_cfg, limit_we, arm, fired : std_logic := '0';
  signal sample, value : std_logic_vector(17 downto 0) := (others => '0');
  signal sel : std_logic_vector(5 downto 0) := (others => '0');
begin
  clk     <= not clk after 2.5 ns;
  clk_cfg <= not clk_cfg after 4 ns;
  dut : monitor
    port map (clk => clk, clk_cfg => clk_cfg, sample => sample, delay => "0000010100", limit_in => "000100" & x"00000000", limit_we => limit_we,
              arm => arm, fired => fired, sel => sel, value => value);
  process
    variable s1, s2 : positive := 7;
    variable r, t   : real := 0.0;
  begin
    wait for 200 ns;
    limit_we <= '1'; wait until rising_edge(clk_cfg); wait until rising_edge(clk_cfg); limit_we <= '0';
    loop
      wait until rising_edge(clk);
      uniform(s1, s2, r);
      t := t + 1.0;
      sample <= std_logic_vector(to_signed(integer(real(SIZE) * (sin(t / 40.0) + 0.1 * (r - 0.5))), 18)) after 1 ns;
      if t mod 1000.0 = 5.0 then arm <= '1' after 1 ns; else arm <= '0' after 1 ns; end if;     -- every 5 us
    end loop;
  end process;
end architecture;
