import struct, sys
from capstone import Cs, CS_ARCH_X86, CS_MODE_64

PATH = "/tmp/divine/DiVIne.asi"
data = open(PATH, "rb").read()
IMAGE_BASE = 0x180000000
# .text: vaddr 0x1000 raw 0x400 size 0x15E200
T_VA, T_RAW, T_SIZE = 0x1000, 0x400, 0x15E200
T_START = IMAGE_BASE + T_VA

def va2off(va):
    return T_RAW + (va - T_START)

def disasm(start_va, end_va):
    off = va2off(start_va)
    code = data[off:off + (end_va - start_va)]
    md = Cs(CS_ARCH_X86, CS_MODE_64)
    md.detail = False
    out = []
    for i in md.disasm(code, start_va):
        out.append(f"  0x{i.address:X}: {i.mnemonic:8s} {i.op_str}")
    return out

if __name__ == "__main__":
    a = int(sys.argv[1], 16)
    b = int(sys.argv[2], 16)
    print("\n".join(disasm(a, b)))