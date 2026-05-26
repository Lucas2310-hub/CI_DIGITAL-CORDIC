#!/usr/bin/env tclsh

# --------------------------------------------------------
# Configuracao
# --------------------------------------------------------

set IW 4
set FW 28

# --------------------------------------------------------
# Funcao sigmoidal
# --------------------------------------------------------

proc sigmoid {x} {
    return [expr {1.0 / (1.0 + exp(-$x))}]
}

# --------------------------------------------------------
# Conversao ponto fixo -> binario
# Equivalente aproximado da funcao fix2bin do Octave
#
# Ajuste conforme sua implementacao original.
# --------------------------------------------------------

proc fix2bin {IW FW value} {

    set width [expr {$IW + $FW}]

    set scale [expr {pow(2,$FW)}]
    set fixed [expr {round($value * $scale)}]

    # complemento de dois
    if {$fixed < 0} {
        set fixed [expr {(1 << $width) + $fixed}]
    }

    set bin ""

    for {set i [expr {$width-1}]} {$i >= 0} {incr i -1} {
        append bin [expr {($fixed >> $i) & 1}]
    }

    return $bin
}

# --------------------------------------------------------
# Gera vetor x e sigmoid(x)
# --------------------------------------------------------

set x_list {}
set sig_list {}

for {set x -10.0} {$x <= 10.0001} {set x [expr {$x + 0.1}]} {
    lappend x_list $x
    lappend sig_list [sigmoid $x]
}

# --------------------------------------------------------
# Cria arquivo VHDL
# --------------------------------------------------------

set fp [open "sigmoid.vhd" w]

puts $fp "library IEEE;"
puts $fp "use IEEE.STD_LOGIC_1164.ALL;"
puts $fp "use IEEE.NUMERIC_STD.ALL;"
puts $fp "use work.rnapack.all;"
puts $fp ""
puts $fp "entity sigmoid is"
puts $fp "    Port( phi : in STD_LOGIC_VECTOR (FP_WIDTH-1 downto 0);"
puts $fp "          saida : out STD_LOGIC_VECTOR (FP_WIDTH-1 downto 0));"
puts $fp "end sigmoid;"
puts $fp ""
puts $fp "architecture Behavioral of sigmoid is"
puts $fp ""
puts $fp "begin"
puts $fp ""
puts $fp "  process(phi)"
puts $fp "  begin"

set first_x [lindex $x_list 0]

puts $fp "    if signed(phi) < \"[fix2bin $IW $FW $first_x]\" then"
puts $fp "      saida <= Zero;"

set last_index [expr {[llength $x_list] - 2}]

for {set i 0} {$i <= $last_index} {incr i} {

    set x [lindex $x_list $i]
    set sig [lindex $sig_list $i]

    if {$x < 0} {
        puts $fp "    elsif signed(phi) <= \"[fix2bin $IW $FW $x]\" then"
    } else {
        puts $fp "    elsif unsigned(phi) <= \"[fix2bin $IW $FW $x]\" then"
    }

    puts $fp "      saida <= \"[fix2bin $IW $FW $sig]\";"
}

puts $fp "    else"
puts $fp "      saida <= \"[fix2bin $IW $FW 1.0]\";"
puts $fp "    end if;"
puts $fp "  end process;"
puts $fp ""
puts $fp "end behavioral;"

close $fp

puts "Arquivo sigmoid.vhd gerado com sucesso."