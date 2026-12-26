extends "NorthPass.gd"
const L=4.482
const G=11.06
const F=7.28
var checks:=0
func follow(title:String,route:Array):
    var first=route[0]
    p.position=Vector3(first[0]-308.5,first[2]+.045,-36.3-first[1])
    p.velocity=Vector3.ZERO
    for i in 5:
        await physics_frame
        p.velocity=Vector3.DOWN
        p.move_and_slide()
    var before=errors
    for pass_id in 2:
        for pt in route.slice(1):
            await walk(pt[0]-308.5,pt[1]+36.3,pt[2])
            checks+=1
            if errors>before:
                print("BLOCKED ",title," target ",pt)
                return
        route.reverse()
    print(title," checks=",checks," errors=",errors)
func check_east_wall():
    for dz in [-1.8,0.,1.8]:
        for d in [-1,1]:
            p.position=Vector3(-273.7-d*2.7,.122,-36.3+dz)
            for frame in 76:
                await physics_frame
                p.velocity=Vector3(4.*d,-1.2,0)
                p.move_and_slide()
            var x=p.position.x
            if not p.is_on_floor() or (d>0 and (x> -274.1 or x< -274.55)) or (d<0 and (x< -273.28 or x> -272.97)):
                print("FAIL ground level east wall ",p.position)
                errors+=1
    print("East wall 6 checks errors=",errors)

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    p=game.get_node("Visitor")
    p.set_physics_process(false)
    p.set_process_unhandled_input(false)
    p.get_node("HUD").visible=false
    p.set("third_person",false)
    p.get("avatar").visible=false
    p.get("contact").visible=false
    var weather=p.get("weather")
    weather.quality(2)
    weather.set_physics_process(false)
    weather.update_weather(20.)
    await physics_frame
    await physics_frame
    var model=game.get_node("Campus/Model")
    for part in ["Gym","GymSkin","GymSeats","GymCourt","GymTruss","GymStage"]:
        if not model.has_node(part):errors+=1
    await check_east_wall()
    for k in [-1,1]:
        var east:=[[43.,8.85 if k>0 else -12.19,.082],[29.1,8.85 if k>0 else -12.19,.082],[29.1,k*12.13,.082],[29.1,k*18.95,2.282],[27.1,k*18.95,2.282],[27.1,k*12.2,L]]
        var courtside:=[[27.1,k*8.90,L],[18.65,k*8.9,L],[18.65,k*6.5,L],[10.,k*6.5,L],[10.,0,L],[0,0,L]]
        await follow("east stair via portal "+str(k),east+courtside)
        await follow("second portal "+str(k),[[27.1,k*12.2,L],[27.1,k*6.50,L],[10.,k*6.5,L],[10.,0,L]])
        await follow("track to centre "+str(k),[[0,32.7,.07],[0,28.38,.07],[k*8.28,28.38,2.276],[k*8.28,26.66,2.276],[0,26.66,L],[0,0,L]])
        await follow("gallery stairs "+str(k),east+[[29.1,k*12.2,L],[29.1,k*18.98,L+6.578/3],[27.1,k*18.98,L+6.578/3],[27.1,k*12.15,L+13.156/3],[29.1,k*12.15,L+13.156/3],[29.1,k*22.32,G],[32.,k*22.32,G],[32.,-k*22.32,G],[29.1,-k*22.32,G]])
        for lane in [19.04,21.04,23.84]:
            await follow("wide rear "+str(k),[[-25,k*lane,G],[25.2 if lane<20.6 else 33.8,k*lane,G]])
        await follow("east seats "+str(k),[[27.,k*2.57,G],[19.55,k*2.57,F],[19.55,-k*2.57,F],[27.,-k*2.57,G]])
        await follow("clear sideline "+str(k),[[k*5.9,0,L],[k*5.9,-10.48,L],[-k*5.9,-10.48,L],[0.,-10.48,L],[0.,0,L]])
        for height in [.082,L]:
            await follow("washroom "+str([k,height]),[[27.1,k*12.2,height],[27.1,k*9.2,height],[31.38,k*9.2,height],[31.38,k*18.9,height]])
        await follow("corner "+str(k),[[29.1,k*18.95,G],[29.1,k*22.,G],[-25.,k*22.,G]])
        for side in [-1,1]:
            for aisle in [5.3,15.8,24.98]:
                await follow("stand "+str([k,side,aisle]),[[k*6.6,side*10.33,L],[k*13.35,side*10.33,F],[k*13.35,side*11.8,F],[k*aisle,side*11.8,F],[k*aisle,side*19.6,G]])
    for x in [-1.44,1.44]:await follow("north edges",[[x,28.,L],[x,8.,L]])
    for y in [-18.,-8.,0.,4.5,8.85,18.]:
        await follow("clear first floor "+str(y),[[-29.,y,.082],[25.3,y,.082]])
    await follow("old room area",[[43.,8.85,.082],[28.,8.85,.082],[28.,-12.19,.082],[43.,-12.19,.082]])
    await follow("ground longitudinal",[[0,-20.6,.082],[0,20.6,.082]])
    var space=p.get_world_3d().direct_space_state
    for x in range(-28,26,2):
        for y in range(-20,21,2):
            var origin:=Vector3(x-308.5,.262,-36.3-y)
            checks+=1
            if not space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+Vector3.UP*3.65,1,[p.get_rid()])).is_empty():
                print("FAIL empty zone ",origin)
                errors+=1
    for x in [-1.,0.,1.]:
        checks+=1
        if space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x-308.5,1.58,-60),Vector3(x-308.5,1.58,-62),1,[p.get_rid()])).is_empty():
            errors+=1
    for k in [-1.,1.]:
        for h in [1.55,6.1,12.6]:
            for x in [26.035,30.12]:
                var start:=Vector3(x-308.5-.43,h,-36.3-k*16.3)
                checks+=1
                if space.intersect_ray(PhysicsRayQueryParameters3D.create(start,start+Vector3.RIGHT*.86,1,[p.get_rid()])).is_empty():
                    print("FAIL stair enclosure ",start)
                    errors+=1
    print("Gym total route and ray checks=",checks," errors=",errors)
    quit(errors)
