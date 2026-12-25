library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- A sequence of twelve states, each with its own condition and outputs.
entity states is
  generic (ENCODING : string := "auto");
  port (clk, rst : in  std_logic;
        go       : in  std_logic_vector(11 downto 0);
        load, shift, count, ready : out std_logic := '0';
        sel      : out std_logic_vector(2 downto 0) := "000");
end entity;

architecture rtl of states is
  -- [body
  type state_t is (IDLE, REQ, GRANT, ADDR, WAIT1, DATA1, DATA2, CHECK,
                   RETRY, WRITE1, DONE, FAULT);
  signal state : state_t := IDLE;
  attribute fsm_encoding : string;
  attribute fsm_encoding of state : signal is ENCODING;
begin
  -- ]body
  process (clk)
  begin
    if rising_edge(clk) then
      case state is
        when IDLE   => state <= REQ when go(0) = '1' else IDLE;
        when REQ    => state <= GRANT when go(1) = '1' else FAULT when go(11) = '1' else REQ;
        when GRANT  => state <= ADDR when go(2) = '1' else GRANT;
        when ADDR   => state <= WAIT1 when go(3) = '1' else FAULT when go(11) = '1' else ADDR;
        when WAIT1  => state <= DATA1 when go(4) = '1' else RETRY when go(10) = '1' else WAIT1;
        when DATA1  => state <= DATA2 when go(5) = '1' else DATA1;
        when DATA2  => state <= CHECK when go(6) = '1' else DATA2;
        when CHECK  => state <= WRITE1 when go(7) = '1' else RETRY when go(8) = '1' else CHECK;
        when RETRY  => state <= ADDR when go(9) = '1' else FAULT;
        when WRITE1 => state <= DONE when go(10) = '1' else WRITE1;
        when DONE   => state <= IDLE;
        when FAULT  => state <= IDLE when go(9) = '1' else FAULT;
      end case;
      if rst = '1' then
        state <= IDLE;
      end if;
    end if;
  end process;
  load  <= '1' when state = GRANT or state = ADDR else '0';
  shift <= '1' when state = DATA1 or state = DATA2 or state = WRITE1 else '0';
  count <= '1' when state = WAIT1 or state = RETRY else '0';
  ready <= '1' when state = IDLE or state = DONE else '0';
  sel   <= "001" when state = REQ else "010" when state = CHECK
           else "100" when state = FAULT else "000";
end architecture;
