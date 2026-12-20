"""Build linked verification results from fresh MATLAB outputs (standard library)."""
import csv
from pathlib import Path
base = Path(__file__).resolve().parent
def read(name):
    with (base/name).open(encoding="utf-8-sig") as f:
        return list(csv.DictReader(f))
data = [{k:float(v) for k,v in row.items()} for row in read("model.csv")]
assert [r["case_id"] for r in data]==list(range(10))
assert all(r['repeat_delta']==0 and r["residual"]<=1e-9 for r in data)
c,h=data[0],data[-1]
v=data[1:-1]
checks=read("components.csv")+read("frames.csv")
before={r['ID']:r['Model result'] for r in read('v2/trace.csv')}
def outcome(ok):
    return "PASS" if ok else "FAIL"
def unit(t):
    rows=[x for x in checks if x['test']==t]
    assert rows,t
    return outcome(all(x['passed']=='1' for x in rows))
def allof(*states):
    return outcome(all(s=='PASS' for s in states))
M=[unit('TM-%02d'%i) for i in range(1,20)]
M[16]=allof(M[16],outcome(min(h['surge_s'],h['thermal_s'])>0))
S=[
 outcome(all(abs(x['initial_rpm_error'])<=.01 and x['initial_fuel_delta']<=1e-7 for x in (c,h))),
 outcome(c['rmse']<=.2 and c['peak']<=.5),
 outcome(h['rmse']<=260 and h['peak']<=1500 and abs(h['final_rpm_error'])<=1),
 outcome(all(x['rmse']<=2.6 and x['peak']<=36 and x['late_rmse']<=.60 for x in v)),
 outcome(all(x['SMmin']>=15 and x['low_count']==0 for x in data)),
 outcome(all(x['T4max']<=1350 and x['hot_count']==0 for x in data)),
 outcome(all(x['min_f']>=x['floor_f']-1e-9 and x['max_f']<=x['ceiling_f']+1e-9 and x['slew']<=x['rate_limit']+1e-6 for x in data)),
 outcome(min(h['surge_s'],h['thermal_s'])>0 and h['selector_delta']<=1e-9),
 outcome(max(x['load_error_W'] for x in (c,h))<200),
 allof(unit('TS-10'),unit('TH-02'),unit('TH-03')),unit('TS-11'),unit('TS-12'),'OPEN','PARTIAL','OPEN']
H=['PARTIAL',unit('TH-02'),allof(unit('TH-03'),M[11]),allof(*M[1:4]),
   allof(unit('TH-05'),*M[4:9]),M[12],M[13],allof(*M[14:16]),
   allof(unit('TH-09'),M[17]),'OPEN',unit('TH-11'),'PARTIAL',unit('TH-13'),'OPEN']
# Derived criteria are additional checks. Keep reference and native evidence distinct.
direct=read('native_tests.csv')
sweeps=read('native_boundaries.csv')
assert len(direct)==41 and len(sweeps)==13
noise=[r for r in sweeps if r['test']=='Noise']
assert len(noise)==1 and int(noise[0]['samples'])==32001
def direct_ok(*stimuli):
    chosen=[r for r in direct if r['stimulus'] in stimuli]
    assert {r['stimulus'] for r in chosen}==set(stimuli)
    return outcome(all(r['passed']=='1' for r in chosen))
def sweep(*tests):
    rows=[r for r in sweeps if r['test'] in tests]
    assert len(rows)==2*len(tests)
    return outcome(all(r['passed']=='1' for r in rows))
import zipfile
with (base/'model_views/blocks.tsv').open(encoding='utf-8-sig') as f:
    nodes=[r for r in csv.DictReader(f,delimiter='\t') if r['view']=='native']
types=[r['type'] for r in nodes]
permitted=set('Abs Clock Constant DotProduct Gain Inport Integrator Logic Lookup Math MinMax Mux Outport Product RelationalOperator Saturate Signum SubSystem Sum Switch'.split())
with zipfile.ZipFile(base.parent/'controllers200/TG200_MPC.slx') as model:
    clean=not any('stateflow' in k.lower() for k in model.namelist())
assert len(nodes)==200
baseline=read('v2/model.csv')
assert len(baseline)==10
drift=[max(abs(float(row[k])-d[k]) for row,d in zip(baseline,data)) for k in ('rmse','peak','SMmin','T4max')]
B=[outcome(clean and set(types)<=permitted),
   allof(outcome(types.count('Integrator')==2),direct_ok('trim')),
   allof(sweep('Schedule'),outcome(noise[0]['passed']=='1')),sweep('Horizon'),direct_ok('trim','accelerate','decelerate'),
   sweep('Projection'),allof(sweep('Valve 0.03','Valve 0.06'),S[3]),sweep('Windup'),
   direct_ok(*(x['stimulus'] for x in direct if x['stimulus'].startswith('preflight'))),
   direct_ok('NaN speed','Inf demand','overflow','below table','above table','first knot','last knot'),
   outcome(all(r['passed']=='1' for r in direct)),outcome(max(drift)<=1e-6)]
native_links={}
for i,criteria in enumerate([[2],[3],[3],[3],[4],[4],[4],[5],[5],[6],[6],[9,10],[6,9],[7],[8],[8],[],[9,10,11],[]]):
    native_links[f"MPC-{i+1:02}"]=criteria
    M[i]=allof(M[i],*(B[j-1] for j in criteria))
for i,criteria in {2:[10],3:[9],4:[3],5:[4,5],6:[6],7:[7],8:[8],9:[10,11]}.items():
    native_links[f"HLR-{i:02}"]=criteria
    H[i-1]=allof(H[i-1],*(B[j-1] for j in criteria))
notes=[
 'C/H first samples and repeated traces','C full trace','H full trace and terminal error','V1–V8 scored individually','Both curves rescored. Nominal criterion only','Station 4 model output','Grid rate and bounds only. Bench pending','H left intervals and final release','Runner flags and load error. Bench pending','Warm synchronization and configuration gate','Logical receiver tick only. Platform timing pending','Qualified reset and fresh re-entry','Independent protection absent','H diagnostic subset only','Position monitor absent',
 'Initialization and gate tested separately','Channel faults, age and ordering','Profile binding, units, shape and domain','TM-02 through TM-04','Quadrature and independent least squares','Feasible projection and invalid interval rejection','TM-14 and V3','TM-15 and TM-16','Invalid command and zero derivative on rejection','No target timing evidence','First cause and recovery','Offline flags only','Protection discrete only. Physical path pending','No measured position interface',
 'BLK-02 two active states. Ten states in reference only','Interpolation and future-knot change','Basis and fitted coefficients','Clipping and domain rejection','Fixture and runner settings','Regular integrals','Singular and near-singular quadrature','Independent matrix exponential','Two synthetic sensitivity vectors','Nine C trim points','H nodes and midpoints','Domain and grid rejection','Empty interval rejection and feasible bounds','Both lag settings','Back-calculation signs','Conditional threshold and signs','Offline ties and H activation','Invalid parameters and nonfinite arithmetic','Offline terminal flags and durations']
notes+=['Native subtree inventory','Fuel and bias at fresh start','Knots and midpoints','Independent quadrature','Raw and Q versus reference','65 speeds per profile','Signed rates and lag','Strict deadband','Parameter rejection before sim','Input faults and endpoints','Both rates and command gating','Four metrics across ten cases']
records=[]
for (file,prefix,test,states) in [('system','SYS','TS',S),('software','HLR','TH',H),('mpc','MPC','TM',M),('block','BLK','TB',B)]:
    tests=(base/(file+'-tests.md')).read_text(encoding='utf-8-sig')
    path=base/(file+'.md')
    lines=path.read_text(encoding='utf-8-sig').splitlines()
    for i,line in enumerate(lines):
        if line.startswith('ID | '):
            lines[i]=line.split(' | Model result')[0]+' | Model result'
            lines[i+1]='|'.join(['---']*6)
        if not line.startswith(prefix+'-') or ' | ' not in line:continue
        cells=line.split(' | ')[:5]
        rid=cells[0]
        index=int(rid[-2:])-1
        tid=test+rid[-3:]
        procedure=next(x for x in tests.splitlines() if x.startswith(tid+' | '))
        status=states[index]
        detail=notes[len(records)]
        lines[i]=' | '.join(cells)+f' | {before.get(rid,"NEW")} → [{status}](evidence.md) · {tid} · {detail}'
        parents=cells[1] if prefix!='SYS' else 'System need'
        records.append([rid,parents,cells[2],cells[4],tid,*procedure.split(' | ')[1:],before.get(rid,"NEW"),status,detail])
    path.write_text('\n'.join(lines)+'\n',encoding='utf-8')
assert len(records)==len(notes)==len(set(r[0] for r in records))==60
for row in records[15:]:
    assert all(p in [r[0] for r in records] for p in row[1].split())
with (base/'trace.csv').open('w',encoding='utf-8-sig',newline='') as f:
    out=csv.writer(f,lineterminator='\n')
    out.writerow(['ID','Parents','Requirement','MoC','Test','Procedure','Acceptance','Before','Model result','Scope'])
    out.writerows(records)
with (base/'supplemental.csv').open('w',encoding='utf-8',newline='') as f:
    out=csv.writer(f,lineterminator='\n')
    out.writerow(['ID','Additional_block_checks'])
    for rid,tests in native_links.items():
        out.writerow([rid,' '.join(f'TB-{n:02}' for n in tests)])
counts={s:sum(r[-2]==s for r in records) for s in ('PASS','FAIL','PARTIAL','OPEN')}
print(counts)
report=['# Verification results by requirement','',
'[Package](README.md) · [Combined matrix](trace.csv) · [Full precision simulation metrics](model.csv) · [Component observations](components.csv)','',
'## Decision','',
'Revision 3 model dispositions, including twelve derived block requirements. ' + ', '.join(f'{n} {s}' for s,n in counts.items())+'. Results refer to the exercised model scope only. A passing simulation does not close additional means of compliance.','',
'## Closed-loop runs','',
'Two initial native series and one final series with the NaN lookup guard ran in separate folders. The final series supplies the scored values. Each series includes nine 40 s climb runs and one 15 s hot run. Compare valid-input traces using the replay audit. This checks deterministic repeatability on one host. It does not provide independent implementation or test independence.','',
'Case | Samples | RMSE rpm | Peak rpm | Peak time s | Late RMSE rpm | Min margin % | Max T4 K | Alternate min % | Load error W',
'---|---:|---:|---:|---:|---:|---:|---:|---:|---:']
labels=['C','V1 inertia 80%','V2 inertia 120%','V3 lag 60 ms','V4 LHV 95%','V5 LHV 105%','V6 noise','V7 estimate 95%','V8 estimate 105%','H']
for label,x in zip(labels,data):
    report.append(label+' | '+str(int(x['samples']))+' | '+' | '.join(f'{x[k]:.5f}' for k in ['rmse','peak','peak_s','late_rmse','SMmin','T4max','alternate_min','load_error_W']))
report+=['',f"Times are relative to each start. H ended at {h['final_rpm_error']:.5f} rpm signed error. Surge limiting lasted {h['surge_s']:.4f} s and thermal limiting {h['thermal_s']:.4f} s. Nominal low-margin and high-T4 counts summed over one series were {sum(r['low_count'] for r in data):.0f} and {sum(r['hot_count'] for r in data):.0f}. Alternate H margin was below 15% for {h['alternate_low_s']:.4f} s. The two curves lead to different decisions. Neither validates physical surge protection.",'',
'## Before and after','',
'[Revision 2 matrix](v2/trace.csv) · [Revision 2 metrics](v2/model.csv) · [Frame fault injections](frames.csv) · [Native block tests](native_tests.csv) · [Boundary sweeps](native_boundaries.csv)','',
'Case | RMSE before → after (rpm) | Peak before → after (rpm) | Δ minimum margin (pp) | Δ T4 maximum (K)',
'---|---:|---:|---:|---:']
for label,old,new in zip(labels,read('v2/model.csv'),data):
    assert int(old['case_id'])==new['case_id']
    report.append(f"{label} | {float(old['rmse']):.6f} → {new['rmse']:.6f} | {float(old['peak']):.6f} → {new['peak']:.6f} | {new['SMmin']-float(old['SMmin']):+.3g} | {new['T4max']-float(old['T4max']):+.3g}")
report+=['','### V6 endpoint investigation','',
'The [trace audit](native_replay.csv) found one row with a difference above 1e−6, at 40 s in V6. The earlier noise adapter used the penultimate segment for the last interval. It extrapolated −5.62449 rpm at the last knot where the input supplies +1.30382 rpm. Fuel, T4 and nominal margin differed by 3.0491e−5 kg/s, 0.82239 K and 0.05257 percentage points. The four TB-12 metrics still passed. In a [controlled rerun](check_endpoint.m) changing only the noise index, the maximum T4 difference over all 16,001 samples fell below 5e−11 K. See the [three endpoint records](endpoint.csv) and [transcript](runs.txt). TB-03 now checks every noise knot and midpoint independently.',
'','## Cross-reference','',
'Requirement | Test | Before | After | Evidence scope','---|---|---|---|---']
for row in records:
    report.append(' | '.join([row[0],row[4],*row[-3:]]))
(base/'evidence.md').write_text('\n'.join(report)+'\n',encoding='utf-8')
