lassign $argv rtl out
read_vhdl -vhdl2008 $rtl/after_delay.vhd
synth_design -top after_delay -part xc7a35tcsg324-1 -mode out_of_context
set f [open $out w]
foreach c [get_cells -hier] { puts $f "[get_property REF_NAME $c] $c" }
close $f
puts "CHAIN done"
