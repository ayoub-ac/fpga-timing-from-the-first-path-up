library ieee;
use ieee.std_logic_1164.all;
library unisim;
use unisim.vcomponents.all;

-- A clock and a data bit that leave the chip together.
entity clkout is
  port (clk, d : in std_logic; clk_out, q : out std_logic);
end entity;

architecture rtl of clkout is
  signal d1 : std_logic := '0';
begin
  -- [oddr
  u_clk : ODDR
    generic map (DDR_CLK_EDGE => "SAME_EDGE")
    port map (C => clk, CE => '1', D1 => '1', D2 => '0',
              R => '0', S => '0', Q => clk_out);
  -- ]oddr
  process (clk)
  begin
    if rising_edge(clk) then
      d1 <= d;
      q  <= d1;
    end if;
  end process;
end architecture;
