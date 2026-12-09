from contextlib import closing
import argparse
import json
from pathlib import Path
import re
import sqlite3


PATH_METRIC = 'normal_returns_and_unfinished_states'


def klee_normal_path_counts(directory):


    database = Path(directory) / 'run.stats'
    columns = ('TerminationExit', 'TerminationEarly', 'TerminationEarlyAlgorithm',
               'TerminationEarlyUser', 'TerminationSolverError',
               'TerminationUserError', 'TerminationExecutionError')
    query = 'SELECT ' + ','.join(columns) + ' FROM stats ORDER BY rowid DESC LIMIT 1'
    with closing(sqlite3.connect(database.resolve().as_uri() + '?mode=ro', uri=True)) as db:
        row = db.execute(query).fetchone()
    if row is None:
        raise ValueError('KLEE final path statistics are missing')
    completed, early, algorithm, user, solver_error, user_error, execution_error = map(int, row)
    if solver_error or user_error or execution_error:
        raise ValueError('KLEE solver/configuration/execution errors invalidate this measurement')
    unfinished = early + algorithm + user
    if min(row) < 0:
        raise ValueError('KLEE path statistics contain negative counts')
    return completed, unfinished


def klee_result(app, results, output=None):

    root = Path(results) / 'klee'
    completed, partial = klee_normal_path_counts(root / app)
    lines = [line for line in (root / (app + '.stats')).read_text().splitlines() if '|' in line]
    index = next(i for i, line in enumerate(lines) if 'ICov(%)' in line)
    headers = [cell.strip() for cell in lines[index].strip().strip('|').split('|')]
    values = next([cell.strip() for cell in line.strip().strip('|').split('|')]
                  for line in lines[index + 1:]
                  if re.search(r'\d', line) and len(line.strip().strip('|').split('|')) == len(headers))
    denominator = completed + partial
    result = {'completed_paths': completed, 'partially_completed_paths': partial,
              'path_metric': PATH_METRIC,
              'path_percent': 100 * completed / denominator if denominator else None,
              'code_percent': float(values[headers.index('ICov(%)')].rstrip('%'))}
    if output is not None:
        Path(output).write_text(json.dumps(result, indent=2) + '\n')
    return result


def print_coverage(result):
    print('Path (%): N/A' if result['path_percent'] is None else f'Path (%): {result["path_percent"]:.2f}')
    print(f'Code (%): {result["code_percent"]:.2f}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Export one KLEE coverage result.')
    parser.add_argument('app')
    parser.add_argument('--results-dir', type=Path, required=True)
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    print_coverage(klee_result(args.app, args.results_dir, args.output))
