"""Correct the Startup provider authority inadvertently overwritten by Godot's non-Gradle export."""
from pathlib import Path
import struct as st, sys, zipfile
u16=lambda b,i: st.unpack_from('<H',b,i)[0]
u32=lambda b,i: st.unpack_from('<I',b,i)[0]
p32=lambda b,i,n: st.pack_into('<I',b,i,n)
apk, output=map(Path,sys.argv[1:])
with zipfile.ZipFile(apk) as zin:
 xml=bytearray(zin.read('AndroidManifest.xml'))
 assert u16(xml,0)==3 and u32(xml,4)==len(xml)
 pos=u16(xml,2)
 assert u16(xml,pos)==1
 ph=u16(xml,pos+2)
 ps,count,styles,flags,start,sty=st.unpack_from('<6I',xml,pos+4)
 assert ph==28 and styles==0 and sty==0 and not(flags&1)
 offsets=[u32(xml,pos+ph+i*4) for i in range(count)]
 assert start==ph+4*count
 utf8=bool(flags&0x100)
 def get(i):
  if i>=count: return None
  j=pos+start+offsets[i]
  if utf8:
   if xml[j]&128:j+=1
   j+=1
   n=xml[j]
   if n&128:n=((n&127)<<8)|xml[j+1];j+=1
   return xml[j+1:j+1+n].decode('utf-8')
  n=u16(xml,j)
  assert not(n&32768)
  return xml[j+2:j+2+n*2].decode('utf-16le')
 attrs={}
 cur=pos+ps
 while cur<len(xml):
  kind,head,size=st.unpack_from('<HHI',xml,cur)
  assert size>=head>=8
  if kind==0x102 and get(u32(xml,cur+20))=='provider':
   ini,item,count_attr=st.unpack_from('<3H',xml,cur+24)
   assert item==20
   found={}
   for i in range(count_attr):
    at=cur+16+ini+i*item
    ty=xml[at+15]
    label=get(u32(xml,at+4))
    if label in ['name','authorities'] and ty==3:
     found[label]=(get(u32(xml,at+16)),at)
   if set(found)=={'name','authorities'}: attrs[found['name'][0]]=found['authorities']
  cur+=size
 first=attrs['androidx.core.content.FileProvider'][0]
 old,at=attrs['androidx.startup.InitializationProvider']
 assert old==first and old=='com.lastimpact.frontier4x4.qa.fileprovider'
 name=old.removesuffix('.fileprovider')+'.androidx-startup'
 assert len(name)<127
 p32(xml,at+8,count)
 p32(xml,at+16,count)
 value=(bytes([len(name),len(name)])+name.encode()+b'\0') if utf8 else (st.pack('<H',len(name))+name.encode('utf-16le')+b'\0\0')
 value+=b'\0'*(-len(value)%4)
 pool=bytearray(xml[pos:pos+ph])
 st.pack_into('<III',pool,4,ps+4+len(value),count+1,styles)
 p32(pool,20,start+4)
 pool+=xml[pos+ph:pos+start]+st.pack('<I',ps-start)+xml[pos+start:pos+ps]+value
 result=xml[:pos]+pool+xml[pos+ps:]
 p32(result,4,len(result))
 with zipfile.ZipFile(output,'w',allowZip64=False) as zout:
  for info in zin.infolist():
   if info.filename.startswith('META-INF/') and info.filename.upper().endswith(('.RSA','.SF','.DSA','.EC','MANIFEST.MF')):continue
   data=result if info.filename=='AndroidManifest.xml' else zin.read(info)
   info.extra=b''
   zout.writestr(info,data)
 print('Distinct authorities:',first,'and',name)
