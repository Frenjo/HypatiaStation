/*
 * Hive Structures
 *
 * These come in kits, which a hivebot unpacks. They don't use the station's power.
 */
/obj/machinery/hive
	name = "hive structure"
	icon = 'icons/mob/silicon/hivebot.dmi'

	anchored = TRUE
	density = TRUE
	power_state = USE_POWER_OFF

	var/datum/hive/hive = null

	var/alist/kit_cost = alist()
	var/unpack_time = 20 SECONDS
	var/max_count = 1 // How many of these a hive can have.

	var/max_health = 100
	var/health = 100
	var/next_attack_warning = 0

/obj/machinery/hive/initialise()
	. = ..()
	update_icon()

/obj/machinery/hive/Destroy()
	hive?.remove_structure(src)
	return ..()

// Returns TRUE if this can be used at the moment.
/obj/machinery/hive/proc/is_working()
	return !(stat & (BROKEN | EMPED))

// We aren't connected to the area's power.
/obj/machinery/hive/power_change()
	return

/obj/machinery/hive/get_examine_text(mob/user)
	. = ..()
	if(health < max_health / 2)
		. += SPAN_DANGER("It looks severely damaged!")
	else if(health < max_health)
		. += SPAN_WARNING("It looks slightly damaged.")

/*
 * Damage
 */
/obj/machinery/hive/proc/take_damage(amount)
	if(amount <= 0 || GC_DESTROYED(src))
		return
	health -= amount
	if(health <= 0)
		hive?.tell_player(SPAN_DANGER("Your [name] has been destroyed!"))
		visible_message(SPAN_DANGER("\The [src] breaks apart!"))
		on_destroyed()
		qdel(src)
		return
	if(world.time >= next_attack_warning)
		hive?.tell_player(SPAN_DANGER("Your [name] is being damaged! Its integrity is at [round(health / max_health * 100)]%."))
		next_attack_warning = world.time + 10 SECONDS

// Called when we run out of health, before we're deleted.
/obj/machinery/hive/proc/on_destroyed()
	make_sparks(5, FALSE, src)

/obj/machinery/hive/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		take_damage(bullet.damage)
	. = ..()

/obj/machinery/hive/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && (W.damtype == BRUTE || W.damtype == BURN))
		take_damage(W.force)

/obj/machinery/hive/attack_animal(mob/living/simple/user)
	if(user.melee_damage_upper == 0)
		return
	visible_message(SPAN_DANGER("[user] [user.attacktext] \the [src]!"))
	take_damage(rand(user.melee_damage_lower, user.melee_damage_upper))

/obj/machinery/hive/ex_act(severity)
	switch(severity)
		if(1)
			take_damage(200)
		if(2)
			take_damage(60)
		if(3)
			take_damage(30)

/obj/machinery/hive/blob_act()
	take_damage(rand(20, 40))

/*
 * Tools
 */
/obj/machinery/hive/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool) && user.a_intent != INTENT_HARM)
		if(health >= max_health)
			to_chat(user, SPAN_WARNING("Nothing to fix here!"))
			return TRUE
		var/obj/item/welding_torch/welder = tool
		if(!welder.remove_fuel(0, user))
			FEEDBACK_NOT_ENOUGH_WELDING_FUEL(user)
			return TRUE
		health = min(health + 30, max_health)
		add_fingerprint(user)
		visible_message(SPAN_NOTICE("[user] has fixed some of the damage to \the [src]!"))
		return TRUE

	if(iswrench(tool))
		user.visible_message(
			SPAN_NOTICE("[user] starts to take down \the [src]."),
			SPAN_NOTICE("You start to take down \the [src].")
		)
		playsound(src, 'sound/items/Ratchet.ogg', 50, 1)
		if(do_after(user, 10 SECONDS, src) && !GC_DESTROYED(src))
			user.visible_message(
				SPAN_NOTICE("[user] packs \the [src] into its kit."),
				SPAN_NOTICE("You pack \the [src] into its kit.")
			)
			hive?.report_outsider(user, SPAN_DANGER("[user] has taken down your [name]!"))
			pack_up()
		return TRUE

	return ..()

// Turns us back into a kit.
/obj/machinery/hive/proc/pack_up()
	SHOULD_CALL_PARENT(TRUE)

	var/obj/item/hive_kit/kit = new /obj/item/hive_kit(loc, type)
	transfer_fingerprints_to(kit)
	qdel(src)