
class_name GameOverLevel extends BaseLevel

signal request_main_menu()
signal set_game_score()

@onready var highScore = $Control/AddHighScore
@onready var textInput = $Control/AddHighScore/LineEdit

const MAX_HIGH_SCORES := 10

var highScoreScreen := false
var endScore: int = 100


func _ready() -> void:
	highScore.hide()
	set_game_score.emit()
	endScore = get_parent().get_parent().get_parent().overallScore

	var scores = Global.save_data.high_scores

	# A new score qualifies if there is room or it beats
	# the lowest score currently on the list.
	if scores.size() < MAX_HIGH_SCORES:
		highScoreScreen = true
	elif endScore > scores[-1].points:
		highScoreScreen = true

	if highScoreScreen:
		highScore.show()


func _on_button_pressed() -> void:
	if highScoreScreen:
		var newScore := Score.new()
		newScore.player = textInput.text
		newScore.points = endScore

		Global.save_data.try_add_high_score(newScore)

	request_main_menu.emit()
