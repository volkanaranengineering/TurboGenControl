"""Verify independent map rescoring and publication links. No Simulink needed."""
from pathlib import Path
import re
import numpy as np
from pypdf import PdfReader
root=Path(__file__).resolve().parents[1]
def read(f):return np.genfromtxt(f,delimiter=',',names=True,encoding='utf-8-sig')
for stem in ['MPC','PI_DOB','Adaptive','Hinf','NDI_ESO','PI_RG','stress_MPC','stress_Hinf','stress_PI_DOB']:
    a=read(root/'controllers200'/(stem+'.csv'))
    hot=stem.startswith('stress_')
    for file,field in [('peaks','margin_pct'),('peak_sensitivity','alt_pct' if hot else 'sensitivity_pct')]:
        p=read(root/'TG200'/(file+'.csv'))
        n=a['Nc']
        assert min(n)>=min(p['speed']) and max(n)<=max(p['speed'])
        w=a['Wc' if hot else 'Wc_kg_s']
        sm=100*(np.interp(n,p['speed'],p['PR'])*w/a['PR']/np.interp(n,p['speed'],p['Wc'])-1)
        assert max(abs(sm-a[field]))<1e-7,stem
for f in root.rglob('*.md'):
    if '.git' in f.parts or 'smoke' in f.parts:continue
    for url in re.findall(r'\]\(([^)]+)\)',f.read_text(encoding='utf-8-sig')):
        if url.startswith('https://'):continue
        assert (f.parent/url.split('#')[0]).exists(),(f,url)
pdf=PdfReader(root/'thesis/TurboGenControl.pdf')
assert len(pdf.pages)==29 and all(len(p.extract_text())>150 for p in pdf.pages)
print('Nine paired margin series, local Markdown links and 29 PDF pages verified.')
