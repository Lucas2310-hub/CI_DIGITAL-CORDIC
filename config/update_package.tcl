#----------------------------------------------------------
# update_package.tcl
#
# Gera:
#   project_config_pkg.vhd
#----------------------------------------------------------

set fp [open "$OUTPUT_DIR/project_config_pkg.vhd" "w"]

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
puts $fp "        INT_WIDTH  => $IW,"
puts $fp "        FRAC_WIDTH => $FW,"
puts $fp "        ITERATIONS => $ITERATIONS,"
puts -nonewline $fp "        PIPELINED  => "

if {$PIPELINED} {
    puts $fp "true"
} else {
    puts $fp "false"
}

puts $fp "    );"
puts $fp ""
puts $fp "end package;"
puts $fp ""
puts $fp "package body project_config_pkg is"
puts $fp "end package body;"

close $fp