if {![namespace exists ::IMEX]} { namespace eval ::IMEX {} }
set ::IMEX::dataVar [file dirname [file normalize [info script]]]
set ::IMEX::libVar ${::IMEX::dataVar}/libs

create_library_set -name MAX_TIMING\
   -timing\
    [list ${::IMEX::libVar}/mmmc/tcbn65gpluswc_ccs.lib]
create_library_set -name MIN_TIMING\
   -timing\
    [list ${::IMEX::libVar}/mmmc/tcbn65gplusbc_ccs.lib]
create_rc_corner -name default_rc_corner\
   -preRoute_res 1\
   -postRoute_res 1\
   -preRoute_cap 1\
   -postRoute_cap 1\
   -postRoute_xcap 1\
   -preRoute_clkres 0\
   -preRoute_clkcap 0
create_delay_corner -name MAX_DELAY\
   -library_set MAX_TIMING
create_delay_corner -name MIN_DELAY\
   -library_set MIN_TIMING
create_constraint_mode -name CONSTRAINTS.\
   -sdc_files\
    [list /dev/null]
create_analysis_view -name WORST_CASE -constraint_mode CONSTRAINTS. -delay_corner MAX_DELAY
create_analysis_view -name BEST_CASE -constraint_mode CONSTRAINTS. -delay_corner MIN_DELAY
set_analysis_view -setup [list WORST_CASE] -hold [list BEST_CASE]
