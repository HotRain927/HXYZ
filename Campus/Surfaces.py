# All textures are made locally. The tree cards use a binary coverage mask.
def image_map(nm,p,alpha=False,linear=False):
 h,w=p.shape[:2]
 img=bpy.data.images.new(nm,width=w,height=h,alpha=alpha)
 img.colorspace_settings.name='Non-Color' if linear else 'sRGB'
 img.pixels.foreach_set(np.clip(p,0,1).astype('f').ravel());img.update()
 img.file_format='PNG';img.filepath_raw=str(P/'Textures'/(nm+'.png'));img.save()
 img.pack()
 return img
def sampler(mt,img,x=-530,y=160):
 n=mt.node_tree.nodes.new('ShaderNodeTexImage');n.image=img;n.location=(x,y);return n
for key,base in leafcols.items():
 mt=mat(key);mt.name='Foliage_'+key
 pix=np.full((512,512,4),1,dtype='f');pix[:,:,:3]=np.array(base)/255;pix[:,:,3]=0
 def draw(x,y,L,W,ang,col):
  x0,x1=max(int(x-L-3),0),min(int(x+L+3),512)
  y0,y1=max(int(y-L-3),0),min(int(y+L+3),512)
  if x0>=x1 or y0>=y1:return
  ys,xs=np.mgrid[y0:y1,x0:x1]
  dx=xs-x;dy=ys-y;u=(dx*cos(ang)+dy*sin(ang))/L;v=(-dx*sin(ang)+dy*cos(ang))/W
  mask=u*u+np.abs(v)**1.54<1
  shade=.81+.13*u+.124*np.sign(v)+.115*(np.abs(v)<.081)+.06*np.sin(u*19+abs(v)*6)
  patch=pix[y0:y1,x0:x1]
  patch[mask,:3]=np.asarray(col)[None,:]*shade[mask,None]/255
  patch[mask,3]=1
 draw(256,224,237,4,pi/2,(66,52,31))
 for level in range(8):
  for k in Y:
   fx=256;fy=28+level*48;ex=256+k*R(135,229)*(1-.69*(level/8)**3);ey=fy+R(65,124)
   draw((fx+ex)/2,(fy+ey)/2,hypot(fx-ex,fy-ey)/2,2.6,atan2(ey-fy,ex-fx),(82,69,35))
   for j in range(22):
    f=R(.03,1);x=fx+(ex-fx)*f;y=fy+(ey-fy)*f
    a=atan2(ey-fy,ex-fx)+(-1)**j*R(.38,1.33)
    length=R(14,30)
    draw(x+length*.72*cos(a),y+length*.72*sin(a),length,length*R(.34,.69),a,np.asarray(base)*R(.74,1.49)*(1+.24*f))
 im=sampler(mt,image_map(mt.name,pix,True))
 nt=mt.node_tree;bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
 nt.links.new(im.outputs['Color'],bs.inputs['Base Color'])
 cut=nt.nodes.new('ShaderNodeMath');cut.operation='GREATER_THAN';cut.inputs[1].default_value=.38
 nt.links.new(im.outputs['Alpha'],cut.inputs[0]);nt.links.new(cut.outputs[0],bs.inputs['Alpha'])
 bs.inputs['Roughness'].default_value=.84
textures.update({'c3b8ad':('Gneiss',4.92,0,0),'bcbab5':('Gate_Limestone',3.18,3,3),'dcd6cc':('LetterStone',1.58,0,0),oak:('Maple',1.22,0,0),'6c5043':('Bark',1.2,0,0),'d5d3cd':('Plinth',2.2,0,0),'a4574b':('Court',4.41,6,6),'bc5946':('Track',2.3,0,0),'9a8e85':('SportsFacade',4,4,4),white:('Plaster',2.1,0,0),'8e8880':('Coping',1.45,0,0),'351e24':('Diodes',.64,0,0),dark:('DarkBrick',2.56,10,24)})
reflect=[glass,'1f3847','374f63','486579','55788d','334657','1d3346','7793a1']
for i,c in enumerate(reflect):textures[c]=('FacadeGlass'+str(i),4,0,0)
textures.update({'be8161':('AtriumStone',3.7,0,0),'598748':('TurfDark',3,0,0),'87aa55':('TurfLight',3,0,0),'9eab94':('Courts',4,0,0)})
textures.update({'414550':('HallBrick',2.88,12,36),'57585c':('BridgeGranite',2.4,3,3),'43474b':('HonedStone',1.4,0,0),'363c40':('SillStone',1.2,0,0),'989692':('PorchCap',1.5,0,0)})
textures.update({'494846':('GalleryBrick',2.56,10,24),'555450':('GalleryInset',2.4,12,24),'939493':('GalleryFloor',3.,3,3)})
for c,(nm,repeat,n,m) in textures.items():
 d=1024 if nm in ('HallBrick','DarkBrick','BridgeGranite','Gneiss','Gate_Limestone','Maple','Travertine','Grass','Terracotta','Slate') else 512
 v,u=np.mgrid[0:d,0:d]/d
 nse=rng.normal(size=u.shape)
 def noise(f,stretch=1):
  q=rng.normal(size=(max(2,int(f*stretch)),f))
  yy,xx=q.shape
  xi=(u*xx).astype(int);yi=(v*yy).astype(int)
  xf=u*xx-xi;yf=v*yy-yi
  xf=xf*xf*(3-2*xf);yf=yf*yf*(3-2*yf)
  return (q[yi,xi]*(1-xf)+q[yi,(xi+1)%xx]*xf)*(1-yf)+(q[(yi+1)%yy,xi]*(1-xf)+q[(yi+1)%yy,(xi+1)%xx]*xf)*yf
 fine=noise(93);big=noise(8);mid=noise(29)
 scale=1+nse*.042+fine*.028+big*.022+mid*.019
 depth=.031*mid+.065*fine+.05*nse;strength=.9;rough=.73;metal=0
 base=np.array(list(bytes.fromhex('666563' if nm=='PorchCap' else c)))/255
 if c in [lawn,asphalt,'bc5946','598748','87aa55','9eab94']:
  scale=1+nse*.16+fine*.086+big*.064+mid*.072
  depth=nse*.056+.065*fine

 if c==lawn:
  scale+=.181*noise(251,2)+.085*noise(13)
  base=np.array([.39,.51,.218]);depth+=.159*noise(251,2)
 if n:
  V=v*m;U=u*n+(.5*(np.floor(V)%2) if c in (dark,ash,'494846','555450',brick,'414550') else 0)
  widths=np.minimum(np.minimum(U%1,1-U%1)/n,np.minimum(V%1,1-V%1)/m)*d
  seam=np.clip(1.65-widths,0,1)
  block=rng.normal(size=(m,n))[np.floor(V).astype(int)%m,np.floor(U).astype(int)%n]
  scale+=block*.037-seam*(.44 if c in (dark,ash,'494846','555450') else .276)+.03*(abs(widths-2.3)<.8)
  depth=.246*depth-.225*seam
  if c==floor:rough=.29
  if nm=='GalleryFloor':rough=.46
 if c in [wood,oak,'6c5043']:
  wave=noise(99,.067)*.05+noise(228,.08)*.039
  veins=np.sin(tau*(u*69+noise(7,.53)*.844+wave))
  scale=1+wave+veins*.031+nse*.021+noise(17,.28)*.037
  depth=.08*veins+.377*wave;rough=.41
 if c=='c3b8ad':
  fold=u*16+noise(8,.6)*.394+.611*np.sin(v*tau*2+u*tau)+noise(25,.58)*.196+fine*.048+.015*nse
  veins=abs(np.cos(fold*tau));black=np.exp(-veins*7)
  scale=.984+.149*np.sin(fold*tau)+.07*np.cos(6*tau*fold)+.074*nse+.123*mid-.678*black+.08*big
  depth=.227*mid+.093*fine-.36*black+.046*nse
  strength=1.48
 if c in reflect:
  tint=.454+.49*v+.32*np.exp(-((v-.67)/.236)**2)+.057*noise(7,.45)
  tint-=.27*(v<.46+.05*noise(64,.08)+.028*noise(19,.1))
  scale=tint+.012*nse
  rough=.166;metal=.428
 if nm in ['HallBrick','DarkBrick','Slate']:
  scale+=.028*noise(17,.27)+.038*noise(51,.14)+.026*nse
  strength=1.43
 if nm in ['BridgeGranite','HonedStone','SillStone','PorchCap']:
  scale+=.076*nse+.091*mid+.048*big+.03*fine
  rough=.235 if nm!='BridgeGranite' else .29
  depth*=.32
 if c==lawn:
  base=np.array([.355,.456,.231])
  scale+=.061*noise(30)+.044*noise(131)
 if c==white:scale=.992+.014*nse+.007*mid
 if c=='351e24':scale=.646+.836*((u*32%1-.5)**2+(v*32%1-.5)**2<.135)
 if c==water:
  base=np.array([.104,.208,.174])
  depth=noise(23,3)*.117+noise(62,4)*.044
  scale=1+depth*.52+.131*big;rough=.166;metal=.235
 pix=np.ones((d,d,4),dtype='f');pix[:,:,:3]=scale[:,:,None]*base[None,None,:]
 mt=mat(c);mt.name=nm;nt=mt.node_tree
 bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
 bs.inputs['Roughness'].default_value=rough;bs.inputs['Metallic'].default_value=metal
 im=sampler(mt,image_map(nm,pix))
 nt.links.new(im.outputs['Color'],bs.inputs['Base Color'])
 if c not in reflect and c not in ['351e24',white]:
  dx=(np.roll(depth,-1,1)-np.roll(depth,1,1))*strength;dy=(np.roll(depth,-1,0)-np.roll(depth,1,0))*strength
  vec=np.stack((-dx,-dy,np.ones_like(dx)),axis=2)
  pix[:,:,:3]=.5+.5*vec/np.linalg.norm(vec,axis=2)[:,:,None]
  normal=sampler(mt,image_map(nm+'_N',pix,False,True),-650,-140)
  decode=nt.nodes.new('ShaderNodeNormalMap');decode.location=(-320,-200)
  nt.links.new(normal.outputs['Color'],decode.inputs['Color']);nt.links.new(decode.outputs[0],bs.inputs['Normal'])
for c in [red,copper,pewter,iron,blue,'ff5b59','da8252','b75d41','c83522','d34124','c89465',gold]:
 bs=next(n for n in mat(c).node_tree.nodes if n.type=='BSDF_PRINCIPLED')
 bs.inputs['Roughness'].default_value=.298
 bs.inputs['Metallic'].default_value=.54 if c==pewter or c==gold else .246
 if c=='ff5b59':
  bs.inputs['Emission Color'].default_value=(1,.061,.063,1)
  bs.inputs['Emission Strength'].default_value=1.885

for key,roughness,metal in [('735035',.46,.68),('504531',.63,.51),('a57b48',.34,.78),('7a452a',.57,.0),('56311f',.61,.0)]:
 bs=next(n for n in mat(key).node_tree.nodes if n.type=='BSDF_PRINCIPLED')
 bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=roughness
