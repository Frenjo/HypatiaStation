/*
 * Ranged Attacker
 *
 * Lets a mob attack things from a distance, which is usually by shooting at them.
 * The mob has to call attack() itself. Subtypes can override perform_attack() to do something other than shoot.
 * Based on /tg/station's ranged_attacks component.
 */
/datum/component/ranged_attacker
	VAR_PROTECTED/ammo_type // The projectile to fire, or a casing which gets fired and left behind.
	VAR_PROTECTED/fire_sound
	VAR_PROTECTED/burst_shots
	VAR_PROTECTED/cooldown_time
	VAR_PROTECTED/attack_verb // What the mob does at its target, such as "fire".
	VAR_PROTECTED/fire_mode // Whether projectiles which can be beams are fired as pulses or beams.
	VAR_PROTECTED/shot_delay // How long there is between each shot in a burst.
	VAR_PROTECTED/spread // The most that each shot can be off target by, in degrees either way.

	COOLDOWN_DECLARE(attack_cooldown)

/datum/component/ranged_attacker/initialise(ammo_type, fire_sound = null, burst_shots = 1, cooldown_time = 6 SECONDS, attack_verb = "fire", fire_mode = GUN_MODE_PULSE, shot_delay = 0.3 SECONDS, spread = 0)
	. = ..()
	if(!isliving(parent_datum))
		. = FALSE
		CRASH("A ranged attacker component was added to a non-living parent: [parent_datum.type]!")

	src.ammo_type = ammo_type
	src.fire_sound = fire_sound
	src.burst_shots = burst_shots
	src.cooldown_time = cooldown_time
	src.attack_verb = attack_verb
	src.fire_mode = fire_mode
	src.shot_delay = shot_delay
	src.spread = spread

// Attacks the target if we can. Returns TRUE if we did.
/datum/component/ranged_attacker/proc/attack(atom/target)
	if(!can_attack(target))
		return FALSE

	COOLDOWN_START(src, attack_cooldown, cooldown_time)
	show_message(target)
	perform_attack(target)
	return TRUE

/datum/component/ranged_attacker/proc/can_attack(atom/target)
	if(!COOLDOWN_FINISHED(src, attack_cooldown))
		return FALSE

	var/turf/target_turf = GET_TURF(target)
	return isnotnull(target_turf) && target_turf != GET_TURF(parent_datum)

// Lets us attack again sooner.
/datum/component/ranged_attacker/proc/reduce_cooldown(amount)
	attack_cooldown -= amount

/datum/component/ranged_attacker/proc/show_message(atom/target)
	var/mob/living/parent = parent_datum
	parent.visible_message(
		SPAN_WARNING("<b>\The [parent]</b> [attack_verb]s at \the [target]!"),
		SPAN_WARNING("You [attack_verb] at \the [target]!")
	)

// Every shot goes to where the target was when we started, so they can be dodged.
/datum/component/ranged_attacker/proc/perform_attack(atom/target)
	set waitfor = FALSE

	var/turf/target_turf = GET_TURF(target)
	for(var/i in 1 to burst_shots)
		if(i > 1)
			sleep(shot_delay)
			if(GC_DESTROYED(src) || !can_keep_firing()) // We could have died in the meantime.
				return
		if(GET_TURF(parent_datum) != target_turf)
			fire_shot(target_turf)

// Returns FALSE if something's happened which stops us partway through a burst.
/datum/component/ranged_attacker/proc/can_keep_firing()
	var/mob/living/parent = parent_datum
	return parent.stat == CONSCIOUS

/datum/component/ranged_attacker/proc/fire_shot(turf/target_turf)
	var/mob/living/parent = parent_datum
	var/obj/projectile/shot
	if(ispath(ammo_type, /obj/item/ammo_casing))
		var/obj/item/ammo_casing/casing = new ammo_type(GET_TURF(parent))
		shot = casing.loaded_bullet
		casing.loaded_bullet = null
		casing.desc += " This one is spent."
	else
		shot = new ammo_type(GET_TURF(parent))

	if(fire_mode == GUN_MODE_BEAM)
		shot.become_beam()
	if(isnotnull(fire_sound))
		playsound(parent, fire_sound, 100, 1)
	shot.launch(target_turf, parent, null, null, spread)