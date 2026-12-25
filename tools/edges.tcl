# edges.tcl - which edges Vivado compares between two clocks: -tclargs rtldir out.csv
lassign $argv rtl out
set_param general.maxThreads 1
read_vhdl -vhdl2008 $rtl/two.vhd
synth_design -top two -part xc7a35tcsg324-1 -mode out_of_context
set f [open $out w]; puts $f "period_b,path,launch,capture,setup,hold,slack"
foreach b {10.000 5.000 20.000 8.000 6.667 7.500 6.897 10.001 9.999 3.333} {
  reset_timing -quiet
  create_clock -name clk_a -period 10 [get_ports clk_a]
  create_clock -name clk_b -period $b [get_ports clk_b]
  foreach {name from to} {ab a_reg b_reg ba b_reg q_reg} {
    set r [report_timing -from [get_cells $from] -to [get_cells $to] -return_string]
    regexp {Requirement:\s+([-\d.]+)ns\s+\((\S+) (?:rise|fall)@([\d.]+)ns - (\S+) (?:rise|fall)@([\d.]+)ns} $r -> req c1 t1 c2 t2
    set h [report_timing -hold -from [get_cells $from] -to [get_cells $to] -return_string]
    regexp {Requirement:\s+([-\d.]+)ns} $h -> hreq
    puts $f "$b,$name,$t2,$t1,$req,$hreq,[get_property SLACK [get_timing_paths -from [get_cells $from] -to [get_cells $to]]]"
  }
  if {$b in {8.000 10.001}} { report_clock_interaction -no_header -file [file dirname $out]/interaction-$b.rpt }
}
close $f
puts "EDGES done"
