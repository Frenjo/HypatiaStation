/obj/item/gun
	name = "gun"
	desc = "Its a gun. It's pretty terrible, though."
	icon = 'icons/obj/weapons/gun.dmi'
	icon_state = "detective"
	item_state = "gun"
	hostile_use = TRUE

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	matter_amounts = alist(/decl/material/steel = 2000)
	origin_tech = alist(/decl/tech/combat = 1)

	throwforce = 5
	throw_speed = 4
	throw_range = 5
	force = 5
	attack_verb = list("struck", "hit", "bashed")

	var/fire_delay = 0.6 SECONDS
	var/fire_sound = 'sound/weapons/gun/gunshot.ogg'
	var/fire_sound_text = "gunshot"
	var/last_fired = 0
	var/firerate = 0 	// 0 for keep shooting until aim is lowered.
						// 1 for one bullet after target moves and aim is lowered.

	var/silenced = FALSE
	var/recoil = FALSE
	var/ejectshell = TRUE
	var/clumsy_check = TRUE
	var/automatic = FALSE	// Used to determine if you can target multiple people.

	var/list/fire_modes = null			// The ways that we can fire. We start on the first one.
	// These are all set by set_fire_mode().
	var/decl/fire_mode/fire_mode = null
	var/burst = 1						// How many shots are fired at once.
	var/burst_delay = 0					// The time between each shot in a burst.
	var/burst_spread = 0				// How many degrees less accurate each shot in a burst is than the last.
	var/shot_spread = 0					// How many degrees off target every shot can be.

	var/obj/projectile/in_chamber = null
	var/tmp/list/burst_victims = list()		// References to everybody that admins have been told about since we last fired. See should_tell_admins().

	var/tmp/list/mob/living/aim_targets = null	// List of who yer targeting.
	var/tmp/lock_time = -100
	var/tmp/mouthshoot = FALSE				// To stop people from suiciding twice... >.>
	var/tmp/mob/living/last_moved_mob		// Used to fire faster at more than one person.
	var/tmp/told_cant_shoot = FALSE			// So that it doesn't spam them with the fact they cannot hit them.

/obj/item/gun/New()
	. = ..()
	if(length(fire_modes))
		set_fire_mode(fire_modes[1])

/obj/item/gun/proc/set_fire_mode(mode_path)
	fire_mode = GET_DECL_INSTANCE(mode_path)
	burst = fire_mode.burst
	burst_delay = fire_mode.burst_delay
	burst_spread = fire_mode.burst_spread
	shot_spread = fire_mode.shot_spread
	if(isnotnull(fire_mode.fire_delay))
		last_fired += fire_delay - fire_mode.fire_delay // So that switching doesn't let us fire any sooner.
		fire_delay = fire_mode.fire_delay

// Switches to our next fire mode.
/obj/item/gun/proc/next_fire_mode(mob/living/user)
	set_fire_mode(fire_modes[fire_modes.Find(fire_mode.type) % length(fire_modes) + 1])
	show_fire_mode(user)
	update_icon()

// Tells the user what they've just switched to.
/obj/item/gun/proc/show_fire_mode(mob/living/user)
	balloon_alert(user, "set to [fire_mode.name]")

/obj/item/gun/proc/ready_to_fire()
	if(world.time >= last_fired + fire_delay)
		last_fired = world.time + (burst - 1) * burst_delay // The delay starts from the last shot of a burst.
		return TRUE
	else
		return FALSE

/obj/item/gun/proc/load_into_chamber()
	return FALSE

/obj/item/gun/proc/special_check(mob/living/user) // Any special checks, like detective's revolver.
	if(!user.is_advanced_tool_user())
		FEEDBACK_NOT_ENOUGH_DEXTERITY(user)
		return FALSE

	if(MUTATION_HULK in user.mutations)
		to_chat(user, SPAN_WARNING("Your meaty finger is much too large for the trigger guard!"))
		return FALSE

	if(user.has_trait(/decl/trait/chunky_fingers))
		to_chat(user, SPAN_WARNING("Your metal fingers don't fit in the trigger guard!"))
		return FALSE

	if(clumsy_check && user.fumbles())
		handle_post_fire(user, user, point_blank = TRUE)
		to_chat(user, SPAN_DANGER("\The [src] blows up in your face!"))
		user.take_organ_damage(0, 20)
		user.drop_item()
		qdel(src)
		return FALSE

	return TRUE

/obj/item/gun/emp_act(severity)
	for(var/obj/O in contents)
		O.emp_act(severity)

/obj/item/gun/afterattack(atom/A, mob/living/user, adjacent, params)
	if(adjacent)
		return // It's adjacent, is the user, or is on the user's person

	//decide whether to aim or shoot normally
	var/aiming = 0
	if(isnotnull(user?.client) && !(A in aim_targets))
		var/client/C = user.client
		//If help intent is on and we have clicked on an eligible target, switch to aim mode automatically
		if(user.a_intent == INTENT_HELP && isliving(A) && !C.gun_mode)
			C.ToggleGunMode()

		if(C.gun_mode)
			aiming = PreFire(A, user, params) //They're using the new gun system, locate what they're aiming at.

	if(!aiming)
		if(user?.a_intent == INTENT_HELP) //regardless of what happens, refuse to shoot if help intent is on
			to_chat(user, SPAN_WARNING("You refrain from firing [src] as your intent is set to help."))
		else
			Fire(A, user, params) //Otherwise, fire normally.

/obj/item/gun/proc/isHandgun()
	return TRUE

/obj/item/gun/proc/Fire(atom/target, mob/living/user, params, point_blank = FALSE, reflex = FALSE) //TODO: go over this
	if(isnull(target) || isnull(user))
		return

	add_fingerprint(user)

	if(!special_check(user))
		return

	if(!ready_to_fire())
		if(world.time % 3) //to prevent spam
			to_chat(user, SPAN_WARNING("\The [src] is not ready to fire again!"))
		return

	burst_victims.Cut()
	var/turf/target_turf = GET_TURF(target)
	for(var/shot in 1 to burst)
		if(shot > 1 && burst_delay)
			sleep(burst_delay)
			// Anything could have happened since the last shot.
			if(GC_DESTROYED(src) || loc != user || user.incapacitated())
				return
			if(GC_DESTROYED(target))
				target = target_turf
			point_blank = point_blank && target.Adjacent(user)

		if(!load_into_chamber()) //CHECK
			return click_empty(user)

		if(isnull(in_chamber))
			return

		user.next_move = world.time + 4

		if(process_projectile(in_chamber, target, user, user.get_target_zone(), params, point_blank, shot_spread + (shot - 1) * burst_spread))
			handle_post_fire(target, user, point_blank, reflex, shot == 1)
			update_icon()
			if(user.hand)
				user.update_inv_l_hand()
			else
				user.update_inv_r_hand()

/obj/item/gun/proc/process_projectile(obj/projectile, atom/target, mob/living/user, target_zone, params = null, point_blank = FALSE, spread = 0)
	if(!istype(projectile, /obj/projectile))
		return FALSE
	var/obj/projectile/bullet = projectile

	if(iscarbon(user))
		var/mob/living/carbon/mob = user
		if(mob.shock_stage > 120)
			spread += 30
		else if(mob.shock_stage > 70)
			spread += 17

	if(point_blank)
		bullet.damage *= 1.3

	if(isnotnull(params))
		bullet.set_clickpoint(params)

	in_chamber = null
	return bullet.launch(target, user, src, target_zone, spread)

// Called after each shot. Only the first shot of a burst has a message.
/obj/item/gun/proc/handle_post_fire(atom/target, mob/user, point_blank = FALSE, reflex = FALSE, show_message = TRUE)
	use_up_casing()

	if(silenced)
		playsound(user, fire_sound, 10, 1)
	else
		playsound(user, fire_sound, 50, 1)
	if(!silenced && show_message)
		user.visible_message(
			SPAN_WARNING("[user] fires \the [src][point_blank ? " point blank at [target]" : ""][reflex ? " by reflex" : ""]!"),
			SPAN_WARNING("You fire \the [src][reflex ? "by reflex":""]!"),
			"You hear a [fire_sound_text]!"
		)

	if(recoil)
		spawn()
			shake_camera(user, recoil + 1, recoil)

// Gets rid of the casing for the shot that was just fired, for guns which use them.
/obj/item/gun/proc/use_up_casing()
	return

/obj/item/gun/proc/can_fire()
	return load_into_chamber()

/obj/item/gun/proc/can_hit(mob/living/target, mob/living/user)
	return in_chamber.check_fire(target, user)

/obj/item/gun/proc/click_empty(mob/user = null)
	if(isnotnull(user))
		user.visible_message("*click click*", SPAN_DANGER("*click*"))
		playsound(user, 'sound/weapons/empty.ogg', 100, 1)
	else
		visible_message("*click click*")
		playsound(src, 'sound/weapons/empty.ogg', 100, 1)

/obj/item/gun/attack(atom/A, mob/living/user, def_zone)
	// Suicide handling.
	if(A == user && user.get_target_zone() == "mouth" && !mouthshoot)
		handle_suicide(user)
		return

	if(load_into_chamber())
		// Point blank shooting if on harm intent or target we were targeting.
		if(user.a_intent == INTENT_HARM)
			Fire(A, user, point_blank = TRUE)
			return
	else
		return ..() // Pistolwhippin'

/obj/item/gun/proc/handle_suicide(mob/living/user)
	mouthshoot = TRUE
	user.visible_message(SPAN_WARNING("[user] sticks their gun in their mouth, ready to pull the trigger..."))
	if(!do_after(user, 4 SECONDS))
		user.visible_message(SPAN_INFO("[user] decided life was worth living."))
		mouthshoot = FALSE
		return
	if(!load_into_chamber())
		click_empty(user)
		mouthshoot = FALSE
		return

	user.visible_message(SPAN_WARNING("[user] pulls the trigger."))
	if(silenced)
		playsound(user, fire_sound, 10, 1)
	else
		playsound(user, fire_sound, 50, 1)
	if(istype(in_chamber, /obj/projectile/energy/beam/laser/tag))
		user.show_message(SPAN_WARNING("You feel rather silly, trying to commit suicide with a toy."))
		mouthshoot = FALSE
		return

	if(in_chamber.damage_type != STAMINA)
		user.apply_damage(in_chamber.damage * 2.5, in_chamber.damage_type, "head", used_weapon = "Point blank shot in the mouth with \a [in_chamber]", sharp = 1)
		user.death()
	else
		to_chat(user, SPAN_NOTICE("Ow..."))
		user.take_stamina_damage(110)
	in_chamber.on_hit(user)
	QDEL_NULL(in_chamber)
	use_up_casing()
	mouthshoot = FALSE