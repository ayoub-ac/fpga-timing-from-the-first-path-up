# retime.tcl - three adders and three registers, with and without retiming (Chapter 10):
#   bash tools/viv.sh tools/retime.tcl      result: results/retime.txt
# The clock is known before synthesis ("before") or only afterwards ("after").
set b $::env(BOOK); set o [open $b/results/retime.txt w]
set_param general.maxThreads 2
foreach {name mode when} {off off before auto auto before on on before late on after} {
  foreach period {3.0 2.9 3.1} {
    create_project -in_memory -part xc7a35tcsg324-1
    read_vhdl -vhdl2008 $b/rtl/retime.vhd
    set f [open c.xdc w]; puts $f "create_clock -name clk -period $period \[get_ports clk\]"; close $f
    if {$when eq "before"} { read_xdc c.xdc }
    synth_design -top retime -part xc7a35tcsg324-1 -mode out_of_context -global_retiming $mode
    if {$when eq "after"} { read_xdc c.xdc }
    opt_design; place_design; phys_opt_design; route_design
    set p [get_timing_paths]
    set r "$name $period FF [llength [get_cells -hier -filter {REF_NAME =~ FD*}]] LUT [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]] WNS [get_property SLACK $p] LEVELS [get_property LOGIC_LEVELS $p] FMAX [format %.1f [expr {1000.0 / ($period - [get_property SLACK $p])}]]"
    puts $o $r; puts "@@ $r"
    if {$period == 3.0} { report_timing -file $b/results/reports/10-retime-$name.rpt }
    close_project
  }
}
close $o
