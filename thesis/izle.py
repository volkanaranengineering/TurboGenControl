"""Denklem dizinini gözden geçirilmiş eşleştirmelerden yeniden üretir."""
import csv
from pathlib import Path

here = Path(__file__).resolve().parent
assurance = here.parent / "assurance"

def oku(path, sep=","):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f, delimiter=sep))

# Bölüm, işlev, ilgili Simulink kimlikleri, ayrıntılı kurallar, blok deneyleri
baglar = [
    (6,"İlk koşullar ve durumlar","11 12 13 194 195","01","01 02"),
    (7,"Ölçüm ve ölçekleme","16 17 18 19 20 23 29","02 04","03"),
    (7,"Denge ve yerel model","26 30 31 32 34 35 36 37 38 39 40 41 42","03 04","03"),
    (8,"Valf çözümünün sönüm terimi","49 54 57 59","05 06","04"),
    (8,"Hız denkleminin çözümü","49 50 51 53 54 56 57 58 59 115","05 06 08","04 05"),
    (9,"Sabit giriş integrali","56 66 67 77","06","04"),
    (9,"L sürekliliği","64 66 69 70 71 72 74 75 76 77","07","04"),
    (10,"Valf integrali","53 54 57 85 86 96","06","04"),
    (10,"B sürekliliği","83 85 88 89 90 91 93 94 95 96","07","04"),
    (11,"Serbest yanıt ve duyarlılık","109 110 111 112 113 114 115","08","05"),
    (11,"Maliyet türevi","116 117 118 119 120","09","05"),
    (11,"Ham yakıt komutu","120 121","09","05"),
    (12,"Sınır tabloları","128 129 130 131","10 11 12","06 09 10"),
    (12,"İzdüşüm","132 133 134 135 136 137","13","06"),
    (13,"Valf türevi","145 146 147 194 11","14","07"),
    (13,"Gerçekleşmeyen komut","148 149","14 15 16","07 08"),
    (14,"Geri hesaplama","155 156 157 168","15","08"),
    (14,"Koşullu integral","158 159 160 161 162 163 164 166 168 195 12","16","08"),
    (15,"Geçerlilik kararı","137 179 180 181 182 183 185 186 187 188 189 190 191","12 18","09 10 11"),
    (15,"Komut ve türev izinleri","191 194 195 197 198","18","11")
]
def main():
    article=(here/"OGRETICI.md").read_text(encoding="utf-8-sig").split("\n## ")
    inventory={b["SID"]:b["block"] for b in oku(assurance/"model_views/blocks.tsv","\t")}
    matrix={r["ID"]:r for r in oku(assurance/"model_trace.csv")}
    req={r["ID"]:r for r in oku(assurance/"trace.csv")}
    assert len(matrix)==len(req)==60 and set(matrix)==set(req)
    samples=oku(here/"denklem_deneyi.csv")
    taps={x["SID"] for x in samples}
    assert len(samples)==140 and len(taps)==41
    assert len({(x["SID"],x["element"]) for x in samples})==140
    for x in samples:
        ref=float(x["reference"])
        assert abs(float(x["simulink"])-ref)<=1e-10+1e-9*abs(ref)
        assert 0<=float(x["tolerance_ratio"])<=1
    output=[]
    for i,(page,label,numbers,mpc,blk) in enumerate(baglar,1):
        d=f"D{i:02}"
        assert d in article[page]
        sids=["N"+v for v in numbers.split()]
        paths=[inventory[s] for s in sids]
        ids=["MPC-"+n for n in mpc.split()]+["BLK-"+n for n in blk.split()]
        for rid in ids:
            r=matrix[rid]
            assert r["Test"]==req[rid]["Test"] and r["Status"]==req[rid]["Model result"]
            assert r["Evidence"] and (assurance/r["Evidence"]).is_file()
            parents=req[rid]["Parents"].split()
            systems=sorted({s for h in parents for s in req[h]["Parents"].split()})
            assert all(s in matrix and s.startswith("SYS-") for s in systems)
            output.append([d,page,label," ".join(sids)," | ".join(paths),
                           " ".join(s for s in sids if s in taps)," ".join(systems),
                           " ".join(parents),rid,req[rid]["MoC"],r["Test"],r["Procedure"],
                           r["Evidence"],r["Case_or_check"],r["Status"]])
    assert len(baglar)==20 and taps<=set(" ".join(r[3] for r in output).split())
    with (here/"denklem_izi.csv").open("w",encoding="utf-8-sig",newline="") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(["Denklem","Bölüm","İşlev","SID","Denklemdeki blok yolları",
                         "Deneyde ölçülen SID","Sistem","Yazılım","Gereksinim","MoC",
                         "Deney","Yöntem (assurance)","Kanıt (assurance)","Kayıt","Durum"])
        writer.writerows(output)
    print(len(baglar),"denklem grubu,",len(output),"bağlantı ve",len(samples),"ölçüm doğrulandı.")

if __name__=="__main__":
    main()
