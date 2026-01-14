#!/bin/bash

# Function to clean generated files
clean_files() {
    local folder_name="$1"
    
    echo "=========================================="
    echo "Cleaning generated files in folder: $folder_name"
    echo "=========================================="
    
    # Check if folder exists
    if [ ! -d "./$folder_name" ]; then
        echo "Error: no such folder '$folder_name'"
        exit 1
    fi
    
    # Find and remove all generated files in the specified folder
    find "./$folder_name" -maxdepth 1 -type f \( -name "*.s" -o -name "*_modifier.s" -o -name "*.o" -o -name "*.out" -o -name "*.map" \) -print -delete
    
    echo "Cleanup completed!"
    echo "=========================================="
}

# Check if clean option is provided
if [ "$1" == "--clean" ] || [ "$1" == "-c" ]; then
    if [ $# -lt 2 ]; then
        echo "Error: Please specify folder name for cleanup"
        echo "Usage: $0 --clean <folder_name>"
        echo "Example: $0 --clean DF_attack_local"
        exit 1
    fi
    clean_files "$2"
    exit 0
fi

# Check if .c file argument is provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 <c_file>"
    echo "       $0 --clean <folder_name> | -c <folder_name>  (clean generated files in folder)"
    echo "Example: $0 DF_attack_local.c"
    echo "         $0 --clean DF_attack_local"
    exit 1
fi

# Get input .c file name
C_FILE="$1"

# Check if file exists
if [ ! -f "$C_FILE" ]; then
    echo "Error: File '$C_FILE' does not exist"
    exit 1
fi

# Extract filename without extension
BASENAME="${C_FILE%.c}"

# Define filename variables
S_FILE="${BASENAME}.s"
S_MODIFIED="${BASENAME}_modifier.s"
O_FILE="${BASENAME}.o"
OUT_FILE="${BASENAME}.out"
MAP_FILE="${BASENAME}.map"

# Set toolchain paths
GCC_BIN="/home/lee/0411PISTIS_modified/toolchain/compiler/msp430-gcc-9.2.0.50_linux64_original/bin/msp430-elf-gcc-9.2.0"
INCLUDE_GCC="/home/lee/0411PISTIS_modified/toolchain/compiler/include_gcc"
INCLUDE_ELF="/home/lee/0411PISTIS_modified/toolchain/compiler/msp430-gcc-9.2.0.50_linux64_original/msp430-elf/include"
LINKER_SCRIPT="${INCLUDE_GCC}/msp430f5529.ld"

# Set script paths (can be modified as needed)
MODIFIER_SCRIPT="python3 ./modifier.py" #python3 /path/to/modifier.py
SYMBOLIC_EXE_SCRIPT="python3 ./symbolic_exe.py" #python3 /path/to/symbolic_exe.py
DATABASE_OUTPUT="./database-DF.txt" #/path/to/output/database-DF.txt

echo "=========================================="
echo "Starting compilation and analysis process"
echo "Source file: $C_FILE"
echo "=========================================="

# Step 1: Compile .c to .s assembly file
echo "[1/5] Compiling $C_FILE to assembly file $S_FILE ..."
$GCC_BIN -c -mmcu=msp430f5529 -mhwmult=f5series \
    -I"$INCLUDE_GCC" -I"." -I"$INCLUDE_ELF" \
    -O3 -w -mlarge -mcode-region=none -mdata-region=none \
    -ffixed-R4 -ffixed-R5 -ffixed-R6 -ffixed-R8 -fno-function-cse \
    -S -o"$S_FILE" "$C_FILE"

if [ $? -ne 0 ]; then
    echo "Error: Compilation to assembly file failed"
    exit 1
fi

# Step 2: Modify assembly file using modifier.py
echo "[2/5] Modifying assembly file $S_FILE -> $S_MODIFIED ..."
$MODIFIER_SCRIPT "$S_FILE" "$S_MODIFIED"

if [ $? -ne 0 ]; then
    echo "Error: Assembly file modification failed"
    exit 1
fi

# Step 3: Compile modified assembly file to object file
echo "[3/5] Compiling $S_MODIFIED to object file $O_FILE ..."
$GCC_BIN -c -mmcu=msp430f5529 -mhwmult=f5series \
    -I"$INCLUDE_GCC" -I"." -I"$INCLUDE_ELF" \
    -O3 -w -mlarge -mcode-region=none -mdata-region=none \
    -ffixed-R4 -ffixed-R5 -ffixed-R6 -ffixed-R8 -fno-function-cse \
    -o"$O_FILE" "$S_MODIFIED"

if [ $? -ne 0 ]; then
    echo "Error: Object file compilation failed"
    exit 1
fi

# Step 4: Link to generate executable file
echo "[4/5] Linking to generate executable $OUT_FILE ..."
$GCC_BIN -mhwmult=f5series -mmcu=msp430f5529 -O3 -w \
    -mcode-region=none -mdata-region=none -mlarge \
    -T"$LINKER_SCRIPT" -Wl,-Map,"$MAP_FILE" \
    -L"$INCLUDE_GCC" -Wl,--no-relax \
    -Wl,--disable-sec-transformation -Wl,--allow-multiple-definition \
    -o"$OUT_FILE" "$O_FILE" -lgcc -lc -lm

if [ $? -ne 0 ]; then
    echo "Error: Linking failed"
    exit 1
fi

# Step 5: Symbolic execution analysis
echo "[5/5] Running symbolic analysis on $OUT_FILE ..."
$SYMBOLIC_EXE_SCRIPT "$OUT_FILE" --output "$DATABASE_OUTPUT"

if [ $? -ne 0 ]; then
    echo "Error: Symbolic execution analysis failed"
    exit 1
fi

echo "=========================================="
echo "Compilation and analysis completed!"
echo "Generated files:"
echo "  - Assembly file: $S_FILE"
echo "  - Modified assembly: $S_MODIFIED"
echo "  - Object file: $O_FILE"
echo "  - Executable file: $OUT_FILE"
echo "  - Map file: $MAP_FILE"
echo "  - Analysis result: $DATABASE_OUTPUT"
echo "=========================================="

