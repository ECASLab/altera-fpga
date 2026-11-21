# BCD2SEVENSEG Pre-Synthesis Simulation Script for Questa
# This script compiles and runs RTL simulation of the BCD to Seven-Segment Decoder

# Set project name
set project_name "bcd2sevenseg"
set work_lib "work"

# Create the work library if it does not exist
if {![file exists $work_lib]} {
    vlib $work_lib
}

vmap work $work_lib

puts "\n=========================================="
puts "BCD2SEVENSEG Pre-Synthesis RTL Simulation"
puts "=========================================="
puts "Library: $work_lib"
puts "\n"

# Compile RTL design files in dependency order
puts "Compiling RTL modules..."
vlog -sv -work $work_lib +incdir+. bin2bcd.sv
vlog -sv -work $work_lib +incdir+. sevenseg_deco.sv
vlog -sv -work $work_lib +incdir+. bcd2sevenseg.sv

# Compile testbench
puts "Compiling testbench..."
vlog -sv -work $work_lib +incdir+. bcd2sevenseg_tb.sv

puts "\nStarting simulation...\n"

# Start simulation with optimizations for combinational logic analysis
# -t 1ps: time resolution for accurate timing
# -L: search library
# -voptargs="+acc": enables access to all signals for probing
vsim -t 1ps -onfinish stop \
     -L $work_lib \
     -voptargs="+acc +noopt" \
     -wlf ${project_name}_tb.wlf \
     work.${project_name}_tb

# Record signals in the WLF before running the testbench.
log -r /*

# Run simulation until completion (until $finish is called)
run -all

# Generate report
puts "\n=========================================="
puts "Simulation completed"
puts "=========================================="
puts "Waveform file: ${project_name}_tb.wlf"
puts "To view waveform: vsim -view ${project_name}_tb.wlf"
puts ""

# Exit simulation
quit -force
