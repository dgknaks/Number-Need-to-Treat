# Automated Kaplan-Meier digitizer used for the digitization accuracy checks (Table S5A and S5D).
# Optional environment variables (used only for the Table S5D figures that needed them): KMCAL (fit axis calibration to detected ticks: xfirst,yfirst,ystep),
# KMMASK (whiten regions "x0,y0,x1,y1;..." in 110-dpi page coordinates), KMTICK (tick window,offset,min),
# KMGAP (tick grouping gap), KMROT (page rotation, degrees), KMMISS/KMACQ (re-acquire a curve after a gap).
# Requires poppler (pdftoppm), numpy and Pillow.
# Automated KM digitizer: python python/km_digitize.py pdf page x0 y0 x1 y1 xmax xstep times colorspec...
# crop box given at 110 dpi coordinates (as seen in preview); axis ticks detected automatically.
import sys, subprocess, tempfile, os, numpy as np
from PIL import Image
pdf,page=sys.argv[1],int(sys.argv[2]); D=400
bx=[float(v)*D/110 for v in sys.argv[3:7]]
xmax,xstep=float(sys.argv[7]),float(sys.argv[8])
CAL=[float(v) for v in os.environ.get('KMCAL','').split(',')] if os.environ.get('KMCAL') else None  # xfirst,yfirst,ystep (y in %)
times=[float(t) for t in sys.argv[9].split(',')]
colors=sys.argv[10:]  # name:R,G,B
out=os.path.join(tempfile.mkdtemp(), f"p{page}")
subprocess.run(['pdftoppm','-r',str(D),'-f',str(page),'-l',str(page),'-png','-singlefile',pdf,out],check=True)
im=np.asarray(Image.open(out+'.png').convert('RGB').rotate(float(os.environ.get('KMROT','0')),expand=True)).astype(int)
for mk in filter(None,os.environ.get('KMMASK','').split(';')):  # whiten legend/table/label regions (110-dpi page coords)
    m0,m1,m2,m3=[int(float(v)*D/110) for v in mk.split(',')]; im[m1:m3,m0:m2]=255
x0,y0,x1,y1=map(int,bx); C=im[y0:y1,x0:x1]
dark=(C.sum(axis=2)<250)
H,W=dark.shape
# y axis: column with longest dark vertical run in left 40%
colsum=dark[:, :int(W*0.4)].sum(axis=0); ax=int(np.argmax(colsum))
# x axis: row with longest dark horizontal run in bottom 40%
rowsum=dark[int(H*0.6):,:].sum(axis=1); ay=int(np.argmax(rowsum))+int(H*0.6)
# y ticks: rows where pixels ax-12..ax-3 are dark
TW=[int(v) for v in os.environ.get('KMTICK','14,3,6').split(',')]
yt=[r for r in range(H) if dark[r,max(0,ax-TW[0]):ax-TW[1]].sum()>=TW[2]]
def groups(v):
    g=[];
    for a in v:
        if g and a-g[-1][-1]<=int(os.environ.get('KMGAP','2')): g[-1].append(a)
        else: g.append([a])
    return [np.mean(x) for x in g]
yt=groups(yt)
xt=groups([c for c in range(W) if dark[ay+TW[1]:ay+TW[0],c].sum()>=TW[2]])
nx=int(round(xmax/xstep))+1
assert len(yt)>=2, yt
if CAL is None:
    ytop,ybot=yt[0],yt[-1]; ny=len(yt)
    xt=[x for x in xt if x>=ax-3][:nx]
    assert len(xt)==nx,(len(xt),nx,xt[:5])
    xl,xr=xt[0],xt[-1]
    def tx(t): return xl+(xr-xl)*t/xmax
    def val(py): return (ybot-py)/(ybot-ytop)
else:
    xfirst,yfirst,ystep=CAL
    xt=[x for x in xt if x>=ax-3]
    xv=[xfirst+i*xstep for i in range(len(xt))]
    yv=[(yfirst-i*ystep)/100 for i in range(len(yt))]
    bx_,ax_=np.polyfit(xv,xt,1); by_,ay_=np.polyfit(yv,yt,1)
    rx=max(abs(np.array(xt)-(bx_*np.array(xv)+ax_))); ry=max(abs(np.array(yt)-(by_*np.array(yv)+ay_)))
    assert rx<4 and ry<4,(rx,ry,xt,yt)
    ytop,ybot=yt[0],yt[-1]; ny=len(yt); xl,xr=xt[0],xt[-1]
    def tx(t): return bx_*t+ax_
    def val(py): return (py-ay_)/by_
print("yt",[round(v) for v in yt],"xt",[round(v) for v in xt][:4],"ax",ax,"ay",ay,file=sys.stderr)
if colors==['auto']:
    from collections import Counter
    f=C.reshape(-1,3); sat=f.max(1)-f.min(1); cnt=Counter(map(tuple,f[sat>80])).most_common(40)
    pick=[]
    for col,_ in cnt:
        if all(np.abs(np.array(col)-np.array(p)).sum()>120 for p in pick): pick.append(col)
        if len(pick)==2: break
    colors=[f"c{i}:{p[0]},{p[1]},{p[2]}" for i,p in enumerate(pick)]
res={}
for cs in colors:
    name,rgb=cs.split(':'); rgb=np.array([int(v) for v in rgb.split(',')])
    m=(np.abs(C-rgb).sum(axis=2)<60)
    # follow the curve from t=0 (y=top) rightwards, always taking the run nearest the previous position
    def runs_at(cc):
        rows=np.where(m[:,cc])[0]
        if len(rows)==0: return []
        rr=[]; s0=rows[0]; p=rows[0]
        for r in rows[1:]:
            if r!=p+1: rr.append((s0,p)); s0=r
            p=r
        rr.append((s0,p)); return rr
    last=(ay_+by_*1.0) if CAL else ytop; track={}; miss=0
    for cc in range(int(round(tx(0)))+2, int(round(tx(max(times))))+5):
        rr=runs_at(cc)
        if not rr: continue
        # candidate edges: a vertical drop spans the run; horizontal segment is thin
        best=min(rr,key=lambda ab: min(abs(ab[0]-last),abs(ab[1]-last)))
        a,b=best
        lim=60 if (track and miss<int(os.environ.get('KMMISS','1000000000'))) else int(os.environ.get("KMACQ","60"))
        if min(abs(a-last),abs(b-last))>lim: miss+=1; continue  # jump too far: label or other curve
        miss=0
        if b-a<=14: track[cc]=(a+b)/2; last=(a+b)/2   # thin run = horizontal segment
        else: last=b  # vertical step or censor mark: do not sample, keep following from its bottom
    print(name,"track",len(track),file=sys.stderr)
    vals=[]
    for t in times:
        c=int(round(tx(t))); ks=[k for k in track if abs(k-c)<=4] or [min(track,key=lambda k:abs(k-c))]
        vals.append(round(100*val(np.median([track[k] for k in ks])),1) if ks else None)
    res[name]=vals
print(f"axis x={ax} y={ay} yticks={ny} xticks={len(xt)} xpx={xl:.0f}-{xr:.0f} ypx={ytop:.0f}-{ybot:.0f}")
for k,v in res.items(): print(k, [c for c in colors if c.startswith(k+':')][0], dict(zip(times,[float(x) if x is not None else None for x in v])))
