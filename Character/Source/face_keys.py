from pathlib import Path
import numpy as np,json,struct
file=Path(__file__).resolve().parents[2]/'Godot/Sunbean.glb'
blob=file.read_bytes()
l=int.from_bytes(blob[12:16],'little')
doc=json.loads(blob[20:20+l])
buf=blob[28+l:]
p=doc['meshes'][0]['primitives'][0]
def array(i):
 a=doc['accessors'][i];v=doc['bufferViews'][a['bufferView']]
 return np.frombuffer(buf,{5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']],a['count']*{'SCALAR':1,'VEC3':3}[a['type']],v.get('byteOffset',0)+a.get('byteOffset',0)).reshape((a['count'],-1))
pos=array(p['attributes']['POSITION'])
tri=array(p['indices']).reshape((-1,3))
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
_,nodes=np.unique(pos,axis=0,return_inverse=True)
verts=nodes.flatten()[tri]
i,j=verts.ravel(),np.roll(verts,1,axis=1).ravel()
n,idn=connected_components(coo_matrix((np.ones(len(i)),(i,j)),shape=(len(_),len(_))),directed=False)
groups=idn[nodes.flatten()]

# Attach shape keys to the original, skinned GLB without regenerating its UV atlas.
# Re-running on our own export replaces the previous data.
mesh=doc['meshes'][0]
names=['Blink','Grin']
if 'targets' in p:
 assert mesh['extras']['targetNames']==names
 ix=p['targets'][0]['POSITION']
 vi=doc['accessors'][ix]['bufferView']
 buf=buf[:doc['bufferViews'][vi]['byteOffset']]
 del doc['accessors'][ix:]
 del doc['bufferViews'][vi:]
assert n==4
from scipy.interpolate import LinearNDInterpolator
head=pos[(groups==0)&(pos[:,1]>1.34)&(pos[:,2]>.04)]
depth=LinearNDInterpolator(head[:,:2],head[:,2])
blink=np.zeros_like(pos)
smile=np.zeros_like(pos)
for part in range(1,n):
 mask=groups==part
 x,y,z=pos[mask].T
 if len(x)==1122:
  # Both lids meet below the iris centre. Keep a thin, curved dark lash.
  u=(np.abs(x)-.0935)/.036
  h=1.478+.008*(1-u*u)+.078*(y-1.485)
  blink[mask,1]=h-y
  blink[mask,2]=depth(x,h)-z+.0018+.19*(z-depth(x,y))
 else:
  assert len(x)==457
  u=x/.076
  h=y+.018*u*u-.002
  xx=x*1.086
  smile[mask,0]=xx-x
  smile[mask,1]=h-y
  smile[mask,2]=depth(xx,h)-depth(x,y)+.0004
p['targets']=[]
mesh['weights']=[0.,0.]
mesh.setdefault('extras',{})['targetNames']=names
for delta in (blink,smile):
 assert np.isfinite(delta).all() and .01<np.abs(delta).max()<.09
 data=delta.astype('<f4').tobytes()
 p['targets'].append({'POSITION':len(doc['accessors'])})
 doc['accessors'].append(dict(bufferView=len(doc['bufferViews']),componentType=5126,count=len(pos),type='VEC3',min=delta.min(0).tolist(),max=delta.max(0).tolist()))
 doc['bufferViews'].append(dict(buffer=0,byteLength=len(data),byteOffset=len(buf),target=34962))
 buf+=data
doc['buffers'][0]['byteLength']=len(buf)
s=json.dumps(doc,separators=(',',':')).encode()
s+=b' '*(-len(s)%4)
out=struct.pack('<4sIII4s',b'glTF',2,28+len(s)+len(buf),len(s),b'JSON')+s+struct.pack('<I4s',len(buf),b'BIN\0')+buf
file.write_bytes(out)
print('Skin',len(pos),'vertices',names,len(out))
