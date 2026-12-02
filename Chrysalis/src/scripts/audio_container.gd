extends VBoxContainer

@onready var mute_button: CheckButton = %MuteButton

const MUTE_OFF: Texture2D = preload("res://assets/sprites/ui/mute_off.png")
const MUTE_ON: Texture2D = preload("res://assets/sprites/ui/mute_on.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var audioSettings := get_children()

	resize_switch(mute_button, 0.05)

	for audioSetting in audioSettings:
		var slider := audioSetting.get_node_or_null("Slider") as HSlider
		if slider == null:
			continue
		
		var bus := StringName(String(audioSetting.name).trim_suffix("Container"))
		var busVolume = Audio.get_volume(bus)

		slider.value = busVolume
		audioSetting.get_node("Value").text = str(int(busVolume * 100)) + " %"

		slider.value_changed.connect(func(value: float): _on_value_changed(bus, value, audioSetting))

	mute_button.set_pressed_no_signal(Audio.is_muted())
	mute_button.toggled.connect(Audio.set_muted)	

	Audio.mute_changed.connect(mute_button.set_pressed_no_signal)


func resize_switch(button: CheckButton, factor: float) -> void:
	var icons := {
		"checked": MUTE_ON,
		"unchecked": MUTE_OFF
	}

	for icon_name in icons:
		var texture : Texture2D = icons[icon_name]
		var image := texture.get_image()

		if image == null:
			continue

		# Ne pas modifier l’image partagée par les prochaines ouvertures.
		image = image.duplicate() as Image
		image.resize(
			maxi(1, roundi(image.get_width() * factor)),
			maxi(1, roundi(image.get_height() * factor)),
			Image.INTERPOLATE_LANCZOS
		)

		button.add_theme_icon_override(
			icon_name,
			ImageTexture.create_from_image(image)
		)

func _on_value_changed(bus: StringName, value: float, settingContainer: HBoxContainer) -> void:
	Audio.set_volume(bus, value)
	settingContainer.get_node("Value").text = str(int(value * 100)) + " %"
