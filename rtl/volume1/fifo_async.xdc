create_clock -name wr_clk -period 8.000 [get_ports wr_clk]
create_clock -name rd_clk -period 6.000 [get_ports rd_clk]
# [cross
set_max_delay -datapath_only -from [get_clocks wr_clk] \
  -to [get_cells wgray_1_reg[*]] 6.0
set_max_delay -datapath_only -from [get_clocks rd_clk] \
  -to [get_cells rgray_1_reg[*]] 8.0
# ]cross
