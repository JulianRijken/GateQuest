extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var full_text_label: RichTextLabel = $CanvasLayer/MarginContainer/Panel/MarginContainer/FullText
@onready var options_container: DialogueOptions =  $CanvasLayer/MarginContainer/Panel/MarginContainer/Options
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D


# todo, play sound randomly
@export var type_sound : AudioStream

@export var comma_delay: float = 0.2
@export var period_delay: float = 0.35

var is_talking : bool
var skip_talking: bool

signal interact

func _ready() -> void:
	canvas_layer.visible = false

func is_dialoguing() -> bool:
	return canvas_layer.visible == true

func set_dialoguing(dialoguing: bool) -> void:
	canvas_layer.visible = dialoguing

func _unhandled_input(event: InputEvent) -> void:

	if is_dialoguing() == false:
		return

	if Input.is_action_just_pressed("Interact"):
		if is_talking:
			skip_talking = true
		else:
			interact.emit()

func start_dialoguing(dialogue: Dialogue) -> bool:
	
	if is_dialoguing():
		return false
	
	set_dialoguing(true)

	for dialogue_element : DialogueElement in dialogue.statements:
		
		# Hide all other statements
		full_text_label.visible = false
		options_container.visible = false
	
		if dialogue_element is DialogueElementSentence: # Sentence
			full_text_label.visible = true
			await start_talking(dialogue_element.sentence, dialogue.typing_speed)
			await interact
		elif dialogue_element is DialogueElementOptions: # Options
			options_container.visible = true
			options_container.show_options(dialogue_element)
			await interact
			options_container.visible = false
			full_text_label.visible = true
			var selectedOption = dialogue_element.options[options_container.selected]
			await start_talking(selectedOption.response, dialogue.typing_speed)
			await interact

	set_dialoguing(false)
	return true

#func present_options(options: DialogueStatementQuestions)

func start_talking(sentence_to_speak: String, typing_speed: float):

	var speech_delay : float = 0

	full_text_label.clear()

	for i in sentence_to_speak.length():
		if skip_talking == false:
			await get_tree().create_timer(1 / typing_speed + speech_delay).timeout

		var character_to_speak := sentence_to_speak[i]

		full_text_label.append_text(character_to_speak)
		audio.stream = type_sound
		audio.play()

		speech_delay = 0

		if character_to_speak == ',':
			speech_delay = comma_delay
		elif character_to_speak == '.':
			speech_delay = period_delay

		# Is talking is set after the delay and every time a character is appended
		is_talking = true

	# stop talking
	is_talking = false
	skip_talking = false
