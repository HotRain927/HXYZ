# Northern residential pairs, secondary roads, dining halls and second-floor circulation.
zone='ResidenceLinks'
for k in Y:
 for j,u in enumerate([221,332]):
  x=k*u; y=dorm_axis(k)
  for i in range(2):
   wing('Residence_'+('W' if k<0 else 'E')+str(2*j+i+1),x,y+(i*48-24),18,6,0,'dorm')
  zone='ResidenceGallery_'+str(k)+'_'+str(j)
  xx=x-k*29
  B(gray,xx,y,6.02,4.1,32,.43)
  B(ash,xx,y,3.98,4.25,32,.38)
  for side in Y:
   B(ash,xx+side*1.97,y,4.47,.19,32,1)
   for i in range(2):
    solid(gray,xx+side*1.87,y-8+i*16,3,.34,.46,6)
  for v in [y-24,y+24]:
   for t in range(-7,8):
    if t%3==0:
     for k2 in Y:
      B(dark,x+t*5,v+8.92*k2,12,1.22,.25,24)
      grille(x+t*5,v+9.11*k2,20,1.11,7.39,'b2533e',0,2)
      grille(x+t*5,v+9.11*k2,8,1.11,15.38,'858a8f',0,2)
    for level in [24.64]:
     B(line,x+t*5,v+5,level,1.04,.91,.93)
     B('646c70',x+t*5,v+4.533,level,.74,.04,.71)
   for sign in Y:
    B('d6dbdb',x+sign*45.35,v,12,.19,1.37,23.8)
    for t in [-1,1]:B(gray,x+sign*45.32,v+5.57*t,12,.34,.28,24)
  for off in ():
   B(brick,x,y+off,.02,98,3.4,.049)
   for b in range(-5,6):
    if abs(8*b+k*29)>4:tree(x+8*b,y+off+4,R(5,8.7))
  for dy in ():
   for t in [-16,0,16]:
    tree(x+t,y+dy,R(5,9));bench(x+t,y+dy-2)
  # Feed each residence court from the avenue on both ends.
  xa,xb=(167,274 if k<0 else 278) if j==0 else ((274,385) if k<0 else (278,388))
  if k==1 and j==0:
   route((167,y),(234,y),6,.035)
   route((268,y),(278,y),5)
   for side in Y:
    path_chain([(234,y),(234,y+11*side),(268,y+11*side),(268,y)],4.1,brick,.064 if side<0 else .076)
  else:route((xa*k,y),(xb*k,y),5)
 for i in range(12):
  y=300+10*i
  for u in (152,182,372):
   if k>0 and u in (182,372) and y<east_court_y+37:continue
   if min(abs(y-v) for v in [307,326,364,402])>9:tree(u*k,y,R(5,10))
wing('NorthWestSingle',-453,394,17,5,0,'dorm')
zone='WestOrchard'
for x in range(-507,-392,9):
 for y in range(327,380,10):
  if abs(y-364)<4:continue
  tree(x,y,R(5.3,10.7),'gold' if y==357 else '')
# Break the orchard grid where the two 3.8 m paths cross the planting rows.
orchard_edges={(-478,257):(-480,257),(-468,266):(-464,267),(-458,266):(-458,268),
               (-448,266):(-448,270),(-458,284):(-458,288)}
for x in range(-518,-435,10):
 for y in range(248,290,9):
  if abs(x+416)>5:tree(*orchard_edges.get((x,y),(x,y)),R(6,10))
for x in range(-411,-389,8):
 for y in range(40,225,9):
  if abs(y-130)>7 and abs(x+406)>3 and abs(x+411)>2:tree(x,y,R(6.5,11))

# Follow the existing avenue. The original brick footpath stays beside the road.
axis=43.0
span=5.6
rail_offset=span/2-.09
entry_bay=2
branch_y=214.75  # Centre of the north stair doors, independent of link_y.
def skywalk(k):
 global zone
 suffix='East' if k>0 else 'West'
 zone='Walk_'+suffix
 # Return along the forum facade before turning across the avenue.
 # Side deck is flush to the hall from the front terrace to the original bridge.
 south=branch_y-3
 north=branch_y+3
 solid(floor,k*(30.5+outer)/2,(178+south)/2,3.9,outer-30.5,south-178,.34)
 solid(floor,k*(30.5+axis+span/2)/2,branch_y,3.9,axis+span/2-30.5,6,.34)
 solid(floor,k*axis,(283+branch_y+3)/2,3.9,span,283-branch_y-3,.34)
 def edge(x,y,xx,yy):
  length=hypot(xx-x,yy-y);angle=atan2(yy-y,xx-x)
  for c,z,w,h in [(ash,3.73,.31,.68),(gray,4.55,.29,1.06),('a8a8a3',5.115,.36,.105)]:
   B(c,(x+xx)/2,(y+yy)/2,z,length,w,h,angle)
  col((x+xx)/2,(y+yy)/2,4.55,length,.28,1.11,angle)
  n=max(1,round(length/5.4))
  for i in range(n):
   a=(i+.5)/n;mid=x+(xx-x)*a;v=y+(yy-y)*a
   B('626368',mid,v,4.573,length/n-.25,.314,.626,angle)
   B(gray,mid,v,4.573,length/n-.34,.321,.552,angle)
 rim=outer-.11
 edge(k*11.05,172.1,k*rim,172.1)
 edge(k*rim,172.1,k*rim,south+.11)
 edge(k*rim,south+.11,k*(axis+rail_offset),south+.11)
 edge(k*30.5,north-.11,k*(axis-rail_offset),north-.11)
 # Leave the branch to the school clear between both short returns.
 for a,b in [(south+.11,branch_y-1.71),(branch_y+1.71,north-.11)]:
  edge(k*(axis+rail_offset),a,k*(axis+rail_offset),b)
 B(marble,k*(outer-.52),(172.5+south)/2,4.074,.09,south-172.5,.007)
 stripe_end=axis+span/2-.52
 B(marble,k*(outer-.11+stripe_end)/2,south+.52,4.074,stripe_end-outer+.11,.09,.007)
 for yy in [172.48,178.1,184.1,190.1,196.1,202.1,208.1]:
  solid(ash,k*(outer-.47),yy,1.86,.56,.57,3.72)
  B(gray,k*(outer-.47),yy,.26,.73,.74,.52)
  B(gray,k*33.25,yy,3.54,5.5,.51,.41)
 # Clear the west garden crossing at 225 and both transverse walks at 234/238.
 piers=(219,222.5,231,236,243,255,261,267,273)
 for j in Y:
  xx=(axis+j*rail_offset)*k
  if j>0:
   # Branch across the former stair-end window bay, above its matching path.
   center=branch_y
   edge(xx,north-.11,xx,283)
   solid(floor,k*48.90,center,3.90,6.2,3.68,.34)
   solid(pave,k*48.9,center,-.08,6.2,3.68,.30)
   for sign in Y:
    v=center+sign*1.71
    edge(xx,v,k*51.98,v)
    B(marble,k*48.84,v-sign*.29,4.074,6.17,.061,.008)
    B(dark,k*51.1,v,1.837,.37,.32,3.67)
    col(k*51.1,v,1.837,.37,.32,3.67)
   B('fffde9',k*48.54,center,3.69,1.06,.34,.064)
  else:edge(xx,north-.11,xx,283)
  for yy in piers:
    solid(ash,xx,yy,1.835,.53,.69,3.67)
    B(gray,xx,yy,.27,.68,.81,.52)
    B(gray,xx,yy,3.3,.72,.98,.46)
  # Each louver, drain and collision belongs to a real support.
  side=j*k
  for v in piers:
    if v not in (219,231,243,261,267):continue
    B(dark,xx,v,1.88,.641,1.09,3.588)
    col(xx,v,1.84,.63,1.08,3.58)
    for slat in range(25):B('7a8287',xx+side*.352,v,.408+.119*slat,.112,.894,.06)
    for dy in Y:B(ash,xx+side*.342,v+dy*.493,1.875,.14,.103,3.51)
    pole(pewter,(xx+side*.367,v+.623,.174),(xx+side*.367,v+.623,3.669),.048)
    pole(pewter,(xx+side*.367,v+.623,3.669),(xx+side*.367,v+.98,4.016),.048)
  # Preserve the transverse routes at the pond and garden entrances.
  for y in [255]:
   grille(xx,y+3,1.83,5.4,3.36,red,pi/2,6)
   col(xx,y+3,1.83,.15,5.4,3.36)
  for y in [237,267]:
   B(dark,xx,y,5.5,.134,.154,1.065)
   B(cream,xx,y,5.94,.26,.26,.43)
   B(ash,xx,y,6.17,.32,.32,.087)
  for i in range(25):
   pitch_y=(283-north)/25
   B(marble,xx-k*j*.38,north+(i+.5)*pitch_y,4.077,.085,pitch_y-.04,.012)
 for xx in [outer-.47,axis-rail_offset,axis+rail_offset]:
  for yy in [south+.4,north-.4]:
   solid(ash,xx*k,yy,1.84,.61,.52,3.68)
 # Clamp the underside and pendant lights to the actual deck footprint.
 bays=round((283-south)/6)
 pitch=(283-south)/bays
 for i in range(bays):
  yy=south+(i+.5)*pitch
  if i:B(gray,axis*k,yy-pitch/2,3.56,span-.16,.34,.34)
  B('e1dfd8',k*axis,yy,3.70,span-.55,pitch-.32,.06)
  B('484344',k*axis,yy,3.635,.17,.17,.083)
  pole('292f31',(k*axis,yy,3.62),(k*axis,yy,3.43),.021)
  B('fffde9',k*axis,yy,3.336,.129,.129,.192)
  for z0 in (3.229,3.443):B('303840',k*axis,yy,z0,.185,.185,.026)
 for yy in (228,240,264):
  if yy-2.94<=north:continue
  for side in Y:
   u=k*axis+side*(rail_offset+.17)
   B(dark,u,yy,4.65,.105,5.88,.743)
   B('575e65',u+side*.059,yy,4.65,.028,5.45,.566)
   B('898b85',u+side*.083,yy,4.36,.057,5.61,.05)
 # Pedestrian route alongside the avenue and under the stair landing.
 B(brick,37.5*k,(branch_y+283)/2,.028,5.6,283-branch_y,.065)
 paving(k*37.5,branch_y,k*(axis+span/2-1.6),branch_y,3.2,brick,.074)
 B(pave,k*31.5,277,.006,23,5,.077)

def dining(k):
 global zone
 label='东餐厅' if k>0 else '西餐厅'
 zone='Dining_'+('East' if k>0 else 'West')
 # South front 15 wide bays, recessed glazing and ceramic fins.
 x=k*79.5
 # Keep the service block separate. Front dining rooms are open to the street.
 solid(ash,x,329,1.89,105,44,3.78)
 solid(floor,x,295,-.026,105,24,.192)
 for edge in (27.13,131.87):solid(white,k*edge,295,1.925,.26,24,3.71)
 # Switchback in the widened end of the external loggia. The dining room
 # has continuous floors and ceilings, including the former stair bay.
 for lo,hi,a,b in [(27,34.04,287.72,351),(34.04,132,283,351)]:
  solid(floor,k*(lo+hi)/2,(a+b)/2,3.925,hi-lo,b-a,.29)
  B('eeeede',k*(lo+hi)/2,(a+307)/2,3.768,hi-lo,307-a,.016)
 B('eeeede',x,295,8.59,105,24,.015)
 solid(floor,k*28.42,285.36,1.95,2.32,4.62,.24)
 solid(white,k*34.04,287.23,4.33,.16,1.10,8.54)
 for start_x,v,base,direction in [(34.04,284.2,.07,-k),(29.58,286.49,2.07,k)]:
  run_x=4.46
  angle=-direction*pi/2
  stair_waist(k*start_x,v,base,2.18,run_x,2,12,yaw=angle)
  col(k*31.81,v,base+.89,2.15,hypot(run_x,2)+.04,.20,angle,atan(2/run_x))
  for i in range(12):
   xx=k*start_x+direction*i*run_x/12
   B(iron,xx+direction*.041,v,base+(i+1)/6+.002,.044,2.16,.008)
  for side in Y:
   rail=v+side*1.038
   col(k*31.81,rail,base+1.51,.094,hypot(run_x,2),1.04,angle,atan(2/run_x))
   for i in range(25):
    xx=k*start_x+direction*i*run_x/24
    z=base+i/12
    pole(iron,(xx,rail,z),(xx,rail,z+1.05),.021,6)
   pole(dark,(k*start_x,rail,base+1.05),(k*start_x+direction*run_x,rail,base+3.05),.046,10)
 for v,h in [(284.2,4.07),(286.49,.07)]:
  col(k*34.04,v,h+.52,.09,2.21,1.04)
  pole(dark,(k*34.04,v-1.10,h+1.04),(k*34.04,v+1.10,h+1.04),.047)
  for i in range(14):
   y0=v-1.065+i*.164
   pole(iron,(k*34.04,y0,h),(k*34.04,y0,h+1.04),.023,6)
 solid(ash,x,329,6.39,105,44,4.64)
 solid(white,x,317,8.81,105,68,.42)
 roofline(x,317,105.4,68.4,9.2)
 for u in [27.13,131.87]:
  solid(ash,k*u,295,6.35,.26,24,4.56)
 # Centre the second-floor entry on the relocated bridge. Only the front
 # three bays change width. The rear windows and counters keep their grid.
 piers=[27+7*j for j in range(16)]
 piers[entry_bay:entry_bay+2]=[axis-3.5,axis+3.5]
 piers[7:9]=[74.5,81.5]
 piers[12:14]=[110.5,117.5]
 for j,left in enumerate(piers):
  u=k*left
  solid(gray,u,282.41,4.56,.82,1.23,9.12)
  if j not in [0,15]:grille(u,281.71,4.61,.58,8.1,copper,0,2)
  if j==15:continue
  width=piers[j+1]-left
  clear=width-.78
  u=k*(left+width/2)
  # Recess the dining hall behind a continuous two-level loggia.
  # The front piers stand clear of the inner steel/glass screen.
  glass_y=287.72 if j==0 else 286.73
  for level,ceiling in ((0,3.76),(4,8.58)):
   top=ceiling-level
   door=j in (7,12,entry_bay) or j==1
   centre=37.5*k if j==1 else u
   half=1.66 if j==1 else 1.81
   for side in Y:
    edge=u+side*width/2
    near=centre+side*half if door else u
    panel=abs(edge-near)
    if panel<.06:continue
    mid=(near+edge)/2
    solid('708a99',mid,glass_y,level+1.4,panel,.094,2.67)
    B('414b54',mid,glass_y,level+.16,panel,.15,.19)
    count=max(1,round(panel/1.05))
    for off in range(count):
     B('485059',edge+(near-edge)*off/count,glass_y,level+1.41,.067,.153,2.7)
    B('9e3536',mid,glass_y-.067,level+1.21,panel,.028,.124)
    if not door:
     B('e2e4e2',mid,glass_y,level+.44,panel,.18,.74)
     B(pewter,mid,glass_y,level+.838,panel,.23,.066)
    else:
     B('3d4449',near,glass_y,level+1.43,.102,.218,2.73)
     B(pewter,near+side*.124,glass_y-.149,level+1.27,.045,.08,.79)
   if not door:B('414b54',u,glass_y,level+1.42,.073,.16,2.7)
   # Transoms, open leaves folded back against the sides of the portals.
   solid('708a99',u,glass_y,level+(top+2.74)/2,width,.103,top-2.74)
   B('414b54',u,glass_y,level+2.736,width,.17,.105)
   for m in range(-2,4):B('414b54',u+width*m/6,glass_y,level+(top+2.74)/2,.061,.135,top-2.74)
   if door:
    for side in Y:
     jamb=centre+side*(half-.055)
     solid('708a99',jamb,glass_y+.492,level+1.409,.055,1.01,2.626)
     B('5e686d',jamb,glass_y+.988,level+1.417,.093,.068,2.67)
     B('a33633',jamb,glass_y+.493,level+1.21,.071,.99,.133)
     B(pewter,jamb-side*.087,glass_y+.834,level+1.197,.048,.042,.676)
     for h in (.86,1.52):B(pewter,jamb-side*.05,glass_y+.834,level+h,.122,.052,.04)
    B('434849',centre,glass_y-.73,level+.084,2*half,1.34,.019)
    B('347866',centre,glass_y-.127,level+3.041,2*half,.108,.483)
    B('b53737',centre,glass_y-.197,level+3.041,1.19,.049,.448)
    txt('入 口',ivory,centre,glass_y-.241,level+3.051,.276).data.extrude=.006
   # Beam soffit, recessed linear light and border inlay visible along the axis.
   if j==0 and level==0:continue
   B('d7d9d4',k*left,284.84,ceiling-.142,.41,3.78,.273)
   B('adafaf',u,284.86,ceiling-.074,.263,.758,.124)
   B('fffde9',u,284.86,ceiling-.154,.21,.69,.047)
   if j==0:continue
   for border in (283.39,286.28):B('767d80',u,border,level+.078,width,.087,.011)
  # Parapet on the upper gallery, with an actual opening for the long bridge.
  if j!=entry_bay:
   solid('ebece9',u,282.966,4.446,width,.225,1.238)
   B('979da0',u,282.966,5.087,width,.29,.074)
   B('595d61',u,282.966,5.147,width,.256,.039)
  else:
   B(gray,u,282.87,3.82,width,.27,.45)
   B(ash,u,282.6,7.94,clear+.03,.88,1.24)
   txt(label,gold,u,282.113,7.97,.84)
   for side in Y:solid(dark,u+side*2.785,282.98,5.73,.54,.2,3.37)
  B(gray,u,282.48,8.951,width,.94,.83)
  u=k*(30.5+7*j)
  B(glass,u,351.12,4.55,6.36,.33,7.54)
  B(white,u,351.29,4.25,6.48,.19,1.05)
  B(gray,u-3.45*k,351.23,4.57,.55,.63,9.1)
  B(white,u,306.87,6.23,7,.19,4.3)
  B('8f472e',u,306.715,7.44,6.9,.28,.99)
  txt(['面 食','米 饭','粥 点','小 炒','汤 品'][j%5],cream,u,306.546,7.48,.463)
  B('34424a',u,306.707,5.98,5.88,.24,1.79)
  solid(marble,u,306.22,4.63,6.22,1.41,1.12)
  B(white,u,306.17,5.23,6.38,1.62,.105)
  for t in range(5):
   B(iron,u-2+t,306,5.325,.86,.52,.11)
   B(['ce7938','7b913f','d0ae69'][t%3],u-2+t,306,5.39,.75,.38,.06)
  # The catalogue confirms a grid ceiling, columns and joined stainless seats.
  # Floor assignment, counter order and bay pitch are inferred.
  solid(marble,u,306.2,.61,6.22,1.38,1.08)
  B(white,u,306.17,1.17,6.37,1.58,.086)
  B('364853',u,306.87,1.98,6.1,.26,1.5)
  for h in (2.66,6.48):
   B(iron,u,306.37,h,6.34,.95,.085)
   B('fffde9',u,306.07,h-.06,5.8,.17,.054)
   for off in (-2.96,-1.48,0,1.48,2.96):B(pewter,u+off,306.48,h-.71,.04,.045,1.42)
  B('974537',u,306.8,3.11,6.7,.41,.7)
  txt(['面 食','米 饭','粥 点','小 炒','汤 品'][j%5],cream,u,306.55,3.11,.39)
  for t in range(-2,3):
   B('b3babc',u+t,306.12,1.24,.87,.57,.061)
   B('758183',u+t,306.12,1.273,.77,.47,.015)
  for f,ceiling in [(0,3.71),(4,8.52)]:
   for y in (288,291,296,301,304):
    B('fffde9',u,y,ceiling,1.82,.57,.063)
   if j and j!=1:
    for v in (290.5,299):
     xx=k*(27+7*j)
     h=ceiling-f
     solid(white,xx,v,f+h/2,.51,.51,h)
     B(marble,xx,v,f+.4,.55,.55,.77)
 # Use a separate mesh for fine fittings so the UV2 bake keeps the shell texels.
 zone='DiningFit_'+('East' if k>0 else 'West')
 for f,h in [(0,3.745),(4,8.563)]:
  for i in range(1,88):
   xx=27+1.2*i
   start_y=287.76 if xx<34 else 286.77
   B('bdc2bf',k*xx,(306.99+start_y)/2,h,.025,306.99-start_y,.04)
  for i in range(4,20):
   y=283+1.2*i
   B('bdc2bf',x,y,h,105,.03,.043)
  for j in range(15):
   if j in (1,2,7,12):continue
   for v in (290.15 if j==0 else 289.12,293,297,301):
    for dx in (-1.54,1.54):
     xx=k*(30.5+7*j+dx)
     B('b8c3c6',xx,v,f+.856,2.34,.82,.067)
     B('99a6aa',xx,v,f+.796,2.28,.77,.06)
     for side in Y:
      sx=xx+side*.82
      B(iron,sx,v,f+.13,.14,1.86,.085)
      B(iron,sx,v,f+.46,.098,.13,.69)
      for t in Y:B('99a6aa',sx,v+t*.82,f+.315,.092,.092,.37)
      B('b8c3c6',xx,v+side*.82,f+.521,2.23,.363,.057)
     for leg in Y:
      for face in Y:
       pole('88959c',(xx+.77*leg,v+.16*face,f+.79),(xx+.77*leg,v+.84*face,f+.109),.037,5)
       B('3a4145',xx+.82*leg,v+.85*face,f+.097,.161,.184,.046)
     col(xx,v,f+.48,2.36,2.025,.82)
 # Square columns, horizontal bands and stylised vegetable and grain panels.
 for f,h in ((0,3.76),(4,4.54)):
  for j in range(2,15):
   u=k*(27+j*7)
   for v0 in (290.5,299):
    B('dbe1df',u,v0,f+.785,.557,.557,1.39)
    B('b63e42',u,v0,f+1.432,.568,.568,.127)
    B('f1e1ce',u,v0,f+1.434,.571,.571,.046)
    for face in Y:
     B('e8e9e6',u,v0+face*.263,f+1.973,.472,.018,.84)
     for ii in range(4):
      level=f+1.68+.085*ii
      ball('cf8434' if j%2 else '60924e',u+(ii-1.5)*.055,v0+face*.28,level,.089,.012,.047,6)
      pole('52733a',(u-.09,v0+face*.297,f+1.61),(u+.107,v0+face*.297,f+2.01),.009,4)
     for ii in range(4):
      a=ii*.48
      B('475541',u-.09+sin(a)*.075,v0+face*.284,f+2.29-ii*.072,.092-.01*ii,.018,.025)
  for u in (58.5,100.5):
   B('b73536',u*k,299,f+h-.47,13.43,.61,.82)
   for face in Y:
    B('ecb675',u*k,299+face*.311,f+h-.856,13.4,.017,.032)
    t=txt('珍 惜 粮 食     文 明 就 餐',cream,u*k,299+face*.332,f+h-.49,.416,pi if face>0 else 0)
    t.data.extrude=.006
 # End screens and the vertical wall sign in photo 7. Keep it clear of the last entrance.
 B(dark,k*130.86,282.04,4.514,2.51,.93,9.025)
 col(k*130.86,282.04,4.514,2.52,.95,9.025)
 for n,ch in enumerate(label):
  t=txt(ch,'c87b4d',k*130.87,281.525,7.2-1.32*n,1.13)
  t.data.extrude=.061
 for j in (0,14):
  mid=k*(30.5 if j==0 else 127.49)
  span=5.97 if j==0 else 4.09
  B('303943',mid,282.96,4.26,span,.123,8.43)
  col(mid,282.94,4.26,span,.163,8.43)
  for a in range(8):
   xx=mid+span*(a/7-.5)
   B('bf392e',xx,282.34,4.304,.119,.387,8.49)
   if a==7:continue
   for i in range(3):
    B('ca4430',xx+span/14,282.34,1.01+2.84*i+.91*(a%2),span/7,.39,.128)
  for z in (.153,8.5):B('b83829',mid,282.34,z,span+.12,.39,.171)
 # Small, square, high-mounted luminaires on the dining forecourt.
 for u in (65.3,94.3,122.25):
  xx=k*u;vy=281.11
  pole('2a343b',(xx,vy,.08),(xx,vy,3.89),.079,8,.051)
  col(xx,vy,1.93,.17,.17,3.78)
  B('31373c',xx,vy,3.87,.136,1.059,.12)
  B('fffde9',xx,vy-.4,3.464,.277,.277,.473)
  for a in Y:
   B('273237',xx,vy-.4,3.46+a*.256,.391,.389,.05)
   for b in Y:B('313b42',xx+a*.142,vy-.4+b*.142,3.46,.024,.024,.486)
 zone='Dining_'+('East' if k>0 else 'West')
 for j in range(11):
  v=286.1+6.18*j
  for u in (26.88,132.12):
   B(glass,u*k,v,3.99,.32,5.21,6.8)
   B(line,u*k,v,4,.41,5.37,1.36)
   B(gray,u*k,v-3,4.55,.77,.68,9.11)
 for j in range(2):
  for m in range(9):
   xx=k*(57+6*m); yy=304+30*j
   B(line,xx,yy,9.99,2.74,2.12,1.48)
   B(ash,xx,yy-1.08,9.99,2.22,.088,1.13)
   for t in range(7):B(iron,xx,yy-1.13,9.5+t*.152,2.24,.06,.063)
for k in Y:
 skywalk(k)
 dining(k)
zone='NorthPassage'
paving(0,275,0,282,5,brick,.068)
route((0,367),(0,424),10)
B(pave,0,277,.021,42,5,.065)
B(pave,0,306,.010,13,53,.068)
B(pave,0,327,.03,48,9,.047)
for side in Y:
 for i in [10,19]:bench(i*side,331)

for k in Y:
 paving(43*k,234,17*k,234,4,brick,.069)
 paving(17*k,234,17*k,277,3.9,brick,.071)
paving(-17,277,17,277,4.1,brick,.074)
paving(-17,272,-13.85,272,3.5,brick,.072)
for k in Y:
 route((k*43,212),(k*43,278),6,.033)

 for x in (53,88,123):
  for y in [393,402,411]:
   for j in range(3):tree(k*(x+j*7),y,R(5,8),hit=False)

for x in [-141,141]:route((x,279),(x,424),7)
for x in [-18,18]:
 for y in range(351,416,8):
  if 300<y<351:continue
  if abs(y-358)>10 and abs(y-383)>5 and abs(y-293)>4 and abs(y-343)>5:tree(x,y,R(6,8.5))
# The two canteens share a solid base. No ground-level passage.
solid(ash,0,342,4.435,54,15,8.87)
roofline(0,342,54,15,8.95)
for k in Y:
 for z,d,h,clr in [(.34,.33,.68,gray),(4.31,.39,.84,white),(8.56,.47,.62,gray)]:
  B(clr,0,342+k*7.55,z,54,d,h)
 for i in range(-4,5):
  u=6*i
  B(glass,u,342+k*7.55,6.48,5.5,.14,3.37)
  for off in [-1.38,0,1.38]:B(dark,u+off,342+k*7.66,6.48,.077,.12,3.4)
  B(dark,u,342+k*7.66,7.15,5.5,.12,.087)
  B(gray,u,342+k*7.53,3.72,5.66,.18,.12)
 for j in range(10):
  x=-27+6*j
  B(gray,x,342+k*7.72,4.45,.54,.67,8.9)
  if j not in [0,9]:grille(x,342+k*8.1,6.47,.45,3.36,copper,0,2)
 route((0,367),(k*165,367),7,.031 if k<0 else .041)

