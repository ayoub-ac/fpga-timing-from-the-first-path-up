library ieee;
use ieee.std_logic_1164.all;

entity copies is
  generic (KEEP_THEM : boolean := false);
  port (clk, go : in  std_logic;
        d : in  std_logic_vector(63 downto 0);
        q : out std_logic_vector(63 downto 0));
end entity;

architecture rtl of copies is
  function word(x : boolean) return string is
  begin
    if x then
      return "true";
    end if;
    return "false";
  end function;
  -- [body
  signal en : std_logic_vector(3 downto 0);
  attribute keep : string;
  attribute keep of en : signal is word(KEEP_THEM);
begin
  process (clk)
  begin
    if rising_edge(clk) then
      en <= (others => go);
      for i in q'range loop
        q(i) <= d(i) xor en(i / 16);
      end loop;
    end if;
  end process;
  -- ]body
end architecture;
