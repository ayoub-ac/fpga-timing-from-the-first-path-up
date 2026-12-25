library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- One construct of VHDL for each output, to see which generic cell it gives.
entity shapes is
  port (clk, rst, en, we : in  std_logic;
        a, b             : in  unsigned(7 downto 0);
        k                : in  unsigned(2 downto 0);
        q_reg, q_en, q_sync, q_async, q_latch : out unsigned(7 downto 0);
        q_if, q_case, q_sel, q_rom, q_ram     : out unsigned(7 downto 0);
        q_shift, q_third, q_eighth            : out unsigned(7 downto 0);
        q_mult                                : out unsigned(15 downto 0);
        q_less                                : out std_logic);
end entity;

architecture rtl of shapes is
  type table_t is array (0 to 7) of unsigned(7 downto 0);
  constant TAB : table_t := (x"03", x"15", x"2a", x"41", x"5f", x"70", x"88", x"c1");
  type ram_t is array (0 to 63) of unsigned(7 downto 0);
  signal ram : ram_t;
begin
  q_reg   <= a when rising_edge(clk);
  q_en    <= a when rising_edge(clk) and en = '1';
  process (clk, rst)
  begin
    if rst = '1' then
      q_async <= (others => '0');
    elsif rising_edge(clk) then
      q_async <= a;
    end if;
  end process;
  process (clk)
  begin
    if rising_edge(clk) then
      q_sync <= a;
      if rst = '1' then
        q_sync <= (others => '0');
      end if;
    end if;
  end process;
  process (all)
  begin
    if en = '1' then
      q_latch <= a;
    end if;
  end process;

  q_if    <= a when en = '1' else b when we = '1' else a and b;
  with k select q_case <=
    a when "000", b when "001", a or b when "010", not a when others;
  q_sel   <= (0 => a(to_integer(k)), others => '0');
  q_rom   <= TAB(to_integer(k));
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        ram(to_integer(a(5 downto 0))) <= b;
      end if;
    end if;
  end process;
  q_ram   <= ram(to_integer(b(5 downto 0)));

  q_shift  <= shift_left(a, to_integer(k));
  q_third  <= a / 3;
  q_eighth <= a / 8;
  q_mult   <= a * b;
  q_less   <= '1' when a < b else '0';
end architecture;
