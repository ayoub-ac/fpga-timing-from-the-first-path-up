# Logic analyzer on the Arty A7-35: clock, eight inputs at connector JA,
# USB-UART and four LEDs
# [clock
create_clock -name clk -period 10.000 [get_ports clk]
set_property PACKAGE_PIN E3 [get_ports clk]
# ]clock

# [pins
set_property PACKAGE_PIN G13 [get_ports {pins[0]}]
set_property PACKAGE_PIN B11 [get_ports {pins[1]}]
set_property PACKAGE_PIN A11 [get_ports {pins[2]}]
set_property PACKAGE_PIN D12 [get_ports {pins[3]}]
set_property PACKAGE_PIN D13 [get_ports {pins[4]}]
set_property PACKAGE_PIN B18 [get_ports {pins[5]}]
set_property PACKAGE_PIN A18 [get_ports {pins[6]}]
set_property PACKAGE_PIN K16 [get_ports {pins[7]}]
set_property PACKAGE_PIN H5  [get_ports {led[0]}]
set_property PACKAGE_PIN J5  [get_ports {led[1]}]
set_property PACKAGE_PIN T9  [get_ports {led[2]}]
set_property PACKAGE_PIN T10 [get_ports {led[3]}]
set_property PACKAGE_PIN A9  [get_ports rxd]
set_property PACKAGE_PIN D10 [get_ports txd]

set_property IOSTANDARD LVCMOS33 [get_ports *]
set_property PULLUP true         [get_ports {pins[*]}]
# ]pins

# [slow
# asynchronous inputs end in synchronizers, slow outputs have no partner
set_false_path -from [get_ports {pins[*] rxd}]
set_false_path -to   [get_ports {led[*] txd}]
# ]slow

# [config
set_property CFGBVS VCCO        [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
# ]config
