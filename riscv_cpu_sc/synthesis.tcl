#Setting Project name
    set BASENAME "riscv_cpu"

#Setting Library and Design Path
    set_attribute init_lib_search_path {/vlsi/pdk/course_pdk_2025/tsmc_gp_65_stdio/tcbn65gplus_200a/TSMCHOME/digital/}
    set_attribute init_hdl_search_path {Verilog}

#Setting Library and Design Files
    set_attribute library {Front_End/timing_power_noise/CCS/tcbn65gplus_200a/tcbn65gplustc_ccs.lib}
    set_attribute lef_library {Back_End/lef/tcbn65gplus_200a/lef/tcbn65gplus_9lmT2.lef}

#Analyze and Elaborate the Design File
    read_hdl "${BASENAME}.v"
    elaborate ${BASENAME}
    dc::get_ports

# Apply Constraints and generate clocks
    read_sdc constraints.sdc

# Synthesize the design to generic library
    syn_gen
# Synthesize the design to specific library
    syn_map
    syn_opt

# Write out the reports
    report timing > Synthesis/timing.rpt
    report area > Synthesis/area.rpt
    report gates  > Synthesis/gates.rpt
    report power  > Synthesis/power.rpt
    report summary > Synthesis/summary.rpt

# Write out the structural Verilog and sdc files
    write_hdl > Synthesis/${BASENAME}_netlist.v
    write_hdl -pg > Synthesis/${BASENAME}_netlist_pwr.v
    write_sdc > Synthesis/${BASENAME}_constraints.sdc
