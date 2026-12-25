# 
# WRITE METHODOLOGY WAIVERS 
# cmd: write_waivers -force -file timing/results/checks/waivers.xdc
current_instance -quiet
create_waiver -type METHODOLOGY -id {TIMING-18} -user "M. Kellner" -desc "sel and value are only read after the event" -objects [get_ports {{sel[*]} {value[*]}}] -timestamp "Fri Dec 25 00:54:37 GMT 2026" ;#1
# 
current_instance -quiet
