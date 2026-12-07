extends CharacterBody3D

@onready var ray_cast: RayCast3D = $RayCast3D

func _physics_process(delta: float) -> void:
  ray_cast.look_at(GameManager.player.position)

  if ray_cast.is_colliding():
    var collsion = ray_cast.get_collider()
    #print(str(collsion))
    
    if collsion == GameManager.player:
      collsion.combat_node.add_combatants(self)
