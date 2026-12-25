# loop.tcl - the logic analyzer with a loop without a register: who notices it after synthesis? (Chapter 9)
#   bash tools/viv.sh tests/loop.tcl
set b $::env(BOOK)
foreach s {sync_bit uart_rx uart_tx la_core la_top} { file copy $b/rtl/volume1/$s.vhd . }
set f [open la_core.vhd]; set t [read $f]; close $f
set t [string map {"  hit <= and (((cur" "  hit <= (hit and not arm) or and (((cur"} $t]
set f [open la_core.vhd w]; puts $f $t; close $f
read_vhdl -vhdl2008 [glob *.vhd]
read_xdc $b/rtl/volume1/la_top.xdc
synth_design -top la_top -part xc7a35ticsg324-1L
report_drc -file drc.rpt
set f [open drc.rpt]; foreach x [split [read $f] "\n"] { if {[regexp {^\| [A-Z]+-\d} $x]} { puts "@@ $x" } }; close $f
set c [check_timing -override_defaults loops -return_string]
foreach x [split $c "\n"] { if {[regexp {There (is|are)} $x]} { puts "@@ $x" } }
opt_design; place_design; route_design
if {[catch {write_bitstream x.bit} e]} { puts "@@ [string range $e 0 200]" }
