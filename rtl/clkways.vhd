library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

-- N flip-flops that work at half the frequency of clk, in five ways.
entity clkways is
  generic (WAY : natural := 0; N : positive := 64);
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of clkways is
  signal x, half, c : std_logic := '0';
  signal en : std_logic := '1';
  signal r : std_logic_vector(N - 1 downto 0) := (others => '0');
  attribute shreg_extract : string;
  attribute shreg_extract of r : signal is "no";
begin
  process (clk)
  begin
    if rising_edge(clk) then
      x    <= d;
      half <= not half;
    end if;
  end process;

  -- [ways
  enable : if WAY = 0 generate      -- all at clk, with an enable
    c <= clk; en <= half;
  end generate;
  divided : if WAY = 1 generate     -- a flip-flop makes a clock
    c <= half;
  end generate;
  gated : if WAY = 2 generate       -- a LUT makes a clock
    c <= clk and half;
  end generate;
  buffered : if WAY = 3 generate    -- a clock buffer with enable
    b : BUFGCE port map (I => clk, CE => half, O => c);
  end generate;
  regional : if WAY = 4 generate    -- a buffer that divides
    b : BUFR generic map (BUFR_DIVIDE => "2")
      port map (I => clk, CE => '1', CLR => '0', O => c);
  end generate;

  process (c)
  begin
    if rising_edge(c) then
      if en = '1' then
        r <= r(N - 2 downto 0) & x;
      end if;
    end if;
  end process;
  -- ]ways
  q <= r(N - 1);
end architecture;
