#!/bin/sh

# Check if argument is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <top_level_module_name> <testbench_module_name>"
    echo "Example: $0 and_gate and_gate_tb"
    echo "This will synthesize using iverilog and simulate the design using gtkwave"
    exit 1
fi

# Check if the source file exists
if [ ! -f "$1" ]; then
    echo "Source file $1 not found!"
    exit 1
fi

if [ ! -f "$2" ]; then
    echo "Testbench file $2 not found!"
    exit 1
fi

design=$1
test=$2

echo "Testing:" ${design}
iverilog -o ${design}_TB ${design} ${test}

if [ $? -eq 0 ]; then
    echo "Simulation successful. Launching gtkwave..."
    vvp ${design}_TB
    # gtkwave ${design}.vcd
    rm ${design}_TB
else
    echo "Simulation failed!"
    exit 1
fi