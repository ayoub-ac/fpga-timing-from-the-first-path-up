library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- The monitor of Chapter 18 (rtl/monitor.vhd, STEP 4) with another memory: a ring that stops, and no copy (Chapter 23).
-- The samples stay until the monitor is armed again.
entity monitor_ring is
  port (clk, clk_cfg : in  std_logic;
        sample       : in  signed(17 downto 0);
        delay        : in  unsigned(9 downto 0);
        limit_in     : in  unsigned(37 downto 0);
        limit_we     : in  std_logic;
        arm          : in  std_logic;
        fired        : out std_logic;
        sel          : in  unsigned(5 downto 0);
        value        : out signed(17 downto 0));
end entity;

architecture rtl of monitor_ring is
  subtype word is signed(17 downto 0);
  type words is array (natural range <>) of word;
  type squares is array (natural range <>) of unsigned(34 downto 0);
  signal ram    : words(0 to 1023) := (others => (others => '0'));
  signal wr, rd : unsigned(9 downto 0) := (others => '0');
  signal q      : word := (others => '0');
  signal m      : signed(35 downto 0) := (others => '0');
  signal sq     : unsigned(34 downto 0) := (others => '0');
  signal last   : squares(0 to 7) := (others => (others => '0'));
  signal change : signed(35 downto 0) := (others => '0');
  signal energy : unsigned(37 downto 0) := (others => '0');
  signal limit_cfg, limit : unsigned(37 downto 0) := (others => '1');
  signal new_cfg : std_logic := '0';
  signal sync    : std_logic_vector(2 downto 0) := (others => '0');
  attribute async_reg : string;
  attribute async_reg of sync : signal is "true";
  signal toolarge, store, armed, frozen : std_logic := '0';
  signal later  : words(1 to 6) := (others => (others => '0'));   -- the sample waits for its energy
  signal ring   : words(0 to 63) := (others => (others => '0'));
  attribute ram_style : string;
  attribute ram_style of ring : signal is "distributed";
  signal place, sel_r : unsigned(5 downto 0) := (others => '0');
begin
  toolarge <= '1' when energy > limit and armed = '1' else '0';

  limit_cfg <= limit_in when rising_edge(clk_cfg) and limit_we = '1';
  new_cfg   <= not new_cfg when rising_edge(clk_cfg) and limit_we = '1';
  sync      <= new_cfg & sync(2 downto 1) when rising_edge(clk);
  limit     <= limit_cfg when rising_edge(clk) and sync(1) /= sync(0);

  process (clk)
  begin
    if rising_edge(clk) then
      wr     <= wr + 1;
      rd     <= wr - delay;
      ram(to_integer(wr)) <= sample;
      q      <= ram(to_integer(rd));
      later  <= q & later(1 to 5);
      m      <= later(1) * later(1);
      sq     <= resize(unsigned(m), 35);
      last   <= sq & last(0 to 6);
      change <= signed('0' & sq) - signed('0' & last(7));
      energy <= unsigned(signed(energy) + change);
      store  <= toolarge;
      armed  <= (armed or arm) and not toolarge;
      fired  <= not armed;

      -- [ring
      if frozen = '0' then
        ring(to_integer(place)) <= later(6);
        place <= place + 1;
      end if;
      frozen <= (frozen or store) and not arm;
      sel_r  <= sel;
      value  <= ring(to_integer(place - 1 - sel_r));
      -- ]ring
    end if;
  end process;
end architecture;
