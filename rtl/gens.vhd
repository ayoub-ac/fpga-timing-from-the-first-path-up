library ieee;
use ieee.std_logic_1164.all;

-- Generics of six types, and a rule that one of them must keep.
entity gens is
  generic (N    : positive := 4;
           FAST : boolean := false;
           KIND : string := "none";
           MASK : std_logic_vector(3 downto 0) := "0000";
           ONE  : std_logic := '0';
           GAIN : real := 1.0);
  port (clk, d : in std_logic; q : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of gens is
  signal r : std_logic_vector(N - 1 downto 0) := (others => '0');
begin
  -- [rule
  assert N <= 16 report "N is larger than 16" severity failure;
  -- ]rule
  r <= r(N - 2 downto 0) & d when rising_edge(clk);
  q(0) <= r(N - 1) when FAST else r(0);
  q(1) <= ONE;
  q(2) <= '1' when KIND = "wide" else '0';
  q(3) <= d when MASK = "1010" and GAIN > 1.4 else r(1);
end architecture;
