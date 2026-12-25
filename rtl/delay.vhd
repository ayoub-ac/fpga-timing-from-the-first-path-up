library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A delay of N cycles for W bits.
entity delay is
  generic (N : positive := 20; W : positive := 8;
           EXTRACT : string := "yes");
  port (clk : in  std_logic;
        d   : in  std_logic_vector(W - 1 downto 0);
        q   : out std_logic_vector(W - 1 downto 0));
end entity;

architecture rtl of delay is
  -- [body
  type line_t is array (1 to N) of std_logic_vector(W - 1 downto 0);
  signal pipe : line_t := (others => (others => '0'));
  attribute shreg_extract : string;
  attribute shreg_extract of pipe : signal is EXTRACT;
begin
  pipe <= d & pipe(1 to N - 1) when rising_edge(clk);
  q    <= pipe(N);
  -- ]body
end architecture;
