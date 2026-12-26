random.seed(2903)
# Mirrored footprints in Blender metres, including projecting galleries.
plant_clearances=[(52,64,60,97),(52,64,164,201),(26.8,132.2,281.6,350.2)]
for row in (52,105,156,209):
 plant_clearances.extend([(51.9,148.8,row-8.25,row+8.25),
                         (85.3,121.2,row+8,row+14.3),
                         (132.9,148.7,row+8,row+(25.3 if row in (52,156) else 14.3))])
def planting_gap(x,y):
 return min(hypot(max(lo-abs(x),0,abs(x)-hi),max(front-y,0,y-back))
            for lo,hi,front,back in plant_clearances)
leafcols={'629639':(87,132,48),'69994b':(70,122,53),'449344':(63,109,37),'76893a':(118,142,43),'bd4b31':(206,127,40),'dd9ea2':(228,163,162),'86b159':(122,162,53)}
arbs={}
for i,(c,rgb) in enumerate(leafcols.items()):
 zone='Plant_'+str(i)
 arbs[zone]=[]
 pole('6c5043',(0,0,0),(.04,.03,5.22),.191,9,.066)
 for j in range(12):
  t=j*2.39996+.138*i
  h=R(2.15,2.85)+j*.232
  r=R(1.26,1.69)*(1-.64*(j/12)**3)
  p=Vector((0,0,h))
  q=Vector((r*.55*cos(t),r*.55*sin(t),h+.663))
  pole('6c5043',p,q,.076,6,.054)
  for branch in range(4):
   a=t+.524*(branch-1.5)
   top=Vector((cos(a)*r*R(.863,1.163),sin(a)*r*R(.863,1.163),h+R(.94,1.95)))
   pole('785b41',q,top,.052,5,.014)
   for b in range(4):
    aa=a+1.55*b+R(-.34,.34)
    length=R(1.22,1.861)
    pitch=R(.336,1.16) if i!=6 or b==0 else R(-1.493,-.96)
    w=Vector((-sin(aa),cos(aa),R(-.42,.42)))*length*.59
    direction=Vector((cos(aa)*cos(pitch),sin(aa)*cos(pitch),sin(pitch)))*length
    p0=top-.224*direction
    mesh(c,[tuple(p0-w),tuple(p0+w),tuple(p0+w+direction),tuple(p0-w+direction)],[(0,1,2,3)])
for idx,(x,y,h,kind) in enumerate(trees):
 n={'gold':4,'pink':5,'willow':6}.get(kind,random.randrange(4))
 arbs['Plant_'+str(n)].append((x,y,h))
zone='GardenEdges'
for k in Y:
 for v in [15,36,119,137,217,354]:
  for i in range(25):
   x=k*(54+3.91*i)
   if min(abs(abs(x)-q) for q in (54,69,78,106,113,114,141))<3.45:continue
   for j in range(6):
    ang=R(0,tau)
    w=Vector((cos(ang),sin(ang),.08))*R(.66,1.13)
    h=Vector((.069,.081,R(.643,1.34)))
    ctr=Vector((x+R(-.81,.81),v+R(-.26,.26),0))
    tint=random.choice(['69994b','449344','76893a'])
    # The north bed used to follow the wall through the stair and gallery.
    # Move shrubs off the sill, omitting any that still intersect the returns.
    if v==15 and k<0:
     if -85<ctr.x<-52:continue
     if -132<ctr.x<-85:ctr.y+=4.6
    if v==217:ctr.y+=2.25
    if v==36:ctr.y+=2.05  # keep the south sidewalk clear
    if planting_gap(ctr.x,ctr.y)<w.length+.35:continue
    mesh(tint,[tuple(ctr-w),tuple(ctr+w),tuple(ctr+w+h),tuple(ctr-w+h)],[(0,1,2,3)])


# Use existing clustered leaf meshes, preserving the original planted rows.
for i,(xx,yy) in enumerate(court_trees):
 arbs['Plant_4'].append((xx,yy,3.68+i*.23))
