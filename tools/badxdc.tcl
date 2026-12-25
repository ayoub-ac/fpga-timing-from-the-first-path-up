# badxdc.tcl - an exception in an XDC file whose register does not exist: -tclargs rtldir
lassign $argv rtl
read_vhdl -vhdl2008 $rtl/two.vhd
set f [open bad.xdc w]
puts $f "create_clock -name clk_a -period 10 \[get_ports clk_a\]\ncreate_clock -name clk_b -period 8 \[get_ports clk_b\]\nset_false_path -from \[get_cells old_name_reg\] -to \[get_clocks clk_b\]"
close $f
read_xdc bad.xdc
synth_design -top two -part xc7a35tcsg324-1 -mode out_of_context
puts "@@ exceptions: [string length [report_exceptions -return_string -no_header]] slack [get_property SLACK [get_timing_paths]]"
puts "BADXDC done"
