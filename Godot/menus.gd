extends Control
# All panels share one input owner. Only this layer receives input while open.
const INK=Color("10202c")
const CARD=Color("1d3342")
const EDGE=Color("365061")
const WHITE=Color("f5f8f6")
const SOFT=Color("b3c6cf")
const SEA=Color("82e5cd")
const GOLD=Color("ffcf76")
const TABS=["设置","动作","天气","传送"]
const GESTURES=["wave","cheer","dance","laugh","punch","bow"]
const TITLES=["打招呼","欢呼","跳舞","大笑","出拳","鞠躬"]
const SKY=["晴天","多云","阴天","小雨","大雨"]
const DESCS=["明亮日光，清晰投影","云层增厚，柔和日光","漫射天光，远景薄雾","细雨斜落，路面渐湿","雨幕加密，地面积水"]
var player
var keys
var font:=SystemFont.new()
var page:=-1
var section:=0
var pick:=-1
var listening:=0
var conflict:=0
var zones:=[]
var cursor:=Vector2.ZERO
var origin:=Vector2.ZERO
var drag:=""
var stick:=false
var saved_hud:=true
var keypage:=0
var hint:=""
var shades:={}
func setup(p,bindings):
    player=p
    keys=bindings
    font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","SimHei","Noto Sans CJK SC"])
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hide()
    get_window().focus_exited.connect(focus_lost)

func finish_drag():
    if drag!="":
        keys.save()
        drag=""

func focus_lost():
    if visible:close(false)
    if player.touch==null and DisplayServer.get_name()!="headless":
        Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
        player.set_meta("click_to_play",true)
        player.display_time=0.
        player.last_space=-1000

func ui_scale()->float:
    var extent=get_viewport_rect().size
    var width=502. if page==2 else (490. if page==1 else 916.)
    return minf(1.,minf(extent.x/width,extent.y/628.))

func local_cursor()->Vector2:
    return (cursor-anchor())/ui_scale()

func present(id:int,hold:=false):
    finish_drag()
    if not visible:
        saved_hud=player.get_node("HUD").visible
        player.get_node("HUD").hide()
    show()
    page=id
    pick=-1
    hint=""
    listening=0
    conflict=0
    drag=""
    zones.clear()
    stick=hold
    origin=(get_viewport_rect().size*.5).round()
    # The hold wheel integrates relative motion. Never warp the desktop pointer.
    if player.touch==null and not hold and DisplayServer.get_name()!="headless":
        Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    cursor=origin if hold else get_viewport().get_mouse_position()
    queue_redraw()

func close(capture:=true):
    finish_drag()
    hide()
    page=-1
    listening=0
    conflict=0
    drag=""
    stick=false
    zones.clear()
    player.get_node("HUD").visible=saved_hud
    if player.touch==null and capture and DisplayServer.get_name()!="headless" and get_window().has_focus() and not player.has_meta("click_to_play"):
        Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
    player.last_space=-1000

func box(r:Rect2,fill:Color,radius:=10,stroke:=Color.TRANSPARENT):
    var code=[fill,radius,stroke]
    if not shades.has(code):
        var style:=StyleBoxFlat.new()
        style.bg_color=fill
        style.set_corner_radius_all(radius)
        if stroke.a>0:
            style.set_border_width_all(1)
            style.border_color=stroke
        shades[code]=style
    draw_style_box(shades[code],r)

func text_at(x:float,y:float,s:String,px:=18,c:=WHITE,width:float=-1,center:=false):
    draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,width,px,c)

func button(r:Rect2,s:String,tag:String,on:=false,px:=17):
    var over:=r.has_point(local_cursor())
    box(r,SEA if on else (EDGE if over else CARD),9,SEA if over else Color.TRANSPARENT)
    text_at(r.position.x,r.get_center().y+px*.35,s,px,INK if on else WHITE,r.size.x,true)
    zones.append([r,tag])

func _draw():
    if page<0:return
    origin=(get_viewport_rect().size*.5).round()
    var compact:=page==2
    draw_rect(get_viewport_rect(),Color(.02,.055,.093,.13 if compact else (.32 if page==1 else .53)))
    zones.clear()
    var scale_factor:=ui_scale()
    if page==1:
        draw_set_transform(origin*(1.-scale_factor),0.,Vector2.ONE*scale_factor)
        wheel()
        return
    var width:=458 if compact else 884
    draw_set_transform(anchor(),0.,Vector2.ONE*scale_factor)
    box(Rect2(0,0,width,596),Color(.044,.10,.147,.974),22,EDGE)
    text_at(30,43,"校园漫游",21,WHITE)
    text_at(136,42,"滑县一中",15,SEA)
    button(Rect2(width-90,16,63,36),"返回" if player.touch!=null else "Esc","close",false,15)
    var tabs:=3 if player.touch!=null else 4
    var span:float=(width-60.)/tabs
    for i in tabs:
        button(Rect2(30+i*span,68,span-5,42),TABS[i],"page"+str(i),page==i)
    if page==0:settings()
    if page==2:weather_panel()
    if page==3:empty_panel()
    draw_set_transform(Vector2.ZERO)

func anchor()->Vector2:
    var factor:=ui_scale()
    if page==2:return Vector2(get_viewport_rect().size.x-480.*factor,origin.y-298.*factor)
    return Vector2.ZERO if page==1 else origin-Vector2(442,298)*factor

func settings():
    for i in (1 if player.touch!=null else 2):
        button(Rect2(31+i*151,132,142,38),["画面与声音","按键控制"][i],"section"+str(i),section==i,16)
    if section==1:
        key_panel()
        return
    var o:Dictionary=keys.options
    text_at(34,218,"画面质量")
    for i in 4:button(Rect2(273+146*i,190,137,40),keys.QUALITY[i],"quality"+str(i),o.quality==i)
    text_at(34,275,"帧率上限")
    for i in 6:button(Rect2(273+97*i,247,89,40),["不限","30","60","90","120","144"][i],"fps"+str(i),o.fps==i)
    if player.touch!=null:
        text_at(34,332,"触屏操作")
        button(Rect2(273,304,282,40),"自由镜头","fly",player.fly)
        button(Rect2(564,304,282,40),"摄影模式","photo")
    else:
        text_at(34,332,"显示方式")
        button(Rect2(273,304,282,40),"全屏   "+("开" if o.fullscreen else "关"),"fullscreen",o.fullscreen)
        button(Rect2(564,304,282,40),"垂直同步   "+("开" if o.vsync else "关"),"vsync",o.vsync)
    for i in 2:
        var k:String=["sensitivity","volume"][i]
        var y:=392+i*58
        text_at(34,y+5,("滑动灵敏度" if player.touch!=null else "鼠标灵敏度") if i==0 else "主音量")
        var f:=inverse_lerp(20.,240.,o[k]) if i==0 else float(o[k])*.01
        box(Rect2(277,y-4,473,7),EDGE,3)
        box(Rect2(277,y-4,473*f,7),SEA,3)
        draw_circle(Vector2(277+473*f,y),9,WHITE)
        text_at(766,y+6,str(o[k])+"%",17,SEA,81,true)
        zones.append([Rect2(265,y-20,500,40),k])
    text_at(34,508,"精细与极致保留间接光和高分辨率阴影，流畅优先降低显卡负担。",16,SOFT)
    text_at(34,557,"自动保存到本机" if keys.status=="" else keys.status,16,SEA)
    button(Rect2(687,528,160,43),"继续游览","close",true)

func key_panel():
    var ids:Array=keys.labels.keys()
    var pages:=ceili(ids.size()/12.)
    text_at(406,157,"点击键位后按新键，Esc 取消",16,SOFT)
    button(Rect2(686,132,160,38),"恢复默认键位","reset",false,15)
    for i in 12:
        var n:=i+12*keypage
        if n>=ids.size():break
        var id:int=ids[n]
        var x:=32+418*(i%2)
        var y:=189+53*floori(i/2.)
        text_at(x+4,y+26,keys.labels[id],16)
        button(Rect2(x+209,y,185,38),keys.title(id),"bind"+str(id),listening==id,16)
    button(Rect2(640,527,58,39),"＜","prev")
    text_at(700,553,str(keypage+1)+" / "+str(pages),17,SOFT,86,true)
    button(Rect2(787,527,58,39),"＞","next")
    text_at(36,552,keys.status if keys.status!="" else (hint if hint!="" else "滚轮或 PgUp / PgDn 翻页，组合键随改绑更新。"),16,SEA)
    if listening!=0:
        zones.clear()
        box(Rect2(0,0,884,596),Color(.02,.05,.09,.83),22)
        box(Rect2(166,172,552,245),INK,18,EDGE)
        text_at(166,232,"更改按键   "+keys.labels[listening],23,WHITE,552,true)
        if conflict!=0:
            var other=keys.bindings.find_key(conflict)
            text_at(166,285,keys.title(other)+" 已用于「"+keys.labels[other]+"」",18,GOLD,552,true)
            button(Rect2(242,336,180,44),"回车交换","swap",true)
            button(Rect2(462,336,180,44),"取消","cancel")
        else:
            text_at(166,292,"请按下键盘按键或鼠标按键",18,SEA,552,true)
            text_at(166,362,"Esc 取消" if hint=="" else hint+"    Esc 取消",16,SOFT,552,true)

func sky_label(i:int)->String:
    if player.weather.seasons.selected==3 and i>=3:return ["小雪","大雪"][i-3]
    return SKY[i]

func weather_panel():
    var seasons=player.weather.seasons
    var winter:bool=seasons.selected==3
    for i in 4:
        button(Rect2(30+i*101,125,95,35),["清晨","白天","黄昏","夜晚"][i],"time"+str(i),player.weather.cycle.selected==i,16)
    for i in 5:
        var y:=172+i*69
        var r:=Rect2(30,y,398,60)
        var on:bool=i==player.weather.preset
        box(r,Color("20443f") if on else (EDGE if r.has_point(local_cursor()) else CARD),11,SEA if on else Color.TRANSPARENT)
        var a:=Vector2(66,y+30)
        if i<2:
            var sun:=a if i==0 else a-Vector2(6,6)
            draw_circle(sun,9,GOLD)
            for j in 8:
                var d:=Vector2.RIGHT.rotated(TAU*j/8.)
                draw_line(sun+d*12,sun+d*16,GOLD,2,true)
        if i>0:
            var cloud:=WHITE if i==1 else Color("bcd1e0")
            for v in [Vector2(-9,0),Vector2(0,-5),Vector2(10,0)]:draw_circle(a+v,8 if v.y==0 else 10,cloud)
            box(Rect2(a.x-10,a.y,20,8),cloud,2)
            if i>=3:
                for j in range(2 if i==3 else 4):
                    var p:=a+Vector2(-10+6*j,11)
                    if winter:
                        for k in 3:
                            var ray:=Vector2(3.,0.).rotated(PI*k/3.)
                            draw_line(p+Vector2.DOWN*4.-ray,p+Vector2.DOWN*4.+ray,WHITE,1.25,true)
                    else:draw_line(p,p+Vector2(1.5,7),SEA,1.8,true)
        text_at(103,y+37,sky_label(i),19,SEA if on else WHITE)
        var desc:String=DESCS[i]
        if winter and i>=3:desc=["雪花轻落，草尖覆白","雪势渐密，路面积雪"][i-3]
        text_at(177,y+36,desc,15,SOFT)
        zones.append([r,"sky"+str(i)])
    var weather=player.weather
    var next_sky:int=weather.dry_preset if weather.raining else weather.rain_preset
    for i in 4:
        button(Rect2(30+i*101,517,95,32),seasons.NAMES[i],"season"+str(i),seasons.selected==i,16)
    text_at(31,576,"点击天气、时段或季节即时切换" if player.touch!=null else "↑↓ 天气   ←→ 时段   PgUp/Dn 四季   "+keys.title(KEY_K)+" "+sky_label(next_sky),14,SOFT)
    button(Rect2(351,555,77,32),"完成","close",true,15)
    
func empty_panel():
    var c:=Vector2(442,283)
    for radius in [60,76,93]:draw_arc(c,radius,0,TAU,88,EDGE,1,true)
    draw_arc(c,30,PI*.72,PI*2.28,56,SEA,4,true)
    draw_polyline(PackedVector2Array([c+Vector2(-19,23),c+Vector2(0,48),c+Vector2(19,23)]),SEA,4,true)
    draw_circle(c,9,SEA)
    text_at(0,431,"暂无传送点",25,WHITE,884,true)
    text_at(0,473,"按 "+keys.title(KEY_M)+" 或 Esc 返回当前位置",17,SOFT,884,true)
    button(Rect2(342,509,200,46),"继续游览","close",true)


func wheel():
    for i in 6:
        var mid:=i*TAU/6.-PI*.5
        var poly:=PackedVector2Array()
        for j in 33:poly.append(origin+Vector2.from_angle(mid+(j-16)*.0317)*228)
        for j in 33:poly.append(origin+Vector2.from_angle(mid+(16-j)*.0317)*90)
        draw_colored_polygon(poly,SEA if pick==i else Color(.046,.109,.162,.94))
        var c:=origin+Vector2.from_angle(mid)*158
        var col:=INK if pick==i else WHITE
        var hands=[[-22,0,21,-38],[-23,-35,23,-35],[-24,-20,25,-6],[-13,3,12,3],[-13,-12,30,-16],[-13,15,13,15]][i]
        var neck:=c-Vector2(0,15)
        draw_circle(neck+Vector2(5 if i==5 else 0,-10),6,col)
        for xy in [Vector2(hands[0],hands[1]),Vector2(hands[2],hands[3])]:
            draw_line(neck,c+xy,col,4,true)
            draw_circle(c+xy,2,col)
        draw_line(neck,c+Vector2(0,3),col,5,true)
        for m in [-1,1]:draw_line(c+Vector2(0,1),c+Vector2(m*10,15),col,4,true)
        text_at(c.x-70,c.y+44,TITLES[i],18,col,140,true)
    draw_circle(origin,83,INK)
    draw_arc(origin,82,0.,TAU,96,EDGE,2.,true)
    text_at(origin.x-82,origin.y-1,"动作" if pick<0 else TITLES[pick],22,WHITE,164,true)
    text_at(origin.x-82,origin.y+26,"中心取消" if pick<0 else ("松开确认" if stick else "点击确认"),14,SEA,164,true)
    box(Rect2(origin.x-226,origin.y+254,452,44),INK,22)
    text_at(origin.x-226,origin.y+282,"轻触选择动作，点击中心返回" if player.touch!=null else "移动鼠标选动作    左键确认    Esc 取消",17,WHITE,452,true)

func choose():
    var i:=pick
    close()
    if i>=0:player.emote(GESTURES[i])

func slider():
    var f:=clampf((local_cursor().x-277.)/473.,0.,1.)
    keys.options[drag]=roundi(lerpf(20.,240.,f) if drag=="sensitivity" else 100.*f)
    keys.apply(drag)

func hit(s:String):
    match s:
        "close":close()
        "fly","photo":
            close(false)
            player.touch.send(KEY_TAB if s=="fly" else KEY_P)
        "reset":
            keys.defaults()
            keys.save()
            hint="已恢复默认键位"
        "fullscreen","vsync":keys.set_option(s,not keys.options[s])
        "sensitivity","volume":
            drag=s
            slider()
        "next","prev":keypage=posmod(keypage+(1 if s=="next" else -1),ceili(keys.labels.size()/12.))
        "cancel","swap":
            if s=="swap":
                keys.remap(listening,conflict)
                hint="两个键位已交换"
            listening=0
            conflict=0
        _:
            if s.begins_with("page"):present(s.right(1).to_int())
            elif s.begins_with("section"):section=s.right(1).to_int()
            elif s.begins_with("quality"):keys.set_option("quality",s.right(1).to_int())
            elif s.begins_with("fps"):keys.set_option("fps",s.right(1).to_int())
            elif s.begins_with("season"):player.weather.seasons.select(s.right(1).to_int())
            elif s.begins_with("sky"):player.weather.select(s.right(1).to_int())
            elif s.begins_with("time"):player.weather.cycle.select(s.right(1).to_int())
            elif s.begins_with("bind"):
                listening=s.substr(4).to_int()
                hint=""
    queue_redraw()

func point(pos:Vector2):
    cursor=pos
    if page==1:
        var d:=(cursor-origin)/ui_scale()
        pick=-1 if d.length()<84. else posmod(roundi((d.angle()+PI*.5)*6./TAU),6)
    if drag!="":slider()
    queue_redraw()

func _input(e:InputEvent):
    if not visible:return
    if not (e is InputEventMouse or e is InputEventKey):return
    get_viewport().set_input_as_handled()
    if e is InputEventMouseMotion:
        if page==1 and stick and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
            point(origin+(cursor-origin+e.relative).limit_length(226.*ui_scale()))
        else:point(e.position)
        return
    if e is InputEventKey and e.echo:return
    # A captured release reports the centre of the window, not the virtual pointer.
    if e is InputEventMouseButton and not (page==1 and stick and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED):
        point(e.position)
    var code:int=keys.raw(e)
    if not e.pressed:
        if code==-1:finish_drag()
        if page==1 and stick and keys.action(e)==keys.WHEEL:choose()
        return
    if code==KEY_ESCAPE:
        if listening:hit("cancel")
        else:close()
        return
    if conflict!=0 and code in [KEY_ENTER,KEY_KP_ENTER]:
        hit("swap")
        return
    if listening and not conflict:
        if not keys.valid(code):
            hint="此按键不可用，请换一个键"
            queue_redraw()
            return
        if keys.bindings.has(listening) and keys.bindings[listening]!=code and keys.bindings.find_key(code)!=null:
            conflict=code
            zones.clear()
        else:
            keys.remap(listening,code)
            hint=keys.labels[listening]+" 已绑定至 "+keys.title(listening)
            listening=0
        queue_redraw()
        return
    if page==1:
        if code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
            pick=posmod(pick+(-1 if code in [KEY_LEFT,KEY_UP] else 1),6) if pick>=0 else 0
            queue_redraw()
        elif code in [-1,KEY_ENTER,KEY_KP_ENTER]:choose()
        elif code==-2:close()
        return
    if not listening:
        var bound:int=keys.action(e)
        if bound in [KEY_M,KEY_SEMICOLON] and (code!=-1 or not Rect2(anchor(),Vector2(458 if page==2 else 884,596)*ui_scale()).has_point(cursor)):
            var target:=3 if bound==KEY_M else 2
            if page==target:close()
            else:present(target)
            return
        if page==2 and code in [KEY_PAGEUP,KEY_PAGEDOWN]:
            var seasons=player.weather.seasons
            seasons.select(posmod(seasons.selected+(1 if code==KEY_PAGEDOWN else -1),4))
            queue_redraw()
            return
        if page==2 and code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_KP_ENTER]:
            if code in [KEY_LEFT,KEY_RIGHT]:
                player.weather.cycle.select(posmod(player.weather.cycle.selected+(1 if code==KEY_RIGHT else -1),4))
            elif code in [KEY_UP,KEY_DOWN]:
                player.weather.select(posmod(player.weather.preset+(1 if code==KEY_DOWN else -1),5))
            else:close()
            queue_redraw()
            return
        if page==2 and bound==KEY_K and (code!=-1 or not Rect2(anchor(),Vector2(458,596)*ui_scale()).has_point(cursor)):
            player.weather.toggle()
            queue_redraw()
            return
        if page==0 and section==1 and code in [-4,-5,KEY_PAGEUP,KEY_PAGEDOWN]:
            var next_page:=clampi(keypage+(1 if code in [-5,KEY_PAGEDOWN] else -1),0,ceili(keys.labels.size()/12.)-1)
            if next_page!=keypage:hit("next" if next_page>keypage else "prev")
            return
    if code==-1:
        for item in zones:
            if item[0].has_point(local_cursor()):
                hit(item[1])
                return
