extends VBoxContainer
class_name DialogueOptions

@export var options: Array[DialogueOption]

var given_options: Array[DialogueElementOption]

var selected : int


func _unhandled_input(event: InputEvent) -> void:

	if visible == false:
		return
		
	if given_options.size() == 0:
		return

	if Input.is_action_just_pressed("move_up"):
		selected -= 1
		if selected < 0:
			selected = given_options.size() - 1
		select_option()
		
	if Input.is_action_just_pressed("move_down"):
		selected += 1
		if selected > given_options.size() - 1:
			selected = 0
		select_option()
			
func select_option() -> void:
	for option in options:
		option.set_selected(false)

	options[selected].set_selected(true)

func show_options(elementOptions: DialogueElementOptions) -> void:

	options[0].set_selected(true)
	given_options = elementOptions.options
	selected = 0

	var optionCount = given_options.size()

	for i in range(options.size()):
		var option : DialogueOption = options[i] # Get UI Option

		if  i < optionCount:
			var elementOption : DialogueElementOption = given_options[i] # Get Dialogue Option

			option.visible = true
			option.text.text = elementOption.option
		else:
			option.visible = false
