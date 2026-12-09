#!/usr/bin/env python3

from pathlib import Path
import re
import subprocess
import sys
import tempfile


BLOCK = re.compile(r'; Old Instruction:[\s\S]*?;\s*End safe sequence',re.I)
POSTINC = re.compile(
    r'^; Old Instruction:\s*(?P<op>MOV(?:X)?(?:\.[BWA])?|MOVA)\s+'
    r'@\s*(?P<reg>R\d+)\s*\+\s*,\s*(?P<dest>[^\r\n]+)',re.I)
READ_CALL = re.compile(r'^\s*CALLA?\s+#(?:65230|0xfece)\s*$',re.I|re.M)


def normalize_statements(text):


    lines = []
    for line in text.splitlines(keepends=True):
        if re.match(r'^\s*[A-Za-z][\w.]*\s',line) and not line.lstrip().startswith(';'):
            line = line.replace(' { ', '\n\t')
        lines.append(line)
    return ''.join(lines)


def branch_target_labels(text):
    targets = set(re.findall(r'^\s*BRA?\s+#([\w.$]+)\s*$',text,re.I|re.M))
    targets.update(re.findall(r'^\s*(?:MOV(?:X)?(?:\.[WA])?|MOVA)\s+#([\w.$]+)\s*,\s*(?:PC|R0)\s*$',
                              text,re.I|re.M))
    targets.update(re.findall(r'^\s*\.long\s+(\.L[\w.$]+)\s*$',text,re.M))
    return targets


def add_branch_markers(text, targets):

    lines = text.splitlines(keepends=True)
    result,count = [],0
    for index,line in enumerate(lines):
        result.append(line)
        label = re.match(r'^([\w.$]+):\s*$',line)
        if label is None or label.group(1) not in targets: continue
        instructions = []
        for following in lines[index+1:]:
            content = following.strip()
            if not content or content.startswith((';','.')): continue
            if content.endswith(':'): continue
            instructions.append(content.upper())
            if len(instructions) == 2: break
        if instructions != ['NOP','NOP']:
            result.append('\tNOP\n\tNOP\n')
            count += 1
    return ''.join(result),count


def repair_read_probes(text):
    count = 0
    def repair(match):
        nonlocal count
        block = match.group(0)
        old = POSTINC.match(block)
        if old is None or not READ_CALL.search(block): return block
        op,reg,dest = old.group('op','reg','dest')
        probe = re.compile(r'^(\s*'+re.escape(op)+r'\s+@\s*'+re.escape(reg)+
                           r')\s*\+(\s*,\s*R5\s*)$',re.I|re.M)
        original = re.compile(r'^\s*'+re.escape(op)+r'\s+@\s*'+re.escape(reg)+
                              r'\s*\+\s*,\s*'+re.escape(dest.strip())+r'\s*$',re.I|re.M)
        if not original.search(block):
            raise ValueError('read-probe block has no preserved original instruction')
        fixed,n = probe.subn(r'\1\2',block)
        if n != 1: raise ValueError(f'expected one postincrement read probe, found {n}')
        count += n
        return fixed
    return BLOCK.sub(repair,text),count


def main():
    original = Path(__file__).resolve().parents[1]/'modifier.py'
    output = Path(sys.argv[2])
    raw = normalize_statements(Path(sys.argv[1]).read_text())
    targets = branch_target_labels(raw)
    with tempfile.NamedTemporaryFile(mode='w',suffix='.s',dir=output.parent) as source:
        source.write(raw)
        source.flush()
        subprocess.run([sys.executable,str(original),source.name,*sys.argv[2:]],check=True)
    fixed,count = repair_read_probes(output.read_text())
    fixed,markers = add_branch_markers(fixed,targets)
    output.write_text(fixed)
    if count: print(f'Repaired {count} generated postincrement read probe(s).')
    if markers: print(f'Added CADA branch markers at {markers} generated target label(s).')


if __name__ == '__main__': main()
