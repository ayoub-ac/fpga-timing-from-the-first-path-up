library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Logic analyzer: samples eight inputs into a ring and stops
-- some time after the trigger.
entity la_core is
  generic (AW : positive := 13);
  port (clk     : in  std_logic;
        probe   : in  std_logic_vector(7 downto 0);     -- synchronized
        arm     : in  std_logic;
        divide  : in  unsigned(15 downto 0);            -- sample every n + 1
        mask    : in  std_logic_vector(7 downto 0);     -- 1: this input counts
        value   : in  std_logic_vector(7 downto 0);     -- level or new level
        edges   : in  std_logic_vector(7 downto 0);     -- 1: must have changed
        after_t : in  unsigned(AW - 1 downto 0);        -- samples after it
        done    : out std_logic;
        rd_en   : in  std_logic;                        -- next sample
        rd_data : out std_logic_vector(7 downto 0) := (others => '0'));
end entity;

architecture rtl of la_core is
  -- [decl
  type state_t is (IDLE, FILL, WAITING, AFTER_TRIG, FINISHED);
  signal state      : state_t := IDLE;
  type ram_t is array (0 to 2 ** AW - 1) of std_logic_vector(7 downto 0);
  signal ram        : ram_t := (others => (others => '0'));
  signal div        : unsigned(15 downto 0) := (others => '0');
  signal sample     : std_logic := '0';
  signal cur, old   : std_logic_vector(7 downto 0) := (others => '0');
  signal addr       : unsigned(AW - 1 downto 0) := (others => '0');
  signal left       : unsigned(AW - 1 downto 0) := (others => '0');
  signal hit        : std_logic;
  -- ]decl
begin
  -- [trigger
  -- every input that counts has the right level and, if asked, has changed
  hit <= and (((cur xnor value) and ((cur xor old) or not edges))
              or not mask);
  -- ]trigger
  done <= '1' when state = FINISHED else '0';

  -- [body
  process (clk)
  begin
    if rising_edge(clk) then
      sample <= '0';
      div    <= div - 1;
      if div = 0 or arm = '1' then
        div    <= divide;
        sample <= not arm;
      end if;
      if sample = '1' then
        cur <= probe;
        old <= cur;
        if state = FILL or state = WAITING or state = AFTER_TRIG then
          ram(to_integer(addr)) <= cur;
          addr <= addr + 1;
          left <= left - 1;
        end if;
      end if;

      case state is
        when IDLE | FINISHED =>
          rd_data <= ram(to_integer(addr));
          if rd_en = '1' then
            addr <= addr + 1;
          end if;
          if arm = '1' then
            left  <= not after_t;             -- samples before the trigger
            state <= FILL;
          end if;
        when FILL =>
          if sample = '1' and left = 0 then
            state <= WAITING;
          end if;
        when WAITING =>
          if sample = '1' and hit = '1' then
            left  <= after_t - 1;
            state <= AFTER_TRIG;
          end if;
        when AFTER_TRIG =>
          if sample = '1' and left = 0 then
            state <= FINISHED;
          end if;
      end case;
    end if;
  end process;
  -- ]body
end architecture;
