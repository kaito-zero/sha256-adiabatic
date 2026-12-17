# Verilog cell netlist (Yosys write_verilog -noattr) -> SPICE subckt, with the
# real sky130_fd_sc_hd port order including power pins.
import re, sys
lib=open('/root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice').read()
ports={}
for m in re.finditer(r'^\.subckt\s+(\S+)\s+(.*)$', lib, re.M):
    ports[m.group(1)]=m.group(2).split()
v=open('round_sky130.v').read()
def net(n):
    n=n.strip()
    n=re.sub(r'\[(\d+)\]', r'_\1', n)      # s[3] -> s_3
    return n.replace('\\','').replace('.','_')
mod=re.search(r'module\s+(\w+)\s*\((.*?)\);', v, re.S)
top=mod.group(1)
ins=[net(x) for x in re.findall(r'input\s+(?:\[\d+:\d+\]\s+)?(\w+)', v)]
outs=[net(x) for x in re.findall(r'output\s+(?:\[\d+:\d+\]\s+)?(\w+)', v)]
# expand buses
bus={}
for m in re.finditer(r'(input|output)\s+\[(\d+):(\d+)\]\s+(\w+)', v):
    hi,lo=int(m.group(2)),int(m.group(3)); bus[m.group(4)]=(hi,lo)
def expand(names):
    out=[]
    for n in names:
        if n in bus:
            hi,lo=bus[n]; out+= [f"{n}_{i}" for i in range(lo,hi+1)]
        else: out.append(n)
    return out
pins_in=expand(ins); pins_out=expand(outs)
lines=[f".subckt {top} "+" ".join(pins_in+pins_out)+" VPWR VGND"]
n_inst=0
for m in re.finditer(r'(sky130_fd_sc_hd__\w+)\s+(\S+)\s*\((.*?)\);', v, re.S):
    cell,inst,body=m.groups()
    conn=dict((p, net(q)) for p,q in re.findall(r'\.(\w+)\(([^)]*)\)', body))
    order=ports[cell]
    nets=[]
    for p in order:
        if p=='VPWR' or p=='VPB': nets.append('VPWR')
        elif p=='VGND' or p=='VNB': nets.append('VGND')
        else: nets.append(conn[p])
    lines.append(f"X{inst.strip('_')} "+" ".join(nets)+" "+cell)
    n_inst+=1
# assign statements (wires driven by constants or aliases)
for m in re.finditer(r'assign\s+(\S+)\s*=\s*(\S+);', v):
    a,b=net(m.group(1)),net(m.group(2))
    if b in ("1'h0","1'b0"): lines.append(f"V_{a} {a} VGND 0")
    elif b in ("1'h1","1'b1"): lines.append(f"V_{a} {a} VPWR 0")
    else: lines.append(f"R_{a} {a} {b} 0.001")
lines.append(".ends")
open('round_cells.sp','w').write("\n".join(lines)+"\n")
print("instances:",n_inst,"inputs:",len(pins_in),"outputs:",len(pins_out))
