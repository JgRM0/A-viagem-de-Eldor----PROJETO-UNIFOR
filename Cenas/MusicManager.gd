extends Node

@export var default_music_path: String = "res://Assets Super Mario Bros/Music/wagon.ogg"

# Referência para o AudioStreamPlayer
var player: AudioStreamPlayer

func _ready():
	# Pega o Player que está como filho do root
	player = $Player
	
	# Toca a música padrão, se houver
	if default_music_path != "":
		play_music(default_music_path)

func play_music(path: String):
	# Evita reiniciar se já estiver tocando a mesma música
	if player.stream and player.stream.resource_path == path and player.playing:
		return

	var new_stream = load(path)
	if new_stream:
		player.stream = new_stream
		player.play()
