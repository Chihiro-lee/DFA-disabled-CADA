from dataclasses import dataclass,replace

import claripy as cp


class MultiplierModelError(RuntimeError):
    pass


@dataclass
class HardwareMultiplier:
    signed: bool=False
    width1: int=16
    width2: int=16
    low1: object=None
    high1: object=None
    low2: object=None
    high2: object=None
    pending_high2: bool=False
    result: object=None
    sumext: object=None
    carry: object=None

    BASE=0x4c0
    END=0x4ee
    LOW1={0x4c0:False,0x4c2:True,0x4d0:False,0x4d4:True}
    HIGH1={0x4d2,0x4d6}
    RESULTS={0x4ca:0,0x4cc:1,0x4e4:0,0x4e6:1,0x4e8:2,0x4ea:3}

    @classmethod
    def overlaps(cls,address,size):
        return address<cls.END and address+size>cls.BASE

    def copy(self): return replace(self)

    @staticmethod
    def check_word(address,size):
        if size!=2 or address%2:
            raise MultiplierModelError('MPY/MPY32 model requires aligned word access')

    def multiply(self):
        if self.low1 is None or self.low2 is None:
            raise MultiplierModelError('multiplier operand used before initialization')
        if self.width1==32 and self.high1 is None:
            raise MultiplierModelError('32-bit first multiplier operand is incomplete')
        if self.width2==32 and self.high2 is None:
            raise MultiplierModelError('32-bit second multiplier operand is incomplete')
        a=cp.Concat(self.high1,self.low1) if self.width1==32 else self.low1
        b=cp.Concat(self.high2,self.low2) if self.width2==32 else self.low2
        extend=cp.SignExt if self.signed else cp.ZeroExt
        self.result=extend(64-a.size(),a)*extend(64-b.size(),b)
        self.carry=cp.Extract(63,63,self.result) if self.signed else cp.BVV(0,1)
        self.sumext=cp.If(self.carry==1,cp.BVV(0xffff,16),cp.BVV(0,16))

    def write(self,address,value):
        self.check_word(address,value.size()//8)
        if address in self.LOW1:
            self.low1=value
            self.signed=self.LOW1[address]


            self.width1=16
        elif address in self.HIGH1:
            self.high1=value
            self.width1=32
        elif address==0x4c8:
            self.low2=value
            self.width2=16
            self.pending_high2=False
            self.multiply()
        elif address==0x4e0:
            self.low2=value
            self.width2=32
            self.pending_high2=True
        elif address==0x4e2:

            if self.pending_high2:
                self.high2=value
                self.pending_high2=False
                self.multiply()
        elif address==0x4ec and not value.symbolic and value.concrete_value==0:
            self.signed=False
            self.width1=self.width2=16
            self.pending_high2=False
            self.carry=cp.BVV(0,1)
        else:
            raise MultiplierModelError(f'unsupported multiplier register/mode write: 0x{address:x}')

    def read(self,address,size):
        self.check_word(address,size)
        if address in self.RESULTS or address==0x4ce:
            if self.result is None or self.pending_high2:
                raise MultiplierModelError('multiplier result read before complete operands')
            if address==0x4ce: return self.sumext
            index=self.RESULTS[address]
            return cp.Extract(index*16+15,index*16,self.result)
        if address in self.LOW1: value=self.low1
        elif address in self.HIGH1: value=self.high1
        elif address in (0x4c8,0x4e0): value=self.low2
        elif address==0x4e2: value=self.high2
        elif address==0x4ec:
            flags=(0x10 if self.signed else 0)|(0x40 if self.width1==32 else 0)|(0x80 if self.width2==32 else 0)
            carry=self.carry if self.carry is not None else cp.BVV(0,1)
            return cp.BVV(flags,16)|cp.ZeroExt(15,carry)
        else:
            raise MultiplierModelError(f'unsupported multiplier register read: 0x{address:x}')
        if value is None: raise MultiplierModelError('multiplier latch read before initialization')
        return value
