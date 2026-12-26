# Anchor details based on the actual overhead pass and the supplied ground photographs.
zone='InscribedStone'
solid('8e8880',0,18,.168,17.58,5.87,.214)
solid('d5d3cd',0,18,.369,16.87,5.32,.39)
B(lawn,0,18,.583,16.69,5.17,.127)
B('716750',0,15.07,.157,17.226,.09,.154)
for i in range(96):
 x=(i-47.5)*.1793
 outline=[(-.09,-.062),(.062,-.062),(.062,.062),(-.061,.062),(-.061,-.024),(.022,-.024),(.022,.022),(-.021,.022)]
 for (x0,z0),(x1,z1) in zip(outline,outline[1:]):
  B('d6bd8a',x+.5*(x0+x1),15.014,.157+.5*(z0+z1),abs(x1-x0)+.013,.018,abs(z1-z0)+.013)
for j in range(12):
 x=-7.887+1.434*j
 mesh('dcd6cc',[(x+i,15.04,.232) for i in [-.709,.709]]+[(x+i,15.45,.623) for i in [-.709,.709]],[(0,1,3,2)])
 t=txt('富强 民主 文明 和谐 自由 平等 公正 法治 爱国 敬业 诚信 友善'.split()[j],'a52b30',x,15.219,.449,.435)
 t.rotation_euler.x=.763
for k in Y:
 B(marble,8.457*k,18,.473,.266,5.438,.329)
 B(white,8.457*k,18,.644,.28,5.471,.041)
B(marble,0,20.592,.51,16.98,.233,.23)
col(0,18,1.85,11.47,2.57,2.86)
# One continuous irregular gneiss boulder with a vertical shear on the right.
zone='Gneiss'
verts=[];faces=[];N=292;M=38
for j in range(M):
 v=j/(M-1)
 for i in range(N):
  t=i*tau/N
  px=copysign(abs(cos(t))**.47,cos(t));py=copysign(abs(sin(t))**.43,sin(t))
  x=5.92*px*(1-.058*v-.084*v**13)+.072*sin(11*px+v*3)+.027*sin(72*px+v*6)
  a=x+.202*sin(1.61*x+v*3)+v*.39
  cut=.533*exp(-((x+v*1.131-2.48)/.226)**2)+.224*exp(-((a+3.69)/.17)**2)
  y=18+py*(1.301+.141*sin(a*3.8)+.072*sin(a*12.7)+.058*sin(21.3*a+3*v)+R(-.027,.027)-.33*v**12-cut)
  z=.528+v*(2.596+.115*sin(x*.83)+.075*sin(x*2.3)+.073*cos(a*4)+.043*cos(a*12)+.04*sin(t*81)-.262*abs(px)**12)
  verts.append((x,y,z))
  if j:faces.append(((j-1)*N+i,(j-1)*N+(i+1)%N,j*N+(i+1)%N,j*N+i))
verts.append((0,18,3.21))
for i in range(N):faces.append(((M-1)*N+i,(M-1)*N+(i+1)%N,M*N))
faces.append(tuple(reversed(range(N))))
mesh('c3b8ad',verts,faces)
zone='GrassBlades'
for i in range(4850):
 x=R(-8.26,8.26);y=R(15.583,20.4)
 if abs(x)<5.7 and abs(y-18)<1.14:continue
 h=R(.041,.159);a=R(0,6.28);mesh(random.choice(['4f7129','648535','88963d','a7a653']),[(x-.019,y,.642),(x+.019,y,.642),(x+.094*sin(a),y+.094*cos(a),.642+h)],[(0,1,2)])
zone='StoneBook'
for k in Y:
 vs=[];fs=[]
 for i in range(25):
  t=i/24
  for dy in [-1.84,1.84]:vs.append((k*(t*2.92+.014),114+dy,1.736+.203*sin(t*pi*.95)-.058*t+dy*.088))
  if i>0:
   j=2*i;face=(j-2,j,j+1,j-1);fs.append(face if k==1 else face[::-1])
 mesh('e6e1d7',vs,fs)
 for j in range(24):
  for side in Y:
   a,b=vs[j*2+(side>0)],vs[j*2+2+(side>0)]
   mesh('aca392',[a,b,(b[0],b[1],1.391),(a[0],a[1],1.391)],[(0,1,2,3)])
   pole(gold,a,b,.023,5)
 u=txt('崇 文\n尚 德' if k<0 else '砺 志\n慕 远','644531',1.5*k,114,1.93,.758)
 u.rotation_euler.x=.088
B(brick,0,143.11,.097,6,24,.036)
zone='LED_Sign'
B('d4d2c5',0,173.35,10.803,32,3.64,.349)
for i in range(-4,5):
 x=i*3.671
 B(marble,x,173.38,10.53,.208,3.61,.285)
 for v in (172.36,173.52):
  pole(dark,(x+1,v,10.61),(x+1,v,10.68),.145,12)
  pole('fffde9',(x+1,v,10.598),(x+1,v,10.619),.117,12)
zone='GraduationBoard'
B('23232c',0,171.624,11.736,30.62,.487,2.253)
B('351e24',0,171.355,11.736,30.412,.07,2.057)
for k in Y:
 B('bcb9ab',0,171.326,11.736+1.071*k,30.622,.104,.084)
 B(pewter,15.268*k,171.326,11.736,.087,.11,2.126)
for i in range(37):B('211b21',0,171.302,10.75+i*.053,30.423,.018,.009)
sign=txt('祝毕业生前程似锦，一路顺风。','ff5b59',0,171.253,11.72,1.614)
sign.data.extrude=.012
sign.name='GraduationMessage'
zone='LED_Sign'
for k in Y:
 B('1d3346',k*2.86,177.69,5.83,1.63,.12,3.5)
 for dx in [2.03,3.7]:B(pewter,k*dx,177.52,5.83,.115,.17,3.5)
 pole(gold,(k*2.19,177.49,5.23),(k*2.19,177.49,6.3),.045,8)
B(pewter,0,177.46,7.76,7.5,.5,.34)
for i in range(-6,7):
 if i==0:continue
 for j in range(8):B('737479',i*4.22,175.054,1.19+j*1.22,.832,.055,.023)

