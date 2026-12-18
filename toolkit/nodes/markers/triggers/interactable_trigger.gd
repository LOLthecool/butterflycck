@tool
extends CCKTrigger
## This trigger fires an event whenever a player clicks on the hitbox.
##
## This node requires an [Area3D] set as monitorable to detect when a player targets it.
## [br]
## It can also add a highlight effect to a mesh when hovered over.
class_name InteractableTrigger

## Used to detect a player attempting to click this object.
## Should be monitorable and in no collision layers other than layer 3.
@export var hitbox: CollisionObject3D
## The maximum distance this can be clicked from, calculated from the player's
## origin (the player's hand or camera) to the point on the hitbox surface where 
## the raycast collided. If negative, there is no maximum distance.
@export var max_click_distance: float = -1.0
## The mesh that gets highlighted when the hitbox is hovered over.
## Generally this should either be the mesh of the clickable object or a mesh
## in the shape of the hitbox. If this is not set it may be hard for players
## to realize this object is clickable.
@export var highlight_target: MeshInstance3D


func get_uploader_warnings() -> Array[BaseRoot.Warning]:
	var warnings: Array[BaseRoot.Warning] = get_universal_warnings()

	if !hitbox:
		warnings.append(
			BaseRoot
			.Warning
			.new(
				BaseRoot.Warning.WarningLevel.Error,
				"Interactable missing hitbox",
				"The Interactable requires a hitbox to be clicked.",
				self,
				false,
			)
		)
	else:
		if hitbox.collision_layer != 0 and hitbox.collision_layer != 3:
			warnings.append(
				BaseRoot
				.Warning
				.new(
					BaseRoot.Warning.WarningLevel.Info,
					"Interactable hitbox exists in other layers",
					"The hitbox for the Interactable exists in layers other than the \
							Interactables physics layer, this might not be intentional.",
					hitbox,
					true,
					func():
						hitbox.collision_layer = hitbox.collision_layer & 3
						return true,
				)
			)

	if !highlight_target:
		warnings.append(
			BaseRoot
			.Warning
			.new(
				BaseRoot.Warning.WarningLevel.Info,
				"Interactable has no highlight mesh",
				"A highlight mesh is important to indicate that an object is clickable,\
						you should consider adding a highlight target.",
				self,
				false,
			)
		)

	return warnings


func get_trigger_info() -> Dictionary[String, Variant]:
	var values: Dictionary[String, Variant] = { }
	var parent: Node = get_parent()

	values["version"] = get_marker_version_string()

	values["hitbox"] = parent.get_path_to(hitbox)
	values["max_click_distance"] = max_click_distance
	if highlight_target:
		values["highlight_mesh"] = parent.get_path_to(highlight_target)

	return values

func get_trigger_name() -> String:
	return "InteractableTrigger_%s" % name

func get_trigger_version_string() -> String:
	return "2"
