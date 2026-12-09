# Symbolic execution usage

Run the commands below from the CADA repository unless another working directory is shown. Requirements: Linux, Python 3, Clang 13, KLEE, `ktest-tool`, `klee-stats`, and the Python packages angr, claripy, archinfo, pypcode and pyelftools. MSP430 builds use the original repository toolchain.

## Collecting an input set

Use the original CADA commands:

```bash
cd clang_app
clang-13 -emit-llvm -c -g your_program.c -o your_program.bc
klee your_program.bc
ktest-tool klee-last/test000001.ktest
```

The input set is stored in `klee-last/*.ktest`; select another test file to inspect its inputs. The C harness must use `klee_make_symbolic` for inputs. Existing harnesses contain their input models. Hardware output uses KLEE expression output, retaining symbolic values without passing symbolic arguments to host `printf`.

## Collecting variable valid ranges

From the repository root:

```bash
cd toolchain/symbolic_exe
python3 data_value_symbolic_exe.py your_program.out
```

The command from the original CADA README is also supported and uses the same implementation:

```bash
python3 symbolic_exe.py your_program.out
```

Both commands write plain text to `database-DF.txt` in the **current working directory**. Source lookup first checks for a `.c` file beside the ELF with the same basename, then checks `APP/S1/`. Use `--source path/to/program.c` to specify another source file. The source identifies application functions, variables and types and must correspond to the ELF. Retain the ELF symbol table; monitored values use CADA R5 instrumentation.

The text lists the R5 type, range and source at each monitored instruction address. Integer bounds are hexadecimal. Floating-point analysis defaults to feasible values in `[0, 10]`; use `--float-range LOW HIGH` to change the domain. Bounds form an interval envelope that can include infeasible interior values. The text is organized by instruction address, **not the call-ret path database format accepted directly by the original verifier**. Associate monitoring sites with offline measurement paths manually, following the original CADA workflow.

## Collecting write counts

```bash
python3 write_count_symbolic.py your_program.out
```

The default output is `write_count_profile.txt` in the current working directory. Entries such as `call1: 2--3` and `ret1: 2--3` list cumulative write counts at indirect calls and returns, numbered by instruction address. Counts start at `main` and include call-stack STOREs and executed library STOREs. Disjoint count intervals remain separate. Associate these sites with device measurement paths manually.

Range and write-count analyses each default to a 3600-second exploration budget. Use `--max-time SECONDS` to change it. On timeout, outputs describe the explored portion only; consult Path to assess frontier exhaustion. Solver failures and unsupported execution semantics produce explicit errors and must not be treated as complete results.

## Measuring coverage separately

KLEE, from the repository root:

```bash
bash clang_app/coverage.cmd clang_app/your_program.c
```

The input can also be an existing `.bc` file or an application basename in `clang_app/`.

angr, from the repository root:

```bash
bash toolchain/symbolic_exe/coverage.cmd path/to/your_program.out
```

Both `.cmd` files are Linux Bash entry points. Successful commands print two percentages:

```text
Path (%): 100.00
Code (%): 95.00
```

The default coverage exploration budget is **7200 seconds per measurement**. For KLEE, append the number of seconds; for angr, append `--max-time SECONDS`. The KLEE coverage command uses a temporary directory and removes it on exit; it does not generate an input set by default. Use the original KLEE commands above to collect input sets. The angr coverage command does not write a report file by default.

Path = completed paths / (completed paths + unfinished states). Completed paths return normally; unfinished states have not completed or been classified as program errors. Known program-error paths are excluded without counting them. A nonempty frontier can still fork, so this is a frontier-based estimate rather than the exact fraction of all feasible correct paths. With no eligible paths, Path is `N/A`. Code retains the original instruction metric: LLVM ICov(%) for KLEE, and executed application instructions divided by all application instructions for angr. Instructions executed before a program error remain included. The two instruction denominators differ.