#!/usr/bin/env python3
"""Re-create the two measurements reported against RENESIS v92.6
(issue #1 follow-up and PR #2).

usage: python3 run_all.py [--full] [--lib FILE] [--renesis DIR]

  (default)      c17, the small chain circuit, the extraction decks: about 3 minutes
  --full         also c432 at 10 ns and 40 ns: about 25 minutes more
  --lib FILE     the SKY130 ngspice library, sky130.lib.spice
                 (default: $SKY130_LIB, else ~/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice)
  --renesis DIR  a RENESIS checkout with csrc/renesis built: also print the
                 model's own figures and check that --spice-gen writes the
                 decks in decks/

Needs python3 and ngspice on the PATH. Everything is written to out/.
"""
import os, re, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'out')
C_OUT = 1.68          # fF, the technology file's c_out_ff
VDD = 1.8

# name, deck in decks/, ramp ns, steady cycles measured, output load fF, retractile clock order
CASES = [
    ('c17',          'c17.sp',        1,   4, C_OUT,  False),
    ('c17',          'c17.sp',        3,   4, C_OUT,  False),
    ('c17',          'c17.sp',        10,  4, C_OUT,  False),
    ('c17',          'c17.sp',        30,  4, C_OUT,  False),
    ('c17',          'c17.sp',        100, 4, C_OUT,  False),
    ('c17 no load',  'c17.sp',        10,  4, 0.0001, False),
    ('chain',        'chain.sp',      3,   3, C_OUT,  False),
    ('chain',        'chain.sp',      10,  3, C_OUT,  False),
    ('chain',        'chain.sp',      40,  3, C_OUT,  False),
    ('chain retr',   'chain.sp',      3,   3, C_OUT,  True),
    ('chain retr',   'chain.sp',      10,  3, C_OUT,  True),
    ('chain retr',   'chain.sp',      40,  3, C_OUT,  True),
    ('chain v92.6',  'chain_v926.sp', 3,   3, C_OUT,  False),
    ('chain v92.6',  'chain_v926.sp', 10,  3, C_OUT,  False),
    ('chain v92.6',  'chain_v926.sp', 40,  3, C_OUT,  False),
]
FULL = [
    ('c432',         'c432.sp',       10,  2, C_OUT,  False),
    ('c432',         'c432.sp',       40,  2, C_OUT,  False),
]

# (e_diss fJ, e_up fJ) per cycle: ngspice 42, sky130A (ciel 354ca96), tt, 27 C
REFERENCE = {
    ('c17', 1): (3.682, 66.38), ('c17', 3): (1.539, 65.29), ('c17', 10): (1.110, 65.08),
    ('c17', 30): (1.547, 65.38), ('c17', 100): (3.001, 66.49), ('c17 no load', 10): (0.996, 59.56),
    ('chain', 3): (12.538, 112.05), ('chain', 10): (8.179, 110.37), ('chain', 40): (8.015, 110.03),
    ('chain retr', 3): (5.915, 109.74), ('chain retr', 10): (3.108, 108.77), ('chain retr', 40): (3.707, 108.83),
    ('chain v92.6', 3): (33.823, 168.49), ('chain v92.6', 10): (17.671, 165.92), ('chain v92.6', 40): (14.082, 164.62),
    ('c432', 10): (1713.3, 3009.6), ('c432', 40): (1506.6, 2991.7),
}

# RENESIS v92.6, tgate_sky130, "energy capped@6 cycle" in pJ. --spice-gen writes the capped map.
MODEL = {            # circuit: (unmodified v92.6, with the c_diff_ff term of PR #2)
    'c17':   (0.0108864, 0.133488),
    'c432':  (2.43156,   6.27679),
    'chain': (None,      0.284342),   # two-level map, 40 devices (the PR build's choice)
    'chain v92.6': (0.0264384, None), # three-level map, 75 devices (unmodified v92.6's choice)
}


def arg(flag):
    return sys.argv[sys.argv.index(flag) + 1] if flag in sys.argv else None


def ngspice(deck):
    log = deck[:-3] + '.log'
    with open(log, 'w') as f:
        subprocess.run(['ngspice', '-b', os.path.basename(deck)], cwd=OUT, stdout=f, stderr=subprocess.STDOUT)
    return open(log).read()


def main():
    lib = arg('--lib') or os.environ.get('SKY130_LIB') or os.path.expanduser(
        '~/.ciel/sky130A/libs.tech/ngspice/sky130.lib.spice')
    if not os.path.isfile(lib):
        sys.exit(f'SKY130 library not found: {lib}\n'
                 'Install it with:  pip install ciel && ciel enable --pdk-family sky130 -l sky130_fd_pr 354ca965b3ea7bc881dc849e27f00d1e1d7a2376\n'
                 'or pass --lib /path/to/sky130.lib.spice')
    os.makedirs(OUT, exist_ok=True)
    tools = os.path.join(HERE, 'tools')
    cases = CASES + (FULL if '--full' in sys.argv else [])
    got = {}

    print(f'library: {lib}\n')
    print('1. SPICE, energy per cycle from the four power-clock sources')
    print(f'   {"circuit":<13}{"ramp":>7}  {"dissipated":>12} {"(recorded)":>12}  {"up-ramp":>11} {"(recorded)":>12}')
    for name, deck, ramp, ncyc, cout, retr in cases:
        base = f'{deck[:-3]}_{"noload_" if cout < 1 else ""}{ramp}ns'
        dst = os.path.join(OUT, base + '.sp')
        subprocess.run([sys.executable, os.path.join(tools, 'sky130ize.py'), os.path.join(HERE, 'decks', deck),
                        dst, str(ramp), str(ncyc), str(cout), lib], check=True)
        if retr:
            src, dst = dst, os.path.join(OUT, base.replace('chain_', 'chain_retr_') + '.sp')
            subprocess.run([sys.executable, os.path.join(tools, 'make_retractile.py'), src, dst, str(ramp)], check=True)
        m = re.search(r'RESULT e_diss_per_cycle (\S+) e_up_per_cycle (\S+)', ngspice(dst))
        if not m:
            print(f'   {name:<13}{ramp:>5} ns  no result, see {dst[:-3]}.log')
            continue
        ed, eu = float(m.group(1)) * 1e15, float(m.group(2)) * 1e15
        got[(name, ramp)] = (ed, eu)
        r = REFERENCE.get((name, ramp), (float('nan'),) * 2)
        print(f'   {name:<13}{ramp:>5} ns  {ed:>9.3f} fJ {r[0]:>9.3f} fJ  {eu:>8.2f} fJ {r[1]:>9.2f} fJ')

    print('\n2. What the clocks circulate (twice the up-ramp energy at 10 ns) against the model\'s cycle energy')
    print(f'   {"circuit":<13}{"SPICE":>10}  {"v92.6":>10} {"ratio":>6}  {"with c_diff":>12} {"ratio":>6}')
    for name in ('c17', 'c432', 'chain', 'chain v92.6'):
        if (name, 10) not in got:
            continue
        sp = 2 * got[(name, 10)][1] / 1000.0
        a, b = MODEL[name]
        fa = f'{a:>7.4f} pJ {a / sp:>6.2f}' if a else f'{"":>10} {"":>6}'
        fb = f'{b:>9.4f} pJ {b / sp:>6.2f}' if b else ''
        print(f'   {name:<13}{sp:>7.4f} pJ  {fa}  {fb}')

    print('\n3. Dissipation against ramp time. Adiabatic loss falls as the ramp slows; a floor does not.')
    for name in ('c17', 'chain', 'chain retr', 'chain v92.6', 'c432'):
        row = [(r, got[(n, r)][0]) for (n, r) in sorted(got) if n == name]
        if row:
            print(f'   {name:<13}' + '   '.join(f'{r} ns {e:.2f} fJ' for r, e in row))
    if ('chain', 10) in got and ('chain retr', 10) in got:
        d = got[('chain', 10)][0] - got[('chain retr', 10)][0]
        est = 0.5 * (C_OUT + 2 * 0.86) * VDD ** 2
        print(f'   chain, 10 ns: 4-phase minus retractile = {d:.2f} fJ; half C V^2 of the stranded output rail = {est:.2f} fJ')

    print('\n4. Extraction decks')
    for deck in ('extract.sp', 'ron_dc.sp'):
        s = open(os.path.join(HERE, 'extract', deck)).read()
        s = re.sub(r'^\.lib .*$', f'.lib {lib} tt', s, flags=re.M)
        dst = os.path.join(OUT, deck)
        open(dst, 'w').write(s)
        log = ngspice(dst)
        for k, v in re.findall(r'RESULT (\S+) (\S+)', log):
            v = float(v) * (1e15 if k.endswith('_fF') else 1.0)
            print(f'   {k} = {v:.4g}' + ('   (at mid-rail)' if k == 'r_on_ohm' else ''))
        rs = [float(x.split()[3]) for x in log.splitlines() if re.match(r'^\d+\s+\S+\s+\S+\s+\S+\s*$', x)]
        if rs:
            print(f'   r_on over the swing: {min(rs):.0f} to {max(rs):.0f} ohm, mean {sum(rs) / len(rs):.0f} ohm')

    ren = arg('--renesis')
    if ren:
        exe = os.path.join(ren, 'csrc', 'renesis')
        print(f'\n5. RENESIS at {ren}')
        regen = os.path.join(OUT, 'regen')
        os.makedirs(regen, exist_ok=True)
        for label, src in (('c17', os.path.join(ren, 'bench', 'isc', 'c17.isc')),
                           ('c432', os.path.join(ren, 'bench', 'c432.v')),
                           ('chain', os.path.join(HERE, 'decks', 'chain.v'))):
            p = subprocess.run([exe, '--tech-dir', os.path.join(HERE, 'tech'), '--tech', 'tgate_sky130',
                                '--spice-gen', os.path.join(regen, label), src],
                               cwd=ren, capture_output=True, text=True, env=dict(os.environ, PYTHONHASHSEED='0'))
            text = p.stdout + p.stderr
            dev = re.search(r'devices (\d+) \(capped (\d+)\)', text)
            en = re.search(r'capped@\d+\s+cycle (\S+) pJ', text)
            if not (dev and en):
                print(f'   {label}: could not read the report\n{text}')
                continue
            new = [l for l in open(os.path.join(regen, label + '.sp')) if label + '.sp' not in l and '_po.txt' not in l]
            match = 'none of the decks in decks/'
            for cand in (label + '.sp', label + '_v926.sp'):
                path = os.path.join(HERE, 'decks', cand)
                if os.path.isfile(path):
                    stem = cand[:-3]
                    old = [l for l in open(path) if stem + '.sp' not in l and '_po.txt' not in l]
                    if old == new:
                        match = 'decks/' + cand
            print(f'   {label:<6} capped devices {dev.group(2):>4}   capped cycle {en.group(1)} pJ   --spice-gen output matches {match}')


if __name__ == '__main__':
    main()
