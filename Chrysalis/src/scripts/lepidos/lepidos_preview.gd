extends CanvasLayer

func _ready() -> void:
	$LepidosPanel.open.call_deferred(false)
