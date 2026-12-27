extends SceneTree
# Simulate missed frame deadlines with the headless clock fallback.
# Validates the controller; runtime FPS still requires a physical device.
var failed:=0
func _initialize():run.call_deferred()
func require(value:bool,what:String):
    if not value:
        push_error(what)
        failed+=1

func feed(phone,ms:float,count:int):
    for i in count:
        phone.last_sample=Time.get_ticks_usec()-roundi(ms*1000.)
        phone._process(ms*.001)

func run():
    var game=load("res://Tour.tscn").instantiate()
    root.add_child(game)
    var p=game.get_node("Visitor")
    var phone=p.weather.phone
    phone.set_process(false)
    phone.tuning=true
    Engine.max_fps=60
    root.size=Vector2i(2400,1080)
    for q in 4:
        phone.quality(q)
        phone.last_reduction=-1000000
        var hi=root.scaling_3d_scale
        feed(phone,32.,1)
        feed(phone,15.,5)
        require(is_equal_approx(root.scaling_3d_scale,hi),"isolated miss")
        feed(phone,30.,6)
        var reduced=root.scaling_3d_scale
        require(reduced<hi and reduced>=phone.floor_scale-.001,"sustained pressure")
        feed(phone,30.,10)
        require(is_equal_approx(root.scaling_3d_scale,reduced),"allocation cooldown")
        phone.last_reduction=-1000000
        feed(phone,16.67,1)
        require(is_equal_approx(root.scaling_3d_scale,reduced),"do not reduce on recovery")
        feed(phone,16.67,2200)
        require(is_equal_approx(root.scaling_3d_scale,hi),"recovery")
        print("FrameLoad ",q," ",hi," -> ",reduced," -> ",root.scaling_3d_scale)
    print("FrameLoad errors=",failed)
    game.queue_free()
    await process_frame
    quit(failed)
