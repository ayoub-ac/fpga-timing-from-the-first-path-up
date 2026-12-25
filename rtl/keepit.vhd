library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Two AND gates with a name for the wire between them.
entity keepit is
  generic (USE_KEEP, USE_DONT : boolean := false);
  port (a, b, c, d, e : in std_logic; q : out std_logic);
end entity;

architecture rtl of keepit is
  -- [body
  signal both : std_logic;
  attribute keep       : string;
  attribute dont_touch : string;
  attribute keep       of both : signal is boolean'image(USE_KEEP);
  attribute dont_touch of both : signal is boolean'image(USE_DONT);
begin
  both <= a and b;
  q    <= both and c and d and e;
  -- ]body
end architecture;
