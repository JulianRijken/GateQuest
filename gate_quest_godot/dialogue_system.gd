extends Node2D

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var label: RichTextLabel = $CanvasLayer/MarginContainer/Panel/MarginContainer/RichTextLabel
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

# todo, play sound randomly
@export var type_sound : AudioStream

@export var comma_delay: float = 0.2
@export var period_delay: float = 0.35

var is_talking : bool
var skip_talking: bool

signal next_sentence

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
			next_sentence.emit()

func start_dialoguing(dialogue: Dialogue) -> bool:
	
	if is_dialoguing():
		return false
	
	set_dialoguing(true)

	for dialogue_statement : DialogueStatement in dialogue.statements:
		if dialogue_statement is DialogueStatementSentence:
			await start_talking(dialogue_statement.sentence, dialogue.typing_speed)
			await next_sentence
		#elif dialogue_statement is DialogueStatementQuestions:
			

	set_dialoguing(false)
	return true

#func present_options(options: DialogueStatementQuestions)

func start_talking(sentence_to_speak: String, typing_speed: float):

	var speech_delay : float = 0

	label.clear()

	for i in sentence_to_speak.length():
		if skip_talking == false:
			await get_tree().create_timer(1 / typing_speed + speech_delay).timeout

		var character_to_speak := sentence_to_speak[i]

		label.append_text(character_to_speak)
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
