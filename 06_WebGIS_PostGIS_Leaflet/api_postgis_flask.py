"""REST API PostGIS -> GeoJSON untuk WebGIS Kecamatan Dau"""
from flask import Flask, jsonify
import psycopg2

app = Flask(__name__)
DB_CONF = dict(dbname="sig_dau", user="postgres", password="postgres", host="localhost", port=5432)

@app.route("/api/titik-survei")
def get_titik():
    with psycopg2.connect(**DB_CONF) as conn, conn.cursor() as cur:
        cur.execute("""
            SELECT jsonb_build_object('type','FeatureCollection','features',jsonb_agg(
              jsonb_build_object('type','Feature','geometry',ST_AsGeoJSON(ST_Transform(geom,4326))::jsonb,
              'properties',jsonb_build_object('kode',kode_titik,'desa',nama_desa,'kelas',kelas_ahp,'skor',skor_wp_ahp))
            )) FROM titik_survei;
        """)
        return jsonify(cur.fetchone()[0])

@app.route("/api/admin-dau")
def get_admin():
    with psycopg2.connect(**DB_CONF) as conn, conn.cursor() as cur:
        cur.execute("""
            SELECT jsonb_build_object('type','FeatureCollection','features',jsonb_agg(
              jsonb_build_object('type','Feature','geometry',ST_AsGeoJSON(ST_Transform(geom,4326))::jsonb,
              'properties',jsonb_build_object('desa',nama_desa,'lisa',lisa_queen,'pca',klaster_pca))
            )) FROM admin_dau;
        """)
        return jsonify(cur.fetchone()[0])

if __name__ == "__main__":
    app.run(debug=True, port=5000)
