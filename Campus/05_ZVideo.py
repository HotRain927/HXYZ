# Observations from clips 7718261818720652267, 7493424070940249395
# and the 25-image gallery 7394112960425102607. Dimensions are model estimates.
def site_review():
 global zone
 steel='3b4348';enamel='ac2b29';pearl='e9e6de'
 def text_at(t,c,x,y,z,size,a=0):
  o=txt(t,c,x,y,z,size,a);o.data.extrude=min(.013,size*.034)
 def bar(c,p,q,r=.019):pole(c,p,q,r,6)
 zone='SouthDetail'
 # Snow-day gate photo. Suspended lanterns inside the red structural lattice.
 for k in Y:
  for a in (5.95,10.18):
   u=k*a
   bar(steel,(u,-1.32,9.19),(u,-1.32,8.22),.038)
   ball('c92221',u,-1.32,7.74,.708,.55,.552,18)
   for j in range(12):
    points=[]
    for m in range(9):
     t=pi*(m+1)/10
     points.append((u+.718*sin(t)*cos(j*tau/12),-1.32+.561*sin(t)*sin(j*tau/12),7.74+.555*cos(t)))
    for p,q in zip(points,points[1:]):bar('e54b2c',p,q,.014)
   for v in Y:pole(gold,(u,-1.32,7.74+v*.49),(u,-1.32,7.74+v*.567),.25,14)
   for j in range(7):bar('ce3422',(u+.031*(j-3),-1.32,7.18),(u+.039*(j-3),-1.32,6.84),.021)
  for u in (12.88,14.02):B('777069',u*k,-2.995,5.01,.051,.08,7.21)
  for z in (1.4,8.58):B('dbcdb3',13.45*k,-3,z,1.16,.147,.091)
  # Splayed feet leave the gate and barrier lane clear.
  for j in Y:
   u=13.44*k+j*.495
   c='28679d' if j<0 else 'c53827'
   B(steel,u,-3.78,.703,.93,.139,1.164)
   B(c,u,-3.859,.712,.86,.031,1.071)
   for a in Y:
    bar(pewter,(u+a*.435,-3.77,1.31),(u+a*.435,-4.046,.079),.028)
    bar(pewter,(u+a*.435,-3.77,1.31),(u+a*.435,-3.42,.079),.028)
   text_at('入校登记' if j<0 else '文明出入',pearl,u,-3.883,.991,.177)
   text_at('↓' if j<0 else '请慢行',pearl,u,-3.885,.61,.38 if j<0 else .181)
   col(u,-3.77,.676,.936,.49,1.21)
 # Plinth edge guards, flag halyard and studs at the foot of the mast.
 for k in Y:
  for y in (32.22,33.11,34.,34.89,35.78):
   bar(pewter,(2.644*k,y,.568),(2.644*k,y,1.31),.025)
  for z in (.82,1.08,1.31):bar(pewter,(2.644*k,32.22,z),(2.644*k,35.78,z),.027)
  col(2.644*k,34,.958,.06,3.6,.76)
  bar('e5e0ce',(.176*k,34,1.9),(.123*k,34,20.44),.011)
  B('82342c',0,34+k*2.178,.472,2.44,.086,.282)
  text_at('国 旗 台',gold,0,34+k*2.23,.473,.225,pi if k>0 else 0)
 for i in range(8):
  a=tau*i/8
  pole(steel,(.25*cos(a),34+.25*sin(a),.99),(.25*cos(a),34+.25*sin(a),1.065),.026,6)
 # Bulletin cases face the pedestrian approach to the shaded skywalk.
 zone='PromenadeDetail'
 for k in Y:
  for j in range(3):
   # Keep the west case clear of the 169 m canal bridge and both landings.
   x=46.24*k;y=(164.50 if k<0 else 171.42,176.81,189.2)[j]
   for v in Y:
    solid(enamel,x,y+v*2.35,1.49,.14,.14,2.92)
    B(steel,x,y+v*2.35,.168,.32,.38,.224)
   B(enamel,x,y,1.638,.14,4.77,1.87)
   B('942a22',x,y,2.79,.88,5.01,.115)
   B('d13625',x-k*.417,y,2.742,.086,4.94,.19)
   B(enamel,x,y,2.522,.19,4.816,.279)
   col(x,y,1.64,.15,4.75,1.85)
   text_at('宣   传   栏','f5bc59',x-k*.12,y,2.516,.225,-k*pi/2)
   for side in Y:
    yy=y+side*1.135
    B('fbf4d9' if j==2 else 'be302c',x-k*.092,yy,1.549,.045,2.207,1.568)
    B('eab570',x-k*.119,yy,2.036,.024,1.29,.133)
    for i in range(8):
     B('e8c99c' if j!=2 else '656059',x-k*.122,yy,1.813-i*.111,.018,1.84 if i%3!=2 else 1.51,.021)
    for z in (.791,2.31):B('d79f5e',x-k*.126,yy,z,.017,2.19,.036)
 # Pond bridge name boards. Characters read right-to-left from the shore.
 zone='PondPlaques'
 for k in Y:
  y=236+k*2.17
  B('282326',-94.61,y,.74,2.13,.121,.718)
  for v in Y:
   B('796254',-94.61,y,.74+v*.35,2.165,.134,.046)
   B('796254',-94.61+v*1.044,y,.74,.048,.134,.721)
   B(steel,-94.61+v*.855,y,.377,.071,.106,.74)
  for i,ch in enumerate('博学桥'):
   text_at(ch,'f6edde',-94.61+k*(i-1)*.532,y+k*.079,.739,.366,pi if k>0 else 0)
  col(-94.61,y,.68,2.13,.141,.84)
 # The red triangular hedge flanks the bank path. Keep the two paths clear.
 for a,b in [((-137.,229.),(-132.,255.8)),((-131.,255.8),(-131.8,234.)),((-137.,229.),(-131.8,234.)),((-126,272.4),(-100,272.4)),((-88,272.4),(-53,272.4)),((-51,232),(-51,246)),((46,235),(61,235)),((46,244),(61,244))]:
  count=ceil(hypot(a[0]-b[0],a[1]-b[1])/.51)
  for i in range(count):
   u=a[0]+(b[0]-a[0])*i/count;v=a[1]+(b[1]-a[1])*i/count
   if min(abs(u+95),abs(u+127))<2.32 or near_bridge(u,v,3):continue
   ball('872e27',u,v,.42,.548,.5,.366,6)
   for j in range(3):
    ball(('bc3428','a92d26','ca422c')[j],u+.24*sin(i+j*2),v+.25*cos(i+j*2),.67+.067*sin(7*i+j),.316,.308,.217,5)
 for i in range(4):
  ball('4f722e',-133.54,237+i*4,.86,1.17,1.01,1.16,9)
 # Main building: dark returns on the window jambs, calligraphic frieze
 # and deeply recessed square openings around both upper corners.
 zone='ForumTrim'
 for k in Y:
  for i in range(5):
   for j in range(10):
    xx=k*(30.3+.68*i);z=12.7+j*.66
    B('252b31',xx,173.893,z,.317,.055,.333)
    B('757982',xx,173.852,z-.154,.321,.081,.042)
  for j in range(4):
   y0=177.18+j*4.3
   for i in range(9):
    B('9b543c',k*34.572,y0-1.62+i*.405,15.61,.163,.137,7.23)
   for level in (12.,15.65,19.3):B(dark,k*34.615,y0,level,.168,4.28,.121)
  for u in (16,20,24,28):
   for j in range(3):
    z=2.8+3.08*j
    grille(k*(u+.57),177.596,z,1.37,2.48,'56616c',0,3)
 for j in range(-7,8):
  for z in (13.86,17.54):
   for i in (-1,1):B('2f3e4a',j*4+i*1.17,173.69,z,.061,.094,2.73)
   B(steel,j*4,173.69,z+.641,3.75,.093,.057)
 # Red portrait frames and gallery boards, using graphic silhouettes.
 zone='Exhibits'
 for k in Y:
  for u in (8,15,22):
   for i in range(4):
    xx=k*u+1.38-.92*i
    for r in Y:
     h=5.645+.431*r
     B('e1ebea',xx,195.75,h,.807,.039,.796)
     B('97b6cd',xx,195.722,h+.135,.435,.023,.398)
     ball('51677a',xx,195.704,h+.174,.089,.012,.114,8)
     ball('415464',xx,195.701,h+.011,.167,.013,.079,8)
     for j in range(3):B('454943' if j!=1 else '963728',xx,195.704,h-.119-j*.081,.319+j*.087,.012,.022)
  for y0 in (137,147,152):
   xx=33.8*k
   B('abcbd5',xx,y0-.178,1.61,1.326,.039,1.82)
   B('ece8dc',xx,y0-.207,1.21,1.31,.026,.775)
   ball('536879',xx,y0-.217,2.063,.191,.022,.245,9)
   ball('465666',xx,y0-.216,1.739,.412,.022,.172,10)
   text_at('优秀校友','313c44',xx,y0-.238,1.411,.162)
   for j in range(3):B('973636' if j==1 else '616573',xx,y0-.231,1.223-.094*j,.77+.057*j,.014,.023)
   for j in range(10):ball('4d794b',xx-.583+.129*j,y0-.213,.741,.086,.034,.069+.086*(sin(j*3.7)**2),6)
 # Upper level ochre panels and the projecting stair cores of the residences.
 zone='DormTrim'
 for k in Y:
  for u in (221,332):
   xx=k*u
   for v in (dorm_axis(k)-24,dorm_axis(k)+24):
    for j in range(-4,5):
     for side in Y:
      t=xx+j*10+side*2.51
      B('525d65',t,v-8.348,15.85,.143,.154,15.49)
      for h in (17.15,21.15):B('d5d4cf',t,v-8.41,h,4.37,.108,.066)
    for side in Y:
     t=xx+45.26*side
     for a in (-5.45,-1.61,1.61,5.45):
      B('d5dad9',t,v+a,12,.16,.155,23.72)
     for h in range(6):B('ebeeeb',t+side*.083,v,h*4+1.26,.092,1.65,2.415)
     B(ash,xx+side*27,v,24.86,4.54,5.43,1.32)
     B('91989c',xx+side*27,v,25.57,4.86,5.68,.17)
 # Green basketball standards with a painted target and woven net.
 zone='CourtTrim'
 for west in (False,True):
  for xx in ([-187,-205.4,-223.8,-242.2] if west else [190,210,230,250]):
   for yy in ([74,109,152,187,222] if west else [35,70,105]):
    for k in Y:
     y=yy+12.489*k
     for q in Y:
      B(pearl,xx+.296*q,y,3.345,.033,.026,.45)
      B(pearl,xx,y,3.345+q*.217,.615,.026,.033)
     for j in range(10):
      a=j*tau/10
      for q in Y:
       b=a+q*tau/10
       pole('ebebe7',(xx+.23*cos(a),yy+12.23*k+.23*sin(a),3.1),(xx+.148*cos(b),yy+12.23*k+.148*sin(b),2.776),.007,4)
 # White tree bases with a narrow red band, only on the approach rows.
 zone='TreeBands'
 for tx,ty,h,kind in trees:
  if not (23<abs(tx)<162 and 142<ty<283 and h>5.1):continue
  if kind=='willow':continue
  r=.201*h/7.15
  pole('ece7d7',(tx,ty,.08),(tx+.013,ty+.011,1.03),r,9,r*.94)
  pole('ba3926',(tx+.013,ty+.011,1.03),(tx+.014,ty+.013,1.165),r*.94,9,r*.927)
site_review()
