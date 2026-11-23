extends Sprite
class_name HPHeart

export var full = true;
var parent = null;
var bubble_color : Color = Color("F5FBFF");
var bubble_color_2 : Color = Color("F8E5D7");
var bubble_timer : float = 0.0;
var bubble_timer_max : float = 3.0;
onready var heartarea : Area2D = $HeartArea;
onready var gamelogic = get_tree().get_root().find_node("GameLogic", true, false);

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
	bubble_timer = gamelogic.rng.randf_range(0.0, bubble_timer_max);
#	heartarea.connect("area_exited", self, "_area_exited");
#
#func _area_exited(area: Area2D) -> void:
#	area.queue_free();
#	pass

func fill(new_state: bool):
	if (new_state and !full):
		texture = preload("res://assets/heart_full.png");
	elif (!new_state and full):
		texture = preload("res://assets/heart_empty.png");
	full = new_state;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var rng = gamelogic.rng;
	for child in get_children():
		if child is Fizz:
			child.visible = full and $HeartArea.overlaps_area(child);
#			if !$HeartArea.overlaps_area(child):
#				child.queue_free();
			if (child.fadeout_timer > 3.0):
				child.queue_free();
	bubble_timer += delta;
	if (bubble_timer > bubble_timer_max):
		bubble_timer -= bubble_timer_max;
		bubble_timer += rng.randf_range(0.0, bubble_timer_max*0.9);
		if (full):
			var bubble = preload("res://Fizz.tscn").instance();
			bubble.visible = false;
			if (rng.randf_range(0.0, 1.0) < 0.5):
				bubble.modulate = bubble_color_2;
			else:
				bubble.modulate = bubble_color;
			bubble.position = Vector2(rng.randf_range(0, 16), rng.randf_range(10, 16));
			bubble.velocity = Vector2(rng.randf_range(-1, 1), rng.randf_range(-6, -8));
			bubble.sine_mult = rng.randf_range(0.0, 6.0);
			bubble.sine_timer = rng.randf_range(0.5, 1.0);
			bubble.sine_offset = rng.randf_range(0.0, bubble.sine_timer);
			self.add_child(bubble);
