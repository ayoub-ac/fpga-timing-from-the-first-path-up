library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

-- A register pair whose clocks come from the pin, an MMCM or a PLL.
entity clkgen is
  generic (KIND : string := "none"; M : real := 10.0; D : positive := 1;
           O1, O2 : real := 10.0);
  port (clk, d_in : in std_logic; q : out std_logic);
end entity;

architecture rtl of clkgen is
  signal c1, c2, u1, u2, fb, fbg, a, b : std_logic := '0';
begin
  pin : if KIND = "none" generate
    g : BUFG port map (I => clk, O => c1);
    c2 <= c1;
  end generate;
  mixed : if KIND = "mmcm" generate
    m1 : MMCME2_BASE
      generic map (CLKIN1_PERIOD => 10.0, CLKFBOUT_MULT_F => M,
                   DIVCLK_DIVIDE => D, CLKOUT0_DIVIDE_F => O1,
                   CLKOUT1_DIVIDE => integer(O2))
      port map (CLKIN1 => clk, CLKFBIN => fbg, CLKFBOUT => fb,
                CLKOUT0 => u1, CLKOUT1 => u2, PWRDWN => '0', RST => '0');
  end generate;
  phase : if KIND = "pll" generate
    p1 : PLLE2_BASE
      generic map (CLKIN1_PERIOD => 10.0, CLKFBOUT_MULT => integer(M),
                   DIVCLK_DIVIDE => D, CLKOUT0_DIVIDE => integer(O1),
                   CLKOUT1_DIVIDE => integer(O2))
      port map (CLKIN1 => clk, CLKFBIN => fbg, CLKFBOUT => fb,
                CLKOUT0 => u1, CLKOUT1 => u2, PWRDWN => '0', RST => '0');
  end generate;
  both : if KIND /= "none" generate
    g0 : BUFG port map (I => fb, O => fbg);
    g1 : BUFG port map (I => u1, O => c1);
    g2 : BUFG port map (I => u2, O => c2);
  end generate;

  process (c1)
  begin
    if rising_edge(c1) then
      a <= d_in; b <= a;
    end if;
  end process;
  process (c2)
  begin
    if rising_edge(c2) then
      q <= b;
    end if;
  end process;
end architecture;
