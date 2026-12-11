extends CharacterBody3D

const WALK_SPEED = 2
const RUN_SPEED = 5
const SPRINT_SPEED = 10
const JUMP_VELOCITY = 4.5

@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animation_player: AnimationPlayer = $"Y Bot/AnimationPlayer"
@onready var char_mesh: Node3D = $"Y Bot"
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var aim_cooldown_timer: Timer = $AimCooldownTimer
@onready var combat_node: Node3D = $CombatNode

var can_aim:bool = true

#region Camera
# === NODES === #
@onready var cam_pivot: Node3D = $CamPivot
@onready var spring_arm_3d: SpringArm3D = $CamPivot/SpringArm3D
@onready var camera_3d: Camera3D = $CamPivot/SpringArm3D/Camera3D
# === VARS === #
@export var camera_sensitivity:float = 0.5
#endregion

enum states
{
  WANDER,
  COMBAT,
  UI,
  PAUSED,
  CUTSCENE,
  OVERRIDE_CONTROL
}
var current_state:states = states.WANDER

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

var current_speed:float = 0
var linear_velocity:float = 0

var last_move_dir:Vector3 = Vector3.BACK

var toggle_walk:bool = false

var has_long_weapon:bool = true
var is_long_drawn:bool = false
var has_short_weapon:bool = true
var is_short_drawn:bool = false

var is_cam_right:bool = true

var cam_pos_right:Vector3 = Vector3(-0.3, 0.7, -0.3)
var cam_pos_left:Vector3 = Vector3(0.3, 0.7, -0.3)

var camera_input_dir:Vector2 = Vector2.ZERO

var guard_positions:Array[Vector2] = [Vector2(0,0), Vector2(0,0.5), Vector2(0.5,0.5), Vector2(0.5,0), Vector2(0.5,-0.5),
                                      Vector2(-0.5,-0.5), Vector2(-0.5, 0), Vector2(-0.5,0.5)]

func _ready() -> void:
  current_speed = RUN_SPEED
  GameManager.player = self
  Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

## Specific Key Inputs
func _input(event: InputEvent) -> void:
  if current_state != states.COMBAT:
    # Toggle walk / run
    if event.is_action_pressed("Walk_Toggle"):
      if set_walk_run() == false:
        current_speed = WALK_SPEED
        toggle_walk = true
      else:
        current_speed = RUN_SPEED
        toggle_walk = false
      
    # Sprinting    
    if event.is_action_pressed("Sprint"):
      current_speed = SPRINT_SPEED
    elif event.is_action_released("Sprint"):
      if set_walk_run(): current_speed = WALK_SPEED
      else: current_speed = RUN_SPEED
   
  # Temp 
  if event.is_action_pressed("ui_cancel"):
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE ##TODO WHEN UI IS READY SET TO: Input.MOUSE_MODE_CONFINED
    
  # Drawing / sheathing weapons
  if event.is_action_pressed("Draw_Long"): toggle_long_weapon()
  if event.is_action_pressed("Draw_Short"): toggle_short_weapon()
    
  if event.is_action_pressed("Switch_Shoulder_View"): toggle_shoulder_view()
  
  if event.is_action_pressed("Attack1") && current_state == states.COMBAT: melee_attack()

## Mouse Movement (Cam look) & Guard Positions w/ Mouse Movement
func _unhandled_input(event: InputEvent) -> void:
  var is_cam_motion := (
    event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
  )
  if is_cam_motion:
    camera_input_dir = event.screen_relative * camera_sensitivity
    if current_state == states.COMBAT && can_aim: 
      var cam_pos:Vector2 = Vector2(event.screen_relative.x, -event.screen_relative.y)
      cam_mouse_input(cam_pos)

func cam_mouse_input(cam_pos:Vector2):
  var last_dist:float = 100.0
  for x in guard_positions.size():
    if guard_positions[x].distance_to(cam_pos) < last_dist: 
      last_dist = guard_positions[x].distance_to(cam_pos)
      set_guard(x)
      
      animation_tree.set("parameters/GuardAnimBlend2D/blend_position",guard_positions[x])
      SignalManager.emit_signal("_send_block_to_ui", x)
      
      can_aim = false
      aim_cooldown_timer.start()
      
          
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

## SETS WALKING OR RUNNING SPEED
func set_walk_run() -> bool:
    if toggle_walk == false: return false
    else: return true     

## DRAWS / WITHDRAWS PLAYERS LONG WEAPON
func toggle_long_weapon():
  if is_short_drawn: toggle_short_weapon()
  else:
    if is_long_drawn: 
      is_long_drawn = false
      set_player_state(states.WANDER)
      SignalManager.emit_signal("_toggle_sheath", true)
    else: 
      is_long_drawn = true
      SignalManager.emit_signal("_toggle_sheath", false)
      set_guard(0)
      set_player_state(states.COMBAT)

## DRAWS / WITHDRAWS PLAYERS SHORT WEAPON
func toggle_short_weapon():
  if is_long_drawn: toggle_long_weapon()
  else:
    if is_short_drawn: 
      is_short_drawn = false
      set_player_state(states.WANDER)
    else: 
      is_short_drawn = true
      set_player_state(states.COMBAT)


func melee_attack():
  #if current_guard == guards.HIGH: camera_input_dir = Vector2(-0.5, -0.5)
  #else: camera_input_dir = camera_input_dir * -1
  match current_guard:
    guards.HIGH: camera_input_dir = Vector2(-0.5, -0.5)
    guards.HIGH_RIGHT: camera_input_dir = Vector2(-0.5, -0.5)
    guards.RIGHT: camera_input_dir = Vector2(-0.5, 0.0)
    guards.LOW_RIGHT: camera_input_dir = Vector2(-0.5, 0.5)
    guards.LOW_LEFT: camera_input_dir = Vector2(0.5, 0.5)
    guards.LEFT: camera_input_dir = Vector2(0.5, 0)
    guards.HIGH_LEFT: camera_input_dir = Vector2(0.5, -0.5)
  
  cam_mouse_input(camera_input_dir)
  #print("SWOOSH " + str(camera_input_dir))

## SWITCHES WHICH SHOULDER THE CAMERA IS OVER
func toggle_shoulder_view():
  if is_cam_right:
    is_cam_right = false
    spring_arm_3d.position = cam_pos_left
  else:
    is_cam_right = true
    spring_arm_3d.position = cam_pos_right

## CHANGES THE PLAYER STATE TO THE PASSED ARGUMENT 
func set_player_state(state:states):
  match state:
    states.WANDER:
      current_speed = RUN_SPEED
      animation_tree.tree_root.get_node("Blend2").filter_enabled = false
      UiManager.set_wander()
    states.COMBAT:
      current_speed = WALK_SPEED
      animation_tree.tree_root.get_node("Blend2").filter_enabled = true
      UiManager.set_combat()
    
  if state != current_state: current_state = state

## Handles Movement
func _physics_process(delta: float) -> void:
  # Add the gravity.
  if not is_on_floor():
    velocity += get_gravity() * delta


  # Handles Camera
  if current_state == states.WANDER: cam_pivot.rotation.x = clamp(cam_pivot.rotation.x, -PI / 2.0, PI / 3.0)
  elif current_state == states.COMBAT: cam_pivot.rotation.x = clamp(cam_pivot.rotation.x, -PI / 24.0, PI / 24.0)
 
  # HORIZONTAL
  if current_state == states.WANDER:
    cam_pivot.rotation.y -= camera_input_dir.x * delta 
  elif current_state == states.COMBAT:
    pass
  
  # VERTICAL
  cam_pivot.rotation.x += camera_input_dir.y * delta 
  camera_input_dir = Vector2.ZERO
  
  # Set "Forwards" Direction be be the camera's facing
  var forward := camera_3d.global_basis.z
  var right := camera_3d.global_basis.x

  # Get the input direction and handle the movement/deceleration.
  var input_dir := Input.get_vector("Right", "Left", "Backward", "Forward")
  var direction := forward * -input_dir.y + right * -input_dir.x
  direction = direction.normalized()
  if direction:
    velocity.x = direction.x * current_speed
    velocity.z = direction.z * current_speed
  else:
    velocity.x = move_toward(velocity.x, 0, current_speed)
    velocity.z = move_toward(velocity.z, 0, current_speed)

  move_and_slide()
  
  if current_state == states.WANDER:
    if direction:
      last_move_dir = direction
    
    var target_angle := Vector3.BACK.signed_angle_to(last_move_dir, Vector3.UP)
    char_mesh.global_rotation.y = lerp_angle(char_mesh.rotation.y, target_angle, 10 * delta)
    
  elif current_state == states.COMBAT:
    if combat_node.in_combat:
      var target_angle := Vector3.BACK.signed_angle_to(combat_node.target.position - position, Vector3.UP)
      cam_pivot.rotation.y = lerp_angle(cam_pivot.rotation.y, target_angle, 10 * delta)
      char_mesh.global_rotation.y = lerp_angle(char_mesh.rotation.y, cam_pivot.rotation.y, 10 * delta)
    else: 
      char_mesh.global_rotation.y = lerp_angle(char_mesh.rotation.y, cam_pivot.rotation.y, 10 * delta)
      
  linear_velocity = velocity.length()


func _on_aim_cooldown_timer_timeout() -> void:
  can_aim = true
