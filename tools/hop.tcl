# hop.tcl - the same two flip-flops and one LUT at many distances:
#   vivado -mode batch -source tools/hop.tcl -tclargs rtl/hop.vhd results/hop.csv
lassign $argv src out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
synth_design -top hop -part xc7a35tcsg324-1 -mode out_of_context
create_clock -name clk -period 10 [get_ports clk]
set lut [get_cells -hier -filter {REF_NAME =~ LUT*}]
set f [open $out w]; puts $f "from,to,columns,rows,net,logic,delay,nodes"
set from SLICE_X4Y85
set home [get_tiles -of [get_sites $from]]
# [hop
proc hop {from to lut} {
  place_cell a_reg $from/AFF
  place_cell $lut $to/A6LUT b_reg $to/AFF
  route_design -quiet
  return [get_timing_paths -from a_reg -to b_reg]
}
# ]hop
set list {}
foreach x {5 6 8 10 14 20 28 40 50 58 65} { lappend list SLICE_X${x}Y85 }
foreach y {86 87 89 93 99 100 110 125 149} { lappend list SLICE_X4Y$y }
lappend list SLICE_X65Y0 SLICE_X64Y0 SLICE_X58Y149 SLICE_X0Y0
foreach to $list {
  if {[get_sites -quiet $to] eq ""} { puts "no site $to"; continue }
  if {[catch {set p [hop $from $to $lut]} e]} { puts "FAIL $to $e"; continue }
  set t [get_tiles -of [get_sites $to]]
  set dx [expr {[get_property COLUMN $t] - [get_property COLUMN $home]}]
  set dy [expr {[get_property ROW $home] - [get_property ROW $t]}]
  set n [get_nets -of [get_pins a_reg/Q]]
  puts $f "$from,$to,$dx,$dy,[get_property DATAPATH_NET_DELAY $p],[get_property DATAPATH_LOGIC_DELAY $p],[get_property DATAPATH_DELAY $p],[get_nodes -of $n]"
  route_design -unroute -quiet
  unplace_cell [get_cells a_reg] [get_cells b_reg] $lut
}
close $f
puts "HOP done"
