# Public-facing labels are independent of the mesh keys used by Godot.
# 2023 student map, opening-day and flag-raising photographs.
def frontage():
 global zone
 zone='SchoolTrim'
 for name,k,y in [('A',-1,78.5),('C',-1,182.5),('D',1,182.5),('B',1,78.5)]:
  number,title=SCHOOL_TITLES[name]
  x=k*48.72
  for r,dx,c in [(.51,.0,'9c6537'),(.482,.044,'dfb267'),(.448,.089,'992f25')]:
   pole(c,(x-k*dx,y,3.86),(x-k*(dx+.046),y,3.86),r,36)
  txt(number,'ffe4a5',x-k*.17,y,3.86,.72,-k*pi/2)
  for j in Y:
   for i in range(3):
    B('fffde9',49.62*k,y+j*(.93+1.44*i),3.303,.148,.48,.033)
   B('692c29',48.91*k,y+j*4.69,1.675,.13,.43,3.29)
   for h in (.17,3.22):B('c89960',48.83*k,y+j*4.69,h,.045,.45,.033)
  if name=='B':
   for z,phrase in [(12.3,'说好普通话'),(8.3,'写好规范字')]:
    for i,t in enumerate(phrase):
     v=y+(2-i)*2.19
     B('dfddd2',k*50.64,v,z,.102,1.94,1.38)
     B('f3f1e9',k*50.574,v,z,.042,1.84,1.28)
     txt(t,'932923',k*50.51,v,z,.99,-pi/2)
 zone='ForumLetters'
 B('e1dbcd',0,171.932,4.42,7.46,.195,1.47)
 for u in [-3.69,3.69]:B('aba596',u,171.8,4.42,.075,.1,1.48)
 for h in (3.72,5.15):B('9f9b91',0,171.785,h,7.45,.11,.057)
 for j in range(-7,8):
  for u in (-1.36,1.36):
   if abs(j*4+u)>29.8:continue
   B('adb2b1',j*4+u,173.385,15.85,1.03,.066,1.51)
 zone='EntryTrim'
 # Thin metal returns and tile joints of the inset south gate.
 for k in Y:
  x=13.45*k
  for side in Y:
   B('d6cdbc',x+side*.537,-3.005,5,.048,.146,7.25)
   B('e3ddd0',x,-3.04,5+side*3.606,1.16,.209,.075)
  for j in range(1,10):
   B('52575d',k*11.889,0,j*1.055,.03,5.8,.021)
  for j in range(5):B('52575d',k*11.889,(j-2)*1.05,5.24,.03,.021,10.47)
  B('263338',k*11.68,-1.39,1.59,.47,2.98,3.18)
  B('42636a',k*11.422,-1.39,1.735,.063,2.73,2.57)
  B('365a67',k*11.68,-2.9,1.735,.35,.047,2.57)
  for j in [-1,0,1]:B('18282c',k*11.371,-1.39+j*1.39,1.73,.071,.066,2.64)
  for z in [.447,1.142,2.537,3.034]:
   B('18282c',k*11.37,-1.39,z,.079,2.79,.052)
   B('18282c',k*11.68,-2.94,z,.414,.05,.051)
  B('204465',k*12.21,-2.947,3.288,.475,.057,.34)
  txt('南 门','eee8dc',k*12.21,-2.99,3.29,.128)
  col(k*11.68,-1.39,1.59,.5,3,3.18)
  B('393f44',7.74*k,-1,1.022,.395,.61,2.02)
  B('bcbfc1',7.74*k,-1.328,1,.324,.073,1.73)
  for j in range(9):
   u=k*(8.021+.408*j)
   pole('242729',(u,-1.176,.157),(u,-1.02,.157),.136,12)
   pole('b4b8bc',(u,-1.184,.157),(u,-1.178,.157),.057,10)
   B('c0c1be',u,-1.15,1.031,.051,.048,1.68)
  col(k*7.74,-1,1,.41,.61,2)
 # West telescoping barrier, stowed on the northern side, clear central lane.
 zone='WestEntry'
 for j in range(16):
  v=313.77-j*.108
  B('5c6060',-527.31,v,1.02,.37,.056,1.788)
  B('c1c1b8',-527.52,v,1.021,.08,.058,1.81)
  if j<14:
   for sign in Y:pole('ada996',(-527.56,v,.958+sign*.683),(-527.56,v-.216,.958-sign*.683),.031,5)
  if j%2==0:pole('323333',(-527.51,v,.148),(-527.31,v,.148),.126,10)
 B('3f4447',-527.32,312.05,1.04,.675,.493,1.986)
 B('792b27',-527.68,312.05,1.225,.06,.402,1.092)
 col(-527.32,312.895,1,.74,2.2,2)
 for side in Y:
  for j in range(11):
   u=-506+8*j
   if abs(u+435)<6:continue
   B('b6afa2',u,307+side*5.0,.066,7.97,.188,.09)
   hedge(u,307+side*7.55,7.93,.93,.566)
 for j in range(2):
  u=-487+1.12*j
  solid(['315b56','446479'][j],u,313.29,.541,.831,.718,1.03)
  B('222a2a',u,312.92,.82,.65,.04,.191)
  B('414c4a',u,313.29,1.105,.9,.75,.12)
 # Planted breaks between the parking bays, on both sides of the south gate.
 zone='StreetTrim'
 for k in Y:
  for j in range(7):
   x=k*(38.5+18*j)
   B('b0aa9c',x,-5,.064,2.73,5.33,.112)
   B('6a8043',x,-5,.128,2.43,5.04,.057)
   hedge(x,-3.6,2.36,1.92,.45)
   tree(x,-5.42,6.2+.43*(j%4),'gold' if j%4==1 else '')
  B('aaa499',k*106,-23,.066,162,2.3,.11)
  hedge(k*106,-23,161,1.79,.6)
 B('a89d90',0,-28.4,.009,551,8.45,.036)
 B(asphalt,0,-44,.009,837,22.8,.031)
 for i in range(-5,6):B('ede9df',i*1.08,-13.68,.078,.58,7.85,.014)
frontage()
# One full-size sample, A residence. Relative coordinates keep furniture and
# collision in the same frame. Bay sizes and bed count are estimates.
def residence_sample():
 global zone
 zone='ResidenceSample'
 x,y=-332,340
 enamel='e6e7df';rail='9ba6aa';tile='cbc9bf';wallc='efeae1';steel='38414d'
 def box(c,u,v,z,w,d,h,hit=False):
  (solid if hit else B)(c,x+u,y+v,z,w,d,h)
 def rod(c,u,v,a,b,r=.022):pole(c,(x+u,y+v,a),(x+u,y+v,b),r,8)
 def wall(u,v,w,d):
  box(wallc,u,v,2.03,w,d,3.98,True)
  box('c8ccc8',u,v,.626,w+.012,d+.012,1.106)
  box('51575a',u,v,.133,w+.036,d+.036,.136)
 def opening(u,v,width):
  for k in Y:box(steel,u+width*k/2,v,1.44,.084,.287,2.78,True)
  box(steel,u,v,2.82,width+.12,.312,.12)
  box(wallc,u,v,3.46,width+.09,.19,1.12,True)
  box('345669',u,v,3.125,width-.06,.217,.514)
  box(steel,u,v,3.411,width+.12,.279,.065)
 box(floor,0,0,.015,20,16,.11,True)
 box(enamel,0,0,3.945,20,16,.11)
 for u in [-9.93,9.93]:wall(u,0,.14,16)
 # Entrance and four windows on either side.
 for side in Y:
  for j in range(4):
   u=-7.5+5*j
   if side<0 and j==2:
    opening(u,-8,3.2)
    for k in Y:wall(u+2.04*k,-8,.92,.23)
    continue
   box(wallc,u,7.98*side,.574,5,.2,1.01,True)
   box(wallc,u,7.98*side,3.705,5,.2,.61,True)
   for k in Y:wall(u+2.298*k,7.98*side,.401,.2)
   box('7b909f',u,7.97*side,2.205,4.19,.035,2.293,True)
   box('e5dfd0',u,7.91*side,1.097,4.36,.47,.083)
   for z in (1.164,2.76,3.35):box(steel,u,7.97*side,z,4.32,.14,.067)
   for k in range(-2,3):box(steel,u+k*1.044,7.97*side,2.243,.066,.143,2.28)
 # Three north bedrooms and another room on the south side of the gallery.
 for u in [-3.33,3.33]:wall(u,4.63,.16,6.46)
 for u in [-6.66,0,6.66]:
  for k in Y:wall(u+k*2.038,1.41,2.58,.16)
  opening(u,1.41,1.5)
 wall(-3.33,-4.64,.16,6.48)
 for u in (-8.7,-4.62):wall(u,-1.41,2.57,.16)
 opening(-6.66,-1.41,1.5)
 # Entry vestibule, wide pedestrian strip and a wall display.
 box(ash,2.5,-9.31,3.76,5.25,2.96,.31)
 box(copper,2.5,-9.34,3.416,5.21,2.93,.394)
 txt('A   寝 室 楼',cream,x+2.5,y-10.86,3.415,.315)
 box(pave,2.5,-17.86,.05,4.92,19.86,.047)
 box(brick,2.5,-28,.047,5.08,2.31,.044)
 for i in range(4):
  u=-7.5+i*5
  box('6b767c',u,0,3.866,1.3,.51,.075)
  box('fffde9',u,0,3.81,1.215,.422,.048)
  box('fffde9',u,-4.6,3.85,1.372,.416,.055)
 for k in Y:
  pole('964133',(x-9.7,y+.995*k,3.66),(x+9.7,y+.995*k,3.66),.067,9)
  for j in range(9):box(rail,j*2.21-8.85,.995*k,3.761,.062,.252,.267)
 for j in range(3):
  box('8b2624',-3.168,-3.15-j*1.52,2,.143,1.235,1.33)
  box('f2e6ce',-3.08,-3.15-j*1.52,1.926,.042,1.1,1.045)
  for t in range(7):box('967e67',-3.051,-3.15-j*1.52,2.269-t*.108,.019,.864-.16*(t%3==0),.022)
 for j in range(2):
  box('725f4e',6.36+j*2.06,-4.55,.491,1.87,.55,.13,True)
  for k in Y:box(steel,6.36+j*2.06+k*.77,-4.55,.269,.079,.51,.421)
 zone='BedroomFit'
 for index,(u,side) in enumerate([(-6.66,1),(0,1),(6.66,1),(-6.66,-1)]):
  txt('A '+str(101+index),'fff2c7',x+u,y+side*1.254,3.084,.23,0 if side==1 else pi)
  box('344860',u,1.31*side,3.078,.94,.098,.329)
  box('fffde9',u,4.72*side,3.824,.47,1.32,.068)
  for k in Y:
   # Two stacked-bed frames per wall, with rails at the aisle and a ladder.
   for j in (0,1):
    a=u+2.62*k;v=side*(3.92+2.11*j)
    col(x+a,y+v,1.1,1.064,2.034,2.09)
    for m in Y:
     for n in Y:rod(enamel,a+m*.486,v+n*.985,.07,2.302,.038)
     for z in (1.947,2.226):box(enamel,a,v+m*.984,z,1.01,.046,.047)
    for h in (.46,1.856):
     box(rail,a,v,h,1.02,2.034,.091)
     box('dce3df',a,v,h+.081,.94,1.93,.087)
     box(['7594a0','769995','8093a5'][(index+j+k)%3],a,v-.272*side,h+.152,.883,1.322,.059)
     box('f7f0db',a,v+.739*side,h+.19,.667,.352,.151)
    for z in (2.082,2.281):box(enamel,a-.49*k,v+.296*side,z,.047,1.399,.044)
    for m in Y:rod(enamel,a-.531*k,v+(-.676+m*.201)*side,.095,1.947,.023)
    for r in range(6):box(enamel,a-.531*k,v-.676*side,.28+r*.284,.051,.452,.033)
   # Steel lockers by the door, numbered only within the sample.
   a=u+k*1.965
   box('9eaeaf',a,1.867*side,1.061,1.935,.634,1.96,True)
   for j in range(4):
    dx=a+(j-1.5)*.472
    box('d1d9d6',dx,2.2*side,1.06,.45,.046,1.89)
    box(steel,dx+.149,2.233*side,1.146,.043,.036,.164)
    for t in range(3):box('687477',dx,2.229*side,1.863-t*.059,.254,.018,.02)
  box('ab8462',u,7.494*side,.85,2.83,.616,.078,True)
  for k in Y:box(steel,u+k*1.25,7.494*side,.46,.06,.522,.772)
residence_sample()

