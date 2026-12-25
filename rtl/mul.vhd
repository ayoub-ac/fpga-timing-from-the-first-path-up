library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mul is
  generic (STAGES : natural range 0 to 3 := 3);  -- registers inside the DSP slice
  port (clk : in std_logic;
        a : in  signed(24 downto 0);
        b : in  signed(17 downto 0);
        k : in  signed(42 downto 0);
        q : out signed(42 downto 0));
end entity;

architecture rtl of mul is
  signal a0, a1 : signed(24 downto 0);
  signal b0, b1 : signed(17 downto 0);
  signal m, p, k1 : signed(42 downto 0);
  signal full, early : signed(42 downto 0);
  attribute use_dsp : string;
  attribute use_dsp of full, early : signal is "yes";
begin
  -- [body
  full  <= a1 * b1;
  early <= a0 * b0;
  process (clk)
  begin
    if rising_edge(clk) then
      a0 <= a;
      b0 <= b;
      k1 <= k;
      a1 <= a0;                 -- registers A and B of the slice
      b1 <= b0;
      m  <= full;               -- register M
      p  <= m;                  -- register P
      case STAGES is
        when 0 => q <= early xor k1;
        when 1 => m <= early; q <= m xor k1;
        when 2 => q <= m xor k1;
        when others => q <= p xor k1;
      end case;
    end if;
  end process;
  -- ]body
end architecture;
