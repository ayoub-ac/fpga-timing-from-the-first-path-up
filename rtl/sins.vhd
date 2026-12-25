library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Every process has one mistake that simulates correctly (Chapter 23).
entity sins is
  port (clk, slow, go, rst_a, rst_b : in  std_logic;
        a, b    : in  signed(17 downto 0);
        addr    : in  unsigned(9 downto 0);
        p       : out signed(35 downto 0);
        q       : out std_logic_vector(17 downto 0);
        x, y, z : out std_logic);
end entity;

architecture rtl of sins is
  type ram_t is array (0 to 1023) of std_logic_vector(17 downto 0);
  signal ram    : ram_t := (others => (others => '0'));
  signal ar, br : signed(17 downto 0) := (others => '0');
  signal addr_r : unsigned(9 downto 0) := (others => '0');
  signal gated, clear, sync1, sync2, n1, n2 : std_logic := '0';
  signal count  : unsigned(7 downto 0) := (others => '0');
  signal slow_q : std_logic_vector(3 downto 0) := (others => '0');
  attribute dont_touch : string;
  attribute dont_touch of n1, n2 : signal is "true";
begin
  -- 1. a clock that goes through a LUT
  gated <= clk and go;
  count <= count + 1 when rising_edge(gated);
  x     <= count(7);

  -- 2. a multiplier without its internal registers
  ar <= a when rising_edge(clk);
  br <= b when rising_edge(clk);
  p  <= ar * br when rising_edge(clk);

  -- 3. an address register with an asynchronous reset in front of a block RAM
  process (clk, rst_a)
  begin
    if rst_a = '1' then
      addr_r <= (others => '0');
    elsif rising_edge(clk) then
      addr_r <= addr;
    end if;
  end process;
  process (clk)
  begin
    if rising_edge(clk) then
      ram(to_integer(addr)) <= std_logic_vector(a);
      q <= ram(to_integer(addr_r));
    end if;
  end process;

  -- 4. an asynchronous reset that is made by logic
  clear <= rst_a or (rst_b and count(3));
  process (clk, clear)
  begin
    if clear = '1' then
      slow_q <= "0000";
    elsif rising_edge(clk) then
      slow_q <= slow_q(2 downto 0) & '1';
    end if;
  end process;

  -- 5. a synchronizer that Vivado does not recognize as one
  sync1 <= slow when rising_edge(clk);
  sync2 <= sync1 and slow_q(3) when rising_edge(clk);
  y     <= sync2;

  -- 6. two gates that remember a bit, without a register
  n1 <= not (go and n2);
  n2 <= not (rst_b and n1);
  z  <= n1;
end architecture;
