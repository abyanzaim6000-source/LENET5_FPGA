"""Redraw the manuscript diagrams and plots from the saved per-image record."""
from pathlib import Path
import csv
import matplotlib as mpl
mpl.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch
root=Path(__file__).resolve().parents[1]
fig=root/"manuscript/figures"
platforms=["KV260","PYNQ-Z2"]
with (root/"evidence/per_image.csv").open() as stream:
    records=list(csv.DictReader(stream))
variants={platform:[r for r in records if r["platform"]==platform] for platform in platforms}
mpl.rcParams.update({'font.size':8,'font.family':'DejaVu Sans','axes.spines.top':False,'axes.spines.right':False,'pdf.fonttype':42})
colors=['#006477','#ae5029']
f,axs=plt.subplots(1,3,figsize=(7.0,2.05),layout='constrained')
for ax,field,title in zip(axs,['observed_pl_ms','ps_reference_ms','workflow_ms'],['Start to observed done','Python INT8 reference','Validation workflow']):
 for i,p in enumerate(platforms):
  a=np.array([float(r[field]) for r in variants[p]]);ax.scatter(i+np.linspace(-.14,.14,len(a)),a,s=8,alpha=.63,color=colors[i],linewidths=0)
  ax.plot([i-.23,i+.23],[a.mean()]*2,color='black',lw=1.5)
 ax.set_title(title,fontsize=9);ax.set_xticks([0,1],platforms);ax.set_xlim(-.5,1.5);ax.set_ylabel('Time (ms)');ax.grid(axis='y',alpha=.22);ax.set_axisbelow(True)
f.savefig(fig/'timing.pdf');plt.close(f)
f,ax=plt.subplots(figsize=(3.45,1.75),layout='constrained');pos=np.arange(4);w=.34
for i,(p,v) in enumerate(zip(platforms,[[19,11,18,5],[31.82,21.2,25.71,20.91]])):ax.bar(pos+(i-.5)*w,v,w,color=colors[i],label=p,hatch='' if i==0 else '//',edgecolor='white',linewidth=.4)
ax.set_xticks(pos,['LUT','FF','BRAM','DSP']);ax.set_ylim(0,41);ax.set_ylabel('Device capacity (%)');ax.legend(frameon=False,ncol=2,fontsize=7,loc='upper right');ax.grid(axis='y',alpha=.2);ax.set_axisbelow(True);f.savefig(fig/'utilization.pdf');plt.close(f)
f,ax=plt.subplots(figsize=(7.05,2.45));ax.set_xlim(0,10);ax.set_ylim(0,3);ax.axis('off');f.subplots_adjust(0,0,1,1)
def box(x,y,w,h,s,color):
 ax.add_patch(FancyBboxPatch((x,y),w,h,boxstyle='round,pad=0.04,rounding_size=.075',facecolor=color,edgecolor='#30485b',lw=.8));ax.text(x+w/2,y+h/2,s,ha='center',va='center',fontsize=8)
def arr(a,b):
 ax.add_patch(FancyArrowPatch(a,b,arrowstyle='-|>',mutation_scale=9,color='#30485b',lw=1))
ax.text(.12,2.8,'PROCESSING SYSTEM',weight='bold',size=8);ax.text(5.16,2.8,'PROGRAMMABLE LOGIC',weight='bold',size=8)
box(.15,1.62,1.93,.76,'Python / PYNQ\nprepare, start, poll','#e3f2f1');box(2.62,1.62,1.89,.76,'Control interconnect\nGP0 or HPM0','#edf3f6');box(5.2,1.5,4.52,1.00,'One controlled LeNet-5 core\nC1 → S2 → C3 → S4 → C5 → F6 → output\nLocal feature maps between stages','#e3f2f1');arr((2.12,2),(2.55,2));arr((4.55,2),(5.13,2))
box(.15,.18,1.93,.73,'DDR buffers\nimage, weights, result','#e3f2f1');box(2.62,.18,1.89,.73,'PS memory port\nHP0 or HP0_FPD','#edf3f6');box(5.2,.18,4.52,.73,'Seven AXI4 memory masters\nAXI Interconnect (Z2) or SmartConnect (KV260)','#edf3f6')
arr((7.5,1.47),(7.5,.98));arr((5.14,.55),(4.58,.55));arr((2.55,.55),(2.13,.55));ax.text(.12,1.17,'AXI4-Lite control above • memory transaction initiators below',fontsize=7,color='#344b60')
f.savefig(fig/'architecture.pdf');plt.close(f)
from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch,FancyBboxPatch
from matplotlib import rcParams
rcParams['pdf.fonttype']=42
fig,ax=plt.subplots(figsize=(3.47,2.15));fig.subplots_adjust(0,0,1,1);ax.set(xlim=(0,10),ylim=(0,6));ax.axis('off')
def b(x,y,w,h,s,c):
 ax.add_patch(FancyBboxPatch((x,y),w,h,boxstyle='round,pad=0.04,rounding_size=0.08',edgecolor='#355367',facecolor=c,lw=.75));ax.text(x+w/2,y+h/2,s,fontsize=7,ha='center',va='center')
def a(x,y,u,v):
 ax.add_patch(FancyArrowPatch((x,y),(u,v),arrowstyle='-|>',mutation_scale=7,lw=.7,color='#355367'))
b(.1,4.5,4.1,1.05,'5-row line buffer\n5 × 5 pixel window','#e4eff2');b(5.8,4.5,4.1,1.05,'Local weight bank\n25 weights / filter','#e4eff2')
b(1.85,2.25,6.3,1.22,'8 parallel partial sums\n4 groups for 25 products','#d8edeb');a(2.2,4.45,3.7,3.55);a(7.8,4.45,6.3,3.55)
b(.1,.15,4.3,1.12,'Reduce + bias\nsigned INT32','#e4eff2');b(5.6,.15,4.3,1.12,'ReLU + Q31 rescale\nclip to [0, 127]','#e4eff2');a(4.2,2.2,2.5,1.36);a(4.49,.71,5.52,.71);fig.savefig(root/'manuscript/figures/c1.pdf')
