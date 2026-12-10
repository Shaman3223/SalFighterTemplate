#contains frameData
class_name FrameSequence extends Resource

@export var sequenceName: String = ""
@export var Frames: Array[FrameData] = []

func _init(sn: String = "", fs: Array[FrameData] = []) -> void:
	sequenceName = sn
	Frames = fs

#var mockFS: FrameSequence = FrameSequence.new("boul", [
	#FrameData.new(0,8),
	#FrameData.new(0,9),
	#FrameData.new(0,10),
	#])

func extendFirstFD(byhowmuch: int):
	var dupval = Frames[0]
	for hm in range(byhowmuch):
		Frames.append(dupval)


func copy(fs: FrameSequence):
	Frames.clear()
	Frames.append_array(fs.Frames)
	
	sequenceName = fs.sequenceName
