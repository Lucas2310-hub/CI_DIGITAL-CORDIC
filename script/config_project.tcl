# config_project.tcl

# ======================================================
# Configuração do IP
# ======================================================

set FP_WIDTH    32
set IW             4
set ITERATIONS    20

set PIPELINED      1

set LUT_FILE "./sigma_table.mem"

# Valores derivados
set FW [expr {$FP_WIDTH - $IW}]

# Diretório do script
set SCRIPT_DIR $::env(SCRIPTS_DIR)

# Diretório de saída
set OUTPUT_DIR [pwd]

# Geração dos arquivos
source [file join $SCRIPT_DIR "update_package.tcl"]
source [file join $SCRIPT_DIR "generate_cordic_memory.tcl"]

# Definição dos parâmetros de simulação
set DEFINE [list \
    -define "WIDTH=$FP_WIDTH" \
    -define "ITERATIONS=$ITERATIONS" \
    -define "PIPELINE_MODE=$PIPELINED" \
]

set PLUSARGS [list \
    "+IW=$IW" \
    "+FW=$FW" \
    "+CORDIC_MODE=0" \
    "+NUM_TRANSACTIONS=100" \
    "+MIXED_MODES=0" \
]

# Comando bash para execução de xrun
set fp [open [file join $SCRIPT_DIR "cordic_sim.env"] "w"]

puts $fp "FP_WIDTH=$FP_WIDTH"
puts $fp "IW=$IW"
puts $fp "FW=$FW"
puts $fp "ITERATIONS=$ITERATIONS"
puts $fp "PIPELINED=$PIPELINED"

close $fp