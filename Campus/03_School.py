def wing(label,x,y,bays=18,n=4,a=0,mode='class',interior=False):
 global zone
 zone=label;w=bays*5;D=16;H=n*4
 def pt(u,v):return x+u*cos(a)-v*sin(a),y+u*sin(a)+v*cos(a)
 def box(c,u,v,z,b,d,h):
  xx,yy=pt(u,v);B(c,xx,yy,z,b,d,h,a)
 sample=label=='Residence_W3'
 if sample:
  # A residence, ground level only. The two sides and upper storeys stay closed.
  solid(ash,x,y,14,90,16,20)
  for sign in Y:solid(ash,x+27.5*sign,y,2,35,16,4)
 elif interior:
  solid(ash,x,y,8+(H-8)/2,w,16,H-8)
  solid(ash,-122,52,6,40,16,4)
  solid(ash,-72,52,6,40,16,4)
  for l,r in [(-142,-117),(-92,-52)]:solid(ash,(l+r)/2,52,2,r-l,16,4)
 else:
  solid(ash,x,y,H*.5,w,16,H,a)
 roofline(x,y,16 if a else w,w if a else 16,H)
 for k in Y:
  box(dark,k*(w*.5+.09),0,H/2,.23,16,H)
  for v in [-6,-2.4,2.4,6]:box('b3aea7',k*(w*.5+.23),v,H/2,.14,.18,H)
  for fl in range(n):
   box(glass,k*(w*.5+.24),0,2.2+fl*4,.12,2.44,2.68)
   box(white,k*(w*.5+.28),0,.63+fl*4,.1,2.45,1.16)
  if mode=='class':
   box(gray,k*(w*.5+.36),-5.13,H*.5,.35,5.72,H+.6)
   box('782b25',k*(w*.5+.54),-5.13,H*.5,.12,4.58,H-1.08)
   xx,yy=pt(k*(w*.5+.68),-5.13)
   grille(xx,yy,H*.5,4.27,H-1.12,'e14630',a+pi/2,5)
  box(gray,0,k*8.43,H-.28,w,.91,.93)
  box(gray,0,k*8.43,H-8,w,.81,.68)
  for i in range(bays):
   u=-w*.5+i*5+2.5
   skip=interior and -117<x+u<-92
   for fl in range(2 if skip and x+u>-102 else 1 if skip else 0,n):
    z=fl*4+2.12
    pane=random.choice([glass,'374f63','55788d','486579'])
    if sample and fl==0 and abs(u)<10:continue
    box(pane,u,k*8.056,z,4.32,.125,2.59)
    for dx in ((-1.12,0,1.12) if mode=='class' else (0,)):
     box('303e4a',u+dx,k*8.18,z,.078,.16,2.61)
    box(dark,u,k*8.17,z+.48,4.38,.16,.102)
    box(white if mode=='gym' or (mode=='class' and k==1) else '8c9296',u,k*8.13,z-1.64,4.48,.2,.64)
   hi=4 if skip or (interior and -117.1<x+u-2.5<-91.9) else 0
   box(gray if mode!='gym' else 'b5a99b',u-2.5,k*8.47,(H+hi)/2,.51,.89,H-hi)
   if mode=='class' and i%3==1:
    xx,yy=pt(u-2.5,k*8.98)
    grille(xx,yy,H-4.15,1.09,7.2,copper,a,2)
    if hi==0:grille(xx,yy,4.24,1.06,7.06,'969597',a,2)
   if mode=='dorm' and i%4==1:box(copper,u-2.5,k*8.96,H-4.2,1.16,.17,7.97)
  box(gray,w*.5-.12,k*8.47,H/2,.45,.89,H)
 if mode=='class':
  for side in Y:
   box(ash,side*(w/2-6),2.1,H+1.37,6,6.5,2.69)
   box(pewter,side*(w/2-6),2.1,H+2.76,6.25,6.75,.15)
  if len(label)==1:
   box(cream,w*.5-2.5,-8.58,H-1.8,2.32,.25,2.32)
   xx,yy=pt(w*.5-2.5,-8.77)
   txt(label,'9d4d32',xx,yy,H-1.8,1.74,a)
  if not interior:
   box(copper,0,-9.17,3.72,10.69,1.65,.57)
   for side in Y:box(copper,side*5.11,-9.17,1.91,.49,1.65,3.82)
 elif mode=='gym':
  box('9a8e85',0,8.8,H-1,w+1.24,1.28,3.3)
  txt('文   体   馆',gold,x,y+9.53,H-.84,1.6,pi)
  solid('9a8e85',x,y+11,2.49,21,5.5,4.92)
  B(glass,x,y+13.81,1.91,8,.13,3.8)
  for k in Y:grille(x+7.22*k,y+13.89,2,5.3,3.5,copper,0,6)
def bridge(x,y,L,a=0,z=5,width=3.5,screen=True):
 def beam(c,t,h,w,d,b,off=0,hit=False):
  (solid if hit else B)(c,x+t*cos(a)-off*sin(a),y+t*sin(a)+off*cos(a),h,w,d,b,a)
 beam(gray,0,z,L,width,.47,0,True)
 beam(gray,0,z+3.6,L,width,.63)
 N=round(L/6)
 for i in range(N+1):
  t=-L/2+i*L/N
  beam(gray,t,(z+3.6)*.5,.54,width*.93,z+3.6,0,True)
  if i<N:
   u=t+L/N*.5
   for k in Y:
    beam(gray,u,z+.59,L/N,.18,.82,k*(width/2-.09))
    if screen and i%2==0:grille(x+u*cos(a)-k*width/2*sin(a),y+u*sin(a)+k*width/2*cos(a),z+2,L/N-.55,2.72,red,a,6)
    else:
     for j in range(1,5):beam(dark,t+j*L/N/5,z+1.95,.1,.11,2.62,k*width/2)
# Reusable local meshes keep the classroom fit-out instanced in Blender and glTF.
instances={}
kits={}
def begin(typ):
 global zone,mark
 zone=typ;mark=len(collisions);instances[typ]=[]
def finish():
 kits[zone]=collisions[mark:];del collisions[mark:]
# Five teaching bays between the lobby and the aligned stair / pantry partition.
class_edge,stair_edge=73.5,133.
pitch=(stair_edge-class_edge)/5
bay_scale=pitch/13
scaled_bays=('Class','Furnishing','PorchWindow','HallWindow')
def place(typ,label,x,y,z,a=0):
 instances[typ].append((label,x,y,z,a))
 for X,Z,Y0,w,h,d,ang,sl in kits[typ]:
  if typ in scaled_bays:X*=bay_scale;w*=bay_scale
  col(x+X*cos(a)+Y0*sin(a),y+X*sin(a)-Y0*cos(a),z+Z,w,d,h,ang+a,sl)
iron='74818b';blue='273749';ivory='e3e0d5';floor='aaaeb3';board='254b44';oak='d4a365'
begin('Class')
B(floor,0,0,-.052,13,16,.103)
col(0,0,-.097,13,16,.194)
B(white,0,0,3.815,13,16,.124)
solid(white,-6.43,-2,1.91,.14,12,3.82)
solid(white,6.43,-2,1.91,.14,12,3.82)
B(ivory,-6.345,-2,.59,.04,12,1.18)
B(ivory,6.345,-2,.59,.04,12,1.18)
# Front and rear apertures in the corridor wall.
# Tiled corridor wall with a band of high sliding clerestories.
for l,r in [(-6.5,-5.85),(-4.43,4.43),(5.85,6.5)]:
 x=(l+r)/2;w=r-l
 solid(white,x,4,1.095,w,.19,2.19)
 B('e2e6e5',x,4.106,.636,w,.027,1.272)
 B('585b60',x,4.128,.071,w,.04,.142)
 for h in [.44,.88,1.275]:B('b0b2b4',x,4.125,h,w,.015,.009)
 B(white,x,4,3.555,w,.2,.59)
 col(x,4,2.98,w,.19,1.65)
 if w<1:B(white,x,4,2.7,w,.18,1.08)
 else:
  for i in range(11):
   B('aab0b3',l+i*w/10,4,2.724,.057,.19,1.107)
   B('b0b3b2',l+i*w/10,4.128,.688,.009,.008,1.16)
  for zz in [2.19,3.235]:B(iron,x,4,zz,w,.24,.068)
  B(pewter,x,4.075,2.15,w,.35,.065)
  B('aec3c7',x,4,2.72,w,.012,1.01)
  # Glossy tiled dado and a framed duty chart beside the rear door.
  B('d8dedf',0,4.144,1.056,8.82,.035,2.075)
  for j in range(10):B('a9b6bc',j*.918-4.116,4.164,1.05,.008,.008,2.08)
  for h in [.49,1.025,1.56,2.09]:B('b1bfc4',0,4.167,h,8.816,.009,.009)
  B('969a98',-3.21,4.192,.876,1.86,.065,1.18)
  B('aa252a',-3.21,4.229,.876,1.806,.024,1.126)
  for j in range(2):
   for i in range(4):
    u=-3.854+i*.43
    B('fadada',u,4.245,.584+.425*j,.402,.012,.388)
    for m in range(5):B('b88282',u,4.254,.55+.425*j+.04*m,.308,.005,.006)
  # Red five-panel classroom display above the three corridor desks.
  B('91302b',.51,4.209,1.544,5.06,.055,1.103)
  for i in range(5):
   u=-1.49+i*.89
   B('e9be8f',u,4.241,1.542,.838,.016,1.009)
   B('fbf6ec',u,4.253,1.515,.79,.014,.914)
   B('ba3930',u,4.262,1.891,.547,.008,.036)
   for j in range(8):B('978880',u,4.263,1.782-j*.083,.617-.149*(j%3==0),.01,.012)
  B('a5261e',3.99,4.248,.8,.75,.175,1.241)
  B('d54532',3.99,4.349,.8,.66,.021,1.116)
  B('f7dfcb',4.221,4.377,.81,.03,.033,.127)
  # Shelving is only on the classroom side of the wall.
  B('d2cdc1',0,3.853,1.091,7.3,.11,2.17)
  for j in range(6): B('e5dfd1',0,3.665,.135+j*.401,7.31,.391,.043)
  for j in range(5): B('ded8cc',-3.63+j*1.815,3.663,1.135,.045,.41,2.09)
  col(0,3.68,1,7.3,.4,2)

for xc in [-5.14,5.14]:
 for j in Y:B('384d5b',xc+.663*j,4,1.61,.095,.237,3.22)
 for zz in [2.36,2.59,2.83,3.12]:B('354959',xc,4,zz,1.391,.228,.075)
 for j in [-2,-1,0,1,2]:B(blue,xc+j*.206,4,2.75,.037,.096,.764)
 B(white,xc,4,3.46,1.42,.2,.61)
 col(xc,4,2.99,1.42,.22,1.34)
# The high cable tray runs along the classroom wall. Keep the door heads clear.
B('292d36',0,4.296,3.61,13,.288,.137)
for x in [-5.6,-3.8,-2.,-.39,.39,2.,3.8,5.6]:
 B(iron,x,4.304,3.52,.045,.422,.039)
 B(iron,x,4.493,3.63,.034,.034,.245)
B('868d94',0,6.01,.001,13,3.82,.007)
for j in range(13):
 B('737980',j-6,6,.005,.005,3.9,.003)
for j in range(4):B('737980',0,4.48+j,.005,13,.005,.003)
# Three separate school desks beneath the wall display. Two tiers of lidded tubs across the aisle.
for x in [-1.08,0,1.08]:
 # Three separate oak desks, each with open cubbies, side shelf and recessed feet.
 B('d9b57f',x,4.482,.811,1.067,.567,.04)
 B('b68a55',x,4.478,.602,1.052,.545,.025)
 B('a5794e',x,4.218,.69,1.045,.027,.202)
 for u in [-.507,.507,-.205]:
  B('c39a67',x+u,4.481,.428,.027,.544,.73)
 for h in [.095,.353]: B('bd945e',x-.355,4.478,h,.29,.538,.024)
 for u in [.035,.273]: B('cb9e64',x+u,4.488,.7,.023,.534,.186)
 B('bc9564',x+.15,4.233,.49,.676,.03,.221)
 for k in Y:
  for dy in [-.195,.195]:
   pole('484c52',(x+k*.486,4.48+dy,.01),(x+k*.486,4.48+dy,.078),.036,8)
col(0,4.48,.419,3.222,.57,.838)
B(white,0,5.98,3.55,.297,3.94,.45)
B('a72b24',.164,5.98,3.51,.065,3.39,.314)
B('a72b24',-.164,5.98,3.51,.065,3.39,.314)
for l in Y:
 pole('fffde9',(l*3,5.92,3.674),(l*3,5.92,3.736),.198,12)
# Outer classroom windows, scroll-pattern solar fins and covered gallery.
solid(white,0,-7.91,.47,13,.181,.94)
B(white,0,-7.91,3.55,13,.19,.49)
col(0,-7.91,2.28,13,.2,2.86)
for j in range(13):B('465865',-6.42+j*1.07,-7.93,2.12,.072,.151,2.44)
for zz in [1,2.59,3.28]:B(iron,0,-7.93,zz,13,.17,.072)
B('dadbd6',0,-8.07,.485,13,.18,.98)
B('e4e4de',0,-8.13,3.68,13,.23,.65)
for x in [-6.32,6.32]:
 B(gray,x,-8.19,1.97,.36,.62,3.94)
for x in [-6.02,-2.61,2.61,6.02]:
 for j in range(5):
  B('d7cfc2' if j%2 else 'b1ab9f',x+(j-2)*.094,-7.63+.051*(j%2),2.1,.112,.126,2.7)
B('aec3c7',0,-7.95,2.115,12.81,.012,2.3)
B('dfdbce',0,-7.632,3.474,12.75,.226,.15)

# Blackboards face the rows, separated from the entry wall.
B(dark,-6.297,-2,1.7,.133,7.29,1.76)
B(board,-6.21,-2,1.71,.054,7.13,1.6)
# 86 inch active diagonal. The quoted equipment spec does not give the
# aspect ratio, so assume 16:9 and keep the existing centre and chalk tray.
panel_h=86*.0254/hypot(16,9)*9
panel_w=panel_h*16/9
B('292d36',-6.161,-2,1.71,.061,panel_w+.082,panel_h+.082)
B('1b3037',-6.127,-2,1.71,.012,panel_w,panel_h)
B(pewter,-6.12,-2,.88,.24,7.41,.068)
for k in Y:
 for i in range(9):B('779288',-6.176,-2+k*2.68,1.14+i*.137,.011,1.45,.013)
 for i in range(4):B('779288',-6.176,-2+k*(2+i*.41),1.7,.011,.012,1.34)
B('efe4cb',-6.302,-2,2.98,.11,7.65,.588)
B('b91f24',-6.213,-2,2.98,.042,.75,.50)
for points,faces in flag_polygons():
 mesh('f4cb39',[(-6.189,-2.375+u*.025,3.23-v*.025) for u,v in points],[f[::-1] for f in faces])
B('d5d4c7',-5.03,-2,1,.89,2.03,.256)
B('292e36',-5,-2,1.144,.472,.868,.02)
B('77878c',-5.32,-1.36,1.32,.067,.041,.35)
B('e9ddba',-5.32,-1.37,1.492,.125,.21,.085)
pole(dark,(-6.345,2.47,2.93),(-6.21,2.47,2.93),.292,32)
pole(white,(-6.203,2.47,2.93),(-6.193,2.47,2.93),.256,32)
for i in range(12):B(ash,-6.183,2.47+.219*sin(i*pi/6),2.93+.215*cos(i*pi/6),.014,.022,.032)
for dy,dz in [(.12,.09),(-.044,.18)]:pole(dark,(-6.164,2.47,2.93),(-6.164,2.47+dy,2.93+dz),.012)
solid(wood,-4.99,-2,.547,.74,1.82,1.086)
B(oak,-4.99,-2,1.1,.87,1.95,.068)
B(board,6.312,-2,1.79,.095,6.42,1.61)
zone='Furnishing'
for ix in range(7):
 for iy in range(6):
  x=-3.22+ix*1.32;y=-5.99+iy*1.4+(1 if iy>=3 else 0)
  B(oak,x,y,.774,.559,.875,.058)
  B('70808c',x-.206,y,.523,.063,.769,.44)
  for dz in [.352,.55]:B(iron,x,y,dz,.449,.779,.03)
  for k in Y:
   B('a3adb3',x,y+k*.365,.536,.451,.046,.41)
   B(iron,x,y+k*.337,.183,.081,.05,.35)
   B(iron,x,y+k*.337,.048,.502,.059,.061)
   B('486993',x+.23,y+k*.337,.048,.052,.074,.079)
   B(iron,x+.495,y+k*.16,.21,.244,.051,.414)
  B(oak,x+.495,y,.44,.356,.434,.048)
  col(x+.172,y,.398,.91,.827,.8)
  if (ix+iy)%3:
   for j in range((ix*iy)%5+2):
    bind=random.choice(['46575c','638390','9c4934','b08749','d2b496','3e6870','648978'])
    ang=R(-.173,.173);bz=.82+j*.04
    B('f0e6ca',x-.034,y-.21,bz,.215,.294,.035,ang)
    B(bind,x-.034,y-.21,bz+.018,.229,.308,.0038,ang)
    B(bind,x-.034+.105*sin(ang),y-.21-.105*cos(ang),bz,.219,.009,.036,ang)
    B(cream,x-.034,y-.21,bz+.0207,.14,.036,.0015,ang)
   if (ix+iy)%4==1:
    pole('98b7ae',(x-.088,y+.26,.805),(x-.088,y+.26,1.053),.041,7)
    pole(white,(x-.088,y+.26,1.053),(x-.088,y+.26,1.09),.043,7)
for i in [-4,0,4]:
 for j in [-5.7,-2,1.7]:
  B(pewter,i,j,3.4,.196,1.68,.11)
  for k in Y:
   pole(gray,(i,j+k*.56,3.47),(i,j+k*.56,3.78),.014)
   B('fffde9',i+k*.054,j,3.32,.052,1.64,.044)
for i in [-2,2]:
 for j in [-4.1,.1]:
  pole(white,(i,j,3.03),(i,j,3.78),.036)
  ball(pewter,i,j,3.03,.15,.15,.104)
  for k in range(3):
   a=k*tau/3;B(white,i+.48*cos(a),j+.48*sin(a),3.041,.811,.126,.035,a)
# Wall-mounted clock, equipment, chalk and painted metal fittings
solid('e8e2d9',-5.76,-6.966,1.16,.708,.877,2.311)
for j in range(16):B(iron,-5.388,-6.966,1.721+.029*j,.028,.694,.014)
B('acc6cd',-5.391,-6.97,1.44,.029,.402,.178)
for k in Y:
 B('303843',-6.039,-2+k*5.367,3.041,.432,.354,.515)
 B('192126',-5.814,-2+k*5.367,3.041,.02,.311,.471)
 for j in range(11): B(iron,-5.799,-2+k*5.367,2.856+j*.035,.015,.265,.004)
for i in range(6):
 B(random.choice(['fff4e0','ccecec','efc2cb']),-6.09,-4.93+.115*i,.936,.037,.094,.035)
B('3a5262',-6.091,.797,.966,.092,.216,.084)
for j in range(5):
 B(['376b6b','a35339','c79164','8f7460','668e7f'][j],-5,-1.466-j*.058,1.287,.217,.046,.329+j%2*.05)
for i in range(12):
 yy=-7.56+i*1.381
 if yy>-5:break
 B('dfd3b7',-5.9+i*.083,-7.72,2.206,.084,.122,2.74)
for j in range(7):
 for i in range(6):
  xx=5.946-j*.072 if j%2 else 5.946-j*.072
  B('b4aaa0',-6.314,3.18+.096*i,1.58+.146*j,.016,.055,.026)
B(cream,-6.336,3.447,2,.044,.738,1.172)
for j in range(12):
 for i in range(7):B('8f4637' if j==11 else '847a6e',-6.303,3.18+.085*i,1.54+.086*j,.01,.054,.033)
zone='Class'
finish()
# Keep the inner hall intact. The central three bays also have a separate
# projecting outdoor gallery. Both skins and their openings share one plan.
for open_bay in (False,True):
 begin('PorchWindow' if open_bay else 'HallWindow')
 for side in Y:
  count=6 if open_bay else 7
  start=1.36 if open_bay else .48
  mid=side*(start+count*.775/2)
  for i in range(count):
   x=side*(start+(i+.5)*.775)
   for tier in range(2):
    z=.19+.381*tier
    B('416a91',x,7.495,z,.708,.57,.354)
    B('284b72',x,7.493,z+.141,.741,.604,.047)
    B('6089af',x,7.495,z+.176,.757,.618,.049)
    B('4b759e',x,7.495,z+.202,.682,.552,.01)
    B('274361',x,7.185,z+.098,.212,.056,.052)
    B('a03b45',x,7.198,z-.032,.167,.023,.082)
    for k in Y:B('527ca1',x+.326*k,7.204,z,.024,.025,.256)
  col(mid,7.495,.389,count*.775,.615,.778)
  gap=1.24 if open_bay else 0
  w=6.5-gap
  u=side*(gap+w/2)
  col(u,7.99,1.89,w,.25,3.78)
  B(dark,u,8,.55,w,.36,1.1)
  B('e3e6e1',u,7.802,.511,w,.06,1.02)
  B('e8e8df' if open_bay else 'dedfdc',u,8.193,.556,w,.053,1.11)
  B(pewter,u,8,1.119,w,.53,.075)
  B(glass,u,8,2.21,w,.018,2.12)
  for i in range(6):
   x=side*(gap+w*i/6)
   B('deddd6',x,7.925,2.21,.058,.13,2.15)
   B('273644',x,8.066,2.21,.091,.129,2.15)
  for h in [1.19,2.69,3.25]:
   B('deddd6',u,7.925,h,w,.135,.079)
   B('273644',u,8.066,h,w,.14,.087)
  for rail_z in (1.15,2.64,3.31):
   B('afafab',u,7.866,rail_z,w,.094,.033)
  B('494f52',u,7.766,.074,w,.058,.148)
  B('909592',u,7.727,1.072,w,.046,.031)
  for idx in range(1,6):
   B('b5b7b2',side*(gap+w*idx/6),7.768,.578,.012,.012,.88)
  for seam in (.45,.884):B('b5b7b2',u,7.768,seam,w,.012,.01)
  B(dark,side*6.34,8,1.91,.32,.52,3.82)
  if open_bay:
   B(dark,side*1.26,8.004,1.63,.22,.47,3.26)
   B('36434b',side*1.126,8.012,1.58,.06,.4,3.16)
   B(dark,u,8.13,3.02,w,.216,.57)
   B(dark,side*(gap+w/2),8.149,2.11,.32,.22,2.24)
 if open_bay:
  for side in Y:
   B('efeee9',side*1.205,7.757,1.648,.25,.058,3.29)
   B('4b5154',side*1.205,7.744,.079,.26,.082,.158)
  B('858989',0,8,.012,2.17,.418,.024)
  B('484d51',0,7.846,.026,2.16,.046,.01)
 B(dark,0,8,3.565,13,.483,.67)
 B(white,0,7.74,3.57,13,.05,.66)
 col(0,8,3.55,13,.45,.68)
 finish()

def gallery_screen(x,y,z):
 # Three linked orange fretwork medallions inside a recessed brick pier.
 def bar(dx,dz,w,h):B('e77735',x+dx,y,z+dz,w,.088,h)
 B('302e31',x,y-.066,z,1.523,.043,3.77)
 for s in Y:
  bar(s*.692,0,.049,3.63)
  bar(0,s*1.8,1.422,.049)
 for j in (-1,0,1):
  h=j*1.19
  for s in Y:
   for t in Y:
    bar(s*.178,h+t*.382,.043,.445)
    bar(s*.433,h+t*.17,.554,.044)
   bar(s*.423,h,.043,.806)
   bar(0,h+s*.396,.887,.044)
  bar(0,h+.595,1.39,.042)

# Roof corners along the long wings in the 14 s aerial, in local metres.
# Leave the two inner exits aligned with the classroom partitions.
gallery_start,gallery_end=82.1,121.4
gallery_depth=4.95
def open_gallery(k,cy):
 length=gallery_end-gallery_start
 x=k*(gallery_start+gallery_end)*.5
 mid=cy+8+gallery_depth*.5
 head=cy+8+gallery_depth-.25
 for level in range(4):
  z=.07+4*level
  solid('939493',x,mid,z-.099,length,gallery_depth,.198)
  B('f1f0e9',x,mid,z+3.744,length,gallery_depth,.108)
  B('494846',x,head,z+3.712,length+.18,.61,.61)
  for j in range(-7,8):
   u=x+j*length/15
   B('707579',u,mid,z+.003,.013,gallery_depth-.11,.005)
   if j%2==0:
    pole(iron,(u,mid,z+3.63),(u,mid,z+3.7),.224,20)
    pole('fffde9',(u,mid,z+3.621),(u,mid,z+3.632),.182,20)
  solid('494846',x,head,z+.543,length,.395,1.086)
  B('e7e6e0',x,head-.207,z+.531,length,.034,1.062)
  B('363c40',x,head,z+1.104,length,.52,.091)
  B('989692',x,head,z+1.163,length,.472,.037)
  # Coping, drip edge, inset masonry and deep beam under the sill.
  B('555450',x,head+.22,z+.46,length,.052,.95)
  B('45494c',x,head+.263,z+.99,length,.122,.204)
  B('383f44',x,head+.269,z-.075,length,.115,.212)
  B('53585b',x,head+.306,z+1.128,length,.12,.075)
  for j in [-1,0,1]:
   u=x+j*length/3
   width=length/3-2.04
   B('34393e',u,head+.302,z+.891,width,.085,.053)
   B('30353b',u,head+.303,z+3.405,width,.085,.082)
   B('d5d4ce',u,mid,z+3.646,.24,gallery_depth-.45,.112)
  for sign in Y:
   if level:
    u=x+sign*(length/2-.14)
    solid('494846',u,mid,z+.521,.28,gallery_depth,1.042)
    B(iron,u,mid,z+1.08,.35,gallery_depth,.09)
   for offset in [length/6,length/2-.97]:
    u=x+sign*offset
    solid('494846',u,head,z+1.924,2.09 if offset<10 else 2.02,.7,3.848)
    if offset<10:gallery_screen(u,head+.443,z+1.97)
 for sign in Y:
  u=x+sign*(length/2-.97)
  for i in range(5):
   B('ba382a',u+(i-2)*.454,head+.498,8.02,.122,.36,15.41)
   if i!=4:
    for j in range(8):B('c84832',u+(i-1.5)*.454,head+.5,.61+1.86*j+.76*(i%2),.46,.32,.108)
 solid(ash,x,mid,16.04,length+.19,gallery_depth+.07,.22)
 B(roof,x,mid,16.16,length+.19,gallery_depth+.07,.053)
 B('494846',x,head,16.321,length+.24,.64,.9)
 B('9b9c9c',x,head,16.806,length+.29,.68,.076)
 for sign in Y:
  u=x+sign*(length/2-.067)
  B(ash,u,mid,16.37,.21,gallery_depth,.61)
  B('abadad',u,mid,16.705,.26,gallery_depth,.06)
 for j in range(1,7):B('8c8e8c',x+length*(j/7-.5),mid,16.19,.071,gallery_depth-.25,.017)

instances['Furnishing']=[]
begin('Door')
B(blue,.613,0,1.165,1.226,.066,2.298)
for k in Y:
 B('30415a',.612,.035*k,1.163,1.135,.008,2.187)
 B('232f42',.611,.042*k,.093,1.157,.009,.115)
 B('838b98',1.093,.057*k,1.029,.086,.039,.248)
 pole('c3cad1',(1.093,.068*k,1.068),(1.093,.136*k,1.068),.022)
 pole('c3cad1',(1.093,.136*k,1.068),(.907,.136*k,1.068),.022)
 ball('25272f',1.095,.087*k,.974,.013,.008,.024)
for zz in [.21,1.19,2.11]:pole(iron,(0,0,zz),(0,0,zz+.109),.034)
finish()
begin('WaterRoom')
# Open entrance faces the end stair. Shared side walls belong to Class and WC.
solid(floor,0,0,-.10,5.5,16,.20)
B(white,0,0,3.817,5.5,16,.124)
solid(white,0,-7.91,.59,5.5,.18,1.18)
solid(white,0,-7.91,3.56,5.5,.18,.55)
solid('aec3c7',0,-7.94,2.23,5.5,.03,2.11)
for i in range(7):B(iron,-2.7+i*.9,-7.95,2.23,.065,.21,2.16)
for z in [1.18,2.69,3.28]:B(dark,0,-7.95,z,5.5,.224,.074)
for k in Y:
 solid(white,k*1.985,4,1.91,1.53,.19,3.82)
 B('d8dedf',k*1.985,4.109,.74,1.53,.03,1.48)
 B(dark,k*1.985,4.13,.061,1.53,.037,.122)
 B(iron,k*1.224,4,1.36,.066,.23,2.72)
 B('d8dedf',k*2.644,-2,.774,.032,11.8,1.55)
 for z in [.51,1.02,1.54]:B('9daaad',k*2.623,-2,z,.015,11.8,.012)
solid(white,0,4,3.25,2.44,.19,1.14)
B(blue,0,4.13,3.12,1.52,.073,.421)
for v in [-5.3,-1.4,2,6]:B('fffde9',0,v,3.726,1.16,.29,.054)
# Stainless water dispensers, recessed filling bays and drained drip trays.
for v in [-4.6,-1.66,1.28]:
 solid('a9b6be',-2.25,v,.98,.72,2.42,1.96)
 B('334657',-1.87,v,1.176,.058,2.25,.774)
 B('e2e6e5',-1.76,v,1.62,.32,2.3,.157)
 B('415260',-1.84,v,1.794,.102,2.28,.15)
 B(iron,-1.69,v,.78,.48,2.29,.091)
 for i in range(14):B(dark,-1.68,v-1.04+i*.16,.831,.31,.025,.011)
 for i in range(3):
  y=v+.71*(i-1)
  B('bf4435' if i==0 else '3586ad',-1.78,y,1.793,.04,.24,.091)
  pole(iron,(-1.69,y,1.58),(-1.69,y,1.41),.032,8)
  B('697984',-1.88,y,.376,.035,.69,.62)
for i in range(6):B('90989c',i-2.5,-2,.002,.009,11.7,.004)
for i in range(12):B('90989c',0,i-7.5,.002,5.34,.009,.004)
finish()
begin('WC')
# Two full-depth rooms, no stair voids on the washroom side of the corridor.
solid(floor,0,0,-.10,10,16,.20)
B(white,0,0,3.817,10,16,.124)
solid(white,0,-2,1.91,.16,12,3.82)
solid(gray,0,-7.86,1.92,10,.279,3.84)
for x in (-3,0,3):pole('fffde9',(x,6,3.714),(x,6,3.765),.185,16)
for k in Y:
 solid(white,4.917*k,-2,1.915,.162,12,3.83)
 solid(white,1.425*k,4,1.91,2.85,.22,3.82)
 solid(white,4.61*k,4,1.91,.78,.22,3.82)
 solid(white,3.54*k,4,3.04,1.38,.22,1.56)
 B(blue,3.54*k,4.13,2.68,1.36,.075,.431)
 B('e6e8e4',1.42*k,4.119,.66,2.84,.018,1.32)
 B(dark,1.42*k,4.139,.078,2.84,.043,.156)
 for j in range(5):
  v=-7.72+j*1.53
  solid('97ada9',3.91*k,v,1.092,1.89,.076,2.06)
  if j<4:
   B('859b9a',3*k,v+.731,1.066,.051,1.264,1.9)
   B(white,4.19*k,v+.734,.364,.889,.54,.46)
   B(iron,2.92*k,v+.241,1.28,.071,.055,.09)
 solid('b9c1c1',.54*k,1.63,.73,.92,3.35,.225)
 for j in range(3):
  v=.55+1.08*j
  ball(white,.63*k,v,.81,.39,.441,.144)
  pole(iron,(.249*k,v,.87),(.249*k,v,1.179),.024)
  pole(iron,(.249*k,v,1.179),(.51*k,v,1.179),.024)
 B('91b5c5',.115*k,1.63,1.639,.068,3.29,.88)
 B('fffde9',k*2,-2,3.61,.239,4.2,.06)
 for j in range(1,5):B(glass,j*k,-8.045,2.564,.7,.127,.753)
finish()
begin('Foyer')
def slab(x,y,w,d):
 solid(floor,x,y,-.101,w,d,.202)
hall_tiles=[(55.2,0,6.4,16),(70.05,0,6.9,16),(62.5,-5.25,8.2,5.5),(62.5,5.25,8.2,5.5)]
for u,v,w,d in hall_tiles:slab(u,v,w,d)
# Common stair-end shell. The infill at local -5.75 is placed per floor.
def lobby_face(v,base,width,k):
 def box(colour,u,h,d,t,hit=False):
  (solid if hit else B)(colour,k*u,v,base+h,d,width,t)
 box(gray,52.21,1.90,.42,3.80,True)
 box(white,52.429,2.52,.014,2.53)
 box('d8dcd5',52.435,.627,.024,1.254)
 for z in (.32,.64,.96,1.26):box('acaeab',52.451,z,.014,.008)
 for i in range(1,ceil(width/.81)):
  B('aeb2b0',52.45*k,v-width*.5+i*.81,base+.65,.013,.012,1.21)
 box('4d4e50',52.46,.09,.053,.17)
lobby_face(1.80,0,12.40,1)
lobby_face(-7.55,0,.90,1)
for u,v,w,d in hall_tiles:B(white,u,v,3.783,w-.01,d-.01,.047)
finish()
begin('NorthWall')
B('e2e3de',56,-7.51,.66,7.93,.08,1.32)
B('525453',56,-7.437,.078,7.97,.073,.156)
for t in range(3): B('b2b2b0',56,-7.45,.44*(1+t),7.97,.032,.013)
solid(white,56,-7.76,1.91,8,.48,3.82)
finish()
zone='Foyer';mark=len(collisions)
solid(white,62.5,-7.92,.52,5,.16,1.04)
col(62.5,-7.92,1.96,5,.16,3.92)
for u in [65.97,72.02]:
 solid(white,u,-7.89,1.94,2,.19,3.88)
 solid(white,u,7.89,1.94,2,.19,3.88)
for u in [66.22,71.75]:
 B(white,u,6.23,2.1,.32,.32,3.4)
kits['Foyer'].extend(collisions[mark:]);del collisions[mark:]
begin('SouthWall')
# Guarded landing windows on the return side of the foyer.
solid(white,58.48,7.886,.461,12.94,.21,.922)
B(white,58.48,7.886,3.609,12.94,.21,.49)
col(58.48,7.886,2.28,12.94,.17,2.91)
for u in [52.33,56.17,60.33,64.92]:B(white,u,7.886,2.12,.339,.34,2.49)
for j in range(16):B(iron,52.3+.84*j,7.885,2.128,.056,.148,2.53)
for z in [.922,2.487,3.391]:B(iron,58.48,7.885,z,12.94,.156,.071)
B('eae8dd',58.48,7.846,.874,12.95,.366,.106)
finish()
zone='Foyer';mark=len(collisions)
for v in [1.4,-4.5]:
 pole('fffde9',(55.19,v,3.708),(55.19,v,3.859),.198,14)
# Two wall phones, enamel wainscot, grille and interior window guard.
B(iron,52.465,.03,1.459,.017,5.78,.024)
for y in [-2.28,2.28]:
 B(dark,52.488,y,1.402,.075,.318,.438)
 B('748b42',52.558,y,1.412,.137,.308,.423)
 B('3f5238',52.632,y+.035,1.506,.02,.159,.093)
 B('acc5a2',52.645,y+.035,1.507,.012,.122,.061)
 B(dark,52.64,y+.034,1.238,.021,.139,.036)
 for i in range(4):
  for j in range(3):B('d5d8b8',52.638,y-.009+.043*j,1.301+.036*i,.018,.031,.026)
 pole(dark,(52.673,y-.122,1.28),(52.673,y-.122,1.53),.031,8)
 for z in [1.28,1.53]:ball(dark,52.65,y-.122,z,.063,.051,.052)
 pole(dark,(52.531,y-.091,1.56),(52.531,y-.091,1.714),.013,6)
 pts=[(52.641+.035*sin(i*pi/20),y-.068-.074*cos(i*pi/20),1.27-.489*sin(i*pi/20)) for i in range(21)]
 for a,b in zip(pts,pts[1:]):pole(dark,a,b,.006,5)
for j in range(26):B(dark,60.14+j*.189,-7.653,.522,.024,.032,1.044)
B(dark,62.5,-7.653,1.041,4.91,.069,.064)
kits['Foyer'].extend(collisions[mark:]);del collisions[mark:]
begin('Stair')
stairs(61.27,-4.1,0,2.24,5.7,2,12,True)
stair_waist(63.75,1.6,2,2.23,5.7,2,12,-1)
solid('d6d6d0',62.5,1.714,1.697,4.82,.266,.166)
solid('d6d6d0',62.5,-4.216,3.706,4.82,.268,.201)
solid(floor,62.5,2.8,1.879,4.94,2.4,.242)
for i in range(12):
 z=(i+1)*2/12;v=1.6-(i+.5)*5.7/12
 B(line,63.75,v+.205,2+z,2.23,.04,.027)
 for k in Y:B(ash,63.75+k*1.1,v,2.362+z,.067,.067,.87)
for k in Y:
 pole('713d2e',(63.75+k*1.1,1.6,2.89),(63.75+k*1.1,-4.1,4.89),.055)
 col(63.75+k*1.1,-1.25,3.47,.142,6.04,1,0,-atan(2/5.7))
col(63.75,-1.25,2.916,2.172,6.085,.25,0,-atan(2/5.7))
# Scrolled ironwork and polished timber cap along the central stringers.
for x,start,direct,z0 in [(62.39,-4.1,1,0),(62.65,1.6,-1,2)]:
 pole('663126',(x,start,z0+1.047),(x,start+5.7*direct,z0+3.047),.056,10)
 for j in range(12):
  v=start+direct*(j+.5)*.475
  z=z0+(j+.5)/6+.553
  path=[(x,v+.137*sin(i*pi/6),z+.332*cos(i*pi/6)+direct*.046*sin(i*pi/6)) for i in range(13)]
  for aa,bb in zip(path,path[1:]):pole('343235',aa,bb,.013,4)
# Timber rails, contrasting slip strips and a tiled landing dado.
for i in range(12):
 # Painted risers stop below the grey tread and its slip strips.
 for u,v,sign,h in [(61.27,-4.1+i*.475,-1,0),(63.75,1.6-i*.475,1,2)]:
  B('c51f28',u,v+sign*.024,h+i/6+.076,2.166,.021,.148)
  for off in [-.926,.926]:
   B('efba59',u+off,v+sign*.036,h+i/6+.076,.153,.004,.011)
 for t in [.055,.102,.149]:
  B('585858',61.27,-4.1+i*.475+t,(i+1)/6+.006,2.16,.019,.011)
  B('585858',63.75,1.6-i*.475-t,2+(i+1)/6+.006,2.16,.019,.011)
for x in [60.14,64.87]:
 low=0 if x<62 else 4
 pole('733b27',(x,-4.11,low+1.088),(x,1.61,3.088),.071,10)
finish()
# Generate a right-hand stair kit. The lobby decides its placement.
for kit in ['Foyer','Stair','NorthWall','SouthWall']:
 for (group,c),(verts,faces) in list(parts.items()):
  if group==kit:
   parts[kit+'E',c]=([(x,-v,z) for x,v,z in verts],[tuple(reversed(f)) for f in faces])
 kits[kit+'E']=[[x,h,-v,b,t,d,-ang,-sl] for x,h,v,b,t,d,ang,sl in kits[kit]]
 instances[kit+'E']=[]

# Flat lettering shared by every stair mesh. Orient each inscription towards
# the ascending visitor after mirroring the stairs, so neither run reads backwards.
def stair_lettering():
 global zone
 words=('崇 文 尚 德','砺 志 慕 远','勤 学 善 思','笃 行 致 远')
 for idx,word in enumerate(words):
  glyph=txt(word,'ffda66',0,0,0,.109)
  glyph.data.extrude=0
  glyph.data.resolution_u=1
  bpy.context.view_layer.update()
  data=glyph.to_mesh()
  outlines=[tuple(v.co) for v in data.vertices]
  faces=[tuple(p.vertices) for p in data.polygons]
  for zone,mirror in [('Stair',1),('StairE',-1)]:
   for i in range(idx,12,4):
    for u,v,sign,h in [(61.27,-4.1+i*.475,-1,0),(63.75,1.6-i*.475,1,2)]:
     for offset in (-.487,.487):
      mesh('ffda66',[(u+offset-sign*mirror*x,mirror*(v+sign*.04),h+i/6+.076+y) for x,y,_ in outlines],faces)
  glyph.to_mesh_clear()
  bpy.data.objects.remove(glyph,do_unlink=True)
stair_lettering()
# The non-mirrored prototype is never placed. Drop its unused mesh as well.
for key in [key for key in parts if key[0]=='Stair']:del parts[key]
# All end stairs have their exterior wall on the +Y side of the corridor.
# Both flights rise two metres. The landing stays against the field wall.
# The kit is rotated -90 degrees at placement. Local -X is outdoors.
turn=2.79
risers=12
rise=2/risers
run=3.84
tread=run/risers
start=turn-run
return_tip=-3.40 # corridor return aligned to the water-room partition
landing_end=4.75
midline=11.03
meeting_x=136.25
for direction,kit in [(1,'CrossFlightE'),(-1,'CrossFlightW')]:
 begin(kit)
 for xx,base,way,origin in [(1.375,0,direction,start),(-1.353,2,-direction,turn)]:
  low=direction*origin
  stair_waist(xx,low,base,2.452,run,2,risers,way)
  for i in range(risers):
   face=low+way*i*tread
   z=base+(i+1)*rise
   B('868d94',xx,face,z-.009,2.44,.032,.018)
   for strip in (.045,.079,.113):B('56575a',xx,face+way*strip,z+.002,2.39,.012,.004)
   # Inboard posts, three intermediate rails and a wall-mounted handrail.
   rx=xx-copysign(1.158,xx)
   if i in (0,3,6,9,11):
    B('353a3e',rx,face+way*tread*.5,z+.44,.047,.047,.932)
    B('414449',rx,face+way*tread*.5,z+.038,.085,.085,.076)
    pole('353a3e',(xx+copysign(1.16,xx),face+way*tread*.5,z+.98-rise/2),(copysign(2.91,xx),face+way*tread*.5,z+.98-rise/2),.022,8)
  angle=way*atan(2/run)
  yy=direction*(start+run/2)
  col(xx,yy,base+.917,2.41,hypot(run,2)+.10,.25,0,angle)
  for rail in Y:
   rx=xx+rail*1.158
   for z,r in [(.98,.046),(.75,.018),(.5,.018),(.25,.018)]:
    if rx*xx>xx*xx and z<.96:continue
    c='353a3e'
    pole(c,(rx,low,base+z),(rx,low+way*run,base+2+z),r,10)
   col(rx,yy,base+1.47,.125,hypot(run,2),1,0,angle)
 solid(floor,0,direction*(turn+landing_end)/2,1.879,5.84,landing_end-turn,.242)
 solid('d6d6d0',0,direction*(turn+.105),1.697,5.31,.238,.166)
 finish()

def outer_tower(x,cy,side,k):
 def wall(c,u,v,z,w,d,h):
  solid(c,x+k*u,cy+v,z,w,d,h)
 def detail(c,u,v,z,w,d,h):
  B(c,x+k*u,cy+v,z,w,d,h)
 # Extend to the green tree at |X|=133, keeping the stairs and the field end fixed.
 wall(floor,-2.75,11.1,-.03,15.5,6.2,.2)
 wall(white,-2.75,11.1,15.94,15.5,6.2,.22)
 roofline(x-k*2.75,cy+11.1,15.52,6.27,16.04)
 # The classroom-facing return is continuous on every floor.
 wall(dark,-10.38,11.1,8,.24,6.2,16)
 detail('edeae2',-10.244,11.1,8,.032,6.2,16)
 return_centre=(return_tip+5)/2
 return_width=5-return_tip
 wall(white,return_centre,8.01,8,return_width,.22,16)
 slab_centre=(-10.26+start)/2
 slab_width=10.26+start
 for f in range(4):
  h=4*f
  if f:wall(floor,slab_centre,11.0,h-.03,slab_width,6,.2)
  detail(white,slab_centre,11.0,h+3.83,slab_width,6,.11)

  detail('dcdedc',return_centre,7.889,h+.754,return_width,.032,1.368)
  detail('585b60',return_centre,7.854,h+.134,return_width-.01,.054,.132)
  detail('585b60',-10.234,11.1,h+.134,.054,6.2,.132)
  for u in [3.24,5.93,8.62]:
   for v in (9.62,12.39):
    pole('fffde9',(x-k*u,cy+v,h+3.699),(x-k*u,cy+v,h+3.757),.17,16)
  # Narrow dark return piers frame the stair glazing above the half landing.
  for sign in Y:
   wall(dark,4.87,11.08+sign*2.465,h+2,.26,1.19,4)
   detail('edeae2',4.72,11.08+sign*2.465,h+2,.05,1.19,4)
  wall(dark,4.87,11.08,h+.68,.26,3.75,1.36)
  detail(white,4.72,11.08,h+.68,.05,3.75,1.36)
  detail('e6e6df',5.023,11.08,h+.68,.046,3.74,1.23)
  detail('7b909f',4.93,11.08,h+2.68,.018,3.75,2.64)
  col(x+4.87*k,cy+11.08,h+2.68,.16,3.75,2.64)
  for j in range(-3,4):detail('33404b',4.87,11.08+j*.62,h+2.68,.17,.058,2.64)
  for a in [1.38,2.77,3.97]:detail('33404b',4.87,11.08,h+a,.18,3.77,.062)
  detail(white,4.73,11.08,h+1.36,.35,3.86,.073)
 # Continue the outer wall to the new return.
 wall(dark,3.85,14.12,8,2.3,.25,16)
 detail(white,3.85,13.975,8,2.3,.045,16)
 # Narrow, recessed glazing at the turn, with pale panels between lights.
 front=cy+14.12

 # The former window becomes a door only where a meeting room abuts the landing.
 for f in range(4):
  h=f*4
  doorway=not side and f==0
  centre=meeting_x-143.5 if doorway else -4.45
  win=x+k*centre
  half=1.05 if doorway else .7
  for lo,hi in [(-10.5,centre-half),(centre+half,2.7)]:
   u=x+k*(lo+hi)/2
   solid(dark,u,front,h+2,hi-lo,.25,4)
   B(white,u,front-.145,h+2,hi-lo,.045,4)
  if doorway:
   solid(dark,win,front,3.46,2.1,.25,1.08)
   B(white,win,front-.145,3.46,2.1,.045,1.08)
   B('313c44',win,front,2.89,2.22,.44,.12)
   B('9b968e',win,front,.075,2.1,.53,.015)
   for j in Y:
    B('313c44',win+j*1.025,front,1.48,.13,.44,2.88)
    solid('70422c',win+j*.95,front+.69,1.439,.07,.97,2.73)
    for face in Y:
     B('482e23',win+j*.95+face*.04,front+.69,1.75,.021,.77,1.61)
     B('374f63',win+j*.95+face*.056,front+.69,1.75,.021,.665,1.48)
    B('c7af82',win+j*.87,front+1.05,1.31,.052,.043,.51)
    for z1 in [1.08,1.54]:B('c7af82',win+j*.91,front+1.05,z1,.113,.046,.044)
   B('72442c',win,front-.20,3.285,1.59,.11,.51)
   txt('会 议 室',cream,win,front-.276,3.28,.321)
  else:
   solid(dark,win,front,h+.8,1.4,.23,1.6)
   B('e4e2dc',win,front+.122,h+.81,1.34,.045,1.28)
   col(win,front,h+2.8,1.4,.17,2.4)
   for j in [-1,0,1]:B('28333c',win+j*.68,front,h+2.8,.068,.19,2.4)
   for a in (1.61,3.32,3.97):B('28333c',win,front,h+a,1.4,.17,.069)
   B('c6c4be',win,front-.11,h+1.6,1.5,.34,.07)
 # Vertical inset plaque above the low roof, reusing the school motto.
 B('dad9d2',x+k*.98,front+.15,10.58,1.73,.13,8.55)
 txt('崇\n文\n尚\n德' if not side else '砺\n志\n慕\n远','373d45',x+k*.98,front+.24,10.58,1.24,pi)
 B('e5e1d7',k*148.72,cy-6.12,9.25,.12,1.66,10.6)
 txt('勤\n学\n善\n思','413b3a',k*148.82,cy-6.12,9.25,1.18,k*pi/2)

def north_return(k,cy):
 # Projected block at the head of the U. The two recessed stretches
 # between this block, the open gallery and the end stair stay outdoors.
 linked=cy==105
 left=52.
 right=66.55 if linked else 71.2
 depth=4.75
 width=right-left
 mid=(left+right)/2
 v=cy+8+depth/2
 face=cy+8+depth
 for edge in (left+.155,right-.155):
  solid(ash,k*edge,v,8,.31,depth,16)
  B(white,k*(edge+(.172 if edge<mid else -.172)),v,8,.037,depth,16)
 for level in range(4):
  h=.07+4*level
  solid(floor,k*mid,v,h-.095,width,depth,.19)
  B(white,k*mid,v,h+3.758,width,depth,.099)
  for u in (55.8,62.2,69.):
   if u<right:B('fffde9',k*u,v,h+3.671,1.08,.19,.059)
  # Separate piers with real glass recessed behind the stone jambs.
  modules=[(52.3,56.),(56.,60.),(60.,65.),(65.,right-.30)]
  for lo,hi in modules:
   u=k*(lo+hi)/2
   w=hi-lo
   if w<2.:
    solid(ash,u,face,h+2,w,.4,4)
    continue
   col(u,face,h+1.94,w,.32,3.88)
   B(dark,u,face,h+.533,w,.4,1.066)
   B(white,u,face-.223,h+.533,w,.045,1.066)
   B('43494b',u,face-.25,h+.074,w,.036,.148)
   B('e5e3d9',u,face+.208,h+.55,w-.58,.08,.848)
   B('c1c2ba',u,face,h+1.07,w-.43,.61,.097)
   B(dark,u,face,h+3.651,w,.42,.698)
   B(white,u,face-.235,h+3.61,w,.052,.594)
   B('7b909f',u,face-.084,h+2.192,w-.45,.027,2.21)
   n=4 if w<4.1 else 5
   for j in range(n+1):
    B('293644',u+(j/n-.5)*(w-.47),face-.069,h+2.21,.071,.142,2.21)
   for z in (1.124,2.747,3.298):B('273341',u,face-.07,h+z,w-.40,.17,.072)
 for edge in [left+.16,56,60,65,right-.16]:
  u=edge*k
  B(dark,u,face,8.03,.55,.74,16.06)
  B(white,u,face-.378,8.03,.52,.031,16.03)
  B('696c6c',u,face+.38,.284,.57,.076,.57)
 # A narrow recessed screen at the stair bay. No entry surround on this wall.
 for level in range(4):
  grille(k*62.5,face+.324,2+4*level,3.91,3.57,'ae4835',0,6)
  B(ash,k*62.5,face+.312,.13+4*level,4.35,.21,.26)
 B(ash,k*mid,face,15.84,width,.71,.61)
 B('afafab',k*mid,face,16.679,width+.21,.54,.086)
 roofline(k*mid,v,width,depth,16.04)
 # The strip outside the return continues straight to the classroom windows.
 if linked:
  for u in (66.80,71.2,73.28):B(dark,k*u,cy+8.05,8,.32,.33,16)
  for f in range(4):
   z=.07+4*f
   if f in (0,1):
    B(ash,69*k,cy+8.04,z+3.59,4.15,.37,.49)
   else:
    B('7b909f',69*k,cy+7.86,z+2.16,4.02,.02,2.28)
    for dx in range(-2,3):B('28333c',k*(69+dx),cy+7.91,z+2.16,.07,.15,2.28)
    for hz in (1.03,2.68,3.32):B(iron,k*69,cy+7.91,z+hz,4.1,.17,.071)
    B(ash,k*69,cy+8.045,z+3.58,4.1,.35,.58)
 else:
  B(dark,71.2*k,cy+8.04,8,.35,.32,16)
  for level in range(4):
   B('e4e3dc',k*72.14,cy+8.018,level*4+.576,1.47,.09,.85)
 for edge in [71.24,73.31]:
  B(dark,edge*k,cy+8.08,8,.28,.32,16)

def lobby_stair(k,cy,north,f,code):
 # View from the floor landing. Rotating the same right-hand flight as a unit
 # also rotates its riser lettering, railings and inclined physics boxes.
 front=-k if north else k
 h=.07+4*f
 def panel(c,u,v,z,w,d,height,collide=False):
  (solid if collide else B)(c,k*u,cy+front*v,h+z,w,d,height)
 def endwall(lo,hi):
  u=(lo+hi)/2
  panel(white,u,4.09,1.99,hi-lo,.20,3.98,True)
  for face in [-1,1]:
   panel('d8dcd5',u,4.09+face*.112,.625,hi-lo,.024,1.25)
   panel('44494b',u,4.09+face*.132,.075,hi-lo,.027,.15)
   for j in (1,2,3,4):panel('b4b7b5',u,4.09+face*.128,j*.31,hi-lo,.012,.011)
   for j in range(1,ceil((hi-lo)/.8)):
    panel('b4b7b5',lo+.8*j,4.09+face*.127,.676,.009,.01,1.11)
 if f<3:
  place('StairE','Stair_'+code,k*62.5,cy-front*62.5,h,front*pi/2)
 else:B(floor,k*62.5,cy,15.87,8.2,5,.216)
 # Rotated around the stair centre. Keep the landing and through aisle clear.
 for sign in Y:
  panel(white,62.5,sign*2.50,1.99,8.2,.20,3.98,True)
  for face in Y:
   panel('d8dcd5',62.5,sign*2.5+face*.113,.63,8.2,.023,1.26)
   panel('44494b',62.5,sign*2.5+face*.132,.075,8.2,.021,.15)
 panel(white,62.5+k*front*4.05,0,1.99,.11,4.81,3.98,True)
 if north:endwall(52.42,60)
 else:
  # Door edge and frame share the stair wall. Leaf swings into the room.
  endwall(52.42,58.54)
  endwall(59.80,60.)
  panel(white,59.17,4.09,3.16,1.26,.2,1.66,True)
  for u in (58.506,59.834):panel(blue,u,4.09,1.177,.082,.272,2.354)
  panel(blue,59.17,4.09,2.365,1.412,.272,.086)
  place('Door','Door_Landing_'+code,k*59.785,cy+front*4.09,h,pi if k>0 else 0)
 # Close the rear of the side room, including where there is a projecting bay.
 panel(white,56.16,-4.055,1.99,7.52,.11,3.98,True)
 # Flush light over the turn belongs to the underside of the next landing.
 if f>0:
  pole('fffde9',(k*62.5+front*2.81,cy,h+1.648),(k*62.5+front*2.81,cy,h+1.768),.188,18)
 # Guard only the unused half on the first/last storey.
 if f in (0,3):
  u=62.5-front*k*4.085
  v=1.24 if f==0 else -1.24
  panel('56372f',u,v,1.039,.092,2.38,.082)
  for j in range(14):panel('31363c',u,v-1.146+.1763*j,.508,.041,.037,1.016)
  col(k*u,cy+front*v,h+.53,.095,2.4,1.06)
 for v in (5.92,):
  pole('fffde9',(k*62.5,cy+front*v,h+3.638),(k*62.5,cy+front*v,h+3.745),.215,18)
  pole(iron,(k*62.5,cy+front*v,h+3.70),(k*62.5,cy+front*v,h+3.759),.24,18)

# The original scene IDs also key door animations, tests and baked mesh groups.
SCHOOL_TITLES={'A':('1','崇文'),'C':('2','尚德'),'D':('3','砺志'),'B':('4','慕远')}
begin('ExitLeaf')
B('7b909f',.61,0,1.17,1.12,.028,2.19)
for u in (.032,1.188):B('273341',u,0,1.17,.064,.088,2.34)
for z in (.075,2.292):B('273341',.61,0,z,1.16,.088,.092)
for face in Y:
 B('a33633',.61,.019*face,1.19,1.1,.007,.082)
 B(pewter,1.071,.115*face,1.19,.036,.036,.69)
 for z in (.91,1.47):B(pewter,1.071,.064*face,z,.032,.113,.032)
finish()
def school(name,k,y):
 global zone
 number,title=SCHOOL_TITLES[name]
 zone=name+'_Frame'
 for side,cy in enumerate([y,y+53]):
  d=1;a=0
  roofline(k*100.25,cy,96.5,16.42,16)
  # Flush service hatches, transverse bands, parapet caps and vent stacks.
  for u in range(55,148,6):
   B('888c8f',u*k,cy,16.108,.17,16.08,.018)
   for v in (-5.8,5.8):
    pole(pewter,(u*k,cy+v,16.1),(u*k,cy+v,16.62),.092,6)
    pole(white,(u*k,cy+v,16.62),(u*k,cy+v,16.705),.14,6)
  for v in [-8.1,8.1]:B('b4bac0',100.25*k,cy+v,16.679,96.65,.32,.095)
  B(ash,k*62.5,cy,17.19,8.75,5.66,2.36)
  B(pewter,k*62.5,cy,18.444,9.06,5.95,.186)
  B('959699',k*62.5,cy+2.87,17.28,1.57,.15,2.16)
  B('384653',k*62.5,cy+2.96,17.68,1.15,.06,.63)
  for h in range(12):B('676b70',k*62.5,cy+3.001,17.43+h*.047,1.15,.041,.021)
  for t in range(9):B('505861',k*(78+8*t),cy+7.31,16.447,.21,.24,.67)
  if cy==209:
   B(gray,k*52.04,cy-1.8925,8.04,.67,12.585,16.08)
   B(gray,k*52.04,cy+7.6425,8.04,.67,1.085,16.08)
   B(gray,k*52.04,cy+5.75,12.04,.67,2.7,8.08)
  else:B(gray,k*52.04,cy,8.04,.67,16.37,16.08)
  if y==52 and side==0:
   for u in [86,100,114,128]:
    for dx in [-1.6,0,1.6]:
     xx=(u+dx)*k
     B(line,xx,cy+.4,16.76,1.26,1.7,1.28)
     B(dark,xx,cy-.46,16.76,1.1,.046,.95)
     for i in range(7):B(pewter,xx,cy-.51,16.35+i*.135,1.1,.079,.032)
     pole('69737b',(xx,cy+.4,17.4),(xx,cy+.4,17.48),.47,16)
    B(white,k*u,cy+1.43,16.42,6.13,.21,.26)
  open_gallery(k,cy)
  # Projecting red screen, recessed glazing, stair panels.
  # Two red screens face the plaza, with a narrow light on either side.
  if cy==209:
   B('263544',k*51.62,cy-1.45,8.1,.24,11.7,14.6)
   B('263544',k*51.62,cy+5.85,11.7,.24,2.9,7.4)
  else:B('263544',k*51.62,cy,8.1,.24,14.6,14.6)
  grille(k*51.08,cy,8.12,7.85,14.1,'b6392b',pi/2,8)
  for sign in Y:
   for u in (4.17,7.32):
    B(dark,k*51.35,cy+sign*u,8,.85,.54,16)
   for f in range(4):
    v=cy+sign*5.75
    if cy==209 and sign==1 and f<2:
     # Paired portals immediately beside the stair phones. North face
     # uses the same jambs, head and paving on both floors.
     h=.07+4*f
     for j in Y:
      solid('273341',k*51.86,v+1.299*j,h+1.55,1.19,.102,3.1)
      B(pewter,k*51.23,v+1.299*j,h+1.55,.095,.106,3.1)
     solid(ash,k*51.88,v,h+3.49,1.19,2.70,.78)
     B(white,k*51.89,v,h+3.087,1.21,2.48,.028)
     B('fffde9',k*51.85,v,h+3.062,.13,1.02,.032)
     B('273341',k*51.27,v,h+3.17,.11,2.6,.16)
     continue
    B(glass,k*51.42,v,2.19+f*4,.08,2.44,2.41)
    B('e6e7df',k*51.39,v,.67+f*4,.14,2.39,1.23)
    B(iron,k*51.29,v,2.3+f*4,.09,.092,2.43)
    B(iron,k*51.29,v,2.86+f*4,.09,2.46,.077)
   grille(k*50.94,cy+sign*7.4,8,.78,14.8,copper,pi/2,2)
  B(dark,k*51.33,cy,15.63,.87,16,1.08)
  for m in range(6):
   u=(class_edge+pitch*m)*k
   if m in (0,5):
    trim=k*132.66 if m==5 else u
    B(dark,trim,cy+8.345,8,.69,.3,15.98)
    grille(trim,cy+8.53,8,.61,15.33,'be4e36',0,2)
  # South elevation, drone at 8.5 s. The six terracotta fins bound
  # alternating wide and narrow groups independently of the room partitions.
  for i in range(17):
   u=k*(class_edge+(stair_edge-class_edge)*i/16)
   fin=i in (0,4,6,10,12,16)
   B(dark,u,cy-8.38,8,1.48 if fin else .51,.44,16)
   if fin:grille(u,cy-8.68,8.04,1.19,15.17,copper,0,2)
  B(ash,k*103.25,cy-8.42,15.74,60.7,.64,.84)
  # Two service windows and the drink-room window finish the row.
  for u in (135.75,140.98,146.02):
   for level in range(4):
    h=4*level
    B('293746',k*u,cy-8.19,h+2,3.19,.13,4)
    B(glass,k*u,cy-8.285,h+2.22,2.82,.076,2.29)
    B('e7e7e1',k*u,cy-8.31,h+.64,2.82,.11,1.18)
    B(iron,k*u,cy-8.36,h+2.23,.064,.10,2.34)
    B(iron,k*u,cy-8.36,h+2.76,2.88,.10,.068)
    B(pewter,k*u,cy-8.4,h+1.18,3.07,.26,.08)
  # A low entry canopy and two mullioned bays beside the screened stair.
  for j in Y:
   B(copper,69*k+3.44*j,cy-8.67,1.86,.40,1.43,3.72)
   B('db7d58',69*k+3.44*j,cy-9.41,1.86,.09,.094,3.72)
  B(ash,69*k,cy-8.85,3.91,7.36,1.99,.29)
  for j in range(4):
   grille(62.5*k,cy-8.50,2+j*4,4.38,3.34,'b94432',0,6)
  for u in (52.13,56,59.94,65.04):
   B(dark,k*u,cy-8.19,8,.34,.57,16)
  B(dark,k*58.55,cy-8.25,15.82,13.4,.62,.79)
  B(cream,k*56,cy-8.54,13.97,1.38,.19,2.89)
  txt(title[0]+'\n'+title[1],copper,k*56,cy-8.675,13.97,.85,a)
  if side:north_return(k,cy)
  else:
   for u in (66.8,71.2):B(dark,k*u,cy+8.02,8,.31,.22,16)
   for f in range(4):B(ash,k*69,cy+8.035,3.8+f*4,4.17,.23,.44)
  # End wall stops at the corridor. Each landing looks out across the courts.
  solid(dark,k*148.51,cy-1.95,8.02,.22,12.1,16.04)
  # Field elevation (13–14 s): solid gable, pale gallery sills, dark stair.
  for j in (4.04,7.99,13.69):B(dark,k*148.64,cy+j,8,.32,.46,16)
  for h in (.36,4,8,12,15.85):
   B('30363a',k*148.64,cy-1.97,h,.045,11.98,.034)
  for u in (-7.64,3.72):B('454a50',k*148.67,cy+u,8,.13,.18,16)
  B(ash,k*148.63,cy+11.02,15.93,.28,6.19,.62)
  col(k*148.51,cy+6,10.02,.22,4,12.04)
  # The two hinged panels have their own moving bodies in Godot.
  for sign in Y:
   place('ExitLeaf','ExitGlass_'+name+str(side)+('_L' if sign==1 else '_R'),k*148.51,cy+6+sign*1.22,.07,-sign*pi/2)
   solid('7b909f',k*148.51,cy+6+sign*1.61,1.24,.035,.78,2.34)
   for dv in (1.26,1.93):B('273341',k*148.51,cy+6+sign*dv,1.24,.16,.082,2.34)
  solid('273341',k*148.51,cy+6,2.46,.18,4,.10)
  solid('7b909f',k*148.51,cy+6,2.95,.03,4,.88)
  for dv in (-1.26,0,1.26):B('273341',k*148.51,cy+6+dv,2.95,.16,.073,.88)
  solid(white,k*148.51,cy+6,3.71,.29,4,.64)
  B(pave,k*149.98,cy+6,.058,3.17,3.86,.043)
  for f in range(4):
   z=.07+4*f
   if f==0:continue
   B(white,k*148.51,cy+6,z+.50,.29,3.65,1.)
   B('e6e7e3',k*148.51,cy+6,z+3.67,.31,3.65,.66)
   B('deded3',k*148.43,cy+6,z+1.02,.49,3.68,.09)
   B('7b909f',k*148.49,cy+6,z+2.19,.018,3.66,2.3)
   for j in range(5):B('273341',k*148.51,cy+4.18+j*.91,z+2.19,.19,.071,2.33)
   for h in [1.06,2.67,3.33]:B('273341',k*148.51,cy+6,z+h,.19,3.68,.075)
   for j in (-1,1):B(gray,k*148.51,cy+6+j*1.92,z+2,.32,.19,4)
  end_x=k*143.5
  outer_tower(end_x,cy,side,k)
  for f in range(4):
   z=.07+4*f
   code=name+('_S' if not side else '_N')+str(f+1)
   place('FoyerE' if k>0 else 'Foyer','Hall_'+code,0,cy,z,pi if k==-1 else 0)
   if cy!=209 or f>=2:lobby_face(cy+5.75,z,2.7,k)
   # Reuse the full wall/window bays at the former bridge position.
   for wall in ('NorthWall','SouthWall'):
    if side and wall=='NorthWall':continue
    place(wall+('E' if k>0 else ''),wall+'_'+code,0,cy,z,pi if k==-1 else 0)
   if f>0:
    for side_y in Y:
     if cy==209 and side_y==1:continue
     # Open the guarded bay directly over the courtyard entrance on level two.
     if f==1 and (cy,side_y) in [(105,1),(156,-1)]:
      edge=cy+side_y*7.89
      for jamb in [67.03,70.97]:
       B(dark,k*jamb,edge,z+1.69,.15,.32,3.38)
      B(dark,k*69,edge,z+3.55,4.09,.32,.42)
      continue
     inner=side_y==(1-2*side)
     if inner:
      # Keep the part of the corridor that meets the lobby passable.
      for sidepost in [68.3,70.83]:B(iron,k*sidepost,cy+side_y*7.869,z+1.59,.08,.19,3.18)
      B(iron,k*69.54,cy+side_y*7.869,z+3.2,3.15,.19,.13)
      continue
     uw=69.54 if inner else 69.0
     width=3.13 if inner else 4.12
     vy=cy+side_y*7.869
     solid(white,k*uw,vy,z+.492,width,.224,.984)
     if side_y==1:continue
     B(iron,k*uw,vy,z+1.01,width,.24,.072)
     for j in range(5):B(iron,k*(uw+width*(j/4-.5)),vy,z+2.38,.056,.167,2.69)
     for sz in [2.62,3.62]:B(iron,k*uw,vy,z+sz,width,.16,.074)
   lobby_stair(k,cy,side,f,code)
   if not f:
    B(floor,k*62.5,cy,.012,8.2,5,.11)
    previous=zone;zone='SchoolSigns_'+name
    B(copper,k*69,cy-8.48,3.433,7.54,1.06,.647)
    txt(number+' 号 楼   '+title+' 楼',white,k*69,cy-9.06,3.435,.414)
    zone=previous
   place('WaterRoom','WaterRoom_'+code,k*135.75,cy,z,a)
   txt('饮 水 间',white,k*135.75,cy+4.183,z+3.12,.25,pi)
   place('WC','WC_'+code,k*143.5,cy,z,a)
   if f<3:place('CrossFlightE' if k>0 else 'CrossFlightW','EndStair_'+code,end_x,cy+midline,z,-pi/2)
   if f in (0,3):
    # Guard the unused flight on the first and last floor, across its width.
    rx=end_x+k*start
    ry=cy+midline+(1.36 if f==0 else -1.36)
    solid('353a3e',rx,ry,z+1.044,.095,2.54,.087)
    col(rx,ry,z+.5,.095,2.54,1)
    for j in range(4):B('353a3e',rx,ry-1.2+.8*j,z+.5,.044,.044,1)
    for h in [.25,.5,.75]:B('353a3e',rx,ry,z+h,.032,2.45,.032)
   # Double-sided floor plate, facing the classroom approach.
   px=end_x-3.9*k
   for dy in [-.50,.50]:B('353a3e',px,cy+8.94+dy,z+3.68,.024,.024,.30)
   B('983230',px,cy+8.94,z+3.34,.076,1.28,.40)
   for face in (-1,1):txt('一二三四'[f]+'  层',white,px+.045*face,cy+8.94,z+3.34,.285,face*pi/2).data.extrude=.006
   for sign in Y:txt('男 卫' if sign<0 else '女 卫',white,k*143.5+sign*d*3.54,cy+d*4.205,z+2.69,.257,a+pi)
   for num in range(5):
    cx=k*(class_edge+pitch*(num+.5))
    tag=code+'0'+str(num+1)
    place('Class','Room_'+tag,cx,cy,z,a)
    # Access at either end of the gallery only. The middle bay has a
    # continuous sill, glazing and matching collision on every floor.
    place('PorchWindow' if num in (1,3) else 'HallWindow','Bay_'+tag,cx,cy,z,a)
    instances['Furnishing'].append(('Fitout_'+tag,cx,cy,z,a))
    for door,off in [('F',-5.74),('R',4.54)]:
     place('Door','Door_'+tag+door,cx+(off+.61)*bay_scale*d-.61*d,cy+d*4,z,a)
    B(blue,cx-4.01*bay_scale*d,cy+4.161*d,z+2.61,.781,.103,.326)
    plate=txt(number+'-'+str(100*(f+1)+num+1+side*5),cream,cx-4.01*bay_scale*d,cy+4.231*d,z+2.61,.189,pi+a)
    plate.name='Plaque_'+tag
    txt('目\n标\n引\n领\n方\n向','ffda66',cx+2.728*bay_scale,cy+4.27,z+1.546,.144,pi)
    if f<2:
     txt('崇文 尚德          砺志 慕远','9e3023',cx-6.214*bay_scale,cy-2,z+2.986,.421,pi/2)
     txt('班 级 公 示 栏',cream,cx-3.21*bay_scale,cy+4.259,z+1.319,.121,pi)
     txt('消防栓',white,cx+3.99*bay_scale,cy+4.39,z+1.265,.137,pi)
     txt('今日有心苦勤奋  明朝一举步青云',white,cx-.221*bay_scale*d,cy+6*d,z+3.51,.177,-pi/2+a)
     txt('今日有心苦勤奋  明朝一举步青云',white,cx+.221*bay_scale*d,cy+6*d,z+3.51,.177,pi/2+a)
    else:B('484b51',cx,cy-d*8.31,z+3.57,pitch-.02,.21,.271)
  for r in [54.07,57.97]:
   for j in range(4):
    z=4*j
    B('263544',k*r,cy-8.049,z+2.21,3.56,.11,2.51)
    for off in (-1.14,0,1.14):
     B(glass,k*(r+off),cy-8.119,z+2.21,1.066,.037,2.36)
    for off in (-1.71,-.57,.57,1.71):B(iron,k*(r+off),cy-8.16,z+2.21,.068,.14,2.46)
    B(iron,k*r,cy-8.16,z+2.81,3.48,.15,.082)
    B(pewter,k*r,cy-8.23,z+.96,3.58,.42,.095)
 # The short connector is on the plaza side. The two long classroom bars open out towards the track.
 cy=y+26.5
 # The main hall occupies the short middle bar only. Leave the two
 # classroom wings, stair kits and the upper courtyard loggias intact.
 for sign in Y:
  solid(ash,k*58,cy+sign*11.95,8,12,13.10,16)
 solid(ash,k*58,cy,11.98,12,10.8,8.04)
 solid(floor,k*57.55,cy,-.03,12.90,10.8,.2)
 # Full double-height hall. The only second-floor slab is behind the rail.
 for sign in Y:
  for h in (0,4):
   v=cy+sign*5.32
   B(white,k*58,v,h+1.99,12,.135,3.84)
   B('d8dedf',k*58,v-sign*.08,h+.735,12,.038,1.33)
   B('777979',k*58,v-sign*.10,h+.108,12,.038,.083)
   for u in [53.2,58.5,63.22]:
    B(white,k*u,v-sign*.16,h+1.98,.43,.34,3.82)
    B('d8dedf',k*u,v-sign*.18,h+.736,.45,.355,1.33)
   if h:
    for u in [53.4,58.5,63.1]:
     pole('fffde9',(k*u,cy+sign*3.65,h+3.77),(k*u,cy+sign*3.65,h+3.87),.219,20)
 # One continuous guard between the wall returns on the gallery edge.
 u=k*64.061
 col(u,cy,4.635,.118,10.63,1.13)
 B('644732',u,cy,5.173,.088,10.63,.072)
 for h in (4.17,5.067):B(iron,u,cy,h,.049,10.63,.042)
 for j in range(81):
  size=.052 if j%8==0 else .022
  B(iron,u,cy+10.54*(j/80-.5),4.599,size,size,1.066 if size>.04 else .917)
 B(white,k*64.012,cy,3.814,.22,10.8,.308)
 # Ground-level main entry remains. Floor two repeats the window rhythm
 # and centre screen of the upper storeys, with a real sill facing indoors.
 for sign in Y:
  solid(white,k*51.91,cy+sign*4.9,1.976,.213,1.0,3.81)
  for u in (51.51,51.85):B(iron,k*u,cy+sign*4.39,1.924,.15,.118,3.68)
 solid(white,k*52.03,cy,4.56,.23,10.8,1.02)
 solid(white,k*52.03,cy,7.644,.23,10.8,.79)
 B('deded3',k*52.07,cy,5.075,.41,10.8,.087)
 col(k*51.83,cy,6.16,.22,10.8,2.20)
 # drone12 and drone18: short central projection about 40% of 37 m.
 # Its slab and clear parapet setback follow the neighbouring long gallery.
 half=7.4
 shoulder=3.96
 outer=71+gallery_depth
 head=outer-.25
 mid=71+gallery_depth/2
 pitch_side=(18.5-half)/6
 roofline(61.5*k,cy,19,37,16,half)
 for f in range(4):
  z=.07+4*f
  solid(floor,67.5*k,cy,z-.094,7,37,.188)
  # Slim paired lights and white spandrels, six bays on either side.
  solid(floor,k*mid,cy,z-.094,gallery_depth,2*half,.188)
  B('eceae1',k*mid,cy,z+3.744,gallery_depth,2*half,.108)
  B(dark,k*head,cy,z+3.712,.61,2*half+.04,.61)
  for j in range(-3,4):
   v=cy+j*2.08
   B('707579',k*mid,v,z+.003,gallery_depth-.11,.013,.005)
   if j%2==0:
    pole(iron,(k*mid,v,z+3.63),(k*mid,v,z+3.7),.224,20)
    pole('fffde9',(k*mid,v,z+3.621),(k*mid,v,z+3.632),.182,20)
  for sign in Y:
   flank=cy+sign*(half+18.5)*.5
   col(70.91*k,flank,z+1.94,.38,18.5-half,3.88)
   for bay in range(6):
    v=cy+sign*(half+pitch_side*(bay+.5))
    B(dark,70.932*k,v,z+1.94,.34,pitch_side,3.88)
    B(glass,71.122*k,v,z+2.21,.065,1.28,2.36)
    B('edefe9',71.138*k,v,z+.508,.072,1.29,.977)
    B(dark,71.178*k,v,z+2.79,.09,1.32,.074)
    B(dark,71.178*k,v,z+1.92,.09,.059,1.76)
    B(pewter,71.184*k,v,z+1.016,.26,1.35,.066)
   # Columns frame the white horizontal panel and the two smaller returns.
   end=cy+sign*(half-.31)
   solid(dark,k*head,end,z+1.96,.62,.62,3.92)
   solid(dark,k*head,cy+sign*shoulder,z+1.96,.50,.52,3.92)
   v=cy+sign*5.50
   solid(ash,k*head,v,z+.53,.395,2.60,1.06)
   B(pewter,k*head,v,z+1.105,.52,2.62,.092)
   if f==0:grille(k*(head+.28),v,1.81,2.43,3.32,copper,pi/2,4)
   if f:
    edge=cy+sign*(half-.14)
    solid(dark,k*mid,edge,z+.521,gallery_depth,.28,1.042)
    B(iron,k*mid,edge,z+1.08,gallery_depth,.35,.09)
    B('d5d4ce',k*mid,cy+sign*shoulder,z+3.646,gallery_depth-.45,.24,.112)
  if f:
   solid('dfdeda',k*head,cy,z+.543,.395,7.46,1.086)
   B('dadbd5',k*(head-.207),cy,z+.531,.034,7.46,1.062)
   B('363c40',k*head,cy,z+1.104,.52,7.47,.091)
   B(pewter,k*head,cy,z+1.163,.472,7.47,.037)
   B('dfdeda',k*(head+.212),cy,z+.465,.05,7.44,1.252)
   B(ash,k*(head+.245),cy,z-.236,.087,7.46,.137)
  else:B(pave,k*(outer+1.14),cy,.053,2.4,7.46,.042)
  if f==3:
   solid(roof,k*mid,cy,16.04,gallery_depth,2*half,.22)
   B(roof,k*mid,cy,16.16,gallery_depth,2*half,.053)
   B(dark,k*head,cy,16.42,.64,2*half,.88)
   B(pewter,k*head,cy,16.884,.68,2*half+.05,.068)
   B(white,k*(head+.333),cy,16.42,.09,5.41,.54)
   for sign in Y:
    v=cy+sign*(half-.12)
    B(ash,k*mid,v,16.37,gallery_depth,.24,.61)
    B(pewter,k*mid,v,16.705,gallery_depth,.27,.06)
   for j in range(-2,3):B('8c8e8c',k*mid,cy+j*2.6,16.19,gallery_depth-.25,.071,.017)
  for j in range(7):
   v=cy+5.1*(j-3)
   if f<=1 and abs(v-cy)<7.5:continue
   for u in [64.08]:
    B(glass,u*k,v,z+2.05,.191,4.62,2.61)
    for dv in [-1,0,1]:B(dark,(u+(.117 if u>60 else -.117))*k,v+dv,z+2.05,.116,.081,2.63)
    B(dark,u*k,v,z+2.53,.307,4.62,.105)
  # The plaza view has four broad bays of individual lights, separated by
  # terracotta screens. Only the ground entrance interrupts the facade.
  for bay in range(4):
   for light in range(4):
    v=cy-18+bay*9+1.39+light*2.075
    if f==0 and abs(v-cy)<5.40:continue
    if f==1 and abs(v-cy)<5.40:
     B('7b909f',k*51.77,v,z+2.18,.026,1.76,2.33)
     for dv in (-.96,0,.96):B(iron,k*51.82,v+dv,z+2.13,.19,.077,2.5)
     B(iron,k*51.82,v,z+2.81,.19,1.99,.077)
     for height in (.49,3.61):B('efeee9',k*51.76,v,z+height,.22,1.99,1.01 if height<1 else .65)
     B('a5a5a2',k*51.61,v,z+1.01,.34,1.9,.087)
     continue
    B('263744',k*51.93,v,z+2.13,.23,1.97,2.62)
    B(glass,k*51.77,v,z+2.18,.12,1.76,2.33)
    B('283643',k*51.68,v,z+2.81,.08,1.8,.076)
    B('283643',k*51.68,v,z+1.92,.08,.064,1.76)
    B('efeee9',k*51.76,v,z+.49,.22,1.79,1.01)
    B('efeee9',k*51.76,v,z+3.61,.22,1.79,.65)
    B('a5a5a2',k*51.61,v,z+1.01,.34,1.9,.087)
  B(ash,k*51.67,cy,z+3.82,.58,37,.17)
 for j in range(5):
  v=cy+9*(j-2)
  if abs(v-cy)<3.1:
   for lo,hi in [(4.1,16)]:
    B(dark,51.55*k,v,(lo+hi)/2,.9,.97,hi-lo)
    grille(51.01*k,v,(lo+hi)/2,.86,hi-lo-.16,copper,pi/2,2)
  else:
   B(dark,51.55*k,v,8,.9,.97,16)
   grille(51.01*k,v,8,.86,14.93,copper,pi/2,2)
 B(ash,51.57*k,cy,15.86,1.06,37,1.02)
 # The two screened returns project past the centre elevation. The
 # glazed entrance surround is outside the existing cross-wing envelope.
 for sign in Y:
  v=cy+sign*17.86
  B(ash,51.28*k,v,8.63,1.06,2.75,17.26)
  B('eae8df',50.71*k,v,15.62,.10,2.34,2.34)
  txt(title[0]+'\n'+title[1],'904836',50.59*k,v,15.62,.99,-k*pi/2)
  grille(50.63*k,v,7.41,1.96,13.18,'a94535',pi/2,5)
  solid(copper,50.42*k,cy+sign*4.68,2.06,2.97,.46,4.12)
 B(copper,50.36*k,cy,3.72,3.13,9.82,.64)
 B('e1ded4',50.34*k,cy,3.36,3.02,9.02,.085)
 # Clear opening within the existing copper entrance surround.
 B(white,k*51.55,cy,3.62,.62,8.87,.52)
 B(pave,49.08*k,cy,.047,5.49,9.66,.054)
 for sign in Y:
  for j in range(7):solid(dark,70.8*k,cy+sign*(half+pitch_side*j),8,.426,.26,16)
def meeting_annex(k,y):
 # A single entry through the first landing. The opposite facade is closed.
 def box(c,u,v,z,w,d,h,hit=False):
  (solid if hit else B)(c,k*u,y+v,z,w,d,h)
 # Field and classroom edges align with the stair footprint.
 left,right=133.0,148.5
 south,north=14.26,25.2
 mid,v=(left+right)/2,(south+north)/2
 width,depth=right-left,north-south
 box(floor,mid,v,-.027,width,depth,.194,True)
 box('edeae2',mid,v,4.59,width,depth,.18)
 box(ash,mid,v,4.94,width,depth,.59,True)
 box(roof,mid,v,5.25,width,depth,.09)
 for u in [left+.13,right-.13]:box(ash,u,v,5.38,.24,depth,.33)
 box(ash,mid,north-.07,5.38,width,.28,.33)
 box(ash,mid,south+.12,4.31,width,.24,.62)
 for lo,hi in [(left,meeting_x-1.05),(meeting_x+1.05,148.01)]:
  box('ebdfd1',(lo+hi)/2,14.31,2.26,hi-lo,.08,4.45)
 box('ebdfd1',meeting_x,14.31,3.71,2.1,.08,1.58)
 box(ash,mid,north-.24,2.36,width,.45,4.61,True)
 box('e7dfd3',mid,north-.485,2.26,width,.054,4.43)
 box(ash,right-.23,v,2.36,.46,depth,4.65,True)
 box('ebdfd1',right-.49,v,2.26,.075,depth,4.45)
 box(ash,left+.24,v,2.36,.48,depth,4.65,True)
 box('895432',left+.51,v,2.24,.11,depth-.39,4.37)
 for w in [v-3.33,v,v+3.33]:
  box('283846',left-.04,w,2.27,.119,1.86,2.74)
  box(glass,left-.11,w,2.27,.031,1.68,2.52)
  box(dark,left-.16,w,2.27,.086,.056,2.63)
  box(dark,left-.16,w,2.92,.086,1.78,.075)
  box(pewter,left-.16,w,.9,.29,1.96,.096)
 for i in range(5):
  u=left+(i+.5)*width/5
  box('23333f',u,north,2.42,2.08,.08,2.61)
  box(glass,u,north+.06,2.42,1.89,.07,2.46)
  box(dark,u,north+.12,2.42,.064,.06,2.52)
  box(dark,u,north+.12,3.05,2.02,.06,.073)
  box(ash,u,north+.12,1.08,2.19,.38,.12)
 # Screen, table and two rows of chairs with a clear perimeter aisle.
 box('342f2b',left+.59,v,2.39,.19,5.84,2.92)
 box('263746',left+.697,v,2.39,.042,5.63,2.73)
 box('7f4f34',mid,v,.868,9.56,2.33,.141,True)
 box('b17b52',mid,v,.956,9.46,2.23,.043)
 box('46382f',mid,v,.989,8.08,.38,.032)
 for u in [mid-4.03,mid,mid+4.03]:box('6c422a',u,v,.446,.34,1.78,.76)
 for s in Y:
  col(k*mid,y+v+s*1.73,.53,9.3,.69,.92)
  for j in range(9):
   u=mid+(j-4)*1.04
   seat=v+s*1.73
   box('3b444c',u,seat,.552,.65,.64,.134)
   box('30353d',u,seat+s*.29,.871,.66,.116,.79)
   for side in Y:box(iron,u+.255*side,seat,.28,.055,.47,.491)
   box('393d40',u,v+s*.681,.991,.184,.133,.057)
   pole(dark,(k*u,y+v+s*.681,1.02),(k*u,y+v+s*.84,1.26),.014)
  for j in range(5):
   box('fffde9',mid+(j-2)*2.7,v+s*3.0,4.46,2.37,.47,.085)
 # Open column span, bonded into the low roof and the opposite classroom bar.
 box(ash,146.4,35.1,4.91,4.26,19.8,.68,True)
 box(roof,146.4,35.1,5.28,4.33,19.84,.1)
 for s in Y:
  box(dark,146.4+s*2.02,35.1,4.68,.26,19.8,.56)
  box(gray,146.4+s*2.02,35.1,5.395,.23,19.8,.18)
  for v in [25.62,31.14,38.02,44.49]:
   u=146.4+s*1.72
   box(ash,u,v,2.37,.77,.81,4.68,True)
   box(gray,u,v,.26,.86,.9,.42)
   box(dark,u,v,4.4,.84,.92,.26)
 for v in [28.38,34.58,41.255]:
  box('fff5da',146.4,v,4.51,.32,.68,.099)


# School pedestrians can enter from both sides of the lobby.
for k in Y:
 for row,y in enumerate([52,156]):
  name=('AC' if k==-1 else 'BD')[row]
  school(name,k,y)
  zone=name+'_Court'
  cy=y+26.5
  meeting_annex(k,y)
  # White stairwell spandrels on the inner court side.
  for f in range(4):
   for v in [-7,0,7]:
    if f<=1 and v==0:continue
    if f<=1:
     v=7.9 if v>0 else -7.9
    B('334657',64.31*k,cy+v,2.13+4*f,.16,5.0 if f<=1 else 6.8,2.68)
    B('ebece9',64.38*k,cy+v,.64+4*f,.19,5.02 if f<=1 else 6.82,1.12)
    for h in [-2,-1,0,1,2]:
     B(iron,64.47*k,cy+v+h,2.06+4*f,.14,.079,2.67)
  B('a4574b',k*105,y+26.5,.031,73,36,.067)
  for i in [-1,1]:
   B(pave,k*(105 if i==1 else 97),y+26.5+i*14,.068,72 if i==1 else 56,2,.04)
   for xx in [79,99,116,132] if i==1 else [79,99,116]:
    B(line,xx*k,y+26.5+i*10,.148,3.7,3.7,.28)
    B(lawn,xx*k,y+26.5+i*10,.31,3.5,3.5,.08)
    tree(xx*k,y+26.5+i*10,R(5,8))
  for i in range(3):bench(k*(86+i*10),y+26.5+13)
  for xx in range(78,143,8):tree(xx*k,y-13,R(5.7,8.5),'pink' if xx%3==1 else '')
  for xx in [75,96,122,138]:lamp(k*xx,y-10.3)
 zone='GardenLink_'+str(k)
 # Stadium edge: full-height open portal with a single deep head beam.
 x=k*146.4
 solid(ash,x,133.65,15.13,3.86,29.1,1.78)
 B('41454c',x,133.65,16.07,4.04,29.2,.16)
 for v in [120.1,125,137,147]:
  solid(ash,x,v,7.17,3.75,1.42,14.34)
  for edge in Y:
   B('4a4f55',x+edge*1.84,v,7.17,.126,1.49,14.34)
   for z in [4,8,12]:B(dark,x,v+edge*.715,z,3.76,.014,.026)
 # Plaza edge: walkable covered link. Keep both the deck and the path underneath unobstructed.
 solid(floor,k*69,130.5,3.86,4.22,35.46,.42)
 solid(ash,k*69,130.5,7.88,4.27,35.46,.5)
 posts=[113.4,119.1,124.8,130.5,136.2,141.9,147.6]
 for edge in Y:
  x=k*(69+edge*1.976)
  B(dark,x,130.5,3.78,.42,35.45,.65)
  B(dark,x,130.5,7.855,.46,35.45,.85)
  for i in range(8):B('333b44',x+k*edge*.233,130.5,7.51+i*.097,.017,35.45,.017)
  col(x,130.5,4.613,.084,35.24,1.09)
  for z in [4.19,5.17]:B('242b33',x,130.5,z,.075,35.22,.077)
  for i in range(208):B('30333a',x,113.09+i*.168,4.69,.034,.029,.974)
  for j,v in enumerate(posts):
   if j==3:
    solid(ash,x,v,5.8,.474,.518,3.59)
    continue
   solid(ash,x,v,3.9,.474,.518,7.8)
   pole('2b3239',(x+edge*k*.284,v,.16),(x+edge*k*.284,v,7.946),.055)
   B(white,x,v,8.34,.218,.218,.129)
  for v in (116.25,127.65,133.35,144.75):
   face=x+edge*k*.081
   for t in range(9):B('a64031',face,v+(t-4)*.6,5.83,.156,.078,3.27)
   for j in range(7):B('b54732',face,v,4.21+j*.54,.158,4.88,.079)
 for j in range(6):
  B(cream,k*69,116.25+j*5.7,7.59,.53,.23,.084)
  B('84898e',k*69,116.25+j*5.7,4.074,3.49,.025,.006)

 B('b88371',k*105,130.65,.033,118,5,.064)
 # The former link bay takes the two tree seats displaced by the entrance axis.
 for slot in range(63,156,7):
  x=57 if slot==70 else slot
  for j in Y:
   tree(k*x,130+8*j,R(4.7,8.5),'pink' if slot%5==0 else '')
   if slot%3!=0:hedge(k*x,130+4.5*j,5,1.3)
   if x<=140:
    for q in range(8):
     a=q*pi/4
     for radius in [1.36,1.54,1.72]:
      B(wood,k*x+radius*cos(a),130+8*j+radius*sin(a),.49,.16,.81*radius,.09,a)
     B(dark,k*x+1.54*cos(a),130+8*j+1.54*sin(a),.235,.53,.088,.46,a)
