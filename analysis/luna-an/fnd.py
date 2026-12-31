import struct,sys,bisect
data=open("/tmp/divine/DiVIne.asi","rb").read()
IB=0x180000000
tv,tp,rp,ps=0x1000,0x15E200,0x1F1200,0xE200
o=rp; funcs=[]
while o<rp+ps-11:
    b,e,u=struct.unpack_from("<III",data,o)
    if b==0 and e==0: break
    funcs.append((IB+tv+b,IB+tv+e)); o+=12
funcs.sort(); st=[f[0] for f in funcs]
for a in sys.argv[1:]:
    v=int(a,16); i=bisect.bisect_right(st,v)-1
    if i>=0: print("0x%X  in func 0x%X .. 0x%X  (%d bytes)"%(v,funcs[i][0],funcs[i][1],funcs[i][1]-funcs[i][0]))
