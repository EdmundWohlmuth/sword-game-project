extends Node3D

@onready var hand_node: Node3D = $Skeleton3D/RHandBoneAttachment/HandNode
@onready var sheath_node: Node3D = $Skeleton3D/HipBoneAttachmentD/SheathNode

@onready var long_sword_sheath_mesh: MeshInstance3D = $Skeleton3D/HipBoneAttachmentD/SheathNode/LongSwordSheathMesh
@onready var long_sword_blade_mesh: MeshInstance3D = $Skeleton3D/HipBoneAttachmentD/SheathNode/LongSwordBladeMesh

const LONG_SHEATHED_POS:Vector3 = Vector3(2.343, -3.78, 0.658)
const LONG_SHEATHED_ROT:Vector3 = Vector3(0.1, 3.8, -4.3)
const LONG_HELD_POS:Vector3 = Vector3(1.947,1.751,2.231)
const LONG_HELD_ROT:Vector3 = Vector3(-12.8,-12.9,132.6)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  SignalManager.connect("_toggle_sheath", toggle_sheath)
  toggle_sheath(true)

func toggle_sheath(is_sheath:bool):
  if !is_sheath:
    long_sword_blade_mesh.reparent(hand_node)
    long_sword_blade_mesh.position = LONG_HELD_POS
    long_sword_blade_mesh.rotation_degrees = LONG_HELD_ROT
  else:
    long_sword_blade_mesh.reparent(sheath_node)
    long_sword_blade_mesh.position = LONG_SHEATHED_POS
    long_sword_blade_mesh.rotation_degrees = LONG_SHEATHED_ROT
