import pandas as pd

# Excel'de ilk iki satır başlık, veri 3. satırdan başlıyor
df = pd.read_excel("pm10.xlsx", header=None, skiprows=2, usecols=[0, 1],
                   names=["tarih_saat", "pm10"])

# Tarih-saat: 11.12.2025 01:00:00 biçimini gerçek tarihe çevir
df["tarih_saat"] = pd.to_datetime(df["tarih_saat"], format="%d.%m.%Y %H:%M:%S",
                                  errors="coerce")

# PM10: virgüllü sayıyı (27,92) noktalıya çevir, sayısal yap
df["pm10"] = (df["pm10"].astype(str).str.strip()
              .str.replace(",", ".", regex=False))
df["pm10"] = pd.to_numeric(df["pm10"], errors="coerce")

# Tarihi okunamayan (boş ya da bozuk) satırları at
df = df.dropna(subset=["tarih_saat"])

df.to_csv("pm10_temiz.csv", index=False)

print(df.head())
print("Satır sayısı:", len(df))
print("Eksik PM10 sayısı:", df["pm10"].isna().sum())
print("İlk tarih:", df["tarih_saat"].min())
print("Son tarih:", df["tarih_saat"].max())
print("Tekrarlı tarih sayısı:", df["tarih_saat"].duplicated().sum())