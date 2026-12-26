# Photo references 193226 and 193339. The old north wall remains continuous.
zone='DiningAtrium'
terracotta='be8161'
B('d6d0c2',0,308.35,.044,54,52.3,.067)
B(brick,0,279.81,.047,54,4.78,.07)
for j in range(-13,14):B('a89e92',2*j,311.35,.079,.019,46,.003)
for j in range(26):B('a89e92',0,283+j*2,.079,53.96,.019,.003)
for y in range(283,333,8):
 B(terracotta,0,y,4.59,53.7,.57,.56)
 for i in range(-26,27):
  B('9d6852',i,y,4.59,.018,.592,.566)
 for k in Y:
  for u in (5,15,25):
   x=u*k
   solid(terracotta,x,y,2.47,.66,.66,4.87)
   B('99634a',x,y,.19,.79,.79,.27)
   for j in range(1,7):B('ac7052',x,y,j*.7,.674,.677,.014)
for k in Y:
 for u in (5,15,25):B(terracotta,u*k,308.58,4.57,.51,51.1,.52)
 for y in (295,323):
  B(dark,k*26.46,y,1.85,.19,4.6,3.65)
  for t in [-1.5,-.5,.5,1.5]:
   B('1f3847',k*26.34,y+t,1.88,.1,.9,3.2)
   B(pewter,k*26.22,y+t,1.35,.13,.055,.8)
# Recessed closed entrance and windows against the shared base
for i in range(-4,5):
 x=i*6
 B('1f3847',x,334.46,1.98,5.45,.12,3.68)
 for j in range(-2,3):B(iron,x+j,334.33,1.96,.071,.13,3.72)
 B(pewter,x,334.34,2.85,5.44,.13,.074)
 if i:B(ash,x,334.28,.45,5.61,.35,.9)
 else:
  B(gray,x,333.85,3.95,7.5,1.36,.46)
  for k in Y:
   B(ash,3.54*k,333.86,1.94,.46,1.38,3.89)
   B(pewter,.22*k,334.19,1.28,.064,.17,.9)
# Rear of the main building. The projection shades a three-storey curtain wall.
zone='ForumRear'
B(dark,0,236.06,15.7,68,.17,9.25)
B('e6e4df',0,234,11.065,67.8,4,.16)
for i in range(-7,8):
 x=i*4
 B('334657',x,236.2,15.72,3.93,.13,6.86)
 B('8c9ba7',x,236.31,15.71,3.98,.12,1.48)
 for k in Y:
  for j in [-1,0,1]:B('202937',x+j*.94,236.33,15.72+k*2.06,.058,.116,2.66)
  B('202937',x,236.34,15.72+k*1.65,3.9,.12,.07)
 if i<7:
  B('282934',x+2,236.38,15.72,1.02,.37,7.03)
  for k in Y:B('c88661',x+2+k*.473,236.61,15.72,.125,.33,7.04)
  for j in range(38):B('b47b59',x+2,236.63,12.34+.181*j,.88,.146,.053)
for k in Y:
 for row in range(2):
  for j in range(6):
   for i in range(5):
    u=k*(30.2+.65*i); z=12.83+row*3.59+.525*j
    B('252d38',u,236.18,z,.442,.1,.343)
    B('777e88',u,236.24,z-.164,.46,.16,.038)
 for i in range(5):
  x=k*(14.3+3.6*i)
  solid(dark,x+k*1.8,232.33,5.54,.5,.81,11.08)
  B('ced1d0',x+k*1.8,234,10.78,.28,3.94,.53)
  B('334657',x,232.085,5.46,3.55,.13,10.8)
  for z in [3.45,7.07]:
   B('8c9ba7',x,232.18,z,3.45,.083,1.37)
  for z in [2.17,5.84,9.62]:B('202937',x,232.19,z,3.49,.105,.06)
  for m in range(-2,3):B('232c38',x+m*.62,232.157,5.55,.051,.056,10.87)
  if i:
   for m in range(4):B('d6d3cd',x+(m-1.5)*.84,232.22,.52,.828,.13,.96)
  else:
   B('161c26',x,232.25,1.52,3.24,.21,2.96)
   for m in Y:B(pewter,x+m*.16,232.39,1.44,.032,.086,.8)
  if i==4:grille(x,232.29,9,3.21,3.18,'333943',0,5)
 for x,y in [(21,244),(27,244),(23.5,248)]:
  tree(k*x,y,6.2 if x==23.5 else 7.2,'spire')
  for j in range(3):
   a=j*tau/3
   pole('635443',(x*k+1.24*cos(a),y+1.24*sin(a),.09),(x*k,y,2.25),.044)
# Hall ends 2.2 m before the south edge of the dining walk.
zone='ForumAnnex'
solid('414550',0,252.15,4.05,25,40.3,8.06)
roofline(0,252.15,25.22,40.52,8.1)
for k in Y:
 B('343a43',12.57*k,252.15,8.68,.22,40.58,.085)
 B('343a43',0,252.15+20.21*k,8.68,25.39,.21,.09)
 for i in range(7):
  y=234.6+4.37*i
  B('212731',12.54*k,y,4.95,.14,2.92,3.76)
  B('334657',12.625*k,y,4.95,.041,2.71,3.58)
  for m in Y:B('1a222c',12.68*k,y+m*.47,4.9,.081,.072,3.61)
  B('232937',12.68*k,y,5.81,.083,2.81,.09)
  for m in range(3):
   for j in range(3):B('d0d0cd',12.55*k,y+(m-1)*.968,.61+j*.974,.1,.951,.958)
 for y in [236.79,249.90,263.01]:
  pole('303744',(12.74*k,y,.31),(12.74*k,y,8.58),.097,12)
  for z in [1,4,7]:B(iron,12.71*k,y,z,.31,.23,.055)
 for y in [237.58,250.69,263.81]:
  solid('d4d6d4',12.93*k,y,1.17,.59,1.19,1.87)
  for z in [.78,1.58]:
   pole('242c35',(13.23*k,y,z),(13.28*k,y,z),.353,22)
   for m in range(-4,5):B(iron,13.31*k,y,z+m*.069,.035,.63-.019*m*m,.014)
  pole(pewter,(12.98*k,y,.22),(12.98*k,y-1.1,.22),.049)
 for i in range(5):
  x=k*(1.15+1.86*i)
  B('1f3847',x,272.36,3.55,.98,.14,6.19)
  B('d1d0ca',x,272.47,2.31,.97,.1,1.36)
  for z in [.6,.9,1.2,1.5,4.35]:B('222932',x,272.48,z,1,.12,.063)
# Side exit with a concrete landing and brushed steel rails.
B('1f3847',-12.61,265.4,4.54,.19,2.18,3.54)
B(iron,-12.73,265.4,4.48,.1,.075,3.43)
B(iron,-12.73,265.4,5.39,.1,2.2,.081)
solid(gray,-13.74,265.4,2.61,2.5,2.36,.32)
B(ash,-13.74,265.41,.21,2.45,2.31,.34)
for j in range(16):
 h=2.7*(16-j)/16
 B(gray,-13.74,266.58+(j+.5)*.331,.07+h/2,2.47,.334,h)
 B(line,-13.74,266.9+j*.331,.07+h,2.47,.041,.017)
a=atan2(2.7,5.296)
col(-13.74,269.228,1.31,2.47,hypot(5.296,2.7)+.12,.23,0,-a)
for j in range(6):
 y=266.58+1.0592*j;z=2.77-.54*j
 pole(pewter,(-14.93,y,z),(-14.93,y,z+1.09),.041)
for h in [.29,.48,.68,.87,1.08]:
 pole(pewter,(-14.93,266.58,2.77+h),(-14.93,271.876,.07+h),.032)
 pole(pewter,(-14.93,264.22,2.77+h),(-14.93,266.58,2.77+h),.032)
 pole(pewter,(-14.93,264.22,2.77+h),(-12.5,264.22,2.77+h),.032)
col(-14.93,269.228,1.96,.1,6,1,0,-a)
col(-14.93,265.4,3.27,.1,2.36,1)
col(-13.74,264.22,3.27,2.48,.1,1)
B('b37952',0,173.855,19.83,39,.051,.016)
txt('提 升 能 力    锻 造 作 风    实 干 立 身    争 先 出 彩','ed9c69',0,173.79,19.81,1.21)
for k in Y:
 for x in [3.73,10.88]:
  for j in range(27):
   h=(j+1)*4/27+1.14
   B('dfd7c7',x*k,158.9+(j+.5)*13.1/27,h*.5,.42,13.1/27+.005,h)
   B(white,x*k,158.9+(j+.5)*13.1/27,h,.51,13.1/27+.005,.084)


zone='ResidenceEastGarden'
# The sculpture faces east. Keep level walks on both sides of the planting bed.
B('75884e',250,east_court_y,.072,21.2,15.4,.04)
solid(dark,258,east_court_y,.28,1.08,14.9,.48)
for y in range(east_court_y-6,east_court_y+7,2):B('9c2223',258,y,1,.084,.11,1.49)
for z in [.8,1.48]:B('9c2223',258,east_court_y,z,.087,13,.094)
for text,y,z,sz in [('清晨叫醒我的',east_court_y-1.9,2.21,1.12),('不是闹钟而是',east_court_y-1.04,1.12,1.03),('梦',east_court_y+2.63,2.25,1.38),('想',east_court_y+3.65,1.00,1.38)]:
 ob=txt(text,'c52129',258.2,y,z,sz,pi/2)
 ob.data.extrude=.089
for i in range(16):
 u=i/16
 B('f2ae27' if i<9 else 'c61e29',258.18,east_court_y+5.74-.45*sin(u*pi),.56+i*.112,.16,1.72*(1-u)+.11,.13)
for k in Y:
 hedge(259.53,east_court_y+k*3.6,1,7,.51)
 for x in range(241,257,5):tree(x,east_court_y+k*5,6.4)
 for x in range(201,231,7):tree(x,east_court_y+k*4,7)
# Lattice screens and white brick cross bands on inner dormitory facades.
for k in Y:
 y=east_court_y+15*k
 for j in range(9):
  x=181+j*10
  B(dark,x,y,8.1,1.7,.42,16)
  grille(x,y-.31*k,8,1.32,15.45,'93969b',0,3)
  grille(x,y-.31*k,20,1.29,7.3,'cf7056',0,3)
  if j<8:
   B(white,x+5,y,20,.24,.16,7.5)
   B(white,x+5,y,20,8.6,.2,.27)
 for x in [212,230]:
  B(copper,x,y-.31*k,11.44,1.28,1.07,22.88)
 B(copper,221,y-.31*k,22.4,18,1.04,1.05)
 for x in [217,225]:B(ash,x,y-.69*k,2.04,.56,1.25,4.07)
 B(gray,221,y-.81*k,4.13,10.3,2.37,.51)
# Front-facing display frames and lanterns, without navigation signs.
zone='ForumFront'
for k in Y:
 for y in [137,147,152]:
  x=33.8*k
  B('9b3427',x,y,1.57,1.56,.14,2.12)
  B(cream,x,y-.08,1.56,1.37,.04,1.92)
  for side in Y:B('9b3427',x+side*.74,y,1.39,.093,.134,2.78)
  B('9b3427',x+.18*k,y,2.85,1.97,.12,.12)
  ball('698c9a',x,y-.12,1.86,.35,.042,.35,10)
  for j in range(4):B('916256',x,y-.12,1.37-j*.158,.81-j*.071,.029,.041)
  col(x,y,1.34,1.59,.17,2.68)
 for y in [140,150]:
  x=30*k
  B(iron,x,y,2.37,.29,.29,4.7)
  B('fff3d8',x,y,3.46,.298,.305,2.13)
  grille(x,y-.17,3.46,.31,2.2,iron,0,1)
# The planted path in front of the southwest classroom wing.
trail([(-155,30),(-153,24),(-152,18),(-145,12),(-132,12),(-113,16),(-89,12),(-71,12),(-52,19),(-43,20)],2.45)

# Cantilevered reading shelters beside the east teaching blocks.
zone='EastShelters'
for y in (157,164,171,178):
 B('547995',183,y,2.85,3.85,6.8,.17)
 B('e2dac9',181.2,y,1.42,.13,6.62,2.81)
 for u in [-3.2,0,3.2]:
  B(iron,181.2,y+u,1.46,.16,.16,2.89)
  B(pewter,183,y+u,2.73,3.8,.08,.14)
 B(wood,182,y,.48,.63,6.17,.11)
# Central garden of the walkway with planting set back from paths.
for k in Y:
 for y in [146,164,180]:
  if k>0: continue
  tree(k*159,y,6.76)
for x in (-35,35):
 for y in (67,78,107,119):
  hedge(x,y,6,4.8,.57)
  tree(x,y,6.4)
