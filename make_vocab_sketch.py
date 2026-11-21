"""Compact vocabulary sketch (Python 3.10+)."""
import math
import textwrap
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

# Sketch-level vocabulary; not an exhaustive ontology export.
GROUPS = [
    ('People',
     ['Person', 'Victim', 'Murderer', 'Investigator', 'Detective', 'Police Officer',
      'Forensic Examiner', 'Reliable Witness', 'Person of Interest',
      'Prime Suspect', 'Cleared Person', 'Liar'],
     ['knows', 'relative of', 'spouse of', 'employed by']),
    ('Crime',
     ['Event', 'Crime', 'Murder', 'Injury', 'Fatal Injury', 'Weapon', 'Murder Weapon'],
     ['committed', 'victim of', 'investigates', 'consistent with']),
    ('Motives',
     ['Motive', 'Financial Motive', 'Inheritance', 'Debt', 'Revenge', 'Concealment', 'Passion'],
     ['has motive', 'motive against']),
    ('Space & Time',
     ['Location', 'Building', 'Floor', 'Room', 'Crime Scene', 'Time Point', 'Time of Death'],
     ['part of', 'adjacent to', 'kept in', 'occurred at', 'before']),
    ('Evidence',
     ['Evidence', 'Physical Evidence', 'Trace', 'Fingerprint', 'Digital Record',
      'Phone Log', 'Sensor Log', 'Observation'],
     ['left trace', 'found on', 'observer', 'observed person', 'collected by']),
    ('Statements',
     ['Statement', 'Alibi Statement', 'Corroborated Alibi', 'False Statement'],
     ['made statement', 'claimed location', 'claimed time',
      'corroborated by', 'contradicted by']),
]

# Fixed columns; each item is independently wrapped by width, not blindly grouped by count.
def wrap_items(items, max_chars=38):
    result = []
    line = ''
    for item in items:
        candidate = item if not line else line + ', ' + item
        if len(candidate) > max_chars and line:
            result.append(line)
            line = item
        else:
            line = candidate
    if line: result.append(line)
    return '\n'.join(result)

fig, ax = plt.subplots(figsize=(15.5, 8.7))
fig.patch.set_facecolor('white')
ax.set_xlim(0, 1); ax.set_ylim(0, 1); ax.axis('off')

# 3 columns x 2 rows; generous but equal cards, legible when scaled to page width.
left, right, bottom, top = 0.035, 0.035, 0.025, 0.94
hgap, vgap = 0.018, 0.022
card_w = (1-left-right-2*hgap)/3
card_h = (top-bottom-vgap)/2
styles = ['#F3F5F7', '#F8F4F1', '#F3F6F2', '#F4F5FA', '#F8F7F2', '#F5F3F7']

fig.suptitle('Knowledge Base Sketch', fontsize=19, weight='bold', y=.985)

for i, (title, concepts, relations) in enumerate(GROUPS):
    c, r = i%3, i//3
    x = left+c*(card_w+hgap)
    y = top-(r+1)*card_h-r*vgap
    patch = FancyBboxPatch((x,y),card_w,card_h,
                           boxstyle='round,pad=0.003,rounding_size=0.012',
                           edgecolor='#000000',facecolor=styles[i],linewidth=1.0)
    ax.add_patch(patch)
    pad=.016
    yy = y+card_h-.026
    ax.text(x+pad,yy,title,fontsize=15.5,weight='bold',va='top',color='#000000')
    yy-=.060
    ax.text(x+pad,yy,'CLASSES / CONCEPTS',fontsize=9.2,weight='bold',va='top',color='#000000')
    yy-=.035
    class_lines=wrap_items(concepts, 35)
    ax.text(x+pad,yy,class_lines,fontsize=11.2,va='top',linespacing=1.35,color='#1D2731')
    yy-=.030*len(class_lines.split('\n'))+.026
    ax.plot([x+pad,x+card_w-pad],[yy+.009,yy+.009],color='#C4C9CF',lw=.7)
    yy-=.016
    ax.text(x+pad,yy,'RELATIONS',fontsize=9.2,weight='bold',va='top',color='#000000')
    yy-=.034
    rel_lines=wrap_items(relations, 35)
    ax.text(x+pad,yy,rel_lines,fontsize=11.2,style='italic',va='top',
            linespacing=1.35,color='#000000')
    bottom_estimate=yy-.030*len(rel_lines.split('\n'))
    if bottom_estimate<y+.014:
        print('WARNING: content may overflow:',title,bottom_estimate,y)

plt.subplots_adjust(left=0,right=1,bottom=0,top=1)
for suffix in ('png',):
    fig.savefig('oakwood_kbsketch.'+suffix,dpi=240,facecolor='white')
plt.close(fig)
