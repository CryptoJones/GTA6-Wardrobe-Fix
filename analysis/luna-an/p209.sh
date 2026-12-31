E=/mnt/c/gta6-staging/Game/game_scarlett_master.exe
echo "########## PART 1: RIP-relative xrefs to the PlClth* strings ##########"
python3 - "$E" <<'PY' 2>&1
import struct,re,sys,bisect
E=sys.argv[1]
f=open(E,'rb').read()
IMAGE=0x140000000
TEXT_RAW,TEXT_VA,TEXT_SIZE=0x00000400,0x00001000,0x05F3FA00
PD_RAW,PD_VA,PD_SIZE=0x06E03A00,0xABCF000,0x0036CC00

n=PD_SIZE//12
begins=[0]*n; ends=[0]*n
for i in range(n):
    b,e,u=struct.unpack_from('<III',f,PD_RAW+i*12)
    begins[i]=b; ends[i]=e
order=sorted(range(n),key=lambda i:begins[i])
sb=[begins[i] for i in order]; se=[ends[i] for i in order]
def func_of(rva):
    j=bisect.bisect_right(sb,rva)-1
    if j<0: return None
    return sb[j] if se[j]>=rva else None

targets={
 'PlClthOutfit':0x14677A747,'PlClthFeet':0x14677ABE6,'PlClthTops':0x14677B911,
 'PlClthBottoms':0x14677BBCF,'PlClthCosmetics':0x14677C82C,'PlClthAccs':0x14677C8F1,
 'PlClthHair':0x14677D6F5,'PlClthHead':0x146784C3D,'DYNAMIC_OUTFIT_%02d':0x146784EC2,
 'PedClothes':0x14677C4C3,
}
tset={IMAGE+v:k for k,v in targets.items()}

text=f[TEXT_RAW:TEXT_RAW+TEXT_SIZE]
pat=re.compile(rb'[\x48-\x4f]?[\x8d\x8b][\x05\x0d\x15\x1d\x25\x2d\x35\x3d]',re.S)
hits={}; cnt=0
for m in pat.finditer(text):
    cnt+=1
    i=m.start(); L=m.end()-m.start()
    if i+L+4>len(text): continue
    d=struct.unpack_from('<i',text,i+L)[0]
    va=IMAGE+(TEXT_VA+i+L+4)+d
    k=tset.get(va)
    if k: hits.setdefault(k,[]).append(TEXT_VA+i)
print("candidates scanned: %d   functions in .pdata: %d"%(cnt,n))
for k in targets:
    hs=hits.get(k,[])
    fns=sorted(set(x for x in (func_of(h) for h in hs) if x is not None))
    print("%-20s xrefs=%-4d distinct-functions=%d"%(k,len(hs),len(fns)))
    for h in hs[:12]:
        print("      ref_rva=0x%08X  func_rva=%s"%(h,"0x%X"%func_of(h) if func_of(h) is not None else "?"))
PY

echo "########## PART 2: re-dump DiVIne strings, look for save-outfit / none / topless ##########"
D=$(ls /mnt/c/Users/akclark/source/repos/git.vodka.build/target/release/mods/DiVIne/DiVIne.asi 2>/dev/null)
echo "asi=$D"
if [ -n "$D" ]; then
  strings -a -t x "$D" > /tmp/divine_strings.txt 2>/dev/null
  wc -l /tmp/divine_strings.txt
  echo "--- outfit / save / capture ---"
  grep -aiE 'outfit|saved|save |capture|copy|remember|snapshot|wear' /tmp/divine_strings.txt | head -60
  echo "--- none / naked / bare / top ---"
  grep -aiE 'naked|topless|bare|no top|nothing|none|empty|strip|undress|take off|took off' /tmp/divine_strings.txt | head -60
  echo "--- keep_clothes / rest_save context ---"
  grep -aiE 'keep_clothes|rest_save|fitness_keep|controller' /tmp/divine_strings.txt | head -20
fi
