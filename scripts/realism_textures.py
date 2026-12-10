import math, random, pathlib, struct, zlib
root=pathlib.Path("assets"); root.mkdir(exist_ok=True)
N=512
def chunk(k,d): return struct.pack(">I",len(d))+k+d+struct.pack(">I",zlib.crc32(k+d)&0xffffffff)
def png(name,base,kind):
 r=random.Random(7351+kind); rows=[]
 for y in range(N):
  row=bytearray()
  for x in range(N):
   fine=r.uniform(-13,13); slow=math.sin(x*math.tau/N*5)*math.cos(y*math.tau/N*3)*7
   if kind==0: grain=fine*1.3+slow+(r.uniform(0,35) if r.random()<.08 else 0)
   elif kind==1: grain=fine*.38+slow*.4+math.sin(y*math.tau/N*128)*3
   elif kind==2: grain=fine+slow*1.8+math.sin((x+y)*math.tau/N*8)*8
   else: grain=fine*.38+math.sin(x*math.tau/N*128)*5+math.sin(y*math.tau/N*128)*5+slow*.35
   row.extend(max(0,min(255,int(c+grain))) for c in base)
  rows.append(b"\x00"+row)
 data=b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",N,N,8,2,0,0,0))+chunk(b"IDAT",zlib.compress(b"".join(rows),7))+chunk(b"IEND",b"")
 (root/(name+"_diff.png")).write_bytes(data)
png("asphalt_real",(64,65,63),0)
png("cardboard_real",(166,125,83),1)
png("rust_real",(122,77,48),2)
png("fabric_real",(144,136,122),3)
print("REALISM_TEXTURES_READY 4")
