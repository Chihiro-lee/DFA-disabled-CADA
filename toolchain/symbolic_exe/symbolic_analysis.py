import argparse
import json
import math
from pathlib import Path
from coverage_metrics import print_coverage
from msp430_pcode_engine import Engine, default_source, quiet_logs
from symbolic_outputs import ranges_text, write_counts_text


def main(mode='coverage'):
    descriptions = {'coverage': 'Measure MSP430 application coverage.',
                    'data': 'Collect feasible R5 data ranges.',
                    'writes': 'Collect STORE counts at indirect transfers.'}
    parser = argparse.ArgumentParser(description=descriptions[mode])
    parser.add_argument('binary', type=Path)
    parser.add_argument('--source', type=Path)
    parser.add_argument('--max-time', type=float, default=7200 if mode == 'coverage' else 3600)
    default_output = None if mode == 'coverage' else Path(
        'database-DF.txt' if mode == 'data' else 'write_count_profile.txt')
    parser.add_argument('--output', type=Path, default=default_output)
    parser.add_argument('--format', choices=('text', 'json'),
                        help='profiles default to text; an explicit .json output selects JSON')
    parser.add_argument('--gpio-function', action='append', default=[])
    parser.add_argument('--require-branch-markers', action='store_true')
    parser.add_argument('--isolate-program-errors', action='store_true', default=mode == 'coverage',
                        help='discard invalid-PC states without path statistics; enabled by default for coverage')
    if mode == 'data':
        parser.add_argument('--float-range', nargs=2, type=float, default=(0.0, 10.0))
    if mode == 'coverage':
        parser.add_argument('--search', choices=('dfs', 'coverage', 'seed'), default='dfs')
        parser.add_argument('--completion-code-target', type=float)
        parser.add_argument('--input-buffer-seed-hex', help='branch order only; input remains symbolic')
        parser.add_argument('--progress-output', type=Path)
    args = parser.parse_args()
    float_range = tuple(getattr(args, 'float_range', (0.0, 10.0)))
    if not (all(math.isfinite(n) for n in float_range) and float_range[0] <= float_range[1]):
        parser.error('--float-range requires finite LOW <= HIGH')
    options = {}
    if mode == 'coverage':
        options = {'search': args.search, 'completion_code_target': args.completion_code_target,
                   'input_seeds': {'input_buffer': bytes.fromhex(args.input_buffer_seed_hex)}
                       if args.input_buffer_seed_hex else None}
    quiet_logs()
    engine = Engine(args.binary, args.source or default_source(args.binary), args.max_time,
                    float_range, collect_data=mode == 'data', collect_writes=mode == 'writes',
                    gpio_functions=args.gpio_function, require_branch_markers=args.require_branch_markers,
                    isolate_program_faults=args.isolate_program_errors, **options)
    engine.progress_output = getattr(args, 'progress_output', None)
    result = engine.run()
    output = result
    if mode == 'data':
        output = {'coverage': result, 'r5_ranges': engine.data_profile}
    elif mode == 'writes':
        output = {'coverage': result, 'W': {hex(address): sorted(values)
                  for address, values in sorted(engine.write_profile.items())}}
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        as_json = mode == 'coverage' or args.format == 'json' or (
            args.format is None and args.output.suffix.lower() == '.json')
        if as_json:
            content = json.dumps(output, indent=2) + '\n'
        else:
            content = ranges_text(engine.data_profile) if mode == 'data' else write_counts_text(engine)
        args.output.write_text(content)
    print_coverage(result)
