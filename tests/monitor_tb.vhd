library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

-- Every version of the monitor must keep the same 64 samples. Compared with a model that is written without hardware.
entity monitor_tb is
  generic (STEP : natural := 0; SEED : positive := 1);
end entity;

architecture test of monitor_tb is
  signal clk, clk_cfg, limit_we, arm, fired, stop : std_logic := '0';
  signal sample, value : signed(17 downto 0) := (others => '0');
  signal limit : unsigned(37 downto 0) := (others => '0');
  signal sel   : unsigned(5 downto 0) := (others => '0');
begin
  clk     <= not clk after 2.5 ns when stop = '0';
  clk_cfg <= not clk_cfg after 4 ns when stop = '0';

  registers : if STEP < 5 generate
    dut : entity work.monitor generic map (STEP => STEP)
      port map (clk => clk, clk_cfg => clk_cfg, sample => sample, delay => to_unsigned(20, 10), limit_in => limit, limit_we => limit_we,
                arm => arm, fired => fired, sel => sel, value => value);
  end generate;
  ring : if STEP = 5 generate
    dut : entity work.monitor_ring
      port map (clk => clk, clk_cfg => clk_cfg, sample => sample, delay => to_unsigned(20, 10), limit_in => limit, limit_we => limit_we,
                arm => arm, fired => fired, sel => sel, value => value);
  end generate;

  process
    type ints is array (natural range <>) of integer;
    variable sent   : ints(0 to 9999) := (others => 0);
    variable s1, s2 : positive;
    variable r, amp : real;
    variable n, at, shift, found : integer := 0;
    variable e      : real;
    procedure send(size : real) is
    begin
      uniform(s1, s2, r);
      sent(n) := integer((r - 0.5) * 2.0 * size);
      sample  <= to_signed(sent(n), 18);
      n := n + 1;
      wait until rising_edge(clk);
    end procedure;
  begin
    s1 := SEED; s2 := 77 * SEED;
    wait until rising_edge(clk_cfg);
    limit    <= to_unsigned(4, 6) & x"00000000";
    limit_we <= '1';
    wait until rising_edge(clk_cfg);
    limit_we <= '0';
    for i in 1 to 100 loop send(100.0); end loop;
    arm <= '1';
    send(100.0);
    arm <= '0';
    for i in 1 to 200 loop send(20000.0); end loop;
    assert fired = '0' report "fired too early" severity failure;
    for i in 1 to 400 loop send(70000.0); end loop;
    assert fired = '1' report "never fired" severity failure;
    -- the model: the first eight samples whose energy is larger than the limit
    for i in 110 to n - 1 loop
      e := 0.0;
      for k in 0 to 7 loop e := e + real(sent(i - k)) ** 2; end loop;
      if e > 4.0 * 2.0 ** 32 then at := i; exit; end if;
    end loop;
    -- which sample is at place 0, and are the 63 others right?
    for i in 0 to 63 loop
      sel <= to_unsigned(i, 6);
      wait until rising_edge(clk); wait until rising_edge(clk); wait until rising_edge(clk);
      wait for 1 ns;
      if i = 0 then
        found := 0;
        for c in -8 to 8 loop
          if sent(at + c) = to_integer(value) then shift := c; found := found + 1; end if;
        end loop;
        assert found = 1 report "place 0 is not near the event" severity failure;
      end if;
      assert to_integer(value) = sent(at + shift - i) report "wrong sample at " & integer'image(i) severity failure;
    end loop;
    report "step " & integer'image(STEP) & " ok, newest sample is the event plus " & integer'image(shift);
    stop <= '1';
    wait;
  end process;
end architecture;
