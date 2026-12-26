extends RefCounted

const COUNTS={"walk":6,"run":6,"push":3,"land":4}
var banks={}
var decks={}
var last={}
var channels:Array[AudioStreamPlayer3D]=[]
var next_channel:=0
var last_clip:AudioStream

func setup(parent:Node3D, surfaces):
    for surface in surfaces:
        for event in COUNTS:
            var id=surface+"_"+event
            var clips:Array[AudioStream]=[]
            for i in COUNTS[event]:
                clips.append(load("res://sfx/shoes/"+id+str(i)+".wav"))
            banks[id]=clips
            decks[id]=[]
    # A contact stays where it happened even after the player has run past it.
    for i in 5:
        var speaker=AudioStreamPlayer3D.new()
        speaker.name="FootContact"+str(i)
        speaker.top_level=true
        speaker.unit_size=4.3
        speaker.max_db=0.
        speaker.max_distance=22.
        speaker.panning_strength=.7
        parent.add_child(speaker)
        channels.append(speaker)

func sample_clip(surface:String,event:String)->AudioStream:
    var key=surface+"_"+event
    var deck:Array=decks[key]
    if deck.is_empty():
        deck.assign(range(COUNTS[event]))
        deck.shuffle()
        if deck.back()==last.get(key,-1):deck.push_front(deck.pop_back())
    var index=deck.pop_back()
    last[key]=index
    return banks[key][index]

func play(at:Vector3,surface:String,event:String,gain:float,side:float):
    var channel=channels[next_channel]
    next_channel=(next_channel+1)%channels.size()
    channel.global_position=at+Vector3.UP*.056
    last_clip=sample_clip(surface,event)
    channel.stream=last_clip
    channel.pitch_scale=randf_range(.968,1.036)+side*.011
    channel.volume_db=gain+randf_range(-.85,.85)
    channel.play()

func stop():
    for channel in channels:channel.stop()
