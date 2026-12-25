library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity chain is
  generic (N : positive := 32;            -- multipliers
           NEIGHBORS : boolean := true);  -- samples from slice to slice
  port (clk : in  std_logic;
        x : in  signed(17 downto 0);
        y : out signed(47 downto 0));
end entity;

architecture rtl of chain is
  type samples is array (0 to N) of signed(17 downto 0);
  type products is array (0 to N - 1) of signed(42 downto 0);
  type sums is array (0 to N) of signed(47 downto 0);
  signal x0 : signed(17 downto 0) := (others => '0');
  signal x1, x2 : samples := (others => (others => '0'));
  attribute dont_touch : string;
  attribute dont_touch of x0 : signal is "true";   -- stays in slices
  signal m : products := (others => (others => '0'));
  signal p : sums := (others => (others => '0'));

  function coefficient(k : natural) return signed is
  begin
    return to_signed((k * 7919 + 4711) mod 16000000 + 1000001, 25);
  end function;
begin
  -- [body
  x2(0) <= x0 when NEIGHBORS else (others => '0');
  process (clk)
  begin
    if rising_edge(clk) then
      x0    <= x;
      x1(N) <= x0;
      for k in 0 to N - 1 loop
        if NEIGHBORS then
          x1(k)     <= x2(k);
          x2(k + 1) <= x1(k);
          m(k) <= x2(k + 1) * coefficient(k);
        else
          m(k) <= x1(N) * coefficient(k);
        end if;
        p(k + 1) <= p(k) + m(k);
      end loop;
    end if;
  end process;
  y <= p(N);
  -- ]body
end architecture;
