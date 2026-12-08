class_name SaveData extends Resource

@export var high_scores : Array[Score] = []

const SAVE_PATH : String = "user://save_data.tres"

func save() -> void:
	ResourceSaver.save(self, SAVE_PATH)

static func load_or_create() -> SaveData:
	var res : SaveData
	if FileAccess.file_exists(SAVE_PATH):
		res = load(SAVE_PATH) as SaveData
	else:
		res = SaveData.new()
	return res


func try_add_high_score(newHighScore : Score):
	for i in range(high_scores.size()):
		var score = high_scores[i]
		if score < newHighScore:
			high_scores.insert(i, newHighScore)
			return
		
	high_scores.sort()
	
