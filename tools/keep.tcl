# keep.tcl - KEEP and DONT_TOUCH after synthesis, after opt_design and after a remap (Chapter 10):
#   bash tools/viv.sh tools/keep.tcl      result: results/keep.txt
set b $::env(BOOK); set o [open $b/results/keep.txt w]
proc luts {} { return [llength [get_cells -quiet -hier -filter {REF_NAME =~ LUT*}]] }
foreach {name opts} {none {} keep {-generic USE_KEEP=true} dont {-generic USE_DONT=true}} {
  create_project -in_memory -part xc7a35tcsg324-1
  read_vhdl -vhdl2008 $b/rtl/keepit.vhd
  synth_design -top keepit -part xc7a35tcsg324-1 -mode out_of_context {*}$opts
  set r "$name synth [luts] net [get_nets -quiet both]"
  opt_design; append r " opt [luts]"
  opt_design -remap; append r " remap [luts]"
  puts $o $r; puts "@@ $r"; close_project
}
close $o
