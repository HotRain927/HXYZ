def stadium(x,y,stands):
 global zone
 zone='Athletics_'+('West' if stands else 'East')
 B('c6bea3',x,y,.052,101,191,.052)
 r0=36.5; L=(400-tau*36.8)/4
 for k in Y:
  B('bc5946',x+k*(r0+4.88),y,.082,9.76,2*L,.02)
  start=0 if k==1 else pi
  ring('bc5946',x,y+k*L,.092,r0,9.76,60,start,start+pi)
  for i in range(9):
   r=r0+i*1.22;ring(white,x,y+k*L,.107,r-.025,.05,60,start,start+pi)
   B(white,x+k*r,y,.1,.05,2*L,.014)
   if i<8:B(white,x+k*(r+.61),y+(31-i*2.4)*k,.104,1.22,.076,.017)
 for j in range(20):
  B(('598748','87aa55')[j%2],x,y+(j-9.5)*5.25,.086,68,5.25,.03)
 for k in Y:
  B(white,x+k*33.91,y,.11,.13,105,.019)
  B(white,x,y+52.43*k,.111,68,.14,.02)
  for w,d in [(40.32,16.5),(18.32,5.5)]:
   B(white,x,y+k*(52.5-d),.112,w,.14,.019)
   for i in Y:B(white,x+i*w/2,y+k*(52.5-d*.5),.112,.14,d,.02)
  ring(white,x,y+k*41.5,.125,9.1,.13,22,pi/2+k*pi-.929 if k==1 else pi/2-.929,pi/2+k*pi+.929 if k==1 else pi/2+.929)
  pole(white,(x,y+k*41.5,.1),(x,y+k*41.5,.129),.17,12)
  yy=y+52.5*k
  for i in Y:
   xx=x+i*3.66
   pole(white,(xx,yy,.09),(xx,yy,2.54),.065)
   col(xx,yy,1.29,.14,.14,2.54)
   pole(white,(xx,yy+1.94*k,.09),(xx,yy+.76*k,2.54),.043)
   for z in [.12,2.54]:pole(white,(xx,yy,z),(xx,yy+(.76 if z>1 else 1.94)*k,z),.046)
  pole(white,(x-3.66,yy,2.54),(x+3.66,yy,2.54),.066)
  for i in range(37):
   xx=x-3.66+i*7.32/36;pole(white,(xx,yy+1.94*k,.11),(xx,yy+.76*k,2.54),.01,4)
  for i in range(13):
   v=yy+(1.94-i*1.18/12)*k;z=.11+i*2.43/12
   pole(white,(x-3.66,v,z),(x+3.66,v,z),.01,4)
  for i in Y:
   xx=x+48*k;v=y+58*i
   pole(pewter,(xx,v,.07),(xx,v,20),.19,8,.112)
   col(xx,v,9.8,.33,.33,19.6)
   B(ash,xx,v,20,.38,3.62,1.06)
   for j in range(5):B(cream,xx-.2*k,v+(j-2)*.68,20,.12,.56,.79)
 B(white,x,y,.109,68,.13,.02)
 ring(white,x,y,.127,9.1,.13,60)
 pole(white,(x,y,.104),(x,y,.13),.17,12)
 if stands:
  zone='Grandstand'
  for i in range(15):
   for k in Y:
    B('afb3ac' if i%2==0 else 'c1beb4',x-50-i*.88,y+33*k,.22+.214*i,.88,44,.39+.428*i)
    for j in range(43):B('b06161' if j in (0,12,23,35) else ('63a9ca' if j<12 or 23<j<35 else '226358' if j<23 else 'd39e36'),x-50.02-i*.88,y+(12+j)*k,.52+.428*i,.82,.99,.22)
  for k in Y:col(x-56,y+33*k,3.31,13.5,44,6.47)
  solid(gray,x-56,y,3.99,12.8,22,7.9)
  B(glass,x-49.56,y,6.37,.19,21,2.22)
  B(red,x-49.03,y,4.5,2.23,22,.37)
  for j in range(9):
   yy=y-11+j*2.75
   B(gray,x-49.43,yy,6.32,.33,.23,2.55)
   pole(iron,(x-62,yy,11.94),(x-47,yy,11.94),.089)
   for i in range(12):
    pole(iron,(x-62+i*1.24,yy,11.94+i%2*.86),(x-62+(i+1)*1.24,yy,11.94+(i+1)%2*.86),.059)
   if j%4==0:pole(gray,(x-59,yy,7.8),(x-59,yy,12.75),.24)
  B('dbdbd1',x-54.6,y,12.87,15.8,23,.22)
  for j in range(13):
   xx=x-62+1.24*j
   for z in [11.94,12.76]:pole(iron,(xx,y-11,z),(xx,y+11,z),.061)
   for i in range(8):
    a=y-11+2.75*i
    pole(iron,(xx,a,11.94),(xx,a+1.375,12.76),.042)
    pole(iron,(xx,a+1.375,12.76),(xx,a+2.75,11.94),.042)
  for j in range(-4,5):
   yy=y+j*2.46
   B('1f3847',x-49.47,yy,1.74,.35,2.14,2.72)
   for u in (-1,0,1):B(pewter,x-49.26,yy+u,1.74,.13,.08,2.76)
   B(pewter,x-49.26,yy,2.46,.12,2.1,.08)
  B(white,x-48.26,y,3.41,2.66,23,.39)
  for k in Y:
   B(white,x-47.25,y+10.8*k,1.71,.49,.38,3.42)
   B(dark,x-63,y+k*33.1,7.03,.54,44.68,1.26)
   B('343d44',x-49.48,y+k*33.1,.53,.66,44.49,1.04)
   for yy in [12,24,47,55]:
    pole(pewter,(x-49.4,y+k*yy,1.21),(x-62.8,y+k*yy,7.79),.047)
    for j in range(8):pole(pewter,(x-49.4-j*1.88,y+k*yy,.42+j*.93),(x-49.4-j*1.88,y+k*yy,1.21+j*.93),.035)
   for i in range(7):
    a=(i+.5)*tau/7
    B('3c4147',x+48*k+.68*cos(a),y+58*k+.68*sin(a),20.24,.42,.49,.19,a)
    B('faf4dc',x+48*k+.68*cos(a),y+58*k+.68*sin(a),20.12,.37,.44,.05,a)
  for k in Y:
   start=0 if k==1 else pi
   ring('e3dfcc',x,y+k*L,.113,36.12,.36,128,start,start+pi)
   B('e3dfcc',x+k*36.30,y,.101,.36,2*L,.025)
   for j in range(198):
    a=start+(j+.5)*pi/198
    B('514d49',x+36.29*cos(a),y+k*L+36.29*sin(a),.12,.21,.31,.013,a)
   for j in range(147):B('514d49',x+k*36.3,y+(j-73)*.572,.12,.21,.31,.013)

  for k in Y:
   B('a93020',x-49.37,y+32*k,1.36,.16,34,1.39)
   txt('强 健 体 魄     追 求 卓 越',gold,x-49.25,y+32*k,1.37,.88,pi/2)
def court(x,y,basket):
 B('9eab94',x,y,.045,18.1,32,.045)
 B('9eab94' if basket else '578790',x,y,.067,15,28,.03)
 pole('ce715e',(x,y,.084),(x,y,.093),1.8,36)
 ring(white,x,y,.104,1.8,.085)
 for k in Y:
  B(white,x+7.43*k,y,.092,.104,28,.022);B(white,x,y+k*13.91,.092,15,.102,.022)
  if basket:
   ring(white,x,y+k*8.1,.104,1.79,.09)
   B('c86959',x,y+11*k,.088,4.9,5.7,.012)
   start=pi+.28 if k>0 else .28
   ring(white,x,y+12.45*k,.105,6.71,.074,42,start,start+pi-.56)
   for d in Y:B(white,x+d*6.481,y+12.26*k,.104,.067,3.47,.009)
   B(white,x,y+k*8.1,.101,4.9,.09,.018)
   for j in Y:B(white,x+j*2.45,y+k*11,.101,.08,5.86,.018)
   pole('26574d',(x,y+14.5*k,.07),(x,y+14.5*k,3.52),.1)
   pole('26574d',(x,y+14.5*k,3.45),(x,y+12.56*k,3.45),.077)
   B('215844',x,y+k*12.65,3.48,1.8,.13,1.06);B('9fb9ae',x,y+12.55*k,3.48,1.57,.09,.9)
   for side in Y:pole('215844',(x,y+14.5*k,2.72),(x+side*.79,y+12.68*k,3.8),.042)
   ring('f65123',x,y+12.23*k,3.11,.22,.046,18)
   col(x,y+14.5*k,1.64,.25,.25,3.2)
  else:
   pole(iron,(x+7.7*k,y,0),(x+7.7*k,y,2.54),.047)
   for z in range(9):pole(white,(x-7.7,y,1.54+z*.119),(x+7.7,y,1.54+z*.119),.012,4)
   for j in range(21):B(dark,x+k*j*.368,y,2,.014,.016,.94)
 B(white,x,y,.092,15,.102,.022)
for k in Y:
 west=k<0
 stadium(-302 if west else 318,162 if west else 113,west)
 zone='BallCourts_'+str(k)
 # 7160530224512240930, 12 s and 17–18 s. Count pairs of baskets, not red pads.
 cols=[187,205.4,223.8,242.2] if west else [190,210,230,250]
 rows=[74,109,152,187,222] if west else [35,70,105]
 pads=[249] if west else [148,174]
 B('9eab94',k*(214.7 if west else 224),159 if west else 112,.021,80 if west else 89,212 if west else 193,.033)
 for xx in cols:
  for yy in rows:court(k*xx,yy,True)
  for yy in pads:
   B('cb7863',k*xx,yy,.059,10,18,.03)
   for d in (-9,-3,0,3,9): B(white,k*xx,yy+d,.08,10,.066,.012)
   for r in Y:
    B(white,k*xx+4.95*r,yy,.08,.07,18,.012)
    pole('326056',(k*xx+5.45*r,yy,.07),(k*xx+5.45*r,yy,2.45),.052,7)
   B(line,k*xx,yy,2.33,10.93,.035,.061)
 for y in ([53,268] if west else [14]):
  for xx in range(182 if west else 192,240 if west else 260,8):tree(k*xx,y,R(5,9))
 for y in ([62,264] if west else [12,216]):
  for xx in range(256 if west else 270,374,9):
   # Keep the apron between the track and the gym clear (aerial 19.4 s).
   # Relocate the trees to the west lawn without re-seeding the other groves.
   if west and y==62 and 274<=xx<=337:
    i=(xx-274)//9
    tree(-345-9*(i%4),25+17*(i//4)+2*(i%2),R(5,9))
   elif west and y==62 and xx==265:tree(-268,56,R(5,9))
   else:tree(k*xx,y,R(5,9))
 for y in range(43,245 if west else 226,9):
  if not west and abs(y-130.5)>5 and y>201:tree(262,y,R(5,8))
 if west:
  route((-167,47),(-251,47),6)
  route((-251,47),(-271,69),6,.027)
  route((-271,69),(-382,69),6,.029)
 if not west:
  # Complete the edge of the games area and join both ends to through streets.
  B('9eab94',224,227,.025,86,3,.046)
  for xx in (188,222,254):
   paving(xx,230,xx,218,2.8,marble,.077)
  for xx in range(183,380,9):
   if min(abs(xx-c) for c in (188,221,254,278,332))<5:continue
   tree(xx,226,7.4+.7*sin(xx),'',False)
   hedge(xx,226,6.7,1.45,.68)
  for xx in (221,332):
   paving(xx,237,xx,east_court_y-35,3.8,marble,.073)
   for j in range(-3,4):B('e2dfd6',xx+j*.59,232,.064,.32,6.6,.009)
  B('9eab94',224,216,.024,86,26,.046)
  for j in range(2):
   x=197+j*32
   for h in range(5):B(wood,x+h*4,204,1.54,.14,.16,2.95)
   B('739090',x+8,204,2.84,16.19,.12,.13)
 # The pedestrian cross-axis runs through a gap between courts.
 B(pave,k*(248 if west else 267)/2+k*19,130.5,.04,(248 if west else 267)-38,5.5,.058)
 for j in Y:B('a67255',k*(248 if west else 267)/2+k*19,130.5+j*2.84,.042,(248 if west else 267)-38,.17,.059)
# Blue table row along the north end of the east running track.
B('8a9298',317,221,.022,85,7,.051)
for j in range(15):
 x=279+j*5.3
 B('3e72b3',x,221,.825,1.525,2.74,.087)
 B(white,x,221,.879,.022,2.72,.014)
 B('203b57',x,221,.946,1.8,.025,.16)
 for k in Y:B('305685',x,221+k*.95,.415,1.17,.15,.746)
 col(x,221,.455,1.51,2.74,.8)
zone='Qingshui_Garden'

def pond(x,y):
 N=72
 def uv(t,k=1):
  a=1+.087*sin(3*t)+.033*cos(6*t)
  return x+39*a*k*cos(t),y+(16 if sin(t)>0 else 22.4)*a*k*sin(t)
 mesh(water,[(x,y,.033)]+[(*uv(i*tau/N),.033) for i in range(N)],[(0,i+1,1+(i+1)%N) for i in range(N)])
 for i in range(N):
  a=i*tau/N;xx,yy=uv(a)
  if yy<225.4:continue
  # Clear both landings of stones and flower stalks.
  if near_bridge(xx,yy,3.65):continue
  if i%2==0:
   r=R(.4,1.18)
   rx,ry=xx,yy
   if xx>-96 and yy>249:
    # Keep the full boulder on the water side of the gallery curb.
    px,py,ang=min((gallery_arc(t/120,-2.16) for t in range(121)),key=lambda q:hypot(q[0]-rx,q[1]-ry))
    extra=max(0,r+.24-(rx-px)*sin(ang)+(ry-py)*cos(ang))
    rx+=extra*sin(ang)
    ry-=extra*cos(ang)
   ball(random.choice(['797465','a4907c','b3a99b']),rx,ry,.2,r,.84*r,.84*r,7)
  if i%5==0:
   xx,yy=uv(a,.84)
   for j in range(10):
    u,v=xx+R(-2,2),yy+R(-1.2,1.2)
    if near_bridge(u,v,2.7):continue
    pole(random.choice(['397049','457447','7ea24d']),(u,v,.076),(u,v,R(.12,.26)),R(.15,.34),7)
    if j%4==0:
     pole('557c44',(u,v,.12),(u,v,.57),.016,5)
     for k in range(5):
      ball('faacba',u+.079*cos(k*1.257),v+.079*sin(k*1.257),.61,.078,.078,.121,5)
     ball(gold,u,v,.655,.06,.06,.066,6)
  if i in [4,33,38,42,66]:
   xx,yy=uv(a,1.14)
   if not near_bridge(xx,yy,4.1) and abs(xx+141)>3 and yy>233:tree(xx,yy,R(5.5,9),'willow' if i==38 else 'pink')
  u,v=uv(a,.99);d,e=uv(a+tau/N,.99)
  if not near_bridge((u+d)/2,(v+e)/2,4.2):col((u+d)/2,(v+e)/2,.44,hypot(d-u,e-v)+.15,.54,.85,atan2(e-v,d-u))
zone='EastGrove'
B(pave,97,252,.035,97,51,.06)
# South is toward the classrooms. The two north/south walks at x=78
# and 114 now have 6 m on either side to the adjacent planter centres.
grove_centres=[]
# Clear each 4.2 m crosspath plus the 2.24 m bench depth on the path axis.
# The southern crossing meets the dorm facade. The northern one turns
# onto the dorm street. Keep the thresholds and the asphalt markings.
for crossing in (250,271):
 B(pave,174.07,crossing,.051,3.76,2.65,.032)
B(pave,174.07,273.50,.051,3.76,2.35,.032)
for row,y in enumerate([232.75,244.75,255.25,268.4]):
 for j in range(7):
  xx=60+j*12
  grove_centres.append([xx,y])
  tree(xx,y,R(5.2,8.8),'pink' if (j+row)%5==1 else '')
  pole(marble,(xx,y,.052),(xx,y,.285),1.83,8)
  pole('6e7941',(xx,y,.281),(xx,y,.305),1.71,8)
  # Repeat the same octagonal bench on every planter.
  for i in range(8):
   a=tau*(i+.5)/8
   for r in [1.78,1.915,2.05,2.185]:
    B(wood,xx+r*cos(a),y+r*sin(a),.531,.117,r*.82,.084,a)
   for dr in [-.48,.48]:
    B(iron,xx+cos(a)*2-sin(a)*dr,y+sin(a)*2+cos(a)*dr,.27,.4,.087,.48,a)
  for i in range(4):col(xx,y,.3,4.45,1.84,.52,i*pi/4)
(G/'grove_centres.json').write_text(json.dumps(grove_centres),encoding='utf-8')

# A single continuous strip from the gallery crossing to the existing eastern
# road. Taper only between junctions. The junction at x=167 is flush and open.
zone='DiningRoad'
sections=[(40,274,280),(126,274,280),(141,274.5,281.5),(172,274.5,281.5),(194,273.5,282.5)]
def dining_strip(c,z,a,b):
 vs=[]
 for x,lo,hi in sections:
  vs.extend([(x,a(lo,hi),z),(x,b(lo,hi),z)])
 mesh(c,vs,[(i,i+2,i+3,i+1) for i in range(0,len(vs)-2,2)])
dining_strip(asphalt,.092,lambda l,h:l,lambda l,h:h)
# Keep both crossing mouths clear of edging and connect the entrance aprons.
# The continuous apron is built with the west court paths.
for x0,x1,lo,hi in [(46,75.85,274,280),(80.15,111.85,274,280),(116.15,126,274,280),(126,141,274,280),(141,162,274.5,281.5)]:
 for side in [0,1]:
  y0=hi if side else lo
  y1=y0+((1.5 if side else .5) if x0==126 else 0)
  off=.10 if side else -.10
  mesh('88847b',[(x0,y0+off-.10,.094),(x1,y1+off-.10,.094),(x1,y1+off+.10,.094),(x0,y0+off+.10,.094)],[(0,1,2,3)])
# Raised by millimetres so the markings remain legible on wet pavement.
for x in [78,114]:
 for i in range(-3,4):
  B('d9cec1',x+i*.57,277,.097,.32,5.36,.01)
zone='GardenSculpture'
solid(dark,78,38,.29,13,1.75,.53)
for i in range(6):
 B(white,73+i*.5,38,1.68,.47,.71,2.33)
 for z in [.77,2.49]:B(gold,73+i*.5,38,z,.5,.75,.13)
for j,tx in enumerate(['尽最大努力','留最小遗憾']):
 txt(tx,'cb301a',80+.64*j,37.65,2.35-1.01*j,1.19).data.extrude=.15
for i in range(2):B(iron,80.26+i,38.16,1.46,.081,.11,1.92)
hedge(78,36.6,15,.71,.67)
solid(marble,-75,38,.62,1.99,1.69,1.2)
B(line,-75,38,1.24,2.36,1.93,.12)
B(red,-75,38,2.02,1.84,.18,1.61)
B(white,-75,37.89,2.01,1.7,.086,1.47)
pole('bd3f2c',(-75,37.8,2.05),(-75,37.867,2.05),.64,32)
ball(white,-75,37.695,2.088,.38,.17,.35,16)
pole(white,(-75,37.61,2.14),(-76,37.6,2.47),.103,9,.066)
txt('正 道 致 远',red,-75,37.12,.78,.298)
for k in Y:
 for j in range(12):
  xx=k*(55+j*8);tree(xx,21,R(5,9),'gold' if j%4==0 else '')
  # The southwest footpath bends north through the old line of seats.
  setback={-127:17.52,-119:19.14,-111:19.24,-103:18.65,-95:17.28,-71:16.7,-63:19.75,-55:20.12}
  hedge(xx,setback.get(xx,16),6.6,1.3)
  if j%2==0:
   if xx in (-119,-103,-55):
    sy=setback[xx]-1.56
    bx=-79 if xx==-55 else xx
    if xx==-55:sy=14
    bench(bx,sy)
    B(pave,bx,sy-.39,.036,3.02,2.51,.046)
   else:bench(xx,14)
for xx in [-367,-325,-283,-241]:
 for x in (xx,xx+17):
  h=R(39,52)
  B('ddd7c9',x,-82,h/2,16,17,h)
  B('9e7560',x,-82,h-3,16.3,17.3,7)
  B(dark,x,-82,h+.66,17.2,18.2,.45)
  for j in range(1,int(h/3.25)):
   for i in [-5,0,5]:B(glass,x+i,-73.4,3.25*j,2.07,.39,1.55)
zone='LotusWater'
pond(-93,250)
for j in range(6900):
 x=R(-130,-56);y=R(235,265)
 if ((x+93)/35)**2+((y-250)/13)**2>1 or near_bridge(x,y,2.86):continue
 # Airy eastern reach, densely packed foliage towards the west.
 if x<-114 and R(0,1)<.88:continue
 r=R(.212,.493);z=R(.057,.136)
 mesh(random.choice(['397a47','529344','407448','5c9a42','699e38'] if ((x+93)/34)**2+((y-250)/11)**2<.74 else ['769c4b','67a043','83ae52']),[(x,y,z)]+[(x+r*cos(t),y+r*.87*sin(t),z+R(.014,.084)) for t in [i*.501+j for i in range(13)]],[(0,i+1,i+2) for i in range(12)])
 if j%397==0:
  pole('4b793e',(x,y,.08),(x,y,.57),.017,5)
  for k in range(8):
   u=k*tau/8
   pole('f899b0' if k%2==0 else 'ffe3dd',(x,y,.54),(x+.17*cos(u),y+.17*sin(u),.709+.078*(k%2)),.105,5,.021)
  ball(gold,x,y,.671,.082,.082,.08,6)
