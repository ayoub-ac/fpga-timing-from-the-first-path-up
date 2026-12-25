library ieee;
use ieee.std_logic_1164.all;

entity spread is
  generic (N : positive := 64;       -- loads
           COPIES : positive := 1);  -- registers that share them
  port (clk, go : in  std_logic;
        d : in  std_logic_vector(N - 1 downto 0);
        q : out std_logic_vector(N - 1 downto 0));
end entity;

architecture rtl of spread is
  -- [body
  signal first : std_logic := '0';
  signal en : std_logic_vector(COPIES - 1 downto 0);
  attribute dont_touch : string;
  attribute dont_touch of en : signal is "true";
begin
  process (clk)
  begin
    if rising_edge(clk) then
      first <= go;
      en    <= (others => first);
      for i in q'range loop
        q(i) <= d(i) xor en(i * COPIES / N);
      end loop;
    end if;
  end process;
  -- ]body
end architecture;
