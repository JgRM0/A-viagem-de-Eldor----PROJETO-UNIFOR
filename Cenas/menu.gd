extends Control

func _on_play_pressed():
	get_tree().change_scene_to_file("res://Cenas/main.tscn")
	
	
func _ready():
	MusicManager.play_music("res://Assets Super Mario Bros/Music/wagon.ogg")
	
func _on_quit_pressed():
	get_tree().quit()
