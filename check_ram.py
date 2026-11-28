import pathlib, struct, sys, zlib, hashlib, shutil
root=pathlib.Path(sys.argv[1]); out=pathlib.Path(sys.argv[2]); out.mkdir(exist_ok=True)
files=list(root.glob('*jbonecloud_r101i*initramfs-kernel.bin'))
if len(files)!=1: raise SystemExit(f'Expected one RAM image: {files}')
p=files[0]; b=p.read_bytes(); h=b[:64]
magic,hcrc,ts,n,load,entry,dcrc,os,arch,typ,comp,name=struct.unpack('>7I4B32s',h)
assert (magic,os,arch,typ,comp)==(0x27051956,5,5,2,3)
assert len(b)>=64+n and zlib.crc32(h[:4]+bytes(4)+h[8:])==hcrc and zlib.crc32(b[64:64+n])==dcrc
assert load==0x80000000 and entry==0x80000000
q=out/'R101i-FW28-RAM-ONLY.bin'; shutil.copyfile(p,q)
(out/'SHA256SUMS.txt').write_text(hashlib.sha256(b).hexdigest()+'  '+q.name+'\n')
print(q.name,len(b),hex(load),hex(entry))
