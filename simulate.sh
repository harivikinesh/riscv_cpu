#!/bin/sh

# Check if argument is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <verilog_directory> [testbench_file]"
    echo "Example: $0 components test/tb_pl.v"
    echo "This will find all .v files in the directory and subdirectories, compile with iverilog, and simulate"
    exit 1
fi

# Check if the directory exists
if [ ! -d "$1" ]; then
    echo "Directory $1 not found!"
    exit 1
fi

verilog_dir=$1
testbench=${2:-""}

# Normalize testbench path if provided
if [ -n "$testbench" ]; then
    if [ ! -f "$testbench" ]; then
        echo "Testbench file $testbench not found!"
        exit 1
    fi
    # Get the real path to avoid duplicates
    testbench_real=$(realpath "$testbench" 2>/dev/null || readlink -f "$testbench" 2>/dev/null || echo "$testbench")
fi

# Find all Verilog files in directory and subdirectories
verilog_files=$(find "$verilog_dir" -name "*.v" -type f | while read -r file; do
    file_real=$(realpath "$file" 2>/dev/null || readlink -f "$file" 2>/dev/null || echo "$file")
    # Exclude testbench if it matches
    if [ -z "$testbench_real" ] || [ "$file_real" != "$testbench_real" ]; then
        echo "$file"
    fi
done)

if [ -z "$verilog_files" ]; then
    echo "No Verilog files found in $verilog_dir"
    exit 1
fi

# Count the files
file_count=$(echo "$verilog_files" | wc -l | tr -d ' ')
echo "Found $file_count Verilog file(s) in $verilog_dir"

# Add testbench if provided
if [ -n "$testbench" ]; then
    echo "Using testbench: $testbench"
    all_files="$verilog_files $testbench"
else
    all_files="$verilog_files"
fi

# Extract output name from directory
output_name=$(basename "$verilog_dir")_TB

echo "Compiling design..."
iverilog -o ${output_name} $all_files

if [ $? -eq 0 ]; then
    echo "Compilation successful. Running simulation..."
    vvp ${output_name}
    # gtkwave $verilog_dir/dump.vcd
    rm ${output_name}
else
    echo "Compilation failed!"
    exit 1
fi