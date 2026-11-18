
export DESIGNS="cordic_param";# put here the name of current design
export ROOT="cordic_param"
export USER=aluno16 ;# put here YOUR user name at this machine
export PROJECT_DIR=/prj/ci/workarea/${USER}/projetos/${ROOT}
export BACKEND_DIR=${PROJECT_DIR}/backend
export SCRIPTS_DIR=${BACKEND_DIR}/synthesis/scripts
export TECH_DIR=/pdk/gpdk045 ;# technology dependent
export HDL_NAME=${DESIGNS}

## Para executar o XCELIUM
cd ${PROJECT_DIR}/frontend/uvm_pos_sintese

source "${SCRIPTS_DIR}/cordic_sim.env" || exit 1

export WIDTH="${FP_WIDTH}"	
export ITERATIONS="${ITERATIONS}"
export PIPELINE_MODE="${PIPELINED}"

echo "Configuração Genus:"	
echo "WIDTH         = ${WIDTH}"
echo "ITERATIONS    = ${ITERATIONS}"
echo "PIPELINE_MODE = ${PIPELINE_MODE}"

####System Verilog####
xrun -64bit -v200x -v93 -uvm ${TECH_DIR}/gsclib045_all_v4.7/gsclib045/verilog/slow_vdd1v0_basicCells.v ${PROJECT_DIR}/backend/synthesis/deliverables/${DESIGNS}.v -sv -f ${SCRIPTS_DIR}/files.f -access +rwc -input ${SCRIPTS_DIR}/restore.tcl \
-define WIDTH=${WIDTH} -define ITERATIONS=${ITERATIONS} -define PIPELINE_MODE=${PIPELINE_MODE} \
+IW=${IW} +FW=${FW} +NUM_TRANSACTIONS=1000 +MIXED_MODES=1
