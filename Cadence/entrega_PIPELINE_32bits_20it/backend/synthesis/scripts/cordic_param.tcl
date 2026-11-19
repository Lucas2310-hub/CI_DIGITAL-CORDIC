

# Last update: 2025/09/05

#-----------------------------------------------------------------------------
# General Comments
#-----------------------------------------------------------------------------
puts "  "
puts "  "
puts "  "
puts "  "

#-----------------------------------------------------------------------------
# Main Custom Variables Design Dependent (set local)
#-----------------------------------------------------------------------------
set PROJECT_DIR $env(PROJECT_DIR)
set TECH_DIR $env(TECH_DIR)
set DESIGNS $env(DESIGNS)
set HDL_NAME $env(HDL_NAME)
set INTERCONNECT_MODE ple

#-----------------------------------------------------------------------------
# MAIN Custom Variables to be used in SDC (constraints file)
#-----------------------------------------------------------------------------
set MAIN_CLOCK_NAME clk
set MAIN_RST_NAME rst_n
set BEST_LIB_OPERATING_CONDITION PVT_1P32V_0C
set WORST_LIB_OPERATING_CONDITION PVT_0P9V_125C
set period_clk 8.5  ;#clk = 10.00 MHz = 100 ns (period)
set clk_uncertainty 0.25 ;# ns (“a guess”)
set clk_latency 0.35 ;# ns (“a guess”)
set in_delay 1 ;# ns
set out_delay 2.958 ;#ns 
set out_load 0.045 ;#pF 
set slew "146 164 264 252" ;#minimum rise, minimum fall, maximum rise and maximum fall 
set slew_min_rise 0.146 ;# ns
set slew_min_fall 0.164 ;# ns
set slew_max_rise 0.264 ;# ns
set slew_max_fall 0.252 ;# ns
#
set WORST_LIST {slow_vdd1v0_basicCells.lib} 
set BEST_LIST {fast_vdd1v2_basicCells.lib} 
set LEF_LIST {gsclib045_tech.lef gsclib045_macro.lef}
set WORST_CAP_LIST ${TECH_DIR}/gpdk045_v_6_0/soce/gpdk045.basic.CapTbl
set QRC_LIST ${TECH_DIR}/gpdk045_v_6_0/qrc/rcworst/qrcTechFile

#-----------------------------------------------------------------------------
# PROJECT level configurations
#-----------------------------------------------------------------------------

set WIDTH         $::env(WIDTH)
set ITERATIONS    $::env(ITERATIONS)
set PIPELINE_MODE $::env(PIPELINE_MODE)
set PIPELINE_BOOL [expr {$PIPELINE_MODE ? "true" : "false"}]

#-----------------------------------------------------------------------------
# Load Path File
#-----------------------------------------------------------------------------
source ${PROJECT_DIR}/backend/synthesis/scripts/common/path.tcl

#-----------------------------------------------------------------------------
# Load Tech File
#-----------------------------------------------------------------------------
source ${SCRIPT_DIR}/common/tech.tcl

#-----------------------------------------------------------------------------
# Analyze RTL source (manually set; file_list.tcl is not covered in ELC1054)
#-----------------------------------------------------------------------------
set_db init_hdl_search_path "${DEV_DIR} ${FRONTEND_DIR}"
set_db / .hdl_vhdl_read_version 2008
set rtl_files [list \
    ${PROJECT_DIR}/frontend/cordic_pkg.vhd \
    ${PROJECT_DIR}/frontend/project_config_pkg.vhd \
    ${PROJECT_DIR}/frontend/Util_package.vhd \
    ${PROJECT_DIR}/frontend/cordic_memory_hiperbolic.vhd \
    ${PROJECT_DIR}/frontend/cordic_memory_trigon.vhd \
    ${PROJECT_DIR}/frontend/cordic_memory.vhd \
    ${PROJECT_DIR}/frontend/cordic_pipeline.vhd \
    ${PROJECT_DIR}/frontend/stm_cordic.vhd \
    ${PROJECT_DIR}/frontend/op_block_cordic.vhd \
    ${PROJECT_DIR}/frontend/cordic_rtl.vhd \
    ${PROJECT_DIR}/frontend/cordic_param.vhd \
]
read_hdl -language vhdl $rtl_files

#-----------------------------------------------------------------------------
# Elaborate Design
#-----------------------------------------------------------------------------
set GENERICS [list \
    [list WIDTH $WIDTH] \
    [list ITERATIONS $ITERATIONS] \
    [list PIPELINE $PIPELINE_BOOL] \
]

puts "Generics: $GENERICS"

elaborate ${HDL_NAME} -parameters $GENERICS
set ELAB_NAME "${HDL_NAME}_WIDTH${WIDTH}_ITERATIONS${ITERATIONS}_PIPELINE${PIPELINE_MODE}"
#set_top_module ${HDL_NAME}
check_design -unresolved
get_db current_design
check_library

#-----------------------------------------------------------------------------
# Constraints
#-----------------------------------------------------------------------------
read_sdc ${BACKEND_DIR}/synthesis/constraints/${HDL_NAME}.sdc
report timing -lint

# Abre GUI apenas se não estiver em modo batch (-no-gui)
if {[lsearch -exact $argv "-no-gui"] == -1} {
    puts "INFO: GUI enabled -> opening Genus GUI."
    gui_show
} else {
    puts "INFO: Running in batch mode (-no-gui). GUI will not be opened."
}

#-----------------------------------------------------------------------------
# Pos "Elaborate" Attributes (manually set)
#-----------------------------------------------------------------------------
set_db auto_ungroup none ;# (none|both) ungrouping will not be performed

#-----------------------------------------------------------------------------
# Generic optimization (technology independent)
#-----------------------------------------------------------------------------
syn_generic

#-----------------------------------------------------------------------------
# Agressively optimization (area, timing, power) and mapping
#-----------------------------------------------------------------------------
syn_map
get_db insts .base_cell.name -u ;# List all cell names used in the current design.

#-----------------------------------------------------------------------------
# Preparing and generating output data (reports, verilog netlist)
#-----------------------------------------------------------------------------
report_design_rules ;# > ${RPT_DIR}/${HDL_NAME}_drc.rpt
report_area > ${RPT_DIR}/${HDL_NAME}_area.rpt
report_timing > ${RPT_DIR}/${HDL_NAME}_timing.rpt
report_gates > ${RPT_DIR}/${HDL_NAME}_gates.rpt
report_qor > ${RPT_DIR}/${HDL_NAME}_qor.rpt
report_power > ${RPT_DIR}/${HDL_NAME}_power.rpt
write_sdf -edge check_edge -setuphold merge_always -nonegchecks -recrem split -version 3.0 -design ${ELAB_NAME} > ${DEV_DIR}/${HDL_NAME}_worst.sdf
write_hdl ${ELAB_NAME} > ${DEV_DIR}/${HDL_NAME}.v


