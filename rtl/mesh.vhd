library ieee;
use ieee.std_logic_1164.all;

entity mesh is
  generic (N : positive := 4096;     -- LUTs, and as many flip-flops
           FAR : boolean := false);
  port (clk, d : in std_logic; q : out std_logic);
end entity;

architecture rtl of mesh is
  signal r : std_logic_vector(0 to N - 1) := (others => '0');
  -- [body
  type six is array (0 to 5) of positive;
  constant NEAR_STEP : six := (1, 2, 3, 5, 8, 13);
  constant FAR_MUL   : six := (1117, 2341, 3571, 5003, 6737, 7919);

  function source(i, k : natural) return natural is
  begin
    if FAR then
      return (i * FAR_MUL(k) + NEAR_STEP(k)) mod N;
    end if;
    return (i + NEAR_STEP(k)) mod N;
  end function;
  -- ]body
begin
  process (clk)
  begin
    if rising_edge(clk) then
      for i in 1 to N - 1 loop
        r(i) <= ((r(source(i, 0)) and r(source(i, 1)))
                 or r(source(i, 2)))
            xor ((r(source(i, 3)) or r(source(i, 4)))
                 and r(source(i, 5)));
      end loop;
      r(0) <= d;
    end if;
  end process;
  q <= r(N - 1);
end architecture;
