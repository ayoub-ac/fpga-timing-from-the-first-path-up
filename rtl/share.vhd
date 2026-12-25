library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A selection between two sums.
entity share is
  generic (W : positive := 16);
  port (clk, sel : in  std_logic;
        a, b, c  : in  unsigned(W - 1 downto 0);
        q        : out unsigned(W - 1 downto 0));
end entity;

architecture rtl of share is
begin
  -- [body
  process (clk)
  begin
    if rising_edge(clk) then
      q <= a + b when sel = '1' else a + c;
    end if;
  end process;
  -- ]body
end architecture;
