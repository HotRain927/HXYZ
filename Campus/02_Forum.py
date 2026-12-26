zone='Court'
B(brick,0,94,.045,80,170,.046)
B(pave,0,82,.07,22,146,.026)
for y in [24,49,58,95,114,130.5,135,146,155]:
 B(pave,0,y,.075,79,5.5 if y==130.5 else (2 if y!=114 else 8),.026)
for k in Y:
 for x in [13,32,39]:B(pave,x*k,82,.074,.36,146,.027)
 for y in [26,60,87,144]:
  B(cream,36*k,y,.128,8,23,.25);B(lawn,36*k,y,.17,7.4,22.4,.23)
  for i in [-7,0,7]:tree(36*k,y+i,R(4,6))
  for i in [-10,10]:hedge(k*36,y+i,6.8,1.3)
 B(asphalt,k*43,111,.014,6,207,.065)
 for y in range(18,212,7):
  if abs(y-192.7)<6 or abs(y-114)<=5 or abs(y-126)<3:continue
  if k==-1 and y>145:continue
  if abs(y-130.5)>4:
   tree_height=R(6,9)
   # The front cross street occupies y=27.5..34.5 plus its two sidewalks.
   if y==32:tree(k*52,37.6,tree_height)
   elif min(abs(y-78.5),abs(y-182.5))>6:tree(k*49,y,tree_height)
  if y%14==4:
   if 170<=y<=190:lamp(k*37,y,k)
   elif y>190:lamp(k*37,y,k)
   else:lamp(k*30,y,-k)
  if y%28==4:bench(34*k,y-2)
 for y in range(30,155,6):
  B(dark,30*k,y,.6,.18,.18,1.11);B(white,30*k,y,1.14,.19,.19,.25)
zone='Rock_Base'
zone='BookPlaza'
for i in range(5):
 B(ash,0,114,.145+.16*i,16-1.3*i,11-1.3*i,.16)
solid('313335',0,114,1.16,6.4,3.9,.677)
col(0,114,.42,16,11,.81)
for k in Y:
 B(pave,0,114+6.92*k,.27,20.6,.29,.47)
 B(pave,10.15*k,114,.27,.31,13.6,.47)
zone='Ceremony'
for i in range(4):B('45444a',0,34,.132+i*.132,7.2-i*.58,5.8-i*.58,.133)
col(0,34,.347,7.2,5.8,.56)
B(pewter,0,34,.79,.71,.71,.421)
pole(pewter,(0,34,1.05),(0,34,20.6),.14,12,.064)
ball(gold,0,34,20.69,.115,.115,.115,10)
from runpy import run_path
flag_polygons=run_path(str(root.parent/'Bake'/'national_flag.py'))['polygons']
verts=[(.065+u*.12,34,20.39-v*.12) for u,v in [(0,0),(0,20),(30,20),(30,0)]]
mesh('e52126',verts,[(0,1,2,3)])
for points,faces in flag_polygons():
 for d in Y:
  mesh(gold,[(.065+u*.12,34+d*.002,20.39-v*.12) for u,v in points],faces if d>0 else [f[::-1] for f in faces])
def roofline(x,y,w,d,h,opening=0):
 B(roof,x,y,h,w,d,.19)
 for k in Y:
  B(gray,x,y+k*(d/2-.13),h+.28,w,.23,.69)
  if opening and k*x>0:
   span=d/2-.08-opening
   for sign in Y:B(gray,x+k*(w/2-.13),y+sign*(opening+span/2),h+.28,.23,span,.69)
  else:B(gray,x+k*(w/2-.13),y,h+.28,.23,d-.16,.69)
 for i in range(1,round(w/6)): B('989493',x-w/2+i*w/round(w/6),y,h+.1,.115,d,.028)
 for i in range(1,round(d/6)): B('989493',x,y-d/2+i*d/round(d/6),h+.1,w,.115,.028)
def grille(x,y,z,w,h,c=red,a=0,n=3):
 def slat(xx,zz,ww,hh):B(c,x+xx*cos(a),y+xx*sin(a),z+zz,ww,.15,hh,a)
 cell=w/n
 for j in range(n+1):slat(-w/2+j*cell,0,.119,h)
 for j in range(n):
  dx=(j+.5)*cell-w/2
  m=max(1,round(h/2))
  for i in range(m):
   zz=(i+.5)*h/m-h/2
   slat(dx,zz+(-1)**j*.21,cell,.111)
   if (j+i)%2==0:
    slat(dx,zz,.084,.94)
    slat(dx+.22*cell,zz-.45,.52*cell,.086)
# A cast-in-place stair waist with one planar soffit between landing beams.
# Tread edges follow the actual sawtooth profile only on the walking side.
def stair_waist(x,y,z,width,run,rise,n,way=1,thickness=.213,yaw=0):
 verts=[];faces=[]
 def pt(side,v,h):return (x+way*(side*width/2*cos(yaw)-v*sin(yaw)),y+way*(side*width/2*sin(yaw)+v*cos(yaw)),z+h)
 def face(*quad):
  a=len(verts);verts.extend(quad);faces.append(tuple(range(a,a+len(quad))))
 for i in range(n):
  a,b=i*run/n,(i+1)*run/n
  lo,hi=i*rise/n,(i+1)*rise/n
  face(pt(-1,a,hi),pt(1,a,hi),pt(1,b,hi),pt(-1,b,hi))
  face(pt(-1,a,lo if i else -thickness),pt(1,a,lo if i else -thickness),pt(1,a,hi),pt(-1,a,hi))
  face(pt(-1,a,lo-thickness),pt(-1,a,hi),pt(-1,b,hi),pt(-1,b,hi-thickness))
  face(pt(1,a,lo-thickness),pt(1,b,hi-thickness),pt(1,b,hi),pt(1,a,hi))
 face(pt(-1,run,rise),pt(1,run,rise),pt(1,run,rise-thickness),pt(-1,run,rise-thickness))
 mesh(marble,verts,faces)
 mesh('d6d6d0',[pt(-1,0,-thickness),pt(-1,run,rise-thickness),pt(1,run,rise-thickness),pt(1,0,-thickness)],[(0,1,2,3)])
def stairs(x,y,z,w,d,h,n,suspended=False):
 if suspended:stair_waist(x,y,z,w,d,h,n)
 for i in range(n):
  H=(i+1)*h/n
  if not suspended:B(marble,x,y+d*(i+.5)/n,z+H/2,w,d/n+.003,H)
  B(line,x,y+d*i/n,z+H-.025,w,.035,.055)
 a=atan(h/d)
 col(x,y+d/2+.035,z+h/2-.075,w,hypot(d,h)+.16,.26,0,a)
 for k in Y:
  xx=x+k*w*.5
  for i in range(n+1): B(gray,xx,y+d*i/n,z+.5+h*i/n,.1,.1,1)
  pole(pewter,(xx,y,z+1.03),(xx,y+d,z+h+1.03),.074)
  pole(ash,(xx,y,z+.27),(xx,y+d,z+h+.27),.052)
  col(xx,y+d/2,z+h/2+.49,.19,hypot(d,h),1,0,a)
zone='Forum'
# A continuous second floor runs right through the forum.
floor='aaaeb3'
deck=4.07
# The water crossing and forum side doors remain on the plaza axis.
# Only the upper level connects across the building.
link_y=182.5
outer=36.0
solid(ash,0,205,deck/2-.1,61,54,deck-.2)
solid(floor,0,205,deck-.1,61,54,.2)
solid(white,0,205,9.59,61,54,3.06)
solid(ash,0,214,6.065,61,36,3.99)
for k in Y:
 # Straight gallery from the two side doors, with the central foyer retained.
 for lo,hi in ((178,link_y-3.3),(link_y+3.3,196)):
  mid=(lo+hi)/2
  solid(ash,k*17.75,mid,6.065,25.5,hi-lo,3.99)
  B('e2ddd3',k*5.02,mid,6.07,.086,hi-lo,4)
  B(copper,k*5.0,mid,4.84,.16,hi-lo,.095)
 for xx in [8,15,22]:
  B(wood,xx*k,195.935,5.63,4.1,.12,2.05)
  B(cream,xx*k,195.858,5.63,3.86,.07,1.86)
  for j in range(4):
   B('aa4431',xx*k+1.38-.92*j,195.805,5.66,.64,.06,1.23)
 for v in (178.5,186.5,189.5,192.5):
  B(ash,k*4.89,v,6,.19,.13,3.9)
for x in range(-24,25,4):
 B('fffde9',x,link_y,8,1.62,.75,.075)
for y in [180,184,188]:B('fffde9',0,y,8,2,.75,.075)

solid(gray,0,205,15.7,68,62,9.25)
for k in Y:
 for j in range(-7,8):
  x=j*4.04
  if j==0 and k<0:
   B(glass,0,177.9,2,4.14,.24,3.9)
   B(glass,0,177.9,9.39,4.14,.24,2.4)
   continue
  if k>0:continue
  B(glass,x,198+k*20.1,5.56,4.14,.24,9.96)
  for dz in [2.5,5,7.5]:B(dark,x,198+k*20.25,dz,4.18,.18,.12)
  B(white,x,198+k*20.24,6.15,4.15,.19,1.3)
  for dx in [-1.17,0,1.17]:B(dark,x+dx,198+k*20.25,5.49,.074,.16,10)
  solid(gray,x,198+k*22.4,5.56,.82,1.04,11.2)
 for j in range(-7,8):
  x=j*4
  if k>0:continue
  B('334657',x,198+k*24.07,15.66,4,.23,7.2)
  for zz in [13.86,17.54]:
   B(glass,x,198+k*24.21,zz,3.66,.12,2.76)
   B(dark,x,198+k*24.29,zz,.1,.12,2.77)
  B(line,x,198+k*24.33,15.66,4,.2,1.27)
  B('994732',x,198+k*24.51,15.66,1.27,.42,7.46)
  for dx in [-.6,.6]:B('da8252',x+dx,198+k*24.825,15.66,.12,.53,7.41)
  for i in range(42):B('b75d41',x,198+k*24.84,12.021+i*.177,1.11,.236,.075)
 for i in range(5):
  for j in range(10): B(dark,k*(30.3+.68*i),173.97,12.7+j*.66,.29,.15,.32)
 for j in range(-5,8):
  y=200+j*4.3
  B(glass,k*34.07,y,15.65,.18,4.14,7.18)
  B(white,k*34.23,y,15.65,.16,4.26,1.49)
  grille(k*34.46,y,15.65,1.17,7.19,copper,pi/2,2)
  lo=max(178,y-1.965);hi=y+1.965
  if lo>=hi:continue
  for a0,b0 in ((lo,min(hi,link_y-3)),(max(lo,link_y+3),hi)):
   if b0>a0:B(glass,k*30.6,(a0+b0)/2,5.6,.25,b0-a0,9.91)
 B(glass,k*30.6,link_y,9.51,.25,6,2.64)
 B(pewter,k*30.63,link_y,3.83,.34,6.6,.45)
 # Glazed base spans the former tunnel on both sides of the solid core.
 for bay in (-1,0,1):
  B(glass,k*30.6,link_y+bay*2,1.96,.25,1.97,3.84)
 for off in (-3.,-1.,1.,3.):
  B(dark,k*30.74,link_y+off,1.93,.095,.075,3.76)
 B(gray,k*30.64,link_y,.18,.32,6,.36)
 B(pewter,k*30.65,link_y,.375,.36,6,.054)
 for side in Y:
  B(pewter,30.63*k,link_y+side*3.21,6.06,.34,.19,3.98)
 B(pewter,30.63*k,link_y,8.04,.34,6.6,.18)
 for i in range(-6,7):
  B(line,i*3.65,198+k*15.42,21.06,1.48,1.42,1.42)
  B(ash,i*3.65,198+k*15.42-.73,21.07,1.14,.069,1.12)
  for j in range(6):B(pewter,i*3.65,198+k*15.42-.78,20.68+j*.15,1.15,.048,.05)
roofline(0,205,68.1,62.1,20.39)
for i in range(8):
 for j in range(7):
  x=(i-3.5)*3.34;y=198+(j-3)*3.51
  B(dark,x,y,20.79,3.34,3.51,.45)
  mesh('668995',[(x+xx*1.63,y+yy*1.7,21.02) for xx,yy in [(-1,-1),(1,-1),(1,1),(-1,1)]]+[(x,y,21.77)],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)])
B(gray,0,228.4,22,19,6.3,3.3)
solid(floor,0,175,3.85,outer*2,6,.44)
for k in Y:
 stairs(k*7.3,158.9,.07,7.15,13.1,4.0,27)
for j in range(20):B(pewter,(j-9.5)*.376,172.12,4.57,.052,.077,1)
B(dark,0,172.12,5.09,7.47,.104,.096)
col(0,172.12,4.58,7.39,.14,1.02)
B(gray,0,173.488,20.035,68,1.09,1.31)
B(ash,0,173.46,20.745,68.04,1.22,.115)
for j,phrase in enumerate(['提升能力','锻造作风','实干立身','争先出彩']):
 for i,ch in enumerate(phrase):
  glyph=txt(ch,'d95339',(j-1.5)*12.5+(i-1.5)*2.51,172.814,20.064,1.46)
  glyph.scale.x=1.43
  glyph.data.extrude=.068
txt('综   合   楼','ad4929',0,171.804,4.44,.914)
