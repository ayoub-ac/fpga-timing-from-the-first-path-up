# elab.tcl - what the elaborated logic analyzer knows about its pins, with and without a mistake in the XDC file (Chapter 9):
#   bash tools/viv.sh tools/elab.tcl
set book $::env(BOOK)
set f [open $book/rtl/volume1/la_top.xdc]; set good [read $f]; close $f
foreach {name from to} {good {} {} pin {set_property PACKAGE_PIN T9 } {# } cell {# ]slow} {set_false_path -from [get_cells sttate_reg*]}} {
  set f [open $name.xdc w]; puts $f [string map [list $from $to] $good]; close $f
  create_project -in_memory -part xc7a35ticsg324-1L
  foreach s {sync_bit uart_rx uart_tx la_core la_top} { read_vhdl -vhdl2008 $book/rtl/volume1/$s.vhd }
  read_xdc $name.xdc
  puts "@@ $name"
  synth_design -top la_top -part xc7a35ticsg324-1L -rtl
  report_drc -file $name.rpt
  set f [open $name.rpt]; foreach x [split [read $f] "\n"] { if {[regexp {^\| [A-Z]+-\d|Checks found} $x]} { puts "@@   $x" } }; close $f
  puts "@@   clocks [get_clocks] registers [llength [all_registers]] state [get_cells -quiet *state_reg*]"
  close_project
}
