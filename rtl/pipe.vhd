library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pipe is
  generic (EXTRA : natural := 0);         -- registers in slices on each way
  port (clk, we : in std_logic;
        d : in std_logic_vector(35 downto 0);
        q : out std_logic_vector(35 downto 0));
end entity;

architecture rtl of pipe is
  type memory is array (0 to 1023) of std_logic_vector(35 downto 0);
  signal a, b : memory;
  attribute ram_style : string;
  attribute ram_style of a, b : signal is "block";
  signal na, nb : unsigned(9 downto 0) := (others => '0');  -- one for each memory
  attribute dont_touch : string;
  attribute dont_touch of na, nb : signal is "true";
  signal a1, a2, b1, b2 : std_logic_vector(35 downto 0);
  signal x, y : signed(17 downto 0);
  signal m, p : signed(35 downto 0);
  type delay is array (0 to EXTRA) of std_logic_vector(35 downto 0);
  signal there, back : delay;
  attribute shreg_extract : string;
  attribute shreg_extract of there, back : signal is "no";
begin
  -- [body
  there(0) <= a2;
  back(0)  <= std_logic_vector(p);
  q        <= b2;
  process (clk)
  begin
    if rising_edge(clk) then
      na <= na + 1;
      nb <= nb + 1;
      if we = '1' then
        a(to_integer(na)) <= d;
      end if;
      a1 <= a(to_integer(na));            -- first memory
      a2 <= a1;                           -- its output register
      x  <= signed(there(EXTRA)(17 downto 0));
      y  <= signed(there(EXTRA)(35 downto 18));
      m  <= x * y;                        -- DSP slice
      p  <= m;
      b(to_integer(nb)) <= back(EXTRA);   -- second memory
      b1 <= b(to_integer(not nb));
      b2 <= b1;
      for i in 1 to EXTRA loop
        there(i) <= there(i - 1);
        back(i)  <= back(i - 1);
      end loop;
    end if;
  end process;
  -- ]body
end architecture;
