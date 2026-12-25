# pack.tcl - the smallest area for 64 flip-flops with some enables: -tclargs rtl/ctrlset.vhd out.csv threshold groups...
set src [lindex $argv 0]; set out [lindex $argv 1]; set limit [lindex $argv 2]
set_param general.maxThreads 1
read_vhdl -vhdl2008 $src
set f [open $out w]
foreach g [lrange $argv 3 end] {
  synth_design -top ctrlset -part xc7a35tcsg324-1 -mode out_of_context -generic GROUPS=$g -control_set_opt_threshold $limit
  create_clock -name clk -period 5 [get_ports clk]
  create_pblock area; add_cells_to_pblock area -top
  set best 0
  foreach n {6 8 12 14 16 24 30 32 48 62 64 72} {
    set_property IS_SOFT 0 [get_pblocks area]
    resize_pblock area -replace -add "SLICE_X0Y0:SLICE_X1Y[expr {$n / 2 - 1}]"
    if {![catch {place_design -quiet}] && [llength [get_cells -hier -filter {IS_PRIMITIVE && REF_NAME =~ FD* && LOC == ""}]] == 0} { set best $n; break }
    place_design -unplace -quiet
  }
  set used [llength [lsort -unique [get_property LOC [get_cells -hier -filter {IS_PRIMITIVE && LOC =~ SLICE*}]]]]
  puts $f "$limit,$g,$best,$used,[llength [get_cells -hier -filter {REF_NAME =~ LUT*}]],[llength [get_cells -hier -filter {REF_NAME =~ FD*}]]"; flush $f
  close_design
}
close $f; puts "PACK done"
