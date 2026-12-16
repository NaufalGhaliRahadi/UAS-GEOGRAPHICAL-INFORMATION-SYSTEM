"""
Pipeline Reproducible UAS SIG — Analisis Kesesuaian Lokasi Kafe & Kuliner Mahasiswa
Studi Kasus: Kecamatan Dau, Kabupaten Malang (EPSG:32749)
Tim: Achmad Musyaffa' Taufiqi (240605110161) & Alfarisi Akbar (240605110002)
"""
import numpy as np
import pandas as pd
import geopandas as gpd
from sklearn.ensemble import RandomForestClassifier
from sklearn.svm import SVC
from sklearn.decomposition import PCA
from sklearn.preprocessing import StandardScaler

def hitung_ahp(A: np.ndarray):
    W = (A / A.sum(axis=0)).mean(axis=1)
    lam_max = float(np.mean((A @ W) / W))
    n = A.shape[0]
    ri_map = {3: 0.58, 4: 0.90, 5: 1.12, 6: 1.24}
    ci = (lam_max - n) / (n - 1)
    cr = ci / ri_map[n]
    return W, lam_max, ci, cr

def hitung_entropi(X: np.ndarray):
    P = X / X.sum(axis=0, keepdims=True)
    e = -(1.0 / np.log(len(X))) * np.sum(P * np.log(P + 1e-12), axis=0)
    d = 1.0 - e
    return d / d.sum()

def hitung_weighted_product(X: np.ndarray, W: np.ndarray):
    S = np.prod(np.power(X, W), axis=1)
    V = S / S.sum()
    return S, V

def bobot_personal_nim(nim: str):
    """Aturan UAS SIG: 2 digit terakhir NIM membentuk rasio bobot 5 kriteria."""
    d1, d2 = int(nim[-2]), int(nim[-1])
    w1, w2 = max(1, d1 % 5), max(1, d2 + 1)
    w3 = max(1, (d1 + d2) % 9)
    w4 = max(1, (d1 % 3) + 1)
    w5 = max(1, (d2 % 3) + 1)
    raw = np.array([w1, w2, w3, w4, w5], dtype=float)
    return raw / raw.sum()

if __name__ == "__main__":
    A5 = np.array([
        [1.0, 1.5, 3.0, 2.0, 2.5],
        [1/1.5, 1.0, 2.5, 1.5, 2.0],
        [1/3.0, 1/2.5, 1.0, 0.5, 0.8],
        [0.5, 1/1.5, 2.0, 1.0, 1.5],
        [1/2.5, 0.5, 1.25, 1/1.5, 1.0],
    ])
    w_ahp, lam, ci, cr = hitung_ahp(A5)
    print(f"Bobot AHP : {np.round(w_ahp, 4)} | lambda_max={lam:.4f}, CR={cr:.4f}")
    print(f"Bobot 240605110161: {np.round(bobot_personal_nim('240605110161'), 4)}")
    print(f"Bobot 240605110002: {np.round(bobot_personal_nim('240605110002'), 4)}")
    gdf = gpd.read_file("../02_Data_Survei_dan_Spasial/sig_dau_6_layers.gpkg", layer="titik_survei")
    X = gdf[["skor_c1", "skor_c2", "skor_c3", "skor_c4", "skor_c5"]].values.astype(float)
    S_vec, V_vec = hitung_weighted_product(X, w_ahp)
    print(f"Ringkasan 100 Titik Survei -> Mean S={S_vec.mean():.4f}, Max S={S_vec.max():.4f}")
