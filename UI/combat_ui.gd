extends Control

var camera_input_dir
var camera_sensitivity = 0.25

var guard_positions:Array[Vector2] = [Vector2(0,0), Vector2(0,0.5), Vector2(0.5,0.5), Vector2(0.5,0), Vector2(0.5,-0.5),
                                      Vector2(-0.5,-0.5), Vector2(-0.5, 0), Vector2(-0.5,0.5)]
                                      
@onready var top_left_color_rect: ColorRect = $TopLeftColorRect
@onready var top_right_color_rect: ColorRect = $TopRightColorRect
@onready var bottom_right_color_rect: ColorRect = $BottomRightColorRect
@onready var bottom_left_color_rect: ColorRect = $BottomLeftColorRect
@onready var right_color_rect: ColorRect = $RightColorRect
@onready var left_color_rect: ColorRect = $LeftColorRect
@onready var top_color_rect: ColorRect = $TopColorRect
@onready var center_color_rect: ColorRect = $CenterColorRect
                              
var rect_array:Array[ColorRect]                                    

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
  SignalManager.connect("_send_block_to_ui", set_block_ui)
  rect_array = [
    center_color_rect, top_color_rect, top_right_color_rect, right_color_rect, bottom_right_color_rect,
    bottom_left_color_rect, left_color_rect, top_left_color_rect
  ]

func _unhandled_input(event: InputEvent) -> void:
  var is_cam_motion := (
    event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
  )
  #
  #if is_cam_motion:
    #camera_input_dir = event.screen_relative
    #camera_input_dir.y = -camera_input_dir.y
    #
    #var last_dist:float = 100.0
    #for x in guard_positions.size():
      #if guard_positions[x].distance_to(camera_input_dir) < last_dist: 
        #last_dist = guard_positions[x].distance_to(camera_input_dir)
        #set_block_ui(x)

func set_block_ui(index:int):
  for x in rect_array.size():
    if x == index: rect_array[x].color = Color.RED
    else: rect_array[x].color = Color.WHITE
    
    
