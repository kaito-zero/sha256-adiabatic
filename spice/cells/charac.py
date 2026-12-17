# Characterize every cell type the round uses: random input sequence, load set
# to the cell's average fanout capacitance in this netlist (liberty pin caps).
import re, random, subprocess, collections, json
LIB='/root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib'
SP='/root/.ciel/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice'
lib=open(LIB).read()
# pin capacitances per cell
pincap={}
for m in re.finditer(r'cell\s*\(\s*"?(sky130_fd_sc_hd__\w+)"?\s*\)\s*\{', lib):
    name=m.group(1); start=m.end(); depth=1; j=start
    while depth and j<len(lib):
        if lib[j]=='{': depth+=1
        elif lib[j]=='}': depth-=1
        j+=1
    body=lib[start:j]
    caps={}
    for pm in re.finditer(r'pin\s*\(\s*"?(\w+)"?\s*\)\s*\{', body):
        k=pm.end(); dep=1
        while dep and k<len(body):
            if body[k]=='{': dep+=1
            elif body[k]=='}': dep-=1
            k+=1
        pb=body[pm.end():k]
        c=re.search(r'\n\s*capacitance\s*:\s*([\d.eE+-]+)', pb)
        d=re.search(r'direction\s*:\s*"?(\w+)', pb)
        if d: caps[pm.group(1)]=(d.group(1), float(c.group(1))*1e-12 if c else 0.0)
    pincap[name]=caps
# subckt ports
ports={}
for m in re.finditer(r'^\.subckt\s+(\S+)\s+(.*)$', open(SP).read(), re.M):
    ports[m.group(1)]=m.group(2).split()
# the netlist: cell types, and each output net's fanout capacitance
v=open('../cmos/round_sky130.v').read()
insts=re.findall(r'(sky130_fd_sc_hd__\w+)\s+(\S+)\s*\((.*?)\);', v, re.S)
net_load=collections.defaultdict(float); drivers={}
for cell,inst,body in insts:
    for p,q in re.findall(r'\.(\w+)\(([^)]*)\)', body):
        q=q.strip()
        d,c=pincap[cell][p]
        if d=='input': net_load[q]+=c
        else: drivers[q]=(cell,inst)
OUTCAP=5e-15   # a primary output drives a pipeline register
fanout=collections.defaultdict(list)
for q,(cell,inst) in drivers.items():
    load=net_load.get(q,0.0)
    if q.startswith('s_next'): load+=OUTCAP
    fanout[cell].append(load)
counts=collections.Counter(c for c,_,_ in insts)
VDD=1.8; T=2e-9; EDGE=50e-12; N=32
random.seed(7)
results={}
for cell,n in counts.items():
    load=sum(fanout[cell])/len(fanout[cell])
    ins=[p for p in ports[cell] if pincap[cell].get(p,('x',0))[0]=='input']
    outs=[p for p in ports[cell] if pincap[cell].get(p,('x',0))[0]=='output']
    L=[f"* {cell}", f".lib /root/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice tt",
       f".include {SP}", "VDD VPWR 0 1.8", "VSS VGND 0 0"]
    vecs=[[random.getrandbits(1) for _ in ins] for _ in range(N+1)]
    for k,p in enumerate(ins):
        pts=[f"0 {VDD*vecs[0][k]}"]
        for i in range(1,N+1):
            t=i*T; pts.append(f"{t:.3e} {VDD*vecs[i-1][k]}"); pts.append(f"{t+EDGE:.3e} {VDD*vecs[i][k]}")
        L.append(f"V{p} {p} 0 PWL({' '.join(pts)})")
    nets=[]
    for p in ports[cell]:
        if p in ('VPWR','VPB'): nets.append('VPWR')
        elif p in ('VGND','VNB'): nets.append('VGND')
        else: nets.append(p)
    L.append("X1 "+" ".join(nets)+" "+cell)
    for o in outs: L.append(f"C{o} {o} 0 {load:.4e}")
    L.append(f".tran 10p {(N+1)*T:.3e}")
    L.append(".control"); L.append("run")
    L.append(f"meas tran qq integ i(VDD) from={T:.3e} to={(N+1)*T:.3e}")
    L.append(f"let en = -qq*{VDD}"); L.append(f"let eper = en/{N}")
    L.append("echo RESULT $&eper"); L.append("quit"); L.append(".endc"); L.append(".end")
    fn=f"{cell}.sp"; open(fn,'w').write("\n".join(L)+"\n")
    out=subprocess.run(['ngspice','-b',fn],capture_output=True,text=True).stdout
    m=re.search(r'RESULT\s+([-\d.eE+]+)', out)
    e=float(m.group(1)) if m else None
    results[cell]=dict(count=n, load_fF=load*1e15, e_per_eval_fJ=(e*1e15 if e else None))
    print(f"{cell:32s} n={n:4d} load={load*1e15:6.2f} fF  E={e*1e15 if e else float('nan'):7.2f} fJ/eval")
total=sum(r['count']*r['e_per_eval_fJ'] for r in results.values() if r['e_per_eval_fJ'])
json.dump(results,open('cmos_cells.json','w'),indent=1)
print(f"\nROUND TOTAL (sum count x E, random inputs): {total/1000:.2f} pJ per evaluation at 1.8 V")
