# bits.tcl - one routed design, five bitstreams: -tclargs checkpoint workdir outdir
lassign $argv dcp work out
file mkdir $out
open_checkpoint $dcp
set d [current_design]
set f [open $out/properties.txt w]
foreach p [lsort [list_property $d BITSTREAM.*]] { puts $f "$p,[get_property $p $d]" }
close $f
proc bit {work name} { write_bitstream -force $work/$name.bit }
set_property BITSTREAM.GENERAL.COMPRESS FALSE $d
bit $work plain
set_property BITSTREAM.GENERAL.COMPRESS TRUE $d
bit $work compressed
# [flash
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 $d
set_property BITSTREAM.CONFIG.CONFIGRATE 33 $d
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE YES $d
# ]flash
bit $work flash
set_property BITSTREAM.CONFIG.USR_ACCESS 0x20270115 $d
bit $work user
set_property BITSTREAM.CONFIG.CONFIGFALLBACK ENABLE $d
set_property BITSTREAM.CONFIG.TIMER_CFG 0x00050000 $d
set_property BITSTREAM.CONFIG.NEXT_CONFIG_ADDR 0x00400000 $d
bit $work golden
# [mcs
write_cfgmem -force -format mcs -size 16 -interface SPIx4 \
  -loadbit "up 0x0 $work/golden.bit up 0x400000 $work/user.bit" \
  -file $work/both.mcs
# ]mcs
file copy -force $work/both.prm $out/both.prm
catch {help calc_config_time} h
puts "BITS done"
