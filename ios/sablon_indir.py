# Yalnizca iOS sablonunu indirir (1,3 GB yerine 200 MB): sablon_indir.py <tpz adresi> <hedef ios.zip>
import sys,io,zipfile,urllib.request
u=sys.argv[1]
r=urllib.request.urlopen(urllib.request.Request(u,method='HEAD'));u=r.geturl();n=int(r.headers['Content-Length'])
class F(io.RawIOBase):
    p=0
    def seekable(s):return True
    def readable(s):return True
    def tell(s):return s.p
    def seek(s,o,w=0):s.p=o if w==0 else (s.p+o if w==1 else n+o);return s.p
    def readinto(s,b):
        if s.p>=n:return 0
        e=min(n,s.p+len(b))-1
        d=urllib.request.urlopen(urllib.request.Request(u,headers={'Range':f'bytes={s.p}-{e}'})).read()
        b[:len(d)]=d;s.p+=len(d);return len(d)
z=zipfile.ZipFile(io.BufferedReader(F(),8<<20))
with z.open('templates/ios.zip') as a,open(sys.argv[2],'wb') as b:
    while c:=a.read(8<<20):b.write(c)
