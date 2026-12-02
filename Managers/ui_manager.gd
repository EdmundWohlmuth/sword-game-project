extends Control

@onready var combat_ui: Control = $CombatUI
@onready var wander_ui: Control = $wander_ui


func set_combat():
  combat_ui.visible = true
  wander_ui.visible = false
  
func set_wander():
  combat_ui.visible = false
  wander_ui.visible = true
