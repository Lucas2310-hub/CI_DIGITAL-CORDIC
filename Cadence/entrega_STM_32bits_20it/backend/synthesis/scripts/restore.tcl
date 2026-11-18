
# XM-Sim Command File
# TOOL:	xmsim(64)	23.09-s013
#
#
# You can restore this configuration with:
#
#      xrun -64bit -uvm -sv soma_if.sv soma.sv top_tb.sv -f files.f -access +rwc -input restore.tcl
#

set tcl_prompt1 {puts -nonewline "xcelium> "}
set tcl_prompt2 {puts -nonewline "> "}
set vlog_format %h
set vhdl_format %v
set real_precision 6
set display_unit auto
set time_unit module
set heap_garbage_size -200
set heap_garbage_time 0
set assert_report_level note
set assert_stop_level error
set autoscope yes
set assert_1164_warnings yes
set pack_assert_off {}
set severity_pack_assert_off {note warning}
set assert_output_stop_level failed
set tcl_debug_level 0
set relax_path_name 1
set vhdl_vcdmap XX01ZX01X
set intovf_severity_level ERROR
set probe_screen_format 0
set rangecnst_severity_level ERROR
set textio_severity_level ERROR
set vital_timing_checks_on 1
set vlog_code_show_force 0
set assert_count_attempts 1
set tcl_all64 false
set tcl_runerror_exit false
set assert_report_incompletes 0
set show_force 1
set force_reset_by_reinvoke 0
set tcl_relaxed_literal 0
set probe_exclude_patterns {}
set probe_packed_limit 4k
set probe_unpacked_limit 16k
set assert_internal_msg no
set svseed 1
set assert_reporting_mode 0
set vcd_compact_mode 0
set vhdl_forgen_loopindex_enum_pos 0
set tcl_sigval_prefix {#}
alias . run
alias indago verisium
alias quit exit
stop -create -name Randomize -randomize
database -open -shm -into waves.shm waves -default
probe -create -database waves top_tb.s_if0.DUT.a top_tb.s_if0.DUT.b top_tb.s_if0.DUT.carry_o top_tb.s_if0.DUT.clk top_tb.s_if0.DUT.result top_tb.s_if0.DUT.rst_n top_tb.s_if0.TB.clk top_tb.s_if0.tb_cb.a top_tb.s_if0.tb_cb.b top_tb.s_if0.tb_cb.carry_o top_tb.s_if0.tb_cb.result
probe -create -database waves \$uvm:{uvm_test_top.env.agent.monitor}.vif -all -depth  2
probe -create -database waves \$uvm:{uvm_test_top.env.agent.monitor}.vif.tb_cb.result \$uvm:{uvm_test_top.env.agent.monitor}.vif.tb_cb.a \$uvm:{uvm_test_top.env.agent.monitor}.vif.tb_cb.b \$uvm:{uvm_test_top.env.agent.monitor}.vif.tb_cb.carry_o

simvision -input restore.tcl.svcf
