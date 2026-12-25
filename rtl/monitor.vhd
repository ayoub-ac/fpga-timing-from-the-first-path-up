library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Watches a stream of samples. When the energy of the last eight is larger than a limit, it keeps the last 64 samples.
-- STEP 0 is the version that misses its timing; every further step repairs one more place (Chapter 18).
entity monitor is
  generic (STEP : natural range 0 to 4 := 0);
  port (clk, clk_cfg : in  std_logic;                          -- 200 MHz and 125 MHz
        sample       : in  signed(17 downto 0);                -- one per cycle of clk
        delay        : in  unsigned(9 downto 0);
        limit_in     : in  unsigned(37 downto 0);              -- clk_cfg
        limit_we     : in  std_logic;                          -- clk_cfg
        arm          : in  std_logic;
        fired        : out std_logic;
        sel          : in  unsigned(5 downto 0);
        value        : out signed(17 downto 0));
end entity;

architecture rtl of monitor is
  subtype word is signed(17 downto 0);
  type words is array (natural range <>) of word;
  type squares is array (natural range <>) of unsigned(34 downto 0);
  signal ram    : words(0 to 1023) := (others => (others => '0'));
  signal wr, rd : unsigned(9 downto 0) := (others => '0');
  signal q, now : word := (others => '0');
  signal sq     : unsigned(34 downto 0) := (others => '0');
  signal last   : squares(0 to 7) := (others => (others => '0'));
  signal energy : unsigned(37 downto 0) := (others => '0');
  signal limit_cfg, limit : unsigned(37 downto 0) := (others => '1');
  signal toolarge, store, armed : std_logic := '0';
  signal past   : words(0 to 64) := (others => (others => '0'));
  signal kept   : words(0 to 63) := (others => (others => '0'));
  signal sel_r  : unsigned(5 downto 0) := (others => '0');
begin
  -- The buffer: a block RAM that delays the samples.
  process (clk)
  begin
    if rising_edge(clk) then
      wr      <= wr + 1;
      rd      <= wr - delay;
      ram(to_integer(wr)) <= sample;
      q       <= ram(to_integer(rd));
    end if;
  end process;

  square_old : if STEP < 2 generate
    signal q1 : word := (others => '0');
  begin
    process (clk)
    begin
      if rising_edge(clk) then
        -- [square0
        sq  <= resize(unsigned(q * q), 35);
        -- ]square0
        q1  <= q;
        now <= q1;
      end if;
    end process;
  end generate;

  square_new : if STEP >= 2 generate
    signal q1, q2, q3, q4 : word := (others => '0');
    signal m : signed(35 downto 0) := (others => '0');
  begin
    process (clk)
    begin
      if rising_edge(clk) then
        -- [square2
        q1  <= q;                         -- register at the input of the DSP
        m   <= q1 * q1;                   -- register in the middle of it
        sq  <= resize(unsigned(m), 35);   -- register at its output
        -- ]square2
        q2  <= q1;
        q3  <= q2;
        now <= q3;
      end if;
    end process;
  end generate;

  -- The sum of the last eight squares.
  last <= sq & last(0 to 6) when rising_edge(clk);

  sum_old : if STEP < 3 generate
    process (clk)
      variable sum : unsigned(37 downto 0);
    begin
      if rising_edge(clk) then
        -- [sum0
        sum := (others => '0');
        for i in last'range loop
          sum := sum + last(i);
        end loop;
        energy <= sum;
        -- ]sum0
      end if;
    end process;
  end generate;

  sum_new : if STEP >= 3 generate
    signal change : signed(35 downto 0) := (others => '0');
  begin
    process (clk)
    begin
      if rising_edge(clk) then
        -- [sum3
        change <= signed('0' & sq) - signed('0' & last(7));
        energy <= unsigned(signed(energy) + change);
        -- ]sum3
      end if;
    end process;
  end generate;

  -- The limit comes from another clock.
  limit_cfg <= limit_in when rising_edge(clk_cfg) and limit_we = '1';

  limit_old : if STEP < 1 generate
    limit <= limit_cfg;
  end generate;

  limit_new : if STEP >= 1 generate
    signal new_cfg : std_logic := '0';
    signal sync    : std_logic_vector(2 downto 0) := (others => '0');
    attribute async_reg : string;
    attribute async_reg of sync : signal is "true";
  begin
    -- [limit1
    new_cfg <= not new_cfg when rising_edge(clk_cfg) and limit_we = '1';
    sync    <= new_cfg & sync(2 downto 1) when rising_edge(clk);
    limit   <= limit_cfg when rising_edge(clk) and sync(1) /= sync(0);
    -- ]limit1
  end generate;

  -- The decision and the 64 samples.
  toolarge <= '1' when energy > limit and armed = '1' else '0';
  past     <= now & past(0 to 63) when rising_edge(clk);

  store_old : if STEP < 4 generate
    store <= toolarge;
    kept  <= past(0 to 63) when rising_edge(clk) and store = '1';
  end generate;

  store_new : if STEP >= 4 generate
    -- [store4
    store <= toolarge when rising_edge(clk);
    kept  <= past(1 to 64) when rising_edge(clk) and store = '1';
    -- ]store4
  end generate;

  process (clk)
  begin
    if rising_edge(clk) then
      armed <= (armed or arm) and not toolarge;
      fired <= not armed;
      sel_r <= sel;
      value <= kept(to_integer(sel_r));
    end if;
  end process;
end architecture;
