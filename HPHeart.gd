extends Sprite
class_name HPHeart

export var full = true;
var parent = null;
var bubble_color : Color = Color("F5FBFF");
var bubble_color_2 : Color = Color("F8E5D7");
var dust_color : Color = Color("FE5A8F");
var dust_color_2 : Color = Color("FD0E45");
var bubble_timer : float = 0.0;
var bubble_timer_max : float = 3.0;
onready var heartarea : Area2D = $HeartArea;
onready var gamelogic = get_tree().get_root().find_node("GameLogic", true, false);

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.
	bubble_timer = gamelogic.rng.randf_range(0.0, bubble_timer_max);


func fill(new_state: bool, chrono: int):
	if (new_state and !full):
		texture = preload("res://assets/heart_full.png");
		if (chrono == 0):
			#sparkles
			var rng = gamelogic.rng;
			var sparklespawner = Node2D.new();
			sparklespawner.script = preload("res://SparkleSpawner.gd");
			self.add_child(sparklespawner);
			sparklespawner.color = bubble_color;
			sparklespawner.scale_mult = 0.4;
			sparklespawner.pos_mod = Vector2(8, 8);
			sparklespawner.sparkle_timer_max = 0.2;
			sparklespawner.sparkle_timer = rng.randf_range(0.0, sparklespawner.sparkle_timer_max);
			sparklespawner.end = 0.9;
			#flash
			self.modulate = Color(2, 2, 2, 1);
	elif (!new_state and full):
		texture = preload("res://assets/heart_empty.png");
		# finish sparkles/flash
		self.modulate = Color(1, 1, 1, 1);
		for child in get_children():
			if child is SparkleSpawner:
				child.queue_free();
		if (chrono == 0):
			#spray dust
			var rng = gamelogic.rng;
			if (!gamelogic.currently_fast_replay()):
				for i in range(60):
					var sprite = Sprite.new();
					sprite.set_script(preload("res://FadingSprite.gd"));
					sprite.texture = preload("res://assets/pixel.png")
					var colors = [bubble_color_2, dust_color, dust_color, dust_color_2, dust_color_2];
					sprite.modulate = colors[rng.randi_range(0, colors.size()-1)];
					sprite.position = Vector2(rng.randf_range(4, 12), rng.randf_range(4, 12)); #todo: circle?
					sprite.centered = true;
					sprite.fadeout_timer_max = 1.0;
					sprite.fadeout_timer = rng.randf_range(0, sprite.fadeout_timer_max);
					sprite.velocity = Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, -16));
					sprite.velocity.x += sprite.position.x - 8;
					sprite.sine_mult = rng.randf_range(0.0, 6.0);
					sprite.sine_timer = rng.randf_range(0.5, 1.0);
					sprite.sine_offset = rng.randf_range(0.0, sprite.sine_timer);
					self.add_child(sprite);
				#try the new heart anim on top
				var sprite = Sprite.new();
				sprite.set_script(preload("res://OneTimeSprite.gd"));
				sprite.texture = preload("res://assets/heart_spritesheet.png");
				sprite.vframes = 1;
				sprite.hframes = 8;
				sprite.frame = 0;
				sprite.centered = self.centered;
				sprite.frame_max = sprite.frame + 8;
				sprite.frame_timer_max = 0.020;
				self.add_child(sprite);
	full = new_state;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if (modulate.r > 1.0):
		modulate.r -= delta*4;
		if (modulate.r < 1.0):
			modulate.r = 1.0;
		modulate.b = modulate.r;
		modulate.g = modulate.r;
	
	var rng = gamelogic.rng;
	for child in get_children():
		if child is Fizz:
			child.visible = full and $HeartArea.overlaps_area(child);
#			if child.fadeout_timer > 0.5 and !$HeartArea.overlaps_area(child):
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
