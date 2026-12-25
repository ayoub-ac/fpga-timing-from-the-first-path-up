# fan.tcl - one register with many loads: vivado -mode batch -source tools/fan.tcl -tclargs rtl/fan.vhd out.csv "n limit phys period" ...   (phys -1: no copies allowed)
set jobs [lassign $argv src out]
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
set f [open $out a]
if {[tell $f] == 0} { puts $f "n,limit,phys,period,copies,ff,lut,slices,near,far,fanout,wns,logic,columns,rows" }
foreach job $jobs {
  lassign $job n limit phys period
  synth_design -top fan -part xc7a35tcsg324-1 -mode out_of_context -generic N=$n -generic LIMIT=$limit
  create_clock -name clk -period $period [get_ports clk]
  opt_design
  if {$phys < 0} { place_design -no_psip } else { place_design }
  if {$phys > 0} { phys_opt_design }
  route_design
  set regs [get_cells -hier -filter {REF_NAME == FDRE && NAME =~ en_reg*}]
  set net {}; set most 0
  foreach r $regs {
    set w [get_nets -of [get_pins $r/Q]]
    foreach p [get_timing_paths -from $r -nworst 1 -max_paths 5000] { lappend net [get_property DATAPATH_NET_DELAY $p] }
    set k [expr {[get_property FLAT_PIN_COUNT $w] - 1}]; if {$k > $most} { set most $k }
  }
  set net [lsort -real $net]
  set c {}; set y {}
  foreach t [get_tiles -of [get_sites -of [get_cells -hier -filter {NAME =~ q_reg*}]]] { lappend c [get_property COLUMN $t]; lappend y [get_property ROW $t] }
  set c [lsort -integer $c]; set y [lsort -integer $y]
  set p [get_timing_paths -from $regs]
  puts $f [join [list $n $limit $phys $period [llength $regs] [llength [get_cells -hier -filter {REF_NAME =~ FD*}]] [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]] \
    [llength [get_sites -filter {IS_USED && SITE_TYPE =~ SLICE*}]] [lindex $net 0] [lindex $net end] $most [get_property SLACK $p] [get_property DATAPATH_LOGIC_DELAY $p] \
    [expr {[lindex $c end] - [lindex $c 0] + 1}] [expr {[lindex $y end] - [lindex $y 0] + 1}]] ,]
  flush $f
  close_design
}
close $f
puts "FAN done"
