
/*
	run_armor_check(a,b)
	args
	a:def_zone - What part is getting hit, if null will check entire body
	b:attack_flag - What type of attack, bullet, laser, energy, melee

	Returns
	0 - no block
	1 - halfblock
	2 - fullblock
*/
/mob/living/proc/run_armor_check(def_zone = null, attack_flag = "melee", absorb_text = null, soften_text = null, show_message = TRUE)
	var/armor = getarmor(def_zone, attack_flag)
	var/absorb = 0
	if(prob(armor))
		absorb += 1
	if(prob(armor))
		absorb += 1
	if(!show_message)
		return min(absorb, 2)
	if(absorb >= 2)
		if(absorb_text)
			to_chat(src, "[absorb_text]")
		else
			to_chat(src, SPAN_WARNING("Your armor absorbs the blow!"))
		return 2
	if(absorb == 1)
		if(absorb_text)
			to_chat(src, "[soften_text]")
		else
			to_chat(src, SPAN_WARNING("Your armor softens the blow!"))
		return 1
	return 0

/mob/living/proc/getarmor(def_zone, type)
	return 0

/mob/living/bullet_act(obj/projectile/P, def_zone)
	var/obj/item/cloaking_device/C = locate(/obj/item/cloaking_device) in src
	if(C && C.active)
		C.attack_self(src) //Should shut it off
		update_icons()
		to_chat(src, SPAN_INFO("Your [C.name] was disrupted!"))
		Stun(2)

	flash_weak_pain()

	if(istype(get_active_hand(), /obj/item/assembly/signaler))
		var/obj/item/assembly/signaler/signaler = get_active_hand()
		if(signaler.deadman && prob(80))
			src.visible_message(SPAN_WARNING("[src] triggers their deadman's switch!"))
			signaler.signal()

	var/absorb = run_armor_check(def_zone, P.flag, show_message = !P.quiet)
	if(absorb >= 2)
		P.on_hit(src, 2)
		return 2
	if(!P.nodamage)
		apply_damage(P.damage, P.damage_type, def_zone, absorb, used_weapon = P, sharp = is_sharp(P), edge = has_edge(P))
	P.on_hit(src, absorb)
	return absorb

/mob/living/hitby(atom/movable/AM, speed = 5) //Standardization and logging -Sieve
	if(isobj(AM))
		var/obj/O = AM
		var/zone = ran_zone("chest", 75) //Hits a random part of the body, geared towards the chest
		var/dtype = BRUTE
		if(isitem(O))
			var/obj/item/W = O
			dtype = W.damtype
		src.visible_message(SPAN_DANGER("[src] has been hit by [O]!"))
		var/armor = run_armor_check(zone, "melee", "Your armor has protected your [zone].", "Your armor has softened hit to your [zone].")
		if(armor < 2)
			apply_damage(O.throwforce * (speed / 5), dtype, zone, armor, used_weapon = O, sharp = is_sharp(O), edge = has_edge(O))

		// Blames whoever threw it, or whoever last touched it if nobody did.
		var/mob/M = O.thrown_by
		var/blame = "thrown by"
		if(isnull(M) && O.last_fingerprints)
			var/client/toucher = GLOBL.directory[ckey(O.last_fingerprints)]
			M = toucher?.mob
			blame = "last touched by"

		if(isnotnull(M?.client))
			if(O.throwforce)
				was_attacked(M)

			attack_log += "\[[time_stamp()]\] <font color='orange'>Has been hit with a thrown [O], [blame] [M.name] ([M.ckey])</font>"
			M.attack_log += "\[[time_stamp()]\] <font color='red'>Hit [src.name] ([src.ckey]) with a thrown [O]</font>"
			if(!istype(src, /mob/living/simple/mouse))
				msg_admin_attack("[src.name] ([src.ckey]) was hit by a thrown [O], [blame] [M.name] ([M.ckey]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[src.x];Y=[src.y];Z=[src.z]'>JMP</a>)")

// Begin BS12 momentum-transfer code.

			if(speed >= 20)
				var/obj/item/W = O
				var/momentum = speed/2
				var/dir = get_dir(M, src)

				visible_message("\red [src] staggers under the impact!", "\red You stagger under the impact!")
				src.throw_at(get_edge_target_turf(src, dir), 1, momentum, M)

				if(isliving(W.loc) && W.sharp) //Projectile is embedded and suitable for pinning.

					embed_thrown_object(O)

					var/turf/T = near_wall(dir, 2)

					if(T)
						forceMove(T)
						visible_message(SPAN_WARNING("[src] is pinned to the wall by [O]!"), SPAN_WARNING("You are pinned to the wall by [O]!"))
						src.anchored = TRUE
						src.pinned += O

// Gets the provided object stuck inside of us, after it was thrown hard enough.
/mob/living/proc/embed_thrown_object(obj/object)
	object.forceMove(src)
	embedded += object

/mob/living/proc/near_wall(direction, distance = 1)
	var/turf/T = get_step(GET_TURF(src), direction)
	var/turf/last_turf = src.loc
	var/i = 1

	while(i > 0 && i <= distance)
		if(T.density) //Turf is a wall!
			return last_turf
		i++
		last_turf = T
		T = get_step(T, direction)

	return 0

// End BS12 momentum-transfer code.

/mob/living/proc/IgniteMob()
	if(fire_stacks > 0 && !on_fire)
		on_fire = 1
		src.set_light(3)
		update_fire()

/mob/living/proc/ExtinguishMob()
	if(on_fire)
		on_fire = 0
		fire_stacks = 0
		restore_light()
		update_fire()

// Goes back to whatever light we usually give off, for after we've been on fire.
/mob/living/proc/restore_light()
	set_light(0)

/mob/living/proc/update_fire()
	return

// Called when somebody's sprayed or splashed us with water, whether or not we were on fire.
/mob/living/proc/on_doused()
	return

/mob/living/proc/adjust_fire_stacks(add_fire_stacks) //Adjusting the amount of fire_stacks we have on person
	fire_stacks = clamp(fire_stacks + add_fire_stacks, FIRE_MIN_STACKS, FIRE_MAX_STACKS)

/mob/living/proc/handle_fire()
	if(fire_stacks < 0)
		fire_stacks = min(0, fire_stacks + 1) //If we've doused ourselves in water to avoid fire, dry off slowly

	if(!on_fire)
		return TRUE
	else if(fire_stacks <= 0)
		ExtinguishMob() //Fire's been put out.
		return TRUE

	var/datum/gas_mixture/G = loc.return_air() // Check if we're standing in an oxygenless environment
	if(isnull(G) || G.gas[/decl/xgm_gas/oxygen] < 1)
		ExtinguishMob() //If there's no oxygen in the tile we're on, put out the fire
		return TRUE

	var/turf/location = GET_TURF(src)
	var/burn_temperature = fire_burn_temperature()
	location?.hotspot_expose(burn_temperature, 50, 1)
	handle_burning(burn_temperature)
	adjust_fire_stacks(-fire_burnout)

// Called every time that Life() is while we're on fire, to do whatever the fire does to us.
/mob/living/proc/handle_burning(burn_temperature)
	return

/mob/living/fire_act()
	adjust_fire_stacks(0.5)
	IgniteMob()

//Finds the effective temperature that the mob is burning at.
/mob/living/proc/fire_burn_temperature()
	if(fire_stacks <= 0)
		return 0

	//Scale quadratically so that single digit numbers of fire stacks don't burn ridiculously hot.
	return round(FIRESUIT_MAX_HEAT_PROTECTION_TEMPERATURE * (fire_stacks / FIRE_MAX_FIRESUIT_STACKS) ** 2)

/*
 * was_attacked()
 *
 * Called when somebody attacks this mob or tries to cuff it, whether or not they manage to.
 * This isn't called for injections, as mobs which hold grudges would be impossible to treat or test on.
 */
/mob/living/proc/was_attacked(mob/living/attacker, being_cuffed = FALSE)
	return

/*
 * attack_animal()
 * Called when another mob attacks this one with its natural attack, or is friendly to it if it can't deal any damage.
 */
/mob/living/attack_animal(mob/living/attacker)
	if(attacker.melee_damage_upper == 0)
		attacker.custom_emote(EMOTE_VISIBLE, "[attacker.friendly] [src].")
		return

	was_attacked(attacker)
	show_animal_attack(attacker)
	attacker.attack_log += "\[[time_stamp()]\] <font color='red'>attacked [name] ([ckey])</font>"
	attack_log += "\[[time_stamp()]\] <font color='orange'>was attacked by [attacker.name] ([attacker.ckey])</font>"
	take_animal_damage(attacker, rand(attacker.melee_damage_lower, attacker.melee_damage_upper))

// Plays the sound and shows the message for attack_animal().
/mob/living/proc/show_animal_attack(mob/living/attacker, message = SPAN_WARNING("<B>[attacker]</B> [attacker.attacktext] [src]!"))
	if(isnotnull(attacker.attack_sound))
		playsound(loc, attacker.attack_sound, 50, 1, 1)
	visible_message(message)

// Applies the damage for attack_animal().
/mob/living/proc/take_animal_damage(mob/living/attacker, damage)
	apply_damage(damage, attacker.melee_damage_type)

/mob/living/proc/get_visible_implants(class = 0)
	var/list/visible_implants = list()
	for(var/obj/item/O in embedded)
		if(O.w_class > class)
			visible_implants.Add(O)
	return visible_implants

/mob/living/proc/yank_out_object()
	set category = null
	set name = "Yank Out Object"
	set desc = "Remove an embedded item at the cost of bleeding and pain."
	set src in view(1)

	if(!isliving(usr) || usr.next_move > world.time)
		return
	usr.next_move = world.time + 20

	if(usr.stat == UNCONSCIOUS)
		to_chat(usr, "You are unconscious and cannot do that!")
		return

	if(usr.restrained())
		to_chat(usr, "You are restrained and cannot do that!")
		return

	var/mob/S = src
	var/mob/U = usr
	var/list/valid_objects = list()
	var/self = FALSE

	if(S == U)
		self = TRUE // Removing object from yourself.

	valid_objects = get_visible_implants(1)
	if(!length(valid_objects))
		if(self)
			to_chat(src, "You have nothing stuck in your body that is large enough to remove.")
		else
			to_chat(U, "[src] has nothing stuck in their wounds that is large enough to remove.")
		return

	var/obj/item/selection = input(usr, "What do you want to yank out?", "Embedded objects") in valid_objects

	if(self)
		to_chat(src, SPAN_WARNING("You attempt to get a good grip on the [selection] in your body."))
	else
		to_chat(U, SPAN_WARNING("You attempt to get a good grip on the [selection] in [S]'s body."))

	if(!do_after(U, 80))
		return
	if(!selection || !S || !U)
		return

	if(self)
		visible_message(SPAN_DANGER("[src] rips [selection] out of their body."), SPAN_DANGER("You rip [selection] out of your body."))
	else
		visible_message(SPAN_DANGER("[usr] rips [selection] out of [src]'s body."), SPAN_DANGER("[usr] rips [selection] out of your body."))
	valid_objects = get_visible_implants(0)
	if(length(valid_objects) == 1) //Yanking out last object - removing verb.
		verbs.Remove(/mob/living/proc/yank_out_object)

	on_object_yanked(selection)
	selection.forceMove(GET_TURF(src))

	unpin(selection)
	return TRUE

// Called when the provided object is no longer inside of us, so it can't pin us to a wall anymore.
/mob/living/proc/unpin(obj/object)
	if(!(object in pinned))
		return
	pinned.Remove(object)
	if(!length(pinned))
		anchored = FALSE

// Called when somebody yanks the provided object out of us, just before it leaves our body.
/mob/living/proc/on_object_yanked(obj/item/object)
	return