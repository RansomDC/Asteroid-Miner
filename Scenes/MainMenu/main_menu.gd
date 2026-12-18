class_name MainMenu extends BaseLevel

signal start_game()

@onready var high_score_list : RichTextLabel = $Control/HighScores

var highScores : Array[String] = [
	"1000000",
	"5000000",
	"50"
]

func _ready():
	_show_high_scores()

func _on_start_button_button_up():
	start_game.emit()

func _on_quit_button_button_up():
	get_tree().quit()

func _show_high_scores():
	high_score_list.clear()
	
	for score in Global.save_data.high_scores:
		high_score_list.append_text(score.player + ": " + str(score.points) + "\n")
