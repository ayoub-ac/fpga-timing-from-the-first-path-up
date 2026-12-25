library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The clock divider of the logic analyzer as a block of its own:
-- sample is 1 in every (divide + 1)th cycle.
entity sampler is
  generic (W : positive := 16);
  port (clk    : in  std_logic;
        arm    : in  std_logic;
        divide : in  unsigned(W - 1 downto 0);
        sample : out std_logic := '0');
end entity;

architecture rtl of sampler is
  signal div : unsigned(W - 1 downto 0) := (others => '0');
begin
  -- [body
  process (clk)
  begin
    if rising_edge(clk) then
      sample <= '0';
      div    <= div - 1;
      if div = 0 or arm = '1' then
        div    <= divide;
        sample <= not arm;
      end if;
    end if;
  end process;
  -- ]body
end architecture;
