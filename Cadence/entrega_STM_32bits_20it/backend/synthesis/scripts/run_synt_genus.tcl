
export DESIGNS="cordic_param";# put here the name of current design
export ROOT="cordic_param"
export USER=aluno16 ;# put here YOUR user name at this machine
export PROJECT_DIR=/prj/ci/workarea/${USER}/projetos/${ROOT}
export BACKEND_DIR=${PROJECT_DIR}/backend
export SCRIPTS_DIR=${BACKEND_DIR}/synthesis/scripts
export TECH_DIR=/pdk/gpdk045 ;# technology dependent
export HDL_NAME=${DESIGNS}

## Para executar o Genus
cd ${PROJECT_DIR}/frontend
/tools/cadence/PVS251/bin/tclsh "${SCRIPTS_DIR}/config_project.tcl" || exit 1
source "${SCRIPTS_DIR}/cordic_sim.env" || exit 1

export WIDTH="${FP_WIDTH}"
export ITERATIONS="${ITERATIONS}"
export PIPELINE_MODE="${PIPELINED}"

echo "Configuração Genus:"
echo "WIDTH         = ${WIDTH}"
echo "ITERATIONS    = ${ITERATIONS}"
echo "PIPELINE_MODE = ${PIPELINE_MODE}"

## programa e carrega script para síntese automatizada
genus -abort_on_error -lic_startup Genus_Synthesis -lic_startup_options Genus_Physical_Opt -log genus -overwrite -files "${SCRIPTS_DIR}/${DESIGNS}.tcl" -no_gui
