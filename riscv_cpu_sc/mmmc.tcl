# Version:1.0 MMMC View Definition File
# Do Not Remove Above Line

# project name
set BASENAME "riscv_cpu"

##Read timing for iming corner creation
create_library_set -name MAX_TIMING -timing {/vlsi/pdk/course_pdk_2025/tsmc_gp_65_stdio/tcbn65gplus_200a/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn65gplus_200a/tcbn65gpluswc_ccs.lib}
create_library_set -name MIN_TIMING -timing {/vlsi/pdk/course_pdk_2025/tsmc_gp_65_stdio/tcbn65gplus_200a/TSMCHOME/digital/Front_End/timing_power_noise/CCS/tcbn65gplus_200a/tcbn65gplusbc_ccs.lib}

##Read Constratints generated from Synthesis
create_constraint_mode -name CONSTRAINTS. -sdc_files "Synthesis/${BASENAME}_constraints.sdc"

##Create delay corners from imported data
create_delay_corner -name MIN_DELAY -library_set {MIN_TIMING} 
create_delay_corner -name MAX_DELAY -library_set {MAX_TIMING} 
create_analysis_view -name BEST_CASE -constraint_mode {CONSTRAINTS.} -delay_corner {MIN_DELAY}
create_analysis_view -name WORST_CASE -constraint_mode {CONSTRAINTS.} -delay_corner {MAX_DELAY}
set_analysis_view -setup {WORST_CASE} -hold {BEST_CASE}
