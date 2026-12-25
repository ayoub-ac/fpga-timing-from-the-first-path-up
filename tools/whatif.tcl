# whatif.tcl - how much would a repair help? Tried on the finished build (Chapter 19): bash tools/viv.sh tools/whatif.tcl
#   needs the checkpoints of tools/checkpoints.tcl      result: results/case/whatif.csv
set b $::env(BOOK); source $b/tools/why.tcl
set f [open $b/results/case/whatif.csv w]; puts $f "version,idea,wns,fail,wns_after,fail_after,share"
proc idea {v name share args} {
  global f b
  open_checkpoint $b/out/dcp/v$v.dcp
  # [whatif
  proc failing {} {
    return [get_timing_paths -slack_lesser_than 0 -max_paths 100000]
  }
  set before [failing]
  set_false_path {*}$args
  set after  [failing]
  # ]whatif
  set line "$v,$name,[get_property SLACK [lindex $before 0]],[llength $before],[get_property SLACK [lindex $after 0]],[llength $after],"
  puts $f $line; flush $f; puts "@@ $line [get_property STARTPOINT_PIN [lindex $after 0]] -> [get_property ENDPOINT_PIN [lindex $after 0]]"
  close_design
}
idea 1 check   0 -through {u_core/g_csr.u_csr/insn_e[30]_i_2/O}
idea 2 trap    0 -through {u_core/g_csr.u_csr/mpie_i_3/O}
idea 2 adder   0 -through {u_core/g_csr.u_csr/pc_f_reg[*]_i_1/O[*]}
idea 2 pc      0 -to {u_core/pc_f_reg[*]/D}
idea 3 pc      0 -to {u_core/pc_f_reg[*]/D u_core/pc_d_reg[*]/D}
idea 3 csr     0 -to [list {u_core/g_csr.u_csr/*/D} {u_core/g_csr.u_csr/*/CE} {u_core/g_csr.u_csr/*/R}]
idea 4 csr     0 -to [list {u_core/g_csr.u_csr/*/D} {u_core/g_csr.u_csr/*/CE} {u_core/g_csr.u_csr/*/R}]
idea 6 decode  0 -from {u_mem/ram_reg_*/CLKBWRCLK} -to {u_core/pc_f_reg[*]/D}
close $f
