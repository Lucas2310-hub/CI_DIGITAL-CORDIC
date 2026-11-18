#----------------------------------------------------------
# update_package.tcl
#
# Gera:
#   project_config_pkg.vhd
#----------------------------------------------------------

set output_file [file join $OUTPUT_DIR "project_config_pkg.vhd"]

if {[file exists $output_file]} {
    puts "Aviso: $output_file sera sobrescrito."
}

set fp [open $output_file "w"]

puts $fp "library ieee;"
puts $fp "use ieee.std_logic_1164.all;"
puts $fp ""
puts $fp "library work;"
puts $fp "use work.cordic_pkg.all;"
puts $fp ""
puts $fp "package project_config_pkg is"
puts $fp ""

puts $fp "    ------------------------------------------------------------------"
puts $fp "    -- Arquivo gerado automaticamente."
puts $fp "    -- NÃO EDITE MANUALMENTE."
puts $fp "    ------------------------------------------------------------------"
puts $fp ""

puts $fp "    constant CFG : t_cordic_consts := ("
puts $fp "        DATA_WIDTH => $FP_WIDTH,"
puts $fp "        INT_BITS  => $IW,"
puts $fp "        FRAC_BITS => $FW,"
puts $fp "        ITERATIONS => $ITERATIONS,"
if {$PIPELINED} {
    puts $fp "        PIPELINED => TRUE"
} else {
    puts $fp "        PIPELINED => FALSE"
}

puts $fp "    );"
puts $fp ""
puts $fp "end package;"
puts $fp ""
puts $fp "package body project_config_pkg is"
puts $fp "end package body;"

close $fp
