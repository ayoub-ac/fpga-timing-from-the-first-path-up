# The value is stable for several cycles before it is taken over.
set_max_delay -datapath_only 5.0 \
  -from [get_clocks clk_cfg] -to [get_clocks clk]
