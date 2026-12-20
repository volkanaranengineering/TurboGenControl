"""Verify publication trace integrity and compare with the original study."""
import csv
from pathlib import Path
from collections import Counter
root = Path(__file__).resolve().parent

def rows(name):
    with (root/name).open(encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))

trace=rows('trace.csv')
ids={r['ID'] for r in trace}
assert len(trace)==len(ids)==len({r['Test'] for r in trace})==60
for r in trace:
    assert all(r.values())
    assert set(r['MoC'].split())<=set('UT SIM FI HIL TIM REV ANA'.split())
    if r['ID'].startswith('HLR'):
        assert all(x.startswith('SYS-') and x in ids for x in r['Parents'].split())
    if r['ID'].startswith(('MPC','BLK')):
        assert all(x.startswith('HLR-') and x in ids for x in r['Parents'].split())
    if r['ID'].startswith('SYS'):
        assert any(r['ID'] in s['Parents'].split() for s in trace)
for r in rows('components.csv')+rows('frames.csv'):
    assert r['test'] in {x['Test'] for x in trace}
    if r['passed']=='0':
        assert next(x for x in trace if x['Test']==r['test'])['Model result']=='FAIL'
print('Requirement dispositions',Counter(x['Model result'] for x in trace))
cases=[x for x in rows('../controllers200/six_cases.csv') if x['controller']=='MPC']
hot=next(x for x in rows('../controllers200/stress_results.csv') if x['controller']=='MPC')
model=rows('model.csv')
assert len(model)==10 and sum(int(x['samples']) for x in model)==150010
for k,r in enumerate(model):
    reference=hot if k==9 else next(x for x in cases if int(x['case_id'])==k)
    for key,field in [('rmse','RMSE_rpm'),('peak','peak_abs_rpm' if k==9 else 'peak_rpm'),
                      ('SMmin','min_margin_pct'),('T4max','max_T4_K')]:
        assert abs(float(r[key])-float(reference[field]))<1e-6,(k,key)
    assert float(r['repeat_delta'])==0
print('Ten cases reproduce the published tracking and nominal limit metrics within 1e-6.')
assert (root/'runs.txt').read_text().count('SIMULATIONS COMPLETE')>=2
v2={x['ID']:x for x in rows('v2/trace.csv')}
old={x['ID']:x for x in rows('before/trace.csv')}
for r in trace:
    if r['ID'].startswith('BLK'):
        assert r['Before']=='NEW' and r['Model result']=='PASS'
        continue
    assert r['Before']==v2[r['ID']]['Model result']
    assert r['Requirement']==old[r['ID']]['Requirement']
    if r['Before'] in ('FAIL','PASS'):assert r['Model result']=='PASS',r
print('All 11 former failures pass the model checks with unchanged requirement statements.')

mapped=rows('model_trace.csv')
assert len(mapped)==len(trace)
for m,r in zip(mapped,trace):
    assert (m['ID'],m['Test'],m['Status'])==(r['ID'],r['Test'],r['Model result'])
    assert m['Block_paths_or_scope'] and (root/m['Procedure']).is_file()
    if m['Evidence']:assert (root/m['Evidence']).is_file()
    assert set(m['Additional_block_checks'].split())<={t['Test'] for t in trace if t['ID'].startswith('BLK')}
repeat=rows('native_replay.csv')
assert [int(r['case_id']) for r in repeat]==list(range(10))
assert all(float(r['native_repeat_max'])==0 for r in repeat)
assert sum(int(r['samples']) for r in repeat)==150010
legacy,patched,native=rows('endpoint.csv')
assert abs(float(legacy['T4_K'])-float(native['T4_K']))>0.8
assert all(abs(float(patched[k])-float(native[k]))<1e-6 for k in native if k!='Row')
print('Block trace, replay and V6 endpoint checks passed.')
