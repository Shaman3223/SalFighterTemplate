class_name FrameData extends Resource

enum frameTypes{
	StartUp,
	Attack,
	Recovery,
	Invincible,
	NonAttack,
	Knocked
}

@export var frameType: frameTypes
@export var frameNumber: int = 2

@export_group("Effect")
@export var damage: float = 0
@export var stun: int = 0
@export var pushbackPower: Vector2 = Vector2.ONE

@export_group("HitHurtBox")
@export var myHurtBoxPosition: Vector2 = Vector2.ZERO
@export var hitBoxesNeeded: int = 0
@export var myHitBoxPosition: Array[Vector2] = []

func _init(ft: int = 0 ,fn: int = 0) -> void:
	frameType = ft
	frameNumber = fn
