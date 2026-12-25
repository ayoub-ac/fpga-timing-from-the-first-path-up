library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Three adders in a row with three registers behind them.
entity retime is
  port (clk : in  std_logic;
        d   : in  unsigned(31 downto 0);
        q   : out unsigned(15 downto 0));
end entity;

architecture rtl of retime is
  -- [body
  type word_t is array (0 to 7) of unsigned(15 downto 0);
  signal x        : word_t := (others => (others => '0'));
  signal r1, r2, r3 : unsigned(15 downto 0) := (others => '0');
begin
  process (clk)
  begin
    if rising_edge(clk) then
      x  <= (d(31 downto 16) xor d(15 downto 0)) & x(0 to 6);
      r1 <= ((x(0) + x(1)) xor (x(2) + x(3)))
          + ((x(4) + x(5)) xor (x(6) + x(7)));
      r2 <= r1;
      r3 <= r2;
    end if;
  end process;
  q <= r3;
  -- ]body
end architecture;
