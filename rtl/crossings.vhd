library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Nine ways from clk_a to clk_b.
entity crossings is
  port (clk_a, clk_b, rst_a : in std_logic;
        go    : in std_logic_vector(7 downto 0);
        word  : in std_logic_vector(7 downto 0);
        q     : out std_logic_vector(7 downto 0);
        q_bus, q_each, q_word : out std_logic_vector(7 downto 0));
end entity;

architecture rtl of crossings is
  signal g, gg : std_logic_vector(7 downto 0) := (others => '0');
  signal bus4, each_a, hold_a : std_logic_vector(7 downto 0) := (others => '0');
  signal s2, s3, s6, s7, s8, s9 : std_logic_vector(1 downto 0) := "00";
  signal req : std_logic_vector(2 downto 0) := "000";
  type pair is array (0 to 1) of std_logic_vector(7 downto 0);
  signal each_b : pair := (others => (others => '0'));
  signal rst_reg : std_logic := '1';
  attribute async_reg : string;
  attribute async_reg of s3, s6, s7, s8, s9, each_b, req : signal is "true";
  attribute shreg_extract : string;
  attribute shreg_extract of s2 : signal is "no";
begin
  process (clk_a)
  begin
    if rising_edge(clk_a) then
      g <= go; bus4 <= word; each_a <= not word; rst_reg <= rst_a;
      if go(7) = '1' then hold_a <= word; end if;
    end if;
  end process;

  process (clk_b)
  begin
    if rising_edge(clk_b) then
      q(0) <= g(0);                          -- 1: one bit, one flip-flop
      s2 <= s2(0) & g(1); q(1) <= s2(1);     -- 2: two, without the attribute
      s3 <= s3(0) & g(2); q(2) <= s3(1);     -- 3: two, with the attribute
      q_bus <= bus4;                         -- 4: a word, one flip-flop each
      each_b <= (each_a, each_b(0));         -- 5: a word, two for every bit
      q_each <= each_b(1);
      s6 <= s6(0) & (g(3) and g(4)); q(3) <= s6(1);  -- 6: logic in front
      s7 <= s7(0) & g(5); s8 <= s8(0) & g(5);        -- 7: one bit, twice
      q(4) <= s7(1) and s8(1);
      req <= req(1 downto 0) & g(6);         -- 8: a word that waits
      if req(1) /= req(2) then q_word <= hold_a; end if;
      q(5) <= s9(1);
    end if;
  end process;

  process (clk_b, rst_reg)                   -- 9: the end of a reset
  begin
    if rst_reg = '1' then
      s9 <= "11";
    elsif rising_edge(clk_b) then
      s9 <= s9(0) & '0';
    end if;
  end process;
  q(7 downto 6) <= "00";
end architecture;
