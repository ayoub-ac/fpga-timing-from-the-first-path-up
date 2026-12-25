# mesh.tcl - the same number of LUTs with near and with far connections:
#   vivado -mode batch -source tools/mesh.tcl -tclargs rtl/mesh.vhd outdir n far period [room]    (room: only every third slice may be used)
lassign $argv src out n far period how
set_param general.maxThreads 1
file mkdir $out
read_vhdl -vhdl2008 $src
synth_design -top mesh -part xc7a35tcsg324-1 -mode out_of_context -generic N=$n -generic FAR=$far
create_clock -name clk -period $period [get_ports clk]
opt_design
if {$how eq "room"} {
  foreach s [get_sites SLICE_*] { regexp {X(\d+)Y(\d+)} $s -> x y; if {($x / 2 + $y) % 3} { set_property PROHIBIT true $s } }
}
place_design
report_design_analysis -congestion -min_congestion_level 3 -file $out/congestion_place.rpt
phys_opt_design
if {[catch {route_design}]} { puts "@@ ROUTE FAILED" }
report_design_analysis -congestion -min_congestion_level 3 -file $out/congestion.rpt
report_utilization -file $out/utilization.rpt
report_timing -file $out/timing.rpt
report_route_status -file $out/route_status.rpt
set p [get_timing_paths]
set w {}
foreach q [get_timing_paths -max_paths [expr {6 * $n}] -nworst 6 -unique_pins] { lappend w [get_property DATAPATH_NET_DELAY $q] }
set w [lsort -real $w]
puts "@@ N $n FAR $far WNS [get_property SLACK $p] NET [get_property DATAPATH_NET_DELAY $p] MIDDLE [lindex $w [expr {[llength $w] / 2}]] PATHS [llength $w]"
set f [open $out/boxes.csv w]; puts $f "tile,pips"
foreach x [get_pips -quiet -of [get_nets -hier -filter {TYPE != GLOBAL_CLOCK}]] { set t [lindex [split $x /] 0]; if {[string match INT_* $t]} { incr c($t) } }
foreach t [lsort [array names c]] { puts $f "$t,$c($t)" }
close $f
puts "MESH done"
