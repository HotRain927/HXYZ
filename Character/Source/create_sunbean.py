"""Sunbean / character builder. Run in Blender with --background --factory-startup --python.
Coordinates are measured on the supplied 832 x 624 sheet, prior to conversion to metres.
"""
import bpy, bmesh, os, math, sys, time
import numpy as np
from pathlib import Path
from mathutils import Vector
from math import pi,cos,sin,sqrt,exp,radians
BASE=Path(__file__).resolve().parent.parent
OUT=BASE/'Game'
PRE=BASE/'Preview'
SRC=BASE/'Source'
OUT.mkdir(exist_ok=True)
PRE.mkdir(exist_ok=True)
os.chdir(BASE)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.unit_settings.length_unit='METERS'
character=bpy.data.collections.new('Sunbean')
scene.collection.children.link(character)
studio=bpy.data.collections.new('Portrait studio')
scene.collection.children.link(studio)
S=1.6/470
def xyz(x,d,v):
    return (x*S,-d*S,(565-v)*S)
V=[]; F=[]; seams=set(); tags=[]; fids=[]
def add(p,tag):
    V.append(p); tags.append(tag)
    return len(V)-1
def f(*a):
    F.append(a); fids.append(part)
def seam(a,b):
    seams.add(tuple(sorted((a,b))))
def border(r):
    for u,w in zip(r,r[1:]+r[:1]): seam(u,w)
def bridge(a,b,cut=None):
    n=len(a)
    assert len(b)==n
    for i in range(n): f(a[i-1],a[i],b[i],b[i-1])
    if cut!=None: seam(a[cut],b[cut])
def pole(r,pt,tag):
    c=add(pt,tag)
    for i in range(len(r)): f(r[i-1],r[i],c)
def oval(n,x,d,v,rx,rd,tag,side=1,tilt=0):
    return [add((side*(x+rx*cos(t)),d+rd*sin(t),v+tilt*cos(t)),tag)
            for t in (2*pi*j/n for j in range(n))]
def soft(t):
    t=min(1.,max(0.,t))
    return t*t*(3-2*t)
# Body rings define the front outline and independent back / chin / gut arcs.
profile=[
(95.4,9,-1,17),(96.9,18,-10,26),(100.4,26.5,-18.5,34),(107,35.4,-28,41.5),
(114,40.5,-34.8,45.2),(120,43.5,-39.8,47.4),(126,45.4,-43,48.7),
(132,46.4,-46.7,51.3),(138,47.8,-50,54.5),(144,48.6,-53,56.7),
(149,49.6,-55.8,58.2),(153,50.3,-57.6,58.4),(157,51.1,-59.2,57.3),
(164,53,-62,54.8),(172,56.5,-65,50.2),(183,62,-69.5,44.3),
(195,70.6,-74.4,43.4),(206,81.3,-77.9,44.8),
(216,84,-80.7,47),(226,85.5,-82.6,51.4),(236,86,-84.6,56.9),
(247,85.2,-86.2,62.8),(260,84.3,-87.7,70.2),(271,86,-88.8,76.3),
(281,91.7,-89.8,81.1),(294,96.7,-90.6,86.6),(307,100.35,-91,90.6),
(320,102.6,-91.3,93.2),(333,102.8,-90.8,93.7),(345,102.5,-90,92.4),
(357,101,-88,89.7),(369,98,-85,86.3),(381,94,-81,81.2),
(390,90,-77.3,76.7),(400,84.3,-70.4,69.5),(408,81.5,-63.2,61.8),
(416,80,-54,52.5)]
def face_d(x,v):
    radii,back,front=[np.interp(v,[p[0] for p in profile],[p[k] for p in profile]) for k in range(1,4)]
    return (front+back)/2+(front-back)/2*sqrt(max(0,1-(x/radii)**2))
def sculpt(x,d,v):
    if d<5 or v>185:return d
    # Slightly fuller muzzle with a curved indentation along the mouth.
    d+=1.15*exp(-((v-152)/13)**2-(x/22)**2)
    d-=.95*exp(-((v-154.2+.006*x*x)/2.4)**2-(x/22)**6)
    R=sqrt(((abs(x)-27.6)/11)**2+((v-128.8)/12.9)**2)
    d+=1.65*exp(-((R-1)/.36)**2)-1.0*exp(-(R/.84)**2)
    return d
part=0
N=48
torso={}
for v,rx,bk,fr in profile:
    ring=[]
    for j in range(N):
        a=j*2*pi/N
        x=rx*sin(a); d=(fr+bk)*.5+(fr-bk)*.5*cos(a)
        if v>=400:
            # Preserve hip width where the lower body separates into legs.
            x*=1+.023*soft((v-398)/18)*cos(a)**2
        ring.append(add((x,sculpt(x,d,v),v),'body'))
    if torso:
        last=torso[prev]
        for j in range(N):
            if prev>=206 and v<=271 and (8<=j<16 or 32<=j<40): continue
            k=(j+1)%N
            f(last[j],last[k],ring[k],ring[j])
        seam(last[24],ring[24])
    else:
        pole(ring,(0,8,94.9),'body')
    torso[v]=ring; prev=v
# Common perineal arch shared by the two thigh loops.
arch=[torso[416][24]]
for d,v in [(-44,421.7),(-31,428.6),(-16,433.1),(0,434.8),(16,433.1),(31,428.5),(43.8,422)]:
    arch.append(add((0,d,v),'body'))
arch.append(torso[416][0])
def split_ring(loop,k,l,q,tag,curve=0):
    a,b=loop[k],loop[l]
    wall=[a]
    for i in range(1,q):
        t=i/q
        x,d,v=[(1-t)*V[a][j]+t*V[b][j] for j in range(3)]
        wall.append(add((x,d,v+curve*sin(pi*t)),tag))
    wall.append(b)
    return loop[k:l+1]+wall[-2:0:-1], loop[l:]+loop[:k+1]+wall[1:-1]
# Transition to an elliptical ring by arc index. Used at each individual digit.
def match(loop, make):
    # Find the phase of a section around its local axis.
    pts=[make(i*2*pi/len(loop)) for i in range(len(loop))]
    def cost(k):
        return sum(sum((V[j][h]-pts[(i+k)%len(loop)][h])**2 for h in range(3)) for i,j in enumerate(loop))
    k=min(range(len(loop)),key=cost)
    return loop[-k:]+loop[:-k] if k else loop
for sign,L in [(1,'L'),(-1,'R')]:
    tag='arm'+L
    # Socket from upper trapezius, over deltoid and into the underarm.
    def idx(v,j): return torso[v][(sign*j)%48]
    line=[216,226,236,247,260]
    rim=([idx(206,j) for j in range(12,7,-1)]+[idx(v,8) for v in line]+
         [idx(271,j) for j in range(8,17)]+[idx(v,16) for v in line[::-1]]+
         [idx(206,j) for j in range(16,12,-1)])
    border(rim)
    # Outer x, inner x, depth, half-depth, upper and lower heights.
    old=rim
    for n,(out,inside,d,rd,vo,vi) in enumerate([
        (99.4,85.4,-13,39,222,272.8),(113.5,87.2,-12.8,36,239,277),
        (123.6,91.9,-11.6,33.6,257,285),(132.5,96.1,-9.2,30,277,295),
        (137.5,100.4,-5.2,27.8,295,307),(141.2,102.55,.6,26.4,312,320),
        (141.4,102.65,5.9,24,328,332),(140.4,102.6,12.9,21,345,343),
        (137.9,106.1,20.2,18.1,359,356),(134.1,109.2,26.6,14.7,372,369),
        (132.1,108.5,30.1,12.5,381,380),(130.7,105.8,32.6,11.8,387,386)]):
        ring=[]
        for j in range(28):
            t=2*pi*j/28; c=cos(t); s=sin(t)
            x=(out+inside)*.5+c*(out-inside)*.5
            # Leave room at the arm-to-ribcage fold for skeletal deformation.
            depthshift=([1,3,4,3,1,0,0,0,0,0,0,0][n]*max(0,-c)**2)
            x+=[1.97,2.1,1.63,1.05,.32,0,0,0,0,0,0,0][n]*max(0,-c)**2
            depth=d+rd*s-depthshift
            v=(vo+vi)*.5+c*(vo-vi)*.5
            if n<=2:
                # Round the corners of the socket and keep the clavicle tangent.
                w=[.59,.16,.03][n]*s*s
                u=V[rim[j]]
                x=x*(1-w)+w*abs(u[0])
                depth=depth*(1-w)+w*u[1]
                v=v*(1-w)+w*u[2]
            ring.append(add((sign*x,depth,v),tag))
        bridge(old,ring,14);old=ring
    # Inner thumb, paired, slightly cupped fingers. Each fork shares true edges.
    thumb,hand=split_ring(old,10,18,6,tag,4.1)
    def finger(loop,parameters,name):
        border(loop)
        for ii,(x,d,v,rx,rd,tilt) in enumerate(parameters):
            if not ii:
                loop=match(loop,lambda t:(sign*(x+rx*cos(t)),d+rd*sin(t),v+tilt*cos(t)))
            rr=oval(len(loop),x,d,v,rx,rd,name,sign,tilt)
            bridge(loop,rr,len(loop)*3//4);loop=rr
        pole(loop,(sign*(x-.7),d,v+1),name)
    finger(thumb,[(106.1,34.5,391,3.7,7.5,1.6),(103.0,35.9,395,3.8,6.3,1.5),
                   (101.6,36.4,398.5,3.3,5,1.1),(102.4,36,401.0,2.4,3.3,.1)],'thumb'+L)
    # Hand loop starts on the rear side after the thumb split. Rephase before the next fork.
    hand=match(hand,lambda a:(sign*(120.7+9.5*cos(a)),33+11.2*sin(a),393+cos(a)*.9))
    for x,d,v,rx,rd in [(120.6,33.6,392,10,11.3),(119.1,34.3,398,10.5,10.8)]:
        r=oval(len(hand),x,d,v,rx,rd,tag,sign,1.9)
        bridge(hand,r,13);hand=r
    inn,out=split_ring(hand,7,19,6,tag,3.)
    finger(inn,[(112.25,35.8,401.5,4.9,9.5,2),(109.1,35.7,405,4.8,8.3,2.3),
                (107.8,35,407.6,3.85,6.6,1.75),(107.6,34.7,409.3,2,4.1,.7)],'digits'+L)
    finger(out,[(123,33.1,405.2,5.0,9.1,2.4),(119.9,32.5,409.3,5.15,8.8,2.3),
                (116.9,31.8,411.3,4.1,6,1.6),(114.4,32,412.2,2.1,3.7,1.)],'digits'+L)
    tag='leg'+L
    hem=[idx(416,j) for j in range(24,-1,-1)]+arch[-2:0:-1]
    hem=hem[12:]+hem[:12]
    border(hem)
    old=hem
    for n,(x,d,v,rx,rd,tilt) in enumerate([
        (46.5,1.1,427.5,33.5,33,-6.8),(49.4,.5,436.6,30.8,31.7,-6.8),
        (53.5,-.1,445,26.9,30.2,-1.8),(55,-2.4,458,25.1,27.2,-1.1),
        (55.6,-4.4,471,23.8,24.9,0),(57.5,-7.1,481,21.1,22.6,0),
        (58.8,-9.7,490,19.2,19.9,0),(60.7,-12.3,500,16.2,16.9,0),
        (62.9,-14.5,511,13,13.4,0),(64.9,-15.5,521,9.6,10,0),
        (65.8,-16.3,528,7.8,8.7,0),(66.4,-16.1,534,7.3,9,0)]):
        ring=[]
        for j in range(32):
            a=j*pi/16; c=cos(a);s=sin(a)
            pos=(sign*(x+rx*c),d+rd*s,v+tilt*c)
            if n<2:
                q=V[hem[j]]
                fac=(.26 if n==0 else .03)*(1-max(c,0)**2)
                pos=(pos[0]*(1-fac)+q[0]*fac,pos[1]*(1-fac)+q[1]*fac,
                     max(pos[2],q[2]+(1.1 if n==0 else 3.5)))
            if n<2 and j in range(12,21):
                jitter=soft((abs(j-16)-1)/3)
                ix=(15.8 if n==0 else 21.9)+(1+c)*(20 if n==0 else 27)
                dep=pos[1]
                iv=(434.05 if n==0 else 435.8)-(dep/16)**2*(2.4 if n==0 else 1.4)
                pos=(sign*ix*(1-jitter)+pos[0]*jitter,dep,iv*(1-jitter)+pos[2]*jitter)
            ring.append(add(pos,tag))
        bridge(old,ring,16);old=ring
    # Instep flows into a flattened heel; tips fork into two splayed toes.
    tag='foot'+L
    feet=[(66.8,-14.8,539,9.9,11.1,1.6),(67.4,-11.6,543,15.5,15.1,3.5),
          (69,-7,547,20.1,21,5.8),(70.7,-3.8,550.6,23.3,25.1,7.4),
          (71.5,-2.1,554.6,24,27.9,8.2),(71.7,-1.6,561.6,23.8,28.8,7),
          (72,-.6,564.8,21.6,26.5,5.7)]
    footrings=[old]
    for i,(x,d,v,rx,rd,shift) in enumerate(feet):
        ring=[]
        for j in range(32):
            a=j*pi/16; c=cos(a);s=sin(a)
            xx=x+rx*c+shift*s
            vv=v+(1.6 if i<2 else (2.5 if i<5 else .15))*s
            ring.append(add((sign*xx,d+rd*s,vv),tag))
        for j in range(32):
            if i in (2,3,4,5) and 1<=j<15: continue
            f(old[j],old[(j+1)%32],ring[(j+1)%32],ring[j])
        seam(old[16],ring[16]);old=ring; footrings.append(old)
    border(old);pole(old,(sign*72,0,565.0),tag)
    # A forward opening across the metatarsal, with a shared interdigital wall.
    opening=([footrings[2][j] for j in range(1,16)]+[footrings[i][15] for i in (3,4,5)]+
             [footrings[6][j] for j in range(15,0,-1)]+[footrings[i][1] for i in (5,4,3)])
    border(opening)
    instep,lateral=split_ring(opening,7,25,4,tag,0)
    for ti,parameters in enumerate([
        [(74.4,36.5,555.9,11.1,8.2),(82.4,45,558.4,11.55,6.9),(89.2,53,559.9,10.3,5.8),
         (93.2,58,560.5,9.7,4.9),(94.6,61,561.3,7.1,3.85),(95.6,62.5,561.7,3.6,2.8)],
        [(102.4,28.5,555.6,9.95,7.2),(107.6,37,557,10.05,6.3),(112.5,46.5,558.4,9.35,5.5),
         (114.8,54,559.8,8.25,4.8),(115.7,59.6,560.65,6.4,3.7),(116,62.3,561.2,3.2,2.9)]]):
        loop=[instep,lateral][ti];border(loop)
        for i,(x,d,v,r,h) in enumerate(parameters):
            def toe(t):
                c=cos(t);s=sin(t)
                xx=x+r*c
                dd=d-r*c*(.426 if i<3 else [.31,.26,.14][i-3])
                vv=min(565.05,v-h*s*(1 if s>0 else 1.55))
                return (sign*xx,dd,vv)
            if not i:loop=match(loop,toe)
            ring=[add(toe(j*2*pi/len(loop)),tag) for j in range(len(loop))]
            bridge(loop,ring,len(loop)*3//4);loop=ring
        pole(loop,(sign*x,d+1.3,v),tag)
# Eye caps follow the curved face. The green iris and off-centre pupil share a surface.
for sign,L in [(1,'L'),(-1,'R')]:
    prev=None
    for r,bump in [(1.025,-2.2),(1.0,1.1),(.92,3.6),(.78,5.4),(.605,6.65),
                   (.574,6.9),(.544,7.2),(.41,7.75),(.23,8.2)]:
        ring=[]
        for j in range(28):
            t=j*pi/14
            x=sign*(27.45+10.4*r*cos(t)+1.1*r*sin(t)+.52*(1-r**2))
            v=128.45+12.7*r*sin(t)+1.6*(1-r*r)
            d=face_d(x,v)+bump*.68 + .29*(abs(x)-27.45)+.55+.145*(128-v)
            ring.append(add((x,d,v),'eyes'))
        if prev:
            part=1 if r>.55 else 2
            bridge(prev,ring)
        else:
            part=1
            border(ring)
            pole(ring,(sign*28,face_d(28,128)-16,128),'eyes')
        prev=ring
    pole(prev,(sign*28,face_d(28,130)+6.2,130),'eyes')
# Slight dip at the centre of the slender smile.
part=3
prev=None
for x in [-22,-20,-18,-14,-9,-4,0,4,9,14,18,20,22]:
    v=154.23-2.64*(x/22)**2
    d=face_d(x,v)+.14
    h=1.09*max(.055,(1-(x/22)**2)**.82)
    ring=[add((x,d+.94*cos(t)*min(1,h+.25),v+h*sin(t)),'face') for t in (j*pi/4 for j in range(8))]
    if prev:bridge(prev,ring,4)
    else:pole(ring,(x-.3,d,v),'face')
    prev=ring
pole(prev,(x+.3,d,v),'face')
mesh=bpy.data.meshes.new('Sunbean_Skin')
mesh.from_pydata([xyz(*p) for p in V],[],F)
mesh.update()
model=bpy.data.objects.new('Sunbean_Skin',mesh)
character.objects.link(model)
bpy.context.view_layer.objects.active=model
model.select_set(True)
def simplemat(name,color,rough):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value=(*color,1)
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['IOR'].default_value=1.4
    m.diffuse_color=(*color,1.)
    return m
for name,col,rough in [('Sunbean_Gold',(.98,.665,.016),.8),('Iris',(.11,.42,.051),.51),
                       ('Pupil',(.003,.005,.002),.49),('Smile',(.089,.025,.006),.84)]:
    mesh.materials.append(simplemat(name,col,rough))
for face,i in zip(mesh.polygons,fids):
    face.material_index=i
    face.use_smooth=True
for edge in mesh.edges:
    edge.use_seam=tuple(sorted(edge.vertices)) in seams
# Deformation hierarchy in Blender space. Anatomical left is +X.
skeleton=bpy.data.armatures.new('SunbeanSkeleton')
rig=bpy.data.objects.new('Sunbean',skeleton)
character.objects.link(rig)
rig.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
def bone(name,a,b,parent=None):
    ob=skeleton.edit_bones.new(name)
    ob.head=xyz(*a); ob.tail=xyz(*b)
    if parent:ob.parent=skeleton.edit_bones[parent]
bone('Root',(0,0,565),(0,0,520))
bone('Hips',(0,0,404),(0,0,361),'Root')
bone('Spine',(0,0,361),(0,-3,294),'Hips')
bone('Chest',(0,-3,294),(0,-13,215),'Spine')
bone('Neck',(0,-13,215),(0,-6,171),'Chest')
bone('Head',(0,-6,171),(0,4,102),'Neck')
for s,L in [(1,'L'),(-1,'R')]:
    def bn(a,p,q,b):
        bone(a+'.'+L,(p[0]*s,*p[1:]),(q[0]*s,*q[1:]),b if b in ('Chest','Hips') else b+'.'+L)
    bn('Clavicle',(18,-13,218),(85,-13,238),'Chest')
    bn('UpperArm',(85,-13,238),(119,-3,311),'Clavicle')
    bn('Forearm',(119,-3,311),(121,28,378),'UpperArm')
    bn('Hand',(121,28,378),(118,34,396),'Forearm')
    bn('Thumb',(109,33,387),(103,36,401),'Hand')
    bn('Fingers',(118,34,396),(112,34,411),'Hand')
    bn('Thigh',(49,0,406),(57,-6,478),'Hips')
    bn('Shin',(57,-6,478),(66,-16,534),'Thigh')
    bn('Foot',(66,-16,534),(79,17,556),'Shin')
    bn('Toes',(79,17,556),(104,61,560),'Foot')
bpy.ops.object.mode_set(mode='OBJECT')
rig.select_set(False);bpy.context.view_layer.objects.active=model
rig.data.display_type='STICK'
groups={b.name:model.vertex_groups.new(name=b.name) for b in skeleton.bones}
for i,((x,d,v),t) in enumerate(zip(V,tags)):
    L='L' if x>=0 else 'R'
    a=abs(x)
    def assign(b):
        if b in ('Head','Neck','Chest','Spine','Hips'):return b
        return b+'.'+L
    def weights(z,chain):
        joint=chain[0]
        for b,lo,hi in chain[1:]:
            if z<hi:
                m=soft((z-lo)/(hi-lo))
                return {assign(joint):1-m,assign(b):m}
            joint=b
        return {assign(joint):1.}
    if t in ('face','eyes'): w={'Head':1}
    elif t=='body':
        w=weights(v,('Head',('Neck',147,190),('Chest',190,228),('Spine',232,318),('Hips',318,396)))
        jc=soft((a-42)/40)*soft((v-180)/40)*soft((304-v)/53)
        jt=soft((a-6)/50)*soft((v-372)/65)
        if jc:
            w={k:u*(1-.75*jc) for k,u in w.items()}
            w['Clavicle.'+L]=jc*.54;w['UpperArm.'+L]=jc*.21
        if jt:
            w={k:u*(1-.62*jt) for k,u in w.items()};w['Thigh.'+L]=.62*jt
    elif t.startswith(('leg','foot')):
        w=weights(v,('Hips',('Thigh',392,447),('Shin',451,501),('Foot',518,546)))
        if t.startswith('foot') and v>544 and d>1:
            w=weights(d,('Foot',('Toes',1,31)))
    else:
        w=weights(v,('Clavicle',('UpperArm',205,259),('Forearm',282,335),('Hand',363,390)))
        if t.startswith('thumb'): w=weights(v,('Hand',('Thumb',385,396)))
        if t.startswith('digits'): w=weights(v,('Hand',('Fingers',395,405)))
    for b,weight in w.items():
        if weight>.000001:groups[b].add([i],weight,'REPLACE')
# Delete unused control points from the socket openings, and orient the closed skin.
bm=bmesh.new();bm.from_mesh(mesh)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
# Ease the latissimus and inguinal transitions before subdivision.
for iteration in range(4):
    updates=[]
    for vert in bm.verts:
        x,y,z=vert.co
        x=abs(x)/S;d=-y/S;v=565-z/S
        strength=soft((x-50)/18)*soft((112-x)/15)*soft((v-181)/30)*soft((295-v)/26)*soft((abs(d+12)-4)/19)
        strength+=soft((v-386)/34)*soft((455-v)/28)*soft((x-12)/16)*soft((95-x)/11)*soft((abs(d)-2)/20)
        if strength>0:
            avg=sum((e.other_vert(vert).co for e in vert.link_edges),Vector())/len(vert.link_edges)
            updates.append((vert,vert.co.lerp(avg,.44*strength)))
    for vert,pos in updates:vert.co=pos
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bm.to_mesh(mesh);bm.free()
mod=model.modifiers.new('Silhouette','SUBSURF')
mod.levels=1;mod.render_levels=1
bpy.ops.object.modifier_apply(modifier=mod.name)
mesh=model.data
for p in mesh.vertices:
    if p.co.z<.003:p.co.z=0
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
model.parent=rig
mod=model.modifiers.new('Deform','ARMATURE');mod.object=rig

# Unwrap the stitched skin and paint the character in rest space onto a single atlas.
print('Unwrapping',len(mesh.vertices),len(mesh.polygons),flush=True)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.0035)
# Increase density on the small face islands before packing.
bpy.ops.object.mode_set(mode='OBJECT')
for p in mesh.polygons:
    if p.material_index:
        for loop in p.loop_indices: mesh.uv_layers.active.data[loop].uv*=2.8
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.uv.pack_islands(rotate=True,margin=.005,shape_method='CONVEX')
bpy.ops.object.mode_set(mode='OBJECT')
mesh.uv_layers.active.name='UV0'
for ob in [model]:
    ob.select_set(True)
mesh.calc_loop_triangles()
size=2048
atlas=np.zeros((size,size,4),np.float32)
uv=np.empty(2*len(mesh.loops),np.float32)
mesh.uv_layers.active.data.foreach_get('uv',uv)
uv=uv.reshape(-1,2)*size-.5
vs=np.array([v.co[:] for v in mesh.vertices],np.float32)
vs[:,0]/=S;vs[:,1]/=-S;vs[:,2]=565-vs[:,2]/S
def smooth(t):
    u=np.clip(t,0.,1.);return u*u*(3.-2.*u)
def mix(col,b,t):
    return col+(np.array(b,np.float32)-col)*t[:,None]
def color(xyz,mids):
    x,d,v=xyz.T
    x=abs(x)
    # Pigment gradients follow the forms. All colour inputs below are sRGB.
    col=mix(np.array([235.,217.,76.]),[251,193,36],smooth((v-120)/250))
    col=mix(col,[255,174,36],smooth((v-330)/100)*smooth((469-v)/45))
    col=mix(col,[252,164,30],smooth((v-430)/90))
    col=mix(col,[238,153,38],np.exp(-((v-170)/33)**2-(x/49)**2)*smooth((d+9)/48)*.63)
    col=mix(col,[253,222,96],np.exp(-((v-147)/7.5)**2-(x/26)**2)*smooth((d-28)/20)*.48)
    col=mix(col,[226,116,28],np.exp(-((v-155)/5.4)**2-(x/21)**4)*smooth((d-26)/24)*.29)
    # The belly rises higher in the centre and wraps toward both flanks.
    u=np.clip(x/102.1,0,1.2)
    top=232.4+53*u**2+28*u**6
    bot=370.4-19*u**2-10*u**4
    # Depth clips the oval on the side view without leaving a layer above the skin.
    amt=smooth((v-top+4)/8)*smooth((bot-v+4)/8)*smooth((d-18+6+(v-310)*.145)/13)
    amt*=smooth((105-x)/4)
    belly=mix(np.array([236.,221.,198.]),[232,200,163],smooth((v-247)/129))
    col=mix(col,belly,amt)
    # Transition from warm yellow, through ochre, to charcoal palms.
    arm=smooth((x-94)/8)*smooth((v-308)/34)*smooth((436-v)/20)
    col=mix(col,[227,146,35],arm*smooth((v-335)/42))
    col=mix(col,[91,74,52],arm*smooth((v-360)/31))
    col=mix(col,[55,44,32],arm*smooth((v-383)/28))
    col=mix(col,[142,89,39],smooth((v-477)/61)*.71)
    col=mix(col,[135,108,76],smooth((v-513)/40))
    col=mix(col,[98,82,63],smooth((v-547+d*.06)/19))
    col=mix(col,[75,62,49],smooth((d-40)/30)*smooth((v-535)/18)*.44)
    # Dark iris edge, chartreuse upper rim and near-black pupil.
    eye=mids==1
    if eye.any():
        r=np.sqrt(((x-27.6-(v-128)*.086)/10.35)**2+((v-128.45)/12.8)**2)
        iris=mix(np.array([121.,192.,68.]),[51.,115.,48.],smooth((v-118)/20))
        iris=mix(iris,[50,101,38],smooth((r-.83)/.185)*.85)
        col[eye]=iris[eye]
    col[mids==2]=[1,6,3]
    col[mids==3]=[111,54,18]
    c=np.clip(col/255,0,1)
    return np.where(c<.04045,c/12.92,((c+.055)/1.055)**2.4)
# Block rasterizer keeps the colour evaluation independent of UV distortion.
tri=mesh.loop_triangles
idx=np.array([t.loops[:] for t in tri],dtype=np.int32)
ex=np.array([t.vertices[:] for t in tri],dtype=np.int32)
mi=np.array([t.material_index for t in tri],dtype=np.int32)
tt=uv[idx]
lo=np.clip(np.ceil(tt.min(axis=1)).astype('i'),0,size-1)
hi=np.clip(np.floor(tt.max(axis=1)).astype('i'),0,size-1)
area=np.maximum(hi-lo+1,0).prod(axis=1)
print('Painting',len(tri),'triangles',flush=True)
for first in range(0,len(tri),1600):
    a=area[first:first+1600]
    which=np.repeat(np.arange(first,first+len(a)),a)
    offset=np.arange(len(which))-np.repeat(a.cumsum()-a,a)
    width=hi[which,0]-lo[which,0]+1
    xx=lo[which,0]+offset%width
    yy=lo[which,1]+offset//width
    A,B,C=tt[which].transpose(1,2,0)
    ab=B-A;ac=C-A
    det=ab[0]*ac[1]-ab[1]*ac[0]
    dx=xx-A[0];dy=yy-A[1]
    det[abs(det)<1e-8]=1e-8
    p=(dx*ac[1]-dy*ac[0])/det
    q=(dy*ab[0]-dx*ab[1])/det
    mask=(p>=-1e-5)&(q>=-1e-5)&(p+q<=1.00001)
    sel=which[mask]
    A,B,C=vs[ex[sel]].transpose(1,0,2)
    position=A+p[mask,None]*(B-A)+q[mask,None]*(C-A)
    atlas[yy[mask],xx[mask],:3]=color(position,mi[sel])
    atlas[yy[mask],xx[mask],3]=1
# Extend island edges to protect seams as mipmaps change.
for i in range(14):
    for axis,delta in [(0,1),(0,-1),(1,1),(1,-1)]:
        src=atlas[1:] if axis==0 else atlas[:,1:]
        dst=atlas[:-1] if axis==0 else atlas[:,:-1]
        if delta<0:src,dst=dst,src
        m=(dst[:,:,3]==0)&(src[:,:,3]>0)
        dst[m]=src[m]
atlas[atlas[:,:,3]==0]=[.98,.54,.014,1]
# Write a lossless RGB texture using standard PNG chunks.
import zlib,struct
def chunk(code,data):
    return struct.pack('>I',len(data))+code+data+struct.pack('>I',zlib.crc32(code+data)&0xffffffff)
def save_png(path,values):
    H,W=values.shape[:2]
    raw=b''.join(b'\0'+line.tobytes() for line in values)
    path.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>2I5B',W,H,8,2,0,0,0))+
                    chunk(b'sRGB',b'\0')+chunk(b'IDAT',zlib.compress(raw,7))+chunk(b'IEND',b''))
def srgb(x):
    return np.clip(np.round(255*np.where(x<=.0031308,x*12.92,1.055*np.power(np.maximum(0,x),1/2.4)-.055)),0,255).astype('uint8')
texpath=OUT/'Sunbean_BaseColor.png'
save_png(texpath,srgb(atlas[::-1,:,:3]))
del atlas
img=bpy.data.images.load(str(texpath))
mesh.materials.clear()
mat=simplemat('Sunbean',(.96,.59,.024),.81)
mesh.materials.append(mat)
bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
bs.inputs['IOR'].default_value=1.24
tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
tex.image=img;tex.location=(-450,290)
mat.node_tree.links.new(tex.outputs[0],bs.inputs['Base Color'])
for p in mesh.polygons: p.material_index=0
# Soft daylight and a seamless white backdrop for the model sheet.
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.cycles.max_bounces=3
scene.cycles.use_denoising=True
scene.cycles.use_adaptive_sampling=True
scene.view_settings.view_transform='Standard'
scene.view_settings.look='None'
scene.render.image_settings.file_format='PNG'
scene.render.image_settings.color_mode='RGB'
scene.render.resolution_percentage=100
world=bpy.data.worlds.new('Daylight')
scene.world=world
world.use_nodes=True
bg=next(n for n in world.node_tree.nodes if n.type=='BACKGROUND')
bg.inputs['Color'].default_value=(1,.963,.92,1)
bg.inputs['Strength'].default_value=.53
def link(name,data):
    ob=bpy.data.objects.new(name,data)
    studio.objects.link(ob)
    return ob
def point(ob,target):
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
def light(name,location,power,size,col):
    la=bpy.data.lights.new(name,'AREA')
    la.energy=power;la.shape='DISK';la.size=size;la.color=col
    ob=link(name,la);ob.location=location;point(ob,(0,0,.84))
light('High softbox',(-1.7,-2.8,4.2),79,3.6,(1,.99,.97))
light('Bounce',(2.2,-1.1,2.8),28,2.9,(.91,.965,1))
light('Shoulder light',(.45,2,3.6),63,2.4,(1,1,.965))
light('Floor bounce',(-.14,-2,.65),8,2.5,(1,.935,.88))
# Paper white is visible to camera rays. The floor receives an occlusion shadow.
paper=bpy.data.materials.new('Cyclorama');paper.use_nodes=True
nt=paper.node_tree;nt.nodes.clear()
def shader(kind,x,y):
    n=nt.nodes.new('ShaderNode'+kind);n.location=(x,y);return n
ao=shader('AmbientOcclusion',-760,100)
ao.inputs['Distance'].default_value=.43;ao.samples=8
grad=shader('ValToRGB',-500,150)
grad.color_ramp.elements[0].color=(.36,.34,.32,1)
grad.color_ramp.elements[1].color=(1.02,1.02,1.02,1)
nt.links.new(ao.outputs[1],grad.inputs[0])
em=shader('Emission',-150,120)
nt.links.new(grad.outputs[0],em.inputs[0])
nt.links.new(em.outputs[0],shader('OutputMaterial',100,80).inputs[0])
floor_mesh=bpy.data.meshes.new('Paper')
floor_mesh.from_pydata([(-200,-200,-.0005),(200,-200,-.0005),(200,200,-.0005),(-200,200,-.0005)],[],[(0,1,2,3)])
floor=link('Paper',floor_mesh)
floor.visible_diffuse=False;floor.visible_glossy=False
floor.data.materials.append(paper)
def camera(title,angle,tilt,target=(0,0,.8),span=1.85):
    a=radians(angle);t=radians(tilt)
    data=bpy.data.cameras.new(title); data.type='ORTHO';data.ortho_scale=span
    cam=link(title,data);cam.location=Vector(target)+Vector((sin(a)*cos(t),-cos(a)*cos(t),sin(t)))*6.2
    point(cam,target);return cam
cameras=[camera('Front',0,2),camera('Side',-90,2),camera('Back',180,2),camera('Portrait',-34,6)]
scene.camera=cameras[0]
def render(cam,w,h,filename):
    scene.camera=cam
    scene.render.resolution_x=w;scene.render.resolution_y=h
    scene.render.filepath=str(PRE/(filename+'.png'))
    bpy.ops.render.render(write_still=True)

# Mesh analysis in reference coordinates for sculpting the small forked digits.
from mathutils.bvhtree import BVHTree
bm=bmesh.new();bm.from_mesh(mesh);bm.normal_update();bm.faces.ensure_lookup_table()
print('STATS | boundaries',sum(not e.is_manifold for e in bm.edges),'UV',len(mesh.uv_layers),'vertices',len(mesh.vertices),'triangles',len(mesh.loop_triangles))
tree=BVHTree.FromBMesh(bm)
from collections import Counter
hits=Counter()
for i,j in tree.overlap(tree):
    if j<=i:continue
    a,b=bm.faces[i],bm.faces[j]
    if set(a.verts).intersection(b.verts): continue
    x,y,z=a.calc_center_median()
    if z>S*(565-199): continue
    hits[(round(abs(x)/S/5)*5,round(-y/S/5)*5,round((565-z/S)/5)*5)]+=1
print('STATS | overlaps',sum(hits.values()),hits.most_common(28))
bm.free()

# Export the two meshes separately so either file opens with a single character.
def export_character(geo,stem):
    bpy.ops.object.select_all(action='DESELECT')
    geo.select_set(True)
    rig.select_set(True)
    bpy.context.view_layer.objects.active=geo
    geo.data.calc_loop_triangles()
    ntri=len(geo.data.loop_triangles)
    print('EXPORT',stem,len(geo.data.vertices),'verts',ntri,'triangles',len(skeleton.bones),'bones',flush=True)
    bpy.ops.export_scene.gltf(filepath=str(OUT/(stem+'.glb')),export_format='GLB',
        use_selection=True,export_materials='EXPORT',export_animations=False,export_skins=True,
        export_texcoords=True,export_normals=True,export_cameras=False,export_lights=False,
        export_yup=True,export_image_format='AUTO')
    bpy.ops.export_scene.fbx(filepath=str(OUT/(stem+'.fbx')),use_selection=True,
        object_types={'MESH','ARMATURE'},use_mesh_modifiers=True,use_triangles=True,
        apply_unit_scale=True,apply_scale_options='FBX_SCALE_UNITS',axis_forward='-Z',axis_up='Y',
        use_armature_deform_only=True,add_leaf_bones=False,bake_anim=False,
        path_mode='COPY',embed_textures=True)
    return ntri
main_n=export_character(model,'Sunbean')
lod=model.copy()
lod.data=model.data.copy()
lod.name='Sunbean_Skin_LOD1'
character.objects.link(lod)
bpy.ops.object.select_all(action='DESELECT')
lod.select_set(True)
bpy.context.view_layer.objects.active=lod
lod.modifiers.clear()
dec=lod.modifiers.new('Reduce distant details','DECIMATE')
dec.decimate_type='COLLAPSE'
dec.ratio=.30
dec.use_collapse_triangulate=True
dec.use_symmetry=True;dec.symmetry_axis='X'
bpy.ops.object.modifier_apply(modifier=dec.name)
bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL',limit=4)
bpy.ops.object.vertex_group_normalize_all(lock_active=False)
lod.modifiers.new('Deform','ARMATURE').object=rig
lod_n=export_character(lod,'Sunbean_LOD1')

# Rest-pose previews in the same colour management as the saved scene.
render(cameras[0],512,704,'LOD1')
lod_mesh=lod.data
bpy.data.objects.remove(lod,do_unlink=True)
bpy.data.meshes.remove(lod_mesh)
bpy.ops.object.select_all(action='DESELECT')
model.select_set(True)
bpy.context.view_layer.objects.active=model
for ob in studio.objects:
    ob.hide_set(True)
rig.hide_set(True)
model.select_set(False)
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            s=area.spaces.active
            s.overlay.show_extras=False
            s.overlay.show_floor=False
            s.overlay.show_axis_x=False;s.overlay.show_axis_y=False
            s.overlay.show_cursor=False
            s.overlay.show_relationship_lines=False
            s.shading.type='SOLID'
            s.shading.color_type='TEXTURE'
            s.shading.light='STUDIO'
            s.shading.show_specular_highlight=False
            s.shading.show_cavity=False
            s.region_3d.view_perspective='ORTHO'
            s.region_3d.view_location=(0,0,.8)
            s.region_3d.view_distance=2.55
            s.region_3d.view_rotation=cameras[0].rotation_euler.to_quaternion()
scene.camera=cameras[0]
scene.render.resolution_x=1200;scene.render.resolution_y=1600
scene.render.filepath='//../Preview/Front.png'
scene.cycles.samples=20
img.pack()
img.filepath='//../Game/Sunbean_BaseColor.png'
bpy.ops.wm.save_as_mainfile(filepath=str(SRC/'Sunbean.blend'),compress=True)
scene.cycles.samples=12
for cam in cameras[:3]: render(cam,900,1280,cam.name)
render(cameras[3],1050,1400,'Portrait')
# Orthographic view sheet with identical camera height across all three figures.
model.hide_render=True
copies=[]
for offset,heading in [(-.89,0),(0,90),(.89,180)]:
    temp=link('Sheet',mesh)
    temp.rotation_euler.z=radians(heading)
    temp.location.x=offset
    copies.append(temp)
render(camera('Orthographic',0,2,span=3.02),2114,1288,'Sunbean_Views')
for temp in copies:bpy.data.objects.remove(temp,do_unlink=True)
model.hide_render=False
print('Sunbean complete',main_n,lod_n)

