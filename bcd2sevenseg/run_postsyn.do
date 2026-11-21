# Functional gate-level simulation; run from the project directory:
# vsim -c -do run_postsyn.do
# QUARTUS_ROOTDIR must point to the Quartus installation's quartus directory.

onerror {quit -force -code 1}

set project_dir [pwd]
set netlist [file join $project_dir simulation questa bcd2sevenseg.svo]
set testbench [file join $project_dir bcd2sevenseg_tb.sv]

if {![info exists env(QUARTUS_ROOTDIR)]} {
    error "Set QUARTUS_ROOTDIR to the Quartus installation directory."
}
set atoms [file join $env(QUARTUS_ROOTDIR) eda sim_lib cyclonev_atoms.v]
foreach source [list $netlist $testbench $atoms] {
    if {![file isfile $source]} {
        error "Required simulation file not found: $source"
    }
}

# Keep the gate-level library and waveforms separate from the RTL run.
file mkdir [file join $project_dir gls_sim]
cd [file join $project_dir gls_sim]
if {![file exists gls_work]} {
    vlib gls_work
}
vmap gls_work gls_work

puts "\n=========================================="
puts "BCD2SEVENSEG Post-Synthesis Gate-Level Simulation"
puts "=========================================="
puts "Library: gls_work"
puts "\n"

puts "\nCompiling Cyclone V models and functional netlist...\n"
vlog -work gls_work $atoms
vlog -sv -work gls_work $netlist

puts "\nCompiling testbench...\n"
vlog -sv -work gls_work $testbench

puts "\nStarting simulation...\n"
vsim -t 1ps -onfinish stop -voptargs=+acc -wlf bcd2sevenseg_gls.wlf gls_work.bcd2sevenseg_tb
log -r /*
run -all

set tested [examine -radix decimal sim:/bcd2sevenseg_tb/test_count]
set failed [examine -radix decimal sim:/bcd2sevenseg_tb/fail_count]
if {$tested != 1024 || $failed != 0} {
    error "Gate-level simulation failed: $failed failures in $tested tests."
}
puts "Gate-level simulation passed: $tested tests."
puts "\n=========================================="
puts "Simulation completed"
puts "=========================================="
puts {Waveform file: gls_sim\bcd2sevenseg_gls.wlf}
puts {From the project directory: vsim -view .\gls_sim\bcd2sevenseg_gls.wlf}
puts ""
quit -force -code 0
