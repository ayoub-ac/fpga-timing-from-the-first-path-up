# skew.tcl - the skew between a flip-flop in SLICE_X4Y85 and one at another place: -tclargs rtldir out.csv
lassign $argv rtl out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/hop.vhd
synth_design -top hop -part xc7a35tcsg324-1
create_clock -name clk -period 10 [get_ports clk]
read_xdc $rtl/clkways.xdc
opt_design
set lut [get_cells -hier -filter {REF_NAME =~ LUT*}]
set f [open $out w]
puts $f "to,region,check,scd,dcd,cpr,skew,data,wire,slack"
foreach to {SLICE_X4Y85 SLICE_X5Y85 SLICE_X4Y75 SLICE_X4Y74 SLICE_X4Y99 SLICE_X4Y100 SLICE_X4Y149 SLICE_X4Y50 SLICE_X4Y49 SLICE_X0Y0 SLICE_X28Y85 SLICE_X40Y85 SLICE_X65Y85 SLICE_X65Y0} {
  if {[get_sites -quiet $to] eq ""} { puts "no site $to"; continue }
  place_cell a_reg SLICE_X4Y85/AFF
  place_cell $lut $to/B6LUT b_reg $to/BFF
  place_design -quiet
  route_design -quiet
  foreach t {max min} {
    set p [get_timing_paths -delay_type $t -from a_reg -to b_reg]
    set l "$to,[get_clock_regions -of [get_sites $to]],$t"
    foreach k {STARTPOINT_CLOCK_DELAY ENDPOINT_CLOCK_DELAY CLOCK_PESSIMISM SKEW DATAPATH_DELAY DATAPATH_NET_DELAY SLACK} { append l ",[get_property $k $p]" }
    puts $f $l
  }
  flush $f
  route_design -unroute -quiet
  unplace_cell [get_cells a_reg] [get_cells b_reg] $lut
}
close $f
puts "SKEW done"
