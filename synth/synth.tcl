set DESIGN      fifo
set RTL_FILE    ../rtl/fifo.v
set SDC_FILE    constraints.sdc
set OUT_DIR     outputs

file mkdir $OUT_DIR
file mkdir reports

set_db library /pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/liberty/lib_flow_ss/tsl18fs120_scl_ss.lib
set_db lef_library [list /pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/lef/scl18fs120_tech.lef /pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/lef/scl18fs120_std.lef]
 
read_hdl $RTL_FILE
elaborate $DESIGN

check_design -unresolved
check_design -all

read_sdc $SDC_FILE
check_timing_intent

set_db syn_generic_effort medium
set_db syn_map_effort     medium
set_db syn_opt_effort     medium

syn_generic
syn_map
syn_opt

report_timing > reports/timing.rpt
report_area   > reports/area.rpt
report_power  > reports/power.rpt
report_qor    > reports/qor.rpt

write_hdl  > $OUT_DIR/${DESIGN}_netlist.v
write_sdf  > $OUT_DIR/${DESIGN}.sdf
write_sdc  > $OUT_DIR/${DESIGN}_synth.sdc

puts "Synthesis complete."
