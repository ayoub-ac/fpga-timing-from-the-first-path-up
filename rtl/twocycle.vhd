library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A multiplier made of LUTs that gets new operands every second cycle.
entity twocycle is
  generic (N : positive := 12);
  port (clk : in std_logic; a, b : in unsigned(N - 1 downto 0);
        p : out unsigned(2 * N - 1 downto 0));
end entity;

architecture rtl of twocycle is
  signal en : std_logic := '0';
  signal x, y : unsigned(N - 1 downto 0) := (others => '0');
  signal m : unsigned(2 * N - 1 downto 0);
  attribute use_dsp : string;
  attribute use_dsp of m : signal is "no";
begin
  -- [body
  m <= x * y;
  process (clk)
  begin
    if rising_edge(clk) then
      en <= not en;
      if en = '1' then
        x <= a; y <= b;
        p <= m;
      end if;
    end if;
  end process;
  -- ]body
end architecture;
