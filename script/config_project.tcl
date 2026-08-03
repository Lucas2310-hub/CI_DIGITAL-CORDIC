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

# Diretório do script
set SCRIPT_DIR [file dirname [file normalize [info script]]]

# Diretório de saída
set OUTPUT_DIR [file join $SCRIPT_DIR "generated"]

# Garante que o diretório exista
file mkdir $OUTPUT_DIR

# Geração dos arquivos
source [file join $SCRIPT_DIR "update_package.tcl"]
source [file join $SCRIPT_DIR "generate_cordic_memory.tcl"]