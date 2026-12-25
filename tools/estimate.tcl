# estimate.tcl - every connection of a routed design: its real delay, and the estimate of the tool for the same places without routing (Chapter 12):
#   bash tools/viv.sh tools/estimate.tcl CHECKPOINT RESULT      result: results/steps/RESULT.csv (estimate and real delay in ps)
lassign $argv dcp out
set b $::env(BOOK); set_param general.maxThreads 2
open_checkpoint $b/$dcp
puts "@@ routed WNS [get_property SLACK [get_timing_paths]]"
set nets [get_nets -hier -top_net_of_hierarchical_group -filter {TYPE != POWER && TYPE != GROUND && FLAT_PIN_COUNT > 1 && FLAT_PIN_COUNT < 400}]
proc delays {} {
  set r {}
  foreach n $::nets { foreach d [get_net_delays -quiet -of_objects $n] { lappend r [get_property TO_PIN $d] [get_property SLOW_MAX $d] } }
  return $r
}
array set real [delays]
route_design -unroute
puts "@@ estimated WNS [get_property SLACK [get_timing_paths]]"
array set est [delays]
set f [open $b/results/steps/$out.csv w]; puts $f "estimate,real"
foreach k [lsort [array names real]] { if {[info exists est($k)]} { puts $f "$est($k),$real($k)" } }
close $f
puts "@@ connections [array size real] [array size est]"
