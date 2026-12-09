#!/usr/bin/env python3


from __future__ import annotations

import ast
from collections import defaultdict
from dataclasses import dataclass, field
from functools import lru_cache
import io
import json
import logging
import math
from pathlib import Path
import re
import struct
import time

import angr
import archinfo
import claripy as cp
from claripy.solvers import SolverCompositeChild
from elftools.elf.elffile import ELFFile
import pypcode
from msp430_multiplier import HardwareMultiplier


LANGUAGE = "TI_MSP430X:LE:32:default"
RM = cp.fp.RM.RM_NearestTiesEven
RTZ = cp.fp.RM.RM_TowardsZero
RETURN_SENTINEL = 0xfffe
ADDRESS_BATCH_SIZE = 16


class ExecutionError(RuntimeError):
    pass


class ProgramControlFault(ExecutionError):
    pass


class TimeLimit(Exception):
    pass


class _TimedZ3Frontend:
    def _get_solver(self):
        native = super()._get_solver()


        native.set(timeout=self.timeout)
        return native


class TimedSolver(_TimedZ3Frontend, cp.Solver):
    pass


class TimedSolverCompositeChild(_TimedZ3Frontend, SolverCompositeChild):
    pass


class SimplifyingLightRegisters(angr.state_plugins.SimLightRegisters):


    def _simple_store(self,name,value):
        if value.depth>1 and angr.options.SIMPLIFY_REGISTER_WRITES in self.state.options:
            value=cp.simplify(value)
        super()._simple_store(name,value)


def set_solver_timeout(frontend, milliseconds):

    frontend.timeout = milliseconds


def merge_data_profiles(old, new):

    if not old: return new
    if old['type'] != new['type'] or old['type'] == 'mixed':
        variants = list(old['variants']) if old['type'] == 'mixed' else [old]
        additions = new['variants'] if new['type'] == 'mixed' else [new]
        for profile in additions:
            for index,previous in enumerate(variants):
                if previous['type'] == profile['type'] and previous['domain'] == profile['domain']:
                    variants[index] = merge_data_profiles(previous,profile)
                    break
            else: variants.append(profile)
        return {'type':'mixed','variants':variants,'addressing':new['addressing']}
    merged = dict(new)
    observations = [profile for profile in (old,new) if 'min' in profile]
    if observations:
        merged['min'] = min(profile['min'] for profile in observations)
        merged['max'] = max(profile['max'] for profile in observations)
    if 'feasible_in_domain' in new:
        merged['feasible_in_domain'] = old['feasible_in_domain'] or new['feasible_in_domain']
    sources = sorted(set(old.get('sources',[old['source']])+new.get('sources',[new['source']])))
    if len(sources) > 1: merged.update(source='multiple',sources=sources)
    return merged


def resize(value, bits, signed=False):
    if value.size() > bits:
        return cp.Extract(bits - 1, 0, value)
    if value.size() < bits:
        return (cp.SignExt if signed else cp.ZeroExt)(bits - value.size(), value)
    return value


def boolean(value, bits=8):
    return cp.If(value, cp.BVV(1, bits), cp.BVV(0, bits))


def fp_sort(bits):
    if bits == 32:
        return cp.FSORT_FLOAT
    if bits == 64:
        return cp.FSORT_DOUBLE
    raise ExecutionError(f"unsupported floating-point width: {bits}")


def fp_integral(value, rounding):

    bits = value.size()
    sort = fp_sort(bits)
    fp = cp.fpToFP(value, sort)

    threshold = cp.FPV(float(2 ** (23 if bits == 32 else 52)), sort)
    integer = cp.fpToSBV(rounding, fp, 64)
    rounded = cp.fpToFP(RM, integer, sort)
    signed_zero = cp.fpToFP(value & cp.BVV(1 << (bits - 1), bits), sort)
    rounded = cp.If(integer == 0, signed_zero, rounded)
    return cp.If(cp.Or(cp.fpIsNaN(fp), cp.fpIsInf(fp),
                       cp.fpGEQ(cp.fpAbs(fp), threshold)), value,
                 cp.fpToIEEEBV(rounded))


def scalar_operation(name,args,bits):
    if not name.startswith('FLOAT_') and all(not value.symbolic for value in args):
        operands=tuple((value.concrete_value,value.size()) for value in args)
        return concrete_scalar_operation(name,operands,bits)
    return evaluate_scalar_operation(name,args,bits)


@lru_cache(maxsize=8192)
def concrete_scalar_operation(name,operands,bits):
    values=[cp.BVV(value,width) for value,width in operands]
    return evaluate_scalar_operation(name,values,bits)


def evaluate_scalar_operation(name, args, bits):

    a = args[0]
    b = args[1] if len(args) > 1 else None
    if name == "COPY": return resize(a, bits)
    if name == "INT_ZEXT": return resize(a, bits)
    if name == "INT_SEXT": return resize(a, bits, signed=True)
    if name == "INT_ADD": return a + b
    if name == "INT_SUB": return a - b
    if name == "INT_MULT": return a * b
    if name == "INT_DIV": return a // b
    if name == "INT_SDIV": return cp.SDiv(a, b)
    if name == "INT_REM": return a % b
    if name == "INT_SREM": return cp.SMod(a, b)
    if name == "INT_NEGATE": return ~a
    if name == "INT_2COMP": return -a
    if name == "INT_AND": return a & b
    if name == "INT_OR": return a | b
    if name == "INT_XOR": return a ^ b
    if name in ("INT_LEFT", "INT_RIGHT", "INT_SRIGHT"):

        width = max(a.size(), b.size())
        x = resize(a, width, signed=name == "INT_SRIGHT")
        y = resize(b, width)
        result = x << y if name == "INT_LEFT" else (
            x >> y if name == "INT_SRIGHT" else cp.LShR(x, y))
        return resize(result, bits)
    if name == "INT_CARRY":
        return boolean(cp.Extract(a.size(), a.size(),
                                  cp.ZeroExt(1, a) + cp.ZeroExt(1, b)) == 1, bits)
    if name in ("INT_SCARRY", "INT_SBORROW"):
        result = a + b if name == "INT_SCARRY" else a - b
        sa, sb, sr = a[a.size()-1], b[b.size()-1], result[result.size()-1]
        overflow = cp.And(sa == sb, sr != sa) if name == "INT_SCARRY" else cp.And(sa != sb, sr != sa)
        return boolean(overflow, bits)
    comparisons = {
        "INT_EQUAL": lambda: a == b, "INT_NOTEQUAL": lambda: a != b,
        "INT_LESS": lambda: cp.ULT(a, b), "INT_LESSEQUAL": lambda: cp.ULE(a, b),
        "INT_SLESS": lambda: cp.SLT(a, b), "INT_SLESSEQUAL": lambda: cp.SLE(a, b),
        "BOOL_NEGATE": lambda: a == 0,
        "BOOL_AND": lambda: cp.And(a != 0, b != 0),
        "BOOL_OR": lambda: cp.Or(a != 0, b != 0),
        "BOOL_XOR": lambda: (a != 0) != (b != 0),
    }
    if name in comparisons: return boolean(comparisons[name](), bits)
    if name == "PIECE": return cp.Concat(a, b)
    if name == "SUBPIECE":
        if b.symbolic: raise ExecutionError("symbolic SUBPIECE offset")
        shift = b.concrete_value * 8
        return cp.Extract(shift + bits - 1, shift, a)
    if name == "POPCOUNT":
        return sum((resize(a[i], bits) for i in range(a.size())), cp.BVV(0, bits))
    if name == "LZCOUNT":
        result = cp.BVV(a.size(), bits)
        for i in range(a.size()):
            result = cp.If(a[i] == 1, cp.BVV(a.size()-1-i, bits), result)
        return result
    if name in ("INT2FLOAT", "FLOAT_INT2FLOAT"):
        return cp.fpToIEEEBV(cp.fpToFP(RM, a, fp_sort(bits)))
    if name in ("TRUNC", "FLOAT_TRUNC"):
        return cp.fpToSBV(RTZ, cp.fpToFP(a, fp_sort(a.size())), bits)
    if name.startswith("FLOAT_"):
        x = cp.fpToFP(a, fp_sort(a.size()))
        y = cp.fpToFP(b, fp_sort(b.size())) if b is not None else None
        float_compare = {
            "FLOAT_EQUAL": lambda: cp.fpEQ(x, y),
            "FLOAT_NOTEQUAL": lambda: cp.And(cp.Not(cp.fpIsNaN(x)),cp.Not(cp.fpIsNaN(y)),cp.Not(cp.fpEQ(x,y))),
            "FLOAT_LESS": lambda: cp.fpLT(x, y),
            "FLOAT_LESSEQUAL": lambda: cp.fpLEQ(x, y),
            "FLOAT_NAN": lambda: cp.fpIsNaN(x),
        }
        if name in float_compare: return boolean(float_compare[name](), bits)
        if name == "FLOAT_FLOAT2FLOAT": result = cp.fpToFP(RM, x, fp_sort(bits))
        elif name == "FLOAT_ADD": result = cp.fpAdd(RM, x, y)
        elif name == "FLOAT_SUB": result = cp.fpSub(RM, x, y)
        elif name == "FLOAT_MULT": result = cp.fpMul(RM, x, y)
        elif name == "FLOAT_DIV": result = cp.fpDiv(RM, x, y)
        elif name == "FLOAT_NEG": result = cp.fpNeg(x)
        elif name == "FLOAT_ABS": result = cp.fpAbs(x)
        elif name == "FLOAT_SQRT": result = cp.fpSqrt(RM, x)
        elif name in ("FLOAT_CEIL", "FLOAT_FLOOR", "FLOAT_ROUND"):
            rounding = {"FLOAT_CEIL": cp.fp.RM.RM_TowardsPositiveInf,
                        "FLOAT_FLOOR": cp.fp.RM.RM_TowardsNegativeInf,
                        "FLOAT_ROUND": RM}[name]
            return fp_integral(a, rounding)
        else: raise ExecutionError(f"unimplemented operation {name}")
        return cp.fpToIEEEBV(result)
    raise ExecutionError(f"unimplemented operation {name}")


@dataclass(frozen=True)
class Symbol:
    name: str
    address: int
    size: int
    section: str


@dataclass(frozen=True)
class Origin:
    address: int | None
    size: int
    symbol: Symbol | None = None


@dataclass
class PathState:
    state: object
    pc: int
    writes: int = 0
    origins: dict = field(default_factory=dict)
    indirect_callee: bool = False
    multiplier: HardwareMultiplier = field(default_factory=HardwareMultiplier)
    schedule_order: int | None = None
    schedule_stack: int | None = None

    def copy(self):


        self.state.solver.downsize()
        return PathState(self.state.copy(), self.pc, self.writes, self.origins.copy(),
                         self.indirect_callee,self.multiplier.copy())


@dataclass
class Instruction:
    address: int
    length: int
    mnemonic: str
    body: str
    ops: tuple
    extended_memory: bool = False


@dataclass(frozen=True)
class DecodedVarnode:
    space: object
    offset: int
    size: int


@dataclass(frozen=True)
class DecodedOp:
    opcode: object
    inputs: tuple
    output: object
    indexed_address: tuple | None = None


def restore_ordinary_indexed_addresses(ops):

    def key(node):
        return node.space.name,node.offset,node.size
    pointers={key(op.inputs[1]) for op in ops if op.opcode.name in ('LOAD','STORE')}
    result=[]
    for index,op in enumerate(ops):
        if (index and op.opcode.name=='INT_AND' and op.output is not None and
                key(op.output) in pointers and len(op.inputs)==2 and
                op.inputs[1].space.name=='const' and op.inputs[1].offset==0xffff):
            addition=ops[index-1]
            if (addition.opcode.name=='INT_ADD' and addition.output is not None and
                    key(addition.output)==key(op.inputs[0]) and
                    addition.inputs[0].space.name=='register' and
                    addition.inputs[1].space.name=='const'):
                base,displacement=addition.inputs
                result.append(DecodedOp(op.opcode,tuple(op.inputs),op.output,
                                        (base,displacement.offset & 0xffff)))
                continue
        result.append(op)
    return tuple(result)


def translate_instruction(context, raw, address):


    prefix = int.from_bytes(raw[:2],'little')
    if prefix & 0xf800 != 0x1800:
        ops=tuple(context.translate(raw,address,max_instructions=1).ops)
        return restore_ordinary_indexed_addresses(ops),False
    patched = bytearray(raw)
    opcode = int.from_bytes(raw[2:4],'little')
    absolute,indexed = {},{}

    def operand(position, register, high, tag):
        low = int.from_bytes(raw[position:position+2],'little')
        full = (high << 16) | low
        patched[position:position+2] = tag.to_bytes(2,'little')
        if register == 2:
            absolute[tag] = full
        elif register == 0:
            target = (address+position+full) & 0xfffff
            absolute[(address+position+tag) & 0xffffffff] = target
            absolute[(address+position+tag) & 0xffff] = target
        else:
            indexed[tag] = full

    if opcode >= 0x4000:
        source,mode = (opcode >> 8) & 15,(opcode >> 4) & 3
        has_source_word = (mode == 1 and source != 3) or (mode == 3 and source == 0)
        if mode == 1 and source != 3:
            operand(4,source,(prefix >> 7) & 15,0x5a00)
            prefix &= ~(15 << 7)
        if opcode & 0x80:
            operand(6 if has_source_word else 4,opcode & 15,prefix & 15,0x5b00)
            prefix &= ~15
    elif opcode & 0xfc00 == 0x1000:
        source,mode = opcode & 15,(opcode >> 4) & 3
        if mode == 1 and source != 3:
            operand(4,source,(prefix >> 7) & 15,0x5a00)
            prefix &= ~(15 << 7)
    patched[:2] = prefix.to_bytes(2,'little')
    result = []
    for op in context.translate(bytes(patched),address,max_instructions=1).ops:
        if op.opcode.name == 'IMARK':
            result.append(op)
            continue

        def memory_node(node):
            if node is not None and node.space.name.lower() == 'ram' and node.offset in absolute:
                return DecodedVarnode(node.space,absolute[node.offset],node.size)
            return node

        inputs = [memory_node(node) for node in op.inputs]
        if (op.opcode.name == 'INT_ADD' and len(inputs) == 2 and
                inputs[0].space.name == 'register' and
                inputs[1].space.name == 'const' and inputs[1].offset in indexed):
            node = inputs[1]
            inputs[1] = DecodedVarnode(node.space,indexed[node.offset],node.size)
        result.append(DecodedOp(op.opcode,tuple(inputs),memory_node(op.output)))
    return tuple(result),bool(absolute or indexed)


class PcodeTemporaries:


    def __init__(self):
        self.values = {}
        self.bytes = {}

    def load(self, offset, size):
        value = self.values.get((offset,size))
        if value is not None:
            return value
        parts = []
        for address in range(offset,offset+size):
            word,shift = self.bytes[address]
            parts.append(cp.Extract(shift+7,shift,word))
        return cp.Concat(*reversed(parts)) if size>1 else parts[0]

    def store(self, offset, size, value):
        for start,width in tuple(self.values):
            if start<offset+size and offset<start+width:
                del self.values[start,width]
        self.values[offset,size] = value
        for index in range(size):
            self.bytes[offset+index] = value,index*8

    def copy(self):
        result = PcodeTemporaries()
        result.values = self.values.copy()
        result.bytes = self.bytes.copy()
        return result


@dataclass
class Frame:
    path: PathState
    instruction: Instruction | None = None
    index: int = 0
    temps: PcodeTemporaries = field(default_factory=PcodeTemporaries)
    origins: dict = field(default_factory=dict)
    target: object = None
    resolved_target: int | None = None

    def fork(self):
        return Frame(self.path.copy(),self.instruction,self.index,
                     self.temps.copy(),self.origins.copy(),self.target,self.resolved_target)


class ELFImage:
    def __init__(self, filename, source):
        self.filename = Path(filename)
        self.source = Path(source)
        self.source_text = re.sub(r'/\*.*?\*/|//[^\n]*', '', self.source.read_text(), flags=re.S)
        self.function_names = set(re.findall(
            r'^\s*(?:(?:static|inline|const|unsigned|signed|long|short)\s+)*'
            r'(?:void|int|char|float|double|bool|boolean|uint\d+_t|int\d+_t|long)\s+'
            r'(\w+)\s*\([^;{}]*\)\s*\{', self.source_text, re.M))
        self.context = pypcode.Context(LANGUAGE)
        self.sections = []
        self.symbols = {}
        self.functions = []
        self.instructions = {}
        elf = ELFFile(io.BytesIO(self.filename.read_bytes()))
        if elf['e_machine'] != 'EM_MSP430':
            raise ExecutionError("expected an MSP430 ELF, not deployable.out metadata")
        self.entry = int(elf['e_entry'])
        for sec in elf.iter_sections():
            if sec['sh_flags'] & 2 and sec['sh_size']:
                self.sections.append((sec.name, int(sec['sh_addr']), int(sec['sh_size']),
                                      int(sec['sh_flags']), sec['sh_type'],
                                      b'' if sec['sh_type'] == 'SHT_NOBITS' else sec.data()))
        symtab = elf.get_section_by_name('.symtab')
        if symtab is None: raise ExecutionError('ELF symbol table is required')
        for sym in symtab.iter_symbols():
            idx = sym['st_shndx']
            sec = elf.get_section(idx).name if isinstance(idx, int) else str(idx)
            obj = Symbol(sym.name, int(sym['st_value']), int(sym['st_size']), sec)
            if sym.name: self.symbols[sym.name] = obj
            if sym['st_info']['type'] == 'STT_FUNC' and isinstance(idx, int):
                self.functions.append(obj)
        if 'main' not in self.symbols: raise ExecutionError('main symbol is missing')
        if '__stack' not in self.symbols: raise ExecutionError('__stack symbol is missing')
        self.main = self.symbols['main'].address
        self.code_base = min(s[1] for s in self.sections if s[3] & 4)
        self.data_ranges = [(s[1], s[1]+s[2]) for s in self.sections if s[0] in ('.data', '.bss')]

        self.application_instructions = set()
        for fun in self.functions:
            if fun.name.split('.')[0] not in self.function_names: continue
            if not fun.size: raise ExecutionError(f'function has no ELF size: {fun.name}')
            cursor = fun.address
            while cursor < fun.address + fun.size:
                ins = self.decode(cursor)
                if cursor + ins.length > fun.address + fun.size:
                    raise ExecutionError(f'instruction crosses function boundary: {fun.name}')
                self.application_instructions.add(cursor)
                cursor += ins.length
        if not self.application_instructions:
            raise ExecutionError('no source-defined application instructions found')
        self.float_names = set(re.findall(r'\b(?:float|double)\s+(\w+)\s*(?:=|;|\[)', self.source_text))

    def decode(self, address):
        if address in self.instructions: return self.instructions[address]
        for _, start, size, flags, _, data in self.sections:
            if flags & 4 and start <= address < start + size:
                raw = data[address-start:address-start+32]
                try:
                    dis = self.context.disassemble(raw, address, max_instructions=1).instructions[0]
                    ops,extended_memory = translate_instruction(self.context,raw[:dis.length],address)
                except (pypcode.BadDataError, pypcode.UnimplError, IndexError) as exc:
                    raise ExecutionError(f'cannot decode 0x{address:x}: {exc}') from exc
                ins = Instruction(address, dis.length, dis.mnem.upper(), dis.body, ops,extended_memory)
                self.instructions[address] = ins
                return ins
        raise ProgramControlFault(f'PC outside executable ELF sections: 0x{address:x}')

    def object_at(self, address):
        objects = [s for s in self.symbols.values()
                   if s.size and s.address <= address < s.address+s.size
                   and any(lo <= address < hi for lo, hi in self.data_ranges)]
        return min(objects, key=lambda s: s.size) if objects else None


class Engine:
    def __init__(self, binary, source, seconds=3600, float_range=(0.0, 10.0),
                 collect_data=False, collect_writes=False, gpio_functions=(),
                    require_branch_markers=False,hardware_multiplier=True,isolate_program_faults=False,
                    search='dfs',schedule_quantum=1024,completion_code_target=None,
                    constant_table_reads=True,input_seeds=None,light_registers=True):
        self.deadline = time.monotonic() + seconds
        self.image = ELFImage(binary, source)
        self.float_range = float_range
        self.collect_data = collect_data
        self.collect_writes = collect_writes
        self.require_branch_markers = require_branch_markers
        self.hardware_multiplier = hardware_multiplier
        self.constant_table_reads = constant_table_reads
        self.light_registers = light_registers
        self.isolate_program_faults = isolate_program_faults
        if search not in ('dfs','coverage','seed'):raise ValueError('unknown search policy')
        if schedule_quantum<1:raise ValueError('schedule quantum must be positive')
        self.search=search
        if completion_code_target is not None and not 0 <= completion_code_target <= 100:
            raise ValueError('completion code target must be between 0 and 100')
        self.completion_code_target=completion_code_target
        self.completion_phase_started=None
        self.completed_at_completion_start=None
        self.progress_output=None
        self.next_progress=time.monotonic()+60
        self.progress_error=None
        self.search_started=time.monotonic()
        self.seed_inputs=[]
        self.input_seeds=input_seeds or {}
        self.schedule_quantum=schedule_quantum
        self.schedule_clock=0
        self.schedule_decisions=0
        self.gpio_functions = []
        for name in gpio_functions:
            candidates = [fun for fun in self.image.functions if fun.name == name and fun.size]
            if len(candidates) != 1: raise ExecutionError(f'GPIO function is not uniquely defined: {name}')
            self.gpio_functions.append(candidates[0])
        self.covered = set()
        self.completed = 0
        self.partial = 0
        self.errors = []
        self.write_profile = defaultdict(set)
        self.data_profile = {}
        self.arch = archinfo.ArchPcode(LANGUAGE)
        self.trampolines = {
            0xfc00: 'branch16', 0xfc1a: 'branch20',
            0xfc34: 'call16', 0xfc70: 'call20',
            0xfcac: 'return16', 0xfcea: 'reti', 0xfd32: 'return20',
            0xfd70: 'mov', 0xfd84: 'movx', 0xfd9a: 'xor', 0xfdae: 'xorx',
            0xfdc4: 'add', 0xfdd8: 'addx', 0xfdee: 'addc', 0xfe02: 'addcx',
            0xfe18: 'dadd', 0xfe2c: 'daddx', 0xfe42: 'sub', 0xfe56: 'subx',
            0xfe6c: 'subc', 0xfe80: 'subcx', 0xfece: 'read',
        }


        self.skip_symbols = {s.address: name for name, s in self.image.symbols.items()
                             if name in ('memset', 'memcpy', 'memmove', '_exit', 'exit')}

    def check_time(self):
        if time.monotonic() >= self.deadline: raise TimeLimit()

    def prepare_solver(self, state):
        self.check_time()
        set_solver_timeout(state.solver._solver,
                           max(1,math.ceil((self.deadline-time.monotonic())*1000)))

    def feasible(self, path, condition):
        self.prepare_solver(path.state)
        result = path.state.solver.satisfiable(extra_constraints=[condition])
        self.check_time()
        return result

    def addresses(self, state, expression):

        if not expression.symbolic: return [expression.concrete_value]
        solver = state.solver.branch() if hasattr(state.solver, 'branch') else None

        if solver is None:
            solver = TimedSolver(timeout=max(1,math.ceil((self.deadline-time.monotonic())*1000)))
            solver.add(state.solver.constraints)
        result = []
        while True:
            self.check_time()
            set_solver_timeout(solver,max(1,math.ceil((self.deadline-time.monotonic())*1000)))
            possible = solver.satisfiable()
            self.check_time()
            if not possible: break
            set_solver_timeout(solver,max(1,math.ceil((self.deadline-time.monotonic())*1000)))
            values = (solver.eval(expression,ADDRESS_BATCH_SIZE) if isinstance(solver,cp.Solver)
                      else solver.eval_upto(expression,ADDRESS_BATCH_SIZE))
            self.check_time()
            if not values: break
            result.extend(values)
            if len(values)<ADDRESS_BATCH_SIZE:break
            solver.add([expression != value for value in values])
        return result

    def concrete(self, path, expr, purpose):
        self.prepare_solver(path.state)
        vals = path.state.solver.eval_upto(expr, 2)
        self.check_time()
        if len(vals) != 1: raise ExecutionError(f'{purpose} is not uniquely determined')
        return vals[0]

    def load(self, path, pointer, size):
        ptr = resize(pointer, 32)
        if ptr.symbolic and self.constant_table_reads:
            table=self.constant_table_load(path,ptr,size)
            if table is not None:return table
        values = self.addresses(path.state, ptr)
        if not values: raise ExecutionError('infeasible memory read')
        result = None
        for address in values:
            self.check_time()
            if self.hardware_multiplier and HardwareMultiplier.overlaps(address,size):
                value=path.multiplier.read(address,size)
            elif 0 <= address and address+size <= 0x1000:
                value = cp.BVS(f'mmio_{address:x}', size*8)
            elif address < 0x1000:
                raise ExecutionError(f'memory read crosses MMIO boundary: 0x{address:x}')
            else:
                value = path.state.memory.load(address, size, endness='Iend_LE')
            result = value if result is None else cp.If(ptr == address, value, result)
        origin = Origin(values[0], size, self.image.object_at(values[0])) if len(values) == 1 else Origin(None, size)
        return result, origin

    def constant_table_load(self,path,pointer,size):

        self.prepare_solver(path.state)
        low=path.state.solver.min(pointer)
        self.check_time()
        self.prepare_solver(path.state)
        high=path.state.solver.max(pointer)
        self.check_time()
        if low<0x1000 or high-low+size>512:
            return None
        mapped=any(start<=low and high+size<=start+length
                   for _,start,length,flags,_,_ in self.image.sections if flags & 2)
        if not mapped:return None
        block=path.state.memory.load(low,high-low+size,endness='Iend_LE')
        if block.symbolic:return None
        shift=resize(pointer-low,block.size())*8
        value=resize(cp.LShR(block,shift),size*8)
        origin=(Origin(low,size,self.image.object_at(low)) if low==high else Origin(None,size))
        return value,origin

    def store(self, path, pointer, value, count=True):
        ptr = resize(pointer, 32)
        size = value.size()//8
        targets=self.addresses(path.state,ptr)
        for address in targets:
            self.check_time()
            if self.hardware_multiplier and HardwareMultiplier.overlaps(address,size):
                if len(targets)!=1:
                    raise ExecutionError('symbolic multiplier register selection is not implemented')
                path.multiplier.write(address,value)
                continue
            if 0 <= address and address+size <= 0x1000: continue
            if address < 0x1000: raise ExecutionError('memory write crosses MMIO boundary')
            if ptr.symbolic:
                old = path.state.memory.load(address, size, endness='Iend_LE')
                actual = cp.If(ptr == address, value, old)
            else: actual = value
            path.state.memory.store(address, actual, endness='Iend_LE')
        if count: path.writes += 1

    @staticmethod
    def reg(path, number):
        return path.state.registers.load(number*4, 4, endness='Iend_LE')

    @staticmethod
    def setreg(path, number, value):
        path.state.registers.store(number*4, resize(value, 32), endness='Iend_LE')

    def initial_state(self):
        self.seed_inputs=[]
        state = angr.SimState(arch=self.arch, mode='symbolic', add_options={
            angr.options.SYMBOL_FILL_UNCONSTRAINED_MEMORY,
            angr.options.SYMBOL_FILL_UNCONSTRAINED_REGISTERS})
        state.register_plugin('solver', angr.state_plugins.SimSolver(
            solver=cp.SolverComposite(template_solver=TimedSolverCompositeChild())))
        if self.light_registers:


            parents=[]
            for register in sorted(self.arch.register_list,key=lambda item:-item.size):
                if any(parent.vex_offset<=register.vex_offset and
                       register.vex_offset+register.size<=parent.vex_offset+parent.size
                       for parent in parents):
                    continue
                parents.append(register)
            mapping={}
            for register in parents:
                for offset in range(register.size):
                    for size in range(1,register.size-offset+1):
                        extract=(None if offset==0 and size==register.size else
                                 ((offset+size)*8-1,offset*8))
                        mapping[register.vex_offset+offset,size]=(register.name,extract,size*8)
            pc=next(register for register in parents if register.vex_offset==self.arch.ip_offset)
            registers={pc.name:cp.BVV(0,pc.size*8)}
            state.register_plugin('registers',SimplifyingLightRegisters(mapping,registers))
        path = PathState(state, self.image.main)
        for _, start, size, _, kind, data in self.image.sections:
            state.memory.store(start, bytes(size) if kind == 'SHT_NOBITS' else data)
        for number in range(16): self.setreg(path, number, cp.BVS(f'initial_r{number}', 32))
        self.setreg(path, 0, cp.BVV(self.image.main, 32))
        self.setreg(path, 2, cp.BVV(0, 32))
        stack = self.image.symbols['__stack'].address - 4
        self.setreg(path, 1, cp.BVV(stack, 32))
        state.memory.store(stack, cp.BVV(RETURN_SENTINEL, 32), endness='Iend_LE')

        for name in ('user_input', 'signals', 'mockReads'):
            if name in self.image.symbols:
                sym = self.image.symbols[name]
                if sym.size:
                    symbolic=cp.BVS(name,sym.size*8)
                    state.memory.store(sym.address,symbolic)
                    for _,start,size,_,kind,data in self.image.sections:
                        if start<=sym.address and sym.address+sym.size<=start+size:
                            seed=(bytes(size) if kind=='SHT_NOBITS' else data)[
                                sym.address-start:sym.address-start+sym.size]
                            self.seed_inputs.append((symbolic,cp.BVV(seed)))
                            break
        match = re.search(r'char\s*\*\s*input_buffer\s*=\s*("(?:[^"\\]|\\.)*")', self.image.source_text)
        if match:
            literal = ast.literal_eval(match.group(1)).encode('latin1') + b'\0'
            length_match = re.search(r'buffer_length\s*=\s*(\d+)', self.image.source_text)
            if length_match is None: raise ExecutionError('input_buffer length is missing')
            length = int(length_match.group(1))
            locations = []
            for _, start, _, _, _, data in self.image.sections:
                offset = data.find(literal)
                if offset >= 0: locations.append((start+offset,data[offset:offset+length]))
            if len(locations) != 1: raise ExecutionError('GPS input literal is not uniquely located in ELF')
            address,seed=locations[0]
            seed=self.input_seeds.get('input_buffer',seed)
            if len(seed)!=length:
                raise ValueError('input_buffer exploration seed must match its symbolic length')


            for index in range(length):
                symbolic=cp.BVS(f'input_buffer_{index}',8)
                state.memory.store(address+index,symbolic)
                if len(seed)==length:
                    self.seed_inputs.append((symbolic,cp.BVV(seed[index],8)))
        return path

    def seed_choice(self,condition):
        if self.completion_phase_started is not None:return None
        if self.search!='seed' or not self.seed_inputs:return None
        condition=cp.replace_dict(condition,{symbolic.hash():concrete
                                            for symbolic,concrete in self.seed_inputs})
        if cp.is_true(condition):return True
        if cp.is_false(condition):return False
        return None

    def read_vn(self, path, vn, temps):
        space, bits = vn.space.name, vn.size*8
        if space == 'const': return cp.BVV(vn.offset, bits)
        if space == 'register': return path.state.registers.load(vn.offset, vn.size, endness='Iend_LE')
        if space.lower() == 'ram': return self.load(path, cp.BVV(vn.offset, 32), vn.size)[0]
        if space == 'unique':
            try: return temps.load(vn.offset,vn.size)
            except KeyError as exc: raise ExecutionError(f'undefined P-code temporary: {vn}') from exc
        raise ExecutionError(f'unimplemented varnode space: {space}')

    def write_vn(self, path, vn, value, temps):
        value = resize(value, vn.size*8)
        space = vn.space.name
        if space == 'register': path.state.registers.store(vn.offset, value, endness='Iend_LE')
        elif space.lower() == 'ram': self.store(path, cp.BVV(vn.offset,32), value, count=False)
        elif space == 'unique':
            temps.store(vn.offset,vn.size,value)
        else: raise ExecutionError(f'unimplemented output space: {space}')

    @staticmethod
    def origin_key(vn):
        return (vn.space.name, vn.offset//4*4 if vn.space.name == 'register' else vn.offset)

    def record_transfer(self, path, instruction):
        if self.collect_writes: self.write_profile[instruction.address].add(path.writes)

    def model_gpio_return(self,path,instruction):
        for function in self.gpio_functions:
            if function.address <= instruction.address < function.address+function.size:
                self.setreg(path,12,cp.ZeroExt(31,cp.BVS('gpio_'+function.name,1)))
                path.origins[('register',12*4)] = None
                break

    def record_r5(self, path, instruction):
        if not self.collect_data or not re.search(r',\s*R5\b', instruction.body, re.I): return
        if not instruction.mnemonic.startswith(('MOV', 'POP')): return
        origin = path.origins.get(('register', 20))
        sym = origin.symbol if origin else None
        is_float = sym is not None and sym.size == 4 and sym.name in self.image.float_names


        if origin and origin.address is not None and origin.size == 4 and sym is None:
            is_float = instruction.mnemonic.startswith('MOVX') and '.A' not in instruction.mnemonic
        expr = resize(self.reg(path,5),16)
        kind = 'float32' if is_float else 'uint16'
        if is_float:
            expr, _ = self.load(path, cp.BVV(sym.address if sym else origin.address,32),4)
            fp = cp.fpToFP(expr, cp.FSORT_FLOAT)
            low, high = self.float_range
            constraints = [cp.Not(cp.fpIsNaN(fp)), cp.fpGEQ(fp,cp.FPV(low,cp.FSORT_FLOAT)),
                           cp.fpLEQ(fp,cp.FPV(high,cp.FSORT_FLOAT))]

            self.prepare_solver(path.state)
            feasible = path.state.solver.satisfiable(extra_constraints=constraints)
            self.check_time()
            profile = {'type':kind, 'domain':[low,high], 'feasible_in_domain':feasible}
            if feasible:
                ordered = cp.If(expr[31] == 1, ~expr, expr ^ 0x80000000)
                bounds = []
                for operation in (path.state.solver.min,path.state.solver.max):
                    self.prepare_solver(path.state)
                    bounds.append(operation(ordered,extra_constraints=constraints))
                    self.check_time()
                floats = []
                for bound in bounds:
                    raw = bound ^ 0x80000000 if bound & 0x80000000 else (~bound & 0xffffffff)
                    floats.append(struct.unpack('<f',struct.pack('<I',raw))[0])
                profile.update(min=floats[0],max=floats[1])
        else:
            bounds = []
            for operation in (path.state.solver.min,path.state.solver.max):
                self.prepare_solver(path.state)
                bounds.append(operation(expr))
                self.check_time()
            profile = {'type':kind,'domain':[0,65535],'min':bounds[0],'max':bounds[1]}
        key = f'0x{instruction.address:x}'
        profile.update(source=sym.name if sym else ('memory' if origin else 'register'),
                       addressing=instruction.body)
        self.data_profile[key] = merge_data_profiles(self.data_profile.get(key),profile)

    def pop(self, path, size):
        sp = self.reg(path,1)
        value, _ = self.load(path,sp,size)
        self.setreg(path,1,sp+size)
        return resize(value,32)

    def handle_target(self, frame):

        path, instruction, address = frame.path, frame.instruction, frame.resolved_target
        if address == instruction.address+instruction.length:
            self.finish_metadata(path,instruction)
        def transfer(target):
            return [Frame(path,instruction=instruction,target=resize(target,32))]
        if address in self.trampolines:
            kind = self.trampolines[address]
            self.setreg(path,2,self.reg(path,4))
            if kind.startswith(('branch','call')):
                if kind.startswith('branch') or path.indirect_callee: self.record_transfer(path,instruction)
                dst = resize(self.reg(path,6),16 if kind.endswith('16') else 20)
                if kind.startswith('branch'):
                    if self.require_branch_markers:
                        marker,_ = self.load(path,resize(dst,32),4)
                        if marker.symbolic or marker.concrete_value != 0x43034303:
                            raise ExecutionError('CADA branch target lacks two NOP markers')
                    dst = dst+2
                self.setreg(path,6,resize(dst,32))
                return transfer(dst)
            if kind.startswith('return'):
                self.record_transfer(path,instruction)
                dst = self.pop(path,2 if kind.endswith('16') else 4)
                self.setreg(path,6,dst)
                self.model_gpio_return(path,instruction)
                return transfer(dst)
            if kind == 'reti':
                raise ExecutionError('interrupt return reached without an interrupt context (S1 has no ISR)')
            if kind == 'read':
                self.setreg(path,6,resize(self.reg(path,5),16))
            else:
                src = resize(self.reg(path,5),16)
                dst = resize(self.reg(path,6),20 if kind.endswith('x') else 16)
                base = kind.removesuffix('x')
                if base == 'mov': value = src
                else:
                    old, _ = self.load(path,resize(dst,32),2)
                    carry = resize(self.reg(path,4)&1,16)
                    if base == 'xor': value = old ^ src
                    elif base == 'add': value = old+src
                    elif base == 'addc': value = old+src+carry
                    elif base == 'sub': value = old-src
                    elif base == 'subc': value = old-src-(1-carry)
                    elif base == 'dadd':
                        value = cp.BVV(0,16)
                        for shift in range(0,16,4):
                            digit = resize(old[shift+3:shift],16)+resize(src[shift+3:shift],16)+carry
                            carry = boolean(cp.UGT(digit,9),16)
                            digit = cp.If(digit>9,digit-10,digit)
                            value = value | ((digit&15)<<shift)
                    else: raise ExecutionError(f'unimplemented trampoline {kind}')
                self.store(path,resize(dst,32),value)
                self.setreg(path,8,resize(self.reg(path,8)+1,16))
            return transfer(self.pop(path,4 if instruction.mnemonic.startswith('CALLA') else 2))
        if 0xfc00 <= address <= 0xff7f: raise ExecutionError(f'unknown CADA trampoline: 0x{address:x}')
        name = self.skip_symbols.get(address)
        if name in ('exit','_exit'): raise ExecutionError(f'{name} reached before main returned')
        if name in ('memset','memmove','memcpy') and not self.collect_writes:
            dst = self.concrete(path,self.reg(path,12),'libc destination')
            src = self.reg(path,13)
            count = self.concrete(path,self.reg(path,14),'libc length')
            values = []
            for i in range(count):
                self.check_time()
                values.append(resize(src,8) if name=='memset' else self.load(path,src+i,1)[0])
            for i,value in enumerate(values): self.store(path,cp.BVV(dst+i,32),value)
            return transfer(self.pop(path,4 if instruction.mnemonic.startswith('CALLA') else 2))
        path.pc = address
        self.setreg(path,0,cp.BVV(address,32))
        return [Frame(path)]

    def finish_metadata(self,path,ins):
        self.record_r5(path,ins)
        if ins.mnemonic.startswith('MOV') and re.search(r',\s*R6\b',ins.body,re.I):
            path.indirect_callee = not ins.body.lstrip().startswith('#')

    def finish_instruction(self, frame):
        path,ins = frame.path,frame.instruction
        self.finish_metadata(path,ins)
        path.pc = ins.address+ins.length
        return [Frame(path)]

    def step(self, frame):

        path = frame.path
        if frame.target is not None:
            values = self.addresses(path.state,resize(frame.target,32))
            forks = []
            for address in values:
                self.check_time()
                child = path.copy() if frame.target.symbolic else path
                if frame.target.symbolic: child.state.add_constraints(frame.target == address)
                forks.append(Frame(child,instruction=frame.instruction,resolved_target=address))
            return forks
        if frame.resolved_target is not None: return self.handle_target(frame)
        if frame.instruction is None:
            ins = self.image.decode(path.pc)
            self.covered.add(ins.address)
            self.setreg(path,0,cp.BVV(ins.address,32))
            frame.instruction = ins
        ins,index,temps = frame.instruction,frame.index,frame.temps
        if index == len(ins.ops): return self.finish_instruction(frame)
        if index < 0 or index > len(ins.ops): raise ExecutionError('P-code branch index out of bounds')
        op = ins.ops[index]
        name = op.opcode.name
        if name == 'IMARK':
            frame.index += 1
            return [frame]
        if name in ('BRANCH','CBRANCH') and op.inputs[0].space.name == 'const':
            target = op.inputs[0]
            offset = target.offset
            if offset & (1 << (target.size*8-1)): offset -= 1 << (target.size*8)
            if name == 'BRANCH':
                frame.index += offset
                return [frame]
            condition = self.read_vn(path,op.inputs[1],temps) != 0
            if cp.is_true(condition) or cp.is_false(condition):
                frame.index=index+offset if cp.is_true(condition) else index+1
                return [frame]
            yes,no = self.feasible(path,condition),self.feasible(path,cp.Not(condition))
            if yes != no:


                path.state.solver.downsize()
            forks = []
            for possible,constraint,next_index in ((yes,condition,index+offset),(no,cp.Not(condition),index+1)):
                if possible:


                    child=frame.fork() if yes and no and next_index==index+offset else frame
                    child.path.state.add_constraints(constraint)
                    child.index=next_index
                    forks.append(child)
            if self.seed_choice(condition) is True:forks.reverse()
            return forks
        if name in ('BRANCH','CBRANCH','CALL','CALLIND','RETURN','BRANCHIND'):
            if name == 'CBRANCH':
                condition = self.read_vn(path,op.inputs[1],temps) != 0
                if cp.is_true(condition):
                    return [Frame(path,instruction=ins,target=cp.BVV(op.inputs[0].offset,32))]
                if cp.is_false(condition):
                    frame.index=index+1
                    return [frame]
                yes,no = self.feasible(path,condition),self.feasible(path,cp.Not(condition))
                if yes != no:
                    path.state.solver.downsize()
                forks = []
                if yes:
                    child=path.copy() if no else path
                    child.state.add_constraints(condition)
                    forks.append(Frame(child,instruction=ins,target=cp.BVV(op.inputs[0].offset,32)))
                if no:
                    child=frame
                    child.path.state.add_constraints(cp.Not(condition))


                    child.index=index+1
                    forks.append(child)
                if self.seed_choice(condition) is True:forks.reverse()
                return forks
            if name in ('CALLIND','RETURN','BRANCHIND'): self.record_transfer(path,ins)
            if name == 'RETURN': self.model_gpio_return(path,ins)
            target = cp.BVV(op.inputs[0].offset,32) if name in ('BRANCH','CALL') else self.read_vn(path,op.inputs[0],temps)
            return [Frame(path,instruction=ins,target=resize(target,32))]
        if name == 'LOAD':
            ptr = self.read_vn(path,op.inputs[1],temps)
            if ins.extended_memory: ptr = resize(resize(ptr,20),32)
            value,origin = self.load(path,ptr,op.output.size)
        elif name == 'STORE':
            ptr = self.read_vn(path,op.inputs[1],temps)
            if ins.extended_memory: ptr = resize(resize(ptr,20),32)
            self.store(path,ptr,self.read_vn(path,op.inputs[2],temps))
            frame.index += 1
            return [frame]
        elif name == 'CALLOTHER': raise ExecutionError(f'unimplemented user operation: {op}')
        elif getattr(op,'indexed_address',None) is not None:
            base_node,displacement=op.indexed_address
            base=resize(self.read_vn(path,base_node,temps),20)
            signed=displacement if displacement<0x8000 else displacement-0x10000
            address=resize(base,32)+cp.BVV(signed & 0xffffffff,32)
            value=cp.If(cp.UGE(base,0x10000),address & 0xfffff,address & 0xffff)
            origin=None
        else:
            args,input_origins = [],[]
            for vn in op.inputs:
                if vn.space.name.lower() == 'ram':
                    argument,input_origin = self.load(path,cp.BVV(vn.offset,32),vn.size)
                else:
                    argument = self.read_vn(path,vn,temps)
                    key = self.origin_key(vn)
                    input_origin = frame.origins.get(key,path.origins.get(key))
                args.append(argument)
                input_origins.append(input_origin)
            value = scalar_operation(name,args,op.output.size*8)
            origin = None
            if name in ('COPY','INT_ZEXT','INT_SEXT','SUBPIECE'):
                origin=input_origins[0]
        self.write_vn(path,op.output,value,temps)
        key=self.origin_key(op.output)
        frame.origins[key]=origin
        if op.output.space.name == 'register': path.origins[key]=origin
        frame.index += 1
        return [frame]

    def run(self):
        active = [Frame(self.initial_state())]
        quantum=0
        completion_scheduled=False
        required=(math.ceil(len(self.image.application_instructions)*self.completion_code_target/100)
                  if self.completion_code_target is not None else None)
        while active:
            if (self.progress_output is not None and quantum%2048==0 and
                    time.monotonic()>=self.next_progress):
                self.write_progress(active)
            if self.completion_code_target is not None:
                if (self.completion_phase_started is None and quantum%1024==0 and
                        len(self.covered & self.image.application_instructions)>=required):
                    self.completion_phase_started=time.monotonic()-self.search_started
                    self.completed_at_completion_start=self.completed
                if self.completion_phase_started is not None and not completion_scheduled:


                    def completion_priority(frame):
                        stack=self.reg(frame.path,1)
                        stack_address=stack.concrete_value if not stack.symbolic else 0
                        return stack_address,-len(frame.path.state.solver.constraints)
                    index=max(range(len(active)),key=lambda i:completion_priority(active[i]))
                    active.append(active.pop(index))
                    completion_scheduled=True
            if self.search=='coverage' and self.completion_phase_started is None and quantum>=self.schedule_quantum:
                self.schedule(active)
                quantum=0
            frame=active[-1]
            if frame.path.pc == RETURN_SENTINEL and frame.instruction is None:
                self.completed += 1
                active.pop()
                continue
            if time.monotonic() >= self.deadline:
                self.partial = len(active)
                break
            try:
                children=self.step(frame)
                if self.search=='coverage':
                    for child in children:
                        child.path.schedule_stack=None
                        if child.path.schedule_order is None:
                            child.path.schedule_order=self.schedule_clock
                            self.schedule_clock+=1
                active[-1:] = children
                quantum+=1
            except TimeLimit:
                self.partial = len(active)
                break
            except ProgramControlFault as exc:
                if not self.isolate_program_faults:
                    self.errors.append(f'0x{frame.path.pc:x}: {type(exc).__name__}: {exc}')
                    raise ExecutionError(self.errors[-1]) from exc


                active.pop()
            except Exception as exc:
                if time.monotonic() >= self.deadline:
                    self.partial = len(active)
                    break
                self.errors.append(f'0x{frame.path.pc:x}: {type(exc).__name__}: {exc}')
                raise ExecutionError(self.errors[-1]) from exc
        denominator = self.completed+self.partial
        result={'path_percent':100*self.completed/denominator if denominator else None,
                'code_percent':100*len(self.covered & self.image.application_instructions)/len(self.image.application_instructions),
                'completed_paths':self.completed,'partially_completed_paths':self.partial,
                'executed_instructions':len(self.covered & self.image.application_instructions),
                'total_instructions':len(self.image.application_instructions)}
        if self.completion_code_target is not None:
            result.update(completion_code_target=self.completion_code_target,
                          completion_phase_started_seconds=self.completion_phase_started,
                          completed_paths_at_completion_start=self.completed_at_completion_start)
        if self.progress_error is not None:
            result['progress_output_error']=self.progress_error
        return result

    def write_progress(self,active):

        self.next_progress=time.monotonic()+60
        count=len(self.covered & self.image.application_instructions)
        denominator=self.completed+len(active)
        record={'interim_only':True,'elapsed_seconds':time.monotonic()-self.search_started,
                'completed_paths':self.completed,'frontier_paths':len(active),
                'path_percent':100*self.completed/denominator if denominator else None,
                'code_percent':100*count/len(self.image.application_instructions),
                'executed_instructions':count,'total_instructions':len(self.image.application_instructions),
                'completion_phase_started_seconds':self.completion_phase_started,
                'active_pc':hex(active[-1].path.pc) if active else None}
        try:
            output=Path(self.progress_output)
            temporary=output.with_suffix(output.suffix+'.tmp')
            temporary.write_text(json.dumps(record,indent=2)+'\n')
            temporary.replace(output)
        except OSError as exc:
            self.progress_error=str(exc)
            self.progress_output=None

    def scheduled_pc(self,frame):
        address=frame.resolved_target
        if address is None and frame.target is not None and not frame.target.symbolic:
            address=frame.target.concrete_value
        if address is not None:
            kind=self.trampolines.get(address,'')
            if kind.startswith(('call','branch')):
                target=self.reg(frame.path,6)
                return target.concrete_value if not target.symbolic else frame.path.pc
            if kind:return frame.path.pc
            return address
        if frame.instruction is not None and frame.index==len(frame.instruction.ops):
            return frame.instruction.address+frame.instruction.length
        return frame.path.pc

    def schedule(self,active):


        for frame in active:
            if frame.path.schedule_order is None:
                frame.path.schedule_order=self.schedule_clock
                self.schedule_clock+=1
            if frame.path.schedule_stack is None:
                stack=self.reg(frame.path,1)
                frame.path.schedule_stack=stack.concrete_value if not stack.symbolic else 0xffffffff
        self.schedule_decisions+=1
        if self.schedule_decisions%8==0:
            index=min(range(len(active)),key=lambda i:active[i].path.schedule_order)
        else:
            novel=next((i for i in range(len(active)-1,-1,-1)
                        if self.scheduled_pc(active[i]) not in self.covered),None)
            index=(novel if novel is not None else
                   min(range(len(active)),key=lambda i:(active[i].path.schedule_stack,-i)))
        selected=active.pop(index)
        selected.path.schedule_order=self.schedule_clock
        self.schedule_clock+=1
        active.append(selected)


def default_source(binary):
    adjacent = Path(binary).resolve().with_suffix('.c')
    if adjacent.is_file():
        return adjacent
    return Path(__file__).resolve().parents[2]/'APP'/'S1'/(Path(binary).stem+'.c')


def quiet_logs():
    logging.getLogger('angr').setLevel(logging.ERROR)
    logging.getLogger('cle').setLevel(logging.ERROR)
