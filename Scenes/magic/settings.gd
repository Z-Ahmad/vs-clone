class_name Settings
## Choices from the options menu that are remembered between launches.

const FILE = "user://settings.cfg"

## How loud each audio bus is, from 0 to 1. Master covers the other two.
static var volumes := {"Master": 1.0, "Music": 1.0, "Effects": 1.0}
static var _loaded := false


static func load_saved() -> void:
	if _loaded:
		return
	_loaded = true
	var file := ConfigFile.new()
	file.load(FILE) # with no file yet, everything stays at full volume
	for bus: String in volumes:
		set_volume(bus, clampf(file.get_value("volume", bus, 1.0), 0.0, 1.0))


static func set_volume(bus: String, value: float) -> void:
	volumes[bus] = value
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, value <= 0.0)
	# Squared, because ears hear half the power as nearly as loud.
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value * value, 0.0001)))


static func save() -> void:
	var file := ConfigFile.new()
	for bus: String in volumes:
		file.set_value("volume", bus, volumes[bus])
	file.save(FILE)
