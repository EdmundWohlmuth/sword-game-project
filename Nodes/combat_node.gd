extends Node3D
class_name CombatNode

@onready var swing_delay: Timer = $SwingDelayTimer ##TODO: Determine via wepaon
@onready var hit_cast: RayCast3D = $HitCast  ##TODO: Determine length (target pos.x) via wepaon

var hostiles_array:Array[CharacterBody3D]
var target:CharacterBody3D
@export var parent_char:CharacterBody3D
var focused_index:int = 0

var in_combat:bool = false

var is_swinging:bool = false
var was_blocked:bool = false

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
func _process(_delta: float) -> void:
  if in_combat: hit_cast.look_at(target.position)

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

## Sets if the current guard is defensive or not 
##(if having the weapon in this guard stops attacks from the same guard)
func set_defensive_guard():
  pass

## Add characters to the combat
func add_combatants(char_to_add:CharacterBody3D):
  hostiles_array.append(char_to_add)
  
  if !in_combat:
    target = char_to_add
    start_combat()

func start_combat():
  in_combat = true

## removes characters from the combat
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

func start_swing():
  if !is_swinging:
    is_swinging = true
    swing_delay.start(0.25) ##TODO: Replace with sword's siwing time

func has_hit() -> bool:
  if hit_cast.is_colliding():
    if hit_cast.get_collider() == target:
      print(str(hit_cast.get_collider()))
      return true
    else: return false
    
  else: return false


func _on_swing_delay_timer_timeout() -> void:
  if has_hit() && !was_blocked: parent_char.melee_attack()
  elif has_hit() && was_blocked:
    set_guard(0)
    target.combat_node.set_guard(0)
  #else:
    #set_guard(0)
    #target.combat_node.set_guard(0)
  
  is_swinging = false
  swing_delay.stop()
