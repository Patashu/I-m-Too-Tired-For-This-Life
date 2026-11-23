extends Area2D
class_name Fizz

var fadeout_timer = 0;
var fadeout_timer_max = 1;
var velocity = Vector2.ZERO;
var pre_sine_position = Vector2.ZERO;

# sine jiggle
var sine_timer = 0.0;
var sine_mult = 0.0;
var sine_offset = 0.0;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pre_sine_position = position;

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (velocity != Vector2.ZERO):
		pre_sine_position += velocity * delta;
	position = pre_sine_position;
	if (sine_mult != 0.0):
		sine_timer += delta;
		position.x += sin(sine_timer*sine_mult)*sine_offset;
	fadeout_timer += delta;
#	if (fadeout_timer > fadeout_timer_max):
#		queue_free();
#	else:
#		self.modulate.a = 1-fadeout_timer/fadeout_timer_max;
