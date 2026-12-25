# runs.tcl - the processor of volume 3, one synthesis and many implementations (Chapter 12):
#   bash tools/viv.sh tools/runs.tcl RESULT "LABEL OPT PLACE PHYS ROUTE POST" "PERIODS" ...
# Every line of results/runs/RESULT.txt is one build. "-" leaves a step out. Finished builds are not repeated.
set b $::env(BOOK); file mkdir $b/results/runs; set file $b/results/runs/[lindex $argv 0].txt
set_param general.maxThreads 2
set done {}
if {[file exists $file]} { set f [open $file]; foreach x [split [read $f] "\n"] { lappend done [lrange $x 0 2] }; close $f }
foreach f {rv_pkg rv_muldiv rv_csr rv_alu mem_sync rv_core core_top} { read_vhdl -vhdl2008 $b/rtl/cpu/$f.vhd }
synth_design -top core_top -part xc7a35tcsg324-1 -mode out_of_context
write_checkpoint -force synth.dcp
close_design
foreach {config periods} [lrange $argv 1 end] {
  lassign $config label o p h r x
  foreach period $periods {
    if {[lsearch -exact $done [list $label PERIOD $period]] >= 0} continue
    open_checkpoint synth.dcp
    create_clock -name clk -period $period [get_ports clk]
    opt_design -directive $o
    place_design -directive $p
    set placed [get_property SLACK [get_timing_paths]]
    if {$h ne "-"} { phys_opt_design -directive $h }
    route_design -directive $r
    if {$x ne "-" && $x ne ""} { phys_opt_design -directive $x }
    set s [get_timing_paths]; set wns [get_property SLACK $s]
    set line "$label PERIOD $period PLACED $placed WNS $wns FMAX [format %.1f [expr {1000.0 / ($period - $wns)}]] WHS [get_property SLACK [get_timing_paths -hold]] LUT [llength [get_cells -hier -filter {REF_NAME =~ LUT*}]] FF [llength [get_cells -hier -filter {REF_NAME =~ FD*}]] LEVELS [get_property LOGIC_LEVELS $s] FROM [get_property STARTPOINT_PIN $s] TO [get_property ENDPOINT_PIN $s]"
    set f [open $file a]; puts $f $line; close $f
    puts "@@ $line"
    close_design
  }
}
