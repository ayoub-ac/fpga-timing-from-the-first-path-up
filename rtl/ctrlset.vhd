library ieee;
use ieee.std_logic_1164.all;

entity ctrlset is
  generic (GROUPS : positive := 1);
  port (clk : in std_logic;
        en  : in std_logic_vector(GROUPS - 1 downto 0);
        d   : in std_logic_vector(63 downto 0);
        q   : out std_logic_vector(63 downto 0));
end entity;

architecture rtl of ctrlset is
begin
  -- [body
  process (clk)
  begin
    if rising_edge(clk) then
      for i in q'range loop
        if en(i mod GROUPS) = '1' then
          q(i) <= d(i);
        end if;
      end loop;
    end if;
  end process;
  -- ]body
end architecture;
