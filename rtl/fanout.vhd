library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- One register that enables many others, with a limit for its loads.
entity fanout is
  generic (N : positive := 512; LIMIT : positive := 10_000);
  port (clk, go : in  std_logic;
        d       : in  std_logic_vector(N - 1 downto 0);
        q       : out std_logic_vector(N - 1 downto 0));
end entity;

architecture rtl of fanout is
  -- [body
  signal en : std_logic := '0';
  attribute max_fanout : integer;
  attribute max_fanout of en : signal is LIMIT;
begin
  en <= go when rising_edge(clk);
  q  <= d  when rising_edge(clk) and en = '1';
  -- ]body
end architecture;
