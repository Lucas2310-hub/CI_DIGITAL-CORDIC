#!/usr/bin/env tclsh

# --------------------------------------------------------
# Configuracao
# --------------------------------------------------------

set IW 4
set FW 28
set ITERATIONS 20
set IT_WIDTH 5
set IT_MSB [expr {$IT_WIDTH - 1}]
set S_FUNCTION 1
set FP_WIDTH [expr {$IW + $FW}]
set FP_MSB [expr {$FP_WIDTH - 1}]


# --------------------------------------------------------
# Funcao trigonométrica
# --------------------------------------------------------



# --------------------------------------------------------
# Funcao hiperbólica
# --------------------------------------------------------

proc atanh {x} {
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
    return [lindex $atgh $x]
}

# --------------------------------------------------------
# Funcao sigma
# --------------------------------------------------------

proc sigma {x S_FUNCTION} {
    if {$S_FUNCTION == 0} {
        return [atanh $x]
    } else {
        return [expr {atan(pow(2,-$x))}]
    }
}

# --------------------------------------------------------
# Conversao ponto fixo -> binario
# Equivalente aproximado da funcao fix2bin do Octave
#
# Ajuste conforme sua implementacao original.
# --------------------------------------------------------

proc fix2bin {IW FW value} {

    set FP_WIDTH [expr {$IW + $FW}]

    set scale [expr {pow(2,$FW)}]
    set fixed [expr {round($value * $scale)}]

    # complemento de dois
    if {$fixed < 0} {
        set fixed [expr {(1 << $FP_WIDTH) + $fixed}]
    }

    set bin ""

    for {set i [expr {$FP_WIDTH-1}]} {$i >= 0} {incr i -1} {
        append bin [expr {($fixed >> $i) & 1}]
    }

    return $bin
}

# --------------------------------------------------------
# Gera vetor x e sigma(x)
# --------------------------------------------------------

set x_list {}
set sig_list {}

lappend x_list 0
lappend sig_list 0
for {set x 1} {$x <= $ITERATIONS-1} {incr x} {
    lappend x_list $x
    lappend sig_list [sigma $x $S_FUNCTION]
}

# --------------------------------------------------------
# Cria arquivo VHDL
# --------------------------------------------------------

set fp [open "cordic_memory.vhd" w]

puts $fp "library IEEE;"
puts $fp "use IEEE.STD_LOGIC_1164.ALL;"
puts $fp "use IEEE.NUMERIC_STD.ALL;"
puts $fp ""
puts $fp "entity cordic_memory is"
puts $fp "    Port( iteracao : in STD_LOGIC_VECTOR ($IT_MSB downto 0);"
puts $fp "          saida : out STD_LOGIC_VECTOR ($FP_MSB downto 0));"
puts $fp "end cordic_memory;"
puts $fp ""
puts $fp "architecture Behavioral of cordic_memory is"
puts $fp ""
puts $fp "begin"
puts $fp ""
puts $fp "  process(iteracao)"
puts $fp "  begin"

set first_x [lindex $x_list 0]
set last_index [expr {[llength $x_list] - 1}]
set last_x [lindex $x_list $last_index]

puts $fp "    if unsigned(iteracao) = \"[fix2bin $IT_WIDTH 0 0]\" then"
puts $fp "      saida <= (others => '0');"

for {set i 1} {$i <= $last_index} {incr i} {

    set x [lindex $x_list $i]
    set sig [lindex $sig_list $i]

    puts $fp "    elsif unsigned(iteracao) = \"[fix2bin $IT_WIDTH 0 $x]\" then"

    puts $fp "      saida <= \"[fix2bin $IW $FW $sig]\";"
}

puts $fp "    else"
puts $fp "      saida <= (others => '0');"
puts $fp "    end if;"
puts $fp "  end process;"
puts $fp ""
puts $fp "end behavioral;"

close $fp

puts "Arquivo cordic_memory.vhd gerado com sucesso."