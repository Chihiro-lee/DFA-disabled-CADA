import re


def ranges_text(profiles):
    lines = ['MSP430 R5 value ranges', '']
    for index, (address, profile) in enumerate(sorted(profiles.items(), key=lambda item: int(item[0], 0)), 1):
        variants = profile.get('variants', [profile])
        for variant in variants:
            kind = variant['type']
            if 'min' not in variant:
                values = 'no feasible value in the configured domain'
            elif kind == 'uint16':
                values = f'0x{int(variant["min"]):04x}--0x{int(variant["max"]):04x}'
            else:
                values = f'{variant["min"]:.17g}--{variant["max"]:.17g}'
            lines.append(f'R5_{index} @ {address} [{kind}]: {values}')
            lines.append(f'  source: {variant.get("source", "unknown")}')
            lines.append(f'  instruction: {variant.get("addressing", "")}')
    return '\n'.join(lines) + '\n'


def _intervals(values):
    groups = []
    for value in sorted(values):
        if groups and value == groups[-1][1] + 1:
            groups[-1][1] = value
        else:
            groups.append([value, value])
    return ', '.join(f'{low}--{high}' for low, high in groups)


def write_counts_text(engine):
    calls = returns = 0
    lines = []
    for address, values in sorted(engine.write_profile.items()):
        instruction = engine.image.decode(address)
        is_return = instruction.mnemonic.upper().startswith('RET')
        target = re.search(r'#(0[xX][0-9a-fA-F]+|[0-9]+)', instruction.body)
        if target:
            kind = engine.trampolines.get(int(target.group(1), 0), '')
            is_return = is_return or kind.startswith('return') or kind == 'reti'
        if is_return:
            returns += 1
            label = f'ret{returns}'
        else:
            calls += 1
            label = f'call{calls}'
        lines.append(f'{label}: {_intervals(values)}')
    return '\n'.join(lines) + ('\n' if lines else '')
