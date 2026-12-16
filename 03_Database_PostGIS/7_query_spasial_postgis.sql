-- ============================================================================
-- 7 QUERY SPASIAL POSTGIS — ANALISIS KESESUAIAN LOKASI KAFE KECAMATAN DAU
-- ============================================================================

-- QUERY 1: Spatial Join Titik Survei dengan Batas Administrasi Desa (ST_Within)
SELECT a.nama_desa, COUNT(t.id) AS jumlah_titik,
       ROUND(AVG(t.skor_wp_ahp)::NUMERIC, 3) AS rata_skor_wp,
       COUNT(*) FILTER (WHERE t.kelas_ahp = 'Tinggi') AS titik_kelas_tinggi
FROM admin_dau a
LEFT JOIN titik_survei t ON ST_Within(t.geom, a.geom)
GROUP BY a.nama_desa
ORDER BY rata_skor_wp DESC NULLS LAST;

-- QUERY 2: Multi-Ring Buffer Analisis Aksesibilitas Kampus & Klaster Kos (ST_Buffer & ST_DWithin)
SELECT p.nama_poi,
       COUNT(t.id) FILTER (WHERE ST_DWithin(t.geom, p.geom, 250)) AS ring_250m,
       COUNT(t.id) FILTER (WHERE ST_DWithin(t.geom, p.geom, 500) AND NOT ST_DWithin(t.geom, p.geom, 250)) AS ring_500m,
       COUNT(t.id) FILTER (WHERE ST_DWithin(t.geom, p.geom, 1000) AND NOT ST_DWithin(t.geom, p.geom, 500)) AS ring_1000m
FROM poi_dau p
LEFT JOIN titik_survei t ON ST_DWithin(t.geom, p.geom, 1000)
WHERE p.kategori = 'kampus'
GROUP BY p.nama_poi
ORDER BY ring_500m DESC;

-- QUERY 3: Nearest Neighbor Distance ke Kompetitor Kafe Terdekat (KNN <-> Operator)
SELECT t.kode_titik, t.nama_desa, k.nama_poi AS kafe_terdekat,
       ROUND(ST_Distance(t.geom, k.geom)::NUMERIC, 1) AS jarak_kompetitor_m
FROM titik_survei t
CROSS JOIN LATERAL (
    SELECT nama_poi, geom FROM poi_dau
    WHERE kategori = 'kafe_eksisting' AND ST_Distance(t.geom, geom) > 1.0
    ORDER BY t.geom <-> geom LIMIT 1
) k
ORDER BY jarak_kompetitor_m ASC LIMIT 15;

-- QUERY 4: Overlay & Perhitungan Luas Interseksi Tutupan Lahan per Desa (ST_Intersection & ST_Area)
SELECT a.nama_desa, tl.kelas_lc,
       ROUND((ST_Area(ST_Intersection(a.geom, tl.geom)) / 10000.0)::NUMERIC, 2) AS luas_ha
FROM admin_dau a
JOIN tutupan_lahan tl ON ST_Intersects(a.geom, tl.geom)
WHERE ST_Area(ST_Intersection(a.geom, tl.geom)) > 1000
ORDER BY a.nama_desa, luas_ha DESC;

-- QUERY 5: Agregasi Kepadatan & Skor Weighted Product untuk Kandidat Zona Optimal
SELECT a.nama_desa, k.kepadatan_km2, a.lisa_queen, a.klaster_pca,
       ROUND(a.mean_v::NUMERIC, 6) AS indeks_kesesuaian_v
FROM admin_dau a
JOIN kepadatan_penduduk k USING (kode_desa)
WHERE a.lisa_queen = 'High-High (Hotspot)' OR k.kepadatan_km2 > 2500
ORDER BY a.mean_v DESC;

-- QUERY 6: Validasi Topologi & Integritas Geometri 6 Layer Spasial (ST_IsValid)
SELECT 'admin_dau' AS nama_layer, COUNT(*) AS total_fitur,
       COUNT(*) FILTER (WHERE ST_IsValid(geom)) AS valid_geometri
FROM admin_dau
UNION ALL
SELECT 'titik_survei', COUNT(*), COUNT(*) FILTER (WHERE ST_IsValid(geom)) FROM titik_survei
UNION ALL
SELECT 'poi_dau', COUNT(*), COUNT(*) FILTER (WHERE ST_IsValid(geom)) FROM poi_dau;

-- QUERY 7: Ekspor Langsung GeoJSON FeatureCollection untuk API WebGIS Leaflet (ST_AsGeoJSON)
SELECT jsonb_build_object(
    'type', 'FeatureCollection',
    'features', jsonb_agg(
        jsonb_build_object(
            'type', 'Feature',
            'geometry', ST_AsGeoJSON(ST_Transform(geom, 4326))::jsonb,
            'properties', jsonb_build_object(
                'kode_titik', kode_titik, 'nama_desa', nama_desa,
                'kategori', kategori, 'kelas_ahp', kelas_ahp, 'skor_wp', skor_wp_ahp
            )
        )
    )
) AS geojson_titik_survei
FROM titik_survei;
