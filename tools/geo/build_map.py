"""Makes assets/geo/map.json from DataMeet boundaries (CC BY, see CREDITS.md).

usage: python -I tools/geo/build_map.py FOLDER [extra site-packages]
FOLDER holds States/Admin2.{shp,dbf} and Districts/Census_2011/2011_Dist.{shp,dbf}
from github.com/datameet/maps, saved with / replaced by _.
Shared borders are simplified together, so neighbours still meet.
"""
import json, math, os, struct, sys
src = sys.argv[1]
sys.path += sys.argv[2:]
import shapely
from shapely.geometry import Polygon, MultiPolygon

UNIT = 1e-6  # Mercator radians per integer step, about 6 m


def dbf(path):
    b = open(path, "rb").read()
    n, head, size = struct.unpack("<IHH", b[4:12])
    fields, o = [], 32
    while b[o] != 13:
        fields.append((b[o:o + 11].split(b"\0")[0].decode(), b[o + 16]))
        o += 32
    rows = []
    for i in range(n):
        q, row = head + i * size + 1, {}
        for name, w in fields:
            row[name] = b[q:q + w].decode("utf8", "replace").strip()
            q += w
        rows.append(row)
    return rows


def shapes(path):
    b, o = open(path, "rb").read(), 100
    while o < len(b):
        size = struct.unpack(">I", b[o + 4:o + 8])[0] * 2
        rec = b[o + 8:o + 8 + size]
        o += 8 + size
        if struct.unpack("<I", rec[:4])[0] == 0:
            yield None
            continue
        parts, points = struct.unpack("<II", rec[36:44])
        starts = list(struct.unpack(f"<{parts}I", rec[44:44 + 4 * parts])) + [points]
        at = 44 + 4 * parts
        xy = struct.unpack(f"<{points * 2}d", rec[at:at + 16 * points])
        rings = [[(xy[2 * i], xy[2 * i + 1]) for i in range(a, z)] for a, z in zip(starts, starts[1:])]
        # Symmetric difference of the rings turns inner rings into holes.
        geo = None
        for r in sorted((Polygon(r).buffer(0) for r in rings if len(r) > 3), key=lambda p: -p.area):
            geo = r if geo is None else (geo.difference(r) if geo.contains(r.representative_point()) else geo.union(r))
        yield geo


def mercator(g):
    return shapely.transform(g, lambda a: __import__("numpy").column_stack([
        [math.radians(x) for x in a[:, 0]],
        [-math.log(math.tan(math.pi / 4 + math.radians(y) / 2)) for y in a[:, 1]]]))


def simplify(geos, tolerance, smallest):
    out = shapely.coverage_simplify(geos, tolerance)
    kept = []
    for g in out:
        parts = sorted(g.geoms, key=lambda p: -p.area) if isinstance(g, MultiPolygon) else [g]
        kept.append([p for i, p in enumerate(parts) if i == 0 or p.area > smallest])
    return kept


def pack(names, parts):
    rows = []
    for name, ps in zip(names, parts):
        rings = []
        for p in ps:
            p = shapely.geometry.polygon.orient(p, 1)
            for ring in [p.exterior, *p.interiors]:
                flat = []
                for x, y in list(ring.coords)[:-1]:
                    q = [round(x / UNIT), round(y / UNIT)]
                    if flat[-2:] != q:
                        flat += q
                if len(flat) >= 6:
                    rings.append(flat)
        c = ps[0].representative_point() if not ps[0].contains(ps[0].centroid) else ps[0].centroid
        rows.append({"n": name, "c": [round(c.x / UNIT), round(c.y / UNIT)], "r": rings})
    return rows


names = {"Andaman & Nicobar": "Andaman and Nicobar", "Jammu & Kashmir": "Jammu and Kashmir",
         "Dadra and Nagar Haveli and Daman and Diu": "Dadra, Nagar Haveli, Daman, Diu"}
rows = dbf(os.path.join(src, "States_Admin2.dbf"))
field = list(rows[0])[0]
geos = list(shapes(os.path.join(src, "States_Admin2.shp")))
states = pack([names.get(r[field], r[field]) for r in rows], simplify([mercator(g) for g in geos], 2.2e-3, 6e-7))
rows = dbf(os.path.join(src, "Districts_Census_2011_2011_Dist.dbf"))
geos = list(shapes(os.path.join(src, "Districts_Census_2011_2011_Dist.shp")))
kerala = [(r["DISTRICT"], mercator(g)) for r, g in zip(rows, geos) if r["ST_NM"] == "Kerala"]
districts = pack([n for n, _ in kerala], simplify([g for _, g in kerala], 1.7e-4, 4e-8))
assert len(states) == 36 and len(districts) == 14
json.dump({"unit": UNIT, "states": states, "districts": districts}, open("assets/geo/map.json", "w"), separators=(",", ":"))
for label, set_ in (("states", states), ("districts", districts)):
    print(label, len(set_), "rings", sum(len(s["r"]) for s in set_), "points", sum(len(r) // 2 for s in set_ for r in s["r"]))
print(os.path.getsize("assets/geo/map.json") // 1024, "KB")
