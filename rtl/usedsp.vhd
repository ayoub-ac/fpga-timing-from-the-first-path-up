library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A product and a sum, with registers, in DSP slices or in LUTs.
entity usedsp is
  generic (MULT, ADD : string := "auto");
  port (clk     : in  std_logic;
        a, b    : in  signed(11 downto 0);
        x       : in  unsigned(31 downto 0);
        product : out signed(23 downto 0);
        sum     : out unsigned(31 downto 0));
end entity;

architecture rtl of usedsp is
  -- [body
  signal ar, br : signed(11 downto 0);
  signal p1, p2 : signed(23 downto 0);
  signal acc    : unsigned(31 downto 0) := (others => '0');
  attribute use_dsp : string;
  attribute use_dsp of p1  : signal is MULT;
  attribute use_dsp of acc : signal is ADD;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      ar  <= a;
      br  <= b;
      p1  <= ar * br;
      p2  <= p1;
      acc <= acc + x;
    end if;
  end process;
  product <= p2;
  sum     <= acc;
  -- ]body
end architecture;
