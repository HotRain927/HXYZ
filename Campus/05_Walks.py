# 05 inset. The narrow waterside courtyard is independent of the lotus pond.
zone='HallGarden'
paving(-43,146,-43,220,5.65,brick,.076)
paving(-43,156,-24,156,4.6,brick,.095)
paving(-43,209,-31,209,4,brick,.088)
B(water,-48.75,181,.038,4.5,66,.054)
for xx in [-51,-46.5]:
 B(gray,xx,181,.095,.23,66,.17)
 for a,b in [(148,153.7),(158.3,167.5),(170.5,link_y-2.4),(link_y+2.4,206.7),(211.3,212.89)]:
  col(xx,(a+b)/2,.55,.14,b-a,1.0)
  for z in [.25,.72,.99]:B(pewter,xx,(a+b)/2,z,.073,b-a,.066)
  for i in range(ceil((b-a)/2)+1):
   B(ash,xx,a+i*(b-a)/ceil((b-a)/2),.55,.086,.086,.98)
for yy,ww in [(156,4.6),(169,3),(link_y,4.8),(209,4.6)]:
 B(wood,-48.5,yy,.071,6.8,ww,.056)
 for i in range(18):B('805331',-51.69+i*.375,yy,.102,.024,ww,.012)
 for k in Y:
  y=yy+k*ww/2
  # End the rails on the two bank posts. The decking extends to the
  # pavement but pedestrians must be free to turn along both approaches.
  B(wood,-48.75,y,.98,4.6,.113,.11)
  for i in range(1,5):B(ash,-51+i*.9,y,.52,.127,.122,.98)
  col(-48.75,y,.52,4.6,.11,.97)
for x,y in [(-48.7,161),(-48.9,175),(-49.3,202)]:
 for i in range(17):
  a=tau*i/17
  pole('649151',(x+cos(a),y+2*sin(a),.05),(x+cos(a),y+2*sin(a),.09),.23,9)
for x,y in [(-38,151),(-37,164),(-38,181),(-31,202)]:
 tree(x,y,5.7,'pink' if y==164 else '')
 hedge(x,y,2.8,4,.48)
# The two scholars and stone desk occupy this recess in 05_ZZArt.
for k in Y:
 for x in [-40,-36,-32,-28]:
  solid(ash,x,156+k*2.16,1.58,.22,.22,3.16)
 B(wood,-34,156+k*2.16,3.15,12.6,.22,.3)
for j in range(32):B('8a5839',-40+j*.389,156,3.36,.13,4.94,.167)
# The main pedestrian crossing is level beneath the overhead school galleries.
zone='CrossWalks'
for k in Y:
 for xx in (43,167):
  for j in range(-4,5):B('e4ddd2',xx*k+j*.72,130.5,.094,.41,3.85,.02)
 # leads from both classroom entrances to the cross-axis
 paving(69*k,113,69*k,148,3.35,pave,.08)
 paving(69*k,36.25,69*k,44,3.5,brick,.074)
for k in Y:
 for y in (238 if k<0 else 240,277):
  for j in range(-3,4):B('d9cec1',43*k+j*.74,y,.096,.4,3.32,.015)
# The west gate road passes the north edge of the stands, with a separate fork in the park.
zone='WestGarden'
def trail(points,width=3.8):
 for i,((x,y),(u,v)) in enumerate(zip(points,points[1:])):
  a=atan2(v-y,u-x)
  B(brick,(x+u)/2,(y+v)/2,.021+i*.0008,hypot(u-x,v-y)+.2,width,.053,a)
  # Use only the widest joint at a shared turn. A second cap flickers
  # through the first one, especially at the west gate fork.
  if (x,y)==(-412,130) and width<4:continue
  if (x,y)==(-433,294) and i==0:continue
  pole(brick,(x,y,.009),(x,y,.058),width*.5,20)
trail([(-385,8),(-408,17),(-426,41),(-427,74),(-419,103),(-412,130),(-417,163),(-430,200),(-432,250),(-433,294),(-433,307)])
trail([(-412,130),(-397,130),(-385,130)],4.8)
trail([(-412,130),(-443,155),(-476,167),(-492,194),(-492,231),(-474,260),(-435,270)])
trail([(-492,190),(-467,190)])
B(wood,-478.75,190,.065,13.5,3.8,.076)
trail([(-433,294),(-459,284),(-474,260)])
paving(-514,364,-385,364,4.3,brick)
B(water,-467,211,.022,34,55,.04)
for k in Y:
 B(marble,-467+17*k,211,.12,.34,55,.2)
 B(marble,-467,211+27.5*k,.12,34,.34,.2)
B(wood,-467,190,.064,10,12,.078)
for k in Y:
 for j in Y:solid(wood,-467+k*4,190+j*4,1.88,.34,.34,3.76)
B(ash,-467,190,3.79,10.4,10.4,.41)
for i in range(7):B(gray,-467,190,4.03+.23*i,10-i*1.25,10-i*1.25,.24)
for k in Y:
 solid(wood,-394,130+k*2.35,1.78,.39,.39,3.56)
 B(wood,-394,130+k*2.85,1,.21,1.02,1.85)
B(wood,-394,130,3.44,.77,5.96,.39)
B(ash,-394,130,3.78,1.94,6.61,.34)
for i in range(170):
 x,y=R(-516,-440),R(19,234)
 if -497<x<-442 and y>147:continue
 # Keep the randomly seeded grove off the diagonal approach to the pavilion.
 if -443<x<-412 and abs(25*(x+412)+31*(y-130))<2.5*hypot(25,31):
  x,y=-437.5,155.5
 tree(x,y,R(4,9),'gold' if i%4==0 else '')
for x in [-505,-443,-422]:
 for y in [42,84,116,173,217]:
  tree({(-422,84):-421,(-422,173):-424}.get((x,y),x),y,6.5,'willow')


# Red paths from open classroom courts to the ball courts and the gym forecourt.
zone='SportsWalks'
for k in Y:
 # Join the eight end landings to the outer sidewalks. Bend south of the
 # existing trees at the northern pair rather than paving through the trunks.
 for v in (58,111,162):
  paving(k*152.7,v,k*160.5,v,3.,brick,.068)
 path_chain([(152.7*k,215),(155.6*k,215),(155.6*k,212.45),(160.5*k,212.45)],3.,brick,.067)
 for y in [86.58,190.58]:  # between the two central pier rows
  paving(k*139,y,k*177,y,4,brick,.077)
paving(-250,8,-250,47,10,brick,.067)
paving(-250,26,-261,26,8,brick,.07)
paving(-250,47,-167,47,4,brick,.073)
# Keep the west end of the arcade connected to the west bank.
paving(-141,266,-127,266,3.3,brick,.063)
