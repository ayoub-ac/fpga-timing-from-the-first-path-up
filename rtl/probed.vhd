library ieee;
use ieee.std_logic_1164.all;

-- N flip-flops to look at.
entity probed is
  generic (N : positive := 128);
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of probed is
  signal r : std_logic_vector(N - 1 downto 0) := (others => '0');
  attribute shreg_extract : string;
  attribute shreg_extract of r : signal is "no";
  attribute mark_debug : string;
  attribute mark_debug of r : signal is "true";
begin
  r <= r(N - 2 downto 0) & d when rising_edge(clk);
  q <= r(N - 1);
end architecture;
