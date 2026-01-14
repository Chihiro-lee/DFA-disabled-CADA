#!/usr/bin/env python3
"""
MSP430-GCC .s 文件 读方向 MOV 指令保护替换脚本（极简版）
只替换读方向的 MOV/MOV.W/MOV.B/MOVX... 指令
其他所有指令保持原样输出
"""

import sys
import re
import logging
from string import Template

if len(sys.argv) < 3:
    print("用法: python3 {} input.s output.s".format(sys.argv[0]))
    sys.exit(1)

logging.basicConfig(stream=sys.stderr, level=logging.INFO)
# 如果想看更详细的匹配过程，可以改为 DEBUG
# logging.basicConfig(stream=sys.stderr, level=logging.DEBUG)

input_name = sys.argv[1]
output_name = sys.argv[2]

logging.info(f"处理文件: {input_name} → {output_name}")

# 指针寄存器（可根据实际需要修改）
SR_POINTER = "R4"     # 保存状态寄存器
SRC_POINTER = "R5"    # 源操作数暂存
DST_POINTER = "R6"    # 目的寄存器暂存（最后会 MOV R5, R6）

# ────────────────────────────────────────────────────────────────
#              读方向 MOV 指令的匹配模式（重点部分）
# ────────────────────────────────────────────────────────────────

read_valid_reg = r"(R(1[0-5]|[0-3]|[9])|PC|SR|SP)"

read_source_registerPart_IndexMode = read_valid_reg
read_dest_registerPart_IndexMode = read_valid_reg

read_source_indirect = r"(@\s*({})\s*\+?)".format(read_valid_reg)
read_source_indexed  = r"(\s*(-|\+)?\d+\s*\(\s*({})\s*\))".format(read_source_registerPart_IndexMode)
read_source_reg      = r"({})".format(read_valid_reg)

read_source_modes = r"({}|{}|{})".format(
    read_source_indirect, read_source_indexed, read_source_reg
)

read_dest_indexed = r"(\s*(-|\+)?\d+\s*\(\s*({})\s*\))".format(read_dest_registerPart_IndexMode)

# 各种 MOV 变体的正则（行首到行尾匹配，避免匹配注释或中间片段）
read_mov_patterns = [
    (re.compile(r"^\s*MOV\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOV"),

    (re.compile(r"^\s*MOV\.W\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOV.W"),

    (re.compile(r"^\s*MOV\.B\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOV.B"),

    (re.compile(r"^\s*MOVX\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOVX"),

    (re.compile(r"^\s*MOVX\.B\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOVX.B"),

    (re.compile(r"^\s*MOVA\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOVA"),

    (re.compile(r"^\s*MOVX\.A\s+{}\s*,\s*({}|{})\s*$".format(read_source_modes, read_valid_reg, read_dest_indexed), re.I),
     "MOVX.A"),
]

# ────────────────────────────────────────────────────────────────
#                     替换模板（你指定的最简版）
# ────────────────────────────────────────────────────────────────

replace_template = Template(
    "\n"
    "\t; === new ===\n"
    "\t; $old\n"
    "\t$mov_variant $source, $src_ptr\n"
    "\tMOV $dest, $dst_ptr\n"
    "\tMOV.B R5, R6\n"
    "\t; === new ===\n"
)

# ────────────────────────────────────────────────────────────────
#                         主处理循环
# ────────────────────────────────────────────────────────────────

count_replaced = 0

with open(input_name, 'r', encoding='utf-8') as fin, \
     open(output_name, 'w', encoding='utf-8') as fout:

    for line_num, line in enumerate(fin, 1):
        original_line = line.rstrip('\n')
        new_line = original_line

        matched = False

        for pattern, mov_variant in read_mov_patterns:
            match = pattern.search(original_line)
            if not match:
                continue

            matched = True
            count_replaced += 1

            # 尝试提取源操作数（group(1) 通常是源）
            # 因为正则写法不同，group 编号可能漂移，这里用比较鲁棒的方式
            source_full = None

            # 优先级：间接 > 索引 > 寄存器
            if match.group(1) and '@' in match.group(1):
                source_full = match.group(1).strip()
            elif match.group(1) and '(' in match.group(1):
                source_full = match.group(1).strip()
            elif match.group(1):
                source_full = match.group(1).strip()

            # 目的操作数（最后几个 group 之一）
            # 保守估计，取倒数第二或倒数第三非空 group
            dest = None
            for g in range(len(match.groups()), 0, -1):
                if match.group(g) and match.group(g).strip().startswith(('R', 'PC', 'SR', 'SP')):
                    dest = match.group(g).strip()
                    break
                if match.group(g) and '(' in match.group(g):
                    dest = match.group(g).strip()
                    break

            if not source_full or not dest:
                logging.warning(f"第 {line_num} 行匹配到 MOV 但无法正确解析源/目的，跳过替换")
                new_line = original_line
                break

            # 生成替换内容
            new_line = replace_template.substitute(
                old=original_line.strip(),
                sr_ptr=SR_POINTER,
                src_ptr=SRC_POINTER,
                dst_ptr=DST_POINTER,
                mov_variant=mov_variant,
                source=source_full,
                dest=dest
            )

            logging.info(f"第 {line_num} 行替换：{mov_variant} {source_full}, {dest}")
            break   # 一个指令只匹配一次就够了

        # 写出（不管有没有替换）
        fout.write(new_line + '\n')

print(f"\n处理完成！")
print(f"总共替换了 {count_replaced} 条读方向 MOV 系列指令")
print(f"输出文件：{output_name}")
