
export DESIGNS="cordic_param";# put here the name of current design
export ROOT="cordic_param"
export USER=aluno16 ;# put here YOUR user name at this machine
#export PROJECT_DIR=/home/${USER}/projetos/${DESIGNS}
export PROJECT_DIR=/prj/ci/workarea/${USER}/projetos/${ROOT}
export BACKEND_DIR=${PROJECT_DIR}/backend
export SCRIPTS_DIR=${BACKEND_DIR}/synthesis/scripts
#export TECH_DIR=/opt/GPDK045 ;# technology dependent
export TECH_DIR=/pdk/gpdk045 ;# technology dependent
export HDL_NAME=${DESIGNS}

#export PATH=/tools/cadence/QUANTUS261/bin:/tools/cadence/QUANTUS261/tools/bin:/tools/cadence/PEGASUS261/bin:/tools/cadence/PEGASUS261/tools/bin:/tools/cadence/SSV261/bin:/tools/cadence/SSV261/tools/bin:/tools/cadence/XCELIUM2603/tools/bin/64bit:/tools/cadence/XCELIUM2603/tools/bin:/tools/cadence/MODUS261/bin:/tools/cadence/MODUS261/tools/bin:/tools/cadence/CONFRML261/bin:/tools/cadence/CONFRML261/tools/bin:/tools/cadence/DDI261/bin:/tools/cadence/DDI261/tools/bin:/tools/cadence/DDIEXPORT23/bin:/tools/cadence/DDIEXPORT23/tools/bin:/tools/cadence/PVS251/bin:/tools/cadence/PVS251/tools/bin:/tools/cadence/VMANAGER2603/bin:/tools/bin:/tools/cadence/SPECTRE251/bin:/tools/cadence/SPECTRE251/tools/bin:/tools/cadence/ICADVM201/bin:/tools/cadence/ICADVM201/tools/bin:/tools/cadence/ICADVM201/tools/dFII/bin:/tools/cadence/ICADVM201/bin:/tools/cadence/ICADVM201/tools/bin:/pdk/TSMC/CLN12FFC+/TSMCHOME/sram/Compiler/MC2/MC2_2013.12.00.g/bin/Linux-64:/home/aluno16/.local/bin:/home/aluno16/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin

## Para executar o XCELIUM
#cd ${PROJECT_DIR}/frontend/uvm
cd ${PROJECT_DIR}/frontend/uvm_pos_sintese
## Para executar o Genus
#cd ${PROJECT_DIR}/frontend
#/tools/cadence/PVS251/bin/tclsh "${SCRIPTS_DIR}/config_project.tcl" || exit 1
source "${SCRIPTS_DIR}/cordic_sim.env" || exit 1

export WIDTH="${FP_WIDTH}"
export ITERATIONS="${ITERATIONS}"
export PIPELINE_MODE="${PIPELINED}"

echo "Configuração Genus:"
echo "WIDTH         = ${WIDTH}"
echo "ITERATIONS    = ${ITERATIONS}"
echo "PIPELINE_MODE = ${PIPELINE_MODE}"

## run HDL
####VHDL####
#xrun -64bit -v200x -v93 ${DESIGNS}.vhd Util_package.vhd ${DESIGNS}_tb.vhd -top ${DESIGNS}_tb -access +rwc -gui
####Verilog####
#xrun -64bit -v200x -v93 *.v -top ${DESIGNS}_tb -access +rwc -gui
####System Verilog####
#xrun -64bit -sv *.sv -access +rwc -gui & -input ${SCRIPTS_DIR}/restore.tcl
## UVM
#xrun -64bit -uvm -sv -v200x -v93 -f ${SCRIPTS_DIR}/files.f -access +rwc
## Coverage
#xrun -64bit -uvm -sv -v200x -v93 -f ${SCRIPTS_DIR}/files.f -access +rwc -coverage all

## run netlist
####VHDL####
#xrun -64bit -v200x -v93 ${TECH_DIR}/gsclib045_all_v4.7/gsclib045/verilog/slow_vdd1v0_basicCells.v ${PROJECT_DIR}/backend/synthesis/deliverables/${DESIGNS}.v Util_package.vhd ${DESIGNS}_tb.vhd -top ${DESIGNS}_tb -access +rwc -gui
####Verilog####
#xrun -64bit -v200x -v93 ${TECH_DIR}/gsclib045_all_v4.7/gsclib045/verilog/slow_vdd1v0_basicCells.v ${PROJECT_DIR}/backend/synthesis/deliverables/${DESIGNS}.v ${DESIGNS}_tb.v -top ${DESIGNS}_tb -access +rwc -gui   
####System Verilog####
xrun -64bit -v200x -v93 -uvm ${TECH_DIR}/gsclib045_all_v4.7/gsclib045/verilog/slow_vdd1v0_basicCells.v ${PROJECT_DIR}/backend/synthesis/deliverables/${DESIGNS}.v -sv -f ${SCRIPTS_DIR}/files.f -access +rwc -input ${SCRIPTS_DIR}/restore.tcl \
-define WIDTH=${WIDTH} -define ITERATIONS=${ITERATIONS} -define PIPELINE_MODE=${PIPELINE_MODE} \
+IW=${IW}+FW=${FW}+NUM_TRANSACTIONS=100

## Para executar o GENUS
#cd ${PROJECT_DIR}/backend/synthesis/work

## apenas o programa
#genus -abort_on_error -lic_startup Genus_Synthesis -lic_startup_options Genus_Physical_Opt -log genus -overwrite

## programa e carrega script para síntese automatizada
#genus -abort_on_error -lic_startup Genus_Synthesis -lic_startup_options Genus_Physical_Opt -log genus -overwrite -files "${SCRIPTS_DIR}/${DESIGNS}.tcl" -no_gui
