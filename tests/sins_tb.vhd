library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- All six mistakes of rtl/sins.vhd pass this test: ghdl -a, -e, -r --std=08 (see tests/sins.sh)
entity sins_tb is
end entity;

architecture test of sins_tb is
  signal clk, slow, stop : std_logic := '0';
  signal go, rst_a : std_logic := '1';
  signal rst_b : std_logic := '0';
  signal a, b : signed(17 downto 0) := (others => '0');
  signal addr : unsigned(9 downto 0) := (others => '0');
  signal p    : signed(35 downto 0);
  signal q    : std_logic_vector(17 downto 0);
  signal x, y, z : std_logic;
begin
  clk <= not clk after 5 ns when stop = '0';
  dut : entity work.sins port map (clk, slow, go, rst_a, rst_b, a, b, addr, p, q, x, y, z);
  process
    procedure ticks(n : positive) is
    begin
      for i in 1 to n loop wait until falling_edge(clk); end loop;      -- the inputs change while the clock is 0
    end procedure;
  begin
    ticks(2); rst_a <= '0';
    a <= to_signed(-1234, 18); b <= to_signed(567, 18); addr <= to_unsigned(77, 10);
    ticks(6);
    assert p = -1234 * 567 report "product" severity failure;
    assert signed(q) = -1234 report "memory" severity failure;
    slow <= '1'; ticks(4);
    assert y = '1' report "slow input" severity failure;
    -- the memory without a register: set, keep, reset, keep (never release both inputs at once: the simulation would not end)
    go <= '0'; rst_b <= '1'; ticks(1); assert z = '1' report "set" severity failure;
    go <= '1'; ticks(1); assert z = '1' report "keep 1" severity failure;
    rst_b <= '0'; ticks(1); assert z = '0' report "reset" severity failure;
    rst_b <= '1'; ticks(1); assert z = '0' report "keep 0" severity failure;
    -- the gated clock counts only while go is 1
    rst_b <= '0'; ticks(300);
    report "sins ok, x has been " & std_logic'image(x);
    stop <= '1'; wait;
  end process;
end architecture;
