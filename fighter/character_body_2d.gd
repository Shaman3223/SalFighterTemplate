class_name Fighter extends CharacterBody2D


const SPEED = 500.0
const JUMP_VELOCITY = -900.0
var gravityMultiplier = 3.0

var state: String = "Idle"
var health: float = 100

@export var startsFlipped: bool = false



@export var binds: Dictionary = {
	"Up" = "ui_up",
	"Down" = "ui_down",
	"Jump" = "ui_accept",
	"Right" = "ui_right",
	"Left" = "ui_left",
	"Heavy_Attack" = "HeavyAttack",
	"Light_Attack" = "LightAttack",
}

@onready var frameDataManager: FrameDataManager = $FrameDataManager

@export_group("Frames")
#@export var moves: Dictionary[String, FrameSequence] = {
	#"Heavy" = FrameSequence.new("i", []),
	#"Light" = FrameSequence.new(),
	#"Idle" = FrameSequence.new(),
	#"Recovery" = FrameSequence.new(),
#}
@export var attackOne: FrameSequence
@export var attackTwo: FrameSequence
@export var idleFrames: FrameSequence
@export var recovery: FrameSequence
@export var stun: FrameSequence

@onready var currentframes: FrameSequence = FrameSequence.new()

func _ready() -> void:
	$Sprite2D.flip_h = startsFlipped

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta * gravityMultiplier

	# Handle jump.
	if Input.is_action_just_pressed(binds["Jump"]) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis(binds["Left"], binds["Right"])
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED * 0.05)
		
	if direction < 0:
		$Sprite2D.flip_h = true
	if direction > 0:
		$Sprite2D.flip_h = false
		
	if Input.is_action_just_pressed(binds["Heavy_Attack"]):
		performAttack(attackOne)
		
	if Input.is_action_just_pressed(binds["Light_Attack"]):
		performAttack(attackTwo)
	
	#$FrameDataManager.actuateFrameDataOnFrame()
	move_and_slide()

func performAttack(fs: FrameSequence):
	if get_myCurrentFrameData().frameType != FrameData.frameTypes.NonAttack:
		return
	
	state = "Attacking"
	gravityMultiplier *= 1.5
	newMove(fs)

func onAttacked(AttackedFrame: FrameData):
	print(AttackedFrame.pushbackPower)
	state = "vulnerable"
	velocity += Vector2(100,-100) * AttackedFrame.pushbackPower
	$FrameDataManager.resetHitboxes()
	frameDataManager.clearFrameDataQueue()
	newMove(stun)
	currentframes.extendFirstFD(AttackedFrame.stun)
	print(frameDataManager.frames)

func newMove(move: FrameSequence):
	$FrameDataManager.clearFrameDataQueue()
	currentframes.copy(move)
	
	$FrameDataManager.addFrameDataQueue(currentframes)



func _on_sprite_2d_animation_finished() -> void:
	if state != "Idle":
		state = "Idle"
		gravityMultiplier = 3.0


#func _on_sprite_2d_frame_changed() -> void:
	#var currentFrame = $Sprite2D.frame
	#if state == "Attacking":
		#$FrameDataManager.actuateFrameDataOnFrame(currentFrame)


func _on_hurt_box_area_entered(area: Area2D) -> void:
	if area.get_parent() != self:
		var ap = area.get_parent()
		if ap is Fighter:
			
			if state == "vulnerable":
				print("combo")
			onAttacked(ap.frameDataManager.get_current_frameData())
			ap.iHitSomeone()
			ap.frameDataManager.resetHitboxes()
			



func _on_frame_data_manager_frames_executed() -> void:
	if state != "Idle":
		state = "Idle"
		gravityMultiplier = 3.0
	else:
		newMove(idleFrames)

func get_myCurrentFrameData() -> FrameData:
	return frameDataManager.get_current_frameData()

func iHitSomeone():
	frameDataManager.removeRecoveryFrames()
