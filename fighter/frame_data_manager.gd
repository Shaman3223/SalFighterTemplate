class_name FrameDataManager extends Node

@onready var animatedSprite2d = $"../Sprite2D"
@onready var hitboxes: Array[Node] = $"../Hitbox".get_children()
@onready var myHurtbox = $"../CollisionShape2D"

@export var frames: Array[FrameData]

var currentFrame: int = 0

signal framesExecuted

var isAttacking: bool = false

func _on_timer_timeout() -> void:
	if frames.is_empty():
		return
	if currentFrame > frames.size() -1:
		framesExecuted.emit()
		return
	
	var thisFrameData = frames[currentFrame] 
	#print("frame ", currentFrame, "|| FrameState: ", FrameData.frameTypes.keys()[thisFrameData.frameType])


	isAttacking = thisFrameData.frameType == FrameData.frameTypes.NonAttack
	animatedSprite2d.frame = thisFrameData.frameNumber

	resetHitboxes()

	if thisFrameData.hitBoxesNeeded > 0:
		setUpHitboxes(thisFrameData)

	var newHRBPOS: Vector2 = thisFrameData.myHurtBoxPosition
	if animatedSprite2d.flip_h:
		newHRBPOS.x *= -1
	
	myHurtbox.position = newHRBPOS
	
	currentFrame += 1



func setUpHitboxes(thisFrameData: FrameData):
	for hb in range(thisFrameData.hitBoxesNeeded):
		var hbc: CollisionShape2D = hitboxes[hb]
		hbc.disabled = false
		var newHTBPOS: Vector2 = thisFrameData.myHitBoxPosition[hb]
		if animatedSprite2d.flip_h:
			newHTBPOS.x *= -1
		hbc.position = newHTBPOS

func resetHitboxes():
	for hb in hitboxes:
		hb.disabled = true
		hb.position = Vector2.ZERO

func clearFrameDataQueue():
	frames.clear()
	currentFrame = 0

func addFrameDataQueue(newFrames: FrameSequence):
	print("New Frame Sequence Added: ", newFrames.sequenceName, " to ", get_parent().name)
	var newvalues: Array[FrameData] = newFrames.Frames
	frames.append_array(newvalues)

func get_current_frameData() -> FrameData:
	return frames[currentFrame -1]

func removeRecoveryFrames():
	var moveStillHasRecoveryFrames: bool = true
	var indx: int = 0
	while moveStillHasRecoveryFrames:
		
		var fi: FrameData = frames[indx]
		if fi.frameType == FrameData.frameTypes.Recovery:
			print("we erased frame number: ", frames.find(fi))
			frames.erase(fi)
		
		indx += 1
		
		for f in frames:
			if fi.frameType == FrameData.frameTypes.Recovery:
				moveStillHasRecoveryFrames = true
				continue
			else:
				moveStillHasRecoveryFrames = false
			
			
