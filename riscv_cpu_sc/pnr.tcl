set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default

# project name
set BASENAME "riscv_cpu"

# netlist files
set init_verilog "Synthesis/${BASENAME}_netlist.v"
set init_top_cell "${BASENAME}"

# library files
set init_lef_file {/vlsi/pdk/course_pdk_2025/tsmc_gp_65_stdio/tcbn65gplus_200a/TSMCHOME/digital/Back_End/lef/tcbn65gplus_200a/lef/tcbn65gplus_9lmT2.lef}

# mmmc file
set init_mmmc_file {mmmc.tcl}

# power planning
set init_pwr_net {VDD}
set init_gnd_net {VSS}

# initialise design
init_design

########## floorplanning #########################
setIoFlowFlag 0
set core_aspect_ratio   1.00; 
set core_density_target 0.7; 
set offset 14.20;

floorPlan -r $core_aspect_ratio $core_density_target $offset $offset $offset $offset

######### Power Routing ##########################
# global net connect
globalNetConnect VDD -type pgpin -pin VDD -instanceBasename *
globalNetConnect VSS -type pgpin -pin VSS -instanceBasename *

# rings
setAddRingMode -stacked_via_top_layer M8 -stacked_via_bottom_layer M1
addRing -nets {VSS VDD} -type core_rings -follow io -layer {top M7 bottom M7 left M8 right M8} -width {top 4.48 bottom 4.48 left 4.48 right 4.48} -spacing {top 2.24 bottom 2.24 left 2.24 right 2.24} -offset {top 1.080 bottom 1.080 left 1.080 right 1.080} 

# stripes
addstripe -nets {VDD VSS} -layer M8 -direction vertical -width 3.2 -spacing 8.6 -set_to_set_distance 23.04 -start_offset 5.6 
addstripe -nets {VDD VSS} -layer M7 -direction horizontal -width 0.64 -spacing 2.96 -set_to_set_distance 7.2 -start_offset 3.28

# special route
sroute -nets {VSS VDD}

## Put the endcaps before placement since I saw overlap violations post placement
setEndCapMode -reset
setEndCapMode -rightEdge DCAP -leftEdge DCAP
addEndCap -prefix cap
################################################

# Pin placement section 
# --- INPUT PINS ---
set input_pins [list clk reset Ext_MemWrite]
for {set i 31} {$i >= 0} {incr i -1} {
    lappend input_pins Ext_WriteData\[$i\]
    lappend input_pins Ext_DataAdr\[$i\]
}
editPin -side left -layer M3 -fixedPin 1 -spreadType CENTER -spacing 1.0 -pin $input_pins

# --- OUTPUT PINS ---
set output_pins [list MemWrite]
foreach bus {WriteData DataAdr ReadData PC Result} {
    for {set i 31} {$i >= 0} {incr i -1} {
        lappend output_pins ${bus}\[$i\]
    }
}
editPin -side right -layer M3 -fixedPin 1 -spreadType CENTER -spacing 1.0 -pin $output_pins


# place standard cells
setPlaceMode -timingDriven true -congEffort auto -ignoreScan true
placeDesign -prePlaceOpt

# Add tie pins after placement
setTieHiLoMode -cell "TIEH TIEL" 
addTieHiLo 

### Setting for preCTS......
setDelayCalMode -siAware false
timeDesign -preCTS -idealClock -numPaths 50 -prefix preCTS -outDir physical_design/preCTS
report_timing
optDesign -preCTS -drv -outDir physical_design/preCTSOptTiming

create_ccopt_clock_tree_spec
ccopt_design
timeDesign -postCTS

### Post CTS Optimization.....
optDesign -postCTS -hold
timeDesign -postCTS

setNanoRouteMode -drouteFixAntenna true
setNanoRouteMode -routeInsertAntennaDiode true
setNanoRouteMode -routeAntennaCellName ANTENNA
setNanoRouteMode -routeTdrEffort 5 
setNanoRouteMode -drouteEndIteration default
setNanoRouteMode -routeWithTimingDriven true
setNanoRouteMode -routeWithSiDriven false
routeDesign -globalDetail

# add filler cells and more decaps in the form of fillers
set fillerCells [list FILL1 FILL2 DCAP4 DCAP8 DCAP16 DCAP32 DCAP64]
setFillerMode -corePrefix ${BASENAME}_FILL -core ${fillerCells} 
addFiller -cell $fillerCells -prefix ${BASENAME}_FILL -markFixed

### Post Route Anlysis.......0.0
setAnalysisMode -analysisType onChipVariation
timeDesign -postRoute
report_timing
setAnalysisMode -checkType hold
optDesign -postRoute -hold -setup
timeDesign -postRoute -hold
report_timing 
report_power -outfile physical_design/power.rpt
report_area > physical_design/area.rpt

### Verify end cap -- no violations?
#verifyEndCap -report physical_design/Endcap.rpt

###Verify Geometry
#verifyGeometry -allowSameCellViols -noSameNet -noOverlap -report physical_design/Geom.rpt

###Verify DRC
verify_drc

##Verify Connectivity
verifyConnectivity -type regular -error 50 -warning 50 -report physical_design/Conn_regular.rpt
verifyConnectivity -type special -error 50 -warning 50 -report physical_design/Conn_special.rpt

# Export the DEF, v, spef, sdf, lef, and lib files
global dbgLefDefOutVersion
set dbgLefDefOutVersion 5.8
defOut -floorplan -netlist -routing "physical_design/${BASENAME}.def"
saveDesign "physical_design/${BASENAME}_done.enc" –def

puts "----------Output ${BASENAME}_netlist.v file---------"
saveNetlist [format "physical_design/%s_netlist.v" $BASENAME]
saveNetlist [format "physical_design/%s_netlist_pwr.v" $BASENAME] -phys -includePowerGround -exportTopPGNets -excludeLeafCell
saveNetlist [format "physical_design/%s_netlist_nofil_pwr.v" $BASENAME] -phys -includePowerGround -exportTopPGNets -excludeLeafCell -excludeCellInst {FILL1 FILL2 DCAP DCAP4 DCAP8 DCAP16 DCAP32 DCAP64}
saveNetlist [format "physical_design/%s_netlist_nofil.v" $BASENAME] -excludeCellInst {FILL1 FILL2 DCAP DCAP4 DCAP8 DCAP16 DCAP32 DCAP64}

puts "--------Save models for hierarchical flow------"
saveModel -sdf -spef -dir ${BASENAME}_hier_data 
#-recompute_delay_calc
#extractRC -outfile "physical_design/${BASENAME}.cap"
#rcOut -spef "physical_design/${BASENAME}.spef"
write_sdf -edges check_edge "physical_design/${BASENAME}.sdf" 

# Generate GDSII file from Innovus database
setStreamOutMode -snapToMGrid true
streamOut "physical_design/${BASENAME}.gdsII" -structureName ${BASENAME} -mode ALL -outputMacros -merge /vlsi/pdk/course_pdk_2025/tsmc_gp_65_stdio/tcbn65gplus_200a/TSMCHOME/digital/Back_End/gds/tcbn65gplus_140a/tcbn65gplus.gds

