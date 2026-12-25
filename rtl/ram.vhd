library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram is
  generic (AW : positive := 10;             -- 2**AW words
           DW : positive := 32;             -- bits of a word
           OUTREG : boolean := false;       -- one more register behind the memory
           STYLE : string := "block";
           COLLISION : string := "auto";
           DECOMP : string := "default";
           HEIGHT : integer := -1);
  port (clk, we : in  std_logic;
        wa, ra : in  std_logic_vector(AW - 1 downto 0);
        d, k : in  std_logic_vector(DW - 1 downto 0);
        q : out std_logic_vector(DW - 1 downto 0));
end entity;

architecture rtl of ram is
  type memory is array (0 to 2**AW - 1) of std_logic_vector(DW - 1 downto 0);
  signal mem : memory;
  attribute ram_style : string;
  attribute ram_style of mem : signal is STYLE;
  attribute ram_decomp : string;
  attribute ram_decomp of mem : signal is DECOMP;
  attribute cascade_height : integer;
  attribute cascade_height of mem : signal is HEIGHT;
  attribute rw_addr_collision : string;
  attribute rw_addr_collision of mem : signal is COLLISION;
  signal we1 : std_logic;
  signal wa1, ra1 : unsigned(AW - 1 downto 0);
  signal d1, k1, word1, word2 : std_logic_vector(DW - 1 downto 0);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      we1 <= we;
      wa1 <= unsigned(wa);
      ra1 <= unsigned(ra);
      d1  <= d;
      k1  <= k;
      -- [body
      if we1 = '1' then
        mem(to_integer(wa1)) <= d1;
      end if;
      word1 <= mem(to_integer(ra1));      -- the memory
      word2 <= word1;                     -- its output register
      if OUTREG then
        q <= word2 xor k1;
      else
        q <= word1 xor k1;
      end if;
      -- ]body
    end if;
  end process;
end architecture;
