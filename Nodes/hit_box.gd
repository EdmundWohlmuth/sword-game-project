extends Node3D

enum armor_types
{
  NONE,   
  PADDED,  
  LEATHER, 
  CHAIN,   
  PLATE     
}
@export var zone_armor:armor_types = armor_types.NONE

@export var health_node:HealthNode
