# sweep.tcl - the routed logic analyzer under other clocks, nothing is built again: -tclargs checkpoint outdir
lassign $argv dcp out
file mkdir $out
open_checkpoint $dcp
set f [open $out/sweep.csv w]
puts $f "period,wns,tns,setup_failing,setup_total,whs,ths,hold_failing,hold_total,wpws,tpws,pulse_failing,pulse_total"
# [loop
foreach p {10 9 8 7 6 5.5 5 4.8 4.6 4.4 4.2 4 3.8 3.6 3.4 3.2 3
           2.8 2.6 2.4} {
  create_clock -name clk -period $p [get_ports clk]
  set r [report_timing_summary -no_detailed_paths -return_string]
  # the line of numbers is the second one after the headings
  regexp {WNS\(ns\)[^\n]*\n[^\n]*\n\s*([^\n]*)\n} $r -> line
  puts $f "$p,[join [regexp -all -inline {\S+} $line] ,]"
}
# ]loop
close $f
foreach p {10 4} {
  create_clock -name clk -period $p [get_ports clk]
  set f [open $out/slacks-$p.txt w]
  foreach t [get_timing_paths -max_paths 5000 -nworst 1 -delay_type max] { puts $f "[get_property SLACK $t] [get_property LOGIC_LEVELS $t] [get_property DATAPATH_LOGIC_DELAY $t] [get_property DATAPATH_NET_DELAY $t] [get_property ENDPOINT_PIN $t]" }
  close $f
}
report_timing_summary -no_detailed_paths -file $out/summary-4.rpt
create_clock -name clk -period 10 [get_ports clk]
# the longest path in the four combinations of corner and analysis
set t [lindex [get_timing_paths -delay_type max] 0]
set from [get_property STARTPOINT_PIN $t]; set to [get_property ENDPOINT_PIN $t]
set f [open $out/corners.csv w]; puts $f "corner,type,data,source_clock,destination_clock,slack"
foreach c {Slow Fast} { foreach d {max min} {
  set x [get_timing_paths -from $from -to $to -delay_type $d -corner $c]
  puts $f "$c,$d,[get_property DATAPATH_DELAY $x],[get_property STARTPOINT_CLOCK_DELAY $x],[get_property ENDPOINT_CLOCK_DELAY $x],[get_property SLACK $x]"
  report_timing -from $from -to $to -delay_type $d -corner $c -file $out/path-$c-$d.rpt
} }
close $f
report_pulse_width -all_violators -file $out/pulse.rpt
report_pulse_width -file $out/pulse-all.rpt
report_timing -max_paths 10 -nworst 1 -path_type summary -file $out/worst10.rpt
puts "SWEEP done"
