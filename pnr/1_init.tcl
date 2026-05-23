set DESIGN    "fifo"
set NETLIST   "../synth/outputs/${DESIGN}_netlist.v"
set SDC_FILE  "../synth/outputs/${DESIGN}_synth.sdc"
set MMMC_FILE "mmmc.tcl"

set LIB_SS   "/pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/liberty/lib_flow_ss/tsl18fs120_scl_ss.lib"
set TECH_LEF "/pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/lef/scl18fs120_tech.lef"
set STD_LEF  "/pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/lef/scl18fs120_std.lef"

set mmmc_fd [open $MMMC_FILE w]
puts $mmmc_fd "create_library_set   -name lib_ss  -timing { $LIB_SS }"
puts $mmmc_fd "create_rc_corner     -name rc_tt   -T 25"
puts $mmmc_fd "create_delay_corner  -name dc_ss   -library_set lib_ss -rc_corner rc_tt"
puts $mmmc_fd "create_constraint_mode -name cm_ss -sdc_files { $SDC_FILE }"
puts $mmmc_fd "create_analysis_view -name av_ss   -constraint_mode cm_ss -delay_corner dc_ss"
puts $mmmc_fd "set_analysis_view    -setup { av_ss } -hold { av_ss }"
close $mmmc_fd

set init_top_cell  $DESIGN
set init_verilog   $NETLIST
set init_pwr_net   "VDD"
set init_gnd_net   "VSS"
set init_lef_file  [list $TECH_LEF $STD_LEF]
set init_mmmc_file $MMMC_FILE

init_design

check_design -type netlist

saveDesign db_1_init.enc
puts "1 init complete."
