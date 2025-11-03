import pandas as pd
import requests
from io import StringIO
import time

files = [
    "la.data.7.Alabama", "la.data.8.Alaska", "la.data.9.Arizona",
    "la.data.10.Arkansas", "la.data.11.California", "la.data.12.Colorado",
    "la.data.13.Connecticut", "la.data.14.Delaware", "la.data.15.DC",
    "la.data.16.Florida", "la.data.17.Georgia", "la.data.18.Hawaii",
    "la.data.19.Idaho", "la.data.20.Illinois", "la.data.21.Indiana",
    "la.data.22.Iowa", "la.data.23.Kansas", "la.data.24.Kentucky",
    "la.data.25.Louisiana", "la.data.26.Maine", "la.data.27.Maryland",
    "la.data.28.Massachusetts", "la.data.29.Michigan", "la.data.30.Minnesota",
    "la.data.31.Mississippi", "la.data.32.Missouri", "la.data.33.Montana",
    "la.data.34.Nebraska", "la.data.35.Nevada", "la.data.36.NewHampshire",
    "la.data.37.NewJersey", "la.data.38.NewMexico", "la.data.39.NewYork",
    "la.data.40.NorthCarolina", "la.data.41.NorthDakota", "la.data.42.Ohio",
    "la.data.43.Oklahoma", "la.data.44.Oregon", "la.data.45.Pennsylvania",
    "la.data.46.PuertoRico", "la.data.47.RhodeIsland", "la.data.48.SouthCarolina",
    "la.data.49.SouthDakota", "la.data.50.Tennessee", "la.data.51.Texas",
    "la.data.52.Utah", "la.data.53.Vermont", "la.data.54.Virginia",
    "la.data.56.Washington", "la.data.57.WestVirginia", "la.data.58.Wisconsin",
    "la.data.59.Wyoming"
]

base = "https://download.bls.gov/pub/time.series/la/"
headers = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)"}

all_dfs = []
failed = []

for fname in files:
    url = base + fname
    print(f"Descargando {fname} ... ", end="")
    try:
        r = requests.get(url, headers=headers, timeout=30)
        r.raise_for_status()
        content = r.text.strip()
        # usar fixed-width reader (los archivos tienen columnas fijas)
        df = pd.read_fwf(StringIO(content), header=None, names=["series_id","year","period","value","footnote_codes"])
        df = df.dropna(subset=["series_id"])
        df = df[df["period"].str.startswith("M")]
        df = df[df["series_id"].str.endswith("000000000008")]
        if not df.empty:
            df["state"] = fname.split(".", 2)[2]
            df["value"] = pd.to_numeric(df["value"], errors="coerce")
            all_dfs.append(df[["state","series_id","year","period","value"]])
            print("✅")
        else:
            print("⚠️ (sin LFPR)")
    except Exception as e:
        print(f"❌ ({e})")
        failed.append((fname, str(e)))
    time.sleep(0.5)

if not all_dfs:
    print("\n❌ No se descargó ningún estado con LFPR. Revisa el formato o filtros.")
else:
    full = pd.concat(all_dfs, ignore_index=True)
    annual = full.groupby(["state","year"], as_index=False)["value"].mean().rename(columns={"value":"lfpr"})
    annual.to_csv("laus_state_lfpr_annual.csv", index=False)
    print("\n✅ Archivo final guardado: laus_state_lfpr_annual.csv")

if failed:
    print("\n⚠️ Fallaron descargas o lecturas para:")
    for f, err in failed:
        print(f" - {f} -> {err}")
