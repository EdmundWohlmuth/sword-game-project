extends CharacterBody3D

@onready var ray_cast: RayCast3D = $RayCast3D
@onready var combat_node: Node3D = $CombatNode

func _physics_process(delta: float) -> void:
  ray_cast.look_at(GameManager.player.position)

  if ray_cast.is_colliding():
    var collsion = ray_cast.get_collider()
    #print(str(collsion))
    
    ## ADD Characters to the combat nodes
    if collsion == GameManager.player && !combat_node.in_combat:
      combat_node.add_combatants(collsion)
      #combat_node.target = collsion
      #combat_node.start_combat()
      collsion.combat_node.add_combatants(self)
      #collsion.combat_node.target = self
      #collsion.combat_node.start_combat()
  
  ## REMOVE CHARACTERS FROM COMBAT
  elif combat_node.in_combat: 
    #combat_node.target.combat_node.remove_combatants(self)
    combat_node.remove_combatants(combat_node.target)
    combat_node.target.combat_node.remove_combatants(self)
    #combat_node.target.combat_node.end_combat()
    #combat_node.end_combat()
    #combat_node.target = null
