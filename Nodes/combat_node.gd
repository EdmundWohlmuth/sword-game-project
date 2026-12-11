extends Node3D
class_name CombatNode

var hostiles_array:Array[CharacterBody3D]
var target:CharacterBody3D
var focused_index:int = 0

var in_combat:bool = false

enum weapon_types
{
  TWO_HAND,
  ONE_HAND,
  POLE_ARM
}
@export var current_weapon_type:weapon_types = weapon_types.ONE_HAND


enum guards
{
  MIDDLE,
  HIGH,
  HIGH_RIGHT,
  RIGHT,
  LOW_RIGHT,
  LOW_LEFT,
  LEFT,
  HIGH_LEFT
}
var current_guard:guards = guards.MIDDLE

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
  pass

## SETS GUARD STATE
func set_guard(index:int = 0):
  match index:
    0:
      current_guard = guards.MIDDLE   
    1:
      current_guard = guards.HIGH
    2:
      current_guard = guards.HIGH_RIGHT
    3:
      current_guard = guards.RIGHT
    3:
      current_guard = guards.LOW_RIGHT
    5:
      current_guard = guards.LOW_LEFT
    6:
      current_guard = guards.LEFT
    7:
      current_guard = guards.HIGH_LEFT

func add_combatants(char_to_add:CharacterBody3D):
  hostiles_array.append(char_to_add)
  
  if !in_combat:
    target = char_to_add
    start_combat()

func start_combat():
  print("In combat")
  in_combat = true

func remove_combatants(char_to_remove:CharacterBody3D):
  var remove_index:int = hostiles_array.find(char_to_remove)
  if hostiles_array[remove_index] == target: 
    hostiles_array.remove_at(remove_index)
    if !hostiles_array.is_empty():
      target = hostiles_array.pick_random()
    else:
      end_combat()

func end_combat():
  print("Left combat")
  in_combat = false
  #hostiles_array.clear()

func _input(event: InputEvent) -> void:
  if event.is_action_pressed("cycle_options") && in_combat:
    if focused_index + 1 == hostiles_array.size():
      focused_index = 0
    else: focused_index += 1
  
    target = hostiles_array[focused_index]
