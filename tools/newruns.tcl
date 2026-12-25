# newruns.tcl - several implementation runs with different strategies in one project (Chapter 12), without starting them:
#   bash tools/viv.sh tools/newruns.tcl
create_project p p -part xc7a35tcsg324-1
# [runs
foreach s {Performance_Explore Performance_ExtraTimingOpt} {
  create_run $s -parent_run synth_1 -strategy $s \
    -flow {Vivado Implementation 2025}
}
# ]runs
foreach r [get_runs] { puts "@@ $r: [get_property STRATEGY [get_runs $r]], place [get_property -quiet STEPS.PLACE_DESIGN.ARGS.DIRECTIVE [get_runs $r]]" }
