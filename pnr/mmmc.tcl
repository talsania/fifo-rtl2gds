create_library_set   -name lib_ss  -timing { /pdk/SCLPDK_V3.0_KIT/scl180/stdcell/fs120/6M1L/liberty/lib_flow_ss/tsl18fs120_scl_ss.lib }
create_rc_corner     -name rc_tt   -T 25
create_delay_corner  -name dc_ss   -library_set lib_ss -rc_corner rc_tt
create_constraint_mode -name cm_ss -sdc_files { ../synth/outputs/fifo_synth.sdc }
create_analysis_view -name av_ss   -constraint_mode cm_ss -delay_corner dc_ss
set_analysis_view    -setup { av_ss } -hold { av_ss }
