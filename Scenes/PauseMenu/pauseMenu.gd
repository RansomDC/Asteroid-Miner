class_name PauseMenu extends BaseMenu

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
	pass

func _on_main_menu_pressed():
	pass
