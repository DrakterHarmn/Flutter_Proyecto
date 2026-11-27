"""Genera assets/data/osm_snapshot.json con locales de alquiler/venta de
autos y motos de OpenStreetMap para Lima y Cusco.

Por qué existe: los servidores públicos de Overpass suelen estar saturados
(502 "at capacity") o tardan 10-30 s, y la app no puede depender de eso.
La app usa esta copia dentro de las zonas cubiertas y consulta en vivo fuera.

Uso (desde la raíz del proyecto):
    python tool/build_osm_snapshot.py

Datos © colaboradores de OpenStreetMap, licencia ODbL
(https://www.openstreetmap.org/copyright). Mantén la atribución en la app.
"""
import datetime
import json
import math
import pathlib
import time
import urllib.parse
import urllib.request

AREAS = [
    {'name': 'Lima', 'lat': -12.08, 'lng': -77.02, 'radius': 30000},
    {'name': 'Cusco', 'lat': -13.52, 'lng': -71.97, 'radius': 15000},
]
# Mismas etiquetas que lib/services/osm_company_search.dart.
TAGS = {
    'car': [
        '["amenity"="car_rental"]',
        '["shop"="car"]',
        '["rental"~"(^|;)car(;|$)",i]',
        '["car:rental"]["car:rental"!="no"]',
    ],
    'motorcycle': [
        '["amenity"="motorcycle_rental"]',
        '["shop"="motorcycle"]',
        '["rental"~"(^|;)(motorcycle|moped)(;|$)",i]',
        '["motorcycle:rental"]["motorcycle:rental"!="no"]',
    ],
}
KEEP = {
    'name', 'operator', 'brand', 'amenity', 'shop', 'rental', 'car:rental',
    'motorcycle:rental', 'addr:full', 'addr:street', 'addr:housenumber',
    'addr:suburb', 'addr:city', 'phone', 'contact:phone', 'website',
}
ENDPOINTS = [
    'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
    'https://overpass-api.de/api/interpreter',
]


def bbox(area):
    d_lat = area['radius'] / 111195.0
    d_lng = area['radius'] / (111195.0 * math.cos(math.radians(area['lat'])))
    return (f"({area['lat'] - d_lat},{area['lng'] - d_lng},"
            f"{area['lat'] + d_lat},{area['lng'] + d_lng})")


def fetch(query):
    body = urllib.parse.urlencode({'data': query}).encode()
    for attempt in range(3):
        for url in ENDPOINTS:
            req = urllib.request.Request(url, data=body, headers={
                'User-Agent': 'RentaAutosDemo/1.0 (snapshot)',
                'Accept': 'application/json',
            })
            try:
                with urllib.request.urlopen(req, timeout=90) as r:
                    data = json.loads(r.read())
                if data.get('remark'):
                    raise RuntimeError(data['remark'])
                return data['elements']
            except Exception as e:  # noqa: BLE001
                print(f'  {url.split("/")[2]}: {e}')
        time.sleep(10 * (attempt + 1))
    raise SystemExit('No se pudo descargar la copia; vuelve a intentarlo más tarde.')


def main():
    out = {
        'generatedOn': datetime.date.today().isoformat(),
        'attribution': '© colaboradores de OpenStreetMap (ODbL)',
        'areas': AREAS,
        'car': [],
        'motorcycle': [],
    }
    for kind, tags in TAGS.items():
        seen = set()
        for area in AREAS:
            box = bbox(area)
            query = ('[out:json][timeout:60];('
                     + ''.join(f'nwr{box}{t};' for t in tags)
                     + ');out center tags;')
            print(f'{kind} · {area["name"]}…', flush=True)
            for e in fetch(query):
                key = f"{e['type']}/{e['id']}"
                point = e.get('center', e)
                tags_kept = {k: v for k, v in e.get('tags', {}).items() if k in KEEP}
                if key in seen or 'lat' not in point:
                    continue
                if not any(tags_kept.get(k) for k in ('name', 'operator', 'brand')):
                    continue
                seen.add(key)
                out[kind].append({
                    'type': e['type'], 'id': e['id'],
                    'lat': round(point['lat'], 6), 'lon': round(point['lon'], 6),
                    'tags': tags_kept,
                })
        print(f'  {kind}: {len(out[kind])} locales')
    path = pathlib.Path(__file__).resolve().parents[1] / 'assets/data/osm_snapshot.json'
    path.write_text(json.dumps(out, ensure_ascii=False, separators=(',', ':')) + '\n',
                    encoding='utf8')
    print(f'Guardado {path} ({path.stat().st_size // 1024} KB)')


if __name__ == '__main__':
    main()
