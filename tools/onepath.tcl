# onepath.tcl - the longest path of the logic analyzer, asked for in pieces: -tclargs checkpoint outdir
lassign $argv dcp out
file mkdir $out
open_checkpoint $dcp
# [path
set p [get_timing_paths]
puts "[get_property SLACK $p] ns, from [get_property STARTPOINT_PIN $p]"
foreach c [get_cells -of $p] {
  puts "$c [get_property REF_NAME $c] [get_property LOC $c]"
}
foreach n [get_nets -of $p] {
  set pins [get_pins -leaf -of $n -filter {DIRECTION == IN}]
  puts "$n: [llength $pins] loads"
}
# ]path
set f [open $out/properties.txt w]
foreach k {SLACK REQUIREMENT DATAPATH_DELAY DATAPATH_LOGIC_DELAY DATAPATH_NET_DELAY LOGIC_LEVELS SKEW UNCERTAINTY STARTPOINT_CLOCK_DELAY ENDPOINT_CLOCK_DELAY CLOCK_PESSIMISM STARTPOINT_CLOCK ENDPOINT_CLOCK CORNER DELAY_TYPE EXCEPTION INPUT_DELAY OUTPUT_DELAY} { puts $f "$k [get_property $k $p]" }
close $f
report_design_analysis -timing -file $out/analysis.rpt
report_design_analysis -logic_level_distribution -file $out/levels.rpt
report_timing -no_header -file $out/short.rpt
report_timing -no_header -input_pins -file $out/pins.rpt
puts "ONEPATH done"
