# project.tcl - the logic analyzer in project mode, with a list of all files after every step (Chapter 8):
#   bash tools/viv.sh tools/project.tcl
set book $::env(BOOK)
set out $book/results/project
file mkdir src
foreach f {sync_bit.vhd uart_rx.vhd uart_tx.vhd la_core.vhd la_top.vhd la_top.xdc} { file copy $book/rtl/volume1/$f src }

proc files {dir} {
  set l {}
  foreach f [glob -nocomplain -directory $dir * .*] {
    if {[file tail $f] in {. ..}} continue
    if {[file isdirectory $f]} { lappend l {*}[files $f] } else { lappend l $f }
  }
  return [lsort $l]
}
proc snapshot {name} {
  set o [open $::out/$name.txt w]
  set n 0; set sum 0
  foreach f [files la] { incr n; incr sum [file size $f]; puts $o "[file size $f] $f" }
  close $o
  puts "@@ $name FILES $n BYTES $sum"
}
proc status {} {
  foreach r {synth_1 impl_1} { puts "@@   $r: [get_property STATUS [get_runs $r]], NEEDS_REFRESH [get_property NEEDS_REFRESH [get_runs $r]]" }
}
# [create
create_project la la -part xc7a35ticsg324-1L
add_files [glob src/*.vhd]
set_property FILE_TYPE {VHDL 2008} [get_files *.vhd]
add_files -fileset constrs_1 src/la_top.xdc
set_property TOP la_top [current_fileset]
# ]create
puts "@@ filesets [get_filesets]"
puts "@@ runs [get_runs]"
snapshot 1-created
# [runs
launch_runs synth_1
wait_on_run synth_1
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
# ]runs
status
snapshot 2-built
puts "@@ WNS [get_property STATS.WNS [get_runs impl_1]] LUT [get_property STATS.LUTS [get_runs impl_1]]"
set f [open src/uart_tx.vhd a]; puts $f "-- one more line"; close $f
puts "@@ uart_tx.vhd changed"; status
report_compile_order -file order.rpt
write_project_tcl -force la.tcl
set f [open la.tcl]; set lines [llength [split [read $f] "\n"]]; close $f
puts "@@ la.xpr [file size la/la.xpr] la.tcl [file size la.tcl] LINES $lines"
proc keep {from to} { # a file of the tool without its long path
  set f [open $from]; set t [string map [list [pwd] /work] [read $f]]; close $f
  set o [open $::out/$to w]; puts -nonewline $o $t; close $o
}
foreach r {synth_1 impl_1} {
  puts "@@ $r STRATEGY [get_property STRATEGY [get_runs $r]]"
  keep la/la.runs/$r/la_top.tcl $r.tcl.txt
}
keep order.rpt order.rpt
set o [open $out/strategies.txt w]
foreach r {synth_1 impl_1} { puts $o "== $r"; puts $o [join [list_property_value STRATEGY [get_runs $r]] "\n"] }
close $o
