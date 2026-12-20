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
checks=read("components.csv")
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
 unit('TH-02'),unit('TH-02'),'OPEN','OPEN','PARTIAL','OPEN']
H=['PARTIAL',unit('TH-02'),M[11],allof(*M[1:4]),allof(*M[4:9]),M[12],M[13],allof(*M[14:16]),M[17],'OPEN','OPEN','PARTIAL','OPEN','OPEN']
notes=[
 'C/H first samples and repeated traces','C full trace','H full trace and terminal error','V1–V8 scored individually','Both curves rescored. Nominal criterion only','Station 4 model output','Grid rate and bounds only. Bench pending','H left intervals and final release','Runner flags and load error. Bench pending','Invalid speed still returns demand','No fault request on invalid input. Deadline untested','No trip state machine','Independent protection absent','H diagnostic subset only','Position monitor absent',
 'Warm states only. No enable gate','NaN speed and infinite reference accepted','Malformed H grids accepted','TM-02 through TM-04','Regular cases pass. Singular prediction fails','Feasible projections pass. Empty interval fails','TM-14 and V3','TM-15 and TM-16','Nonfinite raw output without rejection','No target timing evidence','No trip latch','Offline flags only','No independent inhibit','No measured position interface',
 'Two initial state patterns','Interpolation and future-knot change','Basis and fitted coefficients','Five clipped points per profile','Fixture and runner settings','Regular integrals','Singular and near-singular failures','Independent matrix exponential','Two synthetic sensitivity vectors','Nine C trim points','H nodes and midpoints','Outside range and malformed grids accepted','Empty interval returned minimum','Both lag settings','Back-calculation signs','Conditional threshold and signs','Offline ties and H activation','Invalid parameters and nonfinite arithmetic','Offline terminal flags and durations']
records=[]
for (file,prefix,test,states) in [('system','SYS','TS',S),('software','HLR','TH',H),('mpc','MPC','TM',M)]:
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
        lines[i]=' | '.join(cells)+f' | [{status}](evidence.md) · {tid} · {detail}'
        parents=cells[1] if prefix!='SYS' else 'System need'
        records.append([rid,parents,cells[2],cells[4],tid,*procedure.split(' | ')[1:],status,detail])
    path.write_text('\n'.join(lines)+'\n',encoding='utf-8')
assert len(records)==len(notes)==len(set(r[0] for r in records))==48
for row in records[15:]:
    assert all(p in [r[0] for r in records] for p in row[1].split())
with (base/'trace.csv').open('w',encoding='utf-8-sig',newline='') as f:
    out=csv.writer(f,lineterminator='\n')
    out.writerow(['ID','Parents','Requirement','MoC','Test','Procedure','Acceptance','Model result','Scope'])
    out.writerows(records)
counts={s:sum(r[-2]==s for r in records) for s in ('PASS','FAIL','PARTIAL','OPEN')}
print(counts)
report=['# Verification results by requirement','',
'[Package](README.md) · [Combined matrix](trace.csv) · [Full precision simulation metrics](model.csv) · [Component observations](components.csv)','',
'## Decision','',
'The reference model does not meet all proposed requirements. ' + ', '.join(f'{n} {s}' for s,n in counts.items())+'. Results refer to the exercised model scope only. A passing simulation does not close additional means of compliance.','',
'## Closed-loop runs','',
'Two independent MATLAB processes ran the same frozen inputs in fresh directories. Each produced nine 40 s climb traces and one 15 s hot trace. Corresponding trace arrays were exactly equal. This checks deterministic repeatability on one host. It does not provide independent implementation or test independence.','',
'Case | Samples | RMSE rpm | Peak rpm | Peak time s | Late RMSE rpm | Min margin % | Max T4 K | Alternate min % | Load error W',
'---|---:|---:|---:|---:|---:|---:|---:|---:|---:']
labels=['C','V1 inertia 80%','V2 inertia 120%','V3 lag 60 ms','V4 LHV 95%','V5 LHV 105%','V6 noise','V7 estimate 95%','V8 estimate 105%','H']
for label,x in zip(labels,data):
    report.append(label+' | '+str(int(x['samples']))+' | '+' | '.join(f'{x[k]:.5f}' for k in ['rmse','peak','peak_s','late_rmse','SMmin','T4max','alternate_min','load_error_W']))
report+=['',f"Times are relative to each start. H ended at {h['final_rpm_error']:.5f} rpm signed error. Surge limiting lasted {h['surge_s']:.4f} s and thermal limiting {h['thermal_s']:.4f} s. Nominal low-margin and high-T4 counts summed over one series were {sum(r['low_count'] for r in data):.0f} and {sum(r['hot_count'] for r in data):.0f}. Alternate H margin was below 15% for {h['alternate_low_s']:.4f} s. The two curves lead to different decisions. Neither validates physical surge protection.",'',
'## Findings and scope','',
'1. Invalid inputs can yield finite selected demands even when the raw value is NaN. Test validity before clipping. Implement explicit inhibition, transactional rejection and independent receiver handling before repeating TH-02 and TH-09.',
'2. Both profiles lose numerical accuracy near a = −1/τ. C also fails at a = 0. Use continuous limits and cancellation-resistant calculations before repeating TM-07. An infinite error entry represents any nonfinite result.',
'3. H accepts out-of-range speed and defective grids. Both profiles return 0.015 lbm/s against an infeasible 0.014 ceiling. Validate configuration and arbitrate an empty interval through the safety supervisor.',
'4. The threshold scoring tests exercise offline reporting. The controller has no demonstrated watchdog, independent trip, position monitoring or target output validity. No bench, HIL, aircraft or certification credit is claimed.','',
'## Cross-reference','',
'Requirement | Test | Model result | Evidence scope','---|---|---|---']
for row in records:
    report.append(' | '.join([row[0],row[4],row[-2],row[-1]]))
(base/'evidence.md').write_text('\n'.join(report)+'\n',encoding='utf-8')
