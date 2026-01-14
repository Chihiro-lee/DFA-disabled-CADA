import angr
import claripy
import pypcode
import subprocess
import sys
import argparse
import re
from collections import defaultdict
from angr_platforms.msp430 import arch_msp430, lift_msp430, simos_msp430

# MSP430F5529 UART interrupt vector definition
UART_INTERRUPT_VECTOR = {
    'USCIA0_RX': 0xFFDE,  # USCI_A0 receive interrupt vector
    'USCIA0_TX': 0xFFE0,  # USCI_A0 transmit interrupt vector
    'USCIA1_RX': 0xFFDC,  # USCI_A1 receive interrupt vector
    'USCIA1_TX': 0xFFDA,  # USCI_A1 transmit interrupt vector
    'USCIB0_RX': 0xFFE2,  # USCI_B0 receive interrupt vector
    'USCIB0_TX': 0xFFE4,  # USCI_B0 transmit interrupt vector
}

# UART memory-mapped registers (MSP430F5529)
UART_REGISTERS = {
    'UCA0CTLW0': 0x05C0,   # USCI_A0 control word register
    'UCA0BRW': 0x05C6,     # USCI_A0 baud rate register
    'UCA0MCTLW': 0x05C8,   # USCI_A0 modulation control register
    'UCA0STAT': 0x05CA,    # USCI_A0 status register
    'UCA0RXBUF': 0x05CC,   # USCI_A0 receive buffer
    'UCA0TXBUF': 0x05CE,   # USCI_A0 transmit buffer
    'UCA0IE': 0x05DD,      # USCI_A0 interrupt enable
    'UCA0IFG': 0x05DC,     # USCI_A0 interrupt flag
    # USCI_A1 registers
    'UCA1CTLW0': 0x0600,   # USCI_A1 control word register
    'UCA1BRW': 0x0606,     # USCI_A1 baud rate register
    'UCA1MCTLW': 0x0608,   # USCI_A1 modulation control register
    'UCA1STAT': 0x060A,    # USCI_A1 status register
    'UCA1RXBUF': 0x060C,   # USCI_A1 receive buffer
    'UCA1TXBUF': 0x060E,   # USCI_A1 transmit buffer
    'UCA1IE': 0x061D,      # USCI_A1 interrupt enable
    'UCA1IFG': 0x061C,     # USCI_A1 interrupt flag
}

def extract_apptext_section(input_file, output_file="apptext.bin"):
    result = subprocess.run([
        "/home/lee/0411PISTIS_modified/toolchain/compiler/msp430-gcc-9.2.0.50_linux64_original/bin/msp430-elf-objcopy",
        "-O", "binary", "-j", ".text", input_file, output_file
    ], check=True)
    print(f"finished! → {output_file}")

    try:
        result = subprocess.run([
            "/home/lee/0411PISTIS_modified/toolchain/compiler/msp430-gcc-9.2.0.50_linux64_original/bin/msp430-elf-objdump",
            "-h", input_file
        ], capture_output=True, text=True, check=True)
        vma = 0x4400
        for line in result.stdout.splitlines():
            if ".appText" in line:
                parts = line.split()
                vma = int(parts[3], 16)
                print(f" .text VMA: 0x{vma:04x}")
                break
        return vma
    except:
        print("cannot get VMA, use default code start address: 0x4400")
        return 0x4400

def merge_intervals(intervals):
    if not intervals:
        return []
    intervals = sorted(intervals, key=lambda x: x[0])
    merged = [intervals[0]]
    for current in intervals[1:]:
        last = merged[-1]
        if current[0] <= last[1] + 1:
            merged[-1] = (last[0], max(last[1], current[1]))
        else:
            merged.append(current)
    return merged

def write_attack_file_lines(output_file, range_lines):
    try:
        with open(output_file, "w", encoding="utf-8") as f:
            for line in range_lines:
                f.write(line + "\n")
        print(f"Updated {output_file}\n")
    except Exception as e:
        print(f"write file failed: {e}")

def symbolic_execution(binary_file, base_addr, output_file=None, enable_uart=False):
    print("=" * 80)
    print("PHASE 1: Loading binary and creating project")
    print("=" * 80)
    
    proj = angr.Project(binary_file, arch='MSP430', main_opts={
                'backend': 'blob',
                'base_addr': base_addr,
                'entry_point': base_addr
            },
            auto_load_libs=False)
    
    print(f"✓ Project created: base_addr=0x{base_addr:04x}, entry=0x{base_addr:04x}")
    print(f"✓ Architecture: {proj.arch}")
    if enable_uart:
        print(f"✓ UART interrupt support: ENABLED (A0 + A1)")

    print("\n" + "=" * 80)
    print("PHASE 2: Disassembling binary with pypcode")
    print("=" * 80)
    
    ctx = pypcode.Context("TI_MSP430X:LE:32:default")
    with open(binary_file, "rb") as f:
        data = f.read()
    print(f"✓ Loaded {len(data)} bytes")

    instructions = {}
    off = 0
    disasm_count = 0
    while off < len(data):
        addr = base_addr + off
        try:
            slice_bytes = data[off:off+12]
            dis = ctx.disassemble(slice_bytes, addr)
            if not dis.instructions:
                off += 2
                continue
            insn = dis.instructions[0]
            pcode = ctx.translate(slice_bytes, addr)
            instructions[addr] = (insn.mnem, insn.body, insn.length, pcode.ops)
            disasm_count += 1
            off += insn.length
        except Exception as e:
            print(f"  Warning: Failed to disassemble at offset {off} (addr 0x{addr:04x}): {e}")
            off += 2
    
    print(f"✓ Disassembled {disasm_count} instructions")
    print(f"  Address range: 0x{base_addr:04x} - 0x{base_addr + off:04x}")

    print("\n" + "=" * 80)
    print("PHASE 3: Finding MOV.B R5, R6 injection points")
    print("=" * 80)
    
    mov_addrs = []
    debug_mov_list = []

    for addr in sorted(instructions):
        mnem, body, length, ops = instructions[addr]
        mnem_lower = mnem.lower().strip()
        body_clean = ' '.join(body.split())
        if mnem_lower in ('mov.b', 'movb') and ',' in body_clean:
            parts = [p.strip().lower() for p in body_clean.split(',')]
            if len(parts) >= 2 and parts[0] == 'r5' and parts[1] == 'r6':
                mov_addrs.append(addr)
                debug_mov_list.append((addr, mnem, body, "MOV.B R5, R6"))

    print(f"✓ Found {len(mov_addrs)} MOV.B R5, R6 instructions.")
    
    if mov_addrs:
        print("  Injection point addresses:")
        for i, addr in enumerate(mov_addrs):
            print(f"    R5_{i+1}: 0x{addr:04x}")
    else:
        print("  ⚠ WARNING: No injection points found!")

    x = len(mov_addrs)
    if x == 0:
        print("\n⚠ No MOV.B R5, R6 points → using full range")
        range_lines = ["0x0000--0xffff"]
        if output_file:
            write_attack_file_lines(output_file, range_lines)
        else:
            print("\nNo --output, echo range_lines:")
            print("0x0000--0xffff")
        return

    print("\n" + "=" * 80)
    print("PHASE 4: Collecting input ranges for R5")
    print("=" * 80)
    print(f"Please provide {x} range(s) for R5:")
    print("  Integer/hex:   0x0000 0xffff")
    print("  Float [0~1]:   0 0.5")

    ranges = []
    for i in range(x):
        while True:
            try:
                inp = input(f"R5_{i+1} (min max): ").strip()
                parts = inp.split()
                if len(parts) != 2:
                    raise ValueError("Need two values")
                min_str, max_str = parts
                if '.' in min_str or '.' in max_str:
                    min_val = float(min_str)
                    max_val = float(max_str)
                    rtype = 'float'
                else:
                    min_val = int(min_str, 0)
                    max_val = int(max_str, 0)
                    rtype = 'int'
                if min_val > max_val:
                    raise ValueError("min > max")
                ranges.append((min_val, max_val, rtype, mov_addrs[i]))
                if rtype == 'float':
                    print(f"  ✓ Range {i+1}: {min_val} - {max_val} (float)")
                else:
                    print(f"  ✓ Range {i+1}: 0x{min_val:04x} - 0x{max_val:04x} (int)")
                break
            except Exception as e:
                print(f"  ✗ Invalid: {e}. Try again.")

    print("\n✓ Collected all ranges:")
    for i, (minv, maxv, typ, _) in enumerate(ranges):
        if typ == 'float':
            print(f"  R5_{i+1} : float {minv} -- {maxv}")
        else:
            print(f"  R5_{i+1} : 0x{minv:04x} -- 0x{maxv:04x}")

    print("\n" + "=" * 80)
    print("PHASE 5: Setting up symbolic execution hooks")
    print("=" * 80)
    
    SR_BIT_MAP = {
        16: ('Z', 1), 17: ('C', 0), 18: ('N', 2), 19: ('V', 8),
        20: ('GIE', 3), 21: ('CPUOFF', 4), 22: ('OSCOFF', 5),
        23: ('SCG0', 6), 24: ('SCG1', 7),
    }

    def read_vn(state, temps, vn):
        space = vn.space.name
        if space == 'register':
            offset = vn.offset
            if offset in SR_BIT_MAP:
                sr = state.registers.load('sr')
                bitpos = SR_BIT_MAP[offset][1]
                return (sr >> bitpos) & 1
            elif 0 <= offset <= 15:
                reg_name = ['ip','sp','sr','r3','r4','r5','r6','r7','r8','r9','r10','r11','r12','r13','r14','r15'][offset]
                return state.registers.load(reg_name, size=vn.size)
            else:
                return claripy.BVS(f"reg_{offset}", vn.size*8)
        if space == 'RAM':
            return state.memory.load(vn.offset, size=vn.size, endness='Iend_LE')
        if space == 'const':
            return claripy.BVV(vn.offset, vn.size*8)
        if space == 'unique':
            key = vn.offset
            if key not in temps:
                temps[key] = claripy.BVS(f"tmp_{key:x}", vn.size*8)
            return temps[key]
        raise NotImplementedError(f"read {space}")

    def write_vn(state, temps, vn, val):
        space = vn.space.name
        if space == 'register':
            offset = vn.offset
            if offset in SR_BIT_MAP:
                sr = state.registers.load('sr')
                bitpos = SR_BIT_MAP[offset][1]
                mask = claripy.BVV(1 << bitpos, 16)
                sr = claripy.If(val != 0, sr | mask, sr & ~mask)
                state.registers.store('sr', sr)
            elif 0 <= offset <= 15:
                reg_name = ['ip','sp','sr','r3','r4','r5','r6','r7','r8','r9','r10','r11','r12','r13','r14','r15'][offset]
                state.registers.store(reg_name, val)
        elif space == 'RAM':
            state.memory.store(vn.offset, val, endness='Iend_LE')
        elif space == 'unique':
            temps[vn.offset] = val

    hook_call_count = [0]
    intervals_by_idx = defaultdict(list)
    executed_addr_log = []
    ip_transition_log = []

    def safe_eval(value, state, fallback_method='min'):
        """Safely evaluate a value, handling multi-value cases and BV objects"""
        try:
            if not hasattr(value, 'symbolic') or not value.symbolic:
                return int(value) if not isinstance(value, int) else value
            
            try:
                vals = state.solver.eval(value, 2)
                if len(vals) == 1:
                    return vals[0]
                if fallback_method == 'min':
                    return state.solver.min(value)
                else:
                    return vals[0]
            except:
                if fallback_method == 'min':
                    return state.solver.min(value)
                else:
                    return state.solver.max(value)
        except Exception as e:
            return 0

    def make_uart_interrupt_hook(interrupt_type='RX', uart_channel='A0'):
        """Create UART interrupt handler hook (MSP430F5529) - supports A0 and A1"""
        def uart_hook(state):
            hook_call_count[0] += 1
            
            # Select registers based on channel
            if uart_channel == 'A0':
                rxbuf_reg = 'UCA0RXBUF'
                txbuf_reg = 'UCA0TXBUF'
                ifg_reg = 'UCA0IFG'
            elif uart_channel == 'A1':
                rxbuf_reg = 'UCA1RXBUF'
                txbuf_reg = 'UCA1TXBUF'
                ifg_reg = 'UCA1IFG'
            else:
                return
            
            # Simulate UART interrupt handling
            if interrupt_type == 'RX':
                # Receive interrupt: read data from receive buffer
                rx_data = state.memory.load(UART_REGISTERS[rxbuf_reg], 1, endness='Iend_LE')
                state.regs.r12 = rx_data  # R12 typically used for return value
                # Clear receive interrupt flag
                ifg = state.memory.load(UART_REGISTERS[ifg_reg], 1, endness='Iend_LE')
                ifg = ifg & claripy.BVV(0xFE, 8)  # Clear UCRXIFG bit
                state.memory.store(UART_REGISTERS[ifg_reg], ifg, endness='Iend_LE')
            elif interrupt_type == 'TX':
                # Transmit interrupt: write to transmit buffer
                tx_data = state.regs.r12
                state.memory.store(UART_REGISTERS[txbuf_reg], tx_data, endness='Iend_LE')
                # Clear transmit interrupt flag
                ifg = state.memory.load(UART_REGISTERS[ifg_reg], 1, endness='Iend_LE')
                ifg = ifg & claripy.BVV(0xFD, 8)  # Clear UCTXIFG bit
                state.memory.store(UART_REGISTERS[ifg_reg], ifg, endness='Iend_LE')
            
            # Restore return address from stack
            sp_val = safe_eval(state.regs.sp, state, 'min')
            ret_addr = state.memory.load(sp_val, 2, endness='Iend_LE')
            ret_addr_val = safe_eval(ret_addr, state, 'min')
            state.regs.ip = claripy.BVV(ret_addr_val, 16)
            state.regs.sp = claripy.BVV(sp_val + 2, 16)
        
        return uart_hook

    def make_combined_hook(addr, ops, length, is_injection_point=False, injection_index=None):
        def combined_hook(state):
            hook_call_count[0] += 1
            executed_addrs.add(addr)
            
            if len(executed_addr_log) < 50:
                executed_addr_log.append((addr, is_injection_point, len(simgr.active)))
            
            old_ip_val = addr
            next_ip = None
            
            if is_injection_point:
                if 'current_index' not in state.globals:
                    state.globals['current_index'] = 0
                    state.globals['r5_syms'] = []
                index = state.globals['current_index']
                
                if index > 0:
                    prev_sym = state.globals['r5_syms'][index - 1]
                    if state.solver.satisfiable():
                        try:
                            minv = state.solver.min(prev_sym)
                            maxv = state.solver.max(prev_sym)
                            intervals_by_idx[index - 1].append((minv, maxv))
                        except:
                            pass
                
                min_val, max_val, rtype, _ = ranges[index]
                if rtype == 'float':
                    min_i = max(0, int(min_val * 65535.0))
                    max_i = min(65535, int(max_val * 65535.0))
                else:
                    min_i = max(0, min_val)
                    max_i = min(65535, max_val)
                sym = claripy.BVS(f"R5_input_{index}", 16)
                state.add_constraints(sym >= min_i)
                state.add_constraints(sym <= max_i)
                state.regs.r5 = sym
                state.globals['r5_syms'].append(sym)
                state.globals['current_index'] += 1
            
            temps = {}
            for op_idx, op in enumerate(ops):
                try:
                    inputs = [read_vn(state, temps, i) for i in op.inputs]
                except Exception as e:
                    continue
                
                try:
                    if op.opcode == pypcode.OpCode.COPY:
                        val = inputs[0]
                    elif op.opcode == pypcode.OpCode.INT_ADD:
                        val = inputs[0] + inputs[1]
                    elif op.opcode == pypcode.OpCode.INT_SUB:
                        val = inputs[0] - inputs[1]
                    elif op.opcode == pypcode.OpCode.INT_AND:
                        val = inputs[0] & inputs[1]
                    elif op.opcode == pypcode.OpCode.INT_OR:
                        val = inputs[0] | inputs[1]
                    elif op.opcode == pypcode.OpCode.INT_XOR:
                        val = inputs[0] ^ inputs[1]
                    elif op.opcode == pypcode.OpCode.INT_ZEXT:
                        val = inputs[0].zero_extend(op.output.size*8 - inputs[0].length)
                    elif op.opcode == pypcode.OpCode.INT_SEXT:
                        val = inputs[0].sign_extend(op.output.size*8 - inputs[0].length)
                    elif op.opcode == pypcode.OpCode.LOAD:
                        val = state.memory.load(inputs[1], size=op.output.size, endness='Iend_LE')
                    elif op.opcode == pypcode.OpCode.STORE:
                        state.memory.store(inputs[1], inputs[2], endness='Iend_LE')
                        continue
                    elif op.opcode == pypcode.OpCode.BRANCH:
                        next_ip = inputs[0]
                        continue
                    elif op.opcode == pypcode.OpCode.CBRANCH:
                        condition = inputs[0]
                        target = inputs[1]
                        
                        if hasattr(target, 'symbolic') and target.symbolic:
                            target_val = safe_eval(target, state, 'min')
                        else:
                            target_val = int(target) if not isinstance(target, int) else target
                        
                        if hasattr(condition, 'symbolic') and condition.symbolic:
                            test_state = state.copy()
                            test_state.add_constraints(condition != 0)
                            if test_state.solver.satisfiable():
                                state.add_constraints(condition != 0)
                                next_ip = target_val
                            else:
                                state.add_constraints(condition == 0)
                                next_ip = addr + length
                        else:
                            cond_val = int(condition) if not isinstance(condition, int) else condition
                            if cond_val != 0:
                                next_ip = target_val
                            else:
                                next_ip = addr + length
                        continue
                    else:
                        if op.output:
                            val = claripy.BVS(f"unimp_{op.opcode.name}", op.output.size*8)
                        else:
                            continue

                    if op.output:
                        write_vn(state, temps, op.output, val)
                except Exception as e:
                    continue
            
            # Set next IP - use safe_eval to handle all cases including BV objects
            if next_ip is not None:
                next_ip_val = safe_eval(next_ip, state, 'min')
                state.regs.ip = claripy.BVV(next_ip_val, 16)
            else:
                state.regs.ip = claripy.BVV(addr + length, 16)
            
            # Log IP transition
            if len(ip_transition_log) < 50:
                try:
                    if next_ip is None:
                        new_ip_val = addr + length
                    else:
                        new_ip_val = safe_eval(next_ip, state, 'min')
                    ip_transition_log.append((addr, old_ip_val, new_ip_val, len(ops)))
                except:
                    pass

        return combined_hook

    def make_fallback_hook(step_len=2):
        def _fallback(state):
            hook_call_count[0] += 1
            try:
                current_ip = state.regs.ip
                if hasattr(current_ip, 'symbolic') and current_ip.symbolic:
                    current_ip_val = safe_eval(current_ip, state, 'min')
                else:
                    current_ip_val = int(current_ip) if not isinstance(current_ip, int) else current_ip
                executed_addrs.add(current_ip_val)
                state.regs.ip = claripy.BVV(current_ip_val + step_len, 16)
            except:
                state.regs.ip = state.regs.ip + step_len
        return _fallback

    # Install UART interrupt hooks (if enabled)
    uart_hook_count = 0
    if enable_uart:
        print("  Installing UART interrupt hooks...")
        try:
            # Install hooks for UART interrupt vectors
            for vector_name, vector_addr in UART_INTERRUPT_VECTOR.items():
                # Extract channel and type
                if 'A0' in vector_name:
                    channel = 'A0'
                elif 'A1' in vector_name:
                    channel = 'A1'
                else:
                    channel = 'A0'
                
                if 'RX' in vector_name:
                    proj.hook(vector_addr, make_uart_interrupt_hook('RX', channel), length=2)
                    uart_hook_count += 1
                elif 'TX' in vector_name:
                    proj.hook(vector_addr, make_uart_interrupt_hook('TX', channel), length=2)
                    uart_hook_count += 1
            print(f"  ✓ Installed {uart_hook_count} UART interrupt hooks (A0 + A1)")
        except Exception as e:
            print(f"  ⚠ Warning: Could not install UART hooks: {e}")

    start = base_addr
    end = base_addr + len(data)
    covered = set(instructions.keys())
    fallback_count = 0
    for a in range(start, end, 2):
        if a not in covered:
            proj.hook(a, make_fallback_hook(2), length=2)
            fallback_count += 1
    print(f"  Installed {fallback_count} fallback hooks for undecoded bytes")

    hook_count = 0
    injection_count = 0
    for addr, (mnem, body, length, ops) in instructions.items():
        if addr in mov_addrs:
            idx = mov_addrs.index(addr)
            hook_func = make_combined_hook(addr, ops, length, is_injection_point=True, injection_index=idx)
            injection_count += 1
        else:
            hook_func = make_combined_hook(addr, ops, length, is_injection_point=False)
        proj.hook(addr, hook_func, length=length)
        hook_count += 1
    
    print(f"✓ Installed {hook_count} pcode hooks ({injection_count} injection points)")

    executed_addrs = set()

    print("\n" + "=" * 80)
    print("PHASE 6: Starting symbolic execution")
    print("=" * 80)
    
    state = proj.factory.entry_state(add_options={
        angr.options.ZERO_FILL_UNCONSTRAINED_MEMORY,
        angr.options.ZERO_FILL_UNCONSTRAINED_REGISTERS,
    })
    state.regs.sp = claripy.BVV(0x2400, 16)
    state.regs.r5 = claripy.BVV(0, 16)

    print(f"✓ Initial state created:")
    print(f"  SP = 0x{state.solver.eval(state.regs.sp):04x}")
    print(f"  IP = 0x{state.solver.eval(state.regs.ip):04x}")
    print(f"  R5 = 0x{state.solver.eval(state.regs.r5):04x}")

    simgr = proj.factory.simulation_manager(state, save_unconstrained=True)
    print(f"\n✓ Simulation manager created")
    print(f"  Starting exploration from 0x{base_addr:04x}")
    
    max_steps = 100000
    
    try:
        print(f"  Max steps: {max_steps}")
        
        step_count = 0
        while step_count < max_steps and len(simgr.active) > 0:
            simgr.step()
            step_count += 1
            if step_count % 2000 == 0:
                print(f"  [{step_count}/{max_steps}] Active: {len(simgr.active)}, Deadended: {len(simgr.deadended)}, Errored: {len(simgr.errored)}")
        
        print(f"\n✓ Exploration completed: {step_count} steps, {len(simgr.active)} active states remaining")
    except Exception as e:
        print(f"\n✗ Exploration failed: {type(e).__name__}: {e}")
        import traceback
        traceback.print_exc()
    
    print("\n" + "=" * 80)
    print("PHASE 7: Analyzing execution results")
    print("=" * 80)
    
    print(f"Active states: {len(simgr.active)}")
    print(f"Deadended states: {len(simgr.deadended)}")
    print(f"Unconstrained states: {len(simgr.unconstrained)}")
    print(f"Errored states: {len(simgr.errored)}")
    
    print(f"\n⚠ EXECUTION TRACE (first {len(executed_addr_log)} addresses):")
    for i, (addr, is_inj, active_cnt) in enumerate(executed_addr_log):
        inj_mark = " [INJECTION]" if is_inj else ""
        print(f"  {i+1}. 0x{addr:04x}{inj_mark} (active states: {active_cnt})")
    
    print(f"\n⚠ IP TRANSITIONS (first {len(ip_transition_log)} hooks):")
    for i, (from_addr, old_ip, new_ip, op_count) in enumerate(ip_transition_log):
        print(f"  {i+1}. From 0x{from_addr:04x}: IP 0x{old_ip:04x} → 0x{new_ip:04x} ({op_count} ops)")
        if new_ip < 0x4400:
            print(f"      ⚠ WARNING: IP went below base address!")
    
    if simgr.deadended:
        print(f"\n⚠ {len(simgr.deadended)} deadended states")
        for i, st in enumerate(simgr.deadended[:3]):
            try:
                print(f"   State {i}: addr=0x{st.addr:04x}, satisfiable={st.solver.satisfiable()}")
            except Exception as e:
                print(f"   State {i}: error - {e}")
    
    if simgr.errored:
        print(f"\n✗ ERROR DETAILS ({len(simgr.errored)} total):")
        for i, err in enumerate(simgr.errored[:3]):
            print(f"\n  Error {i+1}:")
            print(f"    State addr: 0x{err.state.addr:04x}")
            print(f"    Error type: {type(err.error).__name__}")
            print(f"    Error message: {err.error}")

    final_states = simgr.deadended + simgr.unconstrained
    print(f"\n✓ Found {len(final_states)} final states.")

    all_states = final_states + simgr.active
    for fstate in all_states:
        if 'r5_syms' in fstate.globals and fstate.globals['r5_syms']:
            for idx, r5_sym in enumerate(fstate.globals['r5_syms']):
                if fstate.solver.satisfiable():
                    try:
                        minv = fstate.solver.min(r5_sym)
                        maxv = fstate.solver.max(r5_sym)
                        intervals_by_idx[idx].append((minv, maxv))
                    except Exception:
                        pass

    print("\n" + "=" * 80)
    print("PHASE 8: SYMBOLIC EXECUTION RESULTS - R5 VALUE RANGES")
    print("=" * 80)
    
    range_lines = []
    any_found = False
    for i in range(x):
        ivals = intervals_by_idx.get(i, [])
        if ivals:
            any_found = True
            merged = merge_intervals(ivals)
            is_float = (ranges[i][2] == 'float')
            parts = []
            for low, high in merged:
                if is_float:
                    parts.append(f"{low/65535.0:.4f}--{high/65535.0:.4f}")
                else:
                    parts.append(f"0x{low:04x}--0x{high:04x}")
            line = " ".join(parts)
            print(f"  R5_{i+1}: {line}")
            range_lines.append(line)
        else:
            min_in, max_in, typ_in, _ = ranges[i]
            if typ_in == 'float':
                default_line = f"{float(min_in):.4f}--{float(max_in):.4f}"
            else:
                default_line = f"0x{int(min_in) & 0xffff:04x}--0x{int(max_in) & 0xffff:04x}"
            print(f"  R5_{i+1}: {default_line}  (no data; echo input)")
            range_lines.append(default_line)

    if not any_found:
        print("⚠ No intervals found for any R5; echoing all inputs as defaults.")

    if output_file:
        write_attack_file_lines(output_file, range_lines)
        print(f"\n✓ Written {len(range_lines)} lines to {output_file}")
    else:
        print("\n⚠ No --output specified, echoing per-R5 merged lines:")
        for i, line in enumerate(range_lines, 1):
            print(f"  R5_{i}: {line}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="MSP430F5529 symbolic execution with UART interrupt support (A0 + A1)")
    parser.add_argument("elf_file", help=".out ELF file")
    parser.add_argument("--output", type=str, default=None, help="output file")
    parser.add_argument("--enable-uart", action="store_true", help="Enable UART interrupt handling (USCIA0 + USCIA1)")
    args = parser.parse_args()

    base_addr = extract_apptext_section(args.elf_file)
    symbolic_execution("apptext.bin", base_addr, output_file=args.output, enable_uart=args.enable_uart)
