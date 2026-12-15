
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


func try_add_high_score(new_high_score: Score) -> void:
	var insert_index := high_scores.size()

	for i in range(high_scores.size()):
		if new_high_score.points > high_scores[i].points:
			insert_index = i
			break

	high_scores.insert(insert_index, new_high_score)
	save()
