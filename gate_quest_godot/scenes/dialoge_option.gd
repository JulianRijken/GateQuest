extends PanelContainer
class_name DialogueOption

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var text: RichTextLabel = $MarginContainer/SplitContainer/Text

var selected := false

func reset() -> void:
	animation_player.stop()

func set_selected(select: bool) -> void:
	
	if selected != select:
		if select == true:
			animation_player.play("dialoge_option_selected")
		else:
			animation_player.play_backwards("dialoge_option_selected")
		
		selected = select
