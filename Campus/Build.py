from pathlib import Path
root=Path(__file__).resolve().parent
for script in sorted(root.glob('0*.py')):
 exec(compile(script.read_text(encoding='utf-8-sig'),str(script),'exec'))
print('BUILD GEOMETRY',len(parts),len(collisions),flush=True)
layers={}
def assign(o,label):
 if label not in layers:
  layers[label]=bpy.data.collections.new(label)
  s.collection.children.link(layers[label])
 for cc in list(o.users_collection):cc.objects.unlink(o)
 layers[label].objects.link(o)
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active=next(iter(s.objects))
bpy.ops.object.convert(target='MESH')
for o in list(s.objects):assign(o,'Signs')
textures={ash:('Slate',2.4,16,30),gray:('Granite',4,4,4),asphalt:('Asphalt',5,0,0),lawn:('Grass',7,0,0),brick:('Terracotta',5,8,8),pave:('Travertine',5,8,8),floor:('Tiles',3,3,3),water:('Pond',6,0,0),marble:('Steps',3,0,0),roof:('Roof',4,6,6),wood:('Timber',2,0,0)}
rng=np.random.default_rng(4815)
exec(compile((root/'Surfaces.py').read_text(encoding='utf-8-sig'),'Surfaces.py','exec'))
zones=sorted({key[0] for key in parts})
for category in zones:
 vert=[];poly=[];mi=[];ml=[];rpts=[]
 for key in [k for k in parts if k[0]==category]:
  c=key[1];a,b=parts.pop(key);j=len(vert)
  vert.extend(a);poly.extend(tuple(j+i for i in p) for p in b)
  mi.extend([len(ml)]*len(b));ml.append(mat(c));rpts.append(textures.get(c,('',4))[1])
 me=bpy.data.meshes.new(category);me.from_pydata(vert,[],poly)
 for m in ml:me.materials.append(m)
 me.polygons.foreach_set('material_index',np.array(mi,dtype='i'))
 me.update()
 uv=me.uv_layers.new(name='UVMap')
 norms=np.empty(len(poly)*3,dtype='f');me.polygons.foreach_get('normal',norms)
 face=np.argmax(abs(norms.reshape((-1,3))),axis=1)
 rep=np.array([len(p) for p in poly])
 coord=np.repeat(face,rep);units=np.repeat(np.array(rpts)[mi],rep)
 idx=np.empty(len(me.loops),dtype='i');me.loops.foreach_get('vertex_index',idx)
 pts=np.array(vert)[idx]
 xy=np.column_stack([np.where(coord==0,pts[:,1],pts[:,0]),np.where(coord==2,pts[:,1],pts[:,2])])/units[:,None]
 if category in arbs or category=='GardenEdges':
  masks=np.repeat(np.array([ml[j].name.startswith('Foliage_') for j in mi]),rep)
  xy[masks,:]=np.tile([[0.,0.],[1.,0.],[1.,1.],[0.,1.]],(int(masks.sum())//4,1))
 uv.data.foreach_set('uv',xy.astype('f').ravel())
 o=bpy.data.objects.new(category,me)
 if category in arbs:
  # Bound the leaf cards after canopy.gdshader's lobe and crown offsets.
  crown_radius=max(hypot(v[0],v[1]) for v in vert)*1.20+.46
  for idx,(x,y,h) in enumerate(arbs[category]):
   child=o if idx==0 else bpy.data.objects.new(category+'_%04d'%idx,me)
   child.location=(x,y,0);child.rotation_euler.z=R(-pi,pi)
   sc=h/7.15;span=sc*.43 if (abs(x),y) in [(21,244),(27,244),(23.5,248)] else sc
   span=min(span,(planting_gap(x,y)-.24)/crown_radius)
   if span<=0:raise ValueError(('Tree inside a building',x,y))
   child.scale=(span,span,sc);assign(child,'Trees')
  continue
 if category in ('Readers','Inquiry','Sundial','WestSeal'):
  # Smooth the cast relief, keeping the planar plinth and open books sharp.
  me.shade_smooth()
  me.set_sharp_from_angle(angle=radians(49))
 if category=='Gneiss':
  for face in me.polygons:face.use_smooth=True
 if category in ('Class','Furnishing','Gate','Door','LED_Sign','WC','Forum'):
  assign(o,'Detail')
  bevel=o.modifiers.new('Edge softening','BEVEL')
  bevel.width={'Class':.004,'Furnishing':.004,'Door':.005,'Gate':.015,'WC':.012}.get(category,.008)
  bevel.segments=1;bevel.limit_method='ANGLE';bevel.angle_limit=.85
  bevel.harden_normals=True;bevel.use_clamp_overlap=True
  dg=bpy.context.evaluated_depsgraph_get()
  new=bpy.data.meshes.new_from_object(o.evaluated_get(dg),preserve_all_data_layers=True,depsgraph=dg)
  o.modifiers.clear();o.data=new;me=new
 if category in instances:
  for index,(label,x,y,z,a) in enumerate(instances[category]):
   child=o if index==0 else bpy.data.objects.new(label,me)
   child.name=label;child.location=(x,y,z);child.rotation_euler.z=a
   if category in scaled_bays:child.scale.x=bay_scale
   assign(child,'School_'+label.split('_')[1][:1]+'_'+category)
  continue
 assign(o,('Planting' if category.startswith('Canopy') else 'Teaching' if category[0] in 'ABCD' and len(category)<12 else 'Architecture'))
for ma in mats.values():
 ma.use_backface_culling=False
 if ma.name=='fffde9':
  b=next(n for n in ma.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
  b.inputs['Emission Color'].default_value=(1,.95,.86,1);b.inputs['Emission Strength'].default_value=1.4
bpy.ops.object.select_all(action='SELECT')
s.unit_settings.system='METRIC'
counts={me:sum(len(p.vertices)-2 for p in me.polygons) for me in bpy.data.meshes if me.users}
tri=sum(counts[o.data] for o in s.objects if o.type=='MESH')
print('EXPORT',len(s.objects),tri,flush=True)
(G/'solids.json').write_text(json.dumps(collisions,separators=(',',':')),encoding='utf-8')
(P/'stats.json').write_text(json.dumps({'meshes':len(s.objects),'triangles':tri,'boxes':len(collisions),'surfaces':len(mats)}))
bpy.ops.export_scene.gltf(filepath=str(G/'Huaxian.glb'),export_format='GLB',use_selection=True,export_animations=False,export_cameras=False,export_lights=False,export_yup=True)
bpy.ops.object.select_all(action='DESELECT')
s.world=bpy.data.worlds.new('Daylight');s.world.use_nodes=True
nodes=s.world.node_tree.nodes
bg=next(n for n in nodes if n.type=='BACKGROUND')
bg.inputs[0].default_value=(.62,.78,1,1)
bg.inputs[1].default_value=.63
sun=bpy.data.lights.new('Winter Sun','SUN')
sun.energy=3.45;sun.angle=.079;sun.color=(1,.905,.78)
o=bpy.data.objects.new('Winter Sun',sun);s.collection.objects.link(o);o.rotation_euler=(.6,-.49,-.26)
nt=s.world.node_tree
tc=nodes.new('ShaderNodeTexCoord');sp=nodes.new('ShaderNodeSeparateXYZ')
nt.links.new(tc.outputs['Generated'],sp.inputs[0])
r=nodes.new('ShaderNodeValToRGB');r.color_ramp.elements[0].position=.0;r.color_ramp.elements[0].color=(.89,1.10,1.38,1);r.color_ramp.elements[1].position=.55;r.color_ramp.elements[1].color=(.136,.46,1.16,1)
ab=nodes.new('ShaderNodeMath');ab.operation='ABSOLUTE';nt.links.new(sp.outputs['Z'],ab.inputs[0]);nt.links.new(ab.outputs[0],r.inputs[0])
noise_node=nodes.new('ShaderNodeTexNoise');noise_node.inputs['Scale'].default_value=5.8;noise_node.inputs['Detail'].default_value=5
nt.links.new(tc.outputs['Generated'],noise_node.inputs['Vector'])
cloud=nodes.new('ShaderNodeValToRGB');cloud.color_ramp.elements[0].position=.524;cloud.color_ramp.elements[1].position=.714
nt.links.new(noise_node.outputs['Fac'],cloud.inputs[0])
mix=nodes.new('ShaderNodeMixRGB');nt.links.new(r.outputs[0],mix.inputs[1]);mix.inputs[2].default_value=(1.39,1.38,1.46,1);nt.links.new(cloud.outputs[0],mix.inputs[0])
nt.links.new(mix.outputs[0],bg.inputs[0]);bg.inputs[1].default_value=.773
s.render.engine='CYCLES';s.cycles.transparent_max_bounces=12;s.cycles.samples=12;s.cycles.use_denoising=True;s.cycles.max_bounces=3;s.cycles.diffuse_bounces=2
s.view_settings.view_transform='AgX';s.view_settings.look='AgX - Medium High Contrast'
s.render.resolution_x=1600;s.render.resolution_y=900
for n,pos,lookat,lens in [
 ('Portal',(18.34,-15.51,4.47),(8.15,1.81,5.34),25),
 ('Stone',(-8.32,7.98,2.07),(0.11,18,1.53),20),
 ('Display',(11,148,2.62),(0,175,11.78),23),
 ('Book',(6.1,105,5.5),(0,114,1.2),38),
 ('Entrance',(0,-91,26),(0,64,1),35),
 ('Plaza',(0,55,104),(0,150,6),26),
 ('FromAbove',(-62,-395,643),(-62,213,0),30),
 ('Lake',(-73,227,14),(-95,253,1),26),
 ('Classroom',(-74.14,50,1.75),(-86.36,50,1.65),19),
 ('Landing',(-63.7,55.12,5.62),(-61.71,49.4,2.57),18),
 ('Phones',(-57.55,55,1.75),(-52.59,52,1.41),20),
 ('Doors',(-86.12,58.77,1.69),(-77,57.2,1.65),19),
 ('ClassDoor',(-81.2,50.3,1.65),(-85.6,55.9,1.61),23),
 ('Teaching',(-216,74,117),(-97,78.5,3),24),
 ('Field',(-309,208,26),(-260,126,3),31),
 ('WestWalk',(-37.5,294,6),(-74,259,1.3),22),
 ('EastDining',(83,218,10),(69,303,4),28),
 ('Junction',(10,155,65),(21,211,1),191),
 ('Forum',(17,117,6),(0,173,9),34)]:
 ca=bpy.data.cameras.new(n);ca.clip_end=2400;ca.lens=lens
 ob=bpy.data.objects.new(n,ca);ob.location=pos;ob.rotation_euler=(Vector(lookat)-Vector(pos)).to_track_quat('-Z','Y').to_euler()
 assign(ob,'Camera');ob.hide_set(True)
for x in [-84,-80,-76]:
 for y in [47.2,52.75,58.04]:
  la=bpy.data.lights.new("Classroom Fill",'AREA');la.shape='DISK';la.size=3.2;la.energy=171 if y<57 else 104
  lamp_obj=bpy.data.objects.new("RoomLighting",la);lamp_obj.location=(x,y,3.245);assign(lamp_obj,'Lighting')
for xx,yy,zz,power in [(-55,49.1,3.41,275),(-55,54.7,3.41,275),(-62.5,46,3.63,245),(-62.6,50,5.23,234),(-62.7,53.5,6.63,265),(-66,48.3,3.45,170)]:
 la=bpy.data.lights.new('Lobby Fill','AREA');la.shape='DISK';la.size=2.74;la.energy=power
 lamp_obj=bpy.data.objects.new('LobbyLighting',la);lamp_obj.location=(xx,yy,zz);assign(lamp_obj,'Lighting')
s.camera=bpy.data.objects['Portal']
for a in bpy.context.screen.areas if bpy.context.screen else []:
 if a.type=='VIEW_3D':
  v=a.spaces.active;v.clip_end=2800;v.region_3d.view_location=(0,172,1);v.region_3d.view_distance=430;v.overlay.show_overlays=False
  v.shading.color_type='MATERIAL';v.region_3d.view_perspective='CAMERA'
bpy.ops.wm.save_as_mainfile(filepath=str(P/'Huaxian.blend'),compress=True)
print('CAMPUS SAVED',flush=True)



