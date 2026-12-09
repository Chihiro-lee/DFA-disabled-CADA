# CADA symbolic execution

See [USAGE.md](USAGE.md) for commands, output formats and metric definitions.

| Task | Entry point |
|---|---|
| Collect an input set | Original Clang -> KLEE -> `ktest-tool` commands in `clang_app/` |
| Collect variable valid ranges | `python3 data_value_symbolic_exe.py your_program.out` |
| Original range-command alias | `python3 symbolic_exe.py your_program.out` |
| Collect write counts | `python3 write_count_symbolic.py your_program.out` |
| Measure KLEE coverage | `clang_app/coverage.cmd` |
| Measure angr coverage | `toolchain/symbolic_exe/coverage.cmd` |

Ranges and write counts default to text files in the current working directory.
