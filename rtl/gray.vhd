library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity gray is
  port (clk_a, clk_b, en : in std_logic; q : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of gray is
  signal count : unsigned(7 downto 0) := (others => '0');
  signal ptr   : std_logic_vector(7 downto 0) := (others => '0');
  type pair is array (0 to 1) of std_logic_vector(7 downto 0);
  signal s : pair := (others => (others => '0'));
  attribute async_reg : string;
  attribute async_reg of s : signal is "true";
begin
  process (clk_a)
  begin
    if rising_edge(clk_a) then
      if en = '1' then count <= count + 1; end if;
      ptr <= std_logic_vector(count xor shift_right(count, 1));
    end if;
  end process;
  process (clk_b)
  begin
    if rising_edge(clk_b) then
      s <= (ptr, s(0)); q <= s(1);
    end if;
  end process;
end architecture;
