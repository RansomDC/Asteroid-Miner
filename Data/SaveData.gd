
class_name SaveData extends Resource

@export var high_scores: Array[Score] = []

const SAVE_PATH: String = "user://save_data.tres"

func save() -> void:
	var error = ResourceSaver.save(self, SAVE_PATH)
	if error != OK:
		push_error("Failed to save data: " + error_string(error))


static func load_or_create() -> SaveData:
	if FileAccess.file_exists(SAVE_PATH):
		var res = load(SAVE_PATH) as SaveData
		if res != null:
			return res

	return SaveData.new()


func try_add_high_score(newHighScore: Score) -> bool:
	# Find the first score that the new score beats.
	for i in range(high_scores.size()):
		if int(newHighScore.points) > int(high_scores[i].points):
			high_scores.insert(i, newHighScore)

			# Keep only the top 10.
			if high_scores.size() > 10:
				high_scores.resize(10)

			save()
			return true

	# If there are fewer than 10 scores, add the new one.
	if high_scores.size() < 10:
		high_scores.append(newHighScore)
		save()
		return true

	# The new score didn't make the top 10.
	return false
