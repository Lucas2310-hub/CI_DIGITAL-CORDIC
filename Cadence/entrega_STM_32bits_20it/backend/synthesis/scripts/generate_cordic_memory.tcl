#!/usr/bin/env tclsh

# --------------------------------------------------------
# Configuracao
# --------------------------------------------------------
# Os parâmetros devem vir de config_project.tcl.
foreach parameter {FP_WIDTH IW FW ITERATIONS OUTPUT_DIR} {
    if {![info exists $parameter]} {
        error "Parâmetro obrigatório não definido: $parameter"
    }
}

if {$FP_WIDTH != ($IW + $FW)} {
    error "Configuração inválida: FP_WIDTH deve ser IW + FW."
}

# Limites definidos pela arquitetura VHDL atual.
if {$FP_WIDTH < 12 || $FP_WIDTH > 32} {
    error "FP_WIDTH deve estar entre 12 e 32."
}

if {$ITERATIONS < 7 || $ITERATIONS > 20} {
    error "ITERATIONS deve estar entre 7 e 20."
}

set IT_WIDTH 5
set IT_MSB [expr {$IT_WIDTH - 1}]
set FP_MSB [expr {$FP_WIDTH - 1}]


# --------------------------------------------------------
# Funcao hiperbólica
# --------------------------------------------------------

proc atanh {iteration} {
    set atgh {
    0.549306144334055
    0.255412811882995
    0.125657214140453
    0.062581571477003
    0.031260178490667
    0.0156262717520522
    0.00781265895154042
    0.00390626986839683
    0.00195312748353255
    0.000976562810441036
    0.000488281288805113
    0.000244140629850639
    0.00012207031310633
    6.10351563257912e-005
    3.05175781344739e-005
    1.52587890636842e-005
    7.62939453139803e-006
    3.8146972656435e-006
    1.90734863281481e-006
    9.53674316406539e-007
    4.76837158203161e-007
    2.38418579101567e-007
    1.19209289550782e-007
    5.96046447753907e-008
    2.98023223876953e-008
    1.49011611938477e-008
    7.45058059692383e-009
    3.72529029846191e-009
    1.86264514923096e-009
    9.31322574615479e-010
    4.65661287307739e-010
    2.3283064365387e-010
    1.16415321826935e-010
    5.82076609134674e-011
    2.91038304567337e-011
    1.45519152283669e-011
    7.27595761418343e-012
    3.63797880709171e-012
    1.81898940354586e-012
    9.09494701772928e-013
    }
    return [lindex $atgh [expr {$iteration - 1}]]
}

# --------------------------------------------------------
# Funcao sigma
# --------------------------------------------------------

proc sigma_hyperbolic {iteration} {
    return [atanh $iteration]
}

proc sigma_trigonometric {iteration} {
    return [expr {atan(pow(2.0, -$iteration))}]
}

# --------------------------------------------------------
# Conversões numéricas
# --------------------------------------------------------

proc quantize_sigma {value} {
    global FW

    # Truncamento coerente com a tabela do pipeline.
    return [expr {int($value * pow(2.0, $FW))}]
}

proc signed_to_bin {width value} {
    set min_value [expr {-(1 << ($width - 1))}]
    set max_value [expr {(1 << ($width - 1)) - 1}]

    if {$value < $min_value || $value > $max_value} {
        error "Valor $value fora do intervalo signed de $width bits."
    }

    if {$value < 0} {
        set value [expr {(1 << $width) + $value}]
    }

    set bits ""

    for {set bit [expr {$width - 1}]} {$bit >= 0} {incr bit -1} {
        append bits [expr {($value >> $bit) & 1}]
    }

    return $bits
}

proc unsigned_to_bin {width value} {
    set max_value [expr {(1 << $width) - 1}]

    if {$value < 0 || $value > $max_value} {
        error "Valor $value fora do intervalo unsigned de $width bits."
    }

    set bits ""

    for {set bit [expr {$width - 1}]} {$bit >= 0} {incr bit -1} {
        append bits [expr {($value >> $bit) & 1}]
    }

    return $bits
}

# --------------------------------------------------------
# Emite uma ROM VHDL.
# --------------------------------------------------------

proc write_memory {output_file entity_name sigma_function} {
    global FP_WIDTH ITERATIONS IT_WIDTH IT_MSB FP_MSB

    if {[file exists $output_file]} {
        puts "Aviso: $output_file será sobrescrito."
    }

    set fp [open $output_file w]

    puts $fp "library IEEE;"
    puts $fp "use IEEE.STD_LOGIC_1164.ALL;"
    puts $fp "use IEEE.NUMERIC_STD.ALL;"
    puts $fp ""
    puts $fp "entity $entity_name is"
    puts $fp "    Port( iteration : in STD_LOGIC_VECTOR ($IT_MSB downto 0);"
    puts $fp "          sigma : out SIGNED ($FP_MSB downto 0));"
    puts $fp "end $entity_name;"
    puts $fp ""
    puts $fp "architecture Behavioral of $entity_name is"
    puts $fp "begin"
    puts $fp ""
    puts $fp "  process(iteration)"
    puts $fp "  begin"
    puts $fp "    if iteration = \"[unsigned_to_bin $IT_WIDTH 0]\" then"
    if {$sigma_function eq "sigma_hyperbolic"} {
        puts $fp "      sigma <= (others => '0');"
    } elseif {$sigma_function eq "sigma_trigonometric"} {
        set sigma_real [{*}$sigma_function 0.0]
        set sigma_fixed [quantize_sigma $sigma_real]
        set sigma_bin [signed_to_bin $FP_WIDTH $sigma_fixed]
        puts $fp "      sigma <= \"$sigma_bin\";"
    } else {
        error "Função sigma desconhecida: $sigma_function"
    }

    # Gera as iterações 1 até ITERATIONS, inclusive.
    for {set iteration 1} {$iteration <= $ITERATIONS} {incr iteration} {
        set sigma_real      [{*}$sigma_function $iteration]
        set sigma_fixed     [quantize_sigma $sigma_real]
        set sigma_bin       [signed_to_bin $FP_WIDTH $sigma_fixed]
        set iteration_bin   [unsigned_to_bin $IT_WIDTH $iteration]

        puts $fp "    elsif iteration = \"$iteration_bin\" then"
        puts $fp "      sigma <= \"$sigma_bin\";"
    }

    puts $fp "    else"
    puts $fp "      sigma <= (others => '0');"
    puts $fp "    end if;"
    puts $fp "  end process;"
    puts $fp ""
    puts $fp "end Behavioral;"

    close $fp

    puts "Arquivo $output_file gerado com sucesso."
}

# --------------------------------------------------------
# Geração das memórias usadas por cordic_memory.vhd.
# --------------------------------------------------------

write_memory \
    [file join $OUTPUT_DIR "cordic_memory_hiperbolic.vhd"] \
    "cordic_memory_hiperbolic" \
    "sigma_hyperbolic"

write_memory \
    [file join $OUTPUT_DIR "cordic_memory_trigon.vhd"] \
    "cordic_memory_trigon" \
    "sigma_trigonometric"
