library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- FIFO between two clocks: 2**AW words in block RAM, pointers in Gray code.
entity fifo_async is
  generic (AW : positive := 10; DW : positive := 8);
  port (wr_clk, wr_rst : in  std_logic;
        wr_valid       : in  std_logic;
        wr_data        : in  std_logic_vector(DW - 1 downto 0);
        wr_ready       : out std_logic := '0';
        rd_clk, rd_rst : in  std_logic;
        rd_valid       : out std_logic := '0';
        rd_data        : out std_logic_vector(DW - 1 downto 0) := (others => '0');
        rd_ready       : in  std_logic);
end entity;

architecture rtl of fifo_async is
  subtype ptr_t is unsigned(AW downto 0);
  subtype gray_t is std_logic_vector(AW downto 0);

  function to_gray(b : ptr_t) return gray_t is
  begin
    return gray_t(b xor shift_right(b, 1));
  end function;

  type ram_t is array (0 to 2 ** AW - 1) of std_logic_vector(DW - 1 downto 0);
  signal ram                      : ram_t := (others => (others => '0'));
  signal wptr, rptr, wnext, rnext : ptr_t := (others => '0');
  signal wgray, rgray             : gray_t := (others => '0');
  signal wgray_1, wgray_2         : gray_t := (others => '0');
  signal rgray_1, rgray_2         : gray_t := (others => '0');
  signal full_code                : gray_t;
  attribute async_reg : string;
  attribute async_reg of wgray_1, wgray_2, rgray_1, rgray_2 : signal is "true";
begin
  -- [write
  wnext     <= wptr + 1 when wr_valid = '1' and wr_ready = '1' else wptr;
  full_code <= not rgray_2(AW downto AW - 1) & rgray_2(AW - 2 downto 0);

  process (wr_clk)
  begin
    if rising_edge(wr_clk) then
      if wr_valid = '1' and wr_ready = '1' then
        ram(to_integer(wptr(AW - 1 downto 0))) <= wr_data;
      end if;
      wptr     <= wnext;
      wgray    <= to_gray(wnext);
      wr_ready <= '1' when to_gray(wnext) /= full_code else '0';
      rgray_1  <= rgray;
      rgray_2  <= rgray_1;
      if wr_rst = '1' then
        wptr     <= (others => '0');
        wgray    <= (others => '0');
        wr_ready <= '0';
      end if;
    end if;
  end process;
  -- ]write

  -- [read
  rnext <= rptr + 1 when rd_valid = '1' and rd_ready = '1' else rptr;

  process (rd_clk)
  begin
    if rising_edge(rd_clk) then
      rd_data  <= ram(to_integer(rnext(AW - 1 downto 0)));
      rptr     <= rnext;
      rgray    <= to_gray(rnext);
      rd_valid <= '1' when to_gray(rnext) /= wgray_2 else '0';
      wgray_1  <= wgray;
      wgray_2  <= wgray_1;
      if rd_rst = '1' then
        rptr     <= (others => '0');
        rgray    <= (others => '0');
        rd_valid <= '0';
      end if;
    end if;
  end process;
  -- ]read
end architecture;
