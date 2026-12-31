E=/mnt/c/gta6-staging/Game/game_scarlett_master.exe
echo "=== PE header: image base + sections ==="
objdump -p "$E" 2>/dev/null | sed -n '1,60p'
echo "=== string region around the PlClth table (file offsets) ==="
# PlClthOutfit at 0x6779547 .. DYNAMIC_OUTFIT at 0x6783cc2
dd if="$E" bs=1 skip=$((0x6779000)) count=$((0x6784800-0x6779000)) 2>/dev/null | strings -a -n 3 | head -200
echo "=== offsets of every PlClth* ==="
strings -a -t x "$E" 2>/dev/null | grep -aE 'PlClth|PedClothes|DYNAMIC_OUTFIT'
echo "=== search for absolute 8-byte pointers to PlClthTops (VA = base+off) ==="
python3 - "$E" <<'PY'
import sys,struct
p=sys.argv[1]
f=open(p,'rb').read()
# read PE headers
e_lfanew=struct.unpack_from('<I',f,0x3C)[0]
machn=struct.unpack_from('<H',f,e_lfanew+4)[0]
nsec=struct.unpack_from('<H',f,e_lfanew+6)[0]
optsz=struct.unpack_from('<H',f,e_lfanew+20)[0]
opt=e_lfanew+24
magic=struct.unpack_from('<H',f,opt)[0]
if magic==0x20b:
    imagebase=struct.unpack_from('<Q',f,opt+24)[0]
else:
    imagebase=struct.unpack_from('<I',f,opt+28)[0]
print("machn=%x nsec=%d imagebase=0x%X"%(machn,nsec,imagebase))
secs=[]
so=opt+optsz
for i in range(nsec):
    b=so+i*40
    name=f[b:b+8].rstrip(b'\0').decode('latin1')
    vs,va,rs,ro=struct.unpack_from('<IIII',f,b+8)
    secs.append((name,va,vs,ro,rs))
    print("  sec %-8s va=0x%08X vsize=0x%08X raw=0x%08X rawsize=0x%08X"%(name,va,vs,ro,rs))
def off2rva(o):
    for name,va,vs,ro,rs in secs:
        if ro<=o<ro+rs: return va+(o-ro)
    return None
targets={'PlClthOutfit':0x6779547,'PlClthFeet':0x67799e6,'PlClthTops':0x677a711,'PlClthBottoms':0x677a9cf,'PlClthCosmetics':0x677b62c,'PlClthAccs':0x677b6f1,'PlClthHair':0x677c4f5,'PlClthHead':0x6783a3d,'DYNAMIC_OUTFIT_%02d':0x6783cc2}
for n,o in targets.items():
    rva=off2rva(o)
    va=imagebase+rva
    print("%-20s fileoff=0x%X rva=0x%X va=0x%X"%(n,o,rva,va))
    pat=struct.pack('<Q',va)
    i=f.find(pat)
    hits=[]
    while i!=-1 and len(hits)<8:
        hits.append(hex(i)); i=f.find(pat,i+1)
    print("   abs-ptr hits:",hits if hits else "none")
PY
