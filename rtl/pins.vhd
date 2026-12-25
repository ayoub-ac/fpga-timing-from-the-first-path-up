library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

-- One input and one output register at the pins, with three kinds of clock.
entity pins is
  generic (WAY : natural := 0);
  port (clk, d : in std_logic; q, clk_out : out std_logic);
end entity;

architecture rtl of pins is
  signal c, clk_i, u, fb, fbg : std_logic;
  signal di, dq, qo : std_logic := '0';
  signal high, low : std_logic;
  attribute iob : string;
  attribute iob of di, qo : signal is "true";
begin
  direct : if WAY /= 1 generate      -- the clock pin and a BUFG
    c <= clk;
  end generate;
  -- [mmcm
  deskewed : if WAY = 1 generate     -- an MMCM with the BUFG in its loop
    m : MMCME2_BASE
      generic map (CLKIN1_PERIOD => 10.0, CLKFBOUT_MULT_F => 10.0,
                   CLKOUT0_DIVIDE_F => 10.0)
      port map (CLKIN1 => clk, CLKFBIN => fbg, CLKFBOUT => fb,
                CLKOUT0 => u, PWRDWN => '0', RST => '0');
    loop_buffer : BUFG port map (I => fb, O => fbg);
    clock_buffer : BUFG port map (I => u, O => c);
  end generate;
  -- ]mmcm

  process (c)
  begin
    if rising_edge(c) then
      di <= d; dq <= not di; qo <= dq;
    end if;
  end process;
  q <= qo;

  high <= '0' when WAY = 3 else '1';  -- 3: half a period later
  low  <= not high;
  -- [forward
  forward : ODDR
    generic map (DDR_CLK_EDGE => "SAME_EDGE")
    port map (C => c, CE => '1', D1 => high, D2 => low,
              R => '0', S => '0', Q => clk_out);
  -- ]forward
end architecture;
