import sys,lzma,re,os,subprocess,urllib.request
# usage: fetch.py outdir arch roots... ; indexes in idx/
# Download Debian packages (plus dependency closure) and unpack them into OUT without root.
# usage: fetch_debs.py OUT ARCH PKG... ; env: DEBIAN_CACHE=dir for .deb/index cache, SKIP='pkg ...' to exclude
S=os.environ.get('DEBIAN_CACHE') or os.path.dirname(os.path.abspath(__file__)); out,arch,*roots=sys.argv[1:]
def load(f):
    d={};prov={}
    for blk in lzma.open(f,'rt',errors='replace').read().split('\n\n'):
        p=dict(re.findall(r'^([\w-]+): (.*(?:\n .*)*)',blk,re.M))
        if 'Package' in p:
            d[p['Package']]=p
            for v in p.get('Provides','').split(','):
                v=v.strip().split(' ')[0]
                if v: prov.setdefault(v,p['Package'])
    return d,prov
idx={}
files=[f'{S}/idx/Packages-{arch}.xz']+([f'{S}/idx/Packages-sec-arm64.xz'] if arch=='arm64' else [])
pk,prov={},{}
for f in files:
    d,p=load(f); pk.update(d); prov.update(p)
skip=set(os.environ.get('SKIP','').split())
seen=set();q=list(roots)
while q:
    n=q.pop()
    if n in seen or n in skip: continue
    if n not in pk:
        n2=prov.get(n)
        if not n2: print('missing',n,file=sys.stderr); continue
        n=n2
        if n in seen: continue
    seen.add(n)
    for grp in pk[n].get('Depends','').split(','):
        alt=grp.strip().split('|')[0].strip()
        alt=re.sub(r'[ (:].*','',alt)
        if alt: q.append(alt)
os.makedirs(out,exist_ok=True)
for n in sorted(seen):
    u=pk[n]['Filename']; fn=f"{S}/debs/{os.path.basename(u)}"
    if not os.path.exists(fn):
        base='http://deb.debian.org/debian/' if not u.startswith('pool/') or True else ''
        try: urllib.request.urlretrieve(base+u,fn)
        except Exception:
            urllib.request.urlretrieve('http://deb.debian.org/debian-security/'+u,fn)
    subprocess.check_call(['dpkg-deb','-x',fn,out])
print(len(seen),'packages')
