import bpy,random,math,bmesh
from math import *
from mathutils import Vector
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
P=root
G=root.parent/'Godot'
import json,sys,numpy as np
G.mkdir(parents=True,exist_ok=True)
(P/'Textures').mkdir(exist_ok=True)
s=bpy.context.scene
s.render.resolution_percentage=100
bpy.context.preferences.filepaths.save_version=0
collisions=[]
def col(x,y,z,w,d,h,a=0,slope=0):
 collisions.append([round(float(u),5) for u in (x,z,-y,w,h,d,a,slope)])
random.seed(14)
R=random.uniform
mats={}
parts={}
zone='Roads'
def mat(c):
 if c not in mats:
  m=bpy.data.materials.new(c);m.use_nodes=True
  rgba=tuple((v/255)**2.2 for v in bytes.fromhex(c))+(1,)
  m.diffuse_color=rgba
  bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
  bs.inputs[0].default_value=rgba
  bs.inputs['Roughness'].default_value=.25 if c in (glass,water) else .8
  if c in ['868d94','d8dedf']:bs.inputs['Roughness'].default_value=.28
  mats[c]=m
 return mats[c]
gray='747780';dark='404852';red='c3432f';white='f8f3e6';gold='fabb58';glass='486a80';water='4f978e';wood='af7951';green='689346';line='eae2d2'
def mesh(c,vs,fs):
 a,b=parts.setdefault((zone,c),([],[]));k=len(a)
 a.extend(vs);b.extend([tuple(k+j for j in f) for f in fs])
def B(c,x,y,z,w,d,h,a=0):
 mesh(c,[(x+i*w*cos(a)/2-j*d*sin(a)/2,y+i*w*sin(a)/2+j*d*cos(a)/2,z+l*h/2) for l in (-1,1) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]],[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)])
def ball(c,x,y,z,w,d,h,n=8):
 vs=[(x+w*cos(t)*cos(a),y+d*sin(t)*cos(a),z+h*sin(a)) for a in (-1.22,-.49,.34,1.14) for t in [j*tau/n for j in range(n)]]
 mesh(c,vs,[tuple(reversed(range(n))),tuple(range(3*n,4*n))]+[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(3) for j in range(n)])
import os
fontfiles=[os.getenv('CAMPUS_FONT'),P/'Chinese.ttf','C:/Windows/Fonts/simhei.ttf','C:/Windows/Fonts/msyh.ttc','/System/Library/Fonts/PingFang.ttc','/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc']
fontpath=next((str(fp) for fp in fontfiles if fp and Path(fp).is_file()),None)
if not fontpath:raise FileNotFoundError('Set CAMPUS_FONT to an installed Chinese font file')
font=bpy.data.fonts.load(fontpath)
def txt(t,c,x,y,z,size,a=0):
 cu=bpy.data.curves.new(t,'FONT');cu.font=font;cu.body=t;cu.align_x='CENTER';cu.align_y='CENTER';cu.size=size;cu.extrude=.025;cu.resolution_u=3
 o=bpy.data.objects.new(t,cu);s.collection.objects.link(o);o.location=(x,y,z);o.rotation_euler=(pi/2,0,a);cu.materials.append(mat(c));return o

pave='d7c9b8';brick='ab6664';asphalt='666970';lawn='819e53';roof='c5c6c3';ash='585b62';cream='f2e8ce';copper='bc6642';pewter='9da4a7';marble='b1aaa0'
Y=(-1,1)
def solid(c,x,y,z,w,d,h,a=0):
 B(c,x,y,z,w,d,h,a); col(x,y,z,w,d,h,a)
def pole(c,p,q,r=.055,n=7,r2=None):
 p,q=Vector(p),Vector(q)
 v=(q-p).normalized();u=v.orthogonal().normalized();w=v.cross(u)
 mesh(c,[tuple(o+(u*cos(k*tau/n)+w*sin(k*tau/n))*sz) for o,sz in [(p,r),(q,r if r2==None else r2)] for k in range(n)],[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)])
def ring(c,x,y,z,r,w,n=48,st=0,en=tau):
 mesh(c,[(x+rad*cos(a),y+rad*sin(a),z) for j in range(n+1) for a in [st+j*(en-st)/n] for rad in [r,r+w]],[(2*j,2*j+1,2*j+3,2*j+2) for j in range(n)])
trees=[]
def tree(x,y,h=7,kind='',hit=True):
 if hit:col(x,y,h*.27,.42,.42,h*.54)
 trees.append((x,y,h,kind))
def hedge(x,y,w,d,h=.78):
 B('456b38',x,y,h*.48,w,d,h*.94)
 B('678c36',x,y,h*.95,w+.015,d+.015,h*.17)
def lamp(x,y,k=1):
 B('343b42',x,y,.64,.25,.25,1.26);pole(pewter,(x,y,.7),(x,y,5.4),.097,8,.052)
 pole(gray,(x,y,5.27),(x+k*1.4,y,5.8),.059)
 B(dark,x+1.37*k,y,5.8,.75,.33,.12);B(cream,x+1.37*k,y,5.73,.65,.29,.038)
def bench(x,y):
 for j in range(5):B(wood,x,y+.12*j,.5,2.3,.105,.085)
 for k in Y:
  B(ash,x+k*.86,y+.24,.24,.11,.55,.49)
  pole(ash,(x+k*.86,y+.42,.4),(x+k*.86,y+.61,1.03),.04)
 for j in range(2):B(wood,x,y+.52+j*.055,.76+j*.18,2.3,.085,.15)
 col(x,y+.25,.4,2.3,.56,.8)
zone='Campus_Base'
# South gate is the origin. The west boundary steps in below the west gate.
B(lawn,-15,208,-.4,840,460,.8)
B(lawn,-482.5,213,-.4,95,450,.8)
B('719457',0,215,-1.16,2400,2000,1.6)
col(-15,208,-.43,840,460,1)
col(-482.5,213,-.43,95,450,1)
def route(a,b,width=8,z=.025):
 x,y=a;u,v=b
 length=hypot(u-x,v-y); rot=atan2(v-y,u-x)
 B('c08c75',(x+u)/2,(y+v)/2,z-.016,length+.45,width+4,.024,rot)
 B(asphalt,(x+u)/2,(y+v)/2,z,length+.18,width,.032,rot)
def wall(x,y,w,d):
 solid(gray,x,y,.93,w,d,1.86)
 B(pewter,x,y,1.91,w+.085,d+.085,.11)
for data in [(-482.5,0,95,.42),(-530,150,.42,300),(-530,376,.42,124),(-62.5,438,935,.42),(405,219,.42,438),(-231.1,0,407.8,.42),(216.15,0,377.7,.42)]:wall(*data)
col(-15,-21,2,840,.35,6)
# A walkable west approach, bounded at its far end.
solid(asphalt,-543,307,-.405,26,14,.88)
col(-556,307,2,.3,14,6)
for edge in [300,314]:col(-543,edge,1.09,26,.24,2.2)
# The dining forecourt feeds the residence courtyard. A separate street
# borders the courts to its south. Only the east wings share this datum.
east_court_y=278
for k in Y:
 route((167*k,24),(167*k,430),10,.017)
 start=pi if k<0 else 1.5*pi
 ring('c08c75',151*k,24,.025,9,14,24,start,start+pi/2)
 ring(asphalt,151*k,24,.034,11,10,24,start,start+pi/2)
 for j in [31,227]:
  route((k*40,j),(k*167,j),7)
 for yy in range(15,428,8):
  if yy<24 or (k>0 and (abs(yy-232)<7 or abs(yy-east_court_y)<7)):continue
  if min(abs(j-yy) for j in [31,47,86.58,114,130,190.58,227,240,253,264,278,293,307,349,356,365,426])<6:continue
  # Leave both ends of the two garden crossings free. Relocate both rows.
  if k>0:yy={247:245,271:265}.get(yy,yy)
  for l in Y:
   # Keep both sidewalks continuous between the two east crossings.
   row_x=k*167+l*7
   if k>0 and yy in (245,265):row_x=158.75 if l<0 else 172.58
   tree(row_x,yy,R(7,10),('gold' if k==-1 and l==-1 else ''))
   # Break the inner hedge at the actual sidewalk crossings, keeping every tree.
   lo,hi=yy-3.5,yy+3.5
   if l==-k:
    for centre in (58,111,162,212.45):
     if yy<centre:hi=min(hi,centre-1.65)
     else:lo=max(lo,centre+1.65)
   if hi>lo:hedge(row_x,(lo+hi)/2,.84 if k>0 and yy in (245,265) else 1.3,hi-lo)
   if l==1 and (yy%32==15 or (k>0 and yy==265)):lamp(172.58 if k>0 and yy in (245,265) else k*167+5.3,yy,-1)
route((-151,8),(151,8),10,.018)
# The gym plinth reaches y=10.545. Taper the drive south before the first
# pier and run a continuous stone walk past the pilasters. Shared cross sections.
gym_edges=[(-385,3,5,11,13),(-359,3,5,11,13),(-346,2.58,3.94,8.31,10.35),(-267,2.58,3.94,8.31,10.35),(-254,3,5,11,13),(-151,3,5,11,13)]
for a,b in zip(gym_edges,gym_edges[1:]):
 for j,c,z in [(1,'c08c75',.013),(2,asphalt,.033),(3,'c08c75',.035)]:
  verts=[(t[0],t[n],h) for h in (-.012,z) for t,n in [(a,j),(b,j),(b,j+1),(a,j+1)]]
  mesh(c,verts,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(2,3,7,6)])
# Slim border along the hall-side walk.
B('88847b',-306.5,8.37,.025,79,.12,.03)
route((151,8),(388,8),6,.017)
route((388,8),(388,425),8,.033)
# Fit the east road to the dorm frontage, keeping court access separate.
def dorm_axis(side):
 return east_court_y if side>0 else 364

route((167,232),(388,232),7,.039)
route((-385,8),(-385,307),8)
route((-530,307),(-385,307),10)
# Parallel to the track until the cross street, then return to the canteen.
route((-385,307),(-274,307),9)
route((-274,307),(-226,278),9,.029)
route((-226,278),(-167,278),9,.033)

route((-167,278),(-141,278),7,.032)
route((141,278),(167,278),7,.032)
route((-385,307),(-385,425),8,.033)
route((-514,425),(388,425),7,.038)
for x in [-514,-274,278]:route((x,307 if x<0 else 232),(x,425),6,.031)
for x in range(-516,400,9):
 tree(x,433,R(7,12),'',False)
 if x>-430 and abs(x)>32 and not 145<abs(x)<163:tree(x,1.62 if -365<x<-249 else 3,R(6,9))
for yy in range(16,430,9):
 for xx in [400,-525]:
  if abs(yy-307)>10:tree(xx,yy,R(6,11),'',False)
for yy in range(22,280,9):
 for xx in [-392,-378,380]:
  if min(abs(yy-h) for h in [47,130,253,278])<5:continue
  # The six-metre path from the west road runs along y=58.
  # Move the whole tree (including its trunk collider) off the junction.
  tree(xx,{(-378,58):53.4,(-378,67):63,(380,229):224.5}.get((xx,yy),yy),R(6,10),'gold' if xx==-392 else '')
  if yy%27==4:lamp(xx,yy)
for x in range(-505,-408,9):
 for y in [297,317]:tree(-429.5 if (x,y)==(-433,297) else x,y,R(6,10))
for x in range(-363,-184,9):
 y=307-min(1,max(0,(x+274)/48))*29
 if abs(x+274)>5:
  for j in Y:tree(x,y+j*8,R(6,9))
zone='WestEntry'
for side in Y:
 for i in range(4):
  v=307+side*(7.52+i*1.32)
  solid('43464a',-525,v,3.37,6.96,.74,6.74)
  B('55585b',-528.51,v,3.35,.1,.78,6.69)
  B('888780',-525,v,6.765,7.12,.86,.095)
  for t in range(1,7):B('323638',-528.57,v,t*.956,.024,.755,.023)
solid('54565a',-525,307,6.07,6.8,22.7,1.48)
B('333637',-525,307,6.82,6.98,23.27,.12)
for i in range(25):B('373a3b',-528.408,295.97+i*.92,6.07,.029,.016,1.47)
txt('滑 县 一 中','d6b57c',-528.47,307,6.12,.68,-pi/2)
zone='Roads'
for rad,color,h in [(19,asphalt,.052),(12.3,marble,.125),(11.8,lawn,.159)]:
 pole(color,(-385,307,0),(-385,307,h),rad,64)
for j in range(14):
 t=j*tau/14
 tree(-385+8*cos(t),307+8*sin(t),R(4,7))
tree(-385,307,13)
B(asphalt,-15,-12,.02,8405,24,.062)
B('827f7c',0,-6,.031,62,30,.052)
for k in Y:
 for x in range(37,160,3):B(line,k*x,-5,.06,.09,5,.022)
 for x in range(36,330,7):
  B(line,k*x,-16,.062,3,.16,.015)
  if x%21==15:lamp(k*x,-9,-k)
zone='Gate'
for k in Y:
 for j in range(3):
  x=k*(13.4+j*6.2)
  solid('bcbab5',x,0,5.3,3,5.8,10.6)
  for i in range(1,10):B(ash,x,-2.912,i*1.055,3,.024,.024)
  for i in [-.5,.5]:B(ash,x+i,-2.916,5.25,.022,.025,10.5)
  if j<2:
   solid(ash,x+k*3.1,.58,4.8,3.2,3.9,9.6)
   for i in range(6):
    xx=x+k*(1.77+i*.525)
    B(red,xx,-1.62,4.53,.24,.68,9.06)
    pole(red,(xx,-1.6,8.56),(xx,-3,9.94),.245,4)
 B('fff8e8',k*13.45,-2.96,4.99,1.01,.13,7.16)
 for j,t in enumerate('河南省滑县一中'):txt(t,dark,k*13.45,-3.043,7.86-j*.946,.816)
 for j in range(10):
  xx=k*(11.6-j*.4);B(pewter,xx,-1.03,1,.066,.14,2)
  for d in Y:pole('aa8562',(xx,-1,.17),(xx+k*d*.69,-1,1.78),.031,4)
 for z in (.18,1.9):B(dark,9.8*k,-1,z,4.4,.15,.079)
 col(9.8*k,-1,1,4.4,.3,2)
B('bcbab5',0,0,10.97,54.6,6.25,1.26)
B('52545b',0,0,11.61,53.9,5.77,.13)
B('792918',0,0,9.86,24,5.65,1.16)
for j in range(127):
 x=(j-63)*.423
 if abs(x)<11.83 or 14.95<abs(x)<18 or 21.1<abs(x)<24.25:
  B('d34124',x,0,9.96,.225,6.28,.84)
  mesh('c83522',[(x+i,-3.137,9.6) for i in (-.111,.111)]+[(x+i,-1.674,8.47) for i in (-.111,.111)]+[(x+i,-1.674,9.6) for i in (-.111,.111)],[(0,2,3,1),(0,4,2),(1,3,5),(0,1,5,4),(2,4,5,3)])
for i in range(9):B(red,0,i*.62-2.5,9.13,24,.075,.2)
for i in range(35):B(red,i*.68-11.56,0,9.14,.075,5.2,.21)

solid('64666a',0,0,1.6,5.19,3.674,3.2)
B('272f33',0,0,3.18,5.57,4.08,.14)
B('bbb9ae',0,0,3.342,5.677,4.191,.244)
B(ash,0,0,2.884,5.4,3.863,.479)
for k in Y:
 B('1f3847',0,k*1.851,1.849,5.202,.095,1.565)
 B('1f3847',2.61*k,0,1.849,.095,3.67,1.565)
 for z in [1.065,2.635]:
  B('272e31',0,1.9*k,z,5.43,.186,.066)
  B('272e31',2.66*k,0,z,.141,3.939,.066)
 for j in range(5):B(line,j*1.3-2.6,k*1.915,1.85,.061,.081,1.602)
 for j in range(4):B(line,k*2.678,j*1.215-1.829,1.85,.058,.068,1.57)
 for i in range(4):
  x=k*(8.82+i*.707)
  pole('272c31',(x,-2.984,.06),(x,-2.984,.99),.083,10)
  pole(gold,(x,-2.984,.739),(x,-2.984,.898),.088,10)
  col(x,-2.984,.511,.164,.164,.931)
 for j in range(8):
  B(white,k*(2.73+j*.092),-.733,.784,.056,.551,1.471)
 for j in range(5):
  for l in Y:
   pole('d79d42',(k*(2.675+j*.36),-1.223,.515+l*.428),(k*(3.038+j*.36),-1.223,.515-l*.428),.024)
 for z in [.086,.941]:B('dbad53',k*3.576,-1.226,z,1.862,.061,.057)
 col(k*3.568,-1.223,.544,1.88,.14,1.079)
