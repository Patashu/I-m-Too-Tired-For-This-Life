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
var slow_mo = 1.8;
var bump_slowdown = 1.0;
var frame_timer : float = 0.0;
var frame_timer_max : float = 0.033*slow_mo;
var moving : Vector2 = Vector2.ZERO;
var exerting : bool = false;
var movement_parity : bool = false;
var walk_cycle_length : int = -1;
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
}

func update_graphics() -> void:
	var tex = get_next_texture();
	set_next_texture(tex, facing_dir);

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
				hframes = 1;
				vframes = 4;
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
	
	return null;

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
			hframes = 1;
			vframes = 4;
			match (facing_dir_at_the_time):
				Vector2.DOWN:
					frame = 2;
				Vector2.UP:
					frame = 3;
				Vector2.LEFT:
					frame = 1;
				Vector2.RIGHT:
					frame = 0;
			# Voyel (FWC) logic
#			hframes = 11;
#			vframes = 6;
#			var old_walk_cycle_length = float(walk_cycle_length);
#			match (facing_dir_at_the_time):
#				Vector2.DOWN:
#					frame = 0;
#					flip_h = false;
#					walk_cycle_length = 10;
#				Vector2.UP:
#					frame = hframes*2;
#					flip_h = false;
#					walk_cycle_length = 10;
#				Vector2.LEFT:
#					frame = hframes*4;
#					flip_h = true;
#					walk_cycle_length = 6;
#				Vector2.RIGHT:
#					frame = hframes*4;
#					flip_h = false;
#					walk_cycle_length = 6;
#			base_frame = frame;
#			# be at the same point in the new walk cycle
#			animation_frame = int(animation_frame*walk_cycle_length/old_walk_cycle_length);
#			if (animation_frame > walk_cycle_length):
#					animation_frame = 0;
		_:
			if (hframes != 1 or vframes != 1): #just transmuted from being a player
				hframes = 1;
				vframes = 1;
				frame = 0;
				animation_frame = 0;
				flip_h = false;
			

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
#	if actorname == Name.Player and hframes > 1:
#		if moving != Vector2.ZERO:
#			frame_timer += delta;
#			# walk cycle
#			# was: frame_timer_max*bump_slowdown
#			# new one is so we do exactly half a walk cycle per step
#			if (frame_timer > animation_timer_max/(walk_cycle_length/2)*0.9):
#				frame_timer -= animation_timer_max/(walk_cycle_length/2)*0.9;
#				animation_frame += 1;
#				if (animation_frame >= walk_cycle_length):
#					animation_frame = 0;
#			var adjusted_frame = animation_frame;
#			# push cycle
#			if (exerting):
#				adjusted_frame += hframes;
#			frame = base_frame + adjusted_frame + 1;
#		else:
#			animation_frame = 0;
#			frame = base_frame;
			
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
						animation_frame = walk_cycle_length/2;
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
							animation_frame = walk_cycle_length / 2;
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
			3: #sfx
				gamelogic.play_sound(current_animation[1]);
			4: #afterimage_at
				gamelogic.afterimage_terrain(current_animation[1], current_animation[2], current_animation[3]);
			5: #fade
					if (fade_tween != null):
						fade_tween.queue_free();
					fade_tween = Tween.new();
					self.add_child(fade_tween);
					fade_tween.interpolate_property(self, "modulate:a", current_animation[1], current_animation[2], current_animation[3]);
					fade_tween.start();
			6: #stall
				animation_timer_max = current_animation[1];
				animation_timer += delta;
				if (animation_timer > animation_timer_max):
					is_done = true;
				else:
					is_done = false;
			7: #intro
				is_done = true;
				visible = true;
				update_graphics();
#				animation_timer_max = current_animation[1];
#				animation_timer += delta;
#				if (animation_timer > animation_timer_max):
#					region_enabled = false;
#					is_done = true;
#					offset = Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
#					update_graphics();
#				else:
#					self.texture = preload("res://assets/player_spritesheet.png");
#					frame = 0;
#					hframes = 1;
#					vframes = 1;
#					region_enabled = true;
#					var xx = 1+int(animation_timer*14)%10;
#					region_rect = Rect2(16*xx, 16*2, 16, 16*(animation_timer/animation_timer_max));
#					offset = Vector2(8, 8+8*(1-(animation_timer/animation_timer_max)))
#					is_done = false;
			8: #outro
				is_done = true;
				visible = false;
#				animation_timer_max = current_animation[1];
#				animation_timer += delta;
#				if (animation_timer > animation_timer_max):
#					region_enabled = false;
#					is_done = true;
#					offset = Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
#					update_graphics();
#					visible = false;
#					self.modulate = Color(1, 1, 1, 0);
#				else:
#					self.texture = preload("res://assets/player_spritesheet.png");
#					frame = 0;
#					hframes = 1;
#					vframes = 1;
#					region_enabled = true;
#					var xx = 1+int(animation_timer*10)%10;
#					region_rect = Rect2(16*xx, 16*0, 16, 16*(1-(animation_timer/animation_timer_max)));
#					offset = Vector2(8, 8+8*((animation_timer/animation_timer_max)))
#					is_done = false;
			9: #change_hp
				is_done = true; #TODO
			10: #death
				is_done = true; #TODO
			11: #rebirth
				is_done = true; #TODO
			12: #fall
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
					sprite.hframes = 8;
					sprite.vframes = 1;
					sprite.frame = gamelogic.rng.randi_range(0, sprite.hframes - 1);
					sprite.fadeout_timer_max = 0.4;
					sprite.velocity = Vector2(gamelogic.rng.randf_range(16, 32), 0).rotated(gamelogic.rng.randf_range(0, PI*2));
					sprite.position = position + Vector2(gamelogic.cell_size/2, gamelogic.cell_size/2);
					sprite.centered = true;
					sprite.modulate = Color("F8E5D7");
					gamelogic.overactorsparticles.add_child(sprite);
		if (is_done):
			animations.pop_front();
			animation_timer = 0;
		
