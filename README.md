# Paket Deliverable Lengkap UAS SIG — Kecamatan Dau, Kabupaten Malang

**Tim Penyusun:**
- Naufal Ghali Rahadi (NIM 240605110161)
- pandhu syach aryanto (NIM 240605110002)

**Sistem Koordinat:** WGS 84 / UTM Zone 49S (`EPSG:32749`) | **Luas Studi:** 6955.72 Ha (10 Desa Resmi)

## Struktur Folder
1. `01_Artikel_Ilmiah_dan_Laporan/`
   - `Artikel_Ilmiah_UAS_SIG_Dau_SINTA.docx` — Artikel ilmiah lengkap siap publikasi SINTA 2–3 (termasuk 4 peta A3 & tabel lengkap).
   - `Laporan_Individual_240605110161.docx` — Laporan individual bobot personal NIM 61 & sensitivitas C2.
   - `Laporan_Individual_240605110002.docx` — Laporan individual bobot personal NIM 02 & sensitivitas C3.
2. `02_Data_Survei_dan_Spasial/`
   - `sig_dau_6_layers.gpkg` — GeoPackage 6+1 layer (admin_dau, jalan_osm, titik_survei, poi_dau, tutupan_lahan, kepadatan_penduduk, jejak_survei).
   - `Tabel_Survei_Dau_100_Titik_Terverifikasi.xlsx` — Workbook Excel 5 tab dengan rumus dinamis, validasi data, & grafik.
   - `titik_survei_100_terverifikasi.csv` & `.geojson`, `jejak_gps_survei.geojson`, `SUMBER_PETA.txt`. `FOTO_LAPANGAN`
3. `03_Database_PostGIS/`
   - `schema_dan_dump_dau.sql` — DDL 6 tabel PostGIS, indeks GiST, & INSERT data lengkap.
   - `7_query_spasial_postgis.sql` — 7 query spasial (ST_Within, ST_DWithin, KNN <->, ST_Intersection, ST_Area, ST_IsValid, ST_AsGeoJSON).
4. `04_Peta_Tata_Letak_A3/`
   - 4 Peta Tematik Resolusi Tinggi A3 (`.png`): Kesesuaian Kelompok & NIM, Pergeseran & Grafik Sensitivitas, Autokorelasi LISA & PCA, Tutupan Lahan GLCM & Evaluasi Akurasi RF vs SVM.
5. `05_Kode_Reproducible_Python/`
   - `pipeline_uas_sig_dau.py` & `requirements.txt`.
6. `06_WebGIS_PostGIS_Leaflet/`
   - `index.html` — WebGIS Leaflet interaktif standalone (langsung buka di browser).
   - `api_postgis_flask.py` — Backend REST API Flask + PostGIS.
