# monitor.tcl - the monitor of Chapter 18, step by step: -tclargs bookdir outdir step:period ...
lassign $argv book out
set_param general.maxThreads 1
source $book/tools/why.tcl
proc wide {} { set m 0; foreach n [get_nets -hier -filter {TYPE == SIGNAL}] { set k [get_property FLAT_PIN_COUNT $n]; if {$k > $m} { set m $k; set w $n } }; return "$w $m" }
foreach c [lrange $argv 2 end] {
  lassign [split $c :] step period
  read_vhdl -vhdl2008 $book/rtl/monitor.vhd
  synth_design -top monitor -part xc7a35tcsg324-1 -mode out_of_context -generic STEP=$step
  create_clock -name clk     -period $period [get_ports clk]
  create_clock -name clk_cfg -period 8.0 [get_ports clk_cfg]
  if {$step >= 1} { source $book/rtl/monitor.xdc }
  opt_design; place_design; phys_opt_design; route_design
  set t $out/step$step-$period
  set f [open $t.csv w]
  puts $f "cause,from,to,paths,worst,sum"
  dict for {key g} [why] { lassign $g cause worst n sum; puts $f [join [concat $cause $key $n $worst [format %.1f $sum]] ,] }
  close $f
  set bad [get_timing_paths -setup -slack_lesser_than 0 -max_paths 100000]; set tns 0.0
  foreach p $bad { set tns [expr {$tns + [get_property SLACK $p]}] }
  set own [get_timing_paths -from [get_clocks clk] -to [get_clocks clk]]
  set f [open $t.txt w]
  puts $f "WNS [get_property SLACK [get_timing_paths]] TNS [format %.1f $tns] FAIL [llength $bad] OWN [get_property SLACK $own] FROM [get_property STARTPOINT_PIN $own] TO [get_property ENDPOINT_PIN $own] WHS [get_property SLACK [get_timing_paths -hold]] LUT [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]] FF [llength [get_cells -hier -filter {REF_NAME =~ FD*}]] SRL [llength [get_cells -hier -filter {REF_NAME =~ SRL*}]] DSP [llength [get_cells -hier -filter {REF_NAME =~ DSP*}]] WIDE [wide]"
  close $f
  report_timing_summary -no_header -max_paths 3 -file $t-summary.rpt
  report_design_analysis -no_header -timing -logic_level_distribution -max_paths 5 -file $t-design.rpt
  if {$step == 0 && $period == 5.0} {
    report_qor_assessment -file $t-score.rpt
    report_qor_suggestions -file $t-advice.rpt
  }
  close_project -quiet
}
puts "MONITOR done"
