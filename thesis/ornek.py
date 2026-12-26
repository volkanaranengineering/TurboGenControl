"""TG200 makalesindeki sayısal örneği Python 3 ile yineleyin."""
import csv
from math import sqrt
from pathlib import Path

root = Path(__file__).resolve().parents[1]

def oku(dosya):
    with (root / dosya).open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))

def sayi(x, n=2):
    return f"{x:.{n}f}".replace(".", ",")

def hesapla():
    kayit = oku("controllers200/stress_MPC.csv")
    t = [float(r["time_s"]) for r in kayit]
    d = [float(r["actual_rpm"]) - float(r["command_rpm"]) for r in kayit]
    assert len(t) == 6001 and all(abs(x-i/400)<1e-9 for i,x in enumerate(t))
    kare = sum(x*x for x in d)
    oran = sum(x*x for x,s in zip(d,t) if 1 <= s <= 2) / kare
    print("Hata kareleri toplamında 1–2 s aralığının payı", "%"+sayi(100*oran))
    sonuc = {"rmse": sqrt(kare/len(t)), "peak": max(map(abs,d)),
             "T4max": max(float(r["T4_K"]) for r in kayit),
             "SMmin": min(float(r["margin_pct"]) for r in kayit)}
    pompaj = sicaklik = alternatif = 0
    model = oku("assurance/model.csv")
    h = next(r for r in model if r["case_id"] == "9")
    for i,r in enumerate(kayit):
        q,p,k,c = (float(r[f+"_lbm_s"]) for f in ("raw","surge_cap","T4_cap","limited"))
        assert abs(c-max(float(h["floor_f"]),min(q,p,k,float(h["ceiling_f"])))) < 1e-9
        if t[i] == 1.675:
            print("1,675 s anındaki komut", sayi(c,6),"lbm/s =",sayi(c*0.45359237,6),"kg/s")
        if i+1 < len(t):
            # Her örnek, bir sonraki örneğe kadar geçen süreyi temsil eder.
            dt = t[i+1]-t[i]
            pompaj += dt*(q > p+1e-9 and p < k)
            sicaklik += dt*(q > k+1e-9 and k < p)
            alternatif += dt*(float(r["alt_pct"]) < 15)
    sonuc.update(surge_s=pompaj,thermal_s=sicaklik,alternate_low_s=alternatif)
    for alan,birim in zip(sonuc,["dev/dak","dev/dak","K","%","s","s","s"]):
        assert abs(sonuc[alan]-float(h[alan])) < 1e-6, alan
        print(alan,sayi(sonuc[alan],4),birim)
    assert all(float(r["T4max"])<=1350 and float(r["SMmin"])>=15 for r in model)
    assert round(100*oran,2) == 96.53
    print("On koşulda nominal sınırlar ve zorlama çevriminin yedi ölçütü doğrulandı.")

if __name__ == "__main__":
    hesapla()
