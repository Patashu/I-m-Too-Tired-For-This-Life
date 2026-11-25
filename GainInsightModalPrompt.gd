extends GenericModalPrompt
class_name GainInsightModalPrompt

export var which_insight : int = 1;

func accept() -> void:
	.accept();
	gamelogic.save_file["gain_insight"] = true;
	gamelogic.gain_insight(which_insight);
