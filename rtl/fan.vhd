library ieee;
use ieee.std_logic_1164.all;

entity fan is
  generic (N : positive := 256;      -- loads of the signal en
           LIMIT : natural := 0);    -- 0: no limit
  port (clk, go : in  std_logic;
        d : in  std_logic_vector(N - 1 downto 0);
        q : out std_logic_vector(N - 1 downto 0));
end entity;

architecture rtl of fan is
  function chosen return positive is
  begin
    if LIMIT = 0 then
      return 100000;
    end if;
    return LIMIT;
  end function;
  signal first, en : std_logic := '0';
  signal a : std_logic_vector(N - 1 downto 0);
  attribute max_fanout : integer;
  attribute max_fanout of en : signal is chosen;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      -- [body
      first <= go;
      en    <= first;
      a     <= d;
      for i in q'range loop
        q(i) <= a(i) xor en;
      end loop;
      -- ]body
    end if;
  end process;
end architecture;
