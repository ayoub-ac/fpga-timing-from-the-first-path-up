library ieee;
use ieee.std_logic_1164.all;

-- N flip-flops behind one asynchronous reset.
entity arst is
  generic (N : positive := 1000);
  port (clk, rst, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of arst is
  signal meta, clean : std_logic := '1';
  signal r : std_logic_vector(N - 1 downto 0) := (others => '0');
  attribute shreg_extract : string;
  attribute shreg_extract of r : signal is "no";
begin
  -- [reset
  process (clk, rst)
  begin
    if rst = '1' then
      meta <= '1'; clean <= '1';
    elsif rising_edge(clk) then
      meta <= '0'; clean <= meta;
    end if;
  end process;

  process (clk, clean)
  begin
    if clean = '1' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      r <= r(N - 2 downto 0) & d;
    end if;
  end process;
  -- ]reset
  q <= r(N - 1);
end architecture;
