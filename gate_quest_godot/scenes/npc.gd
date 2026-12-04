extends Node2D
class_name NPC

@export var dialogue : Dialogue
@onready var interactable: Interactable = $Interactable

func _on_interactable_interacted() -> void:
	DialogueSystem.start_dialoguing(dialogue)

func _draw() -> void:
	# Maybe move this code with a bool to the interactable
	interactable.is_interactable = DialogueSystem.is_dialoguing() == false
