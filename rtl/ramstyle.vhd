library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- One memory, four ways to build it.
entity ramstyle is
  generic (AW : positive := 6; W : positive := 16; STYLE : string := "auto");
  port (clk, we      : in  std_logic;
        waddr, raddr : in  unsigned(AW - 1 downto 0);
        d            : in  std_logic_vector(W - 1 downto 0);
        q            : out std_logic_vector(W - 1 downto 0));
end entity;

architecture rtl of ramstyle is
  -- [body
  type ram_t is array (0 to 2 ** AW - 1)
    of std_logic_vector(W - 1 downto 0);
  signal ram : ram_t;
  attribute ram_style : string;
  attribute ram_style of ram : signal is STYLE;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(to_integer(waddr)) <= d;
      end if;
      q <= ram(to_integer(raddr));
    end if;
  end process;
  -- ]body
end architecture;
