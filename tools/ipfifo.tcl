# ipfifo.tcl - three ways to a FIFO between two clocks (Chapter 22): bash tools/viv.sh tools/ipfifo.tcl
#   1,024 words of 18 bits, block RAM, first word falls through.       result: results/ip/fifo.csv, fifo-files.txt
set b $::env(BOOK); set o $b/results/ip; file mkdir $o
set part xc7a35tcsg324-1
set f [open $o/fifo.csv w]; puts $f "way,lut,ff,bram,wns_wr,wns_rd,crossing,exceptions"
set w [open clocks.xdc w]; puts $w "create_clock -name wr_clk -period 8.0 \[get_ports wr_clk\]\ncreate_clock -name rd_clk -period 6.0 \[get_ports rd_clk\]"; close $w
proc one {f way} {
  opt_design; place_design; phys_opt_design; route_design
  set n [lmap k {LUT* FD* RAMB36* RAMB18*} { llength [get_cells -hier -filter "REF_NAME =~ $k"] }]
  report_utilization -file u.rpt
  regexp {Slice LUTs\*?\s*\|\s*(\d+)} [read [set g [open u.rpt]]] -> luts; close $g
  report_exceptions -file $::o/fifo-$way-exceptions.rpt
  set x [get_timing_paths -quiet -from [get_clocks wr_clk] -to [get_clocks rd_clk]]
  puts $f "$way,$luts,[lindex $n 1],[expr {[lindex $n 2] + [lindex $n 3] / 2.0}],[get_property SLACK [get_timing_paths -from [get_clocks wr_clk] -to [get_clocks wr_clk]]],[get_property SLACK [get_timing_paths -from [get_clocks rd_clk] -to [get_clocks rd_clk]]],[expr {$x eq "" ? "none" : "[get_property REQUIREMENT $x] [get_property SLACK $x]"}],[get_property EXCEPTION $x]"
  flush $f
}
# the catalog
set_part $part
# [create
create_ip -vlnv xilinx.com:ip:fifo_generator -module_name fifo_ip
set_property -dict {
  CONFIG.Fifo_Implementation  Independent_Clocks_Block_RAM
  CONFIG.Performance_Options  First_Word_Fall_Through
  CONFIG.Input_Data_Width     18
  CONFIG.Input_Depth          1024
} [get_ips fifo_ip]
generate_target all [get_ips fifo_ip]
synth_ip [get_ips fifo_ip]
# ]create
set w [open top_ip.vhd w]
puts $w {library ieee; use ieee.std_logic_1164.all;
entity top is port (wr_clk, rd_clk, rst, wr, rd : in std_logic; d : in std_logic_vector(17 downto 0); q : out std_logic_vector(17 downto 0); full, empty : out std_logic); end entity;
architecture rtl of top is
  component fifo_ip is port (rst, wr_clk, rd_clk : in std_logic; din : in std_logic_vector(17 downto 0); wr_en, rd_en : in std_logic; dout : out std_logic_vector(17 downto 0); full, empty, wr_rst_busy, rd_rst_busy : out std_logic); end component;
begin
  u : fifo_ip port map (rst, wr_clk, rd_clk, d, wr, rd, q, full, empty, open, open);
end architecture;}
close $w
read_vhdl -vhdl2008 top_ip.vhd
read_xdc clocks.xdc
synth_design -top top -part $part -mode out_of_context
one $f ip
close_design
remove_files [get_files top_ip.vhd]; remove_files [get_files fifo_ip.xci]
# the library xpm
set w [open top_xpm.vhd w]
puts $w {library ieee; use ieee.std_logic_1164.all; library xpm; use xpm.vcomponents.all;
entity top is port (wr_clk, rd_clk, rst, wr, rd : in std_logic; d : in std_logic_vector(17 downto 0); q : out std_logic_vector(17 downto 0); full, empty : out std_logic); end entity;
architecture rtl of top is
begin
  u : xpm_fifo_async generic map (FIFO_MEMORY_TYPE => "block", FIFO_WRITE_DEPTH => 1024, WRITE_DATA_WIDTH => 18, READ_DATA_WIDTH => 18, READ_MODE => "fwft", FIFO_READ_LATENCY => 0, USE_ADV_FEATURES => "0000", CDC_SYNC_STAGES => 2)
    port map (rst => rst, wr_clk => wr_clk, wr_en => wr, din => d, full => full, rd_clk => rd_clk, rd_en => rd, dout => q, empty => empty, sleep => '0', injectsbiterr => '0', injectdbiterr => '0');
end architecture;}
close $w
read_vhdl top_xpm.vhd
auto_detect_xpm
synth_design -top top -part $part -mode out_of_context
one $f xpm
close_design
remove_files [get_files top_xpm.vhd]
# our own
read_vhdl -vhdl2008 $b/rtl/volume1/fifo_async.vhd
remove_files [get_files clocks.xdc]
read_xdc $b/rtl/volume1/fifo_async.xdc
synth_design -top fifo_async -part $part -mode out_of_context -generic AW=10 -generic DW=18
one $f own
close $f
puts "@@ done"
