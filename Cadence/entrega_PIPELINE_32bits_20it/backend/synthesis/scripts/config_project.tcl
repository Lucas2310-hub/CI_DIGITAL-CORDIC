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

# Comando bash para execução de xrun
set fp [open [file join $SCRIPT_DIR "cordic_sim.env"] "w"]

puts $fp "FP_WIDTH=$FP_WIDTH"
puts $fp "IW=$IW"
puts $fp "FW=$FW"
puts $fp "ITERATIONS=$ITERATIONS"
puts $fp "PIPELINED=$PIPELINED"

close $fp
