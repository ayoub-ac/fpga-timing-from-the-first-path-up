# holdla.tcl - hold and jitter of the routed logic analyzer: -tclargs checkpoint outdir
lassign $argv dcp out
file mkdir $out
open_checkpoint $dcp
report_timing -hold -no_header -file $out/worst.rpt
report_timing -hold -input_pins -no_header -file $out/pins.rpt
set f [open $out/slack.csv w]
foreach p [get_timing_paths -hold -max_paths 1000 -nworst 1] { puts $f "[get_property SLACK $p],[get_property DATAPATH_DELAY $p],[get_property SKEW $p],[get_property LOGIC_LEVELS $p],[get_property STARTPOINT_PIN $p],[get_property ENDPOINT_PIN $p]" }
close $f
set f [open $out/uncertainty.csv w]
puts $f "case,setup,hold,wns,whs"
proc line {f name} {
  set a [get_timing_paths]; set b [get_timing_paths -hold]
  puts $f "$name,[get_property UNCERTAINTY $a],[get_property UNCERTAINTY $b],[get_property SLACK $a],[get_property SLACK $b]"
}
line $f nothing
foreach j {0.05 0.1 0.2} { set_input_jitter [get_clocks clk] $j; line $f "input jitter $j" }
report_timing -no_header -file $out/jitter.rpt
set_input_jitter [get_clocks clk] 0
set_clock_uncertainty 0.2 [get_clocks clk]; line $f "uncertainty 0.2"
report_timing -no_header -file $out/user.rpt
report_timing -hold -no_header -file $out/userhold.rpt
set_clock_uncertainty 0 [get_clocks clk]
set_clock_uncertainty -setup 0.2 [get_clocks clk]; line $f "uncertainty -setup 0.2"
close $f
puts "HOLDLA done"
