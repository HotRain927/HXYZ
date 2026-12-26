# Street-facing dormitory frames and strip lights, viewed from the courts.
zone='ResidenceSouth'
for k in Y:
 for u in (221,332):
  x=k*u
  for v in (dorm_axis(k)-24,dorm_axis(k)+24):
   for i in range(9):
    dx=x+(i-4)*10
    B(white,dx,v-9.14,20,.15,.095,7.42)
    B('e3dfd8',dx,v-9.01,20,9.9,.17,.162)
    if i%3!=1:
     B(ash,dx-5,v-9.03,12,.9,.31,24)
     grille(dx-5,v-9.24,20,.77,7.19,'bc6d58',0,2)
     grille(dx-5,v-9.24,8.16,.76,15.33,'78828b',0,2)
   for side in Y:
    B('9d4932',x+6.45*side,v-9.42,9.23,.86,1.12,18.46)
    grille(x+6.45*side,v-10.03,9.32,.68,18.1,'d39373',0,2)
    label=({-332:'A',-221:'C',221:'F'} if v<dorm_axis(k) else {-332:'B',-221:'D'}).get(x)
    if label and side==1:
     B('ece2ce',x+43,v-9.32,22.24,2.1,.26,2.45)
     txt(label,'74392c',x+43,v-9.51,22.19,1.87)
     if k<0:
      B('ece2ce',x-45.56,v-6.4,22.24,.23,2.1,2.45)
      txt(label,'74392c',x-45.73,v-6.4,22.19,1.87,-pi/2)
   B('ac5f48',x,v-9.42,18.5,13.74,1.12,.81)
   if x==-332 and v==340:continue
   B(dark,x,v-9.09,2.29,9.17,.34,4.56)
   for i in range(6):B(glass,x+(i-2.5)*1.44,v-9.31,1.89,1.29,.119,3.47)
# Natural west bank and trees out of the bridge and walkway clearances.
zone='WestPondEdge'
for x,y in [(-134,270.25),(-133,248),(-121,234.5),(-58.5,236.5),(-61,270)]:
 tree(x,y,8.12,'willow',True)
 for j in range(7):
  dx=x+2.1*cos(j*2.4)
  dy=y+1.4*sin(j*2.4)
  if not near_bridge(dx,dy,2.8) and dy<273 and not (-144<dx<-124 and 263.6<dy<268.4) and not (-129<dx<-125 and dy>=264) and not (-143<dx<-138):
   ball('827d72' if j%2 else 'b3a49a',dx,dy,.21,.55,.42,.35,8)
   for z in range(6):
    a=z*1.047
    pole('6b8e42',(dx,dy,.062),(dx+.75*cos(a),dy+.75*sin(a),.43+.2*cos(a)),.066,5,.018)


# Western refectory, trellised end bays with a stepped red pattern.
zone='WestRefectory'
for x in [-58.5]:
 for j in range(8):
  u=x+(j-3.5)*.85
  B('ad292c',u,281.52,4.48,.175,.3,8.52)
  if j<7:
   for n in range(4):
    B('c03832',u+.425,281.53,.66+2.04*n+.91*(j%2),.86,.3,.133)
# Align the patterned faces with the piers flanking the two wider doors.
for u in (55,62,69,74.5,81.5,90,97,104,110.5,117.5,125):
 B('414653',-u,281.62,4.47,.96,.14,8.48)
 for j in range(9):
  z=.73+.926*j
  for k in Y:
   B('c9968b',-u+k*.325,281.49,z,.043,.095,.91)
   B('cb9583',-u,281.49,z+k*.302,.67,.096,.051)
   B('dfb3a5',-u+k*.115,281.47,z,.039,.091,.41)
   B('dfb3a5',-u,281.47,z+k*.12,.42,.095,.039)
 B('e2b8ae',-u,281.44,4.24,.81,.15,1.01)
for j in range(11):
 x=-58.5-j*7
 B('282f39',x,282.69,2.92,6.04,.15,.086)
 B('565d65',x,282.69,7.95,6.1,.42,.27)
 B('e9e8e3',x,282.68,4.26,6.04,.24,1.22)
 for k in Y:B('f5f0d9',x+k*1.7,284.1,8.47,1.47,.29,.063)
zone='LotusMarginals'
random.seed(891)
for x,y,h in [(-132,268,9),(-125,270,8.1),(-119,269,7.6),(-133,255,10.3),(-127,257,7.2),(-124,262,8.9),(-117,265,4.2),(-115,267,4.9),(-116,267,5),(-110,267,4.1),(-75,272,7.7),(-76,236,8.8),(-87,227.4,8.8)]:
 if near_bridge(x,y,3):continue
 tree(x,y,h,'willow' if x in (-84,-75) else '')
 for j in range(3):
  a=tau*j/3
  pole('423c32',(x+cos(a),y+sin(a),.08),(x,y,h*.34),.046)
for j in range(2560):
 x=R(-119,-77);y=R(227,249)
 f=((x+93)/36)**2+((y-250)/24)**2
 if f>1.016 or near_bridge(x,y,2.61) or (y<233 and R(0,1)<.31):continue
 r=R(.118,.323);z=R(.05,.077)
 if j%6==0:z+=R(.1,.41)
 a=R(0,tau)
 tilt=R(-.38,.45) if z>.13 else R(-.12,.14)
 pts=[(x,y,z)]
 for i in range(13):
  t=a+i*.491
  pts.append((x+r*cos(t),y+r*sin(t),z+r*(.19+.053*cos(4*t)+tilt*cos(t-a))))
 mesh(random.choice(['558243','407341','316336','709648','497b43']),pts,[(0,i,i+1) for i in range(1,13)])
 if z>.13:
  pole('43733e',(x,y,.035),(x,y,z),.012,5)
  for i in [2,5,8,11]:pole('83a65b',(x,y,z+.003),pts[i],.004,3,.001)
for j in range(930):
 x=R(-108,-80);y=226.93+.013*(x+94)**2+R(-.43,.46)+.23*sin(x*2)
 if x< -103 or near_bridge(x,y,2.68):continue
 for i in range(9):
  a=i*2.4+j
  h=R(.093,.52)*(.78+.24*cos(x*2)+.17*sin(x*4))
  dx=.12*cos(a);dy=.12*sin(a)
  mesh(random.choice(['335827','5b783a','7a984b','425f23']),[(x-.008,y,.02),(x+.008,y,.02),(x+dx,y+dy,h),(x+dx*.23,y+dy*.23,h*.66)],[(0,1,3),(1,2,3),(3,1,0),(3,2,1)])
for j in range(43):
 x=R(-119,-73);y=264.55-.006*(x+93)**2+R(-.7,1.7)
 if not near_bridge(x,y,3.5):ball(random.choice(['847c69','b4a493','9a897c']),x,y,.144,R(.24,.58),.4,R(.18,.46),8)

# Fine lawn blades around the auditorium and grasses at the outer end of the pond.
zone='HallLawn'
for k in Y:
 for i in range(2250):
  x=k*R(19.1,27.7);y=R(236.2,274.2)
  h=R(.028,.129)
  a=R(0,tau)
  for b in [a,a+1.57]:
   u=.017*cos(b);v=.017*sin(b)
   mesh(random.choice(['6a813f','76884f','868d44','597739']),[(x-u,y-v,.001),(x+u,y+v,.001),(x+v*2,y-u*2,h)],[(0,1,2),(2,1,0)])
# Cap the high vents and line the return of the overhang.
for k in Y:
 for y in range(180,233,4):
  B('dadad5',k*32.2,y,10.91,3.4,.219,.36)
 for z in [11.18,20.25]:B('333943',k*32,236.19,z,3.85,.13,.135)
 B('343942',k*32,236.14,15.73,4,.056,.24)
