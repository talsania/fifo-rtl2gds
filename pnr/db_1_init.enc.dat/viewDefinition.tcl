if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name lib_ss\
   -timing\
    [list ${::IMEX::libVar}/mmmc/tsl18fs120_scl_ss.lib]
create_rc_corner -name rc_tt\
   -preRoute_res 1\
   -postRoute_res 1\
   -preRoute_cap 1\
   -postRoute_cap 1\
   -postRoute_xcap 1\
   -preRoute_clkres 0\
   -preRoute_clkcap 0\
   -T 25
create_delay_corner -name dc_ss\
   -library_set lib_ss\
   -rc_corner rc_tt
create_constraint_mode -name cm_ss\
   -sdc_files\
    [list ${::IMEX::libVar}/mmmc/fifo_synth.sdc]
create_analysis_view -name av_ss -constraint_mode cm_ss -delay_corner dc_ss
set_analysis_view -setup [list av_ss] -hold [list av_ss]
