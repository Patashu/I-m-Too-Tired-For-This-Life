extends Node2D
class_name LevelInfoEdit

onready var gamelogic = get_tree().get_root().find_node("GameLogic", true, false);
onready var holder : Control = get_node("Holder");
onready var pointer : Sprite = get_node("Holder/Pointer");
onready var okbutton : Button = get_node("Holder/OkButton");
onready var levelname : TextEdit = get_node("Holder/LevelName");
onready var levelauthor : TextEdit = get_node("Holder/LevelAuthor");
onready var levelreplay : TextEdit = get_node("Holder/LevelReplay");
onready var starting_hp : AccessibleSpinBox = $Holder/StartingHP;
onready var min_max_hp : AccessibleSpinBox = $Holder/MinMaxHP;
onready var max_max_hp : AccessibleSpinBox = $Holder/MaxMaxHP;
onready var skycolourbutton : ColorPickerButton = get_node("Holder/SkyColourButton");

func _ready() -> void:	
	okbutton.connect("pressed", self, "destroy");
	okbutton.grab_focus();
	
	var parent = get_parent();
	
	levelname.text = parent.level_info.level_name;
	levelauthor.text = parent.level_info.level_author;
	levelreplay.text = parent.level_info.level_replay;
	skycolourbutton.color = parent.level_info.target_sky;
	starting_hp.value = parent.level_info.starting_hp;
	min_max_hp.value = parent.level_info.min_max_hp;
	max_max_hp.value = parent.level_info.max_max_hp;

func destroy() -> void:
	var parent = get_parent();
	
	parent.level_info.level_name = levelname.text;
	parent.level_info.level_author = levelauthor.text;
	parent.level_info.level_replay = levelreplay.text;
	parent.level_info.target_sky = skycolourbutton.color;
	parent.level_info.starting_hp = starting_hp.value;
	parent.level_info.min_max_hp = min_max_hp.value;
	parent.level_info.max_max_hp = max_max_hp.value;
	
	self.queue_free();
	gamelogic.ui_stack.erase(self);

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if (gamelogic.ui_stack.size() > 0 and gamelogic.ui_stack[gamelogic.ui_stack.size() - 1] != self):
		return;
	
	if (Input.is_action_just_released("escape")):
		destroy();
		
	var focus = holder.get_focus_owner();
	if (focus == null):
		okbutton.grab_focus();
		focus = okbutton;
		
	# spinbox correction hack
	var parent = focus.get_parent();
	if parent is SpinBox:
		focus = parent;

	var focus_middle_x = round(focus.rect_position.x + focus.rect_size.x / 2);
	pointer.position.y = round(focus.rect_position.y + focus.rect_size.y / 2);
	if (focus_middle_x > holder.rect_size.x / 2):
		pointer.texture = preload("res://assets/tutorial_arrows/LeftArrow.tres");
		pointer.position.x = round(focus.rect_position.x + focus.rect_size.x + 12);
	else:
		pointer.texture = preload("res://assets/tutorial_arrows/RightArrow.tres");
		pointer.position.x = round(focus.rect_position.x - 12);

func _draw() -> void:
	draw_rect(Rect2(0, 0,
	gamelogic.pixel_width, gamelogic.pixel_height), Color(0, 0, 0, 0.5), true);
