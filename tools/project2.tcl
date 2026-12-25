# project2.tcl - broken versions of the logic analyzer in project mode: does the run stop? (Chapter 8)
#   bash tools/viv.sh tools/project2.tcl typo port noclock period nopin
set book $::env(BOOK)
file mkdir src
foreach f {sync_bit.vhd uart_rx.vhd uart_tx.vhd la_core.vhd la_top.vhd} { file copy $book/rtl/volume1/$f src }
set f [open $book/rtl/volume1/la_top.xdc]; set good [read $f]; close $f
foreach {name from to} {
  typo   {} {}
  noclock {create_clock -name} {# create_clock -name}
  port   {get_ports rxd} {get_ports rxb}
  period {-period 10.000} {-period 3.500}
  nopin  {set_property PACKAGE_PIN T9 } {# }
} {
  if {$name ni $argv} continue
  set f [open src/$name.xdc w]; puts $f [string map [list $from $to] $good]; close $f
  if {$name eq "typo"} {
    set f [open src/la_top.vhd]; set t [read $f]; close $f
    set f [open src/la_top.vhd w]; puts $f [string map {"signal rx_valid " "signal rx_vaild "} $t]; close $f
  } else { file copy -force $book/rtl/volume1/la_top.vhd src }
  create_project $name $name -part xc7a35ticsg324-1L
  add_files [glob src/*.vhd]
  set_property FILE_TYPE {VHDL 2008} [get_files *.vhd]
  add_files -fileset constrs_1 src/$name.xdc
  set_property TOP la_top [current_fileset]
  catch { launch_runs impl_1 -to_step write_bitstream }
  catch { wait_on_run impl_1 }
  set w [get_property STATS.WNS [get_runs impl_1]]
  puts "@@ $name synth: [get_property STATUS [get_runs synth_1]]; impl: [get_property STATUS [get_runs impl_1]]; WNS $w; bitstream [file exists $name/$name.runs/impl_1/la_top.bit]"
  close_project
}
