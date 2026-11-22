# Cadence Modus
#   Cadence(R) Modus(TM) DFT Software Solution, Version 25.12-s004_1, built Jan 28 2026 (linux26_64)
#   Date: Saturday, November 21, 2026
set_db workdir /prj/ci/workarea/aluno16/projetos/cordic_param/backend/synthesis/deliverables
source /prj/ci/workarea/aluno16/projetos/cordic_param/backend/synthesis/scripts/modus_flow.tcl
create_scanchain_tests -workdir ${DEV_DIR} -testmode FULLSCAN -experiment ${ELAB_NAME}_scan
write_vectors \
  -workdir ${DEV_DIR} \
  -testmode FULLSCAN \
  -inexperiment ${ELAB_NAME}_scan \
  -language verilog \
  -scanformat serial \
  -outputfilename ${ELAB_NAME}_scan_vectors.v
