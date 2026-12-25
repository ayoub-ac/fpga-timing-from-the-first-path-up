# bd.tcl - a system of blocks: bash tools/viv.sh tools/bd.tcl smartconnect|interconnect [build|bad]
#   build: the whole flow and results/ip/<kind>-*.rpt      bad: what validate_bd_design says about five mistakes (bad-plain: without the attribute)
set b $::env(BOOK)
lassign $argv kind mode
set o $b/results/ip
create_project -part xc7a35tcsg324-1 system ./system
add_files [glob $b/rtl/cpu/rv_*.vhd] 
set regs $b/rtl/bd/regs_axi.vhd
if {$mode eq "bad-plain"} { exec grep -v X_INTERFACE $regs > regs_axi.vhd; set regs [file normalize regs_axi.vhd] }
add_files [list $b/rtl/cpu/mem_sync.vhd $b/rtl/bd/axi_regs.vhd $b/rtl/bd/cpu_axi.vhd $regs]
set_property FILE_TYPE {VHDL 2008} [get_files -filter {NAME !~ */cpu_axi.vhd && NAME !~ */regs_axi.vhd} *.vhd]
update_compile_order -fileset sources_1

# [bd
create_bd_design system
create_bd_cell -type module -reference cpu_axi  cpu
create_bd_cell -type module -reference regs_axi regs
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_gpio       gpio
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_timer      timer
create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset reset
# ]bd
set_property -dict {CONFIG.C_GPIO_WIDTH 8 CONFIG.C_ALL_OUTPUTS 1} [get_bd_cells gpio]
set_property CONFIG.enable_timer2 0 [get_bd_cells timer]

if {$kind eq "smartconnect"} {
# [bus
create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect axi
set_property -dict {CONFIG.NUM_SI 1  CONFIG.NUM_MI 3} [get_bd_cells axi]
# ]bus
} else {
  create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect axi
  set_property -dict {CONFIG.NUM_SI 1  CONFIG.NUM_MI 3} [get_bd_cells axi]
}

# [wires
foreach {from to} {
  cpu/m_axi    axi/S00_AXI
  axi/M00_AXI  regs/s_axi
  axi/M01_AXI  gpio/S_AXI
  axi/M02_AXI  timer/S_AXI
} {
  connect_bd_intf_net [get_bd_intf_pins $from] [get_bd_intf_pins $to]
}
connect_bd_net [get_bd_pins timer/interrupt] [get_bd_pins cpu/irq]
# ]wires

# [ports
create_bd_port -dir I -type clk -freq_hz 100000000 clk
create_bd_port -dir I -type rst resetn
set_property CONFIG.POLARITY ACTIVE_LOW [get_bd_ports resetn]
create_bd_port -dir I event_in
make_bd_intf_pins_external -name leds [get_bd_intf_pins gpio/GPIO]
# ]ports
connect_bd_net [get_bd_ports event_in] [get_bd_pins regs/pulse]
connect_bd_net [get_bd_ports resetn] [get_bd_pins reset/ext_reset_in]
set clocks {cpu/aclk regs/aclk gpio/s_axi_aclk timer/s_axi_aclk reset/slowest_sync_clk}
set resets {cpu/aresetn gpio/s_axi_aresetn timer/s_axi_aresetn}
if {$kind eq "smartconnect"} { lappend clocks axi/aclk; lappend resets axi/aresetn } else {
  foreach x {"" S00_ M00_ M01_ M02_} { lappend clocks axi/${x}ACLK; lappend resets axi/${x}ARESETN }
}
foreach p $clocks { connect_bd_net [get_bd_ports clk] [get_bd_pins $p] }
foreach p $resets { connect_bd_net [get_bd_pins reset/peripheral_aresetn] [get_bd_pins $p] }
connect_bd_net [get_bd_pins reset/peripheral_reset] [get_bd_pins regs/rst]

puts "@@ masters [get_bd_addr_spaces]"
puts "@@ slaves [get_bd_addr_segs]"
# [map
foreach {slave offset} {
  regs/s_axi/*   0x80000000
  gpio/S_AXI/*   0x80010000
  timer/S_AXI/*  0x80020000
} {
  assign_bd_address -offset $offset -range 4K [get_bd_addr_segs $slave]
}
validate_bd_design
# ]map
foreach s [get_bd_addr_segs -of_objects [get_bd_addr_spaces cpu/m_axi]] { puts "@@ map $s [get_property OFFSET $s] [get_property RANGE $s]" }
save_bd_design
write_bd_tcl -force $o/system-$kind.tcl
# [wrap
make_wrapper -files [get_files system.bd] -top -import
generate_target all [get_files system.bd]
# ]wrap
set_property top system_wrapper [current_fileset]
puts "@@ files [llength [exec find ./system -type f]] bd [file size [lindex [get_files system.bd] 0]]"

if {[string match bad* $mode]} {
  proc try {name body} {
    puts "@@ == $name"
    startgroup
    if {[catch { uplevel 1 $body } e]} { puts "@@ refused: [string range $e 0 200]" }
    puts "@@ regs/rst: [get_bd_nets -quiet -of_objects [get_bd_pins regs/rst]]  timer reset: [get_bd_nets -quiet -of_objects [get_bd_pins timer/s_axi_aresetn]]"
    if {[catch { validate_bd_design -force } e]} { puts "@@ validate failed" } else { puts "@@ validate passed" }
    endgroup
    undo -quiet
    catch { validate_bd_design -force -quiet }
  }
  # [open
  proc open_inputs {} {
    foreach p [get_bd_pins -of_objects [get_bd_cells] -filter {DIR == I}] {
      set wired [get_bd_nets -quiet -of_objects [get_bd_pins $p]]
      set bundle [get_bd_intf_pins -quiet -of_objects [get_bd_pins $p]]
      if {$wired eq "" && $bundle eq ""} { puts "open: $p" }
    }
  }
  # ]open
  puts "@@ open inputs"; open_inputs
  disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins timer/s_axi_aresetn]] [get_bd_pins timer/s_axi_aresetn]
  puts "@@ after the mistake"; open_inputs
  connect_bd_net [get_bd_pins reset/peripheral_aresetn] [get_bd_pins timer/s_axi_aresetn]
  try "reset not connected" { disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins timer/s_axi_aresetn]] [get_bd_pins timer/s_axi_aresetn] }
  try "active-low reset at an active-high input" { disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins regs/rst]] [get_bd_pins regs/rst]; connect_bd_net [get_bd_pins reset/peripheral_aresetn] [get_bd_pins regs/rst] }
  try "two slaves at one address" { set_property OFFSET 0x80010000 [get_bd_addr_segs cpu/m_axi/SEG_timer_Reg] }
  try "no address" { delete_bd_objs [get_bd_addr_segs cpu/m_axi/SEG_timer_Reg] }
  try "another clock at one slave" { create_bd_port -dir I -type clk -freq_hz 50000000 clk50; disconnect_bd_net [get_bd_nets -of_objects [get_bd_pins timer/s_axi_aclk]] [get_bd_pins timer/s_axi_aclk]; connect_bd_net [get_bd_ports clk50] [get_bd_pins timer/s_axi_aclk] }
}

if {$mode eq "build"} {
  set f [open system.xdc w]; puts $f "create_clock -name clk -period 10.0 \[get_ports clk\]\nset_false_path -from \[get_ports {resetn event_in}\]\nset_false_path -to \[get_ports leds*\]"; close $f
  add_files -fileset constrs_1 system.xdc
  set_param general.maxThreads 1
  launch_runs impl_1 -jobs 2
  wait_on_runs impl_1
  puts "@@ runs [llength [get_runs]]: [get_runs]"
  open_run impl_1
  report_utilization -hierarchical -hierarchical_depth 3 -file $o/$kind-hier.rpt
  report_timing_summary -no_header -max_paths 1 -file $o/$kind-timing.rpt
  puts "@@ WNS [get_property SLACK [get_timing_paths]]"
}
