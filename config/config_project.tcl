# config_project.tcl

# ======================================================
# Configuração do IP
# ======================================================

set FP_WIDTH    32
set IW             4
set ITERATIONS    20

set PIPELINED      1
set ROUND_MODE    "TRUNCATE"

set S_FUNCTION     1
set LUT_FILE "./sigma_table.mem"

# Valores derivados
set FW [expr {$FP_WIDTH - $IW}]

# Diretório de saída
set OUTPUT_DIR "./generated"

# Geração dos arquivos
source update_package.tcl
source generate_memory.tcl