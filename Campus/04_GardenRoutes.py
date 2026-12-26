# Plan coordinates in metres. North is +Y. Ground collision is at .07 m.
# The transverse walk on the south bank stays separate from the bridge.
zone='WestCourt'
def paving(x0,y0,x1,y1,width=4,mat=pave,h=.064):
 assert x0==x1 or y0==y1
 dx,dy=abs(x1-x0),abs(y1-y0)
 x=(x0+x1)/2;y=(y0+y1)/2
 B('88847b',x,y,h-.035,dx+width+.24,dy+width+.24,.05)
 B(mat,x,y,h-.016,dx+width,dy+width,.032)
def path_chain(points,width=4,mat=pave,h=.064):
 for i,(a,b) in enumerate(zip(points,points[1:])):
  paving(*a,*b,width,mat,h+.002*(i%2))

# West dining forecourt, bypass on the west bank and teaching building entrances.
paving(-141,226,-141,278,5,brick,.084)
path_chain([(-141,226),(-132,226),(-132,225),(-43,225)],2.6)

paving(-141,253,-167,253,4.2)

paving(-43,238,-17,238,4.4,brick)
paving(-33,224,-33,277,4,pave,.057)
paving(-30,277,30,277,4.6,brick,.056)

paving(17,240,30,240,4.4,brick)
for k in Y:
 paving(30*k,277,43*k,277,4.6,brick,.062)
 paving(k*43,273,k*43,277,4.5,pave,.072)
 paving(k*141,277,k*167,277,4,brick)
 paving(k*43,277,k*141,277,5,pave,.069)
 # Front apron meets the loggia. Align the four spurs with the glazed door bays.
 B(pave,k*83.3,281.22,.049,98.4,3.56,.032)
 for u in (37.5,43,78,114):
  paving(k*u,277,k*u,281.2,3.4 if u==37.5 else 4.,brick,.075)
 for u in [57,100,130]:
  lamp(k*u,281,k)
for x in (-151,152):
 for y in [233,246,260,269]:
  if x==152 or (x==-49 and y==260):continue
  tree(x,y,5.4+(y%4)*.6,'willow' if x==-134 else '')
# These coordinates follow the five runs in the aerial. The long side of
# the classroom wing is at the left of the original (west-up) photograph.
zone='LotusWalk'
bridge_points=[(-54,229),(-81,229),(-81,236),(-110,236),(-110,260),(-119,260)]
paving(-43,229,-54,229,4.44,brick,.076)
paving(-119,260,-141,260,4.44,brick,.076)
path_chain(bridge_points,4.68,'363940',.087)
path_chain(bridge_points,4.26,'57585c',.099)
for (x,y),(u,v) in zip(bridge_points,bridge_points[1:]):
 length=hypot(x-u,y-v)
 for i in range(1,round(length/.79)):
  f=i/round(length/.79)
  B('33373a',x+f*(u-x),y+f*(v-y),.104,.018 if x!=u else 4.27,4.27 if x!=u else .018,.005)
def marker_stone():
 # Freestanding gneiss marker. Characters read from right to left.
 x,y=-136.1,256.4
 vs=[];fs=[];n=64
 for j in range(19):
  q=j/18
  for i in range(n):
   a=tau*i/n
   dx=copysign(abs(cos(a))**.51,cos(a))
   dy=copysign(abs(sin(a))**.56,sin(a))
   w=1-.14*q-.42*q**9
   u=dx*w*1.86+.07*sin(5*q+dy*2)
   v=dy*(.55-.25*q**8)+.017*cos(7*u+5*q)
   if dy<-.65 and abs(u)<1.09 and .32<q<.79:v=-.57
   vs.append((x+v,y-u,.014+q*(2.02+.105*sin(u*4+.2)-.23*abs(dx)**6)))
   if j:
    b=(j-1)*n+i;c=(j-1)*n+(i+1)%n
    fs.append((b,c,c+n,b+n))
 fs.append(tuple(range(18*n,19*n)))
 mesh('c3b8ad',vs,fs)
 col(x,y,1,1.14,3.43,2)
 for i,char in enumerate('清水园'):
  ob=txt(char,'a41d17',x-.608,y+(i-1)*.635,1.086,.606,-pi/2)
  ob.data.extrude=.034
 for i in range(4):B('a12c21',x-.604,y+1.035,1.29-i*.119,.034,.069,.091)
 # Square garden lantern by the path.
 pole('343b3e',(-137.13,253.9,.07),(-137.13,253.9,3.89),.067,8)
 B(dark,-137.13,253.9,3.71,.12,1.42,.108)
 B(cream,-137.13,253.42,3.24,.39,.39,.55)
 for sign in Y:
  B(dark,-137.13,253.42,3.24+sign*.304,.54,.54,.078)
  for d in Y:B(dark,-137.13+.19*sign,253.42+.19*d,3.24,.038,.038,.6)
marker_stone()
def parapet(points):
 for index,((x,y),(u,v)) in enumerate(zip(points,points[1:])):
  dx=abs(x-u);dy=abs(y-v);n=ceil((dx+dy)/2.18)
  for z,h,t,c in [(.117,.177,.26,'25282e'),(.493,.083,.205,'43474b'),(.545,.023,.222,'67696b')]:
   B(c,(x+u)/2,(y+v)/2,z,dx+t,dy+t,h)
  for j in range(n+int((u,v)==points[-1])):
   a=x+(u-x)*j/n;b=y+(v-y)*j/n
   B('3a3c40',a,b,.324,.276,.276,.288)
   if j==0 or j==n or (j%5==0 and n-j>=3):
    B('1e2429',a,b,.576,.37,.37,.056)
    B('f5f0d9',a,b,.796,.262,.262,.386)
    for r in Y:
     for t in Y:B('24282e',a+r*.145,b+t*.145,.8,.035,.035,.41)
    B('1e2429',a,b,1.013,.353,.353,.059)
    B('282e33',a,b,1.055,.26,.26,.033)
  col((x+u)/2,(y+v)/2,.38,dx+.25,dy+.25,.65)
for sign in Y:
 d=sign*2.17
 parapet([(-54,229+d),(-81+d,229+d),(-81+d,236+d),(-110+d,236+d),(-110+d,260+d),(-119,260+d)])
def near_bridge(x,y,pad):
 return any(min(a,c)-pad<=x<=max(a,c)+pad and min(b,d)-pad<=y<=max(b,d)+pad for (a,b),(c,d) in zip(bridge_points,bridge_points[1:]+[(-141,260)]))

# North-bank gallery. Follow the shore from its midpoint to the avenue under the skywalk.
zone='WestPergola'
def gallery_arc(t,offset=0):
 s=1-t
 x=-93*s**3-204*s*s*t-174*s*t*t-48.5*t**3
 y=268*s**3+810*s*s*t+798*s*t*t+251.5*t**3
 dx=25*s*s+20*s*t+9.5*t*t
 dy=2*s*s-8*s*t-14.5*t*t
 a=atan2(dy,dx)
 return x-offset*sin(a),y+offset*cos(a),a

def gallery_span(c,t0,t1,off,z,w,h,hit=False):
 x,y,_=gallery_arc(t0,off)
 u,v,_=gallery_arc(t1,off)
 args=((x+u)/2,(y+v)/2,z,hypot(u-x,v-y)+.018,w,h,atan2(v-y,u-x))
 if hit:col(*args)
 else:B(c,*args)

# Continuous deck with shared edges avoids triangular cracks at the bend.
for i in range(180):
 pts=[]
 for t,side in [(i,-2.14),(i+1,-2.14),(i+1,2.14),(i,2.14)]:
  x,y,a=gallery_arc(t/180,side)
  pts.append((x,y,.098))
 mesh(wood,pts,[(0,1,2,3)])
 x,y,a=gallery_arc(i/180)
 B('493e36',x,y,.099,.012,4.26,.004,a)
# Both sides follow the same curve. Space uprights along each edge independently.
rail_finish='412c20'
frame_finish='493427'
for i in range(30):
 l=i/30;r=(i+1)/30
 for side in [-2,2]:
  gallery_span(frame_finish,l,r,side,3.14,.21,.19)
  gallery_span('4b443d',l,r,side,.068,.25,.064)
  gallery_span('77756e',l,r,side,.303,.28,.51)
  gallery_span('39261d',l,r,side,.59,.29,.113)
  gallery_span(rail_finish,l,r,side,1.56,.28,3.05,True)
  x,y,a=gallery_arc(l,side);u,v,_=gallery_arc(r,side)
  n=round(hypot(x-u,y-v)/.207)
  for j in range(n):
   x,y,a=gallery_arc(l+(j+.5)/(30*n),side)
   B(rail_finish,x,y,1.84,.081,.163,2.48,a)
for i in range(16):
 for side in [-2,2]:
  x,y,a=gallery_arc(i/15,side)
  solid(frame_finish,x,y,1.59,.17,.19,3.12,a)
for j in range(81):
 x,y,a=gallery_arc(j/80)
 B(frame_finish,x,y,3.17,.12,4.36,.16,a)
for t in [.10,.82]:
 x,y,a=gallery_arc(t,-2.142)
 B('e6e4da',x,y,2.02,1.03,.036,.88,a)
paving(-48.5,251.5,-43,251.5,3.85,brick,.078)
paving(-95,268,-93,268,3.6,brick,.074)
paving(-95,268,-95,277,3.6,brick,.075)
paving(-127,266,-127,277,3.3,brick,.06)
for x in [-134,-106,-89,-70,-54]:
 tree(x,273.38,5.35,'willow' if x==-89 else '')
 # A recessed grass verge with a flush stone edge, south of the paving.
 for side in Y:B('88847b',x+side*.58,273.38,.027,.085,1.16,.044)
 for side in Y:B('88847b',x,273.38+side*.54,.027,1.10,.08,.044)
for y in [233,246,260,273]:
 lamp(-145,y,1)


zone='EastCourtWalks'
# Centre the branches between rows of octagonal tree seats.
for y in [240,264]:
 paving(43,y,143.4,y,4.2,'cbb79c',.079)
for x in [78,114]:
 paving(x,224,x,277,4.3 if x in [78,114] else 3.8,pave,.086)
 for y in [240,264]:
  B('d4bb95',x,y,.088,4.8,4.8,.014)
  ring('a0795e',x,y,.099,1.65,.058)
paving(33,224,33,277,4)
paving(30,240,43,240,4.2,brick,.068)

paving(54,228,141,228,3.8,pave,.075)
for x in [50,144]:
 for y in ([233,252,271] if x==50 else [234,245,257]):
  lamp(x,y);hedge(x,y,1.32,6)

# Flush boundaries for walks beside fixed walls. Recessed stone margins
# separate the actual continuous walking line from columns and door reveals.
zone='WestCourt'
for side in Y:
 u=side*30
 B(pave,u,234.18,.073,26,2.44,.023)
 for yy,w in [(232.85,.22),(235.48,.16)]:B('88847b',u,yy,.072,26,w,.018)
for xx,lo,hi in [(160.71,159.61,161.81),(174.18,173.10,175.26)]:
 # The crosswalk stripes and tree pits remain uninterrupted.
 for low,high in [(236.8,248.51),(251.49,269.51),(272.49,274.45)]:
  B(pave,(lo+hi)/2,(low+high)/2,.045,hi-lo,high-low,.033)
  for edge in [lo,hi]:B('88847b',edge,(low+high)/2,.047,.092,high-low,.032)
