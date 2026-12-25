library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Logic analyzer for eight inputs, controlled over a UART.
entity la_top is
  generic (AW     : positive := 13;
           CLK_HZ : positive := 100_000_000;
           BAUD   : positive := 1_000_000);
  port (clk    : in  std_logic;
        pins   : in  std_logic_vector(7 downto 0);
        rxd    : in  std_logic;
        txd    : out std_logic;
        led    : out std_logic_vector(3 downto 0));
end entity;

architecture rtl of la_top is
  signal probe            : std_logic_vector(7 downto 0);
  signal rx_data, tx_data : std_logic_vector(7 downto 0);
  signal rx_valid         : std_logic;
  signal tx_valid         : std_logic := '0';
  signal tx_ready         : std_logic;
  signal rd_data          : std_logic_vector(7 downto 0);
  signal rd_en, arm, done : std_logic := '0';

  -- [settings
  signal divide : unsigned(15 downto 0) := (others => '0');
  signal after_t : unsigned(15 downto 0) := to_unsigned(2 ** (AW - 1), 16);
  signal mask, value, edges : std_logic_vector(7 downto 0) := x"00";
  -- ]settings

  type state_t is (COMMAND, PARAMETERS, EXECUTE, ANSWER, DUMP, DUMP_WAIT);
  signal state : state_t := COMMAND;
  signal cmd   : std_logic_vector(7 downto 0) := x"00";
  signal par   : std_logic_vector(23 downto 0) := (others => '0');
  signal need  : natural range 0 to 3 := 0;
  signal count : unsigned(AW downto 0) := (others => '0');

  -- [char
  function char(c : character) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(character'pos(c), 8));
  end function;
  -- ]char
begin
  inputs : for i in pins'range generate
    u : entity work.sync_bit port map (clk, pins(i), probe(i));
  end generate;

  u_rx : entity work.uart_rx generic map (CLK_HZ => CLK_HZ, BAUD => BAUD)
    port map (clk => clk, rxd => rxd, data => rx_data, valid => rx_valid,
              error => open);
  u_tx : entity work.uart_tx generic map (CLK_HZ => CLK_HZ, BAUD => BAUD)
    port map (clk => clk, data => tx_data, valid => tx_valid,
              ready => tx_ready, txd => txd);
  u_core : entity work.la_core generic map (AW => AW)
    port map (clk => clk, probe => probe, arm => arm, divide => divide,
              mask => mask, value => value, edges => edges,
              after_t => after_t(AW - 1 downto 0), done => done,
              rd_en => rd_en, rd_data => rd_data);

  -- [control
  process (clk)
  begin
    if rising_edge(clk) then
      arm      <= '0';
      rd_en    <= '0';
      tx_valid <= '0';
      case state is
        when COMMAND =>
          if rx_valid = '1' then
            cmd   <= rx_data;
            state <= PARAMETERS;
            case rx_data is
              when x"44" | x"50" => need <= 2;          -- D, P
              when x"54"         => need <= 3;          -- T
              when others        => need <= 0;
            end case;
          end if;
        when PARAMETERS =>
          if need = 0 then
            state <= EXECUTE;
          elsif rx_valid = '1' then
            par  <= par(15 downto 0) & rx_data;
            need <= need - 1;
          end if;
        when EXECUTE =>
          state <= ANSWER;
          case cmd is
            when x"44"  => divide  <= unsigned(par(15 downto 0));
            when x"50"  => after_t <= unsigned(par(15 downto 0));
            when x"54"  => mask    <= par(23 downto 16);
                           value   <= par(15 downto 8);
                           edges   <= par(7 downto 0);
            when x"41"  => arm     <= '1';              -- A
            when x"52"  => state   <= DUMP;             -- R
            when others => null;
          end case;
          count <= (others => '0');
        when ANSWER =>
          tx_data  <= char('D') when done = '1' else char('B');
          tx_valid <= not arm;             -- "done" ends one cycle later
          if tx_valid = '1' and tx_ready = '1' then
            tx_valid <= '0';
            state    <= COMMAND;
          end if;
        when DUMP =>
          tx_data  <= rd_data;
          tx_valid <= '1';
          if tx_valid = '1' and tx_ready = '1' then
            tx_valid <= '0';
            rd_en    <= '1';
            count    <= count + 1;
            state    <= DUMP_WAIT;
          end if;
        when DUMP_WAIT =>
          if count = 2 ** AW then
            state <= COMMAND;
          elsif tx_ready = '1' and rd_en = '0' then     -- a byte later
            state <= DUMP;
          end if;
      end case;
    end if;
  end process;
  -- ]control

  led <= done & '0' & '0' & '1';
end architecture;
