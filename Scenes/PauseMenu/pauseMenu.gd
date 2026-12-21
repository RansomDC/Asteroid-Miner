class_name PauseMenu extends BaseMenu

signal request_main_menu()

func _process(_delta):
	testEsc()

func resume():
	get_tree(). paused = false
	$AnimationPlayer.play_backwards("blur")

func pause():
	get_tree().paused = true
	$AnimationPlayer.play("blur")

func testEsc():
	if Input.is_action_just_pressed("esc") and get_tree().paused == false:
		print("pause was pressed 1")
		pause()
	elif Input.is_action_just_pressed("esc") and get_tree().paused == true:
		print("pause was pressed 2")
		resume()


func _on_resume_pressed():
	resume()

func _on_main_menu_pressed():
	request_main_menu.emit()
	resume()

func _on_quit_game_pressed():
	get_tree().quit()
