# slacks.tcl - the slack of every endpoint of the seven versions: bash tools/viv.sh tools/slacks.tcl      result: results/case/slacks.csv
set_param tcl.collectionResultDisplayLimit 0
set b $::env(BOOK); set f [open $b/results/case/slacks.csv w]; puts $f "version,slacks (one for each endpoint, sorted)"
foreach v {1 2 3 4 5 6 7} {
  open_checkpoint $b/out/dcp/v$v.dcp
  puts $f "$v,[get_property SLACK [get_timing_paths -max_paths 100000]]"; puts "@@ $v"
  close_design
}
close $f
