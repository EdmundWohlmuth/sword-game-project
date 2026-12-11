extends Node3D

var hostiles_array:Array[CharacterBody3D]
var target:CharacterBody3D
var focused_index:int = 0

var in_combat:bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
  pass

func add_combatants(char_to_add:CharacterBody3D):
  hostiles_array.append(char_to_add)
  
  if !in_combat: 
    in_combat = true
    target = char_to_add
    start_combat()

func start_combat():
  print("In combat")
  in_combat = true

func remove_combatants(char_to_remove:CharacterBody3D):
  var remove_index:int = hostiles_array.find(char_to_remove)
  print("index: "+str(remove_index))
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
  if event.is_action_pressed("cycle_options"):
    if focused_index + 1 == hostiles_array.size():
      focused_index = 0
    else: focused_index += 1
  
    target = hostiles_array[focused_index]
