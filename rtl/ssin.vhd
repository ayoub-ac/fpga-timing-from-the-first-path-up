library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

-- One data bit that arrives together with its own clock.
entity ssin is
  port (dclk, d, ref_200 : in std_logic; q, rdy : out std_logic);
end entity;

architecture rtl of ssin is
  signal pin_clk, clk_io, clk_div, pin_d, late, ref : std_logic;
  signal first, second : std_logic := '0';
  attribute iob : string;
  attribute iob of first : signal is "true";
begin
  -- [body
  b0 : IBUF  port map (I => dclk, O => pin_clk);
  b1 : BUFIO port map (I => pin_clk, O => clk_io);
  b2 : BUFR  generic map (BUFR_DIVIDE => "BYPASS")
       port map (I => pin_clk, CE => '1', CLR => '0', O => clk_div);
  b3 : IBUF  port map (I => d, O => pin_d);
  taps : IDELAYE2
    generic map (IDELAY_TYPE => "FIXED", IDELAY_VALUE => 0,
                 REFCLK_FREQUENCY => 200.0, DELAY_SRC => "IDATAIN")
    port map (IDATAIN => pin_d, DATAOUT => late, DATAIN => '0',
              C => '0', CE => '0', INC => '0', LD => '0', LDPIPEEN => '0',
              CINVCTRL => '0', CNTVALUEIN => "00000", REGRST => '0');
  first  <= late  when rising_edge(clk_io);    -- in the ILOGIC
  second <= first when rising_edge(clk_div);   -- in a slice
  -- ]body
  g : BUFG port map (I => ref_200, O => ref);
  control : IDELAYCTRL port map (REFCLK => ref, RST => '0', RDY => rdy);
  q <= second;
end architecture;
