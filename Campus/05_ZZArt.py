# East court. Winter photo 7537173892071165243g8, gallery g5 and album P5. Positions estimated in metres.
# No changes to seeded trees or the two unobstructed dining axes.
def study_garden():
 global zone
 zone='ReadingGallery'
 # Forecourt edge, teaching block to dining promenade, and cross connection to dorm street.
 paving(149,229,149,273.1,2.65,brick,.081)
 for y in (240,264):paving(145,y,149,y,2.65,brick,.085)
 for y in (250,271):
  paving(149,y,160.49,y,2.65,brick,.084)
  for i in range(-3,4):B('dedbd1',167+1.28*i,y,.054,.57,2.85,.008)
 paving(145,271,149,271,2.65,brick,.087)
 paving(145,250,149,250,2.65,brick,.087)
 for y in (250,271):
  for x in (162,172):B('c0b7a8',x,y,.061,.38,2.91,.024)
 # Through passage between the grove and dorm sidewalk. The readers are
 # on the south side. Keep the long path at x=149 free of all posts.
 cx,cy=153.1,250.0
 def xy(i,r):
  t=i*pi/3+pi/2
  return Vector((cx+r*cos(t),cy+r*sin(t),0))
 def rail(c,p,q,z,r):
  pole(c,(*p.xy,z),(*q.xy,z),r,8)
 timber='7a452a';stain='56311f';tile='474347'
 # Index all hexagons from the north corner so the posts, roof and deck
 # share one rotation. Keep the entry flush with the pedestrian surface.
 def deck(c,r,z,h):
  verts=[(*xy(i,r).xy,v) for v in (z,h) for i in range(6)]
  mesh(c,verts,[(5,4,3,2,1,0),(6,7,8,9,10,11)]+[(i,(i+1)%6,(i+1)%6+6,i+6) for i in range(6)])
 deck(marble,3.12,.015,.089)
 deck(wood,3.02,.089,.098)
 for i in range(6):
  p=xy(i,2.84);q=xy(i+1,2.84)
  dx=(q-p).normalized();a=atan2(dx.y,dx.x)
  for z,r,h,c in [(.14,.206,.20,marble),(.34,.136,2.77,timber),(2.75,.17,.12,stain),(2.87,.216,.12,timber),(2.99,.28,.13,stain)]:
   pole(c,(*p.xy,z),(*p.xy,z+h),r,12)
  col(*p.xy,1.61,.29,.29,3.03)
  for z,w,h in [(2.79,.16,.096),(3.07,.21,.22),(3.24,.26,.105)]:
   B(timber,*((p+q)*.5).xy,z,2.93,w,h,a)
  # Rectangular fretwork visible under the eaves in the blossom close-up.
  for j in range(6):
   mid=p+dx*(.445+j*.39)
   for off,z,w,h in [(-.147,2.918,.031,.238),(.147,2.948,.031,.177),
                     (0,3.021,.31,.033),(.043,2.87,.222,.032),(-.059,2.904,.031,.10)]:
    B(timber,*(mid+dx*off).xy,z,w,.057,h,a)
  for j in [-1,1]:
   r=p if j==1 else q
   pole(timber,(*r.xy,2.33),(*(r+j*.58*dx).xy,2.83),.067,8)
  # Omit the west and east benches and their colliders.
  if i not in (1,4):
   # Pull the bench ends back from the through lane. Keep both handrails
   # between the posts and move the seat supports with their slats.
   middle=(p+q)*.5+dx*(.11 if abs(q.y-cy)>abs(p.y-cy) else -.11)
   for j in range(4):
    v=middle+Vector((cos(a+pi/2),sin(a+pi/2),0))*(.04+j*.115)
    B(wood,*v.xy,.57,2.0,.105,.076,a)
   inward=Vector((-sin(a),cos(a),0))
   for j in range(11):
    r=middle+dx*((j-5)*.19)
    pole(timber,(*(r+inward*.078).xy,.57),(*(r-inward*.09).xy,1.08),.039,8)
   rail(stain,p-inward*.09,q-inward*.09,1.08,.067)
   rail(timber,p+inward*.075,q+inward*.075,.53,.057)
   m=middle+inward*.20
   col(*m.xy,.57,2.02,.56,1.02,a)
   for j in [-1,1]:B(stain,*(m+dx*.75*j).xy,.33,.14,.44,.41,a)
  def roofpoint(u,v):
   aa=xy(i,3.50);bb=xy(i+1,3.50)
   tip=Vector((cx,cy,4.58));row=aa.lerp(bb,u)
   row.z=3.24+.43*(2*u-1)**4
   return row.lerp(tip,v)-Vector((0,0,.24*sin(pi*v)))
  for j in range(19):
   u=j/19
   for t in range(6):
    v=t/6
    pp=roofpoint(u,v);qq=roofpoint(u,v+1/6)
    coords=[pp,roofpoint(u+1/19,v),qq] if t==5 else [pp,roofpoint(u+1/19,v),roofpoint(u+1/19,v+1/6),qq]
    mesh(tile,[tuple(b) for b in coords],[tuple(range(len(coords)))])
    pole('594b42' if j else '694731',pp,qq,.023 if j else .084,6)
   pole(timber,roofpoint(u,0),roofpoint(u+1/19,0),.088,8)
  pole(stain,roofpoint(0,0),(*(xy(i,3.65).xy),3.95),.099,8,.028)
 pole(stain,(cx,cy,4.47),(cx,cy,4.78),.195,12,.091)
 ball(timber,cx,cy,4.84,.118,.118,.15,12)
 col(cx,cy,3.53,5.4,5.4,.51)
 # Short planting strips along the street, kept clear of path openings.
 for y,d in [(235,6),(244.8,5.7),(258,11),(266.6,3.6)]:
  hedge(159.7,y,1.17,d,.55)
 global court_trees
 court_trees=[(146.1,246),(155.8,255.6),(157.8,261.8),(152,235),(151.9,268)]
 for x,y in court_trees:col(x,y,1.1,.19,.19,2.2)
study_garden()

# Hand-modelled casting profiles. Local forward is -Y, Z is vertical.
def bronzes():
 global zone
 metal='735035';patina='504531';edge='a57b48';stone='d5d3cd';relief='aaa394'
 def figure(x,y,a,pose):
  sage=pose.startswith('sage')
  stand=pose=='stand'
  cross=pose=='cross'
  flat=pose=='prone'
  c=stone if sage else metal
  trim=relief if sage else patina
  high='dcd6cc' if sage else edge
  def p(u,v,h):return (x+u*cos(a)-v*sin(a),y+u*sin(a)+v*cos(a),h)
  def seg(v,w,r,t=None,m=c):pole(m,p(*v),p(*w),r,10,t)
  def oval(u,v,h,rx,ry,rz,m=c):ball(m,*p(u,v,h),rx,ry,rz,12)
  def profile(rows,pleats=0,m=c):
   vs=[];fs=[];n=20
   for i,(v,h,rx,ry) in enumerate(rows):
    for j in range(n):
     t=j*tau/n
     d=1+pleats*(sin(7*t+i*.12)+.52*cos(4*t))
     vs.append(p(rx*d*cos(t),v+ry*d*sin(t),h))
     if i:
      u=(i-1)*n+j;w=(i-1)*n+(j+1)%n
      fs.append((u,w,w+n,u+n))
   fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
   mesh(m,vs,fs)
  seat=.93 if stand else .21 if cross else .61 if sage else .54
  if not (cross or stand or flat):
   if sage:
    for z,w,d,h in [(.097,.82,.79,.16),(.35,.64,.66,.38),(.55,.78,.76,.12)]:B(stone,*p(0,.05,z),w,d,h,a)
   else:
    profile([(0,.02,.26,.25),(.02,.13,.275,.25),(.01,.435,.211,.228),(0,.53,.238,.22)],.083,patina)
  if flat:
   for j in Y:
    seg((j*.11,.11,.195),(j*.16,.57,.116),.116,.078)
    seg((j*.16,.57,.116),(j*.12,.78,.48+j*.065),.086,.058)
    seg((j*.12,.76,.46+j*.065),(j*.115,.916,.552+j*.065),.079,.062,trim)
   profile([(-.08,.055,.15,.36),(-.09,.16,.19,.41),(-.22,.298,.21,.334),(-.397,.41,.19,.151)],.05)
   head_v,head_h=-.55,.565
   book_v,book_h=-.809,.116
   shoulder_v,shoulder_h=-.39,.32
  else:
   for j in Y:
    knee=(j*(.12 if stand else .284 if cross else .155),-.055 if stand else -.31 if cross else -.405,.53 if stand else .17 if cross else seat-.042)
    foot=(j*(.165 if stand else -.165 if cross else .19),.075*j if stand else -.402 if cross else -.414+.083*j,.127)
    seg((j*.115,.007,seat),knee,.132,.098)
    oval(*knee,.102,.103,.104)
    seg(knee,foot,.10,.065)
    seg(foot,(foot[0],foot[1]-.148,.084),.077,.067,trim)
   hh=.61 if sage else .54
   lean=-.04 if sage else -.075 if stand else -.154
   if sage:
    profile([(-.17,.10,.36,.39),(-.12,.306,.328,.396),(-.138,.57,.34,.42),(-.099,.731,.292,.302),(.0,.83,.23,.17)],.074)
   profile([(0,seat-.062,.191,.15),(.0,seat+.075,.21,.155),(.5*lean,seat+.208,.177,.138),(lean,seat+hh-.072,.245,.15),(lean,seat+hh,.19,.108),(lean,seat+hh+.026,.094,.098)],.04)
   head_v,head_h=lean-.052,seat+hh+.167
   book_v,book_h=lean-.356,seat+.262
   shoulder_v,shoulder_h=lean,seat+hh-.09
   for j in Y:seg((0,lean-.143,seat+hh-.158),(j*.11,lean-.089,seat+hh+.008),.016,.011,trim)
   if not sage:
    for k in range(3):oval(0,lean-.151,seat+hh-.224-.061*k,.009,.009,.009,high)
  # Neck, jaw, nose bridge, brows, ears and combed locks.
  seg((0,head_v+.067,head_h-.206),(0,head_v,head_h),.083,.071)
  profile([(head_v-.04,head_h-.137,.055,.061),(head_v-.022,head_h-.087,.098,.102),(head_v,head_h+.021,.116,.131),(head_v+.016,head_h+.108,.096,.106),(head_v+.02,head_h+.144,.042,.046)])
  seg((0,head_v-.128,head_h+.008),(0,head_v-.15,head_h-.055),.014,.022)
  for j in Y:
   oval(j*.111,head_v,head_h-.031,.022,.025,.042)
   seg((j*.02,head_v-.128,head_h+.005),(j*.078,head_v-.096,head_h+.011),.012,.008,trim)
   seg((j*.028,head_v-.127,head_h-.014),(j*.065,head_v-.111,head_h-.013),.006,.004,trim)
  seg((-.031,head_v-.129,head_h-.084),(.031,head_v-.129,head_h-.084),.006,.005,trim)
  profile([(head_v+.064,head_h-.097,.085,.066),(head_v+.04,head_h+.019,.127,.12),(head_v+.013,head_h+.071,.13,.144),(head_v+.029,head_h+.14,.092,.106),(head_v+.034,head_h+.166,.034,.05)],.042,trim)
  if sage:
   oval(0,head_v+.063,head_h+.177,.073,.063,.054)
   for j in range(-4,5):
    u=j*.017
    seg((u,head_v-.104,head_h-.096),(u*.52,head_v-.176,head_h-.34+.024*abs(j)),.021,.005)
   if pose=='sage1':
    B(trim,*p(0,head_v+.033,head_h+.184),.258,.24,.089,a)
  elif pose in ('seat2','cross'):
   oval(0,head_v+.17,head_h+.005,.059,.066,.072,trim)
   seg((0,head_v+.158,head_h),(0,head_v+.201,head_h-.251),.062,.027,trim)
  for j in Y:
   shoulder=(j*.185,shoulder_v,shoulder_h)
   elbow=(j*.26,shoulder_v-.155,.105 if flat else shoulder_h-.263)
   hand=(j*.177,book_v+.008,book_h-.016)
   if sage and j==1:hand=(.103,book_v-.026,book_h+.159)
   oval(*shoulder,.105,.096,.105)
   seg(shoulder,elbow,.10,.128 if sage else .074)
   oval(*elbow,.092,.09,.08)
   seg(elbow,hand,.141 if sage else .076,.101 if sage else .045)
   oval(*hand,.052,.066,.05,high)
   if not sage:
    # V-fold and layered page edge, text block pitched back toward the reader.
    for dz,m,w in [(-.019,trim,.211),(.0,high,.20),(.01,c,.193)]:
     vs=[p(j*u,book_v+v,book_h+dz+.32*u-.36*v) for u,v in [(0,-.109),(w,-.109),(w,.109),(0,.109)]]
     mesh(m,vs,[(0,1,2,3)])
    seg((0,book_v-.109,book_h+.02),(j*.202,book_v-.109,book_h+.091),.009,.009,high)
  if sage:col(x,y,.814,.77,1.35,1.55,a)
  elif flat:col(*p(0,.03,.265),.58,1.82,.45,a)
  else:col(*p(0,-.135,.87 if stand else .49 if cross else .67),.57,.76,1.74 if stand else .98 if cross else 1.34,a)
 zone='Readers'
 for f in [(152.1,245.4,2.28,'seat1'),(153.53,244.29,2.68,'seat2'),(154.73,246.77,-.88,'prone'),(156.25,244.6,-2.51,'stand'),(157.1,246.32,-1.56,'cross')]:figure(*f)
 zone='Inquiry'
 # Recess between the footbridge and hedge. Face the walk, leave the bank accessible.
 B(stone,-38.4,176.51,.064,1.83,4.55,.123)
 B('dcd6cc',-39.093,176.51,.617,.06,1.238,.211)
 figure(-38.46,175.04,pi+.26,'sage1')
 figure(-38.46,177.98,-.26,'sage2')
 for z,h,w,d in [(.18,.14,1.12,1.27),(.38,.36,.89,1.06),(.608,.157,1.16,1.32),(.72,.082,1.21,1.39)]:
  B(stone,-38.54,176.51,z,w,d,h)
 col(-38.54,176.51,.415,1.21,1.39,.83)
 for k in range(5):
  x=-38.73+.105*k
  pole(relief,(x,176.28,.81),(x,176.75,.81),.05,12)
  for yy in (176.27,176.76):pole(stone,(x,yy-.013,.81),(x,yy+.013,.81),.037,10)
 txt('孔子问道于老子','675c4a',-39.126,176.51,.617,.134,-pi/2).data.extrude=.006
bronzes()

def landmarks():
 global zone
 def seal(p,r,colour):
  # A low relief reading of the seal from the album header.
  for path in [[(-.74,.06),(.74,.06)],[(-.45,-.58),(-.08,.72),(.08,.72),(-.21,-.34),(.57,-.34)],[(.39,.45),(.18,-.55)], [(-.51,-.43),(-.19,-.65),(.57,-.65)]]:
   for a,b in zip(path,path[1:]):pole(colour,p(*(r*u for u in a)),p(*(r*u for u in b)),r*.052,8)
 def arc(p,r,w,c):
  for i in range(64):
   a=tau*i/64;b=tau*(i+1)/64
   pole(c,p(r*cos(a),r*sin(a)),p(r*cos(b),r*sin(b)),w,6)
 zone='Sundial'
 # At the edge of the raised forecourt, between planters, off both dining axes.
 x,y=126,271.2
 for z,w,d,h,c in [(.127,2.23,1.61,.134,'57585c'),(.41,1.93,1.31,.49,'43474b'),(.729,2.16,1.52,.158,'57585c'),(.844,1.64,1.09,.115,'d5d3cd')]:
  B(c,x,y,z,w,d,h)
 col(x,y,.8,2.07,1.42,1.52)
 col(x,y,1.88,1.64,.94,1.21)
 for j in Y:
  pole('d5d3cd',(x+j*.55,y,.865),(x+j*.26,y,1.405),.193,12,.248)
  for i in range(32):
   def curl(t):
    r=.292-.22*t
    return (x+j*(.39+r*cos(t*9)),y+.16,1.18+r*sin(t*9))
   pole('dcd6cc',curl(i/32),curl((i+1)/32),.071,7)
 center=Vector((x,y,1.943))
 normal=Vector((0,.814,.581)).normalized()
 def p(u,v):return center+Vector((-u,-.581*v,.814*v))+normal*.095
 # The top of the face recedes from the viewer.
 pole('d5d3cd',center-normal*.083,center+normal*.083,.851,72)
 for r in (.35,.544,.757,.826):arc(p,r,.009,'aaa394')
 for i in range(96):
  t=tau*i/96;u,v=cos(t),sin(t)
  pole('867760',p(u*.754,v*.754),p(u*(.56 if i%4==0 else .701),v*(.56 if i%4==0 else .701)),.008 if i%4 else .013,6)
 seal(p,.321,'867760')
 pole('a57b48',center+normal*.078,center+normal*1.18,.035,12,.009)
 pole('735035',center+normal*.078,center+normal*.16,.087,16,.052)
 zone='WestSeal'
 # Keep the roundabout tree; set the plinth inside its western rim.
 for z,w,d,h,c in [(.262,1.72,4.84,.218,'57585c'),(.467,1.35,4.51,.202,'43474b'),(.663,1.06,4.15,.201,'57585c')]:
  B(c,-394.85,307,z,w,d,h)
 col(-394.85,307,.4,1.72,4.84,.68)
 pole('735035',(-394.63,307,2.342),(-395.05,307,2.342),1.73,72)
 col(-394.85,307,2.34,.43,3.29,3.23)
 def face(u,v):return (-395.098,307-u,2.342+v)
 for r in (1.195,1.30,1.629):arc(face,r,.034,'a57b48')
 seal(face,1.17,'a57b48')
 for i in range(48):
  t=tau*i/48
  ball('a57b48',*face(1.456*cos(t),1.456*sin(t)),.028,.036,.036,6)
landmarks()

