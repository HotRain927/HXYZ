"""Bake rain shelter and walking surfaces directly from the campus GLB."""
from pathlib import Path
import numpy as np, json, struct
from PIL import Image,ImageDraw
from scipy.spatial.transform import Rotation
from collections import defaultdict
dest=Path(__file__).parent/'Godot'
f=(dest/'Huaxian.glb').open('rb')
f.seek(12)
n=struct.unpack('<I',f.read(4))[0];f.read(4);d=json.loads(f.read(n));f.read(8); data=f.read()
def read(i):
 a=d['accessors'][i]; v=d['bufferViews'][a['bufferView']]
 return np.frombuffer(data,{5123:'<u2',5125:'<u4',5126:'<f4',5121:'u1'}[a['componentType']],a['count']*(3 if a['type']=='VEC3' else 1),v.get('byteOffset',0)+a.get('byteOffset',0))
def groups():
 for node in d['nodes']:
  if 'mesh' not in node or node['name'].startswith(('Plant_','Fitout_','Door_','Plaque_')):continue
  for p in d['meshes'][node['mesh']]['primitives']:
   mat=d['materials'][p['material']]['name']
   if mat.startswith('Foliage'):continue
   vs=read(p['attributes']['POSITION']).reshape(-1,3)
   if 'scale' in node:vs=vs*node['scale']
   if 'rotation' in node:vs=Rotation.from_quat(node['rotation']).apply(vs)
   if 'translation' in node:vs=vs+node['translation']
   tri=vs[read(p['indices']).reshape(-1,3)]
   area=np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0])[:,1]*.5
   mask=area>.012
   if mask.any(): yield node['name'],mat,tri[mask],area[mask]
if __name__=='__main__':
 from scipy.ndimage import gaussian_filter
 names=['stone','asphalt','grass','track','tile','wood','brick','water']
 by_name={m:i for i,group in enumerate(['Granite BridgeGranite Travertine Steps Court HonedStone Slate c6bea3 88847b Roof d6d0c2 cbb79c d4bb95', 'Asphalt 827f7c','Grass TurfDark TurfLight','Track Courts cb7863 c86959 29bdb4 e05174','GalleryFloor Tiles 868d94 85898c','Timber Maple','Terracotta c08c75 HallBrick DarkBrick b88371','Pond']) for m in group.split()}
 size=(4096,2048)
 surface=Image.new('L',size)
 roof=Image.new('L',size)
 upper=Image.new('L',size,4*30)
 s,r,u=map(ImageDraw.Draw,(surface,roof,upper))
 buckets=defaultdict(list)
 for name,m,t,a in groups():
  if m=='719457':continue
  for tri in t:
   y=float(tri[:,1].mean())
   top=round(max(tri[:,1])*4)
   if y<-.1 or (top<2 and m not in by_name):continue
   pixels=((tri[:,[0,2]]+[560,464])*4).astype(int).flatten().tolist()
   buckets[round(y*1000)].append((pixels,top,by_name.get(m,-1)))
 for y in sorted(buckets):
  for pixels,top,idx in buckets[y]:
   if top>=2:r.polygon(pixels,fill=min(255,top))
   if idx>=0:
    if y<=450:s.polygon(pixels,fill=idx*30)
    elif y<5400 and idx in [0,4,5,6]:u.polygon(pixels,fill=idx*30)
 Image.merge('RGB',(roof,surface,upper)).save(dest/'ground_lookup.png')
 for x,z in [(-5,20),(4,-66),(-85,-57),(-77,-50),(-106,-236),(-319,-199),(314,-90),(-209,-70)]:
  k=((x+560)*4,(z+464)*4)
  print(x,z,names[surface.getpixel(k)//30],roof.getpixel(k)/4)
 # Seamless independent bands for soil variation, pool boundaries and cloud density.
 rng=np.random.default_rng(220)
 def band(width):
  v=gaussian_filter(rng.normal(size=(1024,1024)),width,mode='wrap')
  return (v-v.mean())/v.std()
 layers=[sum(band(w)*a for w,a in zip([54,22,9,4,1.6,.5],[1,.63,.4,.22,.13,.08])),band(6),band(.65)]
 Image.fromarray(np.clip(np.stack(layers,-1)*41+128,0,255).astype('uint8')).save(dest/'weather_noise.png')
