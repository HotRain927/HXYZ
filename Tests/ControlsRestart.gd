extends SceneTree
# Run twice with -- write then -- read. This path never points to player data.
class WeatherStub:
    var phone=null
    func quality(_level):pass
var weather=WeatherStub.new()
func _initialize():
    var args=OS.get_cmdline_user_args()
    if DisplayServer.get_name()!="headless" or args.size()!=1:quit(2);return
    var keys=preload("res://controls.gd").new()
    keys.setup(self)
    keys.path="user://test-stage-one-restart.cfg"
    if args[0]=="write":
        keys.remap(KEY_W,KEY_UP)
        keys.remap(KEY_M,-8)
        keys.remap(KEY_SHIFT,KEY_G)
        keys.set_option("sensitivity",127)
        print("Saved test profile ",keys.status)
        quit(0 if keys.status.is_empty() else 1)
    elif args[0]=="read":
        var ok=keys.restore() and keys.bindings[KEY_W]==KEY_UP and keys.bindings[KEY_SHIFT]==KEY_G and keys.bindings[KEY_M]==-8 and keys.options.sensitivity==127
        print("Restart restored ",ok)
        if ok:DirAccess.remove_absolute(ProjectSettings.globalize_path(keys.path))
        quit(0 if ok else 1)
    else:quit(2)