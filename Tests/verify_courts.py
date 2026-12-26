"""Check the game export, independently of the Blender generator."""
from collections import Counter
from pathlib import Path
import json

solids = json.loads((Path(__file__).resolve().parents[1] / 'Godot' / 'solids.json').read_text('utf-8'))
posts = Counter((x, -y) for x, z, y, w, h, d, *_ in solids if (w,h,d) == (.25,3.2,.25))
expected = Counter()
for name, cols, rows in [
    ('West', [-187,-205.4,-223.8,-242.2], [74,109,152,187,222]),
    ('East', [190,210,230,250], [35,70,105])
]:
    expected.update((x, y+dy) for x in cols for y in rows for dy in (-14.5,14.5))
    print(name, len(cols)*len(rows), 'full courts')
if posts != expected:
    raise SystemExit(f'Missing posts {expected-posts}, extra posts {posts-expected}')
gyms = [row[:3] for row in solids if row[3:6] == [65.5,.116,49.56]]
if gyms != [[-306.25,.024,-36.3]]:
    raise SystemExit(f'Unexpected gym footprints {gyms}')
print('PASS 64 posts, 32 pairs, one southwest gym')

