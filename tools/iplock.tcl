# iplock.tcl - a catalog block of an older tool version (Chapter 22): bash tools/viv.sh tools/iplock.tcl      result: results/ip/lock.txt
set b $::env(BOOK); set f [open $b/results/ip/lock.txt w]
create_project -part xc7a35tcsg324-1 p p
create_ip -name fifo_generator -vendor xilinx.com -library ip -module_name fifo_ip
set_property CONFIG.Input_Data_Width 18 [get_ips fifo_ip]
set x [get_property IP_FILE [get_ips fifo_ip]]
set text [read [set g [open $x]]]; close $g
set line [lindex [regexp -all -inline {[^\n]*(?:SWVERSION|IPREVISION)[^\n]*} $text] 0]
puts "@@ $line"; foreach l [regexp -all -inline {[^\n]*(?:SWVERSION|IPREVISION|IPCONTEXT|"PART|"DEVICE)[^\n]*} $text] { puts "@@   $l" }
close_project
# the same settings, as if another version of Vivado had written them
file mkdir old; regsub {("SWVERSION"[^\n]*")20\d\d\.\d} $text {\12022.1} text
regsub {("IPREVISION"[^\n]*")\d+} $text {\15} text
set g [open old/fifo_ip.xci w]; puts -nonewline $g $text; close $g
create_project -part xc7a35tcsg324-1 q q
import_files old/fifo_ip.xci
set ip [get_ips fifo_ip]
puts $f "locked [get_property IS_LOCKED $ip]"
puts $f "reason [get_property LOCK_DETAILS $ip]"
if {[catch { set_property CONFIG.Input_Data_Width 36 $ip } e]} { puts $f "set_property: $e" }
puts $f "width [get_property CONFIG.Input_Data_Width $ip]"
puts $f [report_ip_status -return_string]
upgrade_ip $ip
puts $f "after upgrade_ip: locked [get_property IS_LOCKED $ip] width [get_property CONFIG.Input_Data_Width $ip]"
close $f
puts "@@ done"
