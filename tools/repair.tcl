# repair.tcl - moves one flip-flop of the longest path and routes again: -tclargs checkpoint outdir
lassign $argv dcp out
open_checkpoint $dcp
set f [open $out/repair.txt w]
proc line {f what} {
  set p [get_timing_paths -to [get_pins {tx_data_reg[6]/D}]]
  set w [get_timing_paths]
  puts $f "$what,[get_property LOC [get_cells {tx_data_reg[6]}]],[get_property BEL [get_cells {tx_data_reg[6]}]],[get_property DATAPATH_DELAY $p],[get_property DATAPATH_NET_DELAY $p],[get_property SLACK $p],[get_property SLACK $w],[get_property STARTPOINT_PIN $w],[get_property ENDPOINT_PIN $w]"
}
puts $f "what,site,bel,delay,wire,slack,worst_slack,worst_from,worst_to"
line $f before
# [repair
set net [get_nets -of [get_pins {tx_data_reg[6]/D}]]
route_design -unroute -nets $net
unplace_cell [get_cells {tx_data_reg[6]}]
place_cell {tx_data_reg[6]} SLICE_X9Y75/CFF
route_design -preserve
# ]repair
line $f after
report_timing -to [get_pins {tx_data_reg[6]/D}] -no_header -file $out/after.rpt
report_route_status -file $out/route.rpt
puts $f "[get_nodes -quiet -of [get_nets -of [get_pins {tx_data_reg[6]/D}]]]"
puts $f "[get_site_pips -of [get_sites SLICE_X9Y75] -filter IS_USED]"
close $f
puts "REPAIR done"
