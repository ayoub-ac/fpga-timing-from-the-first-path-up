library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 64 words of 16 bits, written in two ways that simulate in the same way.
entity onebuf is
  generic (SHORT : boolean := true);
  port (clk, we      : in  std_logic;
        waddr, raddr : in  unsigned(5 downto 0);
        d            : in  std_logic_vector(15 downto 0);
        q            : out std_logic_vector(15 downto 0));
end entity;

architecture rtl of onebuf is
  type ram_t is array (0 to 63) of std_logic_vector(15 downto 0);
  signal ram : ram_t;
begin
  form : if SHORT generate
    -- [short
    ram(to_integer(waddr)) <= d when rising_edge(clk) and we = '1';
    -- ]short
  else generate
    -- [long
    process (clk)
    begin
      if rising_edge(clk) then
        if we = '1' then
          ram(to_integer(waddr)) <= d;
        end if;
      end if;
    end process;
    -- ]long
  end generate;
  q <= ram(to_integer(raddr)) when rising_edge(clk);
end architecture;
