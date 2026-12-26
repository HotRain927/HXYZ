# Photo references: campus album p.3, aerial 0.05/0.4/19.4 s, graduation 02/775, 03/777, 09/591.
# Estimated envelope. Local X along the court, north terrace opens only at the court level above the empty ground floor.
def sports_hall():
 global zone
 # Anchor the court independently of the east service wing.
 x,y=-308.5,36.3
 wing=4.5
 east=30.5+wing
 span_x=61+wing
 cx=wing/2
 steel='28313c';rust='c16a4c';ivory='edf0e9';pane='708a99'
 lift=4.40
 # All upper sports geometry is measured from the upper slab.
 offset=0.
 def pt(u,v,z):return x+u,y+v,z+offset
 def box(c,u,v,z,*dims):B(c,*pt(u,v,z),*dims)
 def mass(c,u,v,z,*dims):solid(c,*pt(u,v,z),*dims)
 def hit(u,v,z,*dims):col(*pt(u,v,z),*dims)
 def rod(c,p,q,r=.034,n=6,r2=None):pole(c,pt(*p),pt(*q),r,n,r2)
 def sign(t,c,u,v,z,size,a=0):
  o=txt(t,c,*pt(u,v,z),size,a)
  o.data.extrude=.007 if size<1.1 else .019
 zone='Gym'
 # Widen behind the original banks, keeping the court and all seat centres fixed.
 gallery=2.88+9*.42
 rear=12.56+9*.66
 clear=5.90
 wall=rear+clear
 outer=wall+.38
 door=1.86
 deck=lift+.082
 lintel=3.02
 entries={1:(8.85,2.60),-1:(-12.19,2.48)}
 # Leave the main hall open. Both outside doors lead past the washrooms.
 mass('cbd7d3',cx,0,.024,span_x,2*outer,.116)
 for k in Y:mass(ivory,cx,k*(wall+.19),lift/2,span_x,.38,lift)
 mass(ivory,-30.31,0,lift/2,.38,2*outer,lift)
 for lo,hi in [(-outer,-13.43),(-10.95,7.55),(10.15,outer)]:
  mass(ivory,east-.19,(lo+hi)/2,lift/2,.38,hi-lo,lift)
 for v,w in entries.values():
  mass(ivory,east-.19,v,(lift+3.02)/2,.38,w,lift-3.02)
  for k in Y:box(steel,east,v+k*w/2,1.57,.45,.066,3.)
  box(steel,east,v,3.067,.45,w+.08,.106)
  box('fffde9',east+.32,v,3.32,.11,1.38,.116)
 for u in (-24,-16,-8,0,8,16,24):
  for v in (-15,-7.5,0,7.5,15):
   box('677373',u,v,4.182,2.61,.34,.069)
   box('fffde9',u,v,4.14,2.49,.26,.02)
 offset=lift
 # Court slab with two cutouts. Close the slab again behind the cores.
 mass('b9c6c5',-2.19,0,-.048,56.62,2*outer,.26)
 mass('b9c6c5',28.31,0,-.048,4.38,27,.26)
 core_back=20.24
 mass('cbd7d3',30.5+wing/2,0,-.048,wing,2*outer,.26)
 for side in Y:
  mass('cbd7d3',28.31,side*(core_back+outer)/2,-.048,4.38,outer-core_back,.26)
  mass(ash,cx+side*(span_x/2+.04),0,14.89,1.19,2*outer+1.8,2.45)
  mass(ash,cx,side*(outer+.30),14.89,span_x,.99,2.45)
 mass(ivory,cx,-wall-.19,4.25,span_x,.38,8.5)
 for k in Y:
  edge=east if k>0 else 30.5
  mass(ivory,k*(edge+door)/2,wall+.19,4.25,edge-door,.38,8.5)
 mass(ivory,0,wall+.19,(8.5+lintel)/2,2*door,.38,8.5-lintel)
 mass(ivory,east-.19,0,4.25,.38,2*outer,8.5)
 mass(ivory,-30.31,0,6.84,.38,2*outer,13.68)
 # Standing-seam roof, seven real apertures with glazing, recessed west strip.
 blue='567da4'
 hit(cx,0,15.8,span_x,2*outer,.34)
 for j in range(8):
  lo=-30.1 if j==0 else -21.2+(j-1)*7.5
  hi=east-.4 if j==7 else -23.8+j*7.5
  box(blue,(lo+hi)/2,0,15.77,hi-lo,2*outer-.3,.31)
  box(ivory,(lo+hi)/2,0,15.59,hi-lo,2*outer-.3,.064)
 for j in range(7):
  u=-22.5+7.5*j
  for k in Y:box(blue,u,(outer+17.55)*.5*k,15.77,2.6,outer-17.55,.31)
 zone='GymSkin'
 for j in range(7):
  u=-22.5+7.5*j
  box(pane,u,0,16.025,2.6,35.1,.069)
  for k in Y:box(pewter,u+k*1.3,0,16.018,.105,35.24,.27)
  for v in range(-17,18,2):box('aab8c3',u,v,16.07,2.6,.087,.12)
 for j in range(143):
  u=-29.7+j*.45
  if abs(u-7.5*max(-3,min(3,round(u/7.5))))>1.34:
   box('7697b8',u,0,15.95,.039,2*outer-.35,.069)
 for side in Y:
  box('394052',cx+side*(span_x/2+.04),0,16.15,1.22,2*outer+1.82,.11)
  box('394052',cx,side*(outer+.30),16.15,span_x-1,.99,.11)
 box(gray,-28.07,0,16.005,3.87,37.6,.1)
 for v in (-13,-8,9,14):
  box(pewter,-28.2,v,16.4,1.98,2.2,.74)
  for i in range(10):box(steel,-29.01+.18*i,v,16.78,.092,1.8,.04)
 def fret(b,u,z,w,h,cols,rows):
  # Interlocking rectangular motifs on the bronze-red sun screens.
  step=w/cols
  for j in range(cols+1):b('a5553d',u-w/2+step*j,.452,z,.048,.11,h)
  for j in range(rows+1):b('b56750',u,.455,z-h/2+h*j/rows,w,.113,.054)
  for j in range(cols):
   for row in range(rows):
    a0=u+(j+.5-cols*.5)*step
    h0=z+(row+.5-rows*.5)*h/rows
    for sign in Y:
     b('e19d78',a0+sign*step*.243,.518,h0,.036,.042,h/rows*.52)
     b('d18b67',a0,.518,h0+sign*h/rows*.234,step*.529,.042,.035)
    b('cb8867',a0+.37*step*(-1)**row,.516,h0,.28*step,.054,.042)
 def elevation(cx,cy,a,count,pitch,entry):
  global zone
  def pos(u,v):return cx+u*cos(a)+v*sin(a),cy+u*sin(a)-v*cos(a)
  def b(c,u,v,z,w,d,h,hit=False):
   (solid if hit else B)(c,*pos(u,v),z+level,w,d,h,a)
  level=lift
  half=count*pitch/2
  zone='Gym'
  north=a==pi
  def pier_width(side):
   if abs(a)==pi/2:return outer-half+.08
   return 3.08+(wing if side==(-1 if north else 1) else 0)
  for side in Y:
   pier=pier_width(side)
   b(ash,side*(half+pier/2),.45,6.84-lift/2,pier,1.05,13.68+lift,True)
  if a!=-pi/2:b(pane,0,-.16,11.08,2*half,.1,5.16,True)
  for i in range(count+1):
   if i==count/2:continue
   b(ash,(i-count*.5)*pitch,.4,6.84-lift/2,.54,1.13,13.68+lift,True)
  zone='GymSkin'
  for i in range(count):
   u=(i+.5-count*.5)*pitch
   center=abs(u)<pitch
   grade=3.02 if entry and any(abs(u-v)<.2 for v,w in entries.values()) else .08
   b(steel,u,.032,(lift+grade)/2-lift,pitch,.09,lift-grade)
   b('304960',u,.095,(lift+grade)/2-lift,pitch-.08,.054,lift-grade-.10)
   for f in [-.5,-.25,0,.25]:
    b(steel,u+pitch*f,.158,(grade-lift)/2,.061,.124,lift-grade)
   for h in (grade+.05,3.47,4.26):b(steel,u,.17,h-lift,pitch,.101,.095)
   if north and center:
    k=1 if u>0 else -1
    for mid,width,base in [(k*door/2,door,lintel),(k*(door+pitch)/2,pitch-door,.082)]:
     b(steel,mid,.032,(8.5+base)/2,width,.09,8.5-base)
     b('41617b',mid,.095,(8.5+base)/2,width-.03,.05,8.48-base)
    for f0 in [0,.25,.5,.75]:
     stripe=k*pitch*f0
     base=lintel if abs(stripe)<door else .082
     b(steel,stripe,.158,(base+13.69)/2,.061,.124,13.69-base)
    for h in [3.46,5.29,7.67,8.51,10.04,11.82,13.58]:
     b(steel,u,.17,h,pitch,.101,.095)
    b(steel,k*(door+.055),-.04,(.082+lintel)/2,.11,.92,lintel-.082)
    b('bdcbd0',k*(door+.018),.425,(.082+lintel)/2,.036,.035,lintel-.082)
    continue
   base=.08
   b(steel,u,.032,(8.5+base)/2,pitch,.09,8.5-base)
   for j,(bottom,top) in enumerate([(.21,3.38),(3.48,4.22),(4.32,8.49)]):
    if bottom<base:continue
    b(['304960','556674','41617b'][j],u,.095,(bottom+top)/2,pitch-.09,.05,top-bottom)
   if not center:b('c8c7c1',u,.16,4.55,pitch-.4,.21,.94)
   for f in [-.5,-.25,0,.25]:
    b(steel,u+pitch*f,.158,(13.69+base)/2,.061,.124,13.69-base)
   for z0 in [base+.05,3.46,5.29,7.67,8.51,10.04,11.82,13.58]:
    b(steel,u,.17,z0,pitch,.101,.095)
   if not center:
    b('74463c',u,.28,10.15,pitch*.8,.09,2.26)
    fret(b,u,10.15,pitch*.79,2.23,4,4)
    for k in Y:b(rust,u,.47,10.15+1.15*k,pitch*.83,.15,.083)
  if north:
   b(steel,0,-.04,lintel+.105,2*door+.22,.92,.21,True)
   b('fffde9',0,-.04,lintel-.013,2.76,.16,.026)
   b('788582',0,-.12,.088,2*door,.58,.012)
   b('227552',0,-.53,lintel+.11,.86,.06,.29)
   txt('安全出口','fffde9',*pos(0,-.566),lift+lintel+.11,.17,0)
   for k in Y:
    b('efbf70',k*(door+.055),.43,1.017,.11,.025,.11)
  for side in Y:
   pier=pier_width(side)
   for z0 in (.39,4.55,8.51,13.53):
    b('818995',side*(half+pier/2),.99,z0,pier-.06,.038,.041)
  b(pewter,0,1,13.72,half*2+.26,.12,.092)
  if north:
   # Track side, frame 9: gold reveal line and deep central glazing.
   b('b28a6c',0,1.035,13.865,2*half+.3,.081,.055)
   for i in range(-3,4):b(steel,i*pitch/4,.238,9.945,.062,.075,7.32)
   for z in (6.86,7.95,9.32,10.72,12.13):b(steel,0,.24,z,2*pitch,.081,.065)
  if entry or a==pi:txt('文     体     馆','e59963',*pos(0,.96),lift+14.96,1.53,a)
  level=0.
  if not entry:return
  zone='Gym'
  span=34
  b(ash,0,2.7,4.21,span,5.73,.57,True)
  b(marble,0,2.74,4.54,span+.18,5.82,.113)
  zone='GymSkin'
  for side in Y:
   for u in ([3.5,6.8,10.96,16.67] if side>0 else [4.37,9.83,14.15,16.67]):
    b(ash,u*side,5.09,1.98,.53,.77,3.96,True)
   for mid,w in ([(5.15,2.77),(13.815,5.18)] if side>0 else [(7.10,4.93),(15.41,1.98)]):
    grille(*pos(side*mid,5.1),1.98,w,3.88,'bd5941',a,7)
    col(*pos(side*mid,5.1),1.98,w,.18,3.88,a)
    b('485364',side*mid,3,4.63,w,3.44,.105)
    for j in range(7):b(pewter,side*mid,1.55+j*.48,4.72,w,.074,.09)
   for u in (1,2.4,abs(entries[side][0])):b('fffde9',side*u,3.45,3.91,.65,.28,.053)
 elevation(x+east,y,pi/2,12,3.5,True)
 elevation(x-30.5,y,-pi/2,12,3.5,False)
 elevation(x,y+outer,pi,16,3.4375,False)
 elevation(x,y-outer,0,16,3.4375,False)
 # Two mirrored flights meet the north door on the playing floor.
 offset=0.
 zone='Gym'
 half=3.10
 steps=13
 going=.32
 run=steps*going
 far=half+run
 rise=(deck-.07)/2
 mid=.07+rise
 inner=outer+1.02
 lane=1.72
 front=inner+2*lane
 top_y=inner+lane/2
 bottom_y=inner+1.5*lane
 turn=far+1.02
 thickness=.49
 mass(ash,0,(wall+front)/2,deck-.056-thickness/2,2*half,front-wall,thickness)
 hit(0,(wall+front)/2,deck-.028,2*half,front-wall,.056)
 box(marble,0,(wall+front)/2,deck-.028,2*half,front-wall,.056)
 zone='GymSkin'
 def rail(p,q):
  a,b,z=p;d,e,h=q
  w=hypot(d-a,e-b)
  for lift,r in ((.47,.022),(1.08,.038)):
   rod(steel,(a,b,z+lift),(d,e,h+lift),r,8)
  n=ceil(w/.91)
  for j in range(n+1):
   t=j/n
   u=a+t*(d-a);v=b+t*(e-b);base=z+t*(h-z)
   rod(pewter,(u,v,base-.04),(u,v,base+1.08),.023,6)
  hit((a+d)/2,(b+e)/2,(z+h)/2+.51,.067,hypot(w,h-z),1.15,atan2(a-d,e-b),atan2(h-z,w))
 rail((-half,front-.06,deck),(half,front-.06,deck))
 for k in Y:
  # Open edge opposite the track. Only the upper flight meets this level.
  rail((k*half,inner+lane,deck),(k*half,front-.06,deck))
  rail((k*half,outer+.15,deck),(k*half,inner+.05,deck))
  end=far+2.04
  span=end-half
  center=(half+end)/2
  cornice=deck-.08
  for u in (half+.12,end+.12):
   mass(ash,k*u,front+.035,cornice/2,.24,.25,cornice)
  mass(ash,k*(end+.12),inner+.12,cornice/2,.24,.24,cornice)
  mass(ash,k*center,front+.036,cornice-.255,span,.24,.51)
  mass(ash,k*(end+.12),inner+lane,cornice-.255,.24,2*lane,.51)
  grille(x+k*center,y+front+.04,cornice/2-.195,span-.24,cornice-.59,'b9573b',pi,12)
  grille(x+k*(end+.12),y+inner+lane,cornice/2-.195,2*lane-.32,cornice-.59,'b9573b',pi/2,6)
  hit(k*center,front+.04,cornice/2,span,.16,cornice)
  hit(k*(end+.12),inner+lane,cornice/2,.16,2*lane,cornice)
  mass('878e91',k*turn,inner+lane,mid/2-.025,2.04,2*lane,mid-.05)
  mass(marble,k*turn,inner+lane,mid-.025,2.04,2*lane,.05)
  # Fill the blind strip behind the stair. Leave the central undercroft open.
  mass('747e88',k*center,(outer+inner)/2,mid/2,span,inner-outer,mid)
  for j in range(2):
   start=far if j else half
   direction=-k if j else k
   v=top_y if j else bottom_y
   foot=mid if j else .07
   for i in range(steps):
    u=k*start+direction*(i+.5)*going
    top=foot+rise*(i+1)/steps
    box('868c90',u,v,(top-.055)*.5,going,lane-.008,top-.055)
    box(marble,u,v,top-.0275,going,lane-.008,.055)
    box('ebebd8',u-direction*(going/2-.038),v,top+.003,.046,lane-.04,.006)
   angle=atan2(rise,run)
   hit(k*(half+run/2),v,foot+rise*.5-.097,lane-.02,hypot(run,rise)+.06,.19,-direction*pi/2,angle)
   for edge in Y:
    edge_v=v+edge*(lane*.5-.068)
    rail((k*start,edge_v,foot),(k*start+direction*run,edge_v,foot+rise))
  rail((k*(end-.06),inner+.065,mid),(k*(end-.06),front-.07,mid))
  for v in (inner+.065,front-.07):rail((k*far,v,mid),(k*(end-.06),v,mid))
  hit(k*(half+run/2),top_y,mid/2,run,lane,mid)
  hit(k*(half+run/2),inner+lane,mid/2,run,.058,mid)
  hit(k*half,top_y,(deck-.5)/2,.08,lane,deck-.5)
  box('fffde9',k*1.8,inner+lane,deck-.57,.71,.32,.04)
 # East stairs run north-south. Descend the same flights from the small landing.
 offset=lift
 zone='Gym'
 base=.082
 flight=(gallery-base)/3.
 near=13.50
 far_v=17.66
 pitch=(far_v-near)/13.
 slab=.115
 # Enclosed stair cores. The independent east gallery runs over the washrooms.
 core_top=gallery+3.20
 def opening(side,v,left,right,lo,hi,z,height,label):
  for a,b in ((left,lo),(hi,right)):
   mass(ivory,(a+b)/2,side*v,z+height/2,b-a,.16,height)
  mass(ivory,(lo+hi)/2,side*v,z+(height+2.42)/2,hi-lo,.16,height-2.42)
  for u in (lo,hi):box('577270',u,side*v,z+1.21,.076,.215,2.42)
  box('577270',(lo+hi)/2,side*v,z+2.42,hi-lo+.08,.215,.08)
  facing=-side if v<core_back else side
  box('235c59',(lo+hi)/2,side*v+.101*facing,z+2.69,1.28,.054,.326)
  sign(label,'fffde9',(lo+hi)/2,side*v+.134*facing,z+2.69,.196,0 if facing<0 else pi)
  box('e7bd65',(lo+hi)/2,side*v+.16*facing,z+.005,hi-lo,.10,.01)
 mass('cbd7d3',32.37,0,gallery-slab/2,4.5,2*wall,slab)
 mass('cbd7d3',28.06,0,gallery-slab/2,4.12,21.8,slab)
 for side in Y:
  mass('cbd7d3',0,side*(rear+clear/2),gallery-.14,52,clear,.28)
  mass('cbd7d3',28.06,side*(far_v+wall)/2,gallery-slab/2,4.12,wall-far_v,slab)
  mass('cbd7d3',27.0,side*(near+far_v)/2,gallery-slab/2,2.,far_v-near,slab)
  mass('cbd7d3',28.06,side*(near+10.9)/2,gallery-slab/2,4.12,near-10.9,slab)
  # Continuous side walls, capped stair head, and a central spine between flights.
  for u in (26.035,30.12):
   mass(ivory,u,side*(near+core_back)/2,(core_top-lift)/2,.16,core_back-near,core_top+lift)
   mass(ivory,u,side*(10.9+near)/2,core_top/2,.16,near-10.9,core_top)
  mass(ivory,28.1,side*(near+far_v)/2,(gallery-lift)/2,.092,far_v-near,gallery+lift)
  mass('c1ccca',28.06,side*(10.9+core_back)/2,core_top+.09,4.28,core_back-10.9+.16,.18)
  mass(ivory,28.06,side*core_back,(gallery-lift)/2,4.12,.16,gallery+lift)
  opening(side,near-.12,26.12,30.12,28.22,29.98,base-lift,lift-.26,'楼梯间  1F')
  opening(side,10.90,26.12,30.12,26.30,29.94,base,core_top-base,'楼梯间  2F')
  opening(side,core_back,26.12,30.12,28.18,29.97,gallery,3.20,'楼梯间')
  # Leave the mid-landing open for the turn on each level.
  for level in [base-lift/2,base+flight]:
   mass('c1ccca',28.14,side*(far_v+core_back)/2,level-.093,3.96,core_back-far_v,.186)
   box('fffde9',28.34,side*18.81,level-.225,1.28,.28,.05)
  mass('c1ccca',28.14,side*(near+10.95)/2,base+2*flight-.093,3.96,near-10.95,.186)
  rail((28.034,side*near,gallery),(28.034,side*far_v,gallery))
  rail((28.034,side*near,gallery),(30.00,side*near,gallery))
  box('e7bd65',29.08,side*(far_v+.15),gallery+.004,1.84,.14,.008)
  box('899693',cx,side*(wall-.018),gallery+.101,span_x-.8,.033,.2)
  box('899693',east-.41,side*(wall/2-.02),gallery+.101,.043,wall-.04,.2)
  rail((26.055,side*5,gallery),(26.055,side*10.84,gallery))
  rail((-25.95,side*rear,gallery),(-25.95,side*(wall-.03),gallery))
  for level in (base-lift,base):
   # One independent washroom immediately east of each stair landing.
   opening(side,near,30.20,34.62,30.62,32.13,level,3.12,'卫生间')
   mass(ivory,32.41,side*core_back,level+1.56,4.42,.16,3.12)
   mass(ivory,32.41,side*(near+core_back)/2,level+3.17,4.42,core_back-near+.16,.10)
   box('bccfcb',32.41,side*16.87,level+.012,4.40,6.56,.024)
   # Tiled wash counter, inset basins, mirrors, taps and screened cubicles.
   mass('9eaeac',34.25,side*15.02,level+.44,.68,2.64,.88)
   box(ivory,34.23,side*15.02,level+.886,.75,2.67,.075)
   for v in (14.43,15.63):
    box('86a3a6',34.585,side*v,level+1.59,.055,1.04,1.03)
    box('bbc9c7',34.17,side*v,level+.931,.43,.72,.023)
    rod(pewter,(34.46,side*v,level+.92),(34.46,side*v,level+1.12),.027)
    rod(pewter,(34.46,side*v,level+1.12),(34.26,side*v,level+1.12),.025)
   for i in range(4):
    v=16.50+i*1.19
    mass('c0cfca',33.58,side*v,level+1.06,2.06,.054,2.02)
    if i==3:break
    mass('718d90',32.54,side*(v+.595),level+1.04,.065,1.15,1.83)
    box(pewter,32.492,side*(v+.96),level+1.06,.053,.088,.22)
   for v in (15,18.52):
    box('fffde9',31.61,side*v,level+3.084,.26,1.35,.065)
  for v in (12,18.9):
   box('fffde9',28.21,side*v,core_top-.039,1.42,.245,.07)
  zone='GymSeats'
  for j in range(-2,3):
   u=27.10 if j%2 else 29.10
   v0=far_v if j%2 else near
   v1=near if j%2 else far_v
   climb=lift/2 if j<0 else flight
   z0=base+j*climb
   direction=side*(1 if j%2==0 else -1)
   slope=direction*atan2(climb,far_v-near)
   mid_v=side*(v0+v1)*.5
   length=hypot(far_v-near,climb)
   mid_z=z0+.5*climb
   hit(u,mid_v,mid_z-.098,1.964,length+.052,.18,0,slope)
   # A thin inclined soffit leaves headroom under the return.
   mesh('c3cdcc',[pt(u+k*.982,side*v,z+dz) for v,z in [(v0,z0),(v1,z0+climb)] for k,dz in [(-1,-.158),(1,-.158),(1,-.038),(-1,-.038)]],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)])
   for i in range(13):
    v=side*v0+direction*pitch*(i+.5)
    z=z0+(i+1)*climb/13
    box('abb6b5',u,v,z-.162,1.967,pitch,.265)
    box(marble,u,v,z-.027,1.976,pitch+.004,.054)
    box('eeece1',u,v-direction*(pitch*.5-.034),z+.003,1.92,.042,.007)
   for k in Y:
    rail((u+k*.904,side*v0,z0),(u+k*.904,side*v1,z0+climb))
  zone='Gym'
  # A separate stair landing at the top is level with the rear aisle.
  for h in [base+flight*2-.116,gallery-.165]:
   box('fffde9',28.34 if h<5 else 27.03,side*(12.18 if h<5 else 18.83),h-.105,1.21,.21,.052)
  for j in range(10):
   u=-24+6*j
   box('fffde9',u,side*(rear+clear/2),11.81,1.22,.16,.052)
   rod(pewter,(u,side*(rear+clear/2),11.815),(u,side*(rear+clear/2),14.08),.017)
 # The landing continues past two diagonal openings, with no side room.
 zone='Gym'
 mass(ivory,19,0,1.37,.2,10.,2.56)
 mass('cbd7d3',24.56,0,2.765,11.12,10.,.23)
 for side in Y:
  outline=[(19,5),(30.12,5),(30.12,10.79),(26,10.79),(26,11.1),(25.1,11.1)]
  faces=[tuple(range(5,-1,-1)),tuple(range(6,12))]+[(i,(i+1)%6,(i+1)%6+6,i+6) for i in range(6)]
  mesh('cbd7d3',[pt(u,v*side,h) for h in (2.65,2.88) for u,v in outline],
       [face[::side] for face in faces])
  hit(28.06,side*7.895,2.765,4.12,5.79,.23)
  for j in range(12):
   start=19+j*6.1/12
   hit((start+26)/2,side*(5+(j+.5)*6.1/12),2.765,26-start,6.1/12,.23)
  rail((19,5*side,2.88),(25.1,11.1*side,2.88))
  mass(ivory,26,8.035*side,4.77,.12,6.07,3.78)

  for start,end in [(5,5.62),(7.38,7.95),(9.85,11.1)]:
   v=(start+end)*.5
   mass(ivory,14+v,side*v,1.365,(end-start)*sqrt(2),.2,2.57,side*pi/4)
  for start,end in [(5.62,7.38),(7.95,9.85)]:
   v=(start+end)*.5
   mass(ivory,14+v,side*v,2.47,(end-start)*sqrt(2),.2,.36,side*pi/4)
  for v,w in [(6.50,1.76),(8.90,1.90)]:
   for k in Y:
    box('5d7977',14+v+k*w/2,side*(v+k*w/2),1.20,.084,.29,2.24,side*pi/4)
   box('708c89',14+v,side*v,2.30,w*sqrt(2)+.09,.29,.085,side*pi/4)
   box('227552',14+v-.11,side*(v+.11),2.506,.62,.05,.203,-side*3*pi/4)
   sign('安全出口','fffde9',14+v-.136,side*(v+.136),2.506,.13,-side*3*pi/4)
   box('869999',14+v,side*v,.104,w*sqrt(2)-.07,.27,.009,pi/4*side)
  for u,v in [(28.4,9.2),(24.9,9.2),(25.1,5.4),(22.43,6.52)]:
   box('697976',u,side*v,2.632,1.21,.32,.038)
   box('fffde9',u,side*v,2.61,1.15,.265,.019)
  rail((26.04,side*10.75,2.88),(30.08,side*10.75,2.88))
 box('cbd7d3',28.07,0,.096,4.07,21.6,.021)
 zone='GymStage'
 rail((19.03,-5,2.88),(19.03,5,2.88))
 # Enamel panels and skirting seen from the court, continuous across the returns.
 for i in range(-4,5):box('a0b4b3',18.891,i*1.1,1.37,.017,.014,2.55)
 for z in (.77,1.46,2.15):box('a0b4b3',18.891,0,z,.017,10.,.013)
 box('758986',18.887,0,.172,.025,10.,.14)
 for side in Y:
  spans=[(5,5.62),(7.38,7.95),(9.85,11.1)]
  for a,b in spans:
   v=(a+b)/2
   for z in (.77,1.46,2.15):box('a0b4b3',14+v-.077,side*(v+.077),z,(b-a)*sqrt(2),.017,.013,side*pi/4)
   box('758986',14+v-.08,side*(v+.08),.172,(b-a)*sqrt(2),.026,.14,side*pi/4)
 for v in (-3.6,-1.2,1.2,3.6):
  box(pane,19.036,v,3.4,.034,2.35,.90)
 box('bd2526',18.963,0,3.49,.05,9.50,.78)
 sign('少年意气赴山海   笃行奋进摘星辰','ffdd83',18.926,0,3.49,.415,-pi/2)
 for j in range(5):
  v=(j-2)*4.15
  box('264767',east-.57,v,10.86,.082,3.82,4.48)
  for i in range(21):
   box('385d7f',east-.646,v+(i-10)*.18,10.86,.11,.12,4.47,.29)
  box(ivory,east-.62,v+2.08,10.86,.29,.32,4.73)
 # East bank, facing the screen. The two stepped aisles are independent
 # of the seat risers, keeping full headroom at ground level.
 zone='GymSeats'
 for side in Y:
  v=2.57*side
  for i in range(18):
   u=20.06+(i+.5)*.33
   top=2.88+.21*(i+1)
   box('dfae51' if side>0 else '24bfb4',u,v,(top+2.88)/2,.33,1.34,top-2.88)
   box(ivory,u-.125,v,top+.006,.038,1.32,.012)
  hit(23.03,v,4.67,1.33,hypot(5.94,3.78)+.06,.19,-pi/2,atan(3.78/5.94))
 # Wrap the blue outer blocks over the two chamfers (photos 583/620).
 # Each higher row can take more seats without covering the diagonal walkway.
 for side in Y:
  rail((20.06,5.08*side,2.88),(25.99,10.40*side,gallery))
 for j in range(9):
  h=3.30+.42*j
  u=20.39+j*.66
  wing=1.76+.66*j
  edge=3.24+wing/2
  n=int(wing/.53)
  for v,w,count,shell in [(-edge,wing,n,'1860ad'),(0,3.8,7,'d4312c'),(edge,wing,n,'1860ad')]:
   box('bbcbcb',u,v,(h+2.88)/2,.66,w,h-2.88)
   hit(u,v,(h+3.62)/2,.66,w,h-2.14)
   for i in range(count):
    cy=v+w*((i+.5)/count-.5)
    box('3e4955',u,cy,h+.175,.24,.11,.35)
    box(shell,u,cy,h+.344,.415,.47,.08)
    back=[(-.23,.33),(.23,.33),(.23,.67),(.18,.745),(-.18,.745),(-.23,.67)]
    mesh(shell,[pt(u+.134+b*.126+d,cy-a,h+b) for d in [-.03,.03] for a,b in back],
         [tuple(range(6)),tuple(reversed(range(6,12)))]+[(i,i+6,(i+1)%6+6,(i+1)%6) for i in range(6)])
 # Two-layer space frame. The diagonals connect the two offset chord grids.
 zone='GymTruss'
 for i in range(23):
  u=-30+2.93*i
  box(ivory,u,0,14.06,.105,2*outer-.30,.12)
  if i==22:continue
  box(ivory,u+1.465,0,15.44,.094,2*outer-.30,.105)
  for j in range(16):
   v=-24+3*j
   for p in Y:
    for q in Y:rod(ivory,(u+1.465,v+1.5,15.44),(u+1.465+1.465*p,v+1.5+1.5*q,14.06),.04,5)
 for j in range(17):
  v=-24+3*j
  box(ivory,cx,v,14.06,span_x-.5,.104,.12)
  box(ivory,cx,v+1.5,15.44,span_x-.5,.084,.098) if j<16 else None
 for j in (-12,-6,0,6,12):
  rod('a33932',(-30,j,13.81),(30,j,13.81),.052)
  for i in range(-24,25,6):
   rod(steel,(i,j,14.06),(i,j,13.42),.027)
   rod(pewter,(i,j,13.55),(i,j,13.31),.16,12,.34)
   rod('fffde9',(i,j,13.31),(i,j,13.265),.295,12)
 for side in Y:
  v=side*11.34
  box('c7cdd0',0,v,12.64,60.15,1.52,1.24)
  box(steel,0,side*14.96,12.16,60.15,5.7,.19)
  for i in range(-27,28,2):
   box(pewter,i,v,12.64,.042,1.55,1.27)
   rod(pewter,(i,v,13.26),(i,v,14.16),.029)
   rod(ivory,(i,v-side*.76,12.46),(i,v-side*.89,12.46),.225,12,.26)
   rod(steel,(i,v-side*.89,12.46),(i,v-side*.91,12.46),.166,12)
  for i in range(-25,26,5):
   if side>0 and i==0:continue
   box(ivory,i,side*(wall-.28),10.42,.69,.55,3.8)
   box(steel,i,side*(wall-.59),10.69,.36,.32,.84)
  for i,ch in enumerate('一中因你而骄傲' if side>0 else '十八而至大任始承'):
   u=(i-(3 if side>0 else 3.5))*4.49*side
   if side<0:u+=1 if u>0 else -1
   box('ce3530',u,side*16.8,10.19,1.85,.054,2.28)
   for k in Y:
    box('ef9860',u,side*16.8,10.19+k*1.09,1.87,.068,.056)
    rod(steel,(u+k*.8,side*16.8,11.29),(u+k*.8,side*16.8,12.11),.013)
   sign(ch,'ffe3a2',u,side*16.755,10.19,1.48,0 if side>0 else pi)
 # Both banks have a flat front cross-aisle. Entry flights climb away from
 # the central section of the stands. Narrow side aisles continue up the raked deck.
 for side in Y:
  zone='Gym'
  if side<0:mass(ivory,0,-14.875,1.47,52,7.55,2.82)
  else:
   # The front aisle bridges the full-width passage through the north stand.
   for k in Y:
    mass(ivory,k*(26+door)*.5,14.875,1.47,26-door,7.55,2.82)
    mass(ivory,k*(door+.095),(18.65+wall)/2,1.45,.19,wall-18.65,2.73)
    box('809696',k*(door-.013),(11.1+wall)/2,.191,.026,wall-11.1,.191)
    box('a0b7b8',k*(door-.011),(11.1+wall)/2,1.04,.022,wall-11.1,.06)
    for v in (11.16,wall-.07):box(steel,k*(door-.03),v,1.32,.06,.11,2.46)
   mass('cbd7d3',0,(11.1+wall)/2,2.745,2*door,wall-11.1,.27)
   box('cbd7d3',0,(11.1+wall)/2,.095,2*door,wall-11.1,.025)
   for v in (12.33,15.08,17.83,20.58,23.33):
    box(steel,0,v,2.566,1.53,.31,.076)
    box('fffde9',0,v,2.517,1.44,.24,.024)
   box('227552',0,11.049,2.742,.92,.071,.238)
   sign('安全出口','fffde9',0,11.001,2.74,.156)
  for row in range(9):
   h=2.88+(row+1)*.42
   box('bbcbcb',0,side*(12.89+.66*row),(2.88+h)/2,52,.66,h-2.88)
  zone='GymSeats'
  for k in Y:
   # Raised landing and access from court level
   mass('78baba',k*13.35,side*10.33,2.77,2.1,1.58,.22)
   for j in range(16):
    u=k*(7.18+.32*(j+.5));top=.08+(j+1)*.175
    box('73c6be',u,side*10.33,(top+.08)/2,.32,1.58,top-.08)
    box('e0ebe9',u-.125*k,side*10.33,top+.002,.048,1.58,.014)
    if j%3==0:box(steel,u,side*9.56,top+.46,.043,.048,.94)
   hit(k*9.74,side*10.33,1.385,1.56,hypot(5.12,2.8)+.08,.2,-k*pi/2,atan(2.8/5.12))
   rod(steel,(k*7.18,side*9.56,1.13),(k*12.3,side*9.56,3.93),.045)
   hit(k*9.74,side*9.56,1.98,.067,hypot(5.12,2.8),1.1,-k*pi/2,atan(2.8/5.12))
   for u in (12.32,13.36,14.39):box(steel,k*u,side*9.56,3.4,.06,.06,1.05)
   box(pane,k*13.35,side*9.56,3.38,2.06,.041,.91)
   box(steel,k*13.35,side*9.56,3.93,2.12,.075,.064)
   hit(k*13.35,side*9.56,3.4,2.11,.085,1.05)
   for start,end in [(0,12.3),(14.4,26)]:
    mid=k*(start+end)/2
    box(pane,mid,side*11.12,3.37,end-start,.05,.94)
    box(steel,mid,side*11.12,3.93,end-start,.066,.069)
    hit(mid,side*11.12,3.4,end-start,.079,1.05)
    for j in range(11):box(steel,k*(start+(end-start)*j/10),side*11.12,3.4,.058,.058,1.05)
   for aisle in (5.3,15.8,24.98):
    color='deaa4e' if aisle==15.8 else '1abcb8'
    for j in range(18):
     h=2.88+.21*(j+1)
     box(color,k*aisle,side*(12.56+.33*j),h-.098,1.54,.33,.22)
     box(ivory,k*aisle,side*(12.58+.33*j),h+.013,1.51,.041,.01)
    hit(k*aisle,side*15.53,4.67,1.53,hypot(5.94,3.78)+.06,.19,0,side*atan(3.78/5.94))
   for row in range(9):
    v=side*(12.99+.66*row)
    h=3.30+.42*row
    for left,right,n,color in [(0,4.48,8,'1860ad'),(6.14,14.96,16,'d4312c'),(16.65,24.1,13,'1860ad')]:
     shell='d4312c' if left==0 and row<6 else color
     hit(k*(left+right)/2,v-.1*side,(h+3.62)/2,right-left,.66,h-2.14)
     for j in range(n):
      u=k*(left+(j+.5)*(right-left)/n)
      box('3e4955',u,v,h+.175,.11,.24,.35)
      box(shell,u,v,h+.344,.47,.415,.08)
      # A rounded, swept seat back with a raised top lip.
      back=[(-.23,.33),(.23,.33),(.23,.67),(.18,.745),(-.18,.745),(-.23,.67)]
      mesh(shell,[pt(u+a*side,v+side*(.134+b*.126+d),h+b) for d in [-.03,.03] for a,b in back],
           [tuple(range(6)),tuple(reversed(range(6,12)))]+[(i,i+6,(i+1)%6+6,(i+1)%6) for i in range(6)])
  for k in Y:
   for j in range(10):
    v=12.56+.66*j
    z=2.88+.42*j
    box(ivory,k*25.9,side*v,z+.34,.07,.066,1.39)
   rod(steel,(k*25.9,side*12.56,3.92),(k*25.9,side*18.5,7.7),.048)
   hit(k*25.9,side*15.53,5.19,.12,7.04,1.32,0,side*atan(3.78/5.94))
 zone='GymStage'
 # Pale large-format wall panels, trim and stair stringers below the stands.
 for side in Y:
  for k in Y:
   for i in range(19):box('a0b4b3',k*(3.86+1.22*i),side*11.091,1.49,.011,.015,2.76)
   for h in (.75,1.46,2.17):box('a0b4b3',k*14.88,side*11.091,h,22.2,.015,.012)
   box('758986',k*14.88,side*11.086,.15,22.2,.028,.13)
   rod(steel,(k*7.18,side*9.519,.133),(k*12.3,side*9.519,2.92),.094,6)
   box(steel,k*13.35,side*9.519,2.805,2.1,.105,.16)
   box(steel,k*14.29,side*9.687,1.44,.135,.14,2.83)
 # Playing surface: 28 x 15 m, rose aprons, lanes, circle, white lines.
 zone='GymCourt'
 teal='29bdb4';rose='e05174';chalk='faf9ee';red='bd2526'
 box(teal,0,0,.087,55.19,22.18,.008)
 box(rose,0,0,.094,30.8,17.37,.006)
 box(teal,0,0,.10,28,15,.005)
 box(chalk,0,0,.114,.054,15,.005)
 rod(rose,(0,0,.103),(0,0,.108),1.8,64)
 ring(chalk,x,y,lift+.118,1.775,.055,64)
 for k in Y:
  box(rose,k*11.1,0,.106,5.8,4.9,.005)
  box(chalk,k*14,0,.114,.061,15,.005)
  box(chalk,0,k*7.5,.114,28,.058,.005)
  box(chalk,k*8.2,0,.114,.05,4.9,.005)
  ring(chalk,x+k*8.2,y,lift+.117,1.78,.054,60)
  a=0 if k<0 else pi
  ring(chalk,x+12.425*k,y,lift+.117,6.724,.055,72,a-1.38,a+1.38)
  ring(chalk,x+12.425*k,y,lift+.117,1.23,.047,26,a-pi/2,a+pi/2)
  for j in Y:
   box(chalk,k*11.1,2.45*j,.114,5.8,.051,.005)
   box(chalk,k*12.57,j*6.62,.114,2.86,.053,.005)
   for n in range(4):box(chalk,k*(9.04+.93*n),j*2.54,.114,.058,.2,.005)
  # Padded mobile goals, with two practice baskets along north sideline.
 def goal(u,v,a):
  def loc(p):
   dx,dy,z=p
   return u+dx*cos(a)-dy*sin(a),v+dy*cos(a)+dx*sin(a),z
  def bar(c,start,end,r):rod(c,loc(start),loc(end),r,8)
  def b(c,dx,dy,z,w,d,h):box(c,*loc((dx,dy,z)),w,d,h,a)
  hit(*loc((3.85,0,.5)),2.44,1.31,.88,a)
  hit(*loc((2.89,0,1.77)),.59,1.2,2.52,a)
  b(red,3.85,0,.54,2.43,1.33,.87)
  b('9b2024',2.82,0,1.47,.48,1.26,2.58)
  for j in Y:
   bar(steel,(4.72,j*.48,.93),(2.68,j*.4,3.63),.082)
   bar(steel,(3.19,j*.42,.94),(2.74,j*.4,3.63),.113)
   bar(steel,(2.68,j*.4,3.63),(.5,j*.39,3.27),.082)
   b(chalk,.349,j*.895,3.555,.064,.05,1.05)
   b(chalk,.349,j*.299,3.35,.04,.045,.47)
   b(chalk,.349,0,3.555+j*.51,.057,1.8,.044)
   b(chalk,.349,0,3.35+j*.22,.044,.62,.044)
  b(pane,.387,0,3.555,.046,1.79,1.05)
  b(red,.373,0,3.01,.088,1.85,.088)
  b(red,.29,0,3.13,.19,.18,.048)
  for i in range(14):
   def rim(j,h,r):return (cos(j*tau/14)*r,sin(j*tau/14)*r,h)
   bar('e04c23',rim(i,3.13,.228),rim(i+1,3.13,.228),.017)
   for k in Y:bar(chalk,rim(i,3.125,.222),rim(i+k,2.74,.137),.007)
 for k in Y:
  goal(k*12.425,0,pi if k<0 else 0)
  goal(15.7 if k>0 else -19,6.19,pi/2)
 # West end video wall and acoustic treatment.
 zone='GymStage'
 box(steel,-29.880,0,7.44,.47,15.25,8.82)
 box('162432',-29.620,0,7.44,.08,14.96,8.48)
 sign('滑 县 一 中','f8dfad',-29.558,0,8.06,1.49,pi/2)
 sign('文    体    馆',ivory,-29.550,0,6.32,.52,pi/2)
 for k in Y:
  for j in range(22):
   box('bac5c4',-30.040,k*(8+j*.43),7.28,.13,.068,11.84)
  box(steel,-29.990,k*10.25,1.35,.19,2.52,2.64)
  for j in Y:box('9eb5b6',-29.870,k*10.25+.593*j,1.32,.105,1.158,2.47)
  box('30875c',-29.890,k*10.25,2.92,.16,.69,.251)
  sign('安全出口',ivory,-29.780,k*10.25,2.92,.139,pi/2)
 # Red display panels below the west screen (photo 591).
 box('9c2a23',-29.790,0,1.56,.22,15.35,2.93)
 for i in range(14):
  v=(i-6.5)*1.08
  box('d44932',-29.653,v,1.56,.065,1.055,2.78)
  box('ef955f',-29.609,v,2.714,.03,.84,.043)
  box('ef955f',-29.609,v,.383,.03,.84,.03)
 hit(-29.790,0,1.56,.42,15.35,2.93)
 # Keep the south sideline clear in normal court use.
 for i in range(-3,4):box('a0b4b3',i*1.22,-11.091,1.49,.011,.015,2.76)
 for h in (.75,1.46,2.17):box('a0b4b3',0,-11.091,h,7.56,.015,.012)
 box('758986',0,-11.086,.15,7.56,.028,.13)
 # The two sets of side banners in photos 774/776 face the playing area.
 for k in Y:
  for i,ch in enumerate('前程似锦' if k==1 else '未来可期'):
   u=(16.35 if k>0 else -19.96)+(1.5-i)*3.31
   v=-8.923 if k<0 else -8.21
   mass('40434a',u+1.076,v,.147,.63,.59,.112)
   rod(pewter,(u+1.076,v,.154),(u+1.076,v,8.63),.044,8)
   hit(u+1.076,v,4.36,.09,.09,8.49)
   rod(pewter,(u-1.12,v,8.57),(u+1.14,v,8.57),.038,8)
   box('e74529',u,v,5.24,2.037,.043,6.62)
   sign(ch,'fff5db',u,v+.037,5.37,1.45,pi)
   sign('滑县第一高级中学','fff5db',u,v+.035,8.17,.123,pi)
   hit(u,v,5.24,2.04,.048,6.62)
 for side in Y:
  for k in Y:
   box(red,k*19.9,side*11.05,3.46,10.1,.055,.82)
   sign('拼搏终有获   前路生繁花' if k>0 else '少年意气赴山海   笃行奋进摘星辰','ffdd83',k*19.9,side*11,3.46,.447,0 if side>0 else pi)
 box('d32f23',0,11.03,3.49,9.06,.068,1.47)
 box('d32f23',0,11.03,4.77,9.06,.068,1.02)
 sign('青春不散场  此去皆晴朗','fff0d4',0,10.97,4.77,.547)
 for u in [-4.56,4.56]:box(steel,u,11.07,4.07,.056,.06,2.68)
 box(steel,0,11.07,5.36,9.15,.072,.064)
 sign('再见了！一中校友，常回家看看！','ffedd7',0,10.97,3.52,.513)
sports_hall()

zone='GymForecourt'
B(brick,-223,27.7,.041,102,33.4,.072)
B('bcb5a7',-306.25,63.54,.033,67,6.3,.058)
B('c4b9a9',-267.25,36.3,.064,12.6,49.56,.044)
for sy in [11.56,21.2,30.8,43.8]:
 B(line,-212.42,sy,.088,77,.095,.01)
for j in range(10):
 x=-244+j*7.07
 for y in (19.15,32.85,42.12):
  B(marble,x,y,.244,2.48,2.48,.352)
  B('647441',x,y,.422,2.19,2.19,.038)
  col(x,y,.24,2.46,2.46,.37)
  for k in Y:
   B('dad4c5',x+k*1.17,y,.449,.23,2.56,.11)
   B('dad4c5',x,y+k*1.17,.449,2.15,.23,.11)
  tree(x,y,6.4+(j*3+int(y))%5*.58)
 if j==9:continue
 for y in [15,37.48]:
  u=x+3.535
  B('284261',u,y,.782,1.54,2.75,.094)
  B('3b70ae',u,y,.837,1.51,2.73,.025)
  for k in Y:
   B(white,u+.745*k,y,.852,.02,2.72,.005)
   B(white,u,y+1.35*k,.852,1.5,.025,.005)
   B('355781',u,y+k*.91,.433,1.18,.134,.73)
   B('28313c',u,y+k*.91,.144,1.34,.26,.131)
  B(white,u,y,.852,.017,2.72,.005)
  B('283c4e',u,y,.93,1.81,.026,.157)
  B(white,u,y,1.011,1.81,.03,.017)
  col(u,y,.465,1.53,2.74,.793)
for i in range(6):
 x=-237+i*5
 solid(dark,x,12.08,1.56,.15,.15,3.04)
 if i<5:
  B('466576',x+2.5,12.5,3.18,5.02,2.54,.19)
  bench(x+2.5,12.12)
