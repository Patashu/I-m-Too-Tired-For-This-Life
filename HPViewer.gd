extends Node2D
class_name HPViewer

onready var gamelogic = get_tree().get_root().find_node("GameLogic", true, false);
var hp = 3;
var hp_max = 3;
var yy = -16;
var xx = 16;
var x_max = 10;
onready var hpslots = self.get_node("HPSlots");

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func reset() -> void:
	if (gamelogic.is_custom):
		position = gamelogic.terrainmap.position+Vector2(0, -16);
	else:
		position = gamelogic.terrainmap.position+Vector2(16, 4);
		if (gamelogic.in_insight_levels == 1):
			position -= Vector2(6, 3);
	# just so it doesn't start off-screen or colliding with the level name
	if (position.y < 12):
		position.y = 12;
	if (position.x < 0):
		position.x = 0;
	scale = gamelogic.terrainmap.scale;
	hp = gamelogic.player.hp;
	hp_max = gamelogic.player.hp_max;
	for slot in hpslots.get_children():
		slot.queue_free();
		hpslots.remove_child(slot);
	for i in range(hp_max):
		var slot = preload("res://HPHeart.tscn").instance();
		slot.parent = self;
		hpslots.add_child(slot);
		slot.position.x += xx*(i%x_max);
		slot.position.y += yy*floor(i/x_max);

func update_hp(new_hp: int, new_hp_max: int, chrono: int) -> void:
	while (hp_max < new_hp_max):
		gain_max_hp();
	while (hp_max > new_hp_max):
		lose_max_hp();
	change_hp(new_hp, chrono);

func change_hp(new_hp: int, chrono: int) -> void:
	var old_hp = hp;
	hp = new_hp;
	var hps = hpslots.get_children();
	for i in range(hp_max):
		var slot = hps[i];
		slot.fill(i < hp, chrono);

func gain_max_hp() -> void:
	hp_max += 1;
	var i = hp_max -1;
	var slot = preload("res://HPHeart.tscn").instance();
	slot.parent = self;
	hpslots.add_child(slot);
	slot.position.x += xx*(i%x_max);
	slot.position.y += yy*floor(i/x_max);
	
func lose_max_hp() -> void:
	hp_max -= 1;
	var last_slot = hpslots.get_children().pop_back();
	last_slot.queue_free();
	hpslots.remove_child(last_slot);
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		
