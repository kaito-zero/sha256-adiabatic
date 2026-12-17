# Remove the lpflow (low-power isolation) cells from the sky130_fd_sc_hd
# liberty so ABC does not use them as buffers. Writes sky130_hd_tt_nolp.lib.
import re, sys
src=open(sys.argv[1]).read()
out=[]; i=0; removed=0
while True:
    m=re.search(r'\n\s*cell\s*\(\s*"?(sky130_fd_sc_hd__[A-Za-z0-9_]+)"?\s*\)\s*\{', src[i:])
    if not m:
        out.append(src[i:]); break
    start=i+m.start(); name=m.group(1); j=i+m.end(); depth=1
    while depth and j < len(src):
        c=src[j]
        if c=='{': depth+=1
        elif c=='}': depth-=1
        j+=1
    if 'lpflow' in name or 'probe' in name:
        out.append(src[i:start]); removed+=1
    else:
        out.append(src[i:j])
    i=j
open('sky130_hd_tt_nolp.lib','w').write(''.join(out))
print("removed cells:", removed)
