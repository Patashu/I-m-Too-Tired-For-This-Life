extends ActorBase
class_name Actor

var gamelogic = null
var actorname : int = -1
var stored_position : Vector2 = Vector2.ZERO
var pos : Vector2 = Vector2.ZERO
var layer : int = 0
var broken : bool = false
var strength : int = 0
var heaviness : int = 0
var durability : int = 0
var is_character : bool = false
var hp: int = 0
var hp_max: int = 0;
var pain: int = 1;
# animation hack for pain
var old_pain : int = 1;
var new_pain : int = 1;
#modifiers
var modifiers_list : Array = [];
# sparkles
var sparkle_timer : float = 0.0;
var sparkle_timer_max : float = 1.2;
# ripple
var ripple = null;
var ripple_timer : float = 0.0;
var ripple_timer_max : float = 2.0;
# animation system logic
var animation_timer : float = 0.0;
var animation_timer_max : float = 0.05;
var base_frame = 0;
var animation_frame = 0;
var animations : Array = [];
var facing_dir : Vector2 = Vector2.DOWN;
# animated sprites logic
var slow_mo = 2.0;
var bump_slowdown = 1.0;
var frame_timer : float = 0.0;
var frame_timer_max : float = 0.033*slow_mo;
var moving : Vector2 = Vector2.ZERO;
var exerting : bool = false;
var movement_parity : bool = false;
var walk_cycle_length : int = 3;
var player_hframes : int = 6;
var player_vframes : int = 5;
# transient multi-push/multi-fall state:
# basically, things that move become non-colliding until the end of the multi-push/fall tick they're
# a part of, so other things that shared their tile can move with them
var just_moved : bool = false;
var fade_tween = null;

# faster than string comparisons
enum Name {
	Player,
	Goal,
	StoneBlock,
	Corpse,
	Heart,
	HollowHeart,
	Potion,
}

func update_graphics() -> void:
	var tex = get_next_texture();
	set_next_texture(tex, facing_dir);
	update_pain();

func get_next_texture() -> Texture:
	if (fade_tween != null):
		fade_tween.queue_free();
		fade_tween = null;

	# airborne, broken
	match actorname:
		Name.Player:
			if broken:
				return null;
			else:
				hframes = player_hframes;
				vframes = player_vframes;
				return preload("res://assets/player_spritesheet_malas.png");
		
		Name.StoneBlock:
			if broken:
				return null;
			else:
				return preload("res://assets/stone_block.png");
				
		Name.Corpse:
			if broken:
				return null;
			else:
				return preload("res://assets/ko.png");
				
		Name.Heart:
			if broken:
				return null;
			else:
				return preload("res://assets/heart_full.png");
				
		Name.HollowHeart:
			if broken:
				return null;
			else:
				return preload("res://assets/heart_empty.png");
				
		Name.Potion:
			if broken:
				return null;
			else:
				return preload("res://assets/potion.png");
	
	return null;

func is_heart() -> bool:
	return actorname == Name.Heart or actorname == Name.HollowHeart or actorname == Name.Potion;

func set_next_texture(tex: Texture, facing_dir_at_the_time: Vector2) -> void:		
	if tex == null:
		visible = false;
	elif self.texture == null:
		visible = true;
		
	self.texture = tex;
	self.modulate.a = 1.0;
	
	frame_timer = 0;
	#frame = 0;
	match texture:
		preload("res://assets/player_spritesheet_malas.png"):
			# Malas (ITTFTL) logic
			hframes = player_hframes;
			vframes = player_vframes;
			match (facing_dir_at_the_time):
				Vector2.DOWN:
					frame = hframes*2;
				Vector2.UP:
					frame = hframes*3;
				Vector2.LEFT:
					frame = hframes*1;
				Vector2.RIGHT:
					frame = hframes*0;
			base_frame = frame;
		_:
			if (hframes != 1 or vframes != 1): #just transmuted from being a player
				hframes = 1;
				vframes = 1;
				frame = 0;
				base_frame = 0;
				animation_frame = 0;
				flip_h = false;
			
func update_pain() -> void:
	if (new_pain != old_pain):
		old_pain = new_pain;
	# delete all existing pain/heal sprites
	for child in get_children():
		if child is Sprite:
			if child.texture == preload("res://assets/heal_mod.png") or child.texture == preload("res://assets/pain_mod.png"):
				self.remove_child(child);
				child.queue_free();
	# create and place new ones
	var pain_symbols = pain - 1;
	var tex = preload("res://assets/pain_mod.png");
	if (pain_symbols < 0):
		tex = preload("res://assets/heal_mod.png");
		pain_symbols *= -1;
	for i in range(pain_symbols):
		var sprite = Sprite.new();
		self.add_child(sprite);
		sprite.texture = tex;
		sprite.centered = false;
		sprite.position = i*Vector2(4, 4)-Vector2(2, 2)*(pain_symbols-1);

func pushable(by_actor: Actor) -> bool:
	if (just_moved):
		return false;
	return !broken;
		
func phases_into_terrain() -> bool:
	return false;
	
func phases_into_actors() -> bool:
	return false;

func afterimage() -> void:
	gamelogic.afterimage(self);

func _process(delta: float) -> void:
	
	# sparkles
#	if (actorname == Name.WonderBlock or actorname == Name.WhiteBlock):
#		sparkle_timer += delta;
#		if (sparkle_timer >= sparkle_timer_max):
#			sparkle_timer -= sparkle_timer_max*gamelogic.rng.randf_range(0.9, 1.1);
#			# one sparkle
#			var sprite = Sprite.new();
#			sprite.set_script(preload("res://FadingSprite.gd"));
#			sprite.texture = preload("res://assets/Sparkle.png")
#			sprite.position = self.offset + Vector2(gamelogic.rng.randf_range(-6, 6), gamelogic.rng.randf_range(-6, 6));
#			sprite.frame = 0;
#			sprite.centered = true;
#			sprite.scale = Vector2(0.25, 0.25);
#			sprite.modulate = Color("F8E5D7");
#			if (actorname == Name.WhiteBlock or gamelogic.rng.randi_range(0, 1) == 1 ):
#				sprite.modulate = Color("F8E5D7");
#			self.add_child(sprite)
#
#	#splice flower ripple
#	if (ripple != null):
#		ripple_timer += delta;
#		if (ripple_timer > ripple_timer_max):
#			ripple.queue_free();
#			ripple = null;
#		else:
#			ripple.get_material().set_shader_param("height", ((ripple_timer_max-ripple_timer)/ripple_timer_max)*0.003);
#
	
	#animated sprites
	if actorname == Name.Player and hframes > 1:
		if moving != Vector2.ZERO:
			frame_timer += delta;
			# walk cycle
			# I think Malas wants to do his full animation per step because it's only 4 frames
			# (really it's only 3, I don't think we arrive at rest until the end?)
			# (*1.1 is so we don't have an extra kick at the end, I think)
			# (no wait that was a bug with how movement parity worked, let me retest...)
			var animation_frame_to_adjusted_frame = [1, 0, 2, 0];
			if (frame_timer > animation_timer_max/(walk_cycle_length)*1.0):
				frame_timer -= animation_timer_max/(walk_cycle_length)*1.0;
				animation_frame += 1;
				if (animation_frame >= animation_frame_to_adjusted_frame.size()):
					animation_frame = 0;
			var adjusted_frame = animation_frame_to_adjusted_frame[animation_frame];
			# push cycle
			if (exerting):
				adjusted_frame += hframes/2;
			frame = base_frame + adjusted_frame;
		else:
			animation_frame = 0;
			frame = base_frame;
			
#	elif actorname == Name.WonderBlock or actorname == Name.WhiteBlock:
#		if moving != Vector2.ZERO:
#			frame_timer += delta;
#			if (frame_timer > frame_timer_max):
#				frame_timer -= frame_timer_max;
#				# spawn an ice puff
#				var sprite = Sprite.new();
#				sprite.set_script(preload("res://FadingSprite.gd"));
#				sprite.texture = preload("res://assets/Sparkle.png");
#				sprite.fadeout_timer_max = 0.8;
#				sprite.velocity = (-moving*gamelogic.rng.randf_range(8, 16)).rotated(gamelogic.rng.randf_range(-0.5, 0.5));
#				sprite.position = position + Vector2(gamelogic.rng.randf_range(gamelogic.cell_size*1/4, gamelogic.cell_size*3/4), gamelogic.rng.randf_range(gamelogic.cell_size*1/4, gamelogic.cell_size*3/4));
#				sprite.centered = true;
#				sprite.scale = Vector2(0.25, 0.25);
#				sprite.modulate = Color("F8E5D7);
#				if (actorname == Name.WhiteBlock or gamelogic.rng.randi_range(0, 1) == 1):
#					sprite.modulate = Color("F8E5D7");
#				gamelogic.overactorsparticles.add_child(sprite);
	if actorname == Name.StoneBlock:
		if moving != Vector2.ZERO:
			frame_timer += delta;
			if (frame_timer > frame_timer_max):
				frame_timer -= frame_timer_max;
				# spawn a dust cloud
				var sprite = Sprite.new();
				sprite.set_script(preload("res://FadingSprite.gd"));
				sprite.texture = preload("res://assets/dust.png")
				sprite.fadeout_timer_max = 0.8;
				sprite.velocity = (-moving*gamelogic.rng.randf_range(8, 16)).rotated(gamelogic.rng.randf_range(-0.5, 0.5));
				sprite.position = position + Vector2(gamelogic.rng.randf_range(gamelogic.cell_size*1/4, gamelogic.cell_size*3/4), gamelogic.rng.randf_range(gamelogic.cell_size*1/4, gamelogic.cell_size*3/4));
				sprite.hframes = 7;
				sprite.frame = gamelogic.rng.randi_range(0, 6);
				sprite.centered = true;
				sprite.scale = Vector2(1.0, 1.0);
				sprite.modulate = Color("F8E5D7");
				gamelogic.underterrainfolder.add_child(sprite);
		
	
	# animation system stuff
	for i in range(99):
		var do_another_now = do_one_animation(delta);
		if (!do_another_now):
			break;
	
func do_one_animation(delta: float) -> bool:
	var do_another_now = false;
	moving = Vector2.ZERO;
	if (animations.size() > 0):
		var current_animation = animations[0];
		var is_done = true;
		match current_animation[0]:
			0: #move
				moving = current_animation[1];
				var wonder = current_animation[3];
				var was_push = current_animation[4];
				if (was_push):
					exerting = true;
				# afterimage if it was a retro move
				if (animation_timer == 0):
					frame_timer = 0;
					if (movement_parity):
						movement_parity = false;
					else:
						movement_parity = true;
					if current_animation[2]:
						afterimage();
				animation_timer_max = 0.09*slow_mo;
				position -= current_animation[1]*(animation_timer/animation_timer_max)*gamelogic.cell_size;
				animation_timer += delta;
				if (wonder):
					animation_timer = 99;
				if (animation_timer > animation_timer_max):
					position += current_animation[1]*1*gamelogic.cell_size;
					# no rounding errors here! get rounded sucker!
					position.x = round(position.x); position.y = round(position.y);
					exerting = false;
				else:
					is_done = false;
					position += current_animation[1]*(animation_timer/animation_timer_max)*gamelogic.cell_size;
			1: #bump
				if (animation_timer == 0):
					# let's try some exertion bumps again?
					if (self.actorname == Name.Player):
						exerting = true;
						# was 2.0
						bump_slowdown = 2.0;
						if (movement_parity):
							movement_parity = false;
						else:
							movement_parity = true;
						#ok this is not ok because it'll run mid animations, see I'm eventually broken and kill me.
						#was this an unwin-exclusive hack?
						#ah I need it to change directions when bumping.
						#WELL, nothing ever changes textures in FWC so I can just pass in the current texture and that seems safer anyhow.
						#(I feel like something else would have worked better but...)
						set_next_texture(self.texture, current_animation[1]);
					frame_timer = 0;
				moving = facing_dir;
				# was 0.095
				animation_timer_max = 0.050*2*slow_mo;
				var bump_amount = (animation_timer/animation_timer_max);
				if (bump_amount > 0.5):
					bump_amount = 1-bump_amount;
				bump_amount *= 0.2;
				position -= current_animation[1]*bump_amount*gamelogic.cell_size;
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					position.x = round(position.x); position.y = round(position.y);
					exerting = false;
					bump_slowdown = 1.0;
				else:
					is_done = false;
					bump_amount = (animation_timer/animation_timer_max);
					if (bump_amount > 0.5):
						bump_amount = 1-bump_amount;
					bump_amount *= 0.2;
					position += current_animation[1]*bump_amount*gamelogic.cell_size;
			2: #set_next_texture
				set_next_texture(current_animation[1], current_animation[2]);
				do_another_now = true;
			3: #sfx
				gamelogic.play_sound(current_animation[1]);
				do_another_now = true;
			4: #afterimage_at
				gamelogic.afterimage_terrain(current_animation[1], current_animation[2], current_animation[3]);
				do_another_now = true;
			5: #fade
				if (fade_tween != null):
					fade_tween.queue_free();
				fade_tween = Tween.new();
				self.add_child(fade_tween);
				fade_tween.interpolate_property(self, "modulate:a", current_animation[1], current_animation[2], current_animation[3]);
				fade_tween.start();
				do_another_now = true;
			6: #stall
				animation_timer_max = current_animation[1];
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					is_done = true;
				else:
					is_done = false;
			7: #intro
				var sound = current_animation[1];
				var cut = current_animation[2];
				if (!gamelogic.currently_fast_replay()):
					if (animation_timer == 0):
						if (cut):
							gamelogic.cut_sound();
						if (sound):
							gamelogic.play_sound("respawn");
					if (cut and animation_timer == 99):
						gamelogic.cut_sound();
				gamelogic.Shade.on = false;
				is_done = true;
				visible = true;
				do_another_now = true;
				update_graphics();
				gamelogic.undo_effect_color = gamelogic.meta_color;
				afterimage();
				gamelogic.hpviewer.update_hp(hp, hp_max, 0);
				for i in range(10):
					var sprite = Sprite.new();
					sprite.set_script(preload("res://PingPongSprite.gd"));
					sprite.texture = preload("res://assets/magic_mote.png")
					sprite.hframes = 3;
					sprite.vframes = 1;
					sprite.frame = gamelogic.rng.randi_range(0, sprite.hframes - 1);
					if (gamelogic.rng.randf_range(0.0, 1.0) > 0.5):
						sprite.has_ping_ponged = true;
					sprite.fadeout_timer_max = 1.0;
					sprite.velocity = Vector2(gamelogic.rng.randf_range(16, 32), 0).rotated(gamelogic.rng.randf_range(0, PI*2));
					sprite.position = position + Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
					sprite.centered = true;
					sprite.modulate = Color("F8E5D7");
					gamelogic.overactorsparticles.add_child(sprite);
			8: #outro
				animation_timer_max = current_animation[1];
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					region_enabled = false;
					is_done = true;
					offset = Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
					update_graphics();
					visible = false;
					self.modulate = Color(1, 1, 1, 0);
				else:
					self.texture = preload("res://assets/player_spritesheet_malas.png");
					frame = 0;
					hframes = 1;
					vframes = 1;
					region_enabled = true;
					var animation_frame_to_adjusted_frame = [1, 0, 2, 0];
					var s = animation_frame_to_adjusted_frame.size();
					var xx = int(animation_timer*s)%s;
					xx = animation_frame_to_adjusted_frame[xx];
					# xx and 2 are the co-ordinates in the spritesheet for going right for Malas.
					# -2 for the rim of the downstairs, since that's what we want him to disappear into.
					# (this technically has a bug where Malas will clip under the stairs briefly...)
					# (But it went away when I went diagonal. Problem solved???)
					region_rect = Rect2(16*xx, 16*0, 16*(1-(animation_timer/animation_timer_max))-2, 16*(1-(animation_timer/animation_timer_max))-2);
					offset = Vector2(8+8*((animation_timer/animation_timer_max)), 8+8*((animation_timer/animation_timer_max)))
					is_done = false;
			9: #update_hp
				var new_hp = current_animation[1];
				var new_hp_max = current_animation[2];
				gamelogic.hpviewer.update_hp(new_hp, new_hp_max, 0);
				is_done = true;
				do_another_now = true;
			10: #spin
				if (animation_timer == 0 and !gamelogic.currently_fast_replay()):
					gamelogic.play_sound("spin");
				gamelogic.Shade.on = true;
				animation_timer_max = current_animation[1];
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					is_done = true;
				else:
					is_done = false;
				var animation_frame_to_adjusted_frame = [0, 2, 1, 3];
				var s = animation_frame_to_adjusted_frame.size();
				var repeats = 3.0;
				var xx = int((animation_timer/(animation_timer_max/repeats))*s)%s;
				xx = animation_frame_to_adjusted_frame[xx];
				frame = hframes*xx;
			11: #ko
				animation_timer_max = current_animation[1];
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					if (!gamelogic.currently_fast_replay()):
						gamelogic.cut_sound();
						gamelogic.play_sound("ko");
					is_done = true;
					gamelogic.has_seen_ko = true;
					for i in range(10):
						var sprite = Sprite.new();
						sprite.set_script(preload("res://FadingSprite.gd"));
						sprite.texture = preload("res://assets/dust.png")
						sprite.hframes = 7;
						sprite.vframes = 1;
						sprite.frame = gamelogic.rng.randi_range(0, sprite.hframes - 1);
						sprite.fadeout_timer_max = 1.0;
						sprite.velocity = Vector2(gamelogic.rng.randf_range(16, 32), 0).rotated(gamelogic.rng.randf_range(0, PI*2));
						sprite.position = position + Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
						sprite.centered = true;
						sprite.modulate = Color("F8E5D7");
						gamelogic.underterrainfolder.add_child(sprite);
				else:
					is_done = false;
				var s = 2;
				var xx = int((animation_timer/(animation_timer_max))*s);
				xx = clamp(xx, 0, s-1);
				xx = xx+hframes*4; #5th row
				frame = xx;
			12: #fall
				do_another_now = true;
				gamelogic.play_sound("crashland");
				var hole = null;
				if (gamelogic.hole_sprites.has(pos)):
					hole = gamelogic.hole_sprites[pos];
				if (hole != null):
					hole.queue_free();
					gamelogic.hole_sprites.erase(pos);
				for i in range(10):
					var sprite = Sprite.new();
					sprite.set_script(preload("res://FadingSprite.gd"));
					sprite.texture = preload("res://assets/dust.png")
					sprite.hframes = 7;
					sprite.vframes = 1;
					sprite.frame = gamelogic.rng.randi_range(0, sprite.hframes - 1);
					sprite.fadeout_timer_max = 0.4;
					sprite.velocity = Vector2(gamelogic.rng.randf_range(16, 32), 0).rotated(gamelogic.rng.randf_range(0, PI*2));
					sprite.position = position + Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
					sprite.centered = true;
					sprite.modulate = Color("F8E5D7");
					gamelogic.overactorsparticles.add_child(sprite);
			13: #update_pain
				new_pain = current_animation[1];
				update_pain();
				is_done = true;
				do_another_now = true;
			14: #eat_heart
				var sfx = current_animation[1];
				gamelogic.play_sound(sfx);
				var eater = self;
				gamelogic.undo_effect_strength = 0.4;
				gamelogic.undo_effect_per_second = gamelogic.undo_effect_strength*(1);
				gamelogic.undo_effect_color = gamelogic.red_color;
				var sparklespawner = Node2D.new();
				sparklespawner.script = preload("res://SparkleSpawner.gd");
				sparklespawner.color = gamelogic.red_color;
				eater.add_child(sparklespawner);
				is_done = true;
				do_another_now = true;
		if (is_done):
			animations.pop_front();
			if (!do_another_now):
				animation_timer = 0;
	return do_another_now;
