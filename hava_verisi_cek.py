import requests
import pandas as pd
import numpy as np

URL = "https://archive-api.open-meteo.com/v1/archive"
parametreler = {
    "latitude": 37.18,
    "longitude": 33.22,
    "start_date": "2025-12-11",
    "end_date": "2026-12-11",
    "hourly": "temperature_2m,relative_humidity_2m,precipitation,surface_pressure,wind_speed_10m,wind_direction_10m",
    "wind_speed_unit": "ms",
    "timezone": "Europe/Istanbul",
}

yanit = requests.get(URL, params=parametreler, timeout=60)
yanit.raise_for_status()
veri = yanit.json()

df = pd.DataFrame(veri["hourly"])
df = df.rename(columns={
    "time": "tarih_saat",
    "temperature_2m": "sicaklik",
    "relative_humidity_2m": "nem",
    "precipitation": "yagis",
    "surface_pressure": "basinc",
    "wind_speed_10m": "ruzgar_hizi",
    "wind_direction_10m": "ruzgar_yonu",
})
df["tarih_saat"] = pd.to_datetime(df["tarih_saat"])

# Rüzgârı u/v bileşenlerine ayır (yön: rüzgârın geldiği yön)
yon_rad = np.deg2rad(df["ruzgar_yonu"])
df["ruzgar_u"] = -df["ruzgar_hizi"] * np.sin(yon_rad)
df["ruzgar_v"] = -df["ruzgar_hizi"] * np.cos(yon_rad)

df.to_csv("karaman_hava_durumu.csv", index=False)

print(df.head())
print("Satır sayısı:", len(df))
print(df.isna().sum())