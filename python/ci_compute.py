"""95% CIs for NNT (ORR/MPR, 24-month OS) and NNH (grade >=3 TRAE).
Reads data/cards.csv and data/per_arm_n.csv; writes data/ci_results.csv.
Methods: Newcombe hybrid score CI for the risk difference (Stat Med 1998), inverted to NNT/NNH
(Altman, BMJ 1998); HR-based 24-month NNT after Altman and Andersen (BMJ 1999)."""
import csv, math, json, os
A=os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "data") + os.sep
cards=list(csv.DictReader(open(A+'cards.csv')))  # extracted rates and NNT/NNH per scenario (Table S1)
nn={r['id']:r for r in csv.DictReader(open(A+'per_arm_n.csv'))}
HR={1:(0.62,0.48,0.79),2:(0.62,0.48,0.80),3:None,4:(0.64,0.51,0.80),5:(0.79,0.64,0.97),6:(0.64,0.46,0.90),7:(0.70,0.57,0.85),
8:(0.71,0.61,0.81),9:(0.76,0.65,0.85),10:None,11:(0.74,0.66,0.84),12:(0.73,0.60,0.88),13:(0.78,0.67,0.91),14:(0.79,0.66,0.95),
15:(0.85,0.70,1.04),16:(0.78,0.63,0.96),17:(0.79,0.63,0.99),18:(0.75,0.64,0.88),19:(0.86,0.75,0.99),20:(0.66,0.52,0.85),
21:(0.76,0.65,0.89),22:(0.79,0.65,0.96),23:(0.85,0.71,1.02),24:(0.85,0.73,1.00),25:None,26:(0.61,0.45,0.83),27:(0.73,0.53,0.99),28:None,29:(0.70,0.49,1.01)}
z=1.959964
def wilson(x,n):
    p=x/n; d=1+z*z/n; c=p+z*z/(2*n); h=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))
    return (c-h)/d,(c+h)/d
def newcombe(p1,n1,p2,n2):
    q1=p1; q2=p2
    l1,u1=wilson(p1*n1,n1); l2,u2=wilson(p2*n2,n2); d=q1-q2
    lo=d-math.sqrt((q1-l1)**2+(u2-q2)**2); hi=d+math.sqrt((u1-q1)**2+(q2-l2)**2)
    return d,lo,hi
def fmt(d,lo,hi,pos='NNTB',neg='NNTH'):
    # d,lo,hi = absolute differences where positive = more of the outcome with IO
    c=lambda x: "∞" if abs(x)<1e-12 else math.ceil(1/abs(x)-1e-9)
    if lo>=0 and d>0: return f"{c(d)} ({c(hi)} to {c(lo)})"
    if hi<0: return f"{neg} {c(d)} ({c(lo)} to {c(hi)})"
    pt = (f"{c(d)}" if d>0 else (f"{neg} {c(d)}" if d<0 else "∞"))
    return f"{pt} ({pos} {c(hi)} to ∞ to {neg} {c(lo)})"
def f(x): return None if x in ('','NA',None) else float(x)
out=[]
for r in cards:
    i=int(r['id']); n=nn[str(i)]
    row={'id':i,'trial':r['trial'],'regimen':r['regimen'],'population':r['biomarker']}
    # ORR / MPR
    pi,pc=f(r['ORR_io']),f(r['ORR_c'])
    ni,nc=f(n['n_io_efficacy']),f(n['n_control_efficacy'])
    if pi is not None and ni:
        d,lo,hi=newcombe(pi/100,int(ni),pc/100,int(nc))
        row['ORR_diff_pp']=f"{100*d:.1f} ({100*lo:.1f} to {100*hi:.1f})"
        row['ORR_NNT_95CI']=fmt(d,lo,hi) if d>0 else ('NB' if d<=0 else '')
        if d<=0: row['ORR_NNT_95CI']=f"NB; diff CI {100*lo:.1f} to {100*hi:.1f} pp"
    # TRAE
    ti,tc=f(r['TRAE_io']),f(r['TRAE_c']); si,sc=f(n['n_io_safety']),f(n['n_control_safety'])
    if ti is not None and si:
        d,lo,hi=newcombe(ti/100,int(si),tc/100,int(sc))
        row['TRAE_diff_pp']=f"{100*d:.1f} ({100*lo:.1f} to {100*hi:.1f})"
        row['NNH_95CI']=fmt(d,lo,hi,pos='NNTH',neg='NNTB') if d>0 else f"NEH (fewer events; diff {100*d:.1f} pp, CI {100*lo:.1f} to {100*hi:.1f})"
    # OS24 Altman-Andersen
    s=f(r['OS24_c'])
    if HR.get(i) and s is not None:
        h,hl,hh=HR[i]; S=s/100
        d=S**h-S; lo=S**hh-S; hi=S**hl-S
        row['OS24_obs_NNT']=r['s_OS24']
        row['OS24_AA_NNT_95CI']=fmt(d,lo,hi)
        row['OS24_AA_diff_pp']=f"{100*d:.1f} ({100*lo:.1f} to {100*hi:.1f})"
        row['OS24_obs_diff_pp']=f"{f(r['OS24_io'])-s:.1f}"
    # 24-month OS uses the number randomized per arm; it differs from the efficacy n only
    # where the efficacy n is the response-evaluable population (ATTRACTION-3, IMbrave150)
    OS_ITT={5:(210,209),20:(336,165)}
    oi,oc=OS_ITT.get(i,(ni,nc))
    if s is not None and f(r['OS24_io']) is not None and ni:
        d,lo,hi=newcombe(f(r['OS24_io'])/100,int(oi),s/100,int(oc))
        row['OS24_binom_NNT_95CI']=fmt(d,lo,hi) if d>0 else 'NB'
    out.append(row)
keys=['id','trial','regimen','population','ORR_diff_pp','ORR_NNT_95CI','TRAE_diff_pp','NNH_95CI','OS24_obs_diff_pp','OS24_obs_NNT','OS24_AA_diff_pp','OS24_AA_NNT_95CI','OS24_binom_NNT_95CI']
w=csv.DictWriter(open(A+'ci_results.csv','w',newline=''),fieldnames=keys); w.writeheader()
for r in out: w.writerow({k:r.get(k,'') for k in keys})
for r in out: print(r['id'],r['trial'][:14],'|',r.get('ORR_NNT_95CI',''),'|',r.get('NNH_95CI','')[:50],'| obs',r.get('OS24_obs_NNT',''),'AA',r.get('OS24_AA_NNT_95CI',''),'| bin',r.get('OS24_binom_NNT_95CI',''))
