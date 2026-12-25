library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library unisim;
use unisim.vcomponents.all;

-- A small design with everything that a constraint file has to describe:
-- two clocks from outside, one made inside, a slow path and a crossing.
entity cons is
  port (clk, sclk : in  std_logic;
        a         : in  unsigned(15 downto 0);
        y         : out unsigned(31 downto 0);
        seen      : out std_logic;
        led       : out std_logic);
end entity;

architecture rtl of cons is
  signal a_in, x : unsigned(15 downto 0) := (others => '0');
  signal r       : unsigned(31 downto 0) := (others => '0');
  signal n       : unsigned(1 downto 0)  := "00";
  signal half    : std_logic := '0';
  signal half_g  : std_logic;
  signal blink   : unsigned(15 downto 0) := (others => '0');
  signal flag    : std_logic := '0';
  signal sync    : std_logic_vector(1 downto 0) := "00";
  attribute use_dsp   : string;
  attribute use_dsp   of r    : signal is "no";
  attribute async_reg : string;
  attribute async_reg of sync : signal is "true";
begin
  -- [slow
  -- the square is calculated in LUTs and has four cycles of time
  process (clk)
  begin
    if rising_edge(clk) then
      n    <= n + 1;
      a_in <= a;
      if n = 0 then
        x    <= a_in;
        r    <= x * x;
        flag <= not flag;
      end if;
    end if;
  end process;
  -- ]slow
  y <= r;

  -- [half
  half  <= not half when rising_edge(clk);
  u_buf : BUFG port map (I => half, O => half_g);
  blink <= blink + 1 when rising_edge(half_g);
  -- ]half
  led <= blink(15);

  sync <= sync(0) & flag when rising_edge(sclk);
  seen <= sync(1);
end architecture;
