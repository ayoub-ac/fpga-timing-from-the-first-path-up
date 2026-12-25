# scope.tcl - constraints for one entity, and a register that changes its name (Chapter 11):
#   bash tools/viv.sh tools/scope.tcl      results: results/cons/scope-*.txt
set b $::env(BOOK); set out $b/results/cons
proc sources {} { foreach f {sync_bit uart_rx uart_tx la_core la_top} { read_vhdl -vhdl2008 $::b/rtl/volume1/$f.vhd } }
create_project -in_memory -part xc7a35ticsg324-1L
sources
set f [open clk.xdc w]; puts $f "create_clock -name clk -period 10.0 \[get_ports clk\]"; close $f
read_xdc clk.xdc
read_xdc -ref sync_bit $b/rtl/sync_bit.xdc
synth_design -top la_top -part xc7a35ticsg324-1L
report_exceptions -file $out/scope-exceptions.txt
puts "@@ first stages [get_cells -hier -filter {NAME =~ *chain_reg[0]}]"
close_project
create_project -in_memory -part xc7a35ticsg324-1L
sources
set f [open name.xdc w]; puts $f "create_clock -name clk -period 10.0 \[get_ports clk\]\nset_multicycle_path 2 -from \[get_cells {state_reg\[*\]}\]"; close $f
read_xdc name.xdc
puts "@@ state_reg in the XDC file"
synth_design -top la_top -part xc7a35ticsg324-1L
puts "@@ after synthesis: [get_cells *state_reg*]"
report_exceptions
