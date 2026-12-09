import sys,re,logging
from string import Template

if len(sys.argv) < 4:
    print("The number of arguments is inappropriate.\nCorrect syntax is: python {} src.s dst.s virtualLabel[0|1]".format(sys.argv[0]))
    exit(1)
logging.basicConfig(stream=sys.stderr, level=logging.ERROR)
inputName = sys.argv[1]
outputName = sys.argv[2]
logging.debug("Parsing file {} and creating file {}".format(inputName, outputName))
reject = 0

virtualLabel = int(sys.argv[3])

input = open(inputName, 'r')
modifiedMain = open(outputName, 'w')

# boundary addresses for the flash memory. These value needs to be modified accordingly
flashTopAdd = 0x243ff
flashBotAdd = 0x4400

##### COMMON PATTERNS #####
label = r"((-|\+)?\s*(?!\s*(R(1[0-5]|[0-9])|PC|SR|SP)\b)(\.?\w(\w|\.)*))"
address = "((-|\+)?\s*(0x[\da-f]+|[\da-f]+h|\d+))"
mathOp = "(\s*((-|\+)\s*(0x[\da-f]+|[\da-f]+h|\d+)))*" #operands can be incremented and drecremented!

### Addressing modes ###
# We split the regex in modules so that we can later refer to the single modules more easily
# Any modification to the following regex might require further modification in the execReplace group counting
regMode = "(R(1[0-5]|[0-9])|PC|SR|SP)" 

offsetPart_IndexMode="(({}|{}){})".format(address,label,mathOp) 
registerPart_IndexMode="(R(1[0-5]|[13-9])|SP)"
indexMode = "(\s?{}\s*\(\s*{}\s*\))".format(offsetPart_IndexMode,registerPart_IndexMode) 

registerPart_IndrectMode="(R(1[0-5]|[0-9])|SP|PC|SR)"
indirectMode = "(@\s*{}\+?)".format(registerPart_IndrectMode)

offsetPart_SymbolicMode="(({}|{}){})".format(address,label,mathOp) 
symbolicMode= "({}(\s*\((R0|PC)\))?)".format(offsetPart_SymbolicMode)

normalSyntax="(&\s*(({}|{}){}))".format(address,label,mathOp)
registerSyntax="((({}|{}){})\s*\((R2|SR)\))".format(address,label,mathOp)
absoluteMode= "({}|{})".format(normalSyntax,registerSyntax) 

immediateMode= "(#\s*(({}|{}){}))".format(label,address,mathOp)


# The following expressions group the different modes on the base of the number of words they require
# Such functionality is not required if the WordCounting is not used (which is not). However, removing
# it requires a time consuming recomputation of the regular expressions indexes used in the following 
# functions. For this reason, such expressions are used with only a minimal impact on the performance
# of this script (which is not important).
plusOneMode = "({}|{}|{}|{})".format(indexMode,absoluteMode,immediateMode,symbolicMode)
plusOneModeNoImm = "({}|{}|{})".format(indexMode,absoluteMode,symbolicMode)
plusZeroMode = "({}|{})".format(regMode,indirectMode)


#TODO: Symbolic mode should not be accepted in write-only memory sections! Absolute mode as well

#############################  EXECUTION CONTROL  #####################
# Replace unsafe instructions. False positive here will reject the application --> try to avoid as many as possible
unsafeBr    = re.compile(r'^\s*BR\s+({}|{}|{}|{}|{})\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeBra   = re.compile(r'^\s*BRA\s+({}|{}|{}|{}|{})\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMov   = re.compile(r'^\s*MOV(\.W)?\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMovB  = re.compile(r'^\s*MOV\.B\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMova  = re.compile(r'^\s*MOVA\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMovx  = re.compile(r'^\s*MOVX(\.W)?\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMovxB = re.compile(r'^\s*MOVX\.B\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeMovxA = re.compile(r'^\s*MOVX\.A\s+({}|{}|{}|{}|{})\s*,\s*(PC|R0)\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode),re.I)
unsafeCall  = re.compile(r'^\s*CALL\s+({}|{}|{}|{}|{}|{})\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode,immediateMode),re.I)
unsafeCalla = re.compile(r'^\s*CALLA\s+({}|{}|{}|{}|{}|{})\s*$'.format(regMode,indexMode,indirectMode,symbolicMode,absoluteMode,immediateMode),re.I)
unsafeRet   = re.compile(r'^\s*RET\s*$',re.I)
unsafeReti  = re.compile(r'^\s*RETI\s*$',re.I)
unsafeReta  = re.compile(r'^\s*RETA\s*$',re.I)

#print(unsafeBr.pattern)
#############################  WRITE CONTROL  ##################### 
# Replace unsafe instructions. False positive here will reject the application --> try to avoid as many as possible
writeMov    = re.compile(r"^\s*MOV(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeMovx   = re.compile(r"^\s*MOVX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeXor    = re.compile(r"^\s*XOR(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeXorx   = re.compile(r"^\s*XORX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeAdd    = re.compile(r"^\s*ADD(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeAddx   = re.compile(r"^\s*ADDX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeAddc   = re.compile(r"^\s*ADDC(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeAddcx  = re.compile(r"^\s*ADDCX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeDadd   = re.compile(r"^\s*DADD(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeDaddx  = re.compile(r"^\s*DADDX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeSub    = re.compile(r"^\s*SUB(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeSubx   = re.compile(r"^\s*SUBX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeSubc   = re.compile(r"^\s*SUBC(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writeSubcx  = re.compile(r"^\s*SUBCX(\.W)?\s+({}|{})\s*,\s*({}|{})\s*$".format(plusOneMode,plusZeroMode,plusOneModeNoImm,indirectMode),re.I)
writePop    = re.compile(r"^\s*POP(\.W)?\s+({}|{})\s*$".format(plusOneModeNoImm,indirectMode),re.I)
writePopx   = re.compile(r"^\s*POPX(\.W)?\s+({}|{})\s*$".format(plusOneModeNoImm,indirectMode),re.I)
writePush   = re.compile(r"^\s*PUSH(\.W)?\s+({}|{})\s*$".format(plusOneMode,plusZeroMode),re.I)
writePushx  = re.compile(r"^\s*PUSHX(\.W)?\s+({}|{})\s*$".format(plusOneMode,plusZeroMode),re.I)
# Emulated ones
writeRlax   = re.compile(r"^\s*RLAX(\.W)?\s+({}|{})\s*$".format(plusOneMode,plusZeroMode),re.I)
writeRlcx   = re.compile(r"^\s*RLCX(\.W)?\s+({}|{})\s*$".format(plusOneMode,plusZeroMode),re.I)
writeAdcx   = re.compile(r"^\s*ADCX(\.W)?\s+({}|{})\s*$".format(plusOneMode,plusZeroMode),re.I)
#print(writeMov.pattern)

## Function for retrieving the current paranthesis count
## Params:
## - pattern: the regex pattern used
## - mode: the regex pattern for the addressing mode used (one of the ones specified above)
## - src: whether we are interested in the src or dst operand
## - syntax: a first nested layer. Use this to specify an additional nested part of the regex you are interested in. 
##           This argument is a regular expression --> use the small reg used to build the addressing mode. 
##           Eg: offsetPart_SymbolicMode for the symbolic mode.
## - label: a second nested layer. Use this to specify an third nested part of the regex you are interested in.  
##          This argument is a regular expression --> use the small reg used to build the addressing mode. 
##          Eg: 'address' of the 'normalSyntax' (syntax argument) for the absolute mode 
def getOffsetMode(pattern,mode,src=False,syntax=None,label=None):
    initialParenthesis = 0
    if (label is not None and label[0] == "(") or (label is None and syntax is not None and syntax[0] == "(") or (label is None and syntax is None and mode[0] == "("):
        initialParenthesis = 1
    
    #Synax 
    syntaxParenthesis = 0

    #Label
    labelParanthesis = 0

    if syntax is not None:
        if label is not None:
            labelParanthesis = syntax[0:syntax.find(label)].replace("\(","").replace("(?!","").count("(")
        syntaxParenthesis = mode[0:mode.find(syntax)].replace("\(","").replace("(?!","").count("(") + labelParanthesis
        #logging.warning("Syntax parenthesis = {} with label {}.".format(syntaxParenthesis,labelParanthesis))


    if(src is True):
        substr = pattern[0:pattern.find(mode)]
        substr = substr.replace("\(","").replace("(?!","") #Remove real parenthesis and negative lookahead
        return substr.count("(") + syntaxParenthesis + initialParenthesis

    else:
        modeTmp = mode.replace("\(","").replace("(?!","").count("(")
        substr = pattern.replace(mode,"",1)
        substr = substr[0:substr.find(mode)]
        substr = substr.replace("\(","").replace("(?!","") #Remove real parenthesis
        return substr.count("(") + modeTmp + syntaxParenthesis + initialParenthesis

#### TCM ####
# In order to reduce the number of rejection we choose addresses that might be interpreted as AND instructions.
# AND, in fact, is always allowed on anything but the PC --> avoid [f|_|0___|0]
# Since we are linking the application files together with the TCM, we can use labels
safe_br     = "safe_br_fun"
safe_bra    = "safe_bra_fun"
safe_call   = "safe_call_fun"
safe_calla  = "safe_calla_fun"
safe_ret    = "safe_ret_fun"
safe_reti   = "safe_reti_fun"
safe_reta   = "safe_reta_fun"

write_mov   = "write_mov_fun"
write_movx  = "write_movx_fun"
write_xor   = "write_xor_fun"
write_xorx  = "write_xorx_fun"
write_add   = "write_add_fun"
write_addx  = "write_addx_fun"
write_addc  = "write_addc_fun"
write_addcx = "write_addcx_fun"
write_dadd  = "write_dadd_fun"
write_daddx = "write_daddx_fun"
write_sub   = "write_sub_fun"
write_subx  = "write_subx_fun"
write_subc  = "write_subc_fun"
write_subcx = "write_subcx_fun"

secure_update= "receiveUpdate"

secure_send = "sendCount"

#hash_compute = "addressHash"

#If the virtual labels should not be used, use absolute addresses (to be synched!)
if(virtualLabel == 0):
    safe_br     = "0xfc00"
    safe_bra    = "0xfc1a"
    safe_call   = "0xfc34"
    safe_calla  = "0xfc70"
    safe_ret    = "0xfcac"
    safe_reti   = "0xfcea"
    safe_reta   = "0xfd32"

    write_mov   = "0xfd70"
    write_movx  = "0xfd84"
    write_xor   = "0xfd9a"
    write_xorx  = "0xfdae"
    write_add   = "0xfdc4"
    write_addx  = "0xfdd8"
    write_addc  = "0xfdee"
    write_addcx = "0xfe02"
    write_dadd  = "0xfe18"
    write_daddx = "0xfe2c"
    write_sub   = "0xfe42"
    write_subx  = "0xfe56"
    write_subc  = "0xfe6c"
    write_subcx = "0xfe80"

    secure_update= "0xfe9a"
    secure_xor = "0xfe9e"



# The pointer, or registers, used to store the different temp data during the verification process
store_dst_pointer = "R6"
store_src_pointer = "R5"
store_sr_pointer = "R4"

# Evaluate final address, combination of index and math operations
def replaceAddressH(match):
    return "0x"+match.group(1)

hAddress = r"\b([\da-f]+)h\b"
def evalAddress(string):
    if string is None:
        return None
    expr = re.sub(hAddress, replaceAddressH, string.strip(), flags=re.IGNORECASE)
    tokens = re.findall(r"[+-]|\b0x[\da-f]+\b|\b\d+\b|\S+", expr, flags=re.IGNORECASE)
    if not tokens:
        return None
    total = 0
    sign = 1
    expect_num = True
    for tok in tokens:
        if tok == "+":
            if not expect_num:
                sign = 1
                expect_num = True
        elif tok == "-":
            if expect_num:
                sign = -sign
            else:
                sign = -1
                expect_num = True
        elif re.fullmatch(r"0x[\da-f]+", tok, flags=re.IGNORECASE):
            if not expect_num:
                return None
            total += sign * int(tok, 16)
            sign = 1
            expect_num = False
        elif re.fullmatch(r"\d+", tok):
            if not expect_num:
                return None
            total += sign * int(tok, 10)
            sign = 1
            expect_num = False
        else:
            return None
    return None if expect_num else total

#Constants
NONE=0
WORD = 1
ADDRESS = 2
EXTENDED=3
EXTENDED_ADDRESS=4
BYTE=5
EXTENDED_BYTE=6



# Function to replace an unsafe execution instruction (e.g. br or call)
# Params:
# - match: the matched regular expression containing the unsafe instruction
# - labelToCall: the label, or address, at which the safe function to be called can be found
# - mode: the type of operations, having word, address, extended, ....
# - offset: offset to be used in the regular expression. If (.w) is present then it should be 1
# RETURN: new lines with the safe operations
def execReplace(match,labelToCall,mode=0,offset=0,origLine=None):
    logging.debug("Dynamic execution caught! {}".format(match.group(0)))
    #Check if it's absolute mode with an addresss
    
    if labelToCall != safe_reta and labelToCall != safe_ret and labelToCall != safe_reti and match.group(getOffsetMode(match.re.pattern,absoluteMode,True)) is not None: 
        #Check the address and replace the instruction with a safe version only if it points to a write memory area
        #Retrieve math operations
        finalAdd = None
        if match.group(getOffsetMode(match.re.pattern,absoluteMode,True,normalSyntax,address)) is not None: #& syntax with address
            finalAdd = evalAddress(match.group(getOffsetMode(match.re.pattern,absoluteMode,True,normalSyntax)+1)) #contains only the address and the operations
        elif match.group(getOffsetMode(match.re.pattern,absoluteMode,True,registerSyntax,address)) is not None: #x(SR) syntax
            finalAdd = evalAddress(match.group(getOffsetMode(match.re.pattern,absoluteMode,True,registerSyntax)+1)) # group 54 contains only the address and the operations
        if(finalAdd is not None): # It's an address
            if (finalAdd <= flashTopAdd and finalAdd >= flashBotAdd): #It's in a read only area. ALLOW IT
                return origLine if origLine is not None else match.group(0)

    newInstructions = Template(
        "\n\n; Old Instruction: $old\n"
        "\tMOV SR, $srPointer\n"
        "\tDINT\n\tNOP\n"
        #we need to open it when we are doing CFI check, otherwise we comment out this instruction
        #"\tMOVA PC, &address_pc\n"
        "$mov"
        "\t$jump #$safeBr\n"
        ";End safe sequence\n\n"
    )
    #Check the type of instruction to replace it with the correct set of new instructions
    if(mode == NONE):
        newInstructions = Template(newInstructions.safe_substitute(mov=""))
    elif(mode == WORD):
        newInstructions = Template(newInstructions.safe_substitute(mov="\tMOV $dst, $dstPointer\n"))
    elif(mode ==EXTENDED):
        #newInstructions = "\n; Old Instruction: {}\n{}:\n\tPUSH SR\n\tDINT\n\tNOP\n\tMOV #{}, R15\n\tMOVX {}, 0(R15)\n\tBR #{}\n"
        newInstructions = Template(newInstructions.safe_substitute(mov="\tMOVX $dst, $dstPointer\n"))
    elif(mode ==EXTENDED_ADDRESS or mode == ADDRESS):
        newInstructions = Template(newInstructions.safe_substitute(mov="\tMOVX.A $dst, $dstPointer\n"))
    elif(mode ==BYTE):
        newInstructions = Template(newInstructions.safe_substitute(mov="\tMOV.B $dst, $dstPointer\n"))
        # Does not need to clear destination
        #newInstructions = Template(newInstructions.safe_substitute(mov="\tCLR $dstPointer\n\tMOV.B $dst, $dstPointer\n"))
    elif(mode ==EXTENDED_BYTE):
        # Does not need to clear destination
        #newInstructions = Template(newInstructions.safe_substitute(mov="\tCLR $dstPointer\n\tMOVX.B $dst, $dstPointer\n"))
        newInstructions = Template(newInstructions.safe_substitute(mov="\tMOVX.B $dst, $dstPointer\n"))

    #check whether it's a CALL so that we can allowing saving the PC on the stack before branching
    if(labelToCall == safe_call):
        jumpType="CALL"
    elif(labelToCall == safe_calla):
        jumpType="CALLA"
    else:
        jumpType="BRA"

    # Insert the different pointers and labels in the new instructions    
    if(mode==NONE):
        newEntry = newInstructions.substitute(old=match.group(0).strip(),srPointer=store_sr_pointer,safeBr=labelToCall,jump=jumpType)
    else: 
        newEntry = newInstructions.substitute(old=match.group(0).strip(),srPointer=store_sr_pointer,dstPointer=store_dst_pointer,dst=match.group(1+offset).strip(),safeBr=labelToCall,jump=jumpType)
    
    #newEntry = newEntry.replace("$srcPointer",store_src_pointer)
    #print("execReplace: ", newEntry) 	    
    return newEntry

# Function to replace an double operand unsafe instruction
# Params:
# - match: the matched regular expression containing the unsafe instruction
# - labelToCall: the label, or address, at which the safe function to be called can be found
# - mode: the type of operations, having word, address, extended, ....
# - offset: (not used) offset to be used in the regular expression. If (.w) is present then it should be 1
# RETURN: new lines with the safe operations
def writeReplaceTwoOp(extended,match,labelToCall,offset=1,oldInstr=None,origLine=None):

    #Check if it's absolute mode with an address
    if match.group(getOffsetMode(match.re.pattern,absoluteMode,False)) is not None: 
        #Check the address and replace the instruction with a safe version only if it points to a write memory area
        #Retrieve math operations
        finalAdd = None
        logging.warning("Write with absolute value {}".format(match.group(0).strip()))
        if match.group(getOffsetMode(match.re.pattern,absoluteMode,False,normalSyntax,address)) is not None: #& syntax WITH address
            finalAdd = evalAddress(match.group(getOffsetMode(match.re.pattern,absoluteMode,False,normalSyntax)+1)) #contains only the address and the operations
            
        elif match.group(getOffsetMode(match.re.pattern,absoluteMode,False,registerSyntax,address)) is not None: #x(SR) syntax with address
            finalAdd = evalAddress(match.group(getOffsetMode(match.re.pattern,absoluteMode,False,registerSyntax)+1)) # group contains only the address and the operations
            
        if(finalAdd is not None): # It's an address
            if (finalAdd <= flashTopAdd and finalAdd >= flashBotAdd): #It's in a read only area. It can be checked by the verifier
                return origLine if origLine is not None else match.group(0)


    displayOld = oldInstr if oldInstr is not None else match.group(0).strip()
    srcOperand = match.group(1+offset).strip()
    logging.debug("Write danger for: {}\nSrc {}".format(displayOld, srcOperand))

    # Note: In DFA-disabled CADA, TOCTOU write counting (INC.W R8) is ENABLED, so ALL non-flash
    # memory writes (including immediate writes) must invoke write_*_fun to keep R8 synchronized.

    # Destination could be indexed, symbolic, absolute or indirect (no increment)
    logging.warning("group total {}".format(displayOld))

    #indexed Mode 
    if match.group(getOffsetMode(match.re.pattern,indexMode,False)): 
        dstRegister = match.group(getOffsetMode(match.re.pattern,indexMode,False,registerPart_IndexMode)).strip()
        dstOffset = match.group(getOffsetMode(match.re.pattern,indexMode,False,offsetPart_IndexMode)).strip()
        logging.warning("offset {} and reg {}. Computed: {}  {}".format(dstOffset,dstRegister,getOffsetMode(match.re.pattern,indexMode,False,registerPart_IndexMode),getOffsetMode(match.re.pattern,indexMode,False,offsetPart_IndexMode)))
        
        newEntry = Template(
        "\n\n; Old Instruction: $old\n"
        "\tMOV SR, $srPointer\n"
        "\tDINT\n\tNOP\n"
        "\t$mov $src, $srcPointer\n"
        "\t$addrMov $dstRegister, $dstPointer\n" 
        "\tADDA #$offset, $dstPointer\n"
        "\tCALL #$safeCall\n"
        ";End safe sequence\n\n").safe_substitute(old=displayOld,srPointer=store_sr_pointer,src=srcOperand,srcPointer=store_src_pointer,dstRegister=dstRegister,offset=dstOffset, dstPointer=store_dst_pointer,safeCall=labelToCall)
    
    #symbolic mode
    elif match.group(getOffsetMode(match.re.pattern,symbolicMode)): 
        symFull = match.group(getOffsetMode(match.re.pattern,symbolicMode)).strip()
        dstOffset = match.group(getOffsetMode(match.re.pattern,symbolicMode,False,offsetPart_SymbolicMode)).strip()
        if symFull.upper().endswith(("(PC)", "(R0)")):
            addrSeq = "\t$addrMov PC, $dstPointer\n\tADDA #$offset, $dstPointer\n"
        else:
            # Bare symbolic label (e.g. MOV R9, sym_var): target address is #sym_var directly
            addrSeq = "\t$addrMov #$offset, $dstPointer\n"
        newEntry = Template(
        "\n\n; Old Instruction: $old\n"
        "\tMOV SR, $srPointer\n"
        "\tDINT\n\tNOP\n"
        "\t$mov $src, $srcPointer\n"
        + addrSeq +
        "\tCALL #$safeCall\n"
        ";End safe sequence\n\n").safe_substitute(old=displayOld,srPointer=store_sr_pointer,src=srcOperand,srcPointer=store_src_pointer,offset=dstOffset, dstPointer=store_dst_pointer,safeCall=labelToCall)

    #indirect Mode
    elif match.group(getOffsetMode(match.re.pattern,indirectMode)): 
        dstRegister = match.group(getOffsetMode(match.re.pattern,indirectMode,False,registerPart_IndrectMode)).strip()
        logging.warning("Indirect mode. Register: {}".format(dstRegister))

        newEntry = Template(
        "\n\n; Old Instruction: $old\n"
        "\tMOV SR, $srPointer\n"
        "\tDINT\n\tNOP\n"
        "\t$mov $src, $srcPointer\n"
        "\t$addrMov $dstRegister, $dstPointer\n" 
        "\tCALL #$safeCall\n"
        ";End safe sequence\n\n").safe_substitute(old=displayOld,srPointer=store_sr_pointer,src=srcOperand,srcPointer=store_src_pointer,dstRegister=dstRegister, dstPointer=store_dst_pointer,safeCall=labelToCall)
    
    #absolute Mode
    elif match.group(getOffsetMode(match.re.pattern,absoluteMode)): 
        if match.group(getOffsetMode(match.re.pattern,absoluteMode,False,normalSyntax)) is not None:  # &syntax
            dst = match.group(getOffsetMode(match.re.pattern,absoluteMode,False,normalSyntax)+1).strip() #Remove &
        else:  #  add/label(R2) syntax
            dst = match.group(getOffsetMode(match.re.pattern,absoluteMode,False,registerSyntax)+1).strip() #Remove (R2)
        newEntry = Template(
            "\n\n; Old Instruction: $old\n"
            "\tMOV SR, $srPointer\n"
            "\tDINT\n\tNOP\n"
            "\t$mov $src, $srcPointer\n"
            "\t$addrMov #$dst, $dstPointer\n" #dst without &
            "\tCALL #$safeCall\n"
            ";End safe sequence\n\n").safe_substitute(old=displayOld,srPointer=store_sr_pointer,src=srcOperand,srcPointer=store_src_pointer,dst=dst,dstPointer=store_dst_pointer,safeCall=labelToCall)
    if extended:
        newEntry = Template(newEntry).substitute(mov="MOVX", addrMov="MOVA")
    else:
        newEntry = Template(newEntry).substitute(mov="MOV", addrMov="MOV")
    return newEntry

# Function to replace an unsafe pop instruction (emulated as MOV @SP+, dst)
def writeReplacePop(extended,match,labelToCall,offset=1,origLine=None):
    oldInstr = match.group(0).strip()
    logging.debug("Write danger for: {}".format(oldInstr))
    dst = match.group(1+offset).strip()
    if extended:
        emulated = "\tMOVX @SP+, {}\n".format(dst)
        emulatedMatch = writeMovx.search(emulated)
    else:
        emulated = "\tMOV @SP+, {}\n".format(dst)
        emulatedMatch = writeMov.search(emulated)
    if emulatedMatch:
        return writeReplaceTwoOp(extended, emulatedMatch, labelToCall, oldInstr=oldInstr, origLine=origLine)
    return origLine if origLine is not None else match.group(0)

# Function to replace an unsafe push instruction
def writeReplacePush(extended,match,labelToCall,offset=1):
    logging.debug("Write danger for: {}".format(match.group(0).strip()))
    
    newEntry = Template(
        "\n\n; Old Instruction: $old\n"
        "\tMOV SR, $srPointer\n"
        "\tDINT\n\tNOP\n"
        "\t$mov $src, $srcPointer\n"
        "\tDECD SP\n"
        "\t$addrMov SP, $dstPointer\n"
        "\tCALL #$safeCall\n"
        ";End safe sequence\n\n").safe_substitute(old=match.group(0).strip(),srPointer=store_sr_pointer,srcPointer=store_src_pointer,src=match.group(1+offset).strip(),dstPointer=store_dst_pointer,safeCall=labelToCall)
    if extended:
        newEntry = Template(newEntry).substitute(mov="MOVX", addrMov="MOVA")
    else:
        newEntry = Template(newEntry).substitute(mov="MOV", addrMov="MOV")
    return newEntry


cnt = 1
line = input.readline()

dynamicJumps = 0
returnInstructions = 0
while line:    
    newEntry = line
    codeLine = line.split(';', 1)[0]
    
    #EXECUTION CONTROL
    match = unsafeBr.search(codeLine)
    if(match):
        newEntry = execReplace(match,safe_br,mode=WORD,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeBra.search(codeLine)):
        newEntry = execReplace(match,safe_bra,mode=ADDRESS,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMov.search(codeLine)):
        newEntry = execReplace(match,safe_br,mode=WORD,offset=1,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMovx.search(codeLine)):
        newEntry = execReplace(match,safe_br,mode=EXTENDED,offset=1,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMova.search(codeLine)):
        newEntry = execReplace(match,safe_bra,mode=ADDRESS,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMovxA.search(codeLine)):
        newEntry = execReplace(match,safe_bra,mode=EXTENDED_ADDRESS,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMovB.search(codeLine)):
        newEntry = execReplace(match,safe_br,mode=BYTE,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeMovxB.search(codeLine)):
        newEntry = execReplace(match,safe_br,mode=EXTENDED_BYTE,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeCall.search(codeLine)):
        newEntry = execReplace(match,safe_call,mode=WORD,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeCalla.search(codeLine)):
        newEntry = execReplace(match,safe_calla,mode=ADDRESS,offset=0,origLine=line)
        dynamicJumps+=1
    elif(match := unsafeRet.search(codeLine)):
        newEntry = execReplace(match,safe_ret,mode=NONE,offset=0,origLine=line)
        returnInstructions+=1
    elif(match := unsafeReti.search(codeLine)):
        newEntry = execReplace(match,safe_reti,mode=NONE,offset=0,origLine=line)
        returnInstructions+=1
    elif(match := unsafeReta.search(codeLine)):
        newEntry = execReplace(match,safe_reta,mode=NONE,offset=0,origLine=line)
        returnInstructions+=1

    ## WRITE CONTROL
    elif(match := writeMov.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_mov,origLine=line)
    
    elif(match := writeMovx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_movx,origLine=line)

    elif(match := writeXor.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_xor,origLine=line)
    
    elif(match := writeXorx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_xorx,origLine=line)

    elif(match := writeAdd.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_add,origLine=line)
    
    elif(match := writeAddx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_addx,origLine=line)
    
    elif(match := writeAddc.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_addc,origLine=line)
    
    elif(match := writeAddcx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_addcx,origLine=line)
    
    elif(match := writeDadd.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_dadd,origLine=line)
    
    elif(match := writeDaddx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_daddx,origLine=line)

    elif(match := writeSub.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_sub,origLine=line)
    
    elif(match := writeSubx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_subx,origLine=line)

    elif(match := writeSubc.search(codeLine)):
        newEntry = writeReplaceTwoOp(0,match,write_subc,origLine=line)
    
    elif(match := writeSubcx.search(codeLine)):
        newEntry = writeReplaceTwoOp(1,match,write_subcx,origLine=line)
    
    # POP and PUSH
    elif(match := writePop.search(codeLine)):
        newEntry = writeReplacePop(0,match,write_mov,origLine=line)
    
    elif(match := writePopx.search(codeLine)):
        newEntry = writeReplacePop(1,match,write_movx,origLine=line)

    elif(match := writePush.search(codeLine)):
        newEntry = writeReplacePush(0,match,write_mov)
    
    elif(match := writePushx.search(codeLine)):
        newEntry = writeReplacePush(1,match,write_movx)

    # Emulated instructions #TODO: add all of the emulated ones
    elif(match := writeRlax.search(codeLine)):
        string = "\tADDX {},{}\n".format(match.group(2).strip(),match.group(2).strip())
        if(match2 := writeAddx.search(string)):
            newEntry = writeReplaceTwoOp(1,match2,write_addx,oldInstr=match.group(0).strip(),origLine=line)

    elif(match := writeRlcx.search(codeLine)):
        string = "\tADDCX {},{}\n".format(match.group(2).strip(),match.group(2).strip())
        if(match2 := writeAddcx.search(string)):
            newEntry = writeReplaceTwoOp(1,match2,write_addcx,oldInstr=match.group(0).strip(),origLine=line)
    
    #ADCX is always safe
    #elif(match := writeAdcx.search(line)):
    #    string = "\tADDCX #0,{}\n".format(match.group(2))
    #    print("Old instr: {}. New One: {}".format(match.group(0),string))
    #    if(match := writeAddcx.search(string)):
    #        newEntry = writeReplaceTwoOp(1,match,write_addcx)

    modifiedMain.write(newEntry)
    cnt += 1
    line = input.readline()

modifiedMain.close()
logging.warning("\nTotal dynamic jumps: {}.\nTotal return: {}".format(dynamicJumps,returnInstructions))
input.close()



