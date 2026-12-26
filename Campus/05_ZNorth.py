# North campus. All service details stay above the roof caps.
zone='HallServices'
for sign in Y:
 for v in (181.34,213.87):
  for j in range(6):
   x=sign*(2.2+j*3.65)
   pole('51585d',(x,v,21.73),(x,v,21.84),.52,16)
   for a in range(6):
    t=a*pi/3
    B('98a1a3',x+.235*cos(t),v+.235*sin(t),21.85,.429,.093,.016,t+.23)
  B('a4afb2',sign*12.2,v+1.39,21.06,23.5,.145,.155)
 for x in [17,23]:
  for j in range(6):
   v=185.6+j*4.94
   B('adafb0',sign*x,v,20.56,.23,4.93,.114)
   B('6e7779',sign*x,v,20.69,.066,4.96,.158)
 for j in range(11):
  v=177.4+j*4.12
  B(gray,sign*31.32,v,11.56,1.25,.27,.73)
 for u in (48,67,113):
  for v in [293,320,342]:
   B('d5d6d4',sign*u,v,9.98,4.63,2.38,1.44)
   for t in [-1,1]:
    pole('56626c',(sign*u+t,v,10.71),(sign*u+t,v,10.82),.76,18)
    for j in range(7):B('929da1',sign*u+t,v+.156*(j-3),10.841,1.17,.038,.04)
 for y in [302,333]:
  B('d7d4cd',sign*122,y,10.45,6.84,8.2,2.5)
  B(ash,sign*122,y,11.8,7.1,8.52,.244)
  for j in [-1,1]:B('35454f',sign*122+j*1.78,y-4.12,10.51,2,.19,1.11)
 # Paired rows of trees frame the residential streets, leaving crosswalks clear.
 for x in [178,188,200,212,225,237,249,260,285,296,308,321,334,346,358,370]:
  for y in [314,414] if sign<0 else [east_court_y-39,east_court_y+39]:
   if sign>0 and min(abs(x-221),abs(x-332))<6:continue
   tree(sign*x,y,7.9+.9*sin(x*.72),'gold' if x%7==0 else '',False)
   hedge(sign*x,y,6.7,2,.79)
 for y in [311,319,333,345,378,394,405,414]:
  for x in [155,159]:
   tree(x*sign,y,8.5+sin(y),'',False)
# Screened dormitory landings, in the gap above the pedestrian path.
zone='NorthGallery'
for k in Y:
 for u in [221,332]:
  x=k*(u-29)
  for j in range(5):
   v=dorm_axis(k)-12+j*6
   for side in Y:
    B('9ca3a4',x+side*2.06,v,5.1,.12,5.9,.074)
    if j%3==0: grille(x+side*2.06,v,5.41,4.8,1.045,copper,pi/2,8)
    B('b8b9b6',x+side*2.06,v,6.33,.19,6.01,.161)
# Tree belt and farm plots behind the north boundary.
zone='NorthBackground'
for j in range(-14,14):
 for row in range(3):
  B(['809454','849963','b3a465','8ea269','9a994b'][(j+row*3)%5],40*j,470+row*60,-.21,39.4,59,.1)
 for u in range(5):
  tree(40*j+u*8,445+4*sin(j*1.6+u),9+2*cos(u+j),'',False)

