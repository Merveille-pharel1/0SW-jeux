extends Node2D

signal document_read

@export var interaction_text: String = "Lire le dossier"
@export var pause_while_reading: bool = true
@export var document_title: String = "UN ESPOIR SUBSISTE"
@export_multiline var document_text: String = ""

@onready var interaction_box: Area2D = $InteractionBox
@onready var reading_panel: Control = $CanvasLayer/LepidosPanel
var has_been_read := false


func _ready() -> void:
	interaction_box.set_label(interaction_text)
	interaction_box.interact.connect(open_document)
	reading_panel.closed.connect(_on_document_closed)
	reading_panel.set_document(document_title, document_text)


func open_document() -> void:
	if get_tree().paused or reading_panel.visible:
		return
		
	if reading_panel.open(pause_while_reading):
		interaction_box.panel.hide()
		if not has_been_read:
			has_been_read = true
			document_read.emit()


func _on_document_closed() -> void:
	interaction_box.panel.visible = interaction_box.player_inside
