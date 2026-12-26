"""Recover missing upright wall panels from the exported campus, in Godot metres."""
import json
from collections import Counter,defaultdict
import numpy as np
from scipy.spatial.transform import Rotation
from ground_map import read,d,dest

def panels():
    # Only accept two real triangles which fill the same vertical rectangle.
    # Animated doors, room contents and garden meshes have separate physics.
    skip={'Gym','GymSeats','GymTruss','GymCourt','GymStage','GymSkin','ExitGlass','Door','Fitout','Plant','Plaque','GrassBlades','LotusMarginals','LotusWater','EastGrove','SchoolSeal','Ceremony','InscribedStone','Gneiss','GardenSculpture','StoneBook'}
    for node in d['nodes']:
        tag=node['name'].split('_')[0]
        if 'mesh' not in node or tag in skip:continue
        for p in d['meshes'][node['mesh']]['primitives']:
            mat=d['materials'][p['material']]['name']
            if mat.startswith('Foliage'):continue
            v=read(p['attributes']['POSITION']).reshape(-1,3)
            if 'scale' in node:v=v*node['scale']
            if 'rotation' in node:v=Rotation.from_quat(node['rotation']).apply(v)
            if 'translation' in node:v=v+node['translation']
            t=v[read(p['indices']).reshape(-1,3)]
            lo=t.min(axis=1)
            hi=t.max(axis=1)
            dx,h,dz=(hi-lo).T
            ok=(np.minimum(dx,dz)<.001)&(np.maximum(dx,dz)>.30)&(h>.44)&(hi[:,1]>.55)
            if not ok.any():continue
            faces=defaultdict(set)
            for tri,a,b in zip(t[ok],lo[ok],hi[ok]):
                axis=0 if b[0]-a[0]>.3 else 2
                bits=0
                for vertex in tri:
                    if any(min(abs(vertex[j]-a[j]),abs(vertex[j]-b[j]))>.001 for j in (axis,1)):break
                    bits |= 1 << (int(vertex[axis]>a[axis]+.01)+2*int(vertex[1]>a[1]+.01))
                else:
                    if bits in (7,11,13,14):
                        faces[tuple(np.round(np.r_[a,b],4))].add(bits)
            for key,parts in faces.items():
                if {7,14}<=parts or {11,13}<=parts:
                    yield tag,mat,key


def missing(items):
    grid=defaultdict(list)
    for x,y,z,w,h,dz,angle,pitch in json.loads((dest/'solids.json').read_text()):
        if pitch or h<.3 or abs(np.sin(2*angle))>.001:continue
        if abs(np.sin(angle))>.5:w,dz=dz,w
        for i in range(int((x-w/2-.35)//6),int((x+w/2+.35)//6)+1):
            for j in range(int((z-dz/2-.35)//6),int((z+dz/2+.35)//6)+1):
                grid[i,j].append((x,y,z,w/2+.24,h/2+.075,dz/2+.24))
    def covered(x,y,z):
        return any(abs(y-v)<h and abs(x-u)<w and abs(z-t)<dz
                   for u,v,t,w,h,dz in grid[int(x//6),int(z//6)])
    for tag,mat,key in items:
        x,y,z,X,Y,Z=key
        w,h,dz=X-x,Y-y,Z-z
        # Check the middle and both ends of large panels at multiple heights.
        if all(covered(x+w*i,y+h*j,z+dz*i)
               for j in ((.5,.12,.88) if h>2.5 else (.5,))
               for i in ((.5,.10,.90) if max(w,dz)>1.5 else (.5,))):
            continue
        yield tag,mat,key

# Keep architectural surfaces only. Treads use sloped colliders, and plantings,
# movable doors, fittings and decorative screens do not define a wall.
BUILDINGS=set("""A B C D Dining DiningAtrium EastShelters Forum ForumRear ForumFront
ForumAnnex Gate Grandstand Gym Hall HallServices NorthPassage NorthWestSingle
Residence ResidenceEastGarden ResidenceGallery ResidenceSouth Room WC WestRefectory""".split())
MASONRY={'DarkBrick','Granite','Slate','Plaster','AtriumStone','Gate_Limestone'}
def build():
    planes=defaultdict(set)
    for tag,mat,key in missing(panels()):
        if tag not in BUILDINGS or mat in {'Steps','456b38','9d6852','dfd7c7','bf432d'}:continue
        x,y,z,X,Y,Z=(round(float(v),4) for v in key)
        # The dining sill projects beyond the already solid shared base.
        if tag=='DiningAtrium' and mat=='Slate' and Y<1:continue
        # The annex's concrete stair risers share the wall finish. The incline
        # from 05_ZCourts.py already supports the whole flight.
        if tag=='ForumAnnex' and mat=='Granite' and z<-266.5 and Y<=2.8:continue
        if tag=='Room' and mat!='Granite':continue
        if tag=='WC' and mat!='859b9a':continue
        if Y-y<1.55 and not (max(X-x,Z-z)>=1 and (mat in MASONRY or mat=='ebece9')):continue
        if X-x>.3:
            planes[tag,mat,0,x,X,y,Y].add(z)
        else:
            planes[tag,mat,2,z,Z,y,Y].add(x)
    boxes=set()
    for (_,_,axis,a,b,y,Y),offsets in planes.items():
        sides=sorted(offsets)
        while sides:
            # Only join faces closer than the player diameter. Never span a doorway.
            p=q=sides.pop()
            if sides and p-sides[-1]<=.36:q=sides.pop()
            u,v=(a+b)/2,(p+q)/2
            w,depth=b-a,max(.04,p-q)
            if axis==2:u,v,w,depth=v,u,depth,w
            boxes.add(tuple(round(n,4) for n in (u,(y+Y)/2,v,w,Y-y,depth,0,0)))
    # Upper lobby windows have mullions and sills but no full pane in the GLB.
    # Corresponds to the outer, non-bridge bays in Campus/03_School.py.
    for side in [-1,1]:
        for cy,edge in [(52,-1),(105,1),(156,-1)]:
            for floor in (1,2,3):
                if floor==1 and cy in (105,156):continue
                boxes.add((side*69,floor*4+2.48,-cy-edge*7.869,4.12,2.86,.16,0,0))
    return sorted(boxes)

if __name__=='__main__':
    boxes=build()
    (dest/'wall_panels.json').write_text(json.dumps(boxes,separators=(',',':')),encoding='utf8')
    print('Supplementary wall boxes:',len(boxes))
