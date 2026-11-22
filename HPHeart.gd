extends Sprite
class_name HPHeart

export var full = true;
var parent = null;

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func fill(new_state: bool):
	if (new_state and !full):
		texture = preload("res://assets/heart_full.png");
	elif (!new_state and full):
		texture = preload("res://assets/heart_empty.png");
	full = new_state;

# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
