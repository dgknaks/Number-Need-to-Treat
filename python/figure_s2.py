"""Figure S2: digitized versus reported landmark estimates (automated and manual digitization).
Run from the repository root: python python/figure_s2.py  -> Figures/FigureS2.pdf and .png"""
import csv, os, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':8,'axes.edgecolor':'#666666','axes.labelcolor':'#191919',
    'xtick.color':'#666666','ytick.color':'#666666','axes.linewidth':0.6,'pdf.fonttype':42})
rows=list(csv.DictReader(open('data/digitization_reported_vs_digitized.csv')))
auto=[(r['trial'],float(r['reported_pct']),float(r['digitized_pct'])) for r in rows]
man=[(r['trial'],float(r['reported_pct']),float(r['digitized_pct'])) for r in csv.DictReader(open('data/digitization_manual_himalaya.csv'))]
BLUE,ORANGE,INK,MUTED,GRID='#257de0','#f47230','#191919','#666666','#e6e6e6'
order=['TOPAZ-1','KEYNOTE-966','CheckMate 9DW','CheckMate 8HW','HIMALAYA']
fig,(a,b)=plt.subplots(1,2,figsize=(7.6,3.4),gridspec_kw={'width_ratios':[1,1.25],'wspace':0.32})
# A
a.plot([0,80],[0,80],color=MUTED,lw=0.8,ls='--',zorder=1,label='Line of identity')
a.scatter([r for _,r,_ in auto],[d for *_,d in auto],s=22,color=BLUE,edgecolor='white',lw=0.8,zorder=3,label='Automated (27 values, 5 trials)')
a.scatter([r for _,r,_ in man],[d for *_,d in man],s=26,marker='D',color=ORANGE,edgecolor='white',lw=0.8,zorder=4,label='Manual, 2 investigators (HIMALAYA)')
a.set_xlim(0,80);a.set_ylim(0,80);a.set_aspect('equal')
a.set_xlabel('Reported landmark estimate, %');a.set_ylabel('Digitized landmark estimate, %')
a.grid(color=GRID,lw=0.5);a.set_axisbelow(True)
for s in ('top','right'): a.spines[s].set_visible(False)
a.legend(loc='upper left',frameon=False,fontsize=7,handletextpad=0.4)
fig.canvas.draw();yt=max(a.get_position().y1,b.get_position().y1)+0.04
fig.text(a.get_position().x0-0.07,yt,'A',fontweight='bold',fontsize=10,color=INK)
# B
for i,t in enumerate(order):
    ds=[d-r for tt,r,d in auto if tt==t]
    xs=[i-0.12+o for o in [(-0.16,-0.05,0.06,0.17,-0.1,0.11,0.0,-0.16,0.17)[k] for k in range(len(ds))]]
    b.scatter(xs,ds,s=22,color=BLUE,edgecolor='white',lw=0.8,zorder=3)
    if t=='HIMALAYA':
        dm=[d-r for _,r,d in man]
        b.scatter([i+0.18+o for o in (-0.05,0.05,-0.05,0.05)],dm,s=26,marker='D',color=ORANGE,edgecolor='white',lw=0.8,zorder=4)
b.axhline(0,color=MUTED,lw=0.8,ls='--',zorder=1)
b.set_xticks(range(len(order)));b.set_xticklabels(['TOPAZ-1','KEYNOTE-\n966','CheckMate\n9DW','CheckMate\n8HW','HIMALAYA'],fontsize=7)
b.set_ylim(-1.6,1.6);b.set_ylabel('Digitized − reported, percentage points')
b.grid(axis='y',color=GRID,lw=0.5);b.set_axisbelow(True)
for s in ('top','right'): b.spines[s].set_visible(False)
b.tick_params(axis='x',length=0)
fig.text(b.get_position().x0-0.07,yt,'B',fontweight='bold',fontsize=10,color=INK)
os.makedirs('Figures',exist_ok=True)
for ext in ('pdf','png'): fig.savefig(f'Figures/FigureS2.{ext}',dpi=600 if ext=='png' else None,bbox_inches='tight')
